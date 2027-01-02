--!strict
-- Camera góc thứ ba sau lưng nhân vật (bản giao phần 1, D-005; phiếu A2).
--   * Chuột khóa giữa màn hình, xoay chuột là xoay camera. Giữ Alt trái để nhả chuột.
--   * Lăn chuột thu phóng trong khoảng hẹp (D-095: đang cố định). Tường chặn camera; vật nấp thấp (tag "Cover",
--     GĐ1.5) và giới hạn vô hình của map (Shared/Core/MapRay) thì không.
--   * Ngắm: góc nhìn thứ nhất (D-091), camera về mắt nhân vật và ẩn thân mình.
--   * Nhân vật luôn quay mặt theo hướng camera, kể cả khi bước lùi, bước ngang.
-- Thông số: Shared/Config/Movement.luau (tạm).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Combat = require(ReplicatedStorage.Shared.Config.Combat)
local CombatHudMath = require(ReplicatedStorage.Shared.Systems.CombatHudMath)
local Config = require(ReplicatedStorage.Shared.Config.Movement)
local CameraFade = require(ReplicatedStorage.Shared.View.CameraFade)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local SettingsConfig = require(ReplicatedStorage.Shared.Config.Settings)
local MiniInput = require(script.Parent.Parent.UI.DevMiniInput)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local UIState = require(script.Parent.Parent.UI.UIState)

local CAM = Config.camera
local BIND_NAME = "GameThirdPersonCamera"

local CameraController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local wheelBlocked: (() -> boolean)? = nil
local watchTarget: Model? = nil -- đang xem đồng đội (GĐ3.6): camera theo người đó, người xem không điều khiển

local yaw = 0
local pitch = math.rad(-15)
local distance = CAM.distance
local character: Model? = nil
local aiming = false
local aimBlend = 0
local aimFov: number? = nil -- góc nhìn của kính đang lắp; nil là số chung trong Config/Combat
local aimAtEye = true -- false: khẩu đang cầm không có ngắm góc nhìn thứ nhất (bắn từ hông)
local override: ((CFrame, number) -> (CFrame, number))? = nil -- đoạn diễn đang giữ camera (Inspect súng)
local recoilDebt = 0 -- độ giật còn chưa hạ về (radian)
local shakeAmount = 0 -- độ, biên độ rung (choáng, GĐ1.4)
local shakeSpeed = 1 -- vòng mỗi giây
local aimTime = 0.1 -- giây nâng súng lên ngắm, theo khẩu đang cầm (GunDef.aimTime)
local recoilRecover = 8 -- độ mỗi giây camera tự hạ về, theo khẩu vừa bắn (GunDef.recoilRecover)
local lookSensMul = 1.0 -- hệ số độ nhạy thường từ Cài đặt (GĐ6.4)
local aimSensMul = 0.7 -- hệ số độ nhạy khi ngắm từ Cài đặt (GĐ6.4)
local aimAssistEnabled = true -- hỗ trợ ngắm nhẹ 2 lớp trên cảm ứng (GĐ6.1, D-027)
local COVER_TAG = "Cover"
local MAX_COVER_SKIPS = 4

local CAMERA_RADIUS = 0.4 -- TẠM: camera chiếm chỗ như quả cầu này, để không ép sát mép cửa hay chui dưới sườn đồi

-- Chỉ máy đang xem thay đổi độ trong suốt. Tách phần ẩn khi Inspect
-- để không khôi phục thân thật giữa lúc đang dùng hai tay của camera.
local lastFade = 0
local fadedModel: Model? = nil
local added: RBXScriptConnection? = nil
local needsRefresh = false

local function setPartFade(item: Instance, amount: number)
	if item:IsA("BasePart") then
		item.LocalTransparencyModifier = amount
		return
	end
	if item:IsA("Decal") then
		item.LocalTransparencyModifier = amount
	end
end

local function showModel(model: Model?, amount: number)
	if model then
		for _, item in model:GetDescendants() do
			setPartFade(item, amount)
		end
	end
end

local function updateFade(model: Model?, amount: number)
	if fadedModel ~= model then
		if added then
			added:Disconnect()
			added = nil
		end
		if lastFade > 0 then
			showModel(fadedModel, 0)
		end
		fadedModel = model
		lastFade = 0
		if model then
			added = model.DescendantAdded:Connect(function(item)
				if lastFade > 0 and not override and item:IsDescendantOf(model) then
					setPartFade(item, lastFade)
				end
			end)
		end
	end

	-- Luôn áp dụng hai đầu mút, kể cả khi bước cuối nhỏ hơn 1%.
	if
		not needsRefresh and (amount == lastFade or (amount > 0 and amount < 1 and math.abs(amount - lastFade) < 0.01))
	then
		return
	end
	needsRefresh = false
	lastFade = amount
	showModel(model, amount)
end

-- Từ tâm nhìn đi được bao xa (stud) thì chạm vật cản, nil nếu thoáng; bỏ qua vật nấp (đi xuyên qua) để camera không bị
-- kéo lại gần. `radius` bằng 0 là tia mảnh.
local function cameraHit(origin: Vector3, offset: Vector3, radius: number, params: RaycastParams): number?
	local direction = offset.Unit
	local travelled = 0
	for _ = 1, MAX_COVER_SKIPS do
		local start = origin + direction * travelled
		local remaining = direction * (offset.Magnitude - travelled)
		local hit = if radius > 0
			then workspace:Spherecast(start, radius, remaining, params)
			else workspace:Raycast(start, remaining, params)
		if hit == nil then
			return nil
		end
		if not CollectionService:HasTag(hit.Instance, COVER_TAG) then
			return travelled + hit.Distance
		end
		travelled += hit.Distance + 0.05
		if travelled >= offset.Magnitude then
			return nil
		end
	end
	return nil
end

-- Hướng nhìn ngang hiện tại (đơn vị, trên mặt phẳng), cho di chuyển và lăn né dùng.
function CameraController.flatForward(): Vector3
	return Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
end

function CameraController.yaw(): number
	return yaw
end

-- Đang ở góc nhìn thứ nhất tới đâu: 0 sau lưng, 1 đã về mắt (AimViewController đưa súng lên theo số này).
function CameraController.firstPerson(): number
	return if Combat.aimFirstPerson and aimAtEye then aimBlend else 0
end

-- Góc ngắm của khẩu đang cầm (AimViewController): góc nhìn theo kính (nil là số chung), có về mắt nhân vật hay không.
function CameraController.setAimView(fov: number?, atEye: boolean)
	aimFov = fov
	aimAtEye = atEye
end

-- Giao camera cho một đoạn diễn: hàm nhận CFrame và góc nhìn thường, trả về thứ thật sự dùng. nil là trả lại. Trong lúc
-- đó chuột không xoay camera.
function CameraController.setOverride(fn: ((CFrame, number) -> (CFrame, number))?)
	override = fn
	if not fn then
		needsRefresh = true
	end
end

-- Cập nhật hệ số độ nhạy thường & khi ngắm từ Cài đặt người chơi (GĐ6.4, D-027).
function CameraController.setSensitivity(lookMul: number, aimMul: number)
	lookSensMul = math.clamp(lookMul, 0.2, 3.0)
	aimSensMul = math.clamp(aimMul, 0.2, 3.0)
end

-- Bật/tắt hỗ trợ ngắm nhẹ 2 lớp trên thiết bị cảm ứng (GĐ6.1, CX-025; luôn tắt trên PC).
function CameraController.setAimAssistEnabled(enabled: boolean)
	aimAssistEnabled = enabled
end

-- Tìm mục tiêu địch gần tâm ngắm nhất (còn sống, không bị tường che) để tính hỗ trợ ngắm nhẹ trên điện thoại.
local function findAimAssistTarget(camera: Camera): (number?, number, number)
	local enemies = workspace:FindFirstChild("Enemies")
	if enemies == nil then
		return nil, 0, 0
	end
	local camPos = camera.CFrame.Position
	local camLook = camera.CFrame.LookVector
	local bestAngle: number? = nil
	local bestYawErr = 0
	local bestPitchErr = 0
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { Players.LocalPlayer.Character :: Model, camera }
	MapRay.apply(rayParams)

	for _, child in enemies:GetChildren() do
		if not child:IsA("Model") then
			continue
		end
		local hum = child:FindFirstChildOfClass("Humanoid")
		local torso = child:FindFirstChild("UpperTorso") or child:FindFirstChild("HumanoidRootPart")
		if hum == nil or hum.Health <= 0 or torso == nil or not torso:IsA("BasePart") then
			continue
		end
		local toTarget = torso.Position - camPos
		local dist = toTarget.Magnitude
		if dist < 2 or dist > 120 then
			continue
		end
		local dir = toTarget / dist
		local dot = math.clamp(camLook:Dot(dir), -1, 1)
		local angleDeg = math.deg(math.acos(dot))
		if angleDeg <= SettingsConfig.hud.aimAssistConeDeg and (bestAngle == nil or angleDeg < bestAngle) then
			-- Không xuyên vật cản (CX-025)
			local obstruction = workspace:Raycast(camPos, toTarget, rayParams)
			if not obstruction or obstruction.Instance:IsDescendantOf(child) then
				local targetYaw = math.atan2(-dir.X, -dir.Z)
				local targetPitch = math.asin(math.clamp(dir.Y, -1, 1))
				local dy = math.atan2(math.sin(targetYaw - yaw), math.cos(targetYaw - yaw))
				local dp = targetPitch - pitch
				bestAngle = angleDeg
				bestYawErr = math.deg(dy)
				bestPitchErr = math.deg(dp)
			end
		end
	end
	return bestAngle, bestYawErr, bestPitchErr
end

-- Ngắm (A4): camera gần lại, góc nhìn hẹp hơn.
local firing = false
function CameraController.setFiring(value: boolean)
	firing = value
end
function CameraController.setAiming(value: boolean)
	aiming = value
end

-- Nâng súng lên ngắm mất bấy nhiêu giây (GunDef.aimTime); hạ xuống cũng vậy.
function CameraController.setAimTime(seconds: number)
	aimTime = math.max(0.02, seconds)
end

-- Đã nâng súng lên tới đâu: 0 chưa ngắm, 1 ngắm xong (độ lệch đạn đi theo số này).
function CameraController.aimProgress(): number
	return aimBlend
end

-- Giật súng (A4): đẩy camera lên `pitchDeg` độ, lệch ngang `yawDeg` độ, rồi tự hạ về `recover` độ mỗi giây.
function CameraController.kick(pitchDeg: number, yawDeg: number, recover: number)
	recoilRecover = recover
	local before = pitch
	pitch = math.clamp(pitch + math.rad(pitchDeg), math.rad(CAM.pitchMin), math.rad(CAM.pitchMax))
	recoilDebt += pitch - before
	yaw += math.rad(yawDeg)
end

-- Rung camera nhỏ và chậm (choáng, GĐ1.4). 0 là tắt. Không đổi hướng ngắm thật, chỉ lệch hình.
function CameraController.setShake(amountDeg: number, cyclesPerSecond: number)
	shakeAmount = math.max(0, amountDeg)
	shakeSpeed = math.max(0.1, cyclesPerSecond)
end

-- Chuột đang bị khóa giữa màn hình (đang điều khiển camera). Máy chỉ có cảm ứng không có chuột: camera ở chế độ
-- chơi (xoay bằng vuốt, GĐ2.9) khi không mở màn nào.
function CameraController.mouseLocked(): boolean
	if InputMode.touchOnly() then
		return not UIState.anyOpen()
	end
	return not UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) and not UIState.anyOpen() and not MiniInput.editing()
end

local function freeMouse(): boolean
	return not CameraController.mouseLocked()
end

-- Thân phải giữ nguyên tư thế. Kiểm cả Humanoid.Sit vì thuộc tính và mối hàn của ghế có thể tới lệch nhau một khung.
local function bodyStill(model: Model): boolean
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	return model:GetAttribute(Attributes.Downed) == true
		or model:GetAttribute(Attributes.Resting) == true
		or model:GetAttribute(Attributes.Seated) == true
		or (humanoid ~= nil and humanoid.Sit)
end

local function update(dt: number)
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	camera.CameraType = Enum.CameraType.Scriptable

	if freeMouse() then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		-- Chuột khóa thì ẩn mũi tên; tâm ngắm có ở A4.
		UserInputService.MouseIconEnabled = false
		-- Trên cảm ứng TouchController đã xử lý từng ngón. Không cộng lại chuột giả của Studio.
		local delta = if override or InputMode.touchOnly() then Vector2.zero else UserInputService:GetMouseDelta()
		local sens = CAM.sensitivity * (if aiming then aimSensMul else lookSensMul)
		yaw -= math.rad(delta.X * sens)
		pitch = math.clamp(pitch - math.rad(delta.Y * sens), math.rad(CAM.pitchMin), math.rad(CAM.pitchMax))
	end

	-- Hỗ trợ ngắm nhẹ lớp 2 (Soft pull bám thân khi ngắm trên cảm ứng; tắt hẳn trên PC, CX-025).
	if
		InputMode.touchOnly()
		and aimAssistEnabled
		and (aiming or firing)
		and override == nil
		and not watchTarget
		and not freeMouse()
	then
		local bestAngle, errYaw, errPitch = findAimAssistTarget(camera)
		if bestAngle then
			local stepY, stepP =
				CombatHudMath.aimSoftPull(errYaw, errPitch, SettingsConfig.hud.aimAssistPullMaxDeg, dt, true, true)
			yaw += math.rad(stepY)
			pitch = math.clamp(pitch + math.rad(stepP), math.rad(CAM.pitchMin), math.rad(CAM.pitchMax))
		end
	end

	-- Sau loạt bắn camera hạ dần về chỗ cũ.
	if recoilDebt > 0 then
		local back = math.min(recoilDebt, math.rad(recoilRecover) * dt)
		recoilDebt -= back
		pitch = math.clamp(pitch - back, math.rad(CAM.pitchMin), math.rad(CAM.pitchMax))
	end

	local watched = watchTarget
	local model = if watched and watched.Parent then watched else character
	if model == nil or model.Parent == nil then
		updateFade(nil, 0)
		return
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return
	end

	if watched and model == watched then
		-- Xem đồng đội (bản vẽ GĐ3.1-5): camera sau lưng người đó, quay theo hướng người đó nhìn.
		local look = root.CFrame.LookVector
		if math.abs(look.X) + math.abs(look.Z) > 1e-3 then
			yaw = math.atan2(-look.X, -look.Z)
		end
		pitch = math.rad(-15)
		aiming = false
	elseif not bodyStill(model) then
		-- Nhân vật quay theo camera. Gục (GĐ3.5), nằm giường, ngồi ghế (D-181): không xoay thân, camera vẫn xoay quanh.
		root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
	end

	local rotation = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
	local focus = root.Position
		+ Vector3.new(0, CAM.height, 0)
		+ rotation:VectorToWorldSpace(Vector3.new(CAM.shoulder, 0, 0))
	aimBlend = math.clamp(aimBlend + (if aiming then dt else -dt) / aimTime, 0, 1)
	local firstPerson = Combat.aimFirstPerson and aimAtEye
	local currentDistance = if firstPerson then distance else distance * (1 - aimBlend * (1 - Combat.aimDistanceMul))
	local fov = Combat.normalFov + ((aimFov or Combat.aimFov) - Combat.normalFov) * aimBlend
	camera.FieldOfView = fov
	local wanted = focus + rotation:VectorToWorldSpace(Vector3.new(0, 0, currentDistance))

	-- Tường chặn camera: đặt camera ngay trước vật cản. Chỉ tính vật của map, không tính người,
	-- kẻ địch hay hình nộm (đứng sát họ thì camera không bị đẩy vào giữa).
	-- Map dựng sẵn (MAP08) nằm ngoài thư mục Map: tính cả thư mục của nó.
	local params = RaycastParams.new()
	local folders = MapRay.folders()
	if #folders > 0 then
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = folders
	else
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { model }
	end
	MapRay.apply(params)
	local offset = wanted - focus
	-- Tia dày giữ camera cách tường; tia mảnh vẫn cần vì quả cầu bỏ qua vật nó chạm sẵn ngay ở điểm xuất phát.
	local thin = cameraHit(focus, offset, 0, params)
	local thick = cameraHit(focus, offset, CAMERA_RADIUS, params)
	local position = wanted
	if thin or thick then
		local reach = math.min(if thin then thin - 0.5 else math.huge, if thick then thick - 0.1 else math.huge)
		position = focus + offset.Unit * math.max(reach, 0)
	end
	local wallDistance = (position - focus).Magnitude
	-- Góc nhìn thứ nhất: trượt từ chỗ sau lưng về mắt nhân vật theo độ ngắm. Mắt luôn nằm trong thân nên không cần
	-- kiểm tường lần nữa.
	if firstPerson and aimBlend > 0 then
		local eye = root.Position + Vector3.new(0, CAM.eyeHeight, 0)
		position = position:Lerp(eye, aimBlend)
		focus = focus:Lerp(eye, aimBlend)
	end

	local shake = CFrame.identity
	if shakeAmount > 0 then
		local t = os.clock() * shakeSpeed * math.pi * 2
		shake =
			CFrame.Angles(math.rad(shakeAmount * 0.6 * math.sin(t * 1.3 + 1)), math.rad(shakeAmount * math.sin(t)), 0)
	end
	camera.CFrame = CFrame.new(position) * rotation * shake
	local staged = override
	if staged then
		camera.CFrame, camera.FieldOfView = staged(camera.CFrame, fov)
	end
	camera.Focus = CFrame.new(focus)

	if not staged then
		updateFade(model, CameraFade.amount(wallDistance, firstPerson and aimBlend > 0.5))
	end
end

local function onCharacter(model: Model)
	character = model
	-- Server đặt nhân vật ở điểm vào trận kèm hướng nhìn: quay camera theo (mặc định camera nhìn về bắc).
	local function face()
		local value = model:GetAttribute(Attributes.FaceYaw)
		if type(value) == "number" then
			yaw = value
			pitch = math.rad(-15)
		end
	end
	model:GetAttributeChangedSignal(Attributes.FaceYaw):Connect(face)
	face()
	local humanoid = model:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.AutoRotate = false
	end
end

-- Xem đồng đội (GĐ3.6, WatchController): camera theo nhân vật `model`; nil là về nhân vật của mình.
function CameraController.watch(model: Model?)
	watchTarget = model
end

-- Hàm trả true khi lăn chuột đang dành cho việc khác (danh sách chọn vật lục cạnh tâm ngắm, GĐ1.1).
function CameraController.setWheelBlocked(check: (() -> boolean)?)
	wheelBlocked = check
end

function CameraController:Start()
	local player = Players.LocalPlayer :: Player
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
	player.CharacterAdded:Connect(onCharacter)

	UserInputService.InputChanged:Connect(function(input: InputObject, processed: boolean)
		if processed or input.UserInputType ~= Enum.UserInputType.MouseWheel then
			return
		end
		-- Danh sách chọn vật lục đang dùng lăn chuột (GĐ1.1): không thu phóng.
		if wheelBlocked and wheelBlocked() then
			return
		end
		distance = math.clamp(distance - input.Position.Z * CAM.zoomStep, CAM.zoomMin, CAM.zoomMax)
	end)

	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, update)
end

-- GĐ2.9 & GĐ6.1: vuốt nửa phải màn trên điện thoại xoay camera (nhân độ nhạy Cài đặt & slow-down Aim Assist lớp 1).
function CameraController.turn(dxDeg: number, dyDeg: number)
	local mul = if aiming then aimSensMul else lookSensMul
	if InputMode.touchOnly() and aimAssistEnabled and not override and not watchTarget and workspace.CurrentCamera then
		local bestAngle = findAimAssistTarget(workspace.CurrentCamera)
		mul *= CombatHudMath.aimSlowDown(
			bestAngle,
			SettingsConfig.hud.aimAssistConeDeg,
			SettingsConfig.hud.aimAssistSlowMul,
			aimAssistEnabled,
			true
		)
	end
	yaw -= math.rad(dxDeg * mul)
	pitch = math.clamp(pitch - math.rad(dyDeg * mul), math.rad(CAM.pitchMin), math.rad(CAM.pitchMax))
end

return CameraController

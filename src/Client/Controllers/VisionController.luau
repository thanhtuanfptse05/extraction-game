--!strict
-- Tầm nhìn giới hạn (bản giao phần 1, D-005), phía máy người chơi.
-- ĐANG TẮT (Config/Vision.enabled = false): Tuán bỏ việc hạn chế tầm nhìn của người chơi ngày 22/12.
-- Vùng nhìn tính từ nhân vật, không tính từ camera:
--   * Thế giới tối; nhân vật mang ba đèn có đổ bóng. Bóng của tường chính là mảng tối sau vật cản.
--     - đèn nón phía trước: vùng nhìn rõ
--     - đèn tròn nhỏ: vòng nhìn thấy sát quanh thân
--     - đèn tròn rộng và yếu: bên ngoài tối dần theo khoảng cách
--   * Vật gắn tag "VisionTarget" nằm sau vật cản (tia từ mắt nhân vật bị chặn) thì ẩn hẳn.
-- Thông số: Shared/Config/Vision.luau (tạm, chỉnh khi test).
-- Căn cứ (GĐ2.1): không giới hạn vùng nhìn dù bật lại ở Config; controller chạy ở căn cứ chỉ để InteractController
-- hỏi được isHidden, inClearZone.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Vision)
local DayNight = require(ReplicatedStorage.Shared.Config.DayNight)
local DayNightMath = require(ReplicatedStorage.Shared.Util.DayNightMath)
local Light = require(ReplicatedStorage.Shared.Util.Light)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local MapRay = require(ReplicatedStorage.Shared.Util.MapRay)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local VisionMath = require(ReplicatedStorage.Shared.Util.VisionMath)
local RunService = game:GetService("RunService")

local LightController = require(script.Parent.LightController)

local TARGET_TAG = "VisionTarget"

local VisionController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local hidden: { [Instance]: boolean } = {}

-- Có giới hạn vùng nhìn ở place này không: chỉ ở place trận, khi Config bật.
local function limited(): boolean
	return Config.enabled and Place.role() ~= "base"
end

local function grey(value: number): Color3
	return Color3.fromRGB(value, value, value)
end

-- Thế giới chỉ sáng nhờ ánh sáng chung (theo ngày đêm) và đèn của nhân vật; tắt nắng để nắng không soi cả map.
-- Place có Lighting riêng (default.project.json: nắng, trời chiếu sáng khắp nơi, sương xanh nhạt). Lighting và
-- Atmosphere nhân bản xuống máy người chơi có thể tới sau khi controller chạy và đè lại số đặt một lần
-- (lỗi lần chơi thử 22/12: thấy hết cả map). Vì vậy giữ các số này mỗi khung, và theo dõi mọi Atmosphere.
-- Kiểu ánh sáng phải là Realistic: kiểu Soft (mặc định của place mới) làm cảnh sáng đều dù đã tắt nắng và
-- ánh sáng trời, nên ngoài vùng nhìn không tối. LightingStyle đặt trong file project (Rojo); script trong game
-- không được ghi thuộc tính này (cần quyền plugin), đừng đặt ở đây.
local atmospheres: { [Atmosphere]: boolean } = {}

local function trackAtmosphere(child: Instance)
	if child:IsA("Atmosphere") then
		atmospheres[child] = true
	end
end

local function untrackAtmosphere(child: Instance)
	if child:IsA("Atmosphere") then
		atmospheres[child] = nil
	end
end

local BLACK = Color3.new(0, 0, 0)

local function keepWorldDark()
	Lighting.Brightness = 0
	Lighting.EnvironmentDiffuseScale = 0
	Lighting.EnvironmentSpecularScale = 0
	for atmosphere in atmospheres do
		atmosphere.Density = Config.horizonDensity
		atmosphere.Offset = 0
		atmosphere.Color = BLACK
		atmosphere.Decay = BLACK
		atmosphere.Glare = 0
		atmosphere.Haze = Config.horizonHaze
	end
end

local function prepareWorld()
	for _, child in Lighting:GetChildren() do
		trackAtmosphere(child)
	end
	Lighting.ChildAdded:Connect(trackAtmosphere)
	Lighting.ChildRemoved:Connect(untrackAtmosphere)
	keepWorldDark()
end

local lights: { cone: SpotLight?, fade: PointLight? } = {}

-- Ngày và đêm (A3): tối dần thì vùng nhìn rõ ngắn lại, quầng ngoài mờ đi, thế giới tối hơn.
-- Giờ trong ngày do server đặt vào Lighting.ClockTime.
local function applyDayNight()
	local darkness = DayNightMath.darkness(Lighting.ClockTime, DayNight)
	Lighting.Ambient = grey(DayNightMath.lerp(DayNight.ambientDay, DayNight.ambientNight, darkness))
	Lighting.OutdoorAmbient =
		grey(DayNightMath.lerp(DayNight.outdoorAmbientDay, DayNight.outdoorAmbientNight, darkness))
	keepWorldDark()
	local cone = lights.cone
	if cone and cone.Parent then
		local range = DayNightMath.lerp(Config.coneRange, DayNight.coneRangeNight, darkness)
		-- Đèn pin hay mũ có đèn đang bật (GĐ1.5): vùng nhìn rõ không ngắn hơn chùm đèn.
		local beam = LightController.beamRange()
		cone.Range = Light.coneRange(range, beam ~= nil, beam or 0)
	end
	local fade = lights.fade
	if fade and fade.Parent then
		fade.Range = DayNightMath.lerp(Config.fadeRange, DayNight.fadeRangeNight, darkness)
		fade.Brightness = DayNightMath.lerp(DayNight.fadeBrightnessDay, DayNight.fadeBrightnessNight, darkness)
	end
end

local function currentConeRange(): number
	local cone = lights.cone
	return if cone then cone.Range else Config.coneRange
end

local function addLights(root: BasePart)
	local eye = Instance.new("Attachment")
	eye.Name = "VisionEye"
	eye.CFrame = CFrame.new(0, Config.eyeHeight, 0) * CFrame.Angles(math.rad(-Config.coneTiltDown), 0, 0)
	eye.Parent = root

	local cone = Instance.new("SpotLight")
	cone.Name = "VisionCone"
	cone.Face = Enum.NormalId.Front
	cone.Angle = Config.coneAngle
	cone.Range = Config.coneRange
	cone.Brightness = Config.coneBrightness
	cone.Shadows = true
	cone.Parent = eye

	local body = Instance.new("PointLight")
	body.Name = "VisionBody"
	body.Range = Config.bodyRadius
	body.Brightness = Config.bodyBrightness
	body.Shadows = true
	body.Parent = eye

	local fade = Instance.new("PointLight")
	fade.Name = "VisionFade"
	fade.Range = Config.fadeRange
	fade.Brightness = DayNight.fadeBrightnessDay
	fade.Shadows = true
	fade.Parent = eye

	lights.cone = cone
	lights.fade = fade
end

-- Đèn nằm trong thân nhân vật: tắt bóng của chính nhân vật để thân không chắn đèn của mình.
local function stopSelfShadow(character: Model)
	local function apply(part: Instance)
		if part:IsA("BasePart") then
			part.CastShadow = false
		end
	end
	for _, part in character:GetDescendants() do
		apply(part)
	end
	character.DescendantAdded:Connect(apply)
end

-- Vật đang ẩn mà có thêm mảnh mới (đồ trên người của GĐ1.5 dựng sau khi lính hiện ra) thì mảnh đó ẩn theo.
local watched: { [Instance]: RBXScriptConnection } = {}
local function watch(target: Instance)
	if watched[target] then
		return
	end
	watched[target] = target.DescendantAdded:Connect(function(item: Instance)
		if hidden[target] and (item:IsA("BasePart") or item:IsA("Decal")) then
			(item :: any).LocalTransparencyModifier = 1
		end
	end)
end

local function unwatch(target: Instance)
	local connection = watched[target]
	if connection then
		connection:Disconnect()
		watched[target] = nil
	end
	hidden[target] = nil
end

local function setHidden(target: Instance, value: boolean)
	watch(target)
	if (hidden[target] == true) == value then
		return
	end
	if value then
		hidden[target] = true
	else
		hidden[target] = nil
	end
	local modifier = if value then 1 else 0
	local function apply(item: Instance)
		if item:IsA("BasePart") or item:IsA("Decal") then
			(item :: any).LocalTransparencyModifier = modifier
		end
	end
	apply(target)
	for _, item in target:GetDescendants() do
		apply(item)
	end
end

-- Các điểm trên vật để bắn tia: tâm và gần đỉnh, để vật nhô lên khỏi vật nấp thấp vẫn thấy.
local function samplePoints(target: Instance): { Vector3 }
	local cframe: CFrame, size: Vector3
	if target:IsA("Model") then
		cframe, size = target:GetBoundingBox()
	elseif target:IsA("BasePart") then
		cframe, size = target.CFrame, target.Size
	else
		return {}
	end
	return { cframe.Position, cframe.Position + Vector3.new(0, size.Y * 0.4, 0) }
end

local function isBlocked(eye: Vector3, point: Vector3, params: RaycastParams): boolean
	local result = workspace:Raycast(eye, point - eye, params)
	return result ~= nil
end

local function checkTargets(character: Model, root: BasePart)
	local targets = CollectionService:GetTagged(TARGET_TAG)
	local exclude: { Instance } = { character }
	for _, target in targets do
		table.insert(exclude, target)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	MapRay.apply(params)

	local eye = root.Position + Vector3.new(0, Config.eyeHeight, 0)
	for _, target in targets do
		local visible = false
		for _, point in samplePoints(target) do
			if not isBlocked(eye, point, params) then
				visible = true
				break
			end
		end
		setHidden(target, not visible)
	end
end

-- Vật có tag VisionTarget đang bị vật cản che không (A6 dùng để bật viền rương).
function VisionController.isHidden(target: Instance): boolean
	return hidden[target] == true
end

-- Điểm có nằm trong vùng nhìn rõ (nón phía trước hoặc vòng quanh thân) lúc này không.
function VisionController.inClearZone(point: Vector3): boolean
	if not limited() then
		return true -- không giới hạn vùng nhìn thì chỗ nào cũng thấy rõ
	end
	local cam = workspace.CurrentCamera
	local player = Players.LocalPlayer
	local character = player and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if cam == nil or root == nil or not root:IsA("BasePart") then
		return false
	end
	local look = cam.CFrame.LookVector
	return VisionMath.inClearZone(
		{ x = root.Position.X, y = root.Position.Y, z = root.Position.Z },
		{ x = look.X, y = 0, z = look.Z },
		{ x = point.X, y = point.Y, z = point.Z },
		{ coneRange = currentConeRange(), coneAngle = Config.coneAngle, bodyRadius = Config.bodyRadius }
	)
end

local function onCharacter(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root or not root:IsA("BasePart") then
		Log.warn("VisionController: không tìm thấy HumanoidRootPart")
		return
	end
	stopSelfShadow(character)
	addLights(root)

	local interval = 1 / Config.occlusionChecksPerSecond
	task.spawn(function()
		while character.Parent and root.Parent do
			checkTargets(character, root)
			task.wait(interval)
		end
	end)
end

function VisionController:Start()
	if not limited() then
		return
	end
	prepareWorld()
	RunService.Heartbeat:Connect(applyDayNight)

	CollectionService:GetInstanceRemovedSignal(TARGET_TAG):Connect(unwatch)

	local player = Players.LocalPlayer :: Player
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
	player.CharacterAdded:Connect(onCharacter)
end

return VisionController

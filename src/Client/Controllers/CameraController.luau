--!strict
-- Camera góc thứ ba sau lưng nhân vật (bản giao phần 1, D-005; phiếu A2).
--   * Chuột khóa giữa màn hình, xoay chuột là xoay camera. Giữ Alt trái để nhả chuột.
--   * Lăn chuột thu phóng trong khoảng hẹp. Tường chặn camera.
--   * Nhân vật luôn quay mặt theo hướng camera, kể cả khi bước lùi, bước ngang.
-- Thông số: Shared/Config/Movement.luau (tạm).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Movement)

local CAM = Config.camera
local BIND_NAME = "GameThirdPersonCamera"

local CameraController = {}

local yaw = 0
local pitch = math.rad(-15)
local distance = CAM.distance
local character: Model? = nil
local lastFade = 0

-- Hướng nhìn ngang hiện tại (đơn vị, trên mặt phẳng), cho di chuyển và lăn né dùng.
function CameraController.flatForward(): Vector3
	return Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
end

function CameraController.yaw(): number
	return yaw
end

local function freeMouse(): boolean
	return UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt)
end

local function update()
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
		local delta = UserInputService:GetMouseDelta()
		yaw -= math.rad(delta.X * CAM.sensitivity)
		pitch = math.clamp(pitch - math.rad(delta.Y * CAM.sensitivity), math.rad(CAM.pitchMin), math.rad(CAM.pitchMax))
	end

	local model = character
	if model == nil or model.Parent == nil then
		return
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return
	end

	-- Nhân vật quay theo camera.
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)

	local rotation = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
	local focus = root.Position
		+ Vector3.new(0, CAM.height, 0)
		+ rotation:VectorToWorldSpace(Vector3.new(CAM.shoulder, 0, 0))
	local wanted = focus + rotation:VectorToWorldSpace(Vector3.new(0, 0, distance))

	-- Tường chặn camera: đặt camera ngay trước vật cản.
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	local offset = wanted - focus
	local hit = workspace:Raycast(focus, offset, params)
	local position = wanted
	if hit then
		position = hit.Position - offset.Unit * 0.5
	end

	camera.CFrame = CFrame.new(position) * rotation
	camera.Focus = CFrame.new(focus)

	-- Camera bị tường đẩy sát vào người: làm nhân vật mờ đi để không che màn hình.
	local closeness = (position - focus).Magnitude
	local fade = if closeness < CAM.fadeBelow then 1 - closeness / CAM.fadeBelow else 0
	if math.abs(fade - lastFade) > 0.01 then
		lastFade = fade
		for _, item in model:GetDescendants() do
			if item:IsA("BasePart") or item:IsA("Decal") then
				(item :: any).LocalTransparencyModifier = math.min(fade, 0.85)
			end
		end
	end
end

local function onCharacter(model: Model)
	character = model
	local humanoid = model:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.AutoRotate = false
	end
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
		distance = math.clamp(distance - input.Position.Z * CAM.zoomStep, CAM.zoomMin, CAM.zoomMax)
	end)

	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, update)
end

return CameraController

--!strict
-- Dựng nhân vật khối xám cho kẻ địch và hình nộm (khối tạm, chưa có model; model làm ở giai đoạn làm đẹp).
-- Không phải Service: không có Init/Start.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Movement = require(ReplicatedStorage.Shared.Config.Movement)

local Rig = {}

-- Tạo rig R15 trơn một màu, đặt ở `cframe`, chưa gắn vào workspace.
function Rig.make(name: string, color: Color3, scale: number?, cframe: CFrame): Model
	local description = Instance.new("HumanoidDescription")
	description.HeadColor = color
	description.TorsoColor = color
	description.LeftArmColor = color
	description.RightArmColor = color
	description.LeftLegColor = color
	description.RightLegColor = color
	local s = scale or 1
	description.HeightScale = s
	description.WidthScale = s
	description.DepthScale = s
	description.HeadScale = s
	local model = Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	model.Name = name
	-- Không cần mặt, quần áo mặc định.
	for _, item in model:GetDescendants() do
		if item:IsA("Decal") or item:IsA("Clothing") or item:IsA("ShirtGraphic") then
			item:Destroy()
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.BreakJointsOnDeath = false
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		-- Như người chơi (GroundController): không leo gờ, không đi lên mặt đá dốc.
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		humanoid.MaxSlopeAngle = Movement.ground.maxSlope
	end
	model:PivotTo(cframe)
	CollectionService:AddTag(model, "VisionTarget")
	return model
end

-- Thư mục chứa nhân vật do server tạo (kẻ địch, hình nộm).
function Rig.folder(name: string): Folder
	local existing = workspace:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = workspace
	return folder
end

return Rig

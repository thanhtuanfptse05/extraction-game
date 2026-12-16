--!strict
-- Bãi thử xám cho A1 (tầm nhìn giới hạn). Chỉ dựng khi chạy trong Studio và Config bật testScene.
-- Khối xám tạm: Part trơn, không màu, không chi tiết. A3 thay bằng map thử thật.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config.Vision)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local TARGET_TAG = "VisionTarget"
local GREY = Color3.fromRGB(150, 150, 150)
local FLOOR_GREY = Color3.fromRGB(110, 110, 110)
local TARGET_GREY = Color3.fromRGB(200, 200, 200)

local VisionTestSceneService = {}

local function block(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Đặt khối đứng trên mặt sàn (sàn ở y = 0).
local function standing(parent: Instance, name: string, size: Vector3, x: number, z: number, color: Color3): Part
	return block(parent, name, size, Vector3.new(x, size.Y / 2, z), color)
end

local function build(): Folder
	local scene = Instance.new("Folder")
	scene.Name = "VisionTestScene"

	block(scene, "Floor", Vector3.new(200, 1, 200), Vector3.new(0, -0.45, 0), FLOOR_GREY)

	-- Vật cản: tường cao 12 stud, che tầm nhìn.
	local walls = Instance.new("Folder")
	walls.Name = "Walls"
	walls.Parent = scene
	standing(walls, "WallNorth", Vector3.new(30, 12, 2), 0, -40, GREY)
	standing(walls, "WallEast", Vector3.new(2, 12, 30), 40, 0, GREY)
	standing(walls, "WallWest", Vector3.new(2, 12, 24), -45, 10, GREY)
	standing(walls, "WallSouth", Vector3.new(24, 12, 2), 10, 45, GREY)

	-- Vật nấp thấp 3 stud: người đứng sau vẫn nhìn qua được.
	local cover = Instance.new("Folder")
	cover.Name = "Cover"
	cover.Parent = scene
	standing(cover, "CoverA", Vector3.new(10, 3, 1.5), -15, -20, GREY)
	standing(cover, "CoverB", Vector3.new(1.5, 3, 10), 22, 20, GREY)
	standing(cover, "CoverC", Vector3.new(10, 3, 1.5), -25, 30, GREY)

	-- Khối đứng yên thay cho kẻ địch không di chuyển.
	local targets = Instance.new("Folder")
	targets.Name = "Targets"
	targets.Parent = scene
	local still1 = standing(targets, "StillFar", Vector3.new(4, 5, 4), -60, -70, TARGET_GREY)
	local still2 = standing(targets, "StillBehindWall", Vector3.new(4, 5, 4), 0, -50, TARGET_GREY)
	CollectionService:AddTag(still1, TARGET_TAG)
	CollectionService:AddTag(still2, TARGET_TAG)

	-- Khối chạy qua lại: lúc ở sau tường, lúc ra chỗ trống.
	local movers = {
		{ name = "MoverNorth", from = Vector3.new(-30, 2.5, -48), to = Vector3.new(30, 2.5, -48), time = 6 },
		{ name = "MoverEast", from = Vector3.new(50, 2.5, -25), to = Vector3.new(50, 2.5, 25), time = 5 },
	}
	for _, info in movers do
		local mover = block(targets, info.name, Vector3.new(3, 5, 3), info.from, TARGET_GREY)
		CollectionService:AddTag(mover, TARGET_TAG)
		local tween = TweenService:Create(
			mover,
			TweenInfo.new(info.time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true),
			{ Position = info.to }
		)
		tween:Play()
	end

	scene.Parent = workspace
	return scene
end

function VisionTestSceneService:Start()
	if not (Config.enabled and Config.testScene and RunService:IsStudio()) then
		return
	end
	build()
	Log.info("Đã dựng bãi thử tầm nhìn (A1)")
end

return VisionTestSceneService

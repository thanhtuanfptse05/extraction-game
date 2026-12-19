--!strict
-- Khối xám tạm cho place căn cứ trong GĐ0 (phiếu GĐ0.5): một sàn và một điểm sinh để đứng được.
-- Căn cứ thật (các khu, bãi xe, thang máy) là việc của GĐ2.1. Khối xám tạm: Part trơn, không màu, không chi tiết.
-- Place đã có folder "BaseMap" (dựng tay trong Studio) thì không dựng gì.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Places)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local FLOOR_GREY = Color3.fromRGB(105, 105, 105)
local SPAWN_GREY = Color3.fromRGB(150, 150, 150)
local SPAWN_SIZE = Vector3.new(6, 1, 6)

local BaseMapService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function part(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = position
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function BaseMapService:Init()
	if workspace:FindFirstChild("BaseMap") then
		Log.info("place căn cứ: đã có BaseMap, không dựng khối xám tạm")
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "BaseMap"

	local size = Config.baseFloorSize
	part(folder, "Floor", Vector3.new(size, 1, size), Vector3.new(0, -0.5, 0), FLOOR_GREY)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = SPAWN_SIZE
	spawn.Position = Vector3.new(0, SPAWN_SIZE.Y / 2, 0)
	spawn.Color = SPAWN_GREY
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.BottomSurface = Enum.SurfaceType.Smooth
	spawn.Neutral = true
	spawn.Duration = 0 -- không có khiên khi sinh
	spawn.Parent = folder

	folder.Parent = workspace
	Log.info(`place căn cứ: dựng khối xám tạm, sàn {size} x {size} stud`)
end

return BaseMapService

--!strict
-- Đứng dưới tán cây mà cúi camera nhìn xuống thì camera chui lên giữa lá: làm mờ đúng cây đó trên máy mình để không che
-- màn hình. Chỉ là hình: đạn, địch và người khác không đổi. Logic ở Util/LeafFade, thông số ở Config/LeafFade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config.LeafFade)
local LeafFade = require(ReplicatedStorage.Shared.Util.LeafFade)
local RaidMap = require(ReplicatedStorage.Shared.Util.RaidMap)

local LeafFadeController = { Places = { "raid" } }

local shapes = Config.trees :: { [string]: LeafFade.Shape }
local cells: { [string]: { [MeshPart]: LeafFade.Shape } } = {}
local faded: { [MeshPart]: number } = {} -- độ mờ hiện tại

local function keyOf(x: number, z: number, dx: number, dz: number): string
	return `{math.floor(x / Config.cell) + dx}:{math.floor(z / Config.cell) + dz}`
end

local function add(item: Instance)
	local shape = shapes[item.Name]
	if shape == nil or not item:IsA("MeshPart") then
		return
	end
	local at = item:GetPivot().Position
	local key = keyOf(at.X, at.Z, 0, 0)
	local cell = cells[key]
	if cell == nil then
		cell = {}
		cells[key] = cell
	end
	cell[item] = shape
end

local function remove(item: Instance)
	if shapes[item.Name] == nil or not item:IsA("MeshPart") then
		return
	end
	local at = item:GetPivot().Position
	local cell = cells[keyOf(at.X, at.Z, 0, 0)]
	if cell then
		cell[item] = nil
	end
	faded[item] = nil
end

local function relative(point: Vector3, base: Vector3): LeafFade.Point
	return { x = point.X - base.X, y = point.Y - base.Y, z = point.Z - base.Z }
end

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local from, to = camera.CFrame.Position, camera.Focus.Position
	for dx = -1, 1 do
		for dz = -1, 1 do
			local cell = cells[keyOf(from.X, from.Z, dx, dz)]
			if cell == nil then
				continue
			end
			for item, shape in cell do
				if faded[item] == nil then
					local base = item:GetPivot().Position
					if LeafFade.blocks(relative(from, base), relative(to, base), shape, Config.margin) then
						faded[item] = 0
					end
				end
			end
		end
	end
	local change = dt * Config.speed
	for item, value in faded do
		local shape = shapes[item.Name]
		local base = item:GetPivot().Position
		local hide = LeafFade.blocks(relative(from, base), relative(to, base), shape, Config.margin)
		local now = math.clamp(value + (if hide then change else -change), 0, 1)
		item.LocalTransparencyModifier = now * Config.transparency
		if now > 0 then
			faded[item] = now
		else
			faded[item] = nil
		end
	end
end

function LeafFadeController:Start()
	local name = RaidMap.get().worldFolder
	if name == nil or Players.LocalPlayer == nil then
		return -- map khối xám dựng bằng code: không có cây
	end
	task.spawn(function()
		local world = Workspace:WaitForChild(name, 60)
		if world == nil then
			return
		end
		world.DescendantAdded:Connect(add)
		world.DescendantRemoving:Connect(remove)
		for _, item in world:GetDescendants() do
			add(item)
		end
		RunService:BindToRenderStep("LeafFade", Enum.RenderPriority.Camera.Value + 2, step)
	end)
end

return LeafFadeController

--!strict
-- Hòm xác mặc định. Model nhập từ GLB có thể được đặt trong ServerStorage với pivot ở giữa đáy.
-- Bản dựng bằng Part dùng được trong place Dev khi model nhập chưa có mã asset.
local ServerStorage = game:GetService("ServerStorage")

local DeathCase = {}
local NAME = "prop_death_case"
local sand = Color3.fromRGB(184, 139, 89)
local light = Color3.fromRGB(214, 170, 116)
local bronze = Color3.fromRGB(175, 121, 67)
local dark = Color3.fromRGB(78, 50, 29)

local function part(model: Model, name: string, size: Vector3, pose: CFrame, color: Color3): Part
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.CFrame = pose
	item.Color = color
	item.Material = Enum.Material.SmoothPlastic
	item.Anchored = true
	item.CanCollide = false
	item.CanTouch = false
	item.Parent = model
	return item
end

local function layer(model: Model, name: string, size: Vector3, y: number, radius: number, color: Color3)
	local pose = CFrame.new(0, y, 0.05)
	part(model, name, Vector3.new(size.X - radius * 2, size.Y, size.Z), pose, color)
	part(model, name .. "Side", Vector3.new(size.X, size.Y - 0.002, size.Z - radius * 2), pose, color)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local corner = pose * CFrame.new(x * (size.X / 2 - radius), 0, z * (size.Z / 2 - radius))
			local curve = part(
				model,
				"Corner",
				Vector3.new(size.Y - 0.004, radius * 2, radius * 2),
				corner * CFrame.Angles(0, 0, math.pi / 2),
				color
			)
			curve.Shape = Enum.PartType.Cylinder
		end
	end
end

function DeathCase.new(): Model
	local imported = ServerStorage:FindFirstChild(NAME)
	if imported and imported:IsA("Model") then
		local model = imported:Clone()
		for _, item in model:GetDescendants() do
			if item:IsA("BasePart") then
				item.Anchored = true
				item.CanCollide = false
				item.CanTouch = false
			end
		end
		return model
	end
	local model = Instance.new("Model")
	model.Name = NAME
	local pivot = part(model, "Pivot", Vector3.new(0.04, 0.04, 0.04), CFrame.identity, dark)
	pivot.Transparency = 1
	pivot.CanQuery = false
	pivot.CastShadow = false
	model.PrimaryPart = pivot
	layer(model, "Base", Vector3.new(3.15, 0.39, 1.75), 0.195, 0.27, sand)
	layer(model, "Seal", Vector3.new(3.17, 0.055, 1.77), 0.404, 0.27, dark)
	layer(model, "Lid", Vector3.new(3.20, 0.26, 1.79), 0.55, 0.29, light)
	layer(model, "LidShoulder", Vector3.new(2.98, 0.12, 1.62), 0.735, 0.26, light)
	layer(model, "LidPanel", Vector3.new(2.46, 0.055, 1.13), 0.817, 0.19, sand)
	for _, side in { -1, 1 } do
		local x = side * 0.9
		part(model, "LatchSeat", Vector3.new(0.36, 0.31, 0.105), CFrame.new(x, 0.40, -0.84), dark)
		part(model, "Latch", Vector3.new(0.23, 0.25, 0.08), CFrame.new(x, 0.42, -0.905), bronze)
		local rib =
			part(model, "ShoulderRib", Vector3.new(0.15, 0.055, 1.50), CFrame.new(side * 1.20, 0.79, 0.05), light)
		rib.Color = light:Lerp(sand, 0.18)
		part(model, "HandleEnd", Vector3.new(0.12, 0.16, 0.13), CFrame.new(side * 0.28, 0.24, -0.885), dark)
	end
	part(model, "Handle", Vector3.new(0.66, 0.095, 0.14), CFrame.new(0, 0.17, -0.895), dark)
	return model
end

return DeathCase

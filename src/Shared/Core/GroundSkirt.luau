--!strict
-- Khối chặn vô hình quanh chân nhân vật R15, để vật cao hơn mức bước chặn người lại thay vì nâng người lên. Dùng cho người
-- chơi (GroundController) và kẻ địch (EnemyService). Cỡ khối tính ở Shared/Core/Ground.skirt.

local Ground = require(script.Parent.Ground)

local GroundSkirt = {}

export type Skirt = { part: Part, weld: Weld }

function GroundSkirt.new(model: Model, root: BasePart): Skirt
	local part = Instance.new("Part")
	part.Name = "GroundSkirt"
	part.Transparency = 1
	part.CanQuery = false
	part.CanTouch = false
	part.CanCollide = false
	part.CastShadow = false
	part.Massless = true
	part.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 100, 1) -- không ma sát, trượt dọc theo vật
	local weld = Instance.new("Weld")
	weld.Part0 = root
	weld.Part1 = part
	weld.Parent = part
	part.CFrame = root.CFrame
	part.Parent = model
	return { part = part, weld = weld }
end

-- Tính lại cỡ theo độ cao hông hiện tại (đứng, ngồi, cỡ người).
function GroundSkirt.fit(skirt: Skirt, root: BasePart, hipHeight: number, step: number)
	local height, offset = Ground.skirt(root.Size.Y, hipHeight, step)
	if height then
		skirt.part.Size = Vector3.new(root.Size.X, height, root.Size.Z)
		skirt.weld.C0 = CFrame.new(0, offset, 0)
	end
	skirt.part.CanCollide = height ~= nil
end

return GroundSkirt

--!strict
-- Vật liệu Roblox của chỗ viên đạn chạm quy về nhóm vật liệu của game ("glass", "water", "wood", "steel", "soil",
-- "concrete"). WeaponService gửi nhóm này cho client; tiếng và dấu đạn chọn theo nhóm. Logic thuần.

local ImpactMaterial = {}

function ImpactMaterial.of(name: string): string
	if name == "Glass" or name == "Ice" then
		return "glass"
	end
	if name == "Water" then
		return "water"
	end
	if name == "Wood" or name == "WoodPlanks" then
		return "wood"
	end
	if name == "Metal" or name == "DiamondPlate" or name == "CorrodedMetal" or name == "Foil" then
		return "steel"
	end
	if
		name == "Grass"
		or name == "Ground"
		or name == "Mud"
		or name == "Sand"
		or name == "Snow"
		or name == "LeafyGrass"
	then
		return "soil"
	end
	return "concrete"
end

return ImpactMaterial

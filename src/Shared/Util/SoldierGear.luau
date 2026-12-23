--!strict
-- Đồ của từng người lính (D-104, D-105): bốc cấp giáp lúc sinh ra, và món nào còn lại trong xác lúc chết.
-- Logic thuần, test bằng Lune (tests/SoldierGear.spec.luau). Con số ở Config/Enemies.
-- `rand()` trả về số thực trong [0, 1), `randInt(a, b)` trả về số nguyên trong [a, b]; truyền vào để test được.

local Types = require("../Contracts/Types")

-- Một bộ đồ lính có thể mặc. Bốc theo `weight` (cấp càng cao càng nhỏ).
export type Outfit = {
	weight: number,
	enemy: string, -- loại địch trong Data/Enemies (màu người, tên); giáp và đạn lấy theo bộ này
	armor: string?,
	helmet: string?,
	ammo: string?,
}

-- Tỷ lệ từng món đang mang còn lại trong xác (0 đến 1).
export type CorpseKeep = {
	weapon: number,
	armor: number,
	helmet: number,
	ammo: number,
	ammoCount: { min: number, max: number },
	pocket: { { item: string, chance: number } }, -- đồ y tế, đồ ăn, nước mang theo người
}

export type Drop = { id: string, count: number }

local SoldierGear = {}

function SoldierGear.pick(outfits: { Outfit }, rand: () -> number): Outfit
	local total = 0
	for _, outfit in outfits do
		total += outfit.weight
	end
	local left = rand() * total
	for _, outfit in outfits do
		left -= outfit.weight
		if left < 0 then
			return outfit
		end
	end
	return outfits[#outfits]
end

-- Chỉ số của người lính mặc bộ `outfit`: bản chép của `def`, không sửa bảng trong Data.
function SoldierGear.dress(def: Types.EnemyDef, outfit: Outfit): Types.EnemyDef
	local copy = table.clone(def)
	copy.armor = outfit.armor
	copy.helmet = outfit.helmet
	copy.ammo = outfit.ammo
	return copy
end

function SoldierGear.keeps(chance: number, rand: () -> number): boolean
	return rand() < chance
end

-- Các món rời còn lại trong xác: súng, đạn cùng loại lính đang bắn, đồ trong túi. Giáp và mũ đang mặc có độ bền
-- riêng nên bên gọi tự hỏi `keeps`.
function SoldierGear.corpse(
	def: Types.EnemyDef,
	keep: CorpseKeep,
	rand: () -> number,
	randInt: (number, number) -> number
): { Drop }
	local result: { Drop } = {}
	if def.weapon and SoldierGear.keeps(keep.weapon, rand) then
		table.insert(result, { id = def.weapon, count = 1 })
	end
	if def.ammo and SoldierGear.keeps(keep.ammo, rand) then
		table.insert(result, { id = def.ammo, count = randInt(keep.ammoCount.min, keep.ammoCount.max) })
	end
	for _, entry in keep.pocket do
		if SoldierGear.keeps(entry.chance, rand) then
			table.insert(result, { id = entry.item, count = 1 })
		end
	end
	return result
end

return SoldierGear

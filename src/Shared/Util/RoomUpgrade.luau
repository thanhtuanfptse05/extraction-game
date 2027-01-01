--!strict
-- Logic thuần nâng cấp Phòng riêng 5 bậc bằng Tiền (D-018, CX-028 A1). Test bằng Lune.

local Config = require("../Config/Room")

export type Reason = "max_level" | "no_money"

local RoomUpgrade = {}

function RoomUpgrade.maxLevel(): number
	return Config.maxLevel
end

-- Bậc kế tiếp có thể nâng lên; nil nếu đã đạt bậc tối đa.
function RoomUpgrade.nextLevel(currentLevel: number): number?
	local nextLv = math.max(1, math.floor(currentLevel)) + 1
	if nextLv > Config.maxLevel or Config.levels[nextLv] == nil then
		return nil
	end
	return nextLv
end

-- Chi phí Tiền để nâng từ `currentLevel` lên bậc kế tiếp; nil nếu đã tối đa.
function RoomUpgrade.cost(currentLevel: number): number?
	local nextLv = RoomUpgrade.nextLevel(currentLevel)
	if nextLv == nil then
		return nil
	end
	return Config.upgradeCosts[nextLv]
end

-- Kiểm tra có đủ điều kiện nâng phòng không (chỉ tốn Tiền theo CX-028).
function RoomUpgrade.canUpgrade(currentLevel: number, money: number): (boolean, Reason?, number?, number?)
	local nextLv = RoomUpgrade.nextLevel(currentLevel)
	local price = RoomUpgrade.cost(currentLevel)
	if nextLv == nil or price == nil then
		return false, "max_level", nil, nil
	end
	if money < price then
		return false, "no_money", nextLv, price
	end
	return true, nil, nextLv, price
end

return RoomUpgrade

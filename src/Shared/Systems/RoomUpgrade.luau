--!strict
-- Logic thuần nâng cấp Phòng riêng 5 bậc bằng Tiền (D-018, CX-028 A1). Test bằng Lune.

local Config = require("../Config/Room")

export type Reason = "max_level" | "no_money"

-- Thẻ phòng của chế độ Xây dựng (bản vẽ GD4-nang-phong-sua-giap): mọi số thẻ cần để vẽ.
export type Card = {
	state: "ready" | "no_money" | "max_level",
	level: number,
	maxLevel: number,
	width: number,
	depth: number,
	nextLevel: number?,
	nextWidth: number?,
	nextDepth: number?,
	addedTiles: number?, -- số ô sàn có thêm khi lên bậc kế
	cost: number?,
	money: number,
	short: number, -- số tiền còn thiếu; 0 khi đủ hoặc đã tối đa
}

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

function RoomUpgrade.card(currentLevel: number, money: number): Card
	local level = math.clamp(math.floor(currentLevel), 1, Config.maxLevel)
	local size = Config.levels[level]
	local ok, reason, nextLevel, price = RoomUpgrade.canUpgrade(level, money)
	local nextSize = if nextLevel then Config.levels[nextLevel] else nil
	return {
		state = if ok then "ready" elseif reason == "no_money" then "no_money" else "max_level",
		level = level,
		maxLevel = Config.maxLevel,
		width = size.width,
		depth = size.depth,
		nextLevel = nextLevel,
		nextWidth = if nextSize then nextSize.width else nil,
		nextDepth = if nextSize then nextSize.depth else nil,
		addedTiles = if nextSize then nextSize.width * nextSize.depth - size.width * size.depth else nil,
		cost = price,
		money = money,
		short = if price then math.max(0, price - money) else 0,
	}
end

-- Bậc phòng -> cấp bàn mà bậc đó mở (D-176), đọc từ bảng "cấp bàn -> bậc phòng cần" của Config/Crafting.
-- Bậc 1 không tính: mọi phòng đều có sẵn.
function RoomUpgrade.benchMarks(roomLevels: { [number]: number }): { [number]: number }
	local marks: { [number]: number } = {}
	for benchLevel, roomLevel in roomLevels do
		if roomLevel > 1 then
			marks[roomLevel] = math.max(marks[roomLevel] or 0, benchLevel)
		end
	end
	return marks
end

return RoomUpgrade

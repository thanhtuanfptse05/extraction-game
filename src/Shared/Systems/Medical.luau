--!strict
-- Logic thuần Khu y tế GĐ4.5 (CX-021): tính phí NPC Chữa trị (70% giá quầy), thanh toán nguyên tử,
-- nâng cấp Giường hồi máu 3 cấp bằng vật liệu từ balo và rương kho. Không đụng engine; test bằng Lune.

local Shop = require("./Shop")
local Items = require("../Data/Items")
local Config = require("../Config/Medical")
local Types = require("../Contracts/Types")
local Profile = require("../Core/Profile")
local Transaction = require("../Core/Transaction")

type Stack = Types.Stack

export type TreatmentLine = {
	id: string, -- "health" hoặc StatusId ("bleeding" | "fracture" | "heavy_wound" | "pain" | "stun")
	cost: number,
	missingHp: number?,
}

export type Quote = {
	lines: { TreatmentLine },
	total: number,
	healHealth: boolean,
	statuses: { string },
}

local Medical = {}

-- Chi phí hồi đầy lượng máu thiếu (làm tròn lên, tối thiểu 1 nếu thiếu máu).
function Medical.healthCost(health: number, maxHealth: number): (number, number)
	local missing = math.max(0, math.ceil(maxHealth - health))
	if missing <= 0 then
		return 0, 0
	end
	local cost = math.max(1, math.ceil(missing * Config.hpCostPerPoint))
	return cost, missing
end

-- Chi phí chữa một trạng thái xấu.
function Medical.statusCost(statusId: string): number
	local id = Config.statusItems[statusId]
	if not id then
		return 0
	end
	return math.ceil(Shop.price(Items.byId[id]) * math.round(Config.discountRatio * 100) / 100)
end

-- Lập danh sách mọi mục có thể chữa của người chơi hiện tại (chỉ Máu + Trạng thái xấu, không Đói/Khát).
function Medical.availableLines(health: number, maxHealth: number, activeStatuses: { string }): { TreatmentLine }
	local lines: { TreatmentLine } = {}
	local hpCost, missing = Medical.healthCost(health, maxHealth)
	if missing > 0 then
		table.insert(lines, { id = "health", cost = hpCost, missingHp = missing })
	end
	local activeSet: { [string]: boolean } = {}
	for _, id in activeStatuses do
		activeSet[id] = true
	end
	for _, id in Config.statusOrder do
		if activeSet[id] and Config.statusItems[id] then
			table.insert(lines, { id = id, cost = Medical.statusCost(id) })
		end
	end
	return lines
end

-- Tính báo giá cho danh sách mục người chơi chọn (bỏ trùng lặp và bỏ mục không còn cần chữa).
function Medical.quote(health: number, maxHealth: number, activeStatuses: { string }, selected: { string }): Quote
	local available = Medical.availableLines(health, maxHealth, activeStatuses)
	local byId: { [string]: TreatmentLine } = {}
	for _, line in available do
		byId[line.id] = line
	end
	local picked: { TreatmentLine } = {}
	local seen: { [string]: boolean } = {}
	local total = 0
	local healHealth = false
	local statuses: { string } = {}

	for _, id in selected do
		if not seen[id] and byId[id] then
			seen[id] = true
			local line = byId[id]
			table.insert(picked, line)
			total += line.cost
			if id == "health" then
				healHealth = true
			else
				table.insert(statuses, id)
			end
		end
	end
	return {
		lines = picked,
		total = total,
		healHealth = healHealth,
		statuses = statuses,
	}
end

-- Trừ tiền chữa trị trong Transaction.run; không cho trả 0 tiền hoặc âm tiền.
function Medical.payTreatment(tx: Transaction.Tx, wallet: Transaction.Wallet, quote: Quote): (boolean, string?)
	if #quote.lines == 0 or quote.total <= 0 then
		return false, "nothing_selected"
	end
	if wallet.money < quote.total then
		return false, "funds"
	end
	wallet.money -= quote.total
	tx:money(-quote.total, "clinic_treat")
	return true, nil
end

-- Cấp giường hiện tại trong phòng riêng (mặc định 1, kẹp 1..3).
function Medical.bedLevel(data: Profile.Data): number
	local level = data.room and data.room.bedLevel
	if type(level) ~= "number" then
		return 1
	end
	return math.clamp(math.floor(level), 1, Config.bedMaxLevel)
end

function Medical.bedStats(level: number): Config.BedTier
	local clamped = math.clamp(math.floor(level), 1, Config.bedMaxLevel)
	return Config.beds[clamped]
end

-- Ước lượng số giây nằm giường còn lại tới khi đầy máu (0 nếu đã đầy).
function Medical.secondsToFull(health: number, maxHealth: number, level: number): number
	local missing = math.max(0, maxHealth - health)
	if missing <= 0 then
		return 0
	end
	local rate = Medical.bedStats(level).healthPerSecond
	return math.ceil(missing / math.max(0.1, rate))
end

-- Đếm vật liệu thường (không mác khóa, không đồ nhiệm vụ) ở balo và rương kho.
function Medical.countMaterial(inv: Types.Inventory, chests: { [string]: Profile.Chest }, itemId: string): number
	local total = 0
	local function addFrom(list: { [any]: Stack })
		for _, stack in list do
			if stack.id == itemId and stack.lock == nil and stack.quest == nil then
				total += stack.count
			end
		end
	end
	addFrom(inv.cells)
	addFrom(inv.quick)
	addFrom(inv.safe)
	for _, chest in chests do
		addFrom(chest.cells)
	end
	return total
end

local function consumeMaterial(
	tx: Transaction.Tx,
	inv: Types.Inventory,
	chests: { [string]: Profile.Chest },
	itemId: string,
	amount: number
): boolean
	local left = amount
	local function drain(list: { [any]: Stack })
		for key, stack in list do
			if left <= 0 then
				break
			end
			if stack.id == itemId and stack.lock == nil and stack.quest == nil then
				local take = math.min(stack.count, left)
				stack.count -= take
				left -= take
				if stack.count <= 0 then
					list[key] = nil
				end
			end
		end
	end
	drain(inv.cells)
	drain(inv.quick)
	drain(inv.safe)
	if left > 0 then
		for _, chest in chests do
			drain(chest.cells)
			if left <= 0 then
				break
			end
		end
	end
	if left > 0 then
		return false
	end
	tx:destroy(itemId, amount, "bed_upgrade")
	return true
end

-- Kiểm tra có đủ vật liệu nâng giường lên cấp kế tiếp không.
function Medical.canUpgradeBed(data: Profile.Data, inv: Types.Inventory): (boolean, string?, Config.BedTier?)
	local current = Medical.bedLevel(data)
	if current >= Config.bedMaxLevel then
		return false, "max_level", nil
	end
	local nextTier = Config.beds[current + 1]
	if nextTier == nil or nextTier.upgradeCost == nil then
		return false, "max_level", nil
	end
	for _, req in nextTier.upgradeCost do
		if Medical.countMaterial(inv, data.chests, req.id) < req.count then
			return false, "materials", nextTier
		end
	end
	return true, nil, nextTier
end

-- Nâng cấp giường trực tiếp bằng vật liệu trong balo và rương kho (chạy bên trong Transaction.run).
function Medical.upgradeBed(tx: Transaction.Tx, data: Profile.Data, inv: Types.Inventory): (boolean, string?, number?)
	local ok, reason, nextTier = Medical.canUpgradeBed(data, inv)
	if not ok or nextTier == nil or nextTier.upgradeCost == nil then
		return false, reason or "cannot_upgrade", nil
	end
	for _, req in nextTier.upgradeCost do
		if not consumeMaterial(tx, inv, data.chests, req.id, req.count) then
			return false, "materials", nil
		end
	end
	data.room.bedLevel = nextTier.level
	return true, nil, nextTier.level
end

return Medical

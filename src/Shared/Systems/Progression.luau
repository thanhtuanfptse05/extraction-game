--!strict
-- Logic thuần cho Kinh nghiệm, Cấp độ, Sách XP và Khung Cây kỹ năng (GĐ4.3, CX-023).
-- Không đụng dịch vụ Roblox; test trực tiếp bằng Lune trong tests/Progression.spec.luau.

local Config = require("../Config/Progression")
local Types = require("../Contracts/Types")
local Profile = require("../Core/Profile")

export type BranchId = Config.BranchId
export type BookSummary = {
	id: string,
	xp: number,
	count: number,
}

local Progression = {}

-- Chuẩn hóa bảng progress trong hồ sơ để tránh nil hoặc số lỗi.
function Progression.ensure(progress: Profile.Progress): Profile.Progress
	if type(progress.level) ~= "number" or progress.level < 1 then
		progress.level = 1
	end
	if type(progress.xp) ~= "number" or progress.xp < 0 then
		progress.xp = 0
	end
	if type(progress.skillPoints) ~= "number" or progress.skillPoints < 0 then
		progress.skillPoints = 0
	end
	if type(progress.skills) ~= "table" then
		progress.skills = {}
	end
	return progress
end

-- XP cần để lên từ `level` sang `level + 1`.
function Progression.xpNeeded(level: number): number
	local clamped = math.max(1, math.floor(level))
	return Config.xpBase + (clamped - 1) * Config.xpPerLevel
end

-- Cộng XP (có hỗ trợ hệ số nhân `xpMultiplier` cho đồ tăng tốc GĐ8.3).
-- Trả về (xp thực nhận, số cấp tăng). Mỗi cấp tăng nhận 1 điểm kỹ năng.
function Progression.addXp(progress: Profile.Progress, amount: number, xpMultiplier: number?): (number, number)
	Progression.ensure(progress)
	if amount <= 0 then
		return 0, 0
	end
	local mult = if xpMultiplier and xpMultiplier > 0 then xpMultiplier else 1
	local gained = math.floor(amount * mult + 0.5)
	if gained <= 0 then
		return 0, 0
	end
	if progress.level >= Config.maxLevel then
		progress.xp = 0
		return 0, 0
	end

	progress.xp += gained
	local levelsGained = 0
	while progress.level < Config.maxLevel do
		local need = Progression.xpNeeded(progress.level)
		if progress.xp < need then
			break
		end
		progress.xp -= need
		progress.level += 1
		progress.skillPoints += 1
		levelsGained += 1
	end
	if progress.level >= Config.maxLevel then
		progress.xp = 0
	end
	return gained, levelsGained
end

function Progression.rankOf(progress: Profile.Progress, nodeId: string): number
	Progression.ensure(progress)
	local rank = progress.skills[nodeId]
	return if type(rank) == "number" and rank > 0 then math.floor(rank) else 0
end

function Progression.spentPoints(progress: Profile.Progress): number
	Progression.ensure(progress)
	local total = 0
	for id, rank in progress.skills do
		if Config.nodeById[id] and type(rank) == "number" and rank > 0 then
			total += math.floor(rank)
		end
	end
	return total
end

function Progression.branchSpent(progress: Profile.Progress, branch: BranchId): number
	Progression.ensure(progress)
	local total = 0
	for _, node in Config.nodes do
		if node.branch == branch then
			total += Progression.rankOf(progress, node.id)
		end
	end
	return total
end

function Progression.branchMax(branch: BranchId): number
	local total = 0
	for _, node in Config.nodes do
		if node.branch == branch then
			total += node.maxRank
		end
	end
	return total
end

function Progression.canAllocate(progress: Profile.Progress, nodeId: string): (boolean, string?)
	Progression.ensure(progress)
	local node = Config.nodeById[nodeId]
	if node == nil then
		return false, "skills.err.unknown_node"
	end
	if progress.skillPoints < 1 then
		return false, "skills.err.no_points"
	end
	local current = Progression.rankOf(progress, nodeId)
	if current >= node.maxRank then
		return false, "skills.err.max_rank"
	end
	if node.requires then
		if Progression.rankOf(progress, node.requires) < 1 then
			return false, "skills.err.prereq"
		end
	end
	return true, nil
end

function Progression.allocate(progress: Profile.Progress, nodeId: string): (boolean, string?)
	local ok, err = Progression.canAllocate(progress, nodeId)
	if not ok then
		return false, err
	end
	progress.skillPoints -= 1
	progress.skills[nodeId] = Progression.rankOf(progress, nodeId) + 1
	return true, nil
end

function Progression.respecCost(progress: Profile.Progress): number
	return Progression.spentPoints(progress) * Config.respecCostPerPoint
end

function Progression.canRespec(progress: Profile.Progress, money: number): (boolean, string?)
	local spent = Progression.spentPoints(progress)
	if spent <= 0 then
		return false, "skills.err.nothing_to_respec"
	end
	local cost = spent * Config.respecCostPerPoint
	if money < cost then
		return false, "skills.err.not_enough_money"
	end
	return true, nil
end

-- Hoàn lại toàn bộ điểm đã cộng vào `progress.skillPoints`. Trả về số điểm đã hoàn.
function Progression.applyRespec(progress: Profile.Progress): number
	local spent = Progression.spentPoints(progress)
	if spent <= 0 then
		return 0
	end
	table.clear(progress.skills)
	progress.skillPoints += spent
	return spent
end

function Progression.bookXp(itemId: string): number?
	return Config.xpBooks[itemId]
end

-- Tìm ô đầu tiên trong balo (`inv.cells`) có chứa sách XP `itemId`.
function Progression.findBookInBag(inv: Types.Inventory, itemId: string): number?
	if Config.xpBooks[itemId] == nil then
		return nil
	end
	local keys: { number } = {}
	for cell in inv.cells do
		table.insert(keys, cell)
	end
	table.sort(keys)
	for _, cell in keys do
		local stack = inv.cells[cell]
		if stack and stack.id == itemId and stack.count > 0 then
			return cell
		end
	end
	return nil
end

-- Đếm số sách XP từng loại đang nằm trong balo (để hiện nút dùng nhanh ở UI căn cứ).
function Progression.countBooksInBag(inv: Types.Inventory): { BookSummary }
	local counts: { [string]: number } = {}
	for _, stack in inv.cells do
		if Config.xpBooks[stack.id] then
			counts[stack.id] = (counts[stack.id] or 0) + stack.count
		end
	end
	local out: { BookSummary } = {}
	for _, id in Config.xpBookOrder do
		local count = counts[id] or 0
		if count > 0 then
			table.insert(out, {
				id = id,
				xp = Config.xpBooks[id],
				count = count,
			})
		end
	end
	return out
end

return Progression

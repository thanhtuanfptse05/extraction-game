--!strict
-- Cấu hình Kinh nghiệm, Cấp độ, Sách XP & Khung Cây kỹ năng tỏa tròn (GĐ4.3, CX-023).
-- Mọi con số cân bằng dưới đây là TẠM để chạy khung; hiệu ứng chi tiết từng nút sẽ điền sau khi hoàn thiện gameplay.

export type BranchId = "combat" | "survival" | "scavenging"

export type NodeDef = {
	id: string,
	branch: BranchId,
	tier: number,
	maxRank: number,
	requires: string?,
	-- Tọa độ chuẩn hóa trên bảng mạch tỏa tròn quanh CORE = (0, 0).
	x: number,
	y: number,
	symbol: string,
	nameKey: string,
	descKey: string,
}

local ProgressionConfig = {}

ProgressionConfig.maxLevel = 30 -- TẠM: lên từ Lv.2..30 nhận 29 điểm kỹ năng
ProgressionConfig.respecCostPerPoint = 200 -- TẠM: phí rút điểm tại căn cứ (tiền/điểm)

-- Nguồn XP trong trận (TẠM, D-017).
ProgressionConfig.raidXp = table.freeze({
	killEnemy = 40,
	killBoss = 250, -- khớp Config/Enemies.rewardXp.boss (docs/design/GD5/ke-dich.md; Tuán chọn 01/01/2027)
	extract = 150,
})

-- 3 bậc Sách kinh nghiệm (TẠM, CX-023; chỉ dùng ở căn cứ).
ProgressionConfig.xpBooks = table.freeze({
	item_xp_book_small = 150,
	item_xp_book_medium = 500,
	item_xp_book_large = 1500,
} :: { [string]: number })

ProgressionConfig.xpBookOrder = table.freeze({
	"item_xp_book_small",
	"item_xp_book_medium",
	"item_xp_book_large",
})

ProgressionConfig.branches = table.freeze({
	"combat",
	"survival",
	"scavenging",
} :: { BranchId })

-- XP cần để lên từ `level` sang `level + 1` (TẠM).
function ProgressionConfig.xpForLevel(level: number): number
	local clamped = math.max(1, math.floor(level))
	return 200 + (clamped - 1) * 150
end

-- Khung sơ đồ tỏa tròn từ trung tâm CORE ra 3 nhánh × 6 nút × 3 bậc = 54 điểm tối đa (CX-023).
local nodes: { NodeDef } = {
	-- Nhánh 1: Chiến đấu (trên-trái)
	{
		id = "combat_1",
		branch = "combat",
		tier = 1,
		maxRank = 3,
		requires = nil,
		x = -0.24,
		y = -0.22,
		symbol = "⊕",
		nameKey = "skills.node.combat_1",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "combat_2",
		branch = "combat",
		tier = 2,
		maxRank = 3,
		requires = "combat_1",
		x = -0.45,
		y = -0.42,
		symbol = "»",
		nameKey = "skills.node.combat_2",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "combat_3",
		branch = "combat",
		tier = 2,
		maxRank = 3,
		requires = "combat_1",
		x = -0.52,
		y = -0.14,
		symbol = "◎",
		nameKey = "skills.node.combat_3",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "combat_4",
		branch = "combat",
		tier = 3,
		maxRank = 3,
		requires = "combat_2",
		x = -0.68,
		y = -0.58,
		symbol = "?",
		nameKey = "skills.node.combat_4",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "combat_5",
		branch = "combat",
		tier = 3,
		maxRank = 3,
		requires = "combat_2",
		x = -0.37,
		y = -0.70,
		symbol = "?",
		nameKey = "skills.node.combat_5",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "combat_6",
		branch = "combat",
		tier = 3,
		maxRank = 3,
		requires = "combat_3",
		x = -0.75,
		y = -0.18,
		symbol = "?",
		nameKey = "skills.node.combat_6",
		descKey = "skills.node.framework_desc",
	},

	-- Nhánh 2: Sinh tồn & Cơ động (trên-phải)
	{
		id = "survival_1",
		branch = "survival",
		tier = 1,
		maxRank = 3,
		requires = nil,
		x = 0.24,
		y = -0.22,
		symbol = "✚",
		nameKey = "skills.node.survival_1",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "survival_2",
		branch = "survival",
		tier = 2,
		maxRank = 3,
		requires = "survival_1",
		x = 0.45,
		y = -0.42,
		symbol = "⚡",
		nameKey = "skills.node.survival_2",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "survival_3",
		branch = "survival",
		tier = 2,
		maxRank = 3,
		requires = "survival_1",
		x = 0.52,
		y = -0.14,
		symbol = "🛡",
		nameKey = "skills.node.survival_3",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "survival_4",
		branch = "survival",
		tier = 3,
		maxRank = 3,
		requires = "survival_2",
		x = 0.68,
		y = -0.58,
		symbol = "?",
		nameKey = "skills.node.survival_4",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "survival_5",
		branch = "survival",
		tier = 3,
		maxRank = 3,
		requires = "survival_2",
		x = 0.37,
		y = -0.70,
		symbol = "?",
		nameKey = "skills.node.survival_5",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "survival_6",
		branch = "survival",
		tier = 3,
		maxRank = 3,
		requires = "survival_3",
		x = 0.75,
		y = -0.18,
		symbol = "?",
		nameKey = "skills.node.survival_6",
		descKey = "skills.node.framework_desc",
	},

	-- Nhánh 3: Lục đồ & Kinh tế (dưới)
	{
		id = "scav_1",
		branch = "scavenging",
		tier = 1,
		maxRank = 3,
		requires = nil,
		x = 0.0,
		y = 0.34,
		symbol = "◆",
		nameKey = "skills.node.scav_1",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "scav_2",
		branch = "scavenging",
		tier = 2,
		maxRank = 3,
		requires = "scav_1",
		x = -0.25,
		y = 0.56,
		symbol = "$",
		nameKey = "skills.node.scav_2",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "scav_3",
		branch = "scavenging",
		tier = 2,
		maxRank = 3,
		requires = "scav_1",
		x = 0.25,
		y = 0.56,
		symbol = "▣",
		nameKey = "skills.node.scav_3",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "scav_4",
		branch = "scavenging",
		tier = 3,
		maxRank = 3,
		requires = "scav_2",
		x = -0.49,
		y = 0.70,
		symbol = "?",
		nameKey = "skills.node.scav_4",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "scav_5",
		branch = "scavenging",
		tier = 3,
		maxRank = 3,
		requires = "scav_1",
		x = 0.0,
		y = 0.70,
		symbol = "?",
		nameKey = "skills.node.scav_5",
		descKey = "skills.node.framework_desc",
	},
	{
		id = "scav_6",
		branch = "scavenging",
		tier = 3,
		maxRank = 3,
		requires = "scav_3",
		x = 0.49,
		y = 0.70,
		symbol = "?",
		nameKey = "skills.node.scav_6",
		descKey = "skills.node.framework_desc",
	},
}

local nodeById: { [string]: NodeDef } = {}
for _, node in nodes do
	table.freeze(node)
	nodeById[node.id] = node
end

ProgressionConfig.nodes = table.freeze(nodes)
ProgressionConfig.nodeById = table.freeze(nodeById)

return table.freeze(ProgressionConfig)

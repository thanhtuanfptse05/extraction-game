--!strict
-- Chuỗi đa ngôn ngữ (en/vi) cho GĐ4.3: Kinh nghiệm, Cấp độ, Sách XP & Khung Cây kỹ năng tỏa tròn.

export type Entry = {
	en: string,
	vi: string,
	context: string?,
}

local ProgressionStrings: { [string]: Entry } = {
	["item.item_xp_book_large.name"] = {
		en = "Large XP Book",
		vi = "Sách kinh nghiệm lớn",
		context = "XP book item (+1,500 XP, base only)",
	},
	["item.item_xp_book_medium.name"] = {
		en = "Medium XP Book",
		vi = "Sách kinh nghiệm vừa",
		context = "XP book item (+500 XP, base only)",
	},
	["item.item_xp_book_small.name"] = {
		en = "Small XP Book",
		vi = "Sách kinh nghiệm nhỏ",
		context = "XP book item (+150 XP, base only)",
	},
	["skills.allocate"] = {
		en = "Allocate Point (+1)",
		vi = "Cộng điểm (+1)",
		context = "Primary yellow button to spend 1 skill point on the selected node",
	},
	["skills.allocate_short"] = {
		en = "Allocate (+1)",
		vi = "Cộng (+1)",
		context = "Phone: short label of the button that spends 1 skill point",
	},
	["skills.books.empty"] = {
		en = "No XP books in backpack.",
		vi = "Chưa có Sách XP trong balo.",
		context = "Empty state in the XP books tray",
	},
	["skills.books.entry"] = {
		en = "{name} (+{xp}) ×{count}",
		vi = "{name} (+{xp}) ×{count}",
		context = "Row showing an XP book available in the backpack",
	},
	["skills.books.title"] = {
		en = "XP BOOKS (BASE ONLY)",
		vi = "SÁCH XP (CHỈ Ở CĂN CỨ)",
		context = "Section header above the XP book quick-use list",
	},
	["skills.books.use"] = {
		en = "Use",
		vi = "Dùng",
		context = "Green button to consume an XP book at the base",
	},
	["skills.branch.combat"] = {
		en = "Combat",
		vi = "Chiến đấu",
		context = "Top-left red branch of the radial skill tree",
	},
	["skills.branch.scavenging"] = {
		en = "Scavenging & Economy",
		vi = "Lục đồ & Kinh tế",
		context = "Bottom amber branch of the radial skill tree",
	},
	["skills.branch.survival"] = {
		en = "Survival",
		vi = "Sinh tồn",
		context = "Top-right green branch of the radial skill tree",
	},
	["skills.branch_short.combat"] = {
		en = "COMBAT",
		vi = "CHIẾN ĐẤU",
		context = "Phone: short name of the red branch",
	},
	["skills.branch_short.scavenging"] = {
		en = "SCAVENGING",
		vi = "LỤC ĐỒ",
		context = "Phone: short name of the amber branch",
	},
	["skills.branch_short.survival"] = {
		en = "SURVIVAL",
		vi = "SINH TỒN",
		context = "Phone: short name of the green branch",
	},
	["skills.branch.tag"] = {
		en = "{name} · {spent} / {max}",
		vi = "{name} · {spent} / {max}",
		context = "Corner badge showing branch name and spent/max points",
	},
	["skills.canvas.core"] = {
		en = "CORE",
		vi = "LÕI",
		context = "Center root node of the radial skill tree",
	},
	["skills.canvas.hint"] = {
		en = "Drag to pan · +/- to zoom · Click any node",
		vi = "Kéo để di chuyển · +/- thu phóng · Bấm chọn nút",
		context = "Bottom-left hint inside the skill tree canvas",
	},
	["skills.canvas.reset"] = {
		en = "Reset",
		vi = "Về giữa",
		context = "Button to reset canvas pan and zoom",
	},
	["skills.err.base_only"] = {
		en = "Only available at the base.",
		vi = "Chỉ thực hiện được ở căn cứ.",
		context = "Notice when trying to spend points, respec or use an XP book during a raid",
	},
	["skills.err.max_level"] = {
		en = "Already at max level.",
		vi = "Đã đạt cấp tối đa.",
		context = "Notice when trying to use an XP book at max level",
	},
	["skills.err.max_rank"] = {
		en = "This node is already maxed.",
		vi = "Nút này đã đạt bậc tối đa.",
		context = "Notice when node rank is already at maxRank",
	},
	["skills.err.no_book"] = {
		en = "XP book not found in backpack.",
		vi = "Không tìm thấy Sách XP trong balo.",
		context = "Notice when trying to consume a missing XP book",
	},
	["skills.err.no_points"] = {
		en = "Not enough skill points.",
		vi = "Không đủ điểm kỹ năng.",
		context = "Notice when trying to allocate with 0 skill points",
	},
	["skills.err.not_enough_money"] = {
		en = "Not enough money to respec.",
		vi = "Không đủ tiền để rút điểm.",
		context = "Notice when trying to respec without enough money",
	},
	["skills.err.nothing_to_respec"] = {
		en = "No allocated points to respec.",
		vi = "Chưa có điểm nào để rút.",
		context = "Notice when clicking Respec with 0 spent points",
	},
	["skills.err.prereq"] = {
		en = "Unlock the previous connected node first.",
		vi = "Cần mở nút nối liền trước đó trước.",
		context = "Notice when prerequisite node has 0 points",
	},
	["skills.err.unknown_node"] = {
		en = "Unknown skill node.",
		vi = "Nút kỹ năng không hợp lệ.",
		context = "Notice for invalid node id",
	},
	["skills.header.level_xp"] = {
		en = "Lv. {level} / {max}  {xp} / {need} XP",
		vi = "Cấp {level} / {max}  {xp} / {need} XP",
		context = "Header pill showing current level and XP progress",
	},
	["skills.header.level_max"] = {
		en = "Lv. {level} / {max}  MAX",
		vi = "Cấp {level} / {max}  TỐI ĐA",
		context = "Header pill when player reaches max level",
	},
	["skills.header.points"] = {
		en = "Points: {count}",
		vi = "Điểm: {count}",
		context = "Header pill showing available skill points",
	},
	["skills.header.short"] = {
		en = "Lv. {level} · {points} pts",
		vi = "Cấp {level} · {points} điểm",
		context = "Phone header: level and unspent skill points",
	},
	["skills.header.xp"] = {
		en = "{xp} / {need} XP",
		vi = "{xp} / {need} XP",
		context = "Phone header: XP towards the next level",
	},
	["skills.header.xp_max"] = {
		en = "Max level",
		vi = "Cấp tối đa",
		context = "Phone header when the player is at max level",
	},
	["skills.header.subtitle"] = {
		en = "RADIAL FRAMEWORK · KEY: {key}",
		vi = "KHUNG TỎA TRÒN · PHÍM: {key}",
		context = "Small yellow badge next to the window title",
	},
	["skills.node.combat_1"] = {
		en = "Combat Node C1",
		vi = "Nút Chiến đấu C1",
		context = "Framework skill node name",
	},
	["skills.node.combat_2"] = {
		en = "Combat Node C2",
		vi = "Nút Chiến đấu C2",
		context = "Framework skill node name",
	},
	["skills.node.combat_3"] = {
		en = "Combat Node C3",
		vi = "Nút Chiến đấu C3",
		context = "Framework skill node name",
	},
	["skills.node.combat_4"] = {
		en = "Combat Node C4",
		vi = "Nút Chiến đấu C4",
		context = "Framework skill node name",
	},
	["skills.node.combat_5"] = {
		en = "Combat Node C5",
		vi = "Nút Chiến đấu C5",
		context = "Framework skill node name",
	},
	["skills.node.combat_6"] = {
		en = "Combat Node C6",
		vi = "Nút Chiến đấu C6",
		context = "Framework skill node name",
	},
	["skills.node.framework_desc"] = {
		en = "Framework node. Detailed stat bonuses will be added once all gameplay systems are finalized.",
		vi = "Ô khung kỹ năng. Hiệu ứng chỉ số chi tiết sẽ được điền sau khi hoàn thiện toàn bộ gameplay.",
		context = "Placeholder description for framework skill tree nodes (CX-023)",
	},
	["skills.node.rank"] = {
		en = "{rank} / {max}",
		vi = "{rank} / {max}",
		context = "Rank pill under each node and in inspector",
	},
	["skills.node.scav_1"] = {
		en = "Scavenging Node E1",
		vi = "Nút Lục đồ E1",
		context = "Framework skill node name",
	},
	["skills.node.scav_2"] = {
		en = "Scavenging Node E2",
		vi = "Nút Lục đồ E2",
		context = "Framework skill node name",
	},
	["skills.node.scav_3"] = {
		en = "Scavenging Node E3",
		vi = "Nút Lục đồ E3",
		context = "Framework skill node name",
	},
	["skills.node.scav_4"] = {
		en = "Scavenging Node E4",
		vi = "Nút Lục đồ E4",
		context = "Framework skill node name",
	},
	["skills.node.scav_5"] = {
		en = "Scavenging Node E5",
		vi = "Nút Lục đồ E5",
		context = "Framework skill node name",
	},
	["skills.node.scav_6"] = {
		en = "Scavenging Node E6",
		vi = "Nút Lục đồ E6",
		context = "Framework skill node name",
	},
	["skills.node.survival_1"] = {
		en = "Survival Node S1",
		vi = "Nút Sinh tồn S1",
		context = "Framework skill node name",
	},
	["skills.node.survival_2"] = {
		en = "Survival Node S2",
		vi = "Nút Sinh tồn S2",
		context = "Framework skill node name",
	},
	["skills.node.survival_3"] = {
		en = "Survival Node S3",
		vi = "Nút Sinh tồn S3",
		context = "Framework skill node name",
	},
	["skills.node.survival_4"] = {
		en = "Survival Node S4",
		vi = "Nút Sinh tồn S4",
		context = "Framework skill node name",
	},
	["skills.node.survival_5"] = {
		en = "Survival Node S5",
		vi = "Nút Sinh tồn S5",
		context = "Framework skill node name",
	},
	["skills.node.survival_6"] = {
		en = "Survival Node S6",
		vi = "Nút Sinh tồn S6",
		context = "Framework skill node name",
	},
	["skills.node.tier_badge"] = {
		en = "{branch} · Tier {tier}",
		vi = "{branch} · Bậc {tier}",
		context = "Small badge above the selected node name",
	},
	["skills.notice.allocated"] = {
		en = "Skill point allocated ({rank}/{max})",
		vi = "Đã cộng điểm kỹ năng ({rank}/{max})",
		context = "Toast notice after allocating a skill point",
	},
	["skills.notice.book_used"] = {
		en = "Used XP Book (+{xp} XP)",
		vi = "Đã dùng Sách XP (+{xp} XP)",
		context = "Toast notice after consuming an XP book at base",
	},
	["skills.notice.level_up"] = {
		en = "Level up! Lv. {level} (+{points} skill point)",
		vi = "Lên cấp! Cấp {level} (+{points} điểm kỹ năng)",
		context = "Toast notice when player levels up",
	},
	["skills.notice.respec_done"] = {
		en = "Respec complete: refunded {points} points.",
		vi = "Đã rút điểm: hoàn lại {points} điểm.",
		context = "Toast notice after respec at base",
	},
	["skills.prereq.locked"] = {
		en = "Requires {name} ≥ 1",
		vi = "Cần {name} ≥ 1",
		context = "Red status line when prerequisite is not yet met",
	},
	["skills.prereq.maxed"] = {
		en = "Max rank reached",
		vi = "Đã đạt bậc tối đa",
		context = "Status line when selected node is maxed",
	},
	["skills.prereq.ready"] = {
		en = "Prerequisite met · Ready to allocate",
		vi = "Đủ điều kiện · Sẵn sàng cộng điểm",
		context = "Green status line when node can be allocated",
	},
	["skills.respec"] = {
		en = "Respec All (Cost: {cost})",
		vi = "Rút hết điểm (Phí: {cost})",
		context = "Red button to refund all spent points at base",
	},
	["skills.respec.meta"] = {
		en = "Spent: {spent} pts · Respec at Base ({rate} / pt)",
		vi = "Đã cộng: {spent} điểm · Rút tại căn cứ ({rate} / điểm)",
		context = "Small info line above the Respec button",
	},
	["skills.respec_short"] = {
		en = "Respec ({cost})",
		vi = "Rút điểm ({cost})",
		context = "Phone: short label of the button that refunds all points for money",
	},
	["skills.title"] = {
		en = "Skill Tree",
		vi = "Cây kỹ năng",
		context = "Window title for the GĐ4.3 Skill Tree screen",
	},
}

return table.freeze(ProgressionStrings)

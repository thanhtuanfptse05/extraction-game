--!strict
-- Chuỗi đa ngôn ngữ en/vi cho hệ thống nhiệm vụ GĐ4.2 (CX-020).
local strings: { [string]: { en: string, vi: string, context: string? } } = {
	["npc.quest_board"] = { en = "Quest Board", vi = "Bảng Nhiệm Vụ" },
	["item.item_quest_beacon.name"] = { en = "Signal Beacon", vi = "Thiết bị phát tín hiệu" },

	-- Nhắc tương tác & tiêu đề màn hình
	["quest.prompt.open"] = { en = "Open", vi = "Mở" },
	["quest.board.title"] = { en = "Quest Board", vi = "Bảng Nhiệm Vụ" },
	["quest.board.hub"] = { en = "Base Hub", vi = "Khu căn cứ" },
	["quest.journal.title"] = { en = "Active Quests", vi = "Nhiệm vụ đang nhận" },
	["quest.hud.pinned"] = { en = "Pinned Quest", vi = "Đang ghim" },
	["quest.hud.open"] = { en = "Quests", vi = "Nhiệm vụ" },
	["quest.hud.open_key"] = { en = "[{key}] Quests", vi = "[{key}] Nhiệm vụ" },
	["quest.hud.open_count"] = { en = "Quests ({count})", vi = "Nhiệm vụ ({count})" },
	["quest.hud.none"] = { en = "No pinned quest", vi = "Chưa ghim nhiệm vụ" },
	["quest.hud.key_hint"] = { en = "Key: {key}", vi = "Phím: {key}" },

	-- Tab
	["quest.tab.starter"] = { en = "Starter", vi = "Khởi đầu" },
	["quest.tab.weapons"] = { en = "Weapons", vi = "Vũ Khí" },
	["quest.tab.gear"] = { en = "Gear", vi = "Trang Bị" },
	["quest.tab.medic_trader"] = { en = "Medical", vi = "Y Tế" },
	["quest.tab.supplies"] = { en = "Supplies", vi = "Nhu Yếu Phẩm" },
	["quest.tab.materials"] = { en = "Materials", vi = "Vật Liệu" },
	["quest.tab.misc"] = { en = "Misc", vi = "Linh Tinh" },
	["quest.tab.daily"] = { en = "Daily / Weekly", vi = "Ngày / Tuần" },
	["quest.tab.active"] = { en = "Active", vi = "Đang làm" },
	["quest.tab.bench"] = { en = "Bench Lv.3", vi = "Bàn cấp 3" },
	["quest.tab.completed"] = { en = "Completed", vi = "Đã xong" },

	-- Trạng thái & nhãn
	["quest.status.available"] = { en = "Available", vi = "Có thể nhận" },
	["quest.status.active"] = { en = "In Progress", vi = "Đang làm" },
	["quest.status.ready"] = { en = "Ready to Claim", vi = "Sẵn sàng trả" },
	["quest.status.completed"] = { en = "Completed", vi = "Đã xong" },
	["quest.status.locked"] = { en = "Locked", vi = "Đang khóa" },
	["quest.tag.onetime"] = { en = "One-time", vi = "Một lần" },
	["quest.tag.daily"] = { en = "Daily", vi = "Hằng ngày" },
	["quest.tag.weekly"] = { en = "Weekly", vi = "Hằng tuần" },
	["quest.tag.reset_death"] = { en = "Reset on Death", vi = "Chết mất tiến độ" },
	["quest.tag.quest_item"] = { en = "Quest Item", vi = "Đồ nhiệm vụ" },
	["quest.tag.pinned"] = { en = "Pinned", vi = "Đã ghim" },

	-- Mức quan hệ thương nhân
	["quest.standing.1"] = { en = "Stranger (Lv.1)", vi = "Xa lạ (Mức 1)" },
	["quest.standing.2"] = { en = "Familiar (Lv.2)", vi = "Quen thuộc (Mức 2)" },
	["quest.standing.3"] = { en = "Trusted (Lv.3)", vi = "Tin tưởng (Mức 3)" },
	["quest.standing.bar"] = {
		en = "{npc} standing: {level}",
		vi = "Quan hệ {npc}: {level}",
	},

	-- Nút hành động
	["quest.btn.accept"] = { en = "Accept Quest", vi = "Nhận nhiệm vụ" },
	["quest.btn.claim"] = { en = "Claim Rewards", vi = "Nhận thưởng" },
	["quest.btn.reclaim"] = { en = "Reclaim Quest Item", vi = "Nhận lại đồ nhiệm vụ" },
	["quest.btn.held"] = { en = "Quest Item Held", vi = "Đang giữ đồ nhiệm vụ" },
	["quest.btn.pin"] = { en = "Pin to HUD", vi = "Ghim lên HUD" },
	["quest.btn.unpin"] = { en = "Unpin HUD", vi = "Bỏ ghim HUD" },
	["quest.btn.abandon"] = { en = "Abandon", vi = "Hủy nhiệm vụ" },

	-- Chi tiết & luật
	["quest.section.objectives"] = { en = "Objectives", vi = "Mục tiêu" },
	["quest.section.rewards"] = { en = "Rewards", vi = "Phần thưởng" },
	["quest.section.overflow"] = { en = "Overflow → Mailbox", vi = "Đầy balo → Hòm nhận đồ" },
	["quest.rule.turn_in"] = { en = "Turn in at Base Quest Board", vi = "Trả tại Bảng Nhiệm Vụ căn cứ" },
	["quest.rule.d074"] = {
		en = "If you die with an NPC-issued quest item, reclaim it for free at the Base Quest Board.",
		vi = "Chết khi mang đồ nhiệm vụ NPC giao thì ra Bảng Nhiệm Vụ nhận lại miễn phí.",
	},
	["quest.rule.reset_death"] = {
		en = "Progress resets if you die before turning in.",
		vi = "Chết trước khi trả sẽ đặt lại tiến độ về 0.",
	},
	["quest.rule.daily_reset"] = { en = "Resets 00:00 UTC daily", vi = "Làm mới 00:00 UTC hằng ngày" },
	["quest.rule.weekly_reset"] = { en = "Resets Mon 00:00 UTC weekly", vi = "Làm mới Thứ Hai 00:00 UTC" },
	["quest.empty.list"] = { en = "No quests in this section yet.", vi = "Chưa có nhiệm vụ nào ở mục này." },
	["quest.empty.bench"] = {
		en = "Start Lv.3 workbench missions from the Upgrade screen in your room.",
		vi = "Nhận nhiệm vụ mở bàn cấp 3 tại màn Nâng bàn trong phòng riêng.",
	},
	["quest.bench.progress"] = {
		en = "Craft or salvage 3 different Lv.2 recipes ({done}/{total})",
		vi = "Chế hoặc tháo 3 công thức khác nhau mở ở cấp 2 ({done}/{total})",
	},

	-- Nhãn thưởng
	["quest.reward.cash"] = { en = "{amount} Cash", vi = "{amount} tiền" },
	["quest.reward.xp"] = { en = "+{amount} XP", vi = "+{amount} XP" },
	["quest.reward.standing"] = { en = "{npc} → {level}", vi = "{npc} → {level}" },
	["quest.reward.unlock"] = { en = "Unlock: {name}", vi = "Mở khóa: {name}" },
	["quest.unlock.traders_and_repeatables"] = {
		en = "Trader & Daily/Weekly Quests",
		vi = "Nhiệm vụ thương nhân & Ngày/Tuần",
	},

	-- Toast / thông báo
	["quest.toast.accepted"] = { en = "Quest Accepted · {title}", vi = "Đã nhận nhiệm vụ · {title}" },
	["quest.toast.progress"] = {
		en = "Quest Updated · {title} ({count}/{target})",
		vi = "Cập nhật nhiệm vụ · {title} ({count}/{target})",
	},
	["quest.toast.ready"] = { en = "Quest Ready · {title}", vi = "Sẵn sàng trả · {title}" },
	["quest.toast.claimed"] = { en = "Quest Completed · {title}", vi = "Hoàn thành · {title}" },
	["quest.toast.reclaimed"] = {
		en = "Quest item reclaimed · {title}",
		vi = "Đã nhận lại đồ nhiệm vụ · {title}",
	},
	["quest.toast.reset"] = {
		en = "Progress reset on death · {title}",
		vi = "Chết, đặt lại tiến độ · {title}",
	},
	["quest.toast.abandoned"] = { en = "Quest abandoned · {title}", vi = "Đã hủy nhiệm vụ · {title}" },

	-- Nội dung 4 nhiệm vụ khởi đầu
	["quest.q_start_01.title"] = { en = "First Kit", vi = "Bộ đồ đầu tiên" },
	["quest.q_start_01.desc"] = {
		en = "Talk to the Starter NPC nearby and claim your free starter kit.",
		vi = "Gặp NPC Khởi đầu ngay cạnh để nhận bộ đồ khởi đầu miễn phí.",
	},
	["quest.q_start_01.obj1"] = { en = "Claim the starter kit", vi = "Nhận gói khởi đầu" },

	["quest.q_start_02.title"] = { en = "First Run", vi = "Chuyến đi đầu tiên" },
	["quest.q_start_02.desc"] = {
		en = "Head to the car park, enter a raid, and extract alive.",
		vi = "Ra bãi xe vào trận và rút lui an toàn một lần.",
	},
	["quest.q_start_02.obj1"] = { en = "Extract safely from a raid", vi = "Rút an toàn khỏi trận" },

	["quest.q_start_03.title"] = { en = "Pack & Stash", vi = "Nhặt đồ và cất kho" },
	["quest.q_start_03.desc"] = {
		en = "Extract with 2 materials found in raid, then stash an item in your room chest.",
		vi = "Thu thập 2 vật liệu trong trận mang về, sau đó cất 1 món vào rương kho trong phòng.",
	},
	["quest.q_start_03.obj1"] = {
		en = "Extract with materials looted in raid",
		vi = "Thu thập vật liệu trong trận mang về",
	},
	["quest.q_start_03.obj2"] = {
		en = "Store an item in your room chest",
		vi = "Cất đồ vào rương kho phòng riêng",
	},

	["quest.q_start_04.title"] = { en = "Trade Basics", vi = "Làm quen giao dịch" },
	["quest.q_start_04.desc"] = {
		en = "Sell an item to the Buyer NPC and hand in 2 Scrap Metal at the Quest Board.",
		vi = "Bán 1 món cho NPC thu mua và nộp 2 Sắt vụn tại Bảng Nhiệm Vụ.",
	},
	["quest.q_start_04.obj1"] = { en = "Sell an item to the Buyer NPC", vi = "Bán đồ cho NPC thu mua" },
	["quest.q_start_04.obj2"] = {
		en = "Deliver Scrap Metal (bag or chest)",
		vi = "Nộp Sắt vụn (từ balo hoặc rương)",
	},

	-- Nội dung 5 nhiệm vụ mẫu
	["quest.q_sample_weapons_rep.title"] = { en = "Range & Field Test", vi = "Thử súng thực chiến" },
	["quest.q_sample_weapons_rep.desc"] = {
		en = "Defeat 3 enemies in raid to raise Weapons Trader standing to Familiar (Lv.2).",
		vi = "Hạ 3 kẻ địch trong trận để nâng quan hệ Quầy Vũ Khí lên Quen thuộc (Mức 2).",
	},
	["quest.q_sample_weapons_rep.obj1"] = { en = "Defeat enemies in raid", vi = "Hạ kẻ địch trong trận" },

	["quest.q_sample_zone.title"] = { en = "Marlow Recon", vi = "Trinh sát Hồ Marlow" },
	["quest.q_sample_zone.desc"] = {
		en = "Reach the marked quest zone on the map and extract alive. Progress resets on death.",
		vi = "Đi vào khu nhiệm vụ đánh dấu trên bản đồ rồi rút an toàn. Chết sẽ mất tiến độ.",
	},
	["quest.q_sample_zone.obj1"] = {
		en = "Stay in the marked zone for 3 seconds",
		vi = "Đứng trong vùng đánh dấu 3 giây",
	},
	["quest.q_sample_zone.obj2"] = { en = "Extract safely from the raid", vi = "Rút an toàn khỏi trận" },

	["quest.place"] = { en = "Place beacon", vi = "Đặt thiết bị" },
	["quest.hold"] = { en = "Hold to place beacon", vi = "Giữ để đặt thiết bị" },
	["quest.q_sample_qitem.title"] = { en = "Signal Beacon", vi = "Đặt thiết bị tín hiệu" },
	["quest.q_sample_qitem.desc"] = {
		en = "Carry the issued Signal Beacon into the marked quest zone. Reclaim it at Base if lost.",
		vi = "Mang Thiết bị phát tín hiệu NPC giao tới khu nhiệm vụ. Mất khi chết có thể nhận lại ở căn cứ.",
	},
	["quest.q_sample_qitem.obj1"] = {
		en = "Hold interact in the marked zone for 4 seconds",
		vi = "Giữ tương tác 4 giây trong vùng đánh dấu",
	},

	["quest.q_daily_loot.title"] = { en = "Daily Scavenger", vi = "Thu gom hằng ngày" },
	["quest.q_daily_loot.desc"] = {
		en = "Extract with 3 materials looted during raids. Resets daily at 00:00 UTC.",
		vi = "Thu thập 3 vật liệu trong trận mang về. Làm mới lúc 00:00 UTC mỗi ngày.",
	},
	["quest.q_daily_loot.obj1"] = {
		en = "Extract with materials looted in raid",
		vi = "Thu thập vật liệu trong trận mang về",
	},

	["quest.q_weekly_combat.title"] = { en = "Weekly Patrol", vi = "Tuần tra hằng tuần" },
	["quest.q_weekly_combat.desc"] = {
		en = "Defeat 10 enemies and complete 2 safe extractions. Resets Monday 00:00 UTC.",
		vi = "Hạ 10 kẻ địch và rút an toàn 2 trận. Làm mới vào Thứ Hai 00:00 UTC.",
	},
	["quest.q_weekly_combat.obj1"] = { en = "Defeat enemies in raid", vi = "Hạ kẻ địch trong trận" },
	["quest.q_weekly_combat.obj2"] = { en = "Extract safely from raids", vi = "Rút an toàn khỏi trận" },
}

return strings

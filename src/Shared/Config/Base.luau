--!strict
-- Căn cứ khối xám (phiếu docs/demos/GD2.1-can-cu-khoi-xam.md; D-012, D-018, D-027, D-089). Cách dùng: docs/places.md.
-- TẠM (GĐ2): mọi vị trí và kích thước là thông số chỉnh khi chơi thử. Bảng này chỉ dùng cho bản dựng khối xám
-- (BaseMapService): các hệ khác tìm chỗ qua tag (Contracts/BaseMarkers, docs/base-map.md). Sảnh thật do Tuán dựng
-- (folder Workspace.BaseMap) thì các tọa độ ở đây không còn dùng; range.headHeight, checkEvery, spawnSpread,
-- respawnDelay vẫn dùng.
-- Toạ độ x, z theo stud. Bãi xe ở phía z dương, đi vào căn cứ là đi về phía z âm.
--
-- Thiết kế chỉ định (D-018, mục 10 Bản thiết kế hợp nhất): các khu xếp theo vòng đi sau mỗi trận: bãi xe, NPC linh
-- tinh ở giữa khu thương nhân, thang máy lên phòng riêng, rồi quay lại bãi xe; khu nhiệm vụ sát lối đi này; quán
-- rượu và khu tập bắn ở vòng ngoài. Khu y tế có NPC bán đồ y tế và NPC chữa trị đứng chung. Vị trí cụ thể của từng
-- khu (khu y tế, khu nhiệm vụ đặt ở cạnh nào của vòng) là đề xuất của Claude, Tuán xem trên sơ đồ nhìn từ trên xuống.

local BaseMarkers = require("../Contracts/BaseMarkers")

export type Point = { x: number, z: number }
export type Size = { x: number, z: number }

-- Một NPC khối xám có tên (chưa có chức năng ở GĐ2, trừ NPC nhiệm vụ khởi đầu của luồng phòng riêng).
-- `tag`: tag CollectionService cho luồng khác gắn chức năng (tên tag ở Contracts/BaseMarkers).
export type Npc = { id: string, nameKey: string, at: Point, tag: string? }

-- Một khu: mặt sàn xám nhạt hơn sàn chung, có biển tên. Mỗi khu có đúng một trong ba cách đặt:
--   `stop`: điểm dừng trên vòng đi sau trận theo thứ tự của D-018 (1 bãi xe, 2 khu thương nhân, 3 thang máy);
--   `byPath`: nằm sát lối đi của vòng (khu nhiệm vụ theo D-018; khu y tế là đề xuất của Claude);
--   `outer`: ở vòng ngoài, đi tới bằng lối rẽ (D-018).
-- `walls`: các cạnh có tường ("n" phía z âm, "s" phía z dương, "e" x dương, "w" x âm).
export type Zone = {
	id: string,
	nameKey: string,
	center: Point,
	size: Size,
	stop: number?,
	byPath: boolean?,
	outer: boolean?,
	walls: { string }?,
	npcs: { Npc },
}

-- Một đoạn lối đi: hình chữ nhật từ `from` tới `to` (hai đầu cùng x hoặc cùng z), rộng `width`.
export type Path = { from: Point, to: Point, width: number }

local Base = {
	-- Sàn chung và tường bao quanh (người chơi không đi ra ngoài sàn).
	floor = { center = { x = 0, z = -30 } :: Point, size = { x = 220, z = 240 } :: Size },
	edgeWallHeight = 12,
	zoneWallHeight = 10,
	-- Khối NPC: cỡ người (Roblox R15 cao khoảng 5 stud).
	npcSize = { x = 2.5, y = 5, z = 1.5 },
	-- Biển tên của khu treo cao hơn sàn bao nhiêu stud.
	zoneLabelHeight = 11,

	-- Vòng đi sau trận: hình chữ nhật tâm (0, 0), bãi xe ở cạnh z dương.
	-- Đi bộ 12 stud/giây (Config/Movement.walkSpeed): một vòng 400 stud khoảng 33 giây, chạy nhanh khoảng 20 giây.
	loop = { halfX = 55, halfZ = 45, width = 12 },
	-- Lối rẽ từ vòng ra hai khu ở vòng ngoài.
	spurs = {
		{ from = { x = -40, z = -51 }, to = { x = -40, z = -86 }, width = 8 }, -- quán rượu
		{ from = { x = 40, z = -51 }, to = { x = 40, z = -81 }, width = 8 }, -- khu tập bắn
	} :: { Path },

	zones = {
		{
			id = "carpark",
			nameKey = "base.zone.carpark",
			center = { x = 0, z = 64 },
			size = { x = 64, z = 24 },
			stop = 1,
			npcs = {},
		},
		{
			id = "traders",
			nameKey = "base.zone.traders",
			center = { x = 55, z = 0 },
			size = { x = 40, z = 44 },
			stop = 2,
			-- Sáu thương nhân (D-012, D-039): NPC linh tinh đứng giữa khu (D-018). NPC đồ y tế đứng ở khu y tế.
			-- NPC sự kiện tách khỏi sáu thương nhân (D-018), đứng cùng khu.
			npcs = {
				{ id = "misc", nameKey = "npc.misc", at = { x = 55, z = 0 } },
				{ id = "weapons", nameKey = "npc.weapons", at = { x = 70, z = -14 } },
				{ id = "gear", nameKey = "npc.gear", at = { x = 70, z = 0 } },
				{ id = "supplies", nameKey = "npc.supplies", at = { x = 70, z = 14 } },
				{ id = "materials", nameKey = "npc.materials", at = { x = 40, z = -14 } },
				{ id = "buyer", nameKey = "npc.buyer", at = { x = 40, z = 0 } },
				{ id = "event", nameKey = "npc.event", at = { x = 40, z = 14 } },
			},
		},
		{
			id = "quests",
			nameKey = "base.zone.quests",
			center = { x = 0, z = -62 },
			size = { x = 40, z = 20 },
			byPath = true,
			-- Khu nhiệm vụ sát lối đi (D-018). Người mới hiện lần đầu cạnh NPC nhiệm vụ khởi đầu (D-018).
			npcs = {
				{
					id = "starter",
					nameKey = "npc.starter",
					at = { x = -8, z = -68 },
					tag = BaseMarkers.Tags.StarterNpc,
				},
				{
					id = "quest_board",
					nameKey = "npc.quest_board",
					at = { x = 8, z = -68 },
				},
			},
		},
		{
			id = "elevator",
			nameKey = "base.zone.elevator",
			center = { x = -70, z = -45 },
			size = { x = 18, z = 18 },
			stop = 3,
			npcs = {},
		},
		{
			id = "medical",
			nameKey = "base.zone.medical",
			center = { x = -74, z = 0 },
			size = { x = 24, z = 36 },
			byPath = true,
			-- NPC bán đồ y tế và NPC chữa trị đứng chung (D-018).
			npcs = {
				{ id = "medic_trader", nameKey = "npc.medic_trader", at = { x = -80, z = -8 } },
				{ id = "healer", nameKey = "npc.healer", at = { x = -80, z = 8 } },
			},
		},
		{
			id = "tavern",
			nameKey = "base.zone.tavern",
			center = { x = -50, z = -101 },
			size = { x = 40, z = 30 },
			outer = true,
			walls = { "n", "e", "w" },
			-- Chủ quán rượu giải thích cách giao dịch và phí, không bán hàng (D-018). Bàn trao đổi là GĐ4.6.
			npcs = {
				{ id = "tavern_keeper", nameKey = "npc.tavern_keeper", at = { x = -50, z = -111 } },
				{ id = "trade_table", nameKey = "npc.trade_table", at = { x = -50, z = -98 } },
			},
		},
		{
			id = "range",
			nameKey = "base.zone.range",
			center = { x = 45, z = -111 },
			size = { x = 40, z = 60 },
			outer = true,
			walls = { "n", "e", "w" },
			npcs = {},
		},
	} :: { Zone },

	-- Xe ở bãi xe thay cổng tạm của GĐ0: bấm là vào trận một mình (bảng điều khiển ở bãi xe là GĐ3.2).
	car = {
		at = { x = 0, z = 70 } :: Point,
		size = { x = 14, y = 6, z = 7 },
		promptDistance = 10, -- stud, khoảng bấm được (Config/Places.gate cho phần server kiểm)
	},

	-- Thang máy lên phòng riêng (luồng phòng riêng gắn nhắc bấm F vào khối có tag `tag`).
	elevator = {
		at = { x = -82, z = -45 } :: Point,
		size = { x = 6, y = 16, z = 12 },
	},

	-- Khu tập bắn (GĐ2.7, Tuán 22/12): vạch bắn ở cạnh gần lối vào, bia khối xám ở xa.
	range = {
		firingLine = -86, -- z của vạch bắn
		targets = {
			{ x = 35, z = -110 }, -- cách vạch 24 stud
			{ x = 45, z = -122 }, -- 36 stud
			{ x = 55, z = -134 }, -- 48 stud
		} :: { Point },
		targetSize = { x = 3, y = 5, z = 1 },
		headHeight = 1.25, -- stud trên cùng của bia tính là trúng đầu (TẠM, khối xám cỡ người cao 5)
		checkEvery = 0.2, -- giây giữa hai lần server xét người chơi trong hay ngoài khu (TẠM)
	},

	-- Điểm hiện (D-018, D-089): người mới cạnh NPC nhiệm vụ khởi đầu; sau mỗi trận ở bãi xe; vào game lại trong phòng
	-- riêng (điểm hiện do luồng phòng riêng cấp, chưa có thì ở bãi xe). `face`: điểm nhân vật quay mặt về.
	spawns = {
		carpark = { at = { x = 0, z = 54 } :: Point, face = { x = 0, z = 0 } :: Point },
		starter = { at = { x = -8, z = -60 } :: Point, face = { x = -8, z = -68 } :: Point },
		lobby = { at = { x = -66, z = -45 } :: Point, face = { x = -82, z = -45 } :: Point },
	},
	-- Nhiều người cùng hiện một chỗ thì rải trong bán kính này (stud) để không chồng lên nhau.
	spawnSpread = 4,
	-- Giây chờ trước khi sinh lại nhân vật nếu nhân vật chết ở căn cứ (ví dụ bấm Reset của Roblox).
	respawnDelay = 3,
}

return Base

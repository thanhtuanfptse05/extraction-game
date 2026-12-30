--!strict
-- Bảng chuỗi duy nhất của game. Mỗi khóa có tiếng Anh (en, ngôn ngữ gốc) và tiếng Việt (vi).
-- Ngôn ngữ khác do Roblox dịch tự động từ file CSV (xem docs/localization.md).
--
-- Quy ước:
--   * Khóa: khu_vuc.ten_ngan, chữ thường, snake_case (ví dụ "hud.ammo", "loot.take_all").
--   * Tham số có tên trong ngoặc nhọn: "{count}". en và vi phải có cùng bộ tham số.
--   * Không ghép câu bằng cách nối chuỗi trong code.
--   * Giữ theo thứ tự bảng chữ cái của khóa.

export type Entry = {
	en: string,
	vi: string,
	-- Gợi ý cho người dịch: chữ hiện ở đâu, dài tối đa bao nhiêu.
	context: string?,
}

local Strings: { [string]: Entry } = {
	["action.cancelled"] = {
		en = "Cancelled",
		vi = "Đã hủy",
		context = "Báo ngắn giữa mép trên sau khi bấm nút hủy hay phím X lúc đang dùng đồ, lục đồ, thay đạn",
	},
	["action.searching"] = {
		en = "Searching",
		vi = "Đang lục",
		context = "Thanh tiến trình dưới tâm ngắm khi đang mở rương hay xác",
	},
	["action.seconds_left"] = {
		en = "{seconds} s",
		vi = "{seconds} s",
		context = "Số giây còn lại trên thanh tiến trình",
	},
	["arrange.done"] = {
		en = "Done",
		vi = "Xong",
		context = "Nút thoát chế độ sắp xếp phòng (phím B)",
	},
	["arrange.grid_note"] = {
		en = "Grid {w} × {d} (room level {level}). Upgrading the room makes the grid bigger.",
		vi = "Lưới {w} × {d} ô (bậc phòng {level}). Nâng cấp phòng thì lưới rộng hơn.",
		context = "Ghi chú dưới bảng sắp xếp phòng",
	},
	["arrange.hint_done"] = {
		en = "done",
		vi = "xong",
		context = "Gợi ý dưới lưới sắp xếp phòng, cạnh ô phím B",
	},
	["arrange.hint_drag"] = {
		en = "move",
		vi = "dời",
		context = "Gợi ý dưới lưới sắp xếp phòng, cạnh ô chữ Kéo",
	},
	["arrange.hint_rotate"] = {
		en = "rotate 90°",
		vi = "xoay 90 độ",
		context = "Gợi ý dưới lưới sắp xếp phòng, cạnh ô phím R",
	},
	["arrange.hint_select"] = {
		en = "select",
		vi = "chọn món",
		context = "Gợi ý dưới lưới sắp xếp phòng, cạnh ô chữ Bấm",
	},
	["arrange.key_click"] = {
		en = "Click",
		vi = "Bấm",
		context = "Chữ trong ô phím dưới lưới sắp xếp phòng: bấm chuột",
	},
	["arrange.key_drag"] = {
		en = "Drag",
		vi = "Kéo",
		context = "Chữ trong ô phím dưới lưới sắp xếp phòng: kéo chuột",
	},
	["arrange.info"] = {
		en = "Takes {w} × {d} cells",
		vi = "Chiếm {w} × {d} ô",
		context = "Bảng sắp xếp phòng: số ô lưới món đang chọn chiếm",
	},
	["arrange.info_chest"] = {
		en = "Takes {w} × {d} cells · holds {cells} items",
		vi = "Chiếm {w} × {d} ô · {cells} ô đồ",
		context = "Bảng sắp xếp phòng: rương đang chọn",
	},
	["arrange.pick"] = {
		en = "Pick something to move",
		vi = "Chọn một món để dời",
		context = "Bảng sắp xếp phòng khi chưa chọn món",
	},
	["arrange.rotate"] = {
		en = "Rotate",
		vi = "Xoay",
		context = "Nút xoay món đang chọn 90 độ (phím R)",
	},
	["arrange.title"] = {
		en = "Arrange room",
		vi = "Sắp xếp phòng",
		context = "Tiêu đề chế độ sắp xếp phòng riêng; cũng là nút mở chế độ này (phím B)",
	},
	["attach.barrel.long"] = {
		en = "Long barrel",
		vi = "Nòng dài",
		context = "Tên loại nòng súng",
	},
	["attach.barrel.medium"] = {
		en = "Medium barrel",
		vi = "Nòng vừa",
		context = "Tên loại nòng súng",
	},
	["attach.barrel.short"] = {
		en = "Short barrel",
		vi = "Nòng ngắn",
		context = "Tên loại nòng súng",
	},
	["attach.magazine.coupled"] = {
		en = "Coupled mags, {count} rounds",
		vi = "Hai băng kẹp đôi, {count} viên",
		context = "Tên loại băng đạn, {count} là số viên",
	},
	["attach.magazine.drum"] = {
		en = "Drum, {count} rounds",
		vi = "Băng trống, {count} viên",
		context = "Tên loại băng đạn, {count} là số viên",
	},
	["attach.magazine.long"] = {
		en = "Extended mag, {count} rounds",
		vi = "Băng dài, {count} viên",
		context = "Tên loại băng đạn, {count} là số viên",
	},
	["attach.magazine.short"] = {
		en = "Short mag, {count} rounds",
		vi = "Băng ngắn, {count} viên",
		context = "Tên loại băng đạn, {count} là số viên",
	},
	["attach.magazine.small"] = {
		en = "Small mag, {count} rounds",
		vi = "Băng rời nhỏ, {count} viên",
		context = "Tên loại băng đạn, {count} là số viên",
	},
	["attach.magazine.tube"] = {
		en = "Extended tube, {count} rounds",
		vi = "Ống đạn nối dài, {count} viên",
		context = "Tên loại băng đạn, {count} là số viên",
	},
	["attach.muzzle.brake"] = {
		en = "Muzzle brake",
		vi = "Hãm giật",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.breacher"] = {
		en = "Breacher",
		vi = "Răng cưa",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.choke"] = {
		en = "Choke",
		vi = "Ống siết",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.compensator"] = {
		en = "Compensator",
		vi = "Bù giật",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.duckbill"] = {
		en = "Duckbill",
		vi = "Mỏ vịt",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.extension"] = {
		en = "Barrel extension",
		vi = "Nòng nối dài",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.flash_hider"] = {
		en = "Flash hider",
		vi = "Chụp lửa",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.perforated"] = {
		en = "Perforated tube",
		vi = "Ống đục lỗ",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.slotted"] = {
		en = "Slotted tube",
		vi = "Ống xẻ khe",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.muzzle.suppressor"] = {
		en = "Suppressor",
		vi = "Giảm thanh",
		context = "Tên món gắn đầu nòng súng",
	},
	["attach.sight.box_dot"] = {
		en = "Box red dot",
		vi = "Chấm đỏ hộp",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.holographic"] = {
		en = "Holographic",
		vi = "Holographic",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.long_scope"] = {
		en = "Long scope",
		vi = "Ống dài",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.open_reflex"] = {
		en = "Open reflex",
		vi = "Kính phản xạ hở",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.prism"] = {
		en = "Prism sight",
		vi = "Lăng kính",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.prism_4x"] = {
		en = "4x prism scope",
		vi = "Lăng kính 4x",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.pso"] = {
		en = "PSO",
		vi = "PSO",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.short_scope"] = {
		en = "Short scope",
		vi = "Ống ngắn",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.small_dot"] = {
		en = "Small red dot",
		vi = "Chấm đỏ nhỏ",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.tube_dot"] = {
		en = "Tube red dot",
		vi = "Chấm đỏ ống ngắn",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.sight.two_stage"] = {
		en = "Two-stage scope",
		vi = "Kính hai nấc",
		context = "Tên kính ngắm lắp trên súng",
	},
	["attach.stock.aluminium"] = {
		en = "Folding aluminium stock",
		vi = "Báng nhôm gập",
		context = "Tên loại báng súng",
	},
	["attach.stock.boot"] = {
		en = "Boot stock",
		vi = "Báng ủng",
		context = "Tên loại báng súng",
	},
	["attach.stock.cheek_rest"] = {
		en = "Cheek rest stock",
		vi = "Báng yên áp má",
		context = "Tên loại báng súng",
	},
	["attach.stock.compact"] = {
		en = "Compact stock",
		vi = "Báng ngắn",
		context = "Tên loại báng súng",
	},
	["attach.stock.end_cap"] = {
		en = "End cap",
		vi = "Nắp đuôi",
		context = "Tên loại báng súng",
	},
	["attach.stock.fixed"] = {
		en = "Fixed stock",
		vi = "Báng cố định",
		context = "Tên loại báng súng",
	},
	["attach.stock.folding"] = {
		en = "Folding stock",
		vi = "Báng gập",
		context = "Tên loại báng súng",
	},
	["attach.stock.grip_only"] = {
		en = "Grip only",
		vi = "Tay cầm ngắn",
		context = "Tên loại báng súng",
	},
	["attach.stock.light_tube"] = {
		en = "Light tube stock",
		vi = "Báng ống nhẹ",
		context = "Tên loại báng súng",
	},
	["attach.stock.mesh_pad"] = {
		en = "Mesh pad stock",
		vi = "Báng đệm lưới",
		context = "Tên loại báng súng",
	},
	["attach.stock.none"] = {
		en = "No stock",
		vi = "Không báng",
		context = "Tên loại báng súng",
	},
	["attach.stock.pistol_folding"] = {
		en = "Folding pistol stock",
		vi = "Báng gập súng lục",
		context = "Tên loại báng súng",
	},
	["attach.stock.polymer"] = {
		en = "Polymer stock",
		vi = "Báng nhựa",
		context = "Tên loại báng súng",
	},
	["attach.stock.skeleton"] = {
		en = "Skeleton stock",
		vi = "Báng khung",
		context = "Tên loại báng súng",
	},
	["attach.stock.sliding"] = {
		en = "Sliding stock",
		vi = "Báng rút",
		context = "Tên loại báng súng",
	},
	["attach.stock.thick_pad"] = {
		en = "Thick butt pad",
		vi = "Đế dày",
		context = "Tên loại báng súng",
	},
	["attach.stock.twin_rod"] = {
		en = "Twin-rod stock",
		vi = "Báng hai thanh",
		context = "Tên loại báng súng",
	},
	["attach.stock.wood"] = {
		en = "Wooden stock",
		vi = "Báng gỗ",
		context = "Tên loại báng súng",
	},
	["bag.action.drop"] = {
		en = "Drop",
		vi = "Vứt",
		context = "Nút ở bảng thông tin món; nút đỏ",
	},
	["bag.action.equip"] = {
		en = "Equip",
		vi = "Trang bị",
		context = "Nút ở bảng thông tin: đưa súng, dao lên ô trang bị",
	},
	["bag.action.split"] = {
		en = "Split",
		vi = "Tách",
		context = "Nút ở bảng thông tin: mở bảng tách chồng",
	},
	["bag.action.take"] = {
		en = "Take",
		vi = "Lấy",
		context = "Nút ở bảng thông tin khi món nằm trong vật đang lục; phím F hiện riêng cạnh chữ",
	},
	["bag.action.trash"] = {
		en = "Delete",
		vi = "Xóa",
		context = "Nút xóa hẳn món ở căn cứ (thùng rác)",
	},
	["bag.action.unequip"] = {
		en = "Unequip",
		vi = "Cởi ra",
		context = "Nút ở bảng thông tin: đưa món đang mặc về balo",
	},
	["bag.action.use"] = {
		en = "Use",
		vi = "Dùng",
		context = "Nút ở bảng thông tin: dùng đồ y tế, đồ ăn uống, đồ sửa giáp",
	},
	["bag.action.wear"] = {
		en = "Wear",
		vi = "Mặc",
		context = "Nút ở bảng thông tin: mặc giáp, mũ, đeo balo",
	},
	["bag.drop_chest_note"] = {
		en = "Disappears once emptied.",
		vi = "Biến mất khi đã lấy hết.",
		context = "Dưới lưới đồ của rương đồ rơi",
	},
	["bag.drop_zone_note"] = {
		en = "Dropped items gather into one chest where you stand. Anyone nearby who opens their backpack can see it.",
		vi = "Đồ vứt ra gom thành một rương ở chỗ bạn đứng. Ai mở balo ở gần cũng thấy.",
		context = "Chữ nhỏ dưới tiêu đề chỗ vứt; xuống dòng được",
	},
	["bag.drop_zone_title"] = {
		en = "Drag items here to drop them",
		vi = "Kéo đồ vào đây để vứt",
		context = "Giữa bảng phải khi không mở vật chứa nào",
	},
	["bag.full_banner"] = {
		en = "Backpack full · {count} items not taken",
		vi = "Balo hết ô · {count} món chưa lấy",
		context = "Dải báo trên bảng vật chứa khi balo không còn chỗ",
	},
	["bag.hint.move"] = {
		en = "move items",
		vi = "chuyển đồ",
		context = "Dòng phím góc dưới trái, sau ô phím Kéo",
	},
	["bag.hint.quick_move"] = {
		en = "quick move",
		vi = "chuyển nhanh",
		context = "Dòng phím góc dưới trái, sau ô phím Nhấp đúp",
	},
	["bag.hint.split"] = {
		en = "split a stack",
		vi = "tách chồng",
		context = "Dòng phím góc dưới trái, sau ô phím Ctrl + Kéo",
	},
	["bag.hint.use_pouch"] = {
		en = "use pouch item",
		vi = "dùng món trong ngăn",
		context = "Dòng phím dưới màn túi đồ, sau hai ô phím 4 … 0",
	},
	["bag.key.ctrl"] = {
		en = "Ctrl",
		vi = "Ctrl",
		context = "Tên phím trong ô phím",
	},
	["bag.key.double_click"] = {
		en = "Double-click",
		vi = "Nhấp đúp",
		context = "Thao tác chuột trong ô phím",
	},
	["bag.key.drag"] = {
		en = "Drag",
		vi = "Kéo",
		context = "Thao tác chuột trong ô phím",
	},
	["bag.kind_on"] = {
		en = "{kind} · on {place}",
		vi = "{kind} · trên {place}",
		context = "Dòng dưới tên món khi món nằm trong vật đang lục; {place} là tên vật chứa",
	},
	["bag.locked_note"] = {
		en = "Starter or quest item: can't be sold or traded.",
		vi = "Đồ khởi đầu hoặc đồ nhiệm vụ: không bán, không trao đổi.",
		context = "Bảng thông tin món có mác khóa vàng",
	},
	["bag.looted_note"] = {
		en = "All taken. A searched container doesn't refill.",
		vi = "Đã lấy hết. Vật chứa đã lục xong không ra đồ mới.",
		context = "Dưới lưới đồ của vật chứa đã trống",
	},
	["bag.max_new"] = {
		en = "{value} (new: {max})",
		vi = "{value} (mới: {max})",
		context = "Dòng độ bền tối đa: hiện tại và lúc còn mới",
	},
	["bag.opening"] = {
		en = "Opening…",
		vi = "Đang mở…",
		context = "Cạnh tên vật chứa khi đang chờ mở",
	},
	["bag.picker.scroll_hint"] = {
		en = "Scroll to choose",
		vi = "Lăn chuột để chọn",
		context = "Dưới danh sách chọn vật lục cạnh tâm ngắm (chỉ khi có chuột)",
	},
	["bag.picker.search"] = {
		en = "Search · {name}",
		vi = "Lục · {name}",
		context = "Dòng đang chọn của danh sách chọn vật lục; {name} là tên vật chứa",
	},
	["bag.pouch_plus"] = {
		en = "+{count}",
		vi = "+{count}",
		context = "Chip nhỏ góc dưới phải ô túi đeo ngực: số ngăn dùng nhanh túi thêm vào",
	},
	["bag.pouches_used"] = {
		en = "{used} / {total} pouches",
		vi = "{used} / {total} ngăn",
		context = "Chữ phụ cạnh tiêu đề Túi ngực: số ngăn dùng nhanh đang có đồ / tổng số ngăn",
	},
	["bag.quick_full"] = {
		en = "Quick slots are full",
		vi = "Ngăn dùng nhanh đã đầy",
		context = "Báo ngắn khi nhấp đúp một món dùng được trong balo mà mọi ngăn dùng nhanh đều có đồ; món nằm yên",
	},
	["bag.ratio"] = {
		en = "{value} / {max}",
		vi = "{value} / {max}",
		context = "Số trên số ở bảng thông tin (độ bền, đạn trong băng)",
	},
	["bag.ratio_short"] = {
		en = "{value}/{max}",
		vi = "{value}/{max}",
		context = "Góc dưới phải ô đồ (độ bền, đạn trong băng); chỗ rất chật",
	},
	["bag.reason.backpack_fit"] = {
		en = "Your items don't fit the new number of slots.",
		vi = "Đồ không vừa số ô mới.",
		context = "Lý do nút Cởi ra hay Mặc balo bị khóa",
	},
	["bag.reason.full"] = {
		en = "Backpack full. Drop or use something first.",
		vi = "Balo hết ô. Vứt bớt hoặc dùng món khác trước.",
		context = "Lý do nút Lấy hay Tách bị khóa",
	},
	["bag.reason.quest_trash"] = {
		en = "Quest items can't be deleted.",
		vi = "Đồ nhiệm vụ không xóa được.",
		context = "Lý do nút Xóa bị khóa",
	},
	["bag.reason.rig_fit"] = {
		en = "Not enough free backpack slots for the items in the extra pouches.",
		vi = "Balo không đủ ô trống cho đồ ở các ngăn thừa.",
		context = "Lý do nút Cởi ra hay Mặc túi đeo ngực bị khóa: đồ ở các ngăn dùng nhanh sẽ mất phải sang ô balo trống",
	},
	["bag.receive_all"] = {
		en = "Take all",
		vi = "Nhận hết",
		context = "Nút lấy hết đồ trong hòm nhận đồ",
	},
	["bag.repair.armor"] = {
		en = "Body armor",
		vi = "Giáp thân",
		context = "Tên dòng xem trước sửa giáp khi chưa mặc giáp thân",
	},
	["bag.repair.armor_tier"] = {
		en = "Body armor tier {tier}",
		vi = "Giáp thân cấp {tier}",
		context = "Tên dòng xem trước sửa giáp: món đang mặc",
	},
	["bag.repair.cannot"] = {
		en = "Can't repair",
		vi = "Không sửa được",
		context = "Bên phải dòng xem trước sửa giáp, chữ đỏ",
	},
	["bag.repair.full"] = {
		en = "Full",
		vi = "Còn nguyên",
		context = "Bên phải dòng xem trước sửa giáp khi giáp còn nguyên độ bền",
	},
	["bag.repair.helmet"] = {
		en = "Helmet",
		vi = "Giáp đầu",
		context = "Tên dòng xem trước sửa giáp khi chưa đội giáp đầu",
	},
	["bag.repair.helmet_tier"] = {
		en = "Helmet tier {tier}",
		vi = "Giáp đầu cấp {tier}",
		context = "Tên dòng xem trước sửa giáp: món đang đội",
	},
	["bag.repair.kind_armor"] = {
		en = "Repairs the body armor you wear",
		vi = "Sửa giáp thân đang mặc",
		context = "Dòng dưới tên đồ sửa giáp thân",
	},
	["bag.repair.kind_helmet"] = {
		en = "Repairs the helmet you wear",
		vi = "Sửa giáp đầu đang đội",
		context = "Dòng dưới tên đồ sửa giáp đầu",
	},
	["bag.repair.loss"] = {
		en = "−{value}",
		vi = "−{value}",
		context = "Độ bền tối đa mất đi khi sửa, chữ đỏ",
	},
	["bag.repair.not_worn"] = {
		en = "Not worn",
		vi = "Chưa mặc",
		context = "Bên phải dòng xem trước sửa giáp khi chưa mặc món đúng loại",
	},
	["bag.repair.preview"] = {
		en = "{now} → {after}",
		vi = "{now} → {after}",
		context = "Độ bền hiện tại và sau khi sửa, ví dụ 20 / 60 → 57 / 57",
	},
	["bag.repair.reason.move_to_bag"] = {
		en = "Move it into your backpack to use it.",
		vi = "Chuyển vào balo rồi mới dùng được.",
		context = "Lý do nút Dùng của đồ sửa giáp bị khóa khi món nằm ngoài balo",
	},
	["bag.repair.reason.tier_low"] = {
		en = "A kit {count} or more tiers below the armor can't repair it.",
		vi = "Đồ sửa thấp hơn giáp {count} cấp trở lên thì không sửa được.",
		context = "Lý do nút Dùng của đồ sửa giáp bị khóa",
	},
	["bag.rig"] = {
		en = "Chest rig",
		vi = "Túi ngực",
		context = "Tiêu đề khu túi đeo ngực và các ngăn dùng nhanh ở cột giữa màn túi đồ",
	},
	["bag.rig_kind"] = {
		en = "Chest rig · adds {count} quick slots",
		vi = "Túi đeo ngực · thêm {count} ngăn dùng nhanh",
		context = "Dòng phụ dưới tên túi đeo ngực trong thẻ món",
	},
	["bag.row.durability"] = {
		en = "Durability",
		vi = "Độ bền",
		context = "Tên dòng ở bảng thông tin",
	},
	["bag.row.max_durability"] = {
		en = "Max durability",
		vi = "Độ bền tối đa",
		context = "Tên dòng ở bảng thông tin",
	},
	["bag.row.points"] = {
		en = "Repair points",
		vi = "Điểm sửa",
		context = "Tên dòng ở bảng thông tin đồ sửa giáp: điểm còn lại trên điểm lúc mới",
	},
	["bag.row.pouches"] = {
		en = "Pouches",
		vi = "Số ngăn",
		context = "Dòng trong thẻ món của túi đeo ngực: số ngăn dùng nhanh túi thêm vào",
	},
	["bag.row.rank"] = {
		en = "Rarity",
		vi = "Bậc",
		context = "Tên dòng ở bảng thông tin: bậc quý hiếm 1 đến 7 của đồ y tế, đồ ăn, vật phẩm",
	},
	["bag.row.tier"] = {
		en = "Tier",
		vi = "Cấp",
		context = "Tên dòng ở bảng thông tin: cấp của giáp, đạn, đồ sửa giáp",
	},
	["bag.row.use_time"] = {
		en = "Use time",
		vi = "Thời gian dùng",
		context = "Tên dòng ở bảng thông tin",
	},
	["bag.safe"] = {
		en = "Safe box",
		vi = "Ô an toàn",
		context = "Tiêu đề phần ô an toàn trong túi đồ",
	},
	["bag.safe_note"] = {
		en = "Kept on death · no gear",
		vi = "Chết vẫn giữ · không chứa trang bị",
		context = "Chữ phụ cạnh tiêu đề Ô an toàn; xuống dòng khi dài",
	},
	["bag.seconds"] = {
		en = "{value} s",
		vi = "{value} s",
		context = "Dòng thời gian dùng ở bảng thông tin",
	},
	["bag.split.arrow"] = {
		en = "→",
		vi = "→",
		context = "Mũi tên trong bảng tách chồng",
	},
	["bag.split.cancel"] = {
		en = "Cancel",
		vi = "Hủy",
		context = "Nút trong bảng tách chồng",
	},
	["bag.split.confirm"] = {
		en = "Split",
		vi = "Tách",
		context = "Nút xác nhận trong bảng tách chồng; phím Enter hiện riêng",
	},
	["bag.split.minus"] = {
		en = "−",
		vi = "−",
		context = "Nút giảm số trong bảng tách chồng",
	},
	["bag.split.plus"] = {
		en = "+",
		vi = "+",
		context = "Nút tăng số trong bảng tách chồng",
	},
	["bag.split.title"] = {
		en = "Split",
		vi = "Tách",
		context = "Tiêu đề bảng tách chồng",
	},
	["bag.take_only_note"] = {
		en = "Take only · items can't be stored here",
		vi = "Chỉ lấy ra · không cất vào được",
		context = "Ghi chú dưới hòm nhận đồ",
	},
	["bag.trash.cancel"] = {
		en = "Cancel",
		vi = "Hủy",
		context = "Nút hủy của hộp hỏi lại trước khi xóa",
	},
	["bag.trash.confirm_note"] = {
		en = "Deleted items are gone for good and can't be recovered.",
		vi = "Món bị xóa sẽ mất hẳn, không lấy lại được.",
		context = "Lời nhắc trong hộp hỏi lại trước khi xóa",
	},
	["bag.trash.confirm_title"] = {
		en = "Delete this item?",
		vi = "Xóa món này?",
		context = "Tiêu đề hộp hỏi lại trước khi xóa",
	},
	["bag.trash.title"] = {
		en = "Trash bin",
		vi = "Thùng rác",
		context = "Tiêu đề thùng rác trong màn túi đồ ở căn cứ",
	},
	["bag.trash.zone_note"] = {
		en = "You can't drop items on the ground at the base. Store extras in your storage chest, or delete them here.",
		vi = "Ở căn cứ không vứt đồ ra đất. Đồ thừa thì cất vào rương kho, hoặc xóa ở đây.",
		context = "Ghi chú của thùng rác khi không mở gì",
	},
	["bag.trash.zone_title"] = {
		en = "Drag items here to delete them",
		vi = "Kéo đồ vào đây để xóa hẳn",
		context = "Chữ hướng dẫn của thùng rác",
	},
	["base.arrive.carpark"] = {
		en = "Back at the car park · your gear is still on you, put it in a stash chest to keep it",
		vi = "Về tới bãi xe · đồ vẫn trên người, cất vào rương kho để giữ",
		context = "Short notice when the player appears in the base after extracting from a raid",
	},
	["base.arrive.died"] = {
		en = "You died · get a new starter pack from the starter NPC",
		vi = "Bạn đã chết · nhận gói khởi đầu mới ở NPC khởi đầu",
		context = "Short notice when the player appears in the base after dying in a raid",
	},
	["base.arrive.room"] = {
		en = "Welcome back · you are in your private room",
		vi = "Chào mừng trở lại · bạn đang ở phòng riêng",
		context = "Short notice when the player rejoins the game and appears in their private room",
	},
	["base.car"] = {
		en = "Car",
		vi = "Xe",
		context = "Object text on the key prompt of the car in the base car park (short)",
	},
	["base.enter_raid"] = {
		en = "Enter raid",
		vi = "Vào trận",
		context = "Key prompt on the raid gate in the base (Roblox ProximityPrompt action text, short)",
	},
	["base.raid_failed"] = {
		en = "Couldn't enter the raid. Try again in a moment.",
		vi = "Chưa vào trận được. Thử lại sau giây lát.",
		context = "Short notice when moving from the base to a raid fails; the player stays in the base",
	},
	["base.raid_panel.cancel"] = {
		en = "Cancel",
		vi = "Hủy",
		context = "Button that closes the enter-raid panel",
	},
	["base.raid_panel.note"] = {
		en = "Test build: enter a solo raid. The full panel (map, difficulty, squad) comes in a later phase.",
		vi = "Bản GĐ2: vào trận một mình. Bảng điều khiển đầy đủ (map, độ khó, tổ đội) có ở GĐ3.",
		context = "Line under the title of the enter-raid panel",
	},
	["base.raid_panel.title"] = {
		en = "Enter raid",
		vi = "Vào trận",
		context = "Title of the panel opened at the car in the base",
	},
	["base.range.no_ammo"] = {
		en = "Target practice, no ammo used",
		vi = "Bắn bia không tốn đạn",
		context = "Zone label next to 'Shooting range': shooting here does not use ammo",
	},
	["base.title"] = {
		en = "Base",
		vi = "Căn cứ",
		context = "Zone label at the top left of the screen in the base: the bold part",
	},
	["base.zone.carpark"] = {
		en = "Car park",
		vi = "Bãi xe",
		context = "Zone name sign floating over the base car park",
	},
	["base.zone.elevator"] = {
		en = "Elevator",
		vi = "Thang máy",
		context = "Zone name sign: elevator up to private rooms",
	},
	["base.zone.medical"] = {
		en = "Medical area",
		vi = "Khu y tế",
		context = "Zone name sign in the base",
	},
	["base.zone.quests"] = {
		en = "Quests",
		vi = "Khu nhiệm vụ",
		context = "Zone name sign in the base",
	},
	["base.zone.range"] = {
		en = "Shooting range",
		vi = "Khu tập bắn",
		context = "Zone name sign in the base",
	},
	["base.zone.tavern"] = {
		en = "Tavern",
		vi = "Quán rượu",
		context = "Zone name sign in the base; player trading happens here",
	},
	["base.zone.traders"] = {
		en = "Traders",
		vi = "Khu thương nhân",
		context = "Zone name sign in the base",
	},
	["bed.rate"] = {
		en = "+{value} health per second",
		vi = "+{value} máu mỗi giây",
		context = "Bảng nằm nghỉ trên giường",
	},
	["bed.stand"] = {
		en = "Get up",
		vi = "Dậy",
		context = "Nút đứng dậy khỏi giường (phím F)",
	},
	["bed.title"] = {
		en = "Resting",
		vi = "Nằm nghỉ",
		context = "Tiêu đề bảng khi đang nằm giường hồi máu",
	},
	["common.cancel"] = {
		en = "Cancel",
		vi = "Hủy",
		context = "Nút hủy dùng chung (bộ khung UI)",
	},
	["common.close"] = {
		en = "Close",
		vi = "Đóng",
		context = "Nút đóng bảng (phím Esc)",
	},
	["common.take"] = {
		en = "Take",
		vi = "Lấy",
		context = "Nút lấy dùng chung; phím tắt hiện riêng trong ô nhỏ cạnh chữ",
	},
	["container.crate"] = {
		en = "Wooden crate",
		vi = "Thùng gỗ",
		context = "Tên vật chứa",
	},
	["container.crate_tier1"] = {
		en = "Tier 1 crate",
		vi = "Hòm cấp 1",
		context = "Tên vật chứa: hòm đặt theo cấp trên map, cấp 1 (1 là thấp nhất)",
	},
	["container.crate_tier2"] = {
		en = "Tier 2 crate",
		vi = "Hòm cấp 2",
		context = "Tên vật chứa: hòm đặt theo cấp trên map, cấp 2 (1 là thấp nhất)",
	},
	["container.crate_tier3"] = {
		en = "Tier 3 crate",
		vi = "Hòm cấp 3",
		context = "Tên vật chứa: hòm đặt theo cấp trên map, cấp 3 (1 là thấp nhất)",
	},
	["container.crate_tier4"] = {
		en = "Tier 4 crate",
		vi = "Hòm cấp 4",
		context = "Tên vật chứa: hòm đặt theo cấp trên map, cấp 4 (1 là thấp nhất)",
	},
	["container.drop_chest"] = {
		en = "Dropped items",
		vi = "Rương đồ rơi",
		context = "Tên vật chứa: đồ người chơi vứt ra gom lại một chỗ",
	},
	["container.monster_body"] = {
		en = "Beast carcass",
		vi = "Xác quái",
		context = "Tên vật chứa",
	},
	["container.soldier_body"] = {
		en = "Soldier's body",
		vi = "Xác lính",
		context = "Tên vật chứa",
	},
	["data.load_failed"] = {
		en = "Couldn't load your save data. Please rejoin in a moment. Your items are safe.",
		vi = "Không tải được dữ liệu của bạn. Hãy vào lại sau ít phút. Đồ của bạn vẫn an toàn.",
		context = "Kick message when the player's save cannot be loaded",
	},
	["data.session_taken"] = {
		en = "Your account was opened on another server, so you were disconnected here.",
		vi = "Tài khoản của bạn vừa được mở ở một server khác, nên bị ngắt ở đây.",
		context = "Kick message when the same account joins another server",
	},
	["down.being_saved"] = {
		en = "{name} is reviving you",
		vi = "{name} đang cứu bạn",
		context = "Down panel title (green) while a teammate holds the revive key",
	},
	["down.extract_warn"] = {
		en = "{name} is down. If you extract, {name} dies.",
		vi = "{name} đang gục. Bạn rút thì {name} chết.",
		context = "Toast when standing in the extraction circle while a teammate is down",
	},
	["down.give_up"] = {
		en = "Hold to give up",
		vi = "Giữ để bỏ cuộc",
		context = "Down panel hint next to the key, and label under the phone give-up button",
	},
	["down.giving_up"] = {
		en = "Giving up",
		vi = "Đang bỏ cuộc",
		context = "Red progress bar while the downed player holds the give-up key",
	},
	["down.hold"] = {
		en = "Hold to revive {name}",
		vi = "Giữ để cứu {name}",
		context = "Prompt near the crosshair when standing next to a downed teammate",
	},
	["down.locked"] = {
		en = "Down: no shooting, no items",
		vi = "Đang gục: không bắn, không dùng đồ",
		context = "Small label at the bottom centre while down",
	},
	["down.marker_far"] = {
		en = "{seconds} s · {meters} m",
		vi = "{seconds} s · {meters} m",
		context = "Downed teammate marker at the screen edge: seconds left to revive, distance",
	},
	["down.marker_near"] = {
		en = "{seconds} s",
		vi = "{seconds} s",
		context = "Downed teammate marker on screen: seconds left to revive",
	},
	["down.mate"] = {
		en = "Down · {seconds} s",
		vi = "Gục · {seconds} s",
		context = "Teammate card while that teammate is down",
	},
	["down.release"] = {
		en = "Release to stop",
		vi = "Thả ra để dừng",
		context = "Small line under the revive and give-up progress bars",
	},
	["down.saved"] = {
		en = "{name} revived",
		vi = "Đã cứu {name}",
		context = "Toast after reviving a teammate",
	},
	["down.saving"] = {
		en = "Reviving {name}",
		vi = "Đang cứu {name}",
		context = "Progress bar title while holding the revive key",
	},
	["down.wait"] = {
		en = "{name} has {seconds} s to revive you",
		vi = "{name} còn {seconds} s để cứu bạn",
		context = "Down panel line under the title",
	},
	["down.you"] = {
		en = "You are down",
		vi = "Bạn đã gục",
		context = "Down panel title (red)",
	},
	["elevator.enter"] = {
		en = "Enter",
		vi = "Vào",
		context = "Nút vào phòng của mình ở bảng thang máy",
	},
	["elevator.friend_look"] = {
		en = "Friend · look only",
		vi = "Bạn bè · chỉ xem",
		context = "Dòng phụ dưới tên phòng bạn bè ở bảng thang máy",
	},
	["elevator.friend_sees"] = {
		en = "Friend · already sees your room",
		vi = "Bạn bè · tự thấy phòng bạn",
		context = "Dòng phụ: bạn bè không cần mời",
	},
	["elevator.here"] = {
		en = "You are here",
		vi = "Đang ở đây",
		context = "Bảng thang máy: đang đứng trong phòng này",
	},
	["elevator.invite"] = {
		en = "Invite",
		vi = "Mời",
		context = "Nút mời người chơi vào phòng mình",
	},
	["elevator.invited"] = {
		en = "Invited",
		vi = "Đã mời",
		context = "Dòng phụ: người mình đã mời vào phòng",
	},
	["elevator.invited_you"] = {
		en = "Invited you",
		vi = "Đã mời bạn",
		context = "Dòng phụ dưới tên phòng của người đã mời mình",
	},
	["elevator.lobby"] = {
		en = "Elevator lobby",
		vi = "Sảnh thang máy",
		context = "Dòng ra sảnh ở bảng thang máy",
	},
	["elevator.my_room"] = {
		en = "My room",
		vi = "Phòng của tôi",
		context = "Dòng phòng của chính người chơi ở bảng thang máy",
	},
	["elevator.nobody"] = {
		en = "No one else is in this base",
		vi = "Chưa có ai khác trong căn cứ",
		context = "Bảng thang máy khi chỉ có mình trong căn cứ",
	},
	["elevator.people"] = {
		en = "PLAYERS IN THIS BASE · INVITE TO MY ROOM",
		vi = "NGƯỜI TRONG CĂN CỨ · MỜI VÀO PHÒNG CỦA TÔI",
		context = "Tiêu đề phần mời ở bảng thang máy, chữ in hoa (bản vẽ GĐ2.6 3b)",
	},
	["elevator.rooms"] = {
		en = "ROOMS",
		vi = "PHÒNG",
		context = "Tiêu đề phần danh sách phòng ở bảng thang máy, chữ in hoa (bản vẽ GĐ2.6 3b)",
	},
	["elevator.title"] = {
		en = "Elevator",
		vi = "Thang máy",
		context = "Tiêu đề bảng thang máy lên phòng riêng",
	},
	["elevator.to_lobby"] = {
		en = "To lobby",
		vi = "Ra sảnh",
		context = "Nút ra sảnh thang máy",
	},
	["elevator.uninvite"] = {
		en = "Uninvite",
		vi = "Thôi mời",
		context = "Nút thu lời mời vào phòng",
	},
	["elevator.visit"] = {
		en = "Visit",
		vi = "Vào xem",
		context = "Nút vào xem phòng người khác (chỉ nhìn)",
	},
	["enemy.enemy_monster_basic.name"] = {
		en = "Wild beast",
		vi = "Quái hoang",
		context = "Tên loại địch",
	},
	["enemy.enemy_soldier_basic.name"] = {
		en = "Soldier",
		vi = "Lính",
		context = "Tên loại địch",
	},
	["enemy.enemy_soldier_heavy.name"] = {
		en = "Heavy soldier",
		vi = "Lính giáp nặng",
		context = "Tên loại địch: lính trại lớn, mặc giáp cấp cao",
	},
	["hud.ammo_count"] = {
		en = "×{count}",
		vi = "×{count}",
		context = "Số viên: cạnh cấp đạn trong bảng chọn cấp, cạnh dấu trúng khi gộp nhiều viên chì",
	},
	["hud.ammo_next"] = {
		en = "→",
		vi = "→",
		context = "Mũi tên trước ô cấp đạn sẽ nạp ở lần thay tới (ô vũ khí)",
	},
	["hud.ammo_panel_hint"] = {
		en = "Press {key} again: next tier",
		vi = "Nhấn {key} lần nữa: cấp kế",
		context = "Dòng cuối bảng chọn cấp đạn; {key} là phím đổi cấp đạn",
	},
	["hud.ammo_reserve"] = {
		en = "/ {count}",
		vi = "/ {count}",
		context = "Sau số đạn trong băng: số đạn còn trong balo",
	},
	["hud.ammo_reserve_infinite"] = {
		en = "/ ∞",
		vi = "/ ∞",
		context = "After the rounds in the magazine at the shooting range in the base: reserve ammo is unlimited (shooting there uses no ammo)",
	},
	["hud.ammo_tag_loaded"] = {
		en = "loaded",
		vi = "trong băng",
		context = "Nhãn nhỏ trên dòng cấp đạn đang nằm trong băng súng",
	},
	["hud.ammo_tier"] = {
		en = "Tier {tier}",
		vi = "Cấp {tier}",
		context = "Một dòng trong bảng chọn cấp đạn",
	},
	["hud.ammo_tier_chip"] = {
		en = "Ammo tier",
		vi = "Cấp đạn",
		context = "HUD chip above the weapon bar (PC): label next to the key that switches the ammo tier loaded on the next reload",
	},
	["hud.ammo_type.mg"] = {
		en = "Machine gun ammo",
		vi = "Đạn súng máy",
		context = "Tiêu đề bảng chọn cấp đạn: loại đạn của súng đang cầm",
	},
	["hud.ammo_type.pistol"] = {
		en = "Pistol ammo",
		vi = "Đạn súng lục",
		context = "Tiêu đề bảng chọn cấp đạn: loại đạn của súng đang cầm",
	},
	["hud.ammo_type.rifle"] = {
		en = "Rifle ammo",
		vi = "Đạn súng trường",
		context = "Tiêu đề bảng chọn cấp đạn: loại đạn của súng đang cầm",
	},
	["hud.ammo_type.shotgun"] = {
		en = "Shotgun shells",
		vi = "Đạn súng săn",
		context = "Tiêu đề bảng chọn cấp đạn: loại đạn của súng đang cầm",
	},
	["hud.ammo_type.smg"] = {
		en = "SMG ammo",
		vi = "Đạn tiểu liên",
		context = "Tiêu đề bảng chọn cấp đạn: loại đạn của súng đang cầm",
	},
	["hud.ammo_type.sniper"] = {
		en = "Sniper ammo",
		vi = "Đạn bắn tỉa",
		context = "Tiêu đề bảng chọn cấp đạn: loại đạn của súng đang cầm",
	},
	["hud.drawing"] = {
		en = "Drawing weapon",
		vi = "Đang cầm súng lên",
		context = "Ô vũ khí: trên thanh tiến độ khi vừa đổi sang súng, chưa bắn được",
	},
	["hud.fire_mode.auto"] = {
		en = "Auto",
		vi = "Liên thanh",
		context = "Chế độ bắn: giữ cò là bắn liên tục",
	},
	["hud.fire_mode.both"] = {
		en = "Both barrels",
		vi = "Cả hai nòng",
		context = "Chế độ bắn: một lần bóp cò nổ cả hai nòng súng săn",
	},
	["hud.fire_mode.burst"] = {
		en = "Burst",
		vi = "Loạt",
		context = "Chế độ bắn: mỗi lần bóp cò bắn một loạt vài viên",
	},
	["hud.fire_mode.pump"] = {
		en = "Pump",
		vi = "Bơm tay",
		context = "Chế độ bắn: bơm tay sau mỗi phát, chậm hơn",
	},
	["hud.fire_mode.semi"] = {
		en = "Single",
		vi = "Một phát",
		context = "Chế độ bắn: mỗi lần bóp cò một viên",
	},
	["hud.hungry"] = {
		en = "Hungry · stamina costs double",
		vi = "Đói · thể lực tốn gấp đôi",
		context = "Status tag when the hunger bar is empty",
	},
	["hud.light_draw_gun"] = {
		en = "draw weapon",
		vi = "cầm súng",
		context = "Ô vũ khí khi cầm đèn pin: sau ô phím cầm lại súng",
	},
	["hud.light_empty"] = {
		en = "Empty",
		vi = "Hết",
		context = "Light indicator: the flashlight or headlamp has no durability left and cannot be turned on",
	},
	["hud.light_no_fire"] = {
		en = "Can't shoot while holding a light ·",
		vi = "Không bắn được khi cầm đèn ·",
		context = "Ô vũ khí khi cầm đèn pin thay súng; sau dấu chấm giữa là ô phím và chữ cầm súng",
	},
	["hud.light_off"] = {
		en = "Off",
		vi = "Tắt",
		context = "Light indicator: the flashlight or headlamp is off",
	},
	["hud.light_on"] = {
		en = "On",
		vi = "Bật",
		context = "Light indicator: the flashlight or headlamp is on (gives away your position)",
	},
	["hud.armor_durability"] = {
		en = "{current} / {max}",
		vi = "{current} / {max}",
		context = "Thẻ giáp trên thanh máu: độ bền còn / độ bền tối đa của mũ hoặc giáp đang mặc",
	},
	["hud.no_armor"] = {
		en = "No armor",
		vi = "Không giáp",
		context = "Thẻ giáp trên thanh máu khi không mặc giáp thân",
	},
	["hud.no_helmet"] = {
		en = "No helmet",
		vi = "Không mũ",
		context = "Thẻ giáp trên thanh máu khi không đội mũ",
	},
	["hud.no_weapon"] = {
		en = "Empty hands",
		vi = "Tay không",
		context = "Ô vũ khí khi ô đang chọn không có vũ khí",
	},
	["hud.notice.ammo_chosen"] = {
		en = "Next reload: tier {tier}",
		vi = "Lần thay đạn sau: cấp {tier}",
		context = "Báo ngắn góc trên trái sau khi chọn cấp đạn",
	},
	["hud.notice.ammo_dropped"] = {
		en = "Backpack full: old tier {tier} rounds dropped at your feet",
		vi = "Balo đầy: đạn cấp {tier} cũ rơi xuống chân",
		context = "Báo ngắn: thay sang cấp đạn khác, balo hết chỗ nên đạn cũ rơi thành rương đồ rơi",
	},
	["hud.notice.ammo_no_other"] = {
		en = "No other ammo tier for this gun",
		vi = "Không có cấp đạn khác cho súng này",
		context = "Báo ngắn khi nhấn phím đổi cấp đạn mà chỉ mang một cấp",
	},
	["hud.notice.ammo_returned"] = {
		en = "Tier {tier} rounds from the magazine ({count}) went back to your backpack",
		vi = "Đạn cấp {tier} trong băng ({count} viên) đã về balo",
		context = "Báo ngắn sau khi thay sang cấp đạn khác: đạn cũ trong băng trả về balo",
	},
	["hud.notice.repair_done"] = {
		en = "Repaired +{restored} durability, max −{loss}. Kit: {left} points left",
		vi = "Đã sửa +{restored} độ bền, tối đa −{loss}. Đồ sửa còn {left} điểm",
		context = "Báo ngắn sau khi sửa giáp xong, đồ sửa còn điểm để dùng tiếp",
	},
	["hud.notice.repair_done_used_up"] = {
		en = "Repaired +{restored} durability, max −{loss}. Repair kit used up",
		vi = "Đã sửa +{restored} độ bền, tối đa −{loss}. Đồ sửa đã hết",
		context = "Báo ngắn sau khi sửa giáp xong và đồ sửa hết điểm",
	},
	["hud.notice.repair_full"] = {
		en = "Armor is already at full durability",
		vi = "Giáp còn nguyên độ bền",
		context = "Báo ngắn khi dùng đồ sửa mà giáp chưa mòn",
	},
	["hud.notice.repair_no_armor"] = {
		en = "No body armor on to repair",
		vi = "Không mặc giáp thân để sửa",
		context = "Báo ngắn khi dùng đồ sửa giáp thân mà không mặc giáp thân",
	},
	["hud.notice.repair_no_gain"] = {
		en = "This armor can't be repaired any further",
		vi = "Giáp này không sửa thêm được nữa",
		context = "Báo ngắn khi giáp đã mòn tới mức độ bền tối đa không còn",
	},
	["hud.notice.repair_no_helmet"] = {
		en = "No helmet on to repair",
		vi = "Không đội giáp đầu để sửa",
		context = "Báo ngắn khi dùng đồ sửa giáp đầu mà không đội giáp đầu",
	},
	["hud.notice.repair_tier_low"] = {
		en = "Repair kit tier too low for this armor",
		vi = "Đồ sửa thấp cấp quá so với giáp",
		context = "Báo ngắn khi đồ sửa thấp hơn giáp từ 3 cấp trở lên",
	},
	["hud.reloading"] = {
		en = "Reloading",
		vi = "Đang thay đạn",
		context = "Ô vũ khí góc dưới phải, thay cho tên súng khi đang thay đạn",
	},
	["hud.reloading_left"] = {
		en = "Reloading · {seconds} s",
		vi = "Đang thay đạn · {seconds} s",
		context = "Ô vũ khí: trên thanh thay đạn, số giây còn lại",
	},
	["hud.starving"] = {
		en = "Hungry and thirsty · losing health",
		vi = "Đói và khát · đang mất máu",
		context = "Status tag when both bars are empty",
	},
	["hud.thirsty"] = {
		en = "Thirsty · stamina costs double",
		vi = "Khát · thể lực tốn gấp đôi",
		context = "Status tag when the thirst bar is empty",
	},
	["hud.version"] = {
		en = "Version {version}",
		vi = "Phiên bản {version}",
		context = "Góc dưới phải màn hình, chữ nhỏ",
	},
	["hud.weight_line"] = {
		en = "Weight · {tier}",
		vi = "Trọng lượng · {tier}",
		context = "Bảng trạng thái góc dưới trái; {tier} là tên mức trọng lượng",
	},
	["hud.weight_tier.heavy"] = {
		en = "Heavy",
		vi = "Nặng",
		context = "Mức trọng lượng thứ ba (80% đến 100% sức mang)",
	},
	["hud.weight_tier.light"] = {
		en = "Light",
		vi = "Nhẹ",
		context = "Mức trọng lượng thấp nhất (dưới 50% sức mang)",
	},
	["hud.weight_tier.medium"] = {
		en = "Medium",
		vi = "Trung bình",
		context = "Mức trọng lượng thứ hai (50% đến 80% sức mang)",
	},
	["hud.weight_tier.overloaded"] = {
		en = "Overloaded",
		vi = "Quá tải",
		context = "Mang vượt sức mang tối đa",
	},
	["hud.weight_value"] = {
		en = "{current} / {capacity} kg",
		vi = "{current} / {capacity} kg",
		context = "Trọng lượng đang mang / sức mang tối đa",
	},
	["interact.search"] = {
		en = "Search {name}",
		vi = "Lục {name}",
		context = "Gợi ý phím dưới tâm ngắm; {name} là tên vật chứa",
	},
	["item.ammo_mg_t1.name"] = {
		en = "Machine gun ammo, tier 1",
		vi = "Đạn súng máy cấp 1",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_mg_t3.name"] = {
		en = "Machine gun ammo, tier 3",
		vi = "Đạn súng máy cấp 3",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_mg_t5.name"] = {
		en = "Machine gun ammo, tier 5",
		vi = "Đạn súng máy cấp 5",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_pistol_t1.name"] = {
		en = "Pistol ammo, tier 1",
		vi = "Đạn súng lục cấp 1",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_pistol_t3.name"] = {
		en = "Pistol ammo, tier 3",
		vi = "Đạn súng lục cấp 3",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_pistol_t5.name"] = {
		en = "Pistol ammo, tier 5",
		vi = "Đạn súng lục cấp 5",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_rifle_sample.name"] = {
		en = "Rifle ammo, tier 1",
		vi = "Đạn súng trường cấp 1",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_rifle_t2.name"] = {
		en = "Rifle ammo, tier 2",
		vi = "Đạn súng trường cấp 2",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_rifle_t3.name"] = {
		en = "Rifle ammo, tier 3",
		vi = "Đạn súng trường cấp 3",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_rifle_t4.name"] = {
		en = "Rifle ammo, tier 4",
		vi = "Đạn súng trường cấp 4",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_rifle_t5.name"] = {
		en = "Rifle ammo, tier 5",
		vi = "Đạn súng trường cấp 5",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_rifle_t6.name"] = {
		en = "Rifle ammo, tier 6",
		vi = "Đạn súng trường cấp 6",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_rifle_t7.name"] = {
		en = "Rifle ammo, tier 7",
		vi = "Đạn súng trường cấp 7",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_shotgun_t1.name"] = {
		en = "Shotgun shells, tier 1",
		vi = "Đạn súng săn cấp 1",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_shotgun_t3.name"] = {
		en = "Shotgun shells, tier 3",
		vi = "Đạn súng săn cấp 3",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_shotgun_t5.name"] = {
		en = "Shotgun shells, tier 5",
		vi = "Đạn súng săn cấp 5",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_smg_t1.name"] = {
		en = "SMG ammo, tier 1",
		vi = "Đạn tiểu liên cấp 1",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_smg_t3.name"] = {
		en = "SMG ammo, tier 3",
		vi = "Đạn tiểu liên cấp 3",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_smg_t5.name"] = {
		en = "SMG ammo, tier 5",
		vi = "Đạn tiểu liên cấp 5",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_sniper_t1.name"] = {
		en = "Sniper ammo, tier 1",
		vi = "Đạn bắn tỉa cấp 1",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_sniper_t3.name"] = {
		en = "Sniper ammo, tier 3",
		vi = "Đạn bắn tỉa cấp 3",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.ammo_sniper_t5.name"] = {
		en = "Sniper ammo, tier 5",
		vi = "Đạn bắn tỉa cấp 5",
		context = "Tên đạn: loại đạn và cấp xuyên giáp (D-020)",
	},
	["item.gear_armor_t1.name"] = {
		en = "Body armor, tier 1",
		vi = "Giáp thân cấp 1",
		context = "Tên giáp thân và cấp giáp (D-019)",
	},
	["item.gear_armor_t2.name"] = {
		en = "Body armor, tier 2",
		vi = "Giáp thân cấp 2",
		context = "Tên giáp thân và cấp giáp (D-019)",
	},
	["item.gear_armor_t3.name"] = {
		en = "Body armor, tier 3",
		vi = "Giáp thân cấp 3",
		context = "Tên giáp thân và cấp giáp (D-019)",
	},
	["item.gear_armor_t4.name"] = {
		en = "Body armor, tier 4",
		vi = "Giáp thân cấp 4",
		context = "Tên giáp thân và cấp giáp (D-019)",
	},
	["item.gear_armor_t5.name"] = {
		en = "Body armor, tier 5",
		vi = "Giáp thân cấp 5",
		context = "Tên giáp thân và cấp giáp (D-019)",
	},
	["item.gear_armor_t6.name"] = {
		en = "Body armor, tier 6",
		vi = "Giáp thân cấp 6",
		context = "Tên giáp thân và cấp giáp (D-019)",
	},
	["item.gear_armor_t7.name"] = {
		en = "Body armor, tier 7",
		vi = "Giáp thân cấp 7",
		context = "Tên giáp thân và cấp giáp (D-019)",
	},
	["item.gear_backpack_large.name"] = {
		en = "Large backpack",
		vi = "Balo lớn",
		context = "Tên balo",
	},
	["item.gear_backpack_sample.name"] = {
		en = "Medium backpack",
		vi = "Balo vừa",
		context = "Tên balo",
	},
	["item.gear_backpack_small.name"] = {
		en = "Small backpack",
		vi = "Balo nhỏ",
		context = "Tên balo",
	},
	["item.gear_backpack_xl.name"] = {
		en = "Expedition backpack",
		vi = "Balo rất lớn",
		context = "Tên balo",
	},
	["item.gear_flashlight.name"] = {
		en = "Flashlight",
		vi = "Đèn pin",
		context = "Đèn cầm tay, lấy từ balo ra cầm (D-083)",
	},
	["item.gear_headlamp.name"] = {
		en = "Headlamp cap",
		vi = "Mũ có đèn",
		context = "Mũ đặc biệt có đèn, đội ở ô đội đầu (D-014)",
	},
	["item.gear_helmet_t1.name"] = {
		en = "Helmet, tier 1",
		vi = "Giáp đầu cấp 1",
		context = "Tên giáp đầu và cấp giáp (D-019)",
	},
	["item.gear_helmet_t2.name"] = {
		en = "Helmet, tier 2",
		vi = "Giáp đầu cấp 2",
		context = "Tên giáp đầu và cấp giáp (D-019)",
	},
	["item.gear_helmet_t3.name"] = {
		en = "Helmet, tier 3",
		vi = "Giáp đầu cấp 3",
		context = "Tên giáp đầu và cấp giáp (D-019)",
	},
	["item.gear_helmet_t4.name"] = {
		en = "Helmet, tier 4",
		vi = "Giáp đầu cấp 4",
		context = "Tên giáp đầu và cấp giáp (D-019)",
	},
	["item.gear_helmet_t5.name"] = {
		en = "Helmet, tier 5",
		vi = "Giáp đầu cấp 5",
		context = "Tên giáp đầu và cấp giáp (D-019)",
	},
	["item.gear_helmet_t6.name"] = {
		en = "Helmet, tier 6",
		vi = "Giáp đầu cấp 6",
		context = "Tên giáp đầu và cấp giáp (D-019)",
	},
	["item.gear_helmet_t7.name"] = {
		en = "Helmet, tier 7",
		vi = "Giáp đầu cấp 7",
		context = "Tên giáp đầu và cấp giáp (D-019)",
	},
	["item.gear_repair_armor_t1.name"] = {
		en = "Armor repair kit, tier 1",
		vi = "Đồ sửa giáp thân cấp 1",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_armor_t2.name"] = {
		en = "Armor repair kit, tier 2",
		vi = "Đồ sửa giáp thân cấp 2",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_armor_t3.name"] = {
		en = "Armor repair kit, tier 3",
		vi = "Đồ sửa giáp thân cấp 3",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_armor_t4.name"] = {
		en = "Armor repair kit, tier 4",
		vi = "Đồ sửa giáp thân cấp 4",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_armor_t5.name"] = {
		en = "Armor repair kit, tier 5",
		vi = "Đồ sửa giáp thân cấp 5",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_armor_t6.name"] = {
		en = "Armor repair kit, tier 6",
		vi = "Đồ sửa giáp thân cấp 6",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_armor_t7.name"] = {
		en = "Armor repair kit, tier 7",
		vi = "Đồ sửa giáp thân cấp 7",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_helmet_t1.name"] = {
		en = "Helmet repair kit, tier 1",
		vi = "Đồ sửa giáp đầu cấp 1",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_helmet_t2.name"] = {
		en = "Helmet repair kit, tier 2",
		vi = "Đồ sửa giáp đầu cấp 2",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_helmet_t3.name"] = {
		en = "Helmet repair kit, tier 3",
		vi = "Đồ sửa giáp đầu cấp 3",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_helmet_t4.name"] = {
		en = "Helmet repair kit, tier 4",
		vi = "Đồ sửa giáp đầu cấp 4",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_helmet_t5.name"] = {
		en = "Helmet repair kit, tier 5",
		vi = "Đồ sửa giáp đầu cấp 5",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_helmet_t6.name"] = {
		en = "Helmet repair kit, tier 6",
		vi = "Đồ sửa giáp đầu cấp 6",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_repair_helmet_t7.name"] = {
		en = "Helmet repair kit, tier 7",
		vi = "Đồ sửa giáp đầu cấp 7",
		context = "Tên đồ sửa giáp (D-019, D-055)",
	},
	["item.gear_rig_heavy.name"] = {
		en = "Heavy chest rig",
		vi = "Túi đeo ngực lớn",
		context = "Tên túi đeo ngực (thêm ngăn dùng nhanh)",
	},
	["item.gear_rig_light.name"] = {
		en = "Light chest rig",
		vi = "Túi đeo ngực nhỏ",
		context = "Tên túi đeo ngực (thêm ngăn dùng nhanh)",
	},
	["item.gear_rig_standard.name"] = {
		en = "Standard chest rig",
		vi = "Túi đeo ngực vừa",
		context = "Tên túi đeo ngực (thêm ngăn dùng nhanh)",
	},
	["item.item_antique_vase.name"] = {
		en = "Antique vase",
		vi = "Bình cổ",
		context = "Đồ loot bán được",
	},
	["item.item_batteries.name"] = {
		en = "Batteries",
		vi = "Pin",
		context = "Vật liệu chế tạo",
	},
	["item.item_bolts.name"] = {
		en = "Bolts and nuts",
		vi = "Bu lông, đai ốc",
		context = "Vật liệu chế tạo",
	},
	["item.item_bone.name"] = {
		en = "Bone",
		vi = "Xương",
		context = "Lấy từ xác quái",
	},
	["item.item_camera.name"] = {
		en = "Camera",
		vi = "Máy ảnh",
		context = "Đồ loot bán được",
	},
	["item.item_canned_food.name"] = {
		en = "Canned food",
		vi = "Đồ hộp",
		context = "Food item: restores hunger and some thirst",
	},
	["item.item_cash_bundle.name"] = {
		en = "Cash bundle",
		vi = "Bó tiền",
		context = "Tiền nhặt trong trận",
	},
	["item.item_copper_wire.name"] = {
		en = "Copper wire",
		vi = "Dây đồng",
		context = "Vật liệu chế tạo",
	},
	["item.item_duct_tape.name"] = {
		en = "Duct tape",
		vi = "Băng keo",
		context = "Vật liệu chế tạo",
	},
	["item.item_energy_drink.name"] = {
		en = "Energy drink",
		vi = "Nước tăng lực",
		context = "Đồ hồi thể lực",
	},
	["item.item_fabric.name"] = {
		en = "Fabric",
		vi = "Vải",
		context = "Vật liệu chế tạo",
	},
	["item.item_gemstone.name"] = {
		en = "Gemstone",
		vi = "Đá quý",
		context = "Đồ loot bán được",
	},
	["item.item_gold_bar.name"] = {
		en = "Gold bar",
		vi = "Vàng thỏi",
		context = "Đồ loot bán được",
	},
	["item.item_gold_necklace.name"] = {
		en = "Gold necklace",
		vi = "Dây chuyền vàng",
		context = "Đồ loot bán được",
	},
	["item.item_gold_ring.name"] = {
		en = "Gold ring",
		vi = "Nhẫn vàng",
		context = "Đồ loot bán được",
	},
	["item.item_gold_watch.name"] = {
		en = "Gold watch",
		vi = "Đồng hồ vàng",
		context = "Đồ loot bán được",
	},
	["item.item_hard_drive.name"] = {
		en = "Hard drive",
		vi = "Ổ cứng",
		context = "Đồ loot bán được",
	},
	["item.item_hide.name"] = {
		en = "Hide",
		vi = "Da thú",
		context = "Lấy từ xác quái",
	},
	["item.item_laptop.name"] = {
		en = "Laptop",
		vi = "Máy tính xách tay",
		context = "Đồ loot bán được",
	},
	["item.item_meat.name"] = {
		en = "Raw meat",
		vi = "Thịt sống",
		context = "Lấy từ xác quái",
	},
	["item.item_old_watch.name"] = {
		en = "Old watch",
		vi = "Đồng hồ cũ",
		context = "Đồ loot bán được",
	},
	["item.item_parts.name"] = {
		en = "Parts",
		vi = "Linh kiện",
		context = "Đồ loot bán được",
	},
	["item.item_scrap_metal.name"] = {
		en = "Scrap metal",
		vi = "Sắt vụn",
		context = "Vật liệu chế tạo",
	},
	["item.item_smartphone.name"] = {
		en = "Smartphone",
		vi = "Điện thoại",
		context = "Đồ loot bán được",
	},
	["item.item_tablet.name"] = {
		en = "Tablet",
		vi = "Máy tính bảng",
		context = "Đồ loot bán được",
	},
	["item.item_teeth.name"] = {
		en = "Teeth",
		vi = "Răng thú",
		context = "Lấy từ xác quái",
	},
	["item.item_usb_drive.name"] = {
		en = "USB drive",
		vi = "USB",
		context = "Đồ loot bán được",
	},
	["item.item_water_bottle.name"] = {
		en = "Water bottle",
		vi = "Chai nước",
		context = "Food item: restores thirst and some stamina",
	},
	["item.med_bandage.name"] = {
		en = "First aid pouch",
		vi = "Túi cứu thương",
		context = "Đồ hồi máu",
	},
	["item.med_first_aid.name"] = {
		en = "First aid kit",
		vi = "Hộp cứu thương",
		context = "Đồ hồi máu đắt",
	},
	["item.med_gauze.name"] = {
		en = "Gauze",
		vi = "Gạc cầm máu",
		context = "Chữa chảy máu (D-021)",
	},
	["item.med_painkillers.name"] = {
		en = "Painkillers",
		vi = "Thuốc giảm đau",
		context = "Chữa đau, chấn thương mức 2 (D-021)",
	},
	["item.med_splint.name"] = {
		en = "Splint",
		vi = "Nẹp xương",
		context = "Chữa gãy xương (D-021)",
	},
	["item.med_surgical_kit.name"] = {
		en = "Surgical kit",
		vi = "Bộ phẫu thuật",
		context = "Chữa mọi trạng thái xấu trong một lần dùng (D-021)",
	},
	["item.med_trauma_kit.name"] = {
		en = "Trauma kit",
		vi = "Bộ chữa vết thương",
		context = "Chữa vết thương nặng, chấn thương mức 3 (D-021)",
	},
	["item.wpn_ak_47.name"] = {
		en = "AK-47",
		vi = "AK-47",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_aug.name"] = {
		en = "AUG",
		vi = "AUG",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_awm.name"] = {
		en = "AWM",
		vi = "AWM",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_colt_python.name"] = {
		en = "Colt Python",
		vi = "Colt Python",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_desert_eagle.name"] = {
		en = "Desert Eagle",
		vi = "Desert Eagle",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_glock_17.name"] = {
		en = "Glock 17",
		vi = "Glock 17",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_hai_nong.name"] = {
		en = "Double-barrel shotgun",
		vi = "Súng săn hai nòng",
		context = "Tên súng trên ô đồ và màn lục đồ",
	},
	["item.wpn_kar98k.name"] = {
		en = "Kar98k",
		vi = "Kar98k",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_knife.name"] = {
		en = "Knife",
		vi = "Dao",
		context = "Tên vũ khí cận chiến",
	},
	["item.wpn_m134.name"] = {
		en = "M134",
		vi = "M134",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_m249.name"] = {
		en = "M249",
		vi = "M249",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_m4a1.name"] = {
		en = "M4A1",
		vi = "M4A1",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_mg_sample.name"] = {
		en = "Sample machine gun",
		vi = "Súng máy mẫu",
		context = "Tên súng trên ô đồ và màn lục đồ (tên tạm, tên thật đặt ở vòng thiết kế map)",
	},
	["item.wpn_mp5.name"] = {
		en = "MP5",
		vi = "MP5",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_p90.name"] = {
		en = "P90",
		vi = "P90",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_pistol_sample.name"] = {
		en = "Sample pistol",
		vi = "Súng lục mẫu",
		context = "Tên súng trên ô đồ và màn lục đồ (tên tạm, tên thật đặt ở vòng thiết kế map)",
	},
	["item.wpn_remington_870.name"] = {
		en = "Remington 870",
		vi = "Remington 870",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_rifle_sample.name"] = {
		en = "Sample assault rifle",
		vi = "Súng trường mẫu",
		context = "Tên súng trên ô đồ và màn lục đồ (tên tạm, tên thật đặt ở vòng thiết kế map)",
	},
	["item.wpn_rpk.name"] = {
		en = "RPK",
		vi = "RPK",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_scar_l.name"] = {
		en = "SCAR-L",
		vi = "SCAR-L",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_shotgun_sample.name"] = {
		en = "Sample shotgun",
		vi = "Súng săn mẫu",
		context = "Tên súng trên ô đồ và màn lục đồ (tên tạm, tên thật đặt ở vòng thiết kế map)",
	},
	["item.wpn_smg_sample.name"] = {
		en = "Sample SMG",
		vi = "Tiểu liên mẫu",
		context = "Tên súng trên ô đồ và màn lục đồ (tên tạm, tên thật đặt ở vòng thiết kế map)",
	},
	["item.wpn_sniper_sample.name"] = {
		en = "Sample sniper rifle",
		vi = "Súng bắn tỉa mẫu",
		context = "Tên súng trên ô đồ và màn lục đồ (tên tạm, tên thật đặt ở vòng thiết kế map)",
	},
	["item.wpn_spas_12.name"] = {
		en = "SPAS-12",
		vi = "SPAS-12",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_svd.name"] = {
		en = "SVD",
		vi = "SVD",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_uzi.name"] = {
		en = "Uzi",
		vi = "Uzi",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item.wpn_vector.name"] = {
		en = "Vector",
		vi = "Vector",
		context = "Tên súng, giữ nguyên ở mọi ngôn ngữ",
	},
	["item_kind.ammo"] = {
		en = "Ammo",
		vi = "Đạn",
		context = "Nhóm vật phẩm",
	},
	["item_kind.armor"] = {
		en = "Body armor",
		vi = "Giáp thân",
		context = "Nhóm vật phẩm",
	},
	["item_kind.backpack"] = {
		en = "Backpack",
		vi = "Balo",
		context = "Nhóm vật phẩm",
	},
	["item_kind.cash"] = {
		en = "Cash",
		vi = "Tiền mặt",
		context = "Nhóm vật phẩm",
	},
	["item_kind.food"] = {
		en = "Food",
		vi = "Đồ ăn",
		context = "Item group name",
	},
	["item_kind.gun"] = {
		en = "Gun",
		vi = "Súng",
		context = "Nhóm vật phẩm",
	},
	["item_kind.headgear"] = {
		en = "Special headgear",
		vi = "Mũ đặc biệt",
		context = "Nhóm vật phẩm",
	},
	["item_kind.helmet"] = {
		en = "Helmet",
		vi = "Giáp đầu",
		context = "Nhóm vật phẩm",
	},
	["item_kind.light"] = {
		en = "Light",
		vi = "Đèn",
		context = "Nhóm vật phẩm",
	},
	["item_kind.loot"] = {
		en = "Loot",
		vi = "Chiến lợi phẩm",
		context = "Item group: valuables found in raids (watches, parts...). Not a promise the item can be sold: starter and quest items of this group are locked",
	},
	["item_kind.material"] = {
		en = "Material",
		vi = "Vật liệu",
		context = "Nhóm vật phẩm",
	},
	["item_kind.med"] = {
		en = "Healing",
		vi = "Hồi máu",
		context = "Nhóm vật phẩm",
	},
	["item_kind.melee"] = {
		en = "Melee weapon",
		vi = "Vũ khí cận chiến",
		context = "Nhóm vật phẩm",
	},
	["item_kind.quest"] = {
		en = "Quest item",
		vi = "Đồ nhiệm vụ",
		context = "Nhóm vật phẩm",
	},
	["item_kind.repair"] = {
		en = "Armor repair",
		vi = "Đồ sửa giáp",
		context = "Nhóm vật phẩm",
	},
	["item_kind.rig"] = {
		en = "Chest rig",
		vi = "Túi đeo ngực",
		context = "Nhóm vật phẩm",
	},
	["key.backspace"] = {
		en = "Backspace",
		vi = "Backspace",
		context = "Key name in a key hint box",
	},
	["key.ctrl"] = {
		en = "Ctrl",
		vi = "Ctrl",
		context = "Key name in a key hint box",
	},
	["key.enter"] = {
		en = "Enter",
		vi = "Enter",
		context = "Key name in a key hint box",
	},
	["key.escape"] = {
		en = "Esc",
		vi = "Esc",
		context = "Key name in a key hint box",
	},
	["key.shift"] = {
		en = "Shift",
		vi = "Shift",
		context = "Key name in a key hint box",
	},
	["key.space"] = {
		en = "Space",
		vi = "Space",
		context = "Key name in a key hint box",
	},
	["key.tab"] = {
		en = "Tab",
		vi = "Tab",
		context = "Key name in a key hint box",
	},
	["loot.backpack"] = {
		en = "Backpack",
		vi = "Balo",
		context = "Tiêu đề phần ô balo",
	},
	["loot.cells_used"] = {
		en = "{used} / {total} slots",
		vi = "{used} / {total} ô",
		context = "Số ô đã dùng / tổng số ô",
	},
	["loot.close"] = {
		en = "Close",
		vi = "Đóng",
		context = "Nút đóng màn balo",
	},
	["loot.drop"] = {
		en = "Drop",
		vi = "Vứt",
		context = "Nút vứt món đang chọn ra đất",
	},
	["loot.effect_amount"] = {
		en = "+{amount}",
		vi = "+{amount}",
		context = "Item info row value, amount restored",
	},
	["loot.effect_health"] = {
		en = "Health",
		vi = "Máu",
		context = "Item info row label",
	},
	["loot.effect_hunger"] = {
		en = "Hunger",
		vi = "Đói",
		context = "Item info row label: how much the item fills the hunger bar",
	},
	["loot.effect_stamina"] = {
		en = "Stamina",
		vi = "Thể lực",
		context = "Item info row label",
	},
	["loot.effect_thirst"] = {
		en = "Thirst",
		vi = "Khát",
		context = "Item info row label: how much the item fills the thirst bar",
	},
	["loot.equip"] = {
		en = "Equip",
		vi = "Trang bị",
		context = "Nút trang bị món đang chọn",
	},
	["loot.equipment"] = {
		en = "Equipment",
		vi = "Trang bị",
		context = "Tiêu đề cột trái màn balo",
	},
	["loot.hint_empty"] = {
		en = "Select an item to see details",
		vi = "Chọn một món để xem chi tiết",
		context = "Cột giữa khi chưa chọn món",
	},
	["loot.hint_selected"] = {
		en = "Tab closes this screen",
		vi = "Tab để đóng màn này",
		context = "Gợi ý dưới cột giữa",
	},
	["loot.item_count"] = {
		en = "{count} items",
		vi = "{count} món",
		context = "Số món trong vật chứa",
	},
	["loot.kg"] = {
		en = "{value} kg",
		vi = "{value} kg",
		context = "Trọng lượng một món",
	},
	["loot.mag_value"] = {
		en = "{mag} / {magazine}",
		vi = "{mag} / {magazine}",
		context = "Đạn trong băng / sức chứa băng",
	},
	["loot.put"] = {
		en = "Put in",
		vi = "Bỏ vào",
		context = "Nút bỏ món đang chọn vào vật chứa",
	},
	["loot.safe_hint"] = {
		en = "Safe slots: kept when you die",
		vi = "Ô an toàn: không mất khi chết",
		context = "Chú thích cạnh 2 ô an toàn trong bảng trang bị",
	},
	["loot.slot.armor"] = {
		en = "Body armor",
		vi = "Giáp thân",
		context = "Tên ô trang bị khi trống, chữ nhỏ trong ô 79 px",
	},
	["loot.slot.backpack"] = {
		en = "Backpack",
		vi = "Balo",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.slot.gun1"] = {
		en = "Gun 1",
		vi = "Súng 1",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.slot.gun2"] = {
		en = "Gun 2",
		vi = "Súng 2",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.slot.head"] = {
		en = "Head",
		vi = "Đội đầu",
		context = "Tên ô trang bị khi trống, chữ nhỏ trong ô 79 px",
	},
	["loot.slot.melee"] = {
		en = "Melee",
		vi = "Cận chiến",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.slot.rig"] = {
		en = "Chest rig",
		vi = "Túi ngực",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.stacks_to"] = {
		en = "{kind} · stacks up to {count}",
		vi = "{kind} · xếp chồng tối đa {count}",
		context = "Mô tả loại đồ xếp chồng được",
	},
	["loot.stat_count"] = {
		en = "Quantity",
		vi = "Số lượng",
		context = "Dòng chỉ số",
	},
	["loot.stat_mag"] = {
		en = "In magazine",
		vi = "Đạn trong băng",
		context = "Dòng chỉ số của súng",
	},
	["loot.stat_value"] = {
		en = "Value",
		vi = "Giá trị",
		context = "Dòng chỉ số; con số không có tên tiền tệ",
	},
	["loot.stat_weight"] = {
		en = "Weight",
		vi = "Trọng lượng",
		context = "Dòng chỉ số",
	},
	["loot.take"] = {
		en = "Take ({key})",
		vi = "Lấy ({key})",
		context = "Nút lấy món đang chọn; {key} là phím tắt",
	},
	["loot.take_all"] = {
		en = "Take all",
		vi = "Lấy hết",
		context = "Nút lấy hết đồ trong vật chứa",
	},
	["loot.unequip"] = {
		en = "Unequip",
		vi = "Tháo",
		context = "Nút tháo trang bị vào balo",
	},
	["loot.use_time"] = {
		en = "{kind} · used in {seconds} s",
		vi = "{kind} · dùng trong {seconds} giây",
		context = "Item info line, e.g. 'Food · used in 2 s'",
	},
	["map.big_camp"] = {
		en = "Large camp",
		vi = "Trại lớn",
		context = "Tên trên bản đồ",
	},
	["map.extract_named"] = {
		en = "Extraction {name}",
		vi = "Điểm rút {name}",
		context = "Tên điểm rút trên bản đồ, name là chữ cái A, B...",
	},
	["map.legend_camp"] = {
		en = "Large camp",
		vi = "Trại lớn",
		context = "Chú thích bản đồ: khung trại địch lớn",
	},
	["map.legend_extract"] = {
		en = "Extraction point",
		vi = "Điểm rút",
		context = "Chú thích bản đồ: tròn xanh lá",
	},
	["map.legend_obstacle"] = {
		en = "Obstacle",
		vi = "Vật cản",
		context = "Chú thích bản đồ: khối xám",
	},
	["map.legend_mate"] = {
		en = "Teammate",
		vi = "Đồng đội",
		context = "Chú thích bản đồ trận: chấm xanh lam là đồng đội",
	},
	["map.legend_quest"] = {
		en = "Quest zone",
		vi = "Khu nhiệm vụ",
		context = "Chú thích bản đồ: ô cam",
	},
	["map.legend_view"] = {
		en = "Minimap view",
		vi = "Vùng bản đồ nhỏ thấy",
		context = "Chú thích bản đồ: vòng quanh người chơi là phần bản đồ nhỏ đang thấy",
	},
	["map.legend_you"] = {
		en = "You",
		vi = "Bạn",
		context = "Chú thích bản đồ: mũi tên là người chơi",
	},
	["map.legend_zone"] = {
		en = "Base area",
		vi = "Khu trong căn cứ",
		context = "Chú thích bản đồ căn cứ: các khu của sảnh",
	},
	["map.poi.p01"] = {
		en = "Rail Yard",
		vi = "Ga hàng",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p02"] = {
		en = "Sawmill",
		vi = "Xưởng cưa",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p03"] = {
		en = "Water Tower",
		vi = "Tháp nước",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p04"] = {
		en = "Farmstead",
		vi = "Nông trại",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p05"] = {
		en = "Pump Station",
		vi = "Trạm bơm",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p06"] = {
		en = "Car Lot",
		vi = "Bãi xe",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p07"] = {
		en = "Fishing Pier",
		vi = "Bến cá",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p08"] = {
		en = "Lakeside Camp",
		vi = "Trại ven hồ",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p09"] = {
		en = "Gas Station",
		vi = "Trạm xăng",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p10"] = {
		en = "Hill Market",
		vi = "Chợ đồi",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p11"] = {
		en = "Bamboo Village",
		vi = "Làng tre",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p12"] = {
		en = "Ranger Camp",
		vi = "Trại kiểm lâm",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p13"] = {
		en = "Old Mill",
		vi = "Cối xay",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p14"] = {
		en = "Machine Shop",
		vi = "Xưởng máy",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p15"] = {
		en = "Quarry",
		vi = "Mỏ đá",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p16"] = {
		en = "Old Dam",
		vi = "Đập cũ",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.poi.p17"] = {
		en = "Radio Station",
		vi = "Đài radio",
		context = "Tên khu trên bản đồ toàn màn (map MAP08)",
	},
	["map.place_base"] = {
		en = "Base",
		vi = "Căn cứ",
		context = "Dòng phụ dưới tiêu đề bản đồ khi ở căn cứ",
	},
	["map.place_map08"] = {
		en = "Marlow Lake · raid",
		vi = "Hồ Marlow · trận",
		context = "Dòng phụ dưới tiêu đề bản đồ khi ở trong trận trên map đầu tiên (Hồ Marlow là tên map)",
	},
	["map.place_raid"] = {
		en = "Test map · raid",
		vi = "Map thử · trận",
		context = "Dòng phụ dưới tiêu đề bản đồ khi ở trong trận (map thử)",
	},
	["map.quest_zone"] = {
		en = "Quest zone",
		vi = "Khu nhiệm vụ",
		context = "Tên trên bản đồ",
	},
	["map.title"] = {
		en = "Map",
		vi = "Bản đồ",
		context = "Tiêu đề bảng bản đồ toàn màn",
	},
	["map.zoom_hint"] = {
		en = "Or use the mouse wheel",
		vi = "Lăn chuột cũng được",
		context = "Chữ nhỏ cạnh hai nút phóng to, thu nhỏ bản đồ (chỉ trên máy tính)",
	},
	["mate.dead"] = {
		en = "Dead",
		vi = "Đã chết",
		context = "Teammate card: that teammate died",
	},
	["mate.out"] = {
		en = "Extracted",
		vi = "Đã rút",
		context = "Teammate card: that teammate extracted",
	},
	["npc.event"] = {
		en = "Event trader",
		vi = "NPC sự kiện",
		context = "Name over a base NPC: holds limited, seasonal items",
	},
	["npc.gear"] = {
		en = "Gear trader",
		vi = "Thương nhân trang bị",
		context = "Name over a base NPC",
	},
	["npc.healer"] = {
		en = "Healer",
		vi = "NPC chữa trị",
		context = "Name over a base NPC: heals for money",
	},
	["npc.materials"] = {
		en = "Materials trader",
		vi = "Thương nhân vật liệu",
		context = "Name over a base NPC",
	},
	["npc.medic_trader"] = {
		en = "Medical trader",
		vi = "Thương nhân đồ y tế",
		context = "Name over a base NPC",
	},
	["npc.misc"] = {
		en = "Junk trader",
		vi = "Thương nhân đồ linh tinh",
		context = "Name over the miscellaneous goods stall",
	},
	["npc.starter"] = {
		en = "Starter quests",
		vi = "Nhiệm vụ khởi đầu",
		context = "Name over the base NPC that gives the starter pack",
	},
	["npc.supplies"] = {
		en = "Supplies trader",
		vi = "Thương nhân nhu yếu phẩm",
		context = "Name over a base NPC: food and water",
	},
	["npc.tavern_keeper"] = {
		en = "Tavern keeper",
		vi = "Chủ quán rượu",
		context = "Name over a base NPC: explains trading and fees",
	},
	["npc.weapons"] = {
		en = "Weapons trader",
		vi = "Thương nhân vũ khí",
		context = "Name over a base NPC",
	},
	["place.join_from_base"] = {
		en = "Raids start from the base. Please join the game again to go to the base.",
		vi = "Trận bắt đầu từ căn cứ. Hãy vào lại game để tới căn cứ.",
		context = "Kick message when a player joins the raid place directly and cannot be sent to the base",
	},
	["rack.empty"] = {
		en = "Empty",
		vi = "Trống",
		context = "Chữ phụ bên phải tiêu đề giá treo khi giá chưa có gì",
	},
	["rack.empty_note"] = {
		en = "Empty rack: press the button to hang your whole worn set here, or drag items into the slots one by one.",
		vi = "Giá trống: bấm nút để treo cả bộ đang mặc lên giá, hoặc kéo từng món vào ô.",
		context = "Dòng nhắc dưới nút Mặc bộ này khi giá treo trống",
	},
	["rack.inside"] = {
		en = "Inside the racked backpack and rig",
		vi = "Trong balo và túi ngực trên giá",
		context = "Tiêu đề phần đồ bên trong balo và túi ngực đang treo trên giá (chỉ xem)",
	},
	["rack.on_rack"] = {
		en = "On the rack",
		vi = "Trên giá",
		context = "Chữ phụ bên phải tiêu đề giá treo khi giá có đồ",
	},
	["rack.wear"] = {
		en = "Wear this set",
		vi = "Mặc bộ này",
		context = "Nút đổi cả bộ đang mặc với bộ trên giá treo",
	},
	["raid.back_to_base"] = {
		en = "Back to base",
		vi = "Về căn cứ",
		context = "Summary screen button when the game has a separate base place",
	},
	["raid.clock"] = {
		en = "{minutes}:{seconds}",
		vi = "{minutes}:{seconds}",
		context = "Minutes and seconds, e.g. 14:32",
	},
	["raid.dead_note"] = {
		en = "You lost all your gear except the knife",
		vi = "Mất toàn bộ đồ, trừ dao",
		context = "Summary screen, under the death title",
	},
	["raid.dead_title"] = {
		en = "YOU DIED",
		vi = "BẠN ĐÃ CHẾT",
		context = "Summary screen title after death",
	},
	["raid.duration"] = {
		en = "Raid lasted {time}",
		vi = "Trận kéo dài {time}",
		context = "Summary screen; time is minutes:seconds",
	},
	["raid.extracted_title"] = {
		en = "EXTRACTED",
		vi = "RÚT THÀNH CÔNG",
		context = "Summary screen title after a successful extraction",
	},
	["raid.extracting"] = {
		en = "Extracting",
		vi = "Đang rút",
		context = "Extraction countdown title, top of screen",
	},
	["raid.kills"] = {
		en = "Enemies killed",
		vi = "Địch đã hạ",
		context = "Summary row label",
	},
	["raid.new_raid"] = {
		en = "New raid",
		vi = "Vào trận mới",
		context = "Summary screen button",
	},
	["raid.value"] = {
		en = "Loot value gained",
		vi = "Giá trị đồ kiếm thêm",
		context = "Summary row label: value of items carried out beyond what the player brought into the raid",
	},
	["raid.xp"] = {
		en = "Experience",
		vi = "Kinh nghiệm",
		context = "Summary row label",
	},
	["raid.xp_reserved"] = {
		en = "(coming later)",
		vi = "(sắp có)",
		context = "Summary row value: experience is not in the game yet",
	},
	["room.blocked.bad_turn"] = {
		en = "Can't place it there",
		vi = "Không đặt được ở đây",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.blocked.door"] = {
		en = "Can't place it there: it blocks the door",
		vi = "Không đặt được: chặn lối ra cửa",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.blocked.duplicate"] = {
		en = "Can't place it there",
		vi = "Không đặt được ở đây",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.blocked.missing"] = {
		en = "Can't place it there",
		vi = "Không đặt được ở đây",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.blocked.outside"] = {
		en = "Can't place it there: outside the room",
		vi = "Không đặt được: ra ngoài lưới",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.blocked.overlap"] = {
		en = "Can't place it there: something is in the way",
		vi = "Không đặt được: đè lên món khác",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.blocked.unknown"] = {
		en = "Can't place it there",
		vi = "Không đặt được ở đây",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.blocked.unknown_kind"] = {
		en = "Can't place it there",
		vi = "Không đặt được ở đây",
		context = "Báo ngắn khi sắp xếp phòng",
	},
	["room.label.guest"] = {
		en = "{name}'s room",
		vi = "Phòng của {name}",
		context = "Nhãn góc trên trái khi đứng trong phòng người khác; name là tên người chơi",
	},
	["room.label.look_only"] = {
		en = "look only",
		vi = "chỉ xem",
		context = "Nhãn phụ cạnh tên phòng khi là khách",
	},
	["room.label.own"] = {
		en = "My room",
		vi = "Phòng của tôi",
		context = "Nhãn góc trên trái khi đứng trong phòng mình",
	},
	["room.object.bed_basic.name"] = {
		en = "Bed",
		vi = "Giường",
		context = "Tên món đặt trong phòng riêng: giường nằm hồi máu",
	},
	["room.object.bench_basic.name"] = {
		en = "Workbench",
		vi = "Bàn chế tạo",
		context = "Tên món đặt trong phòng riêng",
	},
	["room.object.chest_basic.name"] = {
		en = "Storage chest",
		vi = "Rương kho",
		context = "Tên món đặt trong phòng riêng; cũng là tiêu đề khi mở rương",
	},
	["room.object.rack_basic.name"] = {
		en = "Gear rack",
		vi = "Giá treo bộ đồ",
		context = "Tên món đặt trong phòng riêng: giá giữ một bộ trang bị để mặc nhanh",
	},
	["squad.accept"] = {
		en = "Accept",
		vi = "Nhận lời",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.all_ready"] = {
		en = "The whole squad is ready",
		vi = "Cả tổ đội đã sẵn sàng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.base_full"] = {
		en = "{name}'s base is full",
		vi = "Căn cứ của {name} đã đầy",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.base_name"] = {
		en = "Base {n}",
		vi = "Căn cứ {n}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.blocked"] = {
		en = "Entry rules not met",
		vi = "Chưa đủ điều kiện",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.blocked_hint"] = {
		en = "If one member fails a rule, the whole squad cannot enter",
		vi = "Một người thiếu điều kiện thì cả tổ đội chưa vào được",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.decline"] = {
		en = "Decline",
		vi = "Từ chối",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.declined"] = {
		en = "{name} declined",
		vi = "{name} đã từ chối",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.dev_only"] = {
		en = "Dev game only",
		vi = "Chỉ có ở game Dev",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.empty_slot"] = {
		en = "Empty slot",
		vi = "Chỗ trống",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.enter"] = {
		en = "Start raid",
		vi = "Vào trận",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.fail_armor_min"] = {
		en = "Body armour tier {tier}, this map needs tier {min}",
		vi = "Giáp thân cấp {tier}, map này cần cấp {min}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.fail_cap"] = {
		en = "Gear value {value}, {over} over the limit",
		vi = "Giá trị trang bị {value}, vượt {over}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.fail_floor"] = {
		en = "Gear value {value}, {under} short",
		vi = "Giá trị trang bị {value}, thiếu {under}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.fail_no_armor"] = {
		en = "No body armour, this map needs tier {min}",
		vi = "Không mặc giáp thân, map này cần cấp {min}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.fail_tier"] = {
		en = "{item} is tier {tier}, this map allows tier {max}",
		vi = "{item} cấp {tier}, map này tối đa cấp {max}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.fail_tier_safe"] = {
		en = "{item} tier {tier} in the safe box, tier {max} at most",
		vi = "{item} cấp {tier} trong ô an toàn, tối đa cấp {max}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.fail_who"] = {
		en = "{name} · {reason}",
		vi = "{name} · {reason}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.give_lead"] = {
		en = "Make leader",
		vi = "Trao quyền trưởng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.go_car"] = {
		en = "Go to the car park to get ready",
		vi = "Ra bãi xe để sẵn sàng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invite"] = {
		en = "Invite",
		vi = "Mời",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invite_expired"] = {
		en = "Your invite to {name} expired",
		vi = "Lời mời {name} đã hết hạn",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invite_failed"] = {
		en = "Could not invite {name}",
		vi = "Không mời được {name}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invite_from"] = {
		en = "{name} invites you to a squad",
		vi = "{name} mời bạn vào tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invite_move"] = {
		en = "If you accept, you are moved to {name}'s {base}.",
		vi = "Nhận lời thì bạn được chuyển sang {base} của {name}.",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invite_same"] = {
		en = "Meet at the car park to get ready.",
		vi = "Ra bãi xe để cùng sẵn sàng.",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invite_title"] = {
		en = "Invite to squad",
		vi = "Mời vào tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.invited"] = {
		en = "Invited · {seconds} s",
		vi = "Đã mời · {seconds} s",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.joined"] = {
		en = "{name} joined the squad",
		vi = "{name} đã vào tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.leader"] = {
		en = "Squad leader",
		vi = "Trưởng tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.leader_picks"] = {
		en = "{name} picks the raid. You only need to get ready.",
		vi = "{name} chọn trận. Bạn chỉ cần sẵn sàng.",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.leader_starts"] = {
		en = "Waiting for {name} to start",
		vi = "Chờ {name} bấm vào trận",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.leave_squad"] = {
		en = "Leave squad",
		vi = "Rời tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.left"] = {
		en = "{name} left the squad",
		vi = "{name} đã rời tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.left_car"] = {
		en = "You left the car park and are no longer ready",
		vi = "Bạn đã rời bãi xe nên hết sẵn sàng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.level"] = {
		en = "Difficulty",
		vi = "Mức độ",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.level_easy"] = {
		en = "Easy",
		vi = "Dễ",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.level_hard"] = {
		en = "Hard",
		vi = "Khó",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.level_normal"] = {
		en = "Normal",
		vi = "Thường",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.level_only"] = {
		en = "This map only has {level}",
		vi = "Map này chỉ có mức {level}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.list_empty"] = {
		en = "No one to invite here yet",
		vi = "Chưa có ai để mời ở đây",
		context = "Danh sách mời vào tổ đội khi thẻ đang mở không có ai (bản vẽ GĐ3.1-2)",
	},
	["squad.map"] = {
		en = "Map",
		vi = "Bản đồ",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.map_first"] = {
		en = "First map",
		vi = "Map đầu tiên",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.map_test"] = {
		en = "Test map",
		vi = "Map thử",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.mode"] = {
		en = "Mode",
		vi = "Chế độ",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.mode_pve"] = {
		en = "PvE",
		vi = "PvE",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.mode_pvp"] = {
		en = "PvP",
		vi = "PvP",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.new_leader"] = {
		en = "{name} is now the squad leader",
		vi = "{name} giờ là trưởng tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.not_all_here"] = {
		en = "The whole squad must be at this base",
		vi = "Cả tổ đội phải ở căn cứ này",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.not_ready"] = {
		en = "Not ready",
		vi = "Chưa sẵn sàng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.panel_sub"] = {
		en = "Car park · pick a raid",
		vi = "Bãi xe · chọn trận",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.panel_title"] = {
		en = "Control panel",
		vi = "Bảng điều khiển",
		context = "Tiêu đề bảng điều khiển ở bãi xe (bản vẽ GĐ3.1-1a)",
	},
	["squad.ready"] = {
		en = "Ready",
		vi = "Sẵn sàng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.rule_armor_min"] = {
		en = "Body armour: at least tier {min}",
		vi = "Giáp thân: tối thiểu cấp {min}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.rule_cap"] = {
		en = "Gear value: {max} at most",
		vi = "Giá trị trang bị: tối đa {max}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.rule_floor"] = {
		en = "Gear value: at least {min}",
		vi = "Giá trị trang bị: tối thiểu {min}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.rule_no_floor"] = {
		en = "No minimum",
		vi = "Không có mức tối thiểu",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.rule_tier"] = {
		en = "Armour, ammo, repair kits: tier {max} at most",
		vi = "Giáp, đạn, đồ sửa giáp: tối đa cấp {max}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.rule_tier_range"] = {
		en = "Armour, ammo, repair kits: tier {min} to {max}",
		vi = "Giáp, đạn, đồ sửa giáp: cấp {min} đến {max}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.rules"] = {
		en = "Entry rules",
		vi = "Điều kiện vào trận",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.soon"] = {
		en = "Coming soon",
		vi = "Sắp có",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.tab_base"] = {
		en = "This base ({n})",
		vi = "Cùng căn cứ ({n})",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.tab_friends"] = {
		en = "Friends ({n})",
		vi = "Bạn bè ({n})",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.tier_n"] = {
		en = "tier {n}",
		vi = "cấp {n}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.title"] = {
		en = "Squad ({n}/{max})",
		vi = "Tổ đội ({n}/{max})",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.unready"] = {
		en = "Not ready",
		vi = "Hủy sẵn sàng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.wait_back"] = {
		en = "Waiting for {name} to come back from the raid",
		vi = "Chờ {name} về từ trận",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.wait_ready"] = {
		en = "Waiting for {name} to be ready",
		vi = "Chờ {name} sẵn sàng",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.where_here"] = {
		en = "In this base",
		vi = "Đang ở căn cứ này",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.where_off"] = {
		en = "Not in the game",
		vi = "Không mở game",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.where_other"] = {
		en = "In {base}",
		vi = "Đang ở {base}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.where_raid"] = {
		en = "In a raid",
		vi = "Đang trong trận",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.where_squad"] = {
		en = "Already in a squad",
		vi = "Đã có tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.you"] = {
		en = "You",
		vi = "Bạn",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.you_tag"] = {
		en = "(You)",
		vi = "(Bạn)",
		context = "Bảng điều khiển ở bãi xe: cạnh tên chính mình trong thẻ tổ đội (bản vẽ GĐ3.1-1a)",
	},
	["squad.you_have"] = {
		en = "You: {value}",
		vi = "Bạn: {value}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.you_joined"] = {
		en = "You joined {name}'s squad",
		vi = "Bạn đã vào tổ đội của {name}",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["squad.you_left"] = {
		en = "You left the squad",
		vi = "Bạn đã rời tổ đội",
		context = "Bảng điều khiển ở bãi xe, tổ đội và lời mời (bản vẽ GĐ3.1-1a, 1b, 2)",
	},
	["starter.aid"] = {
		en = "Command Aid • A supply kit is waiting in your room mailbox. Good luck next raid!",
		vi = "Viện Trợ Chỉ Huy • Một bộ tiếp tế đang chờ trong hòm nhận đồ tại phòng riêng. Chúc bạn may mắn ở trận tới!",
		context = "Thông báo khi cấp viện trợ",
	},
	["starter.about"] = {
		en = "One-time gift • 150 coins and 50 XP. Locked items cannot be sold or traded.",
		vi = "Quà một lần • 150 tiền và 50 XP. Đồ khóa không bán hoặc trao đổi được.",
		context = "Quà nhiệm vụ đầu",
	},
	["starter.claim"] = {
		en = "Claim",
		vi = "Nhận",
		context = "Nút nhận gói khởi đầu (phím F)",
	},
	["starter.claimed"] = {
		en = "Claimed",
		vi = "Đã nhận",
		context = "Nút bị khóa khi đã nhận gói khởi đầu",
	},
	["starter.claimed_about"] = {
		en = "Gift claimed. Visit the Quest Board for your next mission.",
		vi = "Bạn đã nhận quà. Đến Bảng Nhiệm Vụ để nhận nhiệm vụ tiếp theo.",
		context = "Bảng gói khởi đầu khi đã nhận",
	},
	["starter.close"] = {
		en = "Close",
		vi = "Đóng",
		context = "Nút đóng bảng gói khởi đầu (phím Esc)",
	},
	["starter.count"] = {
		en = "{count} items",
		vi = "{count} món",
		context = "Số món trong gói khởi đầu, góc phải tiêu đề",
	},
	["starter.footer"] = {
		en = "Items go into your backpack; whatever doesn't fit goes to the delivery box in your room.",
		vi = "Đồ vào balo; không vừa thì vào hòm nhận đồ trong phòng.",
		context = "Dòng cuối bảng gói khởi đầu",
	},
	["starter.npc"] = {
		en = "Starter guide",
		vi = "NPC khởi đầu",
		context = "Tên NPC phát gói khởi đầu, trên nhắc bấm F",
	},
	["starter.talk"] = {
		en = "Talk",
		vi = "Nói chuyện",
		context = "Nhắc bấm F ở NPC khởi đầu",
	},
	["starter.title"] = {
		en = "Starter pack",
		vi = "Gói khởi đầu",
		context = "Tiêu đề bảng gói khởi đầu",
	},
	["prompt.with_object"] = {
		en = "{action} · {object}",
		vi = "{action} · {object}",
		context = "Gợi ý bấm phím cạnh một vật: việc sẽ làm · tên vật (ví dụ Nói chuyện · NPC khởi đầu)",
	},
	["room.prompt.elevator"] = {
		en = "Elevator",
		vi = "Thang máy",
		context = "Nhắc bấm F ở thang máy",
	},
	["room.prompt.rest"] = {
		en = "Rest",
		vi = "Nằm nghỉ",
		context = "Nhắc bấm F ở giường",
	},
	["room.prompt.to_lobby"] = {
		en = "To lobby",
		vi = "Ra sảnh",
		context = "Nhắc bấm F ở cửa thang máy khi là khách trong phòng người khác",
	},
	["stash.mailbox"] = {
		en = "Delivery box",
		vi = "Hòm nhận đồ",
		context = "Tên hòm nhận đồ trong phòng riêng: nơi game gửi đồ về, chỉ lấy ra",
	},
	["status.bleeding"] = {
		en = "Bleeding",
		vi = "Chảy máu",
		context = "Bad status name (toast top-left, icon tooltip in the bag)",
	},
	["status.fracture"] = {
		en = "Fracture",
		vi = "Gãy xương",
		context = "Bad status name",
	},
	["status.heavy_wound"] = {
		en = "Severe wound",
		vi = "Vết thương nặng",
		context = "Bad status name: max health is lowered until treated",
	},
	["status.pain"] = {
		en = "Pain",
		vi = "Đau",
		context = "Bad status name: every action costs more stamina",
	},
	["status.stun"] = {
		en = "Dazed",
		vi = "Choáng",
		context = "Bad status name: blurred screen, shaky aim for a few seconds",
	},
	["status.toast_needs"] = {
		en = "{status} · needs {item}",
		vi = "{status} · cần {item} để chữa",
		context = "Toast top-left when a bad status starts; {item} is the item that treats it",
	},
	["status.toast_wears_off"] = {
		en = "{status} · wears off in a few seconds",
		vi = "{status} · tự hết sau vài giây",
		context = "Toast top-left when the player is dazed",
	},
	["touch.quick.cure"] = {
		en = "Treat",
		vi = "Chữa trị",
		context = "Chip beside the phone quick-use button: the chosen item treats a bad status (fallback)",
	},
	["touch.quick.cure.bleeding"] = {
		en = "Stop bleeding",
		vi = "Cầm máu",
		context = "Chip beside the phone quick-use button: the chosen item stops bleeding",
	},
	["touch.quick.cure.fracture"] = {
		en = "Splint",
		vi = "Nẹp xương",
		context = "Chip beside the phone quick-use button: the chosen item treats a fracture",
	},
	["touch.quick.cure.heavy_wound"] = {
		en = "Dress wound",
		vi = "Băng vết thương",
		context = "Chip beside the phone quick-use button: the chosen item treats a severe wound",
	},
	["touch.quick.cure.pain"] = {
		en = "Ease pain",
		vi = "Giảm đau",
		context = "Chip beside the phone quick-use button: the chosen item eases pain",
	},
	["touch.quick.drink"] = {
		en = "Drink",
		vi = "Uống",
		context = "Chip beside the phone quick-use button: thirst is low, the chosen item is a drink",
	},
	["touch.quick.eat"] = {
		en = "Eat",
		vi = "Ăn",
		context = "Chip beside the phone quick-use button: hunger is low, the chosen item is food",
	},
	["touch.quick.heal"] = {
		en = "Heal",
		vi = "Hồi máu",
		context = "Chip beside the phone quick-use button: health is low, the chosen item heals",
	},
	["touch.quick.panel_hint"] = {
		en = "Drag to an item, then let go",
		vi = "Kéo tới món cần dùng rồi thả tay",
		context = "Hint above the phone quick-use panel opened by holding the button",
	},
	["tune.att.aim_time"] = {
		en = "Aim time (ms)",
		vi = "Nâng ngắm (ms)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.cd"] = {
		en = "Pellet cone height (%)",
		vi = "Chùm chì, bề dọc (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.chum"] = {
		en = "Pellet cone (%)",
		vi = "Độ tỏa chùm chì (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.cng"] = {
		en = "Pellet cone width (%)",
		vi = "Chùm chì, bề ngang (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.di"] = {
		en = "Extra spread while moving (%)",
		vi = "Độ lệch khi di chuyển (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.draw"] = {
		en = "Draw (s)",
		vi = "Rút súng (giây)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.f0"] = {
		en = "Range (%)",
		vi = "Tầm bắn (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.gd"] = {
		en = "Vertical recoil (%)",
		vi = "Giật lên (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.gn"] = {
		en = "Side recoil (%)",
		vi = "Giật ngang (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.magazine"] = {
		en = "Magazine (rounds)",
		vi = "Băng đạn (viên)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.move"] = {
		en = "Move speed (%)",
		vi = "Tốc độ đi (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.nap"] = {
		en = "Reload time (%)",
		vi = "Thời gian thay đạn (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.ngam"] = {
		en = "Spread, aiming (%)",
		vi = "Độ lệch khi ngắm (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.no"] = {
		en = "Bloom (%)",
		vi = "Nở tâm (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.on"] = {
		en = "Gunshot radius (%)",
		vi = "Tiếng súng (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.v"] = {
		en = "Bullet speed (%)",
		vi = "Tốc độ đạn (%)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.weight"] = {
		en = "Weight (kg)",
		vi = "Trọng lượng (kg)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.zoom1"] = {
		en = "Zoom (×)",
		vi = "Độ phóng (×)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.att.zoom2"] = {
		en = "Zoom, second step (×)",
		vi = "Độ phóng, nấc hai (×)",
		context = "Dev gun tuning menu: how much an attachment changes this stat",
	},
	["tune.back"] = {
		en = "‹",
		vi = "‹",
		context = "Dev gun tuning menu: previous",
	},
	["tune.base"] = {
		en = "was {value}",
		vi = "gốc {value}",
		context = "Dev gun tuning menu",
	},
	["tune.close"] = {
		en = "Close",
		vi = "Đóng",
		context = "Dev gun tuning menu",
	},
	["tune.export"] = {
		en = "Export numbers",
		vi = "Xuất số",
		context = "Dev gun tuning menu",
	},
	["tune.export_back"] = {
		en = "Back to stats",
		vi = "Về bảng số",
		context = "Dev gun tuning menu",
	},
	["tune.export_hint"] = {
		en = "Click the text, press Ctrl+A then Ctrl+C. All changed guns are included.",
		vi = "Bấm vào chữ, nhấn Ctrl+A rồi Ctrl+C. Có đủ mọi khẩu đã sửa.",
		context = "Dev gun tuning menu",
	},
	["tune.export_none"] = {
		en = "No gun differs from the original.",
		vi = "Chưa có khẩu nào khác bản gốc.",
		context = "Dev gun tuning menu",
	},
	["tune.field.aim_time"] = {
		en = "Aim time (ms)",
		vi = "Nâng ngắm (ms)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.aim_walk"] = {
		en = "Move speed while aiming (%)",
		vi = "Tốc độ đi khi ngắm (%)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.bleeding"] = {
		en = "Bleeding chance (%)",
		vi = "Tỉ lệ chảy máu (%)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.bloom"] = {
		en = "Bloom per shot (deg)",
		vi = "Nở tâm mỗi phát (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.bloom_max"] = {
		en = "Max bloom (deg)",
		vi = "Nở tâm tối đa (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.bloom_recover"] = {
		en = "Bloom recovery (deg/s)",
		vi = "Tâm thu lại (độ/giây)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.bullet_speed"] = {
		en = "Bullet speed (studs/s)",
		vi = "Tốc độ đạn (stud/giây)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.burst"] = {
		en = "Burst size (rounds)",
		vi = "Số viên một loạt",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.damage"] = {
		en = "Damage per bullet",
		vi = "Sát thương mỗi viên",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.draw"] = {
		en = "Draw (s)",
		vi = "Rút súng (giây)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.falloff_min"] = {
		en = "Lowest damage (%)",
		vi = "Sát thương thấp nhất (%)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.falloff_start"] = {
		en = "Full damage up to (studs)",
		vi = "Đủ sát thương tới (stud)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.falloff_stop"] = {
		en = "Lowest damage from (studs)",
		vi = "Giảm hết mức từ (stud)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.fracture"] = {
		en = "Fracture chance (%)",
		vi = "Tỉ lệ gãy xương (%)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.holster"] = {
		en = "Holster (s)",
		vi = "Cất súng (giây)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.magazine"] = {
		en = "Magazine (rounds)",
		vi = "Băng đạn (viên)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.move"] = {
		en = "Move speed (%)",
		vi = "Tốc độ đi (%)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.noise"] = {
		en = "Gunshot radius (studs)",
		vi = "Tiếng súng (stud)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.pellet_spread"] = {
		en = "Pellet cone (deg)",
		vi = "Độ tỏa chùm chì (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.pellets"] = {
		en = "Pellets per shot",
		vi = "Số viên chì mỗi phát",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.pierce"] = {
		en = "Targets pierced",
		vi = "Số mục tiêu xuyên thêm",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.range"] = {
		en = "Max range (studs)",
		vi = "Tầm xa nhất (stud)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.recoil_recover"] = {
		en = "Recoil recovery (deg/s)",
		vi = "Hồi tâm (độ/giây)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.recoil_side"] = {
		en = "Side recoil (deg)",
		vi = "Giật ngang (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.recoil_side_semi"] = {
		en = "Side recoil, single (deg)",
		vi = "Giật ngang, từng phát (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.recoil_up"] = {
		en = "Vertical recoil (deg)",
		vi = "Giật lên (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.recoil_up_semi"] = {
		en = "Vertical recoil, single (deg)",
		vi = "Giật lên, từng phát (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.reload"] = {
		en = "Reload (s)",
		vi = "Thay đạn (giây)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.rpm"] = {
		en = "Fire rate (rounds/min)",
		vi = "Tốc độ bắn (phát/phút)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.rpm_pump"] = {
		en = "Pump fire rate (rounds/min)",
		vi = "Tốc độ bơm tay (phát/phút)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.spin_up"] = {
		en = "Spin-up (s)",
		vi = "Quay nòng (giây)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.spread_aim"] = {
		en = "Spread, aiming (deg)",
		vi = "Độ lệch khi ngắm (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.spread_sprint"] = {
		en = "Spread, sprinting (deg)",
		vi = "Độ lệch khi chạy (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.spread_stand"] = {
		en = "Spread, hip fire (deg)",
		vi = "Độ lệch không ngắm (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.spread_walk"] = {
		en = "Spread, walking (deg)",
		vi = "Độ lệch khi đi (độ)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.sprint_fire"] = {
		en = "Fire delay after sprint (ms)",
		vi = "Trễ bắn sau khi chạy (ms)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.trauma"] = {
		en = "Trauma chance (%)",
		vi = "Tỉ lệ chấn thương (%)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.field.weight"] = {
		en = "Weight (kg)",
		vi = "Trọng lượng (kg)",
		context = "Dev gun tuning menu: stat row name",
	},
	["tune.fit"] = {
		en = "Fit",
		vi = "Lắp",
		context = "Dev gun tuning menu",
	},
	["tune.fitted"] = {
		en = "fitted {value}",
		vi = "lắp {value}",
		context = "Dev gun tuning menu",
	},
	["tune.forward"] = {
		en = "›",
		vi = "›",
		context = "Dev gun tuning menu: next",
	},
	["tune.group.mg"] = {
		en = "Machine guns",
		vi = "Súng máy",
		context = "Dev gun tuning menu: gun class tab",
	},
	["tune.group.pistol"] = {
		en = "Pistols",
		vi = "Súng lục",
		context = "Dev gun tuning menu: gun class tab",
	},
	["tune.group.rifle"] = {
		en = "Rifles",
		vi = "Súng trường",
		context = "Dev gun tuning menu: gun class tab",
	},
	["tune.group.shotgun"] = {
		en = "Shotguns",
		vi = "Shotgun",
		context = "Dev gun tuning menu: gun class tab",
	},
	["tune.group.smg"] = {
		en = "SMGs",
		vi = "Tiểu liên",
		context = "Dev gun tuning menu: gun class tab",
	},
	["tune.group.sniper"] = {
		en = "Snipers",
		vi = "Bắn tỉa",
		context = "Dev gun tuning menu: gun class tab",
	},
	["tune.load_original"] = {
		en = "Load original",
		vi = "Nạp bản gốc",
		context = "Dev gun tuning menu",
	},
	["tune.loading"] = {
		en = "Loading saved sets…",
		vi = "Đang nạp các bản đã lưu…",
		context = "Dev gun tuning menu",
	},
	["tune.new_set"] = {
		en = "+ New set",
		vi = "+ Bản mới",
		context = "Dev gun tuning menu",
	},
	["tune.no_attachments"] = {
		en = "This gun takes no attachments.",
		vi = "Khẩu này không lắp được phụ kiện.",
		context = "Dev gun tuning menu",
	},
	["tune.remove"] = {
		en = "Remove",
		vi = "Tháo",
		context = "Dev gun tuning menu",
	},
	["tune.save"] = {
		en = "Save",
		vi = "Lưu",
		context = "Dev gun tuning menu",
	},
	["tune.save_set"] = {
		en = "Save set {index}",
		vi = "Lưu Bản {index}",
		context = "Dev gun tuning menu",
	},
	["tune.set"] = {
		en = "Set {index}",
		vi = "Bản {index}",
		context = "Dev gun tuning menu",
	},
	["tune.set_original"] = {
		en = "Original",
		vi = "Gốc",
		context = "Dev gun tuning menu",
	},
	["tune.sets"] = {
		en = "Sets",
		vi = "Bản số",
		context = "Dev gun tuning menu",
	},
	["tune.slot.barrel"] = {
		en = "Barrel",
		vi = "Nòng",
		context = "Dev gun tuning menu: attachment slot heading",
	},
	["tune.slot.magazine"] = {
		en = "Magazine",
		vi = "Băng đạn",
		context = "Dev gun tuning menu: attachment slot heading",
	},
	["tune.slot.muzzle"] = {
		en = "Muzzle",
		vi = "Đầu nòng",
		context = "Dev gun tuning menu: attachment slot heading",
	},
	["tune.slot.sight"] = {
		en = "Sight",
		vi = "Kính",
		context = "Dev gun tuning menu: attachment slot heading",
	},
	["tune.slot.stock"] = {
		en = "Stock",
		vi = "Báng",
		context = "Dev gun tuning menu: attachment slot heading",
	},
	["tune.store_failed"] = {
		en = "Sets cannot be saved this time. Turn on Studio access to API services.",
		vi = "Lần này không lưu lại được. Hãy bật quyền dùng API Services cho Studio.",
		context = "Dev gun tuning menu",
	},
	["tune.tab.accuracy"] = {
		en = "Accuracy",
		vi = "Chính xác",
		context = "Dev gun tuning menu: stat tab",
	},
	["tune.tab.attachments"] = {
		en = "Attachments",
		vi = "Phụ kiện",
		context = "Dev gun tuning menu: stat tab",
	},
	["tune.tab.control"] = {
		en = "Control",
		vi = "Kiểm soát",
		context = "Dev gun tuning menu: stat tab",
	},
	["tune.tab.damage"] = {
		en = "Damage",
		vi = "Sát thương",
		context = "Dev gun tuning menu: stat tab",
	},
	["tune.tab.general"] = {
		en = "General",
		vi = "Chung",
		context = "Dev gun tuning menu: stat tab",
	},
	["tune.tab.handling"] = {
		en = "Handling",
		vi = "Thao tác",
		context = "Dev gun tuning menu: stat tab",
	},
	["tune.tab.stability"] = {
		en = "Stability",
		vi = "Ổn định",
		context = "Dev gun tuning menu: stat tab",
	},
	["tune.tag"] = {
		en = "{gun} · {set}",
		vi = "{gun} · {set}",
		context = "Dev gun tuning menu",
	},
	["tune.tag_off"] = {
		en = "tuning off",
		vi = "đang tắt số đã chỉnh",
		context = "Dev gun tuning menu",
	},
	["tune.tag_state"] = {
		en = "{gun} · {set} · {state}",
		vi = "{gun} · {set} · {state}",
		context = "Dev gun tuning menu: small label while closed",
	},
	["tune.tag_tuned"] = {
		en = "tuned",
		vi = "đã chỉnh",
		context = "Dev gun tuning menu",
	},
	["tune.tag_unsaved"] = {
		en = "tuned, not saved",
		vi = "đã chỉnh, chưa lưu",
		context = "Dev gun tuning menu",
	},
	["tune.take"] = {
		en = "Take this gun",
		vi = "Lấy khẩu này",
		context = "Dev gun tuning menu",
	},
	["tune.title"] = {
		en = "Gun tuning",
		vi = "Menu chỉnh súng",
		context = "Dev gun tuning menu",
	},
	["tune.use_tuned"] = {
		en = "Use tuned numbers",
		vi = "Dùng số đã chỉnh",
		context = "Dev gun tuning menu",
	},
	["watch.dead_title"] = {
		en = "You died",
		vi = "Bạn đã chết",
		context = "Choice panel title after dying while a teammate is still in the raid",
	},
	["watch.leave"] = {
		en = "Back to base",
		vi = "Về căn cứ",
		context = "Button: stop watching, show your summary, go back to base",
	},
	["watch.note"] = {
		en = "Your summary shows when you go back to base.",
		vi = "Tổng kết của bạn hiện khi bạn về căn cứ.",
		context = "Line above the Back to base button while watching",
	},
	["watch.out_title"] = {
		en = "You extracted",
		vi = "Bạn đã rút",
		context = "Choice panel title after extracting while a teammate is still in the raid",
	},
	["watch.still_in"] = {
		en = "{name} is still in the raid.",
		vi = "{name} vẫn đang trong trận.",
		context = "Choice panel line under the title",
	},
	["watch.watch"] = {
		en = "Watch {name}",
		vi = "Xem {name}",
		context = "Button: follow the teammate's view",
	},
	["watch.watching"] = {
		en = "Watching {name}",
		vi = "Đang xem {name}",
		context = "Bar at the top centre while watching a teammate",
	},
	["item_kind.attachment"] = { en = "Attachment", vi = "Phụ kiện súng" },
	["bag.action.attachments"] = { en = "Attachments", vi = "Phụ kiện" },
	["bag.attachments.title"] = { en = "Attachments · {gun}", vi = "Phụ kiện · {gun}" },
	["bag.attachments.empty"] = { en = "Empty", vi = "Trống" },
	["bag.attachments.no_parts"] = {
		en = "No compatible attachments in your backpack",
		vi = "Balo chưa có phụ kiện tương thích",
	},
	["bag.attachments.failed"] = {
		en = "Could not change attachment. Check backpack space and item availability.",
		vi = "Chưa đổi được phụ kiện. Kiểm tra chỗ trống và các món trong balo.",
	},
}

for _, item in require("../Data/DevLoot").list do
	assert(Strings[item.def.nameKey] == nil, item.def.nameKey)
	Strings[item.def.nameKey] = { en = item.en, vi = item.vi }
end
for key, entry in require("./DevItemStrings") do
	assert(Strings[key] == nil, key)
	Strings[key] = entry
end
for key, entry in require("./CatalogGD4Strings") do
	assert(Strings[key] == nil, key)
	Strings[key] = entry
end
local ShopItems = require("../Data/ShopItems")
for _, row in require("../Data/ShopStock") do
	local id = ShopItems.itemId(row.code)
	Strings["item." .. id .. ".name"] = Strings["item." .. id .. ".name"] or { en = row.en or row.vi, vi = row.vi }
end
for key, entry in require("./BuildRoomStrings") do
	Strings[key] = entry
end
for key, entry in require("./CraftStrings") do
	Strings[key] = entry
end
for key, entry in require("./ShopStrings") do
	assert(Strings[key] == nil, key)
	Strings[key] = entry
end

for key, entry in require("./RoomMechanicsStrings") do
	Strings[key] = entry
end

for key, entry in require("./MedicalStrings") do
	Strings[key] = entry
end
for key, entry in require("./ProgressionStrings") do
	Strings[key] = entry
end
for key, entry in require("./QuestStrings") do
	Strings[key] = entry
end

for key, entry in require("./ConsumableStrings") do
	Strings[key] = entry
end
return table.freeze(Strings)

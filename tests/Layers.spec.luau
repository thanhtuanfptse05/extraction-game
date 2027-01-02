--!strict
-- Hàng rào kiến trúc (docs/kien-truc.md mục 5, phiếu GĐ0.7): bốn lớp phụ thuộc một chiều, máu và hồ sơ chỉ ghi ở
-- một cửa, lớp khác không gọi hàm của tệp dữ liệu, luật thuần không dùng engine, hệ thống vệ tinh không gọi thẳng
-- nhau. Mọi mục phải bằng 0: vi phạm làm test này đỏ. Xem cả danh sách: `lune run tools/kien-truc/kiem-toan chi-tiet`.
local fs = require("@lune/fs")

local Lib = require("../tools/kien-truc/lib")
local Lop = require("../tools/kien-truc/lop")

local function show(list: { string }): string
	local head = table.move(list, 1, math.min(#list, 10), 1, {})
	local more = if #list > 10 then `\n      ... và {#list - 10} dòng nữa` else ""
	return "\n      " .. table.concat(head, "\n      ") .. more
end

return function(t)
	t.test("luật gọi giữa các lớp: lớp trên gọi lớp dưới, không ngược lại", function()
		t.ok(Lib.allowed("view", "systems"))
		t.ok(Lib.allowed("view", "core"))
		t.ok(Lib.allowed("systems", "core"))
		t.ok(Lib.allowed("core", "data"))
		t.ok(Lib.allowed("core", "core"))
		t.ok(not Lib.allowed("core", "systems"), "lõi không được gọi hệ thống")
		t.ok(not Lib.allowed("core", "view"), "lõi không được gọi hiển thị")
		t.ok(not Lib.allowed("systems", "view"), "hệ thống không được gọi hiển thị")
	end)

	t.test(
		"lớp dữ liệu chỉ gọi dữ liệu; đồ nghề chỉ gọi đồ nghề và dữ liệu",
		function()
			t.ok(Lib.allowed("data", "data"))
			t.ok(not Lib.allowed("data", "util"))
			t.ok(not Lib.allowed("data", "core"))
			t.ok(Lib.allowed("util", "util"))
			t.ok(Lib.allowed("util", "data"))
			t.ok(not Lib.allowed("util", "core"))
			t.ok(Lib.allowed("core", "util"))
			t.ok(Lib.allowed("view", "util"))
		end
	)

	t.test("điểm vào gọi được mọi lớp, không ai gọi điểm vào", function()
		t.ok(Lib.allowed("entry", "view"))
		t.ok(Lib.allowed("entry", "core"))
		t.ok(not Lib.allowed("view", "entry"))
		t.ok(not Lib.allowed("util", "entry"))
	end)

	t.test("xếp lớp theo tệp thắng xếp lớp theo thư mục, tiền tố dài hơn thắng", function()
		t.eq(Lib.layerOf("src/Shared/Config/Combat.luau"), "data")
		t.eq(Lib.layerOf("src/Shared/Localization/Strings.luau"), "data")
		t.eq(Lib.layerOf("src/Shared/Localization/Format.luau"), "util")
		t.eq(Lib.layerOf("src/Client/UI/BagScreen.luau"), "view")
		t.eq(Lib.layerOf("src/Client/Main.client.luau"), "entry")
		t.eq(Lib.layerOf("src/Server/Core/TransactionService.luau"), "core")
		t.eq(Lib.layerOf("src/Server/Systems/QuestService.luau"), "systems")
		t.eq(Lib.layerOf("src/Server/Presentation/GearVisualService.luau"), "view")
		t.eq(Lib.layerOf("src/Shared/Core/Inventory.luau"), "core")
		t.eq(Lib.layerOf("src/Shared/Systems/Quests.luau"), "systems")
		t.eq(Lib.layerOf("src/Shared/View/BagView.luau"), "view")
		t.eq(Lib.layerOf("src/Shared/Util/Log.luau"), "util")
		t.eq(Lib.layerOf("src/Nowhere/X.luau"), nil)
	end)

	t.test("bỏ chú thích trước khi đọc, lấy trọn biểu thức require có ngoặc lồng", function()
		local code = Lib.stripComments(table.concat({
			"-- require(script.Parent.Ghost)",
			"--[[ require(script.Parent.Ghost2) ]]",
			'local A = require("./A")',
			'local B = require(game:GetService("ReplicatedStorage").Shared.Util.Log)',
		}, "\n"))
		local exprs = Lib.requireExprs(code)
		t.eq(#exprs, 2)
		t.eq(exprs[1], '"./A"')
		t.eq(exprs[2], 'game:GetService("ReplicatedStorage").Shared.Util.Log')
	end)

	t.test("lần được tệp đích của mọi kiểu require đang dùng", function()
		local file = "src/Server/Systems/QuestService.luau"
		local code =
			'local ReplicatedStorage = game:GetService("ReplicatedStorage")\nlocal Shared = ReplicatedStorage:WaitForChild("Shared")\n'
		t.eq(Lib.resolve("script.Parent.Parent.Core.DataService", file, code), "src/Server/Core/DataService.luau")
		t.eq(Lib.resolve("script.Parent.QuestRaidService", file, code), "src/Server/Systems/QuestRaidService.luau")
		t.eq(Lib.resolve("ReplicatedStorage.Shared.Util.Log", file, code), "src/Shared/Util/Log.luau")
		t.eq(Lib.resolve("Shared.Config.Combat", file, code), "src/Shared/Config/Combat.luau")
		t.eq(
			Lib.resolve('game:GetService("ReplicatedStorage").Shared.Contracts.Types', file, code),
			"src/Shared/Contracts/Types.luau"
		)
		t.eq(
			Lib.resolve('"../Contracts/Types"', "src/Shared/Core/Inventory.luau", ""),
			"src/Shared/Contracts/Types.luau"
		)
		t.eq(Lib.resolve("script.Parent.KhongCo", file, code), nil)
	end)

	t.test(
		"nhận ra tệp gọi hàm ghi của trạng thái xấu và thuốc, bỏ qua hàm chỉ đọc",
		function()
			t.eq(Lib.writesEffects("Status.apply(entry.state, id, Config)"), true)
			t.eq(Lib.writesEffects("local cured = Status.cureAll (state)"), true)
			t.eq(Lib.writesEffects("ConsumableBuffs.applyStim(entry.buffs, spec, now)"), true)
			t.eq(Lib.writesEffects("local effects = ConsumableBuffs.compute(entry.buffs, now)"), true)
			t.eq(Lib.writesEffects("HealOverTime.add(entry.hot, amount, rate)"), true)
			t.eq(Lib.writesEffects("local effects = Status.effects(state, active, Config)"), false)
			t.eq(Lib.writesEffects("Status.pack(state); Status.list(state); Status.medUseful(state, use)"), false)
			t.eq(Lib.writesEffects("HealOverTime.pending(state)"), false)
			t.eq(Lib.writesEffects("RaidStatus.apply(x); MyStatus.cure(y)"), false)
		end
	)

	t.test(
		"nhận ra dòng gán thẳng vào hồ sơ, bỏ qua dòng nằm trong giao dịch hoặc cửa hồ sơ",
		function()
			t.eq(Lib.writesProfile("local function f(data)\n\tdata.settings = clean\nend\n"), true)
			t.eq(Lib.writesProfile("local function f(data)\n\tdata.room.level += 1\nend\n"), true)
			t.eq(Lib.writesProfile("local function f(data)\n\tdata.chests[uid] = {}\nend\n"), true)
			t.eq(
				Lib.writesProfile("local function f(data)\n\tif data.money == 0 then\n\t\treturn\n\tend\nend\n"),
				false
			)
			t.eq(
				Lib.writesProfile(
					"local ok = TransactionService.run(player, reason, {}, function(tx)\n\tdata.money -= cost\n\treturn true\nend, data)\n"
				),
				false
			)
			t.eq(
				Lib.writesProfile(
					"TransactionService.run(\n\tplayer,\n\treason,\n\tfunction(tx)\n\t\tif ok then\n\t\t\tdata.money -= cost\n\t\tend\n\tend\n)\n"
				),
				false
			)
			t.eq(
				Lib.writesProfile(
					'DataService.update(player, "settings", function(profile)\n\tprofile.settings = clean\nend)\n'
				),
				false
			)
		end
	)

	-- Phiếu GĐ0.8 phần F: lần ghi đi qua biến trung gian lấy ra từ hồ sơ cũng là ghi hồ sơ.
	t.test("nhận ra lần ghi hồ sơ qua biến trung gian, table.insert, table.remove", function()
		local function f(body: string): string
			return "local function f(player)\n\tlocal data = DataService.get(player)\n" .. body .. "end\n"
		end
		-- Cố tình vi phạm: từng kiểu phải bị bắt.
		t.eq(Lib.writesProfile(f("\tlocal room = data.room\n\troom.level = 2\n")), true)
		t.eq(Lib.writesProfile(f("\tlocal room = data.room\n\troom.level += 1\n")), true)
		t.eq(Lib.writesProfile(f("\tlocal list = data.quests or {}\n\tlist[id] = true\n")), true)
		t.eq(Lib.writesProfile(f("\tlocal list: { string } = data.mailbox\n\ttable.insert(list, stack)\n")), true)
		t.eq(Lib.writesProfile(f("\ttable.insert(data.mailbox, stack)\n")), true)
		t.eq(Lib.writesProfile(f("\tlocal old = table.remove(data.mailbox, 1)\n")), true)
		t.eq(Lib.writesProfile(f("\ttable.clear(data.pendingSale)\n")), true)
		-- Biến lấy từ biến trung gian, và biến của vòng lặp trên một bảng của hồ sơ.
		t.eq(Lib.writesProfile(f("\tlocal room = data.room\n\tlocal st = room.stations\n\tst[kind] = state\n")), true)
		t.eq(Lib.writesProfile(f("\tfor _, chest in data.chests do\n\t\tchest.cells = {}\n\tend\n")), true)
		t.eq(Lib.writesProfile(f("\tfor _, entry in ipairs(data.log) do\n\t\tentry.seen = true\n\tend\n")), true)
		-- Hồ sơ mang tên khác `data`, lấy qua tên tắt của DataService.
		local aliased = "local Data = require(script.Parent.Parent.Core.DataService)\n"
			.. "local function f(player)\n\tlocal d = Data.get(player)\n\td.blueprints = learned\nend\n"
		t.eq(Lib.writesProfile(aliased), true)
		t.eq(#Lib.profileWrites(f("\tlocal room = data.room\n\troom.level = 2\n\troom.name = nil\n")), 2)

		-- Không phải ghi hồ sơ.
		t.eq(Lib.writesProfile(f("\tlocal level = data.room.level\n\tlevel += 1\n")), false) -- gán lại chính biến
		t.eq(Lib.writesProfile(f("\tlocal room = data.room\n\tif room.level == 2 then\n\t\treturn\n\tend\n")), false)
		t.eq(Lib.writesProfile(f("\tlocal copy = table.clone(data.mailbox)\n\ttable.insert(copy, stack)\n")), false)
		-- Hết khối thì biến trung gian hết hiệu lực: tên trùng ở hàm khác không bị bắt nhầm.
		t.eq(
			Lib.writesProfile(
				f("\tlocal room = data.room\n") .. "local function g()\n\tlocal room = {}\n\troom.level = 2\nend\n"
			),
			false
		)
		-- Trong giao dịch hoặc cửa hồ sơ thì được, kể cả khi lời gọi viết trên nhiều dòng hay dùng tên tắt.
		t.eq(
			Lib.writesProfile(
				f(
					"\tlocal pending = data.pendingSale\n\tTransactionService.run(player, reason, {\n\t\tplaces,\n\t}, function(tx)\n\t\ttable.insert(pending, stack)\n\t\treturn true\n\tend)\n"
				)
			),
			false
		)
		t.eq(
			Lib.writesProfile(
				"local Tx = require(script.Parent.Parent.Core.TransactionService)\n"
					.. f(
						"\tlocal box = data.mailbox\n\tTx.run(player, reason, places, function(tx)\n\t\ttable.insert(box, stack)\n\tend)\n"
					)
			),
			false
		)
		t.eq(
			Lib.writesProfile(
				f(
					'\tlocal room = data.room\n\tDataService.update(player, "room", function(profile)\n\t\troom.level = 2\n\tend)\n'
				)
			),
			false
		)
	end)

	t.test("bảng xếp lớp không còn tên tệp đã xóa hay đổi tên", function()
		local missing: { string } = {}
		for path in Lop.modules do
			if not fs.isFile(path) then
				table.insert(missing, path)
			end
		end
		for _, path in Lop.engine do
			if not fs.isFile(path) then
				table.insert(missing, path)
			end
		end
		for _, paths in Lop.gates :: { [string]: { string } } do
			for _, path in paths do
				if not fs.isFile(path) then
					table.insert(missing, path)
				end
			end
		end
		for _, paths in Lop.features :: { [string]: { string } } do
			for _, path in paths do
				if not fs.isFile(path) then
					table.insert(missing, path)
				end
			end
		end
		t.ok(#missing == 0, `tools/kien-truc/lop.luau ghi tệp không tồn tại:{show(missing)}`)
	end)

	t.test("máy dò hàm của tệp dữ liệu: thấy hàm đưa ra ngoài và tên biến của module", function()
		local data = table.concat({
			"local Keys = {}",
			"local function build(x) return x end",
			"function Keys.inputFor(action) return build(action) end",
			"Keys.other = function(a) return a end",
			"return Keys",
		}, "\n")
		local names = Lib.exportedFunctions(data)
		table.sort(names)
		t.eq(table.concat(names, ","), "inputFor,other")
		local user = table.concat({
			"local Keys = require(ReplicatedStorage.Shared.Config.Keys)",
			'local byId = require("../Data/Items").byId',
			'local Both = if script then require(script.Parent.A) else require("./A")',
		}, "\n")
		local got: { string } = {}
		for _, alias in Lib.requireAliases(user) do
			table.insert(got, alias.name)
		end
		t.eq(table.concat(got, ","), "Keys,Both,Both")
	end)

	t.test(
		"nhóm tính năng: chỉ gồm tệp của lớp Hệ thống phía server, mỗi tệp một nhóm",
		function()
			local seen: { [string]: string } = {}
			local wrong: { string } = {}
			for name, paths in Lop.features :: { [string]: { string } } do
				t.ok(#paths >= 2, `nhóm {name} phải có từ hai tệp`)
				for _, path in paths do
					if string.sub(path, 1, #"src/Server/Systems/") ~= "src/Server/Systems/" then
						table.insert(wrong, `{path} (nhóm {name}) không nằm trong src/Server/Systems`)
					elseif seen[path] then
						table.insert(wrong, `{path} nằm ở hai nhóm: {seen[path]} và {name}`)
					end
					seen[path] = name
				end
			end
			t.ok(#wrong == 0, show(wrong))
			t.ok(Lib.sameFeature("src/Server/Systems/QuestRaidService.luau", "src/Server/Systems/QuestService.luau"))
			t.ok(not Lib.sameFeature("src/Server/Systems/ShopService.luau", "src/Server/Systems/QuestService.luau"))
			t.ok(not Lib.sameFeature("src/Server/Systems/ShopService.luau", "src/Server/Systems/StashService.luau"))
		end
	)

	local scan = Lib.scan("src")

	t.test("mọi tệp trong src/ đều đã xếp lớp", function()
		t.ok(
			#scan.unassigned == 0,
			`tệp chưa có trong tools/kien-truc/lop.luau (thêm vào đúng lớp):{show(scan.unassigned)}`
		)
	end)

	t.test("mọi lệnh require đều lần ra tệp đích", function()
		t.ok(
			#scan.unresolved == 0,
			`không lần ra tệp đích, viết require theo một trong các kiểu đang dùng:{show(
				scan.unresolved
			)}`
		)
	end)

	-- Danh sách nền đã xóa khi xong đợt 7 của phiếu GĐ0.7: từ nay mọi mục phải bằng 0, không còn chỗ ghi nợ.
	local checks: { { string | { string } } } = {
		{ "lớp dưới gọi lớp trên", scan.requires },
		{ "ghi thẳng máu ngoài đường ống", scan.healthWriters },
		{ "ghi thẳng trạng thái xấu, thuốc ngoài cửa EffectService", scan.effectWriters },
		{ "ghi thẳng hồ sơ ngoài giao dịch và DataService.update", scan.profileWriters },
		{ "hàm của tệp dữ liệu bị lớp trên gọi", scan.dataFunctions },
		{ "luật thuần dùng engine", scan.engineInPure },
		{ "hệ thống vệ tinh gọi thẳng nhau", scan.systemsCross },
	}
	for _, check in checks do
		local name = check[1] :: string
		local found = check[2] :: { string }
		t.test(`không có vi phạm: {name}`, function()
			t.ok(#found == 0, `vi phạm kiến trúc, sửa code:{show(found)}`)
		end)
	end
end

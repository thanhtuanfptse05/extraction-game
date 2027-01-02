--!strict
-- Tách hai place (GĐ0.5): quyết vai của place, khai báo Places của module, hai file project Rojo.
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local Config = require("../src/Shared/Config/Places")
local PlaceRole = require("../src/Shared/Util/PlaceRole")

local BASE = Config.dev.base
local RAID = Config.dev.raid

-- Các nhóm thư mục mà Loader nạp chung một lượt (server: ba thư mục lớp; client: Controllers),
-- và module ở đó bắt buộc chạy ở mọi place.
local SERVER_LAYERS = { "Core", "Systems", "Presentation" }
local FOLDERS = {
	{ "src/Server/Core", "src/Server/Systems", "src/Server/Presentation" },
	{ "src/Client/Controllers" },
}
local EVERY_PLACE = {
	"DataService",
	"ErrorReportService",
	"PlaceService",
	"ErrorReportController",
	"VersionLabelController",
}

type Module = { name: string, places: { string }?, requires: { string } }

local function readModules(folders: { string }): { [string]: Module }
	local modules: { [string]: Module } = {}
	for _, folder in folders do
		for _, file in fs.readDir(folder) do
			local name = string.match(file, "^(.+)%.luau$")
			if name then
				local source = fs.readFile(`{folder}/{file}`)
				local places: { string }? = nil
				local list = string.match(source, "Places%s*=%s*(%b{})")
				if list then
					local found = {}
					for role in string.gmatch(list, '"([^"]*)"') do
						table.insert(found, role)
					end
					places = found
				end
				local requires = {}
				-- Cùng thư mục lớp: script.Parent.X. Khác thư mục lớp: script.Parent.Parent.<Lớp>.X.
				for other in string.gmatch(source, "require%(script%.Parent%.([%w_]+)%)") do
					table.insert(requires, other)
				end
				for layer, other in string.gmatch(source, "require%(script%.Parent%.Parent%.([%w_]+)%.([%w_]+)%)") do
					if table.find(SERVER_LAYERS, layer) then
						table.insert(requires, other)
					end
				end
				assert(modules[name] == nil, `hai module trùng tên {name}`)
				modules[name] = { name = name, places = places, requires = requires }
			end
		end
	end
	return modules
end

local function roleSet(places: { string }?): { [string]: boolean }
	local set = {}
	for _, role in places or PlaceRole.ROLES :: { string } do
		set[role] = true
	end
	return set
end

-- So sánh sâu hai giá trị JSON đã giải mã.
local function same(a: any, b: any): boolean
	if type(a) ~= type(b) then
		return false
	end
	if type(a) ~= "table" then
		return a == b
	end
	for key, value in a do
		if not same(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

local function readProject(path: string): any
	return serde.decode("json", fs.readFile(path))
end

return function(t)
	t.test("Config: Place ID game Dev khác 0 và khác nhau", function()
		t.ok(BASE ~= 0 and RAID ~= 0, "game Dev phải có Place ID")
		t.ok(BASE ~= RAID, "hai place phải khác nhau")
		t.ok(PlaceRole.isRole(Config.fallbackRole), "vai mặc định phải hợp lệ")
	end)

	t.test("vai theo PlaceId; PlaceId 0 không khớp ô 0 của game chính", function()
		t.eq(PlaceRole.ofPlaceId(Config, BASE), "base")
		t.eq(PlaceRole.ofPlaceId(Config, RAID), "raid")
		t.eq(PlaceRole.ofPlaceId(Config, 123), nil)
		t.eq(Config.main.base, 0)
		t.eq(PlaceRole.ofPlaceId(Config, 0), nil)
	end)

	t.test("server thật: Config thắng file place, có cảnh báo khi lệch", function()
		local role, note = PlaceRole.resolve(Config, BASE, "base", false)
		t.eq(role, "base")
		t.eq(note, nil)
		role, note = PlaceRole.resolve(Config, BASE, "raid", false)
		t.eq(role, "base", "đưa nhầm file place trận lên place căn cứ vẫn chạy căn cứ")
		t.ok(note ~= nil, "phải cảnh báo khi lệch")
		role = PlaceRole.resolve(Config, RAID, nil, false)
		t.eq(role, "raid")
	end)

	t.test("server thật: place lạ theo file place, không có thì vai mặc định", function()
		local role, note = PlaceRole.resolve(Config, 555, "base", false)
		t.eq(role, "base")
		t.eq(note, nil)
		role, note = PlaceRole.resolve(Config, 555, nil, false)
		t.eq(role, "raid")
		t.ok(note ~= nil, "phải cảnh báo khi không rõ vai")
	end)

	t.test("Studio: file place thắng Config", function()
		local role, note = PlaceRole.resolve(Config, BASE, "raid", true)
		t.eq(role, "raid", "serve default.project.json vào place căn cứ vẫn chơi được chặng A")
		t.eq(note, nil)
		t.eq((PlaceRole.resolve(Config, RAID, "base", true)), "base")
		t.eq((PlaceRole.resolve(Config, BASE, nil, true)), "base")
		t.eq((PlaceRole.resolve(Config, 0, nil, true)), "raid")
	end)

	t.test("PlaceRole sai trong file place: bỏ qua, có cảnh báo", function()
		local role, note = PlaceRole.resolve(Config, 0, "Base", true)
		t.eq(role, "raid")
		t.ok(note ~= nil and string.find(note, "không hợp lệ", 1, true) ~= nil, "phải báo không hợp lệ")
		role = PlaceRole.resolve(Config, RAID, 5, false)
		t.eq(role, "raid")
	end)

	t.test("vai mặc định hỏng trong Config thì về raid", function()
		local config = table.clone(Config)
		config.fallbackRole = "lobby"
		t.eq((PlaceRole.resolve(config, 0, nil, true)), "raid")
	end)

	t.test("runsIn: không khai báo thì chạy mọi place", function()
		t.eq((PlaceRole.runsIn(nil, "base")), true)
		t.eq((PlaceRole.runsIn(nil, "raid")), true)
		t.eq((PlaceRole.runsIn(nil, nil)), true)
	end)

	t.test("runsIn: chỉ chạy ở vai đã khai báo", function()
		t.eq((PlaceRole.runsIn({ "raid" }, "raid")), true)
		t.eq((PlaceRole.runsIn({ "raid" }, "base")), false)
		t.eq((PlaceRole.runsIn({ "base", "raid" }, "base")), true)
		t.eq((PlaceRole.runsIn({ "raid" }, nil)), true, "Loader không kèm vai thì chạy hết")
	end)

	t.test("runsIn: khai báo sai thì không chạy và báo lỗi", function()
		for _, bad in { {}, { "riad" }, { "Raid" }, "raid", 1, { raid = true } } :: { any } do
			local runs, problem = PlaceRole.runsIn(bad, "raid")
			t.eq(runs, false, `{tostring(bad)} không được chạy`)
			t.ok(problem ~= nil, `{tostring(bad)} phải báo lỗi`)
		end
	end)

	t.test("mọi Service, Controller khai báo Places hợp lệ", function()
		for _, folder in FOLDERS do
			for name, module in readModules(folder) do
				local runs, problem = PlaceRole.runsIn(module.places, nil)
				t.ok(runs and problem == nil, `{table.concat(folder, ", ")}: {name}: {problem or ""}`)
			end
		end
	end)

	t.test("module chạy ở đâu thì module nó require cũng chạy ở đó", function()
		for _, folder in FOLDERS do
			local modules = readModules(folder)
			for name, module in modules do
				local need = roleSet(module.places)
				for _, other in module.requires do
					local dependency = modules[other]
					t.ok(dependency ~= nil, `{name} require {other} không có trong {table.concat(folder, ", ")}`)
					local have = roleSet((dependency :: Module).places)
					for role in need do
						t.ok(have[role], `{name} chạy ở place {role} nhưng {other} thì không`)
					end
				end
			end
		end
	end)

	t.test("module chung chạy ở mọi place; trận và căn cứ có module riêng", function()
		local all: { [string]: Module } = {}
		for _, folder in FOLDERS do
			for name, module in readModules(folder) do
				all[name] = module
			end
		end
		for _, name in EVERY_PLACE do
			t.ok(all[name] ~= nil, `thiếu {name}`)
			t.eq(all[name].places, nil, `{name} phải chạy ở mọi place`)
		end
		t.ok(roleSet(all.RaidService.places).base == nil, "RaidService chỉ ở place trận")
		t.ok(roleSet(all.BaseMapService.places).raid == nil, "BaseMapService chỉ ở place căn cứ")
		t.ok(roleSet(all.RaidGateService.places).raid == nil, "RaidGateService chỉ ở place căn cứ")
		t.ok(roleSet(all.RaidGateController.places).raid == nil, "RaidGateController chỉ ở place căn cứ")
	end)

	t.test("hai file project Rojo chỉ khác vai, tên, cổng", function()
		local raid = readProject("default.project.json")
		local base = readProject("base.project.json")
		t.eq(raid.tree.ReplicatedStorage.PlaceRole["$className"], "StringValue")
		t.eq(raid.tree.ReplicatedStorage.PlaceRole["$properties"].Value, "raid")
		t.eq(base.tree.ReplicatedStorage.PlaceRole["$properties"].Value, "base")
		t.ok(
			base.servePort ~= nil and base.servePort ~= (raid.servePort or 34872),
			"hai place phải serve ở hai cổng"
		)
		t.ok(raid.name ~= base.name, "hai place phải khác tên")

		raid.tree.ReplicatedStorage.PlaceRole = nil
		base.tree.ReplicatedStorage.PlaceRole = nil
		t.ok(
			same(raid.tree, base.tree),
			"cây của hai place phải giống nhau (sửa một file thì sửa cả file kia)"
		)
		raid.name, base.name, raid.servePort, base.servePort, raid.tree, base.tree = nil, nil, nil, nil, nil, nil
		t.ok(same(raid, base), "ngoài tên, cổng, cây thì hai file không được khác nhau")
	end)
end

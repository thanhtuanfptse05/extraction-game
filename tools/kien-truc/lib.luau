--!strict
-- Đọc code trong src/ và tìm chỗ phá luật kiến trúc (docs/kien-truc.md mục 5, phiếu GĐ0.7).
-- Chạy bằng Lune. Dùng ở tests/Layers.spec.luau và tools/kien-truc/kiem-toan.luau.
--
-- Bốn phép kiểm:
--   requires      tệp ở lớp dưới gọi tệp ở lớp trên (bảng xếp lớp: tools/kien-truc/lop.luau).
--   profileWriters tệp server gán thẳng vào hồ sơ (`data.x = ...`) ngoài giao dịch và ngoài cửa hồ sơ (Lop.gates.profile).
--   effectWriters tệp gọi hàm ghi của Status, ConsumableBuffs, HealOverTime mà không phải cửa trạng thái (Lop.gates.effects).
--   healthWriters tệp ghi thẳng `.Health =` hay `.MaxHealth =` của Humanoid mà không phải cửa ghi máu (Lop.gates.health).
--   dataFunctions hàm của một tệp ở lớp data mà tệp ở lớp khác gọi: "tệp dữ liệu: tên hàm <- tệp gọi". Hàm chỉ để
--                 dựng bảng lúc nạp (hàm local, hoặc hàm chỉ các tệp dữ liệu khác gọi) thì được.
--   engineInPure  tệp dùng chung ở lớp core, systems dùng engine mà không nằm trong danh sách cho phép.
--   systemsCross  service ở lớp systems gọi thẳng service systems thuộc tính năng khác (cùng nhóm trong
--                 `Lop.features` thì được).

local fs = require("@lune/fs")

local Lop = require("./lop")

export type Layer = Lop.Layer

export type Scan = {
	files: number,
	requires: { string }, -- "tệp gọi -> tệp bị gọi"
	healthWriters: { string },
	effectWriters: { string },
	profileWriters: { string },
	dataFunctions: { string },
	engineInPure: { string },
	systemsCross: { string }, -- "service gọi -> service bị gọi"
	unresolved: { string }, -- "tệp: biểu thức require không lần ra tệp đích"
	unassigned: { string }, -- tệp chưa có trong bảng xếp lớp
}

local Lib = {}

local EXTERNAL = "<ngoài repo>"
Lib.EXTERNAL = EXTERNAL
local SERVER = "src/Server/"

local RANK: { [string]: number } = { data = 1, core = 2, systems = 3, view = 4 }

-- Lớp `from` có được gọi lớp `to` không.
function Lib.allowed(from: Layer, to: Layer): boolean
	if to == "entry" then
		return false
	end
	if from == "entry" then
		return true
	end
	if from == "data" then
		return to == "data"
	end
	if from == "util" then
		return to == "util" or to == "data"
	end
	if to == "util" then
		return true
	end
	return RANK[to] <= RANK[from]
end

function Lib.layerOf(path: string): Layer?
	local exact = Lop.modules[path]
	if exact then
		return exact
	end
	local best: Layer? = nil
	local bestLen = 0
	for prefix, layer in Lop.folders do
		if #prefix > bestLen and string.sub(path, 1, #prefix) == prefix then
			best = layer
			bestLen = #prefix
		end
	end
	return best
end

local function walk(dir: string, out: { string })
	for _, name in fs.readDir(dir) do
		local path = `{dir}/{name}`
		if fs.isDir(path) then
			walk(path, out)
		elseif string.match(name, "%.luau$") then
			table.insert(out, path)
		end
	end
end

function Lib.listFiles(root: string): { string }
	local out: { string } = {}
	walk(root, out)
	table.sort(out)
	return out
end

-- Bỏ chú thích để không đếm nhầm chữ trong chú thích.
function Lib.stripComments(source: string): string
	local text = string.gsub(source, "%-%-%[(=*)%[.-%]%1%]", "")
	text = string.gsub(text, "%-%-[^\n]*", "")
	return text
end

local function dirname(path: string): string
	return (string.match(path, "^(.*)/[^/]*$")) or ""
end

local function normalize(path: string): string
	local parts: { string } = {}
	for part in string.gmatch(path, "[^/]+") do
		if part == ".." then
			table.remove(parts)
		elseif part ~= "." then
			table.insert(parts, part)
		end
	end
	return table.concat(parts, "/")
end

type IsFile = (path: string) -> boolean

local function asFile(path: string, isFile: IsFile?): string?
	local check: IsFile = isFile or fs.isFile
	if check(`{path}.luau`) then
		return `{path}.luau`
	end
	if check(`{path}/init.luau`) then
		return `{path}/init.luau`
	end
	return nil
end

-- Các biểu thức `require(...)` trong một tệp, đã bỏ chú thích. Đếm ngoặc để lấy trọn biểu thức.
function Lib.requireExprs(code: string): { string }
	local out: { string } = {}
	local from = 1
	while true do
		local s, e = string.find(code, "%f[%w_]require%s*%(", from)
		if not s or not e then
			break
		end
		local depth = 1
		local i = e + 1
		while i <= #code and depth > 0 do
			local ch = string.sub(code, i, i)
			if ch == "(" then
				depth += 1
			elseif ch == ")" then
				depth -= 1
			end
			i += 1
		end
		table.insert(out, string.sub(code, e + 1, i - 2))
		from = i
	end
	return out
end

-- Đưa các cách viết về dạng chuỗi tên nối bằng dấu chấm.
-- Tệp thuộc nhóm tính năng nào (Lop.features); nil: không thuộc nhóm nào.
local featureOf: { [string]: string } = {}
for name, paths in Lop.features :: { [string]: { string } } do
	for _, path in paths do
		featureOf[path] = name
	end
end

function Lib.sameFeature(a: string, b: string): boolean
	return featureOf[a] ~= nil and featureOf[a] == featureOf[b]
end

local function dotted(expr: string): string
	local text = string.gsub(expr, "%s+", "")
	text = string.gsub(text, 'game:GetService%("([%w_]+)"%)', "%1")
	text = string.gsub(text, ':WaitForChild%("([%w_]+)"[^%)]*%)', ".%1")
	text = string.gsub(text, ':FindFirstChild%("([%w_]+)"[^%)]*%)', ".%1")
	text = string.gsub(text, "::[%w_]+$", "")
	return text
end

-- Lần một biểu thức instance về đường dẫn trong repo (không có đuôi .luau).
local function resolveInstance(expr: string, file: string, code: string, depth: number): string?
	if depth > 4 then
		return nil
	end
	local text = dotted(expr)
	if not string.match(text, "^[%w_%.]+$") then
		return nil
	end
	local tokens: { string } = string.split(text, ".")
	local head = tokens[1]
	local current: string?
	if head == "script" then
		current = string.gsub(file, "%.luau$", "")
	elseif head == "ReplicatedStorage" then
		current = "<RS>"
	elseif head == "ServerScriptService" then
		current = "<SSS>"
	else
		-- Biến cục bộ trỏ tới một thư mục: `local Shared = ReplicatedStorage.Shared`.
		local defined = string.match(code, `local%s+{head}%s*=%s*([^\n]+)`)
			or string.match(code, `local%s+{head}%s*:%s*[%w_]+%s*=%s*([^\n]+)`)
		if not defined then
			return nil
		end
		current = resolveInstance(defined, file, code, depth + 1)
	end
	for index = 2, #tokens do
		local token = tokens[index]
		if current == nil or current == EXTERNAL then
			return current
		end
		if token == "Parent" then
			current = dirname(current)
		elseif current == "<RS>" then
			current = if token == "Shared" then "src/Shared" else EXTERNAL
		elseif current == "<SSS>" then
			current = if token == "Server" then "src/Server" else EXTERNAL
		else
			current = `{current}/{token}`
		end
	end
	return current
end

-- Tệp đích của một biểu thức require. Trả về đường dẫn tệp, EXTERNAL, hoặc nil khi không lần ra.
-- `isFile`: cách hỏi "tệp này có không". Mặc định hỏi ổ đĩa; tools/kien-truc/chuyen.luau đưa vào một cây tệp giả
-- để lần require theo vị trí trước hoặc sau khi chuyển thư mục.
function Lib.resolve(expr: string, file: string, code: string, isFile: IsFile?): string?
	local literal = string.match(expr, '^%s*"([^"]+)"%s*$')
	if literal then
		if string.sub(literal, 1, 1) == "@" then
			return EXTERNAL
		end
		return asFile(normalize(`{dirname(file)}/{literal}`), isFile)
	end
	local path = resolveInstance(expr, file, code, 0)
	if path == nil or path == EXTERNAL then
		return path
	end
	return asFile(path, isFile)
end

-- Tên các hàm mà một tệp đưa ra ngoài: `function M.ten(`, `function M:ten(`, `M.ten = function(`.
function Lib.exportedFunctions(code: string): { string }
	local names: { string } = {}
	local seen: { [string]: boolean } = {}
	local function add(name: string)
		if not seen[name] then
			seen[name] = true
			table.insert(names, name)
		end
	end
	for name in string.gmatch(code, "%f[%w_]function%s+[%w_]+[%.:]([%w_]+)%s*%(") do
		add(name)
	end
	for name in string.gmatch(code, "[%w_]+%.([%w_]+)%s*=%s*function%s*%(") do
		add(name)
	end
	return names
end

-- Các tên mà một tệp đặt cho module nó require: { tên biến, biểu thức require }. Chỉ tính dòng
-- `local Ten = require(...)` lấy cả module (không lấy một trường con như `require(...).byId`).
function Lib.requireAliases(code: string): { { name: string, expr: string } }
	local out: { { name: string, expr: string } } = {}
	for _, line in string.split(code, "\n") do
		local name, rhs = string.match(line, "^%s*local%s+([%w_]+)[^=]*=%s*(.+)$")
		if name and rhs and string.find(rhs, "%f[%w_]require%s*%(") then
			local tail = string.match(rhs, "%)([^%)]*)$") or ""
			if not string.find(tail, "^%s*%.") then
				for _, expr in Lib.requireExprs(rhs) do
					table.insert(out, { name = name, expr = expr })
				end
			end
		end
	end
	return out
end

local function usesEngine(code: string): boolean
	return string.find(code, "game:GetService", 1, true) ~= nil
		or string.find(code, "Instance%.new") ~= nil
		or string.find(code, "%f[%w_]workspace%f[^%w_]") ~= nil
		or string.find(code, "%f[%w_]game%.") ~= nil
end

local function writesHealth(code: string): boolean
	return string.find(code, "%.Health%s*[%+%-]?=[^=]") ~= nil or string.find(code, "%.MaxHealth%s*[%+%-]?=[^=]") ~= nil
end

-- Hàm ghi của ba module luật trạng thái và thuốc. Chỉ cửa trạng thái (Shared/Core/Effects) được gọi; nơi khác gửi
-- lệnh vào cửa (Server/Core/EffectService) và đọc lại bằng các hàm chỉ đọc (Status.effects, Status.pack...).
local EFFECT_WRITES: { [string]: { string } } = {
	Status = { "apply", "cure", "cureAll", "applyMed", "clear", "step", "unpack" },
	ConsumableBuffs = { "applyStim", "applyEnergyTonic", "clearAll", "step", "compute" },
	HealOverTime = { "add", "clear", "step" },
}

function Lib.writesEffects(code: string): boolean
	for module, names in EFFECT_WRITES do
		for _, name in names do
			if string.find(code, `%f[%w_]{module}%.{name}%s*%(`) ~= nil then
				return true
			end
		end
	end
	return false
end

-- Tệp có dòng gán thẳng vào hồ sơ (`data.x = ...`, `data.x.y += ...`) nằm ngoài một giao dịch
-- (`TransactionService.run(`) và ngoài cửa hồ sơ (`.update(`). Dò theo thụt lề: dòng gán được tính là nằm trong
-- đường ống khi một dòng bao ngoài nó mở một trong hai lời gọi đó. Không thấy được lần sửa qua bảng con đã lấy ra
-- biến khác (`local racks = data.racks; racks[uid] = ...`).
-- Các dòng ghi thẳng vào hồ sơ ngoài giao dịch và ngoài cửa hồ sơ: "số dòng: nội dung". Nhận ra ba kiểu ghi:
--   * gán vào hồ sơ: `data.x = ...`, `data.x[k] += ...` (`data` là tên quy ước; biến lấy từ `DataService.get(` cũng tính);
--   * gán qua biến trung gian lấy ra từ hồ sơ: `local room = data.room` rồi `room.level = 2`; biến của vòng lặp trên
--     một bảng của hồ sơ (`for _, entry in data.list do`) cũng là biến trung gian, và biến lấy từ biến trung gian cũng vậy;
--   * `table.insert`, `table.remove`, `table.clear`, `table.sort` lên hồ sơ hay lên biến trung gian.
-- Biến trung gian có hiệu lực tới hết khối khai báo nó (đo bằng độ thụt dòng; mã đã qua stylua). Gán lại chính biến
-- đó (`room = nil`, `count += 1`) không phải ghi hồ sơ.
function Lib.profileWrites(source: string): { string }
	local lines = string.split(source, "\n")
	local function indent(line: string): number
		return #(string.match(line, "^[\t ]*") :: string)
	end
	-- Tên đang trỏ vào hồ sơ và độ thụt của khối nó sống trong đó.
	local names: { [string]: number } = { data = -1 }
	local function rooted(expr: string): boolean
		local head, follow = string.match(expr, "^([%a_][%w_]*)%s*([%.%[]?)")
		return head ~= nil and names[head] ~= nil and follow ~= ""
	end
	-- Tên mà tệp này đặt cho TransactionService (`local Tx = require(...TransactionService)`).
	local runCalls: { string } = { "TransactionService.run(", "Transactions.run(" }
	for alias in string.gmatch(source, "local%s+([%a_][%w_]*)%s*=%s*require%([^\n]-TransactionService%)") do
		table.insert(runCalls, alias .. ".run(")
	end
	local function opensGate(line: string): boolean
		if string.find(line, ".update(", 1, true) then
			return true
		end
		for _, call in runCalls do
			if string.find(line, call, 1, true) then
				return true
			end
		end
		return false
	end
	-- Dòng `index` có nằm trong hàm đưa cho giao dịch hay cửa hồ sơ không: lần ngược lên các dòng thụt ít hơn. Lời gọi
	-- viết trên nhiều dòng (`run(player, {` ... `}, function(tx)`) thì dòng mở đầu của nó thụt ngang dòng `}, function`.
	local function insideGate(index: number): boolean
		local level = indent(lines[index])
		local head: number? = nil -- đang tìm dòng mở đầu của một lời gọi nhiều dòng ở độ thụt này
		for back = index - 1, 1, -1 do
			local above = lines[back]
			if not string.match(above, "%S") then
				continue
			end
			local depth = indent(above)
			if head ~= nil and depth == head and not string.match(above, "^%s*[%}%)%]]") then
				if opensGate(above) then
					return true
				end
				head = nil
			end
			if depth < level then
				level = depth
				head = nil
				if opensGate(above) then
					return true
				end
				if string.match(above, "^%s*[%}%)%]]") then
					head = depth
				elseif level == 0 then
					return false
				end
			end
		end
		return false
	end
	-- Tên mà tệp này đặt cho DataService: biến lấy từ `<tên>.get(` là hồ sơ.
	local getCalls: { string } = { "DataService.get(" }
	for alias in string.gmatch(source, "local%s+([%a_][%w_]*)%s*=%s*require%([^\n]-DataService%)") do
		table.insert(getCalls, alias .. ".get(")
	end
	local function readsProfile(value: string): boolean
		for _, call in getCalls do
			if string.sub(value, 1, #call) == call then
				return true
			end
		end
		return false
	end
	local found: { string } = {}
	for index, line in lines do
		if not string.match(line, "%S") or string.match(line, "^%s*%-%-") then
			continue
		end
		local level = indent(line)
		for name, scope in names do
			if scope > level then
				names[name] = nil -- khối khai báo biến này đã đóng
			end
		end
		local code = string.gsub(line, "%-%-.*$", "")

		-- Biến trung gian mới.
		local name, value = string.match(code, "^%s*local%s+([%a_][%w_]*)[^=]-=%s*(.+)$")
		if name and value then
			if readsProfile(value) or rooted(value) then
				names[name] = level
			elseif names[name] ~= nil and name ~= "data" then
				names[name] = nil -- cùng tên nhưng nay trỏ vào thứ khác
			end
		end
		local _, item, list = string.match(code, "^%s*for%s+([%a_][%w_]*)%s*,%s*([%a_][%w_]*)%s+in%s+(.-)%s+do%s*$")
		if item and list then
			local inner = string.match(list, "^i?pairs%((.+)%)$") or list
			if rooted(inner) or names[inner] ~= nil then
				names[item] = level + 1
			end
		end

		-- Ghi.
		local isWrite = false
		local target = string.match(code, "^%s*([%a_][%w_]*)[%.%[][^=]-%s*[%+%-%*/%%%^]?=[^=]")
			or string.match(code, "^%s*([%a_][%w_]*)[%.%[][^=]-%s*%.%.=")
		if target and names[target] ~= nil then
			isWrite = true
		end
		for fn, arg in string.gmatch(code, "table%.(%a+)%(%s*([%a_][%w_]*)") do
			if (fn == "insert" or fn == "remove" or fn == "clear" or fn == "sort") and names[arg] ~= nil then
				isWrite = true
			end
		end
		if isWrite and not insideGate(index) then
			local text = string.gsub(line, "^%s+", "")
			table.insert(found, `{index}: {text}`)
		end
	end
	return found
end

function Lib.writesProfile(source: string): boolean
	return #Lib.profileWrites(source) > 0
end

function Lib.scan(root: string): Scan
	local engineAllowed: { [string]: boolean } = {}
	for _, path in Lop.engine do
		engineAllowed[path] = true
	end

	local result: Scan = {
		files = 0,
		requires = {},
		healthWriters = {},
		effectWriters = {},
		profileWriters = {},
		dataFunctions = {},
		engineInPure = {},
		systemsCross = {},
		unresolved = {},
		unassigned = {},
	}
	local dataExports: { [string]: { string } } = {}
	local dataUses: { { file: string, code: string, name: string, target: string } } = {}
	for _, file in Lib.listFiles(root) do
		result.files += 1
		local code = Lib.stripComments(fs.readFile(file))
		local layer = Lib.layerOf(file)
		if layer == nil then
			table.insert(result.unassigned, file)
			continue
		end

		local seen: { [string]: boolean } = {}
		for _, expr in Lib.requireExprs(code) do
			local target = Lib.resolve(expr, file, code)
			if target == nil then
				table.insert(result.unresolved, `{file}: {dotted(expr)}`)
			elseif target ~= EXTERNAL and not seen[target] then
				seen[target] = true
				local targetLayer = Lib.layerOf(target)
				if targetLayer == nil then
					table.insert(result.unassigned, target)
				elseif not Lib.allowed(layer, targetLayer) then
					table.insert(result.requires, `{file} -> {target}`)
				elseif
					layer == "systems"
					and targetLayer == "systems"
					and string.sub(file, 1, #SERVER) == SERVER
					and string.sub(target, 1, #SERVER) == SERVER
					and not Lib.sameFeature(file, target)
				then
					table.insert(result.systemsCross, `{file} -> {target}`)
				end
			end
		end

		if
			string.sub(file, 1, #SERVER) == SERVER
			and not table.find(Lop.gates.profile, file)
			and Lib.writesProfile(code)
		then
			table.insert(result.profileWriters, file)
		end
		if writesHealth(code) and not table.find(Lop.gates.health, file) then
			table.insert(result.healthWriters, file)
		end
		if Lib.writesEffects(code) and not table.find(Lop.gates.effects, file) then
			table.insert(result.effectWriters, file)
		end
		if layer == "data" then
			dataExports[file] = Lib.exportedFunctions(code)
		else
			for _, alias in Lib.requireAliases(code) do
				local target = Lib.resolve(alias.expr, file, code)
				if target and target ~= EXTERNAL and Lib.layerOf(target) == "data" then
					table.insert(dataUses, { file = file, code = code, name = alias.name, target = target })
				end
			end
		end
		if
			(layer == "core" or layer == "systems")
			and string.sub(file, 1, 11) == "src/Shared/"
			and not engineAllowed[file]
			and usesEngine(code)
		then
			table.insert(result.engineInPure, file)
		end
	end
	local seenUse: { [string]: boolean } = {}
	for _, use in dataUses do
		for _, fn in dataExports[use.target] or {} do
			if string.find(use.code, "%f[%w_]" .. use.name .. "%." .. fn .. "%f[^%w_]") then
				local line = `{use.target}: {fn} <- {use.file}`
				if not seenUse[line] then
					seenUse[line] = true
					table.insert(result.dataFunctions, line)
				end
			end
		end
	end
	table.sort(result.dataFunctions)
	for _, list in { result.requires, result.systemsCross, result.unresolved, result.unassigned } do
		table.sort(list)
	end
	return result
end

return Lib

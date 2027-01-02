--!strict
-- Chuyển thư mục cho kiến trúc 4 lớp (phiếu GĐ0.7 đợt 2, docs/kien-truc.md mục 1).
--
--   src/Shared/Util/X.luau      -> src/Shared/Core | Systems | View /X.luau   (đồ nghề ở lại Util)
--   src/Server/Services/X.luau  -> src/Server/Core | Systems | Presentation /X.luau
--
-- Module nào vào thư mục nào: tools/kien-truc/bang-chuyen.luau. Script chuyển tệp, sửa mọi dòng `require` trỏ tới
-- tệp đã chuyển (và mọi dòng `require` nằm trong tệp đã chuyển), sửa đường dẫn viết trong chuỗi và chú thích.
-- Không sửa dòng logic nào.
--
--   lune run tools/kien-truc/chuyen        chỉ xem: in việc sẽ làm, không ghi gì
--   lune run tools/kien-truc/chuyen ghi    làm thật
--
-- Chạy lại được: tệp đã chuyển thì bỏ qua, dòng `require` đã đúng thì giữ nguyên. Nhánh viết theo đường dẫn cũ:
-- merge `main` trước (git tự theo tệp đã đổi chỗ), rồi chạy lệnh này để sửa các dòng `require` còn cũ.
-- Module mới nằm ở thư mục cũ mà chưa có trong bảng: script dừng và nêu tên, đặt nó vào đúng thư mục rồi chạy lại.

local fs = require("@lune/fs")
local process = require("@lune/process")
local Lib = require("./lib")
local Moves = require("./bang-chuyen")

local WRITE = process.args[1] == "ghi"

local SHARED_OLD = "src/Shared/Util"
local SERVER_OLD = "src/Server/Services"
local SHARED_DIR: { [string]: string } = { core = "Core", systems = "Systems", view = "View", util = "Util" }
local SERVER_DIR: { [string]: string } = { core = "Core", systems = "Systems", view = "Presentation" }

-- Tệp .luau được sửa dòng require. Tệp chữ khác trong tools/ chỉ được sửa đường dẫn viết trong chuỗi.
local LUAU_ROOTS = { "src", "tests", "tools", "scripts" }
local TEXT_EXTENSIONS = { "py", "js", "mjs", "ps1", "sh" }
-- Tệp tự mô tả việc chuyển: giữ nguyên chữ, sửa tay trong cùng commit.
local KEEP: { [string]: boolean } = {
	["tools/kien-truc/chuyen.luau"] = true,
	["tools/kien-truc/bang-chuyen.luau"] = true,
	["tools/kien-truc/lib.luau"] = true,
	["tools/kien-truc/lop.luau"] = true,
	["tools/kien-truc/kiem-toan.luau"] = true,
	["tests/Layers.spec.luau"] = true,
}

local problems: { string } = {}

------------------------------------------------------------------------------------------------------------------------
-- Bảng chuyển: đường dẫn cũ -> đường dẫn mới, và tên module -> thư mục mới.

local moveMap: { [string]: string } = {}
local backMap: { [string]: string } = {}
local sharedFolder: { [string]: string } = {}
local serverFolder: { [string]: string } = {}

for layer, names in Moves.sharedUtil :: { [string]: { string } } do
	for _, name in names do
		local folder = SHARED_DIR[layer]
		sharedFolder[name] = folder
		if folder ~= "Util" then
			local old, new = `{SHARED_OLD}/{name}.luau`, `src/Shared/{folder}/{name}.luau`
			moveMap[old] = new
			backMap[new] = old
		end
	end
end
for layer, names in Moves.services :: { [string]: { string } } do
	for _, name in names do
		local folder = SERVER_DIR[layer]
		serverFolder[name] = folder
		local old, new = `{SERVER_OLD}/{name}.luau`, `src/Server/{folder}/{name}.luau`
		moveMap[old] = new
		backMap[new] = old
	end
end

local function mapped(path: string): string
	return moveMap[path] or path
end

-- Cây tệp trước khi chuyển: tệp còn ở chỗ cũ, hoặc đã nằm ở chỗ mới.
local function isFileOld(path: string): boolean
	if fs.isFile(path) then
		return backMap[path] == nil
	end
	local new = moveMap[path]
	return new ~= nil and fs.isFile(new)
end

-- Cây tệp sau khi chuyển.
local function isFileNew(path: string): boolean
	local old = backMap[path]
	if old then
		return fs.isFile(path) or fs.isFile(old)
	end
	return fs.isFile(path) and moveMap[path] == nil
end

------------------------------------------------------------------------------------------------------------------------
-- Tiện ích đường dẫn.

local function dirname(path: string): string
	return (string.match(path, "^(.*)/[^/]*$")) or ""
end

local function split(path: string): { string }
	local parts: { string } = {}
	for part in string.gmatch(path, "[^/]+") do
		table.insert(parts, part)
	end
	return parts
end

-- Chuỗi require tương đối từ thư mục `fromDir` tới tệp `target` (bỏ đuôi .luau, init.luau thành tên thư mục).
local function relative(fromDir: string, target: string): string
	local clean = string.gsub(target, "/init%.luau$", "")
	clean = string.gsub(clean, "%.luau$", "")
	local from, to = split(fromDir), split(clean)
	local common = 0
	while common < #from and common < #to - 1 and from[common + 1] == to[common + 1] do
		common += 1
	end
	local out: { string } = {}
	for _ = common + 1, #from do
		table.insert(out, "..")
	end
	for index = common + 1, #to do
		table.insert(out, to[index])
	end
	local text = table.concat(out, "/")
	if string.sub(text, 1, 2) ~= ".." then
		text = `./{text}`
	end
	return text
end

local function escape(text: string): string
	return (string.gsub(text, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

------------------------------------------------------------------------------------------------------------------------
-- Tìm các lệnh require trong mã nguồn thô, giữ vị trí để thay tại chỗ.

type Span = { from: number, to: number, expr: string }

local function requireSpans(code: string): { Span }
	local out: { Span } = {}
	local cursor = 1
	while true do
		local s, e = string.find(code, "%f[%w_]require%s*%(", cursor)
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
		table.insert(out, { from = e + 1, to = i - 2, expr = string.sub(code, e + 1, i - 2) })
		cursor = i
	end
	return out
end

-- Viết lại một biểu thức require để từ `newFile` nó trỏ tới `desired`. nil khi không biết cách viết.
local function rewrite(expr: string, newFile: string, desired: string): string?
	if string.match(expr, '^%s*"[^"]+"%s*$') then
		return `"{relative(dirname(newFile), desired)}"`
	end
	local name = string.match(desired, "([%w_]+)%.luau$")
	if not name then
		return nil
	end
	local folder = string.match(desired, "([%w_]+)/[%w_]+%.luau$")
	if not folder then
		return nil
	end
	local compact = string.gsub(expr, "%s+", "")
	-- Anh em cùng thư mục cũ: `script.Parent.X`.
	if compact == `script.Parent.{name}` then
		if dirname(newFile) == dirname(desired) then
			return expr
		end
		if dirname(dirname(newFile)) == dirname(dirname(desired)) then
			return `script.Parent.Parent.{folder}.{name}`
		end
		return nil
	end
	-- Đường dẫn đầy đủ kết thúc bằng `.Util.X` hoặc `.Services.X`.
	for _, oldFolder in { "Util", "Services" } do
		local pattern = `%.{oldFolder}%.{escape(name)}$`
		if string.find(compact, pattern) then
			return (string.gsub(compact, pattern, `.{folder}.{name}`))
		end
	end
	return nil
end

------------------------------------------------------------------------------------------------------------------------
-- Sửa đường dẫn viết trong chuỗi và chú thích: `Shared/Util/X`, `Server/Services/X`, và ngoài src/ cả dạng
-- `.Util.X`, `.Services.X` (script kiểm chạy trong Studio).

local function replaceNamed(
	text: string,
	prefix: string,
	separator: string,
	folders: { [string]: string },
	newPrefix: string
): (string, number)
	local count = 0
	local pattern = `{escape(prefix)}{escape(separator)}([%w_]+)`
	local result = string.gsub(text, pattern, function(name: string): string?
		local folder = folders[name]
		if folder == nil or `{newPrefix}{separator}{folder}` == prefix then
			return nil
		end
		count += 1
		return `{newPrefix}{separator}{folder}{separator}{name}`
	end)
	return result, count
end

local function fixMentions(text: string, dotted: boolean): (string, number)
	local total = 0
	local count
	text, count = replaceNamed(text, "Shared/Util", "/", sharedFolder, "Shared")
	total += count
	text, count = replaceNamed(text, "Server/Services", "/", serverFolder, "Server")
	total += count
	-- Chuỗi require do công cụ sinh ra: "../Util/X" viết từ một thư mục con của src/Shared.
	text, count = replaceNamed(text, '"../Util', "/", sharedFolder, '"..')
	total += count
	-- Cách viết tắt trong chú thích: "Util/Profile" (không có Shared/ đứng trước).
	local short = 0
	text = string.gsub(text, "%f[%w_/]Util/([%w_]+)", function(name: string): string?
		local folder = sharedFolder[name]
		if folder == nil or folder == "Util" then
			return nil
		end
		short += 1
		return `Shared/{folder}/{name}`
	end)
	total += short
	if dotted then
		text, count = replaceNamed(text, "Shared.Util", ".", sharedFolder, "Shared")
		total += count
		text, count = replaceNamed(text, "sh.Util", ".", sharedFolder, "sh")
		total += count
		text, count = replaceNamed(text, "shared.Util", ".", sharedFolder, "shared")
		total += count
		text, count = replaceNamed(text, "Server.Services", ".", serverFolder, "Server")
		total += count
	end
	return text, total
end

------------------------------------------------------------------------------------------------------------------------
-- 1. Module nằm ở thư mục cũ mà bảng chưa có.

for _, entry in { { SHARED_OLD, sharedFolder }, { SERVER_OLD, serverFolder } } :: { { any } } do
	local dir: string, known: { [string]: string } = entry[1], entry[2]
	if fs.isDir(dir) then
		for _, name in fs.readDir(dir) do
			local module = string.match(name, "^(.*)%.luau$")
			if module and known[module] == nil then
				table.insert(problems, `{dir}/{name}: chưa có trong tools/kien-truc/bang-chuyen.luau`)
			end
		end
	end
end

------------------------------------------------------------------------------------------------------------------------
-- 2. Tính nội dung mới của từng tệp.

type Edit = { file: string, newFile: string, text: string, requires: number, mentions: number }

local edits: { Edit } = {}
local totalRequires, totalMentions, totalMoves = 0, 0, 0

local function luauFile(file: string)
	local raw = fs.readFile(file)
	local context = Lib.stripComments(raw)
	local oldFile = backMap[file] or file
	local newFile = mapped(oldFile)
	local text = raw
	local changed = 0

	if not KEEP[file] then
		local spans = requireSpans(raw)
		-- Thay từ cuối lên để vị trí phía trước không lệch.
		for index = #spans, 1, -1 do
			local span = spans[index]
			-- Đích theo cây trước khi chuyển (tệp xét ở vị trí cũ), rồi đổi sang vị trí mới.
			local target = Lib.resolve(span.expr, oldFile, context, isFileOld)
			if target == nil and oldFile ~= file then
				-- Tệp đã chuyển và dòng này đã viết theo cách mới.
				target = Lib.resolve(span.expr, file, context, isFileNew)
			end
			if target ~= nil and target ~= Lib.EXTERNAL then
				local desired = mapped(backMap[target] or target)
				local now = Lib.resolve(span.expr, newFile, context, isFileNew)
				if now ~= desired then
					local replacement = rewrite(span.expr, newFile, desired)
					local check = replacement and Lib.resolve(replacement, newFile, context, isFileNew)
					if replacement == nil or check ~= desired then
						table.insert(problems, `{file}: không viết lại được require({span.expr}) -> {desired}`)
					else
						text = string.sub(text, 1, span.from - 1) .. replacement .. string.sub(text, span.to + 1)
						changed += 1
					end
				end
			end
		end
	end

	local mentions = 0
	if not KEEP[file] then
		text, mentions = fixMentions(text, string.sub(file, 1, 4) ~= "src/")
	end
	if newFile ~= file then
		totalMoves += 1
	end
	if text ~= raw or newFile ~= file then
		table.insert(edits, { file = file, newFile = newFile, text = text, requires = changed, mentions = mentions })
		totalRequires += changed
		totalMentions += mentions
	end
end

for _, root in LUAU_ROOTS do
	for _, file in Lib.listFiles(root) do
		luauFile(file)
	end
end

local function walkText(dir: string)
	for _, name in fs.readDir(dir) do
		local path = `{dir}/{name}`
		if fs.isDir(path) then
			walkText(path)
		else
			local extension = string.match(name, "%.([%w]+)$")
			if extension and table.find(TEXT_EXTENSIONS, extension) then
				local raw = fs.readFile(path)
				local text, mentions = fixMentions(raw, true)
				if mentions > 0 then
					table.insert(edits, { file = path, newFile = path, text = text, requires = 0, mentions = mentions })
					totalMentions += mentions
				end
			end
		end
	end
end
walkText("tools")
walkText("scripts")

------------------------------------------------------------------------------------------------------------------------
-- 3. Báo cáo, rồi ghi.

if #problems > 0 then
	print(`Dừng: {#problems} chỗ phải xử lý tay trước.`)
	for _, line in problems do
		print(`  {line}`)
	end
	process.exit(1)
end

print(`{totalMoves}\tTệp chuyển thư mục`)
print(`{totalRequires}\tDòng require viết lại`)
print(`{totalMentions}\tĐường dẫn trong chuỗi và chú thích viết lại`)
print(`{#edits}\tTệp đổi nội dung hoặc đổi chỗ`)

if not WRITE then
	print("Chỉ xem. Thêm chữ `ghi` để làm thật: lune run tools/kien-truc/chuyen ghi")
	return
end

for _, edit in edits do
	local dir = dirname(edit.newFile)
	if not fs.isDir(dir) then
		fs.writeDir(dir)
	end
	fs.writeFile(edit.newFile, edit.text)
	if edit.newFile ~= edit.file then
		fs.removeFile(edit.file)
	end
end

-- Thư mục Services cũ chỉ còn tệp mô tả thư mục của Rojo: bỏ cả thư mục.
if fs.isDir(SERVER_OLD) then
	local left = fs.readDir(SERVER_OLD)
	if #left == 0 or (#left == 1 and left[1] == "init.meta.json") then
		fs.removeDir(SERVER_OLD)
	end
end

print("Đã ghi. Chạy tiếp: stylua src tests tools scripts, lune run tests/run, lune run tools/kien-truc/kiem-toan")

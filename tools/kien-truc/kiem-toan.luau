--!strict
-- In kết quả kiểm toán kiến trúc (docs/kien-truc.md mục 5): `lune run tools/kien-truc/kiem-toan`
-- Thêm `chi-tiet` để in từng dòng: `lune run tools/kien-truc/kiem-toan chi-tiet`
-- `lune run tools/kien-truc/kiem-toan ghi-nen` ghi lại danh sách nền (tools/kien-truc/nen.luau): chỉ BỎ các dòng
-- đã hết vi phạm, không bao giờ thêm dòng. Vi phạm mới thì sửa code, không sửa danh sách nền.

local process = require("@lune/process")

local Lib = require("./lib")

local fs = require("@lune/fs")

local NEN = "tools/kien-truc/nen.luau"
local KEYS = { "requires", "healthWriters", "profileWriters", "dataFunctions", "engineInPure", "systemsCross" }

local detail = process.args[1] == "chi-tiet"
local scan = Lib.scan("src")

if process.args[1] == "ghi-nen" then
	local first = not fs.isFile(NEN)
	local old: { [string]: { string } } = if first then {} else require("./nen") :: any
	local lines = {
		"--!strict",
		"-- Danh sách nền: các chỗ phá luật kiến trúc đã có từ trước phiếu GĐ0.7 (docs/kien-truc.md mục 5).",
		"-- Chỉ được NGẮN LẠI. Sửa xong một chỗ thì chạy `lune run tools/kien-truc/kiem-toan ghi-nen` để bỏ dòng đó.",
		"-- Không thêm dòng bằng tay: vi phạm mới thì sửa code. Tệp trống là xong đợt 7.",
		"",
		"return {",
	}
	for _, key in KEYS do
		local actual = (scan :: any)[key] :: { string }
		local keep: { string } = {}
		if first then
			keep = actual
		else
			local still: { [string]: boolean } = {}
			for _, item in actual do
				still[item] = true
			end
			for _, item in old[key] or {} do
				if still[item] then
					table.insert(keep, item)
				end
			end
		end
		table.insert(lines, "\t" .. key .. " = {")
		for _, item in keep do
			table.insert(lines, `\t\t"{item}",`)
		end
		table.insert(lines, "\t},")
	end
	table.insert(lines, "}")
	fs.writeFile(NEN, table.concat(lines, "\n") .. "\n")
	print(`Đã ghi {NEN}`)
	return
end

local rows: { { string | { string } } } = {
	{ "Tệp chưa xếp lớp", scan.unassigned },
	{ "Lệnh require không lần ra tệp đích", scan.unresolved },
	{ "Lớp dưới gọi lớp trên", scan.requires },
	{ "Tệp ghi thẳng máu ngoài cửa HealthService", scan.healthWriters },
	{ "Tệp ghi thẳng hồ sơ ngoài giao dịch và cửa DataService.update", scan.profileWriters },
	{ "Hàm của tệp dữ liệu bị lớp trên gọi", scan.dataFunctions },
	{ "Luật thuần dùng engine ngoài danh sách cho phép", scan.engineInPure },
	{ "Hệ thống vệ tinh gọi thẳng nhau", scan.systemsCross },
}

print(`Đã đọc {scan.files} tệp trong src/`)
for _, row in rows do
	local list = row[2] :: { string }
	print(`{#list}\t{row[1]}`)
	if detail then
		for _, item in list do
			print(`\t{item}`)
		end
	end
end

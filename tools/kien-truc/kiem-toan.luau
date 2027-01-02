--!strict
-- In kết quả kiểm toán kiến trúc (docs/kien-truc.md mục 5): `lune run tools/kien-truc/kiem-toan`
-- Thêm `chi-tiet` để in từng dòng: `lune run tools/kien-truc/kiem-toan chi-tiet`
-- Mọi mục phải bằng 0 (tests/Layers.spec.luau chặn). Lệnh thoát với mã 1 khi còn mục khác 0.

local process = require("@lune/process")

local Lib = require("./lib")

local detail = process.args[1] == "chi-tiet"
local scan = Lib.scan("src")

local rows: { { string | { string } } } = {
	{ "Tệp chưa xếp lớp", scan.unassigned },
	{ "Lệnh require không lần ra tệp đích", scan.unresolved },
	{ "Lớp dưới gọi lớp trên", scan.requires },
	{ "Tệp ghi thẳng máu ngoài cửa HealthService", scan.healthWriters },
	{ "Tệp ghi thẳng trạng thái xấu, thuốc ngoài cửa EffectService", scan.effectWriters },
	{ "Tệp ghi thẳng hồ sơ ngoài giao dịch và cửa DataService.update", scan.profileWriters },
	{ "Hàm của tệp dữ liệu bị lớp trên gọi", scan.dataFunctions },
	{ "Luật thuần dùng engine ngoài danh sách cho phép", scan.engineInPure },
	{ "Hệ thống vệ tinh gọi thẳng nhau", scan.systemsCross },
}

print(`Đã đọc {scan.files} tệp trong src/`)
local open = 0
for _, row in rows do
	local list = row[2] :: { string }
	open += #list
	print(`{#list}\t{row[1]}`)
	if detail then
		for _, item in list do
			print(`\t{item}`)
		end
	end
end

if open > 0 then
	print(`Còn {open} dòng phải sửa.`)
	process.exit(1)
end
print(`Kiểm toán {#rows}/{#rows}: mọi mục bằng 0.`)

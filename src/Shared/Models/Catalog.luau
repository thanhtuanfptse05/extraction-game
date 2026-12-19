--!strict
-- Danh mục model (hợp đồng ở Contracts/Assets). Luồng "GĐ1 đưa model vào game" giữ thư mục src/Shared/Models:
-- điền mỗi mã model một ModelEntry sau khi chuẩn hóa (phiếu GĐ1.7), và viết module dựng model cho code dùng.
-- Logic thuần: test Lune đọc được (tests/Data.spec.luau kiểm mã model trong Data có mục ở đây khi đã điền).

local Assets = require("../Contracts/Assets")

local list: { Assets.ModelEntry } = {}

local byId: { [string]: Assets.ModelEntry } = {}
for _, entry in list do
	byId[entry.id] = entry
end

return {
	list = list,
	byId = byId,
}

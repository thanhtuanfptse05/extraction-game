--!strict
-- Thông số của place căn cứ dùng cho mọi sảnh (docs/base-map.md). Sảnh là folder Workspace.BaseMap do bản dựng Cửa Hầm
-- đặt vào (tools/base16/README.md); mọi hệ tìm chỗ qua tag và thuộc tính (Contracts/BaseMarkers), không có tọa độ nào ở
-- đây. Bảng số của sảnh khối xám cũ (GĐ2.1) đã gỡ ngày 03/01/2027 theo lời Tuán.

local Base = {
	-- Khu tập bắn (GĐ2.7, Tuán 22/12).
	range = {
		headHeight = 1.25, -- stud trên cùng của bia tính là trúng đầu (TẠM)
		checkEvery = 0.2, -- giây giữa hai lần server xét người chơi trong hay ngoài khu (TẠM)
	},
	-- Nhiều người cùng hiện một chỗ thì rải trong bán kính này (stud) để không chồng lên nhau.
	spawnSpread = 4,
	-- Giây chờ trước khi sinh lại nhân vật nếu nhân vật chết ở căn cứ (ví dụ bấm Reset của Roblox).
	respawnDelay = 3,
}

return Base

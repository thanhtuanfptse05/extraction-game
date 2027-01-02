--!strict
-- Danh sách nền: các chỗ phá luật kiến trúc đã có từ trước phiếu GĐ0.7 (docs/kien-truc.md mục 5).
-- Chỉ được NGẮN LẠI. Sửa xong một chỗ thì chạy `lune run tools/kien-truc/kiem-toan ghi-nen` để bỏ dòng đó.
-- Không thêm dòng bằng tay: vi phạm mới thì sửa code. Tệp trống là xong đợt 7.

return {
	requires = {},
	healthWriters = {},
	profileWriters = {},
	dataFunctions = {
		"src/Shared/Config/Keys.luau",
		"src/Shared/Config/Map08NewSites.luau",
		"src/Shared/Config/NpcCrowd.luau",
		"src/Shared/Config/Progression.luau",
		"src/Shared/Config/Pvp.luau",
		"src/Shared/Contracts/Ids.luau",
		"src/Shared/Data/ItemGroups/AttachmentItems.luau",
		"src/Shared/Data/Items.luau",
		"src/Shared/Data/LootTables.luau",
		"src/Shared/Data/ShopItems.luau",
		"src/Shared/Localization/Strings.luau",
	},
	engineInPure = {},
	systemsCross = {},
}

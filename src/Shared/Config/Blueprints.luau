--!strict
-- Cấu hình Bản vẽ mở công thức & Sửa giáp/mũ tại Bàn trang bị (D-018, D-019, CX-028).
-- Mọi con số và danh sách mẫu dưới đây là TẠM để chạy khung và chỉnh sau khi chốt kinh tế.

local BlueprintsConfig = {}

-- Phí và hệ số sửa giáp/mũ tại Bàn trang bị (bench_gear, CX-028 A3, TẠM):
--   * Độ bền tối đa tụt giảm 1/2 (0.5x) so với dùng bộ sửa cùng cấp ngoài trận.
--   * Phí sửa tính theo Tiền: ceil(điểm_hồi * costPerPoint * cấp_giáp).
BlueprintsConfig.benchRepair = table.freeze({
	maxLossMul = 0.5, -- giảm 1/2 mức tụt độ bền tối đa so với sửa ngoài trận (CX-028, TẠM)
	costPerPoint = 4, -- tiền cơ bản mỗi điểm độ bền hồi (nhân thêm cấp giáp 1..7, TẠM)
	interactRange = 12, -- stud quanh bàn trang bị (khớp CraftingService)
})

-- CX-048: cùng quy ước số S1..S20 của ShopItems. Kiểm khớp bảng vật liệu trong test.
local byItem: { [string]: string } = {}
for i, gun in require("../Data/GunDefs") do
	if i <= 20 then
		byItem["item_bp_bv" .. i] = gun.id
	end
end
BlueprintsConfig.byItem = table.freeze(byItem)

-- Danh sách công thức bắt buộc phải học Bản vẽ trước khi chế (tra ngược từ byItem).
local required: { [string]: boolean } = {}
for _, recipeId in BlueprintsConfig.byItem do
	required[recipeId] = true
end
BlueprintsConfig.requiredRecipes = table.freeze(required)

return table.freeze(BlueprintsConfig)

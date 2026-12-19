--!strict
-- Đèn pin cầm tay và mũ có đèn (Bản thiết kế hợp nhất mục 9 "Nguồn sáng"; phiếu docs/demos/GD1.5-phan-con-lai.md).
-- TẠM (GĐ1): thiết kế chưa có giá trị cho các số này; Tuán chọn để thông số tạm, chỉnh khi chơi thử (19/12).
-- Độ bền tối đa (ItemDef.durability), chùm sáng và tốc độ hao (ItemDef.light) của từng món đèn nằm trong dữ liệu
-- vật phẩm (src/Shared/Data/ItemGroups/Lights.luau), không nằm ở đây.

local Types = require("../Util/Light")

local Light: Types.Config = {
	drainTestMul = 1, -- chỉ để thử: đặt 30 để đèn hết nhanh

	-- Lộ vị trí: trời tối hẳn thì lính thấy người bật đèn xa gấp đôi (ban ngày không đổi).
	revealRangeMul = 2, -- TẠM (GĐ1)
}

return table.freeze(Light)

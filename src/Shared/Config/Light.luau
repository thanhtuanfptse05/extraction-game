--!strict
-- Đèn pin cầm tay và mũ có đèn (Bản thiết kế hợp nhất mục 9 "Nguồn sáng"; phiếu docs/demos/GD1.5-phan-con-lai.md).
-- TẠM (GĐ1): thiết kế chưa có giá trị cho các số này; Tuán chọn để thông số tạm, chỉnh khi chơi thử (19/12).
-- Độ bền tối đa (ItemDef.durability), chùm sáng và tốc độ hao (ItemDef.light) của từng món đèn nằm trong dữ liệu
-- vật phẩm (src/Shared/Data/ItemGroups/Lights.luau), không nằm ở đây.

local ConfigTypes = require("../Contracts/ConfigTypes")

local Light: ConfigTypes.LightConfig = {
	drainTestMul = 1, -- chỉ để thử: đặt 30 để đèn hết nhanh

	-- Lộ vị trí: trời tối hẳn thì lính thấy người bật đèn xa gấp đôi (ban ngày không đổi).
	revealRangeMul = 2, -- TẠM (GĐ1)

	tick = 0.5, -- server trừ độ bền mỗi nửa giây
	syncSteps = 20, -- máy người chơi thấy độ bền theo nấc 5%
	lowFraction = 0.2, -- bản vẽ GĐ1.6 bản 3b mục 4: dưới 20% thanh cam

	-- Chỗ đặt chùm sáng. TẠM (GĐ1): đèn pin chiếu từ ngang tay phải về phía trước nhân vật (chưa có tư thế tay cầm
	-- đèn nên không gắn theo bàn tay, để chùm không chúc xuống đất khi tay buông); mũ có đèn chiếu từ trán.
	hand = { x = 0.9, y = 0.6, z = -0.9, tilt = 6 },
	head = { x = 0, y = 0.45, z = -0.55, tilt = 8 },

	-- Icon chỉ báo đèn (bản vẽ i-flash, i-lamphat): emoji tạm tới khi ảnh icon được tải lên.
	icons = {
		hand = { glyph = "🔦" },
		head = { glyph = "🪖" },
	},
}

return table.freeze(Light)

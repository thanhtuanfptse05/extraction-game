--!strict
-- Trạng thái xấu (Bản thiết kế hợp nhất mục 11 phần 3; D-021, D-033; phiếu docs/demos/GD1.4-trang-thai-xau.md).
-- TẠM (GĐ1): thiết kế chưa có giá trị cho các số này; Tuán chọn để thông số tạm, chỉnh khi chơi thử (19/12).
-- Tỉ lệ gây trạng thái nằm trong dữ liệu của từng vũ khí và từng loại quái, không nằm ở đây.

local ConfigTypes = require("../Contracts/ConfigTypes")

local Status: ConfigTypes.StatusConfig = {
	-- Chảy máu: mất máu mỗi giây cho tới khi băng (máu đầy 100 thì khoảng 100 giây là chết).
	bleedPerSecond = 1, -- TẠM (GĐ1)

	-- Chấn thương: đòn quyết định mức theo sát thương sau giáp (đã tính trúng đầu, cự ly).
	-- Dưới traumaPainAt: choáng. Từ traumaPainAt tới dưới traumaHeavyAt: đau. Từ traumaHeavyAt: vết thương nặng.
	traumaPainAt = 20, -- TẠM (GĐ1); luật "đòn vừa gây đau" chờ Tuán xác nhận
	traumaHeavyAt = 40, -- TẠM (GĐ1)

	-- Choáng: màn hình mờ hoặc rung, ngắm lệch trong một lúc.
	stunDuration = 3, -- TẠM (GĐ1): giây
	stunSpreadMul = 2, -- TẠM (GĐ1): nhân độ lệch súng

	-- Đau: mọi hành động tốn thể lực tốn hơn cho tới khi dùng thuốc.
	painStaminaMul = 1.5, -- TẠM (GĐ1)

	-- Gãy xương: đi chậm, không chạy nhanh, không lăn né (thiết kế).
	fractureSpeedMul = 0.7, -- TẠM (GĐ1)

	-- Vết thương nặng: máu tối đa giảm cho tới khi chữa.
	heavyWoundMaxHealthCut = 30, -- TẠM (GĐ1): số máu, 100 thành 70

	-- Chỉ để thử: đặt 10 để đòn xuyên gần như lúc nào cũng gây trạng thái. Chơi thật để 1.
	chanceTestMul = 1,
}

return table.freeze(Status)

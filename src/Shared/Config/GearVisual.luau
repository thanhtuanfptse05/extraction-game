--!strict
-- Chỗ đeo súng sau lưng (phiếu docs/demos/GD1.5-phan-con-lai.md). Nhân vật chuẩn R15.
-- Model và cỡ của giáp, vật đội đầu, balo, súng lấy từ danh mục model (Models/Spawner, luồng đưa model vào game);
-- ở đây chỉ có hai điểm sau lưng mà hợp đồng model giao cho luồng này đặt.

local Types = require("../Util/GearVisual")

local GearVisual = {
	-- Hai điểm sau lưng trong UpperTorso (BackWeapon1Attachment, BackWeapon2Attachment của hợp đồng model):
	-- x sang phải, y lên trên, z dương là ra sau lưng (stud); tilt là độ nghiêng trong mặt phẳng lưng.
	-- Lưng trần R15 ở z 0,52; súng dày khoảng 0,7 nên tâm súng đặt ngoài lưng chừng nửa bề dày. Đeo balo thì đẩy
	-- thêm ra sau bằng phần balo nhô ra sau lưng (GearVisual.packDepth). Hai khẩu chéo ngược nhau, khẩu 2 xa hơn
	-- một chút để hai khẩu không cắm vào nhau.
	backPoints = {
		gun1 = { x = 0.2, y = 0.1, z = 0.8, tilt = 35 },
		gun2 = { x = -0.2, y = 0.1, z = 0.95, tilt = -35 },
	} :: { [string]: Types.BackPoint }, -- TẠM (GĐ1)
}

return table.freeze(GearVisual)

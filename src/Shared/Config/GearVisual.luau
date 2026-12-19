--!strict
-- Chỗ đeo súng sau lưng (phiếu docs/demos/GD1.5-phan-con-lai.md). Nhân vật chuẩn R15.
-- Model và cỡ của giáp, vật đội đầu, balo, súng lấy từ danh mục model (Models/Spawner, luồng đưa model vào game);
-- ở đây chỉ có hai điểm sau lưng mà hợp đồng model giao cho luồng này đặt.

local Types = require("../Util/GearVisual")

local GearVisual = {
	-- Hai điểm sau lưng trong UpperTorso (BackWeapon1Attachment, BackWeapon2Attachment của hợp đồng model):
	-- x sang phải, y lên trên, z dương là ra sau lưng (stud); tilt là độ nghiêng trong mặt phẳng lưng.
	-- Đeo balo thì đẩy thêm ra sau bằng độ dày balo. Hai khẩu chéo ngược nhau.
	backPoints = {
		gun1 = { x = 0.2, y = 0.1, z = 0.6, tilt = 35 },
		gun2 = { x = -0.2, y = 0.1, z = 0.75, tilt = -35 },
	} :: { [string]: Types.BackPoint }, -- TẠM (GĐ1)
}

return table.freeze(GearVisual)

--!strict
-- Khối xám tạm cho đồ hiện trên nhân vật (phiếu docs/demos/GD1.5-phan-con-lai.md). Nhân vật chuẩn R15.
-- TẠM (GĐ1): cỡ theo stud, chỉnh khi xem trong Studio. Có model thật (luồng đưa model vào game) thì model
-- thay khối xám, cỡ lấy theo danh mục model, không theo bảng này.

local Types = require("../Util/GearVisual")

local GearVisual = {
	-- Giáp thân bọc ngoài UpperTorso (UpperTorso R15 chừng 2 x 1,6 x 1 stud).
	armor = { x = 2.2, y = 1.8, z = 1.3 } :: Types.Size, -- TẠM (GĐ1)
	-- Vật đội đầu trên đỉnh đầu.
	head = { x = 1.4, y = 0.7, z = 1.4 } :: Types.Size, -- TẠM (GĐ1)
	-- Súng đeo sau lưng: khối dài (khi chưa có model), chéo từ vai xuống hông.
	backGun = { x = 0.35, y = 0.5, z = 3.6 } :: Types.Size, -- TẠM (GĐ1)
	-- Hai điểm sau lưng trong UpperTorso (BackWeapon1Attachment, BackWeapon2Attachment của hợp đồng model):
	-- z dương là ra sau lưng; đeo balo thì đẩy thêm bằng độ dày balo. Hai khẩu chéo ngược nhau.
	backPoints = {
		gun1 = { x = 0.2, y = 0.1, z = 0.6, tilt = 35 },
		gun2 = { x = -0.2, y = 0.1, z = 0.75, tilt = -35 },
	} :: { [string]: Types.BackPoint }, -- TẠM (GĐ1)
	-- Balo: to dần theo sức mang thêm, để nhìn là biết balo to hay nhỏ (D-026).
	backpack = {
		smallCapacity = 8, -- TẠM (GĐ1): kg, balo nhỏ nhất trong dữ liệu GĐ1
		largeCapacity = 30, -- TẠM (GĐ1): kg, balo lớn nhất trong dữ liệu GĐ1
		small = { x = 1.4, y = 1.4, z = 0.6 },
		large = { x = 2.2, y = 2.8, z = 1.3 },
	} :: Types.BackpackSizes,
}

return table.freeze(GearVisual)

--!strict
-- Đồ đeo sau lưng (D-215, D-216; phiếu docs/demos/GD4-balo-sung-sau-lung.md). Nhân vật chuẩn R15, hệ tọa độ UpperTorso:
-- x sang phải, y lên trên (giữa thân cao 3,2 stud so với chân), z dương là ra sau lưng.
-- Model và cỡ của giáp, balo, súng lấy từ danh mục model (Models/Spawner); ở đây chỉ có cách đặt.

local ConfigTypes = require("../Contracts/ConfigTypes")

local GearVisual = {
	-- Súng không cầm trên tay. Số TẠM, theo bản vẽ Tuán duyệt 02/01/2027.
	backGun = {
		longPart = 1.05, -- bộ phận dài từ mức này mới tính vào bề dày súng (Shared/View/GearVisual.gunBox)
		press = 0.04, -- ép lún vào mặt lưng, để không hở
		stack = 0.5, -- khẩu chéo thứ hai lún vào khẩu thứ nhất, chỉ nhô ra thêm phần này của bề dày khẩu thứ nhất
		tilt = 28, -- độ nghiêng khi bắt chéo, không đeo balo
		grip = 0.2, -- điểm của súng nằm giữa lưng khi bắt chéo, tính từ Grip lên
		height = -0.1, -- giữa súng so với giữa UpperTorso
		floor = -2.85, -- đầu nòng thấp nhất (cách đất 0,35 stud)
		tuck = 0.06, -- ép súng vào hông túi
		crouch = 1, -- ngồi xổm: nòng phải cao thêm chừng này (GearVisual.lift)
	} :: ConfigTypes.BackGun,
	-- Balo đeo ngoài giáp (docs/design/model/khung-balo.md, mục "Đeo cùng giáp"). TẠM.
	packFit = {
		light = { back = 0.1, strap = { 1.04, 1.04, 1.18 } },
		heavy = { back = 0.16, strap = { 1.06, 1.05, 1.3 } },
	} :: { [string]: ConfigTypes.PackFit },
}

return table.freeze(GearVisual)

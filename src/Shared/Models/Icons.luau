--!strict
-- Icon ô đồ cho món chưa có model trong game (bản vẽ GĐ2.6-5a, Tuán duyệt 23/12). Ảnh chụp từ model có sẵn trong
-- assets/models/Model Game bằng cùng hàm icon của tools/models/chuan_hoa.py, nằm ở assets/export/icons/<khóa>.png,
-- tải lên bằng tools/models/tai_len.py (23/12: Approved, quyền Use cho game Dev; mã ghi trong assets/export/tai_len.json).
-- Mã nil: chưa tải lên, ô hiện tên ngắn như cũ.
-- Đạn dùng chung một hình cho mỗi loại (cấp xem ở vạch màu): khóa là mã món bỏ đuôi `_t<cấp>` hay `_sample`.
-- Món có model thì lấy icon trong Catalog (Spawner.icon), bảng này chỉ dùng khi Catalog không có.

local Icons = {}

-- Khóa icon -> mã ảnh Roblox (số). Nguồn model ghi bên cạnh để lần lại.
Icons.byKey = table.freeze({
	gear_rig_light = 77592719116801 :: number?, -- chest rig/T01_Lightweight_Basic
	gear_rig_standard = 118935571621124 :: number?, -- chest rig/T03_Standard_Combat
	gear_rig_heavy = 113243181126394 :: number?, -- chest rig/T05_Vanguard_Assault
	ammo_pistol = 139249025123207 :: number?, -- Ammo/Ammo02_9x19
	ammo_smg = 88773788720643 :: number?, -- Ammo/Ammo05_45ACP
	ammo_rifle = 139379389283421 :: number?, -- Ammo/Ammo04_762x39
	ammo_shotgun = 78164657103272 :: number?, -- Ammo/Ammo03_12Gauge
	ammo_sniper = 115323964853776 :: number?, -- Ammo/Ammo12_338Lapua
	ammo_mg = 95161628841661 :: number?, -- Ammo/Ammo13_50BMG
	item_old_watch = 83012657551336 :: number?, -- Valuables/V01_VintageWatch
	item_parts = 84535402770688 :: number?, -- Crafting Materials/M06_ElectronicComponents
	item_hide = 81201214851562 :: number?, -- Crafting Materials/M15_Leather (tạm, là da thuộc)
})

-- Tất cả khóa icon (để test đối chiếu với tệp ảnh).
Icons.keys = table.freeze({
	"gear_rig_light",
	"gear_rig_standard",
	"gear_rig_heavy",
	"ammo_pistol",
	"ammo_smg",
	"ammo_rifle",
	"ammo_shotgun",
	"ammo_sniper",
	"ammo_mg",
	"item_old_watch",
	"item_parts",
	"item_hide",
})

-- Hình mờ cho ô trang bị trống khi bản vẽ chọn một món riêng (5a: ô túi ngực trống lấy túi ngực vừa).
Icons.ghosts = table.freeze({ rig = "gear_rig_standard" } :: { [string]: string })

-- Khóa icon của một mã món: chính mã đó, hay mã bỏ đuôi cấp `_t<n>` hoặc `_sample` (đạn).
function Icons.keyOf(id: string): string?
	if table.find(Icons.keys, id) then
		return id
	end
	local base = string.gsub(string.gsub(id, "_t%d+$", ""), "_sample$", "")
	if table.find(Icons.keys, base) then
		return base
	end
	return nil
end

-- Mã ảnh "rbxassetid://..." của một mã món, nil khi chưa có.
function Icons.image(id: string): string?
	local key = Icons.keyOf(id)
	local asset = if key then (Icons.byKey :: { [string]: number? })[key] else nil
	return if asset then `rbxassetid://{asset}` else nil
end

return table.freeze(Icons)

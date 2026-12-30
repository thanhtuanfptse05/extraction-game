--!strict
-- Icon ô đồ cho món chưa có model trong game (bản vẽ GĐ2.6-5a, Tuán duyệt 23/12). Ảnh chụp từ model có sẵn trong
-- assets/models/Model Game bằng cùng hàm icon của tools/models/chuan_hoa.py, nằm ở assets/export/icons/<khóa>.png,
-- tải lên bằng tools/models/tai_len.py (23/12: Approved, quyền Use cho game Dev; mã ghi trong assets/export/tai_len.json).
-- Mã nil: chưa tải lên, ô hiện tên ngắn như cũ.
-- Đạn dùng chung một hình cho mỗi loại (cấp xem ở vạch màu): khóa là mã món bỏ đuôi `_t<cấp>` hay `_sample`.
-- Món có model thì lấy icon trong Catalog (Spawner.icon), bảng này chỉ dùng khi Catalog không có.

local UploadedIcons = require("./UploadedIcons")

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
	-- Đồ trong hòm (GĐ3.9).
	item_usb_drive = 113394494998402 :: number?, -- Valuables/V11_USBFlashDrive
	item_hard_drive = 126109019837322 :: number?, -- Valuables/V10_HardDrive
	item_smartphone = 126606211020356 :: number?, -- Valuables/V07_Smartphone
	item_camera = 98864327724946 :: number?, -- Valuables/V06_DigitalCamera
	item_tablet = 76758776848658 :: number?, -- Valuables/V08_Tablet
	item_gold_ring = 122302922829405 :: number?, -- Valuables/V03_GoldRing
	item_laptop = 125405752075459 :: number?, -- Valuables/V09_Laptop
	item_antique_vase = 92341581129522 :: number?, -- Valuables/V13_AntiqueVase
	item_gold_watch = 107312150823180 :: number?, -- Valuables/V02_GoldWatch
	item_gold_necklace = 112919765310085 :: number?, -- Valuables/V04_GoldNecklace
	item_gemstone = 107493742697499 :: number?, -- Valuables/V14_Gemstone
	item_gold_bar = 83762345524099 :: number?, -- Valuables/V05_GoldBar
	item_cash_bundle = 81945536223253 :: number?, -- Valuables/V15_CashBundle
	item_scrap_metal = 139537710872088 :: number?, -- Crafting Materials/M01_ScrapMetal
	item_fabric = 103962783522493 :: number?, -- Crafting Materials/M14_Fabric
	item_bolts = 124531361267951 :: number?, -- Crafting Materials/M12_BoltsAndNuts
	item_duct_tape = 115050016128415 :: number?, -- Crafting Materials/M16_DuctTape
	item_copper_wire = 139861662838927 :: number?, -- Crafting Materials/M04_CopperWire
	item_batteries = 94417122541663 :: number?, -- Crafting Materials/M08_Battery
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
	"item_usb_drive",
	"item_hard_drive",
	"item_smartphone",
	"item_camera",
	"item_tablet",
	"item_gold_ring",
	"item_laptop",
	"item_antique_vase",
	"item_gold_watch",
	"item_gold_necklace",
	"item_gemstone",
	"item_gold_bar",
	"item_cash_bundle",
	"item_scrap_metal",
	"item_fabric",
	"item_bolts",
	"item_duct_tape",
	"item_copper_wire",
	"item_batteries",
})

-- Hình mờ cho ô trang bị trống khi bản vẽ chọn một món riêng (5a: ô túi ngực trống lấy túi ngực vừa).
Icons.ghosts = table.freeze({ rig = "gear_rig_standard" } :: { [string]: string })

-- Khóa icon của một mã món: chính mã đó, hay mã bỏ đuôi cấp `_t<n>` hoặc `_sample` (đạn).
function Icons.keyOf(id: string): string?
	if table.find(Icons.keys, id) then
		return id
	end
	if string.sub(id, 1, 9) == "gear_rig_" then
		return "gear_rig_standard"
	end
	if string.sub(id, 1, 4) == "med_" then
		return "item_parts"
	end
	if string.sub(id, 1, 7) == "item_da" or string.sub(id, 1, 7) == "item_nu" then
		return "item_parts"
	end
	if string.sub(id, 1, 8) == "item_bp_" then
		return "item_tablet"
	end
	if string.sub(id, 1, 7) == "item_nm" then
		return "item_parts"
	end
	local base = string.gsub(string.gsub(id, "_t%d+$", ""), "_sample$", "")
	if table.find(Icons.keys, base) then
		return base
	end
	return nil
end

local function uploadedIdFor(id: string): number?
	local direct = UploadedIcons[id]
	if direct then
		return direct
	end
	local ammoBase = string.gsub(string.gsub(id, "_t%d+$", ""), "_sample$", "")
	if string.sub(ammoBase, 1, 5) == "ammo_" and UploadedIcons[ammoBase] then
		return UploadedIcons[ammoBase]
	end
	local code = string.match(id, "^med_(%w+)$")
		or string.match(id, "^item_(da%d+)$")
		or string.match(id, "^item_(nu%d+)$")
		or string.match(id, "^item_(nm%d+)_")
		or string.match(id, "^gear_rig_(tn%d+%a)$")
	if code and UploadedIcons[code] then
		return UploadedIcons[code]
	end
	local blNum = string.match(id, "^gear_backpack_bl(%d+)$")
	if blNum then
		local padded = string.format("bl%02d", tonumber(blNum) or 0)
		if UploadedIcons[padded] then
			return UploadedIcons[padded]
		end
	end
	local devCode = string.match(id, "^item_dev_(%w+)$")
	if devCode and UploadedIcons[devCode] then
		return UploadedIcons[devCode]
	end
	return nil
end

-- Mã ảnh "rbxassetid://..." của một mã món, nil khi chưa có.
function Icons.image(id: string): string?
	local uploaded = uploadedIdFor(id)
	if uploaded then
		return `rbxassetid://{uploaded}`
	end
	local key = Icons.keyOf(id)
	local asset = if key then (Icons.byKey :: { [string]: number? })[key] else nil
	return if asset then `rbxassetid://{asset}` else nil
end

return table.freeze(Icons)

--!strict
-- Chỉ số súng đang dùng trên máy này (server hay máy người chơi). Bình thường là số gốc ở Data/Weapons. Ở bản Dev,
-- menu chỉnh súng đặt số khác cho từng khẩu (GunTuningService ở server, GunTuningController ở máy người chơi).
-- Code chơi đọc số súng qua đây, không đọc Data/Weapons, để số vừa đổi có tác dụng từ viên kế tiếp.

local Types = require("../Contracts/Types")
local Weapons = require("../Data/Weapons")

local LiveGuns = {}

type Entry = { gun: Types.GunDef, look: { [string]: string }? }

local entries: { [string]: Entry } = {}
local listeners: { (string) -> () } = {}

-- Mã khẩu thật của một mã súng (mã mẫu cũ trỏ về khẩu mang cùng model).
function LiveGuns.real(id: string): string
	return Weapons.alias[id] or id
end

function LiveGuns.get(id: string?): Types.GunDef?
	if id == nil then
		return nil
	end
	local entry = entries[LiveGuns.real(id)]
	return if entry then entry.gun else Weapons.guns[id]
end

-- Phụ kiện đang lắp (khe và lựa chọn của Models/GunParts); nil là như model gốc.
function LiveGuns.look(id: string): { [string]: string }?
	local entry = entries[LiveGuns.real(id)]
	return if entry then entry.look else nil
end

-- Đặt số đang dùng cho một khẩu thật; `gun` nil là về số gốc.
function LiveGuns.set(id: string, gun: Types.GunDef?, look: { [string]: string }?)
	if gun then
		entries[id] = { gun = gun, look = look }
	else
		entries[id] = nil
	end
	for _, callback in listeners do
		callback(id)
	end
end

-- Gọi `callback(mã khẩu thật)` mỗi khi số của một khẩu đổi.
function LiveGuns.onChanged(callback: (string) -> ())
	table.insert(listeners, callback)
end

return LiveGuns

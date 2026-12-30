--!strict
-- Chỉ số súng đang dùng trên máy này (server hay máy người chơi). Bình thường là số gốc ở Data/Weapons. Ở bản Dev,
-- menu chỉnh súng đặt số khác cho từng khẩu (GunTuningService ở server, GunTuningController ở máy người chơi).
-- Code chơi đọc số súng qua đây, không đọc Data/Weapons, để số vừa đổi có tác dụng từ viên kế tiếp.

local Types = require("../Contracts/Types")
local Weapons = require("../Data/Weapons")
local AttachmentItems = require("../Data/ItemGroups/AttachmentItems")
local GunTuning = require("./GunTuning")
local TuningSets = require("./TuningSets")

local LiveGuns = {}

type Entry = { gun: Types.GunDef, look: { [string]: string }? }

local entries: { [string]: Entry } = {}
local presets: { [string]: TuningSets.Preset? } = {}
local mountedCache: { [string]: { [string]: Entry } } = {}
local listeners: { (string) -> () } = {}

-- Mã khẩu thật của một mã súng (mã mẫu cũ trỏ về khẩu mang cùng model).
function LiveGuns.real(id: string): string
	return Weapons.alias[id] or id
end

local function mounted(id: string, parts: { [string]: string }): Entry?
	local real = LiveGuns.real(id)
	local keys: { string } = {}
	for _, slot in Types.ATTACHMENT_SLOTS do
		local choice = parts[slot]
		if choice then
			table.insert(keys, `{slot}={choice}`)
		end
	end
	local key = table.concat(keys, ";")
	local cache = mountedCache[real]
	if not cache then
		cache = {}
		mountedCache[real] = cache
	end
	local entry = cache[key]
	if entry then
		return entry
	end
	local preset = presets[real]
	local gun, look = GunTuning.build(real, { parts = parts, edits = if preset then preset.edits else {} })
	if gun then
		entry = { gun = gun, look = look }
		cache[key] = entry
		return entry
	end
	return nil
end

function LiveGuns.get(id: string?, parts: { [string]: string }?): Types.GunDef?
	if id == nil then
		return nil
	end
	local entry = if parts then mounted(id, parts) else entries[LiveGuns.real(id)]
	return if entry then entry.gun else Weapons.guns[id]
end

-- Phụ kiện đang lắp (khe và lựa chọn của Models/GunParts); nil là như model gốc.
function LiveGuns.look(id: string, parts: { [string]: string }?): { [string]: string }?
	local entry = if parts then mounted(id, parts) else entries[LiveGuns.real(id)]
	return if entry then entry.look else nil
end

function LiveGuns.forStack(id: string?, stack: Types.Stack): Types.GunDef?
	return LiveGuns.get(id, AttachmentItems.selection(stack))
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

function LiveGuns.setPreset(id: string, preset: TuningSets.Preset?)
	presets[id] = preset
	mountedCache[id] = nil
	-- Khẩu thử giữ lựa chọn trong menu. Khẩu có phụ kiện thật dùng các khe trên chính nó.
	local gun, look = nil, nil
	if preset then
		gun, look = GunTuning.build(id, preset)
	end
	LiveGuns.set(id, gun, look)
end

-- Gọi `callback(mã khẩu thật)` mỗi khi số của một khẩu đổi.
function LiveGuns.onChanged(callback: (string) -> ())
	table.insert(listeners, callback)
end

return LiveGuns

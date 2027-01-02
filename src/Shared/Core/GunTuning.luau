--!strict
-- Phần súng của menu dev (GĐ4-SÚNG phần 3): danh sách chỉ số sửa được, giới hạn từng số, và ghép
-- số gốc + số đã sửa + phụ kiện thành khẩu súng đang dùng. Server và máy người chơi cùng gọi. Test bằng Lune.
--   * Số lưu và gửi đi là số thật của GunDef (giây, độ, hệ số nhân). `show` chỉ đổi cách hiện (ms, %).
--   * Mã chỉ số của phụ kiện: "att/<mã món>/<nhóm>/<khóa>", ví dụ "att/muzzle_suppressor/percent/on".

local Attachments = require("../Data/Attachments")
local Combat = require("../Config/Combat")
local GunStats = require("./GunStats")
local Travel = require("./Travel")
local TuningSets = require("./TuningSets")
local Types = require("../Contracts/Types")
local Weapons = require("../Data/Weapons")

type Preset = TuningSets.Preset

local GunTuning = {}

GunTuning.TABS = table.freeze({ "general", "damage", "control", "handling", "stability", "accuracy", "attachments" })
GunTuning.GROUPS = table.freeze({ "pistol", "smg", "shotgun", "rifle", "sniper", "mg" })

export type Field = {
	id: string,
	tab: string,
	nameKey: string,
	path: { string },
	show: number, -- nhân số thật với số này để ra số hiện trong menu
	places: number, -- số chữ số thập phân khi hiện
	step: number, -- mỗi lần bấm trừ, cộng (số thật)
	min: number,
	max: number,
	item: string?, -- mã phụ kiện, khi là số của món
}

local function field(
	id: string,
	tab: string,
	path: { string },
	show: number,
	places: number,
	step: number,
	min: number,
	max: number
): Field
	return {
		id = id,
		tab = tab,
		nameKey = `tune.field.{id}`,
		path = path,
		show = show,
		places = places,
		step = step,
		min = min,
		max = max,
	}
end

-- Thứ tự ở đây là thứ tự dòng trong menu. Khẩu không có chỉ số nào thì không có dòng đó.
local FIELDS: { Field } = {
	field("rpm", "general", { "rpm" }, 1, 0, 10, 20, 4000),
	field("rpm_pump", "general", { "modeRpm", "pump" }, 1, 0, 5, 20, 1000),
	field("magazine", "general", { "magazine" }, 1, 0, 1, 1, 500),
	field("burst", "general", { "burstCount" }, 1, 0, 1, 2, 10),
	field("bullet_speed", "general", { "bulletSpeed" }, 1, 0, 10, 50, 5000),
	field("noise", "general", { "noise" }, 1, 0, 5, 0, 1000),
	field("weight", "general", { "weight" }, 1, 1, 0.1, 0.1, 60),

	field("damage", "damage", { "damage" }, 1, 1, 1, 0, 500),
	field("pellets", "damage", { "pellets" }, 1, 0, 1, 1, 30),
	field("falloff_start", "damage", { "falloff", "start" }, 1, 0, 5, 0, 2000),
	field("falloff_stop", "damage", { "falloff", "stop" }, 1, 0, 5, 1, 3000),
	field("falloff_min", "damage", { "falloff", "minMul" }, 100, 0, 0.05, 0, 1),
	field("range", "damage", { "range" }, 1, 0, 10, 10, 3000),
	field("pierce", "damage", { "pierce" }, 1, 0, 1, 0, 5),
	field("bleeding", "damage", { "statusTraits", "bleeding" }, 100, 0, 0.01, 0, 1),
	field("fracture", "damage", { "statusTraits", "fracture" }, 100, 0, 0.01, 0, 1),
	field("trauma", "damage", { "statusTraits", "trauma" }, 100, 0, 0.01, 0, 1),

	field("recoil_up", "control", { "recoilPitch" }, 1, 2, 0.05, 0, 20),
	field("recoil_side", "control", { "recoilYaw" }, 1, 2, 0.05, 0, 20),
	field("recoil_up_semi", "control", { "recoilPitchSemi" }, 1, 2, 0.05, 0, 20),
	field("recoil_side_semi", "control", { "recoilYawSemi" }, 1, 2, 0.05, 0, 20),
	field("recoil_recover", "control", { "recoilRecover" }, 1, 1, 0.5, 0, 60),

	field("aim_time", "handling", { "aimTime" }, 1000, 0, 0.01, 0.05, 3),
	field("sprint_fire", "handling", { "sprintFireDelay" }, 1000, 0, 0.01, 0, 2),
	field("move", "handling", { "moveMul" }, 100, 0, 0.01, 0.3, 1.2),
	field("aim_walk", "handling", { "aimWalkMul" }, 100, 0, 0.05, 0.1, 1),
	field("reload", "handling", { "reloadTime" }, 1, 2, 0.1, 0.1, 20),
	field("draw", "handling", { "drawTime" }, 1, 2, 0.02, 0.05, 5),
	field("holster", "handling", { "holsterTime" }, 1, 2, 0.02, 0, 5),
	field("spin_up", "handling", { "spinUpTime" }, 1, 2, 0.05, 0, 5),

	field("bloom", "stability", { "bloomPerShot" }, 1, 2, 0.05, 0, 20),
	field("bloom_max", "stability", { "bloomMax" }, 1, 2, 0.1, 0, 30),
	field("bloom_recover", "stability", { "bloomRecover" }, 1, 1, 0.5, 0.1, 60),
	field("spread_walk", "stability", { "spread", "walk" }, 1, 2, 0.1, 0, 30),
	field("spread_sprint", "stability", { "spread", "sprint" }, 1, 2, 0.1, 0, 30),

	field("spread_aim", "accuracy", { "spread", "aim" }, 1, 2, 0.01, 0, 20),
	field("spread_stand", "accuracy", { "spread", "stand" }, 1, 2, 0.1, 0, 30),
	field("pellet_spread", "accuracy", { "pelletSpread" }, 1, 2, 0.1, 0, 30),
}

-- Số của phụ kiện: cách hiện và bước theo khóa. Khóa phần trăm (GunStats.PERCENT) dùng chung một dòng.
local ADD: { [string]: { nameKey: string, show: number, places: number, step: number, min: number, max: number } } = {
	aimTime = { nameKey = "tune.att.aim_time", show = 1000, places = 0, step = 0.005, min = -1, max = 1 },
	drawTime = { nameKey = "tune.att.draw", show = 1, places = 2, step = 0.01, min = -1, max = 2 },
	moveMul = { nameKey = "tune.att.move", show = 100, places = 0, step = 0.01, min = -0.5, max = 0.5 },
	weight = { nameKey = "tune.att.weight", show = 1, places = 2, step = 0.05, min = -20, max = 20 },
}

local function read(target: any, path: { string }): number?
	if path[1] == "statusTraits" then
		local traits: { Types.StatusTrait } = target.statusTraits or {}
		for _, trait in traits do
			if trait.status == path[2] then
				return trait.chance
			end
		end
		return nil
	end
	local value = target
	for _, key in path do
		if type(value) ~= "table" then
			return nil
		end
		value = value[key]
	end
	return if type(value) == "number" then value else nil
end

local function write(target: any, path: { string }, value: number)
	if path[1] == "statusTraits" then
		local traits: { Types.StatusTrait } = target.statusTraits or {}
		for _, trait in traits do
			if trait.status == path[2] then
				trait.chance = value
			end
		end
		return
	end
	local last = #path
	local holder = target
	for index = 1, last - 1 do
		holder = holder[path[index]]
	end
	holder[path[last]] = value
end

-- Bản sao của khẩu gốc, mọi bảng con đều riêng. Khẩu ngắm được mà không ghi tốc độ đi khi ngắm thì ghi số chung vào,
-- để menu có dòng đó.
local function baseOf(gunId: string): Types.GunDef?
	local source = Weapons.guns[gunId]
	if source == nil then
		return nil
	end
	local gun = GunStats.copy(source)
	local traits = source.statusTraits
	if traits then
		local copied: { Types.StatusTrait } = {}
		for _, trait in traits do
			table.insert(copied, table.clone(trait))
		end
		gun.statusTraits = copied
	end
	local rates = source.modeRpm
	if rates then
		gun.modeRpm = table.clone(rates)
	end
	if gun.aimTime and gun.aimWalkMul == nil then
		gun.aimWalkMul = Combat.aimWalkMul
	end
	return gun
end

local function itemFields(item: Types.AttachmentDef): { Field }
	local list: { Field } = {}
	local prefix = `att/{item.id}/`
	local function add(group: string, key: string, nameKey: string, spec: any)
		table.insert(list, {
			id = `{prefix}{group}/{key}`,
			tab = "attachments",
			nameKey = nameKey,
			path = { group, key },
			show = spec.show,
			places = spec.places,
			step = spec.step,
			min = spec.min,
			max = spec.max,
			item = item.id,
		})
	end
	local percent = { show = 1, places = 1, step = 1, min = -95, max = 300 }
	for key in item.percent do
		add("percent", key, `tune.att.{key}`, percent)
	end
	for key in item.add do
		local spec = ADD[key]
		if spec then
			add("add", key, spec.nameKey, spec)
		end
	end
	if item.magazine then
		add("magazine", "count", "tune.att.magazine", { show = 1, places = 0, step = 1, min = 1, max = 500 })
	end
	local zoom: { number } = item.zoom or {}
	for index in zoom do
		add("zoom", tostring(index), `tune.att.zoom{index}`, { show = 1, places = 2, step = 0.25, min = 1, max = 20 })
	end
	table.sort(list, function(a: Field, b: Field): boolean
		return a.id < b.id
	end)
	return list
end

local function readItem(item: Types.AttachmentDef, path: { string }): number?
	local group, key = path[1], path[2]
	if group == "percent" then
		return item.percent[key]
	elseif group == "add" then
		return item.add[key]
	elseif group == "magazine" then
		return item.magazine
	end
	local zoom: { number } = item.zoom or {}
	return zoom[tonumber(key) or 0]
end

export type Sheet = {
	base: Types.GunDef,
	fields: { Field }, -- chỉ số của khẩu, theo thứ tự hiện
	items: { Types.AttachmentDef },
	itemFields: { [string]: { Field } }, -- mã món = các số của món
	byId: { [string]: Field },
	baseValue: { [string]: number }, -- mã chỉ số = số gốc
}

local sheets: { [string]: Sheet } = {}

-- Mọi thứ menu cần biết về một khẩu. nil khi không phải một trong 20 khẩu thật.
function GunTuning.sheet(gunId: string): Sheet?
	local cached = sheets[gunId]
	if cached then
		return cached
	end
	local base = baseOf(gunId)
	if base == nil then
		return nil
	end
	local sheet: Sheet = {
		base = base,
		fields = {},
		items = Attachments[gunId] or {},
		itemFields = {},
		byId = {},
		baseValue = {},
	}
	for _, def in FIELDS do
		local value = read(base, def.path)
		if value then
			table.insert(sheet.fields, def)
			sheet.byId[def.id] = def
			sheet.baseValue[def.id] = value
		end
	end
	for _, item in sheet.items do
		local list = itemFields(item)
		sheet.itemFields[item.id] = list
		for _, def in list do
			sheet.byId[def.id] = def
			sheet.baseValue[def.id] = readItem(item, def.path) or 0
		end
	end
	sheets[gunId] = sheet
	return sheet
end

local function round(value: number): number
	return math.floor(value * 10000 + 0.5) / 10000
end

-- Số hợp lệ cho một chỉ số: đúng kiểu, trong giới hạn, số đếm thì tròn. nil khi không phải số.
function GunTuning.clean(def: Field, value: any): number?
	if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
		return nil
	end
	local whole = def.step == math.floor(def.step) and def.places == 0 and def.show == 1
	return math.clamp(if whole then math.floor(value + 0.5) else round(value), def.min, def.max)
end

local function put(sheet: Sheet, preset: Preset, def: Field, value: number)
	if math.abs(value - sheet.baseValue[def.id]) < 1e-6 then
		preset.edits[def.id] = nil -- về đúng số gốc thì không còn là số đã sửa
	else
		preset.edits[def.id] = value
	end
end

-- Số đang đặt cho một chỉ số (chưa tính phụ kiện).
function GunTuning.valueOf(sheet: Sheet, preset: Preset, id: string): number
	return preset.edits[id] or sheet.baseValue[id]
end

function GunTuning.set(sheet: Sheet, preset: Preset, id: any, value: any): boolean
	local def = if type(id) == "string" then sheet.byId[id] else nil
	local cleaned = if def then GunTuning.clean(def, value) else nil
	if def == nil or cleaned == nil then
		return false
	end
	put(sheet, preset, def, cleaned)
	return true
end

-- Cộng `steps` bước (âm là trừ).
function GunTuning.nudge(sheet: Sheet, preset: Preset, id: any, steps: any): boolean
	local def = if type(id) == "string" then sheet.byId[id] else nil
	if def == nil or type(steps) ~= "number" or steps ~= math.floor(steps) or math.abs(steps) > 20 then
		return false
	end
	return GunTuning.set(sheet, preset, id, GunTuning.valueOf(sheet, preset, def.id) + steps * def.step)
end

function GunTuning.reset(preset: Preset, id: any): boolean
	if type(id) ~= "string" or preset.edits[id] == nil then
		return false
	end
	preset.edits[id] = nil
	return true
end

function GunTuning.itemOf(sheet: Sheet, itemId: any): Types.AttachmentDef?
	for _, item in sheet.items do
		if item.id == itemId then
			return item
		end
	end
	return nil
end

-- Lắp một món vào chỗ của nó, hay tháo ra nếu đang lắp.
function GunTuning.toggleItem(sheet: Sheet, preset: Preset, itemId: any): boolean
	local item = GunTuning.itemOf(sheet, itemId)
	if item == nil then
		return false
	end
	if preset.parts[item.slot] == item.id then
		preset.parts[item.slot] = nil
	else
		preset.parts[item.slot] = item.id
	end
	return true
end

-- Bỏ mọi thứ không hợp lệ trong một bản đọc từ kho.
function GunTuning.cleanPreset(gunId: string, raw: any): Preset
	local out = TuningSets.preset()
	local sheet = GunTuning.sheet(gunId)
	if sheet == nil or type(raw) ~= "table" then
		return out
	end
	if type(raw.edits) == "table" then
		for id, value in raw.edits do
			GunTuning.set(sheet, out, id, value)
		end
	end
	if type(raw.parts) == "table" then
		for slot, itemId in raw.parts do
			local item = GunTuning.itemOf(sheet, itemId)
			if item and item.slot == slot then
				out.parts[slot] = item.id
			end
		end
	end
	return out
end

-- Các món đang lắp, số của món đã theo phần sửa.
local function itemsOf(sheet: Sheet, preset: Preset): { Types.AttachmentDef }
	local out: { Types.AttachmentDef } = {}
	for _, item in GunStats.pick(sheet.items, preset.parts) do
		local copy = table.clone(item)
		copy.percent = table.clone(item.percent)
		copy.add = table.clone(item.add)
		local zoom = item.zoom
		if zoom then
			copy.zoom = table.clone(zoom)
		end
		for _, def in sheet.itemFields[item.id] do
			local value = preset.edits[def.id]
			if value then
				local group, key = def.path[1], def.path[2]
				if group == "percent" then
					copy.percent[key] = value
				elseif group == "add" then
					copy.add[key] = value
				elseif group == "magazine" then
					copy.magazine = value
				elseif copy.zoom then
					copy.zoom[tonumber(key) or 1] = value
				end
			end
		end
		table.insert(out, copy)
	end
	return out
end

-- Khẩu súng đang dùng và hình phụ kiện của nó. Bản rỗng trả về nil: dùng thẳng số gốc ở Data.
function GunTuning.build(gunId: string, preset: Preset): (Types.GunDef?, { [string]: string }?)
	local base = baseOf(gunId)
	local sheet = GunTuning.sheet(gunId)
	if base == nil or sheet == nil or TuningSets.isEmpty(preset) then
		return nil, nil
	end
	for _, def in sheet.fields do
		local value = preset.edits[def.id]
		if value then
			write(base, def.path, value)
		end
	end
	local items = itemsOf(sheet, preset)
	local gun = GunStats.fit(base, items)
	gun.falloff.stop = math.max(gun.falloff.stop, gun.falloff.start + 1)
	return gun, if #items > 0 then GunStats.look(items) else nil
end

-- Số của một chỉ số trên khẩu đã lắp phụ kiện (cột "lắp" của menu).
function GunTuning.fitted(gun: Types.GunDef, def: Field): number?
	return read(gun, def.path)
end

-- Ai được mở menu và gửi lệnh sửa. Game chính: không ai.
function GunTuning.allowed(
	places: Travel.Config,
	config: { allowOwner: boolean, allowUserIds: { number } },
	placeId: number,
	studio: boolean,
	ownerId: number,
	userId: number
): boolean
	if not Travel.isDev(places, placeId, studio) then
		return false
	end
	return (studio and (userId == -1 or userId == -2))
		or (config.allowOwner and ownerId ~= 0 and userId == ownerId)
		or table.find(config.allowUserIds, userId) ~= nil
end

local function shortNumber(value: number): string
	return (string.format("%.4f", value):gsub("0+$", ""):gsub("%.$", ""))
end

-- Đoạn chữ để chép gửi người ghi số vào repo: mỗi khẩu đã sửa một đoạn, đủ mọi chỗ khác gốc.
function GunTuning.export(all: { [string]: TuningSets.Sets }): string
	local lines: { string } = {}
	for _, gunId in Weapons.order do
		local sets = all[gunId]
		local sheet = GunTuning.sheet(gunId)
		if sets == nil or sheet == nil or TuningSets.isEmpty(sets.draft) then
			continue
		end
		local mark = if TuningSets.dirty(sets) then "*" else ""
		table.insert(lines, `[{gunId}] set={sets.current}{mark}`)
		for _, slot in Types.ATTACHMENT_SLOTS do
			local itemId = sets.draft.parts[slot]
			if itemId then
				table.insert(lines, `{slot} = {itemId}`)
			end
		end
		local ids: { string } = {}
		for id in sets.draft.edits do
			table.insert(ids, id)
		end
		table.sort(ids)
		for _, id in ids do
			local def = sheet.byId[id]
			local name = if def.item then id else table.concat(def.path, ".")
			table.insert(lines, `{name}: {shortNumber(sheet.baseValue[id])} -> {shortNumber(sets.draft.edits[id])}`)
		end
		table.insert(lines, "")
	end
	return table.concat(lines, "\n")
end

return GunTuning

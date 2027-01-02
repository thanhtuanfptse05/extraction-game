--!strict
-- Bảng mô tả mọi thông số chỉnh được trong menu DEV, dựng từ các bảng gốc và luật của Lõi (hòm, kinh tế, súng).
-- Tệp này có hàm và gọi luật nên thuộc lớp Lõi, không phải bảng thông số (docs/kien-truc.md mục 2).
local DevCrates = if script then require(script.Parent.DevCrates) else require("./DevCrates")
local Data = if script then require(script.Parent.Parent.Data.DevLoot) else require("../Data/DevLoot")
local Economy = if script then require(script.Parent.DevEconomy) else require("./DevEconomy")
local GunTuning = if script then require(script.Parent.GunTuning) else require("./GunTuning")

export type Field = {
	key: string,
	label: string,
	description: string,
	base: number,
	min: number,
	max: number,
	step: number,
	mode: "Live" | "Next Spawn",
	group: string,
	target: string,
	action: string,
}

local Schema = {}

function Schema.item(code: string, kind: "value" | "weight"): Field?
	local entry = Economy.byCode[code]
	if not entry then
		return nil
	end
	local weight = kind == "weight"
	return {
		key = `items.{code}.{kind}`,
		label = if weight then "dev.weight" else "dev.value",
		description = if weight then "dev.desc_weight" else "dev.desc_price",
		base = if weight then entry.def.weight else entry.def.value,
		min = 0,
		max = if weight then Economy.maxWeight else Economy.maxValue,
		step = if weight then 0.01 else 1,
		mode = "Live",
		group = "item",
		target = code,
		action = if weight then "set_weight" else "set",
	}
end

local economyKeys = {
	nhan = "dev.npc_multiplier",
	phanST = "dev.collectible_chance",
	phanTien = "dev.cash_chance",
	phanTheoThe = "dev.tag_bonus",
}
Schema.economyKeys = { "nhan", "phanST", "phanTien", "phanTheoThe" }

function Schema.economy(key: string): Field?
	local label = economyKeys[key]
	if not label then
		return nil
	end
	return {
		key = `economy.{key}`,
		label = label,
		description = if key == "nhan" then "dev.desc_price" else "dev.desc_loot",
		base = if key == "nhan"
			then Data.npcMultiplier
			elseif key == "phanST" then DevCrates.defaults.collectible
			elseif key == "phanTien" then DevCrates.defaults.cash
			else DevCrates.defaults.tagBonus,
		min = 0,
		max = if key == "nhan" then 5 else 100,
		step = if key == "nhan" then 0.01 else 1,
		mode = if key == "nhan" then "Live" else "Next Spawn",
		group = "economy",
		target = key,
		action = "set",
	}
end

function Schema.gun(gunId: string, fieldId: string): Field?
	local sheet = GunTuning.sheet(gunId)
	local field = if sheet then sheet.byId[fieldId] else nil
	if not sheet or not field then
		return nil
	end
	return {
		key = `guns.{gunId}.{fieldId}`,
		label = field.nameKey,
		description = "dev.desc_gun",
		base = sheet.baseValue[fieldId],
		min = field.min,
		max = field.max,
		step = field.step,
		mode = "Live",
		group = "gun",
		target = gunId,
		action = fieldId,
	}
end

function Schema.resolve(key: string): Field?
	local code, field = string.match(key, "^items%.([%w_]+)%.([%w_]+)$")
	if code and (field == "value" or field == "weight") then
		return Schema.item(code, field)
	end
	local economyKey = string.match(key, "^economy%.([%w_]+)$")
	if economyKey then
		return Schema.economy(economyKey)
	end
	local gunId, gunField = string.match(key, "^guns%.([%w_]+)%.(.+)$")
	return if gunId and gunField then Schema.gun(gunId, gunField) else nil
end

-- Serialize only source values and limits. Compare text exactly when reading a Dev preset.
function Schema.baseline(group: "economy" | "guns", gunIds: { string }?): string
	local rows = { "schema1" }
	local function add(field: Field?)
		if field then
			table.insert(rows, `{field.key}:{field.base}:{field.min}:{field.max}:{field.step}`)
		end
	end
	if group == "economy" then
		for _, key in Schema.economyKeys do
			add(Schema.economy(key))
		end
		for code in Economy.byCode do
			add(Schema.item(code, "value"))
			add(Schema.item(code, "weight"))
			local rule = Economy.tradeFor(code)
			if rule then
				for index, part in (rule.recipe or {}) :: { { code: string, count: number } } do
					table.insert(rows, `{code}:recipe:{index}:{part.code}:{part.count}`)
				end
				for index, part in (rule.salvage or {}) :: { { code: string, count: number } } do
					table.insert(rows, `{code}:salvage:{index}:{part.code}:{part.count}`)
				end
			end
		end
	else
		for _, gunId in (gunIds or {}) :: { string } do
			local sheet = GunTuning.sheet(gunId)
			if sheet then
				for fieldId in sheet.byId do
					add(Schema.gun(gunId, fieldId))
				end
			end
		end
	end
	table.sort(rows)
	return table.concat(rows, "\n")
end

return Schema

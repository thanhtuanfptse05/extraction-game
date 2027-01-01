--!strict
-- Danh mục vật phẩm rời sinh từ bảng tương thích có sẵn. Giá và bậc TẠM cho Dev.
local Attachments = require("../Attachments")
local Types = require("../../Contracts/Types")
local Weapons = require("../Weapons")

local codes = require("../ShopAttachmentCodes")
local stock = {}
for _, row in require("../ShopStock") do
	local id = codes[row.code]
	if id then
		stock[id] = row
	end
end
local AttachmentItems = {}
local EMPTY: { Types.AttachmentDef } = {}
local list: { Types.ItemDef } = {}
local recorded: { [string]: { gun: string, part: Types.AttachmentDef } } = {}
local visuals: { [string]: { gun: string, look: { [string]: string } } } = {}

local function itemId(gun: string, part: Types.AttachmentDef): string
	local shared = "item_att_" .. part.id
	return if part.slot == "sight" or part.slot == "muzzle" then shared else shared .. "_" .. gun
end

function AttachmentItems.definition(gun: string, id: string): Types.AttachmentDef?
	for _, part in Attachments[gun] or EMPTY do
		if itemId(gun, part) == id then
			return part
		end
	end
	return nil
end

function AttachmentItems.selection(stack: Types.Stack): { [string]: string }?
	local parts = stack.attachments
	if not parts or next(parts) == nil then
		return nil
	end
	local selected: { [string]: string } = {}
	for slot, part in parts do
		selected[slot] = string.match(part.id, "^item_att_(.-)_wpn_") or string.sub(part.id, #"item_att_" + 1)
	end
	return selected
end

function AttachmentItems.visual(id: string): { gun: string, look: { [string]: string } }?
	return visuals[id]
end

for _, gun in Weapons.order do
	for _, part in Attachments[gun] or EMPTY do
		local id = itemId(gun, part)
		local row = stock[id]
		if not row then
			continue
		end
		if part.look and not visuals[id] then
			visuals[id] = { gun = gun, look = part.look }
		end
		if not recorded[id] then
			recorded[id] = { gun = gun, part = part }
			table.insert(list, {
				id = id,
				kind = "attachment",
				nameKey = "item." .. id .. ".name",
				weight = row.weight,
				value = row.value,
				rank = 1,
				stack = 1,
			})
		end
	end
end

AttachmentItems.byItem = recorded
AttachmentItems.list = list
return AttachmentItems

--!strict
-- Danh mục vật phẩm rời sinh từ bảng tương thích có sẵn. Giá và bậc TẠM cho Dev.
local Attachments = require("../Attachments")
local Types = require("../../Contracts/Types")
local Weapons = require("../Weapons")

local AttachmentItems = {}
local EMPTY: { Types.AttachmentDef } = {}
local list: { Types.ItemDef } = {}
local recorded: { [string]: boolean } = {}
local visuals: { [string]: { gun: string, look: { [string]: string } } } = {}

function AttachmentItems.id(part: string): string
	return `item_att_{part}`
end

function AttachmentItems.definition(gun: string, id: string): Types.AttachmentDef?
	for _, part in Attachments[Weapons.alias[gun] or gun] or EMPTY do
		if AttachmentItems.id(part.id) == id then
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
		selected[slot] = string.sub(part.id, #"item_att_" + 1)
	end
	return selected
end

function AttachmentItems.visual(id: string): { gun: string, look: { [string]: string } }?
	return visuals[id]
end

for _, gun in Weapons.order do
	for _, part in Attachments[gun] or EMPTY do
		local id = AttachmentItems.id(part.id)
		if part.look and not visuals[id] then
			visuals[id] = { gun = gun, look = part.look }
		end
		if not recorded[id] then
			recorded[id] = true
			table.insert(list, {
				id = id,
				kind = "attachment",
				nameKey = part.nameKey,
				weight = math.max(0, part.add.weight or 0),
				value = 0,
				rank = 1,
				stack = 1,
			})
		end
	end
end

AttachmentItems.list = list
return AttachmentItems

--!strict
-- Tra phụ kiện rời của súng trong bảng Shared/Data/ItemGroups/AttachmentItems. Logic thuần, test bằng Lune.

local AttachmentItems = require("../Data/ItemGroups/AttachmentItems")
local Types = require("../Contracts/Types")

local AttachmentParts = {}

-- Phần của khẩu `gun` ứng với món `id`; nil: món này không lắp được vào khẩu đó.
function AttachmentParts.definition(gun: string, id: string): Types.AttachmentDef?
	local byId = AttachmentItems.parts[gun]
	return if byId then byId[id] else nil
end

-- Phụ kiện đang lắp trên một khẩu súng: ô -> mã phần (đã bỏ tiền tố món và đuôi mã súng). nil: không lắp gì.
function AttachmentParts.selection(stack: Types.Stack): { [string]: string }?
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

-- Hình của một món phụ kiện: khẩu mẫu và các phần hình. nil: món không có hình riêng.
function AttachmentParts.visual(id: string): { gun: string, look: { [string]: string } }?
	return AttachmentItems.visuals[id]
end

return AttachmentParts

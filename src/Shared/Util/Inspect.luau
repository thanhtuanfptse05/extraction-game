--!strict
local Inspect = {}
local codes = require("../Config/InspectTimes")

function Inspect.code(id: string): string?
	local code = string.match(id, "^item_gd4_(%l%l%d%d)$")
	return if code and codes[code] then code else nil
end

function Inspect.allowed(
	area: string,
	key: any,
	id: string,
	kind: string,
	heldSlot: string?,
	heldItem: string?
): boolean
	if kind == "gun" then
		return area == "equip" and key == heldSlot and id == heldItem
	end
	return (area == "cell" or area == "safe" or area == "quick") and Inspect.code(id) ~= nil
end
function Inspect.owned(inv: any, uid: any): string?
	if not inv or type(uid) ~= "string" or #uid == 0 or #uid > 128 then
		return nil
	end
	for _, items in { inv.cells, inv.safe, inv.quick } do
		for _, stack in items do
			if stack.uid == uid then
				return Inspect.code(stack.id)
			end
		end
	end
	return nil
end
return Inspect

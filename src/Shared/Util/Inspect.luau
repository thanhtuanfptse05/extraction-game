--!strict
local Inspect = {}
local codes = require("../Config/InspectTimes")
local Press = require("../Config/InspectPress")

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

-- 0: tay đang đỡ món, 1: tay đang bấm vào món.
function Inspect.press(code: string, side: "right" | "left", time: number): number
	local entry = Press[code]
	local keys = if entry then entry[side] else nil
	if not keys then
		return 0
	end
	for i, key in keys do
		if time < key[1] then
			local before = keys[i - 1]
			if not before then
				return key[2]
			end
			local t = (time - before[1]) / (key[1] - before[1])
			return before[2] + (key[2] - before[2]) * (t * t * (3 - 2 * t))
		end
	end
	return keys[#keys][2]
end
return Inspect

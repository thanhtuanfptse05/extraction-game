--!strict
-- CX-064. Positive shell distance goes into the header. Positive cut is outside the silhouette.
local Rim = { height = 22, wideWidth = 320, edgeWidth = 190 }
local diagonal = 1 / math.sqrt(2)

function Rim.layout(width: number): (boolean, number, number)
	local inset = width >= 650
	local span = if inset then Rim.wideWidth else math.min(Rim.edgeWidth, width - 32)
	return inset, if inset then math.floor((width - span) * 0.5) else width - span, span
end

function Rim.sample(x: number, y: number, w: number, inset: boolean): (number, number, number)
	local right = w - x
	-- Match the 2.5 px outer stroke and highlight of the adjoining chassis.
	-- Four pixels of horizontal overlap let both strokes turn before the diagonal.
	local shoulder = if inset then math.min(x, right) else x
	local run = shoulder - 4
	local shell = math.min(y, math.max(y - 15, (y - run) * diagonal))
	local cut = math.min(4 - y, math.max(run, 0) - y)
	if not inset then
		-- Top edge ends at (w-13,4), then slopes 45 degrees to (w,17).
		cut = math.max(cut, (17 - right - y) * diagonal, -right)
	end
	local pitch = if inset then 20 else 16
	local count = if inset then 5 else 7
	local last = if inset then w - 26 else w - 15
	local u = last - x - (y - 7)
	local stripe = math.max(7 - y, y - 14, -u, u - (count - 1) * pitch - 10, (math.abs(u % pitch - 5) - 5) * diagonal)
	return shell, cut, stripe
end
return table.freeze(Rim)

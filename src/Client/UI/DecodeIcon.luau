--!strict
local expand = require("./ExpandThumbnail")

-- pack79.py prefixes each base64 string with its storage mode.
return function(mode: string, data: buffer, count: number): buffer
	if mode == "P" then
		return expand(data, count)
	end
	assert(buffer.len(data) == count * 4, "Invalid icon size")
	if mode == "R" then
		return data
	end
	assert(mode == "D", "Unknown icon encoding")
	local rgba = buffer.create(count * 4)
	local rg, g, bg, a = 0, 0, 0, 0
	local blue, alpha = count * 2, count * 3
	for i = 0, count - 1 do
		rg += buffer.readu8(data, i)
		g += buffer.readu8(data, count + i)
		bg += buffer.readu8(data, blue + i)
		a += buffer.readu8(data, alpha + i)
		-- writeu8 retains the low byte, inverting the encoder's modular differences.
		local j = i * 4
		buffer.writeu8(rgba, j, rg + g)
		buffer.writeu8(rgba, j + 1, g)
		buffer.writeu8(rgba, j + 2, bg + g)
		buffer.writeu8(rgba, j + 3, a)
	end
	return rgba
end

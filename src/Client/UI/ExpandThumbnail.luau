--!strict
-- Packed layout: RGB triples, one palette index per pixel, then alpha bytes.
return function(data: buffer, count: number): buffer
	local paletteBytes = buffer.len(data) - 2 * count
	assert(paletteBytes >= 3 and paletteBytes <= 768 and paletteBytes % 3 == 0, "Invalid palette")
	local rgba = buffer.create(4 * count)
	for i = 0, count - 1 do
		local color = 3 * buffer.readu8(data, paletteBytes + i)
		assert(color < paletteBytes, "Invalid palette index")
		buffer.copy(rgba, 4 * i, data, color, 3)
		buffer.writeu8(rgba, 4 * i + 3, buffer.readu8(data, paletteBytes + count + i))
	end
	return rgba
end

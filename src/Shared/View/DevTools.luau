--!strict
local Crates = require("../Core/DevCrates")

local DevTools = {}

local accents = {
	{ "a", "àáạảãâầấậẩẫăằắặẳẵÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴ" },
	{ "e", "èéẹẻẽêềếệểễÈÉẸẺẼÊỀẾỆỂỄ" },
	{ "i", "ìíịỉĩÌÍỊỈĨ" },
	{ "o", "òóọỏõôồốộổỗơờớợởỡÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠ" },
	{ "u", "ùúụủũưừứựửữÙÚỤỦŨƯỪỨỰỬỮ" },
	{ "y", "ỳýỵỷỹỲÝỴỶỸ" },
	{ "d", "đĐ" },
}
local ascii: { [number]: string } = {}
for _, row in accents do
	for _, code in utf8.codes(row[2]) do
		ascii[code] = row[1]
	end
end

function DevTools.searchText(value: string): string
	local ok, normalized = pcall(utf8.nfcnormalize, value)
	-- Ngoặc bọc gsub: chỉ lấy chuỗi kết quả, bỏ số lần thay.
	return string.lower((string.gsub(if ok then normalized else value, utf8.charpattern, function(char)
		return ascii[utf8.codepoint(char)] or char
	end)))
end

function DevTools.simulate(
	tier: number,
	tag: string?,
	area: string?,
	random: (number, number) -> number,
	settings: Crates.Settings
): ({ { id: string, chests: number, units: number } }, number)
	local totals: { [string]: { id: string, chests: number, units: number } } = {}
	local empty = 0
	for _ = 1, 100 do
		local seen: { [string]: boolean } = {}
		local drops = Crates.roll(tier, tag, area, random, settings)
		if #drops == 0 then
			empty += 1
		end
		for _, drop in drops do
			local stat = totals[drop.id]
			if not stat then
				stat = { id = drop.id, chests = 0, units = 0 }
				totals[drop.id] = stat
			end
			stat.units += drop.count
			if not seen[drop.id] then
				seen[drop.id] = true
				stat.chests += 1
			end
		end
	end
	local rows = {}
	for _, stat in totals do
		table.insert(rows, stat)
	end
	table.sort(rows, function(a, b)
		return if a.chests == b.chests then a.id < b.id else a.chests > b.chests
	end)
	return rows, empty
end

return DevTools

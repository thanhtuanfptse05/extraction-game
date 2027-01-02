--!strict
-- Cấp hòm theo mức độ của trận (Shared/Core/CrateTiers; Tuán chốt 01/01/2027): mỗi mức trên Dễ nâng mọi hòm một cấp, các
-- điểm trúng hòm xịn ra cấp trong ngoặc, riêng một điểm mỗi trận ra cấp cao nhất.

local CrateLooks = require("../src/Shared/Config/CrateLooks")
local CrateTiers = require("../src/Shared/Core/CrateTiers")
local Map08New = require("../src/Shared/Config/Map08New")
local RaidLayout = require("../src/Shared/Core/RaidLayout")
local RaidPlan = require("../src/Shared/Core/RaidPlan")

-- Số ngẫu nhiên có hạt giống, để bài test chạy lại ra cùng kết quả.
local function seeded(seed: number): (number, number) -> number
	local state = seed
	return function(min: number, max: number): number
		state = (state * 1103515245 + 12345) % 2147483648
		return min + state % (max - min + 1)
	end
end

-- Cấp của mọi hòm trong một trận ở `level`: trả số hòm theo cấp của hòm thường, của điểm trúng và của điểm trượt.
local function raid(level: string, seed: number)
	local sites = assert(Map08New.sites, "map có điểm địch")
	local best = assert(Map08New.topCrates, "map có hòm xịn")
	local rule = CrateTiers.rule(Map08New.crateLevels, level)
	local randInt = seeded(seed)
	local present: { number } = {}
	for index in sites do
		table.insert(present, index)
	end
	local hits = RaidPlan.pickTopCrates(sites :: any, present, best.count, randInt)
	local peaks = CrateTiers.pickPeak(sites :: any, present, hits, rule.peak, randInt)
	local plain: { [number]: number } = {}
	local hit: { [number]: number } = {}
	local miss: { [number]: number } = {}
	for _, index in present do
		local crates: { RaidLayout.Crate } = sites[index].crates or {}
		for _, crate in crates do
			local tier, look = CrateTiers.resolve(crate, rule, best.tier, hits[crate] == true, peaks[crate] == true)
			assert(tier, "hòm của map này đều có cấp")
			local bucket = if hits[crate] then hit elseif crate.top then miss else plain
			bucket[tier] = (bucket[tier] or 0) + 1
			local shape = if look then CrateLooks[look] else nil
			assert(shape, `hòm cấp {tier} thiếu mẫu`)
			if shape.tier ~= tier then
				error(`mẫu {look} là của cấp {shape.tier}, hòm là cấp {tier}`)
			end
		end
	end
	return plain, hit, miss, best.count
end

local function keys(counts: { [number]: number }): string
	local list: { number } = {}
	for tier in counts do
		table.insert(list, tier)
	end
	table.sort(list)
	local text: { string } = {}
	for _, tier in list do
		table.insert(text, tostring(tier))
	end
	return table.concat(text, ",")
end

return function(t: any)
	t.test("luật theo mức: thiếu bảng hay thiếu mức thì không nâng cấp nào", function()
		t.eq(CrateTiers.rule(nil, "hard").shift, 0)
		t.eq(CrateTiers.rule({ easy = { shift = 0, peak = 0 } }, "hard").shift, 0)
		t.eq(CrateTiers.rule({ hard = { shift = 2, peak = 1 } }, "hard").shift, 2)
		t.eq(CrateTiers.rule({ hard = { shift = 2, peak = 1 } }, nil).peak, 0)
	end)

	t.test(
		"nâng cấp: cộng theo mức, không vượt cấp 7, hòm không ghi cấp thì giữ nguyên",
		function()
			t.eq(CrateTiers.shifted(1, { shift = 0, peak = 0 }), 1)
			t.eq(CrateTiers.shifted(1, { shift = 1, peak = 1 }), 2)
			t.eq(CrateTiers.shifted(3, { shift = 2, peak = 1 }), 5)
			t.eq(CrateTiers.shifted(6, { shift = 2, peak = 1 }), 7)
			t.eq(CrateTiers.shifted(nil, { shift = 2, peak = 1 }), nil)
		end
	)

	t.test("mẫu hòm theo cấp mới: đúng cấp, ba mẫu của một cấp ra ba mẫu khác nhau", function()
		for from = 1, 6 do
			for to = from, 7 do
				local seen: { [string]: boolean } = {}
				local count = 0
				for name, look in CrateLooks do
					if look.tier == from then
						local mapped = assert(CrateTiers.look(name, to), `{name} lên cấp {to}`)
						t.eq(CrateLooks[mapped].tier, to)
						if not seen[mapped] then
							seen[mapped] = true
							count += 1
						end
					end
				end
				t.eq(count, 3, `cấp {from} lên cấp {to}`)
			end
		end
		t.eq(CrateTiers.look(nil, 5), nil)
		t.eq(CrateTiers.look("khong_co", 5), nil)
	end)

	t.test("Hồ Marlow mức Dễ: hòm cấp 1, 2, 3; điểm trúng ra cấp 4; điểm trượt cấp 3", function()
		for seed = 1, 20 do
			local plain, hit, miss, count = raid("easy", seed)
			t.eq(keys(plain), "1,2,3")
			t.eq(keys(hit), "4")
			t.eq(hit[4], count)
			t.eq(keys(miss), "3")
		end
	end)

	t.test(
		"Hồ Marlow mức Thường: hòm cấp 2, 3, 4; điểm trúng ra cấp 5, đúng một điểm cấp 6",
		function()
			for seed = 1, 20 do
				local plain, hit, miss, count = raid("normal", seed)
				t.eq(keys(plain), "2,3,4")
				t.eq(keys(hit), "5,6")
				t.eq(hit[6], 1)
				t.eq(hit[5], count - 1)
				t.eq(keys(miss), "4")
			end
		end
	)

	t.test(
		"Hồ Marlow mức Khó: hòm cấp 3, 4, 5; điểm trúng ra cấp 6, đúng một điểm cấp 7",
		function()
			for seed = 1, 20 do
				local plain, hit, miss, count = raid("hard", seed)
				t.eq(keys(plain), "3,4,5")
				t.eq(keys(hit), "6,7")
				t.eq(hit[7], 1)
				t.eq(hit[6], count - 1)
				t.eq(keys(miss), "5")
			end
		end
	)

	t.test("mỗi cấp hòm 1 đến 7 có tên riêng và bảng đồ riêng", function()
		for tier = 1, 7 do
			t.eq(RaidLayout.crateTitleKey(tier), `container.crate_tier{tier}`)
			t.eq(RaidLayout.crateLoot(tier, "loot_crate_basic"), `loot_crate_tier{tier}`)
		end
		t.eq(RaidLayout.crateLoot(8, "loot_crate_basic"), "loot_crate_basic")
	end)
end

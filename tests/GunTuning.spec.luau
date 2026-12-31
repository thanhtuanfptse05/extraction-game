--!strict
-- Menu chỉnh súng của bản Dev (GĐ4-SÚNG phần 3): số sửa được, giới hạn, bản lưu, ai được mở.
local Attachments = require("../src/Shared/Data/Attachments")
local Config = require("../src/Shared/Config/GunTuning")
local GunTuning = require("../src/Shared/Util/GunTuning")
local Places = require("../src/Shared/Config/Places")
local Strings = require("../src/Shared/Localization/Strings")
local TuningSets = require("../src/Shared/Util/TuningSets")
local Weapons = require("../src/Shared/Data/Weapons")

local M4 = "wpn_m4a1"

return function(t)
	local function sheetOf(id: string): GunTuning.Sheet
		return assert(GunTuning.sheet(id), id)
	end

	t.test(
		"20 khẩu đều có bảng số, tên từng dòng có trong bảng chuỗi, số gốc nằm trong giới hạn",
		function()
			t.eq(#Weapons.order, 20)
			for _, id in Weapons.order do
				local sheet = sheetOf(id)
				t.ok(#sheet.fields >= 20, `{id}: chỉ có {#sheet.fields} dòng`)
				for fieldId, def in sheet.byId do
					t.ok(Strings[def.nameKey] ~= nil, `{id}: thiếu chuỗi {def.nameKey}`)
					local value = sheet.baseValue[fieldId]
					t.ok(
						value >= def.min and value <= def.max,
						`{id}: {fieldId} gốc {value} ngoài {def.min}..{def.max}`
					)
					t.ok(
						math.abs((GunTuning.clean(def, value) :: number) - value) < 1e-6,
						`{id}: {fieldId} bị làm tròn`
					)
				end
			end
			for _, tab in GunTuning.TABS do
				t.ok(Strings[`tune.tab.{tab}`] ~= nil, tab)
			end
			for _, group in GunTuning.GROUPS do
				t.ok(Strings[`tune.group.{group}`] ~= nil, group)
			end
		end
	)

	t.test("mọi số của mọi phụ kiện đều sửa được", function()
		for id, items in Attachments do
			local sheet = sheetOf(id)
			for _, item in items do
				local want = if item.magazine then 1 else 0
				for _ in item.percent do
					want += 1
				end
				for _ in item.add do
					want += 1
				end
				want += #(item.zoom or {} :: { number })
				t.eq(#sheet.itemFields[item.id], want, `{id} {item.id}`)
			end
		end
	end)

	t.test("mã súng mẫu và mã lạ không có bảng số", function()
		t.eq(GunTuning.sheet("wpn_rifle_sample"), nil)
		t.eq(GunTuning.sheet("wpn_knife"), nil)
		t.eq(GunTuning.sheet("lung tung"), nil)
	end)

	t.test(
		"bản rỗng dùng thẳng số gốc; sửa một số thì chỉ số đó đổi, số gốc ở Data giữ nguyên",
		function()
			local sheet = sheetOf(M4)
			local preset = TuningSets.preset()
			t.eq(GunTuning.build(M4, preset), nil)
			local before = Weapons.guns[M4].aimTime
			t.eq(GunTuning.set(sheet, preset, "aim_time", 0.6), true)
			t.eq(GunTuning.set(sheet, preset, "bleeding", 0.5), true)
			local gun = assert(GunTuning.build(M4, preset))
			t.eq(gun.aimTime, 0.6)
			t.eq(gun.damage, Weapons.guns[M4].damage)
			t.eq(Weapons.guns[M4].aimTime, before)
			for _, trait in Weapons.guns[M4].statusTraits or {} do
				t.ok(trait.chance ~= 0.5, "tỉ lệ gốc không bị sửa theo")
			end
		end
	)

	t.test("trừ, cộng theo bước; về đúng số gốc thì hết là số đã sửa", function()
		local sheet = sheetOf(M4)
		local preset = TuningSets.preset()
		local base = sheet.baseValue.damage
		t.eq(GunTuning.nudge(sheet, preset, "damage", 3), true)
		t.eq(preset.edits.damage, base + 3)
		t.eq(GunTuning.nudge(sheet, preset, "damage", -3), true)
		t.eq(preset.edits.damage, nil)
		for _ = 1, 10 do
			GunTuning.nudge(sheet, preset, "spread_aim", 1)
			GunTuning.nudge(sheet, preset, "spread_aim", -1)
		end
		t.eq(next(preset.edits), nil, "cộng rồi trừ không để lại số lẻ")
	end)

	t.test("số ngoài giới hạn bị kẹp, thứ không phải số bị từ chối", function()
		local sheet = sheetOf(M4)
		local preset = TuningSets.preset()
		GunTuning.set(sheet, preset, "damage", 1e9)
		t.eq(preset.edits.damage, sheet.byId.damage.max)
		GunTuning.set(sheet, preset, "magazine", 30.6)
		t.eq(preset.edits.magazine, 31)
		for _, bad in { 0 / 0, math.huge, -math.huge, "12", true, {} } :: { any } do
			t.eq(GunTuning.set(sheet, preset, "rpm", bad), false)
		end
		t.eq(GunTuning.set(sheet, preset, "id", 5), false)
		t.eq(GunTuning.set(sheet, preset, nil, 5), false)
		t.eq(GunTuning.nudge(sheet, preset, "rpm", 0.5), false)
		t.eq(GunTuning.nudge(sheet, preset, "rpm", 1000), false)
		t.eq(preset.edits.rpm, nil)
	end)

	t.test(
		"lắp giảm thanh: tiếng súng M4A1 từ 120 còn 42; sửa số của món thì theo số mới; tháo ra thì về gốc",
		function()
			local sheet = sheetOf(M4)
			local preset = TuningSets.preset()
			t.eq(sheet.baseValue.noise, 120)
			t.eq(GunTuning.toggleItem(sheet, preset, "muzzle_suppressor"), true)
			local gun, look = GunTuning.build(M4, preset)
			t.ok(math.abs(assert(gun).noise - 42) < 0.01)
			t.ok(look ~= nil and next(look) ~= nil, "có hình phụ kiện")
			GunTuning.set(sheet, preset, "att/muzzle_suppressor/percent/on", -50)
			t.ok(math.abs(assert((GunTuning.build(M4, preset))).noise - 60) < 0.01)
			t.eq(GunTuning.toggleItem(sheet, preset, "muzzle_suppressor"), true)
			t.eq(preset.parts.muzzle, nil)
			t.eq(assert((GunTuning.build(M4, preset))).noise, 120)
			t.eq(GunTuning.toggleItem(sheet, preset, "khong_co"), false)
		end
	)

	t.test("bản lưu: thêm tối đa, lưu đè, nạp bản gốc không làm mất bản đã lưu", function()
		local sheet = sheetOf(M4)
		local sets = TuningSets.new()
		GunTuning.set(sheet, sets.draft, "aim_time", 0.6)
		t.eq(TuningSets.dirty(sets), true)
		t.eq(TuningSets.save(sets, Config.maxSets), true) -- đang ở bản gốc: thành bản 1
		t.eq(sets.current, 1)
		t.eq(TuningSets.dirty(sets), false)
		t.eq(TuningSets.select(sets, 0), true)
		t.eq(TuningSets.isEmpty(sets.draft), true)
		t.eq(#sets.saved, 1)
		t.eq(TuningSets.select(sets, 1), true)
		t.eq(sets.draft.edits.aim_time, 0.6)
		GunTuning.set(sheet, sets.draft, "aim_time", 0.8)
		t.eq(sets.saved[1].edits.aim_time, 0.6, "chưa lưu thì bản cũ còn nguyên")
		for _ = 2, Config.maxSets do
			t.eq(TuningSets.add(sets, Config.maxSets), true)
		end
		t.eq(TuningSets.add(sets, Config.maxSets), false)
		t.eq(TuningSets.select(sets, Config.maxSets + 1), false)
		t.eq(TuningSets.select(sets, 1.5), false)
	end)

	t.test("đọc lại từ kho: giữ bản hợp lệ, bỏ phần hỏng", function()
		local function clean(raw: any): TuningSets.Preset
			return GunTuning.cleanPreset(M4, raw)
		end
		local sets = TuningSets.new()
		sets.draft.edits.damage = 40
		sets.draft.parts.muzzle = "muzzle_suppressor"
		TuningSets.add(sets, 5)
		local back = TuningSets.decode(TuningSets.encode(sets), 5, clean)
		t.eq(back.current, 1)
		t.eq(back.draft.edits.damage, 40)
		t.eq(back.draft.parts.muzzle, "muzzle_suppressor")
		local broken = TuningSets.decode({
			current = 9,
			saved = {
				{ edits = { damage = "x", khong_co = 3, rpm = 1e12 }, parts = { sight = "muzzle_suppressor" } },
				5,
			},
		}, 5, clean)
		t.eq(broken.current, 0)
		t.eq(#broken.saved, 2)
		t.eq(broken.saved[1].edits.damage, nil)
		t.eq(broken.saved[1].edits.rpm, 4000)
		t.eq(next(broken.saved[1].parts), nil)
		t.eq(#TuningSets.decode("hỏng", 5, clean).saved, 0)
	end)

	t.test("xuất số có đủ mọi chỗ đã sửa của mọi khẩu", function()
		local sheet = sheetOf(M4)
		local sets = TuningSets.new()
		GunTuning.set(sheet, sets.draft, "aim_time", 0.6)
		GunTuning.set(sheet, sets.draft, "spread_walk", 5)
		GunTuning.toggleItem(sheet, sets.draft, "muzzle_suppressor")
		GunTuning.set(sheet, sets.draft, "att/muzzle_suppressor/percent/on", -50)
		local text = GunTuning.export({ [M4] = sets, wpn_ak_47 = TuningSets.new() })
		for _, want in
			{
				"[wpn_m4a1] set=0*",
				"muzzle = muzzle_suppressor",
				`aimTime: {sheet.baseValue.aim_time} -> 0.6`,
				"spread.walk: ",
				"att/muzzle_suppressor/percent/on: -65 -> -50",
			}
		do
			t.ok(string.find(text, want, 1, true) ~= nil, `thiếu "{want}" trong:\n{text}`)
		end
		t.eq(string.find(text, "ak_47", 1, true), nil, "khẩu còn nguyên gốc thì không xuất")
	end)

	t.test(
		"chỉ người được phép ở bản Dev mở được; game chính thì không ai mở được",
		function()
			local places = table.clone(Places) :: any
			places.main = { base = 11, raid = 12 }
			local config = { allowOwner = true, allowUserIds = { 7 } }
			local function allowed(placeId: number, studio: boolean, userId: number): boolean
				return GunTuning.allowed(places, config, placeId, studio, 99, userId)
			end
			t.eq(allowed(Places.dev.base, false, 99), true, "chủ game")
			t.eq(allowed(Places.dev.raid, false, 7), true, "có trong danh sách")
			t.eq(allowed(Places.dev.raid, false, 5), false, "người ngoài")
			t.eq(allowed(11, false, 99), false, "game chính, kể cả chủ game")
			t.eq(allowed(12, false, 7), false)
			t.eq(allowed(0, false, 99), false)
			t.eq(allowed(0, true, -1), true, "Studio mô phỏng 1")
			t.eq(allowed(0, true, -2), true, "Studio mô phỏng 2")
			t.eq(allowed(0, true, 5), false, "Studio vẫn kiểm UserId")
		end
	)
end

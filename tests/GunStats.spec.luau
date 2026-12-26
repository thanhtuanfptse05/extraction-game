--!strict
-- Số súng sau khi lắp phụ kiện (GĐ4-SÚNG) phải khớp bản mô phỏng cân bằng: docs/design/GD4/sung/mau-kiem-lap.json.
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local Attachments = require("../src/Shared/Data/Attachments")
local GunStats = require("../src/Shared/Util/GunStats")
local Guns = require("../src/Shared/Config/Guns")
local LiveGuns = require("../src/Shared/Util/LiveGuns")
local Strings = require("../src/Shared/Localization/Strings")
local Weapons = require("../src/Shared/Data/Weapons")

local DIR = "docs/design/GD4/sung/"
local FIELDS = {
	"damage",
	"rpm",
	"magazine",
	"reloadTime",
	"bulletSpeed",
	"range",
	"recoilPitch",
	"recoilYaw",
	"recoilPitchSemi",
	"recoilYawSemi",
	"recoilRecover",
	"bloomPerShot",
	"bloomMax",
	"bloomRecover",
	"aimTime",
	"sprintFireDelay",
	"moveMul",
	"drawTime",
	"holsterTime",
	"noise",
	"weight",
	"pelletSpread",
	"pelletSpreadX",
	"pelletSpreadY",
	"spinUpTime",
}

return function(t)
	local numbers = serde.decode("json", fs.readFile(DIR .. "so-sung.json")) :: any
	local cases = (serde.decode("json", fs.readFile(DIR .. "mau-kiem-lap.json")) :: any).cases
	local source: { [string]: any } = {}
	for _, gun in numbers.guns do
		source[gun.id] = gun
	end

	local function same(where: string, got: any, want: any)
		for _, field in FIELDS do
			local w = want[field]
			-- 0 trong bảng số nghĩa là khẩu không có mục đó.
			if w ~= nil and not (w == 0 and got[field] == nil) and got[field] ~= nil then
				t.ok(math.abs(got[field] - w) < 0.001, `{where}: {field} ra {got[field]}, bảng số {w}`)
			end
		end
		for _, key in { "stand", "walk", "sprint", "aim" } do
			local w = want.spread[key]
			if w ~= nil then
				t.ok(
					math.abs((got.spread[key] or 0) - w) < 0.001,
					`{where}: spread.{key} ra {got.spread[key]}, bảng số {w}`
				)
			end
		end
		for _, key in { "start", "stop", "minMul" } do
			t.ok(math.abs(got.falloff[key] - want.falloff[key]) < 0.001, `{where}: falloff.{key}`)
		end
		local scores = GunStats.scores(got) :: any
		for key, w in want.scores do
			t.ok(math.abs(scores[key] - w) <= 1, `{where}: điểm {key} ra {scores[key]}, bảng số {w}`)
		end
	end

	t.test("20 khẩu trong Data khớp bảng số đã duyệt, kể cả sáu thanh điểm", function()
		t.eq(#Weapons.order, 20)
		for _, id in Weapons.order do
			same(id, Weapons.guns[id], source[id])
		end
	end)

	t.test("lắp phụ kiện ra đúng số của bản mô phỏng", function()
		t.ok(#cases >= 10)
		for _, case in cases do
			local ids: { [string]: string } = {}
			for _, name in case.attachments do
				for index, item in source[case.gun].attachments do
					if item.name == name then
						local def = Attachments[case.gun][index]
						ids[def.slot] = def.id
					end
				end
			end
			local items = GunStats.pick(Attachments[case.gun], ids)
			t.eq(#items, #case.attachments, `{case.gun}: thiếu món`)
			same(
				`{case.gun} + {table.concat(case.attachments, ", ")}`,
				GunStats.fit(Weapons.guns[case.gun], items),
				case.result
			)
		end
	end)

	t.test("lắp phụ kiện không sửa số gốc", function()
		local before = Weapons.guns.wpn_m4a1.spread.walk
		GunStats.fit(Weapons.guns.wpn_m4a1, Attachments.wpn_m4a1)
		t.eq(Weapons.guns.wpn_m4a1.spread.walk, before)
	end)

	t.test(
		"mỗi món: mã không trùng trong một khẩu, khóa số có thật, có tên, có hình đúng khe",
		function()
			for id, list in Attachments do
				local seen: { [string]: boolean } = {}
				local parts = require(`../src/Shared/Models/GunParts/{Guns.byItem[id]}`) :: any
				for _, item in list do
					t.ok(seen[item.id] == nil, `{id}: trùng mã {item.id}`)
					seen[item.id] = true
					t.ok(Strings[item.nameKey] ~= nil, `thiếu chuỗi {item.nameKey}`)
					for key in item.percent do
						t.ok(GunStats.PERCENT[key] ~= nil, `{id} {item.id}: phần trăm lạ {key}`)
					end
					for slot, option in item.look or {} do
						t.ok(
							parts.slots[slot] ~= nil and table.find(parts.slots[slot].options, option) ~= nil,
							`{id} {item.id}: model không có {slot}={option}`
						)
					end
				end
			end
		end
	)

	t.test("số đang dùng: đổi qua LiveGuns, mã mẫu theo khẩu thật, bỏ đi thì về gốc", function()
		local changed: { string } = {}
		LiveGuns.onChanged(function(id)
			table.insert(changed, id)
		end)
		local gun = GunStats.copy(Weapons.guns.wpn_m4a1)
		gun.damage = 99
		LiveGuns.set("wpn_m4a1", gun, { dau = "giam_thanh" })
		t.eq((LiveGuns.get("wpn_rifle_sample") :: any).damage, 99)
		t.eq((LiveGuns.look("wpn_rifle_sample") :: any).dau, "giam_thanh")
		LiveGuns.set("wpn_m4a1", nil)
		t.eq((LiveGuns.get("wpn_rifle_sample") :: any).damage, Weapons.guns.wpn_m4a1.damage)
		t.eq(LiveGuns.look("wpn_m4a1"), nil)
		t.eq(#changed, 2)
		t.eq(LiveGuns.get("khong_co"), nil)
	end)
end

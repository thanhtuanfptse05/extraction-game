--!strict
-- Phép tính của sáu nhóm súng (D-022, phiếu GĐ1.3): giảm theo cự ly, chế độ bắn, cầm súng lên,
-- đổi cấp đạn, xuyên nhiều mục tiêu.
local CombatMath = require("../src/Shared/Util/CombatMath")
local Assets = require("../src/Shared/Contracts/Assets")
local Catalog = require("../src/Shared/Models/Catalog")
local Config = require("../src/Shared/Config/Combat")
local Items = require("../src/Shared/Data/Items")
local Shape = require("../src/Shared/Models/Shape")
local Weapons = require("../src/Shared/Data/Weapons")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-9
end

return function(t)
	local falloff = { start = 40, stop = 90, minMul = 0.6 }

	t.test("giảm theo cự ly: đủ sát thương trong tầm hiệu quả", function()
		t.eq(CombatMath.falloff(0, falloff), 1)
		t.eq(CombatMath.falloff(40, falloff), 1)
	end)

	t.test("giảm theo cự ly: giảm đều tới mức thấp nhất rồi giữ", function()
		t.ok(near(CombatMath.falloff(65, falloff), 0.8))
		t.eq(CombatMath.falloff(90, falloff), 0.6)
		t.eq(CombatMath.falloff(400, falloff), 0.6)
		local last = 1
		for d = 40, 100, 5 do
			local mul = CombatMath.falloff(d, falloff)
			t.ok(mul <= last, `không tăng lại ở {d} stud`)
			last = mul
		end
	end)

	t.test("giảm theo cự ly: không có bảng thì không giảm", function()
		t.eq(CombatMath.falloff(1000, nil), 1)
	end)

	t.test("giảm theo cự ly: bảng lỗi (stop <= start) không chia cho 0", function()
		t.eq(CombatMath.falloff(50, { start = 50, stop = 50, minMul = 0.5 }), 1)
		t.eq(CombatMath.falloff(51, { start = 50, stop = 50, minMul = 0.5 }), 0.5)
	end)

	t.test("đổi chế độ bắn đi một vòng", function()
		local modes: { CombatMath.FireMode } = { "auto", "semi" }
		t.eq(CombatMath.nextFireMode(modes, "auto"), "semi")
		t.eq(CombatMath.nextFireMode(modes, "semi"), "auto")
		t.eq(CombatMath.nextFireMode(modes, nil), "auto")
		t.eq(
			CombatMath.nextFireMode(modes, "burst"),
			"auto",
			"chế độ khẩu không có thì về chế độ đầu"
		)
		t.eq(CombatMath.nextFireMode({ "semi" }, "semi"), "semi", "khẩu một chế độ thì giữ nguyên")
		t.eq(CombatMath.nextFireMode({}, nil), nil)
	end)

	t.test("số viên mỗi lần bấm cò", function()
		t.eq(CombatMath.shotsPerPull("semi", nil), 1)
		t.eq(CombatMath.shotsPerPull("burst", 3), 3)
		t.eq(CombatMath.shotsPerPull("burst", nil), 3)
		t.eq(CombatMath.shotsPerPull("burst", 0), 1)
		t.eq(CombatMath.shotsPerPull("auto", nil), math.huge)
		t.eq(CombatMath.shotsPerPull("both", nil), 1)
		t.eq(CombatMath.shotsPerPull("pump", nil), 1)
	end)

	t.test("bắn cả hai nòng tốn hai viên, còn một viên thì bắn một", function()
		t.eq(CombatMath.roundsPerShot("both", 2), 2)
		t.eq(CombatMath.roundsPerShot("both", 1), 1)
		t.eq(CombatMath.roundsPerShot("both", nil), 2)
		t.eq(CombatMath.roundsPerShot("semi", 2), 1)
	end)

	t.test("nhịp bắn và độ giật theo chế độ", function()
		local spas = Weapons.guns.wpn_spas_12
		t.ok(CombatMath.rpmOf(spas, "pump") < CombatMath.rpmOf(spas, "semi"))
		local m4 = Weapons.guns.wpn_m4a1
		t.eq(CombatMath.recoil(m4, "auto"), m4.recoilPitch)
		t.eq(CombatMath.recoil(m4, "semi"), m4.recoilPitchSemi)
	end)

	t.test("nạp từng viên: thời gian theo số viên thiếu", function()
		local pump = Weapons.guns.wpn_remington_870
		t.ok(near(CombatMath.reloadSeconds(pump, 3, 0.9), 0.9 + 3 * pump.reloadTime))
		local m4 = Weapons.guns.wpn_m4a1
		t.eq(CombatMath.reloadSeconds(m4, 3, 0.9), m4.reloadTime)
	end)

	t.test("cầm súng lên: chưa xong thì chưa bắn được", function()
		local ends = CombatMath.drawEnds(10, 0.6)
		t.eq(ends, 10.6)
		t.ok(not CombatMath.drawn(10.3, ends))
		t.ok(CombatMath.drawn(10.6, ends))
		t.ok(CombatMath.drawn(10, nil))
		t.eq(CombatMath.drawEnds(10, nil), 10)
		t.eq(CombatMath.drawEnds(10, -1), 10)
	end)

	t.test("đổi cấp đạn: đi lên từng cấp rồi quay về cấp thấp nhất", function()
		local options = {
			{ id = "ammo_rifle_t4", tier = 4 },
			{ id = "ammo_rifle_t1", tier = 1 },
			{ id = "ammo_rifle_t2", tier = 2 },
		}
		t.eq(CombatMath.nextAmmo(options, "ammo_rifle_t1"), "ammo_rifle_t2")
		t.eq(CombatMath.nextAmmo(options, "ammo_rifle_t2"), "ammo_rifle_t4")
		t.eq(CombatMath.nextAmmo(options, "ammo_rifle_t4"), "ammo_rifle_t1")
		t.eq(CombatMath.nextAmmo(options, nil), "ammo_rifle_t1")
		t.eq(
			CombatMath.nextAmmo(options, "ammo_rifle_t3"),
			"ammo_rifle_t1",
			"món đã hết thì về cấp thấp nhất"
		)
		t.eq(CombatMath.nextAmmo({}, "ammo_rifle_t1"), nil)
		t.eq(CombatMath.nextAmmo({ { id = "a", tier = 3 } }, "a"), "a", "chỉ một món thì giữ nguyên")
	end)

	t.test("đổi cấp đạn: cùng cấp thì xếp theo id, không đổi danh sách gốc", function()
		local options = { { id = "b", tier = 2 }, { id = "a", tier = 2 } }
		local sorted = CombatMath.sortAmmo(options)
		t.eq(sorted[1].id, "a")
		t.eq(options[1].id, "b")
	end)

	t.test("xuyên nhiều mục tiêu: mỗi mục tiêu đi qua giảm sát thương", function()
		t.eq(CombatMath.pierceDamage(80, 0, 0.6), 80)
		t.ok(near(CombatMath.pierceDamage(80, 1, 0.6), 48))
		t.ok(near(CombatMath.pierceDamage(80, 2, 0.6), 28.8))
	end)

	t.test(
		"sáu khẩu mẫu: đủ sáu nhóm, mỗi nhóm một loại đạn, chế độ bắn và số hợp lệ",
		function()
			local groups: { [string]: boolean } = {}
			local ammoTypes: { [string]: string } = {}
			for id, gun in Weapons.guns do
				groups[gun.group] = true
				t.ok(
					ammoTypes[gun.ammoType] == nil or ammoTypes[gun.ammoType] == gun.group,
					`{id}: loại đạn dùng chung`
				)
				ammoTypes[gun.ammoType] = gun.group
				t.ok(#gun.fireModes >= 1, `{id}: chưa có chế độ bắn`)
				t.ok(gun.falloff.start < gun.falloff.stop and gun.falloff.minMul > 0 and gun.falloff.minMul <= 1, id)
				t.ok(gun.noise > 0 and gun.drawTime >= 0, id)
				if table.find(gun.fireModes, "burst") then
					t.ok((gun.burstCount or 0) >= 2, `{id}: loạt cần burstCount`)
				end
			end
			for _, group in { "pistol", "smg", "shotgun", "rifle", "sniper", "mg" } do
				t.ok(groups[group], `thiếu nhóm {group}`)
			end
			t.ok(Config.pierceDamageMul > 0 and Config.pierceDamageMul <= 1)
		end
	)

	t.test("súng lục cầm lên nhanh hơn súng máy, súng tỉa ồn và xa hơn súng lục", function()
		local pistol = Weapons.guns.wpn_pistol_sample
		local mg = Weapons.guns.wpn_mg_sample
		local sniper = Weapons.guns.wpn_sniper_sample
		t.ok(pistol.drawTime < mg.drawTime)
		t.ok(sniper.noise > pistol.noise)
		t.ok(sniper.falloff.start > pistol.falloff.start)
	end)

	-- Phiếu GĐ1.3 mục 8, GĐ1.7: món cầm tay hiện bằng model của danh mục (thật hay khối xám cùng cỡ), có điểm Grip;
	-- súng có thêm Muzzle cho vệt đạn.
	t.test("mọi súng và dao có model cầm tay trong danh mục, đủ điểm gắn", function()
		for _, def in Items.list do
			if def.kind ~= "gun" and def.kind ~= "melee" then
				continue
			end
			local entry, fallback = Shape.entryFor(def, Catalog.byId)
			t.ok(entry ~= nil and not fallback, `{def.id}: chưa có model trong danh mục`)
			if entry then
				t.eq(entry.kind, "held", def.id)
				t.ok(entry.points[Assets.HELD_POINTS.grip] ~= nil, `{def.id}: thiếu Grip`)
				if def.kind == "gun" then
					t.ok(entry.points[Assets.HELD_POINTS.muzzle] ~= nil, `{def.id}: thiếu Muzzle`)
				end
			end
		end
		t.ok(string.match(Config.holdPose.animation, "^rbxassetid://%d+$") ~= nil, "hoạt ảnh cầm món")
	end)

	t.test(
		"nhịp bắn ở server: cho sớm một chút, nhưng bắn sớm mãi vẫn đúng nhịp súng",
		function()
			local interval = 0.1
			local due, shots, now = 0, 0, 100
			local start = now
			while now < start + 10 do
				local ok, nextDue = CombatMath.shotDue(due, now, interval, 0.8)
				if ok then
					due = nextDue
					shots += 1
				end
				now += 0.01 -- client sửa gửi liên tục
			end
			t.ok(shots <= 10 / interval + 2, `{shots} phát trong 10 giây`)
			t.ok(shots >= 10 / interval - 2, `{shots} phát trong 10 giây`)
			-- Một phát tới sớm 15% nhịp vì mạng vẫn được.
			local _, after = CombatMath.shotDue(0, 5, interval, 0.8)
			t.eq((CombatMath.shotDue(after, 5 + interval * 0.85, interval, 0.8)), true)
			t.eq((CombatMath.shotDue(after, 5 + interval * 0.5, interval, 0.8)), false)
		end
	)
	t.test("02.04: phát đầu sau khi nghỉ không tạo hai vệt cùng khung", function()
		for _, rpm in { 600, 900, 1300 } do
			local interval = CombatMath.fireInterval(rpm)
			local ok, due = CombatMath.clientShotDue(0, 12, interval, true)
			t.ok(ok)
			t.ok(near(due, 12 + interval))
			t.ok(not CombatMath.clientShotDue(due, 12, interval, false))
			t.ok(not CombatMath.clientShotDue(due, 12 + interval / 2, interval, true))
			t.ok(CombatMath.clientShotDue(due, 12 + interval, interval, false))
		end
	end)
end

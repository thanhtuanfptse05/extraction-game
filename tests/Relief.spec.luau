--!strict
local I = require("../src/Shared/Util/Inventory")
local R = require("../src/Shared/Util/Relief")
local Profile = require("../src/Shared/Util/Profile")
local Shop = require("../src/Shared/Util/Shop")
local Items = require("../src/Shared/Data/Items").byId
local Config = require("../src/Shared/Config/Relief")
local Starter = require("../src/Shared/Util/Starter")
local ammo = "ammo_pistol_t1"
local function ready(n: number)
	local d = Profile.template()
	d.quests.done.q_start_01 = true
	d.starter.claim = false
	for j = 1, n do
		assert(R.record(d, tostring(j), "dead", 30, 0, 0))
		if j < n then
			assert(d.relief, "history").pending = nil
		end
	end
	return d
end
return function(t)
	t.test("CX-049 · Quà ban đầu đủ sáu nhóm, hòm cũ giữ nguyên", function()
		local body = I.new()
		local mail = R.package()
		local ok = Starter.give({ body = body, chests = {}, racks = {}, mailbox = mail }, Config.kit, {
			defs = Items,
			baseCells = 8,
			magFor = function(id)
				if id == "wpn_glock_17" then
					return 17, ammo
				end
				return nil, nil
			end,
		})
		t.ok(ok)
		t.eq(#mail, 3)
		local g = body.equipment.gun1
		t.eq(g.magLock, "starter")
		t.eq(g.mag, 17)
		t.eq(I.countOf(body, ammo), 43)
		t.eq(I.countOf(body, "med_bandage"), 2)
		t.eq(body.equipment.armor.id, "gear_armor_t1")
		t.eq(body.equipment.head.id, "gear_helmet_t1")
		t.eq(body.equipment.backpack.id, "gear_backpack_small")
	end)
	t.test("Thiếu trận, rời trận, phát lại kết quả và chờ cả hai mốc", function()
		local d = ready(1)
		local h = assert(d.relief, "history")
		t.eq(R.eligible(d, I.new(), 10000), false)
		h.pending = nil
		t.eq(R.record(d, "1", "dead", 30, 0, 0), false)
		t.eq(R.record(d, "2", "quit", 30, 0, 0), false)
		t.eq(h.raids, 1)
		t.ok(R.record(d, "2", "dead", 30, 0, 0))
		t.ok(R.eligible(d, I.new(), 10000))
		h.pending = nil
		h.sentRaid = 2
		h.sentAt = 10000
		R.record(d, "3", "dead", 20, 0, 0)
		t.eq(R.eligible(d, I.new(), 11200), false)
		h.pending = nil
		R.record(d, "4", "dead", 10, 0, 0)
		t.eq(R.eligible(d, I.new(), 11199), false)
		t.ok(R.eligible(d, I.new(), 11200))
	end)
	t.test("Hết ưu tiên sau 3 lần rút có ích hoặc 20 trận, chỉ giữ 5 trận", function()
		local d = ready(3)
		local h = assert(d.relief, "history")
		h.wins = 3
		t.eq(R.eligible(d, I.new(), 0), false)
		h.wins = 0
		h.raids = 20
		t.eq(R.eligible(d, I.new(), 0), false)
		h.pending = nil
		R.record(d, "4", "extracted", 80, 0, 0)
		t.eq(R.eligible(d, I.new(), 0), false)
		t.eq(h.wins, 0)
		t.eq(#assert(ready(7).relief).recent, 5)
		t.ok(R.eligible(ready(20), I.new(), 0))
	end)
	t.test("Glock 33/34 viên qua giá và hòm, tài sản 411/412", function()
		local d = ready(2)
		local inv = I.new()
		local kit = R.package()
		local rack = I.new()
		rack.equipment.gun1 = kit[1]
		d.racks = { r = Profile.packInventory(rack) }
		d.mailbox = { I.newStack(Items[ammo], 16) }
		t.ok(R.eligible(d, inv, 0))
		d.mailbox[1].count = 17
		t.eq(R.eligible(d, inv, 0), false)
		d.racks = {}
		d.mailbox = kit
		t.eq(R.eligible(d, inv, 0), false)
		d.mailbox = {}
		d.pendingSale = { I.newStack(Items.med_bandage, 1) }
		d.money = 411 - Shop.offer(assert(d.pendingSale)[1])
		t.ok(R.eligible(d, inv, 0))
		d.money += 1
		t.eq(R.eligible(d, inv, 0), false)
	end)
	t.test("Lãi ròng, ô an toàn và điểm chết sớm/muộn", function()
		local d = ready(2)
		local h = assert(d.relief, "history")
		h.pending = nil
		R.record(d, "3", "dead", 120, 100, 0)
		t.eq(h.wins, 0)
		t.eq(h.recent[3].score, 0)
		h.pending = nil
		R.record(d, "4", "dead", 300, 90, 0)
		t.ok(math.abs(h.recent[4].score - 0.1) < 0.00001)
		h.pending = nil
		R.record(d, "5", "dead", 120, 122, 0)
		t.eq(R.eligible(d, I.new(), 0), false)
		h.recent[5].profit -= 1
		t.ok(R.eligible(d, I.new(), 0))
	end)
	t.test("Không cộng đạn khóa vào lỗ, định giá đạn thường gộp theo mã", function()
		local d = ready(0)
		local inv = I.new()
		inv.equipment.gun1 = R.package()[1]
		inv.cells[1] = I.newStack(Items[ammo], 6)
		inv.cells[2] = I.newStack(Items[ammo], 4)
		local before = R.snapshot(inv)
		inv = I.new()
		inv.safe[1] = I.newStack(Items.med_bandage, 1)
		R.finish(d, "a", "dead", 50, before, inv)
		t.eq(
			assert(d.relief, "history").recent[1].profit,
			Shop.offer(inv.safe[1]) - Shop.offer(I.newStack(Items[ammo], 10))
		)
	end)
	t.test("Không trộn băng, sao lưu và tháo đạn giữ khóa", function()
		local inv = I.new()
		local gun = I.newStack(Items.wpn_glock_17, 1, 0)
		inv.equipment.gun1 = gun
		inv.cells[1] = I.newStack(Items[ammo], 20)
		inv.cells[2] = R.package()[2]
		inv.cells[2].count = 7
		local n, lock = I.loadRounds(inv, gun, ammo, 17, 0)
		t.eq(n, 7)
		t.eq(lock, "starter")
		gun.mag = n
		gun.magLock = lock
		gun.magAmmo = ammo
		t.eq((I.loadRounds(inv, gun, ammo, 10, 0)), 0)
		local saved = Profile.unpackInventory(Profile.packInventory(inv), Items)
		t.eq(saved.equipment.gun1.magLock, "starter")
		t.eq(Shop.canStage(gun), false)
		t.eq(I.returnRounds(inv, Items, 8, ammo, n, lock), 7)
		t.eq(inv.cells[1].count, 20)
		t.eq(inv.cells[2].lock, "starter")
		t.eq(Shop.canStage(inv.cells[2]), false)
	end)
end

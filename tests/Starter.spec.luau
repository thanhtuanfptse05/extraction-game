--!strict
-- Gói khởi đầu (GĐ2.4; D-012, D-051 G1, D-066, D-082): đồ trong gói mang mác khóa, nhận gói mới thì thu lại mọi
-- món khởi đầu cũ ở mọi chỗ, đồ của người chơi không mất, thiếu chỗ thì không nhận gì; công tắc quyền nhận.
local Config = require("../src/Shared/Config/Inventory")
local GearRack = require("../src/Shared/Util/GearRack")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Kit = require("../src/Shared/Data/Kit")
local Profile = require("../src/Shared/Util/Profile")
local Starter = require("../src/Shared/Util/Starter")
local Stash = require("../src/Shared/Util/Stash")
local Transaction = require("../src/Shared/Util/Transaction")
local Types = require("../src/Shared/Contracts/Types")

local defs = Items.byId
local BASE = Config.baseCells

local function noMag(): (number?, string?)
	return nil, nil
end

local function make(id: string, count: number, lock: Types.ItemLock?): Types.Stack
	local stack = Inventory.newStack(defs[id], count)
	stack.lock = lock
	return stack
end

local function context(): Starter.Context
	return { defs = defs, baseCells = BASE, magFor = noMag }
end

local function stores(): Starter.Stores
	return {
		body = Inventory.new(),
		chests = { c1 = Stash.new("chest_basic") },
		racks = { r1 = GearRack.new() },
		mailbox = {},
	}
end

-- Mọi món ở mọi chỗ: uid -> bản ghi.
local function everything(s: Starter.Stores): { [string]: Types.Stack }
	local result: { [string]: Types.Stack } = {}
	Inventory.each(s.body, function(stack)
		result[stack.uid] = stack
	end)
	for _, rack in s.racks do
		Inventory.each(rack, function(stack)
			result[stack.uid] = stack
		end)
	end
	for _, chest in s.chests do
		for _, stack in chest.cells do
			result[stack.uid] = stack
		end
	end
	for _, stack in s.mailbox do
		result[stack.uid] = stack
	end
	return result
end

-- Chỗ chứa cho lớp giao dịch: người, mọi giá, mọi rương (dạng hồ sơ), hòm nhận đồ.
local function places(s: Starter.Stores): { Transaction.Place }
	local list: { Transaction.Place } = { { name = "body", kind = "inventory", ref = s.body } }
	for uid, rack in s.racks do
		table.insert(list, { name = `rack:{uid}`, kind = "inventory", ref = rack })
	end
	for uid, chest in s.chests do
		table.insert(list, { name = `chest:{uid}`, kind = "stacks", ref = chest.cells })
	end
	table.insert(list, { name = "mailbox", kind = "stacks", ref = s.mailbox })
	return list
end

-- Nhận gói trong một giao dịch, khai báo đúng phần thu lại và phần sinh ra (như StarterService sẽ làm).
local function claimTx(s: Starter.Stores): (Transaction.Outcome, string?)
	local outcome, reason = Transaction.run({
		reason = "starter.claim",
		places = places(s),
		apply = function(tx)
			local ok, recalled, added, why = Starter.claim(s, Kit, context())
			if not ok then
				return false, why
			end
			for id, n in recalled do
				tx:destroy(id, n, "thu lại đồ khởi đầu cũ")
			end
			for id, n in added do
				tx:create(id, n, "gói khởi đầu")
			end
			return true, nil
		end,
		validate = function(place)
			if place.name == "body" then
				return Inventory.validate(place.ref, defs, BASE, Config.safeCells)
			elseif string.sub(place.name, 1, 5) == "rack:" then
				return GearRack.validate(place.ref, defs, BASE)
			end
			return {}
		end,
	})
	return outcome, reason
end

local function kitTotals(): { [string]: number }
	local result: { [string]: number } = {}
	for _, id in Kit.equipment do
		result[id] = (result[id] or 0) + 1
	end
	for _, entry in Kit.items do
		result[entry.item] = (result[entry.item] or 0) + entry.count
	end
	return result
end

return function(t)
	t.test(
		"người mới nhận gói: đủ mọi món của gói, món nào cũng mang mác khóa starter",
		function()
			local s = stores()
			t.eq(claimTx(s), "ok")
			local got: { [string]: number } = {}
			Inventory.each(s.body, function(stack)
				t.eq(stack.lock, "starter", `{stack.id} phải mang mác khóa`)
				got[stack.id] = (got[stack.id] or 0) + stack.count
			end)
			for id, n in kitTotals() do
				t.eq(got[id], n, `số {id}`)
			end
			for slot, id in Kit.equipment do
				t.eq(s.body.equipment[slot].id, id, `{slot} mặc sẵn`)
			end
			t.ok(next(s.body.quick) ~= nil, "món dùng được vào ngăn dùng nhanh")
		end
	)

	t.test(
		"nhận gói mới thu lại mọi món khởi đầu cũ ở người, ô an toàn, rương, giá treo, hòm nhận đồ",
		function()
			local s = stores()
			t.eq(claimTx(s), "ok")
			-- Rải đồ khởi đầu cũ ra mọi chỗ, cạnh đồ thường của người chơi.
			local oldAmmo = make("ammo_rifle_sample", 20, "starter")
			s.body.safe[1] = oldAmmo
			s.chests.c1.cells["1"] = make("med_bandage", 1, "starter")
			s.chests.c1.cells["2"] = make("item_old_watch", 1) -- đồ thường
			s.racks.r1.equipment.gun1 = make("wpn_rifle_sample", 1, "starter")
			table.insert(s.mailbox, make("item_canned_food", 1, "starter"))
			table.insert(s.mailbox, make("item_parts", 1)) -- đồ thường
			local ownUids: { string } = { (s.chests.c1.cells["2"] :: Types.Stack).uid, s.mailbox[2].uid }
			local oldStarter: { string } = {}
			for uid, stack in everything(s) do
				if stack.lock == "starter" then
					table.insert(oldStarter, uid)
				end
			end

			t.eq(claimTx(s), "ok")
			local now = everything(s)
			for _, uid in oldStarter do
				t.eq(now[uid], nil, `món khởi đầu cũ {uid} đã thu`)
			end
			for _, uid in ownUids do
				t.ok(now[uid] ~= nil, `đồ thường {uid} còn nguyên`)
			end
			t.eq(next(s.racks.r1.equipment), nil, "giá hết súng khởi đầu")
			t.eq(#s.mailbox, 1, "hòm còn đồ thường")
			-- Chỉ còn đúng một bộ khởi đầu.
			local starterCount: { [string]: number } = {}
			for _, stack in now do
				if stack.lock == "starter" then
					starterCount[stack.id] = (starterCount[stack.id] or 0) + stack.count
				end
			end
			for id, n in kitTotals() do
				t.eq(starterCount[id], n, `một bộ: {id}`)
			end
		end
	)

	t.test(
		"thu lại balo khởi đầu còn đồ của người chơi: đồ đó dồn vào balo gói mới, không mất",
		function()
			local s = stores()
			t.eq(claimTx(s), "ok")
			local loot = make("item_old_watch", 1)
			local bagCells = Inventory.cellCount(s.body, defs, BASE)
			t.eq(s.body.cells[bagCells], nil, "ô cuối của balo khởi đầu đang trống")
			s.body.cells[bagCells] = loot -- ô cuối của balo khởi đầu
			t.eq(claimTx(s), "ok")
			local now = everything(s)
			t.ok(now[loot.uid] ~= nil, "đồ của người chơi còn")
			t.eq(#Inventory.validate(s.body, defs, BASE, Config.safeCells), 0, "người hợp lệ")
		end
	)

	t.test(
		"balo khởi đầu treo trên giá có đồ của người chơi: đồ về người, giá hợp lệ",
		function()
			local s = stores()
			t.eq(claimTx(s), "ok")
			local loot = make("item_old_watch", 1)
			local last = Inventory.cellCount(s.body, defs, BASE)
			t.eq(s.body.cells[last], nil, "ô cuối của balo khởi đầu đang trống")
			s.body.cells[last] = loot
			GearRack.wear(s.body, s.racks.r1, BASE) -- treo cả bộ khởi đầu, kể cả balo có đồ thường
			t.eq(s.racks.r1.cells[last], loot, "đồ thường nằm trên giá theo balo")
			t.eq(claimTx(s), "ok")
			t.eq(next(s.racks.r1.cells), nil, "giá không còn ô nào")
			local found = false
			Inventory.each(s.body, function(stack)
				found = found or stack.uid == loot.uid
			end)
			t.ok(found, "đồ thường về người")
		end
	)

	t.test(
		"balo đầy: phần gói không vừa vào hòm nhận đồ, đồ của người chơi giữ nguyên",
		function()
			local s = stores()
			-- Balo lớn của người chơi đầy đồ thường, chiếm ô balo; gói không còn chỗ trên người.
			s.body.equipment.backpack = make("gear_backpack_xl", 1)
			local cells = Inventory.cellCount(s.body, defs, BASE)
			for index = 1, cells do
				s.body.cells[index] = make("item_old_watch", 1)
			end
			s.body.equipment.rig = make("gear_rig_heavy", 1)
			for index = 1, Inventory.quickCount(s.body, defs) do
				s.body.quick[index] = make("item_canned_food", 1)
			end
			s.body.safe[1] = make("item_parts", 1, "starter")
			local before: { [string]: string } = {}
			for uid, stack in everything(s) do
				if stack.lock ~= "starter" then
					before[uid] = `{stack.id}x{stack.count}`
				end
			end
			local outcome, reason = claimTx(s)
			t.eq(outcome, "ok", reason)
			local after = everything(s)
			for uid, text in before do
				t.ok(after[uid] ~= nil, `món {uid} còn`)
				t.eq(`{after[uid].id}x{after[uid].count}`, text)
			end
			t.ok(#s.mailbox > 0, "phần không vừa nằm trong hòm nhận đồ")
			for _, stack in s.mailbox do
				t.eq(stack.lock, "starter", "món trong hòm mang mác khóa")
			end
			local totals: { [string]: number } = {}
			for _, stack in after do
				if stack.lock == "starter" then
					totals[stack.id] = (totals[stack.id] or 0) + stack.count
				end
			end
			for id, n in kitTotals() do
				t.eq(totals[id], n, `đủ {id} của gói (trên người và trong hòm)`)
			end
		end
	)

	t.test(
		"ô trang bị của gói đã có đồ thường: món của gói vào balo, đồ thường giữ nguyên",
		function()
			local s = stores()
			local myKnife = make("wpn_knife", 1)
			s.body.equipment.melee = myKnife
			t.eq(claimTx(s), "ok")
			t.eq(s.body.equipment.melee, myKnife, "dao của mình vẫn đeo")
			local starterKnives = 0
			for _, stack in s.body.cells do
				if stack.id == "wpn_knife" and stack.lock == "starter" then
					starterKnives += 1
				end
			end
			t.eq(starterKnives, 1, "dao của gói nằm trong balo")
		end
	)

	t.test(
		"chết vẫn giữ dao khởi đầu; nhận gói mới thì dao cũ bị thu, dao mới vào ô",
		function()
			local s = stores()
			t.eq(claimTx(s), "ok")
			local oldKnife = s.body.equipment.melee
			t.eq(oldKnife.lock, "starter")
			t.eq(claimTx(s), "ok")
			t.ok(s.body.equipment.melee ~= nil and s.body.equipment.melee.uid ~= oldKnife.uid, "dao mới")
			t.eq(s.body.equipment.melee.lock, "starter")
		end
	)

	t.test(
		"công tắc: người mới có một lần, nhận thì tắt, chết thì bật, chết nhiều lần không cộng dồn",
		function()
			local data = Profile.template()
			t.eq(Profile.takeStarterClaim(data), true, "người mới nhận được")
			t.eq(Profile.takeStarterClaim(data), false, "nhận rồi thì tắt")
			Profile.raidStarted(data)
			Profile.raidEnded(data, "dead")
			Profile.raidStarted(data)
			Profile.raidEnded(data, "dead")
			t.eq(Profile.takeStarterClaim(data), true, "chết thì bật")
			t.eq(Profile.takeStarterClaim(data), false, "hai lần chết vẫn chỉ một lần nhận")
			Profile.raidStarted(data)
			Profile.raidEnded(data, "extracted")
			t.eq(Profile.takeStarterClaim(data), false, "rút không bật công tắc")
		end
	)
	t.test("đếm trước số món khởi đầu cũ sẽ thu lại ở mọi chỗ (bảng nhận gói)", function()
		local s = stores()
		t.eq(Starter.countOld(s), 0, "chưa có món khởi đầu nào")
		s.body.cells[1] = make("med_bandage", 2, "starter")
		s.body.cells[2] = make("med_bandage", 1) -- đồ của người chơi, không tính
		s.racks.r1.equipment.gun1 = make("wpn_rifle_sample", 1, "starter")
		s.chests.c1.cells["3"] = make("item_canned_food", 1, "starter")
		table.insert(s.mailbox, make("item_water_bottle", 1, "starter"))
		t.eq(Starter.countOld(s), 4, "mỗi ô một món: người, giá, rương, hòm nhận đồ")
		t.eq(claimTx(s), "ok")
		local locked = 0
		for _, stack in everything(s) do
			if stack.lock == "starter" then
				locked += 1
			end
		end
		t.ok(locked > 0, "gói mới có món mang mác khóa")
		t.eq(Starter.countOld(s), locked, "sau khi nhận chỉ còn đồ của gói mới")
		t.eq(s.chests.c1.cells["3"], nil, "món cũ trong rương đã thu")
		t.eq(#s.mailbox, 0, "món cũ trong hòm nhận đồ đã thu")
	end)
end

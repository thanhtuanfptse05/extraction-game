--!strict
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
			local ok, added, why = Starter.give(s, Kit, context())
			if not ok then
				return false, why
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

	t.test("CX-049 · Nhận quà giữ đồ cũ trong kho, giá, hòm và ô an toàn", function()
		local a = stores()
		a.body.safe[1] = make("item_parts", 1, "starter")
		a.chests.c1.cells["1"] = make("med_bandage", 1, "starter")
		a.racks.r1.equipment.gun1 = make("wpn_rifle_sample", 1, "starter")
		a.mailbox[1] = make("item_water_bottle", 1, "starter")
		local before = everything(a)
		t.eq(claimTx(a), "ok")
		local after = everything(a)
		for uid, stack in before do
			t.eq(after[uid].id, stack.id)
		end
	end)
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

	t.test("công tắc: người mới có một lần, nhận thì tắt, chết vẫn tắt", function()
		local data = Profile.template()
		t.eq(Profile.takeStarterClaim(data), true, "người mới nhận được")
		t.eq(Profile.takeStarterClaim(data), false, "nhận rồi thì tắt")
		Profile.raidStarted(data)
		Profile.raidEnded(data, "dead")
		Profile.raidStarted(data)
		Profile.raidEnded(data, "dead")
		t.eq(Profile.takeStarterClaim(data), false, "chết không bật")
		t.eq(Profile.takeStarterClaim(data), false, "hai lần chết vẫn chỉ một lần nhận")
		Profile.raidStarted(data)
		Profile.raidEnded(data, "extracted")
		t.eq(Profile.takeStarterClaim(data), false, "rút không bật công tắc")
	end)
end

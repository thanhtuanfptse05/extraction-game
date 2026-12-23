--!strict
-- Lớp giao dịch (GĐ0.3): không mất, không nhân đôi đồ hay tiền, kể cả khi lỗi giữa chừng (P0).
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Kit = require("../src/Shared/Data/Kit")
local Transaction = require("../src/Shared/Util/Transaction")

local defs = Items.byId
local BASE = 6

local function kitInventory()
	return Inventory.fromKit(Kit, defs, BASE, function(id: string): number?
		return if id == "wpn_rifle_sample" then 30 else nil
	end)
end

local function make(id: string, count: number)
	return Inventory.newStack(defs[id], count)
end

-- Ảnh chụp để so: uid -> "id x số @ chỗ".
local function fingerprint(inv: any, list: { any }): { [string]: string }
	local result: { [string]: string } = {}
	Inventory.each(inv, function(stack, where, key)
		result[stack.uid] = `{stack.id} x{stack.count} @{where}:{key}`
	end)
	for index, stack in list do
		result[stack.uid] = `{stack.id} x{stack.count} @list:{index}`
	end
	return result
end

local function sameMap(t, a: { [string]: string }, b: { [string]: string }, message: string)
	for key, value in a do
		t.eq(b[key], value, `{message}: {key}`)
	end
	for key, value in b do
		t.eq(a[key], value, `{message}: {key}`)
	end
end

local function places(inv: any, list: { any })
	return {
		{ name = "body", kind = "inventory", ref = inv },
		{ name = "crate", kind = "stacks", ref = list },
	} :: { Transaction.Place }
end

local function validate(place: Transaction.Place): { string }
	if place.kind == "inventory" then
		return Inventory.validate(place.ref, defs, BASE)
	end
	return {}
end

return function(t)
	t.test("lấy đồ từ vật chứa: xong, nhật ký ghi món đi từ đâu tới đâu", function()
		local inv = kitInventory()
		local crate = { make("item_old_watch", 1) }
		local uid = crate[1].uid
		local outcome, why, entry = Transaction.run({
			reason = "take",
			actor = "tester",
			places = places(inv, crate),
			validate = validate,
			apply = function(): (boolean, string?)
				return Inventory.takeFrom(crate, 1, inv, defs, BASE) > 0, "hết chỗ"
			end,
		})
		t.eq(outcome, "ok", why)
		t.eq(#crate, 0)
		t.ok(entry ~= nil)
		local change = entry and entry.changes[1]
		t.eq(change and change.uid, uid)
		t.eq(change and change.from, "crate")
		t.eq(change and change.to, "body")
	end)

	-- Lỗi P3 cuối GĐ2: chuyển đồ trong cùng túi (ô balo sang ô trang bị...) ghi dòng nhật ký rỗng, vì nhật ký chỉ
	-- so tên chỗ chứa ("body") mà món vẫn ở "body".
	t.test("chuyển đồ trong cùng túi: nhật ký ghi ô đi và ô đến", function()
		local inv = kitInventory()
		local knife = inv.equipment.melee
		local outcome, why, entry = Transaction.run({
			reason = "move",
			actor = "tester",
			places = places(inv, {}),
			validate = validate,
			apply = function(): (boolean, string?)
				return Inventory.unequip(inv, defs, BASE, "melee"), "hết chỗ"
			end,
		})
		t.eq(outcome, "ok", why)
		t.eq(entry and #entry.changes, 1)
		local change = entry and entry.changes[1]
		t.eq(change and change.uid, knife.uid)
		t.eq(change and change.from, "body")
		t.eq(change and change.to, "body")
		t.eq(change and change.fromSlot, "equip melee")
		t.eq(change and change.toSlot, "cell 8")
		local line = if entry then Transaction.describe(entry) else ""
		t.ok(string.find(line, "body[equip melee]->body[cell 8]", 1, true) ~= nil, line)
	end)

	t.test("apply trả về false: mọi thứ trở về như cũ", function()
		local inv = kitInventory()
		local crate = { make("item_meat", 1) }
		local before = fingerprint(inv, crate)
		local outcome = Transaction.run({
			reason = "take",
			places = places(inv, crate),
			apply = function(): (boolean, string?)
				Inventory.takeFrom(crate, 1, inv, defs, BASE)
				return false, "đổi ý"
			end,
		})
		t.eq(outcome, "aborted")
		sameMap(t, before, fingerprint(inv, crate), "sau khi hủy")
	end)

	t.test("lỗi giữa chừng: đồ đã chuyển một nửa được trả về", function()
		local inv = kitInventory()
		local crate = { make("item_meat", 1), make("item_bone", 1) }
		local before = fingerprint(inv, crate)
		local outcome = Transaction.run({
			reason = "take_all",
			places = places(inv, crate),
			apply = function(): (boolean, string?)
				Inventory.takeFrom(crate, 1, inv, defs, BASE)
				error("mất kết nối giả")
			end,
		})
		t.eq(outcome, "error")
		sameMap(t, before, fingerprint(inv, crate), "sau khi lỗi")
	end)

	t.test("nhân đôi một món: bị chặn, trả về như cũ", function()
		local inv = kitInventory()
		local crate = { make("item_old_watch", 1) }
		local before = fingerprint(inv, crate)
		local outcome, why = Transaction.run({
			reason = "dup",
			places = places(inv, crate),
			apply = function(): (boolean, string?)
				-- Chép món sang túi nhưng không xóa khỏi vật chứa.
				Inventory.insert(inv, defs, BASE, Inventory.copyStack(crate[1]))
				return true
			end,
		})
		t.eq(outcome, "invalid", why)
		sameMap(t, before, fingerprint(inv, crate), "sau khi chặn")
	end)

	t.test("nhân đôi bằng cách sinh món mới không khai báo: bị chặn", function()
		local inv = kitInventory()
		local crate = {}
		local outcome = Transaction.run({
			reason = "dup",
			places = places(inv, crate),
			apply = function(): (boolean, string?)
				Inventory.add(inv, defs, BASE, "item_old_watch", 1)
				return true
			end,
		})
		t.eq(outcome, "invalid")
		t.eq(Inventory.countOf(inv, "item_old_watch"), 0, "không có đồng hồ nào sinh thêm")
	end)

	t.test("làm mất đồ không khai báo: bị chặn; khai báo mất đi thì được", function()
		local inv = kitInventory()
		local crate = {}
		local outcome = Transaction.run({
			reason = "use",
			places = places(inv, crate),
			apply = function(): (boolean, string?)
				return Inventory.consume(inv, "med_bandage", 1) == 1
			end,
		})
		t.eq(outcome, "invalid")
		t.eq(Inventory.countOf(inv, "med_bandage"), 2)
		local outcome2, why2, entry = Transaction.run({
			reason = "use",
			places = places(inv, crate),
			apply = function(tx): (boolean, string?)
				local used = Inventory.consume(inv, "med_bandage", 1)
				tx:destroy("med_bandage", used, "dùng")
				return used == 1
			end,
		})
		t.eq(outcome2, "ok", why2)
		t.eq(Inventory.countOf(inv, "med_bandage"), 1)
		t.eq(entry and entry.destroyed.med_bandage, 1)
	end)

	t.test("sinh đồ có khai báo (bộ đồ, bốc loot): được", function()
		local inv = Inventory.new()
		local crate = {}
		local outcome, why = Transaction.run({
			reason = "kit",
			places = places(inv, crate),
			validate = validate,
			apply = function(tx): (boolean, string?)
				local added = Inventory.add(inv, defs, BASE, "ammo_rifle_sample", 90)
				tx:create("ammo_rifle_sample", added, "bộ đồ mẫu")
				return added == 90
			end,
		})
		t.eq(outcome, "ok", why)
		t.eq(Inventory.countOf(inv, "ammo_rifle_sample"), 90)
	end)

	t.test(
		"tiền: đổi đúng phần khai báo; không khai báo, âm, hay không có ví thì bị chặn",
		function()
			local inv = Inventory.new()
			local wallet = { money = 100 }
			local function run(apply: (any) -> (boolean, string?), withWallet: boolean?): string
				local outcome = Transaction.run({
					reason = "money",
					places = places(inv, {}),
					wallet = if withWallet == false then nil else wallet,
					apply = apply,
				})
				return outcome
			end
			t.eq(
				run(function(tx)
					wallet.money -= 30
					tx:money(-30, "mua")
					return true
				end),
				"ok"
			)
			t.eq(wallet.money, 70)
			t.eq(
				run(function()
					wallet.money += 1000
					return true
				end),
				"invalid"
			)
			t.eq(wallet.money, 70, "tiền tự sinh bị trả lại")
			t.eq(
				run(function(tx)
					wallet.money -= 100
					tx:money(-100, "mua quá tiền")
					return true
				end),
				"invalid"
			)
			t.eq(wallet.money, 70, "tiền không được âm")
			t.eq(
				run(function(tx)
					tx:money(5, "không có ví")
					return true
				end, false),
				"invalid"
			)
		end
	)

	t.test("dừng chờ giữa giao dịch: hủy, trả về như cũ, không chạy tiếp về sau", function()
		local inv = kitInventory()
		local crate = { make("item_meat", 1) }
		local before = fingerprint(inv, crate)
		local resumedLater = false
		local outcome = Transaction.run({
			reason = "yield",
			places = places(inv, crate),
			apply = function(): (boolean, string?)
				Inventory.takeFrom(crate, 1, inv, defs, BASE)
				coroutine.yield()
				resumedLater = true
				return true
			end,
		})
		t.eq(outcome, "error")
		t.ok(not resumedLater)
		sameMap(t, before, fingerprint(inv, crate), "sau khi dừng chờ")
	end)

	t.test("kiểm thêm của chỗ chứa không qua: trả về như cũ", function()
		local inv = kitInventory()
		local crate = { make("wpn_knife", 1) }
		local before = fingerprint(inv, crate)
		local outcome = Transaction.run({
			reason = "to_safe",
			places = places(inv, crate),
			validate = validate,
			apply = function(): (boolean, string?)
				-- Dao không được vào ô an toàn (D-012).
				inv.safe[1] = table.remove(crate, 1)
				return true
			end,
		})
		t.eq(outcome, "invalid")
		sameMap(t, before, fingerprint(inv, crate), "sau khi chặn")
	end)

	t.test(
		"thử ngẫu nhiên 3000 giao dịch, một phần lỗi giữa chừng: tổng đồ không đổi",
		function()
			local seed = 4242
			local function rand(a: number, b: number): number
				seed = (seed * 1103515245 + 12345) % 2147483648
				return a + seed % (b - a + 1)
			end
			local inv = kitInventory()
			local crate = {
				make("ammo_rifle_sample", 45),
				make("wpn_rifle_sample", 1),
				make("gear_backpack_sample", 1),
				make("item_meat", 1),
				make("item_old_watch", 1),
			}
			local function totals(): { [string]: number }
				local result = Inventory.totals(inv)
				for _, stack in crate do
					result[stack.id] = (result[stack.id] or 0) + stack.count
				end
				return result
			end
			local start = totals()
			local slots = { "backpack", "gun1", "gun2", "melee", "armor", "head" }
			local counts = { ok = 0, aborted = 0, error = 0, invalid = 0 }
			for _ = 1, 3000 do
				local action = rand(1, 5)
				local fail = rand(1, 4) == 1
				local outcome = Transaction.run({
					reason = "fuzz",
					places = places(inv, crate),
					validate = validate,
					apply = function(): (boolean, string?)
						if action == 1 then
							Inventory.takeFrom(crate, rand(1, math.max(1, #crate)), inv, defs, BASE)
						elseif action == 2 then
							Inventory.putInto(crate, inv, defs, BASE, "cell", rand(1, 20))
						elseif action == 3 then
							Inventory.putInto(crate, inv, defs, BASE, "equip", slots[rand(1, #slots)])
						elseif action == 4 then
							Inventory.equipFromCell(inv, defs, BASE, rand(1, 20))
						else
							Inventory.takeAll(crate, inv, defs, BASE)
						end
						if fail then
							error("lỗi giả giữa chừng")
						end
						return true
					end,
				})
				counts[outcome] += 1
				local now = totals()
				for id, n in start do
					t.eq(now[id] or 0, n, `tổng {id}`)
				end
				for id, n in now do
					t.eq(start[id] or 0, n, `tổng {id}`)
				end
			end
			t.eq(counts.invalid, 0, "các thao tác của Util/Inventory luôn qua kiểm")
			t.ok(counts.ok > 0 and counts.error > 0, "có cả giao dịch xong và giao dịch lỗi")
		end
	)

	t.test(
		"chỗ chứa đã sai giới hạn từ trước không chặn giao dịch; lỗi mới vẫn bị hủy",
		function()
			local inv = Inventory.new()
			inv.cells[1] = Inventory.newStack(defs.ammo_rifle_sample, defs.ammo_rifle_sample.stack + 5)
			inv.cells[2] = Inventory.newStack(defs.med_bandage, 1)
			local function run(apply: (tx: Transaction.Tx) -> (boolean, string?)): string
				return (
					Transaction.run({
						reason = "test",
						places = { { name = "body", kind = "inventory", ref = inv } },
						validate = function(place: Transaction.Place): { string }
							return Inventory.validate(place.ref, defs, BASE)
						end,
						apply = apply,
					})
				)
			end
			-- Lỗi mới: món ở ô ngoài giới hạn.
			t.eq(
				run(function()
					inv.cells[99] = inv.cells[2]
					inv.cells[2] = nil :: any
					return true, nil
				end),
				"invalid"
			)
			t.eq(inv.cells[2].id, "med_bandage")
			-- Chết: mất hết đồ, kể cả chồng sai.
			t.eq(
				run(function(tx)
					for id, count in Inventory.totals(inv) do
						tx:destroy(id, count, "chết")
					end
					table.clear(inv.cells)
					return true, nil
				end),
				"ok"
			)
			t.eq(next(inv.cells), nil)
		end
	)
end

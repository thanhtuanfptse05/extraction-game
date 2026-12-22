--!strict
-- GĐ2.5 (phiếu docs/demos/GD2.5-roi-tran-la-chet.md; D-010, D-035, D-063): 10 trận liên tiếp của một người chơi,
-- trộn rút, chết và rời giữa trận, chạy bằng đúng logic thuần mà server dùng (Util/Profile, Util/Inventory,
-- Util/Transaction, Util/Raid). Sau mỗi trận:
--   * đồ trên người lúc vào trận cộng các dòng nhật ký giao dịch của trận đó bằng đồ trên người lúc hết trận;
--   * đóng gói vào hồ sơ rồi mở lại (sang server khác) không mất, không đổi món nào;
--   * không uid nào nằm hai chỗ (trên người, ô an toàn, thùng trong trận), không món nào có uid trùng giữa các trận;
--   * rời giữa trận (thoát, rớt mạng, server sập sau khi hồ sơ đã ghi dấu vào trận) thì lần tải sau tính là chết:
--     chỉ còn dao và ô an toàn, lastRaid là "dead".
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Kit = require("../src/Shared/Data/Kit")
local Profile = require("../src/Shared/Util/Profile")
local Raid = require("../src/Shared/Util/Raid")
local Transaction = require("../src/Shared/Util/Transaction")
local Types = require("../src/Shared/Contracts/Types")

local defs = Items.byId
local BASE = 6
local BODY = "body"

type Stack = Types.Stack
type Inv = Types.Inventory
type Totals = { [string]: number }

-- uid đếm tăng để lần chạy nào cũng như nhau.
local uidCounter = 0
Inventory.setUidSource(function(): string
	uidCounter += 1
	return string.format("soak%028d", uidCounter)
end)

local function magFor(id: string): number?
	return if id == "wpn_rifle_sample" then 30 else nil
end

local function make(id: string, count: number): Stack
	return Inventory.newStack(defs[id], count)
end

local function validate(place: Transaction.Place): { string }
	if place.kind == "inventory" then
		return Inventory.validate(place.ref, defs, BASE)
	end
	return {}
end

-- Một giao dịch giữa túi đồ và một thùng trong trận, như TransactionService.run ở server. Trả về dòng nhật ký.
local function run(inv: Inv, crate: { Stack }, reason: string, apply: (Transaction.Tx) -> boolean): Transaction.Entry?
	local outcome, why, entry = Transaction.run({
		reason = reason,
		actor = "soak",
		places = {
			{ name = BODY, kind = "inventory", ref = inv },
			{ name = "crate", kind = "stacks", ref = crate },
		},
		validate = validate,
		apply = function(tx: Transaction.Tx): (boolean, string?)
			return apply(tx), "không làm được"
		end,
	})
	assert(outcome == "ok" or outcome == "aborted", `giao dịch {reason}: {outcome} {why}`)
	return if outcome == "ok" then entry else nil
end

-- Phần đổi trên người của một dòng nhật ký, theo loại đồ.
local function bodyDelta(entry: Transaction.Entry, into: Totals)
	for _, change in entry.changes do
		local delta = (if change.to == BODY then change.after else 0)
			- (if change.from == BODY then change.before else 0)
		if delta ~= 0 then
			into[change.id] = (into[change.id] or 0) + delta
		end
	end
end

local function add(a: Totals, b: Totals): Totals
	local result: Totals = table.clone(a)
	for id, count in b do
		result[id] = (result[id] or 0) + count
	end
	for id, count in result do
		if count == 0 then
			result[id] = nil
		end
	end
	return result
end

local function sameTotals(t, a: Totals, b: Totals, message: string)
	for id, count in a do
		t.eq(b[id] or 0, count, `{message}: {id}`)
	end
	for id, count in b do
		t.eq(a[id] or 0, count, `{message}: {id}`)
	end
end

-- uid -> "id x số" của mọi món trên người (để so trước và sau khi đóng gói).
local function fingerprint(inv: Inv): { [string]: string }
	local result: { [string]: string } = {}
	Inventory.each(inv, function(stack: Stack)
		result[stack.uid] = `{stack.id} x{stack.count}`
	end)
	return result
end

local function noDuplicateUids(t, inv: Inv, crate: { Stack }, message: string)
	local seen: { [string]: boolean } = {}
	local function check(stack: Stack)
		t.ok(not seen[stack.uid], `{message}: uid {stack.uid} nằm hai chỗ`)
		seen[stack.uid] = true
	end
	Inventory.each(inv, check)
	for _, stack in crate do
		check(stack)
	end
end

-- Kiểu kết thúc của từng trận trong 10 trận: rút, chết, rời giữa trận.
local PLAN: { "extracted" | "dead" | "quit" } =
	{ "extracted", "extracted", "dead", "extracted", "quit", "extracted", "dead", "quit", "extracted", "extracted" }

-- Thùng trong trận: vài món loot, sinh ra bằng giao dịch như LootService.
local LOOT = { "item_old_watch", "item_parts", "item_canned_food", "item_water_bottle", "med_bandage" }

return function(t)
	t.test(
		"10 trận liên tiếp: đồ khớp nhật ký giao dịch, đóng gói không mất, rời giữa trận là chết",
		function()
			-- Hồ sơ mới, có gói khởi đầu trên người (GĐ2.4 phát ở NPC; ở đây dùng bộ đồ mẫu).
			local data = Profile.template()
			local start = Inventory.fromKit(Kit, defs, BASE, magFor)
			start.safe[1] = make("item_old_watch", 1)
			data.body = Profile.packInventory(start)
			local seenAcrossRaids: { [string]: string } = {}

			for raid, outcome in PLAN do
				local label = `trận {raid} ({outcome})`
				-- Tải hồ sơ ở server trận: lần trước rời giữa trận thì tính là chết trước khi vào.
				local inv, orphans = Profile.unpackInventory(data.body, defs)
				t.eq(#orphans, 0, `{label}: không món nào đọc lại lỗi`)
				if Inventory.countOf(inv, "wpn_knife") == 0 and inv.equipment.gun1 == nil then
					-- Chết hết đồ: nhận lại gói khởi đầu (quyền nhận bật lại khi chết) để trận sau có đồ mà chơi.
					local claimed = Profile.takeStarterClaim(data)
					t.ok(claimed, `{label}: chết rồi thì nhận lại được gói khởi đầu`)
					run(inv, {}, "kit", function(tx)
						for id, count in Inventory.addKit(inv, Kit, defs, BASE, magFor) do
							tx:create(id, count, "gói khởi đầu")
						end
						return true
					end)
				end
				local before = Inventory.totals(inv)
				Profile.raidStarted(data)

				local crate: { Stack } = {}
				local delta: Totals = {}
				local entries = 0
				local function record(entry: Transaction.Entry?)
					if entry then
						entries += 1
						bodyDelta(entry, delta)
					end
				end

				-- Thùng có loot (giao dịch sinh đồ vào thùng, không đổi gì trên người).
				record(run(inv, crate, "loot_spawn", function(tx)
					for index = 1, 3 do
						local id = LOOT[(raid + index) % #LOOT + 1]
						table.insert(crate, make(id, 1))
						tx:create(id, 1, "loot")
					end
					return true
				end))
				-- Lấy hai món.
				for _ = 1, 2 do
					record(run(inv, crate, "take", function()
						return Inventory.takeFrom(crate, 1, inv, defs, BASE) > 0
					end))
				end
				-- Ăn một đồ hộp nếu có.
				record(run(inv, crate, "use", function(tx)
					if Inventory.consume(inv, "item_canned_food", 1) == 1 then
						tx:destroy("item_canned_food", 1, "ăn")
						return true
					end
					return false
				end))
				-- Bỏ một món trong balo vào thùng.
				record(run(inv, crate, "put", function()
					local key = next(inv.cells)
					return key ~= nil and Inventory.putInto(crate, inv, defs, BASE, "cell", key)
				end))
				noDuplicateUids(t, inv, crate, label)

				if outcome == "dead" then
					record(run(inv, crate, "death", function(tx)
						local had = Inventory.totals(inv)
						Raid.loseOnDeath(inv)
						local left = Inventory.totals(inv)
						for id, count in had do
							local gone = count - (left[id] or 0)
							if gone > 0 then
								tx:destroy(id, gone, "chết")
							end
						end
						return true
					end))
				end
				t.ok(entries >= 3, `{label}: có nhật ký`)
				sameTotals(t, add(before, delta), Inventory.totals(inv), `{label}: đồ = lúc vào + nhật ký`)

				-- Hồ sơ ghi túi đồ sau mỗi giao dịch (InventoryService.onCommit → DataService.saveBody).
				data.body = Profile.packInventory(inv)
				local saved = fingerprint(inv)
				if outcome ~= "quit" then
					Profile.raidEnded(data, outcome :: any)
					t.eq(data.inRaid, false, label)
					t.eq(data.lastRaid, outcome, label)
				end

				-- Sang server khác (về căn cứ): tải hồ sơ.
				local quit, lost = Profile.resolveQuitInRaid(data, defs)
				t.eq(quit, outcome == "quit", `{label}: rời giữa trận mới tính là chết lúc tải`)
				local back = Profile.unpackInventory(data.body, defs)
				if outcome == "quit" then
					t.ok(lost > 0, `{label}: mất đồ`)
					t.eq(data.lastRaid, "dead", `{label}: báo "Bạn đã chết" ở căn cứ`)
					for slot in back.equipment do
						t.ok(
							table.find(Raid.KEEP_ON_DEATH, slot) ~= nil,
							`{label}: chỉ giữ {slot} nếu là ô giữ khi chết`
						)
					end
					t.eq(next(back.cells), nil, `{label}: balo trống`)
					t.eq(next(back.quick), nil, `{label}: ngăn dùng nhanh trống`)
					t.ok(back.safe[1] ~= nil and back.safe[1].id == "item_old_watch", `{label}: ô an toàn còn`)
				else
					local reloaded = fingerprint(back)
					for uid, text in saved do
						t.eq(reloaded[uid], text, `{label}: đóng gói rồi mở lại giữ nguyên {uid}`)
					end
					for uid, text in reloaded do
						t.eq(saved[uid], text, `{label}: không thêm món {uid}`)
					end
				end
				t.eq(data.inRaid, false, `{label}: hết dấu đang trong trận`)

				-- uid của một món không bao giờ thành món loại khác giữa các trận.
				Inventory.each(back, function(stack: Stack)
					local old = seenAcrossRaids[stack.uid]
					t.ok(old == nil or old == stack.id, `{label}: uid {stack.uid} đổi loại đồ`)
					seenAcrossRaids[stack.uid] = stack.id
				end)
			end
		end
	)

	t.test("rời trận sau khi đã rút (đang xem tổng kết) không bị tính là chết", function()
		local data = Profile.template()
		data.body = Profile.packInventory(Inventory.fromKit(Kit, defs, BASE, magFor))
		Profile.raidStarted(data)
		Profile.raidEnded(data, "extracted")
		local quit, lost = Profile.resolveQuitInRaid(data, defs)
		t.eq(quit, false)
		t.eq(lost, 0)
		t.eq(data.lastRaid, "extracted")
	end)

	t.test("rời khi đang đứng trong vòng rút mà chưa hết giờ vẫn là chết", function()
		local data = Profile.template()
		data.body = Profile.packInventory(Inventory.fromKit(Kit, defs, BASE, magFor))
		Profile.raidStarted(data)
		-- Đang đếm giờ rút: trận chưa xong, chưa gọi raidEnded.
		local waited, done = Raid.stepExtract(nil, true, 3, 10)
		t.eq(done, false)
		t.ok(waited ~= nil)
		local quit = Profile.resolveQuitInRaid(data, defs)
		t.eq(quit, true)
		t.eq(data.lastRaid, "dead")
	end)

	t.test("rớt giữa lúc chuyển place từ căn cứ (trận chưa bắt đầu) không mất gì", function()
		local data = Profile.template()
		local inv = Inventory.fromKit(Kit, defs, BASE, magFor)
		data.body = Profile.packInventory(inv)
		-- Căn cứ lưu hồ sơ rồi teleport; server trận chưa kịp gọi raidStarted thì người chơi rớt mạng.
		local quit, lost = Profile.resolveQuitInRaid(data, defs)
		t.eq(quit, false)
		t.eq(lost, 0)
		sameTotals(
			t,
			Inventory.totals(inv),
			Inventory.totals(Profile.unpackInventory(data.body, defs)),
			"đồ còn nguyên"
		)
	end)
end

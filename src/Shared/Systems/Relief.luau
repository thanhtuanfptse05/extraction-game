--!strict
-- CX-049. Chỉ giữ kết quả tổng hợp trong hồ sơ, không gửi điểm lên client.
local C = require("../Config/Relief")
local Items = require("../Data/Items").byId
local Guns = require("../Data/Weapons").guns
local Inventory = require("../Core/Inventory")
local Shop = require("./Shop")
local Profile = require("../Core/Profile")
local Types = require("../Contracts/Types")
local Relief = {}
type Stack = Types.Stack
type Counts = { [string]: number }
type Snapshot = { counts: Counts, prices: Counts, ammo: Counts, needs: Counts }
local function empty(): Snapshot
	return { counts = {}, prices = {}, ammo = {}, needs = {} }
end
local function add(t: Counts, id: string, n: number)
	t[id] = (t[id] or 0) + n
end
local function register(s: Snapshot, stack: Stack)
	local def = Items[stack.id]
	if not def or stack.quest or stack.lock == "quest" then
		return
	end
	local gun = def.weapon and Guns[def.weapon]
	if gun and (stack.durability or 1) > 0 then
		s.needs[gun.ammoType] = math.min(s.needs[gun.ammoType] or math.huge, 2 * gun.magazine)
	elseif def.kind == "ammo" and def.ammoType then
		add(s.ammo, def.ammoType, stack.count)
	end
	if stack.lock then
		return
	end
	-- Định giá từng món có độ bền theo uid, chồng đạn theo mã.
	local key = if def.durability or def.repair then stack.uid else stack.id
	add(s.counts, key, stack.count)
	if def.kind ~= "ammo" then
		local unit = table.clone(stack)
		unit.count = 1
		unit.mag = 0
		unit.magLock = nil
		unit.attachments = nil
		s.prices[key] = Shop.offer(unit)
	end
end
local function visit(s: Snapshot, stack: Stack)
	register(s, stack)
	if stack.magAmmo and (stack.mag or 0) > 0 then
		register(s, { uid = stack.uid, id = stack.magAmmo, count = stack.mag or 0, lock = stack.magLock })
	end
	if stack.attachments then
		for _, part in stack.attachments do
			register(s, { uid = part.uid, id = part.id, count = 1 })
		end
	end
end
function Relief.snapshot(inv: Types.Inventory): Snapshot
	local s = empty()
	Inventory.each(inv, function(stack)
		visit(s, stack)
	end)
	return s
end
local function difference(a: Snapshot, b: Snapshot): number
	local value = 0
	for key, n in a.counts do
		local extra = n - (b.counts[key] or 0)
		if extra > 0 then
			local price = a.prices[key]
			value += if price then price * extra else Shop.offer({ id = key, uid = key, count = extra })
		end
	end
	return value
end
function Relief.assets(data: Profile.Data, body: Types.Inventory): (number, boolean)
	local s = Relief.snapshot(body)
	for _, chest in data.chests do
		for _, stack in chest.cells do
			visit(s, stack)
		end
	end
	if data.racks then
		for _, packed in data.racks do
			local rack = Profile.unpackInventory(packed, Items)
			Inventory.each(rack, function(stack)
				visit(s, stack)
			end)
		end
	end
	for _, stack in data.mailbox do
		visit(s, stack)
	end
	if data.pendingSale then
		for _, stack in data.pendingSale do
			visit(s, stack)
		end
	end
	local armed = false
	for kind, need in s.needs do
		if (s.ammo[kind] or 0) >= need then
			armed = true
		end
	end
	return data.money + difference(s, empty()), armed
end
function Relief.record(
	data: Profile.Data,
	id: string,
	outcome: string,
	seconds: number,
	gain: number,
	loss: number
): boolean
	if not data.quests.done.q_start_01 or (outcome ~= "dead" and outcome ~= "extracted") then
		return false
	end
	local h: Profile.ReliefHistory = data.relief or { raids = 0, wins = 0, recent = {} }
	if h.pending then
		return false
	end
	for _, row in h.recent do
		if row.id == id then
			return false
		end
	end
	local useful = gain >= C.useful
	local score = if seconds < C.early then 3 elseif seconds < C.late then 2 else 1
	if outcome == "extracted" then
		score = if useful then -3 else -1
		if useful then
			h.wins += 1
		end
	else
		score *= math.max(0, 1 - gain / C.useful)
	end
	h.raids += 1
	table.insert(h.recent, { id = id, score = score, profit = gain - loss })
	if #h.recent > C.window then
		table.remove(h.recent, 1)
	end
	h.pending = id
	data.relief = h
	return true
end
-- Chỉ giảm thiệt hại cho món đã chuyển ra ngoài. Nhặt lại không cộng lợi nhuận.
function Relief.transfer(removed: Counts, before: Snapshot, after: Snapshot)
	for key, n in before.counts do
		local moved = n - (after.counts[key] or 0)
		if moved > 0 then
			add(removed, key, moved)
		end
	end
	for key, n in after.counts do
		local taken = n - (before.counts[key] or 0)
		if taken > 0 and removed[key] then
			removed[key] = math.max(0, removed[key] - taken)
		end
	end
end
function Relief.finish(
	data: Profile.Data,
	id: string,
	outcome: string,
	seconds: number,
	before: Snapshot,
	body: Types.Inventory,
	removed: Counts?
)
	local after = Relief.snapshot(body)
	local gain = difference(after, before)
	if removed then
		for key, n in removed do
			add(after.counts, key, n)
		end
	end
	return Relief.record(data, id, outcome, seconds, gain, difference(before, after))
end
function Relief.eligible(data: Profile.Data, body: Types.Inventory, now: number): boolean
	local h = data.relief
	if not h or not h.pending or not data.quests.done.q_start_01 then
		return false
	end
	local rule = if h.wins < C.priorityWins and h.raids < C.priorityRaids then C.new else C.normal
	if h.raids - (h.sentRaid or 0) < rule.matches or (h.sentAt and now - h.sentAt < rule.seconds) then
		return false
	end
	local points, profit = 0, 0
	for _, row in h.recent do
		points += row.score
		profit += row.profit
	end
	if math.max(0, points) < rule.score or profit >= C.cost then
		return false
	end
	local value, armed = Relief.assets(data, body)
	return not armed and math.max(0, value - C.reserve) < C.cost
end
function Relief.package(): { Stack }
	local list: { Stack } = {}
	for _, entry in C.aid do
		local stack = Inventory.newStack(Items[entry.item], entry.count)
		stack.lock = "starter"
		if Items[entry.item].kind == "gun" then
			stack.mag = C.loaded
			stack.magAmmo = "ammo_pistol_t1"
			stack.magLock = "starter"
		end
		table.insert(list, stack)
	end
	return list
end
return Relief

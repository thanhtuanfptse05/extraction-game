--!strict
-- Lớp giao dịch đồ và tiền (GĐ0.3). Logic thuần, không cần engine, test bằng tests/Transaction.spec.luau.
--
-- Mọi thay đổi đồ và tiền ở server đi qua `Transaction.run`: chuyển đồ, nhặt, vứt, dùng, nạp đạn,
-- chết, sau này mua, bán, chế, trao đổi. Một giao dịch hoặc xong hết, hoặc không đổi gì:
--   1. Chụp lại mọi chỗ chứa đồ liên quan (túi đồ, vật chứa, rương...) và ví tiền.
--   2. Chạy hàm `apply` trên dữ liệu thật. `apply` không được dừng chờ (task.wait, gọi mạng...):
--      dừng chờ thì giao dịch bị hủy.
--   3. Kiểm: không uid nào nằm hai chỗ; uid giữ nguyên loại đồ; tổng mỗi loại đồ chỉ đổi đúng bằng
--      phần đã khai báo sinh ra (tx:create) hay mất đi (tx:destroy); tiền chỉ đổi đúng phần đã khai báo
--      (tx:money) và không âm; mọi chỗ chứa vẫn hợp lệ. Món có uid mới mà tổng không đổi (tách chồng)
--      được phép và có ghi vào nhật ký.
--   4. Lỗi, `apply` trả về false, hay kiểm không qua: trả mọi chỗ chứa và ví về như lúc chụp.
--      Qua hết: ghi một dòng nhật ký (ai, vì sao, món nào đi từ đâu tới đâu).

local Types = require("../Contracts/Types")
local Inventory = require("./Inventory")

type Stack = Types.Stack
type Inv = Types.Inventory

local Transaction = {}

-- Một chỗ chứa đồ tham gia giao dịch.
--   kind "inventory": `ref` là một túi đồ (Types.Inventory).
--   kind "stacks": `ref` là một bảng các món, mảng (vật chứa) hay bảng ô (rương, hòm nhận đồ).
export type Place = {
	name: string,
	kind: "inventory" | "stacks",
	ref: any,
}

export type Wallet = { money: number }

-- Một dòng thay đổi trong nhật ký. `from`/`to` là tên chỗ chứa; nil nghĩa là món sinh ra hay mất đi.
export type Change = {
	uid: string,
	id: string,
	from: string?,
	to: string?,
	before: number,
	after: number,
	fromSlot: string?, -- ô trong túi đồ ("cell 3", "equip gun1"...); nil với chỗ chứa dạng danh sách
	toSlot: string?,
}

export type Entry = {
	id: number,
	time: number,
	reason: string,
	actor: string?,
	changes: { Change },
	created: { [string]: number }, -- id loại đồ -> số
	destroyed: { [string]: number },
	money: number,
	partnerMoney: number?,
	notes: { string }, -- lý do của từng khai báo sinh ra, mất đi, đổi tiền
}

-- Kết quả: "ok" xong; "aborted" apply trả về false (bình thường, ví dụ hết chỗ);
-- "error" apply báo lỗi hay dừng chờ; "invalid" kiểm không qua (lỗi code, coi như P0).
export type Outcome = "ok" | "aborted" | "error" | "invalid"

export type Tx = {
	create: (self: Tx, id: string, count: number, why: string) -> (),
	destroy: (self: Tx, id: string, count: number, why: string) -> (),
	money: (self: Tx, delta: number, why: string, partnerDelta: number?) -> (),
}

export type Spec = {
	reason: string,
	actor: string?,
	places: { Place },
	wallet: Wallet?,
	partnerWallet: Wallet?,
	apply: (tx: Tx) -> (boolean, string?),
	-- Kiểm thêm từng chỗ chứa sau khi apply (ví dụ Inventory.validate). Trả về danh sách lỗi.
	validate: ((place: Place) -> { string })?,
	now: number?, -- thời điểm ghi vào nhật ký (server truyền os.time())
}

local nextId = 0
local EMPTY_ATTACHMENTS: { [string]: Types.MountedAttachment } = {}

local function copyStacks(list: { [any]: Stack }): { [any]: Stack }
	local result: { [any]: Stack } = {}
	for key, stack in list do
		result[key] = Inventory.copyStack(stack)
	end
	return result
end

local function snapshot(place: Place): any
	if place.kind == "inventory" then
		return Inventory.clone(place.ref :: Inv)
	end
	return copyStacks(place.ref)
end

local function restore(place: Place, saved: any)
	if place.kind == "inventory" then
		local inv = place.ref :: Inv
		local copy = saved :: Inv
		inv.equipment = copy.equipment
		inv.cells = copy.cells
		inv.safe = copy.safe
		inv.quick = copy.quick
	else
		local list = place.ref :: { [any]: Stack }
		table.clear(list)
		for key, stack in saved :: { [any]: Stack } do
			list[key] = stack
		end
	end
end

type Seen = { [string]: { id: string, count: number, place: string, slot: string? } }

-- Đếm mọi món trong các chỗ chứa. Trả về bảng theo uid, tổng theo loại đồ, danh sách uid trùng.
local function census(places: { Place }): (Seen, { [string]: number }, { string })
	local byUid: Seen = {}
	local totals: { [string]: number } = {}
	local duplicates: { string } = {}
	local function record(uid: string, id: string, count: number, where: string, slot: string?)
		if type(uid) ~= "string" or uid == "" then
			table.insert(duplicates, `món không có uid ở {where}`)
			return
		end
		if byUid[uid] then
			table.insert(duplicates, `uid {uid} nằm ở {byUid[uid].place} và {where}`)
			return
		end
		byUid[uid] = { id = id, count = count, place = where, slot = slot }
		totals[id] = (totals[id] or 0) + count
	end
	local function visit(stack: Stack, where: string, slot: string?)
		record(stack.uid, stack.id, stack.count, where, slot)
		for mount, part in stack.attachments or EMPTY_ATTACHMENTS do
			record(part.uid, part.id, 1, where, `gun {stack.uid}/{mount}`)
		end
	end
	for _, place in places do
		if place.kind == "inventory" then
			Inventory.each(place.ref :: Inv, function(stack: Stack, kind: string, key: any)
				visit(stack, place.name, `{kind} {key}`)
			end)
		else
			for _, stack in place.ref :: { [any]: Stack } do
				visit(stack, place.name)
			end
		end
	end
	return byUid, totals, duplicates
end

-- Chạy một giao dịch. Trả về (kết quả, lý do khi không xong, dòng nhật ký khi xong).
function Transaction.run(spec: Spec): (Outcome, string?, Entry?)
	local saved: { any } = {}
	for index, place in spec.places do
		saved[index] = snapshot(place)
	end
	local wallet = spec.wallet
	local partner = spec.partnerWallet
	if partner and (partner == wallet or not wallet) then
		return "invalid", "cần hai ví riêng", nil
	end
	local partnerBefore = if partner then partner.money else 0
	local partnerDelta = 0
	local moneyBefore = if wallet then wallet.money else 0
	local beforeUid, beforeTotals, beforeProblems = census(spec.places)
	-- Chỗ chứa đã sai giới hạn từ trước (không phải do giao dịch này): không tính là lỗi của giao dịch, không thì
	-- người đó kẹt đồ và chết cũng không mất đồ. Giao dịch chỉ bị hủy khi gây ra lỗi mới.
	local known: { [string]: boolean } = {}
	if spec.validate then
		for _, place in spec.places do
			for _, problem in spec.validate(place) do
				known[`{place.name}: {problem}`] = true
			end
		end
	end

	local created: { [string]: number } = {}
	local destroyed: { [string]: number } = {}
	local notes: { string } = {}
	local moneyDelta = 0
	local declareError: string? = nil

	local function amount(count: number): boolean
		if type(count) ~= "number" or count < 0 or count ~= math.floor(count) then
			declareError = `số lượng khai báo không hợp lệ: {tostring(count)}`
			return false
		end
		return true
	end

	local tx = {} :: Tx
	function tx.create(_self: Tx, id: string, count: number, why: string)
		if amount(count) then
			created[id] = (created[id] or 0) + count
			table.insert(notes, `+{count} {id}: {why}`)
		end
	end
	function tx.destroy(_self: Tx, id: string, count: number, why: string)
		if amount(count) then
			destroyed[id] = (destroyed[id] or 0) + count
			table.insert(notes, `-{count} {id}: {why}`)
		end
	end
	function tx.money(_self: Tx, delta: number, why: string, other: number?)
		if wallet == nil then
			declareError = "giao dịch không có ví mà vẫn đổi tiền"
			return
		end
		if other ~= nil then
			if not partner then
				declareError = "thiếu ví đối tác"
				return
			end
			partnerDelta += other
			table.insert(notes, "đối tác " .. tostring(other))
		end
		moneyDelta += delta
		table.insert(notes, `tiền {delta}: {why}`)
	end

	local function rollback(outcome: Outcome, why: string): (Outcome, string?, Entry?)
		for index, place in spec.places do
			restore(place, saved[index])
		end
		if wallet then
			wallet.money = moneyBefore
		end
		if partner then
			partner.money = partnerBefore
		end
		return outcome, why, nil
	end

	if #beforeProblems > 0 then
		-- Dữ liệu đã sai từ trước khi giao dịch: không chạm vào, báo ngay.
		return "invalid", `trước giao dịch: {table.concat(beforeProblems, "; ")}`, nil
	end

	-- Chạy apply trong một coroutine riêng để bắt việc dừng chờ.
	local results: { any } = {}
	local co = coroutine.create(function()
		results = { spec.apply(tx) }
	end)
	local resumed, err = coroutine.resume(co)
	if not resumed then
		return rollback("error", `lỗi trong giao dịch: {tostring(err)}`)
	end
	if coroutine.status(co) ~= "dead" then
		coroutine.close(co)
		return rollback("error", "giao dịch dừng chờ giữa chừng")
	end
	local ok, why = results[1], results[2]
	if ok ~= true then
		return rollback("aborted", if type(why) == "string" then why else "không làm được")
	end
	if declareError then
		return rollback("invalid", declareError)
	end

	-- Kiểm sau khi apply.
	local afterUid, afterTotals, afterProblems = census(spec.places)
	if #afterProblems > 0 then
		return rollback("invalid", table.concat(afterProblems, "; "))
	end
	for uid, after in afterUid do
		local before = beforeUid[uid]
		if before and before.id ~= after.id then
			return rollback("invalid", `uid {uid} đổi loại đồ {before.id} -> {after.id}`)
		end
	end
	local ids: { [string]: boolean } = {}
	for id in beforeTotals do
		ids[id] = true
	end
	for id in afterTotals do
		ids[id] = true
	end
	for id in created do
		ids[id] = true
	end
	for id in destroyed do
		ids[id] = true
	end
	for id in ids do
		local expected = (beforeTotals[id] or 0) + (created[id] or 0) - (destroyed[id] or 0)
		local actual = afterTotals[id] or 0
		if actual ~= expected then
			return rollback("invalid", `{id}: còn {actual}, đúng ra phải {expected}`)
		end
	end
	if partner and (partner.money ~= partnerBefore + partnerDelta or partner.money < 0) then
		return rollback("invalid", "sai số dư đối tác")
	end
	if wallet then
		if wallet.money ~= moneyBefore + moneyDelta then
			return rollback("invalid", `tiền {wallet.money}, đúng ra phải {moneyBefore + moneyDelta}`)
		end
		if wallet.money < 0 then
			return rollback("invalid", "tiền âm")
		end
	end
	if spec.validate then
		for _, place in spec.places do
			local problems: { string } = {}
			for _, problem in spec.validate(place) do
				if not known[`{place.name}: {problem}`] then
					table.insert(problems, problem)
				end
			end
			if #problems > 0 then
				return rollback("invalid", `{place.name}: {table.concat(problems, "; ")}`)
			end
		end
	end

	-- Nhật ký: mọi uid đổi chỗ hay đổi số lượng.
	local changes: { Change } = {}
	for uid, before in beforeUid do
		local after = afterUid[uid]
		if after == nil then
			table.insert(changes, {
				uid = uid,
				id = before.id,
				from = before.place,
				fromSlot = before.slot,
				before = before.count,
				after = 0,
			})
		elseif after.place ~= before.place or after.slot ~= before.slot or after.count ~= before.count then
			-- Đổi ô trong cùng túi cũng ghi (chuyển đồ trong túi trước đây ra dòng nhật ký rỗng).
			table.insert(changes, {
				uid = uid,
				id = before.id,
				from = before.place,
				to = after.place,
				fromSlot = before.slot,
				toSlot = after.slot,
				before = before.count,
				after = after.count,
			})
		end
	end
	for uid, after in afterUid do
		if beforeUid[uid] == nil then
			table.insert(
				changes,
				{ uid = uid, id = after.id, to = after.place, toSlot = after.slot, before = 0, after = after.count }
			)
		end
	end
	table.sort(changes, function(a: Change, b: Change): boolean
		return a.uid < b.uid
	end)
	nextId += 1
	local entry: Entry = {
		id = nextId,
		time = spec.now or 0,
		reason = spec.reason,
		actor = spec.actor,
		changes = changes,
		created = created,
		destroyed = destroyed,
		money = moneyDelta,
		partnerMoney = if partner then partnerDelta else nil,
		notes = notes,
	}
	return "ok", nil, entry
end

-- Tên chỗ chứa của túi đồ trên người một người chơi. Mọi nơi gọi dùng chung hàm này, để nhật ký
-- nói được giao dịch đã đụng tới đồ của những ai (xem `owners`).
local BODY_PREFIX = "body:"

function Transaction.bodyName(userId: number): string
	return `{BODY_PREFIX}{userId}`
end

-- Chỗ chứa riêng của một người chơi có tên dạng `<loại>:<UserId>`.
local OWNED_PLACES = { body = true, mailbox = true, trade_tray = true }

-- UserId của những người có đồ bị giao dịch này đổi (món vào, ra, đổi ô hay đổi số ở túi đồ trên người, hòm nhận
-- đồ hay khay trao đổi của họ). Giao dịch hai bên (trao đổi) đổi cả đồ của người không phải người gọi: server báo
-- `onCommit` cho từng người ở đây, để hồ sơ, lịch sử và báo hòm nhận đồ của họ cũng được ghi ngay.
function Transaction.owners(entry: Entry): { number }
	local owners: { number } = {}
	local function add(place: string?)
		if place == nil then
			return
		end
		local kind, id = string.match(place, "^([%a_]+):(%d+)$")
		local userId = if kind and OWNED_PLACES[kind] then tonumber(id) else nil
		if userId and table.find(owners, userId) == nil then
			table.insert(owners, userId)
		end
	end
	for _, change in entry.changes do
		add(change.from)
		add(change.to)
	end
	table.sort(owners)
	return owners
end

-- Một dòng chữ ngắn cho Output.
function Transaction.describe(entry: Entry): string
	local function where(place: string?, slot: string?, none: string): string
		if place == nil then
			return none
		end
		return if slot then `{place}[{slot}]` else place
	end
	local parts: { string } = {}
	for _, change in entry.changes do
		local from = where(change.from, change.fromSlot, "+")
		local to = where(change.to, change.toSlot, "-")
		table.insert(parts, `{change.id}#{string.sub(change.uid, 1, 6)} {from}->{to} {change.before}->{change.after}`)
	end
	local money = if entry.money ~= 0 then ` tiền {entry.money}` else ""
	return `giao dịch {entry.id} [{entry.reason}] {entry.actor or "?"}: {table.concat(parts, ", ")}{money}`
end

return Transaction

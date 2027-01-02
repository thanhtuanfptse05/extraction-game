--!strict
-- Một trận không màn hình (docs/kien-truc.md mục 1, phiếu GĐ0.7 đợt 7): vào trận, nhặt đồ, trúng đạn, gục, được
-- cứu, rút, chạy bằng Lune chỉ với lớp Dữ liệu và Lõi. Không UI, không model, không tiếng, không service của engine.
-- Mọi thay đổi trạng thái đi qua một đường ống (đồ: Transaction; máu: Pipeline; trạng thái loại trừ: Fsm) và để
-- lại một bản tin trên bus; cuối trận kiểm lại từ chính các bản tin đó.
local fs = require("@lune/fs")

local Armor = require("../src/Shared/Core/Armor")
local CombatConfig = require("../src/Shared/Config/Combat")
local CombatMath = require("../src/Shared/Core/CombatMath")
local DownConfig = require("../src/Shared/Config/Downed")
local Downed = require("../src/Shared/Core/Downed")
local EventBus = require("../src/Shared/Core/EventBus")
local Fsm = require("../src/Shared/Core/Fsm")
local Inventory = require("../src/Shared/Core/Inventory")
local Items = require("../src/Shared/Data/Items")
local Kit = require("../src/Shared/Data/Kit")
local Pipeline = require("../src/Shared/Core/Pipeline")
local Raid = require("../src/Shared/Core/Raid")
local RaidConfig = require("../src/Shared/Config/Raid")
local States = require("../src/Shared/Core/States")
local Transaction = require("../src/Shared/Core/Transaction")
local Types = require("../src/Shared/Contracts/Types")

local Lib = require("../tools/kien-truc/lib")

-- Các module mà trận này dùng. Bài cuối kiểm cả chuỗi require của chúng không chạm lớp Hệ thống hay Hiển thị.
local USED = {
	"src/Shared/Core/Armor.luau",
	"src/Shared/Config/Combat.luau",
	"src/Shared/Core/CombatMath.luau",
	"src/Shared/Config/Downed.luau",
	"src/Shared/Core/Downed.luau",
	"src/Shared/Core/EventBus.luau",
	"src/Shared/Core/Fsm.luau",
	"src/Shared/Core/Inventory.luau",
	"src/Shared/Data/Items.luau",
	"src/Shared/Data/Kit.luau",
	"src/Shared/Core/Pipeline.luau",
	"src/Shared/Core/Raid.luau",
	"src/Shared/Config/Raid.luau",
	"src/Shared/Core/States.luau",
	"src/Shared/Core/Transaction.luau",
	"src/Shared/Contracts/Types.luau",
}

type Stack = Types.Stack
type Inv = Types.Inventory

local defs = Items.byId
local BASE = 6
local RULES: Downed.Rules = {
	bleedOut = DownConfig.bleedOut,
	reviveTime = DownConfig.reviveTime,
	reviveHealth = DownConfig.reviveHealth,
	maxDowns = DownConfig.maxDowns,
	giveUpHold = DownConfig.giveUpHold,
	reviveRange = DownConfig.reviveRange,
	reviveMove = DownConfig.reviveMove,
}

local function magFor(id: string): number?
	return if id == "wpn_m4a1" then 30 else nil
end

-- Một người trong trận: mọi trạng thái sống của họ nằm ở đây, không ở đâu khác.
type Fighter = {
	id: string,
	inv: Inv,
	health: number,
	armor: Armor.Piece?, -- giáp thân đang mặc
	x: number,
	z: number,
	raid: Fsm.Machine,
	start: { [string]: number }, -- đồ lúc vào trận, để tính phần mang ra
}

type Damage = { target: Fighter, amount: number, source: string, downed: boolean }

-- Thế giới của một trận: hai người một tổ đội, một thùng đồ, một điểm rút, một bus, một đồng hồ.
local function newWorld()
	local uid = 0
	Inventory.setUidSource(function(): string
		uid += 1
		return string.format("headless%024d", uid)
	end)

	local log: { string } = {}
	local bus = EventBus.new(function(event: string, message: string)
		error(`người nghe {event} lỗi: {message}`)
	end, function(handler: EventBus.Handler, payload: any)
		handler(payload) -- chạy ngay trong luồng của test
	end)
	for _, event in { "RaidJoined", "TransactionCompleted", "Damaged", "StateChanged", "RaidSummary" } do
		EventBus.on(bus, event, function(payload: any)
			local detail = if event == "StateChanged"
				then `{payload.machine} {payload.subject} {payload.from}>{payload.to}`
				elseif event == "TransactionCompleted" then payload.entry.reason
				elseif event == "Damaged" then `{payload.target.id} {payload.amount}`
				elseif event == "RaidSummary" then `{payload.player} {payload.summary.outcome}`
				else payload.player
			table.insert(log, `{event}: {detail}`)
		end)
	end

	local world = {
		bus = bus,
		log = log,
		clock = 0,
		squad = Downed.new({}),
		fighters = {} :: { [string]: Fighter },
		crate = {} :: { Stack },
		extracts = { { x = 100, z = 0 } } :: { any },
		extractRadius = 8,
	}

	local function changed(change: Fsm.Change?, subject: string)
		if change then
			EventBus.emit(bus, "StateChanged", {
				machine = change.machine,
				subject = subject,
				from = change.from,
				to = change.to,
				at = change.at,
			})
		end
	end

	-- Phát StateChanged cho mọi lần một người đổi trạng thái đứng, gục, chết, đã rút (như DownService.publishLife).
	local lifeSeen: { [string]: string } = {}
	local function publishLife()
		for _, id in world.squad.order do
			local state = world.squad.members[id].state
			if lifeSeen[id] ~= state then
				local from = lifeSeen[id]
				lifeSeen[id] = state
				if from ~= nil then
					changed({ machine = States.life.name, from = from, to = state, at = world.clock }, id)
				end
			end
		end
	end

	-- Đường ống máu: kiểm (còn đứng), điều chỉnh (giáp), ghi, phát tin. Hết máu thì hỏi luật gục.
	local health = Pipeline.new({
		name = "Damage",
		validate = function(command: Damage): string?
			if not Downed.canAct(world.squad, command.target.id) then
				return "mục tiêu không còn đứng"
			end
			return nil
		end,
		commit = function(command: Damage): Damage
			local left, lethal = CombatMath.applyDamage(command.target.health, command.amount)
			command.target.health = left
			if lethal then
				Downed.zeroHealth(world.squad, command.target.id, RULES)
				command.downed = Downed.state(world.squad, command.target.id) == "down"
				if command.downed then
					command.target.health = DownConfig.downedHealth
				end
			end
			return command
		end,
		event = "Damaged",
		bus = bus,
	})
	Pipeline.addModifier(health, "armor", 10, function(command: Damage)
		local worn = command.target.armor
		local hit = Armor.resolve(command.amount, 1, worn, false, CombatConfig.headshotMul, CombatConfig.armor)
		command.amount = hit.damage
		if worn and hit.durability ~= nil then
			worn.durability = hit.durability
		end
	end)

	local api = {}

	function api.join(id: string, x: number, z: number): Fighter
		local inv = Inventory.fromKit(Kit, defs, BASE, magFor)
		local fighter: Fighter = {
			id = id,
			inv = inv,
			health = CombatConfig.maxHealth,
			armor = nil,
			x = x,
			z = z,
			raid = Fsm.new(States.raid, world.clock),
			start = Inventory.totals(inv),
		}
		world.fighters[id] = fighter
		Downed.add(world.squad, id)
		lifeSeen[id] = "up"
		EventBus.emit(bus, "RaidJoined", { player = id })
		return fighter
	end

	-- Một giao dịch giữa túi đồ và thùng trong trận, như TransactionService.run.
	function api.transact(fighter: Fighter, reason: string, apply: (Transaction.Tx) -> boolean): boolean
		local outcome, _, entry = Transaction.run({
			reason = reason,
			actor = fighter.id,
			places = {
				{ name = "body", kind = "inventory", ref = fighter.inv },
				{ name = "crate", kind = "stacks", ref = world.crate },
			},
			validate = function(place: Transaction.Place): { string }
				if place.kind == "inventory" then
					return Inventory.validate(place.ref, defs, BASE)
				end
				return {}
			end,
			apply = function(tx: Transaction.Tx): (boolean, string?)
				return apply(tx), "không làm được"
			end,
		})
		if outcome == "ok" and entry then
			EventBus.emit(bus, "TransactionCompleted", { player = fighter.id, entry = entry })
			return true
		end
		return false
	end

	function api.damage(target: Fighter, amount: number, source: string): (boolean, any)
		local ok, result = Pipeline.run(health, { target = target, amount = amount, source = source, downed = false })
		publishLife()
		return ok, result
	end

	-- Một nhịp thời gian của trận: việc cứu và đếm lùi của người gục.
	function api.step(dt: number)
		world.clock += dt
		for _, event in Downed.step(world.squad, dt, RULES) do
			if event.kind == "revived" then
				local fighter = world.fighters[event.id]
				fighter.health = Downed.reviveHealth(CombatConfig.maxHealth, RULES)
			end
		end
		publishLife()
	end

	-- Đứng trong vòng rút đủ giờ thì rút: chốt trạng thái, tính phần mang ra, phát tổng kết.
	function api.extract(fighter: Fighter): Types.RaidSummary?
		local waited: number? = nil
		for _ = 1, 400 do
			local inside = Raid.insideAny(fighter.x, fighter.z, world.extracts, world.extractRadius) ~= nil
				and Downed.canAct(world.squad, fighter.id)
			local now, done = Raid.stepExtract(waited, inside, 0.1, RaidConfig.extractTime)
			waited = now
			api.step(0.1)
			if done then
				break
			end
			if not inside then
				return nil
			end
		end
		local change = Fsm.go(fighter.raid, "extracted", world.clock)
		if change == nil then
			return nil
		end
		changed(change, fighter.id)
		Downed.extracted(world.squad, fighter.id)
		publishLife()
		local value = Raid.gainValue(Inventory.totals(fighter.inv), fighter.start, defs)
		local summary = Raid.summary("extracted", 0, world.clock, value)
		EventBus.emit(bus, "RaidSummary", { player = fighter.id, summary = summary })
		return summary
	end

	return world, api
end

-- Các tệp mà `file` require, lần theo đường dẫn tương đối.
local function requiresOf(file: string): { string }
	local code = Lib.stripComments(fs.readFile(file))
	local out: { string } = {}
	for _, expr in Lib.requireExprs(code) do
		local target = Lib.resolve(expr, file, code)
		if target and string.sub(target, 1, 4) == "src/" then
			table.insert(out, target)
		end
	end
	return out
end

return function(t)
	t.test(
		"một trận đầy đủ chỉ với Lõi: vào trận, nhặt đồ, trúng đạn, gục, được cứu, rút",
		function()
			local world, api = newWorld()

			-- 1. Vào trận: hai người một tổ đội.
			local an = api.join("an", 0, 0)
			local binh = api.join("binh", 2, 0)
			t.ok(Fsm.is(an.raid, "in_raid"))
			t.eq(#Inventory.validate(an.inv, defs, BASE), 0, "túi đồ lúc vào trận hợp lệ")

			-- 2. Nhặt đồ: thùng sinh hai món, An lấy cả hai. Mọi thay đổi đi qua giao dịch.
			t.ok(api.transact(an, "loot_spawn", function(tx)
				for _, id in { "item_old_watch", "item_parts" } do
					table.insert(world.crate, Inventory.newStack(defs[id], 1))
					tx:create(id, 1, "loot")
				end
				return true
			end))
			for _ = 1, 2 do
				t.ok(api.transact(an, "take", function()
					return Inventory.takeFrom(world.crate, 1, an.inv, defs, BASE) > 0
				end))
			end
			t.eq(#world.crate, 0, "thùng đã trống")
			t.eq(Inventory.countOf(an.inv, "item_old_watch"), (an.start["item_old_watch"] or 0) + 1)
			t.eq(Inventory.countOf(an.inv, "item_parts"), (an.start["item_parts"] or 0) + 1)

			-- 3. Trúng đạn: máu chỉ đổi qua đường ống máu; giáp cấp 3 chặn bớt đạn cấp 1 và mòn đi.
			an.armor = { tier = 3, durability = 40 }
			local ok, hit = api.damage(an, 30, "enemy_soldier")
			t.ok(ok)
			t.ok(hit.amount < 30, "giáp phải chặn bớt sát thương")
			t.ok(an.armor.durability < 40, "giáp phải mòn")
			t.ok(an.health < CombatConfig.maxHealth and an.health > 0, "trúng một phát thì còn sống")
			t.eq(an.health, CombatConfig.maxHealth - hit.amount, "máu mất đúng bằng sát thương sau giáp")

			-- 4. Gục: hết máu khi còn đồng đội đứng thì gục, không chết.
			local _, last = api.damage(an, 10_000, "enemy_soldier")
			t.eq(last.downed, true)
			t.eq(Downed.state(world.squad, "an"), "down")
			t.eq(an.health, DownConfig.downedHealth)
			local refused, reason = api.damage(an, 50, "enemy_soldier")
			t.eq(refused, false, "người gục không mất máu thêm")
			t.eq(reason, "mục tiêu không còn đứng")
			t.eq(an.health, DownConfig.downedHealth)
			an.x, an.z = 100, 0
			t.eq(api.extract(an), nil, "người gục không rút được")
			an.x, an.z = 0, 0

			-- 5. Được cứu: Bình đứng trong tầm, giữ đủ giờ.
			t.ok(
				Downed.reviveReach(
					{ x = binh.x, y = 0, z = binh.z },
					{ x = an.x, y = 0, z = an.z },
					RULES.reviveRange,
					6
				)
			)
			t.ok(Downed.startRevive(world.squad, "binh", "an"))
			for _ = 1, math.ceil(RULES.reviveTime / 0.1) + 1 do
				api.step(0.1)
			end
			t.eq(Downed.state(world.squad, "an"), "up")
			t.eq(an.health, Downed.reviveHealth(CombatConfig.maxHealth, RULES))

			-- 6. Rút: đứng trong vòng đủ giờ, giữ đồ đã nhặt.
			an.x, an.z = 100, 0
			local summary = api.extract(an)
			t.ok(summary ~= nil, "phải rút được")
			if summary then
				t.eq(summary.outcome, "extracted")
				t.eq(
					summary.value,
					defs["item_old_watch"].value + defs["item_parts"].value,
					"giá trị mang ra = hai món đã nhặt"
				)
			end
			t.ok(Fsm.is(an.raid, "extracted"))
			t.eq(Downed.state(world.squad, "an"), "out")
			t.eq(api.extract(an), nil, "đã rút thì không rút lần hai")
			t.eq(#Inventory.validate(an.inv, defs, BASE), 0, "túi đồ lúc hết trận hợp lệ")

			-- Bình còn lại một mình: hết máu là chết ngay (D-102).
			api.damage(binh, 10_000, "enemy_soldier")
			t.eq(Downed.state(world.squad, "binh"), "dead")

			-- Bản tin trên bus kể lại đúng trận vừa rồi, theo đúng thứ tự.
			local damaged: { string } = {}
			local others: { string } = {}
			for _, line in world.log do
				if string.sub(line, 1, 8) == "Damaged:" then
					table.insert(damaged, line)
				else
					table.insert(others, line)
				end
			end
			t.eq(#damaged, 3, "ba lần trúng đạn được ghi, lần bị từ chối thì không")
			t.eq(
				table.concat(others, "\n"),
				table.concat({
					"RaidJoined: an",
					"RaidJoined: binh",
					"TransactionCompleted: loot_spawn",
					"TransactionCompleted: take",
					"TransactionCompleted: take",
					"StateChanged: Life an up>down",
					"StateChanged: Life an down>up",
					"StateChanged: Raid an in_raid>extracted",
					"StateChanged: Life an up>out",
					"RaidSummary: an extracted",
					"StateChanged: Life binh up>dead",
				}, "\n")
			)
		end
	)

	t.test("trận không màn hình không chạm lớp Hệ thống hay Hiển thị", function()
		local seen: { [string]: boolean } = {}
		local queue = table.clone(USED)
		local bad: { string } = {}
		while #queue > 0 do
			local file = table.remove(queue) :: string
			if seen[file] then
				continue
			end
			seen[file] = true
			t.ok(fs.isFile(file), `{file} phải có`)
			local layer = Lib.layerOf(file)
			if layer ~= "data" and layer ~= "core" and layer ~= "util" then
				table.insert(bad, `{file} ({layer})`)
			end
			for _, target in requiresOf(file) do
				table.insert(queue, target)
			end
		end
		t.eq(#bad, 0, "tệp ngoài Dữ liệu, Lõi, đồ nghề: " .. table.concat(bad, ", "))
		local count = 0
		for _ in seen do
			count += 1
		end
		t.ok(count >= #USED, "phải lần được chuỗi require")
	end)
end

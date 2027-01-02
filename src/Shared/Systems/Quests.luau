--!strict
-- Logic thuần hệ thống nhiệm vụ (GĐ4.2, D-015, D-016, D-052, D-074, CX-020).
-- Không đụng engine Roblox; chạy và kiểm thử trực tiếp bằng Lune (tests/Quests.spec.luau).

local QuestsConfig = require("../Config/Quests")
local QuestsData = require("../Data/Quests")
local Types = require("../Contracts/Types")
local Inventory = require("../Core/Inventory")
local Profile = require("../Core/Profile")
local Progression = require("./Progression")
local Transaction = require("../Core/Transaction")

type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Defs = { [string]: ItemDef }
type QuestDef = QuestsData.QuestDef
type ObjectiveDef = QuestsData.ObjectiveDef

export type QuestStatus = "available" | "active" | "ready" | "completed" | "locked"

export type ProgressUpdate = {
	questId: string,
	objectiveId: string,
	count: number,
	target: number,
	ready: boolean,
}

export type EventPayload = {
	action: string?, -- base_action
	map: string?, -- extract / visit_zone / quest_item
	enemyKind: string?, -- kill
	enemyId: string?, -- kill
	zoneId: string?, -- visit_zone / quest_item
	itemId: string?, -- loot_raid / quest_item
	itemKind: string?, -- loot_raid
	amount: number?,
	inv: Types.Inventory?, -- quest_item: kiểm tra có đang cầm món nhiệm vụ không
}

export type BenchMissionView = {
	kind: string,
	done: number,
	total: number,
	recipes: { string },
}

local Quests = {}

-- Mã ngày UTC ("YYYY-MM-DD"), đổi lúc 00:00 UTC.
function Quests.dayPeriod(now: number): string
	local t = os.date("!*t", now) :: { year: number, month: number, day: number }
	return string.format("%04d-%02d-%02d", t.year, t.month, t.day)
end

-- Mã tuần UTC neo theo Thứ Hai 00:00 UTC ("W:YYYY-MM-DD" là ngày Thứ Hai của tuần đó).
function Quests.weekPeriod(now: number): string
	local t = os.date("!*t", now) :: {
		year: number,
		month: number,
		day: number,
		wday: number,
		hour: number,
		min: number,
		sec: number,
	}
	local daysSinceMonday = (t.wday + 5) % 7
	local monday = now - daysSinceMonday * 86400 - t.hour * 3600 - t.min * 60 - t.sec
	local m = os.date("!*t", monday) :: { year: number, month: number, day: number }
	return string.format("W:%04d-%02d-%02d", m.year, m.month, m.day)
end

function Quests.periodFor(repeatable: QuestsData.RepeatCycle, now: number): string?
	if repeatable == "daily" then
		return Quests.dayPeriod(now)
	elseif repeatable == "weekly" then
		return Quests.weekPeriod(now)
	end
	return nil
end

local function ensureQuests(data: Profile.Data): Profile.Quests
	if data.quests == nil then
		data.quests = { active = {}, done = {} }
	end
	if data.quests.active == nil then
		data.quests.active = {}
	end
	if data.quests.done == nil then
		data.quests.done = {}
	end
	return data.quests
end

-- Mức quan hệ hiện tại của một thương nhân (1..3, mặc định 1 = Xa lạ).
function Quests.standing(data: Profile.Data, npcId: string): number
	local q = data.quests
	local level = if q and q.standing then q.standing[npcId] else nil
	if type(level) ~= "number" then
		return 1
	end
	return math.clamp(math.floor(level), 1, QuestsConfig.standingMax)
end

-- Đếm số lượng món thường (không mác khóa, không đồ nhiệm vụ) trong balo và các rương kho.
function Quests.countOwned(inv: Types.Inventory?, chests: { [string]: Profile.Chest }?, itemId: string): number
	local total = 0
	if inv then
		for _, stack in inv.cells do
			if stack.id == itemId and stack.lock == nil and stack.quest == nil then
				total += stack.count
			end
		end
		for _, stack in inv.safe do
			if stack.id == itemId and stack.lock == nil and stack.quest == nil then
				total += stack.count
			end
		end
		for _, stack in inv.quick do
			if stack.id == itemId and stack.lock == nil and stack.quest == nil then
				total += stack.count
			end
		end
	end
	if chests then
		for _, chest in chests do
			for _, stack in chest.cells do
				if stack.id == itemId and stack.lock == nil and stack.quest == nil then
					total += stack.count
				end
			end
		end
	end
	return total
end

-- Kiểm tra người chơi có đang giữ món nhiệm vụ (do NPC giao) ở bất kỳ chỗ nào không.
function Quests.hasQuestItem(
	inv: Types.Inventory?,
	chests: { [string]: Profile.Chest }?,
	mailbox: { Stack }?,
	questId: string,
	itemId: string
): boolean
	local function matches(stack: Stack): boolean
		return stack.id == itemId and stack.lock == "quest" and stack.quest == questId and stack.count > 0
	end
	if inv then
		local found = false
		Inventory.each(inv, function(stack: Stack)
			if matches(stack) then
				found = true
			end
		end)
		if found then
			return true
		end
	end
	if chests then
		for _, chest in chests do
			for _, stack in chest.cells do
				if matches(stack) then
					return true
				end
			end
		end
	end
	if mailbox then
		for _, stack in mailbox do
			if matches(stack) then
				return true
			end
		end
	end
	return false
end

-- Kiểm tra có mang món nhiệm vụ trên người (trong trận) hay không.
local function carryingQuestItem(inv: Types.Inventory?, questId: string, itemId: string): boolean
	if inv == nil then
		return false
	end
	local found = false
	Inventory.each(inv, function(stack: Stack)
		if stack.id == itemId and stack.lock == "quest" and stack.quest == questId and stack.count > 0 then
			found = true
		end
	end)
	return found
end

-- Tiến độ hiện tại của một mục tiêu (riêng `deliver` đọc trực tiếp từ đồ đang có).
function Quests.objectiveCount(data: Profile.Data, def: QuestDef, obj: ObjectiveDef, inv: Types.Inventory?): number
	if obj.kind == "deliver" and obj.itemId then
		local owned = Quests.countOwned(inv, data.chests, obj.itemId)
		return math.min(owned, obj.target)
	end
	local state = data.quests and data.quests.active and data.quests.active[def.id]
	if state == nil then
		return 0
	end
	return math.min(state.counts[obj.id] or 0, obj.target)
end

-- Mọi mục tiêu của nhiệm vụ đang nhận đều đã đạt chưa.
function Quests.isReady(data: Profile.Data, def: QuestDef, inv: Types.Inventory?): boolean
	local q = data.quests
	if q == nil or q.active[def.id] == nil then
		return false
	end
	for _, obj in def.objectives do
		if Quests.objectiveCount(data, def, obj, inv) < obj.target then
			return false
		end
	end
	return true
end

-- Kiểm tra đã làm xong trong chu kỳ hiện tại chưa.
function Quests.isCompletedInPeriod(data: Profile.Data, def: QuestDef, now: number): boolean
	local q = data.quests
	if q == nil then
		return false
	end
	if def.repeatable == "none" then
		return q.done[def.id] == true
	end
	local rec = q.repeatables and q.repeatables[def.id]
	local current = Quests.periodFor(def.repeatable, now)
	return rec ~= nil and current ~= nil and rec.lastPeriod == current
end

-- Kiểm tra điều kiện mở khóa nhận nhiệm vụ.
function Quests.isUnlocked(data: Profile.Data, def: QuestDef, now: number): (boolean, string?)
	if Quests.isCompletedInPeriod(data, def, now) then
		return false, "completed"
	end
	local prereqs = def.prereqs
	if prereqs then
		if prereqs.quests then
			local q = data.quests
			for _, reqId in prereqs.quests do
				if q == nil or q.done[reqId] ~= true then
					return false, "prereq_quest"
				end
			end
		end
		if prereqs.standing then
			for npcId, need in prereqs.standing do
				if Quests.standing(data, npcId) < need then
					return false, "prereq_standing"
				end
			end
		end
	end
	return true, nil
end

function Quests.status(data: Profile.Data, def: QuestDef, now: number, inv: Types.Inventory?): QuestStatus
	local q = data.quests
	if q and q.active[def.id] then
		return if Quests.isReady(data, def, inv) then "ready" else "active"
	end
	if Quests.isCompletedInPeriod(data, def, now) then
		return "completed"
	end
	local ok = Quests.isUnlocked(data, def, now)
	return if ok then "available" else "locked"
end

-- Tạo chồng mới và chèn vào balo, phần dư chuyển sang hòm nhận đồ.
local function grantStack(
	tx: Transaction.Tx,
	inv: Types.Inventory,
	mailbox: { Stack },
	defs: Defs,
	baseCells: number,
	id: string,
	count: number,
	why: string,
	lock: Types.ItemLock?,
	questId: string?
): (boolean, string?)
	local def = defs[id]
	if def == nil or count <= 0 then
		return false, "bad_item"
	end
	local left = count
	while left > 0 do
		local take = math.min(left, def.stack)
		local stack = Inventory.newStack(def, take, if def.kind == "gun" then 0 else nil)
		stack.lock = lock
		stack.quest = questId
		local _, placed = Inventory.insert(inv, defs, baseCells, stack, false)
		if not placed and stack.count > 0 then
			table.insert(mailbox, stack)
		end
		left -= take
	end
	tx:create(id, count, why)
	return true, nil
end

-- Trừ món thường cho mục tiêu `deliver`: ưu tiên balo (cells -> quick -> safe), rồi tới rương kho.
local function consumeOwned(
	tx: Transaction.Tx,
	inv: Types.Inventory,
	chests: { [string]: Profile.Chest },
	itemId: string,
	amount: number,
	why: string
): boolean
	local left = amount
	local function drainMap(list: { [any]: Stack })
		for key, stack in list do
			if left <= 0 then
				break
			end
			if stack.id == itemId and stack.lock == nil and stack.quest == nil then
				local take = math.min(stack.count, left)
				stack.count -= take
				left -= take
				if stack.count <= 0 then
					list[key] = nil
				end
			end
		end
	end
	drainMap(inv.cells)
	drainMap(inv.quick)
	drainMap(inv.safe)
	if left > 0 then
		for _, chest in chests do
			drainMap(chest.cells)
			if left <= 0 then
				break
			end
		end
	end
	if left > 0 then
		return false
	end
	tx:destroy(itemId, amount, why)
	return true
end

-- Xóa mọi món mang `lock == "quest"` thuộc `questId` ở balo, rương và hòm nhận đồ.
local function purgeQuestItems(
	tx: Transaction.Tx,
	inv: Types.Inventory,
	chests: { [string]: Profile.Chest },
	mailbox: { Stack },
	questId: string,
	why: string
)
	local removed: { [string]: number } = {}
	local function sweepMap(list: { [any]: Stack })
		for key, stack in list do
			if stack.lock == "quest" and stack.quest == questId then
				removed[stack.id] = (removed[stack.id] or 0) + stack.count
				list[key] = nil
			end
		end
	end
	sweepMap(inv.cells)
	sweepMap(inv.safe)
	sweepMap(inv.quick)
	sweepMap(inv.equipment)
	for _, chest in chests do
		sweepMap(chest.cells)
	end
	for i = #mailbox, 1, -1 do
		local stack = mailbox[i]
		if stack.lock == "quest" and stack.quest == questId then
			removed[stack.id] = (removed[stack.id] or 0) + stack.count
			table.remove(mailbox, i)
		end
	end
	for id, count in removed do
		tx:destroy(id, count, why)
	end
end

-- Nhận một nhiệm vụ mới (chạy bên trong Transaction.run).
function Quests.accept(
	tx: Transaction.Tx,
	data: Profile.Data,
	inv: Types.Inventory,
	def: QuestDef,
	now: number,
	defs: Defs,
	baseCells: number
): (boolean, string?)
	local q = ensureQuests(data)
	if q.active[def.id] ~= nil then
		return false, "already_active"
	end
	local unlocked, reason = Quests.isUnlocked(data, def, now)
	if not unlocked then
		return false, reason or "locked"
	end
	if def.questItemGrant then
		local ok, err = grantStack(
			tx,
			inv,
			data.mailbox,
			defs,
			baseCells,
			def.questItemGrant.id,
			def.questItemGrant.count,
			"quest_grant",
			"quest",
			def.id
		)
		if not ok then
			return false, err
		end
	end
	q.active[def.id] = {
		counts = {},
		acceptedAt = now,
		period = Quests.periodFor(def.repeatable, now),
	}
	if q.pinned == nil or q.active[q.pinned] == nil then
		q.pinned = def.id
	end
	return true, nil
end

-- D-074: nhận lại miễn phí món nhiệm vụ do NPC giao nếu đã mất khi chết.
function Quests.reclaimItem(
	tx: Transaction.Tx,
	data: Profile.Data,
	inv: Types.Inventory,
	def: QuestDef,
	defs: Defs,
	baseCells: number
): (boolean, string?)
	local q = ensureQuests(data)
	if q.active[def.id] == nil or def.questItemGrant == nil or Quests.isReady(data, def, inv) then
		return false, "not_applicable"
	end
	if Quests.hasQuestItem(inv, data.chests, data.mailbox, def.id, def.questItemGrant.id) then
		return false, "already_held"
	end
	return grantStack(
		tx,
		inv,
		data.mailbox,
		defs,
		baseCells,
		def.questItemGrant.id,
		def.questItemGrant.count,
		"quest_reclaim",
		"quest",
		def.id
	)
end

-- Hủy nhiệm vụ lặp Ngày/Tuần (chuỗi khởi đầu và nhiệm vụ cốt truyện 1 lần không hủy).
function Quests.abandon(tx: Transaction.Tx, data: Profile.Data, inv: Types.Inventory, def: QuestDef): (boolean, string?)
	local q = ensureQuests(data)
	if q.active[def.id] == nil then
		return false, "not_active"
	end
	if def.repeatable == "none" then
		return false, "cannot_abandon"
	end
	purgeQuestItems(tx, inv, data.chests, data.mailbox, def.id, "quest_abandon")
	q.active[def.id] = nil
	if q.pinned == def.id then
		q.pinned = nil
	end
	return true, nil
end

-- Trả nhiệm vụ và nhận đủ 5 loại thưởng nguyên tử (chạy bên trong Transaction.run).
function Quests.claim(
	tx: Transaction.Tx,
	data: Profile.Data,
	inv: Types.Inventory,
	def: QuestDef,
	now: number,
	defs: Defs,
	baseCells: number
): (boolean, string?)
	local q = ensureQuests(data)
	if q.active[def.id] == nil then
		return false, "not_active"
	end
	if not Quests.isReady(data, def, inv) then
		return false, "not_ready"
	end
	-- Trừ đồ nộp (deliver) trước.
	for _, obj in def.objectives do
		if obj.kind == "deliver" and obj.itemId then
			if not consumeOwned(tx, inv, data.chests, obj.itemId, obj.target, "quest_deliver") then
				return false, "missing_items"
			end
		end
	end
	-- Thu hồi đồ nhiệm vụ NPC giao nếu còn sót.
	if def.questItemGrant then
		purgeQuestItems(tx, inv, data.chests, data.mailbox, def.id, "quest_complete")
	end
	-- 5 loại thưởng.
	local rewards = def.rewards
	if rewards.money and rewards.money > 0 then
		data.money += rewards.money
		tx:money(rewards.money, "quest_reward")
	end
	if rewards.xp and rewards.xp > 0 then
		Progression.addXp(data.progress, rewards.xp)
	end
	if rewards.items then
		for _, item in rewards.items do
			local ok, err =
				grantStack(tx, inv, data.mailbox, defs, baseCells, item.id, item.count, "quest_reward", nil, nil)
			if not ok then
				return false, err
			end
		end
	end
	if rewards.standing then
		local standing = q.standing or {}
		q.standing = standing
		local current = Quests.standing(data, rewards.standing.npc)
		local nextLevel = math.clamp(rewards.standing.level, 1, QuestsConfig.standingMax)
		if nextLevel > current then
			standing[rewards.standing.npc] = nextLevel
		end
	end
	if rewards.unlocks then
		local unlocks = q.unlocks or {}
		q.unlocks = unlocks
		for _, key in rewards.unlocks do
			unlocks[key] = true
		end
	end
	-- Đánh dấu hoàn thành.
	q.active[def.id] = nil
	if def.repeatable == "none" then
		q.done[def.id] = true
	else
		local repeatables = q.repeatables or {}
		q.repeatables = repeatables
		local period = Quests.periodFor(def.repeatable, now)
		if period then
			repeatables[def.id] = { lastPeriod = period }
		end
	end
	if q.pinned == def.id then
		q.pinned = nil
		for otherId in q.active do
			q.pinned = otherId
			break
		end
	end
	return true, nil
end

-- Ghi nhận sự kiện gameplay và cập nhật tiến độ cho mọi nhiệm vụ đang nhận khớp điều kiện.
function Quests.recordProgress(
	data: Profile.Data,
	eventKind: QuestsData.ObjectiveKind,
	payload: EventPayload,
	catalog: { [string]: QuestDef }?
): { ProgressUpdate }
	local q = ensureQuests(data)
	local byId = catalog or QuestsData.byId
	local updates: { ProgressUpdate } = {}
	local amount = math.max(1, math.floor(payload.amount or 1))

	for questId, state in q.active do
		local def = byId[questId]
		if def == nil then
			continue
		end
		if def.map and payload.map and def.map ~= payload.map then
			continue
		end
		for _, obj in def.objectives do
			if obj.kind ~= eventKind then
				continue
			end
			if obj.map and payload.map and obj.map ~= payload.map then
				continue
			end
			local prev = state.counts[obj.id] or 0
			if prev >= obj.target then
				continue
			end

			local matched = false
			if eventKind == "base_action" then
				matched = obj.action == payload.action
			elseif eventKind == "extract" then
				matched = true
				if obj.afterObjective and (state.counts[obj.afterObjective] or 0) < 1 then
					matched = false
				end
			elseif eventKind == "kill" then
				local kindOk = obj.enemyKind == nil or obj.enemyKind == payload.enemyKind
				local idOk = obj.enemyId == nil or obj.enemyId == payload.enemyId
				matched = kindOk and idOk
			elseif eventKind == "loot_raid" then
				local idOk = obj.itemId == nil or obj.itemId == payload.itemId
				local kindOk = obj.itemKind == nil or obj.itemKind == payload.itemKind
				matched = idOk and kindOk
			elseif eventKind == "visit_zone" then
				local zone = obj.zoneId or "quest_zone"
				matched = payload.zoneId == zone
			elseif eventKind == "quest_item" then
				if obj.mode == "deliver_to_zone" then
					local zone = obj.zoneId or "quest_zone"
					matched = payload.zoneId == zone
						and obj.itemId ~= nil
						and carryingQuestItem(payload.inv, questId, obj.itemId)
				elseif obj.mode == "find_in_raid" then
					matched = obj.itemId ~= nil and payload.itemId == obj.itemId
				end
			end

			if matched then
				local nextCount = math.min(obj.target, prev + amount)
				if nextCount > prev then
					state.counts[obj.id] = nextCount
					table.insert(updates, {
						questId = questId,
						objectiveId = obj.id,
						count = nextCount,
						target = obj.target,
						ready = Quests.isReady(data, def, payload.inv),
					})
				end
			end
		end
	end
	return updates
end

-- Khi người chơi rút an toàn: tính phần đồ nhặt mới từ trận (chặn mua ở NPC mang vào rồi rút) + cộng mục tiêu rút.
-- CX-030: chỉ thiết bị đang mang đúng nhiệm vụ, không lấy từ kho hay hộp thư.
function Quests.canPlace(data: Profile.Data, inv: Types.Inventory?): boolean
	local def = QuestsData.byId.q_sample_qitem
	local grant = def.questItemGrant
	return grant ~= nil
		and data.quests.active[def.id] ~= nil
		and not Quests.isReady(data, def, inv)
		and carryingQuestItem(inv, def.id, grant.id)
end

function Quests.placeBeacon(
	tx: Transaction.Tx,
	data: Profile.Data,
	inv: Types.Inventory,
	map: string
): (boolean, string?)
	if not Quests.canPlace(data, inv) then
		return false, "not_applicable"
	end
	local id = "q_sample_qitem"
	local grant = assert(QuestsData.byId[id].questItemGrant, "Missing beacon grant")
	for _, list in { inv.cells, inv.quick } do
		for index, stack in list do
			if stack.lock == "quest" and stack.quest == id and stack.id == grant.id and stack.count == 1 then
				local updates =
					Quests.recordProgress(data, "quest_item", { inv = inv, zoneId = "quest_zone", map = map })
				if #updates ~= 1 or updates[1].questId ~= id then
					return false, "not_applicable"
				end
				list[index] = nil
				tx:destroy(grant.id, 1, "quest_place")
				return true, nil
			end
		end
	end
	return false, "missing_item"
end

function Quests.onRaidExtract(
	data: Profile.Data,
	startTotals: { [string]: number },
	endTotals: { [string]: number },
	mapId: string?,
	defs: Defs,
	catalog: { [string]: QuestDef }?
): { ProgressUpdate }
	local updates: { ProgressUpdate } = {}
	for id, endCount in endTotals do
		local gained = endCount - (startTotals[id] or 0)
		local def = defs[id]
		if gained > 0 and def then
			for _, u in
				Quests.recordProgress(data, "loot_raid", {
					itemId = id,
					itemKind = def.kind,
					map = mapId,
					amount = gained,
				}, catalog)
			do
				table.insert(updates, u)
			end
		end
	end
	for _, u in Quests.recordProgress(data, "extract", { map = mapId, amount = 1 }, catalog) do
		table.insert(updates, u)
	end
	return updates
end

-- Khi người chơi chết trong trận: đặt lại tiến độ của các nhiệm vụ có `resetOnDeath = true`.
function Quests.onDeath(data: Profile.Data, catalog: { [string]: QuestDef }?): { string }
	local q = ensureQuests(data)
	local byId = catalog or QuestsData.byId
	local reset: { string } = {}
	for questId, state in q.active do
		local def = byId[questId]
		if def and def.resetOnDeath then
			local hadAny = next(state.counts) ~= nil
			state.counts = {}
			if hadAny then
				table.insert(reset, questId)
			end
		end
	end
	return reset
end

-- Ghim tối đa 1 nhiệm vụ đang nhận lên HUD (nil = bỏ ghim).
function Quests.pin(data: Profile.Data, questId: string?): boolean
	local q = ensureQuests(data)
	if questId == nil then
		q.pinned = nil
		return true
	end
	if q.active[questId] == nil then
		return false
	end
	q.pinned = questId
	return true
end

-- Có nhiệm vụ đang nhận nào cần đến khu nhiệm vụ trên map không (để bật dấu trên bản đồ, D-025).
function Quests.needsQuestZone(data: Profile.Data, catalog: { [string]: QuestDef }?, kind: string?): boolean
	local q = data.quests
	if q == nil then
		return false
	end
	local byId = catalog or QuestsData.byId
	for questId, state in q.active do
		local def = byId[questId]
		if def then
			for _, obj in def.objectives do
				if
					(not kind or kind == obj.kind)
					and (obj.kind == "visit_zone" or (obj.kind == "quest_item" and obj.mode == "deliver_to_zone"))
					and (state.counts[obj.id] or 0) < obj.target
				then
					return true
				end
			end
		end
	end
	return false
end

-- Đọc đồng bộ tiến độ nhiệm vụ mở bàn cấp 3 (GĐ4.4, CX-010) từ `data.room.stations`.
function Quests.benchMissions(data: Profile.Data): { BenchMissionView }
	local out: { BenchMissionView } = {}
	local stations = data.room and data.room.stations
	if stations == nil then
		return out
	end
	for kind, info in stations do
		if info.mission then
			local recipes: { string } = {}
			for recipeId, flag in info.mission do
				if flag then
					table.insert(recipes, recipeId)
				end
			end
			table.sort(recipes)
			table.insert(out, {
				kind = kind,
				done = #recipes,
				total = QuestsConfig.benchMissionGoal,
				recipes = recipes,
			})
		end
	end
	table.sort(out, function(a: BenchMissionView, b: BenchMissionView): boolean
		return a.kind < b.kind
	end)
	return out
end

return Quests

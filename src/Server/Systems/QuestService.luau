--!strict
-- Hệ thống nhiệm vụ ở server (GĐ4.2, D-015, D-016, D-052, D-074, CX-020).
-- Chạy ở cả hai place (căn cứ và trận):
--   * Căn cứ ("base"): gắn ProximityPrompt vào Bảng Nhiệm Vụ (NpcId = "quest_board" hoặc tag "QuestBoard"),
--     xử lý nhận, trả, nhận lại đồ nhiệm vụ (D-074), hủy nhiệm vụ lặp qua TransactionService.run.
--   * Trận ("raid"): theo dõi hạ địch (CombatService.onKilled), bước vào khu nhiệm vụ (MapService.layout().questZone),
--     rút an toàn (loot_raid + extract) và chết (resetOnDeath).
--   * Cả hai place: đồng bộ QuestState và đổi ghim HUD (tối đa 1 nhiệm vụ).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.Config.Inventory)
local QuestsConfig = require(ReplicatedStorage.Shared.Config.Quests)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local QuestsData = require(ReplicatedStorage.Shared.Data.Quests)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Profile = require(ReplicatedStorage.Shared.Core.Profile)
local Quests = require(ReplicatedStorage.Shared.Systems.Quests)

local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

export type ToastNotice = {
	kind: "accepted" | "progress" | "ready" | "claimed" | "reclaimed" | "reset" | "abandoned",
	questId: string,
	count: number?,
	target: number?,
}

local QuestService = {}

local boardParts: { [BasePart]: boolean } = {}
local isBase = false

local function partOf(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	elseif instance:IsA("Model") then
		return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function nearBoard(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	local limit = QuestsConfig.interactRange + QuestsConfig.interactSlack
	for part in boardParts do
		if part.Parent then
			if (part.Position - root.Position).Magnitude <= limit + part.Size.Magnitude / 2 then
				return true
			end
		else
			boardParts[part] = nil
		end
	end
	return false
end

local function buildState(player: Player, openBoard: boolean, toast: ToastNotice?): { [string]: any }?
	local data = DataService.get(player)
	if data == nil then
		return nil
	end
	local inv = InventoryService.get(player)
	local now = os.time()
	local entries = {}
	for _, def in QuestsData.list do
		local counts: { [string]: number } = {}
		for _, obj in def.objectives do
			counts[obj.id] = Quests.objectiveCount(data, def, obj, inv)
		end
		local hasItem = false
		if def.questItemGrant then
			hasItem = Quests.hasQuestItem(inv, data.chests, data.mailbox, def.id, def.questItemGrant.id)
		end
		table.insert(entries, {
			id = def.id,
			status = Quests.status(data, def, now, inv),
			counts = counts,
			hasQuestItem = hasItem,
			canAbandon = def.repeatable ~= "none" and data.quests.active[def.id] ~= nil,
		})
	end
	local standing: { [string]: number } = {}
	for _, tab in QuestsConfig.boardTabs do
		if tab ~= "starter" and tab ~= "daily" then
			standing[tab] = Quests.standing(data, tab)
		end
	end
	return {
		now = now,
		isBase = isBase,
		openBoard = openBoard,
		money = data.money,
		xp = data.progress.xp,
		pinned = data.quests.pinned,
		standing = standing,
		bench = Quests.benchMissions(data),
		needsZone = Quests.needsQuestZone(data),
		canPlaceBeacon = not isBase and Quests.canPlace(data, inv),
		entries = entries,
		toast = toast,
	}
end

local function sendState(player: Player, openBoard: boolean?, toast: ToastNotice?)
	if player.Parent ~= Players then
		return
	end
	local snapshot = buildState(player, openBoard == true, toast)
	if snapshot then
		Net.event("QuestState"):FireClient(player, snapshot)
	end
end

local function runQuestTx(
	player: Player,
	reason: string,
	data: Profile.Data,
	inv: any,
	apply: (tx: TransactionService.Tx) -> (boolean, string?)
): boolean
	-- Đóng rương đang mở để tránh giữ bản cũ khi trừ đồ nộp hoặc thu hồi đồ nhiệm vụ.
	ContainerService.close(player)
	local places: { TransactionService.Place } = {
		TransactionService.body(player, inv),
		TransactionService.stacks(`mailbox:{player.UserId}`, data.mailbox),
	}
	for uid, chest in data.chests do
		table.insert(places, TransactionService.stacks(`chest:{player.UserId}:{uid}`, chest.cells))
	end
	-- Giao dịch đã hoàn đồ và ví. Khôi phục cả tiến độ nhiệm vụ và cấp khi bị hủy.
	local oldProgress = table.clone(data.progress)
	local q = data.quests
	local oldQuests = table.clone(q)
	for key, field in q do
		if type(field) == "table" then
			(oldQuests :: any)[key] = table.clone(field :: any)
		end
	end
	-- recordProgress sửa counts lồng trong active. Bản sao nông không đủ để hoàn tác.
	for id, state in q.active do
		local saved = table.clone(state)
		saved.counts = table.clone(state.counts)
		oldQuests.active[id] = saved
	end
	local ok = TransactionService.run(player, reason, places, apply, data)
	if not ok then
		DataService.update(player, "quest_rollback", function(profile)
			profile.progress = oldProgress
			profile.quests = oldQuests
		end)
	end
	if ok then
		InventoryService.changed(player)
	end
	return ok
end

local function notifyUpdates(player: Player, updates: { Quests.ProgressUpdate })
	if #updates == 0 then
		return
	end
	local last = updates[#updates]
	local toast: ToastNotice = {
		kind = if last.ready then "ready" else "progress",
		questId = last.questId,
		count = last.count,
		target = last.target,
	}
	sendState(player, false, toast)
end

function QuestService.placeBeacon(player: Player, map: string)
	local data = DataService.get(player)
	local inv = InventoryService.get(player)
	if isBase or not data or not inv or not Quests.canPlace(data, inv) then
		return
	end
	if
		runQuestTx(player, "quest_place", data, inv, function(tx)
			return Quests.placeBeacon(tx, data, inv, map)
		end)
	then
		sendState(player, false, { kind = "ready", questId = "q_sample_qitem" })
	end
end

-- Gọi từ các Service căn cứ (StarterService, StashService, ShopService) sau giao dịch thành công.
function QuestService.recordBaseAction(player: Player, action: string)
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local inv = InventoryService.get(player)
	local updates = Quests.recordProgress(data, "base_action", { action = action, inv = inv })
	if #updates > 0 then
		notifyUpdates(player, updates)
	end
end

-- Gọi từ RaidService ngay trước khi lưu hồ sơ kết thúc trận (rút an toàn).
function QuestService.onRaidExtract(
	player: Player,
	startTotals: { [string]: number },
	endTotals: { [string]: number },
	mapId: string?
)
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local updates = Quests.onRaidExtract(data, startTotals, endTotals, mapId, Items.byId)
	if #updates > 0 then
		notifyUpdates(player, updates)
	end
end

-- Gọi từ RaidService ngay trước khi lưu hồ sơ kết thúc trận (chết).
function QuestService.onRaidDeath(player: Player)
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local reset = Quests.onDeath(data)
	if #reset > 0 then
		sendState(player, false, { kind = "reset", questId = reset[1] })
	end
end

-- Gọi từ QuestRaidService khi hạ địch hoặc vào khu nhiệm vụ trong trận.
function QuestService.recordRaidEvent(player: Player, eventKind: QuestsData.ObjectiveKind, payload: Quests.EventPayload)
	local data = DataService.get(player)
	if data == nil then
		return
	end
	payload.inv = InventoryService.get(player)
	local updates = Quests.recordProgress(data, eventKind, payload)
	if #updates > 0 then
		notifyUpdates(player, updates)
	end
end

-- Đồng bộ lại trạng thái (khi CraftingService đổi tiến độ nhiệm vụ bàn cấp 3 hoặc Inventory thay đổi).
function QuestService.sync(player: Player)
	sendState(player, false, nil)
end

local function handleAction(player: Player, action: any, questId: any)
	if type(action) ~= "string" then
		return
	end
	local data = DataService.get(player)
	if data == nil then
		return
	end
	if action == "sync" then
		sendState(player, false, nil)
		return
	end
	if action == "pin" then
		if questId ~= nil and type(questId) ~= "string" then
			return
		end
		if Quests.pin(data, questId) then
			sendState(player, false, nil)
		end
		return
	end

	-- Mọi thao tác nhận, trả, nhận lại đồ và hủy chỉ thực hiện ở căn cứ gần Bảng Nhiệm Vụ (CX-020).
	if not isBase or not nearBoard(player) then
		return
	end
	if type(questId) ~= "string" then
		return
	end
	if questId == "q_start_01" then
		return
	end
	local def = QuestsData.byId[questId]
	local inv = InventoryService.get(player)
	if def == nil or inv == nil then
		return
	end
	local now = os.time()

	if action == "accept" then
		local ok = runQuestTx(player, "quest_accept", data, inv, function(tx)
			return Quests.accept(tx, data, inv, def, now, Items.byId, InventoryConfig.baseCells)
		end)
		if ok then
			sendState(player, true, { kind = "accepted", questId = def.id })
		end
	elseif action == "claim" then
		local ok = runQuestTx(player, "quest_claim", data, inv, function(tx)
			return Quests.claim(tx, data, inv, def, now, Items.byId, InventoryConfig.baseCells)
		end)
		if ok then
			-- Phần thưởng có kinh nghiệm: màn tiến độ tự gửi lại (ProgressionService nghe bước này).
			Events.step("ProgressChanged", { player = player })
			sendState(player, true, { kind = "claimed", questId = def.id })
		end
	elseif action == "reclaim" then
		local ok = runQuestTx(player, "quest_reclaim", data, inv, function(tx)
			return Quests.reclaimItem(tx, data, inv, def, Items.byId, InventoryConfig.baseCells)
		end)
		if ok then
			sendState(player, true, { kind = "reclaimed", questId = def.id })
		end
	elseif action == "abandon" then
		local ok = runQuestTx(player, "quest_abandon", data, inv, function(tx)
			return Quests.abandon(tx, data, inv, def)
		end)
		if ok then
			sendState(player, true, { kind = "abandoned", questId = def.id })
		end
	end
end

local function attachBoardPrompt(instance: Instance)
	local part = partOf(instance)
	if part == nil or boardParts[part] then
		return
	end
	boardParts[part] = true
	part.Destroying:Connect(function()
		boardParts[part] = nil
	end)
	if part:FindFirstChild("QuestBoardPrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "QuestBoardPrompt"
	prompt.AutoLocalize = false
	prompt.ActionText = ""
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = QuestsConfig.interactRange
	prompt.Parent = part
end

local function scanBoardCandidate(instance: Instance)
	if instance:GetAttribute("NpcId") == QuestsConfig.boardNpcId then
		attachBoardPrompt(instance)
	end
end

function QuestService:Init()
	-- Tính năng khác báo một việc ở căn cứ (mua, bán, cất đồ vào rương): ghi tiến độ nhiệm vụ.
	Events.onStep("BaseAction", function(info: { player: Player, action: string })
		QuestService.recordBaseAction(info.player, info.action)
	end)
	-- Tính năng khác vừa đổi sổ nhiệm vụ trong hồ sơ (gói khởi đầu): gửi lại cho người chơi.
	Events.onStep("QuestsChanged", function(info: { player: Player })
		QuestService.sync(info.player)
	end)
	Net.event("QuestState")
end

function QuestService:Start()
	isBase = Place.role() == "base"

	if isBase then
		for _, instance in CollectionService:GetTagged(QuestsConfig.boardTag) do
			attachBoardPrompt(instance)
		end
		CollectionService:GetInstanceAddedSignal(QuestsConfig.boardTag):Connect(attachBoardPrompt)
		for _, desc in workspace:GetDescendants() do
			scanBoardCandidate(desc)
		end
		workspace.DescendantAdded:Connect(scanBoardCandidate)

		Net.on("QuestOpen", function(player: Player)
			if not nearBoard(player) then
				Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
			elseif DataService.get(player) == nil then
				Net.event("Notice"):FireClient(player, { key = "interact.notice.loading" })
			else
				sendState(player, true, nil)
			end
		end)
	end

	Net.on("QuestAction", handleAction)

	local function onPlayer(player: Player)
		task.spawn(function()
			if DataService.waitFor(player) ~= nil then
				sendState(player, false, nil)
			end
		end)
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
end

return QuestService

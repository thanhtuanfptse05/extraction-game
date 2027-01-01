--!strict
-- Giao dịch ở Quán rượu phía server (GĐ4.6, D-015, D-062, D-065, D-070 K2, CX-022).
-- Chỉ chạy ở place căn cứ ("base"). Kiểm cờ PolicyService, chênh lệch ≤ 30%, phí 5% chia đôi, đếm ngược 5 giây.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Trade)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Trade = require(ReplicatedStorage.Shared.Util.Trade)

local ContainerService = require(script.Parent.ContainerService)
local DataService = require(script.Parent.DataService)
local InventoryService = require(script.Parent.InventoryService)
local TransactionService = require(script.Parent.TransactionService)

type Session = {
	tablePart: BasePart,
	a: Player,
	b: Player?,
	sideA: Trade.Side,
	sideB: Trade.Side,
	countdownEnds: number?,
	token: number,
}

local TradeService = { Places = { "base" } }

local tableParts: { [BasePart]: boolean } = {}
local byTable: { [BasePart]: Session } = {}
local byPlayer: { [Player]: Session } = {}

local function partOf(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	elseif instance:IsA("Model") then
		return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function near(player: Player, part: BasePart): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") or not part:IsDescendantOf(workspace) then
		return false
	end
	local limit = Config.interactRange + Config.interactSlack
	return (root.Position - part.Position).Magnitude <= limit + part.Size.Magnitude / 2
		and not DataService.isTraveling(player)
end

-- Kiểm cờ Roblox IsPaidItemTradingAllowed (D-065). Mặc định từ chối nếu PolicyService báo chặn.
local function isAllowedToTrade(player: Player): boolean
	local ok, info = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	local allowed = if ok and type(info) == "table" then info.IsPaidItemTradingAllowed == true else false
	return allowed
end

local function bagTradeables(player: Player): { { uid: string, id: string, count: number, value: number } }
	local inv = InventoryService.get(player)
	local out = {}
	if inv == nil then
		return out
	end
	for _, stack in inv.cells do
		local v = Trade.itemValue(stack)
		if v > 0 then
			table.insert(out, {
				uid = stack.uid,
				id = stack.id,
				count = stack.count,
				value = v,
			})
		end
	end
	return out
end

local function packItems(items: { any })
	local out = {}
	for _, stack in items do
		table.insert(out, {
			uid = stack.uid,
			id = stack.id,
			count = stack.count,
			value = Trade.itemValue(stack),
		})
	end
	return out
end

local function sendTo(session: Session, viewer: Player)
	if viewer.Parent ~= Players then
		return
	end
	local isA = viewer == session.a
	local mySide = if isA then session.sideA else session.sideB
	local otherPlayer = if isA then session.b else session.a
	local otherSide = if isA then session.sideB else session.sideA
	local myData = DataService.get(viewer)
	local otherData = if otherPlayer then DataService.get(otherPlayer) else nil
	local myMoney = if myData then myData.money else 0
	local otherMoney = if otherData then otherData.money else 0
	local eval = Trade.evaluate(mySide, otherSide, myMoney, otherMoney)
	local countdown = if session.countdownEnds then math.max(0, math.ceil(session.countdownEnds - os.clock())) else nil

	Net.event("TradeState"):FireClient(viewer, {
		waiting = otherPlayer == nil,
		myName = viewer.DisplayName,
		partnerName = if otherPlayer then otherPlayer.DisplayName else nil,
		myWallet = myMoney,
		myItems = packItems(mySide.items),
		myCash = mySide.cash,
		myReady = mySide.ready,
		partnerItems = packItems(otherSide.items),
		partnerCash = otherSide.cash,
		partnerReady = otherSide.ready,
		myValue = eval.valueA,
		partnerValue = eval.valueB,
		diffPct = eval.diffRatio * 100,
		feeEach = eval.feeEach,
		canAccept = eval.ok and otherPlayer ~= nil,
		reason = eval.reason,
		countdown = countdown,
		bag = bagTradeables(viewer),
	})
end

local function broadcast(session: Session)
	sendTo(session, session.a)
	if session.b then
		sendTo(session, session.b)
	end
end

local function restoreSide(player: Player?, side: Trade.Side)
	if player == nil or #side.items == 0 then
		return
	end
	local data = DataService.get(player)
	local inv = InventoryService.get(player)
	if data == nil or inv == nil then
		return
	end
	local ok = TransactionService.run(player, "trade_restore", {
		TransactionService.body(player, inv),
		TransactionService.stacks(`trade_tray:{player.UserId}`, side.items),
		TransactionService.stacks(`mailbox:{player.UserId}`, data.mailbox),
	}, function()
		Trade.restore(inv, side.items, data.mailbox)
		return true, nil
	end)
	if ok then
		InventoryService.changed(player)
	end
end

local function cancelSession(session: Session, notifyKey: string?)
	session.token += 1
	session.countdownEnds = nil
	byTable[session.tablePart] = nil
	byPlayer[session.a] = nil
	if session.b then
		byPlayer[session.b] = nil
	end
	restoreSide(session.a, session.sideA)
	restoreSide(session.b, session.sideB)
	if session.a.Parent == Players then
		Net.event("TradeState"):FireClient(session.a, nil)
		if notifyKey then
			Net.event("Notice"):FireClient(session.a, { key = notifyKey })
		end
	end
	if session.b and session.b.Parent == Players then
		Net.event("TradeState"):FireClient(session.b, nil)
		if notifyKey then
			Net.event("Notice"):FireClient(session.b, { key = notifyKey })
		end
	end
end

local function completeSession(session: Session, token: number)
	local pA = session.a
	local pB = session.b
	if pB == nil or pA.Parent ~= Players or pB.Parent ~= Players then
		cancelSession(session, "trade.notice.cancelled")
		return
	end
	-- Kiểm quyền có thể nhường luồng. Không chốt phiên đã bị sửa hoặc hủy trong lúc chờ.
	local allowed = isAllowedToTrade(pA) and isAllowedToTrade(pB)
	if session.token ~= token or byTable[session.tablePart] ~= session then
		return
	end
	if
		not allowed
		or not session.sideA.ready
		or not session.sideB.ready
		or pA.Parent ~= Players
		or pB.Parent ~= Players
		or not near(pA, session.tablePart)
		or not near(pB, session.tablePart)
	then
		cancelSession(session, "trade.notice.cancelled")
		return
	end
	local dataA, invA = DataService.get(pA), InventoryService.get(pA)
	local dataB, invB = DataService.get(pB), InventoryService.get(pB)
	if dataA == nil or invA == nil or dataB == nil or invB == nil then
		cancelSession(session, "trade.notice.cancelled")
		return
	end
	ContainerService.close(pA)
	ContainerService.close(pB)

	local ok = TransactionService.run(pA, "tavern_trade", {
		TransactionService.body(pA, invA),
		TransactionService.stacks(`trade_tray:{pA.UserId}`, session.sideA.items),
		TransactionService.stacks(`mailbox:{pA.UserId}`, dataA.mailbox),
		TransactionService.body(pB, invB),
		TransactionService.stacks(`trade_tray:{pB.UserId}`, session.sideB.items),
		TransactionService.stacks(`mailbox:{pB.UserId}`, dataB.mailbox),
	}, function(tx)
		return Trade.transferItems(
			tx,
			invA,
			dataA.mailbox,
			dataA,
			session.sideA,
			invB,
			dataB.mailbox,
			dataB,
			session.sideB
		)
	end, dataA, dataB)
	if not ok then
		cancelSession(session, "trade.notice.cancelled")
		return
	end
	InventoryService.changed(pA)
	InventoryService.changed(pB)

	byTable[session.tablePart] = nil
	byPlayer[pA] = nil
	byPlayer[pB] = nil
	Net.event("TradeState"):FireClient(pA, nil)
	Net.event("TradeState"):FireClient(pB, nil)
	Net.event("Notice"):FireClient(pA, { key = "trade.notice.done" })
	Net.event("Notice"):FireClient(pB, { key = "trade.notice.done" })
end

local function startCountdown(session: Session)
	session.token += 1
	local token = session.token
	session.countdownEnds = os.clock() + Config.countdownSeconds
	broadcast(session)
	task.spawn(function()
		while true do
			task.wait(1)
			if session.token ~= token or byTable[session.tablePart] ~= session then
				return
			end
			if session.countdownEnds and os.clock() >= session.countdownEnds then
				completeSession(session, token)
				return
			end
			broadcast(session)
		end
	end)
end

local function stopCountdown(session: Session)
	if session.countdownEnds ~= nil then
		session.token += 1
		session.countdownEnds = nil
	end
end

local function handleJoin(player: Player, target: any)
	if typeof(target) ~= "Instance" then
		return
	end
	local part = partOf(target)
	if part == nil or not tableParts[part] or not near(player, part) then
		return
	end
	if byPlayer[player] then
		return
	end
	if not isAllowedToTrade(player) then
		Net.event("Notice"):FireClient(player, { key = "trade.notice.blocked" })
		return
	end
	-- PolicyService có thể nhường luồng. Kiểm lại trước khi gắn khay vào hồ sơ.
	local data = DataService.get(player)
	if
		byPlayer[player]
		or player.Parent ~= Players
		or not near(player, part)
		or not tableParts[part]
		or not data
		or not InventoryService.get(player)
		or (data.pendingTrade and #data.pendingTrade > 0)
	then
		return
	end
	local existing = byTable[part]
	if existing == nil then
		local session: Session = {
			tablePart = part,
			a = player,
			b = nil,
			sideA = Trade.newSide(),
			sideB = Trade.newSide(),
			countdownEnds = nil,
			token = 0,
		}
		data.pendingTrade = session.sideA.items
		byTable[part] = session
		byPlayer[player] = session
		broadcast(session)
	elseif existing.b == nil and existing.a ~= player then
		data.pendingTrade = existing.sideB.items
		existing.b = player
		byPlayer[player] = existing
		broadcast(existing)
	else
		Net.event("Notice"):FireClient(player, { key = "trade.notice.busy" })
	end
end

local function handleAction(player: Player, op: any, arg: any)
	local session = byPlayer[player]
	if session == nil or type(op) ~= "string" then
		return
	end
	if op == "cancel" then
		cancelSession(session, "trade.notice.cancelled")
		return
	end
	if not near(player, session.tablePart) then
		cancelSession(session, "trade.notice.cancelled")
		return
	end

	local isA = player == session.a
	local mySide = if isA then session.sideA else session.sideB
	local otherSide = if isA then session.sideB else session.sideA
	local data = DataService.get(player)
	local inv = InventoryService.get(player)
	if data == nil or inv == nil then
		cancelSession(session, "trade.notice.cancelled")
		return
	end

	if op == "add" and type(arg) == "string" then
		local ok = TransactionService.run(player, "trade_stage", {
			TransactionService.body(player, inv),
			TransactionService.stacks(`trade_tray:{player.UserId}`, mySide.items),
		}, function()
			return Trade.addFromBag(inv, mySide, otherSide, arg)
		end)
		if ok then
			stopCountdown(session)
			Trade.clearReady(mySide, otherSide)
			InventoryService.changed(player)
			broadcast(session)
		end
	elseif op == "remove" and Net.isInt(arg, 1, #mySide.items) then
		local ok = TransactionService.run(player, "trade_unstage", {
			TransactionService.body(player, inv),
			TransactionService.stacks(`trade_tray:{player.UserId}`, mySide.items),
			TransactionService.stacks(`mailbox:{player.UserId}`, data.mailbox),
		}, function()
			return Trade.removeItem(inv, data.mailbox, mySide, otherSide, arg), nil
		end)
		if ok then
			stopCountdown(session)
			Trade.clearReady(mySide, otherSide)
			InventoryService.changed(player)
			broadcast(session)
		end
	elseif op == "cash" and type(arg) == "number" then
		local before = mySide.cash
		if Trade.setCash(mySide, otherSide, data.money, arg) and mySide.cash ~= before then
			stopCountdown(session)
			broadcast(session)
		end
	elseif op == "ready" and type(arg) == "boolean" then
		if not arg then
			mySide.ready = false
			stopCountdown(session)
			broadcast(session)
			return
		end
		if session.b == nil or mySide.ready then
			return
		end
		local dataA, dataB = DataService.get(session.a), DataService.get(session.b)
		if dataA == nil or dataB == nil then
			return
		end
		local eval = Trade.evaluate(session.sideA, session.sideB, dataA.money, dataB.money)
		if not eval.ok then
			broadcast(session)
			return
		end
		mySide.ready = true
		if session.sideA.ready and session.sideB.ready then
			startCountdown(session)
		else
			broadcast(session)
		end
	end
end

local function attachTablePrompt(instance: Instance)
	local part = partOf(instance)
	if part == nil or tableParts[part] then
		return
	end
	tableParts[part] = true
	part.Destroying:Connect(function()
		tableParts[part] = nil
	end)
	if part:FindFirstChild("TradeTablePrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TradeTablePrompt"
	prompt.AutoLocalize = false
	prompt.ActionText = ""
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = Config.interactRange
	prompt.Parent = part
end

local function attachKeeperPrompt(instance: Instance)
	local part = partOf(instance)
	if part == nil or part:FindFirstChild("TavernKeeperPrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TavernKeeperPrompt"
	prompt.AutoLocalize = false
	prompt.ActionText = ""
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = Config.interactRange
	prompt.Triggered:Connect(function(player: Player)
		if near(player, part) then
			Net.event("Notice"):FireClient(player, { key = "trade.keeper.info" })
		end
	end)
	prompt.Parent = part
end

local function scan(instance: Instance)
	local npcId = instance:GetAttribute("NpcId")
	if npcId == Config.tableNpcId then
		attachTablePrompt(instance)
	elseif npcId == Config.keeperNpcId then
		attachKeeperPrompt(instance)
	end
end

function TradeService:Init()
	Net.event("TradeState")
end

function TradeService:Start()
	for _, instance in CollectionService:GetTagged(Config.tableTag) do
		attachTablePrompt(instance)
	end
	CollectionService:GetInstanceAddedSignal(Config.tableTag):Connect(attachTablePrompt)
	for _, desc in workspace:GetDescendants() do
		scan(desc)
	end
	workspace.DescendantAdded:Connect(scan)

	Net.on("TradeJoin", handleJoin)
	Net.on("TradeAction", handleAction)

	Players.PlayerRemoving:Connect(function(player: Player)
		local session = byPlayer[player]
		if session then
			cancelSession(session, "trade.notice.cancelled")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, session in byTable do
				if not near(session.a, session.tablePart) or (session.b and not near(session.b, session.tablePart)) then
					cancelSession(session, "trade.notice.cancelled")
				end
			end
		end
	end)
end

return TradeService

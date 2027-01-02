--!strict
-- Giao dịch ở Quán rượu phía server (GĐ4.6, D-015, D-062, D-065, D-070 K2, CX-022).
-- Chỉ chạy ở place căn cứ ("base"). Kiểm cờ PolicyService, chênh lệch ≤ 30%, phí 5% chia đôi, đếm ngược 5 giây.
-- Ghế (D-181, docs/demos/GD4-ghe-giao-dich.md):
--   * Mỗi bàn có hai ghế đối diện (Config/Trade.tables). Bấm F ở ghế trống thì ngồi xuống (Seat vô hình của Roblox giữ
--     người đứng yên và chạy tư thế ngồi), thuộc tính Seated báo cho các hệ khác.
--   * Hai ghế đều có người thì mở phiên cho cả hai; một người rời ghế (đứng dậy, Hủy, chết, thoát, chuyển place) thì
--     đóng phiên, trả đồ cả hai bên, người còn lại ngồi chờ tiếp. Giao dịch xong thì mở phiên trống mới.
--   * Mỗi lần từ chối đều báo lý do cho người bấm.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Trade)
local Fsm = require(ReplicatedStorage.Shared.Core.Fsm)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local NpcTalk = require(ReplicatedStorage.Shared.Systems.NpcTalk)
local Trade = require(ReplicatedStorage.Shared.Systems.Trade)
local TradeSeats = require(ReplicatedStorage.Shared.Systems.TradeSeats)

local ActionService = require(script.Parent.Parent.Core.ActionService)
local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local Relocate = require(script.Parent.Parent.Core.Relocate)
local StandUp = require(script.Parent.Parent.Core.StandUp)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

type Session = {
	table: number,
	a: Player,
	b: Player,
	sideA: Trade.Side,
	sideB: Trade.Side,
	countdownEnds: number?,
	token: number,
	phase: string, -- giai đoạn của phiên, theo bảng mũi tên Trade.phases
}

-- Một người đang ngồi. `back`: chỗ đứng trước khi ngồi, đứng dậy thì về đó.
type Sitter = {
	table: number,
	seat: Seat,
	character: Model,
	back: CFrame,
	since: number,
}

local TradeService = { Places = { "base" } }

local SIT_GRACE = 1 -- giây chờ Seat nhận người sau khi gọi Sit
local LEFT_RANGE = 6 -- đứng dậy mà đã ở xa ghế hơn chừng này (bị đưa đi chỗ khác) thì không kéo về

local seats = TradeSeats.new(#Config.tables)
local built = false
local placeOf: { [Seat]: TradeSeats.Place } = {}
local sitting: { [Player]: Sitter } = {}
local sessions: { [number]: Session } = {}

local function partOf(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	elseif instance:IsA("Model") then
		return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function near(player: Player, part: BasePart, range: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") or not part:IsDescendantOf(workspace) then
		return false
	end
	return (root.Position - part.Position).Magnitude <= range + Config.interactSlack + part.Size.Magnitude / 2
		and not DataService.isTraveling(player)
end

local function notice(player: Player, key: string, args: { [string]: any }?)
	if player.Parent == Players then
		Net.event("Notice"):FireClient(player, { key = key, args = args })
	end
end

-- Cờ Roblox IsPaidItemTradingAllowed (D-065) của từng người, hỏi sẵn lúc vào game: lần hỏi đầu có thể mất vài giây, chờ
-- lúc đã bấm ngồi thì người chơi tưởng bấm hỏng. nil là chưa có câu trả lời (đang hỏi, hoặc Roblox báo lỗi).
local tradeAllowed: { [Player]: boolean } = {}
local asking: { [Player]: boolean } = {}

local function askPolicy(player: Player)
	if asking[player] or tradeAllowed[player] ~= nil then
		return
	end
	asking[player] = true
	task.spawn(function()
		local ok, info = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(player)
		end)
		asking[player] = nil
		if ok and type(info) == "table" and player.Parent == Players then
			tradeAllowed[player] = info.IsPaidItemTradingAllowed == true
		end
	end)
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
	local otherData = DataService.get(otherPlayer)
	local myMoney = if myData then myData.money else 0
	local otherMoney = if otherData then otherData.money else 0
	local eval = Trade.evaluate(mySide, otherSide, myMoney, otherMoney)
	local countdown = if session.countdownEnds then math.max(0, math.ceil(session.countdownEnds - os.clock())) else nil

	Net.event("TradeState"):FireClient(viewer, {
		myName = viewer.DisplayName,
		partnerName = otherPlayer.DisplayName,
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
		canAccept = eval.ok,
		reason = eval.reason,
		countdown = countdown,
		bag = bagTradeables(viewer),
	})
end

local function broadcast(session: Session)
	sendTo(session, session.a)
	sendTo(session, session.b)
end

local function restoreSide(player: Player, side: Trade.Side)
	if #side.items == 0 then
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

-- Đổi giai đoạn của phiên theo bảng mũi tên (Shared/Systems/Trade.phases), rồi phát `StateChanged`.
local function setPhase(session: Session, to: string): boolean
	local change, reason = Fsm.change(Trade.phases, session.phase, to, os.clock())
	if change == nil then
		Log.warn(`TradeService: {reason}`)
		return false
	end
	session.phase = to
	Events.emit(
		"StateChanged",
		{ machine = change.machine, subject = session.table, from = change.from, to = change.to, at = change.at }
	)
	return true
end

-- Đóng phiên và trả đồ cho cả hai bên. Không đụng tới việc ngồi.
local function closeSession(session: Session)
	session.token += 1
	session.countdownEnds = nil
	if session.phase ~= "done" and session.phase ~= "closed" then
		setPhase(session, "closed")
	end
	if sessions[session.table] == session then
		sessions[session.table] = nil
	end
	restoreSide(session.a, session.sideA)
	restoreSide(session.b, session.sideB)
end

-- Khay mới của một người, gắn vào hồ sơ để rớt mạng vẫn trả được. Lần trước trả đồ chưa xong thì đồ vẫn nằm trong
-- khay của hồ sơ: dùng lại đúng khay đó, không bao giờ ghi đè.
local function sideFor(player: Player): Trade.Side?
	local data = DataService.get(player)
	if data == nil then
		return nil
	end
	local side = Trade.newSide()
	local left = data.pendingTrade
	if left and #left > 0 then
		side.items = left
	else
		DataService.update(player, "trade_pending", function(profile)
			profile.pendingTrade = side.items
		end)
	end
	return side
end

-- Hai ghế của bàn đều có người thì mở phiên trống.
local function openSession(tableIndex: number)
	if sessions[tableIndex] then
		return
	end
	local idA, idB = TradeSeats.pair(seats, tableIndex)
	local a = if idA then Players:GetPlayerByUserId(idA) else nil
	local b = if idB then Players:GetPlayerByUserId(idB) else nil
	if a == nil or b == nil then
		return
	end
	local sideA, sideB = sideFor(a), sideFor(b)
	if sideA == nil or sideB == nil then
		return -- hồ sơ vừa đóng: vòng kiểm sẽ cho người đó rời ghế
	end
	ContainerService.close(a)
	ContainerService.close(b)
	local session: Session = {
		table = tableIndex,
		a = a,
		b = b,
		sideA = sideA,
		sideB = sideB,
		countdownEnds = nil,
		token = 0,
		phase = Trade.phases.initial,
	}
	sessions[tableIndex] = session
	broadcast(session)
end

-- Ghế cho máy người chơi biết ai đang ngồi (chữ nhắc bấm).
local function markSeat(seat: Seat, player: Player?)
	seat:SetAttribute("SitterId", if player then player.UserId else nil)
	seat:SetAttribute("SitterName", if player then player.DisplayName else nil)
end

-- Rời ghế, vì bất cứ lý do gì.
local function leave(player: Player)
	local sitter = sitting[player]
	if sitter == nil then
		return
	end
	sitting[player] = nil
	TradeSeats.leave(seats, player.UserId)
	markSeat(sitter.seat, nil)

	local session = sessions[sitter.table]
	if session then
		local partner = if session.a == player then session.b else session.a
		local hadItems = #session.sideA.items + #session.sideB.items > 0
		closeSession(session)
		if player.Parent == Players then
			Net.event("TradeState"):FireClient(player, nil)
			if hadItems then
				notice(player, "trade.notice.cancelled")
			end
		end
		if partner.Parent == Players then
			Net.event("TradeState"):FireClient(partner, nil)
			notice(
				partner,
				if hadItems then "trade.notice.partner_left_items" else "trade.notice.partner_left",
				{ name = player.DisplayName }
			)
		end
	end

	local character = sitter.character
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid and sitter.seat.Occupant == humanoid then
		local weld = sitter.seat:FindFirstChild("SeatWeld")
		if weld then
			weld:Destroy()
		end
		humanoid.Sit = false
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if
		humanoid
		and humanoid.Health > 0
		and root
		and root:IsA("BasePart")
		and (root.Position - sitter.seat.Position).Magnitude <= LEFT_RANGE
	then
		StandUp.at(character, humanoid, root, sitter.back, Attributes.Seated)
	else
		character:SetAttribute(Attributes.Seated, nil)
	end
end

local function completeSession(session: Session, token: number)
	local pA = session.a
	local pB = session.b
	local allowedA = tradeAllowed[pA] == true
	local allowedB = tradeAllowed[pB] == true
	if session.token ~= token or sessions[session.table] ~= session then
		return
	end
	if not allowedA or not allowedB then
		for _, entry in { { player = pA, ok = allowedA }, { player = pB, ok = allowedB } } do
			if not entry.ok then
				notice(entry.player, "trade.notice.blocked")
				leave(entry.player)
			end
		end
		return
	end
	-- Không chốt được mà cả hai vẫn ngồi: trả đồ, mở lại bảng trống.
	local function restart()
		closeSession(session)
		notice(pA, "trade.notice.cancelled")
		notice(pB, "trade.notice.cancelled")
		openSession(session.table)
	end
	if not session.sideA.ready or not session.sideB.ready then
		restart()
		return
	end
	local dataA, invA = DataService.get(pA), InventoryService.get(pA)
	local dataB, invB = DataService.get(pB), InventoryService.get(pB)
	if pA.Parent ~= Players or DataService.isTraveling(pA) or dataA == nil or invA == nil then
		leave(pA)
		return
	elseif pB.Parent ~= Players or DataService.isTraveling(pB) or dataB == nil or invB == nil then
		leave(pB)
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
		restart()
		return
	end
	InventoryService.changed(pA)
	InventoryService.changed(pB)
	setPhase(session, "done")
	closeSession(session) -- khay đã rỗng, chỉ để đóng phiên
	notice(pA, "trade.notice.done")
	notice(pB, "trade.notice.done")
	openSession(session.table)
end

local function startCountdown(session: Session)
	if not setPhase(session, "countdown") then
		return
	end
	session.token += 1
	local token = session.token
	session.countdownEnds = os.clock() + Config.countdownSeconds
	broadcast(session)
	task.spawn(function()
		while true do
			task.wait(1)
			if session.token ~= token or sessions[session.table] ~= session then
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
		setPhase(session, "editing")
	end
end

local function aliveParts(character: Model?): (Humanoid?, BasePart?)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return humanoid, root
	end
	return nil, nil
end

-- Lý do chưa ngồi được; nil là ngồi được.
local function refusal(player: Player, seat: Seat): string?
	local character = player.Character
	if sitting[player] then
		return "trade.notice.seated"
	elseif
		character == nil
		or aliveParts(character) == nil
		or DataService.isTraveling(player)
		or character:GetAttribute(Attributes.Downed) == true
		or character:GetAttribute(Attributes.Resting) == true
		or character:GetAttribute(Attributes.Seated) == true -- đang đứng dậy dở
	then
		return "interact.notice.unavailable"
	elseif not near(player, seat, Config.seatRange) then
		return "interact.notice.far"
	elseif DataService.get(player) == nil or InventoryService.get(player) == nil then
		return "interact.notice.loading"
	end
	local place = placeOf[seat]
	if TradeSeats.who(seats, place.table, place.seat) then
		return "trade.notice.taken"
	end
	return nil
end

local function handleSit(player: Player, target: any)
	if typeof(target) ~= "Instance" or not target:IsA("Seat") or placeOf[target] == nil then
		return
	end
	local seat: Seat = target
	local reason = refusal(player, seat)
	if reason == nil then
		if tradeAllowed[player] == nil then
			askPolicy(player)
			reason = "interact.notice.loading"
		elseif not tradeAllowed[player] then
			reason = "trade.notice.blocked"
		end
	end
	if reason then
		notice(player, reason)
		return
	end
	local character = player.Character :: Model
	local humanoid, root = aliveParts(character)
	local place = placeOf[seat]
	if humanoid == nil or root == nil or not TradeSeats.sit(seats, player.UserId, place.table, place.seat) then
		return
	end
	ActionService.cancel(player)
	ContainerService.close(player)
	sitting[player] = {
		table = place.table,
		seat = seat,
		character = character,
		back = root.CFrame,
		since = os.clock(),
	}
	markSeat(seat, player)
	character:SetAttribute(Attributes.Seated, true)
	Relocate.mark(character) -- ngồi vào ghế là server dời nhân vật
	seat:Sit(humanoid)
	openSession(place.table)
end

-- Người này còn ngồi hợp lệ không (vòng kiểm nửa giây và lúc Seat báo đổi người).
local function stillSeated(player: Player, sitter: Sitter): boolean
	local humanoid = aliveParts(sitter.character)
	if
		humanoid == nil
		or player.Character ~= sitter.character
		or DataService.isTraveling(player)
		or DataService.get(player) == nil
	then
		return false
	end
	return sitter.seat.Occupant == humanoid or os.clock() - sitter.since < SIT_GRACE
end

local function handleAction(player: Player, op: any, arg: any)
	local sitter = sitting[player]
	local session = if sitter then sessions[sitter.table] else nil
	if session == nil or type(op) ~= "string" then
		return
	end
	if op == "cancel" then
		leave(player)
		return
	end

	local isA = player == session.a
	local mySide = if isA then session.sideA else session.sideB
	local otherSide = if isA then session.sideB else session.sideA
	local data = DataService.get(player)
	local inv = InventoryService.get(player)
	if data == nil or inv == nil then
		leave(player)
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
		if mySide.ready then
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

-- Đặt Seat vô hình lên 12 ghế có sẵn trong map, tính từ mốc bàn trao đổi. Chỉ làm một lần.
local function buildSeats(marker: BasePart)
	if built then
		return
	end
	built = true
	local folder = Instance.new("Folder")
	folder.Name = "TradeSeats"
	for index, row in Config.tables do
		for number, at in row do
			local across = row[3 - number]
			local position = marker.Position + Vector3.new(at.x, Config.seatY, at.z)
			local face = marker.Position + Vector3.new(across.x, Config.seatY, across.z)
			local seat = Instance.new("Seat")
			seat.Name = `Seat_{index}_{number}`
			seat.Anchored = true
			seat.Transparency = 1
			seat.CanCollide = false
			seat.CanQuery = false
			seat.CanTouch = false -- chạm vào không tự ngồi, chỉ ngồi khi server gọi Sit
			seat.CastShadow = false
			seat.Size = Vector3.new(Config.seatSize.x, Config.seatSize.y, Config.seatSize.z)
			seat.CFrame = CFrame.lookAt(position, face)
			seat:SetAttribute("TradeTable", index)
			seat:SetAttribute("TradeSeat", number)
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "TradeSeatPrompt"
			prompt.AutoLocalize = false
			prompt.ActionText = ""
			prompt.ObjectText = ""
			prompt.KeyboardKeyCode = Enum.KeyCode.F
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			prompt.MaxActivationDistance = Config.seatRange
			prompt.Parent = seat
			placeOf[seat] = { table = index, seat = number }
			-- Mối hàn mất (chết, nhân vật bị xóa...) là đã rời ghế.
			seat:GetPropertyChangedSignal("Occupant"):Connect(function()
				for player, sitter in sitting do
					if sitter.seat == seat and not stillSeated(player, sitter) then
						leave(player)
						return
					end
				end
			end)
			CollectionService:AddTag(seat, Config.seatTag)
			seat.Parent = folder
		end
	end
	folder.Parent = workspace
	Log.info(`quán rượu: đặt {#Config.tables} bàn giao dịch`)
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
	local range = NpcTalk.range(part:GetAttribute("TalkRange"), Config.interactRange)
	prompt.MaxActivationDistance = range
	prompt.Triggered:Connect(function(player: Player)
		if near(player, part, range) then
			Net.event("Notice"):FireClient(player, { key = "trade.keeper.info" })
		end
	end)
	prompt.Parent = part
end

local function scan(instance: Instance)
	local npcId = instance:GetAttribute("NpcId")
	if npcId == Config.tableNpcId then
		local part = partOf(instance)
		if part then
			buildSeats(part)
		end
	elseif npcId == Config.keeperNpcId then
		attachKeeperPrompt(instance)
	end
end

function TradeService:Init()
	Net.event("TradeState")
end

function TradeService:Start()
	for _, desc in workspace:GetDescendants() do
		scan(desc)
	end
	workspace.DescendantAdded:Connect(scan)

	Net.on("TradeSit", handleSit)
	Net.on("TradeStand", leave)
	Net.on("TradeAction", handleAction)

	Players.PlayerAdded:Connect(askPolicy)
	for _, player in Players:GetPlayers() do
		askPolicy(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		leave(player)
		tradeAllowed[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			local gone: { Player } = {}
			for player, sitter in sitting do
				if not stillSeated(player, sitter) then
					table.insert(gone, player)
				end
			end
			for _, player in gone do
				leave(player)
			end
		end
	end)
end

return TradeService

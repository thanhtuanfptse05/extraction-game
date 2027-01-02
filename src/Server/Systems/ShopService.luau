--!strict
-- Base-only shop. The client sends selections, never prices, totals or stacks.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Shared
local HttpService = game:GetService("HttpService")
local Shop = require(Shared.Systems.Shop)
local Net = require(Shared.Util.Net)
local Grid = require(Shared.Core.Grid)
local Inventory = require(Shared.Core.Inventory)
local Config = require(Shared.Config.Inventory)
local NpcTalk = require(Shared.Systems.NpcTalk)
local Items = require(Shared.Data.Items)
local Travel = require(Shared.Core.Travel)
local Places = require(Shared.Config.Places)
local Quests = require(Shared.Systems.Quests)
local Types = require(Shared.Contracts.Types)
local Data = require(script.Parent.Parent.Core.DataService)
local Bags = require(script.Parent.Parent.Core.InventoryService)
local Events = require(script.Parent.Parent.Core.Events)
local Transactions = require(script.Parent.Parent.Core.TransactionService)
local Service = { Places = { "base" } }
local stalls =
	{ buyer = true, weapons = true, materials = true, medic_trader = true, supplies = true, gear = true, misc = true }
type Session = { part: BasePart, id: string, token: string, cart: { Shop.Line }, quoted: number }
local sessions: { [Player]: Session } = {}
local function near(player: Player, part: BasePart): boolean
	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char.PrimaryPart
	return root ~= nil
		and humanoid ~= nil
		and humanoid.Health > 0
		and part:IsDescendantOf(workspace)
		and (root.Position - part.Position).Magnitude <= NpcTalk.reach(
			part:GetAttribute("TalkRange"),
			Config.closeRange
		)
		and not Data.isTraveling(player)
end
local function level(player: Player, id: string): number
	local data = Data.get(player)
	local standing = if data then Quests.standing(data, id) else 1
	-- Cho phép thuộc tính Dev ghi đè cao hơn khi test trong Studio.
	local attr = player:GetAttribute("ShopLevel_" .. id)
	if game:GetService("RunService"):IsStudio() and (attr == 2 or attr == 3) and attr > standing then
		return attr :: number
	end
	return standing
end
local function send(player: Player, s: Session, message: string?)
	local data = Data.get(player)
	local inv = Bags.get(player)
	if not data or not inv then
		return
	end
	-- Dòng gửi cho client: quầy thu mua gửi món thật trong balo, quầy bán gửi { id, count }.
	local rows: { { stack: any, price: number, canStage: boolean?, locked: boolean? } } = {}
	local tray: { any } = {}
	local total = 0
	local rank = level(player, s.id)
	local capacity = Inventory.cellCount(inv, Items.byId, Config.baseCells)
	if s.id == "buyer" then
		for index = 1, capacity do
			local stack = inv.cells[index]
			if stack then
				table.insert(rows, { stack = stack, price = Shop.offer(stack), canStage = Shop.canStage(stack) })
			end
		end
		for _, stack in (data.pendingSale or {}) :: { Types.Stack } do
			table.insert(tray, stack)
		end
		total = Shop.saleTotal(tray)
	else
		for _, def in Items.list do
			if Shop.vendor(def) == s.id and Shop.price(def) > 0 then
				table.insert(rows, {
					stack = { id = def.id, count = 1 },
					price = Shop.price(def),
					locked = Shop.required(def.id) > rank,
				})
			end
		end
		total = Shop.cartTotal(s.cart)
		for _, line in s.cart do
			table.insert(tray, { id = line.id, count = line.count })
		end
	end
	s.quoted = total
	s.token = HttpService:GenerateGUID(false)
	Net.event("ShopView"):FireClient(player, {
		id = s.id,
		token = s.token,
		money = data.money,
		rows = rows,
		tray = tray,
		total = total,
		level = rank,
		capacity = capacity,
		used = Grid.used(inv.cells, Items.byId, capacity),
		message = message,
	})
end
local function close(player: Player)
	local s = sessions[player]
	if not s then
		return
	end
	sessions[player] = nil
	local data = Data.get(player)
	local inv = Bags.get(player)
	local pending = data and data.pendingSale
	if data and inv and pending and #pending > 0 then
		local done = Transactions.run(player, "shop_cancel", {
			Transactions.body(player, inv),
			Transactions.stacks("pendingSale", pending),
			Transactions.stacks("mailbox", data.mailbox),
		}, function()
			Shop.restore(inv, pending, data.mailbox)
			return true, nil
		end)
		if done then
			Bags.changed(player)
		end
	end
	if player.Parent then
		Net.event("ShopView"):FireClient(player, nil)
	end
end
local function action(player: Player, token: any, op: any, arg: any, count: any)
	local s = sessions[player]
	if not s then
		return
	end
	if not near(player, s.part) then
		close(player)
		return
	end
	if op == "close" then
		close(player)
		return
	end
	if token ~= s.token then
		send(player, s, nil)
		return
	end
	local data = Data.get(player)
	local inv = Bags.get(player)
	if not data or not inv then
		close(player)
		return
	end
	local pending = data.pendingSale or {}
	Data.update(player, "shop_pending", function(profile)
		profile.pendingSale = pending
	end)
	local selling = s.id == "buyer"
	local message = "changed"
	if not selling and op == "add" then
		if #s.cart >= Config.shopLines then
			send(player, s, "full")
			return
		end
		local def = if type(arg) == "string" then Items.byId[arg] else nil
		if
			def
			and Shop.vendor(def) == s.id
			and Shop.required(def.id) <= level(player, s.id)
			and Net.isInt(count, 1, def.stack)
			and Shop.price(def) > 0
		then
			table.insert(s.cart, { id = arg, count = count, price = Shop.price(def) })
			send(player, s, nil)
			return
		end
	elseif not selling and op == "remove" and Net.isInt(arg, 1, #s.cart) then
		table.remove(s.cart, arg)
		send(player, s, nil)
		return
	elseif op == "confirm" or (selling and (op == "add" or op == "remove" or op == "unload")) then
		local done = Transactions.run(player, "shop_" .. op, {
			Transactions.body(player, inv),
			Transactions.stacks("pendingSale", pending),
			Transactions.stacks("mailbox", data.mailbox),
		}, function(tx)
			if op == "unload" then
				for _, gun in inv.cells do
					if gun.uid == arg and gun.magAmmo and gun.mag and gun.mag > 0 then
						local rounds =
							Inventory.returnRounds(inv, Items.byId, Config.baseCells, gun.magAmmo, gun.mag, gun.magLock)
						if rounds ~= gun.mag then
							message = "full"
							return false, "full"
						end
						tx:create(gun.magAmmo, rounds, "unload")
						gun.mag = 0
						gun.magAmmo = nil
						gun.magLock = nil
						return true, nil
					end
				end
				return false, "changed"
			elseif op == "add" then
				if #pending >= Config.shopLines then
					message = "full"
					return false, "full"
				end
				for index, stack in inv.cells do
					if stack.uid == arg and Shop.canStage(stack) then
						inv.cells[index] = nil
						table.insert(pending, stack)
						return true, nil
					end
				end
				return false, "changed"
			elseif op == "remove" then
				if not Net.isInt(arg, 1, #pending) then
					return false, "changed"
				end
				Shop.restore(inv, pending, data.mailbox, arg)
				return true, nil
			end
			local ok, why
			if selling then
				ok, why = Shop.sell(tx, data, pending, s.quoted)
			else
				ok, why = Shop.checkout(tx, inv, data, s.id, level(player, s.id), s.cart)
			end
			message = why or "changed"
			return ok, why
		end, data)
		if done then
			if op == "confirm" then
				table.clear(s.cart)
				-- Nhiệm vụ tự ghi việc này (QuestService nghe bước "BaseAction").
				Events.step("BaseAction", { player = player, action = if selling then "sell_item" else "buy_item" })
			end
			Bags.changed(player)
			send(player, s, if op == "confirm" then "success" else nil)
			return
		end
	end
	send(player, s, message)
end
function Service:Init()
	Net.event("ShopView")
end
function Service:Start()
	if not Travel.isDev(Places, game.PlaceId, game:GetService("RunService"):IsStudio()) then
		return
	end
	Net.on("ShopAction", action)
	for _, part in workspace:GetDescendants() do
		local id = part:GetAttribute("NpcId")
		if part:IsA("BasePart") and stalls[id] then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "ShopPrompt"
			prompt.AutoLocalize = false
			prompt.ActionText = ""
			prompt.ObjectText = ""
			prompt.KeyboardKeyCode = Enum.KeyCode.F
			prompt.RequiresLineOfSight = false
			prompt.MaxActivationDistance = NpcTalk.range(part:GetAttribute("TalkRange"), Config.interactRange)
			prompt.Triggered:Connect(function(player)
				if sessions[player] then
					return
				end
				if not near(player, part) then
					Net.event("Notice"):FireClient(player, { key = "interact.notice.unavailable" })
					return
				end
				if not Data.get(player) or not Bags.get(player) then
					Net.event("Notice"):FireClient(player, { key = "interact.notice.loading" })
					return
				end
				local s: Session = { part = part, id = id, token = "", cart = {}, quoted = 0 }
				sessions[player] = s
				send(player, s, nil)
			end)
			prompt.Parent = part
		end
	end
	Players.PlayerRemoving:Connect(close)
	task.spawn(function()
		while true do
			task.wait(0.4)
			for player, s in sessions do
				if not near(player, s.part) then
					close(player)
				end
			end
		end
	end)
end
return Service

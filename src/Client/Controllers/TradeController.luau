--!strict
-- Điều phối Giao dịch ở Quán rượu phía client (GĐ4.6, CX-022), chỉ chạy ở place căn cứ.
-- Ghế (D-181): nhắc bấm ở ghế trống ("Ngồi xuống", "Ngồi đối diện {tên}"), dòng chờ và phím F để đứng dậy khi ngồi một
-- mình. Bảng mở, đóng theo TradeState của server.

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Trade)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local SeatChip = require(script.Parent.Parent.UI.SeatChip)
local SeatState = require(script.Parent.Parent.UI.SeatState)
local Toast = require(script.Parent.Parent.UI.Toast)
local TradeScreen = require(script.Parent.Parent.UI.TradeScreen)
local UIState = require(script.Parent.Parent.UI.UIState)

local TradeController = { Places = { "base" } }

local SEAT_PROMPT = "TradeSeatPrompt"
local STAND_ACTION = "TradeStandKey"
local STAND_PRIORITY = Enum.ContextActionPriority.High.Value + 10 -- trên phím nhặt đồ, như giường và thang máy
local KEEPER_PROMPT = "TavernKeeperPrompt"

local player = Players.LocalPlayer :: Player
local screen: TradeScreen.Screen
local chip: SeatChip.Chip
local prompts: { [ProximityPrompt]: boolean } = {}

-- Tên người đang ngồi ghế đối diện; nil là ghế đó trống.
local function across(seat: Instance): string?
	for _, other in CollectionService:GetTagged(Config.seatTag) do
		if other ~= seat and other:GetAttribute("TradeTable") == seat:GetAttribute("TradeTable") then
			local name = other:GetAttribute("SitterName")
			return if type(name) == "string" then name else nil
		end
	end
	return nil
end

local function labelPrompt(prompt: ProximityPrompt)
	prompt.AutoLocalize = false
	if prompt.Name == SEAT_PROMPT then
		local seat = prompt.Parent
		if seat == nil then
			return
		end
		local name = across(seat)
		prompt.ActionText = if name
			then Text.get("trade.seat.sit_with", { name = name })
			else Text.get("trade.seat.sit")
		prompt.Enabled = not SeatState.isSeated() and seat:GetAttribute("SitterId") == nil
	elseif prompt.Name == KEEPER_PROMPT then
		prompt.ActionText = Text.get("trade.prompt.keeper")
		prompt.ObjectText = Text.get("npc.tavern_keeper")
		prompt.Enabled = not SeatState.isSeated()
	end
end

local function labelAll()
	for prompt in prompts do
		if prompt.Parent then
			labelPrompt(prompt)
		else
			prompts[prompt] = nil
		end
	end
end

-- Dòng chờ và phím đứng dậy: chỉ khi đang ngồi mà bảng chưa mở. Đang mở màn khác thì F thuộc về màn đó.
local standBound = false
local function refreshSeat()
	local waiting = SeatState.isSeated() and not screen.isOpen() and not UIState.anyOpen()
	chip.setVisible(waiting)
	if waiting == standBound then
		return
	end
	standBound = waiting
	if waiting then
		ContextActionService:BindActionAtPriority(
			STAND_ACTION,
			function(_: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
				if state == Enum.UserInputState.Begin then
					SeatState.stand()
				end
				return Enum.ContextActionResult.Sink
			end,
			false,
			STAND_PRIORITY,
			Enum.KeyCode.F
		)
	else
		ContextActionService:UnbindAction(STAND_ACTION)
	end
end

local function close()
	screen.hide()
	UIState.set("trade", false)
	labelAll()
	refreshSeat()
end

local function watchCharacter(character: Model)
	local function refresh()
		SeatState.set(character:GetAttribute(Attributes.Seated) == true)
		labelAll()
		refreshSeat()
	end
	character:GetAttributeChangedSignal(Attributes.Seated):Connect(refresh)
	refresh()
end

function TradeController:Start()
	chip = SeatChip()
	SeatState.handle(function()
		Net.event("TradeStand"):FireServer()
	end)
	screen = TradeScreen.create({
		addItem = function(uid: string)
			Net.event("TradeAction"):FireServer("add", uid)
		end,
		removeItem = function(index: number)
			Net.event("TradeAction"):FireServer("remove", index)
		end,
		setCash = function(amount: number)
			Net.event("TradeAction"):FireServer("cash", amount)
		end,
		setReady = function(ready: boolean)
			Net.event("TradeAction"):FireServer("ready", ready)
		end,
		cancel = function()
			Net.event("TradeAction"):FireServer("cancel")
			close()
		end,
	})

	Net.event("TradeState").OnClientEvent:Connect(function(view: any)
		if type(view) ~= "table" then
			close()
			return
		end
		if not screen.isOpen() then
			UIState.takeOver()
		end
		screen.show(view)
		UIState.set("trade", true)
		labelAll()
		refreshSeat()
	end)

	local function track(desc: Instance)
		if
			desc:IsA("ProximityPrompt")
			and (desc.Name == SEAT_PROMPT or desc.Name == KEEPER_PROMPT)
			and prompts[desc] == nil
		then
			prompts[desc] = true
			labelPrompt(desc)
			desc.Destroying:Connect(function()
				prompts[desc] = nil
			end)
		end
	end
	for _, desc in workspace:GetDescendants() do
		track(desc)
	end
	workspace.DescendantAdded:Connect(track)
	-- Ai ngồi, ai đứng dậy thì đổi chữ nhắc của cả hai ghế cùng bàn.
	local function watchSeat(seat: Instance)
		seat:GetAttributeChangedSignal("SitterId"):Connect(labelAll)
		seat:GetAttributeChangedSignal("SitterName"):Connect(labelAll)
		labelAll()
	end
	for _, seat in CollectionService:GetTagged(Config.seatTag) do
		watchSeat(seat)
	end
	CollectionService:GetInstanceAddedSignal(Config.seatTag):Connect(watchSeat)
	UIState.onChanged(refreshSeat)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		watchCharacter(player.Character)
	end

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who ~= player or prompt.Name ~= SEAT_PROMPT or not prompt.Parent then
			return
		end
		if UIState.anyOpen() then
			Toast.show("interact.notice.screen_open")
			return
		end
		Net.event("TradeSit"):FireServer(prompt.Parent)
	end)

	Text.onLanguageChanged(function()
		labelAll()
		screen.refresh()
	end)

	GuiService.MenuOpened:Connect(function()
		if screen.isOpen() then
			Net.event("TradeAction"):FireServer("cancel")
			close()
		end
	end)
end

return TradeController

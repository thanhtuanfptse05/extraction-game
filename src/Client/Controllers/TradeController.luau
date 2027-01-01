--!strict
-- Điều phối Giao dịch ở Quán rượu phía client (GĐ4.6, CX-022), chỉ chạy ở place căn cứ.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local TradeScreen = require(script.Parent.Parent.UI.TradeScreen)
local UIState = require(script.Parent.Parent.UI.UIState)

local TradeController = { Places = { "base" } }

local TABLE_PROMPT = "TradeTablePrompt"
local KEEPER_PROMPT = "TavernKeeperPrompt"

local player = Players.LocalPlayer :: Player
local screen: TradeScreen.Screen
local prompts: { [ProximityPrompt]: boolean } = {}

local function labelPrompt(prompt: ProximityPrompt)
	prompt.AutoLocalize = false
	if prompt.Name == TABLE_PROMPT then
		prompt.ActionText = Text.get("trade.prompt.table")
		prompt.ObjectText = Text.get("npc.trade_table")
		prompt.Enabled = not screen.isOpen()
	elseif prompt.Name == KEEPER_PROMPT then
		prompt.ActionText = Text.get("trade.prompt.keeper")
		prompt.ObjectText = Text.get("npc.tavern_keeper")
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

local function close()
	screen.hide()
	UIState.set("trade", false)
	labelAll()
end

function TradeController:Start()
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
		screen.show(view)
		UIState.set("trade", true)
		labelAll()
	end)

	local function track(desc: Instance)
		if
			desc:IsA("ProximityPrompt")
			and (desc.Name == TABLE_PROMPT or desc.Name == KEEPER_PROMPT)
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

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who == player and prompt.Name == TABLE_PROMPT and prompt.Parent then
			Net.event("TradeJoin"):FireServer(prompt.Parent)
		end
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

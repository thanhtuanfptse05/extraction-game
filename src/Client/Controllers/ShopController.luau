--!strict
-- ShopView is the authoritative snapshot, including the tray and wallet.

local GuiService = game:GetService("GuiService")
local Prompts = game:GetService("ProximityPromptService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Net = require(Shared.Util.Net)
local Text = require(Shared.Util.Text)
local Screen = require(script.Parent.Parent.UI.ShopScreen)
local UIState = require(script.Parent.Parent.UI.UIState)
local Controller = { Places = { "base" } }
function Controller:Start()
	local current: any = nil
	local awaiting = false
	local function request(op: string, arg: any?, count: number?)
		if not current or awaiting then
			return
		end
		awaiting = true
		local sent = current
		task.delay(2, function()
			if current == sent then
				awaiting = false
			end
		end)
		Net.event("ShopAction"):FireServer(current.token, op, arg, count)
	end
	local screen = Screen.create(request)
	local function close()
		if current then
			Net.event("ShopAction"):FireServer(current.token, "close")
			current = nil
			screen.hide()
			UIState.set("shop", false)
		end
	end
	screen.onClose(close)
	GuiService.MenuOpened:Connect(close)
	Prompts.PromptShown:Connect(function(prompt)
		if prompt.Name == "ShopPrompt" and prompt.Parent then
			prompt.ActionText = Text.get("shop.browse")
			prompt.ObjectText = Text.get(`shop.{prompt.Parent:GetAttribute("NpcId")}`)
		end
	end)
	Net.event("ShopView").OnClientEvent:Connect(function(view)
		awaiting = false
		current = view
		UIState.set("shop", view ~= nil)
		if not view then
			screen.hide()
			return
		end
		if UIState.anyOpenExcept({ "shop" }) then
			close()
			return
		end
		screen.show(view)
	end)
	Text.onLanguageChanged(function()
		if current then
			screen.show(current)
		end
	end)
end
return Controller

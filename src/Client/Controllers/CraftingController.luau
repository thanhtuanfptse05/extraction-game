--!strict
local Players = game:GetService("Players")
local Gui = game:GetService("GuiService")
local Prompts = game:GetService("ProximityPromptService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Net = require(Shared.Util.Net)
local Text = require(Shared.Util.Text)
local Places = require(Shared.Config.Places)
local Travel = require(Shared.Core.Travel)
local CraftConfig = require(Shared.Config.Crafting)
local Objects = require(Shared.Data.RoomObjects)
local Screen = require(script.Parent.Parent.UI.CraftScreen)
local UIState = require(script.Parent.Parent.UI.UIState)
local Controller = { Places = { "base" } }
local REPAIR_PAUSE = 0.8 -- giây giữa hai lần bấm Sửa
function Controller:Start()
	if not Travel.isDev(Places, game.PlaceId, game:GetService("RunService"):IsStudio()) then
		return
	end
	local player = Players.LocalPlayer
	local current: any = nil
	local bench: BasePart? = nil -- bàn đang mở; đi xa thì tự đóng
	local busy = false
	local repairedAt = -math.huge
	local screen: any
	local function close()
		current = nil
		bench = nil
		busy = false
		screen.hide()
		UIState.set("craft", false)
	end
	local function request(command: string, code: string?, count: number?)
		if not current or busy then
			return
		end
		busy = true
		local view = current
		Net.event("CraftAction"):FireServer(view.mode, view.target, command, code, count)
		task.delay(2, function()
			if current == view then
				busy = false
			end
		end)
	end
	screen = Screen.create(request, close, function(from: string, key: string | number)
		-- Sửa xong thì món kế được chọn ngay dưới cùng nút, nên bấm đúp sẽ sửa (và trả tiền) luôn món thứ hai.
		if not current or busy or os.clock() - repairedAt < REPAIR_PAUSE then
			return
		end
		repairedAt = os.clock()
		Net.event("BenchRepair"):FireServer(from, key)
		request("view") -- xin lại danh sách sau khi sửa; server xử lý theo đúng thứ tự gửi
	end)
	Gui.MenuOpened:Connect(close)
	local function permitted()
		return not UIState.anyOpenExcept({ "craft", "arrange" })
	end
	Prompts.PromptShown:Connect(function(prompt)
		if prompt:GetAttribute("RoomPrompt") ~= "craft" or not prompt.Parent then
			return
		end
		local object = Objects.byId[prompt.Parent:GetAttribute("ObjectKind")]
		if object then
			prompt.ObjectText = Text.get(object.nameKey)
		end
	end)
	Prompts.PromptTriggered:Connect(function(prompt, who)
		if who ~= player or prompt:GetAttribute("RoomPrompt") ~= "craft" or not prompt.Parent or not permitted() then
			return
		end
		bench = if prompt.Parent:IsA("BasePart") then prompt.Parent else nil
		Net.event("CraftAction"):FireServer("craft", prompt.Parent:GetAttribute("ObjectUid"), "view")
	end)
	Net.event("CraftView").OnClientEvent:Connect(function(view)
		if type(view) ~= "table" or not permitted() then
			close()
			return
		end
		current = view
		busy = false
		screen.show(view)
		UIState.set("craft", true)
	end)
	Net.event("RoomState").OnClientEvent:Connect(function(view)
		if current and (not view or view.owner ~= player.UserId) then
			close()
		end
	end)
	game:GetService("RunService").Heartbeat:Connect(function()
		local part = bench
		if current == nil or current.mode ~= "craft" or part == nil then
			return
		end
		local character = player.Character
		if
			character == nil
			or part.Parent == nil
			or (character:GetPivot().Position - part.Position).Magnitude > CraftConfig.closeDistance
		then
			close()
		end
	end)
	Text.onLanguageChanged(function()
		if current then
			screen.show(current)
		end
	end)
end
return Controller

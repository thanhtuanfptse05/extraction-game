--!strict
-- Điều phối Khu y tế (GĐ4.5, CX-021) ở place căn cứ:
--   * Gắn chữ dịch cho ProximityPrompt "ClinicPrompt" trên NPC Chữa trị, mở bảng ClinicScreen, tự đóng khi đi xa.
--   * Hiển thị thanh trạng thái nằm giường 3 cấp khi đang nằm (Attributes.Resting + BedLevel) và gửi lệnh nâng giường.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MedicalConfig = require(ReplicatedStorage.Shared.Config.Medical)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local ClinicScreen = require(script.Parent.Parent.UI.ClinicScreen)
local UIState = require(script.Parent.Parent.UI.UIState)

local MedicalController = { Places = { "base" } }

local PROMPT = "ClinicPrompt"

local player = Players.LocalPlayer :: Player
local screen: ClinicScreen.Screen
local openedAt: BasePart? = nil
local prompts: { [ProximityPrompt]: boolean } = {}

local function labelPrompt(prompt: ProximityPrompt)
	prompt.AutoLocalize = false
	prompt.ActionText = Text.get("medical.prompt.clinic")
	prompt.ObjectText = Text.get("npc.healer")
	prompt.Enabled = not screen.isOpen()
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
	openedAt = nil
	screen.hide()
	UIState.set("clinic", false)
	labelAll()
end

function MedicalController:Start()
	screen = ClinicScreen.create({
		close = close,
		treat = function(selected: { string })
			Net.event("ClinicTreat"):FireServer(selected)
		end,
		standUp = function()
			Net.event("BedRest"):FireServer(false)
		end,
		upgradeBed = function()
			Net.event("BedUpgrade"):FireServer()
		end,
	})

	Net.event("ClinicState").OnClientEvent:Connect(function(view: any)
		if type(view) ~= "table" then
			close()
			return
		end
		screen.show(view)
		UIState.set("clinic", true)
		labelAll()
	end)

	local function track(desc: Instance)
		if desc:IsA("ProximityPrompt") and desc.Name == PROMPT and prompts[desc] == nil then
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
		if who == player and prompt.Name == PROMPT then
			local parent = prompt.Parent
			openedAt = if parent and parent:IsA("BasePart") then parent else nil
			Net.event("ClinicOpen"):FireServer()
		end
	end)

	Text.onLanguageChanged(function()
		labelAll()
		screen.refresh()
	end)

	GuiService.MenuOpened:Connect(function()
		if screen.isOpen() then
			close()
		end
	end)

	local tickAcc = 0
	RunService.Heartbeat:Connect(function(dt: number)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if screen.isOpen() and openedAt and root and root:IsA("BasePart") then
			if (root.Position - openedAt.Position).Magnitude > MedicalConfig.closeDistance then
				close()
			end
		end

		tickAcc += dt
		if tickAcc >= 0.25 then
			tickAcc = 0
			local resting = character ~= nil and character:GetAttribute(Attributes.Resting) == true
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local levelAttr = character and character:GetAttribute("BedLevel")
			local level = if type(levelAttr) == "number" then levelAttr else 1
			screen.updateBed(
				resting,
				level,
				if humanoid then humanoid.Health else 100,
				if humanoid then humanoid.MaxHealth else 100
			)
		end
	end)
end

return MedicalController

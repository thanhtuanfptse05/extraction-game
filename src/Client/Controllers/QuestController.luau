--!strict
-- Điều phối hệ thống nhiệm vụ phía client (GĐ4.2, CX-020).
-- Chạy ở cả căn cứ và trận:
--   * Căn cứ: gắn nhãn tiếng Việt/Anh cho ProximityPrompt "QuestBoardPrompt", mở Bảng Nhiệm Vụ khi bấm F,
--     tự đóng khi đi xa hoặc mở menu Roblox.
--   * Cả hai place: phím J (hoặc nút trên HUD) mở Bảng nhiệm vụ đang nhận (Active / Bench Lv.3 / Completed),
--     hiển thị HUD ghim 1 nhiệm vụ (thu gọn trên điện thoại) và hiện Toast khi tiến độ/trạng thái đổi.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local QuestsConfig = require(ReplicatedStorage.Shared.Config.Quests)
local QuestsData = require(ReplicatedStorage.Shared.Data.Quests)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local QuestBoardScreen = require(script.Parent.Parent.UI.QuestBoardScreen)
local QuestJournalScreen = require(script.Parent.Parent.UI.QuestJournalScreen)
local QuestTrackerHud = require(script.Parent.Parent.UI.QuestTrackerHud)
local Toast = require(script.Parent.Parent.UI.Toast)
local UIState = require(script.Parent.Parent.UI.UIState)

local QuestController = {}

local PROMPT = "QuestBoardPrompt"

local player = Players.LocalPlayer :: Player
local board: QuestBoardScreen.Screen
local journal: QuestJournalScreen.Screen
local tracker: QuestTrackerHud.Hud
local lastState: any = nil
local openedAt: BasePart? = nil
local prompts: { [ProximityPrompt]: boolean } = {}

local function labelPrompt(prompt: ProximityPrompt)
	prompt.AutoLocalize = false
	prompt.ActionText = Text.get("quest.prompt.open")
	prompt.ObjectText = Text.get("npc.quest_board")
	prompt.Enabled = not board.isOpen()
end

local function labelAllPrompts()
	for prompt in prompts do
		if prompt.Parent then
			labelPrompt(prompt)
		else
			prompts[prompt] = nil
		end
	end
end

local function closeBoard()
	openedAt = nil
	board.hide()
	UIState.set("quest_board", false)
	labelAllPrompts()
end

local function closeJournal()
	journal.hide()
	UIState.set("quest_journal", false)
end

local function openJournal()
	if board.isOpen() then
		closeBoard()
	end
	if lastState then
		journal.show(lastState)
		UIState.set("quest_journal", true)
	else
		Net.event("QuestAction"):FireServer("sync")
	end
end

local function toggleJournal()
	if journal.isOpen() then
		closeJournal()
	elseif not UIState.anyOpen() then
		openJournal()
	end
end

local function showToast(toast: any)
	if type(toast) ~= "table" or type(toast.questId) ~= "string" then
		return
	end
	local def = QuestsData.byId[toast.questId]
	if def == nil then
		return
	end
	local title = Text.get(def.titleKey)
	if toast.kind == "progress" then
		Toast.show("quest.toast.progress", {
			title = title,
			count = toast.count or 0,
			target = toast.target or 1,
		})
	elseif toast.kind == "ready" then
		Toast.show("quest.toast.ready", { title = title })
	elseif toast.kind == "accepted" then
		Toast.show("quest.toast.accepted", { title = title })
	elseif toast.kind == "claimed" then
		Toast.show("quest.toast.claimed", { title = title })
	elseif toast.kind == "reclaimed" then
		Toast.show("quest.toast.reclaimed", { title = title })
	elseif toast.kind == "reset" then
		Toast.show("quest.toast.reset", { title = title })
	elseif toast.kind == "abandoned" then
		Toast.show("quest.toast.abandoned", { title = title })
	end
end

function QuestController:Start()
	board = QuestBoardScreen.create({
		close = closeBoard,
		accept = function(id: string)
			Net.event("QuestAction"):FireServer("accept", id)
		end,
		claim = function(id: string)
			Net.event("QuestAction"):FireServer("claim", id)
		end,
		reclaim = function(id: string)
			Net.event("QuestAction"):FireServer("reclaim", id)
		end,
		abandon = function(id: string)
			Net.event("QuestAction"):FireServer("abandon", id)
		end,
		pin = function(id: string?)
			Net.event("QuestAction"):FireServer("pin", id)
		end,
	})

	journal = QuestJournalScreen.create({
		close = closeJournal,
		pin = function(id: string?)
			Net.event("QuestAction"):FireServer("pin", id)
		end,
		abandon = function(id: string)
			Net.event("QuestAction"):FireServer("abandon", id)
		end,
	})

	tracker = QuestTrackerHud.create({
		openJournal = toggleJournal,
	})

	Net.event("QuestState").OnClientEvent:Connect(function(state: any)
		if type(state) ~= "table" then
			return
		end
		lastState = state
		tracker.update(state)
		journal.update(state)
		if state.openBoard then
			if journal.isOpen() then
				closeJournal()
			end
			board.show(state)
			UIState.set("quest_board", true)
			labelAllPrompts()
		else
			board.update(state)
		end
		if state.toast then
			showToast(state.toast)
		end
	end)

	InputActions.bind("quests", function(phase: InputActions.State)
		if phase == "begin" then
			toggleJournal()
		end
	end)

	local function trackPrompt(descendant: Instance)
		if descendant:IsA("ProximityPrompt") and descendant.Name == PROMPT and prompts[descendant] == nil then
			prompts[descendant] = true
			labelPrompt(descendant)
			descendant.Destroying:Connect(function()
				prompts[descendant] = nil
			end)
		end
	end
	for _, descendant in workspace:GetDescendants() do
		trackPrompt(descendant)
	end
	workspace.DescendantAdded:Connect(trackPrompt)

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who == player and prompt.Name == PROMPT then
			local parent = prompt.Parent
			openedAt = if parent and parent:IsA("BasePart") then parent else nil
			Net.event("QuestOpen"):FireServer()
		end
	end)

	Text.onLanguageChanged(function()
		labelAllPrompts()
		tracker.refresh()
		board.refresh()
		journal.refresh()
	end)

	UIState.onYield(function()
		if journal.isOpen() then
			closeJournal()
		end
	end)
	UIState.onChanged(function()
		-- Ẩn HUD tracker khi màn hình lớn đang mở để không đè giao diện.
		tracker.setVisible(not UIState.anyOpen())
	end)

	GuiService.MenuOpened:Connect(function()
		if board.isOpen() then
			closeBoard()
		end
		if journal.isOpen() then
			closeJournal()
		end
	end)

	RunService.Heartbeat:Connect(function()
		local at = openedAt
		if not board.isOpen() then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or not root:IsA("BasePart") then
			closeBoard()
			return
		end
		if not at or not at.Parent then
			for prompt in prompts do
				local part = prompt.Parent
				if
					part
					and part:IsA("BasePart")
					and (root.Position - part.Position).Magnitude <= QuestsConfig.closeDistance
				then
					openedAt = part
					return
				end
			end
			closeBoard()
		elseif (root.Position - at.Position).Magnitude > QuestsConfig.closeDistance then
			closeBoard()
		end
	end)

	Net.event("QuestAction"):FireServer("sync")
end

return QuestController

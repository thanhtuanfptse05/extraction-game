--!strict
-- Gói khởi đầu phía máy người chơi (phiếu docs/demos/GD2.4-goi-khoi-dau.md; bản vẽ GĐ2.6 bảng 4a, 4b). Server:
-- StarterService.
--   * Nhắc bấm F ở NPC khởi đầu ("Nói chuyện · NPC khởi đầu"): server tạo nhắc với chữ trống, máy này đặt chữ theo
--     ngôn ngữ người chơi. Bấm thì xin StarterView; server gửi về thì mở bảng (UI/StarterPanel).
--   * Bảng đang mở: F là Nhận (khi còn quyền nhận), Esc đóng. Đi xa NPC thì đóng.
--     F nhận qua ContextActionService ưu tiên cao lúc bảng mở (nhắc bấm và phím nhặt đồ cũng dùng F, nên InputBegan
--     nhận F đã bị xử lý). Esc thì Roblox giữ để mở menu: bảng đóng khi menu Roblox mở.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local StarterPanel = require(script.Parent.Parent.UI.StarterPanel)
local UIState = require(script.Parent.Parent.UI.UIState)

local StarterController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local PROMPT = "StarterPrompt" -- tên nhắc do StarterService tạo
local CLOSE_DISTANCE = 14 -- stud: đi xa NPC hơn chừng này thì bảng tự đóng
local KEY_ACTION = "StarterPanelKey"
local KEY_PRIORITY = Enum.ContextActionPriority.High.Value + 10 -- trên phím nhặt đồ (LootController)

local player = Players.LocalPlayer :: Player
local panel: StarterPanel.Screen
local claimable = false
local awaiting = false
local openedAt: BasePart? = nil
-- Giữ chặt (không dùng khóa yếu: Roblox có thể thu gom vỏ Lua của Instance làm khóa yếu dù nhắc còn trong game,
-- nhắc rơi khỏi bảng thì không tắt được khi bảng mở và ăn mất phím F); nhắc bị xóa thì tự bỏ khỏi bảng.
local prompts: { [ProximityPrompt]: boolean } = {}

local function label(prompt: ProximityPrompt)
	prompt.AutoLocalize = false
	prompt.ActionText = Text.get("starter.talk")
	prompt.ObjectText = Text.get("starter.npc")
	prompt.Enabled = not panel.isOpen()
end

local function labelAll()
	for prompt in prompts do
		if prompt.Parent then
			label(prompt)
		else
			prompts[prompt] = nil
		end
	end
end

local function claim()
	if claimable then
		Net.event("StarterClaim"):FireServer()
	end
end

local function bindKey()
	ContextActionService:BindActionAtPriority(
		KEY_ACTION,
		function(_: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
			if state ~= Enum.UserInputState.Begin or not panel.isOpen() then
				return Enum.ContextActionResult.Pass
			end
			claim()
			return Enum.ContextActionResult.Sink
		end,
		false,
		KEY_PRIORITY,
		Enum.KeyCode.F
	)
end

local function close()
	awaiting = false
	openedAt = nil
	ContextActionService:UnbindAction(KEY_ACTION)
	panel.hide()
	UIState.set("starter", false)
	labelAll()
end

function StarterController:Start()
	panel = StarterPanel.create({
		claim = claim,
		close = close,
	})

	Net.event("StarterView").OnClientEvent:Connect(function(view: any)
		if type(view) ~= "table" then
			close()
			return
		end
		if not awaiting and not panel.isOpen() then
			return
		end
		awaiting = false
		claimable = view.claimable == true
		panel.show({
			claimable = claimable,
			recall = if type(view.recall) == "number" then view.recall else 0,
		} :: Types.StarterView)
		bindKey()
		UIState.set("starter", true)
		labelAll()
	end)

	local function track(descendant: Instance)
		if descendant:IsA("ProximityPrompt") and descendant.Name == PROMPT and prompts[descendant] == nil then
			prompts[descendant] = true
			label(descendant)
			descendant.Destroying:Connect(function()
				prompts[descendant] = nil
			end)
		end
	end
	for _, descendant in workspace:GetDescendants() do
		track(descendant)
	end
	workspace.DescendantAdded:Connect(track)
	Text.onLanguageChanged(labelAll)

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who == player and prompt.Name == PROMPT then
			local parent = prompt.Parent
			openedAt = if parent and parent:IsA("BasePart") then parent else nil
			awaiting = true
			Net.event("StarterOpen"):FireServer()
		end
	end)

	-- Esc mở menu Roblox, game không nhận được phím: đóng bảng khi menu mở.
	GuiService.MenuOpened:Connect(function()
		if panel.isOpen() then
			close()
		end
	end)

	RunService.Heartbeat:Connect(function()
		local at = openedAt
		if not panel.isOpen() or at == nil then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and (root.Position - at.Position).Magnitude > CLOSE_DISTANCE then
			close()
		end
	end)
end

return StarterController

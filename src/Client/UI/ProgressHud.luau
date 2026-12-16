--!strict
-- Thanh tiến trình dưới tâm ngắm khi lục đồ, dùng đồ (màn 1 của docs/design/ui-chang-a.png),
-- và gợi ý phím tương tác khi đứng gần rương hay đồ dưới đất.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Theme = require(script.Parent.Theme)

export type Action = {
	labelKey: string,
	labelArgs: { [string]: any }?,
	duration: number,
	startedAt: number, -- os.clock() của máy người chơi
}

export type Hud = {
	setAction: (Action?) -> (),
	setPrompt: (key: string?, textKey: string?, args: { [string]: any }?) -> (),
	tick: () -> (),
}

local ProgressHud = {}

local function scaled(gui: ScreenGui)
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		scale.Scale = math.clamp(height / 900, 0.8, 1.5)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end
end

function ProgressHud.create(parent: Instance): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "ProgressHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 11
	scaled(gui)

	-- Thanh tiến trình
	local panel = Theme.panelFrame("Progress")
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0.5, 60)
	panel.Size = UDim2.fromOffset(230, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Visible = false
	panel.Parent = gui
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 7)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = panel
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = panel
	local top = Instance.new("Frame")
	top.Name = "Top"
	top.BackgroundTransparency = 1
	top.Size = UDim2.new(1, 0, 0, 14)
	top.AutomaticSize = Enum.AutomaticSize.Y
	top.LayoutOrder = 1
	top.Parent = panel
	local label = Theme.label("Label", 12)
	label.Size = UDim2.new(0.72, 0, 0, 14)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.Parent = top
	local timeLabel = Theme.label("Time", 12)
	timeLabel.AnchorPoint = Vector2.new(1, 0)
	timeLabel.Position = UDim2.fromScale(1, 0)
	timeLabel.Size = UDim2.new(0.28, 0, 0, 14)
	timeLabel.TextXAlignment = Enum.TextXAlignment.Right
	timeLabel.Parent = top
	local track, fill = Theme.bar("Bar", 5, Theme.green)
	track.LayoutOrder = 2
	track.Parent = panel

	-- Gợi ý phím
	local prompt = Theme.panelFrame("Prompt")
	prompt.AnchorPoint = Vector2.new(0.5, 0)
	prompt.Position = UDim2.new(0.5, 0, 0.5, 26)
	prompt.Size = UDim2.fromOffset(0, 26)
	prompt.AutomaticSize = Enum.AutomaticSize.X
	prompt.Visible = false
	prompt.Parent = gui
	local promptPadding = Instance.new("UIPadding")
	promptPadding.PaddingLeft = UDim.new(0, 4)
	promptPadding.PaddingRight = UDim.new(0, 10)
	promptPadding.Parent = prompt
	local promptList = Instance.new("UIListLayout")
	promptList.FillDirection = Enum.FillDirection.Horizontal
	promptList.VerticalAlignment = Enum.VerticalAlignment.Center
	promptList.Padding = UDim.new(0, 8)
	promptList.SortOrder = Enum.SortOrder.LayoutOrder
	promptList.Parent = prompt
	local keyBox = Instance.new("TextLabel")
	keyBox.Name = "Key"
	keyBox.LayoutOrder = 1
	keyBox.Size = UDim2.fromOffset(20, 20)
	keyBox.BackgroundColor3 = Theme.text
	keyBox.TextColor3 = Theme.panel
	keyBox.FontFace = Theme.font
	keyBox.TextSize = 12
	keyBox.Parent = prompt
	local keyCorner = Instance.new("UICorner")
	keyCorner.CornerRadius = UDim.new(0, 4)
	keyCorner.Parent = keyBox
	local promptLabel = Theme.label("Text", 12)
	promptLabel.LayoutOrder = 2
	promptLabel.AutomaticSize = Enum.AutomaticSize.X
	promptLabel.Size = UDim2.fromOffset(0, 26)
	promptLabel.TextWrapped = false
	promptLabel.Parent = prompt

	local action: Action? = nil
	local promptState: { key: string?, textKey: string?, args: { [string]: any }? } = {}

	local function render()
		local current = action
		panel.Visible = current ~= nil
		if current then
			local elapsed = os.clock() - current.startedAt
			local left = math.max(0, current.duration - elapsed)
			label.Text = Text.get(current.labelKey, current.labelArgs)
			timeLabel.Text =
				Text.get("action.seconds_left", { seconds = Text.number(math.floor(left * 10 + 0.5) / 10) })
			fill.Size = UDim2.fromScale(math.clamp(elapsed / current.duration, 0, 1), 1)
		end
		local showPrompt = promptState.key ~= nil and promptState.textKey ~= nil and current == nil
		prompt.Visible = showPrompt
		if showPrompt then
			keyBox.Text = promptState.key :: string
			promptLabel.Text = Text.get(promptState.textKey :: string, promptState.args)
		end
	end

	Text.onLanguageChanged(render)
	gui.Parent = parent

	return {
		setAction = function(newAction: Action?)
			action = newAction
			render()
		end,
		setPrompt = function(key: string?, textKey: string?, args: { [string]: any }?)
			promptState = { key = key, textKey = textKey, args = args }
			render()
		end,
		tick = render,
	}
end

return ProgressHud

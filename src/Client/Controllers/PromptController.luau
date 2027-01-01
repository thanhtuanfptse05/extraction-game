--!strict
-- Gợi ý bấm phím của ProximityPrompt (NPC khởi đầu, thang máy, cửa phòng, giường, xe) trên máy có bàn phím, theo bản
-- vẽ GĐ2.6 (bảng 3b khung 2 "F Thang máy", bảng 4a "F Nói chuyện · NPC khởi đầu", bảng 4b khung 5 "F Vào trận"):
-- cùng kiểu gợi ý lục đồ của bản vẽ: ô phím trắng 28, viền 2, chữ phím 15 đậm; chữ việc 16 đậm trắng có viền, cách 8.
--   * Mọi ProximityPrompt dùng kiểu Custom (giao diện mặc định của Roblox là hộp xám, khác bản vẽ). Phím và khoảng
--     bấm giữ nguyên của Roblox; bấm chuột vào gợi ý cũng được.
--   * Máy chỉ có cảm ứng: không vẽ gì ở đây, nút tương tác của TouchController bấm thay (GĐ2.9).
--   * Chữ: ActionText, thêm " · ObjectText" khi có (khóa prompt.with_object); bên tạo prompt đặt chữ đã dịch.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local KeyLabel = require(script.Parent.Parent.UI.KeyLabel)
local Label = require(script.Parent.Parent.UI.Kit.Label)
local Style = require(script.Parent.Parent.UI.Kit.Style)
local Tokens = require(script.Parent.Parent.UI.Kit.Tokens)

local PromptController = {}

local OUTLINE = Color3.fromHex(Tokens.color.outline)

local function custom(item: Instance)
	if item:IsA("ProximityPrompt") then
		item.Style = Enum.ProximityPromptStyle.Custom
	end
end

local function textOf(prompt: ProximityPrompt): string
	if prompt.ObjectText ~= "" and prompt.ActionText ~= "" then
		return Text.get("prompt.with_object", { action = prompt.ActionText, object = prompt.ObjectText })
	end
	return if prompt.ActionText ~= "" then prompt.ActionText else prompt.ObjectText
end

local function build(prompt: ProximityPrompt, playerGui: Instance): BillboardGui
	local board = Instance.new("BillboardGui")
	board.AutoLocalize = false -- chữ đã dịch qua Text.get
	board.Name = "Prompt"
	board.AlwaysOnTop = true
	board.LightInfluence = 0
	board.ResetOnSpawn = false
	board.Size = UDim2.fromOffset(420, 48)
	board.Adornee = prompt.Parent :: any
	board.Active = true
	board.Parent = playerGui
	local scale = Instance.new("UIScale")
	scale.Parent = board
	local function rescale()
		local camera = Workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else Tokens.scale.designHeight
		scale.Scale = Style.scaleFor(height, false)
	end
	rescale()

	-- Cả gợi ý là một nút: bấm chuột thì như bấm phím.
	local button = Instance.new("TextButton")
	button.Name = "Row"
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.AutomaticSize = Enum.AutomaticSize.XY
	button.Parent = board
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.Padding = UDim.new(0, 8)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = button

	local chip = Instance.new("Frame")
	chip.Name = "Key"
	chip.LayoutOrder = 1
	chip.Size = UDim2.fromOffset(28, 28)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.BackgroundColor3 = Color3.new(1, 1, 1)
	chip.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 6)
	round.Parent = chip
	local rim = Instance.new("UIStroke")
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	rim.Color = OUTLINE
	rim.Thickness = 2
	rim.Parent = chip
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = chip
	local key = Label.create({
		name = "Text",
		style = "stat",
		color = Color3.fromHex("#111111"),
		xAlign = Enum.TextXAlignment.Center,
		parent = chip,
	})
	key.instance.Size = UDim2.fromScale(0, 1)
	key.instance.AutomaticSize = Enum.AutomaticSize.X

	local words = Label.create({
		name = "Text",
		style = "count",
		outline = true,
		color = Color3.fromHex(Tokens.color.white),
		parent = button,
	})
	words.instance.LayoutOrder = 2

	local function refresh()
		key.setValue(KeyLabel(prompt.KeyboardKeyCode))
		words.setValue(textOf(prompt))
	end
	refresh()
	local links = {
		prompt:GetPropertyChangedSignal("ActionText"):Connect(refresh),
		prompt:GetPropertyChangedSignal("ObjectText"):Connect(refresh),
		prompt:GetPropertyChangedSignal("KeyboardKeyCode"):Connect(refresh),
	}
	local camera = Workspace.CurrentCamera
	if camera then
		table.insert(links, camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale))
	end
	button.Activated:Connect(function()
		prompt:InputHoldBegin()
		prompt:InputHoldEnd()
	end)
	board.Destroying:Connect(function()
		for _, link in links do
			link:Disconnect()
		end
	end)
	return board
end

function PromptController:Start()
	local playerGui = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	for _, item in Workspace:GetDescendants() do
		custom(item)
	end
	Workspace.DescendantAdded:Connect(custom)

	local shown: { [ProximityPrompt]: BillboardGui } = {}
	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
		if shown[prompt] or InputMode.touchOnly() then
			return
		end
		shown[prompt] = build(prompt, playerGui)
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		local board = shown[prompt]
		if board then
			shown[prompt] = nil
			board:Destroy()
		end
	end)
	InputMode.onChanged(function(touch: boolean)
		if touch then
			for prompt, board in shown do
				shown[prompt] = nil
				board:Destroy()
			end
		end
	end)
end

return PromptController

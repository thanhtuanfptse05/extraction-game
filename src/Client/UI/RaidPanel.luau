--!strict
-- Bảng "Vào trận" ở bãi xe (bản vẽ GĐ2.6 bảng 4b ô 5): mở khi bấm F ở xe. GĐ2 chỉ có một nút: vào trận một mình
-- trên map xám (như cổng thử của GĐ0); bảng đầy đủ (map, độ khó, tổ đội) là GĐ3.
--   * Tiêu đề "Vào trận", một dòng giải thích, nút Vào trận (xanh lá, phím F) và Hủy (phím Esc).
--   * Đặt giữa, nửa dưới màn hình, không che xe. Chữ dài (tiếng Đức...) thì bảng cao thêm, nút xuống dòng.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")

local Button = require(script.Parent.Kit.Button)
local KeyLabel = require(script.Parent.KeyLabel)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

local WIDTH = 480
local BOTTOM = 150 -- px từ mép dưới màn hình tới mép dưới bảng (trên hàng ô dùng nhanh)
local ACTION = "GameRaidPanel"

export type RaidPanel = {
	open: (onEnter: () -> (), onClose: () -> ()) -> (),
	close: () -> (),
	isOpen: () -> boolean,
}

local RaidPanel = {}

function RaidPanel.create(): RaidPanel
	local gui = Instance.new("ScreenGui")
	gui.Name = "RaidPanel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 20
	gui.Enabled = false
	Scale.attach(gui)

	local panel = Panel.create({
		name = "Raid",
		size = UDim2.fromOffset(WIDTH, 10),
		titleKey = "base.raid_panel.title",
		parent = gui,
	})
	panel.instance.AnchorPoint = Vector2.new(0.5, 1)
	panel.instance.Position = UDim2.new(0.5, 0, 1, -BOTTOM)
	panel.instance.Active = true
	panel.instance.AutomaticSize = Enum.AutomaticSize.Y
	panel.body.AutomaticSize = Enum.AutomaticSize.Y
	panel.body.Size = UDim2.fromScale(1, 0)
	panel.content.AutomaticSize = Enum.AutomaticSize.Y

	local content = panel.content
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 14)
	list.Parent = content

	local note = Label.create({
		name = "Note",
		style = "small",
		key = "base.raid_panel.note",
		color = Color3.fromHex(Tokens.color.frameText),
		wrap = true,
		parent = content,
	})
	note.instance.LayoutOrder = 1
	note.instance.AutomaticSize = Enum.AutomaticSize.Y
	note.instance.Size = UDim2.fromScale(1, 0)

	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.LayoutOrder = 2
	actions.BackgroundTransparency = 1
	actions.Size = UDim2.fromScale(1, 0)
	actions.AutomaticSize = Enum.AutomaticSize.Y
	actions.Parent = content
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.Padding = UDim.new(0, 8)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Wraps = true
	row.Parent = actions
	local enter = Button.create({
		name = "Enter",
		variant = "primary",
		key = "base.enter_raid",
		keyHint = KeyLabel(Enum.KeyCode.F),
		layoutOrder = 1,
	})
	enter.instance.Parent = actions
	local cancel = Button.create({
		name = "Cancel",
		variant = "neutral",
		key = "base.raid_panel.cancel",
		keyHint = KeyLabel(Enum.KeyCode.Escape),
		layoutOrder = 2,
	})
	cancel.instance.Parent = actions

	local onEnterCallback: (() -> ())? = nil
	local onCloseCallback: (() -> ())? = nil

	local function close()
		if not gui.Enabled then
			return
		end
		gui.Enabled = false
		ContextActionService:UnbindAction(ACTION)
		local callback = onCloseCallback
		onEnterCallback, onCloseCallback = nil, nil
		if callback then
			callback()
		end
	end

	local function accept()
		local callback = onEnterCallback
		close()
		if callback then
			callback()
		end
	end

	cancel.activated:Connect(close)
	enter.activated:Connect(accept)
	-- Roblox giữ phím Esc để mở menu, game không nhận được phím đó: menu mở thì bảng đóng như bấm Hủy.
	GuiService.MenuOpened:Connect(close)

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		open = function(onEnter: () -> (), onClose: () -> ())
			if gui.Enabled then
				return
			end
			onEnterCallback, onCloseCallback = onEnter, onClose
			gui.Enabled = true
			ContextActionService:BindActionAtPriority(
				ACTION,
				function(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
					if state ~= Enum.UserInputState.Begin then
						return Enum.ContextActionResult.Pass
					end
					if input.KeyCode == Enum.KeyCode.Escape then
						close()
					else
						accept()
					end
					return Enum.ContextActionResult.Sink
				end,
				false,
				Enum.ContextActionPriority.High.Value + 10,
				Enum.KeyCode.F,
				Enum.KeyCode.Escape
			)
		end,
		close = close,
		isOpen = function(): boolean
			return gui.Enabled
		end,
	}
end

return RaidPanel

--!strict
-- Hộp hỏi lại trước khi xóa (bản vẽ GĐ2.6 bảng 1b ô 3, đề xuất 1 đã duyệt): luôn hỏi, vì xóa là mất hẳn.
--   * Ô món, tên món, dòng "Món bị xóa sẽ mất hẳn, không lấy lại được."; chồng nhiều món thì xóa cả chồng.
--   * Xóa (nút đỏ, phím Enter) hoặc Hủy (phím Esc, hay bấm ra ngoài). Nút không vẽ ô phím Enter (bản vẽ GĐ2.6-1b
--     ô 3, lượt chụp PC 23/12); phím Enter vẫn dùng được.
-- Chữ dài (tiếng Đức...) thì hộp cao thêm, nút xuống dòng.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Tokens = require(script.Parent.Kit.Tokens)

local WIDTH = 440
local ACTION = "GameTrashDialog"

export type Dialog = {
	open: (view: Cell.View, nameKey: string, onConfirm: () -> ()) -> (),
	close: () -> (),
	isOpen: () -> boolean,
}

local TrashDialog = {}

function TrashDialog.create(parent: Instance): Dialog
	local size = Tokens.size
	local confirm: (() -> ())? = nil

	-- Lớp chặn bấm xuyên xuống màn túi đồ khi hộp đang mở; bấm ra ngoài hộp là Hủy.
	local shade = Instance.new("TextButton")
	shade.Name = "TrashShade"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0.45
	shade.BorderSizePixel = 0
	shade.ZIndex = 40
	shade.Visible = false
	shade.Parent = parent

	local panel = Panel.create({
		name = "Trash",
		size = UDim2.fromOffset(WIDTH, 10),
		titleKey = "bag.trash.confirm_title",
		parent = shade,
	})
	panel.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.instance.Position = UDim2.fromScale(0.5, 0.5)
	panel.instance.Active = true -- bấm trong hộp không lọt xuống lớp chặn
	panel.instance.AutomaticSize = Enum.AutomaticSize.Y
	panel.body.AutomaticSize = Enum.AutomaticSize.Y
	panel.body.Size = UDim2.fromScale(1, 0)
	panel.content.AutomaticSize = Enum.AutomaticSize.Y

	local content = panel.content
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 14)
	list.Parent = content

	-- Ô món bên trái, tên và lời nhắc bên phải.
	local row = Instance.new("Frame")
	row.Name = "Item"
	row.LayoutOrder = 1
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromScale(1, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Parent = content
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	rowLayout.Padding = UDim.new(0, 12)
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Parent = row
	local cell = Cell.create({ name = "Cell", layoutOrder = 1, parent = row })
	cell.instance.Active = false
	cell.instance.Interactable = false
	local texts = Instance.new("Frame")
	texts.Name = "Texts"
	texts.LayoutOrder = 2
	texts.BackgroundTransparency = 1
	texts.Size = UDim2.new(1, -(size.cell + 12), 0, 0)
	texts.AutomaticSize = Enum.AutomaticSize.Y
	texts.Parent = row
	local textList = Instance.new("UIListLayout")
	textList.SortOrder = Enum.SortOrder.LayoutOrder
	textList.Padding = UDim.new(0, 4)
	textList.Parent = texts
	local name = Label.create({
		name = "Name",
		style = "heading",
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
		wrap = true,
		parent = texts,
	})
	name.instance.LayoutOrder = 1
	name.instance.AutomaticSize = Enum.AutomaticSize.Y
	name.instance.Size = UDim2.fromScale(1, 0)
	local note = Label.create({
		name = "Note",
		style = "small",
		key = "bag.trash.confirm_note",
		color = Color3.fromHex(Tokens.color.frameText),
		wrap = true,
		parent = texts,
	})
	note.instance.LayoutOrder = 2
	note.instance.AutomaticSize = Enum.AutomaticSize.Y
	note.instance.Size = UDim2.fromScale(1, 0)

	-- Xóa, Hủy (bản vẽ: Xóa bên trái).
	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.LayoutOrder = 2
	actions.BackgroundTransparency = 1
	actions.Size = UDim2.fromScale(1, 0)
	actions.AutomaticSize = Enum.AutomaticSize.Y
	actions.Parent = content
	local actionRow = Instance.new("UIListLayout")
	actionRow.FillDirection = Enum.FillDirection.Horizontal
	actionRow.Padding = UDim.new(0, 8)
	actionRow.SortOrder = Enum.SortOrder.LayoutOrder
	actionRow.Wraps = true
	actionRow.Parent = actions
	local ok = Button.create({
		name = "Confirm",
		variant = "danger",
		key = "bag.action.trash",
		layoutOrder = 1,
	})
	ok.instance.Parent = actions
	local cancel = Button.create({ name = "Cancel", variant = "neutral", key = "bag.trash.cancel", layoutOrder = 2 })
	cancel.instance.Parent = actions

	local function close()
		shade.Visible = false
		confirm = nil
		ContextActionService:UnbindAction(ACTION)
	end

	local function accept()
		local callback = confirm
		close()
		if callback then
			callback()
		end
	end

	cancel.activated:Connect(close)
	shade.Activated:Connect(close)
	ok.activated:Connect(accept)
	-- Roblox giữ phím Esc để mở menu, game không nhận được phím đó: menu mở thì hộp hỏi lại coi như Hủy.
	GuiService.MenuOpened:Connect(function()
		if shade.Visible then
			close()
		end
	end)

	return {
		open = function(view: Cell.View, nameKey: string, onConfirm: () -> ())
			cell.set(view)
			name.setKey(nameKey)
			confirm = onConfirm
			shade.Visible = true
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
				Enum.KeyCode.Return,
				Enum.KeyCode.KeypadEnter,
				Enum.KeyCode.Escape
			)
		end,
		close = close,
		isOpen = function(): boolean
			return shade.Visible
		end,
	}
end

return TrashDialog

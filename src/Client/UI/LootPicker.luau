--!strict
-- Danh sách chọn vật lục cạnh tâm ngắm (GĐ1.1 đợt 2; bản vẽ GĐ1.6 bản 2b khung 1, 2 và 7; D-026, D-051 G17).
--   * Hiện khi trong tầm lục có từ hai thứ trở lên; một thứ thì vẫn là gợi ý một dòng như chặng A.
--   * Dòng đang chọn to hơn, nền sáng, có ô phím F; các dòng khác nền tối.
--   * Máy tính: lăn chuột đổi dòng (dòng chữ "Lăn chuột để chọn" bên dưới). Điện thoại và máy tính: chạm hoặc
--     bấm một dòng để mở nó. Mỗi dòng cao ít nhất 44 để chạm được.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local InputMode = require(script.Parent.InputMode)
local Label = require(script.Parent.Kit.Label)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

export type Row = { titleKey: string }

export type Picker = {
	set: (rows: { Row }, selected: number) -> (),
	hide: () -> (),
	-- Dòng được chạm hay bấm (chỉ số trong danh sách).
	onChosen: (callback: (index: number) -> ()) -> (),
}

local ROW_WIDTH = 220
local ROW_HEIGHT = 44
local SELECTED_HEIGHT = 50
local DARK = "#1C2230"

local LootPicker = {}

function LootPicker.create(parent: Instance): Picker
	local gui = Instance.new("ScreenGui")
	gui.Name = "LootPicker"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 12
	gui.Enabled = false
	gui.Parent = parent
	Scale.attach(gui)

	local holder = Instance.new("Frame")
	holder.Name = "List"
	holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(0.5, 70, 0.5, 0)
	holder.BackgroundTransparency = 1
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Size = UDim2.fromOffset(0, 0)
	holder.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = holder

	local hint = Label.create({
		name = "Hint",
		key = "bag.picker.scroll_hint",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
		drop = false,
		parent = holder,
	})
	hint.instance.LayoutOrder = 1000

	type RowView = { button: TextButton, text: Label.Label, key: Frame, stroke: UIStroke }
	local rows: { RowView } = {}
	local listeners: { (number) -> () } = {}

	local function rowAt(index: number): RowView
		local existing = rows[index]
		if existing then
			return existing
		end
		local button = Instance.new("TextButton")
		button.Name = `Row{index}`
		button.LayoutOrder = index
		button.Text = ""
		button.AutoButtonColor = false
		button.BorderSizePixel = 0
		button.Size = UDim2.fromOffset(ROW_WIDTH, ROW_HEIGHT)
		button.AutomaticSize = Enum.AutomaticSize.X
		button.Parent = holder
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = button
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = Color3.fromHex(Tokens.color.outline)
		stroke.Thickness = Tokens.size.stroke
		stroke.Parent = button
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 14)
		pad.Parent = button
		local line = Instance.new("UIListLayout")
		line.FillDirection = Enum.FillDirection.Horizontal
		line.VerticalAlignment = Enum.VerticalAlignment.Center
		line.Padding = UDim.new(0, 8)
		line.SortOrder = Enum.SortOrder.LayoutOrder
		line.Parent = button
		-- Ô phím F của dòng đang chọn.
		local key = Instance.new("Frame")
		key.Name = "Key"
		key.LayoutOrder = 1
		key.Size = UDim2.fromOffset(28, 28)
		key.BackgroundColor3 = Color3.fromHex(Tokens.color.white)
		key.BorderSizePixel = 0
		key.Parent = button
		local keyCorner = Instance.new("UICorner")
		keyCorner.CornerRadius = UDim.new(0, 6)
		keyCorner.Parent = key
		local keyStroke = Instance.new("UIStroke")
		keyStroke.Color = Color3.fromHex(Tokens.color.outline)
		keyStroke.Thickness = 2
		keyStroke.Parent = key
		local keyText = Label.create({
			name = "Text",
			style = "key",
			bold = true,
			color = Color3.fromHex(Tokens.color.frameText),
			xAlign = Enum.TextXAlignment.Center,
			parent = key,
		})
		keyText.instance.AutomaticSize = Enum.AutomaticSize.None
		keyText.instance.Size = UDim2.fromScale(1, 1)
		keyText.setValue(UserInputService:GetStringForKeyCode(Enum.KeyCode.F))
		local text = Label.create({ name = "Text", style = "body", bold = true, parent = button })
		text.instance.LayoutOrder = 2
		button.Activated:Connect(function()
			for _, callback in listeners do
				callback(index)
			end
		end)
		local made: RowView = { button = button, text = text, key = key, stroke = stroke }
		rows[index] = made
		return made
	end

	return {
		set = function(list: { Row }, selected: number)
			gui.Enabled = #list >= 2
			if #list < 2 then
				return
			end
			for index, row in list do
				local view = rowAt(index)
				local active = index == selected
				view.button.Visible = true
				view.button.Size = UDim2.fromOffset(ROW_WIDTH, if active then SELECTED_HEIGHT else ROW_HEIGHT)
				view.button.BackgroundColor3 = Color3.fromHex(if active then Tokens.color.frameTop else DARK)
				view.button.BackgroundTransparency = if active then 0 else 0.15
				view.key.Visible = active and not InputMode.touchOnly()
				view.text.setColor(Color3.fromHex(if active then Tokens.color.frameText else Tokens.color.white))
				if active then
					-- Tên trong câu là khóa chuỗi: dịch trước khi ghép vào câu "Lục · {name}".
					view.text.setKey("bag.picker.search", { name = Text.get(row.titleKey) })
				else
					view.text.setKey(row.titleKey)
				end
			end
			for index = #list + 1, #rows do
				rows[index].button.Visible = false
			end
			hint.instance.Visible = not InputMode.touchOnly()
		end,
		hide = function()
			gui.Enabled = false
		end,
		onChosen = function(callback: (number) -> ())
			table.insert(listeners, callback)
		end,
	}
end

return LootPicker

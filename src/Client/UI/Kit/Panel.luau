--!strict
-- Bảng của bộ khung UI mẫu C: nền khung chuyển dọc, viền 3, bo 18, gờ dưới 5 màu viền, đệm 14.
-- Tiêu đề (chữ trắng có viền chữ) bên trái, chữ phụ bên phải; nội dung đặt vào `content`.
-- Bảng có kích thước cố định do màn gọi đặt (`size`); gờ dưới nằm ngoài kích thước đó như bản vẽ.

local Label = require(script.Parent.Label)
local Tokens = require(script.Parent.Tokens)

export type Options = {
	name: string,
	size: UDim2,
	titleKey: string?,
	titleArgs: { [string]: any }?,
	noteKey: string?,
	noteArgs: { [string]: any }?,
	parent: Instance?,
}

export type Panel = {
	instance: Frame,
	body: Frame,
	content: Frame,
	title: Label.Label?,
	note: Label.Label?,
}

local Panel = {}

-- Mặt của bảng hay nút: nền chuyển dọc (mặc định màu khung), bo góc, viền nằm trong khung.
-- Trả về UIGradient để nút đổi màu theo trạng thái.
function Panel.decorate(frame: GuiObject, corner: number, top: string?, bottom: string?): UIGradient
	local color = Tokens.color
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	frame.BorderSizePixel = 0
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color =
		ColorSequence.new(Color3.fromHex(top or color.frameTop), Color3.fromHex(bottom or color.frameBottom))
	gradient.Parent = frame
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, corner)
	uiCorner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Color = Color3.fromHex(color.outline)
	stroke.Thickness = Tokens.size.stroke
	stroke.Parent = frame
	return gradient
end

-- Gờ dưới: khối màu viền cùng dáng, lệch xuống `depth`, nằm sau mặt.
function Panel.lip(parent: Instance, corner: number, depth: number): Frame
	local lip = Instance.new("Frame")
	lip.Name = "Lip"
	lip.Size = UDim2.fromScale(1, 1)
	lip.Position = UDim2.fromOffset(0, depth)
	lip.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	lip.BorderSizePixel = 0
	lip.ZIndex = 0
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, corner)
	uiCorner.Parent = lip
	lip.Parent = parent
	return lip
end

function Panel.create(options: Options): Panel
	local size = Tokens.size
	local root = Instance.new("Frame")
	root.Name = options.name
	root.Size = options.size
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0

	Panel.lip(root, size.panelCorner, size.panelLip)

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.fromScale(1, 1)
	body.ZIndex = 1
	Panel.decorate(body, size.panelCorner)
	body.Parent = root

	local padding = Instance.new("UIPadding")
	local inset = UDim.new(0, size.stroke + size.panelPadding)
	padding.PaddingLeft = inset
	padding.PaddingRight = inset
	padding.PaddingTop = inset
	padding.PaddingBottom = inset
	padding.Parent = body

	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, size.panelHeaderGap)
	list.Parent = body

	local title: Label.Label? = nil
	local note: Label.Label? = nil
	if options.titleKey or options.noteKey then
		local header = Instance.new("Frame")
		header.Name = "Header"
		header.LayoutOrder = 1
		header.BackgroundTransparency = 1
		header.Size = UDim2.fromScale(1, 0)
		header.AutomaticSize = Enum.AutomaticSize.Y
		header.Parent = body
		-- Tiêu đề trái, chữ phụ phải; chữ dịch dài thì chữ phụ xuống dòng thay vì đè lên tiêu đề.
		local row = Instance.new("UIListLayout")
		row.FillDirection = Enum.FillDirection.Horizontal
		row.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
		row.VerticalAlignment = Enum.VerticalAlignment.Center
		row.Wraps = true
		row.SortOrder = Enum.SortOrder.LayoutOrder
		row.Parent = header
		if options.titleKey then
			local made = Label.create({
				name = "Title",
				style = "heading",
				key = options.titleKey,
				args = options.titleArgs,
				color = Color3.fromHex(Tokens.color.white),
				outline = true,
				parent = header,
			})
			made.instance.LayoutOrder = 1
			title = made
		end
		if options.noteKey then
			local made = Label.create({
				name = "Note",
				style = "note",
				key = options.noteKey,
				args = options.noteArgs,
				color = Color3.fromHex(Tokens.color.frameTextDim),
				xAlign = Enum.TextXAlignment.Right,
				parent = header,
			})
			made.instance.LayoutOrder = 2
			note = made
		end
	end

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.LayoutOrder = 2
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.Parent = body

	if options.parent then
		root.Parent = options.parent
	end

	return {
		instance = root,
		body = body,
		content = content,
		title = title,
		note = note,
	}
end

return Panel

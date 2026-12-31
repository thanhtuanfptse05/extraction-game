--!strict
-- PC layout from GD4.1-mua.png and GD4.1-ban.png. One scaled surface, two transaction modes.
local Shared = game:GetService("ReplicatedStorage").Shared
local Items = require(Shared.Data.Items)
local Shop = require(Shared.Util.Shop)
local Text = require(Shared.Util.Text)
local Bag = require(script.Parent.BagScreen)
local Cell = require(script.Parent.Kit.Cell)
local Tokens = require(script.Parent.Kit.Tokens)
local U = require(script.Parent.UIComponents)
local Materials = require(script.Parent.MaterialsShop)
local Screen = {}
local outline = Color3.fromHex("454D60")
local function tr(key: string): string
	return Text.get(`shop.{key}`)
end
local function place(obj: GuiObject, parent: Instance, x: number, y: number, w: number, h: number)
	obj.Position = UDim2.fromOffset(x, y)
	obj.Size = UDim2.fromOffset(w, h)
	obj.BorderSizePixel = 0
	obj.Parent = parent
end
local function style(obj: GuiObject, top: string, bottom: string, radius: number)
	obj.BackgroundColor3 = Color3.new(1, 1, 1)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromHex(top), Color3.fromHex(bottom))
	gradient.Rotation = 90
	gradient.Parent = obj
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = obj
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 3
	stroke.Color = outline
	stroke.Parent = obj
end
local function label(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	value: string,
	size: number,
	bold: boolean?
)
	local obj = Instance.new("TextLabel")
	place(obj, parent, x, y, w, h)
	obj.BackgroundTransparency = 1
	obj.AutoLocalize = false
	obj.FontFace = Font.new(Tokens.font.family, if bold then Enum.FontWeight.ExtraBold else Enum.FontWeight.Bold)
	obj.TextColor3 = if bold then Color3.new(1, 1, 1) else Color3.fromHex("393438")
	obj.TextScaled = true
	obj.Text = value
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = math.floor(size * Tokens.font.lineRatio)
	limit.Parent = obj
	if bold then
		local edge = Instance.new("UIStroke")
		edge.Color = outline
		edge.Thickness = 2.5
		edge.Parent = obj
	end
	return obj
end
local function amountLine(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	caption: string,
	value: number,
	size: number
)
	local split = math.floor(w * 0.49)
	local captionLabel = label(parent, x, y, split, h, caption, size)
	captionLabel.TextXAlignment = Enum.TextXAlignment.Right
	U.Money(
		parent,
		x + split + 10,
		y,
		w - split - 10,
		h,
		value,
		size,
		captionLabel.TextColor3,
		Enum.TextXAlignment.Left
	)
end
local function button(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	title: string,
	color: string,
	callback: () -> ()
)
	local obj = Instance.new("TextButton")
	obj.Text = ""
	place(obj, parent, x, y, w, h)
	local colors = ({
		blue = { "69D1FF", "2A99EE" },
		green = { "8CEB75", "39BE46" },
		red = { "FF917A", "F45245" },
		gray = { "FFFFFF", "D3DBE8" },
	})[color]
	style(obj, colors[1], colors[2], math.min(h / 2, 13))
	label(obj, 3, 0, w - 6, h, title, if h < 35 then 18 else 23, color ~= "gray")
	obj.Activated:Connect(callback)
	return obj
end
local function icon(parent: Instance, x: number, y: number, size: number, stack: any, selected: boolean?)
	local cell = Cell.create({ name = "Item", width = size, parent = parent })
	cell.instance.Position = UDim2.fromOffset(x, y)
	if stack then
		local view = Bag.viewOf(stack)
		if view and size == 116 then
			view.count = nil
			view.countText = nil
			if stack.count > 1 then
				cell.setCornerValue("×" .. Text.number(stack.count))
			end
		end
		cell.set(view)
		if selected then
			cell.forceHover(true)
		end
	end
	return cell
end
function Screen.create(request: (string, any?, number?) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name = "MerchantShop"
	gui.AutoLocalize = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 65
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local shade = Instance.new("TextButton")
	shade.Name = "Backdrop"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.fromHex("172637")
	shade.BackgroundTransparency = 0.35
	shade.AutoButtonColor = false
	shade.Modal = true
	shade.Text = ""
	shade.Parent = gui
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(1210, 770)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	style(panel, "FFF7D9", "F9E5A6", 26)
	panel.Parent = shade
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local split = Instance.new("Frame")
	split.Name = "Materials"
	split.BackgroundTransparency = 1
	split.Size = UDim2.fromOffset(Materials.width, Materials.height)
	split.AnchorPoint = Vector2.new(0.5, 0.5)
	split.Position = UDim2.fromScale(0.5, 0.5)
	split.Parent = shade
	local splitScale = Instance.new("UIScale")
	splitScale.Parent = split
	local surface = Instance.new("Frame")
	surface.BackgroundTransparency = 1
	surface.Size = UDim2.fromScale(1, 1)
	surface.Parent = split
	local function resize()
		splitScale.Scale =
			math.min(shade.AbsoluteSize.X / (Materials.width + 32), shade.AbsoluteSize.Y / (Materials.height + 30))
		scale.Scale = math.min(shade.AbsoluteSize.X / 1260, shade.AbsoluteSize.Y / 814)
	end
	shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	local content = Instance.new("Frame")
	content.BackgroundTransparency = 1
	place(content, panel, 0, 0, 1210, 770)
	local page, selected, amount = 1, 1, 1
	local activeId = nil
	local close = function() end
	local function render(view: any)
		content:ClearAllChildren()
		surface:ClearAllChildren()
		local materials = view.id == "materials"
		panel.Visible = not materials
		split.Visible = materials
		if materials then
			Materials.render(surface, view, selected, amount, close, request, function(index: number, quantity: number)
				selected = index
				amount = quantity
				render(view)
			end)
			return
		end
		local selling = view.id == "buyer"
		local rows = view.rows
		local row = rows[selected]
		local pages = math.max(1, math.ceil(#rows / 18))
		local function changePage(delta: number)
			page = math.clamp(page + delta, 1, pages)
			selected = (page - 1) * 18 + 1
			amount = 1
			render(view)
		end
		label(content, 27, 18, 465, 66, tr(view.id), 35, true).TextXAlignment = Enum.TextXAlignment.Left
		if not selling then
			label(content, 500, 25, 206, 50, tr("level" .. view.level), 20)
		end
		amountLine(content, 740, 24, 353, 52, tr("wallet"), view.money, 23)
		button(content, 1125, 26, 52, 50, "×", "red", close)
		label(content, 28, 96, 430, 48, tr(if selling then "bag" else "stock"), 26, true).TextXAlignment =
			Enum.TextXAlignment.Left
		if selling then
			label(content, 445, 99, 160, 42, Text.number(#rows) .. " / " .. Text.number(view.capacity), 19)
		end
		if pages > 1 then
			button(content, 610, 98, 46, 42, "‹", "gray", function()
				changePage(-1)
			end)
			label(content, 660, 98, 90, 42, Text.number(page) .. " / " .. Text.number(pages), 18)
			button(content, 754, 98, 46, 42, "›", "gray", function()
				changePage(1)
			end)
		end
		for i = 0, 17 do
			local index = (page - 1) * 18 + i + 1
			local item = rows[index]
			local x, y = 31 + (i % 6) * 131, 161 + math.floor(i / 6) * 129
			local cell = icon(content, x, y, 116, item and item.stack, index == selected)
			if item then
				local price = U.Frame(cell.instance, "Price", 5, 82, 106, 26, Color3.new(1, 1, 1))
				if item.locked then
					label(price, 0, 0, 106, 26, tr("locked"), 17)
				else
					U.Money(price, 0, 0, 106, 26, item.price, 17)
				end
				price.ZIndex = 12
				price.BackgroundTransparency = 0.1
				price.BackgroundColor3 = Color3.new(1, 1, 1)
				if index == selected then
					local glow = Instance.new("UIStroke")
					glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					glow.Color = Color3.new(1, 1, 1)
					glow.Thickness = 5
					glow.Parent = cell.instance
				end
				cell.activated:Connect(function()
					selected = index
					amount = 1
					render(view)
				end)
			end
		end
		local details = Instance.new("Frame")
		details.Name = "Details"
		place(details, content, 834, 107, 345, 442)
		style(details, "FFFAE6", "FFF4D1", 18)
		if row then
			local stack = row.stack
			local def = Items.byId[stack.id]
			icon(details, 103, 15, 138, stack)
			label(details, 12, 158, 321, 54, Text.get(def.nameKey), 26, true)
			local info = if row.locked
				then tr("locked")
				elseif def.rank then tr("tier") .. " " .. Text.number(def.rank)
				else ""
			label(details, 10, 212, 325, 31, info, 18)
			local shown = row.price
			local key = if selling then "offer" else "price"
			if not selling and def.kind == "ammo" then
				shown = Shop.price(def, amount)
				key = "pay"
			end
			amountLine(details, 10, 249, 325, 43, tr(key), shown, 20)
			if selling then
				label(details, 10, 301, 325, 48, tr("amount") .. "    " .. Text.number(stack.count), 20)
			else
				button(details, 22, 303, 55, 48, "−", "gray", function()
					amount = math.max(1, amount - 1)
					render(view)
				end)
				label(details, 80, 301, 185, 48, Text.number(amount), 24)
				button(details, 267, 303, 55, 48, "+", "gray", function()
					amount = math.min(def.stack, amount + 1)
					render(view)
				end)
			end
			if selling and stack.magAmmo and (stack.mag or 0) > 0 then
				button(details, 20, 370, 305, 54, tr("empty_gun"), "blue", function()
					request("unload", stack.uid)
				end)
			elseif (row.price > 0 or (selling and row.canStage)) and not row.locked then
				button(details, 20, 370, 305, 54, tr(if selling then "stage" else "add"), "blue", function()
					request("add", if selling then stack.uid else stack.id, amount)
				end)
			else
				label(
					details,
					10,
					370,
					325,
					54,
					tr(
						if row.locked
							then "locked"
							elseif (stack.mag or 0) > 0 or stack.attachments then "unload"
							else "blocked"
					),
					18
				)
			end
		else
			label(details, 15, 184, 315, 64, tr("empty"), 24)
		end
		label(content, 30, 580, 310, 50, tr(if selling then "tray" else "cart"), 26, true).TextXAlignment =
			Enum.TextXAlignment.Left
		label(content, 305, 580, 490, 50, tr(if selling then "undo" else "remove"), 17).TextXAlignment =
			Enum.TextXAlignment.Right
		local tray = Instance.new("ScrollingFrame")
		tray.Name = "Tray"
		place(tray, content, 24, 631, 787, 124)
		tray.BackgroundTransparency = 1
		tray.ScrollingDirection = Enum.ScrollingDirection.X
		tray.CanvasSize = UDim2.fromOffset(math.max(0, #view.tray * 97 + 8), 0)
		tray.ScrollBarThickness = 7
		for i = 1, math.max(8, #view.tray) do
			local x = 8 + (i - 1) * 97
			local stack = view.tray[i]
			icon(tray, x, 13, 85, stack)
			if stack then
				local remove = button(tray, x + 62, 4, 31, 31, "×", "red", function()
					request("remove", i, nil)
				end)
				remove.ZIndex = 15
			end
		end
		tray.CanvasPosition = Vector2.new(math.max(0, #view.tray * 97 - 779), 0)
		amountLine(content, 832, 579, 348, 52, tr(if selling then "receive" else "pay"), view.total, 23)
		button(
			content,
			837,
			655,
			338,
			62,
			tr(if selling then "sell" else "buy"),
			if view.total <= 0 then "gray" else "green",
			function()
				if view.total > 0 then
					request("confirm", nil, nil)
				end
			end
		)
		if view.message then
			label(content, 808, 721, 390, 39, tr(view.message), 17)
		end
	end
	return {
		onClose = function(fn)
			close = fn
		end,
		hide = function()
			gui.Enabled = false
			activeId = nil
			content:ClearAllChildren()
			surface:ClearAllChildren()
		end,
		show = function(view)
			if activeId ~= view.id then
				page, selected = 1, 1
			end
			activeId = view.id
			amount = 1
			selected = math.clamp(selected, 1, math.max(1, #view.rows))
			page = math.ceil(selected / 18)
			gui.Enabled = true
			resize()
			render(view)
		end,
	}
end
return Screen

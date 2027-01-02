--!strict
-- CX-063. Shared purchase and sale layout.
local Shared = game:GetService("ReplicatedStorage").Shared
local Items = require(Shared.Data.Items)
local Shop = require(Shared.Systems.Shop)
local Text = require(Shared.Util.Text)
local Stats = require(script.Parent.ShopGunStats)
local Bag = require(script.Parent.BagScreen)
local T = require(script.Parent.UITheme)
local U = require(script.Parent.UIComponents)
local P, B = T.Palette, T.Button
local Filter = require(Shared.View.ShopFilter)
local ScrollList = require(script.Parent.ScrollList)
local TopbarGap = require(script.Parent.TopbarGap)
local Toolbar = require(script.Parent.ShopToolbar)
local Compact = require(script.Parent.CompactShop)
local Materials = { width = 1214, height = 618, smallWidth = Compact.width, smallHeight = 392 }

local function tr(key: string): string
	return Text.get(`shop.{key}`)
end

local function window(root: Frame, key: string, x: number, width: number)
	local host = U.Frame(root, key, x, 0, width, Materials.height, P.ChassisBg)
	host.BackgroundTransparency = 1
	local header, body = U.Window(host, width, Materials.height, 44)
	U.Label(
		header,
		20,
		3,
		if key == "details" then width - 40 else width - 90,
		42,
		tr(key),
		30,
		P.TextLight,
		T.Typography.Title
	).TextXAlignment =
		Enum.TextXAlignment.Left
	return header, body
end

local function left(parent: Instance, x: number, y: number, w: number, h: number, value: string, size: number)
	local label = U.Label(parent, x, y, w, h, value, size, P.TextDark, T.Typography.Bold)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end

function Materials.render(
	root: Frame,
	view: any,
	selected: number,
	amount: number,
	filters: Filter.State,
	small: boolean,
	menu: string,
	scroll: ScrollList.Memory,
	close: () -> (),
	request: (string, any?, number?) -> (),
	update: (number, number, string?) -> ()
)
	local selling = view.id == "buyer"
	local stock
	if small then
		local host = U.Frame(root, view.id, 0, 0, Compact.stockWidth, 392, P.ChassisBg)
		host.BackgroundTransparency = 1
		local stockHead, body = U.Window(host, Compact.stockWidth, 392, 56)
		local title =
			U.Label(stockHead, 14, 6, Compact.stockWidth - 28, 48, tr(view.id), 23, P.TextLight, T.Typography.Title)
		title.TextXAlignment = Enum.TextXAlignment.Left
		TopbarGap.avoid(title)
		stock = body
	else
		local _, body = window(root, view.id, 0, 514)
		stock = body
	end
	local rows, cats, subs, tiers = Filter.select(view.rows, filters)
	selected = math.clamp(selected, 1, math.max(1, #rows))
	local columns = if small then 3 else 4
	local visible = if small then 2 else 3 -- số hàng thấy một lúc
	local width = if small then Compact.stockWidth - 16 else 498
	local top = if small then 42 else 55
	if selling then
		left(
			stock,
			12,
			2,
			width - 24,
			top - 5,
			tr("bag") .. "  " .. Text.number(view.used or #rows) .. " / " .. Text.number(view.capacity),
			20
		)
	else
		top = Toolbar.draw(stock, width, small, filters, menu, cats, subs, tiers, function(key, changed)
			if changed then
				scroll.y = 0
				update(1, 1, key)
			else
				update(selected, amount, key)
			end
		end)
	end
	local gridHeight = (if small then 294 else 528) - top
	local grid = U.Tray(stock, 10, top, width - 20, gridHeight)
	local stride = math.floor((gridHeight - 6) / visible)
	local bar = if small then 16 else 12
	local lines = math.ceil(#rows / columns)
	-- Chừa chỗ cho thanh kéo bên phải, kể cả khi ít hàng, để ô không đổi cỡ theo bộ lọc.
	local pitch = math.floor((width - 26 - bar) / columns)
	local slotHeight = stride - 15
	local slotWidth = pitch - 16
	local footer = if small then 21 else 28
	local function drawSlot(holder: GuiObject, y: number, line: number, column: number)
		local index = (line - 1) * columns + column
		local item = rows[index]
		local slot = U.ItemSlot(
			holder,
			11 + (column - 1) * pitch,
			y,
			slotHeight,
			if item then Bag.viewOf(item.stack) else nil,
			footer,
			index == selected,
			false,
			slotWidth
		)
		if item then
			if item.locked then
				U.Label(slot, 2, slotHeight - footer - 4, slotWidth - 4, footer, tr("locked"), 14)
			else
				U.Money(
					slot,
					2,
					slotHeight - footer - 4,
					slotWidth - 4,
					footer,
					item.price,
					if small then 15 else 18,
					P.TextDark
				)
			end
			if selling and item.stack.count > 1 then
				U.Label(slot, 3, 3, slotWidth - 6, 20, "×" .. Text.number(item.stack.count), 16).TextXAlignment =
					Enum.TextXAlignment.Right
			end
			local hit = Instance.new("TextButton")
			hit.Name = item.stack.id
			hit.Text = ""
			hit.BackgroundTransparency = 1
			hit.Size = UDim2.fromScale(1, 1)
			hit.ZIndex = 6
			hit.Parent = slot
			hit.Activated:Connect(function()
				update(index, 1)
			end)
		end
	end
	local gridFrame = ScrollList.create(
		grid,
		0,
		2,
		width - 20,
		gridHeight - 4,
		bar,
		if lines > visible then 8 + lines * stride else 0,
		scroll
	)
	-- Ít hàng thì vẫn vẽ ô trống cho đủ khung.
	ScrollList.rows(gridFrame, math.max(lines, visible), 8, stride, gridHeight - 4, function(holder, line)
		for column = 1, columns do
			drawSlot(holder, 0, line, column)
		end
	end)
	local row = rows[selected]
	if small then
		Compact.draw(root, view, row, amount, close, request, function(value)
			update(selected, value)
		end)
		return
	end
	local _, detail = window(root, "details", 529, 320)
	local header, cart = window(root, if selling then "tray" else "cart", 864, 350)
	U.Button(header, "Close", 286, 7, 42, 39, "×", B.Danger, close, 29)
	if row then
		local def = Items.byId[row.stack.id]
		local card = U.Card(detail, 18, 17, 268, 366)
		local gun = def.kind == "gun" and not selling
		if gun then
			Stats.draw(card, row.stack, false, 55)
		end
		local preview = U.ItemSlot(
			card,
			if gun then 5 else 30,
			if gun then 45 else 10,
			if gun then 130 else 208,
			Bag.viewOf(row.stack),
			0,
			false,
			true
		)
		local outline = preview:FindFirstChildOfClass("UIStroke")
		if outline then
			outline.Enabled = false
		end
		U.Label(card, 8, 232, 252, 38, Text.get(def.nameKey), 26, P.TextDark, T.Typography.Title)
		U.Label(card, 8, 270, 252, 27, tr("tier") .. " " .. Text.number(def.rank or 1), 18, P.TextMutedDark)
		local ammo = not selling and def.kind == "ammo"
		U.Label(card, 12, 309, 141, 42, tr(if selling then "offer" elseif ammo then "pay" else "price"), 21).TextXAlignment =
			Enum.TextXAlignment.Right
		U.Money(
			card,
			163,
			309,
			96,
			42,
			if ammo then Shop.price(def, amount) else row.price,
			22,
			P.TextDark,
			Enum.TextXAlignment.Left
		)
		if selling then
			U.Label(detail, 18, 404, 268, 48, tr("amount") .. "   " .. Text.number(row.stack.count), 21)
			if row.stack.magAmmo and (row.stack.mag or 0) > 0 then
				U.Button(detail, "Unload", 18, 468, 268, 54, tr("empty_gun"), B.Secondary, function()
					request("unload", row.stack.uid)
				end, 21)
			elseif row.canStage or row.price > 0 then
				U.Button(detail, "Stage", 18, 468, 268, 54, tr("stage"), B.Secondary, function()
					request("add", row.stack.uid, row.stack.count)
				end, 21)
			else
				U.Label(
					detail,
					18,
					468,
					268,
					54,
					tr(if row.stack.attachments or (row.stack.mag or 0) > 0 then "unload" else "blocked"),
					18
				)
			end
		elseif row.locked then
			U.Label(detail, 18, 400, 268, 32, tr("standing"), 21)
			U.Label(
				detail,
				18,
				438,
				268,
				32,
				Text.get("shop.current_standing", { rank = tr("level" .. view.level) }),
				18
			)
			U.Label(
				detail,
				18,
				476,
				268,
				32,
				Text.get("shop.required_standing", { rank = tr("level" .. Shop.required(def.id)) }),
				18
			)
		else
			if gun and def.stack == 1 then
				U.Label(detail, 18, 404, 268, 48, tr("inspect"), 19, P.TextMutedDark)
			else
				local function adjust(delta: number)
					local value = math.clamp(amount + delta, 1, def.stack)
					if value ~= amount then
						update(selected, value)
					end
				end
				U.Button(detail, "Minus", 18, 404, 48, 48, "−", B.Neutral, function()
					adjust(-1)
				end, 28)
				local count = U.Tray(detail, 76, 404, 152, 48)
				U.Label(count, 4, 0, 144, 48, Text.number(amount), 23)
				U.Button(detail, "Plus", 238, 404, 48, 48, "+", B.Neutral, function()
					adjust(1)
				end, 28)
			end
			U.Button(detail, "Add", 18, 468, 268, 54, tr("add"), B.Secondary, function()
				request("add", row.stack.id, amount)
			end, 23)
		end
	else
		U.Label(detail, 18, 200, 268, 60, tr("empty"), 22)
	end

	local wallet = U.HeaderPill(cart, "Wallet", 18, 17, 298, 48)
	U.Label(wallet, 12, 0, 104, 48, tr("wallet"), 21, P.TextLight).TextXAlignment = Enum.TextXAlignment.Left
	U.Money(wallet, 118, 0, 168, 48, view.money, 22, P.BtnSecondary, Enum.TextXAlignment.Right)
	local height = if view.message then 272 else 315
	local well = U.Tray(cart, 18, 80, 298, height)
	local list = Instance.new("ScrollingFrame")
	list.Name = "Lines"
	list.Size = UDim2.fromOffset(294, height - 8)
	list.Position = UDim2.fromOffset(2, 4)
	list.BorderSizePixel = 0
	list.BackgroundTransparency = 1
	list.ScrollBarThickness = 5
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.CanvasSize = UDim2.fromOffset(0, #view.tray * 86 + 12)
	list.Parent = well
	if #view.tray == 0 then
		U.Label(list, 10, 125, 274, 44, tr(if selling then "sale_empty" else "cart_empty"), 19, P.TextMutedDark)
	end
	-- Use the unit prices in this server snapshot, including any active Dev overrides.
	local prices: { [string]: number } = {}
	for _, item in view.rows do
		prices[item.stack.id] = item.price
	end
	for i, stack in view.tray do
		local line = U.Card(list, 9, 7 + (i - 1) * 86, 272, 74)
		local art = U.ItemSlot(line, 4, 6, 60, Bag.viewOf(stack), 0, false, true)
		local edge = art:FindFirstChildOfClass("UIStroke")
		if edge then
			edge.Enabled = false
		end
		left(line, 70, 7, 150, 30, Text.get(Items.byId[stack.id].nameKey), 18)
		local price = prices[stack.id]
		if selling and Items.byId[stack.id].kind ~= "ammo" then
			left(line, 70, 36, 65, 30, "×" .. Text.number(stack.count), 16)
			U.Money(line, 134, 36, 85, 30, Shop.offer(stack), 16, P.TextDark, Enum.TextXAlignment.Right)
		elseif Items.byId[stack.id].kind == "ammo" then
			left(line, 70, 36, 150, 30, tr("amount") .. "  " .. Text.number(stack.count), 16)
		elseif price then
			left(line, 70, 36, 84, 30, Text.number(stack.count) .. " × " .. Text.number(price) .. " =", 16).TextColor3 =
				P.TextMutedDark
			U.Money(line, 156, 36, 74, 30, stack.count * price, 16, P.TextDark, Enum.TextXAlignment.Left)
		end
		U.Button(line, "Remove", 229, 18, 36, 36, "×", B.Neutral, function()
			request("remove", i, nil)
		end, 21)
	end
	list.CanvasPosition = Vector2.new(0, math.max(0, #view.tray * 86 + 20 - height))
	left(cart, 18, 406, 159, 48, tr(if selling then "receive" else "pay"), 24)
	U.Money(cart, 177, 406, 139, 48, view.total, 24, P.TextDark, Enum.TextXAlignment.Right)
	U.Button(
		cart,
		"Buy",
		18,
		468,
		298,
		54,
		tr(if selling then "sell" else "buy"),
		if view.total > 0 then B.Confirm else B.Neutral,
		function()
			if view.total > 0 then
				request("confirm", nil, nil)
			end
		end,
		22
	)
	if view.message then
		local banner = U.HeaderPill(cart, "Message", 18, 360, 298, 36)
		banner.ZIndex = 10
		U.Label(banner, 8, 0, 282, 36, tr(view.message), 19, P.TextLight)
	end
end
return Materials

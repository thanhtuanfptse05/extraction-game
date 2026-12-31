--!strict
-- CX-063. Shared purchase and sale layout.
local Shared = game:GetService("ReplicatedStorage").Shared
local Items = require(Shared.Data.Items)
local Shop = require(Shared.Util.Shop)
local Text = require(Shared.Util.Text)
local Bag = require(script.Parent.BagScreen)
local T = require(script.Parent.UITheme)
local U = require(script.Parent.UIComponents)
local P, B = T.Palette, T.Button
local Filter = require(Shared.Util.ShopFilter)
local PAGE = 12
local Materials = { width = 1214, height = 618 }

local function tr(key: string): string
	return Text.get(`shop.{key}`)
end

local function window(root: Frame, key: string, x: number, width: number)
	local host = U.Frame(root, key, x, 0, width, Materials.height, P.ChassisBg)
	host.BackgroundTransparency = 1
	local header, body = U.Window(host, width, Materials.height, 44)
	U.Label(header, 20, 3, width - 90, 42, tr(key), 30, P.TextLight, T.Typography.Title).TextXAlignment =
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
	menu: string?,
	close: () -> (),
	request: (string, any?, number?) -> (),
	update: (number, number, string?) -> ()
)
	local selling = view.id == "buyer"
	local _, stock = window(root, view.id, 0, 514)
	local _, detail = window(root, "details", 529, 320)
	local header, cart = window(root, if selling then "tray" else "cart", 864, 350)
	U.Button(header, "Close", 286, 7, 42, 39, "×", B.Danger, close, 29)

	local rows, cats, subs, tiers = Filter.select(view.rows, filters)
	selected = math.clamp(selected, 1, math.max(1, #rows))
	local page = math.ceil(selected / PAGE)
	local pages = math.max(1, math.ceil(#rows / PAGE))
	local single = next(cats)
	if single and next(cats, single) then
		single = nil
	end
	local function name(key: string): string
		return tr("filter." .. key)
	end
	if selling then
		left(stock, 18, 15, 264, 42, tr("bag") .. "  " .. Text.number(#rows) .. " / " .. Text.number(view.capacity), 24)
	else
		local active = filters.tier ~= 0 or filters.sort ~= "default"
		local category = if single == "material"
			then (if filters.tier == 0 then name("all") else tr("tier") .. " " .. Text.number(filters.tier))
			elseif filters.sub == "all" then name(single or filters.category)
			else name(filters.sub)
		U.Button(
			stock,
			"Category",
			18,
			14,
			151,
			44,
			category .. "  " .. (if menu == "category" then "−" else "+"),
			if filters.category ~= "all" or menu == "category" then B.Secondary else B.Neutral,
			function()
				update(selected, amount, if menu == "category" then "" else "category")
			end,
			19
		)
		U.Button(
			stock,
			"Filters",
			177,
			14,
			116,
			44,
			name("filter")
				.. (if filters.tier > 0 and single ~= "material" then " (" .. Text.number(filters.tier) .. ")" else ""),
			if active or menu == "filter" then B.Secondary else B.Neutral,
			function()
				update(selected, amount, if menu == "filter" then "" else "filter")
			end,
			19
		)
	end
	local function go(delta: number)
		local target = page + delta
		if target >= 1 and target <= pages then
			update((target - 1) * PAGE + 1, 1)
		end
	end
	U.Button(stock, "Previous", 310, 15, 42, 40, "‹", B.Neutral, function()
		go(-1)
	end, 28)
	U.Label(stock, 355, 15, 80, 40, Text.number(page) .. " / " .. Text.number(pages), 20)
	U.Button(stock, "Next", 438, 15, 42, 40, "›", B.Neutral, function()
		go(1)
	end, 28)
	local grid = U.Tray(stock, 18, 70, 462, 452)
	if menu == "category" or menu == "filter" then
		local function choices(options: { string }, current: string, y: number, choose: (string) -> ())
			for i, key in options do
				local index = i - 1
				U.Button(
					grid,
					"Choose_" .. key,
					13 + (index % 3) * 148,
					y + math.floor(index / 3) * 52,
					140,
					44,
					name(key),
					if key == current then B.Secondary else B.Neutral,
					function()
						choose(key)
					end,
					18
				)
			end
		end
		local function keys(set: { [string]: boolean }, first: string): { string }
			local options = {}
			for key in set do
				table.insert(options, key)
			end
			table.sort(options)
			table.insert(options, 1, first)
			return options
		end
		if menu == "category" and single == "med" then
			left(grid, 15, 12, 420, 32, name("type"), 22)
			choices(
				{ "all", "aid", "booster", "tube" },
				if filters.sub == "all" then "all" else filters.sub,
				56,
				function(k)
					filters.category = "med"
					filters.sub = k
					filters.tier = 0
					update(1, 1)
				end
			)
		elseif menu == "category" and single ~= "material" then
			left(grid, 15, 10, 430, 32, name("category"), 22)
			choices(keys(cats, "all"), filters.category, 50, function(k)
				filters.category = k
				filters.tier = 0
				filters.sub = "all"
				update(1, 1, if k == "gun" or k == "attachment" or k == "ammo" or k == "med" then "category" else "")
			end)
			if next(subs) then
				left(grid, 15, 165, 430, 32, name("type"), 22)
				choices(keys(subs, "any"), if filters.sub == "all" then "any" else filters.sub, 205, function(k)
					filters.sub = if k == "any" then "all" else k
					filters.tier = 0
					update(1, 1)
				end)
			end
		else
			left(grid, 15, 12, 410, 32, tr("tier"), 22)
			local levels = { 0 }
			for tier in tiers do
				table.insert(levels, tier)
			end
			table.sort(levels)
			for i, tier in levels do
				local index = i - 1
				U.Button(
					grid,
					"Tier_" .. tier,
					13 + (index % 4) * 111,
					53 + math.floor(index / 4) * 53,
					103,
					44,
					if tier == 0 then name("any") else tr("tier") .. " " .. Text.number(tier),
					if tier == filters.tier then B.Secondary else B.Neutral,
					function()
						filters.tier = tier
						update(1, 1, "filter")
					end,
					18
				)
			end
			left(grid, 15, 176, 430, 32, name("sort"), 22)
			choices({ "default", "low", "high" }, filters.sort, 218, function(k)
				filters.sort = k
				update(1, 1, "filter")
			end)
		end
		U.Button(grid, "Reset", 13, 382, 141, 53, name("reset"), B.Neutral, function()
			filters.category = "all"
			filters.sub = "all"
			filters.tier = 0
			filters.sort = "default"
			update(1, 1)
		end, 20)
		U.Button(
			grid,
			"Apply",
			163,
			382,
			284,
			53,
			name("show") .. " (" .. Text.number(#rows) .. ")",
			B.Confirm,
			function()
				update(selected, amount)
			end,
			21
		)
	else
		for pos = 0, PAGE - 1 do
			local index = (page - 1) * PAGE + pos + 1
			local item = rows[index]
			local slot = U.ItemSlot(
				grid,
				15 + pos % 4 * 112,
				15 + math.floor(pos / 4) * 146,
				130,
				if item then Bag.viewOf(item.stack) else nil,
				29,
				index == selected,
				false,
				96
			)
			if item then
				if item.locked then
					U.Label(slot, 4, 97, 88, 24, tr("locked"), 14)
				else
					U.Money(slot, 2, 96, 92, 25, item.price, 18, P.TextDark)
				end
				if selling and item.stack.count > 1 then
					U.Label(slot, 3, 3, 90, 20, "×" .. Text.number(item.stack.count), 16).TextXAlignment =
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
	end
	local row = rows[selected]
	if row then
		local def = Items.byId[row.stack.id]
		local card = U.Card(detail, 18, 17, 268, 366)
		local preview = U.ItemSlot(card, 30, 10, 208, Bag.viewOf(row.stack), 0, false, true)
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

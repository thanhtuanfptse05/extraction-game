--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Text = require(Shared.Util.Text)
local Filter = require(Shared.View.ShopFilter)
local U = require(script.Parent.UIComponents)
local B = require(script.Parent.UITheme).Button
local P = require(script.Parent.UITheme).Palette
local ScrollList = require(script.Parent.ScrollList)
local Toolbar = {}
local INLINE = { category = 4, type = 4, tier = 8 } -- nhiều lựa chọn hơn thì thành danh sách thả xuống (D-179)

local ARROW = 14 -- bề rộng chừa cho mũi tên xuống trong nút

local function keys(set: { [string]: boolean })
	local result: { string } = {}
	for key in set do
		table.insert(result, key)
	end
	local priority: { [string]: number } =
		{ gun = 1, attachment = 2, ammo = 3, helmet = 1, armor = 2, rifle = 1, pistol = 2, sight = 1 }
	table.sort(result, function(a, b)
		local pa, pb = priority[a] or 10, priority[b] or 10
		if pa == pb then
			return a < b
		end
		return pa < pb
	end)
	table.insert(result, 1, "all")
	return result
end

function Toolbar.draw(
	stock: Frame,
	w: number,
	small: boolean,
	state: Filter.State,
	menu: string,
	cats: { [string]: boolean },
	subs: { [string]: boolean },
	tiers: { [number]: boolean },
	refresh: (string, boolean) -> ()
)
	local function name(key: string)
		if small and key == "attachment" then
			return Text.get("shop.filter.parts")
		end
		if small and key == "mg" then
			return Text.get("shop.filter.mg_short")
		end
		return Text.get(`shop.filter.{key}`)
	end
	local h = if small then 44 else 38
	local child = if small then 34 else h
	local hit = if small then 46 else nil
	local x = 10
	local single = next(cats)
	if single and next(cats, single) then
		single = nil
	end
	local category = single or state.category
	local kind = category == "med" or next(subs) ~= nil
	local function toggle(key: string)
		refresh(if menu == key then "" else key, false)
	end
	local function optionsOf(mode: string): { string }
		if mode == "category" then
			return keys(cats)
		elseif mode == "type" then
			return if category == "med" and not next(subs) then { "all", "aid", "booster", "tube" } else keys(subs)
		elseif mode ~= "tier" then
			return {}
		end
		local levels = { 0 }
		for tier in tiers do
			table.insert(levels, tier)
		end
		table.sort(levels)
		local result: { string } = {}
		for _, level in levels do
			table.insert(result, tostring(level))
		end
		return result
	end
	local function drops(mode: string): boolean
		return #optionsOf(mode) > (INLINE :: { [string]: number })[mode]
	end
	local function button(key: string, width: number, label: string, active: boolean, callback: () -> ())
		local root = U.Button(
			stock,
			key,
			x,
			8,
			width,
			h,
			label,
			if active then B.Secondary else B.Neutral,
			callback,
			if small then 16 else 18,
			if small then 50 else nil
		)
		if (key == "Category" or key == "Type") and drops(key:lower()) then
			-- Mũi tên xuống của nút có danh sách thả: font không có ký tự ▾, nên lật ▲ (đã thấy hiện đúng).
			local caption = root:FindFirstChild("Caption", true)
			if caption and caption:IsA("TextLabel") then
				caption.Size -= UDim2.fromOffset(ARROW, 0)
				local mark =
					U.Label(caption.Parent :: Instance, width - ARROW - 6, 0, ARROW, h, "▲", 11, caption.TextColor3)
				mark.Name = "Arrow"
				mark.Rotation = 180
				mark.ZIndex = caption.ZIndex
				mark.TextXAlignment = Enum.TextXAlignment.Center
				mark.TextYAlignment = Enum.TextYAlignment.Center
			end
		end
		x += width + 7
	end
	local showCategory = single == nil
	local free = w - 20 - 3 * 7 - 68 - 78 - 62
	if showCategory then
		button(
			"Category",
			if kind then math.floor(free / 2) - 4 else free,
			name(state.category),
			state.category ~= "all" or menu == "category",
			function()
				toggle("category")
			end
		)
	end
	if kind then
		button(
			"Type",
			if showCategory then math.floor(free / 2) - 4 else free,
			(if state.sub == "all" then name(if single then "all" else "type") else name(state.sub)),
			state.sub ~= "all" or menu == "type",
			function()
				toggle("type")
			end
		)
	elseif single then
		U.Label(stock, x, 8, free, h, name(single), 17)
		x += free + 7
	end
	button(
		"Tier",
		68,
		Text.get("shop.tier") .. (if state.tier == 0 then "" else " " .. Text.number(state.tier)),
		state.tier ~= 0 or menu == "tier",
		function()
			toggle("tier")
		end
	)
	button(
		"Sort",
		78,
		name("price") .. (if state.sort == "low" then " ↑" elseif state.sort == "high" then " ↓" else ""),
		state.sort ~= "default",
		function()
			state.sort = if state.sort == "default" then "low" elseif state.sort == "low" then "high" else "default"
			refresh("", true)
		end
	)
	button("Reset", 62, name("reset"), false, function()
		state.category, state.sub, state.tier, state.sort = "all", "all", 0, "default"
		refresh("", true)
	end)
	local options = optionsOf(menu)
	if #options == 0 then
		return h + 18
	end
	local function choose(key: string)
		if menu == "tier" then
			state.tier = tonumber(key) or 0
		elseif menu == "type" then
			state.category = category
			state.sub = key
			state.tier = 0
		else
			state.category = key
			state.sub = "all"
			state.tier = 0
		end
		refresh("", true)
	end
	local function look(key: string): (boolean, string)
		if menu == "tier" then
			local level = tonumber(key) or 0
			return level == state.tier, if level == 0 then name("any") else Text.number(level)
		end
		return key == (if menu == "type" then state.sub else state.category), name(key)
	end
	local y = h + (if small then 19 else 16)
	if drops(menu) then
		-- Danh sách thả xuống đè lên lưới hàng (bản vẽ GĐ4-2 B).
		local line = if small then 40 else 38
		local shown = math.min(#options, if small then 4.5 else 7.5)
		local height = math.floor(shown * line) + 8
		local panel = U.Frame(stock, "Dropdown", 10, h + 14, w - 20, height, P.CardBg, 8, P.InkBorder, 2)
		panel.ZIndex = 30
		panel.Active = true
		local at = table.find(options, if menu == "type" then state.sub else state.category) or 1
		local bar = if small then 16 else 12
		local list = ScrollList.create(
			panel,
			4,
			4,
			w - 28,
			height - 8,
			bar,
			#options * line,
			{ y = math.max(0, (at - 2) * line) }
		)
		for index, key in options do
			local active, label = look(key)
			local row = Instance.new("TextButton")
			row.Name = "Choose_" .. key
			row.Text = ""
			row.AutoLocalize = false
			row.BorderSizePixel = 0
			row.BackgroundColor3 = if active then P.BtnSecondary else P.CardBg
			row.Position = UDim2.fromOffset(2, (index - 1) * line + 1)
			row.Size = UDim2.fromOffset(w - 28 - bar - 12, line - 2)
			row.Parent = list
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 6)
			corner.Parent = row
			U.Label(row, 12, 0, w - 28 - bar - 36, line - 2, label, if small then 17 else 18).TextXAlignment =
				Enum.TextXAlignment.Left
			row.Activated:Connect(function()
				choose(key)
			end)
		end
		return h + 18
	end
	local span = math.floor((w - 13) / #options)
	for index, key in options do
		local active, label = look(key)
		U.Button(
			stock,
			(if menu == "tier" then "Tier_" else "Choose_") .. key,
			10 + (index - 1) * span,
			y,
			span - 7,
			child,
			label,
			if active then B.Secondary else B.Neutral,
			function()
				choose(key)
			end,
			if small then 14 else 17,
			hit
		)
	end
	return y + child + 10
end
return Toolbar

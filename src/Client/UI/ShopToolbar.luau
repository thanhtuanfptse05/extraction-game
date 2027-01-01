--!strict
local Shared = game:GetService("ReplicatedStorage").Shared
local Text = require(Shared.Util.Text)
local Filter = require(Shared.Util.ShopFilter)
local U = require(script.Parent.UIComponents)
local B = require(script.Parent.UITheme).Button
local Toolbar = {}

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
		refresh(if menu:split(":")[1] == key then "" else key, false)
	end
	local function button(key: string, width: number, label: string, active: boolean, callback: () -> ())
		U.Button(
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
		x += width + 7
	end
	local showCategory = single == nil
	local free = w - 20 - 3 * 7 - 68 - 78 - 62
	if showCategory then
		button(
			"Category",
			if kind then math.floor(free / 2) - 4 else free,
			name(state.category),
			state.category ~= "all" or menu:sub(1, 8) == "category",
			function()
				toggle("category")
			end
		)
	end
	if kind then
		button(
			"Type",
			if showCategory then math.floor(free / 2) - 4 else free,
			if state.sub == "all" then name(if single then "all" else "type") else name(state.sub),
			state.sub ~= "all" or menu:sub(1, 4) == "type",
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
		state.tier ~= 0 or menu:sub(1, 4) == "tier",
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
	local mode, offset = menu:match("^(%a+):?(%d*)$")
	local first = tonumber(offset) or 1
	local options = {}
	if mode == "category" then
		options = keys(cats)
	elseif mode == "type" then
		options = if category == "med" and not next(subs) then { "all", "aid", "booster", "tube" } else keys(subs)
	elseif mode == "tier" then
		local levels = { 0 }
		for tier in tiers do
			table.insert(levels, tier)
		end
		table.sort(levels)
		for _, level in levels do
			table.insert(options, tostring(level))
		end
	else
		return h + 18
	end
	local y = h + (if small then 19 else 16)
	local paged = #options > (if mode == "tier" then 6 else 4)
	local count = if paged then 3 else #options
	local arrow = h + 7
	local span = math.floor((w - 13 - (if paged then arrow * 2 else 0)) / count)
	if paged then
		local function move(delta: number)
			local n = first + delta
			if n > #options then
				n = 1
			elseif n < 1 then
				n = 1 + math.floor((#options - 1) / count) * count
			end
			refresh(menu:split(":")[1] .. ":" .. n, false)
		end
		U.Button(stock, "Earlier", 10, y, h, child, "‹", B.Neutral, function()
			move(-count)
		end, if small then 21 else 26, hit)
		U.Button(stock, "More", w - 10 - h, y, h, child, "›", B.Neutral, function()
			move(count)
		end, if small then 21 else 26, hit)
	end
	for i = 0, count - 1 do
		local key = options[first + i]
		if not key then
			break
		end
		local level = tonumber(key) or 0
		local active = if mode == "tier"
			then level == state.tier
			elseif mode == "type" then key == state.sub
			else key == state.category
		local label = if mode == "tier" then (if level == 0 then name("any") else Text.number(level)) else name(key)
		U.Button(
			stock,
			(if mode == "tier" then "Tier_" else "Choose_") .. key,
			10 + (if paged then arrow else 0) + i * span,
			y,
			span - 7,
			child,
			label,
			if active then B.Secondary else B.Neutral,
			function()
				if mode == "tier" then
					state.tier = level
				elseif mode == "type" then
					state.category = category
					state.sub = key
					state.tier = 0
				else
					state.category = key
					state.sub = "all"
					state.tier = 0
				end
				refresh("", true)
			end,
			if small then 14 else 17,
			hit
		)
	end
	return y + child + 10
end
return Toolbar

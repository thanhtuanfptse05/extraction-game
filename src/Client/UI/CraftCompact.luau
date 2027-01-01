--!strict
-- Bảng chế tạo và nâng bàn trên điện thoại (bản vẽ đã duyệt: docs/design/GD4/GD4-che-tao-dien-thoai.png).
-- CraftScreen giữ trạng thái và gọi vào đây khi màn thấp; tệp này chỉ vẽ trong khung 744 x 380.
local Shared = game:GetService("ReplicatedStorage").Shared
local Items = require(Shared.Data.Items)
local Objects = require(Shared.Data.RoomObjects)
local Text = require(Shared.Util.Text)
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local RepairPane = require(script.Parent.RepairPane)
local ScrollList = require(script.Parent.ScrollList)
local P = T.Palette

local Compact = { width = 744, height = 380, header = 38 }

local GREEN = Color3.fromHex("27643B")
local RED = Color3.fromHex("A33123")
local BUTTON_Y, BUTTON_H = 20, 38 -- dưới khe của viền trên
local TOP, TRAY_H = 72, 292
local LEFT_X, LEFT_W = 16, 318
local RIGHT_X, RIGHT_W = 342, 386
local FOOT_Y = TRAY_H - 52
local ROW_H, MATERIAL_H = 54, 38
local BAR = 10 -- bề rộng thanh cuộn

export type State = {
	tab: string,
	selected: string?,
	filter: number,
	batches: number,
	repairPick: string?,
	scroll: ScrollList.Memory, -- chỗ đang cuộn của danh sách công thức
	costScroll: ScrollList.Memory, -- chỗ đang cuộn của bảng nguyên liệu
}
export type Actions = {
	change: (State) -> (), -- đổi trạng thái rồi vẽ lại
	send: (string, string?, number?) -> (),
	close: () -> (),
	repair: (string, string | number) -> (),
	maxBatches: (any, any) -> number,
}

local function tr(key: string, args: { [string]: any }?): string
	return Text.get(`craft.{key}`, args)
end

local function itemName(id: string): string
	return Text.get(Items.byId[id].nameKey)
end

local function with(state: State, changes: { [string]: any }): State
	local copy: any = table.clone(state)
	for key, value in changes do
		copy[key] = value
	end
	return copy
end

-- Nút với cỡ chữ của điện thoại (nút của CraftScreen dùng cỡ chữ cho khung 1190 x 770).
local function button(
	parent: Instance,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	fn: () -> (),
	kind: string?,
	size: number?
)
	local off = kind == "disabled"
	local style = if kind == "green"
		then T.Button.Confirm
		elseif kind == "danger" then T.Button.Danger
		elseif off then T.Button.Disabled
		else T.Button.Neutral
	local b = U.Button(parent, "Action", x, y, w, h, value, style, if off then function() end else fn, size or 16)
	if off then
		b.Interactable = false
	end
end

-- Vật liệu: mỗi dòng một món, "đang có / cần" gộp balo và rương.
local function materials(
	kit: RepairPane.Kit,
	parent: GuiObject,
	cost: { [string]: number },
	owned: any,
	batches: number,
	y: number,
	h: number,
	memory: ScrollList.Memory
)
	local ids = {}
	for id in cost do
		table.insert(ids, id)
	end
	table.sort(ids, function(a, b)
		return itemName(a) < itemName(b)
	end)
	local body = ScrollList.create(parent, 10, y, RIGHT_W - 16, h, BAR, #ids * MATERIAL_H, memory)
	for i, id in ids do
		local top = (i - 1) * MATERIAL_H
		local have, need = owned[id].bag + owned[id].chest, cost[id] * batches
		kit.item(body, id, 0, top + 2, 34)
		kit.text(body, itemName(id), 43, top + 2, 205, 34, 15)
		local count = kit.text(
			body,
			tr("have_need", { have = Text.number(have), need = Text.number(need) }),
			252,
			top + 2,
			106,
			34,
			16,
			true,
			if have >= need then GREEN else RED
		)
		count.TextXAlignment = Enum.TextXAlignment.Right
		if i < #ids then
			U.Frame(body, "Line", 0, top + MATERIAL_H - 1, 358, 1, P.TrayWellBorder)
		end
	end
end

local function recipeRow(
	kit: RepairPane.Kit,
	parent: Instance,
	entry: any,
	status: string,
	locked: boolean,
	chosen: boolean,
	y: number,
	pick: () -> ()
)
	local card = U.Card(parent, 3, y, 288, ROW_H)
	if locked then
		card.BackgroundColor3 = P.TrayWellBg
	end
	if chosen then
		local rim = card:FindFirstChildOfClass("UIStroke")
		if rim then
			rim.Color = P.AccentSelect
			rim.Thickness = 3
		end
	end
	local icon = kit.item(card, entry.id, 7, 6, 42)
	icon.setLocked(locked)
	local muted = if locked then P.TextMutedDark else nil
	kit.text(card, itemName(entry.id), 58, 4, 222, 25, 15, true, muted)
	kit.text(card, status, 58, 29, 222, 19, 13, false, P.TextMutedDark)
	local click = Instance.new("TextButton")
	click.Name = "Pick"
	click.Text = ""
	click.BackgroundTransparency = 1
	click.Size = UDim2.fromOffset(288, ROW_H)
	click.ZIndex = 8
	click.Parent = card
	click.Activated:Connect(pick)
end

local function craft(kit: RepairPane.Kit, canvas: Instance, view: any, state: State, act: Actions)
	local salvage = view.kind == "bench_salvage"
	local list = kit.box(canvas, LEFT_X, TOP, LEFT_W, TRAY_H)
	local detail = kit.box(canvas, RIGHT_X, TOP, RIGHT_W, TRAY_H)
	local recipe: any = nil
	local rows: { { entry: any, status: string, locked: boolean } } = {}
	for _, entry in view.recipes do
		local lowLevel = entry.level > view.level
		local locked: boolean = lowLevel or entry.blueprintLocked == true
		local maximum = if locked then 0 else act.maxBatches(entry, view)
		if state.filter == 1 or (state.filter == 2 and maximum > 0) or (state.filter == 3 and locked) then
			if state.selected == nil then
				state.selected = entry.code
			end
			if state.selected == entry.code then
				recipe = entry
			end
			local status = if lowLevel
				then tr("requires", { n = entry.level })
				elseif locked then Text.get("blueprint.short")
				elseif maximum > 0 then tr(
					if salvage then "can_salvage" else "can_make",
					{ n = Text.number(maximum) }
				)
				else tr("materials")
			local row: { entry: any, status: string, locked: boolean } =
				{ entry = entry, status = status, locked = locked }
			table.insert(rows, row)
		end
	end
	local stride = ROW_H + 8
	local scroller = ScrollList.create(list, 8, 6, LEFT_W - 14, TRAY_H - 12, BAR, #rows * stride + 3, state.scroll)
	for i, row in rows do
		local code = row.entry.code
		recipeRow(
			kit,
			scroller,
			row.entry,
			row.status,
			row.locked,
			state.selected == code,
			3 + (i - 1) * stride,
			function()
				act.change(with(state, { selected = code, batches = 1, costScroll = { y = 0 } }))
			end
		)
	end
	if recipe == nil then
		kit.text(detail, tr("choose"), 14, 120, RIGHT_W - 28, 40, 18).TextXAlignment = Enum.TextXAlignment.Center
		return
	end

	local lowLevel = recipe.level > view.level
	local locked = lowLevel or recipe.blueprintLocked == true
	local maximum = if locked then 0 else act.maxBatches(recipe, view)
	local batches = math.clamp(state.batches, 1, math.max(1, maximum))
	state.batches = batches
	kit.item(detail, recipe.id, 10, 9, 48)
	kit.text(detail, itemName(recipe.id), 68, 7, RIGHT_W - 78, 27, 18, true)
	local output = {}
	local kinds = 0
	for id, n in recipe.output do
		table.insert(output, tr("output_item", { n = Text.number(n * batches), name = itemName(id) }))
		kinds += 1
	end
	table.sort(output)
	kit.text(
		detail,
		tr("receive", { items = table.concat(output, ", ") }),
		68,
		34,
		RIGHT_W - 78,
		if kinds > 1 then 32 else 22,
		13,
		false,
		P.TextMutedDark
	)

	local ids = 0
	for _ in recipe.cost do
		ids += 1
	end
	-- Lời báo của server nằm ngay trên hàng nút; không có thì ghi chỗ nhận đồ nếu còn chỗ.
	local top = 70
	local note = if view.message then tr(view.message) elseif ids <= 3 then tr("delivery") else nil
	local noteH = if note then 36 else 0
	materials(kit, detail, recipe.cost, view.owned, batches, top, FOOT_Y - top - 4 - noteH, state.costScroll)
	if note then
		kit.text(detail, note, 12, FOOT_Y - noteH - 2, RIGHT_W - 24, noteH, 13, false, P.TextMutedDark)
	end
	if maximum == 0 then
		local why = if lowLevel
			then tr("requires", { n = recipe.level })
			elseif locked then Text.get("blueprint.locked")
			else tr("materials")
		button(detail, why, 10, FOOT_Y, RIGHT_W - 20, 44, function() end, "disabled")
		return
	end
	local function step(n: number)
		act.change(with(state, { batches = n }))
	end
	button(detail, "−", 10, FOOT_Y, 44, 44, function()
		step(batches - 1)
	end, if batches > 1 then nil else "disabled", 24)
	kit.text(detail, Text.number(batches), 56, FOOT_Y, 36, 44, 20, true).TextXAlignment = Enum.TextXAlignment.Center
	button(detail, "+", 94, FOOT_Y, 44, 44, function()
		step(batches + 1)
	end, if batches < maximum then nil else "disabled", 24)
	button(detail, tr("maximum"), 145, FOOT_Y, 78, 44, function()
		step(maximum)
	end, if batches < maximum then nil else "disabled")
	local action = if salvage then "salvage" else "make"
	button(
		detail,
		if batches == 1 then tr(action .. "_one") else tr(action, { n = Text.number(batches) }),
		230,
		FOOT_Y,
		RIGHT_W - 240,
		44,
		function()
			act.send("submit", recipe.code, batches)
		end,
		"green"
	)
end

local function upgrade(kit: RepairPane.Kit, canvas: Instance, view: any, state: State, act: Actions)
	local left = kit.box(canvas, LEFT_X, TOP, LEFT_W, TRAY_H)
	local right = kit.box(canvas, RIGHT_X, TOP, RIGHT_W, TRAY_H)
	local w = LEFT_W - 24
	local y = 8
	local function line(value: string, h: number, size: number, head: boolean?, color: Color3?)
		kit.text(left, value, 12, y, w, h, size, head, color)
		y += h + 4
	end
	if view.level < 3 then
		line(tr("conditions"), 20, 14, true, P.TextMutedDark)
		line("✓  " .. tr("level", { n = view.level }), 24, 15, false, GREEN)
		line(
			(if view.roomReady then "✓  " else "×  ")
				.. tr("room_need", { n = view.roomNeeded, have = view.roomLevel }),
			24,
			15,
			false,
			if view.roomReady then GREEN else RED
		)
	end
	if view.level == 2 then
		line(tr("mission"), 20, 14, true, P.TextMutedDark)
		line(tr("mission_progress", { n = view.progress }), 20, 15)
		line(
			tr(if view.kind == "bench_basic" then "mission_pending" else "mission_note"),
			34,
			13,
			false,
			P.TextMutedDark
		)
		if not view.accepted and view.kind ~= "bench_basic" then
			button(left, tr("accept"), 12, FOOT_Y, w, 44, function()
				act.send("mission", nil, nil)
			end, "green")
		end
	end
	line(tr(if view.level < 3 then "unlock" else "max_level"), 38, 14)

	kit.text(right, tr("upgrade_materials"), 12, 8, RIGHT_W - 24, 20, 14, true, P.TextMutedDark)
	local noteH = if view.message then 22 else 0
	materials(kit, right, view.cost, view.owned, 1, 32, FOOT_Y - 36 - noteH, state.costScroll)
	if view.message then
		kit.text(right, tr(view.message), 12, FOOT_Y - noteH - 2, RIGHT_W - 24, noteH, 13, false, P.TextMutedDark)
	end
	local title = if view.enabled then tr("upgrade_to", { n = view.level + 1 }) else tr(view.reason or "changed")
	button(right, title, 10, FOOT_Y, RIGHT_W - 20, 44, function()
		act.send("submit", nil, view.level)
	end, if view.enabled then "green" else "disabled")
end

-- Thẻ Sửa giữ bố cục đã duyệt (khung 1190 x 770), thu vừa phần dưới tiêu đề.
local function repairTab(kit: RepairPane.Kit, canvas: Instance, view: any, state: State, act: Actions)
	local function scaled(x: number, y: number, factor: number): Frame
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.fromOffset(x, y)
		frame.Size = UDim2.fromOffset(1190, 770)
		local scale = Instance.new("UIScale")
		scale.Scale = factor
		scale.Parent = frame
		frame.Parent = canvas
		return frame
	end
	local factor = (TRAY_H + 6) / 655
	local content = scaled((Compact.width - 1190 * factor) / 2, TOP - 93 * factor, factor)
	local wallet = scaled(686 - 1098 * 0.8, BUTTON_Y + 1 - 28 * 0.8, 0.8)
	RepairPane.render(kit, wallet, content, view.repair, true, state.repairPick, function(key: string)
		act.change(with(state, { repairPick = key }))
	end, function(row)
		act.repair(row.from, row.key)
	end)
end

function Compact.render(
	kit: RepairPane.Kit,
	canvas: Instance,
	view: any,
	state: State,
	act: Actions,
	gap: number -- phần bên trái hàng tiêu đề bị nút của Roblox che
)
	local crafting = view.mode == "craft"
	local hasRepair = crafting and view.repair ~= nil
	local bench = Text.get(Objects.byId[view.kind].nameKey)
	button(canvas, "×", 686, BUTTON_Y, 42, BUTTON_H, act.close, "danger", 24)
	local left = math.clamp(gap + 6, 16, 190)
	if hasRepair then
		local tabW = math.min(98, math.floor((334 - left - 6) / 2))
		for i, id in { "craft", "repair" } do
			button(canvas, tr("tab_" .. id), left + (i - 1) * (tabW + 6), BUTTON_Y, tabW, BUTTON_H, function()
				act.change(with(state, { tab = id }))
			end, if state.tab == id then "green" else nil, 15)
		end
		if state.tab == "repair" then
			repairTab(kit, canvas, view, state, act)
			return
		end
	else
		local title = if crafting or view.level >= 3
			then tr("title", { name = bench, n = view.level })
			else tr("upgrade_title", { name = bench, from = view.level, to = view.level + 1 })
		local w = (if crafting then 330 else 676) - left
		if crafting and gap > 0 then
			-- Hàng tiêu đề bị nút Roblox chiếm bớt: tên bàn một dòng, cấp bàn một dòng.
			kit.text(canvas, bench, left + 2, BUTTON_Y - 1, w, 22, 17, true, P.TextLight)
			kit.text(
				canvas,
				tr("level", { n = view.level }),
				left + 2,
				BUTTON_Y + 21,
				w,
				17,
				13,
				false,
				P.TextMutedLight
			)
		else
			kit.text(canvas, title, left + 2, BUTTON_Y, w, BUTTON_H, 18, true, P.TextLight)
		end
	end
	if not crafting then
		upgrade(kit, canvas, view, state, act)
		return
	end
	for i, key in { "all", "available", "locked" } do
		button(canvas, tr(key), 340 + (i - 1) * 113, BUTTON_Y, 107, BUTTON_H, function()
			local nextState = with(state, { filter = i, batches = 1, scroll = { y = 0 }, costScroll = { y = 0 } })
			nextState.selected = nil
			act.change(nextState)
		end, if state.filter == i then "green" else nil, 14)
	end
	craft(kit, canvas, view, state, act)
end

return Compact

--!strict
-- Màn hình Bảng nhiệm vụ đang nhận (mở bằng phím J hoặc nút HUD ở cả căn cứ lẫn trận, GĐ4.2 CX-020).
-- 3 tab: Đang làm (Active), Bàn cấp 3 (đồng bộ từ GĐ4.4), Đã xong (Completed).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestsData = require(ReplicatedStorage.Shared.Data.Quests)
local RoomObjects = require(ReplicatedStorage.Shared.Data.RoomObjects)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local FitScreen = require(script.Parent.FitScreen)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Widgets = require(script.Parent.QuestWidgets)
local ScreenDim = require(script.Parent.ScreenDim)

export type Callbacks = {
	close: () -> (),
	pin: (questId: string?) -> (),
	abandon: (questId: string) -> (),
}

export type Screen = {
	show: (state: any) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	update: (state: any) -> (),
	refresh: () -> (),
}

local QuestJournalScreen = {}

function QuestJournalScreen.create(callbacks: Callbacks): Screen
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "QuestJournalScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 22
	gui.Enabled = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	Scale.attach(gui)

	local backdrop = Instance.new("Frame")
	backdrop.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	backdrop.BackgroundTransparency = 0.35
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.Parent = gui
	ScreenDim.cover(backdrop)
	gui.Parent = player:WaitForChild("PlayerGui")

	local currentTab = "active"
	local selectedId: string? = nil
	local lastState: any = nil

	local function clear(parent: Instance)
		for _, child in parent:GetChildren() do
			child:Destroy()
		end
	end

	local function render()
		clear(backdrop)
		local state = lastState
		if state == nil then
			return
		end
		local touch = InputMode.touchOnly() or gui.AbsoluteSize.X < 900
		gui.ScreenInsets = if touch then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.CoreUISafeInsets
		local winW = if touch then 760 else 860
		local winH = if touch then 350 else 500
		local win = Widgets.window(backdrop, Text.get("quest.journal.title"), winW, winH, callbacks.close)
		FitScreen.window(win.root, gui)

		local entries: { any } = state.entries or {}
		local activeList: { any } = {}
		local doneList: { any } = {}
		for _, entry in entries do
			if entry.status == "active" or entry.status == "ready" then
				table.insert(activeList, entry)
			elseif entry.status == "completed" then
				table.insert(doneList, entry)
			end
		end
		local benchList: { any } = state.bench or {}

		-- Thanh 3 tab
		local tabs = Widgets.tabs(win.body)

		local tabSpecs = {
			{ id = "active", label = `{Text.get("quest.tab.active")} ({#activeList})` },
			{ id = "bench", label = `{Text.get("quest.tab.bench")} ({#benchList})` },
			{ id = "completed", label = `{Text.get("quest.tab.completed")} ({#doneList})` },
		}
		for _, spec in tabSpecs do
			Widgets.button(tabs, spec.label, if currentTab == spec.id then "dark" else "neutral", 32, function()
				currentTab = spec.id
				selectedId = nil
				render()
			end)
		end

		-- Nội dung 2 cột
		local content = Instance.new("Frame")
		content.BackgroundTransparency = 1
		content.Position = UDim2.fromOffset(0, 46)
		content.Size = UDim2.new(1, 0, 1, -46)
		content.Parent = win.body

		if currentTab == "bench" then
			local tray = Instance.new("ScrollingFrame")
			tray.BackgroundColor3 = Widgets.Color.tray
			tray.BorderSizePixel = 0
			tray.Size = UDim2.fromScale(1, 1)
			tray.CanvasSize = UDim2.fromOffset(0, 0)
			tray.AutomaticCanvasSize = Enum.AutomaticSize.Y
			tray.ScrollBarThickness = 6
			Widgets.corner(tray, 7)
			Widgets.stroke(tray, Widgets.Color.trayBorder, 2)
			Widgets.pad(tray, 8, 8, 8, 10)
			tray.Parent = content
			local bList = Instance.new("UIListLayout")
			bList.Padding = UDim.new(0, 8)
			bList.Parent = tray

			if #benchList == 0 then
				local empty = Widgets.label(tray, Text.get("quest.empty.bench"), 13, Widgets.Color.textSub, false)
				empty.Size = UDim2.new(1, 0, 0, 36)
				empty.TextWrapped = true
				return
			end
			for _, m in benchList do
				local card = Instance.new("Frame")
				card.BackgroundColor3 = Widgets.Color.card
				card.BorderSizePixel = 0
				card.Size = UDim2.new(1, 0, 0, 68)
				Widgets.corner(card, 7)
				Widgets.stroke(card, Widgets.Color.ink, 2)
				Widgets.pad(card, 8, 8, 10, 10)
				card.Parent = tray
				local objDef = RoomObjects.byId[m.kind]
				local name = if objDef then Text.get(objDef.nameKey) else m.kind
				local title = Widgets.label(card, name, 14, Widgets.Color.textDark, true)
				title.Size = UDim2.new(1, 0, 0, 20)
				local sub = Widgets.label(
					card,
					Text.get("quest.bench.progress", { done = m.done, total = m.total }),
					12,
					Widgets.Color.textSub,
					false
				)
				sub.Position = UDim2.fromOffset(0, 22)
				sub.Size = UDim2.new(1, 0, 0, 18)
				local bar = Widgets.progressBar(card, m.done / math.max(1, m.total), m.done >= m.total, 8)
				bar.Position = UDim2.fromOffset(0, 44)
			end
			return
		end

		local listData: { any } = if currentTab == "active" then activeList else doneList
		if selectedId == nil and #listData > 0 then
			selectedId = listData[1].id
		end

		local left = Instance.new("ScrollingFrame")
		left.BackgroundColor3 = Widgets.Color.tray
		left.BorderSizePixel = 0
		left.Size = UDim2.new(0.48, -4, 1, 0)
		left.CanvasSize = UDim2.fromOffset(0, 0)
		left.AutomaticCanvasSize = Enum.AutomaticSize.Y
		left.ScrollBarThickness = 6
		Widgets.corner(left, 7)
		Widgets.stroke(left, Widgets.Color.trayBorder, 2)
		Widgets.pad(left, 8, 8, 8, 10)
		left.Parent = content
		local lLayout = Instance.new("UIListLayout")
		lLayout.Padding = UDim.new(0, 8)
		lLayout.Parent = left

		local selectedEntry: any = nil
		if #listData == 0 then
			local empty = Widgets.label(left, Text.get("quest.empty.list"), 13, Widgets.Color.textSub, false)
			empty.Size = UDim2.new(1, 0, 0, 32)
		end

		for _, entry in listData do
			local def = QuestsData.byId[entry.id]
			if def == nil then
				continue
			end
			local isSel = entry.id == selectedId
			if isSel then
				selectedEntry = entry
			end
			local card = Instance.new("TextButton")
			card.AutoLocalize = false
			card.AutoButtonColor = false
			card.Text = ""
			card.BackgroundColor3 = Widgets.Color.card
			card.BorderSizePixel = 0
			card.Size = UDim2.new(1, 0, 0, 68)
			Widgets.corner(card, 7)
			Widgets.stroke(card, if isSel then Widgets.Color.selected else Widgets.Color.ink, if isSel then 2.5 else 2)
			Widgets.pad(card, 7, 7, 10, 10)
			card.Activated:Connect(function()
				selectedId = entry.id
				render()
			end)
			card.Parent = left

			local title = Widgets.label(card, Text.get(def.titleKey), 14, Widgets.Color.textDark, true)
			title.Size = UDim2.new(1, -105, 0, 20)

			local badgeText = if state.pinned == entry.id
				then Text.get("quest.tag.pinned")
				else Text.get(`quest.status.{entry.status}`)
			local badgeBg = if entry.status == "ready"
				then Widgets.Color.readyBg
				elseif state.pinned == entry.id then Widgets.Color.warnBg
				else Widgets.Color.activeBg
			local badgeFg = if entry.status == "ready"
				then Widgets.Color.readyText
				elseif state.pinned == entry.id then Widgets.Color.warnText
				else Widgets.Color.activeText
			local pill = Widgets.pill(card, badgeText, badgeBg, badgeFg, badgeFg)
			pill.AnchorPoint = Vector2.new(1, 0)
			pill.Position = UDim2.fromScale(1, 0)

			local firstObj = def.objectives[1]
			if firstObj then
				local cur = if entry.counts then (entry.counts[firstObj.id] or 0) else 0
				local sub = Widgets.label(
					card,
					`{Text.get(firstObj.descKey)} ({cur}/{firstObj.target})`,
					13,
					Widgets.Color.textSub,
					false
				)
				sub.Position = UDim2.fromOffset(0, 24)
				sub.Size = UDim2.new(1, 0, 0, 16)
				local bar = Widgets.progressBar(card, cur / math.max(1, firstObj.target), entry.status == "ready", 7)
				bar.Position = UDim2.fromOffset(0, 44)
			end
		end

		-- Cột phải: chi tiết
		local right = Instance.new("ScrollingFrame")
		right.CanvasSize = UDim2.fromOffset(0, 0)
		right.AutomaticCanvasSize = Enum.AutomaticSize.Y
		right.ScrollBarThickness = 5
		right.ScrollingDirection = Enum.ScrollingDirection.Y
		right.BackgroundColor3 = Widgets.Color.card
		right.BorderSizePixel = 0
		right.AnchorPoint = Vector2.new(1, 0)
		right.Position = UDim2.fromScale(1, 0)
		right.Size = UDim2.new(0.52, -4, 1, 0)
		Widgets.corner(right, 7)
		Widgets.stroke(right, Widgets.Color.ink, 2)
		Widgets.pad(right, 10, 10, 12, 12)
		right.Parent = content

		if selectedEntry == nil then
			local empty = Widgets.label(right, Text.get("quest.empty.list"), 13, Widgets.Color.textSub, false)
			empty.Size = UDim2.new(1, 0, 0, 30)
			return
		end
		local def = QuestsData.byId[selectedEntry.id]
		if def == nil then
			return
		end

		local dLayout = Instance.new("UIListLayout")
		dLayout.SortOrder = Enum.SortOrder.LayoutOrder
		dLayout.Padding = UDim.new(0, 6)
		dLayout.Parent = right

		local dTitle = Widgets.label(right, Text.get(def.titleKey), 17, Widgets.Color.textDark, true)
		dTitle.LayoutOrder = 1
		dTitle.Size = UDim2.new(1, 0, 0, 24)
		Widgets.wrap(dTitle)

		local dDesc = Widgets.label(right, Text.get(def.descKey), 14, Widgets.Color.textSub, false)
		dDesc.LayoutOrder = 2
		dDesc.Size = UDim2.new(1, 0, 0, 32)
		Widgets.wrap(dDesc)

		if def.questItemGrant then
			local note = Widgets.label(right, Text.get("quest.rule.d074"), 13, Widgets.Color.warnText, true)
			note.LayoutOrder = 3
			note.Size = UDim2.new(1, 0, 0, 28)
			Widgets.wrap(note)
		elseif def.resetOnDeath then
			local note = Widgets.label(right, Text.get("quest.rule.reset_death"), 13, Widgets.Color.warnText, true)
			note.LayoutOrder = 3
			note.Size = UDim2.new(1, 0, 0, 20)
			Widgets.wrap(note)
		end

		local objBox = Instance.new("Frame")
		objBox.LayoutOrder = 4
		objBox.BackgroundColor3 = Widgets.Color.tray
		objBox.BorderSizePixel = 0
		objBox.Size = UDim2.fromScale(1, 0)
		objBox.AutomaticSize = Enum.AutomaticSize.Y
		Widgets.corner(objBox, 6)
		Widgets.stroke(objBox, Widgets.Color.trayBorder, 1.5)
		Widgets.pad(objBox, 7, 7, 8, 8)
		objBox.Parent = right
		local oList = Instance.new("UIListLayout")
		oList.Padding = UDim.new(0, 5)
		oList.Parent = objBox

		for _, obj in def.objectives do
			local cur = if selectedEntry.counts then (selectedEntry.counts[obj.id] or 0) else 0
			local done = cur >= obj.target
			local row = Widgets.label(
				objBox,
				`{if done then "✓ " else "• "}{Text.get(obj.descKey)} ({cur}/{obj.target})`,
				14,
				if done then Widgets.Color.readyText else Widgets.Color.textDark,
				done
			)
			row.Size = UDim2.new(1, 0, 0, 18)
			Widgets.wrap(row)
			Widgets.progressBar(objBox, cur / math.max(1, obj.target), done, 7)
		end

		local turnIn = Widgets.label(right, Text.get("quest.rule.turn_in"), 13, Widgets.Color.textSub, true)
		turnIn.LayoutOrder = 5
		turnIn.Size = UDim2.new(1, 0, 0, 18)
		Widgets.wrap(turnIn)

		if currentTab == "active" then
			local actions = Instance.new("Frame")
			actions.LayoutOrder = 10
			actions.BackgroundTransparency = 1
			actions.Size = UDim2.new(1, 0, 0, 40)
			actions.AutomaticSize = Enum.AutomaticSize.Y
			actions.Parent = right
			local aList = Instance.new("UIListLayout")
			aList.Wraps = true
			aList.FillDirection = Enum.FillDirection.Horizontal
			aList.Padding = UDim.new(0, 8)
			aList.Parent = actions

			local isPinned = state.pinned == def.id
			Widgets.button(
				actions,
				Text.get(if isPinned then "quest.btn.unpin" else "quest.btn.pin"),
				if isPinned then "yellow" else "neutral",
				40,
				function()
					callbacks.pin(if isPinned then nil else def.id)
				end
			)

			if selectedEntry.canAbandon and state.isBase then
				Widgets.button(actions, Text.get("quest.btn.abandon"), "red", 40, function()
					callbacks.abandon(def.id)
				end)
			end
		end
	end

	return {
		show = function(state: any)
			lastState = state
			gui.Enabled = true
			render()
		end,
		hide = function()
			gui.Enabled = false
		end,
		isOpen = function(): boolean
			return gui.Enabled
		end,
		update = function(state: any)
			lastState = state
			if gui.Enabled then
				render()
			end
		end,
		refresh = function()
			if gui.Enabled then
				render()
			end
		end,
	}
end

return QuestJournalScreen

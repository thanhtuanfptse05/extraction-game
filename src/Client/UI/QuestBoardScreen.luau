--!strict
-- Màn hình Bảng Nhiệm Vụ chung tại căn cứ (GĐ4.2, CX-020).
-- Gom toàn bộ nhận nhiệm vụ, trả nhiệm vụ, nhận lại đồ nhiệm vụ (D-074) và hủy nhiệm vụ lặp,
-- chia tab theo NPC: Khởi đầu, 6 thương nhân, và Ngày / Tuần.

local U = require(script.Parent.UIComponents)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestsConfig = require(ReplicatedStorage.Shared.Config.Quests)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local QuestsData = require(ReplicatedStorage.Shared.Data.Quests)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local FitScreen = require(script.Parent.FitScreen)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Widgets = require(script.Parent.QuestWidgets)

export type Callbacks = {
	close: () -> (),
	accept: (questId: string) -> (),
	claim: (questId: string) -> (),
	reclaim: (questId: string) -> (),
	abandon: (questId: string) -> (),
	pin: (questId: string?) -> (),
}

export type Screen = {
	show: (state: any) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	update: (state: any) -> (),
	refresh: () -> (),
}

local QuestBoardScreen = {}

function QuestBoardScreen.create(callbacks: Callbacks): Screen
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "QuestBoardScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 23
	gui.Enabled = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	Scale.attach(gui)

	local backdrop = Instance.new("Frame")
	backdrop.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	backdrop.BackgroundTransparency = 0.35
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")

	local currentTab = "starter"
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
		local winW = if touch then 780 else 960
		local winH = if touch then 356 else 560
		local win = Widgets.window(backdrop, Text.get("quest.board.title"), winW, winH, callbacks.close)
		FitScreen.window(win.root, gui)

		-- Số dư ví trên header
		local wallet = Instance.new("Frame")
		wallet.LayoutOrder = 1
		wallet.BackgroundColor3 = Widgets.Color.wallet
		wallet.BorderSizePixel = 0
		wallet.Size = UDim2.fromOffset(0, 28)
		wallet.AutomaticSize = Enum.AutomaticSize.X
		Widgets.corner(wallet, 6)
		Widgets.stroke(wallet, Widgets.Color.edgeDark, 1.5)
		Widgets.pad(wallet, 0, 0, 10, 10)
		wallet.Parent = win.headerRight
		local wLbl = Widgets.label(
			wallet,
			Text.get("quest.reward.cash", { amount = Text.number(state.money or 0) }),
			12,
			Widgets.Color.textLight,
			true
		)
		U.Coin(wallet, 0, 5, 17)
		wLbl.Position = UDim2.fromOffset(22, 0)
		wLbl.Size = UDim2.fromScale(0, 1)
		wLbl.AutomaticSize = Enum.AutomaticSize.X

		local byId: { [string]: any } = {}
		for _, entry in state.entries or {} do
			byId[entry.id] = entry
		end

		-- Thanh tab NPC + Daily / Weekly (cuộn ngang được trên màn hẹp)
		local tabScroll = Instance.new("ScrollingFrame")
		tabScroll.BackgroundTransparency = 1
		tabScroll.BorderSizePixel = 0
		tabScroll.Size = UDim2.new(1, 0, 0, 36)
		tabScroll.CanvasSize = UDim2.fromOffset(0, 0)
		tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
		tabScroll.ScrollingDirection = Enum.ScrollingDirection.X
		tabScroll.ScrollBarThickness = 3
		tabScroll.Parent = win.body
		local tList = Instance.new("UIListLayout")
		tList.FillDirection = Enum.FillDirection.Horizontal
		tList.Padding = UDim.new(0, 5)
		tList.Parent = tabScroll

		for _, tabId in QuestsConfig.boardTabs do
			local readyCount = 0
			for _, def in QuestsData.list do
				if def.tab == tabId then
					local e = byId[def.id]
					if e and e.status == "ready" then
						readyCount += 1
					end
				end
			end
			local title = Text.get(`quest.tab.{tabId}`)
			if readyCount > 0 then
				title = `{title} ({readyCount})`
			end
			Widgets.button(tabScroll, title, if currentTab == tabId then "dark" else "neutral", 32, function()
				currentTab = tabId
				selectedId = nil
				render()
			end)
		end

		local yOff = 42
		-- Thanh mức quan hệ khi xem tab thương nhân
		if currentTab ~= "starter" and currentTab ~= "daily" then
			local level = if state.standing and state.standing[currentTab] then state.standing[currentTab] else 1
			local strip = Instance.new("Frame")
			strip.BackgroundColor3 = Widgets.Color.tray
			strip.BorderSizePixel = 0
			strip.Position = UDim2.fromOffset(0, yOff)
			strip.Size = UDim2.new(1, 0, 0, 26)
			Widgets.corner(strip, 5)
			Widgets.stroke(strip, Widgets.Color.trayBorder, 1.5)
			Widgets.pad(strip, 0, 0, 10, 10)
			strip.Parent = win.body
			local sLbl = Widgets.label(
				strip,
				Text.get("quest.standing.bar", {
					npc = Text.get(`quest.tab.{currentTab}`),
					level = Text.get(`quest.standing.{level}`),
				}),
				12,
				Widgets.Color.textDark,
				true
			)
			sLbl.Size = UDim2.fromScale(1, 1)
			yOff += 32
		end

		local content = Instance.new("Frame")
		content.BackgroundTransparency = 1
		content.Position = UDim2.fromOffset(0, yOff)
		content.Size = UDim2.new(1, 0, 1, -yOff)
		content.Parent = win.body

		local tabQuests: { QuestsData.QuestDef } = {}
		for _, def in QuestsData.list do
			if def.tab == currentTab then
				table.insert(tabQuests, def)
			end
		end
		if selectedId == nil and #tabQuests > 0 then
			selectedId = tabQuests[1].id
		end

		-- Cột trái: danh sách nhiệm vụ
		local left = Instance.new("ScrollingFrame")
		left.BackgroundColor3 = Widgets.Color.tray
		left.BorderSizePixel = 0
		left.Size = UDim2.new(0.47, -4, 1, 0)
		left.CanvasSize = UDim2.fromOffset(0, 0)
		left.AutomaticCanvasSize = Enum.AutomaticSize.Y
		left.ScrollBarThickness = 6
		Widgets.corner(left, 7)
		Widgets.stroke(left, Widgets.Color.trayBorder, 2)
		Widgets.pad(left, 8, 8, 8, 8)
		left.Parent = content
		local lList = Instance.new("UIListLayout")
		lList.Padding = UDim.new(0, 8)
		lList.Parent = left

		if #tabQuests == 0 then
			local empty = Widgets.label(left, Text.get("quest.empty.list"), 12, Widgets.Color.textSub, false)
			empty.Size = UDim2.new(1, 0, 0, 28)
		end

		local selectedDef: QuestsData.QuestDef? = nil
		for _, def in tabQuests do
			local entry = byId[def.id]
			if entry == nil then
				continue
			end
			local isSel = def.id == selectedId
			if isSel then
				selectedDef = def
			end
			local locked = entry.status == "locked"
			local card = Instance.new("TextButton")
			card.AutoLocalize = false
			card.AutoButtonColor = false
			card.Text = ""
			card.BackgroundColor3 = if locked then Widgets.Color.empty else Widgets.Color.card
			card.BorderSizePixel = 0
			card.Size = UDim2.new(1, 0, 0, 68)
			Widgets.corner(card, 7)
			Widgets.stroke(
				card,
				if isSel then Widgets.Color.selected elseif locked then Widgets.Color.emptyBorder else Widgets.Color.ink,
				if isSel then 2.5 else 2
			)
			Widgets.pad(card, 7, 7, 10, 10)
			card.Activated:Connect(function()
				selectedId = def.id
				render()
			end)
			card.Parent = left

			local title = Widgets.label(
				card,
				Text.get(def.titleKey),
				13,
				if locked then Widgets.Color.textSub else Widgets.Color.textDark,
				true
			)
			title.Size = UDim2.new(1, -92, 0, 18)

			local st = entry.status
			local bg = if st == "ready"
				then Widgets.Color.readyBg
				elseif st == "active" then Widgets.Color.activeBg
				else Widgets.Color.tray
			local fg = if st == "ready"
				then Widgets.Color.readyText
				elseif st == "active" then Widgets.Color.activeText
				else Widgets.Color.textSub
			local pill = Widgets.pill(card, Text.get(`quest.status.{st}`), bg, fg, fg)
			pill.AnchorPoint = Vector2.new(1, 0)
			pill.Position = UDim2.fromScale(1, 0)

			local firstObj = def.objectives[1]
			if firstObj then
				local cur = if entry.counts then (entry.counts[firstObj.id] or 0) else 0
				local sub = Widgets.label(card, Text.get(firstObj.descKey), 11, Widgets.Color.textSub, false)
				sub.Position = UDim2.fromOffset(0, 23)
				sub.Size = UDim2.new(1, -46, 0, 16)
				local ratio = if st == "completed" then 1 else cur / math.max(1, firstObj.target)
				local bar = Widgets.progressBar(card, ratio, st == "ready" or st == "completed", 7)
				bar.Position = UDim2.fromOffset(0, 44)
			end
		end

		-- Cột phải: chi tiết & nút thao tác
		local right = Instance.new("ScrollingFrame")
		right.BackgroundColor3 = Widgets.Color.card
		right.BorderSizePixel = 0
		right.AnchorPoint = Vector2.new(1, 0)
		right.Position = UDim2.fromScale(1, 0)
		right.Size = UDim2.new(0.53, -4, 1, 0)
		right.CanvasSize = UDim2.fromOffset(0, 0)
		right.AutomaticCanvasSize = Enum.AutomaticSize.Y
		right.ScrollBarThickness = 5
		Widgets.corner(right, 7)
		Widgets.stroke(right, Widgets.Color.ink, 2)
		Widgets.pad(right, 10, 10, 12, 12)
		right.Parent = content

		if selectedDef == nil then
			local empty = Widgets.label(right, Text.get("quest.empty.list"), 12, Widgets.Color.textSub, false)
			empty.Size = UDim2.new(1, 0, 0, 28)
			return
		end
		local entry = byId[selectedDef.id]
		if entry == nil then
			return
		end

		local dLayout = Instance.new("UIListLayout")
		dLayout.SortOrder = Enum.SortOrder.LayoutOrder
		dLayout.Padding = UDim.new(0, 7)
		dLayout.Parent = right

		local dTitle = Widgets.label(right, Text.get(selectedDef.titleKey), 17, Widgets.Color.textDark, true)
		dTitle.LayoutOrder = 1
		dTitle.Size = UDim2.new(1, 0, 0, 22)

		local dDesc = Widgets.label(right, Text.get(selectedDef.descKey), 12, Widgets.Color.textSub, false)
		dDesc.LayoutOrder = 2
		dDesc.Size = UDim2.fromScale(1, 0)
		dDesc.AutomaticSize = Enum.AutomaticSize.Y
		dDesc.TextWrapped = true

		if selectedDef.questItemGrant then
			local note = Widgets.label(right, Text.get("quest.rule.d074"), 11, Widgets.Color.warnText, true)
			note.LayoutOrder = 3
			note.Size = UDim2.fromScale(1, 0)
			note.AutomaticSize = Enum.AutomaticSize.Y
			note.TextWrapped = true
		elseif selectedDef.resetOnDeath then
			local note = Widgets.label(right, Text.get("quest.rule.reset_death"), 11, Widgets.Color.warnText, true)
			note.LayoutOrder = 3
			note.Size = UDim2.new(1, 0, 0, 18)
		elseif selectedDef.repeatable == "daily" then
			local note = Widgets.label(right, Text.get("quest.rule.daily_reset"), 11, Widgets.Color.dailyText, true)
			note.LayoutOrder = 3
			note.Size = UDim2.new(1, 0, 0, 18)
		elseif selectedDef.repeatable == "weekly" then
			local note = Widgets.label(right, Text.get("quest.rule.weekly_reset"), 11, Widgets.Color.weeklyText, true)
			note.LayoutOrder = 3
			note.Size = UDim2.new(1, 0, 0, 18)
		end

		-- Mục tiêu
		local objHdr = Widgets.label(right, Text.get("quest.section.objectives"), 11, Widgets.Color.textDark, true)
		objHdr.LayoutOrder = 4
		objHdr.Size = UDim2.new(1, 0, 0, 16)

		local objBox = Instance.new("Frame")
		objBox.LayoutOrder = 5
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

		for _, obj in selectedDef.objectives do
			local cur = if entry.status == "completed"
				then obj.target
				elseif entry.counts then (entry.counts[obj.id] or 0)
				else 0
			local done = cur >= obj.target
			local row = Widgets.label(
				objBox,
				`{if done then "✓ " else "• "}{Text.get(obj.descKey)} ({cur}/{obj.target})`,
				12,
				if done then Widgets.Color.readyText else Widgets.Color.textDark,
				done
			)
			row.Size = UDim2.new(1, 0, 0, 18)
			Widgets.progressBar(objBox, cur / math.max(1, obj.target), done, 7)
		end

		-- Phần thưởng (5 loại)
		local rewHdr = Widgets.label(
			right,
			`{Text.get("quest.section.rewards")} · {Text.get("quest.section.overflow")}`,
			11,
			Widgets.Color.textDark,
			true
		)
		rewHdr.LayoutOrder = 6
		rewHdr.Size = UDim2.new(1, 0, 0, 16)

		local rewRow = Instance.new("Frame")
		rewRow.LayoutOrder = 7
		rewRow.BackgroundTransparency = 1
		rewRow.Size = UDim2.fromScale(1, 0)
		rewRow.AutomaticSize = Enum.AutomaticSize.Y
		rewRow.Parent = right
		local rList = Instance.new("UIListLayout")
		rList.FillDirection = Enum.FillDirection.Horizontal
		rList.Wraps = true
		rList.Padding = UDim.new(0, 6)
		rList.Parent = rewRow

		local rewards = selectedDef.rewards
		if rewards.money and rewards.money > 0 then
			local reward = Widgets.pill(
				rewRow,
				Text.get("quest.reward.cash", { amount = Text.number(rewards.money) }),
				Widgets.Color.activeBg,
				Widgets.Color.activeText,
				Widgets.Color.ink
			)
			U.Coin(reward, 0, 3, 14)
			local caption = reward:FindFirstChildWhichIsA("TextLabel")
			if caption then
				caption.Position = UDim2.fromOffset(18, 0)
			end
		end
		if rewards.xp and rewards.xp > 0 then
			Widgets.pill(
				rewRow,
				Text.get("quest.reward.xp", { amount = Text.number(rewards.xp) }),
				Widgets.Color.dailyBg,
				Widgets.Color.dailyText,
				Widgets.Color.ink
			)
		end
		if rewards.items then
			for _, item in rewards.items do
				local itemDef = Items.byId[item.id]
				local name = if itemDef then Text.get(itemDef.nameKey) else item.id
				Widgets.pill(
					rewRow,
					`×{item.count} {name}`,
					Widgets.Color.card,
					Widgets.Color.textDark,
					Widgets.Color.ink
				)
			end
		end
		if rewards.standing then
			Widgets.pill(
				rewRow,
				Text.get("quest.reward.standing", {
					npc = Text.get(`quest.tab.{rewards.standing.npc}`),
					level = Text.get(`quest.standing.{rewards.standing.level}`),
				}),
				Widgets.Color.readyBg,
				Widgets.Color.readyText,
				Widgets.Color.ink
			)
		end
		if rewards.unlocks then
			for _, key in rewards.unlocks do
				local itemDef = Items.byId[key]
				local name = if itemDef then Text.get(itemDef.nameKey) else Text.get(`quest.unlock.{key}`)
				Widgets.pill(
					rewRow,
					Text.get("quest.reward.unlock", { name = name }),
					Widgets.Color.weeklyBg,
					Widgets.Color.weeklyText,
					Widgets.Color.ink
				)
			end
		end

		-- Hàng nút hành động
		local actions = Instance.new("Frame")
		actions.LayoutOrder = 10
		actions.BackgroundTransparency = 1
		actions.Size = UDim2.new(1, 0, 0, 42)
		actions.Parent = right
		local aList = Instance.new("UIListLayout")
		aList.FillDirection = Enum.FillDirection.Horizontal
		aList.Padding = UDim.new(0, 8)
		aList.Parent = actions

		local st = entry.status
		if st == "available" then
			Widgets.button(actions, Text.get("quest.btn.accept"), "yellow", 40, function()
				callbacks.accept(selectedDef.id)
			end)
		elseif st == "ready" then
			Widgets.button(actions, Text.get("quest.btn.claim"), "green", 40, function()
				callbacks.claim(selectedDef.id)
			end)
		elseif st == "active" then
			local isPinned = state.pinned == selectedDef.id
			Widgets.button(
				actions,
				Text.get(if isPinned then "quest.btn.unpin" else "quest.btn.pin"),
				if isPinned then "yellow" else "neutral",
				40,
				function()
					callbacks.pin(if isPinned then nil else selectedDef.id)
				end
			)
			if selectedDef.questItemGrant then
				if entry.hasQuestItem then
					Widgets.button(actions, Text.get("quest.btn.held"), "disabled", 40, function() end)
				else
					Widgets.button(actions, Text.get("quest.btn.reclaim"), "neutral", 40, function()
						callbacks.reclaim(selectedDef.id)
					end)
				end
			end
			if entry.canAbandon then
				Widgets.button(actions, Text.get("quest.btn.abandon"), "red", 40, function()
					callbacks.abandon(selectedDef.id)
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

return QuestBoardScreen

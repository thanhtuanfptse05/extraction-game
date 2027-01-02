--!strict
-- HUD theo dõi 1 nhiệm vụ đang ghim + nút mở Bảng nhiệm vụ đang nhận (GĐ4.2, CX-020).
--   * PC: hộp gọn góc trên phải (thu gọn/mở rộng được) kèm nút `[J] Quests`.
--   * Điện thoại (theo góp ý Tuán 28/12): mặc định thu gọn thành thanh siêu gọn (nút mở nhỏ + nút bung),
--     nằm dưới nút balo bên trái để không che tầm nhìn và cụm điều khiển.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RaidConfig = require(ReplicatedStorage.Shared.Config.Raid)
local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local QuestsData = require(ReplicatedStorage.Shared.Data.Quests)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Widgets = require(script.Parent.QuestWidgets)

export type Callbacks = {
	openJournal: () -> (),
}

export type Hud = {
	update: (state: any) -> (),
	setVisible: (visible: boolean) -> (),
	refresh: () -> (),
}

local QuestTrackerHud = {}

function QuestTrackerHud.create(callbacks: Callbacks): Hud
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "QuestTrackerHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 12
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	Scale.attach(gui)

	local container = Instance.new("Frame")
	container.Name = "Container"
	container.BackgroundTransparency = 1
	container.Size = UDim2.fromOffset(0, 0)
	container.AutomaticSize = Enum.AutomaticSize.XY
	container.Parent = gui

	gui.Parent = player:WaitForChild("PlayerGui")

	local lastState: any = nil
	-- Điện thoại mặc định thu gọn, PC mặc định mở hộp 1 nhiệm vụ ghim (CX-020).
	local collapsed = InputMode.touchOnly()

	local function clear()
		for _, child in container:GetChildren() do
			child:Destroy()
		end
	end

	local function findPinned(state: any): (QuestsData.QuestDef?, any?, number)
		local activeCount = 0
		local pinnedDef: QuestsData.QuestDef? = nil
		local pinnedEntry: any = nil
		if state and type(state.entries) == "table" then
			for _, entry in state.entries do
				if entry.status == "active" or entry.status == "ready" then
					activeCount += 1
					if entry.id == state.pinned then
						pinnedDef = QuestsData.byId[entry.id]
						pinnedEntry = entry
					end
				end
			end
		end
		return pinnedDef, pinnedEntry, activeCount
	end

	local function render()
		clear()
		local state = lastState
		local touch = InputMode.touchOnly()
		container.Visible = not touch
		local pinnedDef, pinnedEntry, activeCount = findPinned(state)
		if touch then
			local objective = if pinnedDef then pinnedDef.objectives[1] else nil
			local progress = if objective and pinnedEntry
				then Text.number((pinnedEntry.counts and pinnedEntry.counts[objective.id]) or 0) .. "/" .. Text.number(
					objective.target
				)
				elseif activeCount > 0 then Text.number(activeCount)
				else ""
			require(script.Parent.Touch.Surface).setQuestProgress(progress)
			return
		end

		if touch then
			-- Góc trên trái ngay dưới nút balo: thanh siêu gọn theo góp ý Tuán 28/12.
			container.AnchorPoint = Vector2.new(0, 0)
			container.Position = UDim2.new(0, 14, 0.23, 0)
		else
			-- PC: góc trên phải, gọn gàng, không đè khung chat hay toast góc trên trái.
			container.AnchorPoint = Vector2.new(1, 0)
			container.Position = UDim2.new(1, -RaidConfig.minimapSize - 30, 0, 14)
		end

		local stack = Instance.new("UIListLayout")
		stack.SortOrder = Enum.SortOrder.LayoutOrder
		stack.Padding = UDim.new(0, 4)
		stack.HorizontalAlignment = if touch then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right
		stack.Parent = container

		-- Hàng nút gọn (trên điện thoại siêu nhỏ gọn ~26px cao; trên PC là header hoặc thanh thu gọn).
		if touch or collapsed then
			local row = Instance.new("Frame")
			row.Name = "CompactRow"
			row.LayoutOrder = 1
			row.BackgroundTransparency = 1
			row.Size = UDim2.fromOffset(0, if touch then 26 else 30)
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Parent = container
			local rList = Instance.new("UIListLayout")
			rList.FillDirection = Enum.FillDirection.Horizontal
			rList.VerticalAlignment = Enum.VerticalAlignment.Center
			rList.Padding = UDim.new(0, 4)
			rList.Parent = row

			local openLabel = if activeCount > 0
				then Text.get("quest.hud.open_count", { count = activeCount })
				else Text.get("quest.hud.open")
			if not touch then
				local key = KeyHint.inputFor("quests") or "J"
				openLabel = `[{key}] {openLabel}`
			end

			local openBtn = Instance.new("TextButton")
			openBtn.Name = "OpenQuests"
			openBtn.AutoLocalize = false
			openBtn.AutoButtonColor = true
			openBtn.BorderSizePixel = 0
			openBtn.BackgroundColor3 = Widgets.Color.chassis
			openBtn.BackgroundTransparency = 0.08
			openBtn.Size = UDim2.fromOffset(0, if touch then 26 else 30)
			openBtn.AutomaticSize = Enum.AutomaticSize.X
			openBtn.Text = ""
			Widgets.corner(openBtn, 6)
			Widgets.stroke(openBtn, Widgets.Color.edgeDark, 2)
			Widgets.pad(openBtn, 0, 0, if touch then 7 else 9, if touch then 7 else 9)
			local openLbl = Widgets.label(openBtn, openLabel, if touch then 10 else 12, Widgets.Color.textLight, true)
			openLbl.Size = UDim2.fromScale(0, 1)
			openLbl.AutomaticSize = Enum.AutomaticSize.X
			openBtn.Activated:Connect(callbacks.openJournal)
			openBtn.Parent = row

			if pinnedDef and pinnedEntry then
				local obj = pinnedDef.objectives[1]
				local cur = if obj and pinnedEntry.counts then (pinnedEntry.counts[obj.id] or 0) else 0
				local tgt = if obj then obj.target else 1
				local arrow = if collapsed then "+" else "−"
				local chip = Instance.new("TextButton")
				chip.Name = "TogglePin"
				chip.AutoLocalize = false
				chip.AutoButtonColor = true
				chip.BorderSizePixel = 0
				chip.BackgroundColor3 = Widgets.Color.chassis
				chip.BackgroundTransparency = 0.08
				chip.Size = UDim2.fromOffset(0, if touch then 26 else 30)
				chip.AutomaticSize = Enum.AutomaticSize.X
				chip.Text = ""
				Widgets.corner(chip, 6)
				Widgets.stroke(chip, Widgets.Color.edgeDark, 2)
				Widgets.pad(chip, 0, 0, 6, 6)
				local chipLbl = Widgets.label(
					chip,
					`{cur}/{tgt} {arrow}`,
					if touch then 10 else 11,
					if pinnedEntry.status == "ready" then Color3.fromHex("7EE0A5") else Color3.fromHex("F4B92A"),
					true
				)
				chipLbl.Size = UDim2.fromScale(0, 1)
				chipLbl.AutomaticSize = Enum.AutomaticSize.X
				chip.Activated:Connect(function()
					collapsed = not collapsed
					render()
				end)
				chip.Parent = row
			end
		end

		-- Hộp ghim chi tiết (1 nhiệm vụ) khi đang mở rộng.
		if not collapsed and pinnedDef and pinnedEntry then
			local card = Instance.new("Frame")
			card.Name = "PinnedCard"
			card.LayoutOrder = 2
			card.BackgroundColor3 = Widgets.Color.chassis
			card.BackgroundTransparency = 0.06
			card.BorderSizePixel = 0
			card.Size = UDim2.fromOffset(if touch then 192 else 244, 0)
			card.AutomaticSize = Enum.AutomaticSize.Y
			Widgets.corner(card, 7)
			Widgets.stroke(card, Widgets.Color.edgeDark, 2)
			Widgets.pad(card, 7, 8, 9, 9)
			card.Parent = container

			local list = Instance.new("UIListLayout")
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.Padding = UDim.new(0, 4)
			list.Parent = card

			if not touch then
				local head = Instance.new("Frame")
				head.LayoutOrder = 1
				head.BackgroundTransparency = 1
				head.Size = UDim2.new(1, 0, 0, 22)
				head.Parent = card

				local tag = Widgets.label(head, Text.get("quest.hud.pinned"), 10, Color3.fromHex("F4B92A"), true)
				tag.Size = UDim2.fromScale(0.46, 1)

				local tools = Instance.new("Frame")
				tools.BackgroundTransparency = 1
				tools.AnchorPoint = Vector2.new(1, 0.5)
				tools.Position = UDim2.fromScale(1, 0.5)
				tools.Size = UDim2.fromScale(0.54, 1)
				tools.Parent = head
				local tList = Instance.new("UIListLayout")
				tList.FillDirection = Enum.FillDirection.Horizontal
				tList.HorizontalAlignment = Enum.HorizontalAlignment.Right
				tList.VerticalAlignment = Enum.VerticalAlignment.Center
				tList.Padding = UDim.new(0, 4)
				tList.Parent = tools

				local minBtn = Instance.new("TextButton")
				minBtn.Font = Enum.Font.BuilderSansBold
				minBtn.AutoLocalize = false
				minBtn.BackgroundColor3 = Widgets.Color.badge
				minBtn.BorderSizePixel = 0
				minBtn.Size = UDim2.fromOffset(22, 20)
				minBtn.TextColor3 = Widgets.Color.textLight
				minBtn.TextSize = 11
				minBtn.Text = "−"
				Widgets.corner(minBtn, 4)
				Widgets.stroke(minBtn, Widgets.Color.edgeHi, 1)
				minBtn.Activated:Connect(function()
					collapsed = true
					render()
				end)
				minBtn.Parent = tools

				local key = KeyHint.inputFor("quests") or "J"
				local jBtn = Instance.new("TextButton")
				jBtn.Font = Enum.Font.BuilderSansBold
				jBtn.AutoLocalize = false
				jBtn.BackgroundColor3 = Widgets.Color.badge
				jBtn.BorderSizePixel = 0
				jBtn.Size = UDim2.fromOffset(0, 20)
				jBtn.AutomaticSize = Enum.AutomaticSize.X
				jBtn.TextColor3 = Widgets.Color.textLight
				jBtn.TextSize = 10
				jBtn.Text = Text.get("quest.hud.open_key", { key = key })
				Widgets.corner(jBtn, 4)
				Widgets.stroke(jBtn, Widgets.Color.edgeHi, 1)
				Widgets.pad(jBtn, 0, 0, 5, 5)
				jBtn.Activated:Connect(callbacks.openJournal)
				jBtn.Parent = tools
			end

			local title = Widgets.label(
				card,
				Text.get(pinnedDef.titleKey),
				if touch then 11 else 13,
				Widgets.Color.textLight,
				true
			)
			title.LayoutOrder = 2
			title.Size = UDim2.new(1, 0, 0, if touch then 15 else 18)

			for idx, obj in pinnedDef.objectives do
				local cur = if pinnedEntry.counts then (pinnedEntry.counts[obj.id] or 0) else 0
				local done = cur >= obj.target
				local row = Instance.new("Frame")
				row.LayoutOrder = 2 + idx
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 15)
				row.Parent = card

				local desc = Widgets.label(
					row,
					Text.get(obj.descKey),
					if touch then 10 else 11,
					if done then Color3.fromHex("7EE0A5") else Color3.fromHex("DCE1E8"),
					false
				)
				desc.Size = UDim2.new(1, -38, 1, 0)

				local num = Widgets.label(
					row,
					`{cur}/{obj.target}`,
					if touch then 10 else 11,
					if done then Color3.fromHex("7EE0A5") else Color3.fromHex("F4B92A"),
					true
				)
				num.AnchorPoint = Vector2.new(1, 0)
				num.Position = UDim2.fromScale(1, 0)
				num.Size = UDim2.fromOffset(36, 15)
				num.TextXAlignment = Enum.TextXAlignment.Right
			end

			local firstObj = pinnedDef.objectives[1]
			if firstObj then
				local cur = if pinnedEntry.counts then (pinnedEntry.counts[firstObj.id] or 0) else 0
				local bar =
					Widgets.progressBar(card, cur / math.max(1, firstObj.target), pinnedEntry.status == "ready", 6)
				bar.LayoutOrder = 20
			end
		end
	end

	InputMode.onChanged(function()
		collapsed = InputMode.touchOnly()
		render()
	end)

	return {
		update = function(state: any)
			lastState = state
			render()
		end,
		setVisible = function(visible: boolean)
			gui.Enabled = visible
		end,
		refresh = render,
	}
end

return QuestTrackerHud

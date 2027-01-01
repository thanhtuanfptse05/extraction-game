--!strict
-- CX-049 · Nhận quà một lần tại NPC.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Data.Items)
local Kit = require(ReplicatedStorage.Shared.Config.Relief).kit
local Art = require(script.Parent.DevCollectibleIcons)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)

local FitScreen = require(script.Parent.FitScreen)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

export type Actions = {
	claim: () -> (),
	close: () -> (),
}

export type Screen = {
	show: (view: Types.StarterView) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
}

-- Số của bản vẽ 4a, 4b (docs/design/GD2/nguon/ban-4-can-cu.html starterPanel): rộng 440, lưới 5 cột ô 62 khe 6,
-- luôn đủ 2 hàng (ô trống còn lại để trống như bản vẽ), cao theo nội dung.
local WIDTH = 440
local COLUMNS = 5
local CELL = 62
local GAP = 6
local MIN_CELLS = 10

-- Các món của gói theo thứ tự hiện: trang bị (súng, dao, balo, túi ngực...), rồi đồ.
local ORDER = { gun1 = 1, gun2 = 2, melee = 3, backpack = 4, rig = 5, armor = 6, head = 7 }

type Entry = { id: string, count: number }

local function entries(): { Entry }
	local list: { Entry } = {}
	local slots: { string } = {}
	for slot in Kit.equipment do
		table.insert(slots, slot)
	end
	table.sort(slots, function(a: string, b: string): boolean
		return (ORDER[a] or 99) < (ORDER[b] or 99) or ((ORDER[a] or 99) == (ORDER[b] or 99) and a < b)
	end)
	for _, slot in slots do
		table.insert(list, { id = Kit.equipment[slot], count = 1 })
	end
	for _, item in Kit.items do
		table.insert(list, {
			id = item.item,
			count = item.count
				+ (if item.item == "ammo_pistol_t1" then require(ReplicatedStorage.Shared.Config.Relief).loaded else 0),
		})
	end
	return list
end

local StarterPanel = {}

function StarterPanel.create(actions: Actions): Screen
	local list = entries()

	local gui = Instance.new("ScreenGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Name = "StarterPanel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Tránh các nút của Roblox ở góc trên (chạy thử 22/12 lần 3: tiêu đề bảng bị nút menu che).
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 20
	gui.Enabled = false
	Scale.attach(gui)

	local total = math.max(MIN_CELLS, math.ceil(#list / COLUMNS) * COLUMNS)
	local rows = total // COLUMNS
	local panel = Panel.create({
		name = "Panel",
		size = UDim2.fromOffset(WIDTH, 0),
		titleKey = "starter.title",
		noteKey = "starter.count",
		noteArgs = { count = #list },
		parent = gui,
	})
	-- Bản vẽ 4a (PC): bảng ở bên phải, mép phải cách 50, mép trên 160 (màn 1600 x 900). Điện thoại: giữa chiều cao để
	-- bảng thu nhỏ (FitScreen.shrink) vẫn nằm trọn trong màn.
	local function place()
		if InputMode.touchOnly() then
			panel.instance.AnchorPoint = Vector2.new(1, 0.5)
			panel.instance.Position = UDim2.new(1, -48, 0.5, 0)
		else
			panel.instance.AnchorPoint = Vector2.new(1, 0)
			panel.instance.Position = UDim2.new(1, -50, 0, 160)
		end
	end
	place()
	InputMode.onChanged(place)
	panel.instance.Parent = gui
	-- Cao theo nội dung (chạy thử 22/12: chiều cao cố định để lại khoảng trống lớn trên hàng nút), và thu nhỏ khi
	-- màn thấp hơn bảng (điện thoại).
	panel.instance.Size = UDim2.fromOffset(WIDTH, 0)
	panel.instance.AutomaticSize = Enum.AutomaticSize.Y
	panel.body.Size = UDim2.fromScale(1, 0)
	panel.body.AutomaticSize = Enum.AutomaticSize.Y
	FitScreen.shrink(panel.instance, gui, 8)

	local function text(name: string, order: number): Label.Label
		local made = Label.create({
			name = name,
			style = "small",
			color = Color3.fromHex(Tokens.color.frameTextDim),
			wrap = true,
			parent = panel.body,
		})
		made.instance.LayoutOrder = order
		made.instance.Size = UDim2.fromScale(1, 0)
		made.instance.AutomaticSize = Enum.AutomaticSize.Y
		return made
	end

	local about = text("About", 2)

	local grid = Instance.new("Frame")
	grid.Name = "Items"
	grid.LayoutOrder = 3
	grid.BackgroundTransparency = 1
	grid.Size = UDim2.new(1, 0, 0, rows * CELL + (rows - 1) * GAP)
	grid.Parent = panel.body
	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.fromOffset(CELL, CELL)
	gridLayout.CellPadding = UDim2.fromOffset(GAP, GAP)
	gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	gridLayout.Parent = grid
	local cells: { Cell.Cell } = {}
	local views: { Cell.View? } = {}
	for index, entry in list do
		local def = Items.byId[entry.id]
		local cell = Cell.create({ name = `Item{index}`, width = CELL, layoutOrder = index, parent = grid })
		views[index] = if def
			then {
				nameKey = def.shortKey or def.nameKey,
				image = require(ReplicatedStorage.Shared.Models.Icons).itemImage(def.id)
					or Spawner.icon(def.model or def.id),
				atlasArt = Art.forItem(def.id),
				count = if entry.count > 1 then entry.count else nil,
				tagged = true, -- mác khóa: đồ khởi đầu
			}
			else nil
		cell.set(views[index])
		table.insert(cells, cell)
	end
	-- Ô trống cho đủ hai hàng.
	for index = #list + 1, total do
		local cell = Cell.create({ name = `Empty{index}`, width = CELL, layoutOrder = index, parent = grid })
		cell.set(nil)
	end

	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.LayoutOrder = 5
	buttons.BackgroundTransparency = 1
	buttons.Size = UDim2.new(1, 0, 0, Tokens.size.buttonHeight + Tokens.size.buttonLip + 2)
	buttons.Parent = panel.body
	local buttonRow = Instance.new("UIListLayout")
	buttonRow.FillDirection = Enum.FillDirection.Horizontal
	buttonRow.Padding = UDim.new(0, 8)
	buttonRow.SortOrder = Enum.SortOrder.LayoutOrder
	buttonRow.Parent = buttons
	local claimButton = Button.create({
		name = "Claim",
		variant = "primary",
		key = "starter.claim",
		keyHint = "F",
		layoutOrder = 1,
		parent = buttons,
	})
	local closeButton = Button.create({
		name = "Close",
		variant = "neutral",
		key = "starter.close",
		keyHint = "Esc",
		layoutOrder = 2,
		parent = buttons,
	})
	claimButton.activated:Connect(actions.claim)
	closeButton.activated:Connect(actions.close)

	-- Dòng cuối chỉ có khi nhận được và không phải thu đồ cũ (bản vẽ 4a; 4b khung 1, 2 không có).
	local footer = text("Footer", 6)
	footer.setKey("starter.footer")

	local open = false
	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		show = function(view: Types.StarterView)
			about.setKey(if view.claimable then "starter.about" else "starter.claimed_about")
			footer.instance.Visible = view.claimable
			claimButton.setKey(if view.claimable then "starter.claim" else "starter.claimed")
			claimButton.setEnabled(view.claimable)
			for index, cell in cells do
				local base = views[index]
				if base then
					local shown = table.clone(base)
					shown.dimmed = not view.claimable
					cell.set(shown)
				end
			end
			open = true
			gui.Enabled = true
		end,
		hide = function()
			open = false
			gui.Enabled = false
		end,
		isOpen = function(): boolean
			return open
		end,
	}
end

return StarterPanel

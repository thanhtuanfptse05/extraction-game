--!strict
-- Bảng gói khởi đầu ở NPC khởi đầu (bản vẽ GĐ2.6 bảng 4a, 4b, Tuán duyệt 22/12; D-012, D-066).
--   * Tiêu đề "Gói khởi đầu", số món bên phải; dòng giải thích; lưới ô các món của gói, món nào cũng có mác khóa.
--   * Quyền nhận đang bật: nút Nhận (F) và Đóng (Esc); còn món khởi đầu cũ thì có khung báo sẽ thu lại bao nhiêu món.
--   * Đã nhận: dòng "Bạn đã nhận gói rồi...", ô mờ, nút "Đã nhận" bị khóa.
--   * Dòng cuối: đồ vào balo, không vừa thì vào hòm nhận đồ trong phòng.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Data.Items)
local Kit = require(ReplicatedStorage.Shared.Data.Kit)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local FitScreen = require(script.Parent.FitScreen)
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

local WIDTH = 480 -- rộng hơn bản vẽ (420) để chừa chỗ cho chữ dịch dài
local COLUMNS = 5
local CELL = 62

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
		table.insert(list, { id = item.item, count = item.count })
	end
	return list
end

local StarterPanel = {}

function StarterPanel.create(actions: Actions): Screen
	local list = entries()

	local gui = Instance.new("ScreenGui")
	gui.Name = "StarterPanel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Tránh các nút của Roblox ở góc trên (chạy thử 22/12 lần 3: tiêu đề bảng bị nút menu che).
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 20
	gui.Enabled = false
	Scale.attach(gui)

	local rows = math.ceil(#list / COLUMNS)
	local panel = Panel.create({
		name = "Panel",
		size = UDim2.fromOffset(WIDTH, 250 + rows * (CELL + 8)),
		titleKey = "starter.title",
		noteKey = "starter.count",
		noteArgs = { count = #list },
		parent = gui,
	})
	panel.instance.AnchorPoint = Vector2.new(1, 0.5)
	panel.instance.Position = UDim2.new(1, -48, 0.5, 0)
	panel.instance.Parent = gui
	-- Cao theo nội dung (chạy thử 22/12: chiều cao cố định để lại khoảng trống lớn trên hàng nút), và thu nhỏ khi
	-- màn thấp hơn bảng (điện thoại).
	panel.instance.Size = UDim2.fromOffset(WIDTH, 0)
	panel.instance.AutomaticSize = Enum.AutomaticSize.Y
	panel.body.Size = UDim2.fromScale(1, 0)
	panel.body.AutomaticSize = Enum.AutomaticSize.Y
	FitScreen.shrink(panel.instance, gui, 8)

	local function text(name: string, order: number, color: string?): Label.Label
		local made = Label.create({
			name = name,
			style = "small",
			color = Color3.fromHex(color or Tokens.color.frameText),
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
	grid.Size = UDim2.new(1, 0, 0, rows * (CELL + 8))
	grid.Parent = panel.body
	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.fromOffset(CELL, CELL)
	gridLayout.CellPadding = UDim2.fromOffset(8, 8)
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
				image = Spawner.icon(def.model or def.id),
				count = if entry.count > 1 then entry.count else nil,
				tagged = true, -- mác khóa: đồ khởi đầu
			}
			else nil
		cell.set(views[index])
		table.insert(cells, cell)
	end

	-- Khung báo thu lại đồ cũ (bản vẽ 4b khung 1).
	local warning = Instance.new("Frame")
	warning.Name = "Recall"
	warning.LayoutOrder = 4
	warning.Size = UDim2.fromScale(1, 0)
	warning.AutomaticSize = Enum.AutomaticSize.Y
	warning.BackgroundColor3 = Color3.fromHex("#FFE3A3")
	warning.Parent = panel.body
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = warning
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = warning
	local warningText = Label.create({
		name = "Text",
		style = "small",
		bold = true,
		color = Color3.fromHex("#C0392B"),
		wrap = true,
		parent = warning,
	})
	warningText.instance.Size = UDim2.fromScale(1, 0)
	warningText.instance.AutomaticSize = Enum.AutomaticSize.Y

	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.LayoutOrder = 5
	buttons.BackgroundTransparency = 1
	buttons.Size = UDim2.new(1, 0, 0, Tokens.size.buttonHeight + 6)
	buttons.Parent = panel.body
	local buttonRow = Instance.new("UIListLayout")
	buttonRow.FillDirection = Enum.FillDirection.Horizontal
	buttonRow.Padding = UDim.new(0, 10)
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

	local footer = text("Footer", 6, Tokens.color.frameTextDim)
	footer.setKey("starter.footer")

	local open = false
	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		show = function(view: Types.StarterView)
			about.setKey(if view.claimable then "starter.about" else "starter.claimed_about")
			warning.Visible = view.claimable and view.recall > 0
			warningText.setKey("starter.recall", { count = view.recall })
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

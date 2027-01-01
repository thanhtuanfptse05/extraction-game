--!strict
-- Khung của menu dev (chỉ bản Dev và Studio): bật, tắt, danh sách phần, nhãn nhỏ khi đã đóng.
-- Khung không biết gì về súng. Thêm một phần: DevMenu.addSection({ key, titleKey, build }). Hiện có phần Súng
-- (UI/GunTuningPanel); menu dev chung cho mọi món sẽ thêm phần vào đây.
--   * PC: bảng 640 x 850 bên phải màn 1600 x 900. Cửa sổ hẹp: bảng 500 x 342 bên phải, không có tiêu đề.
--   * Trận vẫn chạy khi menu mở. UIState "dev_menu" nhả chuột và chặn bắn như mọi màn khác.
-- Bản vẽ: docs/design/GD4/GD4-chinh-sung-1-pc.png, GD4-chinh-sung-2-dien-thoai.png (Tuán duyệt 26/12).

local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local Theme = require(script.Parent.Theme)
local Players = game:GetService("Players")

local DevBits = require(script.Parent.DevBits)
local FitScreen = require(script.Parent.FitScreen)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local UIState = require(script.Parent.UIState)

local SCREEN = "dev_menu"
local MENU_SCREEN = { SCREEN }
local PC = { width = 640, height = 850, right = 24, margin = 22 }
local NARROW = { width = 500, height = 366, right = 8, margin = 6 }
local TAG_PC = { x = 14, bottom = 190 }
local WIDE_PC = 790

export type Host = {
	content: Frame, -- khung của phần này: rộng hết bảng, cao hết phần còn lại
	header: Frame?, -- chỗ bên phải tiêu đề (PC)
	compact: boolean, -- cửa sổ hẹp
	close: () -> (),
}
export type Built = { refresh: () -> () }
export type Section = { key: string, titleKey: string, build: (Host) -> Built }

export type Menu = {
	addSection: (Section) -> (),
	refresh: () -> (),
	select: (string) -> (),
	setOpen: (boolean) -> (),
	isOpen: () -> boolean,
	setTag: (key: string?, args: { [string]: any }?, tuned: boolean?) -> (),
}

local DevMenu = {}

-- `onOpen` chạy ngay trước khi menu mở (phần súng chọn sẵn khẩu đang cầm).
function DevMenu.create(onOpen: (() -> ())?): Menu
	local playerGui = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	local sections: { Section } = {}
	local active = 1
	local open = false
	local built: Built? = nil

	local gui = Instance.new("ScreenGui")
	gui.Name = "DevMenu"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 25
	gui.Enabled = false
	local kitScale = Scale.attach(gui)
	Theme.freeMouse(gui)
	gui.Parent = playerGui

	-- Nhãn nhỏ: màn riêng, vì đứng trong vùng an toàn của các nút Roblox và ẩn khi có màn khác mở.
	local hud = Instance.new("ScreenGui")
	hud.Name = "DevMenuHud"
	hud.ResetOnSpawn = false
	hud.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	hud.AutoLocalize = false
	hud.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	hud.DisplayOrder = 12
	Scale.attach(hud)
	hud.Parent = playerGui
	local tag = Instance.new("Frame")
	tag.Name = "Tag"
	tag.AutomaticSize = Enum.AutomaticSize.XY
	tag.Visible = false
	Panel.decorate(tag, 12)
	tag.Parent = hud
	local tagPad = Instance.new("UIPadding")
	tagPad.PaddingLeft = UDim.new(0, 11)
	tagPad.PaddingRight = UDim.new(0, 11)
	tagPad.PaddingTop = UDim.new(0, 4)
	tagPad.PaddingBottom = UDim.new(0, 4)
	tagPad.Parent = tag
	local tagText = Label.create({ name = "Text", style = "small", parent = tag })

	local function refreshHud()
		hud.Enabled = not UIState.anyOpenExcept(MENU_SCREEN)
		tag.AnchorPoint = Vector2.new(0, 1)
		tag.Position = UDim2.new(0, TAG_PC.x, 1, -TAG_PC.bottom)
	end

	local menu: Menu
	local rebuild: () -> ()
	local selectPage: ((number) -> ())? = nil

	function rebuild()
		local old = gui:FindFirstChild("Panel")
		if old then
			old:Destroy()
		end
		built = nil
		local section = sections[active]
		if section == nil then
			return
		end
		local compact = gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.X < 900
		local look = if compact then NARROW else PC
		local panel = Panel.create({
			name = "Panel",
			size = UDim2.fromOffset(if not compact and #sections > 1 then WIDE_PC else look.width, look.height),
			titleKey = "dev.title",
			parent = gui,
		})
		panel.instance.AnchorPoint = Vector2.new(1, 0)
		panel.instance.Position = UDim2.new(1, -look.right, 0, look.margin)
		panel.instance.Active = true -- bấm vào nền bảng không xuyên xuống game
		FitScreen.height(panel.instance, gui, kitScale, look.height, look.margin)

		local headerSlot: Frame? = nil
		local header = panel.body:FindFirstChild("Header")
		if header then
			local slot = Instance.new("Frame")
			slot.Name = "Slot"
			slot.LayoutOrder = 2
			slot.BackgroundTransparency = 1
			slot.AutomaticSize = Enum.AutomaticSize.XY
			local actions = Instance.new("Frame")
			actions.Name = "HeaderActions"
			actions.BackgroundTransparency = 1
			actions.LayoutOrder = 2
			actions.Size = UDim2.fromOffset(0, if compact then 44 else 36)
			actions.AutomaticSize = Enum.AutomaticSize.X
			actions.Parent = header
			local buttons = Instance.new("UIListLayout")
			buttons.FillDirection = Enum.FillDirection.Horizontal
			buttons.VerticalAlignment = Enum.VerticalAlignment.Center
			buttons.SortOrder = Enum.SortOrder.LayoutOrder
			buttons.Padding = UDim.new(0, 12)
			buttons.Parent = actions
			slot.Parent = actions
			local closeButton = U.Button(
				actions,
				"CloseMenu",
				0,
				0,
				if compact then 44 else 38,
				if compact then 36 else 35,
				"×",
				T.Button.Danger,
				function()
					menu.setOpen(false)
				end,
				24,
				if compact then 44 else nil
			)
			closeButton.LayoutOrder = 3
			headerSlot = slot
		end

		local content = panel.content
		content.AutomaticSize = Enum.AutomaticSize.None
		content.Size = UDim2.fromScale(1, 0)
		local fill = Instance.new("UIFlexItem")
		fill.FlexMode = Enum.UIFlexMode.Fill
		fill.Parent = content

		local area = content
		local selectSection: (number) -> ()
		local chips: { DevBits.Chip } = {}
		if #sections > 1 then
			local row = DevBits.row("Sections", 1, 5, compact, content)
			area = Instance.new("Frame")
			area.Name = "SectionContent"
			area.BackgroundTransparency = 1
			area.Parent = content
			if compact then
				local list = Instance.new("UIListLayout")
				list.SortOrder = Enum.SortOrder.LayoutOrder
				list.Padding = UDim.new(0, 6)
				list.Parent = content
				area.LayoutOrder = 2
				area.Size = UDim2.fromScale(1, 0)
				local fit = Instance.new("UIFlexItem")
				fit.FlexMode = Enum.UIFlexMode.Fill
				fit.Parent = area
			else
				local navWidth = 118
				row.Size = UDim2.new(0, navWidth - 6, 1, 0)
				row.AutomaticSize = Enum.AutomaticSize.None
				local layout = row:FindFirstChildOfClass("UIListLayout") :: UIListLayout
				layout.FillDirection = Enum.FillDirection.Vertical
				layout.VerticalAlignment = Enum.VerticalAlignment.Top
				area.Position = UDim2.fromOffset(navWidth, 0)
				area.Size = UDim2.new(1, -navWidth, 1, 0)
			end
			for index, item in sections do
				local chip = DevBits.chip({
					name = item.key,
					key = item.titleKey,
					order = index,
					height = if compact then 44 else 36,
					parent = row,
					onPress = function()
						selectSection(index)
					end,
				})
				if not compact then
					chip.instance.AutomaticSize = Enum.AutomaticSize.None
					chip.instance.Size = UDim2.new(1, 0, 0, 48)
				end
				chips[index] = chip
			end
		end

		local pages: { [number]: { content: Frame, header: Frame?, built: Built } } = {}
		selectSection = function(index: number)
			local oldPage = pages[active]
			if oldPage and active ~= index then
				oldPage.content.Visible = false
				if oldPage.header then
					oldPage.header.Visible = false
				end
			end
			active = index
			local page = pages[index]
			if page == nil then
				local item = sections[index]
				local body = Instance.new("Frame")
				body.Name = item.key
				body.BackgroundTransparency = 1
				body.Size = UDim2.fromScale(1, 1)
				body.Parent = area
				local pageHeader: Frame? = nil
				if headerSlot then
					local slot = Instance.new("Frame")
					slot.Name = item.key
					slot.BackgroundTransparency = 1
					slot.AutomaticSize = Enum.AutomaticSize.XY
					slot.Parent = headerSlot
					pageHeader = slot
				end
				page = {
					content = body,
					header = pageHeader,
					built = item.build({
						content = body,
						header = pageHeader,
						compact = compact,
						close = function()
							menu.setOpen(false)
						end,
					}),
				}
				pages[index] = page
			end
			page.content.Visible = true
			if page.header then
				page.header.Visible = true
			end
			for order, chip in chips do
				chip.setOn(order == active)
			end
			built = page.built
			page.built.refresh()
		end
		selectPage = selectSection
		selectSection(active)
	end

	menu = {
		addSection = function(section: Section)
			table.insert(sections, section)
			if open then
				rebuild()
			end
		end,
		refresh = function()
			local current = built
			if open and current then
				current.refresh()
			end
		end,
		select = function(key: string)
			for index, section in sections do
				if section.key == key and index ~= active then
					if selectPage then
						selectPage(index)
					else
						active = index
						rebuild()
					end
					return
				end
			end
		end,
		setOpen = function(value: boolean)
			if value == open or (value and UIState.anyOpenExcept(MENU_SCREEN)) then
				return
			end
			open = value
			if open then
				if onOpen then
					onOpen()
				end
				if built == nil then
					rebuild()
				else
					built.refresh()
				end
			end
			gui.Enabled = open
			UIState.set(SCREEN, open)
		end,
		isOpen = function(): boolean
			return open
		end,
		setTag = function(key: string?, args: { [string]: any }?, tuned: boolean?)
			tag.Visible = key ~= nil
			tagText.setKey(key, args)
			tagText.setColor(Color3.fromHex(if tuned then "#C25A00" else Tokens.color.frameText))
		end,
	}

	UIState.onChanged(refreshHud)
	refreshHud()
	return menu
end

return DevMenu

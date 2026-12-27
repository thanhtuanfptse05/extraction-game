--!strict
-- Danh mục F4: cấp súng và phụ kiện rời. Việc lắp thuộc màn balo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AttachmentItems = require(ReplicatedStorage.Shared.Data.ItemGroups.AttachmentItems)
local GunTuning = require(ReplicatedStorage.Shared.Util.GunTuning)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local TuningSets = require(ReplicatedStorage.Shared.Util.TuningSets)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local Button = require(script.Parent.Kit.Button)
local DevBits = require(script.Parent.DevBits)
local DevMenu = require(script.Parent.DevMenu)
local GunPreview = require(script.Parent.GunPreview)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Tokens = require(script.Parent.Kit.Tokens)

local GunTuningPanel = {}
local INK = Color3.fromHex(Tokens.color.cellText)
local EMPTY = TuningSets.new()

export type View = {
	enabled: boolean,
	loaded: boolean,
	takeResult: string?,
	gun: string,
	all: { [string]: TuningSets.Sets },
}
export type Actions = {
	selectGun: (id: string) -> (),
	send: (action: string, id: string?) -> (),
}

type Entry = { id: string, key: string, part: Types.AttachmentDef? }

local function gunName(id: string): string
	return Items.byId[id].nameKey
end

function GunTuningPanel.build(host: DevMenu.Host, actions: Actions, getView: () -> View): DevMenu.Built
	local content = host.content
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = content
	local tabs = DevBits.row("Tabs", 1, 6, true, content)
	local filter = Instance.new("TextBox")
	filter.Name = "Search"
	filter.LayoutOrder = 2
	filter.Size = UDim2.new(1, 0, 0, 38)
	filter.BackgroundColor3 = Color3.fromHex(Tokens.color.white)
	filter.TextColor3 = INK
	filter.FontFace = Label.font("small")
	filter.TextSize = Label.textSize("small")
	filter.Text = ""
	filter.ClearTextOnFocus = false
	filter.TextXAlignment = Enum.TextXAlignment.Left
	Panel.decorate(filter, 8)
	filter.Parent = content
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = filter

	local group = Label.create({ name = "Compatible", style = "small", parent = content })
	group.instance.LayoutOrder = 3
	local rows = Instance.new("ScrollingFrame")
	rows.Name = "Catalog"
	rows.LayoutOrder = 4
	rows.BackgroundTransparency = 1
	rows.Size = UDim2.fromScale(1, 0)
	rows.AutomaticCanvasSize = Enum.AutomaticSize.Y
	rows.CanvasSize = UDim2.fromOffset(0, 0)
	rows.ScrollBarThickness = 6
	rows.Parent = content
	local fill = Instance.new("UIFlexItem")
	fill.FlexMode = Enum.UIFlexMode.Fill
	fill.Parent = rows
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Padding = UDim.new(0, 5)
	rowLayout.Parent = rows

	local bottom = DevBits.row("Selection", 5, 8, true, content)
	local selected = Label.create({ name = "Name", style = "small", parent = bottom })
	selected.instance.LayoutOrder = 1
	local take =
		Button.create({ name = "Take", key = "dev.take", variant = "secondary", layoutOrder = 2, parent = bottom })
	local ammo = Button.create({
		name = "TakeAmmo",
		key = "dev.take_ammo",
		variant = "neutral",
		layoutOrder = 3,
		parent = bottom,
	})
	local close =
		Button.create({ name = "Close", key = "tune.close", variant = "neutral", layoutOrder = 4, parent = bottom })
	close.activated:Connect(host.close)
	ammo.activated:Connect(function()
		actions.send("take_ammo")
	end)
	local status = Label.create({ name = "Status", style = "small", wrap = true, parent = content })
	status.instance.LayoutOrder = 6
	status.instance.Size = UDim2.fromScale(1, 0)
	status.instance.AutomaticSize = Enum.AutomaticSize.Y

	local showParts = false
	local selectedPart: string? = nil
	local selectedEntry: Entry? = nil
	local lastGun: string? = nil
	local refresh: () -> ()
	local rebuild: () -> ()
	local gunsChip = DevBits.chip({
		name = "Guns",
		key = "dev.guns",
		order = 1,
		height = 40,
		parent = tabs,
		onPress = function()
			if showParts then
				showParts = false
				rebuild()
			end
		end,
	})
	local partsChip = DevBits.chip({
		name = "Attachments",
		key = "bag.action.attachments",
		order = 2,
		height = 40,
		parent = tabs,
		onPress = function()
			if not showParts then
				showParts = true
				rebuild()
			end
		end,
	})

	local rowChips: { [string]: DevBits.Chip } = {}
	local visibleEntries: { Entry } = {}
	local function chooseEntry(view: View): Entry?
		local wanted = if showParts then selectedPart else view.gun
		for _, entry in visibleEntries do
			if entry.id == wanted then
				return entry
			end
		end
		return if showParts then visibleEntries[1] else nil
	end

	refresh = function()
		local view = getView()
		if lastGun ~= view.gun and showParts then
			rebuild()
			return
		end
		lastGun = view.gun
		gunsChip.setOn(not showParts)
		partsChip.setOn(showParts)
		group.instance.Visible = showParts
		group.setKey("dev.parts_for", { gun = Text.get(gunName(view.gun)) })
		selectedEntry = chooseEntry(view)
		local entry = selectedEntry
		selected.setKey(if entry then entry.key else "dev.no_items")
		take.setEnabled(view.loaded and entry ~= nil)
		ammo.instance.Visible = not showParts
		ammo.setEnabled(view.loaded and entry ~= nil)
		for id, chip in rowChips do
			chip.setOn(entry ~= nil and entry.id == id)
		end
		local result = view.takeResult
		status.instance.Visible = not view.loaded or result ~= nil
		status.setKey(
			if not view.loaded
				then "tune.loading"
				elseif result == "ok" then "dev.gun_taken"
				elseif result == "attachment" then "dev.attachment_taken"
				elseif result == "ammo" then "dev.ammo_taken"
				else "dev.result.unavailable"
		)
	end

	rebuild = function()
		local view = getView()
		lastGun = view.gun
		for _, child in rows:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		table.clear(rowChips)
		table.clear(visibleEntries)
		local wanted = string.lower(filter.Text)
		local function add(entry: Entry)
			if
				not string.find(string.lower(Text.get(entry.key)), wanted, 1, true)
				and not string.find(entry.id, wanted, 1, true)
			then
				return
			end
			table.insert(visibleEntries, entry)
			local row = DevBits.row(entry.id, #visibleEntries, 8, false, rows)
			local art = Instance.new("Frame")
			art.Name = "Preview"
			art.BackgroundTransparency = 1
			art.Size = UDim2.fromOffset(82, 42)
			art.Parent = row
			local gun = Guns.byItem[if entry.part then view.gun else entry.id]
			local part = entry.part
			if gun and (not part or part.look) then
				GunPreview.mount(
					art,
					gun,
					UDim2.fromScale(1, 1),
					UDim2.fromOffset(0, 0),
					if part then part.look else nil
				)
			end
			rowChips[entry.id] = DevBits.chip({
				name = "Select",
				key = if part and not part.look then "dev.attachment_stats_only" else entry.key,
				args = if part and not part.look then { name = Text.get(entry.key) } else nil,
				order = 1,
				height = 40,
				parent = row,
				onPress = function()
					if showParts then
						selectedPart = entry.id
						refresh()
					else
						actions.selectGun(entry.id)
					end
				end,
			})
		end
		if showParts then
			local sheet = GunTuning.sheet(view.gun)
			local parts: { Types.AttachmentDef } = if sheet then sheet.items else {}
			for _, part in parts do
				add({ id = AttachmentItems.id(part.id), key = part.nameKey, part = part })
			end
		else
			for _, id in Weapons.order do
				add({ id = id, key = gunName(id) })
			end
		end
		rows.CanvasPosition = Vector2.zero
		refresh()
	end

	take.activated:Connect(function()
		local entry = selectedEntry
		if entry then
			if entry.part then
				actions.send("take_attachment", entry.id)
			else
				actions.send("take")
			end
		end
	end)
	filter:GetPropertyChangedSignal("Text"):Connect(rebuild)
	local function languageChanged()
		filter.PlaceholderText = Text.get("dev.search")
		rebuild()
	end
	content.Destroying:Connect(Text.onLanguageChanged(languageChanged))
	languageChanged()
	return { refresh = refresh }
end

function GunTuningPanel.tag(
	gunId: string,
	sets: TuningSets.Sets?,
	enabled: boolean
): (string, { [string]: any }, boolean)
	local current = sets or EMPTY
	local set = if current.current == 0
		then Text.get("tune.set_original")
		else Text.get("tune.set", { index = current.current })
	local args: { [string]: any } = { gun = Text.get(gunName(gunId)), set = set }
	if TuningSets.isEmpty(current.draft) then
		return "tune.tag", args, false
	end
	args.state = Text.get(
		if not enabled then "tune.tag_off" elseif TuningSets.dirty(current) then "tune.tag_unsaved" else "tune.tag_tuned"
	)
	return "tune.tag_state", args, enabled
end

return GunTuningPanel

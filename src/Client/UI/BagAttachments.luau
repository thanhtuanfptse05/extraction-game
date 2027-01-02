--!strict
-- Màn phụ kiện của một khẩu súng trên người. Server xác nhận từng giao dịch.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AttachmentItems = require(ReplicatedStorage.Shared.Data.ItemGroups.AttachmentItems)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local Button = require(script.Parent.Kit.Button)
local DevBits = require(script.Parent.DevBits)
local GunPreview = require(script.Parent.GunPreview)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)

local BagAttachments = {}

function BagAttachments.create(parent: GuiObject)
	local overlay = Instance.new("TextButton")
	overlay.Name = "GunAttachments"
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.45
	overlay.AutoButtonColor = false
	overlay.Text = ""
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.ZIndex = 48
	overlay.Visible = false
	overlay.Parent = parent

	local panel = Panel.create({ name = "Attachments", size = UDim2.fromScale(0.86, 0.86), parent = overlay })
	panel.instance.Position = UDim2.fromScale(0.5, 0.5)
	panel.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.instance.Active = true
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(600, 650)
	limit.Parent = panel.instance

	local body = panel.content
	body.AutomaticSize = Enum.AutomaticSize.None
	local stretch = Instance.new("UIFlexItem")
	stretch.FlexMode = Enum.UIFlexMode.Fill
	stretch.Parent = body
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)
	list.Parent = body

	local header = DevBits.row("Header", 1, 8, true, body)
	local title = Label.create({ name = "Title", style = "body", bold = true, parent = header })
	title.instance.LayoutOrder = 1
	local close = Button.create({
		name = "Close",
		key = "tune.close",
		small = true,
		variant = "neutral",
		layoutOrder = 2,
		parent = header,
	})
	local rows = Instance.new("ScrollingFrame")
	rows.Name = "Slots"
	rows.LayoutOrder = 2
	rows.Size = UDim2.fromScale(1, 0)
	rows.BackgroundTransparency = 1
	rows.AutomaticCanvasSize = Enum.AutomaticSize.Y
	rows.CanvasSize = UDim2.fromOffset(0, 0)
	rows.ScrollBarThickness = 6
	rows.ScrollingDirection = Enum.ScrollingDirection.Y
	rows.Parent = body
	local gutter = Instance.new("UIPadding")
	gutter.PaddingLeft = UDim.new(0, 4)
	gutter.PaddingRight = UDim.new(0, rows.ScrollBarThickness + 4)
	gutter.PaddingTop = UDim.new(0, 4)
	gutter.PaddingBottom = UDim.new(0, 6)
	gutter.Parent = rows
	local fill = Instance.new("UIFlexItem")
	fill.FlexMode = Enum.UIFlexMode.Fill
	fill.Parent = rows
	local scrollerLayout = Instance.new("UIListLayout")
	scrollerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	scrollerLayout.Padding = UDim.new(0, 5)
	scrollerLayout.Parent = rows
	local status = Label.create({ name = "Status", style = "small", wrap = true, parent = body })
	status.instance.LayoutOrder = 3
	status.instance.Size = UDim2.fromScale(1, 0)
	status.instance.AutomaticSize = Enum.AutomaticSize.Y
	status.instance.Visible = false

	local activeUid: string? = nil
	local function hide()
		activeUid = nil
		overlay.Visible = false
	end
	close.activated:Connect(hide)

	local function refresh(inventory: Types.Inventory)
		local uid = activeUid
		if not uid then
			return
		end
		local stack = Inventory.gunCandidate(inventory, uid)
		local def = if stack then Items.byId[stack.id] else nil
		local weapon = if def then def.weapon else nil
		if not stack or not def or not weapon then
			hide()
			return
		end
		for _, child in rows:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		title.setKey("bag.attachments.title", { gun = Text.get(def.nameKey) })
		local gun = Guns.byItem[stack.id]
		if gun then
			local picture = Instance.new("Frame")
			picture.Name = "MountedGun"
			picture.BackgroundTransparency = 1
			picture.LayoutOrder = 1
			picture.Size = UDim2.new(1, -10, 0, 86)
			picture.Parent = rows
			GunPreview.mount(
				picture,
				gun,
				UDim2.fromScale(1, 1),
				UDim2.fromOffset(0, 0),
				nil,
				LiveGuns.look(weapon, AttachmentItems.selection(stack))
			)
		end
		local serial = 1
		local function line(
			name: string,
			key: string,
			actionKey: string?,
			slot: string?,
			partUid: string?,
			mountedUid: string?
		)
			serial += 1
			local row = DevBits.row(name, serial, 8, true, rows)
			local label = Label.create({ name = "Name", style = "small", key = key, parent = row })
			label.instance.LayoutOrder = 1
			if actionKey and slot then
				local button = Button.create({
					name = "Action",
					key = actionKey,
					small = true,
					variant = "secondary",
					layoutOrder = 2,
					parent = row,
				})
				button.activated:Connect(function()
					status.instance.Visible = false
					Net.event("GunAttachment"):FireServer(uid, slot, partUid, mountedUid)
				end)
			end
		end
		local hasCompatible = false
		for _, slot in Types.ATTACHMENT_SLOTS do
			line(slot, `tune.slot.{slot}`)
			local part = if stack.attachments then stack.attachments[slot] else nil
			local item = if part then Items.byId[part.id] else nil
			local mountedUid = if part then part.uid else nil
			line(
				"Mounted",
				if item then item.nameKey else "bag.attachments.empty",
				if item then "tune.remove" else nil,
				slot,
				nil,
				mountedUid
			)
			local seen: { [string]: boolean } = {}
			for _, available in inventory.cells do
				if available.lock or seen[available.id] then
					continue
				end
				local attachment = AttachmentItems.definition(weapon, available.id)
				if attachment and attachment.slot == slot then
					hasCompatible = true
					seen[available.id] = true
					line(available.id, attachment.nameKey, "tune.fit", slot, available.uid, mountedUid)
				end
			end
		end
		if not hasCompatible then
			line("EmptyBackpack", "bag.attachments.no_parts")
		end
	end

	local connection = Net.event("GunAttachmentResult").OnClientEvent:Connect(function(uid: string, ok: boolean)
		if uid == activeUid then
			status.setKey("bag.attachments.failed")
			status.instance.Visible = not ok
		end
	end)
	overlay.Destroying:Connect(function()
		connection:Disconnect()
	end)
	return {
		open = function(uid: string, inventory: Types.Inventory)
			activeUid = uid
			status.instance.Visible = false
			overlay.Visible = true
			rows.CanvasPosition = Vector2.zero
			refresh(inventory)
		end,
		close = hide,
		refresh = refresh,
	}
end

return BagAttachments

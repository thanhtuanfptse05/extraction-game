--!strict
-- A stable button keeps drag registrations and gamepad focus while its contents change.
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local Cell = require(script.Parent.Kit.Cell)
local Art = require(script.Parent.DevCollectibleIcons)
local Text = require(game:GetService("ReplicatedStorage").Shared.Util.Text)
local P = T.Palette
local BagCell = {}
local ghosts = {
	head = "gear_helmet_t1",
	armor = "gear_armor_t1",
	gun1 = "wpn_ak_47",
	gun2 = "wpn_glock_17",
	melee = "wpn_knife",
	rig = "gear_rig_tn2a",
	backpack = "gear_backpack_bl12",
}
local GHOST_TRANSPARENCY = 0.78
local function ghost(parent: Frame, key: string, w: number, h: number, image: string?)
	local id = ghosts[key]
	local art = if id then Art.forItem(id, w >= h * 1.5) else nil
	if not art and not image then
		return
	end
	local icon = Instance.new("ImageLabel")
	icon.Name = "Ghost"
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(w - 22, h - 20)
	icon.Position = UDim2.fromOffset(11, 10)
	icon.ScaleType = Enum.ScaleType.Fit
	if art then
		Art.display(icon, art)
	else
		icon.Image = image or ""
	end
	-- Chỉ bóng của món (D-180): nhân với đen là mất hết chi tiết, còn đúng hình dáng.
	icon.ImageTransparency = GHOST_TRANSPARENCY
	icon.ImageColor3 = Color3.new(0, 0, 0)
	icon.Parent = parent
end

function BagCell.create(opts: Cell.Options): Cell.Cell
	local button = Instance.new("TextButton")
	local w = opts.width or 56
	local h = opts.height or w
	button.Name = opts.name
	button.Size = UDim2.fromOffset(w, h)
	button.BackgroundTransparency = 1
	button.AutoButtonColor = false
	button.Text = ""
	button.Parent = opts.parent
	local view: Cell.View? = nil
	local face: Frame? = nil
	local selected, hover, locked = false, false, false
	local drop: Cell.DropState? = nil
	local image: string? = nil
	local keyMark: string? = nil
	local corner: string? = nil
	local function outline()
		local panel = face
		if not panel then
			return
		end
		local line = panel:FindFirstChildOfClass("UIStroke")
		if line then
			line.Color = if drop == "accept"
				then P.BtnConfirm
				elseif drop == "reject" or locked then P.BtnDanger
				elseif selected or hover then P.AccentSelect
				elseif view then P.InkBorder
				else P.EmptySlotBorder
			line.Thickness = if drop
					or selected
					or hover
				then T.Stroke.Selected
				elseif view then T.Stroke.Ink
				else T.Stroke.Thin
		end
	end
	local function draw()
		for _, child in button:GetChildren() do
			if not child:IsA("UIScale") then -- tỉ lệ của bóng đang kéo (BagDrag)
				child:Destroy()
			end
		end
		local v = view
		local count = if v
			then v.countText or (if v.count and v.count > 1
				then Text.number(v.count)
				elseif v.plus then "+" .. Text.number(v.plus)
				else nil)
			else nil
		local f = U.ItemSlot(button, 0, 0, h, v, if count and (w == h or v and v.turn) then 15 else 0, false, false, w)
		face = f
		if not v then
			ghost(f, button.Name, w, h, image)
		end
		if count and v then
			local color = if v.wear == "broken"
				then P.BtnDanger
				elseif v.wear == "low" then P.AccentSelect
				else P.TextDark
			local l = U.Label(f, 2, h - 24, w - 7, 19, count, if h >= 80 then 17 else 15, color, T.Typography.Title)
			l.TextXAlignment = Enum.TextXAlignment.Right
			if v.big and h < 80 then
				-- Súng 2 ô trên lưới: ảnh chiếm trọn ô như bản vẽ, số đè lên góc nên có viền trắng cho dễ đọc.
				local rim = Instance.new("UIStroke")
				rim.Color = P.CardBg
				rim.Thickness = 2
				rim.Parent = l
			elseif w >= h * 1.5 then
				local icon = f:FindFirstChild("Icon")
				if icon and icon:IsA("ImageLabel") then
					-- A wide weapon can reach the lower corner, especially with drum magazines.
					local reserved =
						math.min(math.floor(w * 0.45), math.ceil((utf8.len(count) or #count) * l.TextSize * 0.69) + 6)
					icon.Size = UDim2.fromOffset(w - 10 - reserved, h - 10)
					l.Size = UDim2.fromOffset(reserved, 19)
					l.Position = UDim2.fromOffset(w - reserved - 5, h - 24)
				end
			end
		end
		if v and v.tagged then
			local tag = U.Frame(f, "Tag", w - 19, 3, 15, 10, P.BtnSecondary, 3, P.InkBorder)
			U.Frame(tag, "Hole", 10, 3, 3, 3, P.CardBg, 2, P.InkBorder)
		end
		if v and v.chip then
			local chip = U.Frame(f, "Rank", 3, 3, 16, 16, P.CardBg, 4, P.InkBorder)
			if v.chipColors then
				Cell.paint(chip, v.chipColors)
			end
			U.Label(chip, 0, 0, 16, 16, Text.number(v.chip), 13)
		elseif corner or keyMark then
			local value = corner or keyMark or ""
			local l = U.Label(f, 3, 2, w - 6, 15, value, 13, P.TextMutedDark)
			l.TextXAlignment = Enum.TextXAlignment.Left
		end
		outline()
	end
	local function over(on: boolean)
		hover = on
		outline()
	end
	button.MouseEnter:Connect(function()
		over(true)
	end)
	button.MouseLeave:Connect(function()
		over(false)
	end)
	return {
		instance = button,
		activated = button.Activated,
		set = function(v)
			view = v
			draw()
		end,
		setGhost = function(id)
			if id ~= image then
				image = id
				if not view then
					draw()
				end
			end
		end,
		setSelected = function(on)
			selected = on
			outline()
		end,
		setLocked = function(on)
			locked = on
			outline()
		end,
		setDropState = function(state)
			drop = state
			outline()
		end,
		forceHover = function(on)
			over(on == true)
		end,
		setKeyMark = function(value)
			if keyMark ~= value then
				keyMark = value
				draw()
			end
		end,
		setCornerKey = function(key)
			local val = if key then Text.get(key) else nil
			if corner ~= val then
				corner = val
				draw()
			end
		end,
		setCornerValue = function(value)
			corner = value
			draw()
		end,
		setSize = function(width, height)
			w = width
			h = height or width
			button.Size = UDim2.fromOffset(w, h)
			draw()
		end,
	}
end
return BagCell

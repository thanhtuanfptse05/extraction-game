--!strict
-- Thanh súng điện thoại. Ba vùng chạm độc lập dùng cùng SlotView và callback với WeaponBar.
local Shared = game:GetService("ReplicatedStorage").Shared
local Hud = require(Shared.Config.Hud)
local Text = require(Shared.Util.Text)
local Surface = require(script.Parent.Surface)
local Art = require(script.Parent.Parent.DevCollectibleIcons)
local Glyphs = require(script.Parent.Parent.WeaponGlyphs)
local Loadout = {}
function Loadout.create(parent: Instance)
	local spacer = Instance.new("Frame")
	spacer.Name = "WeaponBar"
	spacer.BackgroundTransparency = 1
	spacer.Size = UDim2.fromOffset(Hud.dock.phoneWidth, 55)
	spacer.Parent = parent
	local pick: ((number) -> ())? = nil
	local mode: (() -> ())? = nil
	local setters: { (any) -> () } = {}
	for i, k in { "gun1", "gun2", "knife" } do
		local face = Instance.new("Frame")
		face.Name = k
		face.BackgroundColor3 = Color3.fromHex("132030")
		face.BackgroundTransparency = 0.18
		Instance.new("UICorner").Parent = face
		local border = Instance.new("UIStroke")
		border.Parent = face
		border.BorderStrokePosition = Enum.BorderStrokePosition.Inner
		border.Thickness = 2
		local image = Instance.new("ImageLabel")
		image.Name = "Equipment"
		image.BackgroundTransparency = 1
		image.ScaleType = Enum.ScaleType.Fit
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Parent = face
		local ammo = Instance.new("TextLabel")
		ammo.BackgroundTransparency = 1
		ammo.TextColor3 = Color3.new(1, 1, 1)
		ammo.Font = Enum.Font.BuilderSansExtraBold
		ammo.TextScaled = true
		ammo.Text = ""
		ammo.Parent = face
		local constraint = Instance.new("UITextSizeConstraint")
		constraint.Parent = ammo
		constraint.MaxTextSize = 18
		local modes: { [string]: Frame } = {}
		for _, name in { "auto", "semi", "burst" } do
			local glyph = Glyphs.fireMode(face, name, Color3.fromHex("FFCA68"))
			glyph.AnchorPoint = Vector2.new(0.5, 0.5)
			glyph.Position = UDim2.fromScale(0.5, 0.22)
			glyph.Visible = false
			modes[name] = glyph
		end
		local root = Surface.bind(k, face)
		local hit = Surface.hit(root)
		local switching = false
		hit.Activated:Connect(function()
			if switching and mode then
				mode()
			elseif pick then
				pick(i)
			end
		end)
		spacer.Destroying:Connect(function()
			root:Destroy()
		end)
		if parent:IsA("GuiObject") then
			parent:GetPropertyChangedSignal("Visible"):Connect(function()
				face.Visible = parent.Visible
				hit.Visible = parent.Visible
			end)
		end
		setters[i] = function(view)
			local active = view.held and view.nameKey ~= nil
			local show = active and view.mag ~= nil
			switching = show and view.modeSwitch == true
			border.Color = if active then Color3.fromHex("FFCA68") else Color3.fromHex("1A2531")
			border.Thickness = if active then 2 else 1
			Art.equipment(
				image,
				view.nameKey,
				view.image or view.ghost,
				Hud.weaponBar.ghosts[if i == 3 then "melee" else k]
			)
			image.ImageTransparency = if view.nameKey then 0 else 0.57
			local compact = face.Size.X.Offset < 95
			image.Visible = not (show and compact)
			image.Size = if show then UDim2.fromScale(0.42, 0.66) else UDim2.fromScale(0.86, 0.82)
			image.Position = if show
				then UDim2.fromScale(0.24, if switching then 0.64 else 0.5)
				else UDim2.fromScale(0.5, 0.5)
			for name, glyph in modes do
				glyph.Visible = switching and name == view.fireMode
				glyph.Position = UDim2.fromScale(if compact then 0.5 else 0.24, 0.24)
			end
			ammo.Visible = show
			if show then
				ammo.Text = Text.number(view.mag)
					.. (
						if view.infinite
							then Text.get("hud.ammo_reserve_infinite")
							else Text.get("hud.ammo_reserve", { count = Text.number(view.reserve or 0) })
					)
				ammo.TextColor3 = view.magColor or Color3.new(1, 1, 1)
				ammo.TextTransparency = if view.faded then 0.45 else 0
				ammo.Size = if compact then UDim2.fromScale(0.92, 0.48) else UDim2.fromScale(0.49, 0.72)
				ammo.Position = if compact
					then UDim2.fromScale(0.04, if switching then 0.46 else 0.26)
					else UDim2.fromScale(0.47, 0.14)
			end
		end
	end
	return {
		instance = spacer,
		onPick = function(cb)
			pick = cb
		end,
		onMode = function(cb)
			mode = cb
		end,
		set = function(views)
			for i, draw in setters do
				draw(views[i] or {})
			end
		end,
	}
end
return Loadout

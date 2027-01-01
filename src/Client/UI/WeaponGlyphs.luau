--!strict
-- Hình nhỏ dùng chung của cụm vũ khí (bản vẽ GĐ1.6 bản 8, 9): ô số cấp đạn (tierBadge) và hình chế độ bắn
-- (fm-semi, fm-burst, fm-auto). Tách khỏi UI/CombatHud để thanh vũ khí (UI/WeaponBar) cũng dùng (GĐ2.8).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Label = require(script.Parent.Kit.Label)
local Style = require(script.Parent.Kit.Style)
local Tokens = require(script.Parent.Kit.Tokens)

local WeaponGlyphs = {}

local WHITE = Color3.new(1, 1, 1)
local OUTLINE = Color3.fromHex(Tokens.color.outline)

local function frame(name: string, parent: Instance): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Size = UDim2.fromOffset(0, 0)
	f.Parent = parent
	return f
end

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, thickness: number, position: Enum.BorderStrokePosition?)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.BorderStrokePosition = position or Enum.BorderStrokePosition.Inner
	s.Color = color
	s.Thickness = thickness
	s.Parent = parent
end

-- Ô số cấp: ô vuông màu bậc, viền 2, bo 6, số trắng có viền chữ. Bậc 7 là dải cầu vồng.
export type Badge = { instance: Frame, set: (tier: number?) -> () }

function WeaponGlyphs.badge(name: string, size: number, parent: Instance): Badge
	local box = frame(name, parent)
	box.Size = UDim2.fromOffset(size, size)
	box.BackgroundTransparency = 0
	box.BackgroundColor3 = WHITE
	corner(box, if size >= 24 then 6 else 5)
	stroke(box, OUTLINE, 2)
	local gradient = Instance.new("UIGradient")
	gradient.Parent = box
	local number = Label.create({
		name = "Tier",
		style = if size >= 24 then "count" else "tiny",
		bold = true,
		outline = true,
		color = WHITE,
		parent = box,
	})
	number.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	number.instance.Position = UDim2.fromScale(0.5, 0.5)
	number.instance.ZIndex = 2
	return {
		instance = box,
		set = function(tier: number?)
			box.Visible = tier ~= nil
			if tier == nil then
				return
			end
			local colors = Style.tierColors(math.clamp(tier, 1, Tokens.tierCount))
			if #colors == 1 then
				gradient.Color = ColorSequence.new(Color3.fromHex(colors[1]))
			else
				local points = {}
				for index, hex in colors do
					table.insert(points, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), Color3.fromHex(hex)))
				end
				gradient.Color = ColorSequence.new(points)
			end
			number.setColor(if tier == 4 then WHITE else OUTLINE)
			number.setValue(Text.number(tier))
		end,
	}
end

-- Hình chế độ bắn (khung 52 x 28 vẽ ở 26 x 14): viên đạn bo tròn, liên thanh thêm dấu ">".
function WeaponGlyphs.fireMode(parent: Instance, mode: string, color: Color3?): Frame
	local k = 0.5
	local fill = color or WHITE
	local icon = frame(`Mode_{mode}`, parent)
	icon.Size = UDim2.fromOffset(52 * k, 28 * k)
	local xs: { number } = if mode == "semi" then { 22 } elseif mode == "burst" then { 8, 22, 36 } else { 4, 14, 24, 34 }
	for index, x in xs do
		local bullet = frame(`Bullet{index}`, icon)
		bullet.Position = UDim2.fromOffset(x * k, 4 * k)
		bullet.Size = UDim2.fromOffset(8 * k, 18 * k)
		bullet.BackgroundTransparency = 0
		bullet.BackgroundColor3 = fill
		corner(bullet, 2)
		stroke(bullet, OUTLINE, 1, Enum.BorderStrokePosition.Outer)
	end
	if mode == "auto" then
		for index, y in { 11, 17 } do
			local arm = frame(`Chevron{index}`, icon)
			arm.AnchorPoint = Vector2.new(0.5, 0.5)
			arm.Position = UDim2.fromOffset(47 * k, y * k)
			arm.Size = UDim2.fromOffset(11.5 * k, 3 * k)
			arm.Rotation = if index == 1 then 45 else -45
			arm.BackgroundTransparency = 0
			arm.BackgroundColor3 = fill
			corner(arm, 1)
		end
	end
	return icon
end

return WeaponGlyphs

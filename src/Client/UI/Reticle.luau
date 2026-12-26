--!strict
-- Tâm ngắm trong lòng kính khi ngắm góc nhìn thứ nhất: vẽ bằng Frame ở đúng giữa màn hình, cỡ theo lòng kính.
-- Kiểu tâm theo bảng Models/GunSights (bản vẽ góc ngắm 26/12). Không có chữ, không cần dịch.

local Reticle = {}

local DARK = Color3.fromRGB(20, 20, 22)
local RED = Color3.fromRGB(255, 46, 30)

local gui: ScreenGui? = nil
local canvas: Frame? = nil
local shownKind, shownRadius = "", 0

type Pen = {
	line: (x0: number, y0: number, x1: number, y1: number, width: number, color: Color3) -> (),
	dot: (radius: number, color: Color3, x: number?, y: number?) -> (),
	arc: (radius: number, from: number, to: number, width: number, color: Color3) -> (),
}

local function pen(parent: Frame): Pen
	local self = {} :: Pen
	-- Nét từ (x0, y0) tới (x1, y1), tính từ tâm màn, đơn vị pixel; y dương là xuống dưới.
	function self.line(x0: number, y0: number, x1: number, y1: number, width: number, color: Color3)
		local stroke = Instance.new("Frame")
		stroke.BorderSizePixel = 0
		stroke.BackgroundColor3 = color
		stroke.AnchorPoint = Vector2.new(0.5, 0.5)
		stroke.Position = UDim2.new(0.5, (x0 + x1) / 2, 0.5, (y0 + y1) / 2)
		stroke.Size = UDim2.fromOffset(math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2), math.max(1, width))
		stroke.Rotation = math.deg(math.atan2(y1 - y0, x1 - x0))
		stroke.Parent = parent
	end
	function self.dot(radius: number, color: Color3, x: number?, y: number?)
		local circle = Instance.new("Frame")
		circle.BorderSizePixel = 0
		circle.BackgroundColor3 = color
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.new(0.5, x or 0, 0.5, y or 0)
		circle.Size = UDim2.fromOffset(radius * 2, radius * 2)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = circle
		circle.Parent = parent
	end
	-- Cung tròn từ góc `from` tới `to` (độ, 0 là bên phải, tăng theo chiều kim đồng hồ), ghép từ nét ngắn.
	function self.arc(radius: number, from: number, to: number, width: number, color: Color3)
		local steps = math.max(4, math.ceil((to - from) / 12))
		for i = 1, steps do
			local a = math.rad(from + (to - from) * (i - 1) / steps)
			local b = math.rad(from + (to - from) * i / steps + 1)
			self.line(
				math.cos(a) * radius,
				math.sin(a) * radius,
				math.cos(b) * radius,
				math.sin(b) * radius,
				width,
				color
			)
		end
	end
	return self
end

-- `r`: bán kính lòng kính (pixel); `u`: một pixel của màn cao 1080.
local DRAW: { [string]: (p: Pen, r: number, u: number) -> () } = {
	cham = function(p, _, u)
		p.dot(5 * u, RED)
	end,
	holo = function(p, _, u)
		p.arc(36 * u, 0, 360, 3 * u, RED)
		p.dot(3.2 * u, RED)
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			p.line(d[1] * 36 * u, d[2] * 36 * u, d[1] * 46 * u, d[2] * 46 * u, 3.4 * u, RED)
		end
	end,
	mong = function(p, r, u)
		p.arc(0.2 * r, -215, 35, 4 * u, DARK)
		p.dot(5 * u, RED)
		for _, m in { { 0.36, 0.07 }, { 0.48, 0.05 }, { 0.6, 0.035 } } do
			p.line(-m[2] * r, m[1] * r, m[2] * r, m[1] * r, 3 * u, DARK)
		end
	end,
	thap = function(p, r, u)
		for _, a in { -1, 1 } do
			p.line(a * 0.12 * r, 0, a * 0.55 * r, 0, 2.4 * u, DARK)
			p.line(a * 0.55 * r, 0, a * r, 0, 8 * u, DARK)
		end
		p.line(0, 0.12 * r, 0, 0.55 * r, 2.4 * u, DARK)
		p.line(0, 0.55 * r, 0, r, 8 * u, DARK)
		p.dot(4.5 * u, RED)
	end,
	bon = function(p, r, u)
		for _, a in { -1, 1 } do
			p.line(a * 0.05 * r, 0, a * r, 0, 2.4 * u, DARK)
			for _, k in { 0.2, 0.35, 0.5, 0.65 } do
				p.line(a * k * r, -0.022 * r, a * k * r, 0.022 * r, 2.4 * u, DARK)
			end
			p.line(a * 0.05 * r, 0.055 * r, 0, 0, 5 * u, RED)
		end
		p.line(0, -r, 0, -0.05 * r, 2.4 * u, DARK)
		p.line(0, 0.05 * r, 0, 0.7 * r, 2.4 * u, DARK)
		for _, m in { { 0.18, 0.075 }, { 0.32, 0.06 }, { 0.47, 0.045 }, { 0.62, 0.03 } } do
			p.line(-m[2] * r, m[1] * r, m[2] * r, m[1] * r, 2.6 * u, DARK)
		end
	end,
	nac1 = function(p, r, u)
		p.arc(0.17 * r, -60, 60, 5 * u, RED)
		p.arc(0.17 * r, 120, 240, 5 * u, RED)
		p.dot(5 * u, RED)
	end,
	nac4 = function(p, r, u)
		p.arc(0.17 * r, -60, 60, 4 * u, RED)
		p.arc(0.17 * r, 120, 240, 4 * u, RED)
		p.dot(3.5 * u, RED)
		for _, a in { -1, 1 } do
			p.line(a * 0.3 * r, 0, a * 0.6 * r, 0, 2.4 * u, DARK)
			p.line(a * 0.6 * r, 0, a * r, 0, 7 * u, DARK)
		end
		p.line(0, 0.1 * r, 0, 0.75 * r, 2.4 * u, DARK)
		for _, m in { { 0.25, 0.05 }, { 0.4, 0.04 }, { 0.55, 0.03 }, { 0.7, 0.02 } } do
			p.line(-m[2] * r, m[1] * r, m[2] * r, m[1] * r, 2.6 * u, DARK)
		end
	end,
	mil = function(p, r, u)
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local x, y = d[1] * r, d[2] * r
			p.line(x * 0.015, y * 0.015, x * 0.62, y * 0.62, 2 * u, DARK)
			p.line(x * 0.62, y * 0.62, x, y, if d[2] == -1 then 2 * u else 9 * u, DARK)
			for _, k in { 0.12, 0.24, 0.36, 0.48 } do
				p.dot(4 * u, DARK, x * k, y * k)
			end
		end
		p.dot(2.6 * u, RED)
	end,
	pso = function(p, r, u)
		for i = 0, 3 do
			local y, q = i * 0.13 * r, (0.045 - 0.006 * i) * r
			local color = if i == 0 then RED else DARK
			p.line(-q, y + q * 1.3, 0, y, (if i == 0 then 5 else 4) * u, color)
			p.line(q, y + q * 1.3, 0, y, (if i == 0 then 5 else 4) * u, color)
		end
		for _, a in { -1, 1 } do
			p.line(a * 0.1 * r, 0, a * 0.62 * r, 0, 2.4 * u, DARK)
			for k = 1, 10 do
				local x = a * (0.1 + 0.05 * k) * r
				p.line(x, 0, x, (if k % 5 == 0 then -0.055 else -0.03) * r, 2.2 * u, DARK)
			end
		end
		p.line(-0.66 * r, 0.52 * r, -0.2 * r, 0.52 * r, 2.4 * u, DARK)
		local before: Vector2? = nil
		for t = 0, 20 do
			local point = Vector2.new(-(0.66 - 0.46 * t / 20) * r, (0.52 - 0.075 / (1 - 0.72 * t / 20)) * r)
			if before then
				p.line(before.X, before.Y, point.X, point.Y, 2.4 * u, DARK)
			end
			before = point
		end
	end,
}

local function holder(parent: Instance): Frame
	if canvas and gui and gui.Parent then
		return canvas
	end
	local screen = Instance.new("ScreenGui")
	screen.Name = "Reticle"
	screen.AutoLocalize = false
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = -5 -- dưới mọi cụm HUD
	screen.Parent = parent
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = screen
	gui, canvas = screen, frame
	shownKind = ""
	return frame
end

-- `lens`: đường kính lòng kính so với chiều cao màn hình.
function Reticle.show(parent: Instance, kind: string, lens: number, screenHeight: number)
	local frame = holder(parent)
	local radius = math.floor(lens * screenHeight / 2 + 0.5)
	if shownKind ~= kind or shownRadius ~= radius then
		frame:ClearAllChildren()
		shownKind, shownRadius = kind, radius
		local draw = DRAW[kind]
		if draw then
			draw(pen(frame), radius, screenHeight / 1080)
		end
	end
	frame.Visible = true
end

function Reticle.hide()
	if canvas then
		canvas.Visible = false
	end
end

return Reticle

--!strict
-- Nét trắng theo mẫu HUD đã duyệt. Tọa độ 32 × 32, không phụ thuộc tải ảnh.
return function(parent: GuiObject, id: string)
	local root = Instance.new("Frame")
	root.Name = "Symbol"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromScale(0.68, 0.68)
	root.BackgroundTransparency = 1
	root.ZIndex = 4
	root.Parent = parent
	local function part(x: number, y: number, w: number, h: number, angle: number?, ring: number?)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(x / 32, y / 32)
		f.Size = UDim2.fromScale(w / 32, h / 32)
		f.BackgroundColor3 = Color3.new(1, 1, 1)
		f.BorderSizePixel = 0
		f.Rotation = angle or 0
		f.Parent = root
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = f
		if ring then
			f.BackgroundTransparency = 1
			local stroke = Instance.new("UIStroke")
			stroke.Color = f.BackgroundColor3
			stroke.Thickness = ring
			stroke.Parent = f
		end
	end
	local function line(x: number, y: number, u: number, v: number, t: number?)
		part(
			(x + u) / 2,
			(y + v) / 2,
			math.sqrt((x - u) ^ 2 + (y - v) ^ 2) + (t or 3) * 0.6,
			t or 3,
			math.deg(math.atan2(v - y, u - x))
		)
	end
	if id == "fire" then
		part(17, 15, 20, 8, -45)
		part(23, 9, 10, 6, -45)
		line(6, 19, 13, 26, 3)
		line(4, 13, 11, 6, 2.6)
		line(20, 27, 27, 20, 2.6)
	elseif id == "aim" then
		part(16, 16, 22, 22, 0, 2.5)
		part(16, 16, 4, 4)
		for _, v in { 1, -1 } do
			line(16, 16 + v * 9, 16, 16 + v * 15)
			line(16 + v * 9, 16, 16 + v * 15, 16)
		end
	elseif id == "reload" then
		line(8, 3, 20, 6)
		line(8, 3, 5, 17)
		line(5, 17, 6, 28)
		line(6, 28, 15, 27)
		line(15, 27, 14, 17)
		line(14, 17, 19, 7)
		line(7, 10, 16, 12, 2)
		line(25, 11, 23, 24)
		line(23, 24, 18, 18)
		line(23, 24, 30, 19)
	elseif id == "roll" then
		part(10, 12, 7, 7)
		line(13, 14, 21, 17, 5)
		line(21, 17, 15, 23, 4)
		line(15, 23, 23, 27, 4)
		line(14, 15, 7, 20, 3)
		line(2, 13, 5, 6, 2)
		line(5, 6, 12, 3, 2)
		line(12, 3, 22, 5, 2)
		line(22, 5, 28, 11, 2)
		line(28, 11, 29, 19, 2)
		line(29, 19, 25, 25, 2)
		line(25, 25, 25, 19, 2)
		line(25, 25, 31, 24, 2)
	elseif id == "ping" then
		part(16, 12, 19, 19, 0, 2)
		part(16, 12, 6, 6)
		line(8, 18, 16, 29, 2.6)
		line(16, 29, 24, 18, 2.6)
	elseif id == "settings" then
		part(16, 16, 21, 21, 0, 2.5)
		part(16, 16, 6, 6, 0, 2)
		for i = 0, 7 do
			local a = i * math.pi / 4
			part(16 + math.sin(a) * 12, 16 + math.cos(a) * 12, 5, 6, -i * 45)
		end
	elseif id == "skills" then
		line(16, 25, 16, 6, 2.8)
		line(16, 16, 7, 9, 2.8)
		line(16, 16, 25, 9, 2.8)
		part(16, 26, 8, 8)
		part(16, 5, 7, 7)
		part(6, 8, 7, 7)
		part(26, 8, 7, 7)
	elseif id == "quick" then
		part(16, 17, 25, 20)
		line(11, 6, 21, 6)
		local f = Instance.new("Frame")
		f.Size = UDim2.fromScale(0.68, 0.51)
		f.Position = UDim2.fromScale(0.16, 0.275)
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.fromHex("E85B44")
		f.Parent = root
		line(11, 17, 21, 17)
		line(16, 12, 16, 22)
	end
end

--!strict
-- Nét đứt cho UI (Roblox không có viền nét đứt): dựng bằng các đoạn Frame nhỏ. Dùng cho lưới phòng, chỗ định đặt và
-- chỗ cũ của món đang dời ở màn sắp xếp phòng (bản vẽ GĐ2.6 bảng 3a: stroke-dasharray).
-- Các đoạn đặt tên "Dash" trong một Frame "Dashes" để dựng lại được khi khung đổi cỡ.

export type Style = { color: Color3, thickness: number, dash: number, gap: number, transparency: number? }

local Dashed = {}

local function segment(parent: Instance, x: number, y: number, w: number, h: number, style: Style)
	local piece = Instance.new("Frame")
	piece.Name = "Dash"
	piece.BorderSizePixel = 0
	piece.BackgroundColor3 = style.color
	piece.BackgroundTransparency = style.transparency or 0
	piece.Position = UDim2.fromOffset(x, y)
	piece.Size = UDim2.fromOffset(w, h)
	piece.Parent = parent
end

-- Một đường ngang (vertical = false) hay dọc, bắt đầu ở (x, y), dài `length`.
function Dashed.line(parent: Instance, x: number, y: number, length: number, vertical: boolean, style: Style)
	local at = 0
	while at < length do
		local piece = math.min(style.dash, length - at)
		if vertical then
			segment(parent, x - style.thickness / 2, y + at, style.thickness, piece, style)
		else
			segment(parent, x + at, y - style.thickness / 2, piece, style.thickness, style)
		end
		at += style.dash + style.gap
	end
end

-- Viền nét đứt nằm trong khung `frame` cỡ w x h (điểm ảnh ở UIScale 1). Gọi lại khi khung đổi cỡ: dựng lại hết.
function Dashed.rect(frame: GuiObject, w: number, h: number, style: Style?): Frame
	local holder = frame:FindFirstChild("Dashes") :: Frame?
	if holder then
		holder:Destroy()
	end
	local made = Instance.new("Frame")
	made.Name = "Dashes"
	made.BackgroundTransparency = 1
	made.Size = UDim2.fromScale(1, 1)
	made.ZIndex = frame.ZIndex + 1
	made.Parent = frame
	if style == nil then
		return made
	end
	local t = style.thickness
	Dashed.line(made, 0, t / 2, w, false, style)
	Dashed.line(made, 0, h - t / 2, w, false, style)
	Dashed.line(made, t / 2, 0, h, true, style)
	Dashed.line(made, w - t / 2, 0, h, true, style)
	return made
end

return Dashed

-- Soát chữ có nằm giữa nút, ô, thanh không. Chạy trong Studio khi đang Play, phía người chơi (Client):
-- dán vào Command Bar hoặc gọi qua công cụ chạy lệnh. Trả về danh sách chỗ lệch quá NGUONG điểm ảnh.
-- Chỉ xét khung có nền, cao tới 90, chứa đúng một dòng chữ và không có hình nào khác.
local NGUONG = 1.5
local CAO = 90
local gui = game:GetService("Players").LocalPlayer.PlayerGui
local out = {}

local function shown(o)
	while o and o ~= gui do
		if o:IsA("GuiObject") and not o.Visible or o:IsA("LayerCollector") and not o.Enabled then
			return false
		end
		o = o.Parent
	end
	return true
end
local function hasText(o)
	return (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and o.Text ~= "" and o.TextTransparency < 1
end
-- Khung có nền gần nhất, kể cả chính chữ đó.
local function boxOf(o)
	while o and o:IsA("GuiObject") do
		if o.BackgroundTransparency < 0.95 or (o:IsA("ImageLabel") and o.Image ~= "") then
			return o
		end
		o = o.Parent
	end
	return nil
end
local function scaleOf(o)
	local k = 1
	while o and o ~= gui do
		local own = o:FindFirstChildOfClass("UIScale")
		if own then
			k *= own.Scale
		end
		o = o.Parent
	end
	return k
end
-- Trong khung chỉ có một dòng chữ, không có hình hay khung màu khác cỡ đáng kể.
local function alone(box, label)
	for _, d in box:GetDescendants() do
		if d ~= label and d:IsA("GuiObject") and d.Visible and shown(d) then
			if hasText(d) then
				return false
			end
			local image = (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= ""
			if image and d.AbsoluteSize.X < box.AbsoluteSize.X * 0.8 then
				return false
			end
		end
	end
	return true
end

local ALIGN = { Left = 0, Center = 0.5, Right = 1, Top = 0, Bottom = 1 }
for _, label in gui:GetDescendants() do
	if label:IsA("GuiObject") and hasText(label) and shown(label) then
		local box = boxOf(label)
		if box and box.AbsoluteSize.Y <= CAO and box.AbsoluteSize.X > 0 and alone(box, label) then
			local pad = label:FindFirstChildOfClass("UIPadding")
			local l, r, t, b = 0, 0, 0, 0
			if pad then
				-- TextBounds và AbsoluteSize đã nhân UIScale, đệm thì chưa.
				local k = scaleOf(label)
				l, r = pad.PaddingLeft.Offset * k, pad.PaddingRight.Offset * k
				t, b = pad.PaddingTop.Offset * k, pad.PaddingBottom.Offset * k
			end
			local p, s, tb = label.AbsolutePosition, label.AbsoluteSize, label.TextBounds
			local x = p.X + l + (s.X - l - r - tb.X) * ALIGN[label.TextXAlignment.Name] + tb.X / 2
			local y = p.Y + t + (s.Y - t - b - tb.Y) * ALIGN[label.TextYAlignment.Name] + tb.Y / 2
			local dx = x - (box.AbsolutePosition.X + box.AbsoluteSize.X / 2)
			local dy = y - (box.AbsolutePosition.Y + box.AbsoluteSize.Y / 2)
			if math.abs(dx) > NGUONG or math.abs(dy) > NGUONG then
				table.insert(
					out,
					string.format(
						"dx %+.1f dy %+.1f | %dx%d | %q | %s",
						dx,
						dy,
						box.AbsoluteSize.X,
						box.AbsoluteSize.Y,
						string.sub(label.Text, 1, 24),
						string.gsub(label:GetFullName(), "^.-PlayerGui%.", "")
					)
				)
			end
		end
	end
end
table.sort(out)
print("[Soát căn chữ] " .. #out .. " chỗ lệch")
return table.concat(out, "\n")

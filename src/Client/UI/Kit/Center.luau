--!strict
-- Đặt chữ (hoặc hình) giữa khung theo cả hai chiều. Dùng cho khung có bề rộng tối thiểu nhưng giãn theo chữ, như ô
-- phím: chữ ngắn ("F") hẹp hơn khung, không có lớp này thì nằm sát lề trái (Tuán báo 01/01/2027).
return function(box: GuiObject)
	local list = Instance.new("UIListLayout")
	list.Name = "Center"
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = box
end

--!strict
-- Khung chat của Roblox nằm giữa mép trên trên mọi máy (Tuán chọn 22/12, phiếu GĐ2.8): góc trên trái trên PC là
-- cụm trạng thái của bản vẽ GĐ1.6-9a. Roblox chỉ cho căn khung chat theo mép (ChatWindowConfiguration
-- HorizontalAlignment, VerticalAlignment), không cho dời bằng điểm ảnh, nên khung chat luôn sát mép trên; các phần
-- giữa mép trên của game (nhãn khu ở căn cứ, báo ngắn) đứng ngay dưới khung chat khi khung có kích thước.
local TextChatService = game:GetService("TextChatService")

local ChatSpace = {}

local WAIT_SECONDS = 10

local function config(): ChatWindowConfiguration?
	return TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
end

-- Căn khung chat giữa mép trên. Không chờ: tự tìm cấu hình trong luồng riêng.
function ChatSpace.place()
	task.spawn(function()
		local found = config() or TextChatService:WaitForChild("ChatWindowConfiguration", WAIT_SECONDS)
		if found == nil or not found:IsA("ChatWindowConfiguration") then
			return
		end
		found.HorizontalAlignment = Enum.HorizontalAlignment.Center
		found.VerticalAlignment = Enum.VerticalAlignment.Top
	end)
end

-- Đáy khung chat tính từ mép trên của gui, điểm ảnh màn hình (chưa chia UIScale). 0 khi tắt chat hay khung chưa hiện.
function ChatSpace.bottomIn(gui: GuiBase2d): number
	local found = config()
	if found == nil or not found.Enabled then
		return 0
	end
	local size = found.AbsoluteSize
	if size.Y <= 0 then
		return 0
	end
	return math.max(0, found.AbsolutePosition.Y + size.Y - gui.AbsolutePosition.Y)
end

-- Gọi lại khi khung chat đổi chỗ, đổi cỡ, bật hay tắt.
function ChatSpace.onChanged(callback: () -> ())
	task.spawn(function()
		local found = config() or TextChatService:WaitForChild("ChatWindowConfiguration", WAIT_SECONDS)
		if found == nil or not found:IsA("ChatWindowConfiguration") then
			return
		end
		for _, property in { "AbsoluteSize", "AbsolutePosition", "Enabled" } do
			found:GetPropertyChangedSignal(property):Connect(callback)
		end
		callback()
	end)
end

return ChatSpace

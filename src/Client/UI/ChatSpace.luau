--!strict
-- Khung chat của Roblox nằm giữa mép trên trên mọi máy (Tuán chọn 22/12, phiếu GĐ2.8): góc trên trái trên PC là
-- cụm trạng thái của bản vẽ GĐ1.6-9a. Roblox chỉ cho căn khung chat theo mép (ChatWindowConfiguration
-- HorizontalAlignment, VerticalAlignment), không cho dời bằng điểm ảnh, nên khung chat luôn sát mép trên; các phần
-- giữa mép trên của game (nhãn khu ở căn cứ, báo ngắn) đứng ngay dưới khung chat và ô gõ chat khi chúng có kích thước.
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

local function inputBar(): ChatInputBarConfiguration?
	return TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
end

-- Đáy thấp nhất của khung chat và ô gõ chat (ô gõ nằm ngay dưới khung, chạy thử 22/12), tính từ mép trên của
-- gui, điểm ảnh màn hình (chưa chia UIScale). 0 khi tắt chat hay khung chưa hiện.
function ChatSpace.bottomIn(gui: GuiBase2d): number
	local window = config()
	if window == nil or not window.Enabled then
		return 0
	end
	local bottom = 0
	local size = window.AbsoluteSize
	if size.Y > 0 then
		bottom = window.AbsolutePosition.Y + size.Y
	end
	local bar = inputBar()
	if bar and bar.Enabled and bar.AbsoluteSize.Y > 0 then
		bottom = math.max(bottom, bar.AbsolutePosition.Y + bar.AbsoluteSize.Y)
	end
	if bottom <= 0 then
		return 0
	end
	return math.max(0, bottom - gui.AbsolutePosition.Y)
end

-- Đặt `item` (con của `gui`, neo giữa mép trên) cách mép trên `top`, hoặc ngay dưới khung chat khi khung che chỗ đó.
function ChatSpace.below(gui: ScreenGui, item: GuiObject, top: number)
	local scale = gui:FindFirstChildOfClass("UIScale")
	local chat = ChatSpace.bottomIn(gui) / (if scale then math.max(scale.Scale, 0.01) else 1)
	item.Position = UDim2.new(0.5, 0, 0, if chat > 0 then math.max(top, chat + 8) else top)
end

local function watch(name: string, callback: () -> ())
	task.spawn(function()
		local found = TextChatService:FindFirstChild(name) or TextChatService:WaitForChild(name, WAIT_SECONDS)
		if found == nil then
			return
		end
		for _, property in { "AbsoluteSize", "AbsolutePosition", "Enabled" } do
			found:GetPropertyChangedSignal(property):Connect(callback)
		end
		callback()
	end)
end

-- Gọi lại khi khung chat hay ô gõ đổi chỗ, đổi cỡ, bật hay tắt.
function ChatSpace.onChanged(callback: () -> ())
	watch("ChatWindowConfiguration", callback)
	watch("ChatInputBarConfiguration", callback)
end

return ChatSpace

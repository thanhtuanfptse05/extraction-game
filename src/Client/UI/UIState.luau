--!strict
-- Trạng thái chung phía máy người chơi: màn hình nào đang mở (nhả chuột, chặn bắn).

local UIState = {}

local open: { [string]: boolean } = {}
local listeners: { () -> () } = {}

-- Đánh dấu một màn đang mở hay đóng (ví dụ "inventory").
function UIState.set(name: string, value: boolean)
	if (open[name] == true) == value then
		return
	end
	if value then
		open[name] = true
	else
		open[name] = nil
	end
	for _, callback in listeners do
		task.spawn(callback)
	end
end

-- Có màn nào đang mở cần chuột không.
function UIState.isOpen(name: string): boolean
	return open[name] == true
end

function UIState.anyOpen(): boolean
	return next(open) ~= nil
end

-- Có màn nào đang mở ngoài các màn trong `names` không (ví dụ bản đồ toàn màn không chặn cụm cảm ứng).
function UIState.anyOpenExcept(names: { string }): boolean
	for name in open do
		if not table.find(names, name) then
			return true
		end
	end
	return false
end

function UIState.onChanged(callback: () -> ())
	table.insert(listeners, callback)
end

-- Một màn buộc phải mở ngay (bảng giao dịch khi có người ngồi đối diện): các màn tự mở bằng phím (túi đồ, cài đặt,
-- kỹ năng, nhiệm vụ) đăng ký hàm đóng ở đây để không chồng hai màn.
local yielders: { () -> () } = {}

function UIState.onYield(closeScreen: () -> ())
	table.insert(yielders, closeScreen)
end

function UIState.takeOver()
	for _, closeScreen in yielders do
		closeScreen()
	end
end

return UIState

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
function UIState.anyOpen(): boolean
	return next(open) ~= nil
end

function UIState.onChanged(callback: () -> ())
	table.insert(listeners, callback)
end

return UIState

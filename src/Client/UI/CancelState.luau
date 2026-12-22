--!strict
-- Có việc nào đang chạy mà người chơi hủy được bằng nút hủy hay phím X không (bản vẽ GĐ1.6-9e). Hiện chỉ có nguồn
-- "progress": UI/ProgressHud đang hiện bảng tiến độ (dùng đồ, lục đồ, thay đạn). CancelController bật hành động
-- cancel khi có ít nhất một nguồn.

local CancelState = {}

local active: { [string]: boolean } = {}
local listeners: { () -> () } = {}

function CancelState.set(source: string, value: boolean)
	if (active[source] == true) == value then
		return
	end
	if value then
		active[source] = true
	else
		active[source] = nil
	end
	for _, callback in listeners do
		task.spawn(callback)
	end
end

function CancelState.any(): boolean
	return next(active) ~= nil
end

function CancelState.onChanged(callback: () -> ())
	table.insert(listeners, callback)
end

return CancelState

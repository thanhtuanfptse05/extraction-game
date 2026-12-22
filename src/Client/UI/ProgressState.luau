--!strict
-- Việc nào đang có thanh tiến độ (bản vẽ GĐ1.6-9e: một bảng tiến độ dùng chung cho dùng đồ, lục đồ và thay đạn).
-- Mỗi nơi báo việc của mình theo tên nguồn ("action" từ máy chủ qua ActionProgress, "reload" từ cụm vũ khí);
-- UI/ProgressHud vẽ việc bắt đầu gần nhất. Logic thuần, không cần engine.

export type Action = {
	labelKey: string,
	labelArgs: { [string]: any }?,
	duration: number,
	startedAt: number, -- os.clock() của máy người chơi
}

local ProgressState = {}

local actions: { [string]: Action? } = {}
local listeners: { () -> () } = {}

local function changed()
	for _, callback in listeners do
		task.spawn(callback)
	end
end

function ProgressState.set(source: string, action: Action?)
	if actions[source] == action then
		return
	end
	actions[source] = action
	changed()
end

-- Việc bắt đầu gần nhất, hoặc nil khi không có việc nào.
function ProgressState.current(): Action?
	local best: Action? = nil
	for _, entry in actions do
		local action = entry :: Action
		if best == nil or action.startedAt > best.startedAt then
			best = action
		end
	end
	return best
end

-- Trả về hàm hủy đăng ký.
function ProgressState.onChanged(callback: () -> ()): () -> ()
	table.insert(listeners, callback)
	return function()
		local index = table.find(listeners, callback)
		if index then
			table.remove(listeners, index)
		end
	end
end

return ProgressState

--!strict
-- Khoảng trống ở đáy màn mà cụm nút cảm ứng để lại cho cụm giữa đáy (UI/Dock), do TouchController tính bằng
-- Shared/View/TouchLayout.freeBottom mỗi khi màn đổi cỡ hay cụm nút bật, tắt. nil: cụm nút không hiện (máy tính, màn
-- đang mở che cụm), cụm giữa đáy đặt như cũ.
--   Space.get() -> TouchLayout.Band?   (left, right: x trên màn; width)
--   Space.onChanged(fn)                gọi lại mỗi khi khoảng trống đổi

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TouchLayout = require(ReplicatedStorage.Shared.View.TouchLayout)

local Space = {}

local current: TouchLayout.Band? = nil
local listeners: { (TouchLayout.Band?) -> () } = {}

function Space.get(): TouchLayout.Band?
	return current
end

function Space.onChanged(callback: (TouchLayout.Band?) -> ())
	table.insert(listeners, callback)
end

-- Chỉ TouchController gọi.
function Space.set(band: TouchLayout.Band?)
	local before = current
	if before == band then
		return
	end
	if before and band and before.left == band.left and before.right == band.right then
		return
	end
	current = band
	for _, callback in listeners do
		task.spawn(callback, band)
	end
end

return Space

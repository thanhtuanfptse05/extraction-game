--!strict
-- HUD dựng lại khi máy đổi giữa bàn phím, chuột và cảm ứng (UI/InputMode.onChanged). Các bảng HUD chọn bố cục
-- (máy tính hay dải giữa đáy điện thoại, bản vẽ GĐ1.6-9a, 9b) một lần lúc dựng, nên khi đổi kiểu máy thì dựng bản
-- mới và gọi lại trạng thái gần nhất (Shared/View/CallReplay). Lỗi 22/12: chọn máy giả lập sau khi Play (hay máy tính bảng
-- cắm, rút bàn phím) thì HUD giữ bố cục máy tính: thanh vũ khí 512 che cụm nút, bảng trạng thái dưới nút balo.
-- Dùng: local hud = HudSwap.wrap(function() return X.create(parent) end, function(old) old.destroy() end, { "toast" })

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CallReplay = require(ReplicatedStorage.Shared.View.CallReplay)
local InputMode = require(script.Parent.InputMode)

local HudSwap = {}

function HudSwap.wrap<T>(build: () -> T, destroy: (T) -> (), transient: { string }?): T
	local replay = CallReplay.new(build(), transient)
	InputMode.onChanged(function()
		destroy(replay.current())
		replay.swap(build())
	end)
	return replay.proxy :: T
end

return HudSwap

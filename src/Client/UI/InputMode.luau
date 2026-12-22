--!strict
-- Máy đang chơi là máy chỉ có cảm ứng (điện thoại, máy tính bảng không gắn bàn phím) hay không (GĐ2.8, GĐ2.9).
-- Dùng chung cho HUD (dải giữa đáy, bản vẽ GĐ1.6-9b) và màn cảm ứng (UI/Touch).

local UserInputService = game:GetService("UserInputService")

local InputMode = {}

function InputMode.touchOnly(): boolean
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

-- Gọi cb(touchOnly) mỗi khi đổi (ví dụ cắm bàn phím vào máy tính bảng). Trả về hàm hủy.
function InputMode.onChanged(callback: (touchOnly: boolean) -> ()): () -> ()
	local last = InputMode.touchOnly()
	local function check()
		local now = InputMode.touchOnly()
		if now ~= last then
			last = now
			callback(now)
		end
	end
	local a = UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(check)
	local b = UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(check)
	return function()
		a:Disconnect()
		b:Disconnect()
	end
end

return InputMode

--!strict
-- Máy đang chơi bằng cảm ứng (điện thoại, máy tính bảng) hay không (GĐ2.8, GĐ2.9).
-- Dùng chung cho HUD (dải giữa đáy, bản vẽ GĐ1.6-9b) và màn cảm ứng (UI/Touch).
-- Theo UserInputService.PreferredInput (cách Roblox khuyên dùng): Touch là cảm ứng. Không dùng "TouchEnabled và không
-- có KeyboardEnabled": trong giả lập điện thoại của Studio KeyboardEnabled vẫn là true (chạy thử 22/12), và máy tính
-- bảng cắm bàn phím thì PreferredInput tự chuyển sang KeyboardAndMouse khi người chơi gõ phím.

local UserInputService = game:GetService("UserInputService")

local InputMode = {}

function InputMode.touchOnly(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- Gọi cb(touchOnly) mỗi khi đổi (ví dụ cắm bàn phím vào máy tính bảng rồi gõ). Trả về hàm hủy.
function InputMode.onChanged(callback: (touchOnly: boolean) -> ()): () -> ()
	local last = InputMode.touchOnly()
	local connection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		local now = InputMode.touchOnly()
		if now ~= last then
			last = now
			callback(now)
		end
	end)
	return function()
		connection:Disconnect()
	end
end

return InputMode

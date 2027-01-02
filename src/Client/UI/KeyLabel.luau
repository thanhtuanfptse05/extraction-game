--!strict
-- Chữ trong ô gợi ý phím (keyHint của Button, nhắc bấm): chữ phím gõ ra theo bàn phím người chơi, hoặc tên phím
-- đặc biệt qua khóa chuỗi (Shared/View/KeyName).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local KeyName = require(ReplicatedStorage.Shared.View.KeyName)
local Text = require(ReplicatedStorage.Shared.Util.Text)

return function(code: Enum.KeyCode): string
	local typed = UserInputService:GetStringForKeyCode(code)
	local key = KeyName.key(code.Name, typed)
	if key then
		return Text.get(key)
	end
	if typed ~= "" then
		return typed
	end
	return code.Name -- i18n-ignore: phím hiếm chưa có khóa key.*, tên phím của Roblox
end

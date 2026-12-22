--!strict
-- Bàn phím và chuột trên PC (GĐ2.8): mỗi phím trong Config/Keys gọi Util/InputActions.trigger. Không controller nào
-- khác đọc phím của hành động trong Contracts/UIActions; bên làm hành động đăng ký bằng InputActions.bind.
-- Phím riêng của một màn (Enter, Esc trong hộp thoại, F lấy món khi balo mở, B, R khi xếp phòng, T đổi cấp đạn) vẫn
-- do màn đó giữ, ở mức ưu tiên cao hơn.

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)

local KeyboardController = {}

local function inputOf(name: string): Enum.KeyCode | Enum.UserInputType
	local ok, key = pcall(function()
		return (Enum.KeyCode :: any)[name]
	end)
	if ok and key then
		return key
	end
	return (Enum.UserInputType :: any)[name]
end

function KeyboardController:Start()
	for index, binding in Keys.bindings do
		local input = inputOf(binding.input)
		local function handle(_: string, inputState: Enum.UserInputState): Enum.ContextActionResult
			local handled = false
			if inputState == Enum.UserInputState.Begin then
				handled = InputActions.trigger(binding.action, "begin", binding.arg)
			elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
				handled = InputActions.trigger(binding.action, "end", binding.arg)
			end
			if binding.sink == "always" or (binding.sink == "handled" and handled) then
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end
		local name = `GameKey{index}_{binding.action}`
		if binding.priority == "high" then
			ContextActionService:BindActionAtPriority(name, handle, false, Enum.ContextActionPriority.High.Value, input)
		else
			ContextActionService:BindAction(name, handle, false, input)
		end
	end
end

return KeyboardController

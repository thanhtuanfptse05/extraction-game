--!strict
-- Bàn phím và chuột trên PC (GĐ2.8 + GĐ6.4 đổi phím trong Cài đặt).
-- Mỗi phím trong Config/Keys (hoặc phím người chơi đã đổi qua setOverrides) gọi Shared/View/InputActions.trigger.

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)

local KeyboardController = {}

local boundNames: { string } = {}
local overrides: { [string]: string } = {}
local started = false

local function inputOf(name: string): (Enum.KeyCode | Enum.UserInputType)?
	local ok, key = pcall(function()
		return (Enum.KeyCode :: any)[name]
	end)
	if ok and key then
		return key
	end
	local valid, value = pcall(function()
		return (Enum.UserInputType :: any)[name]
	end)
	return if valid then value else nil
end

local function rebindAll()
	for _, name in boundNames do
		ContextActionService:UnbindAction(name)
	end
	table.clear(boundNames)

	for index, binding in Keys.bindings do
		local inputName = if binding.arg == nil and overrides[binding.action]
			then overrides[binding.action]
			else binding.input
		local input = inputOf(inputName)
		if input == nil then
			input = assert(inputOf(binding.input))
		end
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
		table.insert(boundNames, name)
		if binding.priority == "high" then
			ContextActionService:BindActionAtPriority(name, handle, false, Enum.ContextActionPriority.High.Value, input)
		else
			ContextActionService:BindAction(name, handle, false, input)
		end
	end
end

-- Áp bảng phím người chơi tự đổi từ Cài đặt (GĐ6.4, D-027).
function KeyboardController.setOverrides(newOverrides: { [string]: string }?)
	overrides = if newOverrides then table.clone(newOverrides) else {}
	if started then
		rebindAll()
	end
end

-- Trả về tên phím đang gán cho hành động `action` (ưu tiên phím người chơi đã đổi).
function KeyboardController.keyFor(action: string): string
	return overrides[action] or KeyHint.inputFor(action) or ""
end

function KeyboardController:Start()
	started = true
	rebindAll()
end

return KeyboardController

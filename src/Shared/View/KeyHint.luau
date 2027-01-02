--!strict
-- Tra phím của một hành động trong bảng Shared/Config/Keys, để vẽ chữ phím trên HUD và nối phím. Logic thuần.

local Keys = require("../Config/Keys")

local KeyHint = {}

-- Phím (tên trong Enum.KeyCode) của một hành động, để vẽ chữ phím trên HUD. arg nil = dòng đầu tiên của hành động.
function KeyHint.inputFor(action: string, arg: any?): string?
	for _, binding in Keys.bindings do
		if binding.action == action and (arg == nil or binding.arg == arg) then
			return binding.input
		end
	end
	return nil
end

return KeyHint

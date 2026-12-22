--!strict
-- Hủy việc đang có thanh tiến độ (bản vẽ GĐ1.6-9e, Tuán duyệt 22/12): nút tròn đỏ cạnh thanh (chuột, chạm) hay phím X
-- trên PC đều đi qua hành động cancel. Chỉ bật khi có việc hủy được (UI/CancelState). Máy chủ quyết hủy gì
-- (Remote CancelAction: dùng đồ, lục đồ, thay đạn) và món không bị trừ; máy người chơi hiện báo ngắn "Đã hủy".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local CancelState = require(script.Parent.Parent.UI.CancelState)
local Toast = require(script.Parent.Parent.UI.Toast)

local CancelController = {}

function CancelController:Start()
	InputActions.bind("cancel", function(state: InputActions.State)
		if state ~= "begin" or not CancelState.any() then
			return
		end
		Net.event("CancelAction"):FireServer()
		Toast.show("action.cancelled")
	end)
	local function refresh()
		InputActions.setAvailable("cancel", CancelState.any())
	end
	CancelState.onChanged(refresh)
	refresh()
end

return CancelController

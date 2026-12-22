--!strict
-- Đặt khung chat của Roblox ở giữa mép trên (UI/ChatSpace, Tuán chọn 22/12, phiếu GĐ2.8). Chạy ở cả hai place.
local ChatSpace = require(script.Parent.Parent.UI.ChatSpace)

local ChatPlacementController = {}

function ChatPlacementController:Start()
	ChatSpace.place()
end

return ChatPlacementController

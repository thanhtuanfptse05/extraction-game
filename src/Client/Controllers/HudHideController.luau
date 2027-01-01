--!strict
-- Ẩn HUD trận khi đang mở một màn che cả màn hình (balo, lục đồ, bảng tổng kết...): bản vẽ GĐ1.6 1a chỉ có
-- cảnh trận mờ phía sau, không có thanh máu, ô vũ khí, bản đồ nhỏ (chơi thử 20/12: HUD hiện sau nền mờ và
-- dòng phím đè lên thanh trạng thái). Đóng màn thì hiện lại đúng những HUD đã bị ẩn ở đây.
-- HUD mới cần ẩn theo thì thêm tên ScreenGui vào HUD_NAMES. Thanh tiến trình (ProgressHud) vẫn hiện, vì dùng đồ
-- từ balo vẫn chạy thanh đó khi balo đang mở.

local Players = game:GetService("Players")

local UIState = require(script.Parent.Parent.UI.UIState)

local HUD_NAMES = {
	"CombatHud",
	"CombatFeedbackHud",
	"PingHud",
	"RaidHud",
	"StatusHud",
	"LightHud",
	"Minimap",
	"ArmorHud",
	"BaseHud",
	"Dock",
}
local HIDDEN = "HiddenByScreen" -- thuộc tính đánh dấu HUD do controller này ẩn

local HudHideController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

function HudHideController:Start()
	local playerGui = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	local function apply()
		-- Bản đồ toàn màn ("map") không che HUD (bản vẽ 9f, 9g: HUD mờ phía sau).
		local hide = UIState.anyOpenExcept({ "map" })
		for _, name in HUD_NAMES do
			local gui = playerGui:FindFirstChild(name)
			if gui == nil or not gui:IsA("ScreenGui") then
				continue
			end
			if hide and gui.Enabled then
				gui.Enabled = false
				gui:SetAttribute(HIDDEN, true)
			elseif not hide and gui:GetAttribute(HIDDEN) == true then
				gui:SetAttribute(HIDDEN, nil)
				gui.Enabled = true
			end
		end
	end

	UIState.onChanged(apply)
	-- HUD tạo sau khi một màn đã mở (vào trận lúc balo đang mở) cũng ẩn theo.
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child:IsA("ScreenGui") and table.find(HUD_NAMES, child.Name) then
			apply()
		end
	end)
	apply()
end

return HudHideController

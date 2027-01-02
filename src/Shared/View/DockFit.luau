--!strict
-- Chỗ đặt cụm giữa đáy (UI/Dock) trên điện thoại, phía Dock của hợp đồng Shared/View/TouchLayout (lỗi P1 22/12, màn
-- 780 x 360: thanh vũ khí đè nút thay đạn và nút dùng nhanh). Cụm nút cảm ứng báo khoảng trống ở đáy
-- (TouchLayout.freeBottom, qua UI/Touch/Space); Dock đặt tâm ở giữa khoảng trống và co lại nếu khoảng trống hẹp
-- hơn bề rộng của mình. Không có khoảng trống (máy tính, cụm nút tắt) thì giữ giữa màn, không co.
-- Logic thuần, test bằng Lune (tests/DockFit.spec.luau).

local TouchLayout = require("./TouchLayout")

export type Place = {
	x: number, -- vị trí tâm theo tỉ lệ bề rộng ScreenGui của Dock (UDim2 scale; 0.5 là giữa)
	fit: number, -- hệ số co thêm của cụm (UIScale riêng của cột), 1 là giữ cỡ
}

local DockFit = {}

-- `band`: khoảng trống (x trên màn). `guiLeft`, `guiWidth`: AbsolutePosition.X, AbsoluteSize.X của ScreenGui Dock.
-- `width`: bề rộng cụm ở UIScale 1 (Config/Hud.dock.phoneWidth); `kitScale`: UIScale của Dock (UI/Kit/Scale).
function DockFit.place(
	band: TouchLayout.Band?,
	guiLeft: number,
	guiWidth: number,
	width: number,
	kitScale: number
): Place
	if band == nil or guiWidth <= 0 then
		return { x = 0.5, fit = 1 }
	end
	local center = (band.left + band.right) / 2
	local need = width * kitScale
	return {
		x = (center - guiLeft) / guiWidth,
		fit = if need > 0 then math.min(1, band.width / need) else 1,
	}
end

return DockFit

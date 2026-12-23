--!strict
-- Phần nhìn thấy của trạng thái xấu trên máy người chơi (phiếu docs/demos/GD1.4-trang-thai-xau.md;
-- bản vẽ docs/design/GD1/GD1.6-3a-hud-pc.png, GD1.6-3b-hud-trang-thai.png).
-- Không hiệu ứng nào nháy hay chớp (luật Roblox: không quá 3 lần một giây).

export type Icon = {
	glyph: string, -- ký tự emoji tạm khi chưa có ảnh (không phải chữ cần dịch)
	asset: string?, -- "rbxassetid://..." khi ảnh icon theo bản vẽ đã tải lên
}

local StatusFx = {
	-- Icon mới có viền đỏ nhạt trong chừng này giây (bản vẽ: 2 giây, không nháy).
	newHighlight = 2,
	-- Báo trạng thái mới đi qua báo ngắn dùng chung (UI/Toast), thời gian hiện theo Config/Hud.toast.

	-- Choáng: màn hình mờ nhẹ, mép tối tím, rung camera nhỏ và chậm. Hết giờ thì trở lại trong nửa giây (bản vẽ).
	stunBlur = 8, -- TẠM (GĐ1): cỡ BlurEffect
	stunTint = 0.55, -- TẠM (GĐ1): độ trong suốt của mép tím (1 là không thấy)
	stunShake = 0.6, -- TẠM (GĐ1): độ, biên độ rung camera
	stunShakeSpeed = 1.2, -- TẠM (GĐ1): vòng rung mỗi giây
	stunFadeOut = 0.5,

	-- Icon từng trạng thái (D-021, D-033). Chưa tải ảnh lên thì dùng emoji.
	icons = {
		bleeding = { glyph = "🩸" },
		fracture = { glyph = "🦴" },
		stun = { glyph = "💫" },
		pain = { glyph = "💥" },
		heavy_wound = { glyph = "💔" },
	} :: { [string]: Icon },
}

return table.freeze(StatusFx)

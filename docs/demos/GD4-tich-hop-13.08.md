# 13.08 · **Hoàn đồ** · Mô phỏng bằng dữ liệu giả trong và ngoài hạn 7 ngày. Kiểm tra nhật ký, hòm nhận và chống hoàn trùng.

Codex · codex/tiep-quan-gd4-tich-hop · nền f9ae75e. Đã duyệt cơ chế [CX-026](../design/GD7/co-che-pvp.md) theo CX-043 và CX-059. [Sổ](../tasks/GD4-tich-hop.md) · [Phiếu nguồn](GD7-co-che-pvp.md) 3bd5927. Bài như 12.03.

Kiểm trong kho giả, tách ca Studio và mô phỏng. Hàng chờ 45 giây, từ 1 đội, tắt bắn đồng đội, kiểm cửa sổ hoàn 7 ngày TẠM. Không đổi luật PvE, không publish, không chuyển người chơi thật.

## Codex kiểm theo CX-043 · 31/12/2026, 12:08

Hòm nhận tăng đúng một món, bỏ qua bản ghi 8 ngày và thư gửi lại. [Kết quả Studio và mô phỏng](bang-chung/GD4-13.08/studio.json). Kho giả, chưa đo liên server trên Dev.

Lune 897/897, StyLua và Selene sạch. Rojo dựng cả hai place, check-places đúng vai, xuất localization và git diff --check đạt. Chỉ dùng bản cục bộ với kho giả. Mốc quay lại trước bước này là 53959b7.

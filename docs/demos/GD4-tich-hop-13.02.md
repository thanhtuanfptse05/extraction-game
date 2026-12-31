# 13.02 · **Sẵn sàng** · Vào hàng ở bãi xe, đi mua bán, hủy rồi xếp lại. Thay đồ làm mất điều kiện và kiểm tra loại cả đội khi mở trận.

Codex · codex/tiep-quan-gd4-tich-hop · nền f9ae75e. Đã duyệt cơ chế [CX-026](../design/GD7/co-che-pvp.md) theo CX-043 và CX-059. [Sổ](../tasks/GD4-tich-hop.md) · [Phiếu nguồn](GD7-co-che-pvp.md) 3bd5927. Bài như 12.03.

Kiểm trong kho giả, tách ca Studio và mô phỏng. Hàng chờ 45 giây, từ 1 đội, tắt bắn đồng đội, kiểm cửa sổ hoàn 7 ngày TẠM. Không đổi luật PvE, không publish, không chuyển người chơi thật.

## Codex kiểm theo CX-043 · 998db71

Đứng gần cổng, xếp hàng rồi dịch 40 stud ngoài bãi vẫn giữ hàng. Hủy và thử vào lại từ xa bị chặn. Quay lại xếp hàng được, cấp mũ cấp 7 bằng DevEconomyService, số lỗi EntryRules từ 0 lên 1. Bản thử giảm chờ từ 45 còn 7 giây. Hết thời gian nhận pvp.entry_recheck_failed và đóng bảng hàng chờ. Thử một người, chưa đo nhiều người hoặc giao dịch mua bán thật. Dừng trước 13.03.

Studio Play căn cứ cục bộ, kho giả, chặn 4 đường DataStore, không chuyển place. 897/897 Lune, StyLua, Selene 0 lỗi và cảnh báo, 2 build, check-places và 1.626 khóa đạt. Đã dừng và xóa bản thử. [Bằng chứng](bang-chung/GD4-13.02/studio.json). Chưa duyệt trực tiếp.

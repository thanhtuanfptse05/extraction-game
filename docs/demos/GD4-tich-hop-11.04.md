# 11.04 · **Phản ứng** · Thử khói, lửa, lựu đạn và gặp cả lính lẫn quái. Quan sát dấu ?, ! và thanh máu tạm.

Đã duyệt theo CX-043 và CX-024. [Thiết kế](../design/GD5/ke-dich.md) · [Sổ](../tasks/GD4-tich-hop.md).

Ghép chung module AI 280d8ed, giữ vật phẩm GĐ4 theo CX-053. Thử riêng từng mã bằng Lune và Studio cục bộ. Thông số cân bằng TẠM.

## 31/12/2026, 09:44 · Codex đạt CX-043

Khói chặn tầm nhìn. Lính và quái giao chiến. Sửa thiếu dấu và thanh máu trên NPC sinh muộn.

Gọi vùng nguy hiểm trong EnemyService, đo đích né lửa và lựu đạn cách 11 stud, chưa thử ném trực tiếp trong trận nhiều máy. Dấu ? khi nghe súng, ! khi phát hiện. Thanh máu hiện ở 1,28 giây và tắt sau 6,38 giây với ngưỡng 5 giây. Cùng bản ghép 280d8ed. Lune 878/878, lint, định dạng, build hai place, check-places và export-localization đạt. Studio dùng sàn thử cục bộ, tắt đường đạn lính ở lượt đo chuyển động. [Bằng chứng](bang-chung/GD4-11.04/studio.json).

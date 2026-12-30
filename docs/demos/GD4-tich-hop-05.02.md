# 05.02 · **Sáu bàn chế** · So icon, cấp, vật liệu và công thức bậc 1–6. Chế một món ở mỗi bàn.

Đã duyệt theo CX-043. Nền 58c82d2, đối chiếu d4d43b9 và 5750015. [Thiết kế](../design/GD4/kinh-te/ban-che.md). CX-047 hoãn cấp 3 riêng Bàn Chế Tạo.

## 30/12/2026, 23:25 · Tạm dừng 05.02 theo yêu cầu Tuán. Studio PC đã chế hoặc tháo thành công 6/6 mẫu, 5/6 icon tải được. Tiếp tục từ icon Bàn Chế Tạo rồi thử lại, chưa sang 05.03.

[Dữ liệu thử](bang-chung/GD4-05.02/studio.json). Dùng hồ sơ giả và lệnh qua CraftAction trong Studio. Các mẫu NM1, S1, CT1, NU5, M9, ĐT1 trả đúng đồ. Có 4, 146, 28, 6, 61, 134 công thức theo thứ tự này. Icon 83564404503704 vẫn IsLoaded=false qua hai lần đọc, chưa xác định nguyên nhân. Đối chiếu assets/export/icons/ui_room_bench.png và RoomIcon khi tiếp tục. CX-047 chỉ hoãn cấp 3 Bàn Chế Tạo. Đã đóng QA05, dọn 23 bản thử, giữ hai build.

## 05.02-A · Đã duyệt sửa icon

Log Studio báo thiếu quyền đọc 83564404503704. Dùng bản gốc ui_room_bench.png trong Studio theo cơ chế atlas của túi đồ. Giữ ID trên máy chủ phát hành.

## 30/12/2026, 23:47 · Đạt theo CX-043

Studio tải 6/6 icon và trả đúng kết quả 6/6 mẫu chế hoặc tháo. Kiểm đủ công thức bậc 1–6. Studio thiếu quyền tải ảnh bàn. Dùng atlas từ PNG gốc. Quyền trên Dev chưa xác minh. [Dữ liệu Studio PC](bang-chung/GD4-05.02/studio.json). Hồ sơ giả cục bộ. 824/824 Lune, StyLua, Selene, build hai place, check-places và export-localization đạt.

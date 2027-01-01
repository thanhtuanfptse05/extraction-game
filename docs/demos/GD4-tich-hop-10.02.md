# 10.02 · Bãi xe và Map Test 1

Đã duyệt theo CX-043 và [DM4](DM4-lam-lai-map.md), CX-018. Nguồn 06d0070. Codex ghép cấu hình và đường đi của vé trận, giữ giới hạn tổ đội CX-029. Kiểm điều kiện vào trận và lựa chọn map08_new bằng hồ sơ giả. Không publish hoặc thay đổi assets/maps. Đo teleport thật riêng. Bài học chung theo [09.02](GD4-tich-hop-09.02.md).

## 31/12/2026, 02:37 · Chưa đo chuyển place thật

Đã ghép 67f1dc5 và 78a141f, cập nhật [hướng dẫn hai place](../places.md) theo 06d0070. Đổi tên mục Hồ Marlow trong catalog sang map08_new và giữ luật CX-029. Không sửa assets/maps. StudioRaidTravel là tùy chọn, kho thử có hậu tố _StudioRaid.

- [Studio Play](bang-chung/GD4-10.02/studio.json) dùng một client và kho giả. Đứng bên xe, gửi RaidPanelOpen, nhận SquadState mở. Lần lượt Dễ, Thường, Khó, Dễ trả về map08_new và giới hạn 2, 3, 3, 2. Mô phỏng mời lại ba ID đều đạt.
- Gọi EntryRules trên server bằng dữ liệu thử. Không giáp và giá trị 0 trượt cả mức Thường và Khó. Bộ 1.840 qua Thường, 6.000 qua Khó. Travel.targetOf trả đúng hai chiều 132677191436065 và 136080559577270. Travel.enabled tắt ở place cục bộ. Không gửi người chơi đi.
- Lune 863/863, hai build, StyLua, Selene, check-places, export-localization đạt. Xóa QA1002.rbxl sau khi Stop. Chưa kiểm từ client sang server khác và lưu bền.

### Phiên kiểm còn thiếu

Dùng hai place Dev thử riêng có cùng bản code tích hợp, ba tài khoản thử. Tại bãi xe mời, rời rồi mời lại. Chọn Thường rồi Khó. Thử thiếu giáp, sau đó đủ trang bị và sẵn sàng. Kiểm cả ba tới cùng server Map Test 1, layout map08_new, đủ ba vị trí, rồi về căn cứ. Ghi phiên bản, mốc giờ, thông tin vé đã lược ID cá nhân và kết quả từng máy. Chưa lấy kết quả từ nhánh cũ làm bằng chứng cho bản này.

## 31/12/2026, 09:25 · Tuán duyệt CX-055

[DEV-04](../tasks/GD4-to-doi-Dev.md) giữ riêng phép thử chưa đo.

# CX-076 · Khôi phục icon gốc · Chờ duyệt ảnh

Tuán đã duyệt phạm vi khôi phục. Giữ viền, khoảng trống và màu PNG khi đóng gói. Dùng lại M1–4 và M7–8 từ docs/design/GD4/ui15/icons. Riêng N2 không tìm thấy PNG đầu tiên nên xuất lại bằng icon.py với V15_CashBundle.blend.

Đối chiếu RGBA hai cỡ của 403 mã với nguồn sau thu nhỏ Lanczos, gồm 200 sưu tầm và 52 tiêu hao. 135 mã khớp từng điểm ảnh với 73903e22, gồm 20 súng, 86 phụ kiện và 29 mã bổ sung. Studio tải đủ 538 mã cả hai cỡ trên PC 1088×548, iPhone 7 giả lập 666×374 và iPhone 17 Pro giả lập 750×381. 914/914 test đạt, StyLua và Selene đạt, build hai place đúng vai. Chưa publish.

Ảnh ô đồ và giao dịch dùng dữ liệu thử trong Studio.

| Thiết bị | Tổng hợp | Hồi phục | Giao dịch |
|---|---|---|---|
| PC | [Xem](../design/GD4/ui15/restore96/PC96.jpg) | [Xem](../design/GD4/ui15/restore96/HealPC96.jpg) | [Xem](../design/GD4/ui15/restore96/TradePC96.jpg) |
| iPhone 7 | [Xem](../design/GD4/ui15/restore96/Phone796.jpg) | [Xem](../design/GD4/ui15/restore96/Heal796.jpg) | [Xem](../design/GD4/ui15/restore96/Trade796.jpg) |
| iPhone 17 Pro | [Xem](../design/GD4/ui15/restore96/Phone1796.jpg) | — | [Xem](../design/GD4/ui15/restore96/Trade1796.jpg) |

## Mẫu thử đã hủy

Tuán đính chính phạm vi. Giữ nguyên bộ cũ gồm 200 món sưu tầm, đồ hồi phục và các nhóm đã có icon. Chỉ chỉnh viền nhóm làm mới giai đoạn CX-074, giữ 20 súng ngang đã chốt. Không áp dụng mẫu dưới đây cho đồ cũ. Bản sao lưu Original-Icons-f09adeea-CX076.zip nằm trong BACKUP-EXTRACTION.

## Lịch sử thử nghiệm

Nền 73903e22. [24 mẫu PC](../design/GD4/ui15/icon95/Clean95All.jpg) · [So sánh vật liệu](../design/GD4/ui15/icon95/Clean95Items.jpg) · [So sánh thiết bị](../design/GD4/ui15/icon95/Clean95PC.jpg) · [iPhone 7](../design/GD4/ui15/icon95/Compare957.jpg) · [iPhone 17 Pro](../design/GD4/ui15/icon95/Mobile9517.jpg) · [Ô 52 px](../design/GD4/ui15/icon95/Small957.jpg).

[538 mã](../design/GD4/ui15/icon95/audit95.csv). Giải nén dữ liệu đang dùng, đo phần trăm điểm biên có cả ba kênh màu dưới 95 ở bản lớn và nhỏ (big, small), khoảng lề px (mb, ms). Phân nhóm theo cỡ yếu hơn. 66 mã dưới 35%, 277 từ 35 đến dưới 75%, 175 từ 75% trở lên. 20 súng giữ nguyên. Đây là sàng lọc kỹ thuật, màu tối tự nhiên cũng có thể được đếm. Chưa duyệt thẩm mỹ từng mã. Không có hình chạm biên ở ngưỡng alpha 128.

8 ảnh lớn thiếu nét được chia lại mảng và thêm viền. Món có nét sẵn chỉ củng cố viền, lọc chấm rời. Xem bằng U.ItemSlot trong bảng thử Studio. Không thay IconPixels, không publish. Thử lại từ gốc bằng node với audit95.cjs (cần build/items79.json), lune run với qa95.luau CX076-Base95 rồi chạy preview.luau trong client Studio của bản QA. So sánh bằng compare true và offset 0 hoặc 12. Xử lý ảnh ở client chỉ để xem mẫu, khi tích hợp cần đóng gói trước.

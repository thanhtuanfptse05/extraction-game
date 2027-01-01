# Phiếu 01.02 · Giao dịch

- **Cổng 1 · Đã duyệt triển khai và thử theo CX-036**, ngày 30/12/2026. Cổng 2 · Tuán đã duyệt ngày 30/12/2026 theo CX-037.
- Codex · `codex/tiep-quan-gd4-tich-hop` · mốc `b86a518` · [Sổ tích hợp](../tasks/GD4-tich-hop.md) · [GĐ0.3](GD0.3-lop-giao-dich.md) · [Luật giao dịch](../transactions.md).

## Phạm vi và tiêu chí

1. Build căn cứ cục bộ từ mốc 01.01. Dùng kho giả, chặn đường ra DataStoreService. Thử nhận gói, chuyển một món có UID từ ô balo sang rương hai lần liền rồi kiểm lại sau khi mở rương. Chỉ một lần chuyển thành công, không nhân đồ.
2. Dùng TransactionService với ví hồ sơ giả và một món có UID duy nhất. Thực hiện hai lần liên tiếp với cùng món, còn đủ tiền cho lần thứ hai. Chỉ một lần trả tiền, một món, một bản ghi thành công.
3. Thử thiếu tiền, vừa đủ tiền, hủy sau khi thay đổi, lỗi và dừng chờ giữa chừng, trùng UID và âm tiền. So số dư, món và lịch sử. Ca từ chối phải giữ nguyên trạng thái, không thêm bản ghi thành công.

Chỉ sửa phiếu, sổ, tiến độ và bằng chứng. Giao dịch mẫu gọi dịch vụ trên máy chủ thử. Luồng mua qua NPC thuộc nhóm 04. Không chỉnh luật, UI, kho thật hay place đám mây.

## Kết quả ngày 30/12/2026 · Chờ nghiệm thu

**Studio PC, bản căn cứ cục bộ.** Hai yêu cầu nhận gói liên tiếp tạo một giao dịch starter.claim. Từ client gửi hai lệnh chuyển băng từ balo ô 3 sang rương ô 9, đóng mở rương, gửi lại lệnh cũ rồi gửi hai lệnh lấy ngược. Bộ đếm phía máy chủ nhận đủ 5 yêu cầu MoveItem. Lịch sử có đúng 2 giao dịch move, mỗi chiều một lần. Các bước giữ 10 UID khác nhau và 99 đơn vị. Túi đang dùng, hồ sơ và rương khớp lại như ban đầu.

[Trước](bang-chung/GD4-01.02/TxBefore.jpg) · [Sau khi mở lại](bang-chung/GD4-01.02/TxAfter.jpg) · [Lấy về](bang-chung/GD4-01.02/TxReturn.jpg) · [Dữ liệu đối chiếu](bang-chung/GD4-01.02/studio.json)

### Thử 9 ca trên máy chủ

| Ca | Số dư | Số lần ghi thành công | Kết quả |
|---|---|---:|---|
| Một món giá 30, yêu cầu hai lần | 100 → 70 | 1 | Đạt, lượt sau không còn món ở nguồn |
| Thiếu 1 | 29 → 29 | 0 | Đạt, từ chối trước khi chuyển |
| Vừa đủ | 30 → 0 | 1 | Đạt |
| Hủy sau khi chuyển và trừ tiền | 100 → 100 | 0 | Đạt, khôi phục cả hai bên |
| Ném lỗi giữa chừng | 100 → 100 | 0 | Đạt |
| Dừng chờ giữa chừng | 100 → 100 | 0 | Đạt |
| Tạo UID trùng | 100 → 100 | 0 | Đạt, chặn |
| Cố trừ quá số dư | 29 → 29 | 0 | Đạt, chặn |
| Đổi tiền không khai báo | 100 → 100 | 0 | Đạt, chặn |

Bốn ca đầu qua TransactionService với ví hồ sơ giả và hai bảng đồ mẫu. Năm ca cố ý gây lỗi gọi trực tiếp Transaction.run để kiểm tra mã trả về, phục hồi và không sinh bản ghi. Đặt lại số dư sau từng ca. Chống mua lặp ở đây dựa trên một món duy nhất đã chuyển khỏi nguồn. Chưa kiểm trường hợp mua hàng còn nhiều món cùng loại tại NPC, giữ cho nhóm 04.

### Kiểm tra và giới hạn

- Lune 798/798 gồm 3.000 giao dịch ngẫu nhiên. StyLua, Selene, build cả hai place, check-places và xuất 735 khóa đạt. Không có tools/validate tại mốc này.
- Chỉ trên bản thử, chặn DataStoreService tại hai module, kiểm tra kho giả khi tải hồ sơ. Có 4 yêu cầu mở kho bị chặn, không đọc ghi kho thật. Không đổi mã gameplay. Đã dừng Play và đóng bản cục bộ không lưu.
- Output bị cắt do cảnh báo TexturePack/HTTP 429 trên bản cục bộ. Bằng chứng giao dịch lấy trực tiếp từ trạng thái và lịch sử phía máy chủ. Chưa thử thiết bị thật.
- [x] Tuán nghiệm thu 01.02 trước khi chuyển sang 01.03.

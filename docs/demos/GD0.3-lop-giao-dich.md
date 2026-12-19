# Phiếu demo GĐ0.3: Lớp giao dịch đồ và tiền ở server

- **Mã task:** GĐ0.3
- **Người làm:** Claude (luồng Triển khai GĐ0 dọn nền)
- **Nhánh:** `claude/gd0-giao-dich` (chồng lên `claude/gd0-hop-dong-v3`)
- **Brief:** không có
- **Bản thiết kế đã duyệt:** không cần (không có UI, không có model)
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD0-don-nen.md`

## Mục tiêu
Mọi thay đổi túi đồ, vật chứa, rương và tiền đi qua một chỗ ở server, có kiểm và có nhật ký: hoặc xong hết, hoặc không đổi gì. Chặn mất đồ và nhân đôi đồ (P0) trước khi game có lưu đồ thật và có tiền.

## Sẽ làm
1. `Util/Transaction.luau` (thuần): chụp các chỗ chứa, chạy thay đổi, kiểm (uid không trùng, uid giữ loại đồ, tổng mỗi loại đồ và tiền chỉ đổi đúng phần khai báo, tiền không âm, túi đồ hợp lệ), trả về như cũ khi lỗi, ghi nhật ký. Thay đổi dừng chờ giữa chừng thì bị hủy.
2. `TransactionService`: chạy giao dịch cho người chơi, giữ 200 giao dịch gần nhất mỗi người (số tạm), in nhật ký ra Output trong Studio, báo lỗi đỏ khi giao dịch hỏng.
3. Chuyển mọi chỗ đang sửa đồ sang giao dịch: phát bộ đồ, trang bị, tháo, bốc loot, lấy, lấy hết, bỏ vào, vứt, nhặt, dùng đồ, nạp đạn, chết.
4. Test Lune: lấy đồ có nhật ký; hủy, lỗi giữa chừng, dừng chờ đều trả đồ về như cũ; chặn nhân đôi, chặn sinh đồ và mất đồ không khai báo; tiền; 3000 giao dịch ngẫu nhiên, một phần tư lỗi giữa chừng, tổng đồ không đổi.
5. `docs/transactions.md` và một dòng luật trong `CLAUDE.md`.

## Không làm trong task này
- Lưu nhật ký ra DataStore, trả đồ khi bị kẻ gian lận hạ (GĐ7.4).
- Ví tiền thật trong hồ sơ (GĐ0.4 thêm `money` vào hồ sơ; mua bán ở GĐ4).
- Giao diện nào cả.

## File sẽ sửa
`src/Shared/Util/Transaction.luau` (mới), `src/Server/Services/TransactionService.luau` (mới), `src/Server/Services/{InventoryService,ContainerService,ItemUseService,WeaponService,RaidService}.luau`, `src/Shared/Config/Inventory.luau`, `tests/Transaction.spec.luau` (mới), `docs/transactions.md` (mới), `CLAUDE.md`.

## Cách xem (Tuán tự làm)
Thử chung cuối đợt 1: Play một trận; mỗi lần nhặt, vứt, dùng đồ, thay đạn, Output in một dòng "giao dịch ..."; không có dòng đỏ.

## Bằng chứng đính trong PR
Output `lune run tests/run`, CI xanh.

## Tiêu chí đạt
- [ ] Test Lune xanh cho lớp giao dịch: không mất, không nhân đôi khi lỗi giữa chừng
- [ ] Chặng A chơi như cũ, Output không có dòng đỏ (thử cuối đợt 1)
- [ ] CI xanh

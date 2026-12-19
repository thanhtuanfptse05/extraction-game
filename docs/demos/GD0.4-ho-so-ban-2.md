# Phiếu demo GĐ0.4: Hồ sơ người chơi bản 2

- **Mã task:** GĐ0.4
- **Người làm:** Claude (luồng Triển khai GĐ0 dọn nền)
- **Nhánh:** `claude/gd0-ho-so-v2` (chồng lên `claude/gd0-giao-dich`)
- **Brief:** không có
- **Bản thiết kế đã duyệt:** không cần (không có UI, không có model)
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD0-don-nen.md`

## Mục tiêu
Hồ sơ lưu được đồ trên người, ô an toàn, rương kho, phòng, tiền, nhiệm vụ, kinh nghiệm, cờ đang trong trận, có bước nâng cấp từ bản 1. Chặng A chạy trên hồ sơ mới: rút thì đồ còn cho trận sau, thoát game rồi vào lại vẫn còn.

## Sẽ làm
1. `Util/Profile`: hồ sơ bản 2 (bảng trường trong `docs/data.md`), bước nâng cấp bản 1 lên 2, đóng gói túi đồ cho JSON, món đọc lại không được thì cất riêng không xóa.
2. Thoát giữa trận hay server sập giữa trận: lần vào sau áp luật chết lên đồ trên người (giữ cận chiến, ô an toàn) và bật quyền nhận gói khởi đầu (D-010, D-012, D-035, D-063).
3. Quyền nhận gói khởi đầu là công tắc: người mới có một lần, chết thì bật, nhận thì tắt, không cộng dồn (D-012, D-051).
4. Đồ trên người ghi vào hồ sơ sau mỗi giao dịch, khi vào trận và khi hết trận (đạn trong băng đổi khi bắn).
5. Chặng A: vào trận mang theo đồ đang có. Quyền nhận đang bật thì nhận bộ đồ mẫu. **TẠM tới GĐ2.4:** bộ đồ mẫu đứng thay gói khởi đầu và tự nhận lúc vào trận, vì chưa có căn cứ và NPC; chưa gắn mác khóa, chưa thu lại bộ cũ.
6. Móc chuyển place cho GĐ0.5: `DataService.beginTravel`, `DataService.cancelTravel`; lớp giao dịch từ chối thay đổi đồ khi đang chuyển.
7. Ước lượng dung lượng hồ sơ, ghi vào `docs/data.md`.

## Không làm trong task này
- Căn cứ, phòng, rương kho, NPC, tiền, nhiệm vụ, kinh nghiệm thật: hồ sơ chỉ có chỗ trống (GĐ2 đến GĐ4).
- Máu, đói, khát giữ nguyên khi rút về căn cứ (GĐ2.3).
- Gói khởi đầu thật, mác khóa, thu lại bộ cũ (GĐ2.4).

## File sẽ sửa
`src/Shared/Util/Profile.luau`, `src/Server/Services/{DataService,InventoryService,RaidService,TransactionService}.luau`, `tests/Profile.spec.luau`, `docs/data.md`.

## Giả thuyết cần thử
Người chơi hiểu được việc giữ đồ sau khi rút (đồ còn trên người ở trận sau) mà không cần chữ giải thích. Thử ở vòng chơi thử cuối đợt 1.

## Cách xem (Tuán tự làm, cuối đợt 1)
1. Studio, Play: Output in "hồ sơ đã tải (..., bản 2), N ô đồ trên người (M món)". Lần đầu nhận bộ đồ mẫu.
2. Nhặt thêm vài món, rút. Bấm vào trận mới: đồ mang về vẫn còn, không nhận thêm bộ đồ mẫu.
3. Chết: còn dao và đồ trong ô an toàn; vào trận mới thì nhận bộ đồ mẫu.
4. Trên game Dev (bật API Services, bỏ `StudioTestNoSave`): rút với vài món, Stop, Play lại: đồ vẫn còn. Thoát giữa trận, Play lại: Output in "lần trước thoát giữa trận: tính là chết".

## Bằng chứng đính trong PR
Output `lune run tests/run`, CI xanh. Ảnh Studio ở lần chạy thử cuối đợt 1.

## Tiêu chí đạt
- [ ] Hồ sơ bản 1 lên bản 2 không lỗi, giữ số đếm
- [ ] Rút rồi vào trận mới: đồ còn nguyên; thoát game ngoài trận rồi vào lại: đồ còn nguyên
- [ ] Thoát giữa trận: lần sau mất đồ như chết, giữ dao và ô an toàn
- [ ] Lưu thật qua hai lần Play trên game Dev
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

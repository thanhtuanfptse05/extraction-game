# Phiếu demo GĐ4-SÚNG: 20 khẩu, phụ kiện và bảng chỉnh chỉ số

- **Mã task:** GĐ4-SÚNG
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-8v3r2w`
- **Bản thiết kế:** số liệu ở https://claude.ai/artifact/YNr3se6VYBxLZnKpxAukpK (khung và số 20 khẩu Tuán duyệt 26/12/2026); bản vẽ bảng chỉnh `docs/design/GD4/GD4-chinh-sung-1-pc.png`, `GD4-chinh-sung-2-dien-thoai.png` (chờ duyệt)
- **Trạng thái:** Chờ duyệt

## Mục tiêu
Tuán chọn từng khẩu trong game Dev, bắn thử, sửa số ngay lúc đang chơi rồi lưu lại. Hết phiếu này thì bộ số súng và phụ kiện tạm chốt.

## Sẽ làm

### Phần 1: 20 khẩu và cơ chế còn thiếu
Game hiện có 6 khẩu mẫu. Thêm 20 khẩu theo số lần 2 và các cơ chế khung đã duyệt mà code chưa có:
- Thời gian nâng ngắm, độ trễ bắn sau khi chạy nhanh, thời gian cất súng.
- Độ lệch khi ngắm ghi thẳng bằng độ, thay cho hệ số nhân.
- Tốc độ đi riêng từng khẩu; tốc độ hồi tâm sau khi giật; giật riêng cho liên thanh và từng phát.
- Remington 870 và SPAS-12 nạp từng viên. Súng hai nòng bắn được cả hai nòng một lần, mỗi viên nửa sát thương.
- M134: quay nòng 1 giây rồi mới bắn; lúc quay hoặc bắn thì đi chậm, không chạy nhanh, không lăn.
- Server kiểm các thời gian chờ này, không tin máy người chơi.

### Phần 2: phụ kiện
- Năm chỗ gắn: kính, đầu nòng, nòng, báng, băng đạn. Món nào lắp vào khẩu nào theo bảng trong tài liệu.
- Phụ kiện đổi số thật của súng, server tính. Mỗi món một khối số trong `Data/`, đổi số không phải sửa code.

### Phần 3: bảng chỉnh súng và bãi thử (chỉ bản Dev và Studio)
- Chọn nhóm, chọn khẩu, bấm "Cầm thử" là có súng trên tay. Súng thử không nằm trong balo, không lưu vào hồ sơ, không tốn đạn.
- Sửa mọi chỉ số bằng nút trừ, cộng hoặc gõ số; có tác dụng từ viên kế tiếp. Có số gốc bên cạnh, trả về gốc từng dòng hoặc cả khẩu.
- Mục Phụ kiện: lắp, tháo từng món và sửa số của món.
- "Lưu": lần sau vào game Dev vẫn còn. "Xuất số": hiện đoạn chữ để chép gửi Claude ghi thành số chính thức.
- Bãi thử nối với khu tập bắn: bia 100 máu ở 15, 40, 90, 160, 220 stud, chọn cấp giáp của bia (không giáp, cấp 1 đến 7) và cấp đạn. Hiện giây hạ bia, số viên trúng, sát thương mỗi giây.
- Chỉ người trong danh sách ở Config mở được. Server kiểm place, người và giới hạn từng số. Bản chính không dựng bảng, không nhận lệnh sửa.

## Không làm trong task này
- Model, hoạt ảnh, tiếng riêng của 20 khẩu: đang ở các luồng dựng súng. Trong lúc chờ, mỗi khẩu dùng model mẫu cùng nhóm, phụ kiện chưa hiện hình.
- Đưa 20 khẩu vào đồ rơi, cửa hàng, lính, hồ sơ người chơi: làm cùng lúc với model thật. Sáu khẩu mẫu vẫn giữ nguyên trong trận.
- Giá tiền, màn lắp phụ kiện của người chơi ở căn cứ.
- Bốn đề xuất cảm giác bắn (độ trễ súng, tiếng, vệt đạn, thử giấu tên).

## File sẽ sửa
- `src/Shared/Contracts/Types.luau`, `Remotes.luau`, `Version.luau`, `docs/CHANGELOG-contracts.md` (hợp đồng lên 6)
- `src/Shared/Data/Weapons.luau`, `src/Shared/Data/Attachments.luau` (mới)
- `src/Shared/Util/CombatMath.luau`, `src/Shared/Util/GunStats.luau` (mới, súng cộng phụ kiện cộng số đang chỉnh), `src/Shared/Config/GunTuning.luau` (mới)
- `src/Server/Services/WeaponService.luau`, `StanceService.luau`, `GunTuningService.luau` (mới), `TestLaneService.luau` (mới)
- `src/Client/Controllers/CombatController.luau`, `CameraController.luau`, `MovementController.luau`, `GunTuningController.luau` (mới), `src/Client/UI/GunTuningPanel.luau` (mới)
- `src/Shared/Localization/Strings.luau`, `tests/`

## Cách xem (Tuán tự làm)
1. Mở place căn cứ của game Dev trong Studio, bấm Play (hoặc vào bản Dev sau khi publish).
2. Bấm F4 (điện thoại: nút bánh răng). Bảng chỉnh hiện bên phải, nhân vật được đưa tới bãi thử.
3. Chọn Súng trường, M4A1, bấm "Cầm thử", đóng bảng, bắn bia 40 stud. Góc trái dưới hiện giây hạ bia.
4. Mở bảng, mục Thao tác, đổi Nâng ngắm từ 280 lên 600. Ngắm lại: thấy chậm hẳn.
5. Mục Phụ kiện: lắp Giảm thanh, xem số Tiếng súng giảm từ 120 xuống 42.
6. Cầm thử lần lượt mỗi nhóm một khẩu, so với bảng "Bản sắc sáu nhóm".
7. Bấm "Lưu", Stop, Play lại: số vẫn còn. Bấm "Xuất số", chép đoạn chữ gửi vào luồng.

## Bằng chứng đính trong PR
Ảnh bảng chỉnh trên PC và cỡ điện thoại so với bản vẽ, GIF bắn thử mỗi nhóm một khẩu, output test Lune.

## Giả thuyết cần thử
- Không nhìn tên, bắn vài phát có đoán được khẩu thuộc nhóm nào không?
- Giây hạ bia đo trong game có gần số mô phỏng không? Lệch nhiều thì sửa số theo game.
- Kính phóng to có làm súng liên thanh khó ghìm như mô phỏng giả định không?

## Tiêu chí đạt
- [ ] Cầm thử được đủ 20 khẩu, mỗi khẩu bắn đúng chế độ và số viên trong tài liệu
- [ ] Đổi một chỉ số thì viên bắn kế tiếp theo số mới, cả ở server
- [ ] Lắp và tháo từng phụ kiện, số trên bảng khớp tài liệu
- [ ] Lưu rồi vào lại vẫn còn; Xuất số ra đủ mọi chỗ đã sửa
- [ ] Người ngoài danh sách không mở được bảng; bản chính không có bảng (có test)
- [ ] Balo và hồ sơ trước, sau khi thử y như nhau
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán
Không có. Phím F4 và nút bánh răng là tạm, đổi được trong Config.

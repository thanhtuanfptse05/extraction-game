# Phiếu demo GĐ4-SÚNG: 20 khẩu, phụ kiện và menu chỉnh súng trong lúc chơi

- **Mã task:** GĐ4-SÚNG
- **Người làm:** Codex. Bàn giao và tiến độ: `docs/tasks/GD4-chinh-sung.md`
- **Nhánh:** `codex/gd4-sung-<phần>` hoặc `claude/gd4-sung-<phần>`
- **Bản thiết kế:** số liệu ở `docs/design/GD4/sung/` (bản để đọc: https://claude.ai/artifact/YNr3se6VYBxLZnKpxAukpK, khung và số 20 khẩu Tuán duyệt 26/12/2026); bản vẽ menu `docs/design/GD4/GD4-chinh-sung-1-pc.png`, `GD4-chinh-sung-2-dien-thoai.png` (Tuán duyệt 26/12/2026)
- **Trạng thái:** Đã duyệt (Tuán, 26/12/2026 20:48: "duyệt menu"). Model 20 khẩu đã vào `main` ở PR 176. Lượt thử đầu đã chạy trên căn cứ, xem kết quả bên dưới.

## Mục tiêu
Tuán đang chơi demo thì bật menu, sửa số của khẩu đang cầm ngay tại chỗ, lưu thành bản riêng cho khẩu đó, và nạp lại bản gốc lúc nào cũng được.

## Sẽ làm

### Phần 1: 20 khẩu và cơ chế còn thiếu
Game hiện có 6 khẩu mẫu. Thêm 20 khẩu theo số lần 2 và các cơ chế khung đã duyệt mà code chưa có:
- Thời gian nâng ngắm, độ trễ bắn sau khi chạy nhanh, thời gian cất súng.
- Độ lệch khi ngắm ghi thẳng bằng độ, thay cho hệ số nhân.
- Tốc độ đi riêng từng khẩu; tốc độ hồi tâm sau khi giật; giật riêng cho liên thanh và từng phát.
- Remington 870 và SPAS-12 nạp từng viên. Súng hai nòng bắn được cả hai nòng một lần, mỗi viên nửa sát thương.
- M134: quay nòng 1 giây rồi mới bắn; lúc quay hoặc bắn thì đi chậm, không chạy nhanh, không lăn.
- Đạn kém cấp giáp lọt qua 55%, 35%, 20%, 12%, 7%, 4% (kém 1 tới 6 cấp) thay cho 20%, 10%, 5%, 3%, 2%, 1%, theo lựa chọn "nhẹ lúc đầu, càng kém càng nặng" ngày 26/12.
- Server kiểm các thời gian chờ này, không tin máy người chơi.

### Phần 2: phụ kiện
- Năm chỗ gắn: kính, đầu nòng, nòng, báng, băng đạn. Món nào lắp vào khẩu nào theo bảng trong tài liệu.
- Phụ kiện đổi số thật của súng, server tính. Mỗi món một khối số trong `Data/`, đổi số không phải sửa code.

### Phần 3: menu chỉnh súng, bật tắt trong lúc chơi (chỉ bản Dev và Studio)
- Menu này là phần "Súng" của một menu dev chung: về sau menu đó còn cho lấy và chỉnh mọi món trong game. Vì vậy phần khung (nút bật, danh sách phần, lưu và nạp bản số) viết tách khỏi phần súng.
- F4 hoặc nút bánh răng để bật, tắt. Dùng được cả ở căn cứ lẫn trong trận, không phải vào khu riêng nào. Trận vẫn chạy khi menu mở.
- Mở menu thì chọn sẵn khẩu đang cầm; đổi sang khẩu khác được. "Lấy khẩu này" đưa khẩu đang chọn vào tay để thử, không vào balo, không lưu vào hồ sơ.
- Sửa mọi chỉ số bằng nút trừ, cộng hoặc gõ số, có tác dụng từ viên kế tiếp. Số áp cho cả server đang chơi, nên lính cầm khẩu đó cũng theo.
- Mỗi khẩu có Bản gốc (số trong `Data/`, không sửa được từ menu) và tối đa 5 bản lưu riêng. Chọn bản nào thì dùng bản đó. Bản đã lưu còn nguyên ở lần chơi sau, dùng chung cho căn cứ và trận. Các bản này nằm ở một kho riêng của game Dev, không nằm trong hồ sơ người chơi; Play trong Studio cũng ghi vào kho đó, nếu không thì bấm Stop là mất.
- "Nạp bản gốc" đưa khẩu về số gốc, các bản đã lưu không mất. Công tắc "Dùng số đã chỉnh" tắt là mọi khẩu về gốc để so sánh.
- Mục Phụ kiện: lắp, tháo từng món và sửa số của món.
- "Xuất số": hiện đoạn chữ để chép gửi Claude hoặc Codex ghi thành số gốc mới.
- Chỉ người trong danh sách ở Config mở được. Server kiểm place, người và giới hạn từng số. Bản chính không dựng menu, không nhận lệnh sửa.

## Không làm trong task này
- Model, hoạt ảnh, tiếng riêng của 20 khẩu: các luồng dựng súng làm và đưa vào game trước; phiếu này bắt đầu sau đó.
- Đưa 20 khẩu vào đồ rơi, cửa hàng, lính, hồ sơ người chơi: bàn riêng khi bắt đầu, tùy model lúc đó đã vào game tới đâu.
- Giá tiền, màn lắp phụ kiện của người chơi ở căn cứ.
- Bốn đề xuất cảm giác bắn (độ trễ súng, tiếng, vệt đạn, thử giấu tên).

## File sẽ sửa
- `src/Shared/Contracts/Types.luau`, `Remotes.luau`, `Version.luau`, `docs/CHANGELOG-contracts.md` (hợp đồng lên 6)
- `src/Shared/Data/Weapons.luau`, `src/Shared/Data/Attachments.luau` (mới)
- `src/Shared/Util/CombatMath.luau`, `src/Shared/Util/GunStats.luau` (mới, súng cộng phụ kiện cộng số đang chỉnh), `src/Shared/Config/GunTuning.luau` (mới)
- `src/Server/Services/WeaponService.luau`, `StanceService.luau`, `GunTuningService.luau` (mới)
- `src/Client/Controllers/CombatController.luau`, `CameraController.luau`, `MovementController.luau`, `GunTuningController.luau` (mới), `src/Client/UI/GunTuningPanel.luau` (mới)
- `src/Shared/Config/Combat.luau`, `src/Shared/Data/ItemGroups/Weapons.luau`
- `src/Shared/Localization/Strings.luau`, `tests/`

## Cách xem (Tuán tự làm)
1. Mở game Dev trong Studio, bấm Play, vào trận như bình thường.
2. Cầm M4A1, bấm F4 (điện thoại: nút bánh răng). Menu hiện bên phải, chọn sẵn M4A1.
3. Mục Thao tác, đổi Nâng ngắm từ 280 lên 600. Đóng menu, ngắm: thấy chậm hẳn.
4. Mở lại, bấm "+ Bản mới" rồi "Lưu". Bấm "Nạp bản gốc": ngắm nhanh như cũ. Bấm lại bản vừa lưu: chậm lại.
5. Gạt công tắc "Dùng số đã chỉnh" để so hai bên.
6. Mục Phụ kiện: lắp Giảm thanh. Sang mục Chung, dòng Tiếng súng có thêm chữ "lắp 42" cạnh "gốc 120".
7. Stop, Play lại: bản đã lưu vẫn còn. Bấm "Xuất số", chép đoạn chữ gửi vào luồng.

## Bằng chứng đính trong PR
Ảnh menu trên PC và cỡ điện thoại so với bản vẽ, GIF bắn thử mỗi nhóm một khẩu, output test Lune.

## Giả thuyết cần thử
- Không nhìn tên, bắn vài phát có đoán được khẩu thuộc nhóm nào không?
- Kính phóng to có làm súng liên thanh khó ghìm như mô phỏng giả định không?

## Tiêu chí đạt
- [ ] Lấy được đủ 20 khẩu từ menu, mỗi khẩu bắn đúng chế độ và số viên trong tài liệu
- [ ] Đổi một chỉ số thì viên bắn kế tiếp theo số mới, cả ở server
- [ ] Lắp và tháo từng phụ kiện, số trên bảng khớp tài liệu
- [ ] Mỗi khẩu lưu được nhiều bản, vào lại vẫn còn, nạp bản gốc không làm mất bản đã lưu; Xuất số ra đủ mọi chỗ đã sửa
- [ ] Bật, tắt menu giữa trận không kẹt chuột, không kẹt cò
- [ ] Người ngoài danh sách không mở được menu; bản chính không có menu (có test)
- [ ] Balo và hồ sơ trước, sau khi thử y như nhau
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán
Không có. Phím F4 và nút bánh răng là tạm, đổi được trong Config.

## Kết quả lượt Studio 26/12/2026

Codex thử từ `main` ở `3d4cbff` bằng bản Rojo của căn cứ, mở cục bộ với `PlaceId = 0`, `GameId = 0` và hồ sơ giả. Đã dừng lượt Play. Kết nối Studio sau đó chuyển sang place căn cứ `ExtractionDemo` có sẵn và xác nhận mã nút đã sửa trong Edit.

| Phép kiểm | Kết quả | Bằng chứng hoặc việc còn mở |
|---|---|---|
| Lấy và bắn qua luồng client–server | ĐẠT | 20/20 khẩu, 34/34 tổ hợp khẩu và chế độ. Bài kiểm đếm số viên giảm ở trạng thái server trả về. Hai nòng đầy bắn một lần giảm 2 → 0. Remington 870 nạp 3 → 4 → 5, SPAS-12 nạp 6 → 7 → 8. |
| Chỉnh số, chọn bản, phụ kiện và xuất số | ĐẠT trong phiên | M4A1 đổi nâng ngắm từ 0,28 s lên 0,60 s. Tạo hai bản, cập nhật bản 1 lên 0,70 s; chọn Gốc vẫn giữ hai bản. Lắp chấm đỏ nhỏ được 0,708 s, tháo trả lại 0,70 s. Xuất số chứa cả phụ kiện lẫn số đã sửa. Công tắc đổi trạng thái hai chiều. |
| So menu PC và điện thoại | TRƯỢT | PC có đủ cụm điều khiển chính nhưng thẻ súng thiếu ảnh. Giả lập điện thoại 780 × 360 có dãy điều hướng, tab cuộn ngang và bốn nút cuối bảng. Nút mở mất khi bảng hiện. Đã sửa nút thành công tắc hai chiều, cần chạy lại bằng thao tác cảm ứng. |
| Output Studio | TRƯỢT | Studio báo thiếu biểu diễn asset và HTTP 429 khi xử lý texture. Cần đối chiếu model/texture trên place căn cứ Dev. |
| Lưu bền, đối chiếu toàn bộ phụ kiện và thao tác người chơi | CHƯA ĐO | Place cục bộ trả `canSave = false`. Còn thử Stop → Play ở kho chỉnh số cách ly, cảm giác bắn, thao tác chuột/cảm ứng, so hồ sơ trước và sau, đổi ngôn ngữ, và kiểm trên điện thoại thật. |
| Kiểm tự động và hai place | ĐẠT | Lune 798/798, StyLua và Selene đạt, Rojo build hai place và `scripts/check-places` đạt. `tools/validate` chưa có trong repo. |

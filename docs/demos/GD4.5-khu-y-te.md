# Phiếu demo GĐ4.5: Khu y tế (NPC Chữa trị & Giường hồi máu 3 cấp)

- **Mã task:** GĐ4.5
- **Người làm:** Antigravity / Codex
- **Nhánh:** `codex/tiep-quan-gd4-khu-y-te`
- **Brief:** [Thiết kế GĐ4.5](../design/GD4/khu-y-te.md)
- **Bản thiết kế chờ duyệt:**
  - [Medical Clinic + Bed Rest — PC (1280×720)](../design/GD4/GD4.5-khu-y-te-pc.png)
  - [Medical Clinic — Điện thoại (844×390)](../design/GD4/GD4.5-khu-y-te-dien-thoai.png)
  - Nguồn HTML: [khu-y-te-ui.html](../design/GD4/khu-y-te-ui.html)
- **Trạng thái:** Đã duyệt (28/12/2026 — Tuán duyệt Cổng 1).

## Mục tiêu

Hoàn thiện Khu y tế tại căn cứ gồm:
1. **NPC Chữa trị (`healer`)** đứng chung Khu y tế với Quầy Y tế: cho tick chọn lẻ hồi đầy máu / từng trạng thái xấu đang dính + nút "Chữa tất cả", giá rẻ hơn 30% so với mua đồ y tế tương ứng ở quầy, thanh toán và chữa tức thì qua `TransactionService.run`.
2. **Nâng cấp Giường hồi máu 3 cấp** (Cơ bản → Êm ái → Quân y) trực tiếp trong menu xây dựng phòng riêng chỉ bằng vật liệu (lấy từ balo và rương kho), tăng tốc độ hồi máu theo cấp (số TẠM: 3 / 6 / 12 HP/giây), kèm thanh hiển thị tốc độ hồi và thời gian tới khi đầy máu khi đang nằm.

## Sẽ làm (sau khi duyệt Cổng 1)

1. **Cấu hình & logic thuần (`tests/Medical.spec.luau`):**
   - `src/Shared/Config/Medical.luau`: đơn giá chữa máu (70% giá quầy, TẠM), phí chữa từng trạng thái xấu (70% giá quầy, TẠM), thông số 3 cấp giường (tốc độ hồi máu/thể lực, bộ vật liệu nâng cấp 2 và 3 TẠM).
   - `src/Shared/Util/Medical.luau`: tính chi phí theo danh sách mục chọn, kiểm tra hợp lệ (không tính tiền mục đang khỏe), trừ tiền & áp chữa trị qua `Transaction.run`, kiểm tra & trừ vật liệu nâng giường từ balo + rương kho qua `Transaction.run`, tính tốc độ hồi và giây còn lại khi nằm giường.
   - Mở rộng trường tùy chọn `bedLevel: number?` (mặc định `1`) trên `Profile.Room` (không phá hồ sơ cũ).
2. **Server (chỉ chạy ở place căn cứ):**
   - `src/Server/Services/MedicalService.luau`: gắn `ProximityPrompt` vào NPC `healer` (`NpcId = "healer"`), xử lý Remote mở bảng, xác nhận chữa trị (`TransactionService.run`), cập nhật máu (`VitalsService.save`) và trạng thái xấu (`StatusBaseService` / `DataService.setStatuses`), xử lý nâng cấp giường 3 cấp.
   - Cập nhật `RoomService.luau` đọc tốc độ hồi máu/thể lực theo cấp giường hiện tại (`Medical.bedStats(level)`).
3. **Client UI & đa ngôn ngữ (`en`/`vi`):**
   - `src/Shared/Localization/MedicalStrings.luau` (gộp vào `Strings.luau`).
   - `src/Client/Controllers/MedicalController.luau`, `src/Client/UI/ClinicScreen.luau` (chuẩn Tactical Comic-Tactile), và thanh trạng thái nằm giường gọn hiển thị cấp giường + `+X HP/s` + thời gian còn lại tới khi đầy máu.

## Không làm trong task này

- Không hồi Đói và Khát tại NPC Chữa trị (giữ cho NPC Nhu yếu phẩm và Bếp).
- Không cho giường chữa trạng thái xấu (vẫn chỉ hồi máu và thể lực miễn phí).
- Không sửa bố cục Quầy Y tế (`medic_trader`) hay các màn UI bên nhánh `ui-quay`.

## File sẽ sửa (khi duyệt Cổng 1)

- Mới: `src/Shared/Config/Medical.luau`, `src/Shared/Util/Medical.luau`, `src/Shared/Localization/MedicalStrings.luau`, `src/Server/Services/MedicalService.luau`, `src/Client/Controllers/MedicalController.luau`, `src/Client/UI/ClinicScreen.luau`, `tests/Medical.spec.luau`.
- Cập nhật tối thiểu: `src/Shared/Contracts/Remotes.luau`, `src/Shared/Util/Profile.luau`, `src/Shared/Localization/Strings.luau`, `src/Server/Services/StatusBaseService.luau`, `src/Server/Services/RoomService.luau`, `docs/TIEN-DO.md`.

## Cách xem (Tuán tự làm sau khi triển khai)

1. `git checkout codex/tiep-quan-gd4-khu-y-te` và đồng bộ `base.project.json` (cổng 34873) vào ExtractionDemo.
2. Vào Khu y tế, nói chuyện với NPC Chữa trị (`healer`) khi đang thiếu máu và dính trạng thái xấu; tick chọn lẻ từng mục hoặc bấm `Select All`, xác nhận chữa và kiểm tiền + máu + trạng thái cập nhật ngay.
3. Lên phòng riêng, nâng giường từ cấp 1 → cấp 2 → cấp 3 bằng vật liệu trong balo/kho, nằm giường kiểm tốc độ hồi máu tăng đúng theo cấp và thanh đếm thời gian tới khi đầy.
4. Kiểm giao diện cảm ứng (844×390) và đổi ngôn ngữ `en` / `vi`.

## Bằng chứng đính trong PR (Cổng 2)

- Ảnh Play PC & điện thoại (EN/VI) màn NPC Chữa trị và thanh nằm giường nâng cấp.
- Output `stylua --check`, `selene`, `lune run tests/run`, `rojo build` hai place, `lune run scripts/check-places`.

## Tiêu chí đạt

- [ ] NPC Chữa trị chỉ chữa Máu và Trạng thái xấu (không đụng Đói/Khát), cho chọn lẻ từng mục hoặc chọn tất cả, giá đúng 70% giá đồ y tế tương ứng.
- [ ] Thanh toán qua `TransactionService.run`; thiếu tiền hoặc bấm trùng không trừ tiền lần hai.
- [ ] Giường nâng được 3 cấp bằng vật liệu từ balo và rương kho; tốc độ hồi máu tăng theo cấp, không chữa trạng thái xấu.
- [ ] Output Studio không có dòng đỏ; đổi `en`/`vi` không tràn chữ, không chữ viết cứng; CI xanh.

## Câu hỏi cho Tuán (nếu có)

- Anh duyệt 2 bản vẽ UI và phiếu GĐ4.5 này để tôi triển khai code Cổng 2 luôn chứ?

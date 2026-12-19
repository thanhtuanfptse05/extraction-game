# Phiếu demo GĐ1.1: Túi đồ đầy đủ

- **Mã task:** GĐ1.1
- **Người làm:** Claude (luồng "Triển khai GĐ1")
- **Nhánh:** `claude/gd1-tui-do` (đợt 1: logic thuần), các nhánh sau cho phần server và giao diện
- **Bản thiết kế đã duyệt:** bản vẽ "túi đồ và trang bị" và "lục đồ" của GĐ1.6 (đang vẽ; phần giao diện chỉ dựng sau khi Tuán duyệt)
- **Trạng thái:** Đã duyệt (Tuán xác nhận bản yêu cầu GĐ1 ngày 19/12, một lần cho cả giai đoạn)

## Mục tiêu
Túi đồ có đủ mọi thao tác của thiết kế: kéo thả giữa ô balo, ô trang bị, ô an toàn và vật đang lục; tách chồng; chuyển nhanh; chọn giữa nhiều thứ lục được ở gần; vứt đồ gom vào rương đồ rơi.

## Sẽ làm
**Đợt 1 (nhánh này, logic thuần có test Lune):**
- `Util/InventoryMove`: kéo thả giữa bốn chỗ (ô balo, ô an toàn, ô trang bị, vật đang mở). Thả lên món cùng loại xếp chồng được thì gộp tới giới hạn chồng (đạn 120), phần thừa ở lại; thả lên món khác thì đổi chỗ, chỉ khi cả hai món hợp chỗ mới. Ô trang bị nhận đúng nhóm (2 ô súng như nhau, cận chiến, giáp thân, 1 ô đội đầu, balo). Ô an toàn 2 ô, không nhận món trang bị và đèn. Đổi hay tháo balo chỉ được khi mọi món vừa số ô mới (D-009, D-012, D-014, D-020, D-022, D-026, D-037, D-058).
- Tách chồng: người chơi chọn số lượng, chồng mới có mã riêng mới, nằm ở ô trống đầu tiên cùng chỗ (D-026).
- Chuyển nhanh (cách Claude hiểu, xem câu hỏi 1): từ vật đang mở vào người; từ người vào vật đang mở; không mở gì thì ô balo lên ô trang bị trống, không được thì vào ô an toàn; ô an toàn và ô trang bị về balo.
- `Util/DropChest`: đồ vứt trong bán kính 6 stud (TẠM, `Config/Inventory.dropChestRadius`) gom vào rương đồ rơi gần nhất, xa hơn thì tạo rương mới; mở balo ở gần thì thấy rương; rương hết đồ thì biến mất (D-026, D-030, D-051 G16).
- `Util/LootPick`: chọn giữa nhiều thứ lục được ở gần (vật chứa, xác, rương đồ rơi). Thứ tự TẠM: gần hướng nhìn nhất trước (lệch dưới 20 độ coi như cùng hướng), cùng hướng thì gần hơn trước; lăn chuột hay lướt thì quay vòng (D-026, D-051 G17).
- Test: mỗi luật một test, cộng một phép thử 2.000 thao tác ngẫu nhiên kiểm không mất, không nhân đôi, túi luôn hợp lệ, uid không trùng.

**Phần server (cùng nhánh, làm sớm vì luồng giáp, đạn cần rương đồ rơi):** Remote `MoveItem`, `SplitStack`, `QuickMove` ở server (kiểm kiểu, tần suất, đang mở đúng vật còn trong tầm, còn sống, đi qua `TransactionService.run`); rương đồ rơi thay cho đồ vứt từng món trên đất (khối xám tạm, tên "Rương đồ rơi", mở ngay không chờ, lấy hết thì biến mất); hai móc cho luồng khác: `ContainerService.newDrop(player)` (đồ thừa rơi ra rương đồ rơi trong một giao dịch khác, ví dụ đạn cũ khi thay đạn mà balo đầy, Tuán chọn trên thẻ của luồng giáp, đạn) và `ContainerService.addOnOpen(target, stacks, reason)` (đồ có sẵn trên xác, ví dụ giáp đã mòn của lính).

**Đợt 2 (sau khi bản vẽ được duyệt):** màn túi đồ, lục đồ và ô chọn thứ lục dựng theo bản vẽ; mở balo ở gần rương đồ rơi thì thấy rương.

## Không làm trong task này
- Giao diện mới (chờ bản vẽ GĐ1.6).
- Rương kho, phòng riêng ở căn cứ (GĐ2). Ô an toàn VIP (GĐ2 trở đi).
- Đổi luật đồ mác khóa khi bỏ vào vật chứa (xem câu hỏi 2).

## File sẽ sửa
Đợt 1: `src/Shared/Util/InventoryMove.luau`, `src/Shared/Util/DropChest.luau`, `src/Shared/Util/LootPick.luau` (mới), `src/Shared/Config/Inventory.luau`, `tests/InventoryMove.spec.luau`, `tests/DropChest.spec.luau`, `tests/LootPick.spec.luau` (mới).
Phần server: `src/Server/Services/ContainerService.luau`, `src/Client/Controllers/InteractController.luau` (bỏ đồ nằm trên đất), `src/Shared/Localization/Strings.luau`.
Đợt 2: `src/Client/Controllers/` (túi đồ, lục đồ), `src/Client/UI/`, `src/Shared/Localization/Strings.luau`.

## Cách xem (Tuán tự làm)
Đợt 1 là logic thuần: bằng chứng là test Lune trong CI. Đợt 2 (trong Studio, place trận):
1. Mở balo (Tab): kéo súng sang ô súng 2, kéo giáp lên ô giáp, kéo đạn vào ô an toàn, thử kéo giáp vào ô an toàn (không được).
2. Kéo chồng đạn lên chồng cùng cấp: gộp tới 120. Tách chồng 90 viên lấy 25.
3. Đứng giữa một thùng và một xác lính: lăn chuột đổi thứ được chọn, mở đúng thứ đã chọn.
4. Vứt ba món ở cùng chỗ: thấy một rương đồ rơi; lấy hết thì rương biến mất.

## Bằng chứng đính trong PR
Đợt 1: output `lune run tests/run`. Đợt 2: ảnh Studio từng bước của mục Cách xem.

## Giả thuyết cần thử
- Chuyển nhanh theo luật trên có đúng chỗ người chơi chờ không, hay phải kéo tay nhiều.
- Thứ tự chọn theo hướng nhìn có tự nhiên hơn thứ tự theo khoảng cách không.

## Tiêu chí đạt
- [ ] Đủ ô trang bị, ô an toàn 2 ô giữ đúng luật, tách chồng, chuyển nhanh, chọn vật lục, rương đồ rơi
- [ ] Phép thử 2.000 thao tác ngẫu nhiên không mất, không nhân đôi đồ
- [ ] (Đợt 2) Output Studio không có dòng đỏ
- [ ] (Đợt 2) Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán (hỏi cuối đợt, đang làm theo cách đã ghi)
1. Chuyển nhanh: thiết kế chỉ ghi "có thêm một thao tác chuyển nhanh". Claude làm theo cách ở mục Sẽ làm; Tuán chơi thử rồi chỉnh.
2. Đồ mác khóa (gói khởi đầu, đồ nhiệm vụ) không bán, không trao đổi được. Hiện vẫn bỏ được vào thùng hay vứt ra rương đồ rơi, nên người khác cùng trận có thể nhặt. Có chặn không?

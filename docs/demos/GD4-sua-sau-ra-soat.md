# Phiếu demo GD4-sua-sau-ra-soat: sửa lỗi và chỗ lệch sau lần rà soát 01/01

- **Mã task:** GD4-sua-sau-ra-soat
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-omyn73`
- **Brief:** [kết quả rà soát 01/01](../soat-du-an-2027-01-01.md), mục 3 và 4
- **Bản thiết kế đã duyệt:** không có UI hay model trong phiếu này
- **Trạng thái:** Đã duyệt (Tuán giao ngày 01/01/2027: "sửa tất cả lỗi, xung đột các thứ đi"; từng điểm chọn trên thẻ, ghi ở D-174 đến D-177)

- **Ngoại lệ merge của đợt này (luật 2 cổng duyệt, điểm 5):** Tuán chọn trên thẻ ngày 01/01/2027 "Claude merge cả đợt này" cho câu "Cho Claude merge vào main một lần này hay cả đợt sửa lỗi?". Claude tự merge PR 193 và từng PR sửa lỗi của đợt này khi CI xanh, báo Tuán sau mỗi lần. Hết đợt thì luật "AI không tự merge" trở lại như cũ.

## Mục tiêu
Sau khi PR tổng 193 vào `main`, sửa các lỗi P2, P3 còn mở và các chỗ game lệch thiết kế mà Tuán đã chọn, để bản `main` chơi thử được.

## Sẽ làm
- Cấp hòm theo mức ở Hồ Marlow (D-174, D-175). Dễ: hòm cấp 1, 2, 3, điểm trúng ra cấp 4. Thường: 2, 3, 4, điểm trúng ra cấp 5, đúng một điểm mỗi trận ra cấp 6. Khó: 3, 4, 5, điểm trúng ra cấp 6, đúng một điểm mỗi trận ra cấp 7. Chỗ hòm và số điểm bốc (10 trong 24) không đổi. Mẫu hòm đổi theo cấp mới.
- Bàn cấp 2 cần phòng bậc 2, bàn cấp 3 cần phòng bậc 4 (D-176).
- Vật liệu nâng giường theo `GD4/khu-y-te.md`: cấp 2 gồm 12 vải, 8 gỗ, 6 bu lông; cấp 3 gồm 10 da thuộc, 8 thép tấm, 8 băng keo, 6 lò xo.
- Kinh nghiệm hạ Trùm trong số dự phòng: 250, khớp `Config/Enemies`.
- P2: đồ mác khóa không vào hòm xác ở PvP; thoát game giữa trận PvP vẫn để lại hòm xác, sổ mất đồ và điểm hạ; chuyển hồ sơ cũ đổi mã cả món trên giá treo và khay trao đổi.
- P3: lịch sử giao dịch và báo hòm thư ghi cho mọi người có đồ bị đổi; không về căn cứ hay vào trận mới khi kết quả trận chưa ghi xong.

## Không làm trong task này
- Rương 15 và 30 ô (làm sau), giao diện nâng phòng và sửa giáp (chờ bản vẽ được duyệt), mọi phần dính Robux (D-177), nguồn 12 mã trang bị cấp 7.
- Không đổi bảng tỷ lệ hòm của D-140. Bảng 7 cấp vẫn chỉ chạy ở game Dev; đường còn lại dùng bảng dự phòng tạm cho hòm cấp 5 đến 7.
- Không mở mua bán, chế tạo cho game chính; không làm lệnh quản trị khóa kẻ gian lận.
- Không Play trong Studio, không publish.

## File sẽ sửa
`src/Shared/Util/CrateTiers.luau` (mới), `RaidLayout.luau`, `RaidPlan.luau`, `RaidMap.luau`, `Crafting.luau`, `PvpAntiCheat.luau`, `LegacyItems.luau`, `Transaction.luau`; `src/Shared/Config/Map08New.luau`, `Crafting.luau`, `Medical.luau`, `Progression.luau`; `src/Shared/Data/LootTables.luau`; `src/Shared/Localization/Strings.luau`; `src/Server/Services/MapService.luau`, `RaidService.luau`, `InventoryService.luau`, `TransactionService.luau`, `CraftingService.luau`; `tests/`; tài liệu trong `docs/`.

## Cách xem (Tuán tự làm)
1. Trên máy chạy thử: lấy `main` mới nhất, bật lại hai `rojo serve` như `docs/BAN-GIAO-AI.md`.
2. Mở place trận trong Studio. Ở chế độ Edit, chọn Workspace, thêm thuộc tính chuỗi `StudioRaidLevel` = `hard`. Bấm Play. Output có dòng `[Game] Trận mới: mức hard, mọi hòm cộng 2 cấp, 1 điểm trúng thêm một cấp`. Đi tới vài hòm: tên là Hòm cấp 3, 4 hoặc 5; ở điểm hòm xịn là Hòm cấp 6, và cả bản đồ có đúng một Hòm cấp 7.
3. Stop, đổi thuộc tính thành `normal`, Play lại: hòm cấp 2, 3, 4; điểm trúng cấp 5 và đúng một hòm cấp 6. Xóa thuộc tính: mức Dễ như cũ, hòm cấp 1, 2, 3 và điểm trúng cấp 4.
4. Ở mỗi mức, nhìn vài hòm sát tường hay trong nhà: mẫu hòm của cấp mới không cắm vào tường, mở được.
5. Mở place căn cứ, vào phòng riêng bậc 1, mở màn của một bàn cấp 1: ở phần nâng cấp, điều kiện phòng hiện dấu × và không nâng được lên cấp 2. Mở phần nâng giường: vật liệu nâng cấp 2 là vải, gỗ, bu lông.
6. Hai tài khoản (Test, 2 người chơi): làm kịch bản trao đổi của phiếu P0 trong kết quả rà soát; người thứ hai có lịch sử giao dịch và chấm đỏ hòm thư.
7. Hai tài khoản ở PvP: một người mang đồ khởi đầu và một món thường, thoát game giữa trận. Chỗ họ đứng có hòm xác chỉ chứa món thường; đội kia được cộng một điểm hạ.

## Bằng chứng đính trong PR
Output `lune run tests/run`, kiểm kiểu, StyLua, hai lệnh `rojo build`, `check-places`. Chưa có ảnh Studio: đợt này không chạy Studio.

## Giả thuyết cần thử (nếu có)
Mỗi trận Khó luôn có một hòm cấp 7: người chơi có thấy đáng đi tìm không, và đồ sưu tầm bậc 7 có ra quá dễ so với mốc 50 trận của D-140 không (bảng tính ở `GD4/kinh-te/ty-le-hom.md`).

## Tiêu chí đạt
- [ ] Ba mức của Hồ Marlow ra đúng các cấp hòm ở mục "Sẽ làm"; mỗi trận Thường có đúng một hòm cấp 6, mỗi trận Khó đúng một hòm cấp 7
- [ ] Bàn không nâng được lên cấp 2 ở phòng bậc 1, lên cấp 3 ở phòng dưới bậc 4
- [ ] Hòm xác ở PvP không có đồ mác khóa; thoát game giữa trận PvP vẫn có hòm xác
- [ ] Trao đổi xong cả hai bên đều có lịch sử giao dịch
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán (nếu có)
- Sau khi chơi thử mức Khó: giữ bảng tỷ lệ hòm cấp 7 hiện tại hay giảm để gần lại mốc 50 trận?

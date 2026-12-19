# Phiếu demo GĐ0.2: Hợp đồng vật phẩm bản 3

- **Mã task:** GĐ0.2
- **Người làm:** Claude (luồng Triển khai GĐ0 dọn nền)
- **Nhánh:** `claude/gd0-hop-dong-v3`
- **Brief:** không có
- **Bản thiết kế đã duyệt:** không cần (không có UI, không có model)
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD0-don-nen.md` (Tuán duyệt một lần cho cả GĐ0)

## Mục tiêu
Hợp đồng vật phẩm đủ chỗ cho mọi luật vật phẩm đã chốt, để GĐ1 đến GĐ4 không phải đổi kiểu lần nữa. Mỗi món là một bản ghi có mã riêng, lần được khi mất hay nhân đôi.

## Sẽ làm
1. `Contracts/Types.luau` bản 3 (chi tiết trong `docs/CHANGELOG-contracts.md`):
   - Mỗi món có `uid`. Chuyển chỗ giữ uid; gộp chồng thì uid phần gộp vào mất; sinh đồ mới hay tách chồng thì uid mới.
   - Bậc `rank` 1..7 cho mọi món trừ súng; với giáp, giáp đầu, đạn, đồ sửa giáp thì bậc là cấp (D-020, D-054).
   - Độ bền và độ bền tối đa cho giáp, giáp đầu, mũ đặc biệt, đèn (D-019, D-020).
   - Mác khóa `starter` và `quest` (D-012, D-052, D-082).
   - Nhóm đồ mới: giáp thân, giáp đầu, mũ đặc biệt, đèn, đồ sửa giáp, vật liệu, tiền nhặt, đồ nhiệm vụ.
   - Loại đạn: súng ghi loại đạn, đạn ghi loại đạn (D-020).
   - Ô trang bị: balo, hai ô súng, cận chiến, giáp thân, một ô đội đầu (D-009, D-014). Ô an toàn 2 ô (D-012).
2. `Util/Inventory.luau`: theo hợp đồng mới. Chỉ gộp chồng khi cùng id và cùng mác khóa; ô an toàn không chứa vũ khí, giáp, balo, mũ, đèn; kiểm uid không trùng, độ bền trong giới hạn; nạp đạn theo loại đạn.
3. Server: mỗi món mới nhận uid là GUID; nạp đạn chọn món đạn cùng loại, băng chỉ chứa một món đạn.
4. Dữ liệu mẫu: thêm bậc (số tạm, theo giá) và loại đạn.
5. Chữ cho tên 8 nhóm đồ mới (en, vi).
6. Test Lune: uid, mác khóa, ô giáp và ô đội đầu, ô an toàn, kiểm túi đồ, nạp theo loại đạn, luật dữ liệu (bậc, độ bền, xếp chồng, loại đạn).

## Không làm trong task này
- Luật giáp chặn đạn, mòn giáp, sửa giáp, đổi cấp đạn (GĐ1.2).
- Giao diện cho ô an toàn, ô giáp, ô đội đầu (GĐ1.1, cần bản vẽ).
- Món giáp, mũ, đèn thật trong dữ liệu (GĐ1).
- Lưu đồ qua các trận (GĐ0.4).

## File sẽ sửa
`src/Shared/Contracts/{Types,Version,Remotes}.luau`, `src/Shared/Util/{Inventory,LootRoll,Raid}.luau`, `src/Shared/Data/{Items,Weapons}.luau`, `src/Shared/Config/Inventory.luau`, `src/Shared/Localization/Strings.luau`, `src/Server/Services/{InventoryService,ContainerService,WeaponService}.luau`, `src/Client/Controllers/{InventoryController,QuickBarController}.luau`, `src/Client/UI/LootScreen.luau`, `tests/{Inventory,Data,Raid}.spec.luau`, `docs/CHANGELOG-contracts.md`.

## Cách xem (Tuán tự làm)
Phần này không đổi gì người chơi thấy. Thử chung ở cuối đợt 1 (phiếu giai đoạn): Play một trận, nhặt đồ, thay đạn, rút; mọi thứ như chặng A, Output không có dòng đỏ.

## Bằng chứng đính trong PR
Output `lune run tests/run`, CI xanh.

## Tiêu chí đạt
- [ ] Chặng A chơi như cũ (thử cuối đợt 1)
- [ ] Test Lune xanh, có test cho uid không trùng sau 2000 lệnh ngẫu nhiên
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

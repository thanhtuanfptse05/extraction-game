# Phiếu demo GĐ1.0: Hợp đồng vật phẩm và chiến đấu bản 4

- **Mã task:** GĐ1.0
- **Người làm:** Claude (luồng "Triển khai GĐ1")
- **Nhánh:** `claude/gd1-hop-dong`
- **Bản thiết kế đã duyệt:** không có UI hay model trong phiếu này
- **Trạng thái:** Đã duyệt (Tuán xác nhận bản yêu cầu GĐ1 ngày 19/12, một lần cho cả giai đoạn; phiếu giai đoạn `docs/demos/GD1-vat-pham-chien-dau.md`)

## Mục tiêu
Chốt một lần mọi tên và kiểu mà bốn luồng GĐ1 cùng dùng, để các luồng code, vẽ UI và đưa model vào game làm song song mà không phải chờ nhau hay sửa cùng một file.

## Sẽ làm
- `Types` bản 4: sáu nhóm súng với giảm sát thương theo cự ly, độ ồn, thời gian cầm lên, chế độ bắn (D-022); trạng thái xấu và đặc tính gây trạng thái (D-021); đồ sửa giáp (D-019, D-055); đèn có độ bền (D-014, D-083); kẻ địch mặc giáp và dùng đạn có cấp; kiểu một đòn trúng `HitInfo` (D-019); `ItemDef.model` trỏ tới model.
- `Remotes`: kéo thả, tách chồng, chuyển nhanh (D-026); đổi cấp đạn, đổi chế độ bắn (D-020, D-054); bật đèn; trạng thái xấu; dấu trúng báo xuyên hay bị chặn.
- `Contracts/Attributes`: tên thuộc tính trên nhân vật, mỗi tên đúng một bên đặt.
- `Contracts/Assets`: hợp đồng model theo đề xuất của luồng model (điểm cầm `Grip`, `Support`, `Muzzle`; điểm đồ mặc trùng tên điểm thân R15; hai điểm súng sau lưng; `ModelEntry` bằng mảng số thuần).
- Dữ liệu: tách `Data/Items.luau` thành các file nhóm `Data/ItemGroups/`, mỗi file một luồng giữ. Bộ món GĐ1: 6 súng (mỗi nhóm một khẩu), dao, 22 loại đạn (súng trường cấp 1 đến 7; năm loại kia cấp 1, 3, 5), giáp và giáp đầu cấp 1 đến 7, đồ sửa giáp và giáp đầu cấp 1 đến 7, 7 đồ y tế (2 hồi máu, 4 chữa riêng, 1 chữa hết), 4 cỡ balo, đèn pin, mũ có đèn. 49 món có mã model (trùng mã món). Mọi con số là TẠM (Tuán chốt 19/12).
- Bảng loot mẫu thêm đồ GĐ1 để chơi thử nhặt được: rương thường ra đồ cấp thấp, rương trại lớn ra đồ cấp cao hơn.
- Hồ sơ: trường tùy chọn `statuses`, `DataService.getStatuses`, `setStatuses` (không tăng bản hồ sơ).
- `ItemUseService.registerUse(kind, handler)`: móc cách dùng riêng (`canUse`, `onDone`, `replace`).
- Ngoại lệ vùng sở hữu: nhánh `claude/gd1-*` đến `claude/gd4-*` được sửa dữ liệu mẫu (kế hoạch triển khai mục 9 điểm 6).

## Không làm trong task này
- Không có luật tính giáp, trạng thái xấu, súng mới hay giao diện mới: các luồng GĐ1.1 đến GĐ1.5 làm trên hợp đồng này.
- Không đưa model vào game (GĐ1.7). Danh mục model còn rỗng.
- Kẻ địch chưa mặc giáp (luồng giáp, đạn và súng điền vào `Data/Enemies.luau`).
- Bộ đồ mẫu mỗi trận chưa đổi.

## File sẽ sửa
`src/Shared/Contracts/` (Types, Remotes, Version, Assets mới, Attributes mới), `src/Shared/Data/` (Items, ItemGroups mới, Weapons, LootTables), `src/Shared/Models/Catalog.luau` mới, `src/Shared/Localization/Strings.luau`, `src/Shared/Util/Profile.luau`, `src/Server/Services/DataService.luau`, `src/Server/Services/ItemUseService.luau`, `tests/Data.spec.luau`, `.github/scripts/check-ownership.sh`, `docs/OWNERSHIP.md`, `docs/CHANGELOG-contracts.md`, `docs/data.md`, `CLAUDE.md`.

## Cách xem (Tuán tự làm)
Việc thuần kỹ thuật: bằng chứng là CI. Muốn xem trong game:
1. `git checkout claude/gd1-hop-dong`, bật `rojo serve` (cổng 34872), mở place trận, Play.
2. Mở vài rương trại lớn: thấy đạn nhiều cấp, giáp, đồ y tế, súng mới với tên tiếng Việt. Chưa dùng được súng mới hay giáp (các phiếu sau).
3. Chơi như trước: bắn, lục đồ, rút. Không có gì hỏng.

## Bằng chứng đính trong PR
Output `lune run tests/run`, `luau-lsp analyze`, hai lần `rojo build`, `lune run scripts/check-places`, kiểm vùng sở hữu.

## Tiêu chí đạt
- [ ] Ba luồng GĐ1 kia đọc hợp đồng và không cần đổi tên nào nữa
- [ ] Test Lune xanh, có test cho dữ liệu GĐ1
- [ ] Chơi lại vòng trận cũ không có dòng đỏ trong Output
- [ ] CI xanh

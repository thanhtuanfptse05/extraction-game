# Phiếu demo GĐ3.9: hòm chỉ ra đồ giá trị, vật liệu và tiền

- **Mã task:** GĐ3.9
- **Người làm:** Claude
- **Nhánh:** `claude/gd3-hom-do-gia-tri`
- **Bản thiết kế:** `docs/design/GD3-do-gia-tri/DGT-1-do-trong-hom.png`
- **Trạng thái:** Luật đã duyệt (bản chốt 23/12/2026, D-105); danh sách món duyệt trên thẻ 22:23 cùng ngày

## Mục tiêu
Hòm là chỗ tìm đồ để bán. Cấp hòm cho biết đồ bên trong hiếm tới đâu, không liên quan cấp giáp hay cấp đạn.

## Sẽ làm
- 12 đồ giá trị mới (cùng đồng hồ cũ và linh kiện là 14 món, 4 bậc hiếm), 6 vật liệu, bó tiền. Icon chụp từ model có sẵn trong `Model Game`.
- Bốn bảng loot theo cấp hòm. Trọng số nhóm đồ (%), số TẠM trong `Data/LootTables`:

| Hòm | Số món | Bậc 1 | Bậc 2 | Bậc 3 | Bậc 4 | Vật liệu | Tiền | Giá trị trung bình một hòm |
|---|---|---|---|---|---|---|---|---|
| Cấp 1 | 1 đến 2 | 40 | 8 | | | 45 | 7 | 100 |
| Cấp 2 | 2 đến 3 | 25 | 30 | 5 | | 30 | 10 | 267 |
| Cấp 3 | 2 đến 4 | | 35 | 40 | 5 | | 20 | 819 |
| Cấp 4 | 3 đến 5 | | 10 | 40 | 30 | | 20 | 1855 |

- Trang bị rời khỏi hòm nên xác lính có thêm tỷ lệ nhỏ (1 đến 6%) ra túi đeo ngực, balo, đồ sửa giáp cấp 1, đèn pin, để các món này vẫn tìm được trong trận.

## Không làm trong task này
Không đổi vị trí hay số hòm. Chưa bán, chế tạo hay cộng tiền vào ví được: bó tiền và vật liệu hiện là món cất trong rương. Lính vẫn chỉ cầm súng trường, nên các nhóm súng khác chưa nhặt được trong trận.

## File sẽ sửa
`src/Shared/Data/{LootTables,ItemGroups/Loot}.luau`, `src/Shared/Config/{Enemies,Map08Sites}.luau`, `src/Shared/Util/RaidLayout.luau`, `src/Server/Services/MapService.luau`, `src/Shared/Models/Icons.luau`, `src/Shared/Localization/Strings.luau`, `assets/export/icons/`, `tests/`.

## Cách xem (Tuán tự làm)
1. Vào trận Map1, mở vài hòm cấp 1 và 2: thấy vật liệu, đồ rẻ. Mở hòm cấp 3, 4: thấy vàng, đá quý, đồ điện tử.
2. Không hòm nào có súng, đạn, giáp, băng gạc, đồ ăn hay nước.

## Giả thuyết cần thử
Hòm chỉ có đồ bán thì người chơi có còn muốn đi lục không? Đồ y tế, đồ ăn từ xác có đủ không?

## Tiêu chí đạt
- [ ] Hòm mọi cấp chỉ ra đồ giá trị, vật liệu, tiền
- [ ] Đổi ngôn ngữ sang English: tên món đúng, chữ không tràn
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

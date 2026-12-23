# Phiếu demo GĐ3.8: lính mặc giáp khác nhau, đồ trong xác có tỷ lệ

- **Mã task:** GĐ3.8
- **Người làm:** Claude
- **Nhánh:** `claude/gd3-linh-va-do-roi`
- **Trạng thái:** Đã duyệt (Tuán xác nhận bản chốt 23/12/2026; D-104, D-105)

## Mục tiêu
Lính không còn giống hệt nhau, và lục xác không phải lúc nào cũng được cả bộ đồ.

## Sẽ làm
- Mỗi người lính bốc một bộ đồ lúc bắt đầu trận, ở trại nào cũng vậy. Số TẠM:

| Giáp thân | Giáp đầu | Đạn | Tỷ lệ |
|---|---|---|---|
| Cấp 1 | Cấp 1 | Cấp 1 | 40% |
| Cấp 2 | Cấp 2 | Cấp 2 | 30% |
| Cấp 3 | Cấp 3 | Cấp 3 | 20% |
| Cấp 4 (tinh anh) | Cấp 3 | Cấp 4 | 10% |

- Giáp nhìn thấy trên người đúng cấp đang mặc.
- Xác lính, mỗi món một tỷ lệ còn lại (TẠM): súng 35%, giáp thân 50%, giáp đầu 50%, đạn 70% (10 đến 25 viên, đúng cấp đang bắn), băng 30%, túi cứu thương 10%, đồ hộp 15%, nước 15%.
- Balo của xác lính luôn ra 1 đến 2 món để bán. Xác quái giữ như cũ (thịt, da, xương, răng).
- Mọi con số nằm ở `Config/Enemies` (`soldierOutfits`, `corpseKeep`): hệ thống đồ chưa làm thật nên chỉ là demo.

## Không làm trong task này
Hòm của map (phiếu sau). Không đổi máu, tầm nhìn, số lính. Bảng lục xác vẫn là một danh sách, chưa chia mục "đang mặc" và "balo".

## File sẽ sửa
`src/Server/Services/{EnemyService,GearVisualService}.luau`, `src/Shared/Config/Enemies.luau`, `src/Shared/Data/LootTables.luau`, `src/Shared/Util/SoldierGear.luau`, `tests/`.

## Cách xem (Tuán tự làm)
1. Vào trận Map1, tới một trại lớn: lính mặc giáp khác nhau, phần đông là giáp nhẹ.
2. Hạ vài lính rồi lục: xác có xác không có súng, giáp; xác nào cũng có ít nhất một món để bán.
3. Output lúc vào trận có dòng "Kẻ địch: ... lính (gear_armor_t1 ..., ...)" cho biết đã bốc bao nhiêu lính mỗi cấp.

## Giả thuyết cần thử
Trại lớn còn đáng sợ không khi chỉ khoảng 1 trên 10 lính mặc giáp nặng? Lục xác có đủ đạn để đánh tiếp không?

## Tiêu chí đạt
- [ ] Lính trong một trại mặc nhiều cấp giáp
- [ ] Xác lính không phải lúc nào cũng đủ đồ
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

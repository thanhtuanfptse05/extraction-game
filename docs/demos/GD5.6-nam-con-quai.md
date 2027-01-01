# Phiếu demo GĐ5.6: cơ chế năm con quái của Hồ Marlow

- **Mã task:** GĐ5.6
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-wv25j0`
- **Bản thiết kế đã duyệt:** [Năm con quái](../design/GD5/quai.md)
- **Trạng thái:** Đã duyệt (Tuán, 01/01/2027: “oke làm code đi.”, duyệt bản yêu cầu năm con quái)

## Mục tiêu
Thay ba con quái cũ bằng năm con có cách đánh khác hẳn nhau: Sói, Lợn rừng, Sói đầu đàn, Linh miêu, Gấu. Chơi thử được ngay bằng khối tạm bốn chân.

## Sẽ làm
- Cách đánh, chỉ số, đồ rơi, kinh nghiệm theo bảng trong bản thiết kế. Mọi số ở Config và Data, là số tạm.
- Hồ Marlow: mỗi chỗ quái một loại, 26 con một trận.
- Khối tạm bốn chân cho từng con, có tư thế báo trước (thu mình, ngẩng đầu hú, đứng thẳng, vòng đỏ khi Gấu dậm đất).
- Tên năm con bằng tiếng Anh và tiếng Việt.

## Không làm trong task này
Model thật, hoạt ảnh, tiếng kêu, icon và đồ rơi riêng từng con, trùm, quái của map khác. Không đổi lính.

## File sẽ sửa
- Mới: `MonsterBrain`, `MonsterRig` (Server/Services), `MonsterPoseController` (Client/Controllers), `Monsters`, `MonsterLook` (Shared/Config), `MonsterTactics`, `Shove` (Shared/Util), `tests/MonsterTactics.spec.luau`.
- Sửa: `EnemyService`, `MapService`, `MovementController`, `Types`, `Attributes`, `Remotes`, `Data/Enemies`, `Data/LootTables`, `Config/Enemies`, `Strings`, `EnemyStrings`, ba test cũ nhắc tên quái cũ.

## Cách xem (Tuán tự làm)
1. `git fetch origin`, rồi `git checkout claude/project-thread-wv25j0`.
2. `rojo serve` (cổng 34872), mở place Marlow Lake (Map Test 1 cũ) trong Studio, bấm Connect ở plugin Rojo, rồi Play.
3. Xem Output: dòng `Quái: ...` cho biết trận này chỗ nào có con gì.
4. **Sói** (khối xám nâu, thấp): cả bầy vây vòng quanh, mỗi lúc một hai con thu mình rồi lao qua cắn. Lăn khi nó lao tới thì không mất máu. Còn một con thì nó chạy về ổ.
5. **Sói đầu đàn** (to hơn, đứng vòng ngoài): ngẩng đầu hú rồi cả bầy lao dồn. Bắn trúng đầu lúc đang hú thì tiếng hú bị ngắt. Giết nó thì bầy lùi ra vài giây.
6. **Lợn rừng**: đứng trước một cái cây, chờ nó cào đất rồi lao tới thì lăn sang bên. Nó đâm vào cây và choáng 3 giây. Đứng sát thì bị hất lùi.
7. **Linh miêu**: nằm trong bụi, bạn tới gần thì vồ rồi ở lại cào.
8. **Gấu**: lại gần 40 stud thì nó đứng thẳng lên gầm. Lùi ra thì nó thôi. Đứng lì, tới gần hay bắn thì nó đánh; thấy vòng đỏ dưới đất là sắp dậm.

## Bằng chứng đính trong PR
Kết quả test Lune, kiểm kiểu, hai bản place; ảnh khối tạm và ảnh lúc đánh trong Studio.

## Giả thuyết cần thử
- Nhìn cách đánh là phân biệt được năm con dù chưa có model?
- Bầy 3 Sói với một người mặc giáp cấp 2: căng nhưng thắng được?
- Báo trước 0,4 giây của Sói có đủ để lăn kịp trên điện thoại?
- 26 con trên cả map là vừa, thiếu hay thừa?

## Tiêu chí đạt
- [ ] Phân biệt được năm con qua cách đánh
- [ ] Lăn đúng lúc thì tránh được mọi đòn; đòn chỉ gây sát thương khi thật sự chạm
- [ ] Đi một mình với giáp cấp 2 hạ được bầy 3 Sói; gặp Gấu thì lùi ra là thoát
- [ ] Dụ Lợn rừng đâm vào cây thì nó choáng
- [ ] Lính, đồ rơi và kinh nghiệm vẫn đúng
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán
Không có. Bảy giả định của Claude ghi ở cuối bản thiết kế.

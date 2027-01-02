# Phiếu demo GĐ2.7: Khu tập bắn

- **Mã task:** GĐ2.7
- **Người làm:** Claude (luồng "GĐ2 căn cứ và vòng trận")
- **Nhánh:** `claude/gd2-khu-tap-ban` (đợt 3). PR đặt base vào `main`.
- **Hợp đồng dùng:** GĐ2.0 (PR 90): thuộc tính `InShootingRange` trên nhân vật.
- **Bản thiết kế đã duyệt:** bản vẽ GĐ2.6-4b ô 4 (Tuán duyệt 22/12, PR 91): nhãn "Khu tập bắn · Bắn bia không tốn đạn", cụm súng như trong trận với phần dự trữ ghi ∞.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md` (Tuán trả lời 22/12: "1 B tập bắn ko tốn đạn"). Làm ở đợt 3; không dừng chờ ở phiếu con.
- **Đóng giai đoạn (22/12):** xong, đã vào main (PR 97). Còn một mục chưa thử bằng tay: hai người chơi bắn nhau ở căn cứ. Xem mục "Kết quả".

> **02/01/2027, D-214 sửa luật đạn.** Băng tập riêng cho mỗi khẩu, bắn vẫn vơi, nạp không giới hạn, băng thật giữ nguyên. Chi tiết: [GD4-balo-sung-sau-lung](GD4-balo-sung-sau-lung.md).

## Mục tiêu
Ở căn cứ chỉ trong khu tập bắn mới rút súng và bắn được, bắn vào bia, không tốn đạn. Bước ra khỏi khu thì súng về lưng.

## Nguồn
D-089 (C1); phiếu giai đoạn GĐ2 dòng GĐ2.7 và mục luật.

## Luật của thiết kế (giữ nguyên)
- Chỉ trong khu tập bắn mới rút súng và bắn được; ngoài khu, ở căn cứ không rút súng được (D-089).
- Bắn không trừ đạn trong băng và trong túi, nên không có viên nào vẫn bắn được (Tuán 22/12).
- Ở căn cứ không ai gây sát thương cho ai, kể cả trong khu tập bắn: đạn chỉ trúng bia.
- Bia là khối xám, trúng thì có dấu trúng như trong trận; trúng đầu bia hiện dấu trúng đầu. Số sát thương trên bia là GĐ6.2.

## Cách hiểu của Claude (thiết kế chưa nói; làm theo cách này trừ khi Tuán nói khác)
1. "Trong khu" là trong khối `ShootingRange` phủ cả khu (vạch bắn tới tường cuối), không chỉ sau vạch bắn. Vạch bắn là chỗ đứng gợi ý.
2. Dao cũng chỉ cầm lên được trong khu (như súng); đèn pin cầm được mọi chỗ (cách hiểu 8 của GĐ2.1).
3. Nạp đạn ở khu tập bắn không làm gì (băng không vơi). Đổi loại đạn vẫn được nếu có viên loại đó trong túi, cũng không trừ.
4. Độ bền súng không giảm khi tập bắn (súng ở GĐ1 chưa có độ bền; ghi để về sau không quên).
5. Thuộc tính `InShootingRange` do server xét mỗi 0,2 giây theo vị trí thân nhân vật (TẠM, `Config/Base.range`).

## Sẽ làm
1. `RangeService` (mới, chỉ căn cứ): đặt, bỏ `InShootingRange` trên nhân vật theo khối `ShootingRange`; logic thuần "điểm trong khối" có test.
2. `WeaponService` ở căn cứ: trong khu thì rút và bắn được (đã chặn ngoài khu ở GĐ2.1 phần 2); không trừ băng, không trừ túi, bắn được khi băng 0; nạp đạn không làm gì. Ra khỏi khu: hủy nạp, súng về lưng.
3. Đạn trúng bia (tag `RangeTarget`): dấu trúng, trúng đầu bia hiện dấu trúng đầu (phần trên của bia là đầu). Trúng người chơi khác: không mất máu.
4. HUD: `CombatController`, `CombatHudController` chạy ở căn cứ; cụm súng chỉ hiện khi trong khu, phần dự trữ ghi ∞ (bản vẽ 4b ô 4); nhãn khu đổi thành "Khu tập bắn · Bắn bia không tốn đạn" (đã có ở `BaseHudController`).
5. Test Lune: điểm trong khối, luật không tốn đạn (logic thuần tách khỏi WeaponService).

## Không làm trong task này
- Số sát thương hiện trên bia, bia chạy, chấm điểm (GĐ6.2 hoặc sau). Model bia (khối xám).

## File sẽ sửa
`src/Server/Services/RangeService.luau` (mới), `WeaponService.luau`, `src/Client/Controllers/CombatController.luau`, `CombatHudController.luau`, `src/Client/UI/CombatHud.luau`, `src/Shared/Config/Base.luau` (`range.headHeight` 1,25 stud, `range.checkEvery` 0,2 giây, TẠM), `src/Shared/Util/Range.luau` (mới), `tests/Range.spec.luau` (mới), `Strings.luau` (`hud.ammo_reserve_infinite`), `docs/places.md`.

## Cách xem (Tuán tự làm, cuối đợt 3)
1. Play ở place căn cứ, đi lối rẽ phía trên bên phải vào khu tập bắn: nhãn góc trái đổi thành "Khu tập bắn · Bắn bia không tốn đạn".
2. Bấm 1: súng lên tay, cụm súng hiện, phần dự trữ ghi ∞. Bắn bia: có dấu trúng; bắn phần trên bia: dấu trúng đầu. Số viên trong băng không giảm.
3. Bỏ hết đạn ra rương kho rồi quay lại: vẫn bắn được.
4. Bước ra khỏi khu: súng về lưng, cụm súng ẩn, bấm 1 không rút được.
5. Hai người trong khu bắn nhau: không ai mất máu.

## Bằng chứng đính trong PR
Ảnh Studio trong khu tập bắn (so với bản vẽ GĐ2.6-4b ô 4); output test Lune, luau-lsp, rojo build.

## Giả thuyết cần thử
- Có khu tập bắn không tốn đạn thì người chơi có thử súng mới trước khi mang vào trận không.

## Tiêu chí đạt
- [x] Chỉ trong khu mới rút súng và bắn được; ra khỏi khu súng về lưng
- [x] Bắn không tốn đạn, không có viên nào vẫn bắn được; trúng bia có dấu trúng, trúng đầu có dấu trúng đầu
- [ ] (có trong code và `tests/CanDamage.spec.luau`, chưa thử hai người) Bắn người chơi khác ở căn cứ không mất máu
- [x] Giống bản vẽ GĐ2.6-4b ô 4; đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn
- [x] Test Lune xanh; Output không có dòng đỏ; CI xanh

## Kết quả (đóng GĐ2, 22/12/2026)
- Chạy thử Studio 22/12, bước e (`docs/demos/bang-chung/GD2.1/chay-thu-2026-12-22.md`, ảnh `bang-chung/GD2.7/09` đến `11`), đạt:
  - nhãn khu hiện đúng;
  - rút súng ghi "30 / ∞";
  - bắn trúng bia và trúng đầu đều có dấu;
  - băng không giảm;
  - ra khỏi khu thì súng về lưng.
- Luật ở căn cứ không ai mất máu nằm trong `CombatMath.canDamage` (CombatService dùng), có test `tests/CanDamage.spec.luau`. Chưa thử bằng tay với hai người chơi (Studio Test 2 người); để vào buổi thử hai người của GĐ2.2.
- Từ bản vẽ 9d (GĐ2.8, PR 111), thanh vũ khí trong khu tập bắn nằm ở giữa đáy như trong trận.

# Phiếu demo DM3: đưa cả bản đặt điểm MAP08 vào bản demo

- **Mã task:** DM3
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-zztglf`
- **Bản thiết kế đã duyệt:** không có UI hay model mới; lính, quái, hòm dùng hình đang có (Tuán 23/12: "demo thì giáp, quái, hòm, dùng chung 1 model các thứ. về sau thì thay model sửa lại sau")
- **Trạng thái:** Đã duyệt (Tuán 23/12 sau khi xem bản thử P14 của phiếu DM2: "được rồi, áp dụng làm cho toàn bộ map demo đi"; thuộc bản demo Map1, không chờ phiếu)

## Mục tiêu
Trận trên MAP08 có đúng lớp game Tuán đặt trên trang "Đặt điểm MAP08": điểm vào, điểm rút ghép theo điểm vào, ba cấp điểm địch, hòm bốn cấp. Thay lớp game tạm của phiếu DM1.

## Sẽ làm
- `Config/Map08Sites` (sinh từ dữ liệu trang ngày 23/12) và `Config/Map08`:
  - 6 điểm vào, mỗi trận bốc 1. 6 điểm rút; mỗi điểm vào chỉ mở 2 điểm: điểm xa nhất và điểm tầm trung theo đường đi bộ trong các điểm Tuán ghép với nó (V1: R4, R5; V2: R6, R5; V3: R4, R5; V4: R3, R1; V6: R2, R1; V7: R1, R2).
  - 17 điểm lớn (mỗi POI một điểm, 10 đến 15 lính giáp nặng, tổng 213), trận nào cũng có.
  - 6 điểm trung (trại 6 lính thường), mỗi trận bốc 3, tránh điểm vào trong 150 stud.
  - 15 điểm nhỏ (toán 3 đến 4 quái, tổng 46), trận nào cũng có.
  - 566 hòm đi theo điểm: 17 cấp 4, 93 cấp 3, 143 cấp 2, 313 cấp 1. Hòm của trại trung chỉ có khi trại được bốc.
  - Mỗi trận: 277 kẻ địch, 554 đến 557 hòm (tùy trại trung nào được bốc).
- Code: bảng map có thêm `sites` (điểm địch theo tọa độ), điểm vào có `extracts`; `RaidPlan.pickSites`; MapService dựng điểm địch, chỉ dựng điểm rút đang mở; bản đồ chỉ vẽ điểm rút đang mở (tên A đến F theo R1 đến R6).
- Tải máy chủ (kỹ thuật, không đổi luật chơi): kẻ địch chỉ sinh ra khi có người chơi còn sống tới gần chỗ của nó trong 350 stud (xa hơn tầm máy người chơi tải map là 320 và tầm nghe tiếng súng to nhất là 180). Kẻ địch đang nhàn mà mọi người chơi ở xa hơn 450 stud thì đứng yên, không nghĩ.
- Bỏ bảng thử `map08_p14` của phiếu DM2 (P14 đã nằm trong map đầy đủ). Giữ trường `tier` của hòm và tên "Hòm cấp N".

TẠM, chưa khóa (ghi vào danh sách cần Tuán quyết):
- Ghép điểm rút theo điểm vào ở PvE khác D-004, D-006 (điểm rút cố định, luôn mở).
- Chỗ từng kẻ địch đứng do Claude rải quanh điểm.
- Cấp hòm chưa có bảng loot riêng: cấp 1, 2 dùng `loot_crate_basic`, cấp 3, 4 dùng `loot_crate_camp_big`.
- Trang chưa đặt khu nhiệm vụ nên map không còn khung khu nhiệm vụ.
- Mỗi điểm có lính có một đèn treo ở tâm điểm, như trại cũ.

## Không làm trong task này
Bảng loot theo cấp hòm, hình hòm theo cấp, hình trại hay ổ quái, mức thường, đo trên điện thoại thật, publish lên game Dev (chờ Tuán nhắn).

## File sẽ sửa
`src/Shared/Config/{Map08,Map08Sites,RaidMaps,Enemies}.luau`, `src/Shared/Util/{RaidLayout,RaidPlan,EnemySense,MinimapShapes}.luau`, `src/Server/Services/{MapService,RaidService,EnemyService}.luau`, `src/Client/Controllers/MinimapController.luau`, `src/Shared/Localization/Strings.luau`, `tests/{RaidMap,EnemySense}.spec.luau`.

## Cách xem (Tuán tự làm)
1. `git checkout claude/project-thread-zztglf`, mở place Map1 trong Studio (Rojo cổng 34872). Workspace không có thuộc tính `RaidMap`.
2. Bấm Play. Nhân vật hiện ở một trong 6 điểm vào. Muốn chọn điểm vào: ở Edit đặt thuộc tính số `StudioRaidSpawn` (1 đến 6 là V1, V2, V3, V4, V6, V7).
3. Mở bản đồ (M): chỉ thấy 2 điểm rút, cả hai ở bờ bên kia hồ.
4. Đi tới POI gần nhất: có 10 đến 15 lính và các hòm. Lục hòm (F): tên hòm ghi cấp.
5. Tới một trong hai điểm rút, đứng 10 giây: màn tổng kết.

## Bằng chứng đính trong PR
Output `lune run tests/run`, số đo Studio (số địch đang sống theo vị trí người chơi, nhịp máy chủ, khung hình), ảnh Studio.

## Giả thuyết cần thử
- Mỗi POI 10 đến 15 lính giáp nặng có quá nặng với một người mức dễ không.
- Đi từ điểm vào tới điểm rút xa nhất (2.300 đến 3.200 stud đi bộ) có quá dài không.

## Tiêu chí đạt
- [ ] Mỗi trận có 17 điểm lớn, 15 điểm nhỏ, 3 trại trung; hòm đúng chỗ như trên trang
- [ ] Bản đồ và vòng rút chỉ có 2 điểm rút ghép với điểm vào; rút được ở cả hai
- [ ] Không hòm nào lún vào tường, nằm trong vật hay chắn cửa (kiểm bằng số đo, mọi hòm của trận)
- [ ] Máy chủ không khựng khi người chơi đi qua nhiều POI liền nhau
- [ ] Hai trận liền trong một server: map dựng lại đúng, điểm rút đổi theo điểm vào mới
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán
Gom trong danh sách cần quyết của bản demo (mục A, các dòng thêm ngày 23/12).

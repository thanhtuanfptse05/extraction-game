# Phiếu demo GĐ2.1: Căn cứ khối xám, các hệ của người chơi chạy ở căn cứ

> **Đã gỡ ngày 03/01/2027.** Sảnh khối xám của phiếu này là map cũ; sảnh của game là Cửa Hầm (`tools/base16/README.md`). Code tự dựng sảnh xám, bảng số `Config/Base` của nó và `scripts/base-sketch.luau` đã xóa theo lời Tuán (phiếu GĐ0.8 phần G). Phiếu giữ lại làm lịch sử.

- **Mã task:** GĐ2.1
- **Người làm:** Claude (luồng "GĐ2 căn cứ và vòng trận")
- **Nhánh:** `claude/gd2-can-cu-khoi-xam` (phần 1: khối xám, xe, điểm hiện), `claude/gd2-he-nguoi-choi-can-cu` (phần 2: các hệ của người chơi ở căn cứ, thùng rác, cùng GĐ2.3). PR đặt base vào `main`, merge sau PR 90 (hợp đồng GĐ2.0).
- **Hợp đồng dùng:** GĐ2.0 (PR 90): `DataService.takeSpawnPoint`, `setArrival`, `getVitals`, `setVitals`, `lastRaid`; Remote `TrashItem`, `NewRaid` (ở căn cứ); thuộc tính `InShootingRange`, `RoomOwner`; `ContainerView` có `kind`, `cells`, `slots`, `takeOnly`.
- **Bản thiết kế đã duyệt:** căn cứ và NPC là khối xám (ngoại lệ của luật thiết kế trước, làm sau). Túi đồ, ô dùng nhanh, HUD máu, đói, khát ở căn cứ dùng lại đúng bản vẽ GĐ1.6 đã duyệt. Thùng rác, lưới rương kho, nhãn khu, báo khi hiện ra, bảng vào trận ở xe theo bản vẽ GĐ2.6 (Tuán duyệt 22/12, PR 91): bảng 1a, 1b, 4a, 4b (`docs/design/GD2/`).
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md` (Tuán xác nhận 22/12/2026). Không dừng chờ ở phiếu con.
- **Đóng giai đoạn (22/12):** xong trong Studio, đã vào main (PR 93, 94, 100, 102). Còn một mục chờ game Dev: vào trận từ xe rồi về bãi xe (Studio không chuyển place). Xem mục "Kết quả".

## Mục tiêu
Mở game là vào một căn cứ khối xám có đủ các khu của thiết kế, đi một vòng sau trận được (bãi xe, khu thương nhân, thang máy, về bãi xe), lên xe ở bãi xe là vào trận. Ở căn cứ nhân vật đi, chạy, mở túi đồ, ăn uống, dùng đồ y tế như trong trận; súng nằm sau lưng.

## Nguồn
[Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo) mục 6, mục 7 "Căn cứ trú ẩn", mục 10 "Bố cục căn cứ và NPC", mục 11 phần 3; D-012, D-018, D-027, D-033, D-039, D-046, D-089. Phiếu giai đoạn GĐ2, tệp chia việc GĐ2 mục 2.

## Luật của thiết kế (giữ nguyên)
- Mọi người chơi ở chung một căn cứ. Mở game là vào thẳng căn cứ (D-027). Người mới hiện lần đầu cạnh NPC nhiệm vụ khởi đầu (D-018); rút hay chết thì hiện ở bãi xe (D-012, D-043); vào game lại thì hiện trong phòng riêng (D-089).
- Các khu xếp theo vòng đi sau mỗi trận: bãi xe, NPC linh tinh ở giữa khu thương nhân, thang máy lên phòng riêng, rồi quay lại bãi xe. Khu nhiệm vụ nằm sát lối đi này. Quán rượu và khu tập bắn ở vòng ngoài (D-018).
- Sáu NPC thương nhân: vũ khí, nhu yếu phẩm, đồ y tế, trang bị, vật liệu, đồ linh tinh (D-012, D-039). Khu y tế có NPC bán đồ y tế và NPC chữa trị đứng chung. Có chủ quán rượu, NPC sự kiện, NPC nhiệm vụ khởi đầu. Sảnh chung không có bàn chế tạo (D-018).
- Ở căn cứ: đói và khát đứng yên (D-046); trạng thái xấu còn nhưng tạm dừng (D-033); chỉ rút súng và bắn được trong khu tập bắn (D-089, GĐ2.7); không vứt đồ ra đất, có thùng rác xóa hẳn món bỏ vào (D-089).
- Ở căn cứ chạy nhanh và lăn không tốn thể lực (Tuán, buổi chơi thử 22/12). Thanh thể lực ẩn ở căn cứ (dấu chờ lăn vẫn hiện khi đang chờ). Thời gian chờ lăn và chậm khi quá tải giữ như trong trận (Tuán xác nhận 22/12).

## Cách hiểu của Claude (thiết kế chưa nói; làm theo cách này trừ khi Tuán nói khác)
1. Vị trí cụ thể từng khu là đề xuất, xem sơ đồ `docs/demos/bang-chung/GD2.1/so-do-can-cu.png`: vòng đi là hình chữ nhật, bãi xe ở cạnh dưới, khu thương nhân ở cạnh phải, khu nhiệm vụ ở cạnh trên, thang máy ở góc trên trái. Khu y tế đặt ở cạnh trái, trên đường từ thang máy về bãi xe (thiết kế không nói chỗ).
2. NPC đồ y tế đứng ở khu y tế (theo D-018), nên khu thương nhân có năm thương nhân còn lại, NPC linh tinh đứng giữa; NPC sự kiện đứng cùng khu thương nhân.
3. NPC là khối xám cỡ người, có tên nổi trên đầu; khu có biển tên treo cao. Chữ đi qua khóa chuỗi (`base.zone.*`, `npc.*`), kiểu chữ trên cảnh game của bộ khung mẫu C, tạm tới khi có bản vẽ. Chưa NPC nào có chức năng (NPC khởi đầu do luồng phòng riêng gắn ở GĐ2.4).
4. Xe ở bãi xe là một khối xám có nhắc bấm F "Vào trận": vào trận một mình trên map xám hiện có, như cổng của GĐ0 (bảng điều khiển ở bãi xe là GĐ3.2).
5. Người mới là người chưa nhận gói khởi đầu lần nào và chưa vào trận lần nào (`Profile.isNew` của hợp đồng GĐ2.0). Thoát game trước khi nhận gói thì lần sau vẫn hiện cạnh NPC khởi đầu.
6. Chưa có phòng riêng (GĐ2.2) thì người vào game lại hiện ở bãi xe.
7. Bấm Reset của Roblox ở căn cứ: nhân vật hiện lại sau 3 giây theo luật vào game lại, đồ trên người giữ nguyên; máu, đói, khát giữ như trước khi bấm (GĐ2.3), để Reset không thành cách hồi đầy.
8. Ở căn cứ ngoài khu tập bắn tay để trống: cả súng và dao đều không cầm lên được (dao cũng là vũ khí, và ở căn cứ không ai gây sát thương cho ai). Đèn pin vẫn lấy ra cầm được.
9. Ở căn cứ màn túi đồ không có vùng vứt đồ và nút Vứt (bản vẽ GĐ2.6-1a: thùng rác ở cột 3, nút Xóa, luôn hỏi lại). Thùng rác xóa cả chồng. Đồ nhiệm vụ không xóa được; đồ khởi đầu có khóa xóa được. Món trong rương kho và hòm nhận đồ đang mở cũng kéo vào thùng rác được (bản vẽ 1b ô 2).
10. Đồ trên người hiện ở căn cứ như trong trận (giáp, mũ, balo, súng sau lưng).

## Sẽ làm
**Phần 1 (PR này):**
1. `Config/Base.luau`: bảng số của căn cứ khối xám (bảng dưới). `Util/BaseLayout.luau`: hình chữ nhật của vòng đi và các khu; kiểm bố cục theo luật D-018 (ba điểm dừng đúng thứ tự đi vòng, khu nhiệm vụ sát lối đi, khu vòng ngoài không sát vòng mà có lối rẽ tới, khu không chồng nhau, NPC đứng trong khu, xe trong bãi xe, bia sau vạch bắn, điểm hiện trong đúng khu); rải người chơi quanh điểm hiện.
2. `BaseMapService`: dựng sàn có tường bao, vòng đi và hai lối rẽ, mặt sàn và biển tên từng khu, NPC khối xám, xe có nhắc bấm (tag `RaidGate`, thay cổng tạm của GĐ0), khối thang máy (tag `BaseElevator` cho luồng phòng riêng), khu tập bắn có tường ba mặt, vạch bắn, ba bia (tag `RangeTarget`) và khối phủ khu (tag `ShootingRange`). Place đã có `Workspace.BaseMap` (căn cứ thật) thì không dựng; điểm hiện đọc Part `Spawn_<tên>` trong đó nếu có.
3. `BaseSpawnService` (mới): tắt tự sinh nhân vật ở căn cứ; hồ sơ tải xong mới sinh, ở chỗ `DataService.takeSpawnPoint` chọn (người mới cạnh NPC khởi đầu, sau trận ở bãi xe, còn lại trong phòng; chưa có phòng thì bãi xe). Hàm `BaseSpawnService.setRoomSpawn` cho luồng phòng riêng cấp điểm hiện trong phòng. Nhân vật chết ở căn cứ thì sinh lại sau 3 giây.
4. `RaidService`: lúc bắt đầu trận đặt dấu `arrival = "carpark"`, nên rút, chết hay thoát giữa trận thì lần sau hiện ở bãi xe.
5. `BaseLabelController` (mới): tên khu, tên NPC theo ngôn ngữ người chơi. `RaidGateController`: chữ trên nhắc của xe ("Vào trận", "Xe").
6. Chuỗi mới `base.car`, `base.zone.*` (7 khu), `npc.*` (10 NPC), en và vi.
7. `scripts/base-sketch.luau`: vẽ sơ đồ nhìn từ trên xuống từ đúng `Config/Base` (gửi luồng điều phối đưa vào bản vẽ GĐ2.6).
8. Test `tests/BaseLayout.spec.luau` (9 test).

**Phần 2 (PR sau, cùng GĐ2.3):**
9. Cho chạy ở cả hai place: InventoryService, ContainerService, ActionService, CombatService, ItemUseService, SurvivalService, GearVisualService, HeldVisualService, WeaponService, LightService, RepairService; phía máy người chơi: camera, di chuyển, túi đồ, lục đồ, ô dùng nhanh, HUD trạng thái, thẻ giáp, đèn, báo ngắn, tư thế cầm.
10. Luật riêng ở căn cứ: không ai gây sát thương; không vứt đồ, không tạo rương đồ rơi; tay trống ngoài khu tập bắn; đói và khát đứng yên; HUD trạng thái hiện icon xám có dấu tạm dừng (thay `StatusBaseController`); đồ y tế chữa trạng thái xấu được ở căn cứ (`StatusBaseService` ghi lại hồ sơ).
11. Thùng rác: Remote `TrashItem` (chỉ ở căn cứ), một giao dịch xóa đúng món đó, ghi nhật ký "thùng rác"; logic thuần `Util/Trash` có test không làm mất món khác.
12. Màn túi đồ ở căn cứ theo bản vẽ GĐ2.6-1a, 1b: cột 3 là thùng rác lớn khi không mở gì; mở rương kho hay hòm nhận đồ thì cột 3 vẽ lưới ô cố định (rương 30 ô, ô trống vẫn hiện, dòng "Đã dùng x/30 ô"), hòm chỉ lấy ra có dòng nhắc và nút "Nhận hết", dải thùng rác ở dưới cột 3. Nút Vứt thành Xóa (đỏ). Thả vào thùng rác hay bấm Xóa mở hộp hỏi lại (`UI/TrashDialog`: Xóa phím Enter, Hủy phím Esc). Phần rương, hòm phía server do luồng phòng riêng cấp (`ContainerService.registerSource`).
13. HUD căn cứ theo bản vẽ GĐ2.6-4a, 4b: nhãn khu góc trên trái ("Căn cứ" và tên khu; ẩn khi đứng trong phòng riêng vì luồng phòng riêng vẽ nhãn phòng), báo ngắn nằm ngay dưới nhãn. Báo một lần khi hiện ra: về bãi xe sau khi rút, sau khi chết, hay vào game lại trong phòng (người mới và sinh lại sau Reset không báo). Bấm F ở xe mở bảng "Vào trận" (một nút, như cổng GĐ0; Hủy hay đi xa thì đóng); nút gửi `NewRaid`, server kiểm còn sống, đứng gần xe, không đang chuyển.

## Không làm trong task này
- Phòng riêng, thang máy có chức năng, rương kho, gói khởi đầu (GĐ2.2, GĐ2.4, luồng phòng riêng).
- Chức năng của NPC (GĐ4), bảng điều khiển ở bãi xe, chọn map, tổ đội (GĐ3).
- Khu tập bắn có chức năng (GĐ2.7, đợt 3). Phần 1 chỉ dựng khối xám của khu.
- Thẻ chuyển giữa nhiều vật chứa ở gần chỉ có chữ, chưa có icon riêng cho rương, hòm, giá (bản vẽ 1a có icon). Model căn cứ, NPC (GĐ6); căn cứ thật do Tuán dựng.

## File sẽ sửa
Phần 1: `src/Shared/Config/Base.luau` (mới), `src/Shared/Config/Places.luau`, `src/Shared/Util/BaseLayout.luau` (mới), `src/Server/Services/BaseMapService.luau`, `src/Server/Services/BaseSpawnService.luau` (mới), `src/Server/Services/RaidService.luau`, `src/Client/Controllers/BaseLabelController.luau` (mới), `src/Client/Controllers/RaidGateController.luau`, `src/Shared/Localization/Strings.luau`, `scripts/base-sketch.luau` (mới), `tests/BaseLayout.spec.luau` (mới), `docs/places.md`, `docs/demos/GD2.1-can-cu-khoi-xam.md`, `docs/demos/bang-chung/GD2.1/`.

Phần 2: `src/Server/Services/{InventoryService, ContainerService, ActionService, CombatService, ItemUseService, SurvivalService, GearVisualService, HeldVisualService, WeaponService, LightService, RepairService, StatusService, StatusBaseService, RaidGateService, RaidService, BaseSpawnService}.luau`, `VitalsService.luau` (mới), `src/Shared/Util/{Trash (mới), Vitals (mới), Status, BagView}.luau`, `src/Client/Controllers/` (13 controller chạy thêm ở căn cứ, `BaseHudController` mới, `RaidGateController`, bỏ `StatusBaseController`), `src/Client/UI/{BagScreen, BagInfo, StatusHud, Toast}.luau`, `TrashDialog`, `BaseHud`, `RaidPanel` (mới), `Strings.luau`, `tests/{Vitals, Trash, BagViewTrash, StatusMed}.spec.luau` (mới), `docs/places.md`.

## Thông số tạm (Tuán chỉnh khi chơi thử, ở `Config/Base`)
| Số | Khởi đầu |
|---|---|
| Sàn chung | 220 x 240 stud, tường bao cao 12 |
| Vòng đi sau trận | hình chữ nhật 110 x 90 stud, lối rộng 12; một vòng 400 stud, đi bộ khoảng 33 giây, chạy nhanh khoảng 20 giây |
| Khu | bãi xe 64 x 24, khu thương nhân 40 x 44, khu nhiệm vụ 40 x 20, sảnh thang máy 18 x 18, khu y tế 24 x 36, quán rượu 40 x 30, khu tập bắn 40 x 60 |
| Khu tập bắn | vạch bắn cách cửa 5 stud; ba bia cách vạch 24, 36, 48 stud |
| NPC | khối 2,5 x 5 x 1,5 stud; tên hiện trong 45 stud, tên khu trong 220 stud |
| Xe | khối 14 x 6 x 7 stud, bấm F trong 10 stud |
| Sinh lại khi chết ở căn cứ | 3 giây; nhiều người hiện cùng chỗ thì rải trong 4 stud |
| Ghi túi đồ ở căn cứ | mỗi 10 giây (`InventoryService`, cho độ bền đèn) |

## Cách xem (Tuán tự làm, cuối đợt 1)
1. Trên máy TJOL, trong thư mục repo: `git checkout main`, `git pull`, dừng Rojo, `wally install`, chạy lại hai `rojo serve` (34873 căn cứ, 34872 trận).
2. Mở place căn cứ trong Studio, Play. Output có `place căn cứ: dựng căn cứ khối xám, 7 khu` và `hiện ở căn cứ (starter)`: nhân vật đứng cạnh khối xám "Nhiệm vụ khởi đầu" (Studio dùng kho giả nên lần Play nào cũng là người mới).
3. Đi theo lối sáng màu: khu nhiệm vụ, thang máy (khối xám đậm ở góc), khu y tế, bãi xe, khu thương nhân (NPC linh tinh đứng giữa). Mỗi khu có biển tên, mỗi NPC có tên trên đầu. Lối rẽ phía trên dẫn ra quán rượu và khu tập bắn (ba bia, vạch bắn đỏ là khối xám sáng).
4. Ở bãi xe, đứng gần xe: nhắc "F Vào trận / Xe". Bấm F: bảng "Vào trận" hiện ở nửa dưới màn hình (bản vẽ 4b ô 5); Hủy hay đi ra xa thì bảng đóng. Trong Studio nút Vào trận không chuyển place (như GĐ0); trên game Dev là vào trận một mình.
5. Góc trên trái có nhãn "Căn cứ" và tên khu đang đứng; đi sang khu khác thì tên đổi, trên lối đi chỉ còn "Căn cứ".
6. Mở túi đồ (Tab): cột 3 là thùng rác. Kéo một món vào hay chọn món rồi bấm Xóa: hộp hỏi lại; Xóa thì món mất hẳn (Output có dòng giao dịch "trash"), Hủy thì món còn nguyên. Ăn, uống, dùng băng được; máu, đói, khát không tụt khi đứng yên.
7. Thử rút súng (phím 1, 2): không cầm lên được ngoài khu tập bắn; đèn pin vẫn cầm được.
8. Đổi ngôn ngữ sang English và một ngôn ngữ khác: tên khu, tên NPC, chữ trên xe, nhãn khu, bảng vào trận, thùng rác đổi theo, không tràn, không còn chữ tiếng Việt viết cứng.
9. Trên game Dev (Tuán publish): vào trận từ xe, rút hoặc chết, về căn cứ: hiện ở bãi xe, cạnh xe, có báo "Về tới bãi xe" hay "Bạn đã chết" (phiếu GĐ2.3).

## Bằng chứng đính trong PR
Sơ đồ nhìn từ trên xuống vẽ từ `Config/Base`; output `lune run tests/run`, `rojo build` hai place, `lune run scripts/check-places`, `luau-lsp analyze`. Ảnh Studio chụp khi có lượt dùng Studio trên máy TJOL (nhắn luồng điều phối).

## Giả thuyết cần thử
- Vòng đi sau trận (bãi xe, khu thương nhân, thang máy, về bãi xe) có ngắn và dễ nhớ không, hay người chơi phải tìm đường.
- Người mới có hiểu phải tới NPC khởi đầu không khi hiện ngay cạnh NPC đó.

## Tiêu chí đạt
- [x] Mở game ở place căn cứ: người mới hiện cạnh NPC nhiệm vụ khởi đầu
- [x] Có đủ bãi xe, khu thương nhân (sáu thương nhân tính cả NPC đồ y tế ở khu y tế), khu nhiệm vụ, thang máy, khu y tế, quán rượu, khu tập bắn; NPC có tên
- [ ] (chờ game Dev) Bấm xe ở bãi xe là vào trận; rút, chết hay thoát giữa trận thì về căn cứ ở bãi xe
- [x] Ở căn cứ đi, chạy, lăn, mở túi đồ, ăn uống, dùng đồ y tế như trong trận; súng nằm sau lưng, không rút ra được (phần 2)
- [x] Bỏ món vào thùng rác: luôn hỏi lại, xóa thì mất hẳn, các món khác còn nguyên; đồ nhiệm vụ không xóa được
- [x] Nhãn khu, bảng vào trận ở xe, báo khi hiện ra giống bản vẽ GĐ2.6-4a, 4b
- [x] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ tiếng Việt viết cứng
- [x] Test Lune xanh; Output Studio không có dòng đỏ; CI xanh

## Kết quả (đóng GĐ2, 22/12/2026)
- Chạy thử Studio 22/12 trên TJOL: `docs/demos/bang-chung/GD2.1/chay-thu-2026-12-22.md` (ảnh trong `bang-chung/GD2.1/`). Các bước a đến h đạt hoặc đạt một phần; lỗi tìm được đã sửa trước khi merge: nút Xóa trên thẻ món (P1, PR 100), phím F và Esc ở bảng, ô phím trống (PR 94), khóa chuỗi thang máy (luồng phòng, PR 95), chữ "Đồ bán được" (PR 104).
- Đủ khu: Output "dựng căn cứ khối xám, 7 khu" và ảnh 01. Ngày 22/12, Tuán yêu cầu sảnh làm theo khối thay được (PR 105, `docs/base-map.md`), nên số đo sảnh giờ đặt bằng khối trong place, không còn ở `Config/Base`.
- Đồ nhiệm vụ không bỏ thùng rác được: chỉ có test Lune (`tests/Trash.spec.luau`), chưa có đồ nhiệm vụ trong trận để thử bằng tay.
- Ở căn cứ chạy nhanh, lăn không tốn thể lực, ẩn thanh thể lực: thêm sau buổi Tuán chơi thử (PR 103).
- Chữ hiện trên màn theo bố cục mới của bản vẽ 9d (GĐ2.8, PR 111): nhãn khu và báo ngắn nằm ở giữa mép trên, dưới khung chat.
- Chờ game Dev (Tuán publish): vào trận từ xe; rút, chết hay thoát giữa trận thì về bãi xe (gộp với phiếu GĐ2.3, GĐ2.5).

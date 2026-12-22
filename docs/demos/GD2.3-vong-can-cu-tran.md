# Phiếu demo GĐ2.3: Vòng căn cứ và trận cho một người

- **Mã task:** GĐ2.3
- **Người làm:** Claude (luồng "GĐ2 căn cứ và vòng trận")
- **Nhánh:** `claude/gd2-he-nguoi-choi-can-cu` (cùng GĐ2.1 phần 2). PR đặt base vào `main`, merge sau PR 90 (hợp đồng GĐ2.0) và PR 93 (GĐ2.1 phần 1).
- **Hợp đồng dùng:** GĐ2.0 (PR 90): `DataService.getVitals`, `setVitals`, `setArrival`, `lastRaid`; Remote `NewRaid` ở căn cứ; Remote `Notice`.
- **Bản thiết kế đã duyệt:** báo khi hiện ra ở căn cứ và bảng vào trận ở bãi xe theo bản vẽ GĐ2.6-4b ô 3, ô 5 (Tuán duyệt 22/12, PR 91). HUD máu, đói, khát dùng lại bản vẽ GĐ1.6.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md` (Tuán xác nhận 22/12/2026). Không dừng chờ ở phiếu con.
- **Đóng giai đoạn (22/12):** code đã vào main (PR 94, 98). Phần cần chuyển place (rút, chết, vào lại) chờ game Dev. Xem mục "Kết quả".

## Mục tiêu
Một người chơi đi trọn vòng: từ căn cứ lên xe vào trận, rút về bãi xe với đúng máu, đói, khát, trạng thái xấu như lúc rút và đồ vẫn trên người; chết thì về bãi xe đầy máu, đói, khát, hết trạng thái xấu, mất đồ trừ dao và ô an toàn.

## Nguồn
[Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo) mục 6, mục 7; D-010, D-012, D-033, D-043, D-046, D-069, D-089. Phiếu giai đoạn GĐ2.

## Luật của thiết kế (giữ nguyên)
- Rút: đồ nằm trên người, phải về phòng cất vào rương kho mới giữ (D-012). Máu, đói, khát và trạng thái xấu giữ như lúc rút (D-033, D-046).
- Chết: về bãi xe đầy máu, đói, khát, xóa trạng thái xấu (D-043, D-069), mất đồ trừ dao và ô an toàn (D-010).
- Ở căn cứ đói và khát đứng yên (D-046); máu không tự hồi (chỉ giường và NPC y tế, bản vẽ GĐ2.6-4a chú thích 4).

## Cách hiểu của Claude (thiết kế chưa nói; làm theo cách này trừ khi Tuán nói khác)
1. Số được giữ là số lúc rút xong (hết đồng hồ rút), làm tròn 0,1. Vào trận sau mang đúng số đang có ở căn cứ.
2. Ở căn cứ mỗi lần máu, đói, khát đổi (ăn, uống, dùng đồ y tế) thì ghi lại vào hồ sơ, nên thoát game hay bấm Reset rồi vào lại vẫn đúng số đó, không hồi đầy.
3. Lúc vào trận, bản trong hồ sơ được xóa: chết hay thoát giữa trận (GĐ2.5) thì lần sau đầy. Ba số đều đầy thì hồ sơ không ghi gì.
4. Số trong hồ sơ hỏng hay ngoài khoảng thì kẹp lại; máu khi hiện ra ít nhất 1.
5. Rút về thì báo "Về tới bãi xe · đồ vẫn trên người, cất vào rương kho để giữ"; chết thì "Bạn đã chết · nhận gói khởi đầu mới ở NPC khởi đầu" (hồ sơ `lastRaid`, thoát giữa trận tính là chết). Mỗi lần vào căn cứ báo một lần.
6. Trạng thái xấu theo về căn cứ đã có từ GĐ1.4 (`StatusService` ghi hồ sơ khi rút); ở căn cứ tạm dừng, đồ y tế vẫn chữa được (GĐ2.1 phần 2).

## Sẽ làm
1. `Util/Vitals.luau` (logic thuần): đầy, đọc bản trong hồ sơ (kẹp, máu ít nhất 1), chụp số để ghi (nil khi đã chết hay cả ba đầy), so hai bản.
2. `VitalsService` (mới, hai place): ở căn cứ áp số trong hồ sơ khi nhân vật hiện ra và ghi lại mỗi lần đổi; vào trận đọc bản trong hồ sơ, xóa nó, áp một lần cho nhân vật trong trận. `RaidService` gọi `VitalsService.beginRaid` lúc bắt đầu trận, `VitalsService.save` khi rút. `RaidGateService` ghi túi đồ và máu, đói, khát trước khi chuyển place.
3. `SurvivalService`, `CombatService` chạy ở căn cứ: đói, khát đứng yên; bỏ hồi máu mặc định của Roblox ở cả hai place; thêm `SurvivalService.get/set`, `CombatService.onSetup`.
4. Báo khi hiện ra (`BaseSpawnService`) và bảng "Vào trận" ở xe (`UI/RaidPanel`, `RaidGateController`; server nhận `NewRaid` ở căn cứ), theo bản vẽ GĐ2.6-4b.
5. Test `tests/Vitals.spec.luau` (6 test).

## Không làm trong task này
- Rời trận, rớt mạng, server sập tính là chết và thử 10 trận liên tiếp (GĐ2.5).
- Giường hồi máu (GĐ2.2), NPC chữa trị (GĐ4). Tổ đội, chọn map (GĐ3).

## File sẽ sửa
`src/Shared/Util/Vitals.luau` (mới), `src/Server/Services/VitalsService.luau` (mới), `RaidService.luau`, `RaidGateService.luau`, `SurvivalService.luau`, `CombatService.luau`, `BaseSpawnService.luau`, `src/Client/Controllers/RaidGateController.luau`, `src/Client/UI/RaidPanel.luau` (mới), `Strings.luau`, `tests/Vitals.spec.luau` (mới).

## Cách xem (Tuán tự làm, cuối đợt 1)
Trong Studio không chuyển place được, nên vòng đầy đủ xem trên game Dev "Extraction Dev" sau khi Tuán publish hai place.
1. Vào game: hiện ở căn cứ. Lên xe ở bãi xe, bấm F, bảng "Vào trận" hiện, bấm Vào trận.
2. Trong trận để đói, khát tụt và bị bắn mất một ít máu, nhớ ba số trên HUD. Rút.
3. Về căn cứ ở bãi xe: báo "Về tới bãi xe..."; máu, đói, khát đúng như lúc rút, đứng yên một phút không tụt. Ăn một món: thanh đói tăng.
4. Thoát game, vào lại: số vẫn như sau khi ăn.
5. Vào trận lần nữa và chết: về bãi xe, báo "Bạn đã chết...", máu, đói, khát đầy, mất đồ trừ dao và ô an toàn.

## Bằng chứng đính trong PR
Output `lune run tests/run`, `luau-lsp analyze` hai place, `rojo build` hai place, `lune run scripts/check-places`. Ảnh Studio của bảng vào trận và báo khi hiện ra khi có lượt Studio trên máy TJOL.

## Giả thuyết cần thử
- Giữ máu, đói, khát khi rút có làm người chơi muốn chuẩn bị (ăn, chữa) ở căn cứ trước trận sau không.

## Tiêu chí đạt
- [ ] (chờ game Dev) Rút về: máu, đói, khát, trạng thái xấu đúng như lúc rút; đồ vẫn trên người
- [ ] (chờ game Dev) Chết: về bãi xe đầy máu, đói, khát, hết trạng thái xấu, mất đồ trừ dao và ô an toàn
- [ ] (chờ game Dev) Thoát game ở căn cứ rồi vào lại: số không đổi, không hồi đầy
- [ ] (bảng vào trận đạt; báo khi về chờ game Dev) Báo khi hiện ra và bảng vào trận giống bản vẽ GĐ2.6-4b; đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [x] Test Lune xanh; Output không có dòng đỏ; CI xanh

## Kết quả (đóng GĐ2, 22/12/2026)
- Lưu và đặt lại máu, đói, khát có test Lune (`tests/Vitals.spec.luau`, `tests/RaidSoak.spec.luau`).
- Chạy thử Studio 22/12 (`docs/demos/bang-chung/GD2.1/chay-thu-2026-12-22.md`):
  - Bảng vào trận ở xe đạt (ảnh `GD2.3/08`).
  - Ăn uống ở căn cứ đạt: đói 50 lên 90, khát 40 lên 90, đứng yên 62 giây không tụt (ảnh `GD2.3/15`, `16`).
  - Trận lục, vứt, rút đạt: dòng cuối trận khớp số món (ảnh `GD2.3/20` đến `25`).
- Lỗi chết sau 11 giây ở điểm vào 6: địch sinh quá gần điểm vào. Đã sửa ở PR 102: địch cách điểm vào ít nhất 80 stud, số tạm.
- Chờ game Dev: rút, chết, thoát rồi vào lại. Ba việc này cần chuyển place thật giữa căn cứ và trận.

# Phiếu demo GĐ1.2: Giáp và đạn

- **Mã task:** GĐ1.2
- **Người làm:** Claude (luồng "GĐ1 giáp, đạn và súng")
- **Nhánh:** `claude/gd1-giap-dan` (phiếu này và logic thuần); phần nối vào game làm sau khi hợp đồng GĐ1.0 vào main, nhánh `claude/gd1-giap-dan-noi-day`
- **Brief:** không có
- **Bản thiết kế đã duyệt:** dấu trúng xuyên và chặn, chỗ hiện cấp đạn, cách đổi cấp đạn: bản vẽ GĐ1.6 bản 3 và bản 4 (`docs/design/GD1/GD1.6-3a-hud-pc.png`, `GD1.6-3b-hud-trang-thai.png`, `GD1.6-4a-cap-dan-pc.png`; nguồn `docs/design/GD1/nguon/`), Tuán duyệt 19/12 cùng bộ màu 7 bậc (trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng). Giáp trên người: model có sẵn trong `assets/models/Model Game` (Tuán cho dùng 19/12), luồng "GĐ1 đưa model vào game" giao; tới lúc đó là khối xám.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD1-vat-pham-chien-dau.md` (Tuán xác nhận 19/12/2026). Không dừng chờ duyệt phiếu con.

## Mục tiêu
Giáp thân và giáp đầu 7 cấp gặp đạn đúng ba trường hợp của D-019, mòn theo cấp đạn, sửa được bằng đồ sửa giáp ngay trong trận. Người bắn biết ngay viên đạn xuyên hay bị chặn. Người chơi chọn cấp đạn cho khẩu đang cầm. Lính mặc giáp và dùng đạn có cấp theo cùng luật.

## Nguồn
- [Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo): mục 3, mục 11 phần 1 và 2, mục 13 "Khi bắn trúng và khi bị bắn", mục 14 "Thiết bị và điều khiển"; D-019, D-020, D-051 (G3, G4, G5, G6), D-053, D-054.
- Code đang có: `CombatService.damage`, `WeaponService` (đạn bay, nạp đạn theo loại đạn), `EnemyService` (lính bắn), `DummyService` (hình nộm).
- Hợp đồng GĐ1.0 của luồng "Triển khai GĐ1": kiểu đồ sửa giáp, giáp và đạn của lính trong `EnemyDef`, `HitInfo` và `onHit`, Remote `SwitchAmmo`, tham số "xuyên" của `HitConfirm`, móc `ItemUseService.registerUse`. Nhu cầu đã gửi: `/mnt/project-files/trien-khai/GD1/GD1.2-1.3-can-trong-hop-dong.md`. Tên chính thức là tên trong PR GĐ1.0 đã merge.

## Ràng buộc (từ thiết kế, không đổi)
- Một bộ sát thương chung PvE và PvP. Chỉ giáp, đạn, đồ sửa giáp có cấp; súng không có cấp.
- Cấp đạn chỉ quyết định xuyên. Không mặc giáp thì đạn cấp nào cũng như nhau.
- Ba trường hợp: đạn cao cấp hơn giáp thì xuyên hẳn, như không mặc; bằng cấp thì xuyên nhưng bị trừ một chút; thấp hơn thì giáp chặn phần lớn, vẫn lọt một ít, chênh càng nhiều cấp càng ít lọt.
- Giáp mòn ở cả ba trường hợp, cấp đạn càng cao càng mòn nhiều. Giáp mòn vẫn chặn như mới cho tới khi hết độ bền; hết độ bền thì vẫn nằm trên người nhưng không chặn gì.
- Hai vùng trúng: giáp đầu che đầu, giáp thân che mọi chỗ còn lại kể cả tay chân. Trúng đầu tăng 50%; có giáp đầu thì phần lọt qua tăng 50%.
- Khoảng cách chỉ giảm sát thương, không đổi việc xuyên hay chặn.
- Sửa giáp làm giảm độ bền tối đa; để giáp hết hẳn độ bền rồi mới sửa thì mất gấp đôi. Đồ sửa thấp hơn giáp mỗi cấp: hồi giảm 1/3, phần mất tăng 1/3; thấp hơn 3 cấp trở lên không sửa được; cao cấp hơn tính như cùng cấp. Sửa được ngay trong trận.
- Mọi vũ khí cận chiến của người chơi chung một cấp xuyên thấp. Mỗi loại quái có cấp xuyên riêng, có thể có lớp da hay vỏ tính như giáp có cấp.
- Đạn bị giáp chặn không gây trạng thái xấu (`HitInfo.penetrated = false`; luồng trạng thái đọc).
- Nút đổi cấp đạn khác nút đổi chế độ bắn. Thay đạn nạp đúng cấp đang chọn. Trên điện thoại kéo nút thay đạn để chọn cấp (bản vẽ GĐ1.6).
- Đổi đồ của người chơi chỉ qua `TransactionService.run` (dùng đồ sửa giáp, trả đạn về balo khi đổi cấp).

## Sẽ làm
1. **`Util/Armor.luau` thuần** (có trong PR này): phần lọt qua theo cặp cấp, mòn, đòn trúng đủ ba trường hợp, trúng đầu, sửa giáp. Test `tests/Armor.spec.luau` cho đủ 49 cặp cấp, mòn, sửa.
2. **Thông số tạm trong `Config/Combat.luau`** (có trong PR này), đều ghi `TẠM (GĐ1)`, Tuán chỉnh khi chơi thử:

   | Thông số | Số khởi đầu | Nghĩa |
   |---|---|---|
   | `armor.equalPass` | 0,8 | Đạn bằng cấp giáp: 80% sát thương lọt qua |
   | `armor.belowPass` | 0,2 / 0,1 / 0,05 / 0,03 / 0,02 / 0,01 | Đạn thấp hơn giáp 1 đến 6 cấp: phần lọt qua |
   | `armor.wearPerDamage` | 0,3 / 0,4 / 0,5 / 0,6 / 0,7 / 0,85 / 1 | Độ bền giáp mất trên mỗi điểm sát thương gốc, theo cấp đạn 1 đến 7 |
   | `armor.repairMaxLoss` | 0,1 | Sửa 10 độ bền bằng đồ cùng cấp thì độ bền tối đa giảm 1 |
   | `meleePenTier` | 1 | Cấp xuyên chung của vũ khí cận chiến người chơi |
   | `monsterPenTier` | 1 | Cấp xuyên đòn cắn của quái chưa được gán cấp |

   Số của Tuán giữ nguyên: trúng đầu 1,5; mất gấp đôi khi sửa giáp đã hết; bước 1/3 và giới hạn 3 cấp của đồ sửa.
   Ví dụ để hình dung: viên súng trường 25 sát thương, đạn cấp 2 gặp giáp thân cấp 4 độ bền 60: mỗi viên lọt 2,5 máu và làm giáp mòn 10; viên thứ 6 làm giáp hết độ bền; từ viên thứ 7 mất 25 máu mỗi viên; người 100 máu chết ở viên thứ 10 (không giáp thì viên thứ 4).
3. **Số trong danh mục GĐ1.0** (nằm ở `Data/`, luồng điều phối viết bản đầu trong PR 47, luồng này chỉnh về sau; đều là `TẠM`): độ bền giáp thân cấp 1 đến 7 là 40, 50, 60, 70, 80, 90, 100; giáp đầu 20, 25, 30, 35, 40, 45, 50; mỗi đồ sửa giáp thân sửa được 30 điểm, mỗi đồ sửa giáp đầu 15 điểm (mọi cấp); thời gian dùng đồ sửa 4 giây.
4. **Đòn trúng đi qua giáp** (`CombatService`): xác định vùng trúng (part `Head` là đầu, mọi part khác là thân); lấy giáp che vùng đó (người chơi: ô `armor` và ô `head` trên người, chỉ giáp thân và giáp đầu chặn, mũ đặc biệt không chặn; lính: món giáp của nó; quái: lớp da hay vỏ nếu loại quái có); lấy cấp xuyên (đạn: cấp của món đạn trong băng lúc bắn; cận chiến người chơi: `meleePenTier`; quái: cấp của loại quái); tính bằng `Armor.resolve`; trừ máu, trừ độ bền giáp; phát `onHit(HitInfo)`. Thứ tự: sát thương của súng, giảm theo cự ly (GĐ1.3), giáp, trúng đầu.
5. **Độ bền giáp người chơi** ghi thẳng vào `Stack.durability` của món giáp đang mặc (giống băng đạn giảm khi bắn), lưu khi hết trận qua `DataService.saveBody`; túi đồ trên máy người chơi cập nhật sau mỗi đòn làm giáp mòn (gộp, tối đa 4 lần mỗi giây).
6. **Lính mặc giáp và dùng đạn có cấp**: `EnemyService` mặc cho mỗi lính món giáp thân, giáp đầu và đạn ghi trong `Data/Enemies`; đạn lính bắn mang cấp đó. Lính chết thì món giáp, với độ bền đã mòn, nằm trong xác. Số khởi đầu (`TẠM`): lính trại nhỏ giáp thân 1, giáp đầu 1, đạn 2; lính trại lớn giáp thân 4, giáp đầu 3, đạn 4.
7. **Hàng hình nộm thử giáp** (`DummyService`): bảy hình nộm đứng yên gần điểm vào trận, hình nộm thứ n mặc giáp thân và giáp đầu cấp n, giáp tự đầy lại cùng lúc hồi máu, để thử ba trường hợp ở mọi cấp mà không bị bắn lại.
8. **Đồ sửa giáp**: đăng ký với `ItemUseService.registerUse` cho nhóm `repair`. Dùng từ ô dùng nhanh: sửa món đang mặc đúng loại (đồ sửa giáp thân sửa giáp thân, đồ sửa giáp đầu sửa giáp đầu), có thanh tiến độ 4 giây, bị ngắt như dùng đồ khác; giao dịch qua `TransactionService.run`; hồi và mất theo `Armor.repair`. Không có giáp đúng loại, giáp còn nguyên, hoặc đồ sửa thấp hơn từ 3 cấp thì không dùng và không mất đồ, có báo ngắn góc trên trái. Sửa thừa thì điểm thừa ở lại trong đồ sửa để dùng tiếp (Tuán chọn 19/12, câu hỏi 1): điểm còn lại ghi ở `Stack.points` (hợp đồng, trường tùy chọn, luồng điều phối đồng ý), hết điểm thì đồ sửa mất. Có nhiều đồ sửa cùng loại thì dùng cái còn ít điểm nhất trước (tìm trong ô balo và ngăn dùng nhanh); bấm phím của một ngăn dùng nhanh thì dùng đúng đồ sửa trong ngăn đó (hợp đồng v5, 20/12). Sửa xong báo ngắn "Đã sửa +x độ bền, tối đa −y. Đồ sửa còn z điểm". Cởi món đang sửa giữa chừng thì ngắt. Mọi đồ sửa có `use.duration` = 4 giây (`TẠM`) để vào được ô dùng nhanh. Báo ngắn đi qua Remote mới `Notice` (server gửi khóa chuỗi, client hiện bằng `UI/Toast`, các luồng khác dùng chung). Logic thuần ở `Util/RepairKit`.
9. **Đổi cấp đạn**: Remote `SwitchAmmo` (không tham số thì chuyển sang cấp kế tiếp đang có trong balo; có cấp thì chọn thẳng cấp đó, cho nút kéo trên điện thoại). Món đã chọn ghi vào `Stack.ammoPick` của khẩu súng (hợp đồng GĐ1.0, theo súng đi cả về căn cứ); chưa chọn thì là món đang nằm trong băng. Thay đạn nạp đúng món đang chọn; băng còn đạn cấp khác thì phần đó trả về balo trong cùng giao dịch rồi mới nạp; balo hết chỗ thì phần thừa rơi thành rương đồ rơi dưới chân (Tuán chọn 19/12, dùng rương đồ rơi của GĐ1.1). Thay đạn được cả khi băng đầy mà cấp đang chọn khác cấp trong băng. Cấp đã chọn hết trong balo thì nạp thêm cấp đang trong băng, hết nữa thì món cùng loại còn lại. Đạn trong ngăn dùng nhanh tính như đạn trong balo: chọn được cấp đó và thay đạn lấy được (hợp đồng v5, thiết kế mục 3). Băng nạp sẵn từ trước GĐ1.2 (chưa ghi món) tính là món cấp thấp nhất cùng loại. Phím trên PC: T (bản vẽ GĐ1.6-4a đã duyệt).
10. **Dấu trúng xuyên và chặn** (bản vẽ 3b ô 3; `Util/HitMark`, `UI/CombatHud`): `HitConfirm` báo thêm viên đó có xuyên không. X trắng là xuyên hoặc không giáp; X xanh xám có khiên giữa là bị giáp chặn; X đỏ to hơn là hạ gục; trúng đầu thêm vòng tròn, cả khi giáp đầu chặn. Dấu hiện 0,25 giây rồi mờ dần; súng săn gộp các viên trúng trong 0,1 giây thành một dấu kèm "×số viên", có viên xuyên thì dấu là xuyên. Bắn liên tục thì dấu đứng yên tới khi ngừng trúng, không tắt bật (không nháy quá 3 lần một giây). Số trong `Config/Hud.hitMark` (`TẠM`; 0,25 và 0,1 lấy từ bản vẽ). Trong Studio, Output vẫn in một dòng `[Game]` mỗi viên trúng giáp.
11. **Ô vũ khí và bảng chọn cấp đạn** (bản vẽ 4a; `UI/CombatHud`, `CombatHudController`): ô vũ khí góc dưới phải có tên súng, chip chế độ bắn kèm phím B (khẩu một chế độ thì không có phím), ô màu cấp đạn đang trong băng, bên dưới là mũi tên và ô cấp sẽ nạp khi khác cấp trong băng, số viên trong băng / số viên của cấp sẽ nạp còn trong balo, dòng "Cấp đạn" kèm phím T; đang thay đạn có thanh trắng "Đang thay đạn · 1,4 s" và số viên mờ đi; vừa đổi sang súng có thanh vàng "Đang cầm súng lên" và tâm ngắm mờ. Nhấn T: hiện bảng các cấp cùng loại đang có kèm số viên bên trái ô vũ khí, cấp trong băng có nhãn "trong băng", cấp sẽ nạp nền trắng viền đỏ, mỗi lần nhấn sang cấp kế, bấm chuột vào dòng cũng chọn được (khi chuột đang thả); bảng tự ẩn sau 1,5 giây không nhấn (`Config/Hud.ammoPanel`, số của bản vẽ), ẩn mà cấp sẽ nạp đã đổi thì báo "Lần thay đạn sau: cấp n". Chỉ có một cấp thì nhấn T chỉ báo "Không có cấp đạn khác cho súng này". Thay đạn xong có trả đạn cũ: báo "Đạn cấp n trong băng (k viên) đã về balo", hoặc "Balo đầy: đạn cấp n cũ rơi xuống chân" khi có viên rơi. Báo ngắn ở góc trên trái dùng khung chung `UI/Toast` (luồng khác dùng lại được). Màu cấp lấy từ `Kit/Style.tierColors` (bậc 7 là dải cầu vồng đứng yên). Ô phím ghi chữ theo bàn phím của người chơi; máy không có bàn phím thì không hiện ô phím.
   - Hợp đồng (luồng điều phối đồng ý 19/12, không tăng version): `WeaponState.reserve` là số viên của cấp sẽ nạp chứ không còn là tổng mọi cấp (bản vẽ 4a khung 5); `WeaponState.ammo` là món lần thay tới thật sự nạp (`CombatMath.nextLoad`); thêm trường tùy chọn `unloaded` sau lần thay đạn có trả đạn cũ.
   - Khác bản vẽ một chút: ô vũ khí cách đáy 30 thay vì 16 để chừa dòng số phiên bản ở góc dưới phải; thanh mỏng dùng thanh chung của bộ khung (viền 3 thay vì 2).
12. Giáp hiện trên người lính và người chơi: luồng "GĐ1 trạng thái xấu và phần còn lại" dựng khối xám, luồng model thay model. Luồng này chỉ cấp tên món giáp đang mặc.

## Không làm trong task này
- Nút cảm ứng (kéo nút thay đạn ra hình quạt các cấp, nút chế độ bắn riêng; bản vẽ 4b): GĐ6 làm điều khiển điện thoại.
- Tiếng trúng thường và tiếng keng khi bị chặn (bản vẽ 3b): chưa có âm thanh trong game; làm khi tới phần âm thanh.
- Số sát thương bay ra: GĐ6 (D-025).
- Màn túi đồ, kéo đồ sửa giáp lên món giáp trong balo để sửa món không mặc (GĐ1.1 và bản vẽ túi đồ). GĐ1 chỉ sửa món đang mặc.
- Nút cảm ứng thật cho đổi cấp đạn (GĐ6); GĐ1 chỉ có phím PC và Remote nhận id món đạn để nút cảm ứng dùng sau.
- Số sát thương bay ra, thanh máu trên đầu địch, dấu chỉ hướng bị bắn (D-025, để GĐ6).
- Trạng thái xấu do đòn xuyên gây ra (GĐ1.4, luồng trạng thái nghe `onHit`).
- Giá bán giảm theo độ mòn (GĐ4), giới hạn cấp khi vào trận (GĐ2 trở đi).
- Đồ cấp cao có đặc tính riêng (để sau, D-019).

## File sẽ sửa
- PR này: `src/Shared/Util/Armor.luau` (mới), `src/Shared/Config/Combat.luau`, `tests/Armor.spec.luau` (mới), `docs/demos/GD1.2-giap-dan.md` (mới), `docs/DEVLOG.md`.
- Phần nối vào game: `src/Server/Services/{CombatService,WeaponService,EnemyService,DummyService}.luau`, một tệp mới `src/Server/Services/RepairService.luau` (đăng ký đồ sửa giáp), `src/Client/Controllers/CombatController.luau`, `src/Client/UI/CombatHud.luau`, `src/Shared/Config/{Combat,Enemies}.luau`, `src/Shared/Localization/Strings.luau` (chỉ thêm khóa), số giáp, đạn, đồ sửa giáp, lính trong `src/Shared/Data/` (theo ngoại lệ vùng sở hữu của PR GĐ1.0), `tests/`.

## Thứ tự
1. Logic thuần và test (PR này, không phụ thuộc GĐ1.0).
2. Chờ GĐ1.0 vào main. Rồi: `CombatService` áp giáp và phát `onHit`; hàng hình nộm thử giáp; lính mặc giáp và dùng đạn có cấp. Hết đợt 1 Tuán bắn thử.
3. Đổi cấp đạn (Remote, nạp đúng cấp, trả đạn cũ).
4. Đồ sửa giáp.
5. Dấu trúng và ô vũ khí theo bản vẽ GĐ1.6 sau khi Tuán duyệt.
6. Thay khối xám bằng model khi luồng model giao.

## Cách xem (Tuán tự làm)
PR này chỉ có logic:
1. `git checkout claude/gd1-giap-dan`, chạy `lune run tests/run`: thấy nhóm `Armor.spec.luau` đạt hết.

Cuối đợt 1 (sau khi phần nối vào game merge), trên máy TJOL theo mục "Cách xem" của phiếu giai đoạn:
1. Mở place trận trong Studio, Play.
2. Đi tới hàng bảy hình nộm trước điểm vào trận. Bắn hình nộm cấp 1 bằng đạn cấp 1: Output ghi "xuyên", máu mất 80% mỗi viên. Bắn hình nộm cấp 5 bằng đạn cấp 1: Output ghi "chặn", máu mất rất ít, độ bền giáp giảm dần; bắn tới khi giáp hết độ bền thì mất máu như không mặc.
3. Đổi cấp đạn bằng phím đổi cấp đạn, thay đạn: băng nạp đúng cấp mới, đạn cũ về balo. Bắn lại hình nộm cấp 5 bằng đạn cấp 6: "xuyên", mất máu như không mặc.
4. Bắn trúng đầu hình nộm: máu mất gấp rưỡi phần lọt qua giáp đầu.
5. Vào trại lính, đánh nhau với lính: lính bắn mình bằng đạn có cấp, giáp mình mòn; hạ lính rồi lục xác thấy món giáp của nó.

**HUD theo bản vẽ GĐ1.6** (nhánh `claude/gd1-hud-giap-sung`, mở cạnh `GD1.6-3b-hud-trang-thai.png` và `GD1.6-4a-cap-dan-pc.png`):
1. Bắn hình nộm cấp 1 bằng đạn cấp 1: X trắng. Bắn hình nộm cấp 5: X xanh xám có khiên. Trúng đầu: thêm vòng tròn. Hạ hình nộm: X đỏ to. Súng săn: một dấu kèm "×số viên".
2. Mang đạn súng trường hai cấp trở lên, nhấn T: bảng các cấp hiện bên trái ô vũ khí, mỗi lần nhấn sang cấp kế; chờ 1,5 giây bảng ẩn và báo "Lần thay đạn sau: cấp n"; dưới ô cấp trong băng có mũi tên sang cấp mới.
3. Nhấn R: thanh "Đang thay đạn" chạy, số viên mờ; xong ô cấp đổi màu và báo đạn cũ đã về balo. Làm đầy balo rồi thay sang cấp khác: báo balo đầy, đạn cũ rơi xuống chân.
4. Nhấn B trên súng trường: chip đổi Một phát, Loạt, Liên thanh. Cầm súng lục: không có phím B cạnh chip.
5. Đổi từ dao sang súng máy: thanh vàng "Đang cầm súng lên", tâm ngắm mờ tới khi xong.
6. Chỉ mang một cấp đạn, nhấn T: chỉ có báo ngắn.
7. Đổi ngôn ngữ Roblox sang English và một ngôn ngữ khác (ví dụ Deutsch): chữ không tràn, không còn chữ tiếng Việt.

**Đồ sửa giáp** (nhánh `claude/gd1-sua-giap`):
1. Mặc giáp thân cấp 4, để hình nộm hay lính bắn mòn một ít. Cho đồ sửa giáp thân cấp 4 vào ô dùng nhanh, nhấn phím: thanh tiến trình 4 giây; xong báo "Đã sửa +x độ bền, tối đa −y. Đồ sửa còn z điểm"; giáp đầy tới mức tối đa mới, thấp hơn trước.
2. Mở balo: đồ sửa vẫn còn, dùng tiếp được tới khi hết điểm thì mất.
3. Giáp còn nguyên mà dùng đồ sửa: chỉ có báo "Giáp còn nguyên độ bền", đồ sửa không mất. Không mặc giáp: báo "Không mặc giáp thân để sửa". Mặc giáp cấp 5 dùng đồ sửa cấp 2: báo đồ sửa thấp cấp quá.
4. Đang sửa mà chạy nhanh, lăn, bắn hay cởi giáp: thanh dừng, không mất gì.
5. Thử như bước 1 với đồ sửa giáp đầu và giáp đầu.

## Bằng chứng đính trong PR
- PR này: output `lune run tests/run`, CI xanh.
- Phần nối vào game: ảnh hàng hình nộm, đoạn Output các dòng xuyên và chặn ở mọi cấp, ảnh xác lính có giáp.
- Phần đồ sửa giáp: output `RepairKit.spec.luau`; ảnh Studio báo ngắn sau khi sửa và đồ sửa còn điểm trong balo.
- Phần HUD: ảnh Studio các dấu trúng, ô vũ khí, bảng cấp đạn và báo ngắn đặt cạnh khung tương ứng của bản vẽ GĐ1.6 (cùng góc), ảnh tiếng Anh; output test `HitMark.spec.luau`, `AmmoSwitch.spec.luau`.

## Giả thuyết cần thử
- Ba trường hợp đạn gặp giáp có dễ hiểu ngay từ dấu trúng không.
- Giáp cấp cao có làm người cầm đạn cấp thấp thấy bất lợi rõ mà vẫn thắng được khi bắn giỏi không (D-019).
- Đồ sửa giáp trong trận có đáng mang theo không.

## Tiêu chí đạt
- [ ] Test Lune xanh cho ba trường hợp ở mọi cặp cấp 1 đến 7, mòn, sửa
- [ ] Giáp các cấp gặp đạn đúng ba trường hợp; giáp hết độ bền thì hết tác dụng
- [ ] Đạn bị chặn và đạn xuyên có dấu trúng khác nhau (theo bản vẽ GĐ1.6)
- [ ] Đổi cấp đạn được; thay đạn nạp đúng cấp đang chọn; không mất, không nhân đôi viên nào
- [ ] Đồ sửa giáp sửa được trong trận, đúng luật hồi và mất độ bền tối đa
- [ ] Lính mặc giáp, bắn đạn có cấp; xác lính có món giáp đã mòn
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Điều chưa biết
- Mọi số ở mục "Sẽ làm" 2, 3, 6 là số tạm, chưa chơi thử lần nào.
- Mòn tính theo sát thương gốc của viên nhân hệ số theo cấp đạn, để mỗi viên chì nhỏ của súng săn làm mòn ít. Thiết kế chỉ nói "cấp càng cao càng mòn nhiều"; nếu Tuán muốn mỗi viên mòn như nhau bất kể súng thì đổi trong `Armor.wear`.
- Hai luật thiết kế chưa nói, hỏi Tuán (mục dưới). Trong lúc chờ, làm theo phương án đề xuất.

## Câu hỏi cho Tuán
1. Đồ sửa giáp sửa được nhiều hơn chỗ giáp cần (ví dụ giáp thiếu 10 độ bền, đồ sửa sửa được 30): phần thừa mất luôn, hay đồ sửa còn lại 20 điểm để dùng lần sau? Đề xuất: còn lại để dùng tiếp, vì D-019 ghi "hồi 1 đổi 1" và đã phạt sửa sớm bằng độ bền tối đa. **Tuán chọn (19/12): còn lại để dùng tiếp.**
2. Đổi cấp đạn rồi thay đạn khi băng còn đạn cấp khác: đạn cũ về balo; nếu balo hết chỗ thì không cho thay và báo balo đầy, hay phần không còn chỗ rơi xuống thành rương đồ rơi? **Tuán chọn (19/12): phần thừa rơi thành rương đồ rơi.**

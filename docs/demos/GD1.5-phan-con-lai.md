# Phiếu demo GĐ1.5: Lăn né, vật nấp, đèn, đồ hiện trên người

- **Mã task:** GĐ1.5
- **Người làm:** Claude (luồng "GĐ1 trạng thái xấu và phần còn lại")
- **Nhánh:** `claude/gd1-phan-con-lai` (đợt 1: phiếu và logic thuần). Đợt 2 và đợt 4 làm trên nhánh mới từ main.
- **Hợp đồng dùng:** GĐ1.0 bản 4 (PR 47, chờ merge): dữ liệu đèn trong `ItemGroups/Lights`, điểm gắn trong `Contracts/Assets`, thuộc tính `Held`, `LightOn`, `StatusNoRoll`, Remote `ToggleLight`, `WeaponService.hold`/`held`/`onHeldChanged`.
- **Brief:** không có
- **Bản thiết kế đã duyệt:** chỉ báo thời gian chờ lăn né và chỉ báo đèn nằm trong bản vẽ HUD (bản 3 của phiếu GĐ1.6), chưa duyệt; chưa duyệt thì chưa dựng hai chỉ báo này. Đồ trên người: khối xám (ngoại lệ map xám), rồi model có sẵn trong `assets/models/Model Game` (Tuán cho dùng ngày 19/12). Đèn pin và mũ có đèn chưa có model: khối xám.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD1-vat-pham-chien-dau.md` (Tuán "Xác nhận" 19/12).

## Mục tiêu
Người chơi thấy lúc nào lăn lại được; vật nấp chặn đạn mà vẫn cho nhìn và bắn qua; ban đêm có đèn pin cầm tay và mũ có đèn, đèn hao độ bền và làm lộ vị trí; nhìn một nhân vật là thấy giáp, vật đội đầu, balo to hay nhỏ và khẩu súng sau lưng.

## Nguồn
[Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo) mục 1 (lăn né), mục 2 và 3 (vật nấp), mục 5 và 13 (đồ trên người), mục 9 "Nguồn sáng", mục 11 phần 2 (độ bền); D-006, D-007, D-014, D-019, D-020, D-024, D-026, D-032, D-057, D-068, D-083. Phiếu giai đoạn GĐ1. Tệp chia việc GĐ1, mục 3.

## Luật của thiết kế (giữ nguyên)
- Lăn né tốn thể lực và có thời gian chờ giữa hai lần, ở cả PvE và PvP; thời gian chờ là thông số tạm (D-007, D-024, D-032). Gãy xương thì không lăn (GĐ1.4).
- Vật nấp khác vật cản: thấp cỡ nửa người hoặc che một bên, vẫn cho nhìn và bắn được. Viên trúng vật nấp bị chặn, viên đi qua chỗ hở thì trúng (D-006, D-007).
- Đèn pin cầm như một món đồ bình thường; lúc cầm đèn không dùng được súng. Đèn pin không có ô riêng: nằm trong balo, lấy ra cầm như các món dùng được khác (D-057, D-083). Mũ có đèn là mũ đặc biệt ở ô đội đầu, không đội cùng giáp đầu (D-014). Đèn gắn súng đi cùng phụ kiện súng, làm sau (D-020, D-057).
- Đèn và mũ đặc biệt có độ bền (D-020). Bật đèn thì phát sáng và làm lộ vị trí (D-014). PvP luôn là ban ngày.
- Trên nhân vật hiện giáp, mũ hoặc giáp đầu, balo (nhìn là biết to hay nhỏ) và khẩu súng thứ hai đeo sau lưng; vũ khí cận chiến không hiện khi không cầm (D-026). Mỗi cấp giáp trông khác nhau (D-019).

## Cách hiểu của Claude (thiết kế chưa nói; làm theo cách này trừ khi Tuán nói khác)
1. Thời gian chờ lăn né hiện trên HUD theo bản vẽ. Tính từ lúc bắt đầu lăn: lăn 0,4 giây rồi chờ thêm 0,6 giây (số đang có từ A2).
2. Vật nấp không đẩy camera lại gần. Kẻ địch thấy phần người nhô lên khỏi vật nấp, như người chơi thấy kẻ địch nhô lên (đã có từ A1).
3. Lấy đèn pin ra: gán đèn vào ô dùng nhanh, bấm phím ô đó để cầm (thuộc tính `Held = "light"`); bấm lại hoặc rút súng để cất, rút súng có thời gian rút như đổi súng. Đang cầm đèn pin thì phím đèn bật tắt đèn pin; không cầm thì phím đèn bật tắt mũ có đèn.
4. Đèn chỉ hao khi bật. Hết độ bền thì tự tắt, không bật lại được, món vẫn nằm trong túi (thiết kế chưa có cách sửa đèn).
5. Lộ vị trí: người khác thấy chùm sáng thật trong thế giới; lính thấy người bật đèn từ xa hơn, trời càng tối càng xa.
6. Cầm dao, đèn pin hay tay không thì cả hai súng đeo sau lưng. Mỗi ô súng có chỗ riêng sau lưng (ô 1 chéo sang một bên, ô 2 chéo ngược lại), để khẩu không nhảy chỗ khi đổi súng; đeo balo thì súng đẩy ra sau balo. Đèn pin đang cầm hiện trong tay.
7. Khối đồ trên người không chặn đạn, để đạn vẫn trúng đúng vùng đầu hay thân của nhân vật (luồng giáp tính vùng trúng).

## Sẽ làm
**Đợt 1 (PR này, không cần hợp đồng GĐ1.0):**
1. `Util/Stamina.luau`: `rollReadyIn`, `rollReadyFraction` cho thời gian chờ lăn né.
2. `Util/Light.luau`: bật được khi còn độ bền, hao độ bền khi bật theo mức hao của từng món đèn, phần độ bền còn lại, tầm nhìn khi bật đèn theo tầm chùm của món đèn, tầm kẻ địch thấy người bật đèn theo độ tối.
3. `Util/GearVisual.luau`: món nào hiện ở chỗ nào trên người theo ô trang bị và thuộc tính `Held`; vị trí súng sau lưng (đẩy ra sau theo độ dày balo); cỡ khối balo theo sức mang.
4. `Config/Light.luau`, `Config/GearVisual.luau`: số tạm ở bảng dưới.
5. Test: thêm 1 test vào `tests/Stamina.spec.luau`, `tests/Light.spec.luau` (6 test), `tests/GearVisual.spec.luau` (7 test).

**Đợt 2 (sau khi hợp đồng GĐ1.0 vào main):**
6. Lăn né: `MovementController` dùng `rollReadyIn` và không lăn khi nhân vật có `StatusNoRoll` (gãy xương); chỉ báo theo bản vẽ khi được duyệt.
7. Vật nấp: `MapService` gắn tag `Cover` cho các khối vật nấp; `CameraController` không để vật nấp đẩy camera. Nhờ luồng giáp cho lính nhìn cả đầu mục tiêu (như `VisionController`), vì `EnemyService` là file của luồng đó.
8. Đồ trên người: `GearVisualService` (server) tạo `BackWeapon1Attachment`, `BackWeapon2Attachment` trong `UpperTorso` theo `Config/GearVisual`, rồi gắn món theo `GearVisual.plan`: giáp vào `BodyFrontAttachment`, vật đội đầu vào `HatAttachment`, balo vào `BodyBackAttachment`, súng không cầm vào hai điểm sau lưng. Model lấy qua module `Models` của luồng model (chưa có model thì khối xám đúng cỡ, đúng tên điểm). Dựng lại khi trang bị đổi hoặc `WeaponService.onHeldChanged`. Khối không va chạm, `CanQuery = false` để không chặn đạn và không đổi vùng trúng; làm cho cả người chơi và lính.

**Đợt 4:**
9. Đèn: `LightService` (server) gắn chùm sáng thật (tầm, độ sáng, góc lấy từ `light` của món đèn) vào đèn pin trong tay hoặc mũ có đèn; bật tắt qua Remote `ToggleLight` (server kiểm tần suất, kiểm còn độ bền, kiểm đang cầm đèn hay đội mũ có đèn); mỗi 0,5 giây trừ độ bền theo `light.drain`; đặt `LightOn` lên nhân vật. Độ bền đổi ngoài giao dịch nên ghi qua `DataService.saveBody` khi hết trận như đạn trong băng.
10. `VisionController`: đèn bật thì vùng nhìn rõ ban đêm dài theo chùm đèn (`Light.coneRange`). Luồng giáp dùng `Light.detectRange` trong `EnemyService`.
11. Chỉ báo đèn trên HUD theo bản vẽ.
12. Thay khối xám đồ trên người bằng model khi luồng "GĐ1 đưa model vào game" giao danh mục model.

## Thông số tạm (Tuán chỉnh khi chơi thử)
| Số | Khởi đầu | Chỗ |
|---|---|---|
| Thời gian lăn | 0,4 giây | `Config/Movement` (có từ A2) |
| Thời gian chờ sau khi lăn | 0,6 giây | `Config/Movement` (có từ A2); server kiểm 0,9 giây từ lúc bắt đầu lăn (`Config/Combat`, luồng giáp) |
| Độ bền mất khi bật đèn | 1 mỗi giây (`light.drain`) | dữ liệu `ItemGroups/Lights` |
| Độ bền đèn pin, mũ có đèn | 300 (5 phút bật), 400 (gần 7 phút bật) | dữ liệu `ItemGroups/Lights` |
| Chùm đèn pin | tầm 40 stud, rộng 45 độ, độ sáng 2 | dữ liệu `ItemGroups/Lights` |
| Chùm mũ có đèn | tầm 30 stud, rộng 60 độ, độ sáng 1,6 | dữ liệu `ItemGroups/Lights` |
| Lính thấy người bật đèn | xa gấp 2 khi tối hẳn, ban ngày không đổi | `Config/Light` |
| Điểm súng sau lưng ô 1 | lệch 0,2 stud sang phải, cao 0,1, ra sau 0,6; nghiêng 35 độ | `Config/GearVisual` |
| Điểm súng sau lưng ô 2 | lệch 0,2 stud sang trái, cao 0,1, ra sau 0,75; nghiêng -35 độ | `Config/GearVisual` |
| Khối giáp thân | 2,2 x 1,8 x 1,3 stud | `Config/GearVisual` |
| Khối vật đội đầu | 1,4 x 0,7 x 1,4 stud | `Config/GearVisual` |
| Khối súng sau lưng | 0,35 x 0,5 x 3,6 stud, nghiêng 35 độ | `Config/GearVisual` |
| Khối balo | từ 1,4 x 1,4 x 0,6 (balo nhỏ nhất, sức mang thêm 8 kg) tới 2,2 x 2,8 x 1,3 (balo lớn nhất, 30 kg) | `Config/GearVisual` |
| `drainTestMul` | 1 | chỉ để thử: đặt 30 để đèn hết nhanh |

Món đèn trong danh mục GĐ1.0: `gear_flashlight` (đèn pin, nhóm light, bậc 1, 0,3 kg) và `gear_headlamp` (mũ có đèn, ô đội đầu, bậc 2, 0,5 kg). Hai món này thuộc luồng này từ GĐ1.0, chỉnh số ở đó.

Lưu ý khi thử: vùng nhìn rõ ban đêm hiện là 30 stud (`Config/DayNight`), nên mũ có đèn (tầm 30) chưa cho nhìn xa hơn, chỉ chiếu sáng thêm. Nếu khi chơi thử thấy mũ có đèn vô ích thì tăng tầm của nó trong dữ liệu.

## Không làm trong task này
- Đèn gắn súng và mọi phụ kiện súng (D-020, D-057). Sửa đèn. Kính nhìn đêm. Nguồn sáng đặt sẵn của từng map (thiết kế map, D-014).
- Súng cầm trên tay (luồng giáp, GĐ1.3). Skin giáp và balo (GĐ8). Nút cảm ứng cho lăn và đèn (GĐ6).
- Nhảy, cúi (D-005 đã bỏ).

## File sẽ sửa
- Đợt 1: `src/Shared/Util/Stamina.luau`, `src/Shared/Util/Light.luau` (mới), `src/Shared/Util/GearVisual.luau` (mới), `src/Shared/Config/Light.luau` (mới), `src/Shared/Config/GearVisual.luau` (mới), `tests/Stamina.spec.luau`, `tests/Light.spec.luau` (mới), `tests/GearVisual.spec.luau` (mới), phiếu này, `docs/DEVLOG.md`.
- Đợt 2 và 4: `src/Server/Services/{GearVisualService,LightService}.luau` (mới), `src/Server/Services/MapService.luau` (chỉ vật nấp), `src/Client/Controllers/{MovementController,CameraController,VisionController,StatusHudController}.luau`, `src/Client/UI/StatusHud.luau`, `src/Shared/Localization/Strings.luau` (thêm khóa), `src/Shared/Data/ItemGroups/Lights.luau` (chỉ chỉnh số), `tests/`.

## Thứ tự
Logic thuần có test (đợt 1) → hợp đồng GĐ1.0 merge → lăn né, vật nấp, đồ trên người bằng khối xám (đợt 2) → đèn, chỉ báo đèn, thay model đồ trên người (đợt 4).

## Cách xem (Tuán tự làm)
Đợt 2:
1. Trên máy TJOL: `git checkout main`, `git pull`, dừng Rojo, `wally install`, bật lại hai `rojo serve` (34873 căn cứ, 34872 trận) trong `D:\Roblox\extraction-game`. Mở place trận trong Studio, Play.
2. Bấm Space hai lần liền: lần hai không lăn; khoảng 1 giây sau mới lăn lại được.
3. Đứng sau vật nấp thấp, cho lính bắn: đạn trúng vật nấp thì dừng; bước ra một bên thì bị trúng. Bắn lính đứng sau vật nấp: đạn trúng phần đầu, vai nhô lên.
4. Đi sát vật nấp, hạ camera xuống thấp: camera không bị vật nấp đẩy vào gần.
5. Mặc giáp, đội mũ, đeo balo, mang hai súng: thấy giáp, mũ, balo; khẩu không cầm ở sau lưng. Đổi súng bằng phím 1, 2: khẩu kia lên lưng. Cầm dao: cả hai súng sau lưng; cất dao thì dao không hiện. Đổi balo nhỏ và to: khối balo nhỏ to theo.

Đợt 4:
6. Chờ trời tối. Gán đèn pin vào ô dùng nhanh, bấm phím ô đó: cầm đèn, súng lên lưng, không bắn được. Bấm phím đèn: chùm sáng, vùng nhìn rõ xa hơn.
7. Đội mũ có đèn, bật đèn: vẫn bắn được.
8. Ban đêm, bật đèn rồi tắt đèn khi lại gần trại lính: bật đèn thì lính phát hiện từ xa hơn.
9. Đặt `drainTestMul = 30` trong `Config/Light`: đèn hết độ bền, tự tắt, không bật lại được, chỉ báo đèn về 0.

## Bằng chứng đính trong PR
- Đợt 1: output `lune run tests/run`, CI xanh.
- Đợt 2: ảnh nhân vật đủ đồ chụp từ sau lưng, ảnh camera sát vật nấp, ảnh lính sau vật nấp trúng đạn ở phần nhô lên.
- Đợt 4: hai ảnh ban đêm cùng góc, đèn tắt và đèn bật; Output Studio không có dòng đỏ.

## Giả thuyết cần thử
- Đèn có đáng mang vào trận dù làm lộ vị trí không?
- Nhìn lính từ xa có đoán được nó mang gì (giáp, balo, súng sau lưng) không?

## Tiêu chí đạt
- [ ] Không lăn lại được trong thời gian chờ; gãy xương thì không lăn
- [ ] Vật nấp chặn viên trúng nó, viên qua chỗ hở vẫn trúng; vật nấp không đẩy camera
- [ ] Đồ trên người đúng chỗ: giáp, vật đội đầu, balo to nhỏ theo sức mang, súng không cầm ở sau lưng, dao không hiện khi cất
- [ ] Cầm đèn pin thì không bắn được; mũ có đèn thì vẫn bắn được
- [ ] Đèn hao khi bật, hết độ bền thì tắt; bật đèn ban đêm thì lính phát hiện từ xa hơn
- [ ] Test Lune xanh
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chỉ báo không tràn chữ, không còn chữ viết cứng
- [ ] CI xanh

## Điều chưa biết
- Hợp đồng GĐ1.0 (PR 47) chưa merge. Logic thuần dùng tên logic (body, head, back, back_gun_1, back_gun_2), nối với tên điểm thật ở đợt 2.
- Bản vẽ HUD (bản 3 của GĐ1.6) chưa có.
- Lính nhìn qua vật nấp, lính thấy người bật đèn và server kiểm lăn khi gãy xương nằm trong file của luồng giáp (`EnemyService`, `CombatService`).
- Cỡ khối xám chỉ là tạm cho tới khi model thật vào (đợt 4).

# Phiếu demo GĐ1.3: Sáu nhóm súng

- **Mã task:** GĐ1.3
- **Người làm:** Claude (luồng "GĐ1 giáp, đạn và súng")
- **Nhánh:** `claude/gd1-sau-nhom-sung` (phiếu này và phép tính thuần); phần nối vào game làm sau khi hợp đồng GĐ1.0 và phần nối của GĐ1.2 vào main, nhánh `claude/gd1-sau-nhom-sung-noi-day`
- **Brief:** không có
- **Bản thiết kế đã duyệt:** ô vũ khí có chế độ bắn và lúc đang cầm súng lên: bản vẽ GĐ1.6-4a khung 7 và 9 (`docs/design/GD1/GD1.6-4a-cap-dan-pc.png`), Tuán duyệt 19/12; dựng chung với phần HUD của phiếu GĐ1.2 (mục 11) trên nhánh `claude/gd1-hud-giap-sung`. Súng trên tay: model có sẵn trong `assets/models/Model Game` (Tuán cho dùng 19/12), luồng "GĐ1 đưa model vào game" giao; tới lúc đó là khối xám.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD1-vat-pham-chien-dau.md` (Tuán xác nhận 19/12/2026). Không dừng chờ duyệt phiếu con.

## Mục tiêu
Có đủ sáu nhóm súng, mỗi nhóm một khẩu mẫu: loại đạn riêng, sát thương giảm theo cự ly, độ ồn gọi địch, thời gian cầm súng lên, chế độ bắn đổi được, đặc tính. Mỗi khẩu là một khung: chỉ số, đặc tính, model thay được về sau mà không sửa code.

## Nguồn
- [Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo): mục 3, mục 4 "Phát hiện", mục 11 phần 2 và 4, mục 13 "Âm thanh", mục 14 "Thiết bị và điều khiển"; D-007, D-008, D-020, D-022, D-051 G6, D-054.
- Code đang có: `WeaponService` (đạn bay, nạp theo loại đạn, nhịp bắn), `CombatController` (bắn, ngắm, độ lệch), `EnemyService` (nghe tiếng súng trong 80 stud cố định), `Data/Weapons` (một khẩu súng trường mẫu).
- Hợp đồng GĐ1.0 của luồng "Triển khai GĐ1": trường mới của `GunDef`, Remote `SwitchFireMode`, `WeaponState` có chế độ bắn và lúc cầm súng xong, hợp đồng model (tên điểm gắn tay cầm, đầu nòng). Nhu cầu đã gửi: `/mnt/project-files/trien-khai/GD1/GD1.2-1.3-can-trong-hop-dong.md`.
- Phiếu GĐ1.2 (giáp và đạn): đòn trúng đi qua giáp, cấp đạn, đổi cấp đạn.

## Ràng buộc (từ thiết kế, không đổi)
- Sáu nhóm: súng lục, tiểu liên, súng săn bắn chùm, súng trường tấn công, súng bắn tỉa, súng máy. Mỗi nhóm một loại đạn riêng, không dùng lẫn; loại nào cũng có các cấp.
- Súng không có cấp, không có độ bền, không có độ hiếm. Sát thương do khẩu súng quyết định.
- Chỉ số làm các khẩu khác nhau: sát thương mỗi viên, tốc độ bắn, độ lệch và độ giật, cỡ băng và thời gian thay đạn, trọng lượng, thời gian cầm súng lên. Thời gian giơ súng ngắm không phải chỉ số riêng.
- Sát thương giảm dần theo khoảng cách, mỗi nhóm có tầm hiệu quả riêng; khoảng cách không đổi việc xuyên hay chặn.
- Mỗi khẩu có độ ồn riêng; súng lớn ồn hơn và gọi địch từ xa hơn. Địch chỉ nghe tiếng súng, không nghe bước chân.
- Đang cầm món khác rồi cầm lại súng thì chờ; súng lớn lâu hơn súng lục.
- Một số khẩu đổi chế độ bắn bằng một nút; nút đổi chế độ bắn khác nút đổi cấp đạn.
- Đặc tính gồm tỉ lệ gây trạng thái xấu và đặc tính khác, ví dụ xuyên nhiều mục tiêu. Đạn bị giáp chặn không gây trạng thái xấu.
- Hai ô súng như nhau, mang hai khẩu bất kỳ. Một bộ sát thương chung PvE và PvP.
- Tên hiện trong game là tên trung tính tạm ("Súng lục mẫu"...), không dùng tên súng thật (phiếu giai đoạn).

## Sẽ làm
1. **Phép tính thuần trong `Util/CombatMath.luau`** (có trong PR này): giảm theo cự ly, đổi chế độ bắn, số viên mỗi lần bấm cò, cầm súng lên, đổi cấp đạn (thứ tự đi vòng theo cấp, dùng cho GĐ1.2), sát thương sau khi xuyên mục tiêu. Test `tests/Guns.spec.luau`.
2. **Sáu khẩu mẫu** (số nằm ở `Data/Weapons.luau`, luồng điều phối viết bản đầu trong PR 47 của GĐ1.0, luồng này giữ và chỉnh). Tất cả `TẠM (GĐ1)`, Tuán chỉnh khi chơi thử:

   | Nhóm | Sát thương mỗi viên | Phát/phút | Băng | Thay đạn (giây) | Tầm hiệu quả: đủ tới / giảm tới / còn lại | Độ ồn (stud) | Cầm lên (giây) | Chế độ bắn |
   |---|---|---|---|---|---|---|---|---|
   | Súng lục | 20 | 400 | 15 | 1,5 | 25 / 70 / 50% | 60 | 0,3 | một phát |
   | Tiểu liên | 16 | 800 | 30 | 2 | 20 / 60 / 45% | 70 | 0,45 | liên thanh, một phát |
   | Súng săn | 12 x 8 viên chì | 70 | 6 | 3,5 | 8 / 30 / 20% | 110 | 0,6 | một phát |
   | Súng trường | 25 | 600 | 30 | 2,2 | 50 / 150 / 60% | 120 | 0,6 | liên thanh, loạt 3 viên, một phát |
   | Súng bắn tỉa | 75 | 45 | 5 | 3 | 150 / 400 / 80% | 180 | 0,9 | một phát |
   | Súng máy | 24 | 700 | 100 | 5 | 50 / 160 / 60% | 150 | 1,1 | liên thanh |

   Độ lệch, độ giật, tốc độ đạn bay, tầm bay tối đa: xem `Data/Weapons.luau`. Súng săn: 8 viên chì tỏa trong nón 4 độ quanh hướng bắn.
   Để so: vùng nhìn rõ của người chơi xa 60 stud, lính nhìn 50 stud; món không ghi độ ồn thì địch nghe trong 80 stud (`Config/Enemies.hearRange`).
3. **Đặc tính mẫu** (`TẠM`): súng bắn tỉa xuyên thêm 1 mục tiêu, mỗi mục tiêu đi qua còn 60% sát thương (`Config/Combat.pierceDamageMul`); viên bị giáp chặn thì dừng lại. Tỉ lệ gây trạng thái xấu theo bảng của phiếu GĐ1.4 (luồng trạng thái xấu chốt cách tính mức chấn thương): súng lục, tiểu liên chảy máu 10%, chấn thương 20%; súng săn chảy máu 25%, gãy xương 10%, chấn thương 30%; súng trường, súng máy chảy máu 15%, chấn thương 25%; súng bắn tỉa gãy xương 20%, chấn thương 30%; dao chảy máu 40%.
4. **Giảm theo cự ly** (`WeaponService`): mỗi viên nhớ quãng đã bay; lúc trúng, sát thương gốc nhân `CombatMath.falloff` rồi mới đi qua giáp (GĐ1.2). Súng săn: mỗi viên chì là một viên riêng, tự giảm theo cự ly và tự gặp giáp.
5. **Độ ồn**: tiếng súng báo cho địch kèm độ ồn của khẩu; lính và quái nghe được khi ở trong bán kính độ ồn (thay cho 80 stud cố định của `Config/Enemies.hearRange`, giữ số đó cho món không có độ ồn).
6. **Cầm súng lên**: đổi sang ô súng từ ô khác, hay từ món đang cầm khác (dao, đèn pin của GĐ1.5), thì server ghi lúc cầm xong; trước lúc đó không bắn, không thay đạn. Máy người chơi biết lúc cầm xong qua `WeaponState` để không bắn hụt. Dao không có thời gian cầm lên.
7. **Chế độ bắn**: Remote `SwitchFireMode`; chế độ đang chọn ghi vào `Stack.fireMode` của khẩu súng (hợp đồng GĐ1.0, đi theo súng), mặc định là chế độ đầu của khẩu. Máy người chơi: một phát mỗi lần bấm, liên thanh khi giữ, loạt bắn đủ số viên mỗi lần bấm; server vẫn chỉ cho bắn theo nhịp của khẩu. Phím trên PC: B (bản vẽ GĐ1.6-4a khung 7 đã duyệt). Ô vũ khí có chip chế độ bắn (hình viên đạn và chữ), khẩu một chế độ thì không có phím B cạnh chip; vừa đổi sang súng có thanh vàng "Đang cầm súng lên" và tâm ngắm mờ (khung 9).
8. **Súng trên tay**: server gắn khối xám đơn giản vào tay phải nhân vật khi cầm súng hay dao, theo tên điểm gắn của hợp đồng model (tay cầm, đầu nòng), cỡ theo nhóm súng; luồng model giao model thì thay bằng model, không sửa code. Vệt đạn của người khác xuất phát từ đầu nòng. **Cập nhật 19/12 (sau PR 53):** món trên tay dựng bằng `Models/Spawner` theo danh mục model (model thật khi đã nạp, chưa nạp thì khối xám đúng cỡ danh mục, nạp xong tự thay); bỏ `Config/Combat.heldBlocks`. Chạy Studio 19/12 thấy súng chĩa thẳng xuống dọc cánh tay khi đứng yên vì tay buông: thêm tư thế giơ tay cầm khi đang cầm món (`HoldPoseController`, máy người chơi chạy, Roblox gửi cho người khác). Hoạt ảnh tạm là tư thế cầm đồ mặc định của Roblox cho R15 (`Config/Combat.holdPose`, `TẠM`) tới khi có hoạt ảnh riêng.
9. **Ô vũ khí** hiện chế độ bắn và lúc đang cầm súng lên theo bản vẽ GĐ1.6.
10. **Tên trung tính tạm** cho sáu khẩu và sáu loại đạn, có en và vi trong `Strings.luau` (nếu GĐ1.0 chưa thêm).

- **Cầm đèn pin trên tay** (cho luồng "GĐ1 trạng thái xấu và phần còn lại", D-083): `WeaponService.hold(player, uid)` cầm một món nhóm đèn trong túi lên tay (thuộc tính `Held` = "light", `HeldItem` = uid), cất vũ khí nên không bắn, không thay đạn, không đánh dao; gọi lại cùng uid hoặc nhấn 1, 2, 3 thì cầm lại vũ khí, súng phải chờ cầm lên như đổi ô. Đèn rời túi thì tay tự trở lại vũ khí. `WeaponService.onHeldChanged(callback)` báo mỗi khi món trên tay đổi. Ô vũ khí hiện tên và hình đèn pin, dòng "Không bắn được khi cầm đèn · [1] cầm súng" (bản vẽ GĐ1.6-3b ô 6). Luồng đèn gọi `hold` từ ô dùng nhanh và gắn model đèn. Kẻ địch thấy người đang bật đèn xa hơn khi trời tối (`Light.detectRange` của luồng đèn, tối hẳn gấp đôi, ban ngày không đổi). Ô vũ khí ghi mép trên của nó vào thuộc tính `WeaponTop` của ScreenGui `CombatHud` để chỉ báo đèn đứng ngay trên.

## Không làm trong task này
- Từng khẩu súng thật và chỉ số thật (vòng thiết kế map, D-042); khẩu rẻ và khẩu đắt trong cùng nhóm.
- Phụ kiện súng, ống ngắm, đèn gắn súng (D-020, D-057).
- Âm thanh tiếng súng, tiếng xa gần, dấu chỉ hướng tiếng súng trong PvP (D-026; để sau).
- Nạp từng viên cho súng săn; súng săn thay cả băng như súng khác.
- Nút cảm ứng thật cho đổi chế độ bắn (GĐ6).
- Súng thứ hai đeo sau lưng (GĐ1.5, luồng trạng thái và phần còn lại).
- Lính dùng nhiều nhóm súng: lính giữ súng trường mẫu, loại súng của từng kiểu lính làm ở vòng thiết kế map.

## File sẽ sửa
- PR này: `src/Shared/Util/CombatMath.luau`, `tests/Guns.spec.luau` (mới), `docs/demos/GD1.3-sau-nhom-sung.md` (mới).
- Phần nối vào game: `src/Server/Services/{WeaponService,EnemyService}.luau`, một tệp mới `src/Server/Services/HeldVisualService.luau` (khối xám trên tay), `src/Client/Controllers/CombatController.luau`, `src/Client/UI/{CombatHud,Tracers}.luau`, `src/Shared/Config/{Combat,Enemies}.luau`, `src/Shared/Util/EnemySense.luau`, `src/Shared/Localization/Strings.luau` (chỉ thêm khóa), số súng và đạn trong `src/Shared/Data/` (theo ngoại lệ vùng sở hữu của PR GĐ1.0), `tests/`.

## Thứ tự
1. Phép tính thuần và test (PR này, không phụ thuộc GĐ1.0).
2. Chờ GĐ1.0 và phần nối của GĐ1.2. Rồi: giảm theo cự ly và súng săn nhiều viên chì; độ ồn nối vào việc địch nghe; cầm súng lên; chế độ bắn; đặc tính xuyên; số sáu khẩu.
3. Khối xám trên tay theo tên điểm gắn.
4. Ô vũ khí theo bản vẽ GĐ1.6 sau khi Tuán duyệt.
5. Thay khối xám bằng model khi luồng model giao.

## Cách xem (Tuán tự làm)
PR này chỉ có logic:
1. `git checkout claude/gd1-sau-nhom-sung`, chạy `lune run tests/run`: thấy nhóm `Guns.spec.luau` đạt hết.

Cuối đợt 2 (sau khi phần nối vào game merge), trên máy TJOL theo mục "Cách xem" của phiếu giai đoạn:
1. Mở place trận trong Studio, Play. Lấy sáu khẩu mẫu và đạn từ rương thử (luồng điều phối đặt cùng danh mục GĐ1.0).
2. Cầm từng khẩu bắn hình nộm ở gần rồi ở xa: Output ghi sát thương mỗi viên, ở xa thấp hơn ở gần (súng săn giảm nhanh nhất, súng tỉa giảm ít nhất).
3. Đổi từ dao sang súng máy rồi bấm bắn ngay: súng chưa bắn cho tới khi cầm lên xong (lâu hơn hẳn súng lục).
4. Cầm súng trường, bấm nút đổi chế độ bắn: giữ chuột bắn liên thanh, đổi sang một phát thì giữ chuột chỉ ra một viên.
5. Đứng xa trại lính, bắn súng lục rồi bắn súng tỉa: súng lục không làm lính chú ý, súng tỉa làm lính kéo tới.
6. Thử một khẩu đúng loại đạn: súng lục không nạp được đạn súng trường.

## Bằng chứng đính trong PR
- PR này: output `lune run tests/run`, CI xanh.
- Phần nối vào game: đoạn Output sát thương gần và xa của sáu khẩu, ảnh khối xám (sau là model) trên tay nhân vật, ảnh ô vũ khí đặt cạnh bản vẽ GĐ1.6 cùng góc.

## Giả thuyết cần thử
- Mỗi nhóm súng có hợp một cự ly rõ ràng không (súng săn gần, súng tỉa xa).
- Thời gian cầm súng lên có làm việc đổi súng có cân nhắc hơn mà không khó chịu không (D-022: "chơi sẽ cảm giác tốt hơn").
- Độ ồn có làm người chơi chọn súng nhỏ khi muốn lén không.

## Tiêu chí đạt
- [ ] Test Lune xanh cho giảm theo cự ly, chế độ bắn, cầm súng lên, đổi cấp đạn, xuyên mục tiêu
- [ ] Sáu khẩu đúng loại đạn, không nạp lẫn
- [ ] Sát thương giảm theo cự ly đúng tầm của từng nhóm; giáp vẫn xuyên hay chặn như ở gần
- [ ] Súng to cầm lên lâu hơn súng lục; chưa cầm xong thì không bắn
- [ ] Đổi chế độ bắn được ở khẩu có nhiều chế độ
- [ ] Súng ồn gọi địch từ xa hơn súng nhỏ
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Điều chưa biết
- Mọi số ở mục "Sẽ làm" 2 và 3 là số tạm, chưa chơi thử lần nào.
- Loạt bắn ("burst"): thiết kế không nói khẩu nào có; danh mục GĐ1.0 cho khẩu súng trường mẫu loạt 3 viên để thử khung. Khẩu nào có thật là nội dung của vòng thiết kế map.
- Đổi từ súng này sang súng kia cũng tính là "cầm món khác rồi cầm lại súng", nên cũng phải chờ cầm lên. Đây là cách đọc của luồng này.
- Khối xám trên tay nhìn được tới đâu còn tùy hợp đồng model GĐ1.0 (tên điểm gắn, cỡ).

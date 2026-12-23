# Phiếu demo GĐ3.5 và GĐ3.6: Gục, cứu và đồng đội

- **Mã task:** GĐ3.5 (gục và cứu), GĐ3.6 (thông tin đồng đội, xem theo đồng đội)
- **Người làm:** Claude (luồng "GĐ3 gục, cứu và đồng đội")
- **Nhánh:** mỗi PR một nhánh `claude/...`, base `main`
- **Phiếu giai đoạn:** GĐ3 Tổ chức trận PvE (Tuán chốt bản yêu cầu 23/12/2026; mục "Luật Tuán đặt cho GĐ3" thắng mọi chỗ khác)
- **Bản thiết kế đã duyệt:** `docs/design/GD3/` bảng 3 (HUD đồng đội), 4 (gục và cứu), 5 (xem đồng đội); phiếu `docs/demos/GD3.1-ban-ve-ui.md`. Bỏ dòng "Bò chậm được" (`down.crawl`); nút bỏ cuộc do luồng điều phối vẽ thêm vào bảng 4.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn (Tuán duyệt một lần cho cả GĐ3, phiếu con không dừng chờ)

## Mục tiêu
Đi tổ đội, một người hết máu thì gục và người kia cứu được; người chết hoặc rút trước xem được đồng đội. Đi một mình không khác GĐ2.

## Sẽ làm
Ba bước, mỗi bước một PR nhỏ:

1. **Logic thuần và test Lune** (`Util/Downed`, `Util/Watch`, `Config/Downed`), không đụng service nào:
   - Hết máu khi còn ít nhất 1 đồng đội đứng và mới gục 0 hoặc 1 lần: gục. Lần hết máu thứ 3, hoặc không còn đồng đội đứng (đi một mình, đồng đội gục, chết, rút): chết ngay.
   - Người gục: không bắn, không dùng đồ, không rút, địch bỏ qua, không mất máu thêm (chảy máu tạm dừng).
   - Còn cứu được 90 giây; đồng hồ dừng khi đang được cứu, dừng cứu thì chạy tiếp từ chỗ đó.
   - Người gục chết khi: hết 90 giây; đồng đội cuối cùng gục, chết hoặc rút; thoát game; giữ phím bỏ cuộc 2 giây liên tục (TẠM).
   - Cứu: giữ 7 giây, người cứu lệch khỏi chỗ đứng không quá 1 stud (TẠM) và cách người gục không quá 5 stud (TẠM); thả, nhích hay ra xa thì lần sau cứu lại từ đầu. Bị bắn vẫn cứu. Cứu dậy còn 25% máu tối đa, trạng thái xấu giữ nguyên, không có giây bảo vệ.
   - Xem đồng đội: người đã chết hoặc đã rút được chọn xem đồng đội còn trong trận (đứng hoặc gục); người đang xem ra khỏi trận thì sang người kế, hết người thì thôi xem.
2. **Nối vào server** (sau khi gói lỗi nhỏ GĐ2 vào main và hợp đồng GĐ3.0 có tên chính thức): `RaidService` giữ tổ đội của trận và áp sự kiện; máu chạm 0 thì giữ ở 1 máu thay vì để Humanoid chết; `CombatService` và `EnemyService` bỏ qua người gục; khóa bắn, dùng đồ, rút; giữ F để cứu (Remote của hợp đồng GĐ3.0, server kiểm khoảng cách và đứng yên mỗi 0,1 giây); tư thế nằm.
3. **UI theo bản vẽ bảng 3, 4, 5**: thẻ đồng đội, thẻ tên và thanh máu trên đầu, chấm xanh trên bản đồ nhỏ và bản đồ lớn, màn gục, bảng cứu, dấu gục có hướng và khoảng cách, bảng "Xem" hay "Về căn cứ", thanh đang xem. Khóa chuỗi tiền tố `down.`, `mate.`, `watch.`.

## Không làm trong task này
- Lập tổ đội, lời mời, bảng điều khiển, điều kiện vào trận (luồng "GĐ3 tổ đội và bảng điều khiển").
- Tổ đội 3 người (logic viết chung cho N người nhưng chỉ thử 2 người).
- Phím đánh dấu (GĐ6), PvP (GĐ7).
- Bò khi gục (Tuán bỏ).

## File sẽ sửa
- Bước 1: `src/Shared/Config/Downed.luau`, `src/Shared/Util/Downed.luau`, `src/Shared/Util/Watch.luau`, `tests/Downed.spec.luau`, `tests/Watch.spec.luau`, phiếu này.
- Bước 2: `RaidService`, `CombatService`, `EnemyService` (phần chọn mục tiêu), một service mới cho gục và cứu.
- Bước 3a (bảng 4, 5): `DownController` (danh sách đồng đội, giữ F cứu, giữ X bỏ cuộc, dấu đồng đội gục ở mép màn), `UI/DownHud` (khung gục, thanh đếm, khung đang được cứu, dòng giữ để cứu, khung đang cứu, viền đỏ), `UI/DownState` (dùng chung với cụm cảm ứng), `Util/EdgeMark` (dấu mép màn, có test), `TouchController` (đang gục: ẩn nút đánh, nút đỏ ✕ giữ để bỏ cuộc; gần đồng đội gục: nút tương tác giữ để cứu), `WatchController`, `UI/WatchScreen` (bảng chọn xem đồng đội hay về căn cứ, màn đang xem), `CameraController.watch`, `RaidController` (hỏi xem trước khi hiện tổng kết), 23 khóa chuỗi `down.*`, `mate.*`, `watch.*`.
- Bước 3b (bảng 3): `MateController`, `UI/MateCards` (thẻ đồng đội: sống, gục đếm giây, chết, đã rút; PC góc trên trái và báo ngắn xuống dưới thẻ, điện thoại cạnh nút balo), `UI/MateTag` (tên xanh lam và máu trên đầu, vật cản che thì ẩn), `UI/MateRoster`, chấm xanh lam trên `UI/Minimap` (bám mép vòng) và `UI/MapScreen` (thêm dòng chú thích "Đồng đội"), `Util/MateView` (có test).
- Bước 3: `MinimapController`, `UI/{RaidHud,Minimap,MapScreen,SummaryScreen}`, controller và màn UI mới, `Localization/Strings.luau` (chỉ thêm khóa).

## Cách xem (Tuán tự làm, một lần ở cuối GĐ3)
1. `git checkout main`, `lune run tests/run`: thấy `Downed.spec.luau` và `Watch.spec.luau` đều đạt.
2. Hai tài khoản vào game Dev, lập tổ đội, vào trận.
3. Một người để hết máu: thấy màn gục, đếm 90 giây, địch thôi bắn người gục. Người kia đứng sát, giữ F 7 giây: người gục đứng dậy với 25 máu.
4. Làm lại, không cứu: hết 90 giây thì chết. Làm lại, người gục giữ phím bỏ cuộc 2 giây: chết.
5. Gục lần thứ ba: chết ngay. Cả hai cùng hết máu: cả hai chết.
6. Một người rút trước: bảng "Xem {tên}" hay "Về căn cứ"; xem được, rời được.

## Bằng chứng đính trong PR
Output `lune run tests/run`; từ bước 2: Output Studio và ảnh hai phía (người gục, người cứu).

## Giả thuyết cần thử
- 90 giây và 7 giây có đủ căng mà vẫn cứu kịp không.
- Dậy với 25% máu gần trại lính có bị gục lại ngay không (Tuán chọn giữ).

## Tiêu chí đạt
- [ ] Gục, cứu, địch bỏ qua người gục, bỏ cuộc, hết 90 giây, hết máu lần thứ ba, cả hai cùng gục, thoát game khi gục: đúng luật, đồ khớp nhật ký giao dịch
- [ ] Người chết hoặc rút trước xem được đồng đội, rời được
- [ ] Đi một mình không khác GĐ2
- [ ] Test Lune xanh cho gục, cứu, xem đồng đội; CI xanh
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng

## Điểm Claude tự quyết (ghi ở `GD3-can-quyet-dinh.md` của thư mục dự án)
- "Đồng đội gục, chết hoặc rút thì người gục chết" viết thành "không còn đồng đội nào đứng", để tổ đội 3 người dùng lại.
- Khoảng cách cứu 5 stud, lệch tối đa 1 stud khi cứu, giữ bỏ cuộc 2 giây: TẠM trong `Config/Downed`.
- Một người chỉ cứu một người một lúc; một người gục chỉ có một người cứu.
- Người gục bỏ cuộc được cả khi đang được cứu.
- Người gục giữ 1 máu (Humanoid không chết) cho tới khi được cứu hay chết hẳn.
- Người gục chỉ chờ hoặc giữ bỏ cuộc (Tuán chốt 23/12, sửa G9): không mở balo, không xếp, vứt, lấy, cất đồ, không dùng, không mặc, không cầm món khác, không mở rương, không bật đèn. Đang mở balo mà gục thì màn tự đóng.
- Trận PvE: người chơi không gây sát thương cho nhau (cả server trận là một tổ đội).
- Tư thế nằm tạm: nằm ngửa tại chỗ (PlatformStand), tới khi có hoạt ảnh nằm.
- Người gục không hồi máu bằng đồ (chỉ dậy khi được cứu).
- Gục là một trạng thái riêng, không phải bị địch "thôi đánh" (Tuán làm rõ 23/12): người bị hạ coi như đã chết. Địch xử người gục như người vừa bị giết (không còn là mục tiêu, về chỗ, thấy người khác thì đánh người đó); người gục không nhận sát thương và không làm gì ngoài chờ hoặc giữ bỏ cuộc. Khác chết thật ở một điểm: còn đồng đội đứng và chưa quá 2 lần gục trong trận thì đồng đội cứu dậy được trong 90 giây. Đi một mình, đồng đội đều gục hay đã ra khỏi trận, hoặc hết máu lần thứ ba, thì là chết thật.

## Tiến độ
- Bước 1: PR 145.
- Bước 2: `DownService` mới; `CombatService` (hỏi DownService trước đòn chí mạng, người gục không nhận sát thương, `drain` cho đói khát, `isTargetable`), `EnemyService` (bỏ qua người gục), `RaidService` (người gục không rút; báo DownService khi vào trận, rút, chết, thoát), `SurvivalService` (đói khát qua `drain`), `Util/CombatMath` (đồng đội không bắn trúng nhau), `Util/Net` (cổng chặn Remote khi gục), `MovementController` (người gục đứng yên).
- Sửa lỗi sau lượt Studio chung 23/12 (main 5d704e6): P2 đồng đội rút khi cả tổ đội còn đứng thì thẻ không thành "Đã rút" (nguyên nhân gốc: `Downed.extracted` không có sự kiện nên `DownService.apply` thoát trước khi gửi `MateList`; giờ vẫn gửi); P2 nút bỏ cuộc trên điện thoại hiện ô vuông và gần như trong suốt (ký tự ✕ không có trong font, nền mờ như nút khác; giờ nền đỏ đặc, ✕ vẽ bằng hai vạch); P3 tên mặc định của Roblox chồng dưới tên đồng đội (tắt ở máy mình); P3 dấu mép màn đè thanh đồ khi đồng đội sau lưng (dấu không vào 25% đáy màn, `Config/Downed.markBottom` TẠM); P3 màn gục gần như đỏ hết (viền đỏ thành bốn dải dày cố định); P3 điện thoại nhãn "Đang gục" đè thanh vũ khí (nhãn lên cột trên, dưới bảng gục).

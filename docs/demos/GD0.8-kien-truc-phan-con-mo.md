# Phiếu demo GĐ0.8: làm nốt 5 phần còn mở sau đợt tái cấu trúc

- **Mã task:** GĐ0.8
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-5w3rsp` (nhánh duy nhất phiên này được đẩy lên, như GĐ0.7)
- **Brief:** mục "Phần còn mở sau 8 đợt" của [phiếu GĐ0.7](GD0.7-kien-truc-4-lop.md); luật ở [`docs/kien-truc.md`](../kien-truc.md) (D-218)
- **Bản thiết kế đã duyệt:** không có UI hay model mới
- **Trạng thái:** Đã duyệt (Tuán chọn "Duyệt, quá tốc độ chỉ ghi lại" trên thẻ lúc 20:00 ngày 02/01/2027; D-219)

Tuán chọn "Làm hết cả 5 phần" trên thẻ lúc 19:50 ngày 02/01/2027. Phiếu này ghi từng phần sẽ đổi gì để Tuán duyệt trước khi sửa code. Năm phần trong phiếu GĐ0.7 ứng với các mục dưới đây: phần 1 là A và B, phần 2 là C, phần 3 là D, phần 4 là E, phần 5 là F.

## Mục tiêu

Xong việc này thì bốn dòng "một phần" và "chưa có" còn lại trong `docs/kien-truc.md` thành "có": trạng thái xấu và thuốc chỉ được ghi ở một cửa, mọi chỉ số cộng dồn của nhân vật tính bằng một công thức, bốn máy trạng thái còn lại có bảng mũi tên, server tự soát tốc độ chạy và thể lực, `WeaponService` thôi chứa code riêng của bãi tập.

**Người chơi không thấy gì khác**, trừ phần C (soát tốc độ) chỉ tác động lên máy đã bị sửa.

## Hiện trạng đo được (02/01/2027, `main` `dd5727ff`)

| Phần | Đang thế nào |
|---|---|
| A. Trạng thái xấu và thuốc | Ba nơi giữ và tự ghi: `StatusService` (trận, 7 chỗ ghi), `StatusBaseService` (căn cứ, 4 chỗ ghi), `ConsumableBuffService` (thuốc tăng lực, hồi máu dần; 9 chỗ ghi). Bốn service khác gọi vào ba nơi đó: `ThrowableService` (choáng), `ItemUseService` (thuốc), `MedicalService` (chữa ở NPC), `PlaceService`. Luật miễn nhiễm (thuốc giảm đau chặn "đau", thuốc cầm máu chặn "chảy máu") nằm lẫn trong `StatusService.inflict`. |
| B. Chỉ số cộng dồn | Chỉ tốc độ đi và hệ số tốn thể lực dùng `Modifiers` (`Core/MoveStats`). Còn tự nhân riêng: độ tản (`CombatController`, `WeaponService.enemyFire`), thời gian thay đạn (`WeaponService`, `GunAnimController`), trần và tốc độ hồi thể lực (`Stamina.buffed` ở 2 nơi), sức mang (`MovementController`), giá thể lực của cú lăn (`CombatService`). Độ giật hiện không có hệ số nào theo nhân vật, chỉ theo khẩu và phụ kiện (`GunStats.fit`). |
| C. Máy trạng thái | Bàn trao đổi suy ra giai đoạn từ `ready` và `countdownEnds`. Hàng chờ PvP suy ra từ việc tổ đội có trong bảng hay không. Trận PvP là một mốc giờ `pvpEndsAt` trong `RaidService`. Phòng riêng là bảng "ai đang đứng trong phòng ai". Không nơi nào có bảng mũi tên, không nơi nào phát `StateChanged`. |
| D. Tốc độ chạy và thể lực | Máy người chơi tự đặt `Humanoid.WalkSpeed` và tự trừ thể lực khi chạy nhanh. Server chỉ soát thể lực của cú lăn (`RollGuard`, phiếu GĐ3.11 đã ghi phần chạy nhanh để sau). Máy bị sửa chạy nhanh mãi được. |
| E. Bãi tập trong `WeaponService` | `WeaponService` (lõi) tự giữ băng đạn tập (`state.practice`), tự đọc thuộc tính `InShootingRange` và tự xử lý đạn trúng bia (tag `RangeTarget`). `RangeService` (hệ thống) chỉ đặt thuộc tính. |
| Máy kiểm hồ sơ | Không thấy được chỗ ghi qua bảng con đã lấy ra biến khác (`local racks = data.racks; racks[uid] = ...`). |

## Sẽ làm

Một PR, sáu commit theo thứ tự dưới đây, mỗi commit qua đủ lệnh kiểm. Chạy thử trong Studio một lần ở cuối.

### A. Một cửa cho trạng thái xấu và thuốc

1. Service lõi mới `Server/Core/EffectService` giữ toàn bộ trạng thái xấu, thuốc tăng lực và hồi máu dần của người chơi và của địch, cho cả hai place. Nó có một đường ống `Pipeline` với các lệnh: gây trạng thái, chữa, gắn thuốc tăng lực, thêm hồi máu dần, xóa hết, nhịp thời gian.
2. Luật miễn nhiễm và luật "còn sống, đang trong trận mới bị dính" thành bước kiểm của đường ống. Luật leo mức, luật chồng, thời hạn giữ nguyên ở `Shared/Core/Status`, `ConsumableBuffs`, `HealOverTime` (không đổi một dòng luật nào).
3. `StatusService`, `StatusBaseService`, `ConsumableBuffService` thôi giữ trạng thái: phần còn lại của chúng (bốc thăm khi trúng đòn, ghi về hồ sơ lúc rút, đồ y tế) gửi lệnh vào cửa. Bốn service đang gọi ba nơi đó chuyển sang gọi cửa.
4. Máy kiểm thêm mục thứ 9: tệp gọi hàm ghi của `Status`, `ConsumableBuffs`, `HealOverTime` mà không phải cửa. Phải bằng 0.
5. Bản tin `StatusChanged`, `BuffChanged` giữ nguyên tên và dữ liệu, do cửa phát.

**Đã làm (02/01/2027).** Cửa là `Shared/Core/Effects` (luật thuần, test Lune) và `Server/Core/EffectService` (bọc cho server). Ba service cũ không còn giữ trạng thái; bốn service gọi vào chúng nay gọi cửa. Máy kiểm mới chạy trên code trước phần này bắt đúng 3 tệp (`StatusService`, `StatusBaseService`, `ConsumableBuffService`), nay 0. Thêm 14 bài test (13 cho cửa, 1 cho máy kiểm). Ba điểm khác phiếu hoặc khác trước, đều không đổi luật:
- Thời gian trôi (chảy máu, choáng đếm lùi, bể hồi máu, ống hết giờ) không đi qua đường ống như một lệnh mà do chính cửa chạy, để bus không nhận một bản tin mỗi nửa giây cho mỗi nhân vật.
- Miễn nhiễm của ống giảm đau và ống cầm máu trước đọc thuộc tính trên nhân vật (cập nhật theo nhịp), nay đọc thẳng thuốc đang có. Ống hết giờ thì hết miễn nhiễm đúng lúc, không trễ tới một nhịp như trước.
- `StatusChanged` và `BuffChanged` có thêm trường `subject`, và `StatusChanged` nay phát cho cả địch và ở cả căn cứ. Chưa nơi nào nghe hai bản tin này.

### B. Chỉ số cộng dồn tính bằng một công thức

1. Module thuần mới `Shared/Core/CharStats`: độ tản, thời gian thay đạn, thông số thể lực, sức mang, giá thể lực của cú lăn. Mỗi chỉ số gom các hệ số đang có thành ba phần rồi gọi `Modifiers.compute`, như `MoveStats` đang làm.
2. Sáu nơi tự nhân ở bảng trên chuyển sang gọi `CharStats`. Client và server cùng gọi một hàm nên không lệch nhau được.
3. Test so từng chỉ số với chuỗi phép nhân cũ trên mọi tổ hợp hệ số, độ lệch phải bằng 0 (cách đã làm với `MoveStats` ở đợt 3).
4. `GunStats.fit` (phụ kiện lên súng) giữ nguyên: nó có công thức riêng đã chỉnh số cho 20 khẩu, đổi sang khung chung không làm code chắc hơn.

**Đã làm (02/01/2027).** `Shared/Core/CharStats` có `spread`, `reloadSeconds` (và `reloadBase` tính ngược cho phần hình), `capacity`, `stamina`, `rollCost`, `mul` (đọc một thuộc tính hệ số). Các nơi đã chuyển: `CombatController` (độ tản), `WeaponService` (độ tản của lính, ba chỗ nhân thời gian thay đạn), `GunAnimController`, `MovementController` (sức mang, thông số thể lực), `CombatService` (thông số thể lực và giá cú lăn). `Stamina.buffed` thay bằng `CharStats.stamina`. Thêm 5 bài test so với phép nhân cũ: độ tản 180 tổ hợp, thay đạn, sức mang, thông số thể lực đều **lệch 0**. Riêng giá thể lực của cú lăn ở server: 4 trên 36 tổ hợp lệch 3,6 × 10⁻¹⁵ (chữ số cuối của số thực), vì công thức chung nhân các hệ số với nhau trước rồi mới nhân vào giá gốc; 32 tổ hợp còn lại lệch 0. Mức lệch này không làm đổi kết quả lăn được hay không.

### C. Bốn máy trạng thái còn lại

| Máy | Trạng thái | Bảng đặt ở | Nơi đổi |
|---|---|---|---|
| Bàn trao đổi | `editing`, `countdown`, `done`, `closed` | `Systems/Trade.phases` | `TradeService` |
| Hàng chờ PvP của một tổ đội | `idle`, `queued`, `launching` | `Systems/PvpQueue.phases` | `PvpQueueService` |
| Trận PvP | `running`, `ended` | `Core/States.pvp` | `RaidService` |
| Chỗ đứng ở căn cứ | `hall`, `room` (kèm chủ phòng) | `Systems/RoomSession.places` | `RoomService` |

Mũi tên lấy đúng theo cách game đang chạy, không thêm không bớt. Mỗi nơi đổi qua `Fsm.change` và phát `StateChanged` như bốn máy đã làm ở đợt 5. Test cho từng mũi tên có và một mũi tên không có của mỗi máy.

**Đã làm (02/01/2027).** Bốn bảng và nơi đổi như bảng trên, thêm 5 bài test (so đủ danh sách mũi tên của từng bảng, và sổ ghi lần đổi chỗ đứng của phòng riêng). Hai điểm khác bảng trên:
- Trận PvP có thêm trạng thái `idle` (server trận chưa có trận PvP, hoặc ván vừa khép lại), vì `running` và `ended` không tả được lúc đó.
- Với hàng chờ PvP và trận PvP, bảng mũi tên đi kèm các biến đã có (`launching`, hàng chờ, `pvpEndsAt`) chứ chưa thay chúng: lần chuyển không có mũi tên thì ghi cảnh báo vào log, các biến cũ vẫn chạy như trước. Với bàn trao đổi, đếm ngược chỉ bắt đầu khi bảng cho phép. Với phòng riêng, hàm `place` là nơi duy nhất ghi ai đứng trong phòng nào.

### D. Server soát tốc độ chạy và thể lực khi chạy nhanh

1. Luật thuần mới `Shared/Systems/MoveGuard` và service `Server/Systems/MoveGuardService` (lớp Hệ thống: tháo ra thì game vẫn chạy).
2. Mỗi 0,25 giây server đo quãng đường ngang của từng người chơi, so với tốc độ tối đa mà luật cho phép lúc đó (tính bằng chính `MoveStats` từ cân nặng, trạng thái xấu, khẩu đang cầm; cú lăn được cộng quãng riêng).
3. Server giữ một thanh thể lực riêng cho từng người: thấy chạy nhanh thì trừ như máy người chơi trừ, còn lại thì hồi. Thanh của server đã cạn mà vẫn chạy nhanh là vượt.
4. Lúc server tự dời nhân vật (xuất hiện, rút, thang máy, giường, ghế, bị quái hất) thì bỏ qua lần đo đó. Các chỗ server dời người chơi (hiện 19 chỗ `PivotTo` ở 10 tệp server, một số dời vật không phải người chơi; đếm lại khi làm) đi qua một hàm chung của lõi để trạm soát biết.
5. Vượt 4 lần đo liên tiếp (1 giây) thì ghi log, phát bản tin `MoveSuspect` (chống gian lận PvP nghe được). Không kéo nhân vật lại (Tuán chọn, D-219); công tắc `enforce` trong `Config/Movement.guard` để tắt, phần kéo lại vẫn được viết và test sẵn.
6. Mọi số (nhịp đo, độ nới 25%, số lần liên tiếp, độ nới thể lực) đặt ở `Config/Movement.guard`, ghi TẠM.
7. `RollGuard` của cú lăn giữ nguyên.

**Đã làm (02/01/2027).** Luật thuần `Shared/Systems/MoveGuard` (20 bài test), service `Server/Systems/MoveGuardService` chạy ở cả hai place, số ở `Config/Movement.guard` (đều TẠM), module lõi mới `Server/Core/Relocate`.
- Tốc độ cho phép tính bằng `MoveStats.walkSpeed` từ bậc cân nặng, trạng thái xấu và khẩu đang cầm (`WeaponService.moveMul`). Cúi, ngắm, xoay nòng chỉ máy người chơi biết, nên server lấy theo hướng nhanh nhất.
- Giá thể lực khi chạy nhanh: phần gom hệ số từ thuộc tính nhân vật chuyển vào `MoveStats.costInput`, máy người chơi và server cùng gọi (trước đó đoạn này nằm trong `MovementController`).
- Thanh thể lực của server là **cận trên** của thanh trên máy người chơi, không phải bản chép (sửa ngày 03/01, xem mục "Lỗi thấy khi chạy thử" bên dưới): phần chạy nhanh của một lần đo lấy mức thấp nhất giải thích được quãng đường đã đi, phần còn lại hồi theo nghiệm đúng của tốc độ hồi. Máy chạy nhanh mãi: 100 điểm hết sau 6,7 giây, lần đo kế là vượt, ghi sau 1 giây nữa (mang càng nặng càng sớm; có bài test cho cả 4 bậc cân nặng). Sau khi cạn phải hồi tới mức chạy lại, được thiếu 8 điểm (`staminaSlack`, TẠM).
- **Lỗi thấy khi chạy thử Studio (03/01) và nguyên nhân gốc.** Mang nặng, giữ chạy nhanh khoảng 35 giây (cạn, đi bộ, tự chạy lại nhiều vòng) thì bị ghi kiểu `stamina` dù chơi đúng luật. Bản đầu chép y thanh của người chơi rồi dời xuống 20 điểm, và có hai chỗ thiệt cho người chơi: lúc thanh của server âm thì hồi ở mức chậm nhất (máy người chơi lúc đó đã hồi nhanh hơn), và một lần đo chỉ chạy nhanh một phần vẫn bị trừ cả lần đo. Sai số mỗi vòng cạn rồi hồi cộng dồn tới khi server tưởng người chơi chưa được chạy lại. Bản sửa đổi mô hình sang cận trên như dòng trên. Hai bài test mới mô phỏng máy người chơi 60 khung hình mỗi giây trong 10 phút, 4 bậc cân nặng, 3 mức giá thể lực, giữ chạy nhanh suốt và bấm nhả ngẫu nhiên: mạng đều thì không lần đo nào vượt và thanh của server không lúc nào thấp hơn thanh thật; mỗi lần đo tới sớm muộn 30 mili giây thì không bị ghi lần nào. Cả hai bài đỏ với bản đầu (bị ghi 23 đến 27 lần mỗi lượt 10 phút).
- **Giới hạn đã biết:** độ nới 25% chịu được mỗi lần đo tới sớm muộn khoảng 30 mili giây. Mạng giật hơn thế thì có lần đo lẻ bị tính vượt, nhưng phải 4 lần liên tiếp mới ghi. Số thật cần buổi chơi thử nhiều người, nhất là điện thoại mạng chậm.
- Chạy gấp đôi tốc độ cho phép: bị báo ở lần đo thứ 4, tức trong 1 giây (có bài test).
- Cú lăn server đã nhận được tính theo tốc độ cú lăn (25 stud mỗi giây) trong suốt cú lăn và 0,25 giây trước sau; lúc lăn thanh của server hồi như máy người chơi.
- Server dời người chơi ở 8 chỗ `PivotTo` (hiện ở căn cứ, vào trận 2 chỗ, thang máy, nằm giường, phòng rộng ra, rút về điểm rút, đứng dậy khỏi ghế hay giường), cả 8 đã đi qua `Relocate.pivot`; ngồi ghế giao dịch và bị quái hất gọi `Relocate.mark`. 11 chỗ còn lại trong 19 chỗ đếm lúc viết phiếu dời hòm, ghế, lính và quái, không phải người chơi. Hai chỗ `DownService` đặt người gục nằm xuống và dựng dậy không đổi vị trí ngang nên giữ nguyên. Bài test quét mã chặn chỗ `PivotTo` mới lên nhân vật ngoài `Relocate`.
- Công tắc `enforce` đang tắt (D-219). Khi bật, lần báo kèm chỗ hợp lệ gần nhất và service đặt nhân vật về đó qua `Relocate.pivot`; phần chọn chỗ có bài test, phần đặt nhân vật chưa chạy trong Studio vì công tắc tắt.
- **Chưa bắt được:** một cú dịch chuyển tức thời lẻ (một lần đo vượt rồi đi bình thường), vì luật đòi 4 lần liên tiếp để mạng giật không bị ghi nhầm. Đi xuyên tường và bay không thuộc phần này.
- Thêm bản tin `StaminaAdded` (đồ hồi thể lực) để thanh của server cộng theo.

### E. Bãi tập ra khỏi `WeaponService`

1. `WeaponService` có hai điểm móc do lõi giữ: nguồn băng đạn thay thế cho khẩu đang cầm, và bước nối khi đạn chạm một vật không phải nhân vật.
2. `RangeService` đăng ký vào hai điểm đó và giữ băng tập, luật trúng bia. `WeaponService` không còn chữ nào về bãi tập.
3. Chơi ở bãi tập không đổi: bắn vơi băng, thay đạn không tốn, ra khỏi khu là bỏ băng tập, trúng bia hiện dấu.

**Đã làm (02/01/2027).** `WeaponService` còn hai điểm móc: `setLoaner` (nguồn cho mượn băng đạn) và bước nối `BulletHitPart`. `RangeService` đăng ký cả hai, giữ băng tập của từng người và luật trúng bia. Luật thuần của băng tập và của bia (`practice`, `isHeadshot`) chuyển từ `Shared/Core/Firing` về `Shared/Systems/Range`; các bài test cũ của chúng giữ nguyên. Có bài test đọc mã: `WeaponService` không còn chữ `practice`, `InShootingRange`, `RangeTarget`.
- Một điểm rộng hơn phiếu: luật "ở căn cứ chỉ trong khu tập bắn mới cầm vũ khí" (D-089) trước đây `WeaponService` tự đọc thuộc tính `InShootingRange`. Nay nó hỏi nguồn cho mượn: có nguồn và người chơi đang ở chỗ được mượn thì mới cầm. Kết quả trong game như cũ; tháo `RangeService` ra thì ở căn cứ không ai cầm được vũ khí, phần còn lại chạy bình thường.
- Chưa chạy trong Studio (làm ở lượt chạy thử cuối phiếu).

### F. Máy kiểm hồ sơ

Máy kiểm theo dõi thêm biến lấy ra từ hồ sơ (`local x = data.y`) và coi phép gán, `table.insert`, `table.remove` lên biến đó là ghi hồ sơ. Chỗ nào lộ ra thì chuyển vào `DataService.update`, không thêm ngoại lệ.

**Đã làm (02/01/2027).** `Lib.profileWrites` thay cho phép dò cũ, có bài test cố tình vi phạm (12 kiểu phải bị bắt, 7 kiểu không được bắt nhầm). Ngoài điều phiếu ghi, máy kiểm còn theo: biến của vòng lặp trên một bảng của hồ sơ, `table.clear` và `table.sort`, hồ sơ mang tên khác `data` (biến lấy từ `DataService.get`, kể cả khi tệp đặt tên tắt cho `DataService`), và nhận ra giao dịch gọi qua tên tắt (`Tx.run`) hay viết trên nhiều dòng.
- Chạy trên mã của `main`, máy kiểm mới lộ ra **10 dòng ghi thẳng ở 3 tệp** mà máy cũ không thấy: `CraftingService` 7 dòng (dòng trạng thái của bàn chế: tạo dòng, mở nhiệm vụ nâng cấp, ghi tiến độ nhiệm vụ, lên cấp), `BlueprintService` 2 dòng (ghi bản thiết kế đã học), `PvpAntiCheatService` 1 dòng (ghi biên nhận hoàn đồ). Cả 10 đã chuyển vào `DataService.update`; thêm lời gọi `Grid.place` lúc đặt bàn chế (máy kiểm không thấy, mình đọc ra) cũng đã vào cửa. Sau khi sửa: 0.
- Luật chơi không đổi. Khác biệt duy nhất: mỗi lần ghi nay phát `ProfileChanged` (chưa ai nghe).
- **Giới hạn của máy kiểm** (ghi ở mục 5 của `docs/kien-truc.md`): không thấy lần ghi nằm trong hàm khác nhận bảng của hồ sơ làm tham số.
- Chế đồ, nâng bàn chế, học bản thiết kế chưa chạy lại trong Studio sau khi sửa (làm ở lượt chạy thử cuối phiếu).

### G. Gỡ sảnh khối xám cũ (thêm ngày 03/01/2027 theo lời Tuán)

Lời Tuán, 03/01/2027 00:31, khi thấy lượt chạy thử Studio hiện sảnh khối xám: "cái base xám đang tạo hiện tại là map cũ rồi, nó phải xóa đi rồi cơ. cái sảnh game mới là cái khác". Phần này làm theo lời đó, ngoài 6 phần đã duyệt lúc đầu.

**Đã làm (03/01/2027).**
- `BaseMapService` không còn dựng gì (bỏ khoảng 270 dòng dựng sàn, tường, khu, NPC khối, xe, thang máy, bia). Nó chỉ kiểm sảnh `Workspace.BaseMap` theo hợp đồng `docs/base-map.md`. Place thiếu sảnh (dựng chỉ bằng Rojo) thì Output báo lỗi đỏ kèm cách dựng bản Cửa Hầm (`tools/base16/Build.ps1`), không có gì được dựng thay.
- `Config/Base` chỉ còn 4 thông số dùng cho mọi sảnh (`range.headHeight`, `range.checkEvery`, `spawnSpread`, `respawnDelay`); toàn bộ tọa độ của sảnh xám đã xóa. `Shared/Systems/BaseLayout` chỉ còn phép rải người quanh điểm hiện. `scripts/base-sketch.luau` (vẽ sơ đồ sảnh xám) đã xóa.
- Test: 9 bài chỉ kiểm bố cục sảnh xám đã xóa cùng code của nó (bộ test từ 1187 còn 1179); bài "bia nằm trong khu tập bắn của Config/Base" rút còn phần thông số; bài NPC lấy danh sách 11 vai trực tiếp thay cho bảng khu của sảnh xám; thêm bài chặn việc thêm lại code dựng sảnh hay tọa độ sảnh vào `Config/Base`.
- Hệ quả cần biết: từ nay muốn thử căn cứ trong Studio thì phải dùng bản có sảnh Cửa Hầm. Bản dựng của CI và của phiên cloud (chỉ Rojo) không có sảnh; CI không chạy game nên không ảnh hưởng.
- Không đụng: phòng riêng (vẫn là khối tạm do `RoomService` dựng), map thử khối xám của place trận (`Config/TestMap`), các khối tạm của món chưa có model.

## Dữ liệu, lệnh, đường ống, sự kiện

- **Dữ liệu mới:** `Config/Movement.guard` (số TẠM của phần D). Bảng mũi tên của 4 máy. Không đổi `Contracts/Types`, không đổi Remote nào, không tăng version hợp đồng.
- **Lệnh:** lệnh nội bộ vào `EffectService` (gây, chữa, gắn thuốc, hồi máu dần, xóa, nhịp). Không có Remote mới.
- **Đường ống đi qua:** trạng thái và hiệu ứng (mới, phần A). Máu vẫn qua `HealthService`, đồ và tiền vẫn qua `TransactionService.run`.
- **Sự kiện phát ra:** `StatusChanged`, `BuffChanged` (giữ nguyên); `StateChanged` cho 4 máy mới (`trade`, `pvp_queue`, `pvp_match`, `room`); `MoveSuspect` `{ player, kind, over }`; bản tin khi server dời nhân vật.
- **Thuộc lớp nào:** `Server/Core/EffectService`, `Shared/Core/CharStats` là Lõi (**thêm module vào Lõi**: sửa mục 3 của `docs/kien-truc.md` trong cùng PR và nêu ở đầu mô tả PR). `MoveGuard`, `MoveGuardService` là Hệ thống.

## Không làm trong task này

- Không đổi luật chơi, số cân bằng, UI, chữ hiển thị, Remote, dữ liệu lưu của người chơi.
- Không đổi `GunStats.fit` và `RollGuard`.
- Không khóa hay phạt người chơi ở phần D; chỉ ghi lại, hoặc kéo lại nếu Tuán chọn.
- Không publish, không đụng game Dev online, không đụng `assets/maps/`.

## File sẽ sửa

- Mới: `src/Server/Core/EffectService.luau`, `src/Shared/Core/CharStats.luau`, `src/Shared/Systems/MoveGuard.luau`, `src/Server/Systems/MoveGuardService.luau`, test tương ứng trong `tests/`.
- Sửa: `src/Server/Core/{StatusService,StatusBaseService,ConsumableBuffService,ItemUseService,ThrowableService,PlaceService,WeaponService,CombatService,RaidService,Rig}.luau` và các tệp lõi đang dời nhân vật; `src/Server/Systems/{MedicalService,RangeService,TradeService,PvpQueueService,RoomService,BaseSpawnService}.luau`; `src/Shared/Core/States.luau`; `src/Shared/Systems/{Trade,PvpQueue,RoomSession}.luau`; `src/Client/Controllers/{CombatController,GunAnimController,MovementController}.luau`; `src/Shared/Config/Movement.luau`.
- Máy kiểm và tài liệu: `tools/kien-truc/{lib,lop,kiem-toan}.luau`, `tests/Layers.spec.luau`, `docs/kien-truc.md`, `docs/TIEN-DO.md`, phiếu này và phiếu GĐ0.7.

## Cách xem (Tuán tự làm)

1. `git checkout claude/project-thread-5w3rsp`, chạy `lune run tests/run`: mọi bài đạt. `lune run tools/kien-truc/kiem-toan`: 9 mục đều bằng 0.
2. Mở place trận trong Studio, Play. Để lính bắn trúng: dính chảy máu, máu tụt dần. Dùng băng gạc: hết chảy máu. Dùng ống tăng lực: thanh thể lực dài ra. Mọi thứ như trước.
3. Chạy nhanh tới cạn thể lực rồi đi bộ, lăn vài lần: không bị giật lùi lần nào, Output không có dòng `MoveGuard` (dòng log của trạm soát khi phát tin `MoveSuspect`).
4. Mở place căn cứ, vào bãi tập: bắn, thay đạn, bắn bia như trước. Ngồi ghế quán rượu, vào thang máy lên phòng: như trước.

## Bằng chứng đính trong PR

Output `lune run tests/run`, kiểm kiểu, hai bản dựng, kiểm toán 9 mục; bảng số "trước và sau" của từng phần; Output và ảnh của lượt chạy thử trên máy TJOL (trận và căn cứ), gồm một lượt cố tình đặt tốc độ chạy gấp đôi để thấy trạm soát bắt được.

## Giả thuyết cần thử

Bỏ qua: việc thuần kỹ thuật. Riêng phần D cần số thật từ buổi chơi thử nhiều người (nhất là điện thoại mạng chậm) trước khi tin vào các ngưỡng.

## Tiêu chí đạt

Trạng thái lúc 01:00 ngày 03/01/2027: code 7 phần (A đến G) đã xong, lượt chạy thử Studio một người đã làm (bảng "Kết quả chạy thử Studio" bên dưới).

- [x] Trạng thái xấu, thuốc tăng lực, hồi máu dần chỉ được ghi trong `EffectService`; mục này của kiểm toán bằng 0.
- [x] Sáu chỗ tự nhân chỉ số chuyển sang `CharStats`; test so với phép nhân cũ. Năm hàm lệch đúng 0; giá thể lực của cú lăn lệch 3,55e-15 ở 4 trên 36 tổ hợp (thứ tự nhân khác), test đặt ngưỡng 1e-12.
- [x] Bốn máy trạng thái mới có bảng mũi tên, đổi qua `Fsm.change`, phát `StateChanged`; dòng "chưa có" trong mục 3.4 của `docs/kien-truc.md` không còn.
- [x] Máy bị đặt tốc độ chạy gấp đôi bị trạm soát bắt trong 1 giây; người chơi bình thường chạy, lăn, bị hất, đi thang máy 10 phút không bị bắt lần nào. (Studio: gấp đôi bị ghi sau khoảng 1 giây; chơi đúng luật 6,9 phút ở trận và 10 phút ở căn cứ trên bản sửa không bị ghi. Bản đầu bị ghi nhầm 1 lần, đã sửa. Bị quái hất chưa gặp trên bản sửa.)
- [x] `WeaponService` không còn chữ `practice`, `InShootingRange`, `RangeTarget`; bãi tập chơi như cũ. (Bài test đạt; chơi ở bãi tập của sảnh Cửa Hầm trong Studio: đạt.)
- [x] Máy kiểm hồ sơ bắt được lần ghi qua biến trung gian (có bài test cố tình vi phạm).
- [x] Toàn bộ test cũ vẫn đạt, không tắt bài nào (1141 bài lúc bắt đầu, 1187 sau 6 phần và bản sửa trạm soát). Phần G xóa 9 bài chỉ kiểm bố cục sảnh xám cùng với code của sảnh đó và thêm 1 bài chặn thêm lại, còn 1179.
- [x] Output Studio không có dòng đỏ do code game, ở cả hai place. (Dòng đỏ thấy được là asset cục bộ không tải được và một dòng của chính Roblox; riêng bản căn cứ cố ý dựng thiếu sảnh có đúng 1 dòng đỏ chỉ cách dựng, là chủ ý của phần G.)
- [x] CI xanh (6/6 ở commit `cf27b74c`).
- [ ] Place căn cứ không còn tự dựng sảnh khối xám: bản có sảnh Cửa Hầm chạy như cũ, bản thiếu sảnh báo lỗi đỏ chỉ cách dựng. (Bài test đạt; Studio: đạt cả hai trường hợp.)

## Kết quả chạy thử Studio (03/01/2027)

Chạy trên máy TJOL, một người chơi, kho giả, bản dựng cục bộ. Trận: phần trạng thái và chỉ số trên `37d6e7e5`, phần trạm soát trên bản sửa `98d4c0cb`. Căn cứ: sảnh Cửa Hầm 16B dựng bằng `tools/base16/Build.ps1` từ `cf27b74c` (BaseMap 51.209 khối). Log và ảnh ở `extraction-game-chay-thu\gd08\` trên máy TJOL.

| Bước | Kết quả |
|---|---|
| Trận: trạng thái xấu và thuốc (A) | Đạt. Chảy máu, gãy xương, đau có tác dụng; băng gạc, thuốc hồi máu, thuốc thể lực chạy đúng; chết thì sạch trạng thái; rút thì trạng thái theo sang trận sau (D-033). |
| Trận: chỉ số (B) | Đạt. Bắn 30 còn 18, nạp đủ 30, cúi bắn được; mang nặng chạy chậm hơn. |
| Trận: chơi đúng luật không bị ghi (D) | Bản đầu **không đạt** (bị ghi nhầm 1 lần khi mang 41,3 kg, xem phần D). Bản sửa đạt: mang 41,5 kg giữ chạy nhanh 2,3 phút và mang nhẹ chơi 4,6 phút, 0 dòng `MoveGuard:`. |
| Trận: ép tốc độ 40 (gấp đôi) | Đạt. Bị ghi kiểu `speed` sau khoảng 1 giây, 3 dòng trong 4 giây, nhân vật không bị kéo lại. |
| Trận: ép chạy nhanh không tốn thể lực | Bị ghi kiểu `stamina` sau 4,4 giây (không đau) và 5,8 giây (đang đau). Sớm hơn mức 7 đến 8 giây của thanh đầy; nhiều khả năng vì thanh của server chưa đầy sau lần ép ngay trước đó, chưa kiểm chứng. |
| Trận: thôi ép rồi chơi thường | Có thêm đúng 1 dòng `stamina` khoảng 7 giây sau khi thôi ép, rồi 50 giây không dòng nào. Đây là dư âm của lần ép: máy gian lận không trừ thể lực nên thanh thật còn đầy, trong khi thanh của server đã cạn và đang hồi. Người chơi đúng luật không gặp tình huống này. |
| Căn cứ: chạy nhanh, thang máy, giường, ghế quán rượu | Đạt, 0 dòng `MoveGuard:` trong 10 phút. Ngồi ghế rồi đứng dậy về đúng chỗ cũ. |
| Căn cứ: bãi tập (E) | Đạt. Ngoài bãi không rút được súng, vào thì băng 30 viên, ra rồi vào lại vẫn đầy; đạn trong túi và băng đạn thật giữ nguyên. |
| Căn cứ: chế tạo, bàn, bản thiết kế, cửa hàng (F) | Đạt. Học bản thiết kế, chế 2 món, xây bàn y tế, nâng phòng lên bậc 2, nâng hai bàn lên cấp 2, nhận nhiệm vụ bàn, mua 1 băng gạc (3.000 còn 2.960), đặt đồ vào khay bán rồi lấy lại: hồ sơ phía server đúng sau từng bước. |
| Căn cứ có sảnh Cửa Hầm (G) | Đạt. Output ghi "sảnh căn cứ: đủ khối theo hợp đồng", không dòng nào về sảnh khối xám. |
| Căn cứ dựng chỉ bằng Rojo (G) | Đạt. Không sàn hay khối xám nào được dựng; đúng 1 dòng đỏ của game chỉ tới `tools/base16/Build.ps1`. |

Dòng trong Output không do PR này: hàng trăm tới gần 2.000 dòng đỏ và vàng vì bản cục bộ không tải được asset; một dòng vàng của game về một gói vật liệu không tải được; một dòng đỏ của chính Roblox về dọn bộ nhớ đệm.

**Chưa thử:** phiên trao đổi đồ, hàng chờ PvP, trận PvP, cứu đồng đội (cần hai người chơi); bị quái hất trên bản sửa (không gặp; trên bản đầu có gặp và không bị ghi nhầm, đoạn code đó không đổi); bấm vào trận ở xe (Studio tắt chuyển place). Một số bước dùng lệnh thay cho chơi thật: cấp đồ và tiền, dịch chuyển quãng xa, giữ máu, ép tốc độ khi thử gian lận.

**Thấy thêm, không thuộc PR này:** ở sảnh Cửa Hầm, đứng tại quầy súng và quầy giáp thì tên khu chỉ hiện "Base" vì không khối khu nào phủ hai chỗ đó (ghi P3 ở `docs/TIEN-DO.md`).

## Câu hỏi cho Tuán (đã trả lời 02/01/2027: chọn A)

1. **Người chơi bị bắt chạy quá tốc độ thì server làm gì?** Đây là luật mới nên cần Tuán chọn.
   - A. Chỉ ghi lại (log và bản tin cho phần chống gian lận). Có sẵn công tắc trong `Config` để bật kéo lại sau khi chơi thử nhiều người cho thấy không bắt nhầm. **Mình nghiêng về A**, vì ngưỡng chưa có số thật từ điện thoại mạng chậm, kéo nhầm người chơi thật là lỗi khó chịu hơn nhiều so với để lọt một lúc.
   - B. Kéo nhân vật về chỗ hợp lệ gần nhất ngay từ bây giờ.

# Phiếu demo GĐ0.7: Xếp lại toàn bộ code thành 4 lớp

- **Mã task:** GĐ0.7 (việc nền, nối tiếp GĐ0 dọn nền)
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-5w3rsp` (phiếu này); mỗi đợt một nhánh riêng `claude/gd0.7-dot-<số>`
- **Brief:** không có
- **Bản thiết kế đã duyệt:** không cần (không có UI, không có model). Bản kiến trúc đi kèm: [`docs/kien-truc.md`](../kien-truc.md), chờ duyệt cùng phiếu này.
- **Trạng thái:** Đã duyệt (Tuán, 02/01/2027 16:40, trả lời thẻ "Duyệt phiếu tái cấu trúc GĐ0.7 và bắt đầu theo cách nào?": "mấy cái kia tôi thấy xong hết rồi mà nó chưa gộp các thứ à, thế giờ đốc thúc tất cả làm đi rồi ta tổng tái cấu trúc 1 thể"). Cách hiểu: các luồng khác đưa hết việc vào `main` trước, rồi làm liền cả 8 đợt, không dừng chờ phiếu riêng từng đợt; vẫn dừng hỏi khi phải làm khác phiếu.

## Mục tiêu

Lời Tuán ngày 02/01/2027: "tôi cũng muốn tái cấu trúc lại toàn bộ để có 1 cái nền tảng chắc chắn cho tựa game".

Xong việc này thì toàn bộ code nằm đúng 4 lớp (Dữ liệu, Lõi, Hệ thống, Hiển thị) theo bản mẫu 5 nguyên lý Tuán gửi, lớp dưới không gọi lớp trên, mọi thay đổi trạng thái đi qua đường ống, và CI tự chặn mọi PR phá các luật đó. **Người chơi không thấy gì khác:** không đổi luật chơi, không đổi số, không đổi giao diện.

## Số đo hiện trạng (`main` tại `3ba26f74`, sau khi PR 198 vào)

| Thứ đo | Số |
|---|---|
| Tệp Luau trong `src`, số dòng | 747 tệp, 144.407 dòng |
| Tệp trong `Server/Services`, đang nằm chung một thư mục | 69 (67 service và 2 module của quái) |
| Module trong `Shared/Util`, trộn luật chơi, phép tính màn hình và đồ nghề | 132 |
| Dòng `require` trỏ vào `Shared/Util` trong `src` | 712 |
| Tệp test Lune, số dòng `require` trỏ vào `Shared/Util` | 132 tệp, 245 dòng |
| Tệp trong `tools/`, `scripts/` có ghi đường dẫn `src/...` | 32 |
| Service gọi thẳng service khác | 208 lần |
| Lớp dưới gọi lớp trên (đo bằng `lune run tools/kien-truc/kiem-toan`) | 36: 18 chỗ trong code, 18 chỗ tệp `Config` lấy kiểu từ module luật |
| Service hệ thống vệ tinh gọi thẳng nhau | 21 |
| Service ghi thẳng `humanoid.Health` | 7 |
| Service ghi thẳng vào hồ sơ người chơi ngoài đường ống | 4 |
| Tệp dữ liệu có hàm | 12 |
| Module luật dùng chung được phép dùng engine | 9 (danh sách trong `tools/kien-truc/lop.luau`) |
| `Shared` tham chiếu `Server` hoặc `Client` | 0 |
| Chỗ đổi tiền nằm ngoài giao dịch | 0 |

## Tiến độ

| Đợt | Trạng thái | PR | Số đo khi xong |
|---|---|---|---|
| 0 | Đã vào `main` 02/01/2027 | 213 | `tests/Layers.spec.luau` 19 bài đạt. Danh sách nền: 36 chỗ lớp dưới gọi lớp trên, 7 tệp ghi thẳng máu, 12 tệp dữ liệu có hàm, 21 chỗ hệ thống gọi thẳng nhau, 0 luật thuần dùng engine ngoài danh sách. |
| 1 | Đã vào `main` 02/01/2027 | 213 | 49 bài test mới cho `EventBus` (10), `Fsm` (11), `Modifiers` (13), `Pipeline` (15). Cả bộ 1.117 trên 1.117 đạt. Chưa module nào của game gọi tới bốn module này. |
| 2 | Xong 02/01/2027, đã vào `main` | 215 | `tools/kien-truc/chuyen.luau` chuyển 193 tệp (124 module dùng chung, 69 tệp service), viết lại 823 dòng `require` và 290 đường dẫn trong chuỗi, chú thích. Đồ thị `require` trước và sau giống nhau từng dòng (2.993 dòng). Nội dung 201 tệp ngoài dòng `require` và chú thích không đổi (so mã băm). Hai bản dựng đủ 69 module server như trước. Lune 1.117 trên 1.117, kiểm kiểu 0 lỗi. Danh sách nền giữ nguyên 36, 7, 12, 21. Sửa tay 4 chỗ: `Loader` nhận nhiều thư mục và xếp thứ tự theo tên module (thứ tự chạy giữ nguyên như trước), `Main.server`, `scripts/check-places`, `tests/PlaceRole.spec`. Chưa chạy Play trên máy TJOL. |
| 3 | Xong phần máu, hồ sơ, tốc độ; phần trạng thái mới có bản tin. 02/01/2027, đã vào `main` | 215 | **Máu:** `Server/Core/HealthService` là nơi duy nhất ghi `Humanoid.Health` và `MaxHealth`; 8 service gửi lệnh vào đó, danh sách nền từ 7 về 0 (nay kiểm cả `MaxHealth`). **Hồ sơ:** `DataService.update(player, lý do, hàm sửa)` là cửa cho mọi thay đổi không phải đồ và tiền; 12 chỗ gán thẳng ở 9 service đã chuyển vào, kiểm toán báo 0 tệp gán thẳng `data.x = ...` ngoài giao dịch và ngoài cửa này. Máy kiểm không thấy được lần sửa qua bảng con đã lấy ra biến khác, và không thấy phần luật thuần sửa hồ sơ bên trong giao dịch. **Tốc độ đi và hệ số tốn thể lực:** tính ở `Shared/Core/MoveStats` bằng `Modifiers.compute`; test so 4.608 và 216 tổ hợp với phép nhân cũ, lệch 0. **Trạng thái xấu và thuốc:** mới phát bản tin `StatusChanged`, `BuffChanged` sau khi đổi; luật chồng vẫn nằm ở `Status` và `ConsumableBuffs`, chưa gom thành một cửa. **Chưa làm:** các chỉ số cộng dồn khác (độ tản, giật, thể lực tối đa, sức chứa) vẫn tự nhân chuỗi riêng. Bus sự kiện của server: `Server/Core/Events`. Lune 1.134 trên 1.134, kiểm kiểu 0 lỗi, hai bản dựng đủ 71 module server (thêm `Events`, `HealthService`). Chưa chạy Play trên máy TJOL. |
| 4 | Xong 02/01/2027, đã vào `main` | 215 | **Lớp dưới gọi lớp trên: 36 về 0.** Kiểu của 15 bảng `Config` về `Contracts/ConfigTypes` và `Contracts/MapTypes`; `DevSchema` (có hàm, gọi luật) về `Shared/Core`. Trong code: `RaidService`, `InventoryService`, `ThrowableService` chạy bước nối (`Events.step`), nhiệm vụ, kinh nghiệm, cứu trợ, chống gian lận, giờ trong ngày, AI địch tự nghe; `ContainerService.watchMoves` thay đoạn đếm đồ của cứu trợ. Service mới: `Core/HazardService`, `Core/StationHost`, `Systems/ReliefService`, `Systems/RecoveryService`. **Hệ thống gọi thẳng tính năng khác: 21 về 0.** 10 chỗ đã cắt (5 trạm của phòng riêng qua `StationHost`; cửa hàng, rương kho, gói khởi đầu, nhận thưởng nhiệm vụ qua bước nối). 11 chỗ còn lại là các tệp của cùng một tính năng, khai thành 5 nhóm ở `tools/kien-truc/lop.luau` (bảng ở mục 3.6 của `docs/kien-truc.md`). **13 hàm đăng ký `onXxx` của lõi** nay chạy trên bus chung, tên cũ vẫn gọi được. **Luật thuần chuyển về Lõi vì đường ống của lõi dùng:** `PvpMatch`, `Trash`, hai luật mất đồ khi chết (vào `Raid`), băng đạn và bia tập (`Core/Firing`), nhóm vật liệu chỗ đạn chạm (`Core/ImpactMaterial`). **Điểm khác trước, chỉ khi có lỗi:** trước đây nhiệm vụ hay kinh nghiệm lỗi giữa lúc chốt trận thì cả hàm chốt trận dừng; nay lỗi được ghi log và việc chốt trận chạy tiếp. **Chưa tách:** `WeaponService` vẫn tự xử lý băng tập và bia của khu tập bắn (luật nay ở Lõi, nhưng khu tập bắn chưa thành tính năng nối vào). Lune 1.135 trên 1.135, kiểm kiểu 0 lỗi, hai bản dựng đủ 75 module server. Chưa chạy Play trên máy TJOL. |
| 5 | Xong 02/01/2027, đã vào `main` | 215 | **Hàm trong tệp dữ liệu.** 26 chỗ lớp trên gọi hàm của tệp dữ liệu về 0: `Keys.inputFor` sang `View/KeyHint` (11 tệp client), `NpcCrowd.kind` sang `View/NpcIdle`, công thức kinh nghiệm sang `Systems/Progression.xpNeeded` (hai số `xpBase`, `xpPerLevel` ở lại `Config`), tra PvP theo map sang `Core/PvpMatch`, `Ids.isValid` và `kindOf` sang `Util/IdCheck`, tra phụ kiện sang `Core/AttachmentParts`, tra mã món dùng bảng `ShopItems.idByCode`. **Làm khác phiếu, cần Tuán biết:** phiếu ghi "tệp dữ liệu không có hàm". Mình đổi luật của máy kiểm thành "tệp ở lớp khác không gọi hàm của tệp dữ liệu", vì 5 tệp (`LootTables`, `Strings`, `Items`, `NpcCrowd`, tệp sinh `Map08NewSites`) dùng hàm `local` chỉ để dựng bảng lúc nạp, và `ShopItems.itemId`, `build` là hàm dựng mà các tệp dữ liệu khác gọi. Gỡ chúng là viết tay lại bảng sinh, không làm code chắc hơn. Máy kiểm mới chạy trên code trước đợt này ra đúng 26 dòng; danh sách nền rỗng. **FSM.** `Fsm.allows` và `Fsm.change` (xét lần chuyển cho nơi tự giữ trạng thái). Bốn máy có bảng mũi tên và một cửa đổi: vòng đời người chơi (`Core/States.life`, hàm `move` trong `Downed`), trận của một người (`States.raid`, `RaidService.finish`), việc đang làm (`States.action`, `ActionService`), chế độ AI địch (`EnemyTactics.modes`, hàm `setMode` trong `EnemyService`, 6 phép gán cũ). Cả bốn phát `StateChanged` lên bus. Mình đã dò từng phép gán cũ: điều kiện đứng trước nó đều nằm trong bảng mũi tên, nên cách chơi không đổi; lần chuyển ngoài bảng nay bị từ chối và ghi cảnh báo thay vì âm thầm ghi đè. **Chưa làm:** trận PvP, hàng chờ, bàn trao đổi, phiên phòng riêng vẫn viết kiểu riêng. Lune 1.142 trên 1.142 (7 bài mới ở `tests/States.spec.luau` và `tests/Layers.spec.luau`); kiểm kiểu 0 lỗi. |
| 6 | Xong 02/01/2027, đã vào `main` | 215 | **Cách soát:** lập bảng 66 controller và 106 tệp UI theo module dùng chung và bảng `Config` mà từng tệp đọc; đọc mọi phép so khoảng cách ở client (26 chỗ) và mọi chỗ dùng số `Config` trong 15 controller có đoán trước (di chuyển, bắn, gục, lục đồ, phòng, ném, camera). Mình không đọc từng dòng của cả 14.334 dòng controller. **Sửa 2 chỗ luật bị chép ở hai nơi:** tầm cứu đồng đội (`DownController` và `DownService` tự đo riêng) nay cùng gọi `Downed.reviveReach`; thông số thể lực khi có thuốc (`MovementController` và `CombatService` tự nhân riêng) nay cùng gọi `Stamina.buffed`. Hai phép tính cũ và mới cho cùng kết quả. **Đoán trước, có server soát (giữ nguyên):** bắn (tản đạn, nhịp bắn, chờ sau khi chạy: client gọi `CombatMath`, `Firing`; `WeaponService` soát nhịp, đạn, thời điểm); lăn (client `Stamina.tryRoll`, server `RollGuard`); ném (`ThrowMath`); gợi ý lục đồ (`LootPick`, `DropChest`; `ContainerService` soát tầm, client đo chặt hơn server); giá và đủ điều kiện ở cửa hàng, chế đồ, trạm xá, cây kỹ năng (UI gọi `Shop`, `Medical`, `Progression` dùng chung, server tính lại khi nhận lệnh). **Chỉ là hiển thị:** tự đóng màn hình khi đi xa trạm (trạm xá, nhiệm vụ, chế đồ, đồ khởi đầu, cổng trận, thang máy), mức chi tiết hoạt ảnh NPC và quái, hỗ trợ ngắm trên điện thoại, tiếng bước chân PvP. **Client quyết, server chưa soát (có từ trước, mình không đổi, để Tuán chọn):** tốc độ chạy và thể lực khi chạy nhanh. Thanh thể lực chỉ sống ở client và client tự đặt `WalkSpeed`; server chỉ soát thể lực cho cú lăn. Người sửa client có thể chạy nhanh mãi. Lune 1.145 trên 1.145 (3 bài mới: đủ mọi mũi tên của bốn máy, tầm cứu, thể lực có thuốc); kiểm kiểu 0 lỗi. |
| 7 | Xong 02/01/2027, đã vào `main` | 215 | **Trận không màn hình:** `tests/HeadlessRaid.spec.luau` chạy một trận hai người bằng Lune chỉ với lớp Dữ liệu và Lõi: vào trận, nhặt hai món qua giao dịch, trúng đạn qua đường ống máu (giáp chặn bớt và mòn), gục, bị từ chối sát thương và rút khi đang gục, được cứu, rút giữ đồ, người còn lại một mình thì chết. Bản tin trên bus kể lại đúng thứ tự. Bài thứ hai lần cả chuỗi `require` của 16 module dùng trong trận: 35 tệp (22 Dữ liệu, 13 Lõi), không tệp nào thuộc Hệ thống hay Hiển thị. **Kiểm toán:** `lune run tools/kien-truc/kiem-toan` in 8 mục (phiếu ghi 5; thêm hồ sơ, tệp chưa xếp lớp, require không lần ra), cả 8 bằng 0, còn mục khác 0 thì lệnh thoát mã 1. **Danh sách nền đã xóa** (`tools/kien-truc/nen.luau`, lệnh `ghi-nen`): `tests/Layers.spec.luau` nay đòi mọi mục bằng 0. Sáu bài "danh sách nền không còn dòng đã sửa xong" (viết ở đợt 0 cho danh sách nền) bỏ theo, nên số bài từ 1.147 còn 1.141; không bài nào của game bị xóa hay tắt. **Thử hàng rào:** thêm một tệp thử trong `Shared/Core` gọi `Systems/Progression` thì bài "lớp dưới gọi lớp trên" đỏ và lệnh kiểm toán thoát mã 1; gỡ tệp thử thì xanh lại. **Thử tháo tính năng (chỉ kiểm tĩnh):** tạm bỏ `QuestService`, `QuestRaidService`, `ShopService` thì không còn tệp nào `require` tới chúng (0 lệnh require không lần ra). Chưa chạy game thật ở trạng thái đó. |

**Làm khác phiếu ở một điểm, theo lời Tuán 02/01/2027 17:09** ("cứ làm đủ hết toàn bộ đi, rồi để tối tôi sẽ quay lại xem kết quả toàn bộ luôn"): phiếu ghi mỗi đợt một PR, nhưng Tuán không merge giữa chừng và phiên này chỉ được đẩy lên một nhánh, nên các đợt 2 đến 7 xếp nối nhau trên PR 215 (PR 213 của đợt 0 và 1 đã được merge lúc 17:08), mỗi đợt một nhóm commit riêng có tên đợt ở đầu. Muốn bỏ một đợt thì hoàn tác đúng nhóm commit của đợt đó.

## Sẽ làm

Tám đợt. Mỗi đợt một PR, game chạy được sau từng đợt, toàn bộ bài test Lune hiện có (1.049 bài) phải đạt sau từng đợt.

| Đợt | Việc | Đổi hành vi game? | Đo bằng gì khi xong |
|---|---|---|---|
| **0. Luật và hàng rào** | `docs/kien-truc.md` có hiệu lực, `AGENTS.md` dẫn tới nó, mẫu phiếu thêm mục "Dữ liệu, lệnh, đường ống, sự kiện". Bảng xếp lớp cho đủ 69 tệp trong `Server/Services` và 132 module của `Shared/Util`. Test `tests/Layers.spec.luau` chặn vi phạm **mới**; vi phạm cũ ghi vào một danh sách nền chỉ được ngắn lại. Thêm dòng D vào nhật ký. | Không | Test mới đạt. Danh sách nền khớp các số ở bảng trên. |
| **1. Khung lõi** | Bốn module thuần mới, có test, chưa ai dùng: `EventBus`, `Pipeline` (kiểm, điều chỉnh, ghi, phát tin), `Modifiers` (công thức cộng, phần trăm, nhân, kẹp), `Fsm` (bảng mũi tên cho phép). | Không | Ít nhất 40 bài test mới đạt. |
| **2. Chuyển thư mục** | `Shared/Util` tách thành `Core`, `Systems`, `View`, `Util`. `Server/Services` tách thành `Core`, `Systems`, `Presentation`. Sửa 712 + 245 dòng `require` và 32 tệp công cụ bằng một script chạy lại được (`tools/kien-truc/chuyen.luau`). Không sửa một dòng logic nào. | Không | Hai bản dựng ra đủ. Số module nạp ở mỗi place bằng đúng trước khi chuyển. Danh sách nền về lớp tính theo thư mục thật. |
| **3. Đường ống máu, trạng thái, hồ sơ** | 7 service thôi ghi thẳng máu, 4 service thôi ghi thẳng hồ sơ. Trạng thái xấu và thuốc thành nhãn qua một cửa. Tốc độ chạy và các chỉ số cộng dồn tính bằng `Modifiers`. | Không (test chứng minh số cũ bằng số mới) | Số chỗ ghi thẳng về 0. Test so từng chỉ số trước và sau, lệch 0. |
| **4. Cắt dây gọi ngược** | Lõi thôi gọi Hệ thống và Hiển thị (18 chỗ trong code): vòng trận phát sự kiện, nhiệm vụ, kinh nghiệm, chống gian lận tự nghe. Hệ thống vệ tinh thôi gọi thẳng nhau (21 chỗ, trừ các cặp cùng một tính năng). Các hàm `onXxx` riêng chuyển lên bus chung. | Không | Gọi ngược về 0. Test: tháo từng hệ thống vệ tinh ra, lõi vẫn nạp. |
| **5. FSM** | Vòng đời trận, vòng đời người chơi (đứng, gục, chết, đã rút), việc đang làm, báo động của địch dùng chung khung `Fsm`. Gom hàm trong 12 tệp dữ liệu sang lõi; chuyển kiểu mà 18 tệp `Config` đang lấy từ module luật về `Contracts/Types`. | Không | Mỗi máy có test đủ mọi mũi tên, mũi tên sai bị từ chối. |
| **6. Client** | Soát 66 controller: chỗ nào tự tính luật thì đổi sang gọi hàm thuần dùng chung với server. Client chỉ gửi lệnh, đọc trạng thái, nghe sự kiện. | Không | Danh sách chỗ client tự tính luật về 0, hoặc ghi rõ là đoán trước có server soát. |
| **7. Kiểm toán cuối** | Test "một trận không màn hình": vào trận, nhặt đồ, trúng đạn, gục, được cứu, rút, chạy bằng Lune chỉ với Lõi. Lệnh `lune run tools/kien-truc/kiem-toan` in bảng 5 mục kiểm toán. Danh sách nền trống và bị xóa. | Không | Test trận không màn hình đạt. Kiểm toán 5/5. |

Sau mỗi đợt có đổi code đang chạy (đợt 2 đến 7), ngoài test còn chạy một lượt Play trên máy TJOL ở cả hai place theo danh sách cố định: vào căn cứ, mở rương kho, mua một món, sửa giáp, vào trận, bắn, nhặt đồ, dùng thuốc, gục, rút về. Output không có dòng đỏ.

## Không làm trong task này

- Không đổi luật chơi, số cân bằng, giao diện, model, map, âm thanh.
- Không đổi tên Remote, không đổi kiểu trong hợp đồng (nếu một đợt buộc phải đổi thì dừng hỏi).
- Không đổi dữ liệu đã lưu của người chơi, không đổi khóa DataStore.
- Không đặt số thứ tự vào tên thư mục (`01_Data`...): Roblox gọi module theo tên, tên có số đứng đầu phải viết `Shared["01_Data"]`. Dùng tên chữ: `Core`, `Systems`, `View`, `Presentation`.
- Không chuyển `Contracts/`, `Data/`, `Config/`, `Localization/`, `Models/`: chúng đã đúng là lớp Dữ liệu, chuyển chỉ tốn công sửa đường dẫn.
- Không publish. Không merge.
- Không đụng `assets/maps/`.

## File sẽ sửa

- PR này: `docs/demos/GD0.7-kien-truc-4-lop.md`, `docs/kien-truc.md`, `docs/TIEN-DO.md` (một dòng ở bảng giữ việc).
- Đợt 0: `AGENTS.md` (thêm một mục dẫn tới `docs/kien-truc.md`, sửa mục "Cấu trúc"), `docs/demos/_TEMPLATE.md`, `docs/design/nhat-ky-quyet-dinh.md`, `tests/Layers.spec.luau`, `tools/kien-truc/`. `AGENTS.md` là tệp luật: sẽ nêu ở đầu mô tả PR.
- Đợt 1: `src/Shared/Core/` (4 tệp mới), `tests/` (4 tệp mới).
- Đợt 2: mọi tệp trong `src/`, `tests/`, và 32 tệp trong `tools/`, `scripts/` (chỉ đường dẫn). `.roblox-kb/project.toml` mục `[domains]`. Hai tệp project của Rojo **không** đổi.
- Đợt 3 đến 7: liệt kê trong phiếu riêng của từng đợt.

## Rủi ro và cách giữ an toàn

1. **Đụng việc đang mở.** Đợt 2 đổi đường dẫn của gần hết tệp, nhánh nào đang mở cũng sẽ xung đột. Hiện có PR 198 (quái), PR 206 (bản 2D), nhánh sửa lỗi khi chơi thử, nhánh âm thanh súng của Codex. Cách giữ: đợt 0 và 1 chỉ thêm tệp mới nên làm song song được; đợt 2 chỉ chạy khi các nhánh có code đã vào `main`, và chạy bằng script trên `main` mới nhất trong một lần.
2. **Lỗi chỉ lộ khi chạy thật.** Test Lune không thấy lỗi nạp module trong Roblox. Cách giữ: mỗi đợt một lượt Play hai place trên máy TJOL, so số module nạp được với trước đó.
3. **Đổi nhiều thứ cùng lúc.** Cách giữ: đợt chuyển thư mục không sửa logic, đợt sửa logic không chuyển thư mục. Mỗi đợt hoàn tác được bằng cách bỏ đúng một PR.
4. **Bản trên game Dev.** Không đợt nào tự lên game Dev. Tuán chơi thử bản cục bộ rồi mới quyết publish.

## Cách xem (Tuán tự làm)

Phiếu này chưa có code. Để duyệt:

1. Mở [`docs/kien-truc.md`](../kien-truc.md): mục 1 là cách 4 lớp nằm trong Roblox, mục 3 là danh bạ, đường ống, FSM, sự kiện của game mình. Chỗ nào ghi "Thiếu" là chỗ đợt 3 đến 5 sẽ làm.
2. Xem bảng 8 đợt ở trên và Phụ lục A (service nào vào lớp nào).
3. Trả lời các câu hỏi ở cuối phiếu, rồi ghi "Đã duyệt".

Từ đợt 0 trở đi, mỗi PR có mục "Cách xem" riêng: `git checkout <nhánh>`, `lune run tests/run`, mở Studio bấm Play.

## Bằng chứng đính trong PR

Mỗi đợt: output `lune run tests/run`, output kiểm kiểu, hai bản dựng, số đo trước và sau của đợt đó, và từ đợt 2 thêm ảnh Output của lượt Play hai place.

## Giả thuyết cần thử

Bỏ qua: việc thuần kỹ thuật.

## Tiêu chí đạt

Của cả việc (đánh dấu khi xong đợt 7):

- [x] Không tệp nào ở lớp dưới gọi lớp trên; hàng rào chặn được vi phạm cố tình. (Thử bằng một tệp thử chạy cùng bộ test mà CI chạy, không mở PR thử riêng.)
- [ ] Máu, trạng thái, hồ sơ, đồ và tiền: mỗi thứ chỉ được ghi trong đúng một đường ống. **Đạt: máu, hồ sơ, đồ và tiền. Chưa đạt: trạng thái xấu và thuốc** (mới có bản tin khi đổi, chưa gom về một cửa; xem dòng đợt 3).
- [x] Test "một trận không màn hình" đạt bằng Lune.
- [x] Tháo thử `QuestService` hoặc `ShopService`, game vẫn vào trận, bắn, nhặt, rút được. **Đã chạy thật (02/01/2027, máy TJOL, bản sao của commit `4852c9f6`, bản dựng cục bộ với map thử):** lượt một bỏ `QuestService` và `QuestRaidService`, lượt hai bỏ `ShopService`, không sửa code nào khác. Cả hai lượt: vào trận, bắn, nhặt đồ, rút đều đạt; căn cứ nạp xong, đi lại và nhận gói khởi đầu được; Output không có dòng đỏ nào do code game. Số service nạp được: bỏ nhiệm vụ thì trận 55 (đủ là 57), căn cứ 61 (đủ là 62); bỏ cửa hàng thì trận 57 (cửa hàng vốn không chạy ở trận), căn cứ 61. Thứ mất đi đúng là tính năng đã tháo: không còn bảng nhiệm vụ trên màn hình; bấm F ở quầy Gear không mở gì (chỉ thử quầy này). Làm bằng lệnh: xoay camera, dịch nhân vật tới hòm, điểm rút và quầy hàng; phần còn lại bằng phím và chuột. Output và ảnh ở `extraction-game-chay-thu\gd07\thao-thu`.
- [x] Toàn bộ test cũ vẫn đạt, không xóa hay tắt bài nào. (1.049 bài lúc bắt đầu, nay 1.141. Chỉ bỏ 6 bài sổ sách của danh sách nền do chính việc này viết ở đợt 0.)
- [ ] Chơi một vòng đầy đủ ở căn cứ và trong trận: không khác gì trước, Output Studio không có dòng đỏ. **Mới thử nạp game (02/01/2027, máy TJOL, commit `5cf0f35b` so với `main` `c0cb3af6`):** bản dựng bằng Rojo của cả hai place Play được, đứng yên 46 đến 61 giây; trận chạy 57 service (main 51), căn cứ 62 (main 57), phần tăng là các module lõi mới; controller bằng nhau (50 và 52). Output không có dòng đỏ nào do code game ở cả bốn lượt (không có "required recursively", "is not a valid member", "attempt to call a nil value", "attempt to index nil", không có dòng `[Game]` mức lỗi); mọi dòng đỏ là texture không tải được, `main` cũng có. Bản dựng này chạy map thử và căn cứ khối xám, không có Hồ Marlow hay Cửa Hầm. Output bốn lượt ở `extraction-game-chay-thu\gd07`. **Chơi thử đủ vòng (02/01/2027, máy TJOL, commit `4852c9f6`, bản dựng cục bộ với map thử, một người chơi):** căn cứ: nhận gói khởi đầu, mua một món (78 xu, ví còn 72), cất vào rương kho rồi lấy lại, dựng bàn trang bị và sửa giáp (độ bền 35 lên 49,25, độ bền tối đa 50 còn 49,25, trừ 57 xu; thiếu tiền thì bị chặn). Trận: vào 3 trận, bắn và thay đạn (hạ hình nộm và 2 lính), lục một thùng và một xác lính, trúng đạn (mất máu, giáp mòn, chảy máu), dùng hộp thuốc (máu 60 lên 100), hết máu khi đi một mình thì chết ngay và chỉ giữ dao (2 lần), rút về sau 10 giây đứng trong vòng và giữ đủ đồ đã nhặt. Output không có dòng đỏ nào do code game. Các việc làm bằng lệnh thay vì điều khiển thật: dịch chuyển nhân vật giữa các điểm xa, xoay camera để ngắm, cấp nguyên liệu dựng bàn, cấp súng, giáp, đạn, thuốc cho trận 2 và 3, hạ độ bền giáp để có cái mà sửa. Phần còn lại bằng phím và chuột. Vì không bước nào hỏng nên không chạy lại vòng này trên `main` để so. Output và 14 ảnh ở `extraction-game-chay-thu\gd07\vong-du`. **Chưa thử được, nên mục này chưa đánh dấu:** gục và được cứu (cần hai người chơi); đi từ căn cứ sang trận và ngược lại (bản cục bộ tắt chuyển place); lưu dữ liệu thật (Studio dùng kho giả); map thật Hồ Marlow và Cửa Hầm.
- [x] CI xanh. (PR 215, cả 6 mục, commit `4852c9f6`.)

Phần còn mở sau 8 đợt, để Tuán chọn làm tiếp hay không:

1. Trạng thái xấu và thuốc chưa đi qua một cửa; các chỉ số cộng dồn khác ngoài tốc độ (độ tản, độ giật, trần thể lực, sức chứa) chưa dùng `Modifiers`.
2. Trận PvP, hàng chờ, bàn trao đổi, phiên phòng riêng chưa dùng khung `Fsm`.
3. Tốc độ chạy và thể lực khi chạy nhanh do client quyết, server chưa soát (có từ trước).
4. `WeaponService` còn tự xử lý băng đạn bãi tập và bia tập.
5. Máy kiểm ghi thẳng hồ sơ không thấy được chỗ ghi qua bảng con.



## Câu hỏi cho Tuán (đã trả lời 02/01/2027)

1. **Khi nào chạy đợt chuyển thư mục?** Tuán: các luồng khác đưa hết việc vào `main` trước, rồi tái cấu trúc một thể. Tình trạng lúc 16:50 ngày 02/01: PR 198 (quái) đã vào `main`, PR 206 (Hồ Marlow 3) Tuán cho bỏ, âm thanh súng đã vào bằng PR 210. Còn một việc đang dở không cản được: nhánh `codex/tiep-quan-gd5-marlow-2` của Codex (Hồ Marlow 2, chỉ đụng `Shared/Config`, một test và `tools/`; `Config` không bị chuyển).
2. **Duyệt theo cách nào?** Hiểu theo "tổng tái cấu trúc 1 thể": làm liền cả 8 đợt. Mỗi đợt vẫn là một PR riêng để hoàn tác được từng đợt, Tuán merge (hoặc cho phép merge trên thẻ) từng PR.
3. **Cách chia service ở Phụ lục A:** Tuán không yêu cầu đổi. Giữ như đề xuất; đổi sau vẫn được vì bảng xếp lớp là một tệp dữ liệu.

## Phụ lục A: xếp lớp (bản đang dùng: `tools/kien-truc/lop.luau`)

Bảng dưới chép từ `tools/kien-truc/lop.luau` lúc xong đợt 0. Tệp đó là bản gốc; đổi lớp của một module là sửa một dòng ở đó.

### 69 tệp của `Server/Services`

**Lõi (26):** giữ trạng thái và luật mà thiếu nó thì không có trận.
`ActionService`, `BaseRegistryService`, `CombatService`, `ConsumableBuffService`, `ContainerService`, `DataService`, `DeathCase`, `DownService`, `InventoryService`, `ItemUseService`, `LiveConfig`, `MapService`, `PlaceService`, `PlayerAppearance`, `RaidService`, `RaidTicketService`, `Rig`, `StanceService`, `StandUp`, `StatusBaseService`, `StatusService`, `SurvivalService`, `ThrowableService`, `TransactionService`, `VitalsService`, `WeaponService`.

**Hệ thống (36):** tính năng xoay quanh lõi, tháo ra thì lõi vẫn chạy.
`BaseMapService`, `BaseSpawnService`, `BenchRepairService`, `BlueprintService`, `CraftingService`, `DayNightService`, `DevConfigService`, `DevEconomyService`, `DummyService`, `EnemyService`, `ErrorReportService`, `GunTuningService`, `HeadsetService`, `LightService`, `MailboxNotifyService`, `MedicalService`, `MonsterBrain`, `MonsterRig`, `PingService`, `ProgressionRaidService`, `ProgressionService`, `PvpAntiCheatService`, `PvpQueueService`, `QuestRaidService`, `QuestService`, `RaidGateService`, `RangeService`, `RepairService`, `RoomService`, `SettingsService`, `ShopService`, `SquadService`, `SquadStoreService`, `StarterService`, `StashService`, `TradeService`.

**Hiển thị phía server (7):** gắn model, hình, tiếng cho mọi người cùng thấy.
`CombatFeedbackService`, `GearVisualService`, `GunModelService`, `HeldVisualService`, `InspectService`, `ModelService`, `NpcModelService`.

Khác đề xuất lúc viết phiếu, sau khi đo bằng máy: `Rig` và `PlayerAppearance` về Lõi (dựng thân nhân vật là tạo thực thể, không phải trang trí); `BaseMapService` và `HeadsetService` về Hệ thống; `InspectService` (soi súng) về Hiển thị.

### 132 module của `Shared/Util`

**Lõi (45):** `Armor`, `CombatMath`, `ConsumableBuffs`, `CrateLook`, `CrateTiers`, `Crouch`, `DevCrates`, `DevEconomy`, `Downed`, `DropChest`, `ExtractCamp`, `Grid`, `Ground`, `GroundSkirt`, `GunStats`, `GunTuning`, `HealOverTime`, `Inventory`, `InventoryAttachments`, `InventoryMove`, `LegacyItems`, `LiveGuns`, `LootRoll`, `MapRay`, `MedDurability`, `Place`, `Profile`, `Raid`, `RaidLayout`, `RaidMap`, `RaidPlan`, `RaidTicket`, `RepairKit`, `RollGuard`, `Shove`, `Stamina`, `Status`, `Survival`, `ThrowMath`, `Transaction`, `Travel`, `TuningSets`, `VisionMath`, `Vitals`, `Watch`.

**Hệ thống (45):** `BaseLayout`, `BaseMapCheck`, `BaseSites`, `BaseZone`, `BenchRepair`, `Blueprints`, `CombatHudMath`, `Crafting`, `DevBagSnapshot`, `EnemySense`, `EnemyTactics`, `EntryRules`, `GearRack`, `Headset`, `Inspect`, `Medical`, `MobileHud`, `MonsterTactics`, `NpcTalk`, `Progression`, `PvpAntiCheat`, `PvpMatch`, `PvpQueue`, `QuestZones`, `Quests`, `RaidGate`, `RaidPick`, `Range`, `Relief`, `RoomGrid`, `RoomPlace`, `RoomSession`, `RoomUpgrade`, `Settings`, `Shop`, `SoldierGear`, `Squad`, `SquadCodec`, `SquadInvites`, `SquadView`, `Starter`, `Stash`, `Trade`, `TradeSeats`, `Trash`.

**Hiển thị (34):** `AimView`, `BagView`, `CallReplay`, `CameraFade`, `CloudField`, `DayNightMath`, `DevTools`, `DockFit`, `EdgeMark`, `GearVisual`, `GunAudioTimeline`, `HitMark`, `HudView`, `InputActions`, `KeyName`, `LabelDeclutter`, `LeafFade`, `Light`, `LootPick`, `MapZoom`, `MateView`, `MinimapShapes`, `ModelLoading`, `NpcCrowdPick`, `NpcIdle`, `NpcRig`, `NpcWalk`, `QuickPick`, `RoomView`, `ShopFilter`, `SquadPanel`, `TouchLayout`, `TouchMath`, `TracerPath`.

**Đồ nghề (8):** `ErrorLog`, `Loader`, `Log`, `Net`, `PartReach`, `PlaceRole`, `RateLimit`, `Text`.

Các module chỉnh số trong menu dev (`DevEconomy`, `DevCrates`, `GunTuning`, `TuningSets`) xếp vào Lõi vì lõi đọc số đang chỉnh từ đó; các service mở menu (`DevConfigService`, `DevEconomyService`, `GunTuningService`) ở Hệ thống.

### 18 chỗ lõi gọi ngược lên trong code (đợt 4 cắt)

`RaidService` gọi `QuestService`, `ProgressionService`, `PvpAntiCheatService`, `DayNightService` và các luật `PvpMatch`, `PvpAntiCheat`, `Relief`; `ContainerService` gọi `PvpMatch`, `Relief`, `Trash`; `InventoryService` gọi `Relief`, `Shop`, `Trade`; `MapService` gọi `PvpMatch`; `ThrowableService` gọi `EnemyService`, `CombatFeedbackService`; `WeaponService` gọi `Range`, `GunAudioTimeline`. Danh sách đầy đủ kèm 18 chỗ của `Config`: `tools/kien-truc/nen.luau`.

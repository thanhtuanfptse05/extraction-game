# Lưu dữ liệu người chơi

Phiếu G2.1, hồ sơ bản 2 ở phiếu GĐ0.4. Code: `src/Server/Services/DataService.luau`, logic thuần `src/Shared/Util/Profile.luau`, số tạm `src/Shared/Config/Data.luau`, test `tests/Profile.spec.luau`.

## Hồ sơ bản 3

| Trường | Nghĩa | Nguồn |
|---|---|---|
| `version` | Số phiên bản hồ sơ (hiện là 3) | |
| `inRaid` | Đang trong trận. Còn bật lúc vào game nghĩa là lần trước thoát giữa trận hay server sập: tính là chết | D-010, D-035, D-063 |
| `body` | Đồ trên người: ô trang bị (kể cả túi đeo ngực), ô balo, ô an toàn, ngăn dùng nhanh (bản 3: chứa đồ thật). `nil` khi chưa từng có đồ | D-010, D-012, D-084 |
| `money` | Tiền: một con số trong tài khoản | D-015 |
| `chests` | Rương kho theo uid của rương: loại rương và các ô | D-012, D-018 |
| `room` | Phòng riêng: bậc nâng cấp và các thứ đặt trên lưới (rương, bàn, giường...) | D-018 |
| `mailbox` | Hòm nhận đồ: nơi game gửi đồ cho người chơi | D-018, D-064 |
| `progress` | Kinh nghiệm, cấp, điểm kỹ năng, điểm đã cộng theo nút của cây | D-017 |
| `quests` | Nhiệm vụ đang làm (đếm theo mục tiêu) và đã xong | D-016 |
| `starter.claim` | Quyền nhận gói khởi đầu: người mới có một lần, chết thì bật, nhận thì tắt | D-012, D-051 |
| `orphans` | Món đọc lại không được (id đã xóa khỏi Data, ô sai). Giữ nguyên, không tự xóa | |
| `statuses` | Tùy chọn (GĐ1.0, không tăng bản): trạng thái xấu mang theo người khi rút về. `DataService.getStatuses`, `setStatuses`; StatusService ghi khi rút, xóa khi chết | D-021, D-033 |
| `vitals` | Tùy chọn (GĐ2.0, không tăng bản): máu, đói, khát mang theo người giữa căn cứ và trận. Thiếu là đầy. `DataService.getVitals`, `setVitals` | D-011, D-037 |
| `arrival` | Tùy chọn (GĐ2.0): `"carpark"` nghĩa là lần hiện tới ở căn cứ là bãi xe; place trận đặt lúc bắt đầu trận. `DataService.setArrival`, `takeSpawnPoint` (đọc rồi xóa) | D-043, D-089 |
| `lastRaid` | Tùy chọn (GĐ2.0): kết quả trận gần nhất, `"extracted"` hoặc `"dead"` (thoát giữa trận là chết). `DataService.lastRaid` | D-010, D-089 |
| `racks` | Tùy chọn (GĐ2.0): bộ đồ trên giá treo, theo uid của giá trong `room.objects`, cùng dạng với `body` | D-089 |
| `stats` | TẠM: số lần rút và chết, để kiểm phần lưu | G2.1 |

Mỗi món lưu nguyên bản ghi của hợp đồng v3 (`uid`, `id`, `count`, băng đạn, độ bền, mác khóa). DataStore lưu JSON, nên ô đồ lưu với khóa chuỗi (`"1"`, `"5"`): `Profile.packInventory` và `Profile.unpackInventory` đổi qua lại.

Hồ sơ bản 1 được nâng lên bản 2 khi tải (`STEPS[1]`): giữ số đếm, thêm các trường mới; người chơi vào lại như người mới, còn một lần nhận gói khởi đầu.

Hồ sơ bản 2 được nâng lên bản 3 khi tải (`STEPS[2]`, hợp đồng v5): `body.quick` cũ ghi id món của phím tắt dùng nhanh, đồ vẫn nằm trong balo, nên bước này chỉ xóa phím tắt, không mất món nào. Từ bản 3 mỗi ngăn dùng nhanh lưu nguyên bản ghi như ô balo. Server bản cũ gặp hồ sơ bản 3 thì từ chối đọc (không lưu đè).

Các trường của GĐ2 trở đi (`chests`, `room`, `mailbox`, `progress`, `quests`) mới là chỗ trống; Service của giai đoạn đó điền vào.

Rương kho (GĐ2.0): `chests[uid].cells` lưu khóa chuỗi như ô balo. Lúc mở rương, `Profile.unpackCells(cells, số ô)` đổi sang bảng khóa số cho `ContainerService.registerSource`; sau mỗi giao dịch, `Profile.packCells(list)` ghi lại. Ô có khóa sai hay ngoài số ô của rương được trả về riêng để cất vào `orphans`, không mất.

Súng lớn chiếm 2 ô (D-178): hồ sơ vẫn lưu một bản ghi ở ô neo, `rot = true` khi xoay dọc; ô thứ hai không có bản ghi (`Util/Grid`). Hồ sơ lưu trước D-178 được xếp lại lúc tải và lúc mở rương; khẩu không còn chỗ chuyển sang `mailbox` (`DataService.sendOverflow`).

Chỗ hiện ra ở căn cứ (D-089): `Profile.takeSpawnPoint` trả `"starter"` cho người mới (chưa đánh trận nào và chưa nhận gói khởi đầu), `"carpark"` khi vừa từ một trận về (rút, chết hay thoát giữa trận), còn lại là `"room"`.

## Cách lưu

- Thư viện: ProfileStore 1.0.3 (wally, `[server-dependencies]`). Sau khi clone hoặc kéo nhánh mới chạy `wally install`. Tắt `rojo serve` trước khi chạy `wally install` rồi mở lại (Rojo 7.7.1 sập nếu thư mục gói đổi lúc đang serve).
- Mỗi người chơi một hồ sơ, khóa `Player_<UserId>`.
- **Khóa phiên:** một hồ sơ chỉ mở ở một server. Người chơi vào server khác thì server cũ đuổi họ ra (`data.session_taken`), nên không nhân đôi được đồ giữa hai server.
- Lưu tự động mỗi 300 giây (mặc định của ProfileStore), khi rời game và khi server tắt.

## Bản Dev và bản chính

| Nơi chạy | Kho dữ liệu |
|---|---|
| Game chính (`game.GameId` bằng `Config/Data.mainGameId`) | `ExtractionGame_Main_v1` |
| Mọi nơi khác: game Dev, Studio, place lạ | `ExtractionGame_Dev_v1` |
| Studio (mặc định) | kho giả trong bộ nhớ, tắt Play là mất (issue 77) |
| Studio có `workspace.StudioUseRealData = true` (và không có `StudioTestNoSave = true`) | kho thật như dòng trên, Output cảnh báo |
| Studio chưa bật API Services | ProfileStore tự dùng kho giả |

`mainGameId = 0` nghĩa là chưa có game chính: mọi nơi đều dùng kho Dev. Chỉ ghi GameId của game chính vào Config khi Tuán đã tạo game chính.

## Quy tắc không mất đồ

1. **Không bao giờ chơi với hồ sơ trống khi tải lỗi.** Tải quá `loadTimeout` giây, hồ sơ hỏng, hồ sơ do server bản mới hơn lưu: đuổi người chơi (`data.load_failed`), không sửa gì trong kho.
2. Chỉ sửa dữ liệu qua `DataService.get(player)`, và chỉ khi hàm này trả về bảng (hồ sơ đang mở).
3. Đồ và tiền chỉ đổi qua lớp giao dịch (`docs/transactions.md`). Mỗi giao dịch xong, InventoryService ghi đồ trên người vào hồ sơ (`DataService.saveBody`). Thay đổi không qua giao dịch (đạn trong băng giảm khi bắn, sau này độ bền giáp) phải gọi `DataService.saveBody` ít nhất khi hết trận, nếu không hồ sơ giữ số cũ và người chơi được thêm đồ khi thoát game.
4. Đồ mang vào trận được ghi vào hồ sơ trước khi cờ `inRaid` bật (`InventoryService.prepareRaid` rồi mới `DataService.raidStarted`), không có lệnh chờ ở giữa.
5. Thoát giữa trận hay server sập giữa trận tính là chết (D-010, D-035, D-063): cờ `inRaid` còn bật lúc vào game thì `Profile.resolveQuitInRaid` áp luật chết lên đồ trên người (giữ cận chiến và ô an toàn) và bật quyền nhận gói khởi đầu.
6. Món đọc lại không được thì vào `orphans`, không bao giờ tự xóa. Xóa hay đổi id một món trong Data là đổi hợp đồng: cần bước nâng cấp hồ sơ.

## Chuyển place (GĐ0.5)

- `DataService.beginTravel(player)`: gọi ngay trước `TeleportAsync`. Lưu hồ sơ ngay; từ đây lớp giao dịch từ chối mọi thay đổi đồ của người chơi đó, và khi server đích mở hồ sơ thì server này không đuổi người chơi. Trả về `false` (hồ sơ không mở) thì không teleport.
- `DataService.cancelTravel(player)`: teleport lỗi. Bỏ dấu đang chuyển; nếu server đích đã kịp mở hồ sơ thì đuổi người chơi để họ vào lại, vì server này không còn hồ sơ.
- Đồ đi theo người chơi qua hồ sơ (`body`), không qua TeleportData.

## Dung lượng

Đo bằng JSON như DataStore lưu (ngày 19/12/2026, hồ sơ bản 2):

| Phần | Byte |
|---|---|
| Hồ sơ mới | khoảng 260 |
| Một món (kể cả khóa ô) | khoảng 80, súng có băng đạn khoảng 115 |
| Đồ trên người: 3 món trang bị, 40 ô, 2 ô an toàn | khoảng 3,9 KB |
| Một rương 60 ô đầy | khoảng 5,1 KB |
| Hồ sơ có 20 rương 60 ô | khoảng 105 KB |
| Hồ sơ có 100 rương 60 ô | khoảng 510 KB |

Giới hạn của Roblox: 4 MB mỗi khóa; cả game có 100 MB cộng 1 MB cho mỗi người chơi từng vào (áp dụng từ đầu 2026), nên trung bình mỗi người nên dưới 1 MB. Kết luận: GĐ0 chưa cần trần. Số rương bị diện tích lưới phòng giới hạn (D-012, D-018); khi GĐ2.2 có số ô của phòng thì tính lại trần trên và báo Tuán nếu vượt 1 MB. Có test giữ hồ sơ 20 rương 60 ô dưới 1 MB.

## Đổi cấu trúc hồ sơ

1. Tăng `Profile.VERSION`.
2. Thêm bước `STEPS[n]` trong `Util/Profile.luau` nâng hồ sơ từ bản `n` lên `n + 1`. Không xóa bước cũ.
3. Sửa `Profile.template()` cho đúng bản mới.
4. Thêm test nâng cấp từ hồ sơ bản cũ trong `tests/Profile.spec.luau`.

Trường mới chỉ thêm (không đổi tên, không đổi kiểu) thì `Reconcile` của ProfileStore tự điền giá trị mặc định, không cần bước nâng cấp. Vẫn tăng `VERSION` nếu cần biết hồ sơ nào đã có trường đó.

## Thử trong Studio

- Thử nhanh: cứ Play. Studio mặc định dùng kho giả, dữ liệu không ra kho thật (Output in "Studio: dùng kho giả").
- Thử lưu thật: cần game Dev đã publish và bật Game Settings > Security > Enable Studio Access to API Services. Ở chế độ Edit đặt `workspace:SetAttribute("StudioUseRealData", true)` rồi Play, Stop, Play lại. Output in số món trên người và tiền khi tải hồ sơ. Phải đặt trước Play, vì DataService chỉ đọc thuộc tính lúc nạp hồ sơ người chơi. Thử xong thì xóa thuộc tính.
- Ngoài Studio cả `StudioUseRealData` lẫn `StudioTestNoSave` (thuộc tính cũ) đều bị bỏ qua: server thật luôn dùng kho thật, Output báo lỗi nếu place còn lưu thuộc tính (issue 74). Trong Studio `StudioTestNoSave = true` vẫn ép kho giả.

## Trường tạm

`stats.extracted`, `stats.died`: số trận đã rút và số lần chết, để kiểm phần lưu. Chỉ in ra Output, chưa hiện cho người chơi.

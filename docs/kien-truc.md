# Kiến trúc của game

> **Có hiệu lực từ 02/01/2027** (Tuán duyệt phiếu [GD0.7](demos/GD0.7-kien-truc-4-lop.md)). Mục 3 tả cả thứ đã có lẫn thứ các đợt tái cấu trúc sẽ làm; chỗ nào ghi "Thiếu" hay "Một phần" là chưa xong. Tệp này được sửa trong cùng PR với mỗi đợt.
>
> Nguồn: bản mẫu 5 nguyên lý Tuán gửi ngày 02/01/2027 ("tôi cũng muốn tái cấu trúc lại toàn bộ để có 1 cái nền tảng chắc chắn cho tựa game"). Mục 1 và 2 giữ nguyên ý của bản mẫu, viết lại cho Roblox. Mục 3 điền theo code thật trên `main` tại `3480822a`.

## 1. Bốn lớp và luật phụ thuộc một chiều

Lớp dưới không biết lớp trên có tồn tại. Lớp trên được gọi lớp dưới.

```text
[ 4 Hiển thị ]   UI, model, hoạt ảnh, âm thanh, hiệu ứng, điều khiển
      │  đọc trạng thái, nghe sự kiện, gửi lệnh
      ▼
[ 3 Hệ thống ]   nhiệm vụ, cửa hàng, chế tạo, phòng riêng, tổ đội, PvP, AI địch
      │  nghe sự kiện, gửi lệnh vào lõi
      ▼
[ 2 Lõi ]        trạng thái sống, luật chơi, đường ống, FSM, nhãn và hệ số, bus sự kiện
      │  chỉ đọc bảng tĩnh
      ▼
[ 1 Dữ liệu ]    hợp đồng, bảng thông số, danh bạ ID
```

Roblox có sẵn ba nơi đặt code (server, client, dùng chung), nên bốn lớp nằm **bên trong** ba nơi đó:

| Lớp | Dùng chung (`src/Shared`) | Server (`src/Server`) | Client (`src/Client`) |
|---|---|---|---|
| 1 Dữ liệu | `Contracts/`, `Data/`, `Config/`, `Localization/`, `Models/` | không có | không có |
| 2 Lõi | `Core/` (luật thuần, chạy được bằng Lune) | `Core/` (service giữ trạng thái và đường ống) | không có |
| 3 Hệ thống | `Systems/` (luật thuần của từng tính năng) | `Systems/` | không có |
| 4 Hiển thị | `View/` (phép tính của màn hình) | `Presentation/` (service gắn model, hình, tiếng) | toàn bộ `Controllers/`, `UI/`, `Gun/` |
| Đồ nghề chung | `Util/` (Log, Loader, Net, Text, RateLimit, Grid...) | | |

`Util/` là đồ nghề không chứa luật chơi, lớp nào cũng dùng được. `Util/` không được gọi ngược vào bốn lớp.

Hai luật riêng của Roblox đứng trên cả bốn lớp:

- **Server quyết định.** Lõi và Hệ thống chỉ chạy thật trên server. Client chỉ gửi lệnh và hiển thị (SYSTEMS-R01, R02).
- **Client được đoán trước, không được quyết.** Di chuyển, ngắm, giật súng cần phản hồi tức thì nên client được tính trước, nhưng phải gọi đúng hàm thuần trong `Shared/Core` mà server cũng dùng, và kết quả của server thắng.

**Bài kiểm tra không màn hình:** xóa `src/Client` và `src/Server/Presentation` thì `Shared/Core`, `Server/Core` vẫn phải nạp được, và một trận đầy đủ (vào trận, nhặt đồ, trúng đạn, gục, rút) chạy được bằng test Lune.

## 2. Năm nguyên lý

1. **Dữ liệu, mô phỏng, hiển thị tách nhau.** Số tĩnh ở lớp 1. Trạng thái đang đổi ở lớp 2. Hình, tiếng, chữ ở lớp 4.
2. **Danh bạ và tổ hợp, không kế thừa.** Mọi thứ có một ID và một kiểu bắt buộc trong `Contracts/Types`. Một món được tả bằng các mảnh khả năng nó mang, không bằng "nó thuộc họ nào".
3. **Mọi thay đổi trạng thái đi qua một đường ống.** Không module nào tự cộng trừ vào trạng thái lõi. Thay đổi được gói thành một lệnh, đi qua bốn chặng: kiểm, điều chỉnh, ghi, phát tin.
4. **Trạng thái loại trừ dùng FSM, trạng thái cộng dồn dùng nhãn và hệ số.** Chỉ số cuối luôn tính lại từ gốc:
   `giá trị = kẹp((gốc + tổng cộng thẳng) × (1 + tổng phần trăm) × tích các hệ số nhân riêng)`
5. **Lõi nói chuyện ra ngoài bằng sự kiện.** Lõi phát bản tin thuần dữ liệu. Nhiệm vụ, kinh nghiệm, âm thanh, UI tự nghe. Xóa một hệ thống vệ tinh thì lõi không đổi một dòng.

## 3. Khung riêng của game này

### 3.1. Thông tin chung

- **Game:** extraction (nhặt đồ, bắn, rút) trên Roblox, góc nhìn thứ ba, PvE trước, PvP chọn thêm.
- **Vòng lặp:** chuẩn bị ở căn cứ, vào trận, nhặt và đánh, rút ra giữ đồ hoặc chết mất đồ, về căn cứ bán, chế, nâng cấp.
- **Công cụ:** Roblox, Luau `--!strict`, Rojo, test Lune. Hai place dùng chung một bộ code.

### 3.2. Danh bạ và hợp đồng (đã có)

| Danh bạ | Tệp | Kiểu bắt buộc | Mảnh khả năng đang gắn |
|---|---|---|---|
| Vật phẩm | `Data/Items`, `Data/ItemGroups/*` | `Types.ItemDef` | chồng được, có độ bền, mặc được theo ô, chứa đồ (balo, túi ngực), dùng được (`ItemUse`), sửa được (`RepairSpec`), phát sáng (`LightSpec`), ném được (`ThrowableSpec`), là đạn, là phụ kiện |
| Súng và cận chiến | `Data/GunDefs`, `Data/Weapons` | `Types.GunDef`, `Types.MeleeDef` | chế độ bắn, loại đạn, độ tản, giảm sát thương theo cự ly, đặc tính gây trạng thái |
| Phụ kiện | `Data/Attachments` | `Types.AttachmentDef` | ô gắn, hệ số cộng vào chỉ số súng |
| Địch | `Data/Enemies` | `Types.EnemyDef` | loại, vai, máu, giáp, vũ khí, bậc thưởng |
| Bảng đồ rơi | `Data/LootTables` | `Types.LootTable` | |
| Nhiệm vụ | `Data/Quests` | `QuestDef` (đang khai báo trong tệp dữ liệu, chưa vào `Contracts/Types`) | |
| Công thức chế | `Data/CraftRecipes` | | |
| Hàng ở cửa hàng | `Data/ShopItems`, `Data/ShopStock` (tệp sinh) | | |
| Đồ đặt trong phòng | `Data/RoomObjects` | `Types.RoomObjectDef` | |
| Lệnh mạng | `Contracts/Remotes` (121 Remote) | kiểu tham số từng Remote | |

Việc của đợt tái cấu trúc ở lớp này: gom phần hàm đang nằm trong 12 tệp dữ liệu sang lớp 2 và chuyển kiểu mà 18 tệp `Config` đang lấy từ module luật về `Contracts/Types`, để lớp 1 chỉ còn bảng và không gọi ai.

### 3.3. Đường ống

| Đường ống | Lệnh vào | Kiểm | Điều chỉnh | Ghi và phát tin | Hiện trạng |
|---|---|---|---|---|---|
| **Đồ và tiền** | chuyển, nhặt, vứt, dùng, mua, bán, chế, trao đổi, chết | đủ chỗ, đủ tiền, đúng trạng thái | giá theo độ tin cậy, thuế (khi có) | ghi túi, rương, ví, soát không mất không nhân đôi, phát `onCommit` | **Có:** `TransactionService.run`. Mọi chỗ đổi tiền đã nằm trong giao dịch. |
| **Sát thương** | một đòn trúng | còn sống, được phép đánh, không đang lăn | vùng trúng, cấp đạn so cấp giáp, cự ly, trúng đầu | trừ máu và độ bền giáp, phát `onHit`, `onDamaged`, `onKilled` | **Có:** `CombatService.strike` và `damage`. |
| **Máu và chỉ số sống** | hồi máu, đặt máu, đổi máu tối đa, đặt lại lúc xuất hiện | số hợp lệ, không hồi cho nhân vật đã hết máu | chưa có luật nào (thêm bằng `Pipeline.addModifier(HealthService.pipeline, ...)`) | ghi `Humanoid.Health`, `MaxHealth`, phát `HealthChanged` | **Có (máu):** `HealthService.set`, `heal`, `setMax`, `reset`. Không tệp nào khác ghi thẳng máu (máy kiểm chặn). Đói, khát, thể lực còn đi riêng ở `SurvivalService`. |
| **Trạng thái và hiệu ứng** | gắn, gỡ một nhãn (chảy máu, gãy xương, choáng, đau, thuốc tăng lực, mệt) | luật leo mức, luật chồng | thời hạn, căn cứ tạm dừng | ghi danh sách nhãn, phát tin | **Một phần:** luật thuần có trong `Status`, `ConsumableBuffs`; đã phát `StatusChanged`, `BuffChanged`; chưa có cửa chung. |
| **Hồ sơ người chơi** | bậc phòng, cài đặt, giá treo, khay chờ, hoàn tác tiến độ | hồ sơ đang mở | chưa có luật nào | gọi hàm sửa, phát `ProfileChanged` | **Có:** `DataService.update`. Đồ và tiền vẫn đi qua `TransactionService.run`. Máy kiểm chặn dòng gán thẳng `data.x = ...` ngoài hai cửa này. |

### 3.4. Trạng thái loại trừ và trạng thái cộng dồn

**FSM (mỗi lúc đúng một trạng thái):**

| FSM | Trạng thái | Hiện trạng |
|---|---|---|
| Vòng đời người chơi trong trận | `up`, `down`, `dead`, `out` | Có trong `Shared/Core/Downed`, chuyển theo luật D-101 |
| Việc đang làm | rảnh, `open`, `use` (và sửa, cứu, soi súng) | Có trong `ActionService`, ghi bằng thuộc tính `Busy` |
| Vòng đời trận | chờ vào, đang chơi, đang rút, kết thúc (`extracted`, `dead`) | Rải trong `RaidService`, `RaidTicketService`, chưa thành một máy |
| Mức báo động của địch | `idle`, `suspicious`, `alerted` | Có trong `Shared/Systems/EnemyTactics` |
| Trận PvP, hàng chờ, bàn trao đổi, phiên phòng riêng | theo từng tính năng | Có, mỗi nơi một kiểu viết |

Việc của đợt tái cấu trúc: các máy trên dùng chung một khung `Core/Fsm` có bảng mũi tên cho phép, để chuyển sai là lỗi thấy ngay.

**Nhãn và hệ số (cộng dồn được):** trạng thái xấu, thuốc tăng lực và mệt, bậc cân nặng, giáp nặng, phụ kiện súng, tư thế (cúi, ngắm), kỹ năng đã học, bậc phòng. Hiện mỗi chỉ số tự nhân chuỗi hệ số riêng (tốc độ chạy nằm trong `MovementController`). Việc của đợt tái cấu trúc: một hàm `Core/Modifiers` duy nhất theo công thức ở mục 2, client và server cùng gọi.

### 3.5. Danh mục sự kiện lõi

Đã có dưới dạng hàm đăng ký riêng của từng service. Đợt tái cấu trúc chuyển chúng lên một bus chung, giữ nguyên dữ liệu kèm theo:

| Sự kiện | Dữ liệu | Ai đang nghe (đếm trên `main`) |
|---|---|---|
| `TransactionCommitted` (nay `TransactionService.onCommit`) | người chơi, lý do, món đổi, tiền đổi | túi đồ, hộp thư, vòng trận, phòng riêng |
| `InventoryChanged` (nay `InventoryService.onChanged`) | người chơi | chế tạo, hình trang bị, tai nghe, hình súng cầm, trạm y tế, phòng riêng, súng |
| `PlayerLeaving` (nay `InventoryService.onLeaving`) | người chơi | vòng trận |
| `Hit` (nay `CombatService.onHit`) | `Types.HitInfo` | trạng thái xấu, phản hồi trúng đạn |
| `Damaged`, `Killed` (nay `CombatService.onDamaged`, `onKilled`) | đích, sát thương, nguồn | địch, bia tập, soi súng, kinh nghiệm, nhiệm vụ, vòng trận, trạng thái xấu |
| `Shot` (nay `WeaponService.onShot`) | người bắn, súng | địch nghe tiếng, phản hồi trúng đạn |
| `RaidStarted` (nay `MapService.onRaid`) | map, mức khó | địch, bia tập |
| `TicketArrived` (nay `RaidTicketService.onTicket`) | vé vào trận | gục và cứu, vòng trận, kho tổ đội |

Hai chỗ đang đi ngược chiều: `RaidService` (lõi) gọi thẳng `QuestService.onRaidExtract`, `onRaidDeath` và `ProgressionService`. Sau tái cấu trúc, vòng trận chỉ phát `RaidExtracted`, `RaidDeath`; nhiệm vụ và kinh nghiệm tự nghe.

Bus chung của server là `Server/Core/Events` (`Events.on`, `Events.emit`); mỗi người nghe chạy trong luồng riêng. Sự kiện đã phát trên bus: `HealthChanged` (`humanoid`, `model`, `kind`, `reason`, `before`, `after`, `max`), `ProfileChanged` (`player`, `reason`), `StatusChanged` (`player`, `ids`, `stunLeft`), `BuffChanged` (`player`, `reason`). Còn thiếu: `StateChanged` cho các FSM.

## 4. Luật làm việc cho AI

1. **Dữ liệu trước, logic sau.** Phiếu demo của tính năng mới có mục: kiểu dữ liệu mới, lệnh, đường ống đi qua, sự kiện phát ra. Duyệt phiếu xong mới viết code.
2. **Không đường tắt.** Lớp 3 và lớp 4 không ghi vào trạng thái của lớp 2. Gửi lệnh vào đúng đường ống.
3. **Dùng lại trước.** Ý mới thì thử thêm dòng vào bảng dữ liệu hoặc ghép mảnh khả năng đã có, trước khi viết luật mới.
4. **Khóa lõi.** Cần thêm module vào lớp 2 thì dừng, sửa mục 3 của tệp này trong cùng PR và nêu ở đầu mô tả PR.

## 5. Kiểm toán

Máy kiểm ở mỗi PR (test Lune `tests/Layers.spec.luau`):

- Không tệp nào ở lớp dưới `require` tệp ở lớp trên. Lớp Dữ liệu chỉ gọi Dữ liệu. Đồ nghề (`Util`) chỉ gọi đồ nghề và Dữ liệu.
- `humanoid.Health` chỉ được ghi trong tệp của đường ống máu. (Ví tiền và túi đồ đã có `TransactionService` tự soát; kiểm ghi thẳng hồ sơ thêm ở đợt 3.)
- Tệp ở lớp Dữ liệu không có hàm.
- Luật thuần dùng chung (lớp Lõi và Hệ thống trong `src/Shared`) không dùng `game`, `workspace`, `Instance`, trừ các module nối engine ghi tên trong danh sách `engine` của `tools/kien-truc/lop.luau`.
- Service hệ thống vệ tinh không gọi thẳng service hệ thống khác.

Lớp của một tệp tính theo thư mục nó nằm (bảng ở mục 1; máy đọc ở `tools/kien-truc/lop.luau`). Tài liệu viết trước 02/01/2027 còn ghi đường dẫn cũ `Shared/Util/X` và `Server/Services/X`; chỗ mới của từng module tra ở `tools/kien-truc/bang-chuyen.luau`. Chỗ phá luật có từ trước ghi ở `tools/kien-truc/nen.luau`; danh sách đó chỉ được ngắn lại và phải trống khi xong đợt 7. Xem hiện trạng: `lune run tools/kien-truc/kiem-toan chi-tiet`.

Người kiểm sau mỗi 3 đến 5 tính năng: có đoạn luật nào bị chép ở hai nơi không, có chỉ số cộng dồn nào không tính lại từ gốc không.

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

**Bài kiểm tra không màn hình:** xóa `src/Client` và `src/Server/Presentation` thì `Shared/Core`, `Server/Core` vẫn phải nạp được, và một trận đầy đủ (vào trận, nhặt đồ, trúng đạn, gục, được cứu, rút) chạy được bằng test Lune. Bài đó là `tests/HeadlessRaid.spec.luau`: nó chỉ dùng module của lớp Dữ liệu và Lõi, và tự kiểm cả chuỗi `require` của mình không chạm lớp trên. Phần `Server/Core` cần engine nên chưa nạp được ngoài Roblox; bài này phủ phần luật thuần mà các service đó gọi.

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

Kiểu của bảng thông số mà luật đọc nằm ở `Contracts/ConfigTypes` (mây, đèn, cách đeo đồ, thể lực, dáng NPC, trạng thái xấu) và `Contracts/MapTypes` (bố cục map); không bảng nào trong `Config` còn require lên module luật. Tệp dữ liệu không đưa ra hàm cho lớp khác gọi: phần tra cứu nằm ở lớp trên (`Core/AttachmentParts`, `Core/PvpMatch`, `Systems/Progression.xpNeeded`, `View/KeyHint`, `View/NpcIdle`, `Util/IdCheck`), tệp dữ liệu đưa ra bảng đã dựng sẵn (`AttachmentItems.parts`, `ShopItems.idByCode`). Hàm `local` chỉ dùng để dựng bảng lúc nạp thì được ở lại (`LootTables`, `Strings`, `Items`, `NpcCrowd`, tệp sinh `Map08NewSites`). Máy kiểm đếm đúng trường hợp bị cấm: hàm của tệp dữ liệu mà tệp ở lớp khác gọi.

### 3.3. Đường ống

| Đường ống | Lệnh vào | Kiểm | Điều chỉnh | Ghi và phát tin | Hiện trạng |
|---|---|---|---|---|---|
| **Đồ và tiền** | chuyển, nhặt, vứt, dùng, mua, bán, chế, trao đổi, chết | đủ chỗ, đủ tiền, đúng trạng thái | giá theo độ tin cậy, thuế (khi có) | ghi túi, rương, ví, soát không mất không nhân đôi, phát `onCommit` | **Có:** `TransactionService.run`. Mọi chỗ đổi tiền đã nằm trong giao dịch. |
| **Sát thương** | một đòn trúng | còn sống, được phép đánh, không đang lăn | vùng trúng, cấp đạn so cấp giáp, cự ly, trúng đầu | trừ máu và độ bền giáp, phát `onHit`, `onDamaged`, `onKilled` | **Có:** `CombatService.strike` và `damage`. |
| **Máu và chỉ số sống** | hồi máu, đặt máu, đổi máu tối đa, đặt lại lúc xuất hiện | số hợp lệ, không hồi cho nhân vật đã hết máu | chưa có luật nào (thêm bằng `Pipeline.addModifier(HealthService.pipeline, ...)`) | ghi `Humanoid.Health`, `MaxHealth`, phát `HealthChanged` | **Có (máu):** `HealthService.set`, `heal`, `setMax`, `reset`. Không tệp nào khác ghi thẳng máu (máy kiểm chặn). Đói, khát, thể lực còn đi riêng ở `SurvivalService`. |
| **Trạng thái và hiệu ứng** | gây, chữa, xóa trạng thái xấu; đọc từ hồ sơ; gắn ống tăng sức, buff tăng lực; thêm, hủy bể hồi máu dần | lệnh đủ dữ liệu; service của place thêm bước kiểm (trận: còn sống, hồ sơ đọc xong, đang trong trận; căn cứ: không ai dính trạng thái mới) | miễn nhiễm của ống giảm đau và ống cầm máu | gọi luật ở `Status`, `ConsumableBuffs`, `HealOverTime`, phát `EffectChanged`, `StatusChanged`, `BuffChanged` | **Có:** `EffectService.run`, `inflict`, `cure` (luật và nơi giữ trạng thái ở `Shared/Core/Effects`). Thời gian trôi do chính cửa chạy (`tickStatus`, `tickHeal`, `buffs`). Máy kiểm chặn mọi tệp khác gọi hàm ghi của ba module luật. Hậu quả lên nhân vật (thuộc tính, máu tối đa, gói gửi máy người chơi, ghi hồ sơ) do `StatusService`, `StatusBaseService`, `ConsumableBuffService` làm khi nghe `EffectChanged`. |
| **Hồ sơ người chơi** | bậc phòng, cài đặt, giá treo, khay chờ, hoàn tác tiến độ | hồ sơ đang mở | chưa có luật nào | gọi hàm sửa, phát `ProfileChanged` | **Có:** `DataService.update`. Đồ và tiền vẫn đi qua `TransactionService.run`. Máy kiểm chặn lần ghi hồ sơ ngoài hai cửa này: gán thẳng `data.x = ...`, gán qua biến trung gian lấy ra từ hồ sơ (`local room = data.room` rồi `room.level = 2`), và `table.insert`, `table.remove`, `table.clear`, `table.sort` lên hồ sơ. |

### 3.4. Trạng thái loại trừ và trạng thái cộng dồn

**FSM (mỗi lúc đúng một trạng thái):**

| FSM | Trạng thái | Bảng mũi tên | Nơi đổi trạng thái |
|---|---|---|---|
| Vòng đời người chơi trong trận | `up`, `down`, `dead`, `out` | `Core/States.life` | Hàm `move` trong `Shared/Core/Downed` (luật D-101, D-102). `DownService` phát `StateChanged` |
| Trận của một người chơi | `in_raid`, `extracted`, `dead` | `Core/States.raid` | `RaidService.finish`: kết thúc đúng một lần |
| Việc đang làm | `idle`, `busy` (loại việc đi kèm trong bản tin) | `Core/States.action` | `ActionService`: việc mới tới thì việc cũ về rảnh trước |
| Chế độ AI của địch | `idle`, `investigate`, `combat`, `return` | `Systems/EnemyTactics.modes` | Hàm `setMode` trong `EnemyService`. Dấu trên đầu (`idle`, `suspicious`, `alerted`) suy ra từ chế độ, không phải máy riêng |
| Trận PvP của một server trận | `idle`, `running`, `ended` | `Core/States.pvp` | Hàm `setPvpPhase` trong `RaidService`: đồng hồ chạy, hết giờ, ván mới về đầu |
| Hàng chờ PvP của một tổ đội | `idle`, `queued`, `launching` | `Systems/PvpQueue.phases` | Hàm `setPhase` trong `PvpQueueService` |
| Phiên ở bàn trao đổi | `editing`, `countdown`, `done`, `closed` | `Systems/Trade.phases` | Hàm `setPhase` trong `TradeService` |
| Chỗ đứng ở căn cứ | `hall`, `room` (kèm chủ phòng) | `Systems/RoomSession.places` | Hàm `place` trong `Shared/Systems/RoomSession`, nơi duy nhất ghi `inside`; `RoomService` phát `StateChanged` từ sổ `takeMoves` |

Khung chung là `Shared/Core/Fsm`. Nơi giữ trạng thái trong trường riêng của mình (ví dụ `member.state`) xét lần chuyển bằng `Fsm.change(bảng, từ, tới)`: có mũi tên thì nhận bản ghi thay đổi rồi mới ghi, không có thì bị từ chối kèm lý do. Thêm một trạng thái hay một mũi tên là sửa bảng, không thêm phép gán ở nơi khác. Tám máy trên phát `StateChanged` lên bus mỗi lần đổi.

**Nhãn và hệ số (cộng dồn được):** trạng thái xấu, thuốc tăng lực và mệt, bậc cân nặng, giáp nặng, phụ kiện súng, tư thế (cúi, ngắm), kỹ năng đã học, bậc phòng. Chỉ số của nhân vật tính lại từ số gốc mỗi lần bằng một công thức, `Modifiers.compute` (mục 2), client và server cùng gọi: tốc độ đi và hệ số tốn thể lực ở `Shared/Core/MoveStats`; độ tản, thời gian thay đạn, sức mang, thông số thể lực, giá thể lực của cú lăn ở `Shared/Core/CharStats`. Chỉ số mới của nhân vật thì thêm hàm vào hai tệp này, không tự nhân ở nơi dùng. Phụ kiện lên súng có công thức riêng ở `Core/GunStats.fit` (giữ nguyên).

### 3.5. Danh mục sự kiện lõi

Bus chung của server là `Server/Core/Events`. Có hai cách nối:

- **Sự kiện** (`Events.on`, `Events.emit`): lõi báo một việc đã xảy ra rồi đi tiếp. Mỗi người nghe chạy trong luồng riêng.
- **Bước nối** (`Events.onStep`, `Events.step`): lõi chạy một bước và chờ mọi người nghe xong rồi mới đi tiếp, theo thứ tự đăng ký (thứ tự `Init`, tức theo tên module). Người nghe lỗi thì ghi log, lõi đi tiếp. Dùng khi phần việc của tính năng phải xong trước bước kế của lõi, ví dụ chốt nhiệm vụ trước khi ghi hồ sơ cuối trận.

Các hàm đăng ký cũ (`CombatService.onKilled`, `InventoryService.onChanged`...) vẫn dùng được; chúng nay chỉ là tên gọi khác của `Events.on` với đúng sự kiện bên dưới.

**Sự kiện**

| Sự kiện | Dữ liệu | Ai phát | Hàm đăng ký cũ |
|---|---|---|---|
| `StateChanged` | `machine` (`Life`, `Raid`, `Action`, `EnemyMode`, `PvpMatch`, `PvpQueue`, `Trade`, `RoomPlace`), `subject` (người chơi, model địch, mã ván, mã tổ đội, số bàn), `from`, `to`, `at`; riêng `Action` thêm `kind`, `RoomPlace` thêm `owner` | `DownService`, `RaidService`, `ActionService`, `EnemyService`, `PvpQueueService`, `TradeService`, `RoomService` | (chưa ai nghe) |
| `TransactionCompleted` | `player`, `entry` | `TransactionService` | `onCommit` |
| `InventoryChanged` | `player` | `InventoryService` | `onChanged` |
| `Hit` | `Types.HitInfo` | `CombatService` | `onHit` |
| `Damaged` | `target`, `amount`, `source` | `CombatService` | `onDamaged` |
| `Killed` | `target`, `source` | `CombatService` | `onKilled` |
| `Rolled` | `player` | `CombatService` | `onRoll`; `MoveGuardService` nghe thẳng |
| `StaminaAdded` | `player`, `amount` | `CombatService.addStamina` (đồ hồi thể lực) | `MoveGuardService` |
| `MoveSuspect` | `player`, `kind` (`speed`, `stamina`), `over` (tốc độ đo được chia tốc độ cho phép) | `MoveGuardService` (lớp Hệ thống, D-219) | (chưa ai nghe; chống gian lận PvP nghe được) |
| `CharacterSetup` | `character` | `CombatService` | `onSetup` |
| `Shot` | `position`, `shooter`, `noise` | `WeaponService` | `onShot` |
| `HeldChanged` | `player` | `WeaponService` | `onHeldChanged` |
| `RaidBuilt` | `plan`, `folder` | `MapService` | `onRaid` |
| `TicketChanged` | `player`, `ticket` | `RaidTicketService` | `onTicket` |
| `PvpKillScored` | `killer`, `victim`, `xp` | `RaidService` | `onPvpKill` |
| `ActionCancelRequested` | `player` | `ActionService` | `onCancelRequest` |
| `HealthChanged` | `humanoid`, `model`, `kind`, `reason`, `before`, `after`, `max` | `HealthService` | |
| `ProfileChanged` | `player`, `reason` | `DataService` | |
| `EffectChanged` | `kind`, `subject`, `model`, `ids`, `stunned` | `EffectService` (mỗi lệnh ghi xong) | |
| `StatusChanged` | `subject`, `player`, `ids`, `stunLeft` | `EffectService` (danh sách trạng thái xấu của một nhân vật đổi; `subject` là Player hoặc Model của địch) | |
| `BuffChanged` | `subject`, `player`, `reason` | `EffectService` | |

**Bước nối**

| Bước | Dữ liệu | Ai chạy | Ai nghe, làm gì |
|---|---|---|---|
| `MatchStarted` | `matchId` | `RaidService`, khi dựng ván mới | `DayNightService`: đặt lại giờ |
| `RaidJoined` | `player`, `raidId` | `RaidService`, trước khi hồ sơ lưu cờ trong trận | `ProgressionRaidService`: đặt lại kinh nghiệm của trận. `ReliefService`: chụp túi đồ làm mốc |
| `RaidOutcome` | `player`, `outcome`, `startTotals`, `totals`, `mapId` | `RaidService`, trước khi ghi hết trận | `QuestRaidService`: chốt nhiệm vụ |
| `RaidSettling` | `player`, `outcome`, `raidId`, `seconds`, `inventory` | `RaidService`, trước khi ghi túi đồ | `ReliefService`: chấm trận vào lịch sử cứu trợ |
| `RaidSummary` | `player`, `outcome`, `summary` (người nghe được điền `summary.xp`) | `RaidService`, trước khi gửi màn tổng kết | `ProgressionRaidService`: cộng kinh nghiệm rút, điền `xp` |
| `PvpLoss` | `matchId`, `victimId`, `killerId`, `stacks` | `RaidService`, khi một người chơi mất đồ vì người chơi khác | `PvpAntiCheatService`: ghi sổ hoàn đồ |
| `PvpKill` | `killer`, `victim`, `xp` | `RaidService` | `ProgressionRaidService`: cộng kinh nghiệm |
| `InventoryRecover` | `player`, `data`, `inventory` | `InventoryService`, lúc nạp túi đồ | `RecoveryService`: trả đồ kẹt ở khay giao dịch, khay bán hàng |
| `InventoryLoaded` | `player`, `data`, `inventory` | `InventoryService`, sau bước trên | `ReliefService`: xét và gửi gói cứu trợ |
| `InventoryLeaving` | `player`, `inventory` | `InventoryService`, khi người chơi rời, trước khi gỡ túi đồ | `RaidService`: hòm xác PvP (qua `onLeaving`) |
| `Explosion` | `position`, `source`, `radius` | `ThrowableService` | `EnemyService`: địch nghe tiếng. `CombatFeedbackService`: tiếng nổ |
| `BaseAction` | `player`, `action` | `ShopService`, `StashService` | `QuestService`: ghi tiến độ nhiệm vụ |
| `XpReward` | `player`, `amount` | `StarterService` | `ProgressionService`: cộng kinh nghiệm |
| `ProgressChanged` | `player` | `QuestService` | `ProgressionService`: gửi lại màn tiến độ |
| `QuestsChanged` | `player` | `StarterService` | `QuestService`: gửi lại sổ nhiệm vụ |
| `BulletHitPart` | `player`, `part`, `position`; người nghe điền `claimed`, `headshot`, `surface` | `WeaponService`, khi đạn của người chơi chạm một vật không phải nhân vật | `RangeService`: nhận viên đạn chạm bia tập. Có bên nhận thì viên đạn dừng ở đó và người bắn thấy dấu trúng |

Ngoài bus còn bốn chỗ lõi giữ giao diện để tính năng nối vào mà không cần biết nhau:

- `Core/StationHost`: các trạm ở căn cứ hỏi "người chơi có đang dùng được trạm của mình không, trạm ở đâu" và báo trạm đổi. `RoomService` là bên cung cấp.
- `Core/HazardService`: vùng khói, lửa, lựu đạn sắp nổ. Đồ ném ghi, AI địch đọc.
- `ContainerService.watchMoves`: tính năng theo dõi một lần chuyển đồ (trước và sau giao dịch). Cứu trợ dùng để đếm món đã chuyển ra ngoài.
- `WeaponService.setLoaner`: nguồn cho mượn băng đạn. Bên đăng ký trả lời "người chơi có đang ở chỗ được mượn không" và đưa bản mượn của khẩu đang cầm (băng riêng, không lấy đạn trong túi); đổi trạng thái thì gọi `WeaponService.redraw`. Ở căn cứ chỉ ở chỗ có nguồn cho mượn mới cầm vũ khí lên tay (D-089). `RangeService` (bãi tập bắn) là bên đăng ký; `WeaponService` không biết nó là gì.

### 3.6. Nhóm tính năng của lớp Hệ thống

Một tính năng có thể chia ra nhiều tệp. Các tệp cùng nhóm được gọi thẳng nhau; khác nhóm thì đi qua lõi (sự kiện, bước nối, giao diện ở mục 3.5). Máy kiểm đọc nhóm ở `tools/kien-truc/lop.luau`, mục `features`:

| Nhóm | Tệp |
|---|---|
| AI địch | `EnemyService`, `MonsterBrain`, `MonsterRig` |
| Kinh nghiệm | `ProgressionService`, `ProgressionRaidService` |
| Nhiệm vụ | `QuestService`, `QuestRaidService` |
| Lập đội và vào trận | `SquadService`, `SquadStoreService`, `PvpQueueService`, `RaidGateService` |
| Menu DEV | `DevConfigService`, `DevEconomyService`, `GunTuningService` |

Thêm tệp vào một nhóm chỉ khi nó là một phần của chính tính năng đó.

### 3.7. Module thêm vào Lõi trong đợt GĐ0.7

Ghi ở đây theo luật khóa lõi (mục 4). Không module nào đặt luật chơi mới; chúng gom việc đã có về một chỗ.

| Module | Việc |
|---|---|
| `Shared/Core/EventBus`, `Pipeline`, `Modifiers`, `Fsm` | Khung lõi của đợt 1 |
| `Shared/Core/States` | Bảng mũi tên của vòng đời người chơi, trận, việc đang làm |
| `Shared/Core/Firing`, `ImpactMaterial` | Phần luật bắn và chất liệu trúng đạn tách khỏi module của lớp trên |
| `Shared/Core/AttachmentParts` | Tra phụ kiện của một khẩu súng (trước là hàm trong tệp dữ liệu) |
| `Shared/Core/PvpMatch`, `Trash`, `DevSchema` | Chuyển về từ `Systems` và `Config` vì lõi dùng chúng |
| `Server/Core/Events` | Bus sự kiện và bước nối của server |
| `Server/Core/HealthService` | Cửa duy nhất ghi máu |
| `Server/Core/HazardService`, `StationHost` | Hai giao diện lõi giữ để tính năng nối vào (mục 3.5) |

### 3.8. Module thêm vào Lõi trong đợt GĐ0.8

| Module | Việc |
|---|---|
| `Shared/Core/Effects`, `Server/Core/EffectService` | Cửa duy nhất ghi trạng thái xấu, thuốc tăng lực, hồi máu dần (mục 3.3) |
| `Shared/Core/CharStats` | Chỉ số cộng dồn của nhân vật ngoài di chuyển: độ tản, thời gian thay đạn, sức mang, thông số thể lực, giá thể lực của cú lăn (mục 3.4) |
| `Server/Core/Relocate` | Nơi duy nhất server tự đặt chỗ cho nhân vật người chơi (`Relocate.pivot`) và ghi nhận một lần dời không phải `PivotTo` (`Relocate.mark`: ngồi ghế, bị quái hất). Ai cần biết lần đổi chỗ nào do server làm thì hỏi `Relocate.movedUntil` (trạm soát di chuyển dùng) |

## 4. Luật làm việc cho AI

1. **Dữ liệu trước, logic sau.** Phiếu demo của tính năng mới có mục: kiểu dữ liệu mới, lệnh, đường ống đi qua, sự kiện phát ra. Duyệt phiếu xong mới viết code.
2. **Không đường tắt.** Lớp 3 và lớp 4 không ghi vào trạng thái của lớp 2. Gửi lệnh vào đúng đường ống.
3. **Dùng lại trước.** Ý mới thì thử thêm dòng vào bảng dữ liệu hoặc ghép mảnh khả năng đã có, trước khi viết luật mới.
4. **Khóa lõi.** Cần thêm module vào lớp 2 thì dừng, sửa mục 3 của tệp này trong cùng PR và nêu ở đầu mô tả PR.
5. **Server dời nhân vật người chơi thì gọi `Relocate.pivot`**, không tự `PivotTo` (`tests/MoveGuard.spec.luau` bắt). Việc dời không phải `PivotTo` thì gọi `Relocate.mark` trước. Thiếu bước này, trạm soát di chuyển (`MoveGuardService`, D-219) ghi nhầm người chơi là chạy quá tốc độ.

## 5. Kiểm toán

Máy kiểm ở mỗi PR (test Lune `tests/Layers.spec.luau`; xem bằng tay: `lune run tools/kien-truc/kiem-toan`, còn mục khác 0 thì lệnh thoát mã 1). Mọi mục phải bằng 0, không có danh sách ghi nợ:

- Không tệp nào ở lớp dưới `require` tệp ở lớp trên. Lớp Dữ liệu chỉ gọi Dữ liệu. Đồ nghề (`Util`) chỉ gọi đồ nghề và Dữ liệu.
- `humanoid.Health` chỉ được ghi trong tệp của đường ống máu. (Ví tiền và túi đồ đã có `TransactionService` tự soát.)
- Hồ sơ người chơi chỉ được ghi trong giao dịch hoặc trong `DataService.update`. Máy kiểm (`Lib.profileWrites`) theo cả biến trung gian lấy ra từ hồ sơ, biến của vòng lặp trên một bảng của hồ sơ, và `table.insert`, `table.remove`, `table.clear`, `table.sort`. Nó **không** thấy lần ghi nằm trong một hàm khác nhận bảng của hồ sơ làm tham số (`Grid.place(data.room, ...)`): các lời gọi kiểu đó đặt trong cửa hồ sơ.
- Hàm ghi của `Status`, `ConsumableBuffs`, `HealOverTime` chỉ được gọi trong cửa trạng thái `Shared/Core/Effects`.
- Tệp ở lớp khác không gọi hàm của tệp ở lớp Dữ liệu. Tệp dữ liệu đưa ra bảng; hàm `local` để dựng bảng lúc nạp thì được.
- Luật thuần dùng chung (lớp Lõi và Hệ thống trong `src/Shared`) không dùng `game`, `workspace`, `Instance`, trừ các module nối engine ghi tên trong danh sách `engine` của `tools/kien-truc/lop.luau`.
- Service hệ thống vệ tinh không gọi thẳng service hệ thống khác.

Lớp của một tệp tính theo thư mục nó nằm (bảng ở mục 1; máy đọc ở `tools/kien-truc/lop.luau`). Tài liệu viết trước 02/01/2027 còn ghi đường dẫn cũ `Shared/Util/X` và `Server/Services/X`; chỗ mới của từng module tra ở `tools/kien-truc/bang-chuyen.luau`. Chỗ phá luật có từ trước ghi ở `tools/kien-truc/nen.luau`; danh sách đó chỉ được ngắn lại và phải trống khi xong đợt 7. Xem hiện trạng: `lune run tools/kien-truc/kiem-toan chi-tiet`.

Người kiểm sau mỗi 3 đến 5 tính năng: có đoạn luật nào bị chép ở hai nơi không, có chỉ số cộng dồn nào không tính lại từ gốc không.

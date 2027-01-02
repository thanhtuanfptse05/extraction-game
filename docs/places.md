# Hai place trong một game

Phiếu: `docs/demos/GD0.5-tach-hai-place.md`. Game có hai place dùng chung một bộ code:

| Place | Vai | File project Rojo | Cổng `rojo serve` | Game Dev |
|---|---|---|---|---|
| Căn cứ | `base`: server chung, người chơi vào game là tới đây | `base.project.json` | 34873 | place bắt đầu "thanhtuanse05's Place: 12162026_1", 132677191436065 |
| Trận | `raid`: mỗi trận một server riêng | `default.project.json` | 34872 | Marlow Lake, 136080559577270 (trước 01/01/2027 tên là Map Test 1) |

Game Dev là experience "Extraction Dev" (Tuán tạo 19/12/2026). Hai place phải nằm trong **cùng một experience**: teleport vào server riêng và DataStore dùng chung chỉ chạy trong một experience. Căn cứ phải là place bắt đầu, vì người chơi vào game là tới căn cứ (D-027) và Roblox không cho đổi place bắt đầu của experience. Place tên "base" (109547990432000) trong experience đang để thừa. Lần đầu Tuán gửi 10790495525, 10790496116: đó là ID của hai experience riêng (EG-Base, EG-Map1), không phải PlaceId, nên không dùng.

Place trận cũng là place chạy chặng A trong Studio: mở một place bất kỳ, `rojo serve`, bấm Play là chơi một trận như trước.

DM4 chặng 8 chuyển đích raid của Game Dev sang Marlow Lake. Lựa chọn Hồ Marlow ở bãi xe gửi layout `map08_new`; server riêng ưu tiên layout trên vé trận. `Workspace.RaidMap = "map08_new"` cho phép Play thẳng trong Studio và làm mặc định của place khi thiếu vé. Map1 cũ (`109272780454802`) được giữ để có thể quay lại.

## Vai của place được quyết thế nào

Mỗi file project đặt `ReplicatedStorage.PlaceRole` (StringValue) là `raid` hoặc `base`. Lúc server khởi động, `Shared/Core/Place` quyết vai (logic thuần ở `Util/PlaceRole`, test ở `tests/PlaceRole.spec.luau`):

- **Server thật** (game đã publish): PlaceId có trong `Config/Places.luau` thì theo bảng đó. Lý do: lỡ đồng bộ nhầm file project vào place khác rồi publish thì place vẫn chạy đúng vai; Output ghi cảnh báo. PlaceId không có trong bảng thì theo `PlaceRole` của file place. Không có nữa thì `fallbackRole` (`raid`).
- **Studio:** theo `PlaceRole` của file place trước, rồi bảng, rồi `fallbackRole`. Rojo serve file project nào thì chạy vai đó, kể cả khi mở place căn cứ từ Roblox.
- Server ghi vai lên thuộc tính `PlaceRole` của ReplicatedStorage; client đọc thuộc tính đó, nên hai bên luôn cùng vai.

Output lúc Play: `Server started ... place raid, N services`, `Client started ... place raid, N controllers`, và một dòng liệt kê module không chạy ở place này.

## Module chạy ở place nào

Loader (`Util/Loader`) chỉ chạy module hợp vai. Module khai báo trong bảng của nó:

```lua
local RaidService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)
```

- Không có `Places`: chạy ở mọi place (DataService, ErrorReportService, PlaceService, ErrorReportController, VersionLabelController).
- `{ "raid" }`: chỉ place trận. `{ "base" }`: chỉ place căn cứ. `{ "base", "raid" }`: cả hai (giống không khai báo, viết ra khi muốn nói rõ).
- Khai báo sai (sai tên vai, bảng rỗng) thì module không chạy, Output báo đỏ.
- **Luật phụ thuộc** (test Lune kiểm): module chạy ở place nào thì mọi module nó `require(script.Parent.X)` cũng phải chạy ở place đó. Module căn cứ không được gọi vào module chỉ có ở trận.

Vai hiện tại (GĐ2):

- Place trận: mọi Service và Controller của chặng A.
- Place căn cứ (GĐ2.1, phiếu `docs/demos/GD2.1-can-cu-khoi-xam.md`): sảnh là folder `Workspace.BaseMap` có sẵn trong place (bản Cửa Hầm, `tools/base16/README.md`); `BaseMapService` chỉ kiểm sảnh theo hợp đồng `docs/base-map.md`, không dựng gì (sảnh khối xám tự dựng của GĐ2.1 đã gỡ ngày 03/01/2027); `BaseSpawnService` sinh nhân vật sau khi hồ sơ tải xong, ở chỗ `DataService.takeSpawnPoint` chọn; `BaseLabelController` hiện tên khu và tên NPC; `RaidGateService`, `RaidGateController` cho xe. Place thiếu folder `Workspace.BaseMap` (bản dựng chỉ bằng Rojo) thì Output báo lỗi đỏ và không có sảnh (xe chỉ cần một ProximityPrompt mang tag `RaidGate`; điểm hiện là Part `Spawn_carpark`, `Spawn_starter`, `Spawn_lobby` nếu có). Sơ đồ nhìn từ trên xuống: `lune run scripts/base-sketch`.
- Chạy ở cả hai place (GĐ2.1 phần 2, GĐ2.3): các hệ của người chơi. Server: `InventoryService`, `ContainerService`, `ActionService`, `CombatService`, `ItemUseService`, `SurvivalService`, `GearVisualService`, `HeldVisualService`, `WeaponService`, `LightService`, `RepairService`, `VitalsService`. Máy người chơi: camera, di chuyển, túi đồ và lục đồ, tương tác, tầm nhìn, đèn, ô dùng nhanh, HUD trạng thái, thẻ giáp, ẩn HUD, báo ngắn, tư thế cầm. Mỗi module đọc `Place.role()` cho luật riêng của căn cứ:
  - `CombatService`: không ai gây sát thương ở căn cứ. `SurvivalService`: đói, khát đứng yên. `StatusBaseService` (chỉ căn cứ): trạng thái xấu tạm dừng, đồ y tế vẫn chữa được; HUD hiện icon xám có dấu tạm dừng.
  - `WeaponService`: ở căn cứ chỉ cầm súng và dao khi nhân vật có thuộc tính `InShootingRange`; đèn pin cầm được mọi chỗ. Khu tập bắn (GĐ2.7): `RangeService` (chỉ căn cứ) đặt `InShootingRange` theo khối tag `ShootingRange`; trong khu bắn không tốn đạn (`Shared/Systems/Range`), trúng bia tag `RangeTarget` có dấu trúng. `CombatController`, `CombatHudController` chạy ở cả hai place; ở căn cứ cụm súng và tâm ngắm chỉ hiện trong khu, phần dự trữ ghi ∞.
  - `ContainerService`: không vứt đồ, không có rương đồ rơi; Remote `TrashItem` (chỉ căn cứ) xóa hẳn món trong một giao dịch "trash". `InventoryService` ghi túi đồ vào hồ sơ mỗi 10 giây ở căn cứ (độ bền đèn đổi ngoài giao dịch).
  - `VitalsService`: máu, đói, khát lúc rút ghi vào hồ sơ (`DataService.setVitals`), áp lại khi hiện ở căn cứ và khi vào trận sau; chết thì đầy lại. Ở căn cứ mỗi lần đổi ghi lại, nên Reset hay thoát game không hồi đầy.
  - Chỉ căn cứ: `BaseHudController` (nhãn khu góc trên trái, bản vẽ GĐ2.6-4a), bảng "Vào trận" ở xe (`UI/RaidPanel`, Remote `NewRaid` ở căn cứ), báo khi hiện ra (`BaseSpawnService`, bản vẽ 4b ô 3).

## Chạy hai place trong Studio

1. Place trận: mở Marlow Lake của Extraction Dev (hoặc file thử), `rojo serve`, plugin Rojo kết nối cổng 34872.
2. Place căn cứ: mở place bắt đầu của Extraction Dev, `rojo serve base.project.json`, plugin Rojo kết nối cổng 34873.
3. Hai cổng khác nhau nên hai Rojo chạy cùng lúc được, mỗi cửa sổ Studio một place. Đừng kết nối plugin ở place này vào cổng của place kia.
4. Đưa lên game Dev: sau khi đồng bộ, File > Publish to Roblox trong từng place (Tuán bấm).

Sửa cây Rojo (thêm thư mục, đổi Lighting...) thì sửa cả hai file project: test `hai file project Rojo chỉ khác vai, tên, cổng` đỏ nếu chỉ sửa một file. CI build cả hai place và chạy `lune run scripts/check-places` để kiểm vai và code trong file đã build.

## Chuyển người chơi giữa hai place (đợt 2)

Đường đi: vào game → căn cứ → bấm cổng → trận (server riêng, một mình) → rút hoặc chết → màn tổng kết → nút "Về căn cứ" → căn cứ.

| Phần | Ở đâu |
|---|---|
| Teleport, thử lại, khóa phiên | `Server/Core/PlaceService.luau` (mọi place) |
| Logic thuần: place đích, khi nào chuyển được, server riêng, khi nào thử lại | `Shared/Core/Travel.luau`, test `tests/Travel.spec.luau` |
| Có chuyển được không | `Shared/Core/Place.travel()`; server ghi thuộc tính `PlaceTravel` lên ReplicatedStorage (trước `PlaceRole`) cho client |
| Cổng vào trận (GĐ2.1: xe ở bãi xe, ProximityPrompt tag `RaidGate`) | có sẵn trong sảnh; bấm: `RaidGateService`; chữ: `RaidGateController` |
| Nút sau trận, người vào thẳng place trận | `RaidService` (Remote `ReturnToBase`), `RaidController`, `UI/SummaryScreen` |
| Thông số TẠM (số lần thử, giây chờ) | `Config/Places.luau` |

Cách làm:

- **Khi nào chuyển:** chỉ khi place đang chạy có trong `Config/Places` và game đó đủ hai PlaceId. Studio mặc định chơi chặng A trong một place. Bật `StudioRaidTravel` trên Workspace để thử cả hai chiều.
- **Khóa phiên:** `PlaceService.send` gọi `DataService.beginTravel` ngay trước teleport (lưu hồ sơ, từ đây không đổi đồ được, server đích mở hồ sơ mà không đuổi người chơi). Hết lần thử mà không chuyển được thì `DataService.cancelTravel`: người chơi ở lại, chơi tiếp. Trước khi về căn cứ, RaidService ghi túi đồ vào hồ sơ rồi mới chuyển. Căn cứ GĐ0 chưa có túi đồ trong bộ nhớ (chỉ có trong hồ sơ), nên chiều vào trận không có gì phải ghi thêm.
- **Teleport:** `TeleportService:TeleportAsync` trong `pcall`; lỗi (kể cả `TeleportInitFailed` báo sau) thì thử lại sau `teleportRetryDelay` giây, `Flooded` thì chờ `teleportFloodedDelay`; tối đa `1 + teleportRetries` lần. `Unauthorized`, `GameNotFound` thì thôi ngay. `IsTeleporting` thì chờ lần đang chạy.
- **Mỗi trận một server riêng:** `TeleportOptions.ReservedServerId` = GUID do server tạo (`HttpService:GenerateGUID(false)`). `ShouldReserveServer`, `ReserveServerAsync`, mã truy cập là cách cũ. Về căn cứ: server chung bất kỳ của place căn cứ.
- **Không gửi gì qua TeleportData:** dữ liệu này hiện ra ở máy người chơi, không mã hóa. Server đích đọc hồ sơ. Test Lune chặn `SetTeleportData`, `GetJoinData` trong `src/`.
- **Place trận chỉ nhận người chơi trong server riêng:** `game.PrivateServerId ~= ""` và `game.PrivateServerOwnerId == 0`. Vào server công khai của place trận thì bị đưa về căn cứ, không vào trận; không đưa được thì bị ngắt với lời nhắn `place.join_from_base`.
- **Không về được căn cứ:** server gửi lại màn tổng kết, nút bấm được lại. **Không vào được trận:** người chơi đứng lại ở căn cứ, bấm cổng lại được.
- **Rời giữa trận, rớt mạng:** như cũ, cờ `inRaid` còn bật thì lần vào sau tính là chết (ở bất kỳ place nào, DataService).
- Màn chờ khi chuyển: màn tải mặc định của Roblox.
- Để thử `TeleportAsync` trong Studio, đồng bộ và lưu cả hai place với thuộc tính bool `Workspace.StudioRaidTravel = true`, rồi Play ở ExtractionDemo. Studio tải bản đã lưu của place đích. Hồ sơ, vé, căn cứ và tổ đội dùng kho có hậu tố `_StudioRaid`. Tắt thuộc tính để trở về kiểu Play một place.

## Cài đặt game Dev cần cho đợt 2

- Game Settings > Security > Enable Studio Access to API Services: để Studio dùng được DataStore thật của game Dev (Tuán đã bật 19/12/2026).
- Access Control for Places / Direct Access của place trận: chặn vào thẳng place trận từ trang web. Code vẫn tự đưa người vào nhầm về căn cứ; cài đặt này là lớp chặn thứ hai.

Nguồn: [Teleport between places](https://create.roblox.com/docs/projects/teleporting), [Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers).

# Hai place trong một game

Phiếu: `docs/demos/GD0.5-tach-hai-place.md`. Game có hai place dùng chung một bộ code:

| Place | Vai | File project Rojo | Cổng `rojo serve` | Game Dev |
|---|---|---|---|---|
| Căn cứ | `base`: server chung, người chơi vào game là tới đây | `base.project.json` | 34873 | place bắt đầu "thanhtuanse05's Place: 12162026_1", 132677191436065 |
| Trận | `raid`: mỗi trận một server riêng | `default.project.json` | 34872 | place "map", 109272780454802 |

Game Dev là experience "Extraction Dev" (Tuán tạo 19/12/2026). Hai place phải nằm trong **cùng một experience**: teleport vào server riêng và DataStore dùng chung chỉ chạy trong một experience. Căn cứ phải là place bắt đầu, vì người chơi vào game là tới căn cứ (D-027) và Roblox không cho đổi place bắt đầu của experience. Place tên "base" (109547990432000) trong experience đang để thừa. Lần đầu Tuán gửi 10790495525, 10790496116: đó là ID của hai experience riêng (EG-Base, EG-Map1), không phải PlaceId, nên không dùng.

Place trận cũng là place chạy chặng A trong Studio: mở một place bất kỳ, `rojo serve`, bấm Play là chơi một trận như trước.

## Vai của place được quyết thế nào

Mỗi file project đặt `ReplicatedStorage.PlaceRole` (StringValue) là `raid` hoặc `base`. Lúc server khởi động, `Util/Place` quyết vai (logic thuần ở `Util/PlaceRole`, test ở `tests/PlaceRole.spec.luau`):

- **Server thật** (game đã publish): PlaceId có trong `Config/Places.luau` thì theo bảng đó. Lý do: lỡ đồng bộ nhầm file project vào place khác rồi publish thì place vẫn chạy đúng vai; Output ghi cảnh báo. PlaceId không có trong bảng thì theo `PlaceRole` của file place. Không có nữa thì `fallbackRole` (`raid`).
- **Studio:** theo `PlaceRole` của file place trước, rồi bảng, rồi `fallbackRole`. Rojo serve file project nào thì chạy vai đó, kể cả khi mở place căn cứ từ Roblox.
- Server ghi vai lên thuộc tính `PlaceRole` của ReplicatedStorage; client đọc thuộc tính đó, nên hai bên luôn cùng vai.

Output lúc Play: `Server started ... place raid, N services`, `Client started ... place raid, N controllers`, và một dòng liệt kê module không chạy ở place này.

## Module chạy ở place nào

Loader (`Util/Loader`) chỉ chạy module hợp vai. Module khai báo trong bảng của nó:

```lua
local RaidService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)
```

- Không có `Places`: chạy ở mọi place (DataService, ErrorReportService, ErrorReportController, VersionLabelController).
- `{ "raid" }`: chỉ place trận. `{ "base" }`: chỉ place căn cứ. `{ "base", "raid" }`: cả hai (giống không khai báo, viết ra khi muốn nói rõ).
- Khai báo sai (sai tên vai, bảng rỗng) thì module không chạy, Output báo đỏ.
- **Luật phụ thuộc** (test Lune kiểm): module chạy ở place nào thì mọi module nó `require(script.Parent.X)` cũng phải chạy ở place đó. Module căn cứ không được gọi vào module chỉ có ở trận.

Vai hiện tại (GĐ0, tạm; GĐ2 xếp lại theo thiết kế căn cứ):

- Place trận: mọi Service và Controller của chặng A.
- Place căn cứ: `BaseMapService` dựng khối xám tạm (sàn 120 x 120 stud, một điểm sinh). Camera và điều khiển nhân vật là mặc định của Roblox. Place đã có folder `Workspace.BaseMap` thì không dựng.

## Chạy hai place trong Studio

1. Place trận: mở place "map" của Extraction Dev (hoặc file thử), `rojo serve`, plugin Rojo kết nối cổng 34872.
2. Place căn cứ: mở place bắt đầu của Extraction Dev, `rojo serve base.project.json`, plugin Rojo kết nối cổng 34873.
3. Hai cổng khác nhau nên hai Rojo chạy cùng lúc được, mỗi cửa sổ Studio một place. Đừng kết nối plugin ở place này vào cổng của place kia.
4. Đưa lên game Dev: sau khi đồng bộ, File > Publish to Roblox trong từng place (Tuán bấm).

Sửa cây Rojo (thêm thư mục, đổi Lighting...) thì sửa cả hai file project: test `hai file project Rojo chỉ khác vai, tên, cổng` đỏ nếu chỉ sửa một file. CI build cả hai place và chạy `lune run scripts/check-places` để kiểm vai và code trong file đã build.

## Chuyển người chơi giữa hai place (đợt 2, chưa làm)

Tóm tắt cách làm, chi tiết trong phiếu:

- `TeleportService:TeleportAsync` trong `pcall`, thử lại khi lỗi, nghe `TeleportInitFailed`.
- Mỗi trận một server riêng: `TeleportOptions.ReservedServerId` = GUID do server tạo (`HttpService:GenerateGUID(false)`). `ShouldReserveServer`, `ReserveServerAsync`, mã truy cập là cách cũ.
- Không gửi đồ hay tiền qua TeleportData: dữ liệu này hiện ra ở máy người chơi, không mã hóa. Server mới đọc hồ sơ (ProfileStore, khóa phiên); server cũ nhả phiên khi người chơi rời.
- Place trận chỉ nhận người chơi trong server riêng: `game.PrivateServerId ~= ""` và `game.PrivateServerOwnerId == 0`.
- `TeleportAsync` thử được trong chế độ Test của Studio (place đích mở thành một server thử mới), nhưng cần game đã publish đủ hai place.

## Cài đặt game Dev cần cho đợt 2

- Game Settings > Security > Enable Studio Access to API Services: để Studio dùng được DataStore thật của game Dev.
- Access Control for Places / Direct Access của place trận: chặn vào thẳng place trận từ trang web. Code vẫn tự đưa người vào nhầm về căn cứ; cài đặt này là lớp chặn thứ hai.

Nguồn: [Teleport between places](https://create.roblox.com/docs/projects/teleporting), [Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers).

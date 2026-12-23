# Phiếu demo GĐ2.0: Hợp đồng căn cứ, phòng riêng, rương kho

- **Mã task:** GĐ2.0
- **Người làm:** Claude (luồng "Điều phối và triển khai GĐ2")
- **Nhánh:** `claude/gd2-hop-dong`
- **Bản thiết kế đã duyệt:** không có UI hay model trong phiếu này
- **Trạng thái:** Xong 22/12/2026 (đã merge vào main). Đã duyệt (Tuán xác nhận cả GĐ2 ngày 22/12, một lần cho cả giai đoạn; phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md`)

## Mục tiêu
Chốt một lần mọi tên và kiểu mà hai luồng làm GĐ2 cùng dùng (căn cứ và vòng trận; phòng riêng và rương kho), và cho rương kho dùng lại đúng đường chuyển đồ đang có của vật chứa trong trận, để hai luồng làm song song mà không sửa cùng một file.

## Sẽ làm
- **Rương kho là lưới ô cố định** (D-012): `Util/InventoryMove` nhận vật đang mở dạng lưới ô (`containerCells`): món nằm yên ở ô của nó, thả vào ô chỉ định, gộp chồng rồi ô trống đầu tiên khi không chỉ ô, rương đầy thì không cất. Thêm dạng **chỉ lấy ra** (`containerTakeOnly`) cho hòm nhận đồ (D-018). Hàm mới `take`, `takeAll`, `put` chạy được cả hai dạng.
- **Móc nguồn vật chứa** `ContainerService.registerSource(tag, source)`: vật mang tag `Container` cùng tag của nguồn thì đồ do nguồn cấp (rương kho đọc từ hồ sơ, hòm nhận đồ), mở ngay không chờ. Vẫn dùng các Remote `TakeItem`, `TakeAll`, `PutItem`, `MoveItem`, `SplitStack`, `QuickMove`, `ContainerView` và mọi lần chuyển vẫn là một giao dịch. Sau mỗi giao dịch xong, nguồn được gọi `changed` để ghi lại vào hồ sơ.
- `ContainerView` thêm trường tùy chọn `kind`, `cells`, `slots`, `takeOnly`. Màn túi đồ hiện tại vẫn mở được rương kho (hiện dồn liền, gửi lên server đúng số ô thật); lưới ô đúng vị trí dựng sau khi bản vẽ GĐ2.6 được duyệt.
- **Giá treo bộ đồ** (bản vẽ GĐ2.6-2a, 2b, Tuán duyệt 22/12): chỗ `"rack"` trong `InventoryMove`, `MoveItem` và `QuickMove` (key là tên ô); giá mở qua cùng móc nguồn vật chứa (`SourceView.rack`); `ContainerView.rack` gửi sáu ô và đồ bên trong để xem.
- `Types`: `Vitals` (máu, đói, khát), `RoomObjectKind`, `RoomObjectDef`, `RoomAccess`, `RoomEntry`, `RoomPerson`, `StarterView`, `RackView`.
- `Data/RoomObjects.luau`: bốn món đặt trong phòng (rương kho 30 ô, bàn chế tạo, giường, giá treo) với cỡ trên lưới. Mọi số là TẠM.
- `Remotes` mới: `TrashItem` (thùng rác, D-089), `ElevatorOpen`, `ElevatorList`, `ElevatorGo`, `RoomInvite`, `RoomUninvite`, `RoomState`, `RoomMoveObject`, `BedRest`, `RackWear`, `StarterOpen`, `StarterView`, `StarterClaim`; `TrashItem` nhận cả món trong vật đang mở; `ElevatorList` mang thêm danh sách người trong căn cứ để mời.
- `Attributes` mới: `InShootingRange`, `RoomOwner`, `Resting`.
- Hồ sơ, ba trường tùy chọn (không tăng bản hồ sơ): `vitals` (máu, đói, khát mang theo người), `arrival` (lần tới hiện ở bãi xe), `racks` (bộ đồ trên giá treo). Hàm thuần `Profile.getVitals`, `setVitals`, `takeSpawnPoint`, `isNew`, `unpackCells`, `packCells`; `DataService.getVitals`, `setVitals`, `setArrival`, `takeSpawnPoint`.
- Bốn khóa chuỗi tên món đặt trong phòng (en, vi).

## Không làm trong task này
- Không có Service nào của căn cứ hay phòng: hai luồng làm dựng trên hợp đồng này. `ContainerService` vẫn chỉ chạy ở place trận; luồng căn cứ cho nó chạy ở căn cứ trong GĐ2.1.
- Không có giao diện mới. Màn rương kho dạng lưới, bảng thang máy, giá treo, thùng rác chờ bản vẽ GĐ2.6.
- Không đổi luật nào của trận. Vật chứa trong trận chạy đúng như cũ (mảng liền).

## File sẽ sửa
`src/Shared/Contracts/{Types,Remotes,Attributes}.luau`, `src/Shared/Data/RoomObjects.luau` (mới), `src/Shared/Util/{InventoryMove,Profile}.luau`, `src/Server/Services/{ContainerService,DataService}.luau`, `src/Client/Controllers/LootController.luau`, `src/Client/UI/BagScreen.luau` (chỉ kiểu `ContainerView`), `src/Shared/Localization/Strings.luau`, `tests/{InventoryMoveGrid,Profile,Data}.spec.luau`, `docs/` (phiếu này, `CHANGELOG-contracts.md`, `data.md`, `OWNERSHIP.md`).

## Cách xem (Tuán tự làm)
Việc thuần kỹ thuật: bằng chứng là CI và test. Chưa có gì mới để nhìn trong game; chỉ cần vòng trận cũ không hỏng:
1. `git checkout claude/gd2-hop-dong`, bật `rojo serve` (cổng 34872), mở place trận, Play.
2. Lục rương, xác, rương đồ rơi; kéo thả, tách chồng, chuyển nhanh, lấy hết, cất vào rương, vứt đồ: mọi thứ như trước.

## Bằng chứng đính trong PR
Output `lune run tests/run`, `luau-lsp analyze`, hai lần `rojo build`, `lune run scripts/check-places`.

## Tiêu chí đạt
- [ ] Hai luồng làm GĐ2 đọc hợp đồng và không cần đổi tên nào nữa
- [ ] Test Lune xanh: rương kho dạng lưới không mất đồ, không nhân đôi đồ qua 2000 thao tác ngẫu nhiên; hòm nhận đồ không nhận đồ cất vào
- [ ] Lục đồ trong trận chạy như trước, Output không có dòng đỏ
- [ ] CI xanh

# Sảnh căn cứ: hợp đồng khối và tag

Sảnh căn cứ (place căn cứ) được làm theo kiểu module (Tuán, 22/12/2026): thay hay sửa một phần của sảnh không làm hỏng phần khác, miễn phần mới làm cùng chức năng và mang cùng tag, thuộc tính. Không hệ nào đọc tọa độ của sảnh. Mọi hệ tìm chỗ qua **tag CollectionService** và **thuộc tính** trên khối.

- Tên tag và thuộc tính: `src/Shared/Contracts/BaseMarkers.luau`. Đây là nơi duy nhất ghi các tên này.
- Hệ tìm chỗ: `src/Shared/Util/BaseSites.luau` (điểm hiện, khu đang đứng). Phần kiểm: `src/Shared/Util/BaseMapCheck.luau`.
- Sảnh là folder `Workspace.BaseMap` có sẵn trong place căn cứ: bản **Cửa Hầm**, do `tools/base16/Build.ps1` đặt vào (`tools/base16/README.md`). `BaseMapService` không dựng gì, chỉ kiểm sảnh theo hợp đồng này lúc bắt đầu. Place dựng chỉ bằng Rojo thì không có sảnh và Output báo lỗi đỏ kèm cách dựng. Sảnh khối xám tự dựng của GĐ2.1 là map cũ, đã gỡ ngày 03/01/2027 theo lời Tuán.

## Cách thay sảnh

1. Dựng sảnh mới trong folder `Workspace.BaseMap` của place căn cứ. Có thể chỉ thay từng phần: giữ các khối khác của sảnh đang dùng, đổi từng khối.
2. Gắn tag và thuộc tính theo bảng dưới. Trong Studio: chọn khối, mở Properties, dùng mục Tags và Attributes.
3. Kiểm:
   - Trong Studio: bấm Play, xem Output. Server ghi `sảnh căn cứ: đủ khối theo hợp đồng`, hoặc liệt kê từng khối thiếu và khối sai (dòng đỏ là lỗi, dòng vàng là cảnh báo).
   - Trên file: lưu place ra `.rbxl`, rồi chạy `lune run scripts/check-base-map <file.rbxl>`. Lệnh thoát mã 1 nếu có lỗi.

## Các khối

"Bắt buộc" nghĩa là thiếu thì một chức năng chính không chạy (kiểm báo **lỗi**). "Nên có" nghĩa là thiếu thì vẫn chơi được, chỉ mất một phần phụ (kiểm báo **cảnh báo**).

| Khối | Tag | Loại | Thuộc tính | Mức | Thiếu thì |
|---|---|---|---|---|---|
| Điểm hiện ở bãi xe | `BaseSpawn` | BasePart hoặc Attachment | `SpawnKind = "carpark"` | Bắt buộc | Mọi người hiện ở gốc tọa độ |
| Điểm hiện của người mới, cạnh NPC khởi đầu | `BaseSpawn` | BasePart hoặc Attachment | `SpawnKind = "starter"` | Nên có | Người mới hiện ở bãi xe |
| Nhắc vào trận ở xe | `RaidGate` | ProximityPrompt | (chữ do code đặt) | Bắt buộc | Không vào trận được |
| Thang máy lên phòng riêng | `BaseElevator` | BasePart | | Bắt buộc | Không lên phòng riêng được |
| Chỗ người từ phòng về sảnh đứng | `BaseLobbyExit` | BasePart hoặc Attachment | | Nên có | Đứng trước mặt khối thang máy, cách mép 4 stud |
| Mốc dãy phòng riêng | `BaseRoomRow` | BasePart hoặc Attachment | | Nên có | Dãy phòng theo `Config/Room` |
| NPC nhiệm vụ khởi đầu | `StarterNpc` | BasePart | | Bắt buộc | Người mới không nhận được gói khởi đầu |
| Khối phủ khu tập bắn | `ShootingRange` | BasePart (trong suốt, không va chạm) | | Nên có | Ở căn cứ không rút súng được ở đâu |
| Bia tập bắn | `RangeTarget` | BasePart | | Nên có (khi có khu tập bắn) | Không có gì để bắn |
| Khối phủ một khu | `BaseZone` | BasePart (trong suốt, không va chạm) | `ZoneId`, `NameKey` | Nên có | Nhãn góc trên trái chỉ ghi "Căn cứ" |
| Biển tên khu hay NPC | `BaseLabel` | BasePart | `NameKey`, `LabelKind = "zone"` hoặc `"npc"` | Nên có | Không có chữ nổi |

Ghi chú:

- **Hướng:** điểm hiện, chỗ ra sảnh và mốc đứng dùng mặt trước của khối (LookVector, mũi tên xanh khi xoay trong Studio). Nhân vật đứng trên mặt khối và quay theo hướng đó. Thang máy nên quay mặt trước về phía sảnh.
- **Nhiều điểm hiện cùng loại** thì người chơi lần lượt hiện ở từng điểm. Ở bãi xe, người chơi còn được rải trong bán kính `Config/Base.spawnSpread`.
- **Khối khu lồng nhau:** người chơi đứng trong nhiều khối khu thì khối nhỏ nhất thắng. Khu tập bắn ghi "Khu tập bắn" theo thuộc tính `InShootingRange` mà server đặt khi người chơi ở trong khối `ShootingRange`.
- **`NameKey`** là khóa chuỗi trong `src/Shared/Localization/Strings.luau` (ví dụ `base.zone.carpark`), không phải chữ hiển thị. Khu mới cần thêm khóa vào bảng chuỗi (en, vi). Lệnh kiểm báo lỗi nếu khóa không có.
- **Bia:** phần trên cùng cao `Config/Base.range.headHeight` stud tính là trúng đầu.
- **Hướng mặt NPC:** thuộc tính `FaceYaw` trên khối NPC (độ quanh trục đứng, 0 là nhìn về -Z). Không có thì theo `Config/Npcs.faceYaw`. Model NPC đứng trên mặt đất ngay dưới khối, chỉ ở máy người chơi và không va chạm (`Controllers/NpcController`). NPC chỉ hiện người ở khối có `TalkRange`.
- **Phím F ở NPC:** thuộc tính `TalkRange` trên khối NPC (stud). Có thuộc tính này thì F chỉ hiện khi người chơi đứng phía trước NPC (theo `FaceYaw`), trong khoảng đó, và camera nhìn vào NPC (`Util/NpcTalk`, `Controllers/NpcTalkController`); server kiểm cùng khoảng. Không có thì theo khoảng của từng hệ như cũ.
- **Chỗ đứng của NPC ở bản 16B:** số ở `tools/base16/npc_places.luau`. Đặt vào một tệp place có sẵn: `lune run tools/base16/npc <vào.rbxl> <ra.rbxl>`. Công cụ dời quầy, khối NPC, thêm bục và vùng chặn trong folder `BaseMap/NpcPlaces`; chạy lại không đổi thêm.
- **Một khối có thể mang nhiều tag.** Ví dụ khối NPC khởi đầu mang cả `StarterNpc` và `BaseLabel` (`LabelKind = "npc"`).
- **Không có tag nào cho thùng rác.** Thùng rác nằm trong màn túi đồ, không phải khối trong sảnh.

## Phòng riêng

Phòng riêng, rương kho, hòm nhận đồ, giá treo, giường và gói khởi đầu (`RoomService`, `StashService`, `StarterService`) chỉ dùng bốn mốc của sảnh. Không hệ nào trong số này đọc tọa độ sảnh hay `Config/Base`.

| Mốc | Phòng riêng dùng để làm gì |
|---|---|
| `BaseElevator` | Gắn nhắc bấm F (mở bảng thang máy) vào mọi khối mang tag, kể cả khối thêm vào khi đang chạy. Server chỉ nhận yêu cầu khi người chơi đứng trong `Config/Room.interactRange` (8 stud, tạm) tính từ khối. Có thể có nhiều thang máy. |
| `BaseLobbyExit` | Chỗ đứng khi rời phòng về sảnh: bấm "Ra sảnh" ở thang máy trong phòng, khách bị chủ thôi mời, chủ phòng rời căn cứ khi khách còn trong phòng. Đứng trên mốc, nâng 3 stud, quay theo mặt trước của mốc. Có nhiều mốc thì lấy mốc đầu tiên tìm thấy. |
| `BaseRoomRow` | Gốc của dãy phòng. Phòng số n có tâm sàn ở gốc cộng `(n - 1) * Config/Room.placement.spacing` theo trục x. Không có mốc thì gốc là `Config/Room.placement` (0, 400, 0). Đặt mốc ở chỗ trống, xa sảnh, cao hoặc ngoài tường bao, để không ai đi bộ tới phòng được (chỉ vào bằng thang máy) và dãy phòng không đè lên sảnh. Mốc chỉ được đọc khi dựng phòng: đổi mốc khi đang chạy thì phòng đã dựng giữ chỗ cũ. |
| `StarterNpc` | Gắn nhắc bấm F (mở bảng gói khởi đầu) vào khối. Server nhận yêu cầu trong 8 stud (tạm) tính từ khối. |

- Khối trong phòng (cửa thang máy, rương, hòm nhận đồ, giá treo, giường) do `RoomService` tự dựng và tự gắn tag (`Config/Room.tags`), không thuộc sảnh. Dựng lại sảnh không cần đụng tới chúng.
- Vào game lại thì hiện trong phòng riêng: `RoomService` cấp điểm hiện cho `BaseSpawnService` (`setRoomSpawn`), không cần mốc trong sảnh.
- Cách tính chỗ đứng nằm trong `src/Shared/Util/RoomPlace.luau` (logic thuần, test ở `tests/RoomPlace.spec.luau`).

## Thông số không phải tọa độ

`Config/Base` chỉ còn các thông số dùng cho mọi sảnh: `spawnSpread`, `respawnDelay`, `range.headHeight`, `range.checkEvery`. Không còn tọa độ nào của sảnh trong code; test `tests/BaseMapCheck.spec.luau` chặn việc thêm lại.

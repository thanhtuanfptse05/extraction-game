# Phiếu demo GĐ2.2: Phòng riêng, rương kho, giường, giá treo, hòm nhận đồ, thang máy

- **Mã task:** GĐ2.2
- **Người làm:** Claude (luồng "GĐ2 phòng riêng và rương kho")
- **Nhánh:** đợt 1 `claude/gd2-phong-kho-logic`; đợt 2, đợt 3 mỗi phần một nhánh `claude/gd2-<việc>`
- **Bản thiết kế đã duyệt:** bản vẽ GĐ2.6 (Tuán duyệt cả tám bảng ngày 22/12, phiếu `docs/demos/GD2.6-ban-ve-ui.md`, ảnh `docs/design/GD2/`): bảng 1a, 1b (rương kho ở cột 3 túi đồ, hòm nhận đồ, thùng rác), 2a, 2b (giá treo), 3a, 3b (sắp xếp phòng, thang máy, mời vào phòng, giường). Phòng dùng khối xám.
- **Trạng thái:** Xong 22/12 (Đã duyệt cùng cả GĐ2 ngày 22/12; phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md`). Code ở PR 92, 95 (đã merge) và PR 106 (phòng theo mốc, module hóa). Chạy thử ba lần trong Studio: `docs/demos/bang-chung/GD2.2/chay-thu-2026-12-22.md`. Còn mở: xem mục "Còn lại khi đóng phiếu".

## Mục tiêu
Mỗi người chơi có một phòng riêng trong server căn cứ, lên bằng thang máy, sắp xếp đồ trên lưới ô, cất và lấy đồ ở rương kho, nằm giường hồi máu, treo và mặc lại một bộ đồ, lấy đồ game gửi về hòm nhận đồ; bạn bè và người được mời vào xem được.

## Luật (nguồn)
- Phòng vào bằng thang máy, bấm F hiện danh sách phòng được vào: phòng mình, phòng bạn (D-012). Bạn bè Roblox ở cùng căn cứ thấy phòng của nhau và vào chỉ nhìn; người khác thì chủ phòng mời từng người (D-089). Người được mời chỉ nhìn (D-012).
- Phòng người khác chỉ vào được khi chủ phòng online cùng căn cứ; rương của ai chỉ mở khi đứng trong phòng người đó (D-012).
- Phòng mặc định có 1 rương kho, 1 bàn chế tạo, 1 giường; dạng lưới ô, người chơi tự sắp xếp (D-018). Rương chiếm ô nên diện tích phòng giới hạn số rương (D-012, D-018).
- Rương giới hạn bằng số ô, ô giống hệt balo, đầy thì không cất thêm (D-012).
- Giường: nằm nghỉ thì máu và thể lực hồi từ từ (D-018).
- Giá treo giữ đồ thật; "Mặc" đổi cả bộ đang mặc với bộ trên giá, đồ trong balo đi theo balo (D-018, D-089, Tuán chọn câu 3 A).
- Hòm nhận đồ: game gửi đồ về, không giới hạn ô, chỉ lấy ra (D-018, D-059, D-070). Cách báo có đồ mới: để sau.
- Vào game lại thì hiện trong phòng riêng (D-089).

## Sẽ làm

### Đợt 1: logic thuần có test (nhánh `claude/gd2-phong-kho-logic`)
- `Util/RoomGrid`: đặt, dời, xoay (90 độ mỗi nấc, nấc lẻ đổi hai cạnh), không ra ngoài lưới, không chồng lấn, không chặn ô trước cửa (bản vẽ 3a), tìm chỗ trống, đặt phòng mặc định, tâm và góc xoay của món để dựng khối xám, kiểm cả phòng.
- `Util/Stash`: số ô của rương theo loại (`Data/RoomObjects`), đổi giữa dạng hồ sơ (ô khóa chuỗi) và dạng lúc mở (bảng thưa khóa số cho `InventoryMove` với `containerCells`), kiểm mọi rương (uid không nằm ở hai rương). Luật cất, lấy, gộp chồng, đầy thì không cất là của `InventoryMove` (hợp đồng GĐ2.0), không viết lại.
- `Util/GearRack`: "Mặc" đổi bộ giữa người và giá; kiểm giá. Kéo từng món giữa người, rương và giá là chỗ "rack" của `InventoryMove` (hợp đồng GĐ2.0, luồng điều phối giữ).
- `Util/RoomSession`: chỗ đặt phòng của mỗi người trong server, danh sách ở thang máy, bảng "Người trong căn cứ" (bạn bè, đã mời, chưa mời; bản vẽ 3b), mời và thu lời mời, ai đang ở phòng nào, ai được dùng đồ trong phòng.
- `Config/Room`: cỡ lưới theo bậc phòng, vị trí đồ của phòng mặc định, cỡ ô, tốc độ hồi máu của giường.

### Đợt 2: phòng khối xám, thang máy, rương kho trong game
- `RoomService` (mới, chỉ chạy ở căn cứ): mỗi người vào server căn cứ được một chỗ đặt phòng; phòng là một khối xám riêng (sàn theo lưới, tường, cửa thang máy) đặt trong một dãy cách xa sảnh. Đặt phòng mặc định khi `room.objects` rỗng và chưa có rương (hợp đồng GĐ2.0, không có cờ riêng). Nhận `ElevatorOpen`, `ElevatorGo`, `RoomMoveObject`; gửi `ElevatorList`, `RoomState`; đặt thuộc tính `RoomOwner`. Cấp điểm hiện trong phòng cho luồng căn cứ (vào game lại).
- `StashService` (mới): đăng ký nguồn vật chứa `ContainerService.registerSource` cho rương kho (`open` chỉ cho chủ phòng đứng trong phòng mình; `changed` ghi lại hồ sơ bằng `Stash.save`).
- Màn: bảng thang máy (bảng 3b), sắp xếp lưới (bảng 3a, phím B, R xoay, nhân vật đứng yên khi sắp xếp). Rương kho ở cột 3 túi đồ do luồng căn cứ vẽ trong `BagScreen` từ view của móc `ContainerService.registerSource` (kind `chest`, `mailbox`); luồng này gửi view và đặt thuộc tính `TitleKey`, `ContainerKind` trên vật.

### Đợt 3: giường, giá treo, hòm nhận đồ, vào phòng bạn
- Giường (`BedRest`, thuộc tính `Resting`), sửa theo D-100 (Tuán 23/12: "nhân vật nằm nên giường và hồi máu + thể lực các thứ nhưng chậm và ko chữa các vết thương"): bấm F luôn nằm, kể cả khi đầy máu, và đầy máu vẫn nằm. Máu hồi `bedHealthPerSecond` (TẠM 2), thể lực hồi thêm `bedStaminaPerSecond` (TẠM 2) cộng vào mức tự hồi khi đứng yên. Không chữa trạng thái xấu. Cách hiểu TẠM của luồng điều phối GĐ2: "các chỉ số khác" là thể lực; đói và khát không hồi vì giường không phải đồ ăn uống. Đứng dậy khi bấm F lại, khi di chuyển hay khi bị đưa ra khỏi phòng.
- Giá treo (`RackWear`, màn bảng 2a, 2b): một giao dịch gồm người và giá, ghi `racks[uid]` vào hồ sơ. Kéo từng món: `MoveItem`, `QuickMove` với chỗ "rack"; mở giá qua móc `ContainerService.registerSource` (kind "rack").
- Hòm nhận đồ: nguồn vật chứa `takeOnly`, list là `data.mailbox`; gắn cố định trên tường, ngoài lưới (bản vẽ 3a).
- Vào phòng bạn và mời (`RoomInvite`, `RoomUninvite`): thử với hai người.

## Thông số tạm (TẠM, chỉnh khi chơi thử)
| Thông số | Số | Ở đâu |
|---|---|---|
| Cỡ lưới phòng bậc 1 | 6 x 5 ô (bản vẽ 3a) | `Config/Room.levels` |
| Ô trước cửa thang máy (không đặt món) | cột 3, hàng 1 | `Config/Room.doorCells` |
| Cỡ một ô lưới | 4 stud | `Config/Room.cellSize` |
| Rương kho mặc định | 30 ô, chiếm 2 x 1 ô lưới | `Data/RoomObjects` (luồng điều phối giữ) |
| Bàn chế tạo, giường, giá treo | 2 x 1, 1 x 2, 1 x 1 ô lưới | `Data/RoomObjects` |
| Vị trí đồ phòng mặc định | rương (1,5), bàn (4,5), giường dọc (6,3), giá treo (1,2), như bản vẽ 3a | `Config/Room.defaults` |
| Máu hồi khi nằm giường | 2 mỗi giây (bản vẽ 3b) | `Config/Room.bedHealthPerSecond` |
| Khoảng cách giữa hai phòng trong dãy | đặt ở đợt 2 | `Config/Room` |

Dung lượng hồ sơ: lưới 6 x 5 trừ ô trước cửa lấp kín bằng rương 2 ô là 14 rương x 30 ô = 420 món, khoảng 80 byte mỗi món trong JSON, tức khoảng 34 KB, cộng các giá treo. Xa giới hạn 4 MB mỗi khóa; trung bình mỗi người dưới 1 MB. GĐ2 chưa cần trần kỹ thuật cho số rương; tính lại khi có gói mở rộng lưới phòng (GĐ8).

## Cách làm Claude theo (thiết kế không nói; Tuán đổi được)
- **Phòng nằm ở đâu:** mỗi phòng là một khối riêng trong cùng server căn cứ, đặt thành dãy cách xa sảnh; thang máy đưa nhân vật tới cửa phòng. Mỗi người một chỗ trong dãy (số nhỏ nhất còn trống), rời căn cứ thì trả chỗ.
- **Giá treo, túi đeo ngực:** túi đeo ngực và đồ trong các ngăn nó thêm lên giá cùng balo (Tuán duyệt cùng bản vẽ 2a, 22/12).
- **Giá treo, các ô:** đội đầu, giáp thân, túi đeo ngực, balo, súng 1, súng 2 (bản vẽ 2a, đã duyệt). Dao, ô an toàn, ô balo gốc (khi không đeo balo) và ngăn dùng nhanh cố định ở lại người.
- **Giá treo, kéo từng món** (luật ở `InventoryMove`, hợp đồng GĐ2.0): đúng nhóm đồ như ô trang bị; balo còn đồ hay túi đeo ngực còn đồ trong ngăn thì không lấy riêng khỏi giá, muốn lấy thì bấm "Mặc bộ này".
- **Thu lời mời:** người bị thu lời mời mà đang ở trong phòng thì về sảnh thang máy. Bạn bè vào được nhờ là bạn bè, thu lời mời không đẩy họ ra.
- **Chủ phòng rời căn cứ:** người đang ở trong phòng về sảnh thang máy, mọi lời mời của phòng đó hết.
- **Ai dùng đồ trong phòng:** chỉ chủ phòng, khi đứng trong phòng mình (mở rương, giường, giá treo, sắp xếp lưới). Khách và bạn bè chỉ nhìn.
- **Món id lạ trong rương:** nằm yên ở ô đó, không tự xóa; lúc mở rương, món ở ô hỏng hay ngoài số ô vào `orphans` của hồ sơ như đồ trên người.

## Không làm trong task này
- Chế rương mới, rương tốt hơn, nâng cấp phòng và bàn, bàn chế tạo có chức năng (GĐ4). Gói mở rộng lưới phòng, ô an toàn VIP (GĐ8). Phòng của team (clan, để sau khi game hoàn chỉnh).
- Cách báo có đồ mới gửi về hòm nhận đồ (thiết kế để sau, D-018).
- Model thật của đồ trong phòng (GĐ6). Gói khởi đầu là phiếu GĐ2.4.

## File sẽ sửa
- Đợt 1: `src/Shared/Config/Room.luau`, `src/Shared/Util/{RoomGrid,Stash,GearRack,RoomSession}.luau`, `tests/{RoomGrid,Stash,GearRack,RoomSession}.spec.luau`, phiếu này.
- Đợt 2, 3: `src/Server/Services/{RoomService,StashService}.luau` (mới; giường trong RoomService, hòm nhận đồ và giá treo trong StashService), `src/Client/Controllers/RoomController.luau` (mới), `src/Client/UI/{ElevatorPanel,ArrangeScreen,RoomHud}.luau` (mới), `src/Shared/Localization/Strings.luau` (khóa `room.`, `stash.`, chỉ thêm), `docs/DEVLOG.md` (chỉ thêm dòng).

## Cách xem (Tuán tự làm)
- Đợt 1 là việc thuần kỹ thuật: bằng chứng là test trong PR, chưa có gì mới để nhìn trong game.
- Đợt 2 (sau khi túi đồ chạy ở căn cứ): mở place căn cứ, Play; tới thang máy bấm F, thấy phòng của mình; lên phòng thấy rương, bàn, giường, giá treo khối xám; mở rương, cất vài món, Stop rồi Play lại: đồ còn trong rương; cất tới khi đầy: không cất thêm được.
- Đợt 3: nằm giường thấy máu tăng dần; bấm "Mặc" ở giá treo đổi cả bộ; hai người: bạn bè Roblox thấy phòng nhau ở thang máy, vào chỉ nhìn, không mở được rương; người lạ chỉ vào được khi được mời; chủ phòng thoát game thì khách về sảnh.

## Bằng chứng đính trong PR
Output `lune run tests/run`, `luau-lsp analyze`, `stylua --check`, `selene`, hai lần `rojo build`, `lune run scripts/check-places`. Từ đợt 2: ảnh Play trong Studio cho mỗi phần nhìn thấy được.

## Giả thuyết cần thử
- Phải lên phòng mới cất được đồ có làm việc soạn đồ giữa các trận chậm quá không.
- Lưới 6 x 5 có đủ chỗ cho người chơi sắp xếp ở đầu game không, hay chật ngay.

## Tiêu chí đạt
- [x] Test Lune xanh: lưới không chồng lấn, không ra ngoài; rương kho cất, lấy, đầy không mất, không nhân đôi đồ; "Mặc" ở giá treo không mất món nào và đổi lại thì về đúng chỗ; quyền vào phòng, mời, thu lời mời, chủ phòng rời căn cứ (CI của PR 92, 95)
- [x] Lên phòng bằng thang máy; cất và lấy đồ ở rương kho (bằng chứng bước b, d; lần 2 bước b). Rương đầy không cất thêm và đồ còn sau khi vào lại game: chỉ có test Lune, chưa thử trong Studio (Play trong Studio dùng kho giả)
- [x] Sắp xếp, xoay đồ trên lưới; món không đặt chồng lên nhau hay ra ngoài phòng được (bước g, lần 2 bước g)
- [x] Nằm giường hồi máu; "Mặc" đổi cả bộ; hòm nhận đồ chỉ lấy ra (lần 2 bước e, f, h)
- [x] Người lạ phải được mời, khách không mở được rương, thu lời mời và chủ thoát thì khách về sảnh (lần 3). Bạn bè Roblox thấy phòng nhau: chưa thử được trong Studio (người thử không phải bạn bè)
- [x] Đổi ngôn ngữ sang English: bảng thang máy, màn sắp xếp, giá treo, nhắc bấm đều tiếng Anh, không tràn (lần 2 bước j). Chưa thử ngôn ngữ thứ ba
- [x] Output Studio không có dòng đỏ từ code game (lần 3), CI xanh. Cảnh báo vàng `rbxassetid://203785492` đến từ file place, không từ repo

## Còn lại khi đóng phiếu
- Chưa thử trong Studio: rương đầy, đồ còn sau khi vào lại game với kho thật (thử ở game Dev), bạn bè Roblox thấy phòng nhau, ngôn ngữ thứ ba.
- Cần xem (lần 2): sau "Mặc bộ này", cột giữa vẫn ghi "Balo 3/6 ô" với 3 món khi trên người không còn balo; dòng gợi ý dưới nút "Mặc bộ này" khi giá trống bị cắt cuối.
- P3: tiêu đề bảng thang máy bị nút Roblox che một phần trên máy tính (lần 3). Trên điện thoại, bảng thang máy giờ thấp lại vừa màn (PR 110, kiểm 22/12 lần 3).

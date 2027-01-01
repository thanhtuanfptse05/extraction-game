> CX-056 thay phần gục và cứu NPC bên dưới. Xem [phiếu hiện hành](GD4-tich-hop-11.05.md).

# Phiếu demo GĐ5-hom-xac — Hòm xác và loot địch gục

- **Mã task:** GĐ5-hom-xac
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd5-hom-xac`
- **Thiết kế:** [Bản vẽ hòm và icon](../design/model/prop_death_case-phan-tich.png), Tuán duyệt ngày 28/12/2026
- **Trạng thái:** Đã duyệt
- **Yêu cầu:** Tuán đã xác nhận trong hội thoại ngày 28/12/2026.

## Mục tiêu

Dùng một hòm mặc định cho lính và quái NPC chết trong trận PvE. Địch còn cơ hội được cứu giữ hình dạng đang gục và có thể loot ngay.

## Sẽ làm

- 01 icon xem từ góc chéo, PNG 512 × 512 nền trong suốt theo [khung icon](../design/model/khung-icon.md). Kiểm thêm ở 62 px. Đây là icon cho mục Hòm xác của Kho Skin sau này.
- 01 model có nắp đúc bậc lõm, hai khóa gài đặt trong hốc, tay xách lõm và gân bảo vệ ôm qua các góc bo. Hộp bao Bản 4 đã duyệt là 3,2 × 2,04 × 1,16 stud (dài × sâu × cao), trần thử 1.200 tam giác, tâm đặt đáy, mặt có khóa hướng trước. Vỏ nhựa cát, gân liền màu, khóa đồng cát và khe ráp nâu sẫm. Phong cách hoạt hình nhẹ, cạnh mềm và mảng sáng tối lớn trên bề mặt trơn. Độ nổi đến từ vai hộp bo dày, gân đúc và hốc có chiều sâu. Giá trị màu và các góc khuất sẽ đo khi dựng. Vát lớn, bỏ logo, chữ, ốc li ti và phụ kiện ngoài.
- Khi hết máu, NPC còn đồng đội có thể cứu chuyển sang gục. Hết thời gian cứu hoặc không có đồng đội có thể cứu ngay lúc hết máu thì chuyển sang hòm. NPC gục không nhận sát thương trong thời gian cứu.
- Dùng bảng loot hiện hành cho lính và quái. Có thể lấy trang bị xuất hiện theo tỷ lệ hiện hành ngay khi gục. Hòm kế thừa phần đồ còn lại tại vị trí gục. Nếu được cứu, phiên loot đóng và NPC chỉ còn đồ chưa bị lấy. Giữ UID, số lượng và độ bền qua các lần chuyển. Số TẠM trong Config: 22 giây gục, 3 giây giữ cứu, 30 stud tìm đồng đội cùng nhóm và 4 stud tầm cứu, hồi 30% máu. Cùng nhóm tính theo loại NPC và khoảng cách điểm sinh.
- Tái sử dụng giao diện loot và giao dịch hiện có. Tiêu đề mới đi qua chuỗi EN/VI.

## Không làm trong task này

Kho Skin, quyền sở hữu và cửa hàng skin làm theo phiếu riêng. Luồng PvP triển khai ở GĐ7. Trong PvP, tổ đội đối địch loot được người gục hoặc hòm, trừ vũ khí cận chiến, đồ ô an toàn, đồ mác khóa và skin. Hòm dùng skin do người chết chọn, hiển thị giống nhau với mọi người. Chết khi hết giờ cứu hoặc tự bỏ cuộc.

## File sẽ sửa

- Hồ sơ và bản thiết kế trong `docs/demos/`, `docs/design/model/`, sổ quyết định và tiến độ.
- Nguồn Blender và tệp xuất của đúng một hòm trong `assets/source/` và `assets/export/`.
- Luồng địch, loot, chiến đấu và cấu hình liên quan trong `src/Server/Services/`, `src/Shared/Config/`, `src/Shared/Contracts/`, `src/Shared/Localization/` và test hồi quy trong `tests/`. Đối chiếu nhánh GĐ5 kẻ địch trước khi sửa các dịch vụ chung.
- Đồng bộ thử qua Rojo vào bản trận Dev trên dữ liệu giả.

## Cách xem

1. Trong worktree riêng, chạy `git checkout codex/tiep-quan-gd5-hom-xac`. Xem bản vẽ và icon thu nhỏ.
2. Trong bản trận thử, hạ NPC đơn lẻ. Hòm xuất hiện đúng vị trí và mở được bằng giao diện loot hiện có.
3. Trong nhóm hai NPC, hạ một NPC rồi lấy một món khi nó gục. Chờ hết giờ cứu. Kiểm hòm còn đúng phần đồ chưa lấy.
4. Lặp lại và để đồng đội cứu thành công khi cửa sổ loot còn mở. Kiểm cửa sổ đóng và trang bị vừa loot không trở lại.
5. Dùng hai client giành cùng một món ở lúc chuyển gục sang hòm. Đối chiếu hai balo và kho loot.

## Bằng chứng và tiêu chí đạt

- [ ] Ảnh render bốn góc, trên xuống đặt đầu. Ảnh cạnh bản vẽ và cạnh nhân vật chuẩn trong AssetGallery.
- [ ] Icon đọc được ở 62 px. Đo lại hộp bao, lưới và số tam giác từ tệp xuất nhập lại.
- [ ] Năm ca trên đạt trong Play hoặc có kết quả tách riêng cho kiểm tự động và Play.
- [ ] Không nhân đôi đồ ở hai client, không tạo lại món đã lấy, không loot tiếp sau khi địch được cứu.
- [ ] Chuyển English và một ngôn ngữ khác. Chữ không tràn.
- [ ] Studio Output sạch lỗi của task. Validate, Lune, StyLua, Selene, hai build Rojo và kiểm cấu hình hai place đạt trước PR.

Bài học đã đọc: workflow 474f, 7d0c, 0d39, d114, 870b, fb9a, 4fc1; model bb0c, 76a6, 9639, 8ad8, 2894.

## Kết quả bản thử 28/12

- [Icon 512 px](../../assets/export/icons/prop_death_case.png), [GLB](../../assets/export/prop_death_case.glb), [nguồn Blender](../../assets/source/prop_death_case.py), [bốn góc](bang-chung/GD5-hom-xac/model-4-goc.jpg) và [so với concept](bang-chung/GD5-hom-xac/so-voi-concept.jpg). GLB nhập lại có 1.198 tam giác, 14 mesh có UV, 3,2 × 1,16 × 2,04 stud theo X/Y/Z, không mặt suy biến hoặc cạnh hở sau gộp đỉnh.
- **Play, bản trận cục bộ dùng kho giả:** NPC lẻ hóa hòm. NPC có đồng đội gục và miễn sát thương. Client lấy đồ thật qua Remote. Khi cứu thành công, cửa sổ loot đóng. Khi hết giờ cứu, hòm giữ ô và UID món còn lại, client mở được. [Hòm trong trận](bang-chung/GD5-hom-xac/play-hom-xac.png) · [Giao diện loot](bang-chung/GD5-hom-xac/play-loot.png).
- **Kiểm tự động:** Lune 799/799, StyLua, Selene, build hai place và kiểm vai place đều đạt. Nhánh gốc chưa có `tools/validate`. Ca tranh cùng ô được kiểm với hai balo trong Lune, chưa Play hai client.
- Bản trận cục bộ dựng hòm bằng Part. GLB chưa nhập lên Roblox. Khi có bản nhập, đặt model tên `prop_death_case` trong `ServerStorage` với pivot giữa đáy để dùng mesh đã xuất. AssetGallery và ca đổi ngôn ngữ chưa đo. Place cục bộ chưa publish nên Output có cảnh báo tải một số asset sẵn có của game.

### Chỉnh model lần hai

Tuán yêu cầu “tạo lại model giống với ảnh ý, các chi tiết ở góc, các viền chìm nổi, màu sắc, các thứ để nó giống hệt ảnh model trên”. Đã dựng bốn gân cong ôm góc, nắp hai bậc, gioăng, chốt trụ và tay xách chữ U. Ảnh Play phía trên là bản Part cũ. [So sánh model mới](bang-chung/GD5-hom-xac/so-voi-concept.jpg).


### Chỉnh model lần ba

Tuán yêu cầu “bo tròn phần chân hộp, làm hốc tay xách chìm vào với chỉnh lại màu sắc và độ bóng cho giống hệt ảnh mẫu nhé. rồi là tỷ lệ, hình khối, cái độ cao, dài, rộng nó cũng phải tương tự”.

Đã thêm mặt cong ở đáy, hai hõm chân và khoét thân cho tay xách. Nâng chiều cao từ 0,85 lên 1,10 stud dựa trên góc nhìn chéo của ảnh. Tỷ lệ rộng/cao trên hình chiếu của render là 602/369, so với 960/575 ở mẫu. Màu và độ bóng phụ thuộc ánh sáng. GLB đã nhập lại bằng Blender. Ảnh Studio cũ thể hiện hòm Part.


### Chỉnh model lần bốn

Dùng ảnh mới để đối chiếu tỷ lệ, vị trí khóa và kích thước tay cầm. Dựng riêng hốc khóa, bản khóa có lòng chìm và chốt bản lề. Làm dày tay cầm, đánh dấu cạnh sắc theo góc mặt và chỉnh ánh sáng khuếch tán ở hông. Vật liệu dùng Base Color phẳng. Camera trước chéo 81 mm. Chiều sâu và chiều cao được ước lượng từ ảnh. [Bốn góc từ chính model](bang-chung/GD5-hom-xac/model-4-goc.jpg).

### Chỉnh model lần năm

Bản 5 dựng từ script Blender. Đáy thân ở Y = 0 và đáy tay xách cao hơn sàn 0.129 stud theo trục Roblox. Bốn ốp dưới ăn theo gân nắp, bốn gờ bảo vệ ôm hai cụm khóa đã thu vào giữa. Tấm giữa nắp sáng hơn rãnh. Tám vật liệu nhựa có độ nhám riêng, metallic bằng 0 và xuất một mặt. Chiều dài giảm 12% và chiều cao tăng 8% theo tỷ lệ hiệu chỉnh được gửi kèm.

Tuán chốt “duyệt bản 4.” Tệp xuất chính đã trở về Bản 4.

## Bàn giao model Bản 4 vào PvE

Tuán duyệt Bản 4 và cho tải model lên dưới tài khoản chủ game, rồi thay hòm Part trong bản thử PvE. Asset ở bước chuẩn bị tải. Studio đang mở bản local `DeathCase-Probe.rbxl`. ExtractionDemo có quyền Asset Read và Asset Write, nhưng danh sách thư mục tải lên của MCP đang trống. Chưa có mã asset Roblox hoặc lượt Play với mesh Bản 4.

| Tệp | Vai trò |
|---|---|
| `assets/source/prop_death_case.py` | Nguồn Blender tạo lại Bản 4. |
| `assets/export/prop_death_case.glb` và `prop_death_case.meta.json` | GLB tải lên và số đo theo trục Roblox. Bản 4 có 14 mesh, 1.198 tam giác, X/Y/Z 3,2 × 1,16 × 2,04 stud. |
| `src/Server/Services/DeathCase.luau` | Nhân bản `ServerStorage.prop_death_case` khi tìm được model, dựng hòm Part khi thiếu model. |
| `src/Server/Services/EnemyService.luau` | Đặt hòm tại NPC chết và chuyển kho loot còn lại. |
| `src/Server/Services/ContainerService.luau` | Giữ ô và UID, mở hoặc đóng cửa sổ loot. |
| `docs/demos/bang-chung/GD5-hom-xac/` | Render Bản 4 và ảnh Play hòm Part từ lượt thử trước. |

Khi quyền tệp được cấp, tải đúng GLB Bản 4 và ghi mã asset cùng chủ sở hữu. Chèn vào bản thử raid, kiểm hướng khóa và tay xách, đo lại kích thước và đặt pivot giữa đáy. Đặt model tên `prop_death_case` trực tiếp trong `ServerStorage`. Chạy Play với kho giả, xác nhận NPC chết sinh hòm có MeshPart và cửa sổ loot mở được. Lưu riêng bản thử cục bộ có mesh và kèm ảnh Play vào đây.



### Kiểm quyền sau khi Tuán báo đã cấp

Đã mở place trận ExtractionDemo (109272780454802) trong một cửa sổ Studio riêng và đọc trực tiếp thông tin chủ sở hữu. Place thuộc tài khoản người dùng 12054910019. Studio đang đăng nhập tài khoản 12146229636. Phạm vi Asset Read và Asset Write đã bật cho ExtractionDemo. Ở chính cửa sổ mở place trận, MCP vẫn trả về `upload_directories: []`. Cần kết nối Studio bằng tài khoản chủ và cấp Local file access trong phiên đó. Chưa tạo asset, chưa đổi hòm Part, chưa có lượt Play với mesh Bản 4.

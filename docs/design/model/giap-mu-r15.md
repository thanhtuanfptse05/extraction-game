# Giáp và mũ vừa cùng một dáng người R15

01/01/2027 · Nghiên cứu cho [GD4-giap-mu](../../tasks/GD4-giap-mu.md) · [Mặt trước](quan-su-kinh-mu/da-duyet-truoc.png) · [Sau lưng](quan-su-kinh-mu/da-duyet-sau.png)

**Đã chốt** theo [D-200 và D-201](../nhat-ky-quyet-dinh.md). Tuán duyệt hình của 12 bộ. Mỗi món phải giữ dáng và độ vừa trên mọi người. Giữ màu da, quần áo 2D và tóc nếu không vướng giáp khi tháo mũ.

**Đề xuất kỹ thuật.** Dùng một thân và đầu R15 dạng khối cố định ở cả căn cứ lẫn trận. Gắn từng phần cứng của giáp vào đúng bộ phận chuyển động. Tóc là lớp ngoại hình có thể tháo. Quản lý nó trên máy chủ, tách khỏi mô hình mũ. Chỉ áp dụng trong trải nghiệm này.

**Mức kiểm chứng.** Đã đọc mã nguồn, đo hai bộ khung có sẵn và kiểm bốn GLB cũ. Chưa dựng mẫu mới, chưa chạy Play với người chơi, chưa xác nhận độ vừa, hiệu năng hay vùng trúng đạn sau thay đổi.

## 1. Vì sao cần cùng đầu và thân

| Cách làm | Hệ quả |
|---|---|
| Giữ mọi bộ phận avatar, co giáp theo hộp bao | Cùng chiều cao vẫn có thể lệch vai, cằm và mắt. Co mũ theo tóc làm mũ to ra và kính sai vị trí. |
| Đồng nhất chiều cao và khối va chạm | Hỗ trợ di chuyển nhưng vẫn còn các hình đầu và thân khác nhau. |
| **Cố định mẫu R15, bộ phận và tỉ lệ** | Kiểm được một bộ khoảng hở cho cả 24 món. Người chơi giữ màu da và lớp áo quần 2D. Đầu đặc biệt, thân tùy biến và áo 3D sẽ không có cùng hình dáng như trên hồ sơ Roblox. |

Trong [Avatar Settings](https://create.roblox.com/docs/studio/avatar-settings), kiểu rig, bộ phận, tỉ lệ, quần áo, phụ kiện và va chạm là các thiết lập riêng. Chỉ bật Consistent Gameplay không đảm bảo vừa giáp. Không tự đổi chế độ va chạm của game.

### Số đo tại máy

Đọc bằng Lune hai tệp dưới `content/avatar` của Roblox bản `version-dad5a61e875c45b3`. Đơn vị stud, tọa độ theo trục Y cục bộ của đầu. Đây là các mẫu cài sẵn ở tư thế nghỉ, không phải số đo sau khi nhân vật thật được Roblox tạo và co giãn.

| Mẫu | HatAttachment | FaceCenterAttachment | NeckRigAttachment | Từ điểm mũ đến giữa mặt |
|---|---:|---:|---:|---:|
| characterR15 | 0,600 | 0,000 | −0,500 | 0,600 |
| characterR15DynamicHeadV2 | 0,600 | −0,094 | −0,586 | 0,694 |

Hai đầu có cùng độ cao điểm gắn mũ nhưng chênh **0,094 stud** từ đó đến điểm giữa mặt và **0,086 stud** đến điểm cổ. Đây là chênh lệch mốc, chưa phải số lệch thực của mắt. Ở mẫu đầu thứ nhất, khối Head có cỡ 2 × 1 × 1 và SpecialMesh có hệ số 1,25. Dùng kích thước Part làm đường bao mặt sẽ sai. Khi dựng phải đo vỏ đầu, vị trí mắt và góc xoay cổ trên **một** mẫu nhân vật được tạo thật trong cả hai place.

Đọc hai tệp `ExtractionGame-Base.rbxl` và `ExtractionGame.rbxl` từ bản cục bộ `Base16B-16.04`. Lune trả R15, `LoadCharacterAppearance = true`, không có StarterCharacter riêng. Đây có thể gồm giá trị mặc định của bộ đọc. Phải mở Avatar Settings và thử Play ở cả hai place vì một số mặc định không hiện qua script. Chưa xác minh cấu hình trên bản phát hành.

## 2. Tạo nhân vật và bảo toàn ngoại hình

1. Dùng cùng một đường tạo nhân vật phía máy chủ cho [BaseSpawnService](../../../src/Server/Services/BaseSpawnService.luau#L74) và [RaidService](../../../src/Server/Services/RaidService.luau#L355). Hiện cả hai tự gọi `LoadCharacterAsync()`. Giữ cơ chế chọn điểm vào, hồi sinh ở căn cứ và giới hạn sinh lại trong trận. Không tạo nhân vật mới khi chỉ thay đồ.
2. Dùng [GetHumanoidDescriptionFromUserIdAsync](https://create.roblox.com/docs/reference/engine/classes/Players#GetHumanoidDescriptionFromUserIdAsync) đọc ngoại hình theo phiên. Tạo một bản mô tả sạch từ mẫu R15 của game. Chép màu từng phần, `Shirt`, `Pants` và `GraphicTShirt`. Lấy riêng danh sách tóc qua [GetAccessories(true)](https://create.roblox.com/docs/reference/engine/classes/HumanoidDescription#GetAccessories), bao gồm cả phụ kiện cứng. Không tự sao chép toàn bộ mô tả gốc, đầu động tùy ý, tỉ lệ avatar, mũ thời trang, kính, mặt nạ, cánh, vai, balo cá nhân hoặc quần áo nhiều lớp.
3. Đặt R15 Only. Chọn một bộ ID đầu, mặt, thân và các chi cố định trên mẫu thử. Điểm xuất phát **TẠM** là các hệ số chiều cao, rộng, sâu và đầu bằng 1, BodyTypeScale và ProportionScale bằng 0. Giữ hoạt ảnh game. Đo lại sau khi Roblox áp quy tắc. [Character appearance](https://create.roblox.com/docs/characters/appearance) mô tả từng nhóm thuộc tính.
4. Dùng [LoadCharacterWithHumanoidDescriptionAsync](https://create.roblox.com/docs/reference/engine/classes/Player#LoadCharacterWithHumanoidDescriptionAsync) cho lần sinh nhân vật đó. Phương thức vẫn áp quy tắc avatar. Khi không có AvatarRules riêng đang có hiệu lực, Avatar Settings của trải nghiệm vẫn áp dụng. Kiểm tra lại hình đầu, da, quần áo và điểm gắn trên nhân vật sau tải. Không suy kết quả từ hình nộm tạo rời.
5. Đọc ngoại hình có thể chậm hoặc lỗi. Tải trước khi có thể, gộp yêu cầu theo người chơi và giữ bản cuối thành công trong phiên. Nếu không lấy được, có thể hiện tạm người chuẩn với quần áo mặc định, ghi lỗi, thử lại hữu hạn và chỉ cập nhật màu cùng áo quần an toàn. Không làm chậm việc vào trận chỉ vì tóc. Nếu bản thân quá trình sinh nhân vật lỗi, xử lý riêng để tránh bỏ người chơi trong trạng thái đã vào trận mà không có nhân vật. Không ghi thay đổi vào tài khoản hay kho.
6. Sau khi sinh, kiểm đúng nhân vật hiện tại, đã có cha, Humanoid R15, các phần cần dùng và các điểm gắn đúng chỗ. [CharacterAppearanceLoaded](https://create.roblox.com/docs/reference/engine/classes/Player#CharacterAppearanceLoaded) báo ngoại hình đã chèn trên máy chủ. Với [LoadCharacterAsync](https://create.roblox.com/docs/reference/engine/classes/Player#LoadCharacterAsync), sự kiện này có thể đến trước khi rig hoàn tất. Kiểm điều kiện thực tế cả khi đăng ký và khi có thay đổi, không chờ mù một số giây. Đo lại nếu đầu, kích thước hoặc điểm gắn thay đổi.

## 3. Tóc và phụ kiện

| Tình huống | Cách xử lý đề xuất |
|---|---|
| Đang đội bất kỳ mũ nào, kể cả mũ hở mặt | Máy chủ gỡ tóc khỏi nhân vật hiển thị trước khi gắn mũ. Không nới mũ theo tóc. Giữ trạng thái này trong lúc đổi mũ và chờ model nạp. |
| Tháo mũ, không còn vật cản | Khôi phục đúng tóc tương thích của người chơi từ bản mô tả trong phiên. Không sinh lại nhân vật. |
| Không đội mũ, đang mặc giáp hoặc đeo đồ sau lưng | Kiểm tóc với cổ, vai, dây đeo, balo và các súng đang đeo. Chỉ ẩn phần tóc vướng nếu có nhiều phụ kiện tóc độc lập. Thử hiện lại khi tháo vật cản. |
| Tóc hoặc mũ về trễ, đổi rất nhanh, vừa chết hoặc chuyển place | Kiểm lại nhân vật, phiên sinh, lần đổi trang bị và ô đầu ngay trước khi gắn. Bỏ kết quả cũ. Hủy kết nối và bản tạm của nhân vật đã rời. |

**Đánh giá tóc khi không đội mũ.** Trên bản thử R15 sạch ngoài vùng chơi, đo hình tóc sau khi gắn vào đúng đầu. Với tóc cứng có khung bao đáng tin, đưa các hộp bao về hệ tọa độ đầu. So với vùng mà cổ, vai, balo và súng quét qua khi quay đầu, cúi và giơ súng. Chuẩn bị vùng này từ các tư thế thật cho từng loại đồ. So các hộp nhỏ theo vùng khi hộp tổng quá rộng. Một lần giao hộp chỉ báo nguy cơ, chưa chứng minh tóc đã xuyên. Kiểm kỹ hơn với tóc nghi ngờ và lưu kết quả theo mẫu đầu, hình tóc, tỉ lệ, vị trí và nhóm vật cản. Tính lại khi đổi đồ, không quét mọi đỉnh mỗi khung hình.

Với tóc có biến dạng, `WrapLayer`, `SpecialMesh` có độ dời hoặc tải thiếu hình, không dựa riêng vào `Handle.Size`. Nếu chưa xác nhận an toàn khi đang mặc giáp, tạm ẩn phần nghi ngờ và thử lại sau khi có dữ liệu hoặc tháo vật cản. Cách thận trọng này có thể ẩn nhầm tóc vừa. Ghi riêng số ca đó để cải thiện. Không xóa tóc gốc vĩnh viễn, không đoán theo tên, không xóa hàng loạt Accessory. [AccessoryType](https://create.roblox.com/docs/reference/engine/classes/Accessory#AccessoryType) có trường hợp Unknown. [DataModelMesh.Scale](https://create.roblox.com/docs/reference/engine/classes/DataModelMesh#Scale) có thể thay đổi hình hiển thị mà không đổi cỡ Part.

Chỉ cho hiện phụ kiện tóc đúng nguồn đã lọc. Dựng và chuẩn bị ngoài nhân vật, khóa va chạm và truy vấn trước khi đưa vào. Khi dùng [Humanoid:AddAccessory](https://create.roblox.com/docs/reference/engine/classes/Humanoid#AddAccessory), kiểm tra mối hàn đúng đầu. Phụ kiện nhiều lớp cần kiểm riêng sau khi biến dạng. Bản sao ngoài vùng chơi không được nhân đôi đồ, giao diện hoặc hành vi avatar. Máy chủ quản lý trạng thái chung, máy người xem có thể chặn chớp tóc trong lúc đồng bộ. [LocalTransparencyModifier](https://create.roblox.com/docs/reference/engine/classes/BasePart#LocalTransparencyModifier) chỉ có hiệu lực tại một máy.

## 4. Dựng giáp theo khớp

Lấy [khung nhóm](khung-giap-mu.md) và [điểm gắn của dự án](../../../src/Shared/Contracts/Assets.luau#L55) làm mốc. Giáp, mũ và balo là ba món rời. Cặp nhẹ và nặng dùng chung chuẩn đầu, thân và khớp.

| Cụm | Gắn vào | Kiểm bắt buộc |
|---|---|---|
| Vỏ mũ, kính, tai nghe, mặt nạ và giáp hàm | Head · HatAttachment | Kính ngang mắt. Mép hàm đi theo đầu, không xuyên cổ khi xoay hay cúi. |
| Ngực, dây đeo và cổ giáp | UpperTorso · BodyFrontAttachment | Dây nằm trên thân. Chừa đường đi cho báng súng và cánh tay. |
| Hai vai bản nặng | LeftUpperArm và RightUpperArm · điểm ShoulderAttachment mỗi bên | Mỗi bên theo tay tương ứng. Thử chạy, nâng súng, nạp đạn. |
| Bụng dưới hoặc đai cần chuyển động rời | LowerTorso · WaistFrontAttachment | Dựng thử mép chồng tại eo để không hở khi xoay hoặc cắm vào đùi. Phần này là đề xuất nếu khối liền không đạt. |
| Tấm lưng tháo được | Theo thân trên, cùng độ dời đã đo | Khi mang balo, ẩn tấm lưng rời và viền của nó. Giữ phần áo lót. Kiểm hai súng, kể cả lúc chưa có balo. |

**Giới hạn của đường gắn hiện có.** [Spawner.finish](../../../src/Shared/Models/Spawner.luau#L55) tạo điểm theo tên, [Spawner.attach](../../../src/Shared/Models/Spawner.luau#L223) gỡ mối hàn trong model rồi gắn từng BasePart trực tiếp. [Shape](../../../src/Shared/Models/Shape.luau#L187) kiểm mỗi tên điểm trỏ đúng mảnh. GLB có thể có cả thân, lưng và nhiều mảnh viền cùng chuyển động. Không đưa cả tám mảnh vào như tám điểm thân độc lập. Đề xuất một mảnh gốc cho mỗi cụm chuyển động, ghép cứng viền và chi tiết phụ theo gốc sau bước gắn, hoặc gộp các bề mặt cố định lúc xuất nếu vẫn giữ được viền. Tấm lưng và viền lưng cần bật tắt được. Phải kiểm cả lúc model thật thay khối tạm. Chưa thay hợp đồng.

Giữ `CanCollide`, `CanTouch`, `CanQuery` bằng false và `Massless` bằng true trên tất cả mảnh hình, kể cả viền và tóc. [CanQuery](https://create.roblox.com/docs/reference/engine/classes/BasePart#CanQuery) khiến truy vấn không gian thông thường bỏ qua mảnh đã tắt va chạm, nên kiểm xuyên bằng tọa độ hình học hoặc bản đo riêng. Không dùng va chạm thật để đẩy mũ. [CombatService](../../../src/Server/Services/CombatService.luau#L298) nhận vùng đầu qua part Head. Đổi dáng người có thể đổi bề mặt bắn trúng so với avatar trước đây, vì vậy phải đo lại sát thương, va chạm, chiều cao mắt và ngưỡng cửa.

## 5. Điểm cần sửa khi triển khai

- **12 giáp và 12 mũ đang trỏ tới 14 mã model.** Ví dụ [GT3 và GT4](../../../src/Shared/Data/ItemGroups/CatalogGD4.luau#L560) cùng dùng gear_armor_t3. Tách ánh xạ từ nguồn sinh, giữ ID vật phẩm. [Icon](../../../src/Shared/Models/Icons.luau#L146) đã phân biệt biến thể. Đối chiếu model trên người, dưới đất và trong kho.
- **Có thể gắn nhầm hoặc bỏ sót khi nhân vật chưa đủ phần.** [GearVisualService](../../../src/Server/Services/GearVisualService.luau#L102) đưa model vào nhân vật trước khi gắn. [findAttachment](../../../src/Shared/Models/Spawner.luau#L192) có thể tìm tiếp trong cả phụ kiện hoặc chính món đang gắn khi thiếu điểm. Với đồ mặc, chỉ tìm trên phần cơ thể chỉ định. Nếu thiếu thì hoãn hiển thị và thử lại đúng lần sinh. Không coi danh sách đồ chưa đổi là đã gắn xong. Hủy kết quả nạp chậm khi người chơi đã đổi đồ.
- **Camera khi ngắm.** [CameraController](../../../src/Client/Controllers/CameraController.luau#L340) chỉ ghi độ mờ khi giá trị đổi. Mảnh mới có thể lọt vào góc ngắm. Áp chế độ hiện tại cho mảnh vừa tới, phối hợp với Inspect và [VisionController](../../../src/Client/Controllers/VisionController.luau#L167). Khi bỏ ngắm, không làm hiện tóc đang bị ẩn hoặc người chưa được phép thấy.
- **NPC dùng cùng đường gắn.** [Lính](../../../src/Shared/Data/Enemies.luau#L26) có hệ số 0,96, 1 và 1,06. Không áp cơ chế ngoại hình người chơi lên NPC. Thử riêng các cỡ lính và chỉ điều chỉnh cụm trang bị theo số đo của chúng khi cần.

## 6. Kết quả đo bốn GLB cũ

Đo bằng Blender qua local-asset-3d trên tệp ở [nguồn cũ](../../../assets/source/giap-mu/). Các số này dùng để hiểu cấu trúc hiện có. Không dùng kích thước bao ngoài làm khoảng trống trong mũ.

| Mã cũ | Cụm tính cả viền | Tam giác chính + viền | Cạnh non-manifold phần chính, trước → sau gộp đỉnh trùng |
|---|---|---|---|
| q3ag | 4 mảnh, thân và lưng | 1.670 + 1.559 | 3.690 → 334 |
| q3bg | 8 mảnh, thêm hai vai | 3.189 + 3.206 | 6.533 → 419 |
| q3am | 2 mảnh, mũ | 1.612 + 1.453 | 3.606 → 134 |
| q3bm | 2 mảnh, mũ | 2.105 + 1.949 | 4.743 → 265 |

Các tệp nhập lại được và nằm dưới trần tam giác TẠM. Cả bốn vẫn có cạnh mà số mặt kề khác hai sau khi gộp đỉnh trùng, cần kiểm từng mảnh chính trước khi tái sử dụng. Không suy ra lỗi xuyên từ chỉ số này. Viền lật mặt được kiểm riêng. Log ở `build/giap-mu-kiem-tra-r15/`, gồm `r15-check.log`, `place-check.log`, `parts.json` và `verify.json` từng món.

## 7. Cách xác nhận mẫu đầu tiên

1. Đo cùng một nhân vật chuẩn trong Base và Raid. Lưu kích thước, điểm gắn, ảnh trước, bên, sau và vị trí mắt. Thử tài khoản có thân khối, cao gầy, thấp rộng, đầu động, đầu đặc biệt và avatar gốc R6. Khi vào game mục tiêu vẫn là R15 như nhau.
2. Dùng GT3, GT4, MU3, MU4. Kiểm cả 9 trạng thái khi mỗi ô có thể trống, nhẹ hoặc nặng. Chụp cả hai phía với hai máy khách. Đổi tóc ngắn, tóc dài, nhiều tóc, tóc nhiều lớp, mũ cá nhân, kính, cánh và áo khoác phồng. Giữ đúng màu da và trang phục 2D, không nhân đôi tóc.
3. Quay đầu hết biên, cúi, đi, chạy, ngắm, nạp, gục, hồi sinh, áp sát tường, thay balo, cất và rút hai súng. Thử phụ kiện về trễ, mũ tải lỗi, đổi mũ liên tiếp, chuyển căn cứ sang trận. Mọi khung hình kiểm đều không có tóc lọt vỏ mũ, kính lọt mắt, cổ cắt hàm, vai xuyên súng hay đồ cũ lưu lại.
4. So cùng tư thế có và không có giáp. Tia vào đầu, thân và sát mép giáp phải giữ đúng phần cơ thể, phân biệt thay đổi hấp thụ sát thương theo trang bị. Kiểm FPS và số mảnh trên điện thoại thật.
5. Sau mẫu đầu, kiểm 12 × 12 cách phối mũ và giáp, 24 trường hợp chỉ mặc một món và một trường hợp trống, tổng 169 trạng thái trước khi tính balo. Ưu tiên mũ có hàm sâu nhất với cổ giáp cao nhất. Dùng lỗi lớn nhất từng tư thế để chỉnh hình, không nới đồng loạt cả dòng.

**Bước tiếp theo** là bản phân tích vừa người cho cặp cấp 3. Mẫu 2D đã duyệt. Bản phân tích, model, icon và chạy thử trong game là các bước riêng.

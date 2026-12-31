# 15.03 · CX-074 · Icon 2D cho súng, phụ kiện và vật phẩm thiếu ảnh

**Đã duyệt phạm vi · Đã duyệt mẫu · Đã duyệt bộ icon · Đã duyệt 20 súng ngang · Chờ duyệt Raid và cửa hàng** · Codex · codex/tiep-quan-gd4-tich-hop · nền f09adeea · [Sổ](../tasks/GD4-tich-hop.md) · [Khung B đã duyệt](../design/model/khung-icon.md)

## 31/12 · Sau e5df52ad · Chờ duyệt tương phản súng

Nét sáng và tối quanh các rãnh bị nhấn hai lần. Giảm mức tăng độ sáng cục bộ ở bước ghép lớp còn một nửa và giảm lọc tăng nét khi đóng gói riêng cho mã wpn_. Giữ viền 5,5 px và kích thước. So 1.024 ảnh đã đóng gói với e5df52ad, chỉ 80 bản súng thay đổi, kênh alpha giữ nguyên. Tổng chênh lệch độ sáng tuyệt đối giữa các pixel liền kề ngang và dọc có alpha từ 250 giảm 27,3–27,9% theo nhóm kích thước.

Studio Base cô lập, 80 bản giải mã đúng cỡ trên từng cấu hình. Hàng giữa để đối chiếu với vật phẩm và phụ kiện. Cửa hàng dùng giá thử.
- PC [trước](../design/GD4/ui15/icon82/Before82PC.jpg) · [sau](../design/GD4/ui15/icon82/After82PC.jpg) · [shop](../design/GD4/ui15/icon82/Guns82ShopPC.jpg)
- iPhone 7 mô phỏng [trước](../design/GD4/ui15/icon82/Before827.jpg) · [sau](../design/GD4/ui15/icon82/After827.jpg) · [shop](../design/GD4/ui15/icon82/Guns82Shop7.jpg)
- iPhone 17 Pro mô phỏng [sau](../design/GD4/ui15/icon82/After8217.jpg) · [shop](../design/GD4/ui15/icon82/Guns82Shop17.jpg)

## 31/12 · Sau b5c2266d · Chờ duyệt

- Giữ nét và viền đã duyệt. Kiểm ảnh nhỏ và lớn của 538/538 ID, 40 biến thể súng ngang và 18 icon phòng và cảm ứng trên mỗi cấu hình. Không gặp ảnh trống hoặc cắt trong lượt kiểm. Đã thử 16 trường hợp số đạn và 32 lượt vẽ điểm rút sát rìa trên mỗi cấu hình.
- Raid dành riêng chỗ cho số đạn và số lượng, chừa lề viền túi, giữ dấu rút trong bản đồ nhỏ. Dời thông báo rút và gục khỏi nút Ping. Ẩn các nút không dùng khi theo dõi và tổng kết. Tăng cỡ chữ tổng kết.
- Shop dùng ba khung cả khi giỏ trống. Màn nhỏ dùng 3 × 2 ô hàng mỗi trang, giỏ hiện ba dòng và cuộn đến cuối khi dựng lại. Màn bán dùng cùng bố cục. Không đổi giao dịch.
- Roblox Studio Play trên PC 1088 × 548, iPhone 7 và 17 Pro mô phỏng ngang. Dùng dữ liệu thử cô lập và gọi trước các trạng thái UI. Giá minh họa. Chưa chạy trận trọn vẹn hoặc giao dịch thật trên máy vật lý.
- 914/914 test đạt, StyLua và Selene đạt, Rojo build Base và Raid đúng vai, xuất 1.777 khóa.

[Shop PC](../design/GD4/ui15/raid81/BuyPC.jpg) · [Giỏ trống](../design/GD4/ui15/raid81/Empty17.jpg) · [Giỏ 5 món](../design/GD4/ui15/raid81/Cart7.jpg) · [Vật liệu](../design/GD4/ui15/raid81/Materials17.jpg) · [Toàn bộ ảnh](../design/GD4/ui15/raid81/)

## 31/12 · Bản viền mảnh sau 886e22cb · đã duyệt

[Trước và sau](../design/GD4/ui15/icon80/compare.png) · [Ảnh thử Studio](../design/GD4/ui15/icon80/) · [20 súng PC](../design/GD4/ui15/icon80/GunsPC.jpg) · [20 súng Mobile](../design/GD4/ui15/icon80/Guns7.jpg)

- Dựng lại 136 PNG từ lớp render, viền 13 xuống 5,5 px ở khung 640. Giữ chi tiết bên trong, tăng tương phản, lọc viền cũ khi đóng gói hình kiểu B. Bản nhỏ 64 px và 144 px ngang, bản lớn 160 px súng, 208 px vật phẩm và 256 px ngang. Số kỹ thuật TẠM. Ưu tiên đường ảnh này trên cả hai nền tảng, ảnh đã tải lên dự phòng. Thay các thông số bộ đầy đủ trước. Mô-đun dữ liệu khoảng 28,85 MB trước nén place. Cần đo chi phí tải và bộ nhớ trên máy thật.
- Tăng khoảng cách số lượng khỏi ảnh, bỏ số đạn và độ bền giả trên công thức, giảm mờ súng dự phòng. Đổi hai ô súng, thử 0, 25 và 400 viên, không chồng chữ lên ảnh trong 18 lượt.
- Base Studio tách kho dữ liệu, PC, iPhone 7 và 17 Pro mô phỏng cảm ứng. Trên từng cấu hình có 538/538 mã ở cỡ nhỏ và lớn, 20 khẩu đủ hai góc. Dùng dữ liệu thử gọi trực tiếp giao diện túi và thẻ chi tiết, rương, hòm thư, giá, loot, đồ khởi đầu, giao dịch, chế tạo, thang máy, xây phòng, sắp phòng, cửa hàng súng, vật liệu, bán đồ, bản đồ, trạng thái và HUD. Kiểm thêm đồ Dev và chỉnh súng chỉ trên PC. Các ảnh shop có hàng trộn để thử nhiều loại. Ảnh HUD và bảng súng là khung thử riêng. Đo ảnh đã gán, kích thước và cắt khung cha trực tiếp, xem các ảnh đại diện. Chưa thử mọi thao tác, bản đồ Raid thật, thiết bị thật hay bản phát hành.
- 914/914 bài đạt, StyLua và Selene đạt, build Base và Raid đúng vai, 1.777 khóa. Đã trả mô phỏng mặc định và xóa bản tạm. Chưa publish.

## Đối chiếu trước khi làm

Đếm bằng Lune trên 540 định nghĩa Items.list. Kiểm đường ảnh tĩnh của BagScreen theo Icons.itemImage, Catalog và Icons.image. Số thiếu ảnh tĩnh không đồng nghĩa mọi ô trắng.

| Nhóm | Phát hiện | Sẽ làm |
|---|---|---|
| 20 súng | BagGunIconData có 19 ô 192 px, thiếu M134. Bảng chỉ dùng trong Studio. Ở đường dự phòng 20 súng chia 6 hình mẫu. AK-47, M4A1, AUG và SCAR-L cùng dùng wpn_rifle_sample. | 20 ảnh từ từng model đang dùng, đúng bộ mặc định GunLoadout, khóa theo ID súng. Giữ xem trước 3D riêng cho bàn chỉnh súng. |
| 86 phụ kiện | Có thể hiện qua GunPreview trong túi, thiếu đường ảnh tĩnh. | Từng ID có ảnh đúng món tháo rời. Đối chiếu các biến thể lưới chung, không chụp cả súng thay phụ kiện. |
| 2 mã cũ | gear_flashlight và gear_headlamp vẫn được Items nạp từ Lights. [D-117 và D-118](../design/thiet-ke-hop-nhat.md#L292) bỏ đèn pin, đèn gắn súng, mũ đèn và nhìn đêm. | Loại khỏi phạm vi icon. Chưa thay dữ liệu game. |
| 5 món cần đối chiếu | item_meat, item_bone, item_teeth, item_room_bed_basic, item_room_rack_basic. Giường và giá có hình vẽ UI riêng. | Bổ sung ảnh đúng món hoặc nối lại ảnh đã có. |
| Các ID còn lại | Có đường ảnh nhưng có thể dùng tạm, ví dụ thiết bị tín hiệu dùng USB, cuốc và xẻng có thể nhận hình dao theo model. | Rà trùng sai, ảnh tạm, nguồn ảnh không tải được và ưu tiên ảnh riêng theo ID. Giữ ảnh chuẩn đã duyệt. |

## Mẫu đối chiếu

Ảnh dự phòng hiện tại của nhóm súng trường

![Ảnh súng trường cũ](../../assets/export/icons/wpn_rifle_sample.png)

Phong cách B đã duyệt

![Ảnh neo kiểu B](../design/model/khung-icon-mau.png)

[Mở trang thử độc lập](../design/GD4/ui15/icon79/index.html)

![Mẫu](../design/GD4/ui15/icon79/preview.png)

3 súng và 3 phụ kiện từ GLB của game, kể cả [AK-47](../../assets/export/sung/ak_47.glb). Xương là mẫu minh họa Q2 theo [danh mục](../design/GD4/danh-muc/do-suu-tam.md), không xuất model vào game. Thêm 2 góc ngang. Tất cả 9 PNG RGBA 512 còn ít nhất 23 px lề. Chrome mô phỏng 912 ×1, 360 ×3, 844 ×2, mỗi khổ thử 40/48/62/96/128/192 px và hai nền. Kiểm ảnh tải đủ, khung, nhãn và mở ảnh lớn. Trang báo khi ô cần hơn 512 pixel vật lý. Chưa đo trong Roblox hoặc máy thật.

Tái tạo từ gốc repo với thư mục build, Blender 5.3, Python có numpy, scipy, Pillow.

```
lune run tools/icons/sample79
blender -b --factory-startup --python-exit-code 1 -P tools/icons/render79.py --
python tools/icons/proof79.py
```

StyLua và Selene đạt. Lune 912/912. Kho chưa có tools/validate. Tuán đã duyệt 7 mẫu. Tiếp tục toàn bộ thư viện.

## Tiêu chí và bằng chứng

- PNG gốc 512 × 512 trong suốt, viền #26293D, bóng chia mảng, giữ màu và chi tiết nhận dạng. Không gắn chữ, nền hay cấp hiếm vào ảnh.
- Đọc được ở 62 px trên nền sáng và tối, ô súng ngang không kéo méo, không cắt nòng, báng hay viền. Kiểm trên PC và HUD cảm ứng.
- Xuất bảng đối chiếu 540 ID, ảnh nguồn và ảnh thực tế. Kiểm túi, shop, kho, loot, HUD và các màn dùng chung. Đo riêng Studio và đường ngoài Studio, không báo đạt quyền tải khi chưa kiểm.
- Chạy kiểm dữ liệu, Lune, StyLua, Selene, build Base và Raid. Không thay model, chỉ số, luật chơi, bản đồ hay publish. Không tự tải ảnh lên Roblox khi chưa được phép.

## Phạm vi tệp dự kiến

tools/icons/, tools/economy/xuat-icon-studio.py, assets/export/icons/, src/Shared/Models/Icons.luau, src/Shared/Models/UploadedIcons.luau, src/Client/UI/, các chỗ gọi ảnh trong src/Client/Controllers/, tests/, phiếu, bản vẽ, bằng chứng và sổ tiến độ. Tuán duyệt mẫu và nghiệm thu.

## Bộ đầy đủ · 31/12/2026

[136 PNG](../../assets/export/icons/cx074) · [Bảng xem nhanh](../design/GD4/ui15/icon79/all.png) · [Ánh xạ 538 mã](../design/GD4/ui15/icon79/items.json) · [PC](../design/GD4/ui15/icon79/PC.jpg) · [iPhone 7](../design/GD4/ui15/icon79/iPhone7.jpg) · [iPhone 17 Pro](../design/GD4/ui15/icon79/iPhone17.jpg)

- 20 súng mỗi khẩu có bản chéo và ngang, 86 phụ kiện theo AttachmentItems.visual. Băng M134 hiện cả bộ nguồn đi kèm. 10 hình bổ sung gồm thịt, xương, răng, giường, giá, thiết bị tín hiệu, ba sách XP và một biểu tượng bản vẽ. 20 mã bản vẽ dùng chung hình. 42 mã đạn dùng sáu hình theo loại. Không làm đèn đã hủy. Tất cả 136 PNG mới là RGBA 512, còn lề trong suốt.
- 538 ID dùng 483 khóa ảnh, cộng 20 góc ngang, 18 hình điều khiển và phòng. Bỏ 9 atlas xem trước cũ. Tạo trang nén Zstd từ RGBA, giải mã theo nhu cầu. Cỡ TẠM 128 px cho ô thường, 192 cho súng vuông, 256 cho góc ngang, bộ nhớ đệm giữ 24 ảnh gần đây. Dữ liệu module khoảng 11 MB trước nén place. Ngoài Studio ưu tiên ảnh đã tải lên khi có mã riêng, ảnh mới dùng EditableImage. Chưa kiểm quyền, bộ nhớ hoặc chất lượng tải trên client phát hành. Chưa tải lên hoặc publish.
- Đã sửa ảnh rìu và xẻng lẫn với dao, số đạn che báng, ảnh mờ HUD và việc dựng 3D đè ảnh phụ kiện. Giữ trình xem 3D riêng. Studio Base bản QA PlaceId 0, StudioTestNoSave bật, StudioUseRealData tắt. PC 1088×548 và cảm ứng iPhone 7, iPhone 17 Pro. Mỗi cấu hình chạy BagScreen.viewOf 538/538, 20/20 góc ngang. Dùng U.ItemSlot từng nhóm 50, 538/538 có ảnh trong khung. Ảnh chụp là bảng thử 27 ô dùng Cell và U.ItemSlot trên HUD. Chưa đi từng màn riêng hoặc đo điện thoại thật. Đã dừng Play, trả mô phỏng về mặc định, dọn bản QA.
- StyLua, Selene, 914/914 bài Lune, Rojo Base và Raid, check-places 64 module mỗi place, export-localization 1777 khóa. Repo chưa có tools/validate.

### Tạo lại từ thư mục gốc

Dùng thư mục build trống phần icons79 nếu cần render lại hết. Bước all dùng lại các lớp đã có light.png. Trang HTML độc lập nằm trong build/review79.html sau bước cuối.

```
lune run tools/icons/sample79 all
blender -b --factory-startup --python-exit-code 1 -P tools/icons/render79.py -- all
python tools/icons/compose79.py
python tools/economy/xuat-icon-studio.py
python tools/icons/review79.py
```

## 31/12 · Mẫu màu theo ảnh Tuán gửi · Chờ duyệt

[6 khẩu ngang, có hàng 100 px](../design/GD4/ui15/icon83/mau-ngang.png). Dùng mesh và vị trí lắp của game, tô mảng kim loại tím than và gỗ nâu ấm. Chưa đổi dữ liệu game. Tái tạo từ gốc repo với build/all79.json của sample79, chạy Blender nền với geometry83.py trong thư mục mẫu, rồi mở proof83.html ở 980 × 640.

## 31/12 · Đổi bảng màu · Chờ duyệt

Tuán nhận xét bản trước quá tối. So cùng hình khối, góc ngang và hàng 100 px trên [A · Thép xanh](../design/GD4/ui15/icon84/thep-xanh.png) và [B · Thép bạc](../design/GD4/ui15/icon84/thep-bac.png). Mỗi bản có tệp HTML cùng tên dùng chung dữ liệu hình học từ geometry83.py. Chưa thay icon trong game.

## 31/12 · Titan hai tông và gỗ sồi · Chờ duyệt

[6 mẫu và hàng 100 px](../design/GD4/ui15/icon85/titan-soi.png). Chỉ tham khảo màu. Đã so dữ liệu đỉnh và tam giác của cả sáu khẩu với mẫu 83, trùng hoàn toàn. Chạy Blender với geometry85.py từ gốc repo có build/all79.json rồi mở titan-soi.html ở 980 × 640. Chưa thay atlas trong game.

## 31/12 · Kim loại sáng và thép Parkerized · Chờ duyệt

[6 mẫu và hàng 100 px](../design/GD4/ui15/icon86/park.png). Thay xám titan bằng kim loại sáng và thép #525964, giữ bảng màu gỗ và dùng lại hình học của icon85. Mở park.html sau khi chạy geometry85.py. Chưa thay trong game.

## 31/12 · Vẽ lại dáng súng 2D · Chờ duyệt
[Sáu mẫu và hàng 100 px](../design/GD4/ui15/icon87/mau.png) · [Nguồn SVG trong HTML](../design/GD4/ui15/icon87/mau.html). Vẽ riêng dáng từng khẩu thay cho chiếu trực tiếp mesh. Dùng bảng màu tham chiếu mới. Chưa thay icon trong game.
31/12 · [Mẫu 87](../design/GD4/ui15/icon87/sample.png) · [Nguồn SVG](../design/GD4/ui15/icon87/sample.html) · Vẽ lại đường bao theo đặc trưng từng khẩu. Kiểm bản xem trước 100 px trên trình duyệt. Chờ duyệt trước khi tích hợp.
Mẫu AK riêng [lớn](../design/GD4/ui15/icon88/ak.png) và [100 px](../design/GD4/ui15/icon88/ak100.png). Dùng build/guns85.js do geometry85.py xuất, chạy node docs/design/GD4/ui15/icon88/render.cjs từ gốc dự án. Chờ duyệt.
AK · [Tô theo vật liệu](../design/GD4/ui15/icon89/ak320.png) giữ hình mẫu 88. Chạy node docs/design/GD4/ui15/icon89/render.cjs với cùng dữ liệu hình học. Chờ duyệt màu.
Mẫu 90 dùng cùng nền Parkerized cho thân, nòng và cụm nối. [Xem 320 px](../design/GD4/ui15/icon90/ak320.png). Chạy node docs/design/GD4/ui15/icon90/render.cjs với build/guns85.js.
AK 91 · Chiếu trực giao dọc trục X, không xoay model. [320 px](../design/GD4/ui15/icon91/ak320.png) · [100 px](../design/GD4/ui15/icon91/ak100.png). Từ gốc repo với build/all79.json, chạy Blender nền với geometry91.py rồi chạy render.cjs trong thư mục icon91 bằng Node.

## 31/12 · Bộ 92 · Đã duyệt và tích hợp

[20 khẩu](../design/GD4/ui15/icon92/proof.png) · [Ô nhỏ](../design/GD4/ui15/icon92/compact.png). Giữ quy trình bộ 82, dùng camera trực giao ngang trục X, không xoay model. Pha màu tham khảo trên vật liệu gốc. Giữ màu đặc trưng AUG, AWM, SCAR-L. 20 PNG trong suốt đều có lề. Bảng mẫu được duyệt. Từ gốc dự án với build/all79.json chạy Blender nền với profile.py rồi chạy compose.py và sheet.py của icon92. Mở proof.html 1280 × 416 và compact.html 620 × 224.

Sau khi Tuán chốt, chép 20 wpn_*.png từ icon92 vào assets/export/icons/cx074 và chạy python tools/icons/pack79.py. Mỗi khẩu chỉ có một góc, hai cỡ 144 và 256 px. Khóa _wide trỏ về cùng dữ liệu. 538 ID, 984 ảnh. Chạy 914/914 test, StyLua, Selene, build Base và Raid đúng vai, xuất 1.777 khóa. Studio Base cô lập, thử shop và thanh vũ khí với dữ liệu giả, 20 khẩu trên mỗi cấu hình. [PC](../design/GD4/ui15/icon92/ShopPC.jpg) · [iPhone 7](../design/GD4/ui15/icon92/ShopPhone7.jpg) · [iPhone 17 Pro](../design/GD4/ui15/icon92/ShopPhone17.jpg). Chưa thử máy thật hoặc publish.

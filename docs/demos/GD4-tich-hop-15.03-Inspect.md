# 15.03 · CX-073 · Thẻ tương tác và Inspect

**Đã duyệt** · Tuán duyệt thẻ và nút mắt theo bản 585959f9 · Codex · codex/tiep-quan-gd4-tich-hop · nền fbc9afe8 · [Sổ](../tasks/GD4-tich-hop.md) · [CX-073](../design/quyet-dinh-moi.md) · [Mẫu C](bang-chung/GD4-15.01/ShopB.jpg)

## Cách xem

Mở [bản vẽ HTML](../design/GD4/ui15/inspect.html) trong trình duyệt, chọn Mobile hoặc PC, EN hoặc VI, rồi chọn loại món. Các nút trong thẻ là hình minh họa. Chữ nền là ảnh chụp Studio. Đây là mô phỏng trước triển khai. Ảnh Play ở cuối phiếu.

- [Súng trên điện thoại](../design/GD4/ui15/InspectGunMobile.png) · [PC](../design/GD4/ui15/InspectGunPC.png) · [Nút mắt trên HUD](../design/GD4/ui15/InspectHudMobile.png)
- [Đồ cấp 7 trên điện thoại](../design/GD4/ui15/InspectCrownMobile.png) · [PC tiếng Việt](../design/GD4/ui15/InspectCrownPC.png) · [Món thường](../design/GD4/ui15/InspectWaterMobile.png)

## Hiện trạng trước khi sửa và phương án đã duyệt

BagInfo dùng nút Kit cũ. Không có Inspect trong danh sách thao tác thẻ món. PC có phím I cho súng, Touch chưa có nút. GunAnimController chặn khi còn cửa sổ mở. Có 14 GLB và kịch bản mẫu tại tools/models/bac7/xem/dien.js, chưa thấy luồng khoe đồ cấp 7 trong mã chạy.

- Đổi thẻ chọn món và các nút tương tác trên PC và mobile theo mẫu C. Vị trí cạnh ô, tự đổi phía ở mép, ưu tiên giữ nguyên ô đã chọn và nút đóng. Hai cột, nút chính vàng, nút phụ sáng, vứt hoặc xóa đỏ. Vùng chạm mục tiêu từ 44 px. Không đổi điều kiện dùng, tách, lấy, trang bị, phụ kiện, vứt hay xóa. Giữ xác nhận xóa. Giữ các dòng số và lý do khóa theo từng loại.
- [Súng](../design/GD4/hoat-anh-sung.md) đang cầm có Inspect trên thẻ. Thẻ đóng túi trước khi gọi đúng thao tác I. Với súng chưa cầm, giữ nút trang bị, không tự đổi súng. HUD cảm ứng có nút mắt 50 px phía trên cụm ngắm, chỉ khi đang cầm súng. Bấm lại để dừng. Giữ điều kiện chặn khi nạp, lăn, chạy, ngắm hoặc đang mở UI.
- [14 món sưu tầm cấp 7](../design/GD4/danh-muc/do-suu-tam.md) trong túi của mình có Inspect. Không hiện cho đồ thường, đồ chưa lấy hay mọi món khác chỉ vì cùng bậc. Dùng động tác riêng của từng món theo tài liệu, không tiêu hao. Người gần thấy, khóa bắn, hủy khi chạy nhanh, lăn, đổi súng hoặc trúng đạn. Kiểm tra duyệt hoạt ảnh riêng trước khi đưa vào Roblox.
- Nền PC 1360 × 685 và mobile 784 × 360 lấy từ các ảnh game có sẵn. Kiểm bản vẽ HTML 3 loại × 2 màn × 2 ngôn ngữ, không tràn nút hoặc thẻ. Các số trên thẻ là minh họa, bản chạy lấy dữ liệu hiện hành.

## Phạm vi và nghiệm thu sau duyệt

Dự kiến sửa src/Client/UI/BagInfo, BagScreen, Touch, controller túi và cảm ứng, chuỗi dịch EN/VI và tests. Dùng lại thao tác súng hiện có. Tách phần đưa động tác cấp 7 vào game, kiểm quyền sở hữu và đồng bộ server theo hợp đồng trước khi nối. Không publish, không sửa map hoặc thay luật. Chưa duyệt hoạt ảnh mới qua phiếu này.

- [ ] Kiểm đủ 14 mã và súng trong Base và Raid. Kiểm món thường, món người khác, trạng thái khóa, hủy và không mất đồ.
- [ ] PC và mobile EN/VI, kiểm vùng an toàn, góc màn, nút đóng, kéo thả và đổi kiểu nhập. Không che nút ngắm, bắn, nạp, không hiện Dev.
- [ ] Đo hai người với kho giả cho phần khoe đồ. Ảnh Play đặt cạnh bản duyệt, kiểm log, hai build và bộ kiểm dự án. Ghi riêng phần chưa đo máy thật.

## Triển khai
[Khung 14 món](../design/model/khung-do-bac-7.md) xác nhận đã duyệt bản diễn. Dùng GLB và kịch bản đã có. Phạm vi bổ sung gồm bộ chuyển đổi tools/models/bac7, dữ liệu trình diễn, hợp đồng Remote, kiểm tra máy chủ và trình diễn phía client. Không tải asset lên mạng.

## Kết quả ban đầu tại 5ec1ca47 · 31/12/2026

Ảnh có găng mẫu ở mục này lưu lại mốc trước khi sửa tay. Xem ảnh avatar R15 ở mục tiếp theo.

| Trường hợp | PC tiếng Việt | Mobile tiếng Anh |
| --- | --- | --- |
| Thẻ súng đang cầm | [M4A1](bang-chung/GD4-15.03-UI/GunPC73.jpg) | [M4A1](bang-chung/GD4-15.03-UI/Gun73.jpg) |
| Thẻ đồ | [Vương miện](bang-chung/GD4-15.03-UI/CardPC73.jpg) | [Vương miện](bang-chung/GD4-15.03-UI/Mobile73.jpg) và [nước không có Inspect](bang-chung/GD4-15.03-UI/Water73.jpg) |
| Đang xem | [Vương miện](bang-chung/GD4-15.03-UI/ShowPC73.jpg) | [Vương miện](bang-chung/GD4-15.03-UI/MobileShow73.jpg) và [nút mắt](bang-chung/GD4-15.03-UI/Eye73.jpg) |

- Raid trong Studio với kho giả, PC, iPhone 7 và 17 Pro ngang. Đã bấm thẻ, nút mắt và phím dừng. Bản cuối trên iPhone 7 giả lập nhận đủ 14 UID từ kho thử, lần lượt gọi Remote, kiểm đúng mã, hiện mô hình, hủy và trả HUD 14/14. UID giả bị từ chối. Đã duyệt qua mọi mẫu chuyển động của cả 14 clip. Base thử thẻ và vương miện trên PC trước khi chuyển sang ViewportFrame để tránh NPC che. Chưa thử lại Base với bản cuối.
- Một EditableMesh mỗi lượt. Dùng màu đỉnh và một phần hiệu ứng hạt, tia. Không tái tạo đầy đủ vật liệu PBR, màn hình, khói và ánh sáng mẫu. Studio có báo lỗi TexturePack khi chạy offline. Ảnh 14 món trong Studio lấy từ PNG 512 px đóng vào ô 112 px, dự phòng ô 40 px. Dùng tools/economy/xuat-icon-studio.py để tái tạo. Clip mẫu 15 Hz và nội suy cập nhật lưới tối đa 30 Hz qua tools/models/bac7/pack_inspect.py.
- StyLua và Selene đạt. Lune đạt 911/911 trong 114 tệp. Rojo build Base và Raid, check-places đúng vai với 64 dịch vụ mỗi place. Xuất 1.777 khóa. Đã dừng Play, trả giả lập về mặc định và dọn bản QA.
- Còn kiểm thiết bị thật, quyền EditableMesh trên Dev, ngân sách máy yếu, người chơi thứ hai, đủ góc màn, đổi kiểu nhập và hủy do sát thương. Giữ 15.03 mở ở 86/97. Chưa publish.

## CX-073 · Bổ sung theo yêu cầu của Tuán

Đã duyệt theo bản diễn cấp 7 và yêu cầu tiếp tục. Trong phạm vi 15.03, dùng lại dữ liệu của dien.js, may.js và GLB. Tâm nhìn ở vật đang cầm, màn hiển thị và đèn đổi trạng thái theo thao tác, tia và khói tắt theo nhịp rồi trả tay và súng. Dùng kho giả trong Studio, quan sát cả chủ và người bên cạnh, đo dọn hiệu ứng. Không đổi luật, không publish. Bài học VFX L-20261223-vfx-25cc, 5aed, 5d8d, d1f2. Core không có bài mở.

### Góc nhìn tại ca431437

- Tách vị trí và hướng cầm từ bản diễn. Không đóng gói GLB tay mẫu. Góc thứ nhất sao các phần R15 của chính nhân vật vào ViewportFrame và căn theo GripAttachment, WristRigAttachment và khớp khuỷu. Giữ kích thước bàn tay và cẳng tay. Phần bắp tay bản sao được nối dài về ngoài khung khi máy quay lùi xa. Nhân vật trong thế giới giữ nguyên kích thước.
- Ở góc nhìn người khác, GunRig giải khớp vai, khuỷu và cổ tay trên nhân vật đang cầm. Súng đang cầm tạm ẩn ở máy quan sát. Dừng chỉnh khớp khi hết lượt, hủy hoặc quá khoảng hiển thị. Máy cắt dùng tâm hai cán theo mô hình DC31.
- Lưới đục chứa thân và màn hình, lưới trong chứa kính và các hạt dùng lại. Tối đa 81 hạt và đoạn tia theo dữ liệu DT31, mỗi phần tử dùng hai tam giác. Quầng, sao, khói và vòng dùng atlas 256 × 192 từ may.js. Màn hình 96 × 64 phát 15 hình/giây. Tấm thép tách theo nhịp cắt. Màu đèn và độ tối nền do kịch bản điều khiển. Dùng đèn cục bộ cho người đứng cạnh, đổi màu chiếu sáng trong ViewportFrame cho chủ.
- Tạo lại bằng tools/models/bac7/pack_inspect.py với numpy, Pillow, zstandard, three 0.128.0 và @napi-rs/canvas 1.2.1. Dùng tài sản trong kho. Không tải lên Roblox.
- Studio Raid, iPhone 7 ngang giả lập, dữ liệu giả. 14/14 lượt có lớp hiệu ứng, màu và MeshId của sáu bộ phận tay khớp avatar, kích thước bàn tay và cẳng tay khớp. Hủy xong trả lại HUD và dọn mô hình. Thử đổi màu da trong client QA để kiểm tra lại.

| Thẻ | Bằng chứng ở góc người cầm |
| --- | --- |
| Vương miện | [Màu gốc](bang-chung/GD4-15.03-UI/RCrown73.jpg) và [đổi màu tay thử](bang-chung/GD4-15.03-UI/SkinR1573.jpg) |
| Màn hình | [Bản đồ](bang-chung/GD4-15.03-UI/RMap73.jpg), [nhịp tim](bang-chung/GD4-15.03-UI/RPulse73.jpg), [mắt robot](bang-chung/GD4-15.03-UI/RFace73.jpg), [radar](bang-chung/GD4-15.03-UI/RRadar73.jpg) |
| Máy cắt và bình | [Tia laser, mức năng lượng và bia](bang-chung/GD4-15.03-UI/LaserR1573.jpg), [khói](bang-chung/GD4-15.03-UI/RSmoke73.jpg) |

### Kiểm hai người và giới hạn

- ĐẠT trong Studio Raid với StudioTestService, một máy chủ và hai client riêng, không lưu. Người cầm kích hoạt bằng UID trong túi thử. Client còn lại ghi 14/14 lần thấy InspectDisplay, InspectEffects, tay thật không bị ẩn và không mở ViewportFrame góc thứ nhất. Sau mỗi lượt hủy hoặc hết giờ đều dọn mô hình. Xem ảnh client thứ hai [cầm thỏi vàng](bang-chung/GD4-15.03-UI/ObserverGold73.jpg) và [máy cắt](bang-chung/GD4-15.03-UI/ObserverLaser73.jpg).
- Kiểm gói dữ liệu đọc trọn 1.967 khung, 67 kênh màu đèn và 5 màn hình động. Tạo lại dữ liệu cho cùng mã băm. StyLua, Selene, git diff --check đạt. Lune 911/911 trong 114 tệp, hai build đúng vai và 64 dịch vụ mỗi nơi. Xuất 1.777 khóa. Đã đóng phiên và dọn bản QA.
- CHƯA ĐO trên điện thoại thật, avatar tỉ lệ cực đoan, quần áo nhiều lớp hoặc Dev có quyền mesh và ảnh. Chưa kiểm từng va chạm bàn tay trong mọi khung. Bàn tay liền khối R15 không có hoạt ảnh từng ngón. Màu đỉnh, lớp kính, đèn và quầng là cách biểu diễn trong Roblox, có thể khác phản xạ PBR và hòa sáng của bản web. Studio vẫn ghi lỗi TexturePack khi thử ngoại tuyến. Nhóm 15.03 còn mở. Chưa publish.

### Sửa khớp Inspect theo yêu cầu của Tuán

Tiếp tục phiếu đã duyệt, sửa biến dạng tay ở góc người cầm, kiểm R6 và các dạng R15. Giữ quỹ đạo món đã duyệt và tay nhân vật. Kiểm khớp qua mọi mẫu, ảnh Studio và khả năng khôi phục. Dùng dữ liệu giả. Không đổi luật chơi. Chờ Tuán nghiệm thu sau khi kiểm.

#### Mốc 592ea50e · Còn bậc ở cổ tay R15

- R6 xoay tay liền khối từ vai. R15 giữ điểm nối, hạn chế gập và xoắn. Góc cầm dùng bản sao tay nhân vật có điều chỉnh kích thước trong camera để tránh che món và lộ đầu cánh tay. Khi Inspect súng, chỉ dùng bản sao khi cần cho tay khối hoặc quá lớn. Khôi phục độ trong suốt khi kết thúc.
- Studio Play giả lập iPhone 7, chạy tools/anim/check-inspect-arms.luau. 1.967 mẫu × 5 cấu hình. Sai lệch điểm nối lớn nhất 0,00000054 stud, góc gập 12,26°, chênh hướng hai mẫu liên tiếp tối đa 8,07°. Phép đo kiểm điểm nối, không đo va chạm từng bề mặt mesh.
- Studio Raid hai client với người cầm R6, 14/14 lượt hiện và dọn đúng ở client quan sát. Đã thử nút mắt M4A1 và kiểm 731 mẫu R6. Chưa kiểm mọi súng, bộ UGC đặc biệt, trang phục nhiều lớp hoặc máy thật.
- StyLua, Selene, git diff --check đạt. Lune 911/911, hai bản Rojo đúng vai với 64 dịch vụ mỗi bản, 1.777 khóa. Đã đóng và dọn QA. Chưa publish.

Ảnh Studio · [R15](bang-chung/GD4-15.03-UI/FitCrown74.jpg) · [R6](bang-chung/GD4-15.03-UI/FitR674.jpg) · [R15 khối](bang-chung/GD4-15.03-UI/FitBlock74.jpg) · [R15 mảnh](bang-chung/GD4-15.03-UI/FitThin74.jpg) · [R15 rộng](bang-chung/GD4-15.03-UI/FitWide74.jpg) · [Máy cắt](bang-chung/GD4-15.03-UI/FitLaser74.jpg) · [M4A1 R6](bang-chung/GD4-15.03-UI/GunFitR674.jpg) · [M4A1 R15 rộng](bang-chung/GD4-15.03-UI/GunFitWide74.jpg)

### 31/12/2026 · Đồng nhất tay trong camera · Tuán đã duyệt kiểu tay

Điểm nối trùng vẫn tạo bậc khi hai mặt cắt khác nhau. Camera Inspect vật phẩm và súng dùng một khối Roblox mỗi bên, lấy màu riêng của tay, bỏ chi tiết mesh và áo trong camera. Giữ các clip riêng và cách diễn của avatar thật cho người quan sát.

[Studio so R15 bên trái và R6 bên phải, MN30 giây 2,3](bang-chung/GD4-15.03-UI/Arms75.jpg). Dùng hai ViewportFrame thử cùng lúc. Kiểm hình khối và tư thế hai bên trùng nhau ở 9.835 mẫu trên 5 cấu hình. Đã thử cùng một cặp điểm cầm súng trên 5 mẫu, chưa phát lại toàn bộ clip súng, thử hai client lại hay kiểm máy thật. StyLua và Selene đạt, Lune 911/911, hai build đúng vai, 1.777 khóa. Đã dọn QA. Chưa publish.

### 31/12/2026 · 20 hoạt ảnh Inspect súng · Tuán đã duyệt

Tuán đã duyệt kiểu tay khối. Tay trái và tay phải lấy Color riêng của nhân vật, cập nhật cả khi đổi màu trong lúc diễn. Đã thử đổi chéo hai màu trên R6 và R15 ở cả hai phiên. Ánh sáng trong cảnh có thể tạo sắc độ khác nhau trên cùng màu gốc.

- AUG, AWM từng mất đầu nòng khi dựng đứng. Camera nay căn theo biên các mảnh súng đang hiện và tỷ lệ màn hình. Phần tay phía vai kéo dài theo độ sâu để không lộ đầu khối.
- Băng M4A1 từng lệch về phía báng. Khi Inspect, các mảnh rời nay lấy đủ vị trí lắp và chuyển từ hệ tọa độ của nhân vật mẫu sang khẩu đang cầm. Không đổi động tác nạp đạn khi chơi.
- Studio Raid ngoại tuyến. PC 1088×548 và giả lập iPhone 7 ngang 666×374. Tạo từng mẫu mặc định bằng GunModels, gắn bằng Spawner, gọi hành động inspect trên client. Kho phía máy chủ giữ nguyên M4A1, nên HUD có thể vẫn ghi M4A1 trong ảnh khẩu khác. Không kiểm thao tác đổi đồ thật hay nhấn từng nút trong lượt này.
- Chạy đủ thời lượng 20 khẩu mỗi phiên sau sửa camera. Sau sửa mảnh rời, chạy lại tăng tốc 2× trong phiên thử. M134 cần chờ rút súng lâu hơn, kiểm lại ở tốc độ thường cùng M4A1. Cột số đếm khung hình ở tốc độ thường sau sửa camera, bỏ 0,35 giây chuyển cảnh ở mỗi đầu khi đo hình chiếu. Kiểm 8 góc của từng mảnh súng đang hiện, màu tay, ẩn tay thật và dọn sau khi kết thúc. Tay rời súng có thể ra ngoài hình trong động tác một tay.
- Kiểm độc lập cả 7.517 khung gốc mỗi phiên, 9.074 mẫu mảnh rời và 40 lần chuyển giữa mảnh gắn và rời. Mức kiểm sai lệch dưới 0,25 stud tại điểm chuyển. Xem tools/anim/check-inspect-guns.luau và tools/anim/check-inspect-props.luau.
- StyLua, Selene và Lune 911/911 đạt, hai build đúng vai, 64 dịch vụ mỗi bản, 1.777 khóa. Chưa thử điện thoại thật, mọi tổ hợp phụ kiện hay mọi skin. Không publish.

| Súng | Giây | PC | Mobile |
|---|---:|---:|---:|
| ak_47 | 12.4 | 702 | 702 |
| aug | 12.6 | 713 | 712 |
| awm | 12.2 | 688 | 689 |
| colt_python | 12.9 | 734 | 735 |
| desert_eagle | 13.1 | 742 | 743 |
| glock_17 | 10.0 | 558 | 557 |
| hai_nong | 12.4 | 699 | 701 |
| kar98k | 15.2 | 870 | 870 |
| m134 | 15.0 | 856 | 856 |
| m249 | 14.1 | 805 | 798 |
| m4a1 | 12.2 | 688 | 688 |
| mp5 | 13.0 | 736 | 736 |
| p90 | 13.0 | 739 | 739 |
| remington_870 | 11.1 | 623 | 622 |
| rpk | 11.2 | 627 | 623 |
| scar_l | 11.0 | 617 | 612 |
| spas_12 | 12.3 | 694 | 683 |
| svd | 11.8 | 666 | 662 |
| uzi | 12.5 | 706 | 706 |
| vector | 12.2 | 690 | 686 |

Ảnh Studio sau sửa · [M4A1 PC](bang-chung/GD4-15.03-UI/pcM476.jpg) · [M4A1 Mobile](bang-chung/GD4-15.03-UI/mobM476.jpg) · [SCAR-L](bang-chung/GD4-15.03-UI/MobileSCAR76.jpg) · [Kar98k](bang-chung/GD4-15.03-UI/MobileKar76.jpg)

### 31/12/2026 · Inspect có phụ kiện · Tuán đã duyệt

- Lượt đầu phát 20 khẩu với phụ kiện trong Studio Raid ngoại tuyến, PC và giả lập iPhone 7 ngang. Tăng tốc 2× ở bản thử, gọi hành động trên client. Bảng ghi số khung hình đo được ở giữa hoạt ảnh sau khi bỏ 0,35 giây chuyển cảnh mỗi đầu. HUD máy chủ vẫn mang tên cấu hình gốc. Không thấy biên mảnh súng đang hiện vượt màn hình. Phép đo này không phát hiện được mảnh bị ẩn sai.
- Sửa AUG bị ẩn băng đang lắp do dùng chung rãnh ẩn của băng rỗng. Căn tay trái theo bề mặt hộp bao băng đạn khi cầm rời. Thử lại năm băng AUG, M4A1 và MP5 băng trống, Uzi băng dài trên cả hai phiên.
- Sau sửa, tools/anim/check-inspect-attachments.luau đo trên mỗi client 327 cấu hình riêng biệt. Từ bộ trong bảng, thay lần lượt mỗi khe để phủ 416 lựa chọn theo khẩu và khe. 122.707 khung nguồn, 74.896 mẫu mảnh rời, 678 lần chuyển gắn và tháo. Kiểm tồn tại mảnh, hiển thị băng AUG, khoảng cách điểm cầm và bước nhảy mảnh rời. Không đo xuyên lưới từng tam giác hay mọi tổ hợp. Chưa thử máy thật.
- Studio Mobile ban đầu thiếu quyền tải model. Sau khi mở lại phiên đã tải được model thật. Lune 912/912, StyLua và Selene đạt, hai build đúng vai, 1.777 khóa. Chưa publish.

[M4A1 PC](bang-chung/GD4-15.03-UI/PCMods77.jpg) · [M4A1 Mobile](bang-chung/GD4-15.03-UI/MobileMods77.jpg) · [AUG dài](bang-chung/GD4-15.03-UI/AUGLong77.jpg) · [AUG đen](bang-chung/GD4-15.03-UI/AUGBlack77.jpg) · [AWM](bang-chung/GD4-15.03-UI/AWMMods77.jpg)

| Súng | Lựa chọn | Bộ thử | PC | Mobile |
|---|---:|---|---:|---:|
| ak_47 | 23 | bang=ong, dan=trong, dau=giam_thanh, hong=pso, kinh=ong_dai, op=ray | 318 | 311 |
| aug | 26 | bang=ma, dan=trong, dau=giam_thanh, kinh=hai_nac, nong=ngan | 328 | 323 |
| awm | 20 | bang=khung, dan=10, dau=giam_thanh, kinh=ong_dai | 323 | 320 |
| colt_python | 10 | ham=ham_giat, kinh=ong_luc, nong=dai, op=vat | 346 | 346 |
| desert_eagle | 11 | dan=dai, dau=giam_thanh, kinh=cham_do_hop, nong=dai, optay=cao_su | 347 | 275 |
| glock_17 | 14 | bang=gap, dan=trong, dau=giam_thanh, kinh=cham_do_ong, ngam=cao, op=lung, pheu=bang | 258 | 258 |
| hai_nong | 15 | bang=ngan, dau=ham_giat, kinh=holo, nong=ngan, op=nhua | 322 | 319 |
| kar98k | 20 | bang=ran_ri, dan=hop10, dau=giam_thanh, kep=nam_vien, kinh=ong_dai | 416 | 408 |
| m134 | 18 | dan=trong, dau=khe, day=nap, kinh=cham_do_ong, nong=dai, pin=balo, tay=long | 407 | 364 |
| m249 | 24 | bang=ong, dan=bang, dau=giam_thanh, kinh=ong_dai, op=khe | 369 | 373 |
| m4a1 | 23 | bang=ngan, dan=trong, dau=giam_thanh, kinh=ong_dai, op=ray | 247 | 324 |
| mp5 | 20 | bang=nap, dan=trong, dau=giam_thanh, kinh=ong_dai, op=ray | 346 | 347 |
| p90 | 23 | bang=day, dan=trong, dau=giam_thanh, khung=ray, kinh=ong_dai, nong=dai | 347 | 348 |
| remington_870 | 19 | bang=tay_cam, dau=giam_thanh, kinh=ray, ong=noi_dai, op=ray | 290 | 290 |
| rpk | 24 | bang=nhua, dan=trong, dau=giam_thanh, hong=pso, kinh=ong_dai, op=ray | 278 | 293 |
| scar_l | 25 | bang=pdw, dan=trong, dau=giam_thanh, kinh=ong_dai, op=ray | 279 | 283 |
| spas_12 | 25 | bang=co_dinh, cam=ar, dau=giam_thanh, kinh=ong_dai, op=ray | 324 | 323 |
| svd | 24 | bang=gap, dan=dai, dau=giam_thanh, hong=pso, kinh=ong_dai, op=ray | 312 | 308 |
| uzi | 26 | bang=khop, dan=dai, dau=giam_thanh, kinh=ong_dai, nong=dai, op=ray | 330 | 332 |
| vector | 26 | bang=co_dinh, dan=trong, dau=giam_thanh, kinh=ong_dai, op=ray, thuocsau=gap, thuoctruoc=gap | 324 | 315 |

### 31/12/2026 · Góc người đứng cạnh khi Inspect súng · Chờ Tuán duyệt

Trước đây chỉ máy người cầm phát Inspect súng. Bây giờ máy chủ kiểm tra đúng HeldItem của người gửi và đánh dấu thời điểm bắt đầu trên model. Máy khác phát đoạn tương ứng trên tay avatar thật, căn mảnh rời theo súng. Camera, tay khối và HUD của người cầm vẫn thuộc máy người cầm. Xóa mốc khi hủy hoặc hết giờ, trả lại mảnh gắn khi ngắt và dọn mảnh rời.

Studio Raid ngoại tuyến, mỗi lượt hai client riêng. Một client kích hoạt hành động Inspect, client còn lại quan sát từ phía trước chếch bên. Chạy nhanh 10× trong bản QA. Chờ cả hai nhận đúng khẩu trước khi bắt đầu. Mỗi chế độ thử 20 khẩu mặc định và 20 bộ lắp phụ kiện. Với bản lắp của Uzi, hai nòng, M4A1, SVD và M134, hủy giữa chừng. Bản thử dùng HUD cảm ứng cưỡng bức do client con không kế thừa thiết bị giả lập. Chưa đo trên điện thoại thật, mạng WAN hay từng tổ hợp phụ kiện.

Máy người cầm có một cảnh báo khi kiểm tay khối của M134 bản lắp ở tốc độ 10×, trong khi máy quan sát vẫn thấy chuyển động và dừng. Chạy lại riêng ở tốc độ thường, hủy sau 4 giây, máy quan sát ghi 37 mẫu, hai máy đều đạt.

Bảng ghi số mẫu chuyển động trên client quan sát. L nghĩa là có ghi nhận mảnh rời. Kiểm thay đổi GunGrip, tay phải avatar còn hiện, không sinh GunInspectArms trong camera người xem và mốc máy chủ được xóa. Lượt cảm ứng còn kiểm sau dừng không còn đoạn Inspect hoặc mảnh rời hoạt động. Các lượt đầu chưa chờ client sẵn sàng hoặc thiếu mốc so sánh đã được chạy lại. HUD góc dưới là súng của người xem.

| Khẩu | PC gốc | PC lắp | HUD cảm ứng gốc | HUD cảm ứng lắp |
|---|---:|---:|---:|---:|
| glock_17 | 11L | 14L | 14L | 15L |
| desert_eagle | 20L | 19L | 19L | 16L |
| colt_python | 19 | 19 | 19 | 19 |
| uzi | 18L | 12L | 18L | 13L |
| mp5 | 19L | 19L | 19L | 19L |
| p90 | 19 | 20 | 19 | 19 |
| vector | 18L | 18L | 18L | 19L |
| hai_nong | 18L | 12L | 18L | 12L |
| remington_870 | 16L | 12L | 17L | 14L |
| spas_12 | 17L | 16L | 17L | 17L |
| ak_47 | 18L | 17L | 16L | 18L |
| m4a1 | 16L | 13L | 16L | 11L |
| aug | 19L | 17L | 17L | 17L |
| scar_l | 16L | 15L | 16L | 16L |
| kar98k | 21 | 21L | 15 | 20L |
| svd | 17L | 13L | 17L | 7L |
| awm | 10L | 17L | 14L | 17L |
| rpk | 17L | 15L | 17L | 12L |
| m249 | 18L | 16 | 18L | 14 |
| m134 | 22 | 12 | 17 | 9 |

Ảnh từ máy người quan sát · [PC mặc định](bang-chung/GD4-15.03-UI/ObserverPC78.jpg) · [PC phụ kiện](bang-chung/GD4-15.03-UI/ObserverMod78.jpg) · [HUD cảm ứng](bang-chung/GD4-15.03-UI/ObserverTouch78.jpg)

Lune 912/912, StyLua và Selene đạt. Hai bản Rojo đúng vai, 64 dịch vụ mỗi bản, 1.777 khóa. Không publish.

# 15.01 · Quầy vật liệu và bộ giao diện chung

**CX-066 · Đã duyệt và triển khai. Các dòng chờ duyệt dưới đây là lịch sử trước CX-066.**

**Đã duyệt mẫu C cho Quầy Vật Liệu theo CX-063** · Codex · codex/tiep-quan-gd4-tich-hop · [Sổ](../tasks/GD4-tich-hop.md) · [CX-061](../design/quyet-dinh-moi.md#cx-061--31122026--hướng-mỹ-thuật-nhóm-15)

## Kết quả CX-064 và CX-065 · Chờ xem trước khi nhân rộng

[Ảnh quầy C với xu B](bang-chung/GD4-15.01/ShopB.jpg) · [So hai kiểu viền](bang-chung/GD4-15.01/BothRims.jpg) · [Nhiệm vụ](bang-chung/GD4-15.01/WideB.jpg) · [Số liệu](bang-chung/GD4-15.01/rim.json)

Dùng WindowRim cho hai loại rãnh. Khung từ 650 đơn vị theo kích thước thiết kế có 5 vạch giữa hai vai. Khung nhỏ có 7 vạch đến góc phải. Vai nối tiếp lớp sáng và lớp tối, mép phải vát 45°. Ảnh so sánh trong Studio có hàng trên dùng EditableImage, hàng dưới ép nhánh dự phòng bằng Frame. Đây là bảng kiểm riêng, không ghép vào game. Nút đóng đã hạ xuống để tránh viền. Biểu tượng B dùng chung ở các quầy, không đổi đơn vị tiền.

Studio căn cứ, kho giả. Đã mua 148, số dư 1.950 → 1.802. Thử thêm quầy súng cũ, 21 ký hiệu tiền có B. Mở và đóng F2, K và J, kiểm nút Settings ẩn và hiện đúng lượt. Chưa kiểm mắt riêng phòng khám và điện thoại thật. 904/904 Lune, StyLua, Selene, Rojo hai place, check-places, 1.720 khóa và git diff --check đạt. Đã dọn các bản thử. Nền 65f992c.

Phạm vi cuối là toàn bộ UI. Những cửa sổ chưa chuyển sang khung chung, gồm các quầy còn lại, Inventory, kho, chế tạo, bản đồ, HUD và hộp thoại vẫn cần ghép và kiểm. Chưa tính đạt 15.01.

## Bổ sung CX-065

Sửa điểm nối vát theo ảnh Tuán khoanh. Thêm ký hiệu B ở giữa đồng tiền trong UIComponents, dùng chung ở các quầy ShopScreen. Chặn nút Settings che rãnh khi có bảng mở, sửa chữ trên nền tối ở DevItemPanels và GunTuningPanel. Kiểm cả dạng giá nhỏ, giỏ, ví và tổng. Không đổi giá hay dữ liệu.

## Lượt 4 · CX-064 · Chuẩn hóa hai kiểu viền

Sửa UIComponents và WindowRim dùng chung, thay rãnh tự vẽ tại nhiệm vụ và kỹ năng, dùng chung với cửa sổ phòng khám và Kit có tiêu đề. Kiểm quầy C, cửa sổ rộng, rìa vát và nhánh không có EditableImage. Giữ nguyên thao tác và dữ liệu. Áp dụng quy chuẩn cho tất cả UI, bao gồm các màn sẽ ghép sau.

## Lượt 3 · CX-063 · Thử Studio

Dùng [mẫu C](../design/GD4/ui15/C.png), 12 ô mỗi trang, ba cột riêng. Ghép Palette, UITheme, UIComponents, DevMaterialIconData từ nhánh ui-quay, thêm MaterialsShop trong src/Client/UI, nối ShopScreen và ShopStrings. Giữ giao dịch máy chủ. Chờ Tuán xem trước khi triển khai các màn còn lại.

### Kết quả Studio · Chờ Tuán xem

[Giỏ 148](bang-chung/GD4-15.01/cart.jpg) · [Trang hai](bang-chung/GD4-15.01/second.jpg) · [Mua thành công](bang-chung/GD4-15.01/paidshot.jpg) · [Nhãn và số liệu](bang-chung/GD4-15.01/studio.json)

Mở NPC thật bằng F trong bản căn cứ cục bộ, khóa 4 đường DataStore, ví giả 1.950. Máy chủ trả 23 món (12 + 11), không bán hai món bậc 6 như hình minh họa HTML. Mỗi lần thêm tạo một dòng theo giỏ máy chủ. Thêm 2 sắt vụn, 1 vải, 2 dây đồng thành 148. Thêm 4 tấm gốm thành 1.988, bị từ chối và giữ 1.950. Bỏ đúng dòng thứ tư, mua 148, ví máy chủ 1.802, giỏ trống. Chuyển Việt và Anh, thử khung 844 × 390 bằng chuột, chọn Hoạt chất y tế, không thấy nhãn tràn. Đóng, mở quầy vũ khí cũ rồi trở về vật liệu đúng mẫu C.

901/901 bài Lune, StyLua, Selene, Rojo cả hai place, check-places, 1.720 khóa dịch và git diff --check đạt. Đã dọn QA15BaseC.rbxl. Ảnh icon 128 px dùng atlas Studio, chưa kiểm ngoài Studio hay vùng chạm thật. Chưa ghép phần còn lại của 15.01. Nền 388b982.

## Lượt 2 · CX-062 · Đã chọn C

[So sánh tương tác](../design/GD4/ui15/compare.html) · [A, quầy V4](../design/GD4/ui15/A.png) · [B, tên trên ô](../design/GD4/ui15/B.png) · [C, giỏ chi tiết](../design/GD4/ui15/C.png)

Tham khảo QuayV4.jpg, BagEnglish.jpg và docs/UI-STYLE-RULE.md của nhánh ui-quay. Dùng chung khung vát góc, rãnh tiêu đề, ô trắng, khay chìm, ngoặc chọn cam và nút có gờ trong viền. Mẫu A ưu tiên số món trên trang (18), B hiện tên trên 15 ô và gom mua hàng vào cột phải, C giữ 12 ô và chia ba cửa sổ theo Inventory. Có thể đổi mẫu giữa chừng mà giữ trạng thái. Giỏ ban đầu gồm 2 sắt vụn, 1 vải và 2 dây đồng, tổng 148. Reset trả lại giỏ và ví mẫu.

Đã kiểm bằng Chromium tại 1344 × 756 và 844 × 390, lần lượt chọn 25 món, kiểm khung, đổi trang, thêm, bỏ, mua và đóng mở lại. Sau khi thêm 2 bu lông và bỏ vải, số dư còn 1.782. Màn hẹp là bản thu theo tỉ lệ. Chưa đo chạm thật hoặc dựng Roblox. Không tính tăng tiến độ.

## Lượt 1 · Chưa duyệt, giữ đối chiếu

[Mở bản thử](../design/GD4/ui15/index.html) · [Quầy tiếng Anh](../design/GD4/ui15/preview.png) · [Túi đồ nhánh cũ](../design/GD4/ui15/BagEnglish.jpg)

Quầy là mẫu HTML tương tác. Thanh chuyển màn chỉ dành cho duyệt mẫu. Bảy tab còn lại là ảnh Studio từ nhánh codex/tiep-quan-gd4-ui-quay trên d0cb29b, không phải kết quả Play của nhánh tích hợp. Mẫu dùng 25 icon từ nhánh đó, tên tiếng Anh, bậc và giá lấy từ game. Ví giả 1.950, giỏ có 2 sắt vụn giá 20 mỗi món để khớp tổng 40. Mẫu giới hạn tám ô để minh họa, không đổi giới hạn game.

## Cơ sở thiết kế lượt 1

- Quầy theo ảnh 1. Khung thép xám xanh vát góc, nền kem chấm nhẹ, viền đen, icon hoạt hình, vạch bậc, góc cam khi chọn. Lưới 6 × 3, chi tiết bên phải, giỏ bên dưới. Gờ nút nằm trong viền. Bỏ nhãn Stranger mặc định, chỉ giải thích Trader standing khi khóa món.
- Túi theo ảnh 2. Mũ và giáp ngang hàng, súng và dao bên trái, túi ngực và balo ở giữa. Cột phải theo ngữ cảnh. Giữ ô an toàn, xác nhận xóa và số ô theo dữ liệu hiện tại.
- Đề xuất thử một quầy trong Studio trước khi áp dụng cho màn còn lại. Giữ giao dịch máy chủ, phím F2/H, kéo thả, khóa bản dịch và tiếng Anh mặc định. Kiểm Anh, Việt, chuỗi dài, trạng thái khóa, giỏ trống và thiếu tiền. Đối chiếu PC và cảm ứng ngang, xử lý vùng chồng cờ lê với túi và nhiệm vụ ở 15.02.

## Kết quả và giới hạn

Đã bấm thử tăng số lượng, thêm giỏ, mua bằng ví giả, đổi trang, đóng và mở lại, tải bảy ảnh ở 1344 × 756 và 844 × 390 trong Chromium. Ví còn 1.870 sau mua 4 sắt vụn. Màn hẹp mới thu theo tỉ lệ để xem, chưa kiểm vùng chạm thật.

Lượt này chỉ sửa tài liệu, phiếu và docs/design/GD4/ui15. Sau duyệt mới ghép Kit, Theme, ShopScreen và icon trong src/Client/UI cùng các chuỗi liên quan trong src/Shared/Localization. Chưa đổi mã game, chưa chạy Studio cho 15.01. Mốc nền 75af284.

## Triển khai theo CX-066

Đã duyệt [mẫu C và đồng xu B](bang-chung/GD4-15.01/ShopB.jpg) cùng [hai kiểu viền](bang-chung/GD4-15.01/BothRims.jpg). Codex · codex/tiep-quan-gd4-tich-hop · [Sổ](../tasks/GD4-tich-hop.md). Đối chiếu nhánh ui-quay, sửa src/Client, khóa dịch và kiểm thử UI. Giữ giao dịch, giới hạn, dữ liệu và phím. Studio chỉ dùng bản sao kho giả, không publish.

## 31/12/2026, 13:10 · Codex kiểm · CX-043

Nền 7e7b329. Studio Base EN, mua 2 sắt vụn, rút khay rồi bán, ví 1.950 → 1.910 → 1.930. 904/904, StyLua, Selene, 2 build đúng vai, 1726 khóa. Studio báo TexturePack PBR. Không dùng dữ liệu thật.

15.02 xử lý F2 chồng bàn chế tạo và nút cờ lê, kho dùng chung cột ba, chưa mở rương riêng.

[BagC](bang-chung/GD4-15.01/BagC.jpg) · [BuyerC](bang-chung/GD4-15.01/BuyerC.jpg) · [WeaponsC](bang-chung/GD4-15.01/WeaponsC.jpg) · [BenchC](bang-chung/GD4-15.01/BenchC.jpg) · [MapC](bang-chung/GD4-15.01/MapC.jpg) · [DevBase](bang-chung/GD4-15.01/DevBase.jpg)

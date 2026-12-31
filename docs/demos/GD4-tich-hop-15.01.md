# 15.01 · Quầy vật liệu và bộ giao diện chung

**Chờ duyệt bản mẫu** · Codex · codex/tiep-quan-gd4-tich-hop · [Sổ](../tasks/GD4-tich-hop.md) · [CX-061](../design/quyet-dinh-moi.md#cx-061--31122026--hướng-mỹ-thuật-nhóm-15)

[Mở bản thử](../design/GD4/ui15/index.html) · [Quầy tiếng Anh](../design/GD4/ui15/preview.png) · [Túi đồ nhánh cũ](../design/GD4/ui15/BagEnglish.jpg)

Quầy là mẫu HTML tương tác. Thanh chuyển màn chỉ dành cho duyệt mẫu. Bảy tab còn lại là ảnh Studio từ nhánh codex/tiep-quan-gd4-ui-quay trên d0cb29b, không phải kết quả Play của nhánh tích hợp. Mẫu dùng 25 icon từ nhánh đó, tên tiếng Anh, bậc và giá lấy từ game. Ví giả 1.950, giỏ có 2 sắt vụn giá 20 mỗi món để khớp tổng 40. Mẫu giới hạn tám ô để minh họa, không đổi giới hạn game.

## Cần duyệt

- Quầy theo ảnh 1. Khung thép xám xanh vát góc, nền kem chấm nhẹ, viền đen, icon hoạt hình, vạch bậc, góc cam khi chọn. Lưới 6 × 3, chi tiết bên phải, giỏ bên dưới. Gờ nút nằm trong viền. Bỏ nhãn Stranger mặc định, chỉ giải thích Trader standing khi khóa món.
- Túi theo ảnh 2. Mũ và giáp ngang hàng, súng và dao bên trái, túi ngực và balo ở giữa. Cột phải theo ngữ cảnh. Giữ ô an toàn, xác nhận xóa và số ô theo dữ liệu hiện tại.
- Đề xuất thử một quầy trong Studio trước khi áp dụng cho màn còn lại. Giữ giao dịch máy chủ, phím F2/H, kéo thả, khóa bản dịch và tiếng Anh mặc định. Kiểm Anh, Việt, chuỗi dài, trạng thái khóa, giỏ trống và thiếu tiền. Đối chiếu PC và cảm ứng ngang, xử lý vùng chồng cờ lê với túi và nhiệm vụ ở 15.02.

## Kết quả và giới hạn

Đã bấm thử tăng số lượng, thêm giỏ, mua bằng ví giả, đổi trang, đóng và mở lại, tải bảy ảnh ở 1344 × 756 và 844 × 390 trong Chromium. Ví còn 1.870 sau mua 4 sắt vụn. Màn hẹp mới thu theo tỉ lệ để xem, chưa kiểm vùng chạm thật.

Lượt này chỉ sửa tài liệu, phiếu và docs/design/GD4/ui15. Sau duyệt mới ghép Kit, Theme, ShopScreen và icon trong src/Client/UI cùng các chuỗi liên quan trong src/Shared/Localization. Chưa đổi mã game, chưa chạy Studio cho 15.01. Mốc nền 75af284.

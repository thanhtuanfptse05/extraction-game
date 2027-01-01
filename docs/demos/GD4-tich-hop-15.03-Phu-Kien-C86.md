# 15.03 · Phụ kiện mẫu C · 86 món

**Đã duyệt và thay cả 86 phụ kiện** · Codex · mã game `dace5745` trên nền `bc5a9d86` · Bản vẽ ban đầu lưu cục bộ

> oke duyệt, vẽ tiếp các phụ kiện còn lại theo mẫu C rồi đặt chung cả 86 phụ kiện với 20 khẩu súng và mấy icon khác trong kho đồ cho tôi xem nhé.

G0 và P1 đạt cho bản vẽ. Giữ 15 PNG đã duyệt, vẽ 71 món theo góc model và nét mẫu C. Xem cả bộ cùng 20 súng C, 20 vật phẩm ở 62 và 96 px. Chỉ làm bản xem trong docs/design/GD4/ui15/phu-kien-c86 và cập nhật sổ. Đây là phạm vi lúc vẽ thử. Phần tích hợp được ghi bên dưới.

### Bản xem 126 ô · Hồ sơ duyệt cục bộ trước tích hợp

[Kho 96 px](../design/GD4/ui15/phu-kien-c86/kho.png) · [Kho 62 px](../design/GD4/ui15/phu-kien-c86/nho.png) · [Năm nhóm](../design/GD4/ui15/phu-kien-c86/nhom.png) · [Trước khi thay](../design/GD4/ui15/phu-kien-c86/truoc.png) · [Nền tối](../design/GD4/ui15/phu-kien-c86/toi.png) · [Xem từng món](../design/GD4/ui15/phu-kien-c86/index.html)

Đủ 11 kính ngắm, 10 đầu nòng, 11 nòng súng, 32 báng súng, 22 băng đạn. 15 PNG đã duyệt giữ nguyên từng byte. 71 món mới dùng góc chiếu model của game, màu và nét theo C. BA8 có hai cụm rời đúng như icon gốc. Mỗi mã có một PNG 512 × 512 nền trong với lề ít nhất 16 px. Không vẽ chữ vào icon.

Đối chiếu với dữ liệu đóng gói ở bc5a9d86. Đủ 126 mã riêng trên lưới 14 × 9. Khi đổi giữa Trước và Mẫu C, chỉ 86 phụ kiện thay hình, 20 súng và 20 vật phẩm giữ nguyên. Chrome đạt 42 bố cục và 126 lượt xem gần. Đây là bản mô phỏng ngoài game, chưa kiểm ảnh sau đóng gói Roblox.

Để dựng lại từ thư mục dự án, giữ thư mục phu-kien-c/png đã duyệt, so-phu-kien/catalog.cjs, build/all79.json và các model gốc. Chạy Blender nền với project.py rồi Node với plates.cjs và Python có Playwright, Chrome với build.py và review.py theo thứ tự trong phu-kien-c86. Bảng HTML đã nhúng ảnh, mở ngoại tuyến được.

### Duyệt thay trong game

> oke duyệt cả 86 phụ kiện mẫu C, giờ thay vào game đi nhé ( ko cần test ), nhớ đừng để bị vỡ ảnh như đã nói lúc thay icon súng nhé.

G0 và G1 đạt. Áp dụng 86 PNG đã duyệt trong assets/export/icons/cx074 theo ShopAttachmentCodes, cập nhật pack79.py và dữ liệu IconPixels. Giữ cỡ riêng của phụ kiện, không tăng nét lần nữa. Dựng riêng hai bản cục bộ trên nền Precision. Không chạy test, Play hoặc publish.

### Đã thay cả bộ trên nền Precision

86/86 PNG trùng từng byte với mẫu. pack79.py thu mỗi cỡ 208, 96, 64, 25 px trực tiếp từ bản 512 bằng Lanczos, bỏ UnsharpMask, giữ kênh alpha và cơ chế chọn ảnh theo vùng hiển thị. Đủ 538 vật phẩm, 1.950 ảnh, 153 trang, 26.441.084 byte. Đổi đúng 344 bản phụ kiện. 1.606 bản khác giữ nguyên dữ liệu nén, gồm 20 súng C. Các PNG nguồn chính thức hiện ở assets/export/icons/cx074 theo ID trong ShopAttachmentCodes. Các bản vẽ so sánh là hồ sơ cục bộ.

Rojo dựng build/Icon-Phu-Kien-C86/ExtractionGame-Base.rbxl và ExtractionGame.rbxl, mỗi bản 31.369.666 byte. Giữ nguyên gói Xong-Precision. Không chạy test hoặc Play theo yêu cầu. Chưa kiểm độ nét trên thiết bị thật, chưa publish.

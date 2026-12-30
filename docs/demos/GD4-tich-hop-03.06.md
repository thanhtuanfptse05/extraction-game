# 03.06 · 359 icon

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `68faaa0`.

Đối chiếu PNG, sổ tải lên, ID và đường hiển thị trong túi, kho, quầy theo ce07144. Giữ nguyên hình, sửa sai ánh xạ khi có căn cứ, không tải lên lại.

### 03.06-A · Theo CX-043

Studio kiểm BagScreen.viewOf trước sửa, 63/359 ID trùng ảnh chuyên dụng, 296 ID khác hoặc thiếu. Có 227 ảnh atlas trong tập này. Khác ID không đồng nghĩa ảnh trắng. Mã model có thể dùng chung cho nhiều món khác nhau. Ưu tiên ID theo mã từng món. Đóng thêm ảnh gốc vào atlas Studio cho phần còn lại. Không thay ảnh gốc, không cấp quyền ngoài dự án.

## Đạt đối chiếu cục bộ · CX-043

- 359 PNG thuộc 9 thư mục con, 359 ID khác nhau, 359 mã băm khớp sổ tải lên. Có 451 khóa sau khi ghép với ảnh gốc, trong đó 6 khóa đạn dùng lại tên.
- [Trước và sau](bang-chung/GD4-03.06/kiem-tra.json) trong Studio. Từ 63/359 lên 359/359 ảnh đúng ID theo mã vật phẩm. Đủ 359 vùng ảnh trong atlas. Ưu tiên ảnh riêng theo món thay vì lấy model dùng chung. Bổ sung 132 ảnh Studio từ PNG sẵn có. Giảm ô xem trước xuống 52 px để tệp 178.716 byte dưới giới hạn Studio.
- [Túi và kho](bang-chung/GD4-03.06/Kho36.jpg) và [quầy](bang-chung/GD4-03.06/Quay36.jpg) dùng BagScreen và ShopScreen trong Play, cấp dữ liệu giả trực tiếp cho giao diện. Đếm 6 ô túi, 12 ô rương và 18 ô quầy cùng 1 ô chi tiết hiện ảnh. Kiểm hình bằng mắt trên mẫu này, kiểm mã tự động trên cả tập. Không dùng số tiền mẫu trên ảnh để xác nhận báo giá.
- DEV-02 vẫn mở. Tại thời điểm ghi tai_len.json, cả 359 mục có quyền cho Dev theo sổ, 357 Reviewing và 2 Approved. Không suy ra trạng thái duyệt hiện tại hay quyền tải thật từ atlas. Cần kiểm lại từ Dev. Không thay quyền, không tải lên.
- 822/822 Lune, StyLua, Selene, hai build, check-places và xuất 1.181 khóa đạt. Đã dừng Play.

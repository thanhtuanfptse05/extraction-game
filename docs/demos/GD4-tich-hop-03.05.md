# 03.05 · Đợt 2

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `16130cd`.

Đối chiếu ce07144 so với d0cb29b. Kiểm kê mã mới, trùng và nhóm. Ghép danh mục, ngôn ngữ, định nghĩa và kiểm thử, tách phần đồ ném và ban ngày theo mục.

Kiểm tra ban đầu phát hiện thiếu nguồn rơi của 7 túi ngực và bảng icon của đợt 2. Ghép sớm ánh xạ icon ce07144 để vật phẩm có thể hiển thị. Duyệt hình riêng ở 03.06. Ghép các dòng túi ngực từ Enemies, giữ đèn đến 03.08. Sửa ShopItems cho D4-6, D4-7 và bổ sung kiểm tra ánh xạ.

## Đạt theo CX-043

[Studio căn cứ](bang-chung/GD4-03.05/studio.json). 126/126 mã mới có định nghĩa đúng ID, khóa tên và dựng được dữ liệu ô túi qua BagScreen.viewOf. Chưa xác nhận từng ảnh trong bước này.

| Nhóm | Thêm | Tổng trong danh mục |
|---|---:|---:|
| Y tế | 21 | 28 |
| Ăn uống | 21 | 24 |
| Giáp | 5 | 12 |
| Mũ | 5 | 12 |
| Balo | 17 | 21 |
| Túi ngực | 7 | 10 |
| Bộ sửa | 0 | 14 |
| Đồ ném | 8 | 8 |
| Cận chiến | 2 | 3 |
| Đạn | 20 | 42 |
| Bản vẽ | 20 | 20 |

Sửa 2 mã cấp 6 và 7 của đạn súng trường trỏ tới món thật. 42/42 mã đúng loại, cấp và giá gói. Đã ghép ThrowMath và định nghĩa đồ ném trước phần điều khiển 03.07. Sổ ảnh và bộ sinh ID đi cùng UploadedIcons. Kiểm riêng ở 03.06.

821/821 Lune, StyLua, Selene, hai build, check-places và xuất 1.181 khóa đạt. Không tạo nguồn nhận cho các mã cấp 7 chưa được thiết kế.

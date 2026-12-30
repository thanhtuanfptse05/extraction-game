# 03.03 · Giá thử

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `c5e6afe`.

So giá bán, mua, chế, tháo và đơn vị cho 535 mã ở bảng giá và sổ kinh tế. Kiểm tra danh sách mã thiếu nguồn. Giữ số TẠM.

## Lỗi 03.03-A · Đơn vị đạn

Lune đọc trực tiếp DevLoot.trade, Shop.offer và Shop.price đối chiếu so-kinh-te.json. [Đo trước sửa](bang-chung/GD4-03.03/truoc.json). Trong dữ liệu này, actual = -1 là chưa có định nghĩa để thử trong Items.byId. buy là giá tính cho 10 viên qua hàm báo giá, chưa gọi giao dịch mua trong Studio.

- 535 mã khớp bảng giá và cờ giao dịch, 286 mã có giá NPC bán, 250 công thức và 134 danh sách tháo khớp định lượng. Số TẠM. Chạy lại node tools/economy/xuat.js --kiem.
- 12 mã chưa có nguồn theo mô hình kinh tế gồm GT11, GT12, MU11, MU12, SG7, SM7 và D1-7 tới D6-7. Chưa tự đặt nguồn.
- 42 mã đạn đều ghi đơn vị 10 viên. Trong 22 mã hiện có của Items.byId khi chạy Lune, 22 báo giá bán lại cao gấp 10, 20 có giá mua cao gấp 10. D4-1 dùng ammo_rifle_sample. Bảng may.js tính chi phí theo số viên chia 10, trang kinh tế ghi giá theo gói. Shop.offer và checkout lại nhân theo số viên.
- Khi chốt cách bán số lẻ cần kiểm hủy, hoàn, xác nhận lặp, tiền và đạn không mất hoặc nhân đôi. Kiểm lại bán ba món 01.07. Chưa thay đổi luật trên hồ sơ thật.

### CX-045 · Giá từng viên

Tuán chốt cho mua lẻ từng viên và dùng hàm trần. Trong 30 mã đạn có giá quầy, nếu vẫn bán gói 10 theo giá gốc nhưng thu mua từng viên làm tròn lên thì có 6 mã cho phép mua rồi bán lại có lời (D1-1, D1-2, D2-1, D2-2, D4-1, D6-1). Cần kiểm giá cả hai chiều với 1, 9, 10, 11 và 23 viên, kể cả khi tách chồng.

[Studio trước sửa](bang-chung/GD4-03.03/studio-truoc.json) · Kiểm hàm giao dịch trong Edit trên bản căn cứ cục bộ, túi và ví tạo riêng. D1-1 mua 23 viên mất 92 tiền, bán lại nhận 46. Với cả 5 số lượng, giao dịch từ chối báo giá sai và không thanh toán lại lần hai. Chưa kiểm giao diện mua trong Play.

### 03.03-A · Đã duyệt theo CX-046

Đổi Shop, ShopService, ShopScreen và test Shop. Giá tính chung trên số viên cùng mã, không gộp cấp hay loại khác. Dùng cùng hàm cho báo giá và giao dịch. Giữ chặn xác nhận khi giá bán không đủ một tiền. Thử tách dòng, hoàn hàng, lặp giao dịch và giá ba món 01.07. Không bật sớm quầy mua trên bản tích hợp.

## Đạt theo CX-046 và CX-043

[Đo sau sửa](bang-chung/GD4-03.03/sau.json). Đủ 10 viên, 22/22 mã hiện có báo giá thu đúng bảng và 20/20 mã có quầy báo giá mua đúng. 20 mã còn lại trong 42 mã chưa có trong Items.byId của bản Lune này. Cần kiểm lại khi bổ sung danh mục.

Studio Play, kho giả. Dùng Shop.checkout và Shop.sell với Transaction.run trên máy chủ cục bộ. Giá D1-1 cho 1, 9, 10, 11, 23 viên lần lượt là 1, 9, 4, 5, 11 khi mua và 0, 1, 2, 2, 4 khi bán. Không xác nhận bán nếu một loại đạn chưa đủ một tiền. Có thể thêm chồng cùng mã để đạt ngưỡng. Theo công thức đã chốt, 10 viên có thể rẻ hơn 9 viên.

Mở NPC thu mua bằng F, gửi ShopAction từ client, đọc ShopView. Hủy trả đủ 23 viên, bán nhận 4, xác nhận lặp giữ 4. Ba món 01.07 nhận thêm 2.380. Chưa bật quầy mua ngoài nhóm 04. Play đã dừng. Không dùng dữ liệu thật.

810/810 Lune, StyLua, Selene, hai build, check-places và xuất 1.007 khóa đạt. Kiểm thêm tách 9+9+5, khóa đồ, hủy và giá cũ.

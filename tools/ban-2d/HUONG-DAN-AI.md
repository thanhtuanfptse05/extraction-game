# Sửa bản 2D của map

Dành cho AI được Tuán gửi `Ban-quy-hoach-2D.html`. Trả lời Tuán bằng tiếng Việt.

Trang đó vẽ hai map đúng tỉ lệ, 1 đơn vị bằng 1 stud: **Sảnh game** (mã `can-cu`) và **Hồ Marlow** (mã `ho-marlow`). Mọi thay đổi bố cục ghi vào **`thay-doi.js`** nằm cạnh trang. Lưu xong, ai mở hay tải lại trang đều thấy. Đừng sửa tệp HTML, `du-lieu/`, Studio hay code game.

## Các bước

Cần Node 18 trở lên, không cần cài thêm gì. Chạy trong thư mục chứa trang.

1. Xem chỗ cần sửa. Lệnh in số, tên, vị trí từng món và vẽ ảnh có đánh số:

   ```
   node cong-cu/vung.js xem ho-marlow 1736 641 60 vung.png
   ```

   Ba số là x, z, bán kính. Tên mẫu để thêm món: `node cong-cu/vung.js mau ho-marlow go`.

2. Đọc lại `thay-doi.js`, giữ nguyên dòng của người khác, thêm dòng của bạn ở cuối `sua`. Cú pháp ghi ở đầu tệp đó.

3. Đo lại, khoảng 15 giây:

   ```
   node cong-cu/vung.js do ho-marlow truoc-sau.png
   ```

   Có “LỖI” mới, món chạm nhau ngoài ý muốn hay số xấu đi thì sửa tiếp. Món báo chạm có thể là cố ý, nhìn ảnh rồi hãy kết luận.

4. Báo Tuán: đã đổi gì, vì sao, số trước và sau. Nhắc Tuán tải lại trang.

Dòng ghi sai thì trang giữ bản cũ của map đó và hiện dòng nào sai ở cột phải.

## Cần nhớ

- x sang đông, z xuống nam. Góc theo độ, thuận chiều kim đồng hồ nhìn từ trên.
- Số món là số gốc, không đổi khi xóa hay thêm món. Món mới thêm chưa có số: muốn đổi thì sửa chính dòng `them` của nó.
- Hồ Marlow có đủ mọi model của map, cộng hòm, chỗ đứng của lính, quái, điểm vào và điểm rút. Tất cả đều là món có số, dời, xoay, đổi mẫu, xóa, thêm như nhau. Đường, nước, đồi, đường lính tuần sửa bằng các dòng riêng, ghi ở đầu `thay-doi.js`.
- Nhà gồm nhiều mảnh tường. Dời nhà thì dùng `nha`, dời khu thì dùng `cum`; cửa, hòm, chỗ lính đi theo. Khu không kéo theo đường, nước và đồi.
- Ở Sảnh game chưa đổi được đường và ranh giới bằng cách này. Cần thì nói với Tuán.
- Đổi trên bản 2D chưa đổi gì trong game. Đường, nước, đồi khi đưa sang Studio phải dựng lại mặt đất, nên nói trước với Tuán nếu sửa lớn.
- Người rộng 3,2 stud, cao 5,3, bước được bậc 0,5. Đi bộ 12, chạy 20 stud mỗi giây.
- Ngưỡng Tuán đã chốt cho Hồ Marlow: cửa từ 5 stud, hành lang từ 6, phòng từ 16 × 16 và có khoảng trống 12 × 12, đường nhìn dọc đường không quá 300. Chỗ chưa có ngưỡng thì chỉ nêu số.
- Dòng người, tỉ lệ ghé và độ dài chuyến là mô phỏng, không phải số người chơi thật.
- Người chơi không leo được lên đồ vật. Không đặt đồ trang trí trông giống hòm nhỏ. Không thêm khu hay luật chơi mới khi Tuán chưa nói.

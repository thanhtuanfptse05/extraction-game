# CX-075 · Rà UI trên PC và Mobile · Chờ Tuán duyệt

31/12 · Tiếp tục 15.03 trên nền 31fb1dc7. Giữ thiết kế hiện tại và luật giao dịch. [Ảnh kiểm tra](../design/GD4/ui15/final94/).

## Hai client trong cùng Base

- StudioTestService, một máy chủ và hai client thử dùng hồ sơ cô lập. Cả hai nhận quyền giao dịch từ PolicyService. Gửi lời mời theo cả hai chiều, kiểm thẻ hiện trước khi trả lời. N từ chối, Y đồng ý. Hai thẻ đều đóng, kiểm cùng tổ đội trên server.
- Thử bàn giao dịch với mỗi người 1.950 tiền và một sắt vụn có UID riêng. Kiểm người vào đầu chờ, hai khay đồng bộ, sẵn sàng, bỏ món giữa đếm ngược rồi hủy, trả đúng UID cho từng người. Lượt sau cả hai nhận đếm ngược 5 đến 1, thông báo hoàn tất và giao diện đóng. Kiểm UID đổi chủ và ví mỗi bên còn 1.949. Đã gọi remote từ client tự động, chưa thao tác tay trọn luồng trên hai máy.
- Ảnh minh họa dùng dữ liệu thử riêng để lấp đầy khay, tên dài và ví lớn. [PC](../design/GD4/ui15/final94/ActualPC.jpg) · [iPhone 7](../design/GD4/ui15/final94/Actual7.jpg) · [iPhone 17 Pro](../design/GD4/ui15/final94/Actual17.jpg).

## Sửa và kiểm lại

- Thẻ mời tránh Settings, giới hạn vị trí theo chiều cao, bỏ qua phím Y và N khi đang gõ chữ. Tên dài xuống dòng ở danh sách mời và co vừa đầu khay. Kiểm tiếng Việt và Anh.
- Súng có thêm chiều ngang ở khay điện thoại. Tăng cỡ chữ tiền và hướng dẫn. Giữ cuộn khi cập nhật khay. Chạm dấu cộng mở danh sách trong mô phỏng 17 Pro, cuộn đến 140 và kiểm vẫn ở 140 sau cập nhật.
- Sửa nhãn bản đồ Base, 7/7 tên khu vừa khung ở cửa sổ 1088 × 548. Thêm nền tối giúp đọc hướng dẫn theo dõi đồng đội khi bị chói.
- Rà thêm nhiệm vụ, kỹ năng, bản đồ, cài đặt, túi, phòng khám và giao diện gói khởi đầu. Raid dùng mô phỏng trạng thái HUD, gục, rút, chọn, xem đồng đội và tổng kết. Hai cỡ iPhone mô phỏng ngang. Kiểm lại có chọn lọc, chưa bao phủ mọi kết hợp màn hình, chuyển căn cứ khác server, thao tác thật trên điện thoại hoặc trận live.
- 914/914 test đạt. StyLua và Selene đạt. Build Base và Raid đúng vai. 1.777 khóa dịch. Không publish.

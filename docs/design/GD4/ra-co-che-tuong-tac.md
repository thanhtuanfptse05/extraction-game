# Rà cơ chế các chỗ tương tác (01/01/2027)

Tuán, 01/01/2027: “có nhiều thứ trong game hiện tại đang thiếu cơ chế hoàn chỉnh, kiểu như là điều kiện kích hoạt, điều kiện khác, trạng thái, rồi là kích hoạt thì điều gì xảy ra”.

Đọc từ code ở `f45664a`, chưa chơi lại từng chỗ trong Studio. Mỗi chỗ tương tác cần trả lời đủ năm câu: **kích hoạt thế nào, khi nào bị từ chối và báo gì, đang ở trạng thái gì, xong thì điều gì xảy ra, bị ngắt thì sao.**

## Chỗ còn thiếu

Trừ NPC sự kiện, các dòng dưới đây sửa cùng đợt D-181 (01/01/2027). Cột “Đang có” là trước khi sửa.

| Chỗ | Đang có | Còn thiếu |
|---|---|---|
| Bàn giao dịch ở quán rượu | Bấm F là bảng mở ngay, kể cả khi một mình; cả quán một điểm giao dịch | Ghế, trạng thái ngồi chờ, mở khi đủ hai người: [phiếu](../../demos/GD4-ghe-giao-dich.md) |
| Giường hồi máu | Nhân vật được đưa lên giường, hồi máu, F hoặc đi ra thì dậy | Không có tư thế nằm trong code: nhân vật đứng trên giường |
| Bảng thang máy | Mở khi đứng gần | Đi ra xa bảng không tự đóng; chọn phòng lúc đó thì bảng đóng mà không đi đâu, không báo |
| Bàn chế tạo trong phòng | Server chỉ nhận khi đứng trong 12 stud | Đi ra xa bảng không tự đóng, bấm Chế không có gì xảy ra, không báo |
| Từ chối mà im lặng | Cửa hàng, chữa trị, giao dịch, giường, thang máy, bàn chế | Khi hồ sơ chưa tải xong hoặc không đủ điều kiện thì bấm F không thấy gì |
| NPC sự kiện | Có bảng tên | Không có nhắc bấm, không có chức năng (D-018: để bán món theo mùa) |
| Chủ quán rượu | Bấm F hiện một dòng về phí và mức chênh | Chưa nhắc cách ngồi ghế; thêm vào câu khi làm ghế |

## Chỗ đã đủ năm câu

| Chỗ | Ghi chú |
|---|---|
| Hòm và xác trong trận | Chờ 1,5 giây đứng yên, bị ngắt khi dời chân, nắp mở để tới hết trận |
| Điểm rút | Đứng đủ giây, ra vòng thì đếm lại, người gục không rút được |
| Gục và cứu | Giữ F, kiểm tổ đội và khoảng cách, buông thì dừng |
| Điểm nhiệm vụ trong map | Giữ để đặt, buông thì hủy |
| Xe vào trận | Kiểm đứng gần, sẵn sàng, điều kiện đồ; đi xa thì bảng đóng, từ chối có báo |
| Bảng nhiệm vụ, NPC khởi đầu, cửa hàng, khu y tế | Đi xa thì tự đóng; riêng phần báo lý do xem bảng trên |
| Khu tập bắn | Vào khu thì bắn được, ra thì thôi |
| Dùng đồ, ném, Inspect | Có điều kiện, thanh tiến độ, hủy |

Chưa rà: cửa và vật trong map trận ngoài hòm, nếu có.

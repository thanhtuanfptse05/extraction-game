# 03.07 · Đồ ném

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `5d06a04`.

Theo D-127 và ce07144. Ghép điều khiển, dịch vụ, các sự kiện cần thiết. Thử 8 món trong trận cục bộ với mục tiêu giả. Kiểm tra chắn nổ, lửa, choáng, khói và số lượng.

### 03.07-A · Đã duyệt theo CX-043

Nguồn ce07144 chưa gửi ThrowItem từ ô nhanh, tìm địch qua thư mục cố định, sát thương trực tiếp bỏ qua luồng chiến đấu và mỗi vùng lửa có bộ đếm riêng. Nối QuickBar, dịch vụ địch, chiến đấu và trạng thái theo N1–N5, N8, K1–K5. Ưu tiên sát thương lửa cao nhất theo ThrowMath. Thử trong trận cục bộ.

## Kết quả Studio trận cục bộ · CX-043

[Đo trên bản thử](bang-chung/GD4-03.07/studio.json). Đóng băng vòng suy nghĩ địch và dùng kho giả. Cấp một món mỗi lượt vào ô nhanh 1, bấm phím 4. Cả 8 lượt còn 0 món và client nhận đủ 2 hiệu ứng mỗi loại. Giữ phím thấy đường bay, còn một món, thả mới trừ. Gửi hướng bằng không bị từ chối, món giữ nguyên.

Gọi trực tiếp phần kích hoạt trên mục tiêu được đăng ký ngoài thư mục địch. NM2 sau tường mất 0, không giáp 110, giáp 7 mất 20. Đang mặc giáp 7, hai vùng NM7 và NM8 cùng lúc mất 6 sau nhịp đầu, 12 sau hai nhịp. NM6 nhân độ tản 2. Thử hàm nhìn của AI với khói rút ngắn thời gian, thấy trước, mất dấu trong khói, thấy lại sau khói. Chưa chơi nhiều người, chưa đánh giá âm thanh hay cảm ứng thật. Cần kiểm lại phân đội khi ghép PvP.

822/822 Lune, StyLua, Selene, build hai place, check-places và xuất 1.181 khóa đạt. Play đã dừng.

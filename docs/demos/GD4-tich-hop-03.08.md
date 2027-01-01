# 03.08 · Ban ngày

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `287c881`.

Theo D-117 và D-118. Giữ API tương thích hồ sơ cũ, ngừng chu kỳ đêm, loại thao tác đèn và nguồn rơi trên địch. Thử lại Studio và kiểm hồi quy.

Đồng bộ D-118 cả phía máy chủ, ngăn quầy bán đèn cũ. Giữ định nghĩa khi đọc hồ sơ cũ. Ghép sớm danh mục ShopItems của 7d92c52 để quầy linh tinh dùng kiện phòng thay cho đèn, chưa mở quầy mua.

## Đạt theo CX-043

Trận Studio cục bộ với kho giả. Đo ClockTime 8 lúc đầu và sau khi bấm L. Đặt 1 giờ rồi gọi DayNightService.restart, đồng hồ về 8. Không có LightHud hoặc thuộc tính bật đèn. iPhone 17 Pro giả lập ngang báo TouchEnabled, nút đèn ẩn và đồng hồ vẫn 8. Trả về thiết bị default, dừng Play.

Giữ định nghĩa và ID để đọc hồ sơ cũ. Dừng đăng ký thao tác và hao pin, không bán đèn mới, loại đèn pin khỏi túi địch. Chưa thử lại hồ sơ thật trên Dev. Thử danh mục Dev cục bộ được 591 mục sau khi bật, gồm cả đồ sẵn có và hàng thử.

823/823 Lune, StyLua, Selene, cả hai build, check-places, xuất 1.181 khóa đạt. Chưa kiểm bản đồ thật hoặc PvP nhiều đội.

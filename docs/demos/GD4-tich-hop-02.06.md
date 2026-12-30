# 02.06 · Di chuyển

Cổng 1 theo CX-043 và [thiết kế đã duyệt](GD4-chinh-sung.md). [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `b15abc1`.

Theo GĐ3.10 và CX-007 trong a912573. Dùng trận cục bộ kho giả. So trạng thái và tốc độ khi đi, chạy, ngồi, lăn né, giữ ngắm và cạn thể lực. Kiểm tra điều khiển cảm ứng giả lập riêng.

### 02.06-A · Đã duyệt theo CX-043
Studio cục bộ từ chối quyền tải 9 ảnh nút. Nút tròn rỗng trong [ảnh trước](bang-chung/GD4-02.06/Phone26.jpg). Trong Widgets.luau, dùng bộ ký hiệu GLYPHS hiện có đến khi ảnh tải được. Giữ ID, bố cục, luật chơi và kích thước vùng chạm. Thử lại khi thiếu ảnh và khi ảnh tải được.

### Kết quả tạm thời · Dừng trước lần sửa thứ ba

- Studio trận cục bộ, kho giả. PC đi 11,28, ngồi 5,64, chạy 18,8. Lăn khi ngắm giữ FOV 54. Khi thể lực xuống dưới 7%, tốc độ giảm và không lăn được. Hồi thể lực thì lăn lại được.
- iPhone 17 Pro giả lập ngang, gửi chạm qua VirtualInput vào tâm nút. Ngồi rồi đứng, ngắm và lăn đúng. Kéo cần lên chốt đạt 18,8 rồi thả về 11,28. [Số đo](bang-chung/GD4-02.06/kiem-tra.json). Chưa thử điện thoại thật.
- Lần 1 dùng tín hiệu IsLoaded, ẩn ImageLabel khi chưa sẵn sàng. [9 ký hiệu hiện khi thiếu ảnh](bang-chung/GD4-02.06/After26.jpg). Đổi sang ảnh cục bộ GuiImagePlaceholder, ảnh bị ẩn không tải, bản đối chứng hiện thì tải được.
- Lần 2 giữ ImageLabel hiện. Ảnh đối chứng tải được nhưng Glyph.Visible vẫn true. Theo dõi riêng tín hiệu IsLoaded thêm 1,5 giây không nhận được thông báo dù giá trị đã true. Đây là lỗi chuyển từ ký hiệu sang ảnh, độc lập với quyền của tài nguyên trên Dev.
- Đề xuất sau khi Tuán xác nhận theo AGENTS.md, dùng cách trong UI/Kit/Cell.luau, kiểm tra chung mỗi 0,2 giây, bỏ theo dõi khi nút bị hủy. Thử ảnh lỗi → tải được → ảnh lỗi, thay icon và mở lại HUD. Kiểm tra quyền ảnh gốc riêng trên Dev.
- Hai lượt đều qua 807/807 Lune, StyLua, Selene, build hai place, check-places và xuất 1.007 khóa. Không có tools/validate. Mô phỏng đã trả về default, Play đã dừng. Mốc đạt gần nhất b15abc1, chưa đưa sửa đổi vào commit nghiệm thu.

### Lần 3 · Tuán đã duyệt theo CX-044

Theo dõi chung như túi đồ, ngừng theo dõi khi hủy nút.

Đạt theo CX-043. [Kết quả lần 3](bang-chung/GD4-02.06/lan-3.json). 9/9 nút có ký hiệu khi ảnh bị từ chối, ẩn đúng khi thay bằng ảnh đối chứng cục bộ và hiện lại khi trở về ID cũ. Bảy nút hiện tự nhiên. Hai nút đèn và tương tác bị ẩn theo bối cảnh, tạm đưa Hit ra ngoài khung ẩn rồi hoàn nguyên trong Play. Đã chạm ngồi, đứng, ngắm và lăn trong giả lập. Mở lại Play và giả lập, nút lăn vẫn chuyển đúng hai chiều. Đã tắt mô phỏng và dừng Play. 807/807 Lune và sáu cổng còn lại đều đạt. Quyền tải ảnh gốc trên Dev và điện thoại thật còn phải kiểm riêng.

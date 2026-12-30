# 03.04 · Đợt 1

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `55862ac`.

Theo e3e3c7c. Đối chiếu danh mục đồ loot, vật liệu, tiền, sáu hộp đạn và màu cấp trong Studio cục bộ. Giữ cách tính giá CX-046.

### Cổng 1 · Đã duyệt theo CX-043, CX-004 và CX-005

Ghép phần danh mục, hòm và công cụ Dev từ e3e3c7c. Thêm các sự kiện Dev, giữ nguyên hợp đồng cũ. Cập nhật chỉ mục vật phẩm, chuỗi, ô đồ, menu và thử Studio trên kho giả. Không ghi DataStore. Không đổi bản đồ, giá CX-046, thao tác phụ kiện hoặc tính năng chỉnh súng.

### 03.04-A · Theo CX-043

F4 hiển thị đủ thẻ, 7 ảnh tài nguyên Roblox không tải được trong Studio cục bộ. Gồm M1–M4, M7, M8, N2. Bổ sung bản PNG sẵn có trong assets/export/icons vào cùng atlas Studio. Giữ hình và ID đã dùng, không tải lên hoặc đổi giao diện.

## Đạt kiểm tra Studio · CX-043

- [F4 sau sửa](bang-chung/GD4-03.04/Fixed34.jpg) có ảnh cục bộ cho 200 đồ sưu tầm, 25 vật liệu, 3 tiền. Thử bấm lọc vật liệu và tiền, ra đúng 25 và 3 thẻ. Đã nhập 27 PNG nguyên bản từ e3e3c7c và dùng lại 7 PNG có sẵn.
- [Ô đạn trước khi bổ sung 7 ảnh](bang-chung/GD4-03.04/Ammo34.jpg) dựng bằng BagScreen.viewOf và Cell trong Play. [Số đo](bang-chung/GD4-03.04/kiem-tra.json) từng mã gồm cấp, hiện vạch, màu, vị trí ảnh, có ảnh cục bộ và có dải màu. 22/22 ô đúng màu, 6 hình riêng, cấp 7 cầu vồng. Không xác nhận quyền tải Roblox từ kết quả ảnh cục bộ.
- Giữ cách bật F4 và nút cảm ứng, chỉnh súng và gắn phụ kiện của nhóm 02. Sáu khóa dịch trùng nội dung giữ ở Strings. Lune có kiểm vòng hòm, balo, hồ sơ, rương và 7 cấp hòm Dev. Bảng hòm Dev hiện đã ghép, chưa thử xuyên place trên Dev.
- 814/814 Lune, StyLua, Selene, hai build, check-places và xuất 1.050 khóa đạt. Dừng Play.

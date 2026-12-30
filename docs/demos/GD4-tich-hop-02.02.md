# 02.02 · Phụ kiện

Cổng 1 theo CX-043 và [thiết kế đã duyệt](GD4-chinh-sung.md). [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `3ca996e`.

Ghép các phần lắp phụ kiện từ 1e2ed6a, giữ nhãn dự phòng 01.05-A. Dùng đồ thử ở căn cứ. So UID, thông số và hình khi lắp, thay, tháo, thử yêu cầu cũ và đồ không tương thích. Kiểm tra hồi quy nhóm 01.

## 30/12/2026, 20:41 · Codex kiểm đạt theo CX-043

- Ghép phần phụ kiện 1e2ed6a vào luồng túi, giao dịch, vật phẩm, súng đang cầm, giao diện và điều khiển. Giữ cơ chế TuneGun của 79d4d50, chuyển chỉnh số qua setPreset để bản gắn phụ kiện nhận số chỉnh. Không thay menu bằng nhánh DEV GĐ4. Cập nhật hồi đồ khởi đầu và hủy súng kèm phụ kiện.
- Lỗi 02.02-A tái hiện khi thẻ súng còn mở khiến danh sách bị dựng lại giữa lần bấm Lắp đầu. BagScreen bỏ chọn thẻ trước khi mở bảng. Sau sửa, mở bảng hai lần đều lắp được bằng lần nhấn đầu.
- Studio PC kho giả, cấp 6 món thử. Kéo M4A1 vào gun1, mở Phụ kiện, lắp chấm đỏ nhỏ rồi đổi chấm đỏ hộp. Thời gian ngắm 0,28 → 0,288 → 0,292 giây. Lắp băng trống tăng sức chứa 30 → 60, ảnh và cấu hình đổi. Yêu cầu cũ và băng 33 không tương thích bị từ chối. Tháo hết về số và hình gốc. 11 mốc giữ nguyên sáu mã kể cả phụ kiện trên súng. Đồng hồ hiện tên dự phòng.
- Hai bài InventoryAttachments kiểm tra riêng hai khẩu cùng loại, nạp lại, hoàn đạn và phục hồi khi đầy. 806/806 Lune, StyLua, Selene, hai build, check-places, xuất 1.007 khóa đạt. Chưa kiểm tra toàn bộ cặp phụ kiện bằng tay hoặc điện thoại thật.

[Trước sửa](bang-chung/GD4-02.02/SmallDot.jpg) · [Lần hai trước sửa](bang-chung/GD4-02.02/Sight.jpg) · [Sau sửa](bang-chung/GD4-02.02/Fit.jpg) · [Băng 60](bang-chung/GD4-02.02/WithDrum.jpg) · [Dữ liệu](bang-chung/GD4-02.02/studio.json)

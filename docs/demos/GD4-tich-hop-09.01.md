# 09.01 · Bày sạp

Đã duyệt theo CX-043, CX-022 và [phiếu gốc](GD4.6-quan-ruou.md). Nguồn 38a063e, trước ghép be4f366. [Thiết kế](../design/GD4/giao-dich-quan-ruou.md).

Kiểm hai bên cùng đặt đồ và tiền. Sửa đề nghị xóa xác nhận hai bên. Không đưa quà khóa, đồ nhiệm vụ hoặc mã demo lên bàn. Khôi phục khay nếu mất kết nối. Giữ điều kiện D-065. Tách kết quả mô phỏng và thử hai người.

## 31/12/2026, 02:03 · Chờ kiểm hai người

[Đo Studio](bang-chung/GD4-09.01/studio.json). Chỉ dùng hồ sơ thử và kiểm quyền D-065 bình thường. Mẫu đầu lấy lúc giao diện chưa mở. Sau khi mở, 75 tiền và một CT4 giá 33 lên bàn. CT4 khóa không lên bàn. Gỡ món, thêm lại rồi hủy trả đúng UID và độ bền, khay rỗng. Lần đọc riêng DataService ngoài môi trường chạy trả nil, đã kiểm lại qua script trong game.

Mô phỏng hai túi trên server cho 108 mỗi bên. Rút CT4 xóa cả hai xác nhận. Lune 859/859, StyLua, Selene, hai build Rojo, check-places và export-localization đạt. Đã thay mã mẫu của nhánh nguồn và thêm pendingTrade cho khay bị gián đoạn. Chưa đo khôi phục khi mất kết nối thật, chưa thử hai máy khách đồng thời. Đã dọn QA08.rbxl.

### Cách thử còn lại

1. Mở bản căn cứ cục bộ với hai người chơi đủ điều kiện D-065, dùng hồ sơ thử riêng. Cùng tới bàn Quán rượu ở X = -50, Z = -98, nhấn F.
2. Mỗi bên đặt một CT4 không khóa, đủ độ bền và 75 tiền. Cần đủ tiền cho phí. Cả hai màn hình phải hiện giá trị 108 mỗi bên.
3. Cùng xác nhận rồi một bên rút CT4 trước khi hết 5 giây. Cả hai màn hình phải bỏ xác nhận, dừng đếm ngược. Thử lại bằng thay đổi tiền.
4. Hủy và kiểm tra ví, túi cùng hòm nhận đồ hai bên. Không trừ phí, không mất hoặc nhân đồ.

## 31/12/2026, 02:25 · Tuán duyệt theo CX-054

[DEV-03](../tasks/GD4-giao-dich-Dev.md) theo dõi riêng phần hai người.

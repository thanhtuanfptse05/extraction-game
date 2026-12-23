# Phiếu demo GĐ3.12: sửa lỗi nhỏ sau lượt chạy thử 23/12

- **Mã task:** GĐ3.12 (hai lỗi P3)
- **Người làm:** Claude
- **Nhánh:** `claude/gd3-sua-p3`
- **Trạng thái:** Đã duyệt (sửa lỗi, không đổi luật)

## Sẽ làm
- Vừa ngồi vừa đi: chân đung đưa ít lại (`Config/Movement.crouch.legSwing`, TẠM) để bàn chân không lún 0,9 stud dưới đất.
- Nút dùng nhanh khi khát hoặc đói: lấy món bù nhiều nhất, không lấy món đầu tiên có bù chút ít (đang khát mà chọn đồ hộp, bỏ qua chai nước).

## Còn mở
- Súng ngắn và súng bắn tỉa báo không nạp được ảnh bề mặt (110832391997057, 72089970852987) trong Studio. Chưa rõ do quyền dùng ảnh hay do ảnh; xem ở lượt chạy sau.
- Ngồi yên: ống chân lún khoảng 0,5 stud vì người hạ thấp 1,1 stud. Muốn hết thì hạ ít hơn hoặc làm hoạt ảnh ngồi riêng.

## Cách xem (Tuán tự làm)
1. Bấm C rồi giữ W, nhìn chân từ bên cạnh.
2. Trên điện thoại, để khát dưới 25% với đồ hộp và chai nước trong ngăn: nút chọn chai nước.

## Tiêu chí đạt
- [ ] Bàn chân không lún quá phần lún khi đứng yên
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

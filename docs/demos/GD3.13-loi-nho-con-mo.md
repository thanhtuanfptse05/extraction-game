# Phiếu demo GĐ3.13: các lỗi nhỏ còn mở sau lượt rà soát code

- **Mã task:** GĐ3.13 (ba lỗi P3)
- **Người làm:** Claude
- **Nhánh:** `claude/gd3-khep-giai-doan`
- **Trạng thái:** Đã duyệt (sửa lỗi, không đổi luật; Tuán giao 23/12: "check lại các luồng GĐ3 liên quan và giải quyết hết")

## Sẽ làm
- Lính đang đuổi: người chơi rời chỗ quá 8 stud (TẠM, `Config/Enemies.chaseDrift`) thì tính lại đường, không chạy tới chỗ cũ rồi mới quay lại.
- Sau khi rút hoặc chết, server bỏ lệnh bắn. Trước đây bắn trong nửa giây chờ màn tổng kết rồi thoát game thì số đạn đó được trả lại.
- Danh sách mời nằm gọn trong màn điện thoại thấp: mép phải không vượt vùng an toàn, nhiều người thì cuộn bên trong khung.
- Bảng điều khiển thu theo cả chiều rộng (rộng 756, vùng an toàn của màn 780x360 chỉ 685).
- Bảng điều khiển không nháy khi tỉ lệ thu nhỏ nhảy qua lại (gặp ở iPhone 13, màn 844x390).

## Không làm
- Trạng thái xấu còn lại sau khi chết từ lúc gục: chỉ gặp khi chơi lại ngay trong Studio, game thật về căn cứ nên không có.

## Cách xem (Tuán tự làm)
1. Để lính thấy từ xa rồi chạy ngang: lính đổi hướng theo.
2. Điện thoại nằm ngang, mở danh sách mời: thấy đủ khung, bấm được nút ✕.

## Tiêu chí đạt
- [x] Lính đổi hướng theo người chơi, không khựng
- [x] Danh sách mời nằm gọn trong màn 780x360
- [x] Output Studio không có dòng đỏ
- [x] CI xanh

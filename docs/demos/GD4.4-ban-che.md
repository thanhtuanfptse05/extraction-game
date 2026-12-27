# Phiếu demo GĐ4.4 · Chế đồ và nâng bàn

- **Mã task:** GĐ4.4
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd4-ban-che`
- **Trạng thái:** Hai bản vẽ PC đã được Tuán duyệt, triển khai bản thử trên Dev.
- **Bản thiết kế:** [Luật GĐ4.4](../design/GD4/kinh-te/ban-che.md) · [Chế đồ](../design/GD4/GD4.4-che-do.png) · [Nâng bàn](../design/GD4/GD4.4-nang-ban.png)

## Mục tiêu và phạm vi

- Trong phòng riêng, bấm F cạnh bàn để xem công thức, giới hạn số lượt và số vật liệu từ balo, rương kho. Giao dịch chuyển thành phẩm dư vào hòm nhận đồ.
- Bấm B mở Xây dựng. Chọn bàn đang đặt để nâng hoặc mở danh sách dựng bàn. Bàn mới lấp vào vị trí trống đầu tiên, rồi dời hoặc xoay bằng lưới hiện có. Mỗi loại có tối đa một bàn.
- Có ba cấp cho năm bàn chế và Trạm Tách Đồ. Nâng cấp lấy bảng vật liệu CX-010, xét cấp phòng và nhiệm vụ. Tiến độ tính công thức cấp 2 khác nhau kể từ khi nhận nhiệm vụ.
- TẠM trong cấu hình demo: số vật liệu dựng, phòng cấp 1 cho lần nâng thứ nhất và phòng cấp 2 cho lần nâng thứ hai. Chức năng nâng phòng và danh sách nhiệm vụ cụ thể của Bàn Chế Tạo còn chờ.
- Công thức xuất từ bảng kinh tế và chỉ hiện khi game có đủ định nghĩa đầu vào, đầu ra. Món chưa có bậc tạm xếp cấp bàn 1. Kho công thức áp dụng mã item từ GĐ4.1 (#192). Bàn Nâng Cấp đặc biệt, nguồn đồ cấp 7 và công thức rương kho thuộc phần sau.

## Bản vẽ sửa chế độ Xây dựng đang chờ duyệt

- [Chọn công trình trực tiếp](../design/GD4/GD4.4-xay-dung-chon.png). Bật Xây dựng thì camera nhìn vào phòng 3D và kẻ lưới ngay trên sàn. Bấm công trình đang đặt để tô sáng và mở thao tác nâng, dời hoặc xoay. Nút Nâng bàn mở màn đã duyệt.
- [Đặt công trình mới](../design/GD4/GD4.4-xay-dung-dat.png). Danh sách góc trái có trạng thái đã dựng. Chọn loại cần dựng để xem trước mô hình trên ô mình chọn. Xanh báo vị trí hợp lệ, đỏ báo vị trí bị chặn. Người chơi xác nhận rồi mới đặt và trừ nguyên liệu. Thao tác dời công trình có sẵn cũng xem trước trên lưới và cần xác nhận.
- Hai ảnh dùng hình phòng khối xám đang có trong ExtractionDemo. Giao diện trong ảnh dùng để duyệt trước khi sửa hệ thống Xây dựng.

## Kiểm tra trong ExtractionDemo

- Hồ sơ giả. Dựng Bàn Y Tế, chế 3 lượt thuốc giảm đau, đồ dư đến hòm nhận đồ. Nâng bàn lên cấp 2 với vật liệu có ở cả balo lẫn rương. Nhận nhiệm vụ và xem trạng thái khóa cấp 3.
- [Màn chế trong Play](bang-chung/GD4.4/che-do.jpg) · [Màn nâng trong Play](bang-chung/GD4.4/nang-ban.jpg)
- Lune có ca kiểm thiếu vật liệu, trả đồ dư và trừ nguyên liệu từ hai nguồn. Kiểm trên PC trong Studio. Thử cảm ứng và nhiều ngôn ngữ trong Play còn chờ.

## Tệp chính

`CraftingService`, `CraftingController`, `CraftScreen`, `Crafting`, `CraftRecipes`, cấu hình Crafting, menu Xây dựng, trạng thái phòng, chuỗi CraftStrings và kiểm thử Crafting.

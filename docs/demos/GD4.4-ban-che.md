# Phiếu demo GĐ4.4 · Chế đồ và nâng bàn

- **Mã task:** GĐ4.4
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd4-ban-che`
- **Trạng thái:** Hai bản vẽ PC đã được Tuán duyệt, triển khai bản thử trên Dev.
- **Bản thiết kế:** [Luật GĐ4.4](../design/GD4/kinh-te/ban-che.md) · [Chế đồ](../design/GD4/GD4.4-che-do.png) · [Nâng bàn](../design/GD4/GD4.4-nang-ban.png)

## Mục tiêu và phạm vi

- Trong phòng riêng, bấm F cạnh bàn để xem công thức, giới hạn số lượt và số vật liệu từ balo, rương kho. Giao dịch chuyển thành phẩm dư vào hòm nhận đồ.
- Bấm B mở Xây dựng. Chọn trực tiếp bàn đang đặt để nâng hoặc di chuyển. Chọn loại bàn từ danh sách góc trái, chọn ô trên sàn và xác nhận để dựng ở đúng vị trí đã chọn. Mỗi loại có tối đa một bàn.
- Có ba cấp cho năm bàn chế và Trạm Tách Đồ. Nâng cấp lấy bảng vật liệu CX-010, xét cấp phòng và nhiệm vụ. Tiến độ tính công thức cấp 2 khác nhau kể từ khi nhận nhiệm vụ.
- TẠM trong cấu hình demo: số vật liệu dựng, phòng cấp 1 cho lần nâng thứ nhất và phòng cấp 2 cho lần nâng thứ hai. Chức năng nâng phòng và danh sách nhiệm vụ cụ thể của Bàn Chế Tạo còn chờ.
- Công thức xuất từ bảng kinh tế và chỉ hiện khi game có đủ định nghĩa đầu vào, đầu ra. Món chưa có bậc tạm xếp cấp bàn 1. Kho công thức áp dụng mã item từ GĐ4.1 (#192). Bàn Nâng Cấp đặc biệt, nguồn đồ cấp 7 và công thức rương kho thuộc phần sau.

## Chế độ Xây dựng 3D đã duyệt

- [Chọn công trình trực tiếp](../design/GD4/GD4.4-xay-dung-chon.png). Bật Xây dựng thì camera nhìn vào phòng 3D và kẻ lưới ngay trên sàn. Bấm công trình đang đặt để tô sáng và mở thao tác nâng, dời hoặc xoay. Nút Nâng bàn mở màn đã duyệt.
- [Đặt công trình mới](../design/GD4/GD4.4-xay-dung-dat.png). Danh sách góc trái có trạng thái đã dựng. Chọn loại cần dựng để xem trước mô hình trên ô mình chọn. Xanh báo vị trí hợp lệ, đỏ báo vị trí bị chặn. Người chơi xác nhận rồi mới đặt và trừ nguyên liệu. Thao tác dời công trình có sẵn cũng xem trước trên lưới và cần xác nhận.
- Dùng phòng khối xám hiện có của ExtractionDemo. Camera cắt góc trước để nhìn rõ lưới trong chế độ Xây dựng, rồi trả về góc chơi khi thoát.

## Kiểm tra trong ExtractionDemo

- Xây dựng 3D trên hồ sơ giả. Bấm B, chọn bàn thật, mở màn nâng bàn và dời Bàn Chế Tạo. Ô cửa hiện đỏ và khóa xác nhận. Chọn ô (2, 2), xoay Bàn Y Tế 90° rồi xác nhận dựng. Bàn xuất hiện đúng ô và góc đã chọn. Thoát bằng B dọn lưới và trả camera về góc chơi. [Ảnh dựng bàn trong Play](bang-chung/GD4.4/xay-dung-3d.jpg)

- Hồ sơ giả. Dựng Bàn Y Tế, chế 3 lượt thuốc giảm đau, đồ dư đến hòm nhận đồ. Nâng bàn lên cấp 2 với vật liệu có ở cả balo lẫn rương. Nhận nhiệm vụ và xem trạng thái khóa cấp 3.
- [Màn chế trong Play](bang-chung/GD4.4/che-do.jpg) · [Màn nâng trong Play](bang-chung/GD4.4/nang-ban.jpg)
- Lune có ca kiểm thiếu vật liệu, trả đồ dư và trừ nguyên liệu từ hai nguồn. Kiểm trên PC trong Studio. Thử cảm ứng và nhiều ngôn ngữ trong Play còn chờ.

## Đối chiếu công thức và giá trên bản Dev

- Đã bổ sung 24 công thức từng bị ẩn do thiếu mã bản vẽ hoặc vật phẩm bậc 6. Toàn bộ 245 công thức chế và 134 lượt tách bậc 1–6 có đầu vào và đầu ra trong danh mục, sau khi áp dụng quyết định đưa cận chiến vào Kho Skin.
- Các bản vẽ thiếu trước đây đã có định nghĩa vật phẩm để làm nguyên liệu. Nguồn rơi bản vẽ chưa được gắn vào hòm trận. Hàng thường của NPC vẫn chỉ đến bậc 5.
- Chạy `lune run tools/economy/kiem-ban-che` với giá mua và bán của bản Dev. Kiểm chi phí mua trực tiếp hoặc chế qua nhiều cấp trung gian, rồi so với tiền thu mua từ chế hoặc tách ở bước cuối. Kết quả có 0 công thức sinh lời theo phép kiểm này. Chạy lại khi thay bảng giá hoặc công thức.

## Tệp chính

`CraftingService`, `CraftingController`, `CraftScreen`, `Crafting`, `CraftRecipes`, cấu hình Crafting, menu Xây dựng, trạng thái phòng, chuỗi CraftStrings và kiểm thử Crafting.

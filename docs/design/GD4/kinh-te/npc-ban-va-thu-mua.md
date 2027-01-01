# GĐ4.1 · Quầy bán và NPC thu mua

**Trạng thái** Tuán đã chốt thiết kế cho bản demo. [Quyết định CX-012](../../quyet-dinh-moi.md#kinh-tế-gđ4) · [Phiếu demo](../../../demos/GD4.1-npc-ban.md)

## Quầy bán ở căn cứ

Bản demo có sáu quầy bán. Mỗi món chỉ bán ở một quầy.

| Quầy | Danh mục bản demo |
|---|---|
| Vũ Khí | Súng, đạn, phụ kiện súng và toàn bộ đồ ném thuộc danh mục bán |
| Trang Bị | Trang bị và bộ sửa giáp, mũ |
| Y Tế | Đồ y tế thường và quân sự trong danh mục bán |
| Nhu Yếu Phẩm | Đồ ăn và nước trong danh mục bán |
| Vật Liệu | Vật liệu có giá NPC bán trong bảng demo |
| Linh Tinh | Dụng cụ tiện ích và đồ dùng cho phòng riêng |

Các quầy bán đầy đủ hàng thường bậc 1–5 trong danh mục demo của mình. Dùng [bảng giá demo](bang-gia.md) và đối chiếu mã thiết kế với item trong game. Người chơi mua hàng thường ngay khi đủ tiền. Sau playtest mới điều chỉnh danh mục. Hàng thường bậc 6 nằm ngoài danh mục NPC của bản demo. Nguồn đồ bậc 7 để sau.

## Quan hệ và hàng đặc biệt

- Mỗi quầy có ba mức quan hệ. Quan hệ chỉ mở một số món đặc biệt. Số món tùy quầy, có quầy có thể chưa bán món đặc biệt.
- Hàng đặc biệt có thể là đồ ngoại hình hoặc đồ có công dụng riêng. Công dụng xét theo từng món, có món mạnh theo tình huống và có món là nâng cấp trực tiếp.
- Món đang khóa vẫn hiện tên, hình và mức quan hệ cần đạt.
- Bản demo đầu dùng một món mẫu ở một quầy để thử luồng khóa và mở khóa. Quầy, món mẫu và danh mục đặc biệt chính thức sẽ được chọn sau. Nhiệm vụ tăng quan hệ thuộc GĐ4.2.

## Giỏ mua

1. Chọn nhiều món vào thanh ô trung gian và xem tổng tiền.
2. Khi người chơi xác nhận, server kiểm tra điều kiện mua, giá, số tiền và chỗ cho toàn bộ giỏ. Giao dịch thành công mới trừ tiền và đưa đồ vào balo.
3. Nếu thiếu tiền hoặc thiếu chỗ, giữ giỏ để người chơi sửa. Đồ và tiền chưa đổi.

## NPC thu mua riêng

Căn cứ có đúng một NPC thu mua. Giá mua lại lấy từ bảng demo, có xét độ mòn theo luật GĐ4.1.

1. Người chơi chọn đồ từ balo. Món chuyển thật sang ngăn tạm, giải phóng ô balo và hiện trong thanh chờ bán cùng tổng tiền.
2. Khi xác nhận, NPC thu mua nhận toàn bộ món trong thanh và người chơi nhận tiền.
3. Nếu hủy, đóng quầy hoặc mất kết nối trước khi xác nhận, trả đồ vào balo trước. Phần không vừa chuyển sang hòm nhận đồ.

Mọi thay đổi đồ và tiền qua `TransactionService.run`. Khi triển khai, kiểm tra việc trả đồ sau mất kết nối và tính toàn vẹn khi người chơi gửi lại yêu cầu xác nhận.

## Quyết định liên quan · Kho Skin

Kho Skin có nút mở trong game. Người chơi chọn một khẩu súng hoặc vũ khí cận chiến rồi áp mẫu tương thích. Vũ khí cận chiến luôn đi cùng nhân vật. Cả ba mẫu cận chiến có sẵn từ đầu, mỗi mẫu thay cả ngoại hình và bộ chỉ số. Nhóm này được chọn trong Kho Skin và nằm ngoài danh mục quầy bán. Phần triển khai Kho Skin theo phiếu riêng.

# 05.08 · **Hòm nhận đồ** · Gửi đồ thử, xem thông báo, chấm đỏ và số món. Nhận lại rồi kiểm tra không nhận trùng.

Đã duyệt theo CX-043 và CX-028. Nền fcc758b, nguồn 5750015. [Thiết kế](../design/GD4/co-che-phong-rieng.md). Ghép thông báo và chấm đỏ của 5750015. Kiểm hòm có sẵn đồ, nhận thêm và lấy hết.

## Đạt theo CX-043 · 31/12/2026, 00:02

Hòm nhận 2 món, báo đúng số và chấm đỏ. Lấy từng món còn 1 rồi 0, nhận lại không nhân đồ. MailboxNotifyService, MailboxBadgeController, Remotes. Sửa đối số Toast. 828/828 Lune và các cổng đạt. Hòm có sẵn đồ lúc vào sẽ kiểm lại cùng 06.01. [Studio PC, hồ sơ giả](bang-chung/GD4-05.08/studio.json).

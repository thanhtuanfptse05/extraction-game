# 01.04 · Kho và phòng

Cổng 1 đã duyệt theo CX-038 ngày 30/12/2026. Cổng 2 đã được Tuán duyệt theo CX-039.

Codex · `codex/tiep-quan-gd4-tich-hop` · nền `1e75d58` · [Thiết kế GĐ2.2 đã duyệt](GD2.2-phong-rieng.md) · [Sổ tích hợp](../tasks/GD4-tich-hop.md)

## Cách kiểm tra

1. Trong căn cứ Studio PC dùng hồ sơ giả, cất một chồng đồ vào rương rồi lấy ra. So mã và số lượng.
2. Treo trang bị lên giá, để đồ trong rương, rời và vào lại phòng. So đồ trong rương, trên giá và trên người.
3. Nạp lại hồ sơ giả, lấy đồ và mặc lại. Kiểm tra mất, trùng hoặc đổi số lượng. Tách lưu bền trên Dev.

Phạm vi gồm thử nghiệm cục bộ và tài liệu. Giữ nguyên cấu hình, dữ liệu thật và mã nguồn game.

## Kết quả 30/12/2026, 20:12 · Tuán đã duyệt

| Thao tác | Kết quả Studio PC |
|---|---|
| Cất 23 viên đạn vào ô 9, lấy ra ô 1 rồi cất lại | Giữ nguyên mã chồng và số lượng. |
| Treo riêng balo chứa đồng hồ ở ô 7 | Máy chủ từ chối đúng luật. Đồng hồ và balo vẫn ở chỗ cũ. |
| Chuyển đồng hồ về ô 2 rồi treo balo | Giá nhận đúng balo. Ô trang bị trống. |
| Đi thang máy ra sảnh rồi trở về phòng | Quyền dùng phòng tắt ở sảnh và bật lại trong phòng. Đạn vẫn ở ô 9 và balo trên giá. |
| Đóng phiên giả, giải phóng túi rồi tải lại cùng người chơi | Hồ sơ và túi được tạo lại. Bố trí phòng, mã rương, giá và cả ba món giữ nguyên. |
| Mặc lại từ giá, lấy đạn rồi lặp lệnh lấy từ ô 9 đã rỗng | Đúng balo, 23 viên đạn và đồng hồ trên người. Giá và rương trống. Không nhân đồ. |

[Ảnh giá treo](bang-chung/GD4-01.04/Rack0104.jpg) · [Ảnh rương sau khi tải lại](bang-chung/GD4-01.04/Chest0104.jpg) · [24 mốc đối chiếu](bang-chung/GD4-01.04/studio.json)

Đã so mã, loại và số lượng trên người, trong rương, giá và hòm nhận ở từng mốc có hồ sơ từ khi cấp đồ thử. Túi đang chạy khớp dữ liệu hồ sơ. Không phát hiện lỗi cần sửa mã game.

### Phạm vi kiểm tra

Bản Rojo cục bộ, một người chơi. Dùng mã thử trong bộ nhớ để chặn kho thật, tạo ba món, đặt nhân vật gần điểm tương tác và đóng rồi nạp lại hồ sơ giả. Lượt đầu khởi tạo kho giả bị chặn bởi mã thử, đã sửa bộ giả lập và chạy lại từ đầu. Gửi lệnh qua RemoteEvent từ client, quan sát giao diện và kiểm tra dữ liệu máy chủ. Chưa thử kéo thả thủ công, thiết bị di động, khách vào phòng hoặc lưu qua kết nối mới. Xem [DEV-01](../tasks/GD4-luu-ben-Dev.md). Studio có cảnh báo TexturePack ở lượt đầu.

Lune đạt 798/798 trên 90 tệp, gồm 48 bài trong Stash, GearRack, InventoryMoveRack, RoomGrid, RoomPlace và RoomSession. StyLua, Selene, hai bản build Rojo, check-places và export-localization đạt. Mốc này chưa có tools/validate.

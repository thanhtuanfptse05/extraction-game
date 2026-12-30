# 01.06 · Lục đồ

Tuán duyệt triển khai và thử theo CX-041 ngày 30/12/2026. Cổng 2 Tuán đã duyệt theo CX-042.

Codex · `codex/tiep-quan-gd4-tich-hop` · nền `e1a3e46` · [Thiết kế A6](A6-loot-balo.md) · [Đồ trong hòm GĐ3.9](GD3.9-do-trong-hom.md) · [Sổ tích hợp](../tasks/GD4-tich-hop.md)

## Cách kiểm tra

Trong trận Studio cục bộ với kho giả, mở hòm và xác địch riêng. Ghi mã và số lượng, lấy một phần, đóng và mở lại. Đối chiếu phần còn lại với túi. Thử lấy tiếp, kiểm tra hòm rỗng và yêu cầu ngoài phiên lục đồ. Không thay đổi mã game hoặc dữ liệu thật.

## Kết quả 30/12/2026, 20:28 · Tuán đã duyệt theo CX-042

| Ca Studio PC | Kết quả |
|---|---|
| Rời xa trong lúc mở hòm trại lớn | Hủy mở. Chưa tạo danh sách đồ. |
| Mở lại, lấy máy tính bảng, đóng và mở lại | Từ 4 món còn 3 món đúng mã, gồm laptop, bình cổ và tiền. Máy tính bảng nằm trong túi. |
| Gửi yêu cầu lấy sau khi đóng | Không chuyển đồ từ hòm hoặc xác. |
| Tương tác khi lính hạng nặng còn sống | Không mở được. Khi chết mới có thẻ Container và bảng loot_soldier_corpse. |
| Lục xác lần đầu, tách 7 trong 19 viên đạn cấp 4 và lấy súng | Khi mở lại còn đúng 12 viên. Súng cùng mã chuyển sang ô gun2, không xuất hiện lại trên xác. |
| Lấy hết, đóng, mở lại và lặp lệnh | Cả hòm và xác đều trống. Túi giữ nguyên. Quay lại hòm sau khi lục xác vẫn trống. |

[Hòm lần đầu](bang-chung/GD4-01.06/CrateFirst.jpg) · [Hòm mở lại](bang-chung/GD4-01.06/CrateBack.jpg) · [Xác lần đầu](bang-chung/GD4-01.06/CorpseFirst.jpg) · [Xác mở lại](bang-chung/GD4-01.06/CorpseBack.jpg) · [28 mốc dữ liệu](bang-chung/GD4-01.06/studio.json)

Đối chiếu tổng từng loại trên người, trong hòm và trên xác sau mỗi lần tạo đồ. Không trùng mã trong cùng một mốc, không mất hoặc nhân đồ. Không cần sửa mã nguồn game.

## Phạm vi và cách tái hiện

- Dùng bản trận đấu Rojo, map test, một người, kho giả. Chặn truy cập DataStore thật. Lượt đầu nhân vật bị hạ giữa lúc thử hủy. Ở lượt đo, tạm ngừng hành vi AI và cố định vị trí nhân vật trong bản thử.
- Dùng hòm trên bản đồ. Gọi hàm sinh lính của EnemyService rồi gây sát thương qua CombatService để kích hoạt xử lý xác. Giữ nguyên logic tạo đồ ngẫu nhiên. Mỗi lượt có thể khác vật phẩm.
- Gửi Interact, TakeItem, SplitStack, TakeAll và CloseContainer từ client. Quan sát giao diện, đọc trạng thái máy chủ qua mã thử trong bộ nhớ. Chưa đo thao tác phím, cảm ứng, tranh cùng một hòm giữa nhiều người hoặc giao chiến đầy đủ. Đã đóng bản thử không lưu.
- Lune 798/798 trên 90 tệp, gồm CombatAndLoot 11, CrateLooks 2 và LootPick 4. StyLua, Selene, hai build Rojo, check-places và export-localization đạt. Mốc này chưa có tools/validate.

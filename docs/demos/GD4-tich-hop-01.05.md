# 01.05 · Túi đồ

Cổng 1 đã duyệt theo CX-039 ngày 30/12/2026. Cổng 2 Tuán duyệt theo CX-041 sau khi sửa 01.05-A. [Kết quả mới nhất](#sau-sua).

Codex · `codex/tiep-quan-gd4-tich-hop` · nền `a81dd6e` · [Thiết kế GĐ1.1](GD1.1-tui-do.md) · [Sổ tích hợp](../tasks/GD4-tich-hop.md)

## Cách thử trong căn cứ cục bộ

1. Dùng hồ sơ giả. Chuyển chồng đạn, tách rồi gộp. Đối chiếu tổng và mã vật phẩm.
2. Trang bị và tháo balo, kiểm tra số ô. Thử khi đồ còn nằm trong phần mở rộng.
3. Lấp đầy túi rồi thử tách, đổi ô và tháo trang bị. Kiểm tra thao tác bị từ chối không làm mất hoặc nhân đồ.

Phạm vi gồm thử nghiệm và tài liệu. Không thay đổi dữ liệu thật hoặc luật game.

## Trước khi sửa · 30/12/2026, 20:17 · Cần xử lý 01.05-A trước khi nghiệm thu

Thử trên Studio PC cục bộ với kho giả và hai lần cấp đồ thử bằng mã trong bộ nhớ. Đã chặn truy cập DataStore thật và đóng bản thử không lưu. Không sửa mã nguồn game.

| Thao tác | Kết quả |
|---|---|
| Mở bằng Tab, kéo từ ô 1 sang 4 | 47 viên đạn giữ nguyên mã. |
| Tách bằng SplitStack, kéo ô 1 về ô 4 để gộp | 17 + 30 thành 47. Trở về đúng mã ban đầu. |
| Kéo balo lên ô trang bị và kéo về ô 2 | Số ô từ 6 lên 20 rồi về 6. |
| Trang bị lại, đưa đồng hồ vào ô 20 rồi yêu cầu tháo | Bị chặn. Balo và đồng hồ giữ nguyên. |
| Lấp đầy 20 ô, yêu cầu tách 12 viên và tháo balo | Cả hai lệnh bị chặn. Đổi chỗ đạn với đồng hồ vẫn được. |
| Chuyển một đồng hồ vào ô an toàn, thử lại | Tách được 35 + 12, gộp và chuyển đồng hồ về. Khớp toàn bộ mã và số lượng trước đó. |

Các ca ngoài kéo thả dùng sự kiện thật từ client. Đã so túi đang chạy với hồ sơ qua 19 mốc, kiểm tra mã không trùng và tổng mỗi loại. Lune đạt 798/798, gồm 59 bài Inventory, InventoryMove, InventoryMoveGrid và InventoryMoveRack. StyLua, Selene, cả hai build, check-places và export-localization đạt. Mốc này chưa có tools/validate. Chưa thử cảm ứng hoặc kho thật.

[Ảnh tách đạn](bang-chung/GD4-01.05/Split0105.jpg) · [Ảnh 20 ô đầy](bang-chung/GD4-01.05/Full0105.jpg) · [Dữ liệu túi](bang-chung/GD4-01.05/studio.json) · [Trạng thái ảnh](bang-chung/GD4-01.05/icons.json)

## 01.05-A · Ảnh lỗi khiến ô có đồ trông trống

Cả 20 ô dùng hai ID trong Icons.luau, đạn 139379389283421 và đồng hồ 83012657551336. Trước và sau khi mở lại túi, cả 20 đều báo Failure, IsLoaded=false. Thử tải riêng đồng hồ cũng thất bại. Chưa xác định nguyên nhân tải ảnh trên bản cục bộ hay tình trạng trên Dev.

Cell.luau chọn hiện ảnh khi có đường dẫn. Quan sát ô 2 cho thấy ItemName bị ẩn dù ảnh chưa tải. Đề xuất dùng nhãn tên đã dịch có sẵn khi chưa tải được ảnh, chuyển lại khi ảnh sẵn sàng. Kiểm tra ô trống, cả hai trạng thái tải, đổi món và kéo thả. Tuán đã duyệt bổ sung theo CX-040. Sửa trong `src/Client/UI/Kit/Cell.luau` và kiểm tra lại trong Studio.

<a id="sau-sua"></a>
## Sau khi sửa · 30/12/2026, 20:21 · Tuán đã duyệt theo CX-041

**Nguyên nhân.** Log Studio của hai lượt thử ghi `AssetDelivery403InvalidPermission` cho cả hai ID. [Hồ sơ tải lên](../../assets/export/tai_len.json) ghi hai ảnh đã duyệt, quyền dùng cho universe Dev `10788644661`. Bản thử cục bộ có PlaceId 0. ID trong mã khớp hồ sơ. Chưa đo quyền hiện tại trên Dev. Không đổi ID, quyền hoặc publish.

**Thay đổi.** [Cell.luau](../../src/Client/UI/Kit/Cell.luau) dùng nhãn đã dịch khi ảnh chưa tải được. Lần thử đầu cho thấy IsLoaded đổi mà không phát tín hiệu và ô đạn thiếu chiều cao. Bản thử lại dùng một vòng kiểm tra chung mỗi 0,2 giây cho ô có ảnh và tên, bỏ theo dõi khi ô trống hoặc bị hủy. Thu hẹp khoảng đệm giữa cấp và số lượng khi cần. Tên dài được rút gọn như thiết kế.

| Kiểm tra trong Studio PC | Kết quả |
|---|---|
| 20 ô chứa đạn và đồng hồ | 20/20 hiện tên khi ảnh bị từ chối, cả sau khi đóng và mở lại túi. |
| Ảnh balo tải được và ô trống | Cả hai ẩn nhãn. Balo hiển thị đúng ảnh. |
| Thử riêng trên client, tạm đổi ảnh ô 3 sang ảnh balo rồi trả lại | Nhãn hiện, ẩn, hiện theo trạng thái tải. Không đổi dữ liệu vật phẩm. |
| Kéo thả, tách 17 + 30, gộp lại, mặc và tháo balo | 47 viên, sức chứa 6 → 20 → 6. Cấp, tên và số lượng tách biệt. |
| Tháo khi ô 20 có đồ, tách khi đầy, đổi chỗ và dùng ô an toàn | Lệnh không hợp lệ giữ nguyên túi. Giải phóng ô rồi tách 35 + 12 và gộp lại được. Đối chiếu 19 mốc, không trùng mã hoặc sai tổng. |

[Ảnh sau sửa khi tách](bang-chung/GD4-01.05/Split0105A.jpg) · [Túi đầy sau sửa](bang-chung/GD4-01.05/Full0105A.jpg) · [Dữ liệu túi](bang-chung/GD4-01.05/studio-after.json) · [Trạng thái nhãn và ảnh](bang-chung/GD4-01.05/icons-after.json)

Sau sửa, Lune 798/798, StyLua, Selene, hai build, check-places và export-localization đạt. Mốc này chưa có tools/validate. Đã đóng bản thử cục bộ, không lưu mã thử. Còn kiểm tra ảnh gốc trên Dev và cảm ứng.

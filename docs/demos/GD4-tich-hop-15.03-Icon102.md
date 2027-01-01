# CX-082 · 15.03 · Chọn cỡ icon dùng chung trên Mobile

Codex · codex/tiep-quan-gd4-tich-hop · nền 31045be0, game f0009743. [Sổ](../tasks/GD4-tich-hop.md) · [Mẫu đã duyệt](GD4-tich-hop-15.03-Icon101.md). Đã duyệt theo CX-082.

Áp dụng cho toàn bộ 538 mã trên thiết bị cảm ứng, dùng lại ảnh 96 px khi vùng vẽ lớn hơn 64 đến 96 px. Theo dõi đổi kích thước và thay món. Giữ ảnh Trade chuyên dụng và icon đơn cỡ. Không lọc lại, không tăng nét hay thay PNG. Không tăng kích thước hai place so với 31.323.385 byte. Không đổi giao diện PC, luật chơi hay publish.

Phạm vi src/Client/UI, src/Client/Controllers/TouchController.luau, tools/icons, tests/ItemIcons.spec.luau, tài liệu và bằng chứng 15.03. Kiểm chỉ mục, dữ liệu, Lune, lint, hai build và Studio. Hoàn tác bằng đảo commit CX-082.
P1 đạt. Đã kiểm nhánh, Git, LFS, công cụ, các nhánh PR và nguồn. Bài học L-20261223-workflow-{474f,7d0c,0d39,d114,870b,fb9a,4fc1}, L-20261223-ui-{f82d,a344,effc,352c,63da,76fc}, L-20261231-ui-{4a53,7a4c,5e22}, L-20261223-test-{749b,e358,3b5a}, L-20261231-test-{744e,d3ff,a69f}.

## Kết quả

- Dùng TouchEnabled cho thiết bị cảm ứng, kể cả thiết bị có bàn phím. Theo dõi AbsoluteSize trên nhãn, chọn theo phần ảnh vừa khung và tỉ lệ súng. Khoảng trên 64 đến 96 px dùng đúng ảnh đã duyệt. Khung nhỏ dùng bản 25/64 hoặc súng 60/144 tùy chiều rộng cần vẽ. Khung lớn dùng lại bản lớn. Ô đổi món cập nhật khóa, ô trống xóa khóa. Giữ đường dự phòng, ảnh Trade đã chọn sẵn, ký hiệu đơn cỡ và asset theo ID.
- Gộp dữ liệu tra cứu theo trang và kích thước trong pack79.py. Chạy lại tạo 1.950 ảnh. Cả 153 tệp dữ liệu giữ nguyên, so khớp bốn trường của 2.917 khóa cũ và mới. Không đổi PNG hay thêm bộ lọc. Cả Base và Raid từ 31.323.385 xuống 31.303.241 byte.
- P2–P5 đạt trên hai bản sao Base và Raid, PlaceId 0, kho giả, chặn bốn đường lấy DataStore. Base iPhone 17 Pro và Raid iPhone 7 giả lập, 538/538 mã ở mỗi place chọn ảnh 96 px khi vùng ảnh 75 px. Dùng U.ItemSlot với itemId và ảnh mặc định. [iPhone 7](../design/GD4/ui15/quality102/Phone7M102.jpg) và [iPhone 17 Pro](../design/GD4/ui15/quality102/Phone17M102.jpg) trùng SHA-256 với ảnh sau CX-081. [PC](../design/GD4/ui15/quality102/PC102.jpg) trùng ảnh CX-080. [HUD Raid](../design/GD4/ui15/quality102/Raid102.jpg) có ảnh giáp, mũ, hai súng, dao và dùng nhanh. Thử đổi UIScale, thay súng rồi xóa, ô trống không vẽ lại món cũ. Kit.Cell lần lượt chọn 96, 64, 208, 96. P6 trả default, Stop, Edit, đóng hai bản sao và dọn khóa.
- Trước sửa thiếu MobileIconKey. Sau sửa 918/918 bài đạt, 115 tệp. StyLua, Selene đạt. Hai build CX082-source và CX082-Raid đúng vai qua check-places thay đường dẫn, 64 module dịch vụ mỗi bên. 1.777 khóa dịch. Không có tools/validate. Chưa đo CI, Dev, điện thoại thật hay tất cả trạng thái từng màn. Giữ 15.03 mở.

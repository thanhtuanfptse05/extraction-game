# CX-081 · 15.03 · Thử chọn ảnh Mobile cho 24 ô

Codex · codex/tiep-quan-gd4-tich-hop · nền f0009743 · [Sổ](../tasks/GD4-tich-hop.md) · [24 ô mẫu](GD4-tich-hop-15.03-Icon100.md). Đã duyệt phạm vi thử theo CX-081. Chờ Tuán xem ảnh trước khi áp dụng.

So cùng 24 ID ở 6 cột 4 hàng trên iPhone 7 và 17 Pro giả lập ngang. Dùng lại cỡ 96 px có sẵn nếu vùng đích trên 64 và không quá 96 px. Đối chiếu kích thước, số byte RGBA và ảnh Studio. Không tăng nét, không đổi nguồn, bố cục hay bản game. Chỉ tài liệu 15.03, bằng chứng và bản thử cục bộ. Dừng trước triển khai rộng.
P1 đạt. Đã kiểm nhánh, Git, LFS, công cụ, các nhánh PR và nguồn. Bài học L-20261223-workflow-{474f,7d0c,0d39,d114,870b,fb9a,4fc1}, L-20261223-ui-{f82d,a344,effc,352c,63da,76fc}, L-20261231-ui-{4a53,7a4c,5e22}, L-20261223-test-{749b,e358,3b5a}, L-20261231-test-{744e,d3ff,a69f}.

## Bằng chứng

[So trước và sau](../design/GD4/ui15/quality101/index.html) · [Mã thử](../design/GD4/ui15/quality101/preview.luau). Chạy trong Client Base QA ở từng cấu hình ngang, trial false rồi true. Dùng lại ảnh Trade 96 px, không tạo cấp mới. Bảng thử chỉ dùng 24 ID trong ảnh. Kích thước ô 85 và 87, vùng icon 75 và 77 px. Chưa kiểm thay đổi UIScale trên các màn thật.

P2–P5 đạt trên bản sao Base CX-080, PlaceId 0, dữ liệu giả, chặn bốn đường lấy kho thật. Studio Play iPhone 7 và 17 Pro giả lập, 24/24 ảnh tải ở cả bốn lượt. Ảnh iPhone 7 trước trùng SHA-256 với Phone100.jpg. Quan sát viền thịt và bản vẽ liền hơn, hoa văn bình mềm hơn. Trang xem đã kiểm 4 chế độ và cỡ gốc trên Edge. P6 trả default, Stop, Edit, đóng và dọn bản QA.

Tổng RGBA tính theo kích thước 24 ảnh từ 3.989.504 xuống 839.424 byte, giảm 78,96%. Chưa đo RAM tổng, bộ nhớ đệm hay điện thoại thật. Không thêm byte vào game. Không đổi src, tools hay assets. Chờ Tuán duyệt mẫu trước khi triển khai.

# CX-078 · 15.03 · Độ nét và dung lượng khay Trade

Codex · codex/tiep-quan-gd4-tich-hop · nền 66d76d0b · [Sổ](../tasks/GD4-tich-hop.md) · [Bản đối chứng](GD4-tich-hop-15.03-Icon97.md). Đã duyệt phạm vi theo CX-043 và yêu cầu tiếp tục CX-078. Chờ nghiệm thu ảnh.

P3. Cùng khung hình và kích thước, so bình cổ, AK-47, ống ngắm và thịt với CX-077. Thử tăng tương phản cục bộ, nén bảng màu riêng cho ảnh Trade, giữ alpha. Đo byte hai place, kiểm 538 mã ở 2 cỡ. Không thay PNG, hình dáng, bố cục, logic giao dịch hay màn khác. Không publish.

Phạm vi tools/icons/pack79.py, src/Client/UI (IconPixels, giải mã), tests/ItemIcons.spec.luau, tài liệu và ảnh 15.03. Giữ đường dự phòng, kiểm Lune, lint, Base/Raid, Studio PC và giả lập. Hoàn tác bằng đảo commit CX-078.
P1 đạt. Đã kiểm nhánh, Git, LFS, công cụ, các nhánh PR và nguồn. Bài học L-20261223-workflow-{474f,7d0c,0d39,d114,870b,fb9a,4fc1}, L-20261223-ui-{f82d,a344,effc,352c,63da,76fc}, L-20261231-ui-{4a53,7a4c,5e22}, L-20261223-test-{749b,e358,3b5a}, L-20261231-test-{744e,d3ff,a69f}.

## Kết quả

- Giữ cỡ 96 px trên PC và 25 px trên cảm ứng (súng rộng 60 px). Tăng tương phản chi tiết theo độ sáng, giới hạn mức thay đổi và giảm tác động gần vùng trong suốt. Dùng tối đa 192 màu cho PC, 64 màu cho ảnh nhỏ. Màu RGB có xấp xỉ. Độ trong suốt giữ nguyên từng điểm qua 966 ảnh. 984 ảnh còn lại trùng dữ liệu nén trước sửa.
- Chuỗi Base64 của ảnh Trade từ 7.640.964 xuống 4.087.400 byte. Base và Raid mỗi tệp từ 38.582.180 xuống 35.036.817 byte. Chưa đo dung lượng tải từ Roblox. Ảnh hiển thị vẫn dùng RGBA, thêm bước giải mã trên client.
- [Cỡ ô thật](../design/GD4/ui15/quality98/Compare98.jpg) và [phóng lớn trong Studio](../design/GD4/ui15/quality98/Detail98.jpg). Trên CX-077, dưới CX-078. Trong [Trade PC](../design/GD4/ui15/quality98/Trade98.jpg), [iPhone 7 EN](../design/GD4/ui15/quality98/Phone7Trade98.jpg) và [iPhone 17 Pro VI](../design/GD4/ui15/quality98/Phone17Trade98.jpg), trái cũ và phải mới. Cùng 4 ID, giữ mẫu cũ dưới dạng chuỗi chỉ trong bản QA. Nét hoa văn rõ hơn trên PC, khác biệt nhỏ trên giả lập. Phóng lớn vẫn có thể thấy bậc thang.
- P2–P5 đạt. Base cục bộ, PlaceId 0, bốn đường lấy kho thật đã bị chặn, dữ liệu mẫu. Studio Play tải 538/538 mã cả hai cỡ. Đo 1.076 lệnh forTray trong một lượt PC có cache, trung vị 0,134 ms, P95 0,892 ms. P6 trả mặc định, Stop, Edit, đóng riêng QA và dọn tệp thử cùng khóa.
- Lune trước khi thêm bộ giải mã dừng do thiếu module. Sau sửa 916/916, 115 tệp. StyLua, Selene đạt, 1.777 khóa, hai build riêng CX078-source và CX078-Raid đúng vai 64 dịch vụ qua check-places thay đường dẫn. Không có tools/validate. CI, Dev, máy thật chưa đo. Chờ Tuán duyệt. Không đổi phạm vi 15.03.

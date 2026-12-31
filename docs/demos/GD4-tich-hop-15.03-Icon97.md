# CX-077 · 15.03 · Khử răng cưa icon Trade

Codex · codex/tiep-quan-gd4-tich-hop · nền ff63611d · [Sổ](../tasks/GD4-tich-hop.md) · [Mẫu đã duyệt](GD4-tich-hop-15.03-Icon95.md). Đã duyệt phạm vi sửa hiển thị theo yêu cầu CX-077 và CX-043. Chờ nghiệm thu kết quả.

P3. Mở Trade, xem hàng bình cổ, AK-47, ống ngắm chấm đỏ nhỏ và thịt. Thử lọc trước khi thu ảnh 208/256 px xuống vùng 74 px trên PC và 25 px trên cảm ứng (súng rộng 60 px). So cùng tỉ lệ với bản cũ. Giữ màu, nét vẽ, bố cục, dữ liệu giao dịch và đường dự phòng. Không đổi PNG gốc, không publish.

Phạm vi tools/icons, src/Client/UI (ảnh đóng gói, chọn ảnh và khay Trade), tests/ItemIcons.spec.luau, tài liệu và bằng chứng 15.03. Kiểm 538 mã, hai build, Lune, lint, ảnh Studio, EN/VI. Thiết bị thật ghi riêng. Hoàn tác bằng bỏ thay đổi CX-077.

P1 đạt. Đã kiểm nhánh, Git, LFS, công cụ, các nhánh PR và nguồn. Bài học L-20261223-workflow-{474f,7d0c,0d39,d114,870b,fb9a,4fc1}, L-20261223-ui-{f82d,a344,effc,352c,63da,76fc}, L-20261231-ui-{4a53,7a4c,5e22}, L-20261223-test-{749b,e358,3b5a}, L-20261231-test-{744e,d3ff,a69f}.

## Kết quả

- Bản cũ đưa ảnh 208 px và súng 256 px vào ô 74 px. Khi thu mạnh, bộ lọc mặc định chỉ nội suy bốn điểm lân cận, có thể bỏ qua nét nhỏ. Xem [ResamplerMode](https://create.roblox.com/docs/reference/engine/enums/ResamplerMode). Không bật Pixelated.
- Đóng gói bằng pack79.py từ PNG nguồn, Lanczos. [Bản thử 74](../design/GD4/ui15/quality97/Compare97.jpg) mềm khi phóng. Chọn [96 px](../design/GD4/ui15/quality97/Compare96px.jpg) để giữ chi tiết ở cỡ ảnh Tuán gửi. Hàng trên cũ, dưới mới. Chỉ áp dụng hai khay giao dịch. Nếu thiếu ảnh hoặc bộ nhớ, dùng lại Bag.viewOf. Mỗi build từ 30.883.921 lên 38.582.180 byte. Chưa đo thời gian tải trên thiết bị thật.
- P2–P5 đạt trên bản Base cục bộ PlaceId 0, khóa bốn đường lấy DataStore, dữ liệu mẫu, không gửi giao dịch. Studio Play, khay trái cũ và phải mới. [PC EN](../design/GD4/ui15/quality97/FinalTrade97.jpg), [iPhone 7](../design/GD4/ui15/quality97/Phone7Trade97.jpg), [iPhone 17 Pro](../design/GD4/ui15/quality97/Phone17Trade97.jpg) giả lập. Bản thử [PC 74](../design/GD4/ui15/quality97/Trade97.jpg) và [PC VI 96](../design/GD4/ui15/quality97/Trade96px.jpg) dùng cùng giao diện. Trên mobile chỗ hiển thị rất nhỏ, chi tiết mảnh vẫn khó đọc. P6 đã về default, Stop, Edit, đóng đúng phiên QA và dọn bản sao cùng khóa.
- Trước sửa 914/915, sau sửa 915/915 trong 115 tệp. StyLua và Selene đạt. Không có tools/validate. Hai build riêng CX077-source và CX077-Raid đúng vai 64 dịch vụ mỗi bên qua bản check-places chỉ thay đường dẫn. Xuất 1.777 khóa. Kiểm giải nén 1.950 ảnh đủ byte, 966 ảnh mới. Play tải cả hai cỡ cho 538/538 mã. Chưa đo CI, máy thật và Dev. Chờ Tuán duyệt CX-077, giữ 86/97.

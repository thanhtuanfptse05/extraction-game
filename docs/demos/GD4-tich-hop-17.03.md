# 17.03 · **Danh mục và tiêu hao** · Dùng đồ thật từ CatalogGD4. Đối chiếu hiệu ứng, độ bền, icon và mô tả với Consumab
les.

Đã duyệt thực hiện theo CX-043 và lời giao tiếp tục toàn bộ. [Sổ tích hợp](../tasks/GD4-tich-hop.md). Codex kiểm trên codex/tiep-quan-gd4-tich-hop, mốc trước 47e9700c. Dùng hồ sơ giả ở bản 16.04, tách mô phỏng và Studio. Giữ luật đã chốt, không ghi kho thật hoặc publish. P1 đạt. Bài học kiểm thử L-20261223 nhóm 749b e358 3b5a 744e d3ff a69f.

## Kết quả kiểm cục bộ

Đối chiếu mã, icon, tên EN/VI và trường use của 19 thuốc, 9 ống và 2 đồ uống với Items và Consumables. Không có trường mô tả dài riêng cho từng món. raw=false ở 10 dòng chỉ do thứ tự liệt kê vết thương. Đã so từng tập, không lệch thành phần. Khi dùng, Items lấy đúng thứ tự ưu tiên của Consumables. Qua UseItem trong Raid, CT4 hồi 65 lên gần 100 HP, độ bền 50 xuống 15. TS5 bật miễn đau, NU6 giảm hệ số tiêu hao thể lực từ 1 xuống 0,7. Hai món dùng một lần đều hết. 27 mã còn lại chỉ kiểm dữ liệu và bài tự động.

[Số đo](bang-chung/Integration17/17.03.json) · Mốc 16.04 đã qua 924/924 bài, StyLua, Selene, hai vai, 33 mốc và 1.813 khóa. Chưa kiểm Dev hoặc thiết bị thật.

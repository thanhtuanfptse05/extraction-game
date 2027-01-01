# 17.01 · **Tai nghe và HUD** · Đổi mũ, so tầm nghe súng, quái, bước chân PvP và la bàn điện thoại.

Đã duyệt thực hiện theo CX-043 và lời giao tiếp tục toàn bộ. [Sổ tích hợp](../tasks/GD4-tich-hop.md). Codex kiểm trên codex/tiep-quan-gd4-tich-hop, mốc trước 197d95cc. Dùng hồ sơ giả ở bản 16.04, tách mô phỏng và Studio. Giữ luật đã chốt, không ghi kho thật hoặc publish. P1 đạt. Bài học kiểm thử L-20261223 nhóm 749b e358 3b5a 744e d3ff a69f.

## Kết quả kiểm cục bộ

Studio Raid PvP, hồ sơ giả. Đổi mũ qua InventoryService và đo hệ số thật. Từ không mũ đến T7, súng 160 → 240 stud, quái 90 → 135, bước chân chạy PvP 42 → 63. La bàn ẩn với súng ở 200 khi không mũ, hiện khi đội T7, ẩn ở 241. Không hiện khi tự bắn. Vụ nổ không hưởng hệ số. Tháo mũ trở về 160. [Ảnh ở 200 stud](bang-chung/Integration17/Compass17.jpg). Đã trả giả lập về mặc định. Chỉ xác nhận giá trị và HUD. Chưa nghe bằng tai do ba mã âm thanh trong cấu hình đều trống. Studio có cảnh báo TexturePack khi chạy bản cục bộ.

[Số đo](bang-chung/Integration17/17.01.json) · Mốc 16.04 đã qua 924/924 bài, StyLua, Selene, hai vai, 33 mốc và 1.813 khóa. Chưa kiểm Dev hoặc thiết bị thật.

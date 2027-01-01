# 17.02 · **PvP và tiến trình** · Hạ một người chơi, so tổng kết, XP và nhiệm vụ phù hợp. Không tính thiếu hoặc hai lần
.

Đã duyệt thực hiện theo CX-043 và lời giao tiếp tục toàn bộ. [Sổ tích hợp](../tasks/GD4-tich-hop.md). Codex kiểm trên codex/tiep-quan-gd4-tich-hop, mốc trước 9fbb3fb9. Dùng hồ sơ giả ở bản 16.04, tách mô phỏng và Studio. Giữ luật đã chốt, không ghi kho thật hoặc publish. P1 đạt. Bài học kiểm thử L-20261223 nhóm 749b e358 3b5a 744e d3ff a69f.

## Kết quả kiểm cục bộ

StudioTestService mở 2 người chơi giả lập thuộc 2 đội. Gọi CombatService.damage với sát thương chí mạng, đánh lại cùng mục tiêu, đưa người thắng tới điểm rút bằng devExtract. Hai client gửi lại bảng tổng kết thật. Người bị hạ nhận 0 XP. Người thắng có 1 mạng PvP, 0 PvE, đúng 270 XP. Sự kiện hạ người chỉ phát một lần. Nhiệm vụ q_sample_weapons_rep đang hoạt động giữ kill_any ở 0 theo bộ lọc enemy của QuestRaidService. Chưa có nhiệm vụ đếm hạ người riêng trong danh mục. Không đo đường đạn.

[Số đo](bang-chung/Integration17/17.02.json) · Mốc 16.04 đã qua 924/924 bài, StyLua, Selene, hai vai, 33 mốc và 1.813 khóa. Chưa kiểm Dev hoặc thiết bị thật.

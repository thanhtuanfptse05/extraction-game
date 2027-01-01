# 17.04 · **Bản đồ chung** · Kiểm tra dấu nhiệm vụ, ping, địch và điểm rút riêng cùng hoạt động, không lộ thông tin đội
 khác.

Đã duyệt thực hiện theo CX-043 và lời giao tiếp tục toàn bộ. [Sổ tích hợp](../tasks/GD4-tich-hop.md). Codex kiểm trên codex/tiep-quan-gd4-tich-hop, mốc trước b590307a. Dùng hồ sơ giả ở bản 16.04, tách mô phỏng và Studio. Giữ luật đã chốt, không ghi kho thật hoặc publish. P1 đạt. Bài học kiểm thử L-20261223 nhóm 749b e358 3b5a 744e d3ff a69f.

## Kết quả kiểm cục bộ

Mở hai client Studio PvP, hai nhân vật cách nhau 15 stud ở vùng thử trên cao. A có q_sample_zone và gửi ping nguy hiểm. Khi nhìn thẳng, A hiện đủ dấu nhiệm vụ, ping, đối thủ và điểm rút 1. B chỉ thấy đối thủ và điểm rút 2. Không có chỉ số lối ra trên Player công khai hay thuộc tính của đối thủ trên client. Thêm tường che và gỡ nhiệm vụ làm hai chấm địch cùng mất, A mất dấu nhiệm vụ, ping chỉ còn ở A. Lần đầu lấy mẫu sớm, đã đổi sang chờ xác nhận từng client. Đo hiển thị và phân phối trong tình huống này, chưa kiểm trên mạng Dev.

[Số đo](bang-chung/Integration17/17.04.json) · Mốc 16.04 đã qua 924/924 bài, StyLua, Selene, hai vai, 33 mốc và 1.813 khóa. Chưa kiểm Dev hoặc thiết bị thật.

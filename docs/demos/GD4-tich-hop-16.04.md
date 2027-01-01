# 16.04 · Màu và mesh Cửa Hầm

Đã duyệt thực hiện theo yêu cầu tiếp tục từ 239a8742, quy ước CX-043 và [sổ tích hợp](../tasks/GD4-tich-hop.md). Codex kiểm trên codex/tiep-quan-gd4-tich-hop. Nguồn đối chiếu là [hồ sơ 04W v142](../../../extraction-game-sanh-can-cu/docs/demos/GD4-sanh-can-cu.md), tệp xuất và ảnh Play của mốc đó. Bản cục bộ dùng 16B-16.03.

Giả thuyết cần thử là sảnh, rau và hoa giữ màu của bản 04W, không thiếu mesh và không mất sàn khi đi bộ. Đối chiếu 1.260 mesh, 9 luống, kiểm sảnh, chợ và vườn ươm trong Studio. Giữ bố cục B, không thay luật, không sửa bản Team Create hoặc publish. Không thử hồ sơ thật. Dùng bản QA riêng có khóa kho. P1 đạt. Mốc quay lại 239a8742. G1 ngoài phạm vi vì kiểm bản đã duyệt.

Bài học L-20261223 theo nhóm workflow 474f 7d0c 0d39 d114 870b fb9a 4fc1, map 99c8 f5b4 11d3 2304 1eae 13d5 e370 4d3b 391d 4dc6 3cd8 fb71 be53 045f fda5 f741 bdaa 8ef4 63f6 0782, model bb0c 76a6 9639 8ad8 2894, test 749b e358 3b5a 744e d3ff a69f.

## Kết quả 16.04 trên PC

[Sảnh](bang-chung/Color16/Hall16.jpg) · [Vườn ươm](bang-chung/Color16/Nursery16.jpg) · [Chợ](bang-chung/Color16/Market16.jpg) · [Tuyến và số đo trước và sau](bang-chung/Color16/play.json)

Ảnh lấy trước khi chỉnh camera. Đối chiếu tệp xuất lưu của 04W v142, không mở Team Create. 1.157 mesh giữ bảng màu, 103 mesh nền theo B. [Trình kiểm](../../tools/base16/colors.py) nhận đường dẫn thư mục content của Studio. Đã so cả 1.260 tệp cài đặt và màu của 11.527.880 đỉnh với bộ dựng. 231 mesh hầm có 402 màu, quảng trường có 83. Hai mẫu cây đều có 63 màu. Không mất màu ở lá và hoa. Đã kiểm vị trí 9 luống. Không so độ sáng từng pixel giữa hai môi trường.

Khi đi qua X 50, Z 142, cột 0,47 stud bên mái 166 đẩy camera gần hơn 3 stud trong 1–2 khung hình. Thử riêng 4 chặng, tái hiện ở 2 chặng, hết sau khi cho camera đi qua cột mảnh bằng tag Cover. Giữ va chạm người tại đủ 40 cột của 10 mái. Bản 16.04 dựng lại đạt 11/11 lượt, không mất sàn hoặc ép camera. 5.066 mẫu sàn, 31.320 góc nhìn, 1.629 MeshPart đúng cỡ, 1.260/1.260 tệp nạp được. Đã dừng Play và so lại Edit. Chưa thấy phím F trong ảnh quầy ở lần kiểm thêm, vẫn để mở.

924/924 bài Lune, StyLua, Selene, Rojo, 33 mốc, hai vai và 1.813 khóa đạt. Không có tools/validate. Gói cục bộ build/Base16B-16.04 có 1.267 tệp đã kiểm băm, gồm bàn HTML hiện dùng. Không đổi vị trí hay hình học trên bàn. Chưa kiểm thiết bị thật hoặc publish. Mốc trước 239a8742.

# 16.03 · Vành căn cứ Cửa Hầm

- **Trạng thái** Đã duyệt thực hiện theo lời giao tiếp sau 16.02, [sổ tích hợp](../tasks/GD4-tich-hop.md) và [mẫu V3 đã duyệt](../../../extraction-game-vien-can-cu/docs/demos/GD4-vien-can-cu.md). Codex giữ số, kiểm và sửa lỗi trong phạm vi bản B. Tuán duyệt hình.
- **Nhánh** codex/tiep-quan-gd4-tich-hop, trước kiểm f37d85be, bản dựng d9c93620. Mốc quay lại 16.01-d9c93620-Base16B.zip. Không ghi vào nguồn 04W, V3 hoặc assets/maps.
- **Giả thuyết cần thử** Cổng vẫn đóng, khe nối ngăn người qua, người chơi tiếp cận được cổng và các chòi từ sân mà không bị vật cản ẩn. Thang và cửa tĩnh. Mẫu 03 ưu tiên nhịp 16 stud trong sơ đồ, 24 stud giữa tim trụ cổng.
- **Sẽ làm** Nhập lại 9 mô-đun và 2 cảnh ghép, đo theo V3, đối chiếu 93 vị trí vành với Base và bàn HTML. Thử đi, góc nhìn và va chạm trong Studio cục bộ trên PC, một người. Chỉ chỉnh lỗi đã tái hiện, không thêm luật, không publish, không sang 16.04.
- **P1** Đạt. Đã kiểm nhánh và PR, bộ xuất, Blender 5.3 và Studio. Giữ hồ sơ 15.03 ngoài Git nguyên trạng. Đo lại trên bản sao có khóa lưu.
- **Bài học** L-20261223 theo nhóm workflow 474f 7d0c 0d39 d114 870b fb9a 4fc1, map 99c8 f5b4 11d3 2304 1eae 13d5 e370 4d3b 391d 4dc6 3cd8 fb71 be53 045f fda5 f741 bdaa 8ef4 63f6 0782, model bb0c 76a6 9639 8ad8 2894, test 749b e358 3b5a 744e d3ff a69f.

## Kết quả trên bản cục bộ 16.03

[Đường cạnh chòi 029](bang-chung/Rim16/West29.jpg) · [Mặt sân](bang-chung/Rim16/GateTower.jpg) · [Khe trước sửa](bang-chung/Rim16/GateSeam.jpg) · [Số đo](bang-chung/Rim16/review.json) · [Play trước và sau](bang-chung/Rim16/play.json)

Blender 5.3 chạy lại nguồn trên bản sao. 9 mô-đun và 2 cảnh khớp số tam giác, kích thước, đủ UV, không có cạnh hở sau ghép điểm hoặc mặt suy biến. Mặt đứng 5 nhịp khớp đường bao ngoài 96,6%, tính cả khe là 91,6%, dưới mốc 93% khi tính khe. Giữ sơ đồ nhịp V3 đã duyệt. Hai cảnh là ví dụ. Vành 16B dùng 7 loại ở 93 vị trí, không đặt cửa phụ và góc vuông. 92 mối khớp tim dưới 0,000001 stud. Chênh lệch ở hai giá đèn mỗi tháp là dịch 0,103 stud từ V3 tới bản 04M.

P2–P6 kiểm bản QA riêng có khóa bốn đường vào kho. Trước sửa đi xuyên thang 12/12, khe giữa cánh cổng lọt 5 tia. Đã thêm va chạm thang tĩnh và nẹp thép lùi ở cổng. Sau sửa chặn đủ 15/15 lượt thử ép, không lọt tia nào trong 29.745 mẫu. Đi bộ tới 12 chân thang từ gần chòi và từ bãi xe tới cổng đạt 13/13, không mất sàn hoặc camera dưới 3 stud. Chòi 029 đi vòng phía tây nhà 198. Kiểm lại 30 tim đường, 5.066 mẫu sàn, 31.320 hướng camera không vướng. Nạp đủ 1.260 mesh. Dừng Play, xác nhận Edit giữ nguyên. Không thử di động, nhiều người hoặc lưu thật. 924/924 Lune, 33 mốc không lỗi, hai place đúng vai và 1.813 khóa. Không có tools/validate.

Bản dựng mới dùng tools/base16/Build.ps1. Giữ mã và bản sao 16.02. Bàn HTML và ZIP ngoại tuyến có nẹp và giá đèn, không đổi mặt bằng hay khóa lưu. 130 model, 282 vị trí, tab 04 không cảnh báo. Sao lưu trước sửa có hậu tố -truoc-16.03.html. Dừng chờ theo yêu cầu. Không sang 16.04.

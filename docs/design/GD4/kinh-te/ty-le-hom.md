# Tỷ lệ đồ trong 7 cấp hòm, bản thử GĐ4

Tuán chốt luật và các mốc trong quyết định [CX-003](../../quyet-dinh-moi.md). Các số trong bảng là số thử. Nguồn dữ liệu là `tools/economy/may.js`, dùng chung với trang Mạng lưới đồ vật và xuất ra `so-kinh-te.json`.

## Cách bốc đồ

Hòm cấp thấp trung bình hai món, hòm cấp cao trung bình ba món. Bốc số lượt nguyên trước. Nếu trung bình là 2,25 lượt, hòm luôn bốc hai lượt và có 25% cơ hội bốc thêm lượt thứ ba. Một lượt vật liệu có thể cho một chồng. Mỗi hòm còn nguyên có ít nhất một lượt ra món hoặc tiền.

- Hòm thường có 50% cơ hội bốc đồ sưu tầm ở mỗi lượt. Trong 50% còn lại, tỷ lệ là 80% vật liệu, 15% tiền và 5% sách hoặc bản vẽ. Như vậy tỷ lệ trên mọi lượt thường lần lượt là 50%, 40%, 7,5% và 2,5%.
- Hòm có thẻ dùng một lượt trong tổng số lượt để bảo đảm một món sưu tầm đúng loại trên thẻ. Các lượt còn lại chọn nhóm đồ như hòm thường. Nếu một lượt thêm đã chọn đồ sưu tầm, áp dụng 20% cơ hội ưu tiên loại trên thẻ. Nhánh còn lại chọn loại theo khu như thường. Thẻ chọn loại sưu tầm, còn bậc hiếm theo bảng của cấp hòm.
- Hồ Marlow có ba mức trên cùng bản đồ (D-174, D-175, ngày 01/01/2027). Hòm đặt cố định: Dễ cấp 1, 2, 3; Thường cấp 2, 3, 4; Khó cấp 3, 4, 5. Điểm hòm xịn bốc mỗi trận: Dễ ra cấp 4; Thường ra cấp 5 và đúng một hòm cấp 6; Khó ra cấp 6 và đúng một hòm cấp 7. Đồ sưu tầm bậc 7 vẫn có cơ hội xuất hiện ở tất cả các cấp hòm.

## Bảng thử

Mỗi hàng cộng thành 100%. Cột bậc 1–7 là tỷ lệ có điều kiện khi đã chọn nhóm đồ sưu tầm. Hai cột cuối là xác suất gặp ít nhất một món sưu tầm bậc 7 khi mở trọn hòm.

| Cấp hòm | Lượt trung bình | Bậc 1 | Bậc 2 | Bậc 3 | Bậc 4 | Bậc 5 | Bậc 6 | Bậc 7 | Hòm thường có món bậc 7 | Hòm có thẻ có món bậc 7 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 2 | 56,26% | 28% | 11% | 4% | 0,60% | 0,10% | 0,04% | 0,040% | 0,060% |
| 2 | 2 | 34,92% | 32,40% | 19% | 9% | 4% | 0,60% | 0,08% | 0,080% | 0,120% |
| 3 | 2,25 | 11,80% | 24% | 30% | 20% | 10% | 4% | 0,20% | 0,225% | 0,325% |
| 4 | 2,5 | 4% | 10% | 24% | 28% | 22% | 11,52% | 0,48% | 0,599% | 0,838% |
| 5 | 2,5 | 2% | 6% | 16% | 28% | 28% | 18,87% | 1,13% | 1,406% | 1,966% |
| 6 | 2,75 | 1% | 3% | 9% | 24% | 33% | 27,75% | 2,25% | 3,062% | 4,165% |
| 7 | 3 | 0,50% | 1,50% | 5% | 17% | 33% | 39,61% | 3,39% | 4,999% | 6,637% |

## Kết quả mô phỏng

Kịch bản dễ mở ba hòm cấp 1 và một hòm cấp 2. Kịch bản khó mở một hòm cấp 4 và một hòm cấp 5. Cả hai dùng hòm thường, lục hai xác lính và giữ chi phí đạn, thuốc, sửa đồ của mô hình kinh tế hiện tại.

| Chỉ tiêu | Mốc đã chốt | Kết quả tính |
|---|---:|---:|
| Gặp món sưu tầm bậc 7 ở map dễ | 1 trong 500 trận rút thành công | 1 trong 500,43 trận |
| Gặp món sưu tầm bậc 7 ở map khó | 1 trong 50 trận rút thành công | 1 trong 50,09 trận |
| Hòm cấp 7 có món sưu tầm bậc 7 | 1 trong 20 hòm | 1 trong 20,00 hòm thường |
| Mua lại một bộ đồ cấp 4 | Khoảng 4 trận rẻ | 4,03 trận rẻ |
| Giá trung bình một món sưu tầm bậc 7 | Khoảng 10 trận rẻ | 9,97 trận rẻ |
| Lời khi rút thành công ở map khó | 4–5 trận rẻ | 4,77 trận rẻ |

Lợi nhuận ước tính là 1.004 tiền ở map dễ và 4.789 tiền ở map khó. Đồ sưu tầm trong hòm là nguồn thu lớn nhất trong cả hai kịch bản, chiếm xấp xỉ 51% và 60% tổng thu trước chi phí. Bộ số 535 món có 0 món hở giá.

Lượt bốc độc lập bằng số ngẫu nhiên kiểm lại kết quả. Trong hai triệu trận dễ có 3.869 trận gặp đồ bậc 7. Trong một triệu trận khó có 20.051 trận gặp đồ bậc 7. Trong một triệu hòm cấp 7 thường có 49.596 hòm ra bậc 7, và một triệu hòm cấp 7 có thẻ cho 66.336 lượt ra bậc 7. Nhánh thử ưu tiên theo thẻ chạy ở 19,978% lượt sưu tầm sau món bảo đảm.

## Cần đo lại sau D-175

Mốc 1 trong 50 trận khó được tính cho trận mở một hòm cấp 4 và một hòm cấp 5. Hai cấp này vẫn là hòm đặt cố định của mức Khó, nên kịch bản đó còn đúng với người không tới điểm hòm xịn. Từ D-175 mỗi trận Khó luôn có một hòm cấp 7 ở một trong các điểm trúng. Tính từ cột "Hòm thường có món bậc 7" của bảng thử:

| Trận Khó mở | Gặp món sưu tầm bậc 7 |
|---|---:|
| Một hòm cấp 4, một hòm cấp 5 (kịch bản cũ) | 1 trong 50,1 trận |
| Thêm một hòm cấp 6 ở điểm trúng | 1 trong 20,0 trận |
| Thêm hòm cấp 7 của trận | 1 trong 14,5 trận |
| Thêm cả một hòm cấp 6 và hòm cấp 7 | 1 trong 10,3 trận |

Hòm cấp 7 là một trong các điểm trúng rải trên cả bản đồ, không phải trận nào người chơi cũng tới được, nên tỷ lệ thật nằm giữa dòng đầu và dòng cuối. Mức Thường chưa có kịch bản trong mô hình. Các số trong bảng thử chưa đổi; chỉnh tỷ lệ hay giữ là việc Tuán quyết sau khi có số lượt mở hòm từ chơi thử.

Chạy lại phép tính bằng `node tools/economy/xuat.js --kiem`. Các mốc 500, 50 và 20 dùng hòm thường vì mô hình chưa có tỷ lệ hòm gắn thẻ theo tuyến. Hòm có thẻ có thêm xác suất do lượt sưu tầm bảo đảm. Cần đo lại sau khi bố trí thẻ lên map và có số lượt mở hòm từ chơi thử.

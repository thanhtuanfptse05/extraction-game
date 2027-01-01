# Báo cáo bố cục đầu tiên: Cửa Hầm và Hồ Marlow

Ngày 01/01/2027, phiếu [GD5-BAN-2D](../../../demos/GD5-ban-2d-moi-map.md). Đo trên bản 2D đã so với place đang chạy: căn cứ bản 153, trận bản 85. Chưa sửa gì trong map.

## Kết luận

1. **Cửa Hầm có một lỗi thật.** Người chơi đi xuyên được bức tường ở hai đầu hầm, tầng trệt, rồi đi vào khoảng trống sau núi.
2. **Hồ Marlow không có lỗi nào theo các ngưỡng đã chốt.** Mọi cửa, phòng, khu, điểm vào và điểm rút đều tới được.
3. **Góc tây nam Hồ Marlow, quanh Làng tre, đáng sửa trước.** Nơi ít người ghé nhất, một ngã rẽ không thấy mốc, một chỗ chắn đường và mảng đất thừa lớn nhất đều nằm ở đây.
4. **Hai cầu được dùng gần ngang nhau:** 55% và 48% số chuyến. Số 47% và 26% trong phiếu ban đầu sai, vì lúc đó chỉ đếm một vệt hẹp trên mặt cầu.

Tỉ lệ ghé và dòng người là mô phỏng, không phải số từ người chơi thật. Mục “Kết luận nào vững” ghi phần nào đổi khi đổi giả định.

## Cửa Hầm

![Bản phân tích Cửa Hầm](bao-cao-can-cu.png)

### Lỗi: đi lọt ra sau núi

- **Ở đâu:** hai buồng thang ở hai đầu hầm, x = −190 và x = 190, z từ −74 đến −51.
- **Vì sao:** tường có hình nhưng không có khối va chạm ở tầng trệt. Bên ngoài vẫn có nền phẳng, nên người chơi đi tiếp được chứ không rơi.
- **Mức đề xuất:** P2. Người chơi ra khỏi vùng chơi nhưng không mất đồ.
- **Cách sửa:** thêm khối va chạm trong suốt theo đúng tường đã vẽ. Không đổi hình.
- **Chắc tới đâu:** đã tra tệp place, rồi quét một khối cỡ người bằng phép va chạm của Studio trên tệp căn cứ cùng bản 16B: cả hai đầu không có gì chặn trong 40 stud, còn hai chỗ đối chứng trong sảnh thì bị chặn. Chưa cho nhân vật chạy thử.

![Chỗ đi lọt ở đầu tây](bao-cao-can-cu-loi.png)

### Cần xem

| Việc | Số đo | Nhận xét |
|---|---|---|
| Đất ít ai cần tới | 23,3% đất đi được. Ba mảng lớn: 18.269 stud² tại (161, 307), 9.710 tại (443, 106), 7.298 tại (−181, 189) | Căn cứ cần chỗ thoáng nên số này không tự nó là xấu. Mảng đầu nằm cạnh bãi xe, có thể thêm việc để làm hoặc thu lại |
| Chỗ thắt cạnh quán rượu | Tại (−62, 147), rộng 40,9 stud, 28% chuyến đi sát | Đủ rộng. Tránh đặt thêm quầy hay nhân vật ở đây |
| Túi đất kín | 15 túi, lớn nhất 257 stud² tại (−277, 31) | Người không chui vào được. Đừng đặt đồ nhặt ở đó |
| Khoảng cách giữa các nhà dân | Chỉ số 1,66; rải ngẫu nhiên là 1 | Nhà cách nhau khá đều, nhưng không có cặp nhà cùng mẫu cùng góc đứng cạnh nhau |

### Đạt

- 18 trên 18 điểm tương tác và điểm vào đều tới được.
- Một chuyến ghé ba nơi dài trung vị 797 stud, đi bộ 1,1 phút.
- Ngã rẽ nào cũng thấy ít nhất một công trình mốc.

## Hồ Marlow

![Dòng người mô phỏng ở Hồ Marlow](bao-cao-ho-marlow.png)

### Nên xem trước: góc tây nam

| Việc | Ở đâu | Số đo |
|---|---|---|
| Khu ít người ghé nhất | Làng tre (1571, 759) | 3,8% chuyến, dù đồ xếp hạng 4 trên 25 và có 15 lính. Điểm rút gần nhất cách 791 stud |
| Ngã rẽ không thấy mốc nào | (1765, 617) | Cách Làng tre 241 stud |
| Vật chắn lòng đường | (1736, 641) | Còn 3 trên 10 stud, phải đi vòng ra lề |
| Đất ít ai cần tới | (1903, 632) | 12.920 stud², mảng lớn nhất map |

Một mốc cao nhìn thấy được từ ngã rẽ có thể xử lý nhiều dòng trong bảng cùng lúc. Đây là hướng để thử trên bản 2D, chưa phải kết luận.

### Cần xem khác

| Việc | Số đo |
|---|---|
| Điểm vào lệch nhau | Tới khu đầu tiên: nhanh nhất 10,5 giây (điểm vào 4), chậm nhất 23 giây (điểm vào 5), đi bộ |
| Khu ít ghé thứ hai | Đập cũ 4,7%. Đồ hạng 13 trên 25, điểm rút gần nhất cách 652 stud |
| Đồ nhiều hơn nguy hiểm | Bãi xe: đồ hạng 6, nguy hiểm hạng 16 trên 25 |
| Nguy hiểm hơn phần đồ | Trại đông cầu bắc: đồ hạng 22, nguy hiểm hạng 14 trên 25 |
| Chỗ trống trải nhất | Hai bờ hồ, bằng hình tròn bán kính 182 đến 198 stud, gấp đôi mức trung vị 91. Cầu bắc 155 |
| Xa chỗ nấp nhất | 37 stud tại (2052, 160), chạy 1,9 giây. Trung vị 8,9 stud |
| Đường nhìn quá 300 stud | 8 đường, dài nhất 364, gần Đập cũ |
| Ngã rẽ không thấy mốc | Thêm hai chỗ: (2195, 730) và (1964, −126) |
| Vật chắn lòng đường | Thêm năm chỗ, mỗi chỗ còn 2 đến 3 stud trong lòng đường. Đều đi vòng qua lề được |
| Đất ít ai cần tới | 8% đất đi được. Mảng thứ hai 12.604 stud² tại (1453, −734), cạnh Ga hàng |

### Đạt

- 129 cửa, hẹp nhất 5,3 stud (ngưỡng 5). 63 phòng, cạnh ngắn nhất 16 stud (ngưỡng 16), phòng nào cũng vào được.
- 62 trên 62 điểm tới được. Mỗi khu có từ hai lối vào trở lên. Không có chỗ nào bịt lại là cắt đứt đường.
- Nơi nhiều đồ thì nhiều lính: tương quan thứ hạng 0,93.
- Mọi điểm vào cách lính của khu trên 150 stud, gần nhất 154.
- Cây và đá rải tự nhiên: chỉ số 1,26 và 1,40.

## Kết luận nào vững

Chạy lại mô phỏng Hồ Marlow bảy lần, mỗi lần đổi một giả định: số ngẫu nhiên, ghé 2 hoặc 4 nơi, ngại hoặc không ngại đi vòng, không quan tâm đồ nhiều ít.

| Kết luận | Qua bảy lần chạy |
|---|---|
| Làng tre và Đập cũ nằm trong ba khu chính ít ghé nhất | 7 trên 7 |
| Nông trại nằm trong ba khu đông nhất | 7 trên 7 |
| Xưởng máy nằm trong ba khu đông nhất | 6 trên 7 |
| Cầu bắc so với cầu nam | 51 đến 60% so với 48 đến 55%, cầu bắc luôn nhỉnh hơn |
| Đất ít ai cần tới | 7,2 đến 9,4% |
| Độ dài chuyến | **Không vững:** trung vị từ 3.078 đến 4.837 stud. Chỉ tin sau khi có số chơi thật |

Chuyến mô phỏng ưu tiên nơi nhiều đồ và ít phải vòng. Chưa tính nhiệm vụ, sức mạnh địch và người chơi khác. Thời gian chỉ tính đi bộ, không tính dừng nhặt đồ hay đánh nhau.

## Bản 2D khớp place tới đâu

| Place | Khớp | Ghi chú |
|---|---|---|
| Cửa Hầm | 281 trên 282 món | Trạm rửa giày trong game lệch 0,14 stud về phía bắc |
| Hồ Marlow | 7.817 trên 7.817 món | Vị trí, góc và cỡ |

Dung sai tạm: 0,1 stud, 0,5 độ, cỡ 0,02 stud. Trên bản sao của mỗi place, mình đã cố ý dời, xoay và xóa món (thêm một món thừa ở Hồ Marlow); bước so bắt được đủ.

Số liệu đọc từ tệp place tải về. Script đọc đã chạy thử trong Studio với Cửa Hầm: cùng 51.176 khối, 20 món lấy ngẫu nhiên khớp vị trí và cỡ. Góc của căn cứ trên máy lưu khác bản online nửa vòng, dù nhìn giống hệt; script nay tự quy về một kiểu. Chưa chạy thử trong Studio với Hồ Marlow.

Ba điều trong game mà người sửa map nên biết:

- Ở Cửa Hầm, chín khung nhà trong game bị xén một cạnh từ 0,07 đến 0,53 stud so với bản vẽ. Vị trí không đổi.
- Ở Hồ Marlow, 12 tảng `rock_flat` cao 1,63 stud đang chặn người, trong khi bố cục coi là bước qua được.
- Ở Hồ Marlow, `bush_a`, `bush_b`, `basket` và `pole` không chặn người.

## Việc kế tiếp để chọn

1. Sửa lỗi đi lọt ở hai đầu hầm. Việc nhỏ, là lỗi chứ không phải đổi thiết kế.
2. Đợt 3 của phiếu: kéo sửa được Hồ Marlow, rồi vẽ hai phương án cho góc tây nam.

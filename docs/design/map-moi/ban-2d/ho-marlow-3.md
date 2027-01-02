# Hồ Marlow 3: bản thiết kế lại trên 2D

Bản này chỉ có trên bản 2D. Chưa có gì đổi trong Studio, trong game hay trong `src/`.

**Việc Tuán giao (02/01/2027):** “có nhiều bình luận của người chơi thử là map hồ marlow này nó đang bị nhiều thứ quá, rối mắt, khó nhìn, rồi là các vấn đề khác tương tự, thì giờ tạo 1 cái bản mới cho hồ marlow rồi tái thiết kế lại toàn bộ trên bản 2D này, vị trí spawn quái như nào cho hợp lý rồi tới các vấn đề khác, tự nghiên cứu, phân tích, tìm kiếm, tham khảo và tự xử lý vấn đề. tôi muốn kết quả là 1 bản hồ Marlow 3 đã được chỉnh sửa tối ưu lại toàn bộ.”

**Tuán xem bản đầu rồi nhắn (02/01/2027, sáng):** “cái mới như kiểu là có nhiều cái đồ tự đặt giữa đường ý ? thử sửa lại xem. đây là bản tham khảo từ codex tôi bảo nó sửa tương tự”. Bản đầu cắt đường nhìn bằng các cặp vật chắn so le và chốt bao cát đặt ngay trong lòng đường (100 món chắn chạm lòng đường, bản đang chạy là 71). Bản này bỏ hết: **không còn vật chắn nào trong lòng đường**, đường nhìn dài được cắt bằng khúc lượn của đường và vật ở lề. Xem mục “Lòng đường luôn trống”.

Mở `Ban-quy-hoach-2D.html`, bấm **Hồ Marlow 3** ở đầu trang. Nút **Hồ Marlow** vẫn là bản đang chạy để so. Phiếu: [GD5-HO-MARLOW-3](../../../demos/GD5-ho-marlow-3.md).

## Cách hiểu việc này

Chưa được Tuán xác nhận; sai chỗ nào thì sửa theo lời Tuán.

1. **Giữ khung:** hồ, sông, đồi, hai cầu, 10 con đường, mọi ngôi nhà, vị trí 17 khu, 6 điểm vào và 6 điểm rút (Tuán duyệt câu 57). **Một chỗ khung có đổi:** hai trục đường chính được nắn thêm 7 khúc lượn và nhánh Làng tre nhích 2,5 stud, vì lòng đường để trống thì chỉ còn cách đó để cắt đường nhìn dọc đường (bảng ở mục “Lòng đường luôn trống”). Đầu mút, ngã ba, cầu và đoạn đường qua khu giữ nguyên.
2. **Xếp lại mọi thứ đặt trên khung:** đồ ngoài sân, đồ ven đường, cây, đá, bụi cỏ, chỗ địch ngoài khu.
3. **Giữ số lượng của lớp chơi:** 280 hòm và cấp từng hòm, 558 chỗ lính, 72 chỗ quái, 8 trại, 7 hang, 10 nhóm quái rừng, 8 toán trên đường (Tuán chốt câu 51 đến 56). Chỉ đổi vị trí.
4. **Một kết quả, không phải hai phương án**, vì Tuán yêu cầu một bản đã tối ưu. Mọi số trong luật dưới đây là đề xuất (TẠM) cho tới khi Tuán chốt.

## Vì sao bản cũ rối mắt

Số đo trên bản đang chạy (8.739 món):

- 938 món đồ đứng ngoài sân của 17 khu, mỗi khu 32 đến 108 món. Phần lớn là đồ nhỏ rải đều, không món nào nổi lên làm mốc.
- 1.704 cây ở đất thấp, phần lớn đứng lẻ rải khắp lối đi. Khoảng 285 cây có tán chồng lên cây bên cạnh. Cây mọc sát mép đường và sát ranh khu nên che cả đường lẫn khu.
- 876 cây, đá và đồ nằm trong 20 stud quanh đường. 6 chỗ vật chắn chỉ chừa 2 đến 3 stud trong lòng đường (người rộng 3,2).
- 877 tảng đá, trong đó khoảng 280 tảng nhỏ rải rác không thuộc mỏm đá nào.
- Dù nhiều vật như vậy vẫn còn 8 đường nhìn dọc đường dài quá 300 stud (dài nhất 364): vật nhiều nhưng không đứng đúng chỗ cần chắn.

Lớp địch:

- Mỗi điểm vào đều có một chỗ địch ngoài khu cách 90 đến 127 stud; mỗi điểm rút có một chỗ cách 94 đến 141 stud. Tầm nhìn của địch là 46 đến 55 stud, nghe súng 80 đến 180 stud (`Config/Enemies`, `Data/Enemies`), trại rộng 45 stud, lính đi tuần thêm 14 đến 18. Nghĩa là người chơi vừa vào trận hoặc đang chờ rút đã nằm trong tầm của một trại.
- Hai điểm vào V2 và V4 có trại lính là “khu đầu tiên” (10,5 và 14,1 giây đi bộ), bốn điểm còn lại mất 18 đến 23 giây. Đây là nguồn của chênh lệch lúc vào trận.
- 16 chỗ quái rừng và 3 chỗ lính đứng lọt trong thân cây hay vật chắn.
- Trại, hang, nhóm quái và toán đường đặt lẫn vào nhau, không có quy luật để người chơi đoán trước chỗ nào gặp gì.

## Luật của Hồ Marlow 3

Số nằm ở `LUAT` trong `tools/ban-2d/tao_marlow3.py`. Mỗi món bị bỏ, dời hay thêm đều có một lý do; bảng đếm theo lý do in ra khi chạy lệnh.

### Dọn vật: mỗi món phải có việc

| Luật | Số (TẠM) | Vì sao |
|---|---|---|
| Khối lớn (từ 45 stud² hoặc cao từ 8 stud) giữ nguyên | | Đây là mốc và là chỗ nấp chính của khu. |
| Lối trước mỗi cửa trống | 12 stud | Ra khỏi cửa phải thấy sân, không vấp đồ. |
| Đồ nhỏ rải rác ngoài sân bỏ hết | dưới 12 stud² hoặc thấp hơn 2,4 | Không che được người, chỉ thêm nhiễu. |
| Đồ vừa dựa vào khối lớn hay tường: mỗi khối giữ một món | trong 2,5 stud | Gom thành cụm đọc được từ xa. |
| Đồ vừa đứng riêng: gom thành “đảo” | đảo cách nhau từ 24 stud, mỗi đảo tối đa 2 món | Giữa hai chỗ nấp có khoảng lộ, người chơi phải chọn lúc băng qua. |
| Chỗ nấp ven đường thành trạm | cách nhau từ 60 stud, tối đa 2 món | Chạy 3 giây tới trạm kế. |
| **Lòng đường luôn trống** | mọi vật chắn cách mép đường từ 1,5 stud | Đồ đứng giữa đường trông như bị đặt bừa và chặn lối; bản đang chạy có chỗ chỉ chừa 2 stud. Món lấn vào thì đẩy ra lề, lề hết chỗ thì bỏ. |
| Cây cách mép đường và ranh khu | từ 14 stud | Tán không che đường, khu hiện ra từ xa. |
| Cây ở đất thấp đứng thành lùm | từ 3 cây, cách nhau trong 20 stud | Lùm cây là vật che và là mốc; cây lẻ chỉ làm rối. |
| Hai gốc cây không sát hơn | 0,62 lần tổng bán kính tán | Hết tán chồng tán. |
| Cây sâu trong đồi thưa dần | sâu hơn 35 stud giữ 60%, hơn 90 giữ 35% | Không ai tới, giảm số khối cho điện thoại. |
| Đá viền đồi giữ, đá đứng riêng cách nhau | từ 45 stud | Đá viền cho thấy mép đồi. |
| Đá nhỏ chỉ giữ cạnh mỏm đá lớn | trong 8 stud, tối đa 2 | |
| Bỏ đá phẳng | 12 tảng | Trông như bước qua được nhưng chặn người (người chơi không leo được). |
| Bụi, dương xỉ chỉ giữ dưới gốc cây hay cạnh đá | trong 7 stud | |

Sau khi dọn, bộ dựng **để lại** những món đang làm việc, dùng đúng phép đo của `do.js`:

- Món đang cắt một đường nhìn dọc đường dài quá 300 stud (ngưỡng Tuán chốt), trừ món nằm trong lòng đường. Còn sót thì thêm một vật che ở chỗ đất trống gần giữa tia: ngoài khu là một mỏm đá ở lề hoặc ngoài bãi, trong sân khu là đúng loại vật lớn của khu đó (đống gỗ ở Xưởng cưa, container ở Ga hàng).
- Món là chỗ nấp duy nhất quanh đó: không điểm đi được nào cách vật che quá 40 stud (chạy 2 giây).
- Món là chỗ nấp của một chỗ lính đứng ngoài trời (trong 12 stud, bằng tầm tìm chỗ nấp của địch) hoặc có hòm dựa vào (trong 3 stud).

### Lòng đường luôn trống

Đo bằng cách đếm món chắn có chân chạm lòng đường (không tính cầu):

| | Hồ Marlow | Hồ Marlow 3 bản đầu | Hồ Marlow 3 bây giờ |
|---|---|---|---|
| Món chắn chạm lòng đường | 71 | 100 | 0 |
| Làn trống hẹp nhất, 10 đường | 2 đến 10 stud | 5 đến 10 stud | cả lòng đường (10 đến 14 stud) |
| Đường nhìn dọc đường quá 300 stud | 8 | 0 | 0 |

Đường thẳng mà lòng đường trống thì nhìn suốt được. Không đặt vật vào đường thì phải cho đường lượn: tại mỗi chỗ dưới đây tim đường lệch sang bên 13 đến 17 stud trên một đoạn dài 120 stud, và một mỏm đá đứng đúng chỗ tim đường cũ. Đi trên đường thấy đường vòng qua mỏm đá, không thấy vật chắn giữa đường.

| Đường | Tâm khúc lượn (x, z) | Lệch | Cắt đường nhìn nào |
|---|---|---|---|
| Trục bắc | 1777, −659 | 16,7 | Đoạn thẳng 528 stud từ Ga hàng tới Xưởng cưa (hai khúc lượn ngược bên nhau) |
| Trục bắc | 1866, −627 | 13,2 | như trên |
| Trục nam | 2012, 671 | 15,7 | Đoạn thẳng 445 stud giữa Làng tre và cầu nam |
| Trục bắc | 2736, −617 | 16,7 | Đường vào cầu bắc từ phía đông, 355 stud |
| Trục nam | 1550, −463 | 15,7 | Đoạn bắc nam phía tây, nhìn thẳng vào sân Ga hàng |
| Trục nam | 2326, 742 | 15,7 | Đường vào cầu nam từ phía tây, 353 stud |
| Trục bắc | 3199, 348 | 16,7 | Đoạn bắc nam qua Xưởng máy, 325 stud |
| Làng tre | 1621, 715 | 2,5 (trên 40 stud) | Không cắt đường nhìn; chỉ để mép đường thôi cắt qua một cột hiên |

Bảng này nằm ở `NAN` trong `tao_marlow3.py`, tìm bằng `python3 tools/ban-2d/tao_marlow3.py --tim-nan <thư mục tạm>`: dựng, xem đường nhìn nào không vật ở lề nào cắt được, thêm một khúc lượn gần giữa tia dài nhất, dựng lại. Khúc lượn không đặt sát khu (15 stud), sát ngã ba (25), sát điểm vào, điểm rút (25) hay đầu cầu (20), và đường mới phải nằm trọn trên đất thấp.

Tám toán gác đường đứng ở **lề đường**, sau một ụ bao cát đặt dọc mép đường; không lính nào của toán đứng trong lòng đường.

Hình: [Trục bắc qua Xưởng cưa](ho-marlow-3/6-duong-bac.jpg), [Trục nam tới cầu nam](ho-marlow-3/7-duong-nam.jpg) (bản đang chạy, bản đầu, bây giờ).

### Chỗ địch ngoài khu: đoán trước được, không đón lõng

| Luật | Số (TẠM) | Vì sao |
|---|---|---|
| Điểm vào cách mọi chỗ địch ngoài khu | từ 180 stud | Bằng tầm nghe tiếng súng to nhất của địch: phát súng đầu không kéo cả trại tới. |
| Điểm rút cách mọi chỗ địch ngoài khu | từ 150 stud | Trại rộng 45 + đi tuần 18 + tầm nhìn 60, thêm khoảng đệm. Chờ rút vẫn căng vì địch đuổi theo, không phải vì trại đặt sẵn ở đó. |
| Trại, hang, toán cách ranh khu | từ 100 stud | Hai trận đánh không dính vào nhau. |
| Trại và hang cách mép đường | 40 đến 70 stud | Giữ câu 39 của Tuán: thấy được từ đường, có vật chắn. |
| Vòng vật chắn của trại quay ra đường; miệng hang quay lưng vào đồi | | Người chơi thấy trại từ đường và biết lối vào. |
| Nhóm quái rừng cách đường và cách khu | từ 70 và 80 stud | **Đi đường gặp lính, rời đường gặp quái.** Người chơi tự chọn loại rủi ro. |
| Toán trên đường đứng ở lề sau ụ bao cát, cách đầu cầu | từ 80 stud | Ụ bao cát ở lề báo trước “có thể có lính” mà không chặn đường. Cầu không có lối vòng nên không đặt toán. |
| Rải đều, hai chỗ cùng loại tính như gần gấp đôi | | Vùng nào cũng có cả lính lẫn quái. |
| Trại, hang mới không bịt lối sau lưng | vật vòng ngoài cách mép đồi dưới 8 stud thì bỏ | |

Cách chọn: lưới 4 stud, lọc các ô thỏa luật cứng, rồi tôi luyện mô phỏng để khoảng cách nhỏ nhất giữa các chỗ là lớn nhất (`tools/ban-2d/marlow3_dich.py`, hạt giống cố định nên chạy lại ra đúng kết quả). Trại và hang chuyển nguyên cụm (lều, vật chắn, hòm, chỗ đứng, đường tuần). Chỗ trại, hang cũ trồng một lùm ba cây.

## Số đo trước và sau

Cùng bộ phép đo (`node tools/ban-2d/chay_do.js`). Dòng người và tỉ lệ ghé là mô phỏng, không phải số người chơi thật.

| | Hồ Marlow | Hồ Marlow 3 |
|---|---|---|
| Tổng số món | 8.739 | 6.599 |
| Đồ ngoài sân 17 khu | 938 (32 đến 108 mỗi khu) | 626 (22 đến 83) |
| Đồ ven đường | 290 | 150 |
| Cây ở đất thấp | 1.704 | 730 |
| Cây trên đồi | 2.239 | 2.033 |
| Đá | 877 | 610 |
| Cây, đá, đồ trong 20 stud quanh đường | 876 | 539 |
| Món chắn chạm lòng đường | 71 | 0 |
| Đường nhìn dọc đường quá 300 stud | 8 (dài nhất 364) | 0 |
| Làn trống hẹp nhất trong lòng đường, 10 đường | 2 đến 10 stud | cả lòng đường |
| Chỗ phải vòng ra lề | 6 | 0 |
| Xa vật che nhất | 37,2 stud | 39,1 stud |
| Tới chỗ nấp ngồi: trung vị, 75%, 90% | 8,9 / 17,9 / 26,4 | 10,8 / 21,9 / 31,4 |
| Độ lộ trung vị (bán kính nhìn thấy) | 91 stud | 94 stud |
| Đất đi tới được | 1.201.144 stud² | 1.235.712 stud² |
| Chuyến đi trung vị (mô phỏng) | 3.464 stud | 3.581 stud |
| Lỗi theo ngưỡng đã chốt | 0 | 0 |
| Chỗ địch gần điểm vào nhất | 90 đến 127 stud | 188 đến 251 stud |
| Chỗ địch gần điểm rút nhất | 94 đến 141 stud | 154 đến 317 stud |
| Giây tới khu đầu tiên, nhanh nhất và chậm nhất | 10,5 và 23 | 18 và 25,1 |
| Hai chỗ địch ngoài khu gần nhau nhất | 147 stud | 125 stud |
| Lính, quái đứng lọt trong vật chắn (ngoài khu) | 16 | 0 |
| Ngã rẽ không thấy mốc | 3 | 2 |
| Đồ đi cùng số lính (tương quan) | 0,93 | 0,93 |

Hình trước và sau: [cả map](ho-marlow-3/1-ca-map.jpg), [Chợ đồi và Làng tre](ho-marlow-3/2-cho-doi-lang-tre.jpg), [Xưởng cưa](ho-marlow-3/3-xuong-cua.jpg), [phía đông](ho-marlow-3/4-phia-dong.jpg), [chỗ địch](ho-marlow-3/5-cho-dich.jpg), [đường Trục bắc](ho-marlow-3/6-duong-bac.jpg), [đường Trục nam](ho-marlow-3/7-duong-nam.jpg).

## Chỗ xấu đi hoặc chưa sửa, nói thẳng

- **Khung đường có đổi ở 8 chỗ** (bảng ở mục “Lòng đường luôn trống”). Mặt đường trong Studio đã dựng theo đường cũ, nên đưa bản này sang Studio phải vẽ lại mặt đường ở các đoạn đó. Chuyến đi trung vị trong mô phỏng dài thêm 3% (3.464 lên 3.581 stud).
- **Thêm 70 vật che chỉ để cắt đường nhìn** (60 mỏm đá ở lề và ngoài bãi, 10 vật lớn trong sân khu), cộng 14 tảng đá ở 7 khúc lượn. Bản đầu dùng 61 món đặt giữa đường cho việc này. Tổng số món vẫn giảm từ 8.739 xuống 6.599, nhưng nếu Tuán thấy đá ven đường còn nhiều thì nới ngưỡng 300 stud là cách bớt nhanh nhất.
- **Hai chỗ địch gần nhau nhất còn 125 stud (cũ 147).** 33 chỗ địch, 17 khu và 12 điểm vào, rút chia nhau 1,7 triệu stud² đất thấp, trung bình mỗi thứ cách nhau khoảng 165 stud. Dành vòng 180 quanh điểm vào thì các chỗ địch phải đứng sát nhau hơn. Mỗi trận chỉ mở 18 trên 33 chỗ nên hiếm khi hai chỗ sát nhau cùng có địch. Muốn thưa hơn thì phải bớt số chỗ, việc đó Tuán quyết.
- **Xa vật che nhất tăng từ 37 lên 39 stud, độ lộ tăng nhẹ, đất ít ai cần tới tăng từ 8% lên 8,2%.** Đây là cái giá của việc dọn; chỗ nấp giữ trong ngưỡng 40 stud (chạy 2 giây).
- **Chỉ số đều của cây tăng từ 1,26 lên 1,33** (càng lớn càng đều như kẻ ô). Cây ở đất thấp đã thành lùm, nhưng ba phần tư số cây còn lại nằm trên đồi, và bỏ các tán chồng nhau làm chúng cách đều hơn. Cây trên đồi người chơi không tới được nên lượt này chưa xếp lại.
- **Góc tây nam vẫn ít người ghé** (Làng tre 4,1%, Đập cũ 4,6% trong mô phỏng) và **hai ngã rẽ vẫn không thấy mốc** ((1765, 617), (2195, 730)). Hai việc này nằm ở khung (đường và công trình mốc), ngoài phạm vi lượt này.
- **Bốn trên tám toán đường nằm ở phía tây nam** vì phần đường còn lại đi sát khu hoặc sát điểm vào, rút.
- Chỗ đứng của lính và hòm **trong 17 khu giữ nguyên**; chỉ để lại 8 món là chỗ nấp của lính hoặc có hòm dựa vào. 6 chỗ lính đứng của khu nằm trong lòng đường (bản đang chạy 10): đó là chỗ đứng, không phải vật, nên giữ. 3 chỗ lính và 8 hòm trong khu vốn chạm vật hoặc nằm trên mặt nước theo phép kiểm của lượt này (có từ bản cũ) chưa sửa.
- Phép đo báo Trạm bơm còn “một lối” và bốn “chỗ thắt”: do bớt vật nên hai lối cũ nhập thành một lối rộng, và mặt cắt đo được rộng ra; không có lối nào bị bịt.
- Chưa ai chơi thử bản này. Ngưỡng và giả định mô phỏng phải sửa lại bằng số thật sau khi đưa sang Studio (bước 5 và 6 của luật làm map trên 2D).

## Nguồn tham khảo

- Blendo Games, “Level Design: Readability”: mật độ hình và mật độ lựa chọn, thử nheo mắt. https://blendogames.com/news/post/2026-06-xx-leveldesign_readability/
- World of Level Design, đặt vật nấp: khoảng lộ giữa hai chỗ nấp, mỗi vật phải có chủ ý. https://worldofleveldesign.com/categories/level_design_tutorials/cover-object-placement-for-level-design.php
- Hunt: Showdown, thay đổi các khu ở Stillwater và Lawson: bớt và gom cây, ranh khu rõ hơn. https://huntshowdown.com/news/stillwater-and-lawson-details-of-the-compound-changes-coming-with-up
- ARC Raiders, “Risk and reward”: nguy hiểm đi cùng phần thưởng. https://arcraiders.com/news/risk-and-reward-blog
- 80.lv, bố cục môi trường ảnh hưởng độ khó. https://80.lv/articles/how-an-environment-layout-affects-difficulty
- Max Pears, “Engaging level design for combat, part 2”: cho người chơi bắt đầu xa địch, cắt đường nhìn dài, lên bố cục trên 2D. https://www.gamedeveloper.com/design/engaging-level-design-for-combat-pt-2
- Game Developer, “Open world level design, part 3”: đặt thú dữ ở chỗ người chơi đoán trước được. https://gamedeveloper.com/design/open-world-level-design-the-full-vision-part-3-5-
- Game Developer, “Anatomy of a combat zone”. https://www.gamedeveloper.com/game-platforms/feature-anatomy-of-a-combat-zone

## Chạy lại

```
python3 tools/ban-2d/tao_marlow3.py /tmp        # ghi ho-marlow-3.json, in bảng lý do
python3 tools/ban-2d/tao_marlow3.py --tim-nan /tmp   # tìm lại bảng khúc lượn NAN (vài phút), chỉ cần khi đổi luật về đường
node tools/ban-2d/chay_do.js ho-marlow-3 /tmp   # ghi ho-marlow-3-do.json
```

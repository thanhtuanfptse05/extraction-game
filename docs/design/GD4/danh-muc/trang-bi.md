# Danh mục đồ trang bị (GĐ4, nhóm 3)

> **Bản chép ngày 26/12/2026** từ tài liệu gốc https://claude.ai/artifact/VrY3EhStXPV3zLGAdCmRX4 (chỉ mở được bằng tài khoản của Tuán). Đọc ở đây là đủ, không cần mở bản gốc. Không sửa luật trong tệp này: quyết định mới ghi vào `docs/design/quyet-dinh-moi.md`. Duyệt ở D-114 đến D-124.

25 thg 12, 2026

Đồ trang bị làm lại từ đầu, giữ luật giáp và đạn đã chốt. Mỗi món có một mã; món không được nhắc tới là giữ. Mọi con số là số tạm, chỉnh khi chơi thử.

## Luật dùng chung

| Mã | Luật |
| --- | --- |
| L1 | Giáp và mũ có 7 cấp. Cấp 1 và 2 mỗi cấp một kiểu, cấp 3 đến 7 mỗi cấp hai kiểu: nhẹ và nặng. Cùng cấp thì sức chặn như nhau. |
| L2 | Bản nhẹ: nhẹ cân, mau hỏng. Bản nặng: bền gấp đôi bản nhẹ, nặng gấp hai lần rưỡi. |
| L3 | Mũ nào cũng gắn sẵn tai nghe, giúp nghe tiếng bước chân và tiếng địch từ xa hơn. Mũ cấp cao nghe xa hơn. Không đội mũ thì nghe bình thường. |
| L7 | Balo có 7 bậc, mỗi bậc ba kiểu: gọn, cân bằng, tải nặng. Bản gọn làm lăn và chạy nhanh tốn ít thể lực hơn 10%, bản tải nặng tốn thêm 20%. |
| L8 | Túi đeo ngực thêm ngăn dùng nhanh. Không đeo túi thì có sẵn 2 ngăn. |
| L9 | Bộ sửa giáp chỉ sửa giáp, bộ sửa mũ chỉ sửa mũ. Hai loại cùng cấp dùng chung một hình, chỉ khác miếng dán: hình giáp hoặc hình mũ. Dùng dở thì phần còn lại vẫn giữ trong bộ sửa. |
| L11 | Giữ nguyên các luật đã chốt: đạn đấu với giáp, độ bền, mức sửa giáp, mất hết đồ khi chết, ô an toàn không nhận trang bị. |

## Giáp thân (12 món)

Phần phân chia (cấp, kiểu, chỉ số) đã duyệt. Lúc ra mắt chỉ có một dòng chủ đề: quân sự tác chiến. Các chủ đề khác để sau, làm thành bản cập nhật hoặc skin. Hình và tên 12 bộ đã duyệt ngày 25/12. Biến thể của một bộ giữ nguyên màu và phong cách, chỉ khác độ dày giáp và chi tiết.

| Mã | Tên | Tiếng Anh | Cấp | Kiểu | Nặng (kg) | Độ bền | Hình mẫu |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GT1 | Giáp Tân binh | Recruit armor | 1 | Một kiểu | 3 | 50 | Q1 |
| GT2 | Giáp Trinh sát rừng | Forest scout armor | 2 | Một kiểu | 4 | 60 | Q2 |
| GT3 | Giáp Bộ binh sa mạc nhẹ | Light desert infantry armor | 3 | Nhẹ | 3 | 50 | Q3A |
| GT4 | Giáp Bộ binh sa mạc nặng | Heavy desert infantry armor | 3 | Nặng | 7,5 | 105 | Q3B |
| GT5 | Giáp Lính thủy đánh bộ nhẹ | Light marine armor | 4 | Nhẹ | 3,9 | 65 | Q4A |
| GT6 | Giáp Lính thủy đánh bộ nặng | Heavy marine armor | 4 | Nặng | 9,8 | 125 | Q4B |
| GT7 | Giáp Người nhái nhẹ | Light frogman armor | 5 | Nhẹ | 4,8 | 75 | Q5A |
| GT8 | Giáp Người nhái nặng | Heavy frogman armor | 5 | Nặng | 12 | 145 | Q5B |
| GT9 | Giáp Chống khủng bố nhẹ | Light counter-terror armor | 6 | Nhẹ | 5,7 | 85 | Q6A |
| GT10 | Giáp Chống khủng bố nặng | Heavy counter-terror armor | 6 | Nặng | 14,3 | 170 | Q6B |
| GT11 | Giáp Đặc chủng nhẹ | Light special forces armor | 7 | Nhẹ | 6,6 | 100 | Q7A |
| GT12 | Giáp Đặc chủng nặng | Heavy special forces armor | 7 | Nặng | 16,5 | 195 | Q7B |

Với súng trường 25 sát thương và đạn thấp hơn giáp một cấp, bản nhẹ chịu được 8 đến 9 viên, bản nặng 12 đến 14 viên rồi mới gục. Đạn cùng cấp với giáp thì cả hai kiểu đều gục sau 5 viên, nên bản nặng chỉ lợi khi đánh lâu hoặc gặp địch dùng đạn yếu.

## Mũ (12 món)

Cột “Nghe xa” là phần tăng thêm so với không đội mũ.

| Mã | Tên | Tiếng Anh | Cấp | Kiểu | Nặng (kg) | Độ bền | Nghe xa | Hình mẫu |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| MU1 | Mũ Tân binh | Recruit helmet | 1 | Một kiểu | 0,9 | 20 | +10% | Q1 |
| MU2 | Mũ Trinh sát rừng | Forest scout helmet | 2 | Một kiểu | 1,1 | 25 | +15% | Q2 |
| MU3 | Mũ Bộ binh sa mạc nhẹ | Light desert infantry helmet | 3 | Nhẹ | 0,8 | 25 | +20% | Q3A |
| MU4 | Mũ Bộ binh sa mạc nặng | Heavy desert infantry helmet | 3 | Nặng | 2,1 | 50 | +20% | Q3B |
| MU5 | Mũ Lính thủy đánh bộ nhẹ | Light marine helmet | 4 | Nhẹ | 1 | 30 | +25% | Q4A |
| MU6 | Mũ Lính thủy đánh bộ nặng | Heavy marine helmet | 4 | Nặng | 2,6 | 55 | +25% | Q4B |
| MU7 | Mũ Người nhái nhẹ | Light frogman helmet | 5 | Nhẹ | 1,2 | 35 | +30% | Q5A |
| MU8 | Mũ Người nhái nặng | Heavy frogman helmet | 5 | Nặng | 3 | 70 | +30% | Q5B |
| MU9 | Mũ Chống khủng bố nhẹ | Light counter-terror helmet | 6 | Nhẹ | 1,4 | 40 | +35% | Q6A |
| MU10 | Mũ Chống khủng bố nặng | Heavy counter-terror helmet | 6 | Nặng | 3,6 | 80 | +35% | Q6B |
| MU11 | Mũ Đặc chủng nhẹ | Light special forces helmet | 7 | Nhẹ | 1,7 | 45 | +40% | Q7A |
| MU12 | Mũ Đặc chủng nặng | Heavy special forces helmet | 7 | Nặng | 4,2 | 90 | +40% | Q7B |

## Balo (21 món)

Không đeo balo thì có sẵn 6 ô và mang được 30 kg. Hai cột “Thêm” cộng vào hai số đó.

| Mã | Tên | Tiếng Anh | Bậc | Kiểu | Thêm ô | Thêm sức mang (kg) | Nặng (kg) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| BL1 | Túi rút vải bố | Canvas drawstring sack | 1 | Gọn | 7 | 5 | 0,5 |
| BL2 | Balo đi học | School daypack | 1 | Cân bằng | 10 | 9 | 0,9 |
| BL3 | Gùi mây | Rattan basket | 1 | Tải nặng | 13 | 14 | 1,8 |
| BL4 | Túi đeo chéo | Sling bag | 2 | Gọn | 9 | 7 | 0,6 |
| BL5 | Balo con cóc | Toad rucksack | 2 | Cân bằng | 13 | 13 | 1,1 |
| BL6 | Túi trống | Barrel duffel | 2 | Tải nặng | 16 | 19 | 2,2 |
| BL7 | Túi khô cuộn miệng | Roll-top dry bag | 3 | Gọn | 11 | 9 | 0,7 |
| BL8 | Balo dây chun | Bungee trail pack | 3 | Cân bằng | 16 | 17 | 1,4 |
| BL9 | Balo khung nhôm | Aluminium frame pack | 3 | Tải nặng | 20 | 25 | 2,7 |
| BL10 | Túi nước chạy bộ | Hydration runner | 4 | Gọn | 13 | 12 | 0,8 |
| BL11 | Balo hai ngăn | Twin-pocket assault pack | 4 | Cân bằng | 19 | 21 | 1,7 |
| BL12 | Balo leo núi tuyết | Alpine climbing pack | 4 | Tải nặng | 24 | 31 | 3,3 |
| BL13 | Mai rùa | Turtle shell pack | 5 | Gọn | 15 | 15 | 0,9 |
| BL14 | Balo cứu hộ | Rescue pack | 5 | Cân bằng | 22 | 25 | 2 |
| BL15 | Balo vùng cực | Polar expedition pack | 5 | Tải nặng | 28 | 37 | 4 |
| BL16 | Lưỡi vát | Razor hardshell | 6 | Gọn | 17 | 18 | 1 |
| BL17 | Balo điện đài | Radio operator pack | 6 | Cân bằng | 25 | 29 | 2,3 |
| BL18 | Giá thồ hàng | Cargo pack board | 6 | Tải nặng | 32 | 43 | 4,6 |
| BL19 | Cánh ưng | Black eagle pack | 7 | Gọn | 20 | 21 | 1,2 |
| BL20 | Vảy tê tê | Pangolin pack | 7 | Cân bằng | 28 | 34 | 2,6 |
| BL21 | Nhà di động | Walking camp | 7 | Tải nặng | 36 | 50 | 5,2 |

Giáp nặng đi với balo gọn thì đầy cân trước khi đầy ô. Giáp nhẹ đi với balo tải nặng thì ngược lại, lấy được nhiều đồ nhất.

## Túi đeo ngực, bộ sửa giáp và mũ

### Túi đeo ngực (10 món)

Thanh dùng nhanh tối đa 7 ngăn (phím 4 đến 0), có sẵn 2 ngăn. Vì vậy túi có 5 bậc, mỗi bậc hơn nhau một ngăn. Mỗi bậc có hai túi cùng chỉ số, chỉ khác hình. Túi không hiện trên người nên chỉ có icon, không có model.

| Mã | Tên | Tiếng Anh | Bậc | Thêm ngăn | Tổng ngăn | Nặng (kg) |
| --- | --- | --- | --- | --- | --- | --- |
| TN1A | Dây đeo da | Leather bandolier | 1 | 1 | 3 | 0,3 |
| TN1B | Túi chạy bộ | Runner pouch | 1 | 1 | 3 | 0,3 |
| TN2A | Yếm thợ mộc | Carpenter bib | 2 | 2 | 4 | 0,5 |
| TN2B | Đai yếm vải bạt | Canvas webbing | 2 | 2 | 4 | 0,5 |
| TN3A | Áo câu cá | Fishing vest | 3 | 3 | 5 | 0,8 |
| TN3B | Túi ngực tách đôi | Split chest rig | 3 | 3 | 5 | 0,8 |
| TN4A | Túi ngực cứu hộ | Rescue chest rig | 4 | 4 | 6 | 1,1 |
| TN4B | Túi ngực thợ mỏ | Miner chest rig | 4 | 4 | 6 | 1,1 |
| TN5A | Trạm liên lạc | Signal station rig | 5 | 5 | 7 | 1,4 |
| TN5B | Túi ngực viễn chinh | Expedition chest rig | 5 | 5 | 7 | 1,4 |

### Bộ sửa giáp và bộ sửa mũ (14 món)

Điểm sửa là tổng độ bền hồi được khi bộ sửa cùng cấp với món cần sửa. SG sửa giáp, SM sửa mũ; mũ ít độ bền hơn nên điểm sửa cũng thấp hơn.

| Mã | Tên | Tiếng Anh | Cấp | Điểm sửa | Thời gian (giây) | Nặng (kg) |
| --- | --- | --- | --- | --- | --- | --- |
| SG1 | Bộ vá vải | Cloth patch kit | 1 | 40 | 4 | 0,5 |
| SG2 | Bộ vá da | Leather patch kit | 2 | 50 | 4 | 0,6 |
| SG3 | Bộ sửa tấm chắn | Plate repair kit | 3 | 60 | 5 | 0,7 |
| SG4 | Bộ sửa gốm | Ceramic repair kit | 4 | 70 | 5 | 0,8 |
| SG5 | Bộ sửa thép | Steel repair kit | 5 | 80 | 6 | 1 |
| SG6 | Bộ sửa composite | Composite repair kit | 6 | 95 | 6 | 1,1 |
| SG7 | Bộ sửa hợp kim | Alloy repair kit | 7 | 110 | 7 | 1,2 |
| SM1 | Bộ vá vải cho mũ | Cloth helmet kit | 1 | 20 | 4 | 0,5 |
| SM2 | Bộ vá da cho mũ | Leather helmet kit | 2 | 25 | 4 | 0,6 |
| SM3 | Bộ sửa tấm chắn cho mũ | Plate helmet kit | 3 | 30 | 5 | 0,7 |
| SM4 | Bộ sửa gốm cho mũ | Ceramic helmet kit | 4 | 35 | 5 | 0,8 |
| SM5 | Bộ sửa thép cho mũ | Steel helmet kit | 5 | 40 | 6 | 1 |
| SM6 | Bộ sửa composite cho mũ | Composite helmet kit | 6 | 45 | 6 | 1,1 |
| SM7 | Bộ sửa hợp kim cho mũ | Alloy helmet kit | 7 | 55 | 7 | 1,2 |

## Dáng từng cấp

Dòng quân sự tác chiến: lính đặc nhiệm hiện đại. Cả dòng chung áo mang tấm, dây đai, túi băng đạn, bộ đàm, mũ có ray và tai nghe. Hình 12 bộ giáp và mũ đã duyệt ngày 25/12.

| Cấp | Bộ | Màu | Điểm nhận ra |
| --- | --- | --- | --- |
| 1 | Tân binh | Xanh ô liu | Áo giáp mềm, mũ trơn |
| 2 | Trinh sát rừng | Rằn ri rừng | Đai băng đạn, mũ cài vải ngụy trang |
| 3 | Bộ binh sa mạc | Màu cát | Khăn quấn cổ, kính gạt lên mũ |
| 4 | Lính thủy đánh bộ | Xanh thép | Tấm ngực hai lớp, kính vàng cam |
| 5 | Người nhái | Rằn ri biển tối | Phao cổ, bình thở trước ngực, bình khí sau lưng |
| 6 | Chống khủng bố | Rằn ri xám đô thị | Cổ cao, mũ có kính chắn |
| 7 | Đặc chủng | Rằn ri xanh rêu và nâu cát | Hai bộ đàm, kính gương vàng, khăn che mặt |

Bản nhẹ không có giáp vai, tấm gọn, mũ cắt cao chằng dây thun. Bản nặng thêm cổ giáp, giáp vai, tấm hông, yếm che bụng và giáp hàm, nhìn dáng vai là nhận ra. Bộ nào cũng có đồ gài trên áo: dao, garô, que đánh dấu, khóa, móc, miếng dán. Balo độc lập với giáp: mỗi balo một dáng, trang trí và màu riêng, bậc chỉ nói độ hiếm và sức mang.

## Chỗ khác với luật và code đang có

| Mã | Hiện nay | Trong danh mục này |
| --- | --- | --- |
| K1 | Có mũ đặc biệt: mũ đèn, mũ thợ mỏ (D-014, D-020) | Bỏ mũ đặc biệt, bỏ đèn pin và nhìn đêm vì game không còn ban đêm (D-117, D-118) |
| K2 | Mũ không có tác dụng về âm thanh | Mũ nào cũng giúp nghe xa hơn. Game chưa có tiếng bước chân nên phải làm thêm |
| K3 | Có sẵn 4 ngăn dùng nhanh, túi thêm 1 đến 3 ngăn | Có sẵn 2 ngăn, túi thêm 1 đến 5 ngăn |
| K5 | Balo không ảnh hưởng thể lực ngoài cân nặng | Bản gọn tốn ít thể lực hơn, bản tải nặng tốn nhiều hơn |

Giá mua bán của cả nhóm tính ở lượt kinh tế, sau khi xong nhóm súng.

# Danh mục đồ ném và cận chiến (GĐ4, nhóm 4)

> **Bản chép ngày 26/12/2026** từ tài liệu gốc https://claude.ai/artifact/3c3qoDNWRgD24LXkR6koJE (chỉ mở được bằng tài khoản của Tuán). Đọc ở đây là đủ, không cần mở bản gốc. Không sửa luật trong tệp này: quyết định mới ghi vào `docs/design/quyet-dinh-moi.md`. Duyệt ở D-127, D-129, D-130.

25 thg 12, 2026

Nhóm này có 11 món: 8 đồ ném và 3 vũ khí cận chiến. Mọi con số là tạm, chỉnh khi chơi thử. Muốn sửa món hay luật nào thì nhắn mã của nó.

## Luật chung

| Mã | Luật | Nguồn |
| --- | --- | --- |
| N1 | Chạm là ném ngay theo hướng nhìn. Giữ thì hiện đường bay và chỗ rơi, thả ra là ném. | Bạn chọn 25/12 |
| N2 | Lựu đạn nổ gây tối đa 110 sát thương cho người không giáp. Giáp đỡ nhiều, cấp càng cao đỡ càng nhiều; càng xa càng nhẹ. Vật nấp chắn được hoàn toàn. | Bạn chọn 25/12 |
| N3 | Nổ và lửa làm đau chính người ném, không làm đau đồng đội. | Bạn chọn 25/12 |
| N4 | Mỗi loại có hai bản: tự chế (rẻ, yếu, dễ gặp) và quân dụng (đắt, mạnh, hiếm). | Bạn chọn 25/12 |
| N5 | Trong khói, cả lính lẫn quái đều mất dấu bạn. Chúng tới chỗ thấy bạn lần cuối để tìm. | Vế đầu bạn chọn 25/12, vế sau mình đề xuất |
| N6 | Ba vũ khí cận chiến chỉ chênh nhau chút sát thương, tốc độ và tầm với, không có đòn riêng. | Bạn chọn 25/12 |
| N7 | Vũ khí cận chiến không mất khi chết, không có độ bền, một kiểu vung, không tốn thể lực. | Đã chốt từ trước |
| N8 | Đồ ném nằm trong balo hoặc ô dùng nhanh, bấm phím của ô là ném. Chết thì mất như đồ khác. | Theo luật đồ đã chốt |

## Đồ ném, 8 món

Mỗi loại có một lúc dùng riêng: nổ để hạ địch sau góc khuất, khói để thoát, choáng để xông vào, lửa để chặn đường.

| Mã | Tên | Tên tiếng Anh | Bản | Tác dụng | Bán kính (stud) | Kéo dài | Nặng (kg) | Dáng |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| NM1 | Lựu đạn lon | Tin Can Grenade | Tự chế | Nổ sau 4 giây, 85 sát thương ở tâm | 12 | Tức thì | 0,5 | Lon đồ hộp quấn băng keo, dây cháy ở nắp |
| NM2 | Lựu đạn nổ | Frag Grenade | Quân dụng | Nổ sau 3 giây, 110 sát thương ở tâm | 16 | Tức thì | 0,4 | Thân thép khía rãnh, mỏ vịt và chốt vòng |
| NM3 | Hộp khói sơn | Paint Can Smoke | Tự chế | Khói mỏng dần từ giữa chừng | 9 | 8 giây | 0,5 | Lon sơn đục lỗ, buộc dây thép |
| NM4 | Lựu đạn khói | Smoke Grenade | Quân dụng | Khói dày, che kín | 14 | 15 giây | 0,5 | Ống trụ có vạch màu, lỗ xả ở nắp |
| NM5 | Bó pháo choáng | Firecracker Bundle | Tự chế | Choáng 1,8 giây | 10 | Tức thì | 0,3 | Bó pháo giấy buộc dây thừng |
| NM6 | Lựu đạn choáng | Stun Grenade | Quân dụng | Choáng 3 giây | 14 | Tức thì | 0,4 | Ống lục giác đục lỗ, hai đầu dày |
| NM7 | Chai lửa | Fire Bottle | Tự chế | Vỡ là cháy, 10 sát thương mỗi giây | 6 | 6 giây | 0,6 | Chai thủy tinh, giẻ nhét miệng |
| NM8 | Lựu đạn lửa | Incendiary Grenade | Quân dụng | Vỡ là cháy, 12 sát thương mỗi giây | 8 | 10 giây | 0,6 | Ống trụ đỏ sẫm, chốt vòng, van ở đầu |

Người chơi có 100 máu và chạy khoảng 20 stud mỗi giây.

### Lựu đạn nổ gặp giáp

Đứng ngay tâm nổ, một quả quân dụng chỉ giết được người không giáp; người mặc giáp cấp 7 phải trúng 6 quả.

| Cấp giáp | Không giáp | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Phần sát thương lọt qua | 100% | 85% | 70% | 55% | 42% | 32% | 24% | 18% |
| NM1, mất máu | 85 | 72 | 60 | 47 | 36 | 27 | 20 | 15 |
| NM2, mất máu | 110 | 94 | 77 | 61 | 46 | 35 | 26 | 20 |
| Số quả NM2 để hạ | 1 | 2 | 2 | 2 | 3 | 3 | 4 | 6 |

Trong 4 stud quanh tâm thì chịu đủ sát thương, ra tới mép còn 20%.

### Khói, choáng, lửa

- **Khói:** che mắt mọi người như nhau, kể cả bạn và đồng đội. Bắn trong khói thì địch vẫn nghe tiếng và tới gần.
- **Choáng:** người chơi bị mờ màn hình, ù tai và ngắm lệch; lính ngừng bắn; quái đứng khựng. Quay lưng lại thì chỉ bị nửa thời gian. Người ném cũng dính, đồng đội thì không.
- **Lửa:** giáp không đỡ được lửa, nhưng bước ra là thoát, chỉ cháy thêm 2 giây với nửa sát thương. Hai vùng lửa chồng lên nhau không cộng sát thương. Lính và quái tránh vùng cháy.

## Cận chiến, 3 món

Cả ba đều hạ người không giáp sau 3 nhát. Món vung chậm hơn thì với xa hơn hoặc đánh nặng hơn.

| Mã | Tên | Tên tiếng Anh | Sát thương | Giữa hai nhát (giây) | Tầm với (stud) | Dễ gây | Dáng |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CC1 | Dao găm | Combat Knife | 35 | 0,60 | 5,0 | Chảy máu 40% | Lưỡi ngắn có răng cưa ở sống, cán quấn dây |
| CC2 | Rìu nhỏ | Hatchet | 42 | 0,75 | 5,5 | Chảy máu 25% | Đầu rìu thép, cán gỗ cong |
| CC3 | Xẻng gấp | Folding Shovel | 38 | 0,68 | 6,5 | Chấn thương 30% | Lưỡi xẻng mài cạnh, khớp gập, cán có tay nắm |

Dao găm là món có sẵn của người mới. Số của dao giữ nguyên như trong game hiện tại. Skin và mẫu mới thêm sau.

## Hoạt ảnh và hiệu ứng

Cả nhóm dùng 3 hoạt ảnh chung, còn hiệu ứng thì mỗi loại đồ ném có một bộ riêng.

| Mã | Hoạt ảnh | Dùng cho | Mô tả |
| --- | --- | --- | --- |
| HA1 | Rút chốt rồi ném | NM2, NM4, NM6, NM8 | Tay trái giật chốt, tay phải vung qua vai. Giữ để ngắm thì đứng ở tư thế sẵn sàng. |
| HA2 | Châm lửa rồi ném | NM1, NM3, NM5, NM7 | Tay trái bật lửa châm dây, tay phải vung qua vai. |
| HA3 | Vung cận chiến | CC1, CC2, CC3 | Chém chéo từ trên xuống, nhanh chậm theo từng món. |

| Mã | Hiệu ứng | Thấy gì |
| --- | --- | --- |
| HU1 | Nổ | Chớp sáng, quả cầu lửa ngắn, đất đá văng, khói xám tan dần, vết cháy trên mặt đất, camera rung nếu ở gần |
| HU2 | Khói | Phun từ lon, phồng lên thành mảng tròn trong 1 giây, trôi nhẹ rồi tan |
| HU3 | Choáng | Một chớp trắng rồi mờ dần, vòng sóng mỏng dưới đất, tiếng ù. Không nhấp nháy, để an toàn cho người nhạy sáng |
| HU4 | Lửa | Vỡ tung, lửa lan ra mép, ngọn lửa thấp dần trước khi tắt, để lại vết đen |

## Phần mình tự chọn, bạn xem giúp

| Mã | Mình chọn | Lý do |
| --- | --- | --- |
| K1 | Đồ ném xếp chồng được: bản tự chế 3 quả một ô, bản quân dụng 2 quả một ô. | Mỗi quả một ô thì tốn balo quá nên ít ai mang. Luật xếp chồng cũ chưa nhắc tới đồ ném. |
| K2 | Giáp không đỡ được lửa. | Có một thứ khắc người mặc giáp dày, đổi lại dễ chạy thoát. |
| K3 | Choáng không dính đồng đội. | Theo đúng ý N3 của bạn. |
| K4 | Giữ để ngắm không làm quả nổ sớm hơn; giờ nổ tính từ lúc ném. | Dễ hiểu, và không ai tự nổ vì ngắm lâu. |
| K5 | Tiếng nổ kéo lính và quái tới từ xa hơn tiếng súng trường, 200 so với 150 stud. | Ném nổ có cái giá của nó. |
| K6 | Hình của cả nhóm theo khung súng vừa chốt: khối vát cạnh sắc, không viền. | Đồ ném và dao cũng cầm trên tay như súng. |

Giá bán, chỗ nhặt và công thức chế để tới phần kinh tế, làm chung với các nhóm khác.

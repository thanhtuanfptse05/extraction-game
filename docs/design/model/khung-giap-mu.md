# Khung model giáp và mũ

**QS15 · D-207** dùng lại mẫu QS13, giữ các lớp giáp và điểm gắn của QS14. Tăng độ mượt vòng mũ và dải chuyển sáng cạnh vát trên cùng bộ ảnh vật liệu. [Đối chiếu khi mặc trong Base](../../demos/bang-chung/GD4-giap-mu/qs15/README.md).

**QS14 · D-206** dùng [bảng chính diện QS13](quan-su-2d-qs13/giap-hai-lop.png) và [phân tích](quan-su-phan-tich.md). Mỗi vai nặng hai lớp. Ngực cấp 7 liền mặt. Mốc gắn và chất liệu theo QS12.

**Mẫu ban đầu từ 01/01/2027.** D-200 chốt [mặt trước](quan-su-kinh-mu/da-duyet-truoc.png) và [sau lưng](quan-su-kinh-mu/da-duyet-sau.png). D-201 chốt giữ màu da, quần áo 2D và tóc nếu không vướng. Xem [cách đo và gắn trên R15](giap-mu-r15.md) trước khi dựng. Tệp, tên cũ và số đo bên dưới thuộc lô GLB trước, dùng để đối chiếu kỹ thuật.

**Lịch sử.** Tuán duyệt ngày 25/12/2026 (D-119): 12 giáp thân và 12 mũ dòng quân sự, dựng theo hình đã chốt ở D-115 và D-116. Bản xem đã duyệt: https://claude.ai/artifact/HBEHjHZ1W5BdMexmDuJpRs. Ảnh neo: `khung-giap-mu-mau.png`.

**QS10 thử cục bộ trong Roblox Studio.** [Ảnh và cách xem](../../demos/bang-chung/GD4-giap-mu/QS10.md). Khung cũ [QS8](../../demos/bang-chung/GD4-giap-mu/QS8.md) để đối chiếu. Số có chữ TẠM chưa đo trên điện thoại.

## Chất

- D-203 áp dụng cho bộ quân sự. Mặt tấm và mũ sơn lì sạch A, cạnh vát sáng, dây vải nhám, kính bắt sáng. Dùng chính khối vát khi mặc, bỏ lớp vỏ lật mặt. Giữ viền đậm ở icon chính diện. [So A, B, C trên cấp 7](../../demos/bang-chung/GD4-giap-mu/qs9-chat-lieu-7-nghieng.png).
- Một bộ chỉ gồm giáp thân và mũ. Không đổi màu áo quần, không có gì trên cẳng tay và chân.
- Cấp 1 và 2 mỗi cấp một bộ. Cấp 3 đến 7 mỗi cấp một bản nhẹ và một bản nặng, **cùng màu, cùng phong cách**, khác ở độ dày giáp và chi tiết.
- Bản nặng nhận ra từ xa bằng dáng: giáp vai to, cổ giáp, yếm che bụng, giáp hàm trên mũ. Bản nhẹ để trần vai.
- Mỗi cấp một màu riêng. Không chữ, không dấu thập, không phù hiệu hay tên đơn vị có thật.

## Phần và chỗ gắn

| Phần | Gắn vào | Gốc (người R15 dạng khối, chân z = 0) |
|---|---|---|
| `Than` của giáp | UpperTorso | giữa thân, z = 3 |
| `VaiT`, `VaiP` (bản nặng) | LeftUpperArm, RightUpperArm | x = 1,5 và -1,5, z = 3 |
| `Lung` của giáp (tấm và đồ gài sau lưng) | UpperTorso, ẩn khi đeo balo | giữa thân, z = 3 |
| `Than` của mũ | Head | giữa đầu, z = 4,62 |

Trong Blender người nhìn về -Y nên tay trái nằm ở +X. Trước khi chốt kích thước phải đo cùng mẫu đầu, điểm mắt, cổ và khớp vai trong Base và Raid. Hai đầu R15 cài sẵn có khoảng cách từ điểm gắn mũ đến điểm giữa mặt lệch 0,094 stud. Không dùng riêng Head.Size để định vị kính.

## Số cho điện thoại

| Thứ | Giá trị |
|---|---|
| Trần tam giác giáp | thân 4.000, viền 3.800 (TẠM) |
| Trần tam giác mũ | thân 2.700, viền 2.500 (TẠM) |
| Ảnh màu | giáp 1024, mũ 512 |
| Chi tiết mỏng dưới 0,031 stud (rằn ri, đường may, vạch) | chỉ nằm trong ảnh màu, nướng từ bản đủ chi tiết |

## Dựng lại lô cũ D-119

```
python tools/models/giap/chay.py [mã...] --ra THU_MUC --glb assets/source/giap-mu
python tools/models/giap/icon_giap.py [mã...]
```

Hình từng bộ: `tools/models/giap/quan_su.py`. Mã tệp là `<bộ>g` cho giáp, `<bộ>m` cho mũ.

Icon chụp từ bản đủ chi tiết của cùng công thức, theo `khung-icon.md`. Riêng trong icon giáp: giáp vai kéo sát thân, lỗ cổ và lỗ tay được tô tối để nhìn ra cái áo.

## 24 món của lô cũ D-119

| Mã | Tên | Tệp | Cỡ (stud) | Tam giác | Viền | Số mảnh |
|---|---|---|---|---|---|---|
| GT1 | Giáp Tân binh | `q1g` | 2,29 x 1,66 x 2,19 | 1387 | 1207 | 4 |
| GT2 | Giáp Trinh sát rừng | `q2g` | 2,16 x 1,63 x 2,45 | 1837 | 1648 | 4 |
| GT3 | Giáp Bộ binh sa mạc, nhẹ | `q3ag` | 2,29 x 1,62 x 2,51 | 1670 | 1559 | 4 |
| GT4 | Giáp Bộ binh sa mạc, nặng | `q3bg` | 4,46 x 1,81 x 2,51 | 3189 | 3206 | 8 |
| GT5 | Giáp Lính thủy đánh bộ, nhẹ | `q4ag` | 2,29 x 1,61 x 2,23 | 1341 | 1267 | 4 |
| GT6 | Giáp Lính thủy đánh bộ, nặng | `q4bg` | 4,43 x 1,66 x 2,25 | 2887 | 2859 | 8 |
| GT7 | Giáp Người nhái, nhẹ | `q5ag` | 2,20 x 1,58 x 2,30 | 1722 | 1472 | 4 |
| GT8 | Giáp Người nhái, nặng | `q5bg` | 4,50 x 2,02 x 2,26 | 3267 | 3090 | 8 |
| GT9 | Giáp Chống khủng bố, nhẹ | `q6ag` | 2,28 x 1,81 x 2,17 | 1490 | 1207 | 4 |
| GT10 | Giáp Chống khủng bố, nặng | `q6bg` | 4,61 x 1,91 x 2,36 | 2858 | 2606 | 8 |
| GT11 | Giáp Đặc chủng, nhẹ | `q7ag` | 2,24 x 1,85 x 2,31 | 1998 | 1857 | 4 |
| GT12 | Giáp Đặc chủng, nặng | `q7bg` | 4,61 x 2,24 x 2,50 | 3448 | 3345 | 8 |
| MU1 | Mũ Tân binh | `q1m` | 1,92 x 1,82 x 1,62 | 1648 | 1438 | 2 |
| MU2 | Mũ Trinh sát rừng | `q2m` | 1,90 x 1,73 x 1,60 | 1795 | 1590 | 2 |
| MU3 | Mũ Bộ binh sa mạc, nhẹ | `q3am` | 1,90 x 1,72 x 1,58 | 1612 | 1453 | 2 |
| MU4 | Mũ Bộ binh sa mạc, nặng | `q3bm` | 1,90 x 1,82 x 1,59 | 2105 | 1949 | 2 |
| MU5 | Mũ Lính thủy đánh bộ, nhẹ | `q4am` | 1,79 x 1,66 x 1,56 | 1657 | 1544 | 2 |
| MU6 | Mũ Lính thủy đánh bộ, nặng | `q4bm` | 1,79 x 1,79 x 1,59 | 2168 | 2023 | 2 |
| MU7 | Mũ Người nhái, nhẹ | `q5am` | 1,95 x 1,79 x 1,62 | 2121 | 2007 | 2 |
| MU8 | Mũ Người nhái, nặng | `q5bm` | 1,95 x 1,79 x 1,62 | 2524 | 2402 | 2 |
| MU9 | Mũ Chống khủng bố, nhẹ | `q6am` | 2,07 x 1,82 x 1,67 | 2263 | 2061 | 2 |
| MU10 | Mũ Chống khủng bố, nặng | `q6bm` | 2,07 x 1,94 x 1,67 | 2586 | 2410 | 2 |
| MU11 | Mũ Đặc chủng, nhẹ | `q7am` | 1,99 x 1,85 x 1,63 | 2149 | 2053 | 2 |
| MU12 | Mũ Đặc chủng, nặng | `q7bm` | 1,99 x 1,98 x 1,63 | 2656 | 2480 | 2 |

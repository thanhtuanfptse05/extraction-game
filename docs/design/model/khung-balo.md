# Khung model balo

Hình 21 balo: Tuán duyệt ngày 25/12/2026 (D-121), bản xem https://claude.ai/artifact/LvJder9mQN7j9uJ3AxMTPw. **Model trong tệp này: Tuán duyệt 25/12/2026 (D-122).**

Ảnh neo: `khung-balo-mau.png`. Bản xem model: https://claude.ai/artifact/6WCH8MWNwwYKPDZ69gD2M6

**Đưa vào game từ 02/01/2027 (D-216)** bằng `tools/models/balo/dong_goi.py`: mỗi balo hai mảnh `Tui` và `Quai`, viền nhập chung vào mảnh, chỉ dùng ảnh màu. Số có chữ TẠM chưa đo trên điện thoại. Không theo bộ phong cách môi trường ở `style/`.

## Chất

- Như `khung-do-bac-7.md` và `khung-giap-mu.md`: khối mập, màu phẳng, viền tối bằng vỏ lật mặt dày 0,02 stud. Mảnh nhỏ hơn 0,2 stud không có viền.
- **Balo là trang bị độc lập.** Mỗi cái một dáng, trang trí, màu riêng, không lấy màu hay tên của bộ giáp nào. Cấp chỉ nói độ hiếm và sức chứa, sức mang.
- Mỗi cấp có ba kiểu: gọn, cân bằng, tải nặng. Kiểu tải nặng cao quá vai.
- Không chữ, không dấu thập, không nhãn hiệu.

## Phần và chỗ gắn

| Phần | Gắn vào | Gốc (người R15 dạng khối, chân z = 0) |
|---|---|---|
| `Than` (cái túi) | UpperTorso | giữa thân, z = 3 |
| `Quai` (quai vai, dây ngực, đai hông) | UpperTorso | giữa thân, z = 3 |

### Đeo cùng giáp

Giáp có thêm phần `Lung`: tấm lưng và đồ gài sau lưng. Khi đeo balo:

1. Ẩn `Lung` của giáp.
2. Dời `Than` của balo ra sau, nới `Quai` cho ôm ngoài giáp, theo bảng dưới (TẠM, chỉnh lại trong Studio).

| Giáp | Dời túi ra sau (stud) | Nới quai: ngang, trước sau, cao |
|---|---|---|
| Bản nhẹ, và cấp 1, 2 | 0,10 | 1,04; 1,18; 1,04 |
| Bản nặng | 0,16 | 1,06; 1,30; 1,05 |

## Số cho điện thoại

| Thứ | Giá trị |
|---|---|
| Trần tam giác một balo | thân 4.600, viền 4.000 (TẠM) |
| Ảnh màu | 1024 |
| Chi tiết mỏng dưới 0,031 stud (nan đan, đường may, vạch) | chỉ nằm trong ảnh màu, nướng từ bản đủ chi tiết |

## Dựng lại

```
python tools/models/balo/chay_balo.py [mã...] --ra THU_MUC --glb assets/source/balo
```

Hình từng balo: `tools/models/balo/balo.py`, mã `bl01` đến `bl21`.

## 21 món

Cỡ gồm cả quai ôm quanh người.

| Mã | Tên | Cấp | Kiểu | Tệp | Cỡ (stud) | Tam giác | Viền |
|---|---|---|---|---|---|---|---|
| BL1 | Túi rút vải bố | 1 | Gọn | `bl01` | 2,17 x 1,80 x 1,69 | 1519 | 1365 |
| BL2 | Balo đi học | 1 | Cân bằng | `bl02` | 2,10 x 1,95 x 1,82 | 1395 | 1146 |
| BL3 | Gùi mây | 1 | Tải nặng | `bl03` | 2,10 x 2,26 x 2,51 | 1840 | 1576 |
| BL4 | Túi đeo chéo | 2 | Gọn | `bl04` | 1,77 x 1,72 x 1,97 | 833 | 750 |
| BL5 | Balo con cóc | 2 | Cân bằng | `bl05` | 2,10 x 2,04 x 1,92 | 1738 | 1499 |
| BL6 | Túi trống | 2 | Tải nặng | `bl06` | 2,45 x 2,38 x 1,72 | 1484 | 1151 |
| BL7 | Túi khô cuộn miệng | 3 | Gọn | `bl07` | 2,10 x 2,00 x 2,25 | 1570 | 1051 |
| BL8 | Balo dây chun | 3 | Cân bằng | `bl08` | 2,14 x 1,92 x 2,10 | 1720 | 1602 |
| BL9 | Balo khung nhôm | 3 | Tải nặng | `bl09` | 2,14 x 2,05 x 2,77 | 2666 | 2045 |
| BL10 | Túi nước chạy bộ | 4 | Gọn | `bl10` | 2,10 x 1,66 x 1,84 | 1570 | 1295 |
| BL11 | Balo hai ngăn | 4 | Cân bằng | `bl11` | 2,14 x 1,95 x 2,10 | 1799 | 1418 |
| BL12 | Balo leo núi tuyết | 4 | Tải nặng | `bl12` | 2,23 x 2,10 x 2,85 | 3045 | 2421 |
| BL13 | Mai rùa | 5 | Gọn | `bl13` | 2,10 x 1,89 x 1,83 | 2305 | 1938 |
| BL14 | Balo cứu hộ | 5 | Cân bằng | `bl14` | 2,15 x 2,17 x 2,27 | 2599 | 1592 |
| BL15 | Balo vùng cực | 5 | Tải nặng | `bl15` | 2,14 x 2,15 x 2,94 | 3399 | 2203 |
| BL16 | Lưỡi vát | 6 | Gọn | `bl16` | 2,10 x 1,67 x 1,81 | 1048 | 893 |
| BL17 | Balo điện đài | 6 | Cân bằng | `bl17` | 2,14 x 2,05 x 3,46 | 2186 | 1908 |
| BL18 | Giá thồ hàng | 6 | Tải nặng | `bl18` | 2,14 x 2,22 x 3,06 | 2085 | 1566 |
| BL19 | Cánh ưng | 7 | Gọn | `bl19` | 2,11 x 1,77 x 2,14 | 1366 | 1396 |
| BL20 | Vảy tê tê | 7 | Cân bằng | `bl20` | 2,14 x 2,00 x 2,44 | 4460 | 3827 |
| BL21 | Nhà di động | 7 | Tải nặng | `bl21` | 2,29 x 2,33 x 3,54 | 3200 | 2258 |

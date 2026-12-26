# Khung model đồ ném và cận chiến

Hình 11 món: Tuán duyệt ngày 25/12/2026. Model trong tệp này: Tuán duyệt ngày 25/12/2026. Bản xem: https://claude.ai/artifact/XmNMzzNJs5nDtg34bE4Pfs

**Chưa đưa vào Roblox.** Số có chữ TẠM chưa đo trong game. Không theo bộ phong cách môi trường ở `style/`.

## Chất

- Theo khung phong cách súng (`khung-sung.md` bản khóa 25/12, PR 176): đẽo mặt phẳng, tô phẳng từng mặt, không viền, màu trầm, cạnh thép mòn sáng.
- Hai khẩu súng đã duyệt chỉ là mẫu thử cách làm: không lấy làm chuẩn để so món khác.
- Bản tự chế và bản quân dụng của cùng một loại có dáng khác hẳn nhau.
- Không chữ, không nhãn hiệu, không dấu thập.
- Icon **không** chụp từ model này: Tuán muốn icon theo kiểu B, nên icon dựng riêng, bo tròn và tươi màu (`tools/icons/do_nem/`).

## Số

| Mục | Giá trị |
|---|---|
| Cỡ | đồ ném 0,8 stud mỗi 100 mm; dao, rìu 0,75; xẻng 0,62 (TẠM, chọn theo cỡ tay R15 dạng khối) |
| Tam giác | đồ ném tối đa 1600, cận chiến tối đa 1250 (TẠM) |
| Ảnh | 512, một bộ màu và chất cho mỗi món; độ kim loại giữ theo khung súng, có thể phải giảm khi vào Roblox |
| Gốc | điểm cầm: giữa thân đồ ném, giữa chuôi món cận chiến |
| Hướng (Blender) | đồ ném đứng theo +Z, mỏ vịt ở +X, mặt trước -Y; cận chiến nằm theo +X, lưỡi quay xuống -Z |

## Phần chuyển động

| Phần | Món | Chuyển động |
|---|---|---|
| `Chot` | NM2, NM4, NM6, NM8 | rút ngang về trước (-Y) |
| `MoVit` | NM2, NM4, NM6, NM8 | bật quanh khớp, trục Y |
| `DayChay` | NM1, NM3, NM5 | cháy ngắn dần, lửa ở điểm `Lua` |
| `Gie` | NM7 | cháy, lửa ở điểm `Lua` |
| `Luoi` | CC3 | gập 180 độ quanh khớp, trục Y |

Điểm gắn hiệu ứng, tính từ điểm cầm, đơn vị stud, trục Blender:

| Mã | Điểm |
|---|---|
| NM1 | `Lua` (0,22, -0,05, 0,59) |
| NM3 | `Lua` (-0,18, -0,04, 0,54); `Khoi` (0,00, 0,00, 0,38) |
| NM4 | `Khoi` (0,00, 0,00, 0,47) |
| NM5 | `Lua` (0,14, -0,03, 0,71) |
| NM7 | `Lua` (0,02, 0,00, 0,88) |
| CC1 | `DauLuoi` (1,75, 0,00, 0,00); `ChanLuoi` (0,56, 0,00, 0,00) |
| CC2 | `DauLuoi` (1,90, 0,00, -0,73); `ChanLuoi` (1,90, 0,00, -0,20) |
| CC3 | `DauLuoi` (2,18, 0,00, 0,00); `ChanLuoi` (1,24, 0,00, 0,00) |

## Dựng lại

```
python tools/models/nem/chay.py [mã...] --ra THU_MUC --glb assets/source/do-nem
python tools/icons/do_nem/chay.py [mã...]
```

Model cần `tools/models/sung/kit.py` và `vat_lieu.py` của PR 176. Chừng nào PR đó chưa vào cùng nhánh thì đặt biến môi trường `KHUNG_SUNG` trỏ tới thư mục chứa hai tệp đó. Icon không cần.

## 11 món

| Mã | Tên | Tệp | Cỡ (stud) | Tam giác | Phần |
|---|---|---|---|---|---|
| NM1 | Lựu đạn lon | `nm1-LuuDanLon` | 0,61 x 0,63 x 1,03 | 1156 | Than, DayChay |
| NM2 | Lựu đạn nổ | `nm2-LuuDanNo` | 0,58 x 0,53 x 0,93 | 1282 | Than, MoVit, Chot |
| NM3 | Hộp khói sơn | `nm3-HopKhoiSon` | 0,70 x 0,73 x 0,93 | 1588 | Than, DayChay |
| NM4 | Lựu đạn khói | `nm4-LuuDanKhoi` | 0,52 x 0,48 x 1,19 | 1004 | Than, MoVit, Chot |
| NM5 | Bó pháo choáng | `nm5-BoPhaoChoang` | 0,70 x 0,73 x 1,11 | 1567 | Than, DayChay |
| NM6 | Lựu đạn choáng | `nm6-LuuDanChoang` | 0,55 x 0,44 x 1,18 | 1532 | Than, MoVit, Chot |
| NM7 | Chai lửa | `nm7-ChaiLua` | 0,46 x 0,47 x 1,30 | 569 | Than, Gie |
| NM8 | Lựu đạn lửa | `nm8-LuuDanLua` | 0,56 x 0,49 x 1,21 | 941 | Than, MoVit, Chot |
| CC1 | Dao găm | `cc1-DaoGam` | 2,35 x 0,20 x 0,45 | 843 | Than |
| CC2 | Rìu nhỏ | `cc2-RiuNho` | 2,60 x 0,21 x 1,09 | 762 | Than |
| CC3 | Xẻng gấp | `cc3-XengGap` | 3,20 x 0,21 x 0,65 | 1157 | Luoi, Than |

## Hoạt ảnh và hiệu ứng

Tuán duyệt ngày 25/12/2026 (D-130). Bản xem đã duyệt: https://claude.ai/artifact/3FCbWsQQ1sdg6CviEuPPQw. Chưa có tiếng, chưa thử trong Roblox. Mọi số giây dưới đây là TẠM.

| Mã | Hoạt ảnh | Món | Diễn | Rời tay | Hết |
|---|---|---|---|---|---|
| HA1 | Rút chốt rồi ném | NM2, 4, 6, 8 | tay trái giật chốt, tay phải đưa ra sau rồi vung qua vai; mỏ vịt bật ra khi rời tay | 0,91 | 1,58 |
| HA2 | Châm lửa rồi ném | NM1, 3, 5, 7 | tay trái bật bật lửa châm dây, tay phải vung qua vai | 1,07 | 1,74 |
| HA3 | Vung cận chiến | CC1 đến CC3 | chém chéo từ vai phải xuống hông trái; giơ hết cỡ ở 30%, trúng ở 44%, hết đà ở 57% của một nhát | | 0,60 / 0,75 / 0,68 mỗi nhát |

- Giữ để ngắm: đứng ở tư thế tay ra sau, hiện đường bay và chỗ rơi, thả ra mới vung. Giữ không làm cháy ngắn thời gian nổ.
- Thời gian nổ tính từ lúc rời tay: NM1 4, NM2 3, NM5 2,4, NM6 2,2. Hai số của loại choáng do Claude chọn, danh mục chưa ghi. Khói phun ngay khi nằm yên, lửa bùng ngay khi chạm đất.
- Khuỷu và cổ tay trễ hơn vai 0,018 và 0,034 giây, như khung dùng đồ tiêu hao.

| Mã | Hiệu ứng | Diễn | Hạt nhiều nhất cùng lúc |
|---|---|---|---|
| HU1 | Nổ | chớp, vòng sóng, cầu lửa nguội thành khói xám, bụi tỏa, đất đá văng, vết cháy; máy quay rung khi ở gần | 81 |
| HU2 | Khói | phun từ lon, phồng thành mảng tròn, trôi nhẹ rồi tan; NM3 màu nâu, thưa dần từ giữa chừng | 74 (NM3), 106 (NM4) |
| HU3 | Choáng | một chớp duy nhất, vòng sóng mỏng, khói mỏng; người trúng thấy màn trắng mờ dần và nhòe | 40 |
| HU4 | Lửa | vỡ tung, lửa lan ra mép, thấp dần rồi tắt, để lại vết đen | 66 (NM7), 98 (NM8) |

Hình hạt ở `assets/export/textures/do-nem/`: `hat.png` (8 x 4 ô 256: 4 cụm khói, 4 cụm lửa, 16 khung ngọn lửa, quầng, vệt, chớp), `vet.png` (vết cháy), `vong.png` (vòng sóng).

Khi dựng trong Roblox:

- Khói phải mềm, mép tan dần. Khói tô bậc cạnh cứng nhìn như đá, đã bỏ.
- Choáng chỉ chớp một lần, không nhấp nháy. Có người chơi tắt rung màn hình thì tắt theo.
- Hạt của Roblox có trần cỡ (nhớ là 10 stud, cần đối chiếu tài liệu). Cụm khói đã giữ dưới mức đó; quầng sáng lúc nổ và lúc choáng lớn hơn, phải làm bằng cách khác, ví dụ `BillboardGui`.
- `hat.png` phải cắt lại theo cách chia khung của `ParticleEmitter`: khung lửa là một ảnh 4 x 4, mỗi cụm khói một ảnh.
- Tầm nhìn bị khói che là luật của server, không dựa vào hạt trên máy người chơi.

Dựng lại trang xem: `python tools/anim/nem/ghep.py --model THU_MUC --three three.min.js --ra THU_MUC`. `dang_nem.py` giải tư thế ra góc khớp vào `dang.json`, `xem/dien.js` là kịch bản, `xem/hat.js` là hiệu ứng, `kiem/` chụp ảnh để soát.

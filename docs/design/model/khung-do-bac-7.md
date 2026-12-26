# Khung model đồ sưu tầm bậc 7

Tuán chọn kiểu ngày 24/12/2026 (kiểu A: màu phẳng, viền đậm) và duyệt 14 món bản nhẹ cùng ngày. Chỉ đồ bậc 7 có model thật, dùng cho động tác ngắm (inspect); bậc 1 đến 6 chỉ có icon. Không theo bộ phong cách môi trường ở `style/`. Ảnh neo: `khung-do-bac-7-mau.png` (hàng "Sau"). Bản diễn động tác đã duyệt: https://claude.ai/artifact/7ccjdehG7jrBmRL6JF17sL

**Chưa đưa vào Roblox** (Tuán chọn để sau). Số có chữ TẠM chưa đo trên điện thoại.

## Chất

- Khối mập, cạnh vát, vài mảng lớn; chi tiết dồn vào mặt trước và chỗ tương tác.
- Màu phẳng, tươi, có bóng khe và mép sáng nướng sẵn vào ảnh màu. Kim loại và nhựa bóng tách bằng ảnh nhám và ảnh kim loại.
- Viền tối `#1E2133` bằng vỏ lật mặt, dày 0,012 stud. Kính và chi tiết nhỏ không có viền.
- Phần phát sáng là mảnh riêng, đổi độ sáng được lúc chạy.
- Không chữ trong ảnh, không chữ thập đỏ trên nền trắng, không hình dáng hay nhãn của game hoặc hãng có thật.
- Nhìn dáng là đoán được món gì. Lõi lượng tử bản đầu bị trả lại vì "nhìn không hiểu ra gì".

## Động tác ngắm

1. Nâng món lên, xoay ngắm vài góc.
2. Tương tác phải có kết quả nhìn thấy được. Chỉ bấm nút hay gạt cần mà không có gì xảy ra là bị trả lại.
3. Món không có nút thì có động tác của nó: tung, gõ, soi sáng.
4. Cất xuống. Dài 8 đến 10 giây (TẠM; bảng 200 món của Tuán ghi 4 đến 6 giây).

Kịch bản từng món: `tools/models/bac7/xem/dien.js`. Tay có ngón chỉ dùng cho cảnh cận này.

## Số cho điện thoại

| Thứ | Giá trị |
|---|---|
| Trần tam giác một món | thân 6.000, viền 3.000 (TẠM) |
| Ảnh màu | 1024 x 1024 |
| Ảnh nhám, ảnh kim loại | 512 x 512 |
| Số cạnh vòng tròn | theo bán kính, lệch tối đa 0,005 đơn vị so với tròn thật (vương miện 0,01) |
| Vát | một đoạn; cạnh vát từ 0,06 đơn vị thì hai đoạn; pháp tuyến theo diện tích để mép vẫn trông tròn |
| Mặt bị che kín | bỏ |

## 14 món

| Mã | Tên | Cỡ (stud, TẠM) | Tam giác | Viền | Số mảnh |
|---|---|---|---|---|---|
| ĐT30 | Lõi lưu trữ lượng tử | 1,14 x 0,87 x 1,62 | 4741 | 1577 | 17 |
| ĐT31 | Khối siêu tính toán | 1,54 x 0,88 x 0,94 | 4208 | 1087 | 14 |
| YT27 | Máy thở hồi sức di động | 1,82 x 0,90 x 1,36 | 4200 | 1606 | 12 |
| YT28 | Tim nhân tạo sinh học | 1,17 x 0,85 x 1,38 | 4318 | 2841 | 11 |
| DC30 | Cánh tay máy chính xác | 1,13 x 0,80 x 2,18 | 3811 | 2805 | 40 |
| DC31 | Máy cắt laser công nghiệp | 1,99 x 0,50 x 1,14 | 3374 | 1553 | 11 |
| GD29 | Robot hút bụi thông minh | 1,66 x 1,63 x 0,60 | 3355 | 1248 | 29 |
| MN28 | Thỏi vàng 999.9 | 1,11 x 0,52 x 0,35 | 839 | 108 | 2 |
| MN29 | Kim cương hoàn mỹ | 0,84 x 0,84 x 0,56 | 110 | 110 | 2 |
| MN30 | Vương miện cổ nạm ngọc | 1,44 x 1,48 x 1,32 | 5905 | 2458 | 4 |
| TB24 | Vali chỉ huy tối mật | 1,71 x 1,39 x 0,77 | 5085 | 2221 | 26 |
| TB25 | Radar quân sự xách tay | 1,50 x 0,94 x 1,50 | 3950 | 2622 | 14 |
| NL25 | Bình nhiên liệu tên lửa | 0,94 x 1,06 x 1,79 | 3834 | 2416 | 8 |
| NL26 | Lò phản ứng mini | 1,14 x 1,14 x 1,67 | 5864 | 2913 | 28 |

Số mảnh là số lưới rời, gần bằng số lượt vẽ. Cánh tay máy 40 mảnh là món cần đo kỹ nhất khi vào Roblox.

## Dựng lại

Cần gói pip `bpy` 5.3.1, numpy, Pillow.

```
python tools/models/bac7/dung.py --nhe --ra <tạm>             # lưới và ảnh nướng, khoảng 1 phút một món
python tools/models/bac7/xuat.py --mon <tạm> --ra assets/source/do-bac-7
python tools/models/bac7/xem/ghep.py --mon <tạm> --lib <three@0.128/examples/js> --ra <trang>
```

Bỏ `--nhe` thì ra bản nhiều chi tiết (tới 30.116 tam giác), chỉ dùng chụp icon bằng `icon7.py`. Món mới: thêm một hàm vào `mon7.py` và một kịch bản cùng mã vào `dien.js`.

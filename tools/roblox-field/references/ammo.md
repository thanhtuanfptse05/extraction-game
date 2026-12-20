# Field · Bộ đạn trong túi đồ

Dùng Python thường 3.10 trở lên với Pillow và Blender 5.3.x trong PATH hoặc đặt BLENDER_BIN. Lệnh `ammo` tự chạy Blender nền. Chạy từ thư mục skill.

~~~powershell
python -X utf8 scripts/generate.py ammo --list
python -X utf8 scripts/generate.py ammo --model AK47 --out work/check-AK
python -X utf8 scripts/generate.py ammo --model 04 --out work/check-AK --verify-only
python -X utf8 scripts/generate.py ammo --model all --style print --out work/printed
python -X utf8 scripts/generate.py ammo --model all --style print --out work/printed --verify-only
~~~

`--model` nhận số thứ tự, ID, tên thư mục súng hoặc `all`. Mặc định `--style symbols` dùng hình và bốn ô vuông mã hóa số thứ tự từ trái sang phải theo trọng số 8, 4, 2, 1 cho bản game đa ngôn ngữ. `--style print` dùng nhãn như ảnh mẫu của thư viện trên máy. Để tái tạo đúng bản in dùng Arial Narrow Bold trên Windows. Khi kiểm, giữ nguyên kiểu, bộ phông và phiên bản Pillow đã dùng lúc dựng. Chọn thư mục đích mới khi dựng. Dừng nếu gặp bản đã chỉnh.

## Phân tích trước khi dựng

Đọc hết từng hàng theo ảnh. Đối chiếu miệng hộp, chân hộp, dải màu, tỷ lệ viên đứng, đầu tròn hoặc nhọn, số viên nằm và hướng mặt đáy. Bỏ tiêu đề, dòng chú thích, bệ và bóng đổ khỏi lưới. Hình một góc cho thấy tỷ lệ biểu kiến trong từng ô. Chiều sâu, mặt khuất, kích thước hiển thị và điểm cầm là ước lượng cho vật phẩm game. Không dùng chiều cao ô làm thước chung cho các loại đạn.

| Mã | Nhận diện | Tên thư mục súng |
|---|---|---|
| 01 | 5.56×45, hộp nâu có dải đáy | M4A1, AUG, SCARL, Mini14, M249 |
| 02 | 9×19, đầu tròn, vỏ ngắn | Glock17, BerettaM9, MP5, Uzi |
| 03 | 12 Gauge, miệng gấp đỏ, viên nằm quay đáy ra trước | SingleBarrel, DoubleBarrel, Remington870, SPAS12 |
| 04 | 7.62×39, màu đồng sẫm, hai viên nằm | AK47, SKS, RPK |
| 05 | .45 ACP, đầu vòm rộng | M1911, Vector |
| 06 | 7.62×54R, giấy kem, ba viên nằm | MosinNagant, SVD |
| 07 | 5.7×28, cổ hẹp | P90 |
| 08 | 7.62×51, hộp nâu thấp | MK14EBR |
| 09 | 7.92×57, khung in kép | Kar98k |
| 10 | .357 Magnum, chóp xám phẳng, hộp sáng | ColtPython |
| 11 | .50 AE, đầu đồng tù rộng | DesertEagle |
| 12 | .338 Lapua Magnum, viên dài và nhọn | AWM |
| 13 | .50 BMG, thùng kim loại ô liu, tay xách và khóa nổi | BarrettM82 |

## Tệp và kiểm tra

- [Danh mục](../scripts/ammo_catalog.py) giữ tên, liên kết và các tỷ lệ đồ họa. [Bộ tạo atlas](../scripts/ammo_paint.py) dựng hai kiểu mặt hộp. [Bộ dựng và kiểm](../scripts/ammo_blender.py) giữ viên đứng, từng viên nằm, hộp và khóa riêng trong LOW. Studio chỉ dùng để render. Mốc RightGripAttachment trên hộp theo quy ước Field 0,28 m/stud là điểm gợi ý, cần thử trên avatar trước khi dùng trong game.
- Lưu mỗi bộ đúng một lần tại `Model Game/Ammo/<ID>/` với bốn tệp `<ID>.blend`, `<ID>.fbx`, `<ID>.png` và `palette.png`. Xem ảnh xuất từ FBX ở góc 3/4 và ở cỡ icon. Kiểm lại BLEND đóng gói và FBX cô lập, UV, kích thước, điểm gắn, số tam giác và giao cắt của các viên. Dùng `--verify-only` cho bản đang có.
- Sau khi đã có đủ cả hai thư mục `Gun` và `Ammo`, chạy `python -X utf8 scripts/ammo_index.py --library "<Model Game>"` để tạo index.html, compatibility.json, README của bộ đạn và README bên mỗi khẩu. Thêm `--verify-only` để kiểm liên kết. Nếu nội dung đã được chỉnh, đối chiếu trong thư mục tạm trước khi cập nhật. Lối tắt Windows chỉ để dùng tại máy, không đưa vào Git.
- Khi đồng bộ kho theo yêu cầu, kiểm đúng phiên bản, nhánh và LFS. Lệnh kiểm cần tệp nhị phân đầy đủ. Giữ dữ liệu kho ở `assets/models/Model Game`. Hướng dẫn này dành cho thư viện đạo cụ Field. Việc tích hợp gameplay có quy trình riêng của dự án.

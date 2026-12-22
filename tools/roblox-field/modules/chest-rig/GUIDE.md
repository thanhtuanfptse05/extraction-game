# Túi ngực chiến thuật · T01–T06

Thư viện độc lập trong `Model Game/chest rig`. Giữ nguyên sáu mã theo ảnh. Mỗi mã là một bộ dây đeo hoàn chỉnh. Không gắn sẵn lên giáp, không thêm vào `Theo-bo`, không ánh xạ cấp T sang cấp giáp C.

| Mã | Tên | Dấu hiệu chính |
| --- | --- | --- |
| T01 | Phổ thông · Lightweight Basic | Đai chữ H, ô đai trống, một túi ngắn bên trái và hai túi dài bên phải |
| T02 | Trinh sát · Reconnaissance | Dây lưng chéo, ba ngăn mở, cuộn đen và bộ đàm |
| T03 | Tác chiến · Standard Combat | Túi khóa kéo, hai ống đánh dấu, bộ đàm, túi dưới |
| T04 | Dã chiến · Field Operator | Thiết bị ngang có ống kính, dải năm ống, bình cạnh và túi cứu thương |
| T05 | Tiên phong · Vanguard Assault | Màn hình bản đồ, kéo, túi hai bên, hai nắp dài và ngăn dụng cụ |
| T06 | Đột kích tối tân · Elite Heavy Strike | Cầu vai rộng, dây liên lạc, túi trên may chữ X, hai ăng-ten và túi dưới có đai |

## Dùng skill

Từ gốc `roblox-field`, chọn mã bằng `--model T03` hoặc cấp bằng `--tier 3`. Có thể chỉ định gốc thư viện với `--library`. Trong kho Git, tải tệp Git LFS trước. Lệnh lấy mẫu kiểm tra SHA-256 và từ chối ghi đè bản người dùng đã sửa.

~~~powershell
python scripts/generate.py chest-rig --list
python scripts/generate.py chest-rig --verify-only
python scripts/generate.py chest-rig --model T03 --out ./work/combat
python scripts/generate.py chest-rig --model all --out ./work/rigs
python scripts/generate.py chest-rig --out ./work/rigs --verify-only
~~~

Mỗi thư mục T chứa `chest_rig.blend`, `chest_rig.fbx`, `palette.png` và `preview.png`. Giữ tệp PNG bên cạnh FBX. Kiểm danh sách và mã băm tại [chest-rigs.json](../../references/chest-rigs.json).

## Dựng và chỉnh

- Dựng theo phong cách Stylized Low Poly, Flat Shading, Volumetric Forms. Dùng vải trơn, cạnh bắt sáng và hai vạch ở đai lưng. Không thêm rằn ri. Mặt sau và phần khuất được suy ra từ ảnh mặt trước.
- Đọc [cách dựng túi vải](../../FABRIC.md). Dùng bảy lát cắt theo chiều cao và chín đỉnh mỗi vòng cho thân ngăn mềm, đẩy nhẹ tâm cả hai chiều. Nắp túi thu hẹp ở đầu, che miệng ngăn. Khóa, màn hình, băng đạn, ăng-ten và chi tiết gắn cứng giữ nguyên hình. Các thiết bị chỉ là chi tiết tạo hình.
- Dựng theo R15 Classic. +Z lên, −Y phía trước, bàn chân ở Z bằng 0. Gốc cả hai mesh ở (0, 0, 3) stud. BLEND chứa bộ xương ẩn. Khi nhập FBX giữ tỉ lệ 0,28 m/stud và vị trí tương đối giữa các mesh. Gắn `ChestRig` vào UpperTorso. T03–T06 có thêm `UtilityDrop` theo LowerTorso. Chưa có hiệu chỉnh chồng lên giáp. Kiểm vai, cổ, hông và dây đeo trong Studio trước khi đưa vào game.
- Dùng [bộ dựng](scripts/chest_rig.py) cho mẫu mới. Bộ dựng dùng chung các hàm tạo khối, chiếu sáng và mốc R15 của module armor. Lệnh dựng chỉ xuất model túi. Dùng thư mục trống cho mỗi lần dựng và mỗi bộ nhớ đệm. Chọn `--models T01,T05` để dựng riêng hai mẫu.
- Giữ mỗi bộ dưới 10.000 tam giác, một atlas màu 1024 × 1024, các khối kín, pháp tuyến phẳng và UV không suy biến. Nhập lại FBX và so với BLEND. Thêm `--verify-only` vào lệnh dựng để kiểm tệp hiện có. Chạy phép đo độ phồng sau khi tạo cache từ đúng bộ tệp cần kiểm. Nếu đổi cấu trúc lát cắt, cập nhật phép đo.
- Dùng Blender 5.3 và Python có NumPy, numba, opencv-python cho lệnh xuất ảnh. Kiểm mặt trước, sau, ¾, bên và trên. Chỉ cập nhật các tệp thư viện và danh mục sau khi đã kiểm bản thử.

~~~powershell
$b = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$p = 'modules/chest-rig/scripts'
& $b -b --factory-startup --python-exit-code 1 -P "$p/chest_rig.py" -- --out ./work/build --cache ./work/cache
& $b -b --factory-startup --python-exit-code 1 -P modules/armor/scripts/intersections.py -- "./work/build/chest rig"
& $b -b --factory-startup --python-exit-code 1 -P "$p/audit.py" -- ./work/build ./work/cache
python "$p/review.py" --out ./work/build --cache ./work/cache --review ./work/views --save
~~~

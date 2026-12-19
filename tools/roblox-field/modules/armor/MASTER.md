# Field Master · Giáp R15 Classic

Mỗi cấp có đúng một mẫu giáp thân. Giữ nguyên mã đã chọn theo ảnh tham chiếu. Không dựng hoặc xuất túi ngực trong bộ này. Nếu sau này có yêu cầu làm túi, tạo thành vật phẩm độc lập.

| Cấp | Giáp | Dấu hiệu cần giữ |
| --- | --- | --- |
| C1 | A02 Defender | Vải cát, cổ khoét, nhãn ngang và hai đai sườn |
| C2 | A05 Infantry | Ô liu, cổ cao, tấm dán ngực rộng và ba hàng đai |
| C3 | A07 Assault | Nâu cát, lưới đai, quai kéo giữa và tấm chắn dưới |
| C4 | A10 Guardian | Xám, gân X nổi, khóa sườn và tấm chắn dưới |
| C5 | A13 Breacher | Đen than, vai rời, khóa đồng, ngực vải |
| C6 | A18 Phantom | Vỏ xanh tím, điểm tím, giáp vai và các lớp bụng |
| C7 | A21 Apex | Kim loại tối, nẹp đỏ chữ Y, bụng chữ V, hai tấm hông |

## Tách linh kiện

- Mặt trước giáp không có túi chiến thuật. Đai dệt, khóa, tấm cứng và gân thuộc giáp. Đặt dấu hai vạch ở lưng. Giữ mảng trơn, mặt phẳng, vát ít cạnh và độ dày thật. Phần khuất được thiết kế từ mặt trước.
- Mỗi thư mục `armor/Axx_Cx_Tên` chứa armor.blend, armor.fbx, preview.png và palette.png. Atlas sRGB có 4 × 4 ô màu, 1024 × 1024 px. Xem hàm palette trong [bộ dựng](scripts/master.py).
- Trong Blender, lấy mặt đất ở Z bằng 0, hướng trước −Y, mỗi đơn vị là một stud. Xuất FBX theo 0,28 m/stud. Tránh tự đưa từng mesh về tâm. Vest có gốc (0, 0, 3), theo UpperTorso. LowerGuard theo LowerTorso. Pauldron_L và Pauldron_R theo LeftUpperArm và RightUpperArm. Gốc vai lần lượt ở (+1,5 / 0 / 3) và (−1,5 / 0 / 3).
- BLEND có bộ xương R15 Classic ẩn để thử tư thế. FBX là các mesh cứng mang thuộc tính tên bộ phận, cần gắn vào nhân vật trong Studio. Khi kiểm trong game, thử chạy, cúi, ngắm, nâng tay và xoay thân. Ghi rõ các tư thế thực sự đã thử.

## Lấy mẫu, dựng và kiểm

Chạy các lệnh từ gốc skill. Lệnh lấy mẫu chỉ sao chép các tệp đã kiểm tra. Mỗi lệnh dựng dùng một thư mục mới.

~~~powershell
python scripts/generate.py armor --model A18 --out ./work/base
python scripts/generate.py sets --tier C6 --out ./work/set
~~~

Dùng Blender 5.3 để dựng lại hình học. Thay `all` bằng `A18` để dựng riêng Phantom hoặc `A18,A21` để dựng nhiều mẫu.

~~~powershell
$b = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$p = 'modules/armor/scripts'
& $b -b --factory-startup --python-exit-code 1 -P "$p/master.py" -- --models all --out ./work/master --cache ./work/cache
& $b -b --factory-startup --python-exit-code 1 -P "$p/intersections.py" -- ./work/master
~~~

Thêm `--verify-only` vào lệnh master.py để đọc lại BLEND và FBX, kiểm UV, mặt phẳng, texture nhúng, tỉ lệ, gốc và ngân sách tối đa 10.000 tam giác mỗi model. Sau khi thay đổi thiết kế, cập nhật hàm design trước khi chạy lại phép kiểm.

Tạo ảnh từ FBX đã nhập lại bằng Python có NumPy, numba và opencv-python. Dùng thư mục cache mới cho mỗi đợt dựng. Tham số `--save` ghi ảnh preview.png cho từng model. Kiểm mặt trước, mặt sau, góc ¾, hông và từ trên trước khi cập nhật thư viện cùng [danh mục](../../references/gear.json).

~~~powershell
python "$p/master_review.py" --cache ./work/cache --out ./work/master --review ./work/review --save
~~~

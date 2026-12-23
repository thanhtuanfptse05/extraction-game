# Roblox R6 · Field Weapon

> Bộ sinh và bộ kiểm tỉ lệ vũ khí của game. Trước 23/12/2026 thư mục này là skill `roblox-field-weapon` trên máy; từ bản 1.0 của kho kinh nghiệm, cách làm chung nằm ở skill `roblox-3d-modeling` (kho `roblox-kb`), còn script, khuôn và ảnh chốt của riêng game nằm ở đây. "Thư mục skill" trong bài dưới đây nay là thư mục này (`tools/gear/weapon`).

## Concept mới và kiểm dáng

Đọc [tỷ lệ ngoại hình](references/PROPORTIONS.md) và [chuẩn mỹ thuật](references/ART_DIRECTION.md) trước khi vẽ hoặc duyệt hình mới. Giữ tỷ lệ nhận diện của từng mẫu. Cách điệu bằng mảng lớn, mặt vát, nét cọ và ánh sáng. Không ép tất cả mẫu vào kích thước AK-47.

1. Chọn đúng biến thể, trạng thái báng và phụ kiện theo brief. Tra [hồ sơ](references/proportions.json) qua [proportions.py](scripts/proportions.py) bằng Python thường từ thư mục skill. Có Uzi, MP5, M4A1, Mosin Nagant, M249, AWM, Double Barrel ngang và Single Barrel. Nếu chưa có mẫu, tìm số đo và ảnh đúng biến thể từ hãng, bảo tàng hoặc cơ quan quản lý. Ghi rõ nguồn và giả định.
2. So chiều dài toàn bộ trên cùng thước, kiểm ba vùng sau / thân / trước và độ mảnh trên hình ngang. Ưu tiên số đo hình ngang đúng biến thể qua `--ref-side`. Khi cần tỷ lệ từ kích thước thực, dùng `--scale 1:1`. Mặc định `collection` là đề xuất theo AK-47 đã duyệt. Các tỷ lệ tạo hình và biên kiểm chỉ là gợi ý.
3. Mở `AK47\AK47.png` và `Glock17\Glock17.png` trong thư viện dưới đây nếu có. Khi thiếu ảnh AK, dùng [ảnh chốt](references/approved.png). Dùng AK cho gỗ và ánh sáng, Glock cho mặt vát và sắc độ thép. Khi tạo ảnh, phân biệt ảnh mẫu hình dáng với ảnh mẫu phong cách. Sửa gợi ý `--prompt` theo yêu cầu cụ thể.
4. Kiểm hình thu nhỏ, góc 3/4 và điểm tiếp giáp. Với shotgun, giữ báng dài có cổ cong, thân gọn, ốp ngắn và nòng thanh. Đếm đúng miệng nòng và dải phản sáng. Nếu chỉ có góc 3/4, nhận xét bằng mắt và nêu giới hạn. Khi người dùng muốn duyệt concept, dừng ở 2D, giữ bản nháp ngoài thư viện và skill.

~~~powershell
python -X utf8 scripts/proportions.py --list
python -X utf8 scripts/proportions.py --model double-barrel --prompt
~~~

## Mẫu Blender đã đăng ký

Chỉ `ak47` có bộ sinh 3D trong V1. Các hồ sơ tỷ lệ khác dùng cho concept và kiểm ngoại hình. Không chạy bộ sinh AK thay cho model mới. Khi cần dựng 3D mẫu khác, dùng quy trình dựng riêng theo brief và thông số đã chốt.

Khi có yêu cầu dựng AK-47 theo mẫu gốc, chạy [generate.py](scripts/generate.py) bằng Blender 5.3.x với seed 0. [Mẫu V2.3](assets/ak47.blend) có 31 mesh tách rời, gốc tại tay cầm, hai vật liệu dùng chung atlas, đèn và camera trực giao. Chỉ làm việc trên bản sao. Giữ tên, tỷ lệ, UV, nét cọ, màu và ánh sáng đã duyệt.

## Lưu thành phẩm 3D cho game

Mặc định lưu vào `<THU_MUC_LAM_VIEC>\WEAPON_ROBLOX\<tên model>\`. Mỗi model chỉ giữ ba tệp. Ví dụ với AK-47, thư mục `AK47` gồm

- `AK47.png` là ảnh xem trước toàn bộ khẩu súng, render từ chính FBX ở góc ba phần tư trên nền trắng. Dùng ảnh này khi giới thiệu thành phẩm cho người dùng.
- `AK47.fbx` là model tĩnh để nhập vào game.
- `palette.png` là texture dùng chung cho hai vật liệu. Giữ nguyên tên và đặt cạnh FBX khi di chuyển.

Chỉ đưa bản cuối vào thư viện. Dùng `--out` trỏ tới thư mục tạm riêng cho các lần thử và dọn phần tạm do mình tạo. Ngoài một ảnh cùng tên với FBX, không lưu thêm ảnh, bản Blender, JSON, log, bản sao hay thư mục theo ngày vào thư viện. Nếu ổ D không khả dụng, báo lỗi và giữ nguyên nơi lưu mặc định.

## Chạy từ thư mục skill

Dùng PowerShell và Blender 5.3.x. Thay `$b` nếu Blender ở vị trí khác. Bỏ `--out` để cả tạo mới, dựng lại và xuất lại đều dùng thư viện trên ổ D.

~~~powershell
$b = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$g = (Resolve-Path './scripts/generate.py').Path
& $b -b --factory-startup --python-exit-code 1 -P $g -- --model ak47 --seed 0
~~~

Dòng `CREATED` cho biết thư mục vừa lưu. `REUSED` cho biết bản đã có khớp sau khi kiểm tra. Nếu trùng tên nhưng khác nội dung, giữ nguyên bản cũ và báo cho người dùng. Không tự tạo các bản đánh số, ghi đè hoặc xóa tệp có sẵn.

Khi tạo mới hoặc xuất lại, ảnh xem trước được lưu tự động. Với FBX có sẵn còn thiếu ảnh, kể cả model khác cùng quy ước trục và texture, dùng [preview.py](scripts/preview.py) để tạo duy nhất `<tên model>.png` cạnh FBX. Giữ nguyên FBX, texture và ảnh đã có. Ví dụ PowerShell cho Glock17 sau khi đặt `$b` như trên.

~~~powershell
& $b -b --factory-startup --python-exit-code 1 -P ./scripts/preview.py -- '<THU_MUC_LAM_VIEC>\WEAPON_ROBLOX\Glock17\Glock17.fbx'
~~~

## Thao tác AK-47

- **Chỉnh góc vát** thêm `--chamfer-scale 1.05` để tăng nhẹ hoặc `0.95` để giảm nhẹ. Trong V1, `1.00` chính là V2.3 đã duyệt, tương đương `1.30` ở thang thử cũ. Giới hạn `0.80–1.20`. Giữ một mặt phẳng tại mỗi cạnh, chỉ thay đổi 15 phần đã đánh dấu.
- **Dựng lại từ recipe có sẵn** thay `--model ak47 --seed 0` bằng `--replay "$job/recipe.json"`. Recipe chỉ lưu thông số sinh. Các chỉnh sửa thủ công nằm trong tệp Blender.
- **Xuất lại từ bản đã chỉnh** đặt `$job` trỏ tới thư mục có bản Blender rồi chạy lệnh dưới đây. [reexport.py](scripts/reexport.py) yêu cầu giữ cấu trúc, số đỉnh, texture đóng gói và tỷ lệ R6.
- **Seed** duy nhất là 0. V1 có một model `ak47`, không sinh ngẫu nhiên, phụ kiện, skin, animation, gameplay hay cơ cấu bên trong.

~~~powershell
& $b -b --factory-startup --python-exit-code 1 -P ./scripts/reexport.py -- --blend "$job/weapon.blend"
~~~

## Kiểm tra và bàn giao AK-47

Bộ sinh và lệnh xuất lại đều nhập lại FBX trong Blender để kiểm tra 31 mesh, 1.632 đỉnh, 3.144 tam giác, texture, UV, tâm và tỷ lệ. FBX không chứa đèn hoặc camera. Mở kiểm tra ảnh cùng tên với FBX, bảo đảm thấy trọn model và đúng màu. Bàn giao ảnh này và đường dẫn thư mục. Không dùng `palette.png` làm ảnh xem trước. Chỉ báo đã thử trên Roblox Studio khi thực sự có lần thử đó.

Chỉ dùng `--full --out "$work"` khi cần xem các góc bổ sung, chỉnh bản Blender hoặc người dùng yêu cầu tệp bổ sung. Đặt `$work` ngoài thư viện và ngoài skill. Chế độ này tạo bản đầy đủ kèm `recipe.json` khi dựng, hoặc kèm `verification.json` khi xuất lại. Chỉ giữ thêm tệp người dùng yêu cầu và dọn phần tạm sau khi bàn giao.

Khi duyệt bộ ảnh đầy đủ, xem [chuẩn tạo hình](references/ART_DIRECTION.md) và [quy tắc của mẫu](references/MODEL_GUIDELINES.md). Kiểm tra `preview.png`, `side.png`, `opposite.png`, `top.png`. Vật phẩm phải nằm gọn trên nền trắng, có bóng mỏng và không có nhân vật, chữ hay watermark.

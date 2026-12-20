# Roblox Field · Trang bị C1–C7

[Xem bảy bộ theo màu](../../assets/models/Model%20Game/Theo-bo/README.md) · [Quy chuẩn và cách dùng](references/gear-sets.md) · [Skill](SKILL.md)

Danh mục C1–C7 gồm 65 mẫu và 15 bản đeo R15. Mỗi bộ có ba mũ, một giáp thân, hai bộ sửa và balo phối màu. Màu phối balo chỉ phục vụ tra cứu. Tải tệp thật bằng Git LFS trước khi xuất. Chạy từ tools/roblox-field.

~~~powershell
python scripts/generate.py sets --list
python scripts/generate.py sets --verify-only
python scripts/generate.py sets --tier C2 --out ./work/set-C2
~~~

Thay C2 bằng `all` để lấy cả bảy bộ. Trang index.html cho phép chọn bộ, phóng ảnh và mở tệp. Lệnh chung lấy bản mẫu đã duyệt từ thư viện. Dùng `--legacy` khi cần dựng lại balo phiên bản cũ.

## Hòm và vật chứa đồ L01–L15

[Xem 15 mẫu](../../assets/models/Model%20Game/Loot%20Containers/README.md) · [Bảng nhận diện, lệnh Blender và cách kiểm FBX](modules/containers/GUIDE.md)

Dùng `python -X utf8 scripts/generate.py containers --model L08 --out work/toolbox` để dựng hộp dụng cụ hoặc chọn `all` cho cả bộ. Thêm `--verify-only` để kiểm thư mục vừa dựng.

## Túi ngực chiến thuật T01–T06

[Cách dùng và bộ dựng](modules/chest-rig/GUIDE.md) · [Sáu model độc lập](../../assets/models/Model%20Game/chest%20rig)

Lấy riêng một mẫu bằng `python scripts/generate.py chest-rig --tier 3 --out ./work/rig`. Kiểm cả sáu mẫu bằng `python scripts/generate.py chest-rig --verify-only`. Danh mục túi ngực nằm ngoài các bộ giáp C1–C7.

| Cấp | Mẫu | Tam giác | Tệp |
| --- | --- | --- | --- |
| T01 | <img src="../../assets/models/Model%20Game/chest%20rig/T01_Lightweight_Basic/preview.png" width="150" alt="Lightweight Basic"><br>Lightweight Basic | 3522 | [FBX](../../assets/models/Model%20Game/chest%20rig/T01_Lightweight_Basic/chest_rig.fbx) · [BLEND](../../assets/models/Model%20Game/chest%20rig/T01_Lightweight_Basic/chest_rig.blend) |
| T02 | <img src="../../assets/models/Model%20Game/chest%20rig/T02_Reconnaissance/preview.png" width="150" alt="Reconnaissance"><br>Reconnaissance | 4336 | [FBX](../../assets/models/Model%20Game/chest%20rig/T02_Reconnaissance/chest_rig.fbx) · [BLEND](../../assets/models/Model%20Game/chest%20rig/T02_Reconnaissance/chest_rig.blend) |
| T03 | <img src="../../assets/models/Model%20Game/chest%20rig/T03_Standard_Combat/preview.png" width="150" alt="Standard Combat"><br>Standard Combat | 5064 | [FBX](../../assets/models/Model%20Game/chest%20rig/T03_Standard_Combat/chest_rig.fbx) · [BLEND](../../assets/models/Model%20Game/chest%20rig/T03_Standard_Combat/chest_rig.blend) |
| T04 | <img src="../../assets/models/Model%20Game/chest%20rig/T04_Field_Operator/preview.png" width="150" alt="Field Operator"><br>Field Operator | 6248 | [FBX](../../assets/models/Model%20Game/chest%20rig/T04_Field_Operator/chest_rig.fbx) · [BLEND](../../assets/models/Model%20Game/chest%20rig/T04_Field_Operator/chest_rig.blend) |
| T05 | <img src="../../assets/models/Model%20Game/chest%20rig/T05_Vanguard_Assault/preview.png" width="150" alt="Vanguard Assault"><br>Vanguard Assault | 6832 | [FBX](../../assets/models/Model%20Game/chest%20rig/T05_Vanguard_Assault/chest_rig.fbx) · [BLEND](../../assets/models/Model%20Game/chest%20rig/T05_Vanguard_Assault/chest_rig.blend) |
| T06 | <img src="../../assets/models/Model%20Game/chest%20rig/T06_Elite_Heavy_Strike/preview.png" width="150" alt="Elite Heavy Strike"><br>Elite Heavy Strike | 7640 | [FBX](../../assets/models/Model%20Game/chest%20rig/T06_Elite_Heavy_Strike/chest_rig.fbx) · [BLEND](../../assets/models/Model%20Game/chest%20rig/T06_Elite_Heavy_Strike/chest_rig.blend) |

## Giáp Master

[Bảng mã Master, cấu tạo và cách dựng](modules/armor/MASTER.md) · [Giáp](../../assets/models/Model%20Game/armor)

Bảy thư mục tên C cũ trong kho chỉ cung cấp ảnh mới theo đường dẫn mà công cụ tạo tài liệu GD1 đang dùng. Chỉ các thư mục A chứa model giáp. Dùng `python scripts/generate.py armor --tier C6 --out ./work/armor` để lấy A18 Phantom.

## Đạn và súng

[Tra 13 bộ đạn theo 27 tên súng](../../assets/models/Model%20Game/Ammo/README.md) · [Dựng lại và kiểm FBX](references/ammo.md)

## Balo

- [Vol.02](modules/backpack/VOL02.md) có bảng đo từng mẫu, cách dựng, cách kiểm và các lỗi thường gặp.
- [Bộ mẫu](../../assets/models/Model%20Game/balo) chứa BLEND, FBX, atlas và ảnh xem trước. Tải tệp nhị phân bằng Git LFS.
- [Bản đeo](../../assets/models/Model%20Game/balo/R15_Worn_Vol02) có quai mở. Khi gắn, xem [số đo FBX phiên bản 2](modules/backpack/R15-Vol02.json). Mỗi FBX có một mesh và một mốc Empty. Tệp chưa được xuất bản lên tài khoản Roblox.

Từ thư mục này, dùng một thư mục đích mới cho mỗi lần dựng.

~~~powershell
$b = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$g = (Resolve-Path './scripts/generate.py').Path
$out = Join-Path $env:TEMP ('balo-' + [guid]::NewGuid().ToString('N'))
& $b -b --factory-startup --python-exit-code 1 -P $g -- backpack --model vol2 --out $out
& $b -b --factory-startup --python-exit-code 1 -P $g -- backpack --model vol2 --out $out --verify-only
~~~

Đọc [hướng dẫn về độ phồng](FABRIC.md) trước khi thêm túi. Trong bộ dựng lịch sử, phiên bản 2 là mặc định. Chọn `--flat` để dựng và kiểm phiên bản 1. Bản ghi Studio trước đây chỉ áp dụng cho phiên bản 1.

## Dữ liệu lịch sử trước bản Master

Bản vá và số đo dưới đây mô tả phiên bản cũ. Không áp dụng cho giáp Master.

[Bản cập nhật cho hai mô-đun cục bộ](patches/packed-gear.patch) chứa phần mã và hướng dẫn đã đổi, gồm bộ dựng túi trên giáp, 5 túi y tế và 14 túi sửa chữa. Bản này dùng với skill đầy đủ trước đợt chỉnh độ phồng. Thư mục trong repo vẫn chạy độc lập cho ba lô. Không áp dụng lại bản vá trên máy đã cập nhật.

Từ thư mục tools/roblox-field, tạo bản sao của skill đầy đủ ở thư mục tạm rồi kiểm bản vá trước khi dùng. Các mô-đun y tế và sửa chữa cần atlas gốc có sẵn trong skill đầy đủ.

~~~powershell
$patch = (Resolve-Path ./patches/packed-gear.patch).Path
$copy = Join-Path $env:TEMP ('field-' + [guid]::NewGuid().ToString('N'))
Copy-Item -LiteralPath "$env:USERPROFILE/.codex/skills/roblox-field" -Destination $copy -Recurse
git -C $copy init -q
git -C $copy apply --check --ignore-space-change $patch
if ($LASTEXITCODE -eq 0) { git -C $copy apply --ignore-space-change $patch }
~~~

Dùng lệnh chung của bản sao để thử `armor --tier all`, `weapon --model medical-soft-5` và `weapon --model repair-14` với các thư mục trống riêng qua `--out`. Kiểm lại bằng `--verify-only`. Đồng bộ hướng dẫn chung và mô-đun ba lô khi cài bản đầy đủ.

[Bảng đo 64 bản đã cập nhật](volume-check.json) ghi tên lớp, trục đo trong Blender, độ nhô theo stud, số tam giác và SHA-256 của FBX. Độ nhô tính bằng độ sâu tại tâm trừ trung bình bốn điểm trên hai đường cắt ngang và dọc. Dùng khoảng cách 35,5% chiều tương ứng từ tâm, riêng Sidewinder dùng 20,5% vì đỉnh túi hẹp. Với bộ sửa chữa, đo trên lớp phù hiệu vải. Với giáp, đo cả cụm túi trước thứ nhất. Dữ liệu phục vụ so cùng một mẫu trước và sau khi chỉnh.

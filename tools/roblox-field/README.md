# Roblox Field · Ba lô

Kho này lưu [hướng dẫn chung](SKILL.md), lệnh điều phối và trọn mô-đun [ba lô](modules/backpack/GUIDE.md) của skill. Các nhóm khác trong bảng chung thuộc bản cài cục bộ và không cần cho lệnh backpack. Có thể dùng trực tiếp bản trong kho với Blender 5.3.

- [Vol.02](modules/backpack/VOL02.md) có bảng đo từng mẫu, cách dựng, cách kiểm và các lỗi thường gặp.
- [Bộ mẫu](../../assets/models/Model%20Game/balo) chứa BLEND, FBX, atlas và ảnh xem trước. Tải tệp nhị phân bằng Git LFS.
- [Bản đeo](../../assets/models/Model%20Game/balo/R15_Worn_Vol02) có quai mở. Khi gắn, xem [số đo rig R15](modules/backpack/R15-Vol02.json). Mỗi FBX có một mesh và một mốc Empty. Tệp chưa được xuất bản lên tài khoản Roblox.

Từ thư mục này, dùng một thư mục đích mới cho mỗi lần dựng.

~~~powershell
$b = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$g = (Resolve-Path './scripts/generate.py').Path
$out = Join-Path $env:TEMP ('balo-' + [guid]::NewGuid().ToString('N'))
& $b -b --factory-startup --python-exit-code 1 -P $g -- backpack --model vol2 --out $out
& $b -b --factory-startup --python-exit-code 1 -P $g -- backpack --model vol2 --out $out --verify-only
~~~

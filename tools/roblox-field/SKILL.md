---
name: roblox-field
description: Dựng, chỉnh và kiểm model 3D low-poly Roblox R15 Classic bằng Blender cho ba lô (balo), mũ, giáp, súng, dao, đồ ăn, thức uống, y tế và bộ dụng cụ sửa giáp, sửa mũ C1–C7 (repair kit). Dùng khi làm theo ảnh, dựng lại mẫu Field, sinh biến thể, kiểm FBX và BLEND, xuất ảnh hoặc cập nhật thư viện Model Game.
---

# Roblox Field

Đọc phần hướng dẫn của đúng nhóm. Mỗi mô-đun giữ mã dựng, tài nguyên và các phiên bản cũ của riêng nó. Để cập nhật mẫu, sửa trực tiếp mô-đun đó và kiểm lại qua cùng [lệnh chung](scripts/generate.py).

| Đối tượng | Đối số sau dấu -- | Hướng dẫn |
| --- | --- | --- |
| Ba lô, túi nước, túi đeo chéo, balo 01–05 và 07–24 | backpack --model vol1, backpack --model vol2 hoặc backpack --model 05 | [Ba lô](modules/backpack/GUIDE.md) |
| Mũ C1–C7, Comms, mũ biến thể | helmet --tier all hoặc helmet --tier C2 | [Mũ](modules/helmet/GUIDE.md) |
| Giáp C1–C7, giáp lưu 01–08, sinh theo seed | armor --tier all hoặc armor --reference 08 | [Giáp](modules/armor/GUIDE.md) |
| Bộ sửa giáp và mũ C1–C7 | weapon --model repair-14 hoặc weapon --model helmet-repair-c6 | [Túi sửa chữa](modules/weapon/references/REPAIR_KITS.md) |
| Súng, dao, thực phẩm, bình nước, dụng cụ y tế | weapon --list hoặc weapon --model medical-15 | [Đạo cụ](modules/weapon/GUIDE.md) |

Với ba lô, túi trên giáp, bộ y tế và túi sửa chữa, đọc [quy trình tạo độ phồng](FABRIC.md) trước khi dựng. Xác định phần vải mềm, đường may, đai và lớp cứng theo từng ngăn. Kiểm mặt cắt ngang và dọc sau khi xuất FBX.

## Chọn mẫu và dựng

Đếm từng ô theo thứ tự đọc. Ghi dấu hiệu riêng của từng mẫu gồm đường bao, tỷ lệ, khoảng hở, số túi, đai, khóa, màu và vật liệu. Ảnh nhiều góc của cùng vật phẩm dùng chung khung. Ghi rõ mặt khuất và kích thước phải suy ra. Khi ảnh khác thư viện, chỉnh cấu hình hoặc viết bộ dựng phù hợp với ảnh trước khi xuất.

Chạy trong Blender 5.3, mỗi lần một nhóm để các mô-đun cùng tên không lẫn nhau. Ví dụ dựng và kiểm 23 ba lô trong thư mục tạm. Dùng vol2 thay cho all để chỉ dựng 15 mẫu [Vol.02](modules/backpack/VOL02.md).

~~~powershell
$b = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$g = Join-Path $env:USERPROFILE '.codex/skills/roblox-field/scripts/generate.py'
$d = Join-Path $PWD ('work/field-' + [guid]::NewGuid().ToString('N'))
& $b -b --factory-startup --python-exit-code 1 -P $g -- backpack --model all --out $d
& $b -b --factory-startup --python-exit-code 1 -P $g -- backpack --model all --out $d --verify-only
~~~

Thay phần sau dấu -- bằng nhóm và đối số trong bảng. Dùng --help sau tên nhóm để xem các cờ riêng. Các lệnh tương đối trong mỗi hướng dẫn chạy từ thư mục mô-đun tương ứng và dùng trực tiếp scripts/generate.py tại đó.

## Kiểm tra và lưu

- Dùng 0,28 m/stud khi xuất. Mũ theo đầu, giáp tách theo khớp, ba lô theo lưng, đạo cụ theo tay. Mốc trong FBX giúp căn chỉnh. Ghi đúng môi trường đã kiểm tra.
- Kiểm cả BLEND đã lưu lẫn FBX nhập lại. Xem UV, texture nhúng, số tam giác, kích thước và ảnh xem trước. So từng ô cùng góc ảnh. Giữ ảnh vật phẩm trên nền trắng với bóng nhẹ.
- Thư viện gốc trên máy ở D:\wd c sang d\Documents\Model Game. Chọn thư mục con balo, helmet, armor, Gun, Knife, food, drink, medical hoặc armor repair kit. Giữ quy ước tên của nhóm. Lưu tệp thử ở vùng làm việc riêng. Khi có bản chỉnh tay trùng tên, bảo toàn bản đó.
- Khi được yêu cầu đưa bộ lưu trữ lên repo, kiểm nhánh hiện tại và cây assets/models/Model Game. Giới hạn commit trong nhóm được yêu cầu. Kiểm các tệp nhị phân qua Git LFS, đối chiếu mã commit từ xa sau khi đẩy. Giữ skill cục bộ trừ khi có yêu cầu chia sẻ.

## Cập nhật theo mẫu mới

Đặt mã dựng và thông số trong mô-đun tương ứng. Khi thêm mã, cập nhật bảng nhận dạng và lệnh kiểm của nhóm. Chạy thử một mẫu mới cùng một mẫu cũ ở thư mục tạm trước khi thay bản đang dùng. Giữ các recipe cũ có thể dựng lại. Khi thay đổi lệnh chung, thử cả bốn nhóm và chạy quick_validate.py của skill-creator với thư mục roblox-field.

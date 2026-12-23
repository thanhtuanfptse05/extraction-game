# Mũ liên lạc low-poly

> Bộ sinh mũ của game. Trước 23/12/2026 thư mục này là skill `roblox-field-helmet` trên máy; từ bản 1.0 của kho kinh nghiệm, cách làm chung nằm ở skill `roblox-3d-modeling` (kho `roblox-kb`), còn script và khuôn của riêng game nằm ở đây (`tools/gear/helmet`).

Với yêu cầu “tạo mũ” hoặc “làm như mẫu”, chạy [scripts/generate.py](scripts/generate.py) bằng Blender 5.3. Lệnh mặc định dùng seed 0 và mở [mô hình Blender đã duyệt](assets/comms.blend). Cảnh này chứa cả chín phần mũ chỉnh sửa được, bảng màu, camera trực giao và ánh sáng studio.

```powershell
$blender = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$generator = (Resolve-Path './tools/gear/helmet/scripts/generate.py').Path   # chạy từ gốc repo
$destination = Join-Path $PWD 'outputs'
& $blender -b --factory-startup --python-exit-code 1 --python $generator -- --out $destination
```

## Chọn mẫu

- **Mẫu đã duyệt** dùng `comms`, `patch`, `desert`. Vòm rỗng màu cát có gáy thấp, viền vát đơn, gá trán khoét lỗ, ray hông, hai ốp tai than chì, cần mic cong và quai cằm. Miếng dán cùng tông nằm sát mặt vòm.
- **Đổi một thuộc tính** bằng `--style comms|patrol|goggles`, `--finish patch|tape|camo` hoặc `--palette desert|woodland|urban|ranger|steppe|arctic`. Với một mũ và seed 0, các thuộc tính còn lại theo mẫu. Kiểu patrol dùng vỏ, gá, ray và quai. Kiểu goggles có kính ôm mặt. Kiểu tape dùng hai đai đỉnh, camo nhuộm các mảng lớn trên vỏ.
- **“Mũ random” hoặc “giữ khung, random chi tiết”** dùng cờ `--random-details`. Bộ sinh giữ dáng vòm, đường khoét tai, viền, gá trán, hai ray, quai cằm và tâm lắp R6 của mẫu. Mặc định dùng kiểu liên lạc và bảng màu sa mạc. Mỗi seed khác 0 chọn một phương án trong từng nhóm bên dưới. Có thể chỉ định thêm kiểu, lớp nền và bảng màu.

| Vị trí | Biến thể |
| --- | --- |
| Thân mũ | Đinh tán, đầu vít có rãnh hoặc cụm lỗ thông gió mô phỏng trên mặt vòm. |
| Bên trong | Bộ đệm trán–đỉnh–gáy, băng thấm mồ hôi, quai treo chéo hoặc vòng ôm đầu có núm chỉnh gáy. |
| Dưới cằm | Đệm cằm dày hơn, khóa cài hoặc nút neo quai. Khóa trượt thuộc bộ quai gốc. |
| Phía trước | Gá gốc, ngàm phụ, dây giữ, kính bảo hộ hoặc tấm che mặt. Kiểu `goggles` luôn dùng một bộ kính. |
| Hai bên | Đèn trên ray, dây có kẹp hoặc nắp ray. Kiểu `comms` giữ hai chụp tai và chọn bên đặt mic theo seed. |
| Đỉnh và gáy | Đèn nhận diện, hộp pin có dây, túi đối trọng hoặc vòng giữ dây. |
| Lớp phủ | Mảng vải bọc, mảng ngụy trang, lưới, dải vải hoặc nhãn nhận diện hai tông. |

- **Lặp lại hoặc tạo cả lô**: dùng `--random-details --seed 420` để cố định lựa chọn, thêm `--count 3` để chạy ba seed liên tiếp. Bỏ seed để lấy ngẫu nhiên. Seed 0 dành cho mẫu gốc.
- **Random cả kiểu mũ, lớp phủ và bảng màu**: dùng `--seed` khác 0 mà bỏ cờ `--random-details`. Dùng `--replay <recipe.json>` cùng `--out` để dựng lại đúng thiết kế đã lưu. Recipe v5 lưu lựa chọn của cả bảy nhóm. Recipe v2, v3 và v4 dùng lại bộ dựng tương ứng.
- **Theo ảnh tham chiếu mới**, xác định đường viền, vị trí phụ kiện và tương quan màu trước khi chỉnh các phần trong bản sao của cảnh mẫu. Giữ các mảng màu phẳng lớn, chi tiết hình học rõ và cạnh vát đơn theo phong cách mẫu, trừ khi người dùng yêu cầu khác.

## Kiểm tra và giao tệp

Mở `preview.png` để kiểm tra góc ba phần tư, nền trắng, bóng nhẹ và khoảng trống quanh cả mũ. Kiểm tra gá trán ở `front.png`, đường viền vòm, quai và phụ kiện ở `side.png`. Ảnh chỉ thể hiện vật phẩm, không thêm người, đầu thử, chữ hay hình mờ.

Gửi ảnh xem trước, liên kết `helmet.blend`, `helmet.fbx` và seed. Bản Blender giữ các phần tách rời theo tỉ lệ cảnh mẫu. Bộ xuất gộp riêng một bản sao thành mesh cứng, nhân kích thước với 0,60, đặt tâm ở R6 Head và nhúng bảng màu. Script nhập lại FBX để kiểm tra kích thước, UV, texture và tam giác trước khi công bố thư mục. Mỗi mẫu có thêm `palette.png` và `recipe.json`.

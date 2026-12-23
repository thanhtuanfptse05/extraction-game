# Giáp thân R6

> Bộ sinh giáp thân của game. Trước 23/12/2026 thư mục này là skill `roblox-field-armor` trên máy; từ bản 1.0 của kho kinh nghiệm, cách làm chung nằm ở skill `roblox-3d-modeling` (kho `roblox-kb`), còn script của riêng game nằm ở đây (`tools/gear/armor`).

Dùng Blender 5.3 chạy [scripts/generate.py](scripts/generate.py). Đặt ba biến sau thành đường dẫn Blender, script và thư mục xuất trong workspace.

~~~powershell
& $blender -b --factory-startup --python-exit-code 1 --python $generator -- --out $destination --count 1
~~~

Khung mặc định lấy từ mẫu ô-liu của người dùng. Giữ tỷ lệ thân trước và sau, cổ áo, hai vai vuông, ba vị trí túi trước, hai điểm treo và dáng vạt ngắn. Hai túi ngoài màu cát, túi giữa màu rêu. Mỗi seed thay phụ kiện ở các vị trí sau.

| Vị trí | Lựa chọn của bộ sinh |
| --- | --- |
| Ngực và bụng | Mảng dán phù hiệu trơn, hàng đai MOLLE hoặc khe laser. Ba ô túi có thể dùng nắp khóa, miệng túi đựng băng đạn hoặc túi dẹt khóa kéo ở giữa. |
| Vai | Quai bản rộng dùng riêng hoặc kèm đệm vải, miếng dán điều chỉnh hay vòng giữ dây. |
| Hai sườn | Đai vải, đai thun hoặc khung thoáng. Mỗi bên chọn riêng khóa cài, túi giáp sườn, túi bộ đàm hoặc túi y tế. |
| Lưng | Túi tấm giáp sau, có thể thêm bảng nhận diện, túi nước hoặc ba lô nhỏ. Quai kéo gần gáy được chọn độc lập. |

Dùng `--seed N` để lặp lại mẫu, `--count N` để sinh các seed liên tiếp. `recipe.json` phiên bản 3 lưu lựa chọn từng vị trí trong `design.details`. Dựng lại bằng `--out <folder> --replay <recipe.json>`. Bộ sinh tiếp tục đọc recipe v1 và v2 bằng hình học tương ứng của skill cũ.

Chỉ đổi khung hoặc bảng màu khi người dùng yêu cầu. Các tùy chọn thủ công gồm `--carrier patrol|heavy|recon`, `--shoulder cap|segmented|wing`, `--guard shield|split|taper` và `--palette steppe|woodland|desert|urban|ranger|arctic`. Khung mặc định là `patrol/cap/shield`, bảng màu `steppe`. Khi bổ sung phụ kiện, sửa [scripts/frame.py](scripts/frame.py) ở vị trí gắn tương ứng.

Xuất áo và vạt bụng chung một mesh, hai giáp vai thành hai mesh riêng. Bản Blender có khung R6, FBX có palette nhúng. Chỉ thêm mũ nếu người dùng yêu cầu riêng. Giữ hình khối low-poly với mảng màu lớn, một dải vát, nền trắng, bóng studio nhẹ và góc gần trực giao. Kiểm tra ảnh thấy trọn vật phẩm, không người, chữ hoặc hình mờ. Gửi ảnh, seed và liên kết đến `armor.blend`, `armor.fbx`.

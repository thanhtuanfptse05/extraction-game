# QS8 · Bảy cấp giáp và mũ quân sự

[Trên xuống](top.png) · [Chính diện](front.png) · [Nghiêng](three-quarter.png) · [Sau lưng](rear.png) · [Mẫu đã duyệt](../../../design/model/quan-su-kinh-mu/da-duyet-truoc.png) · [Phân tích](../../../design/model/quan-su-phan-tich.md)

![12 bộ trong Studio](qs8-truoc.png)

[Ảnh nghiêng trong Studio](qs8-nghieng.png) · [Lưng trong Studio](qs8-sau.png) · [Icon](icons.png) · [Icon 62 px](icons-62.png)

Hàng trên lần lượt là tân binh, trinh sát rừng, bộ binh sa mạc và lính thủy đánh bộ. Hàng dưới là xung kích, chống khủng bố và đặc chủng. Từ cấp 3, bản nhẹ đứng trước bản nặng. Mọi ảnh trang bị dùng hình học của đợt này. Bảng Studio dùng R15 khối. Ảnh dựng bốn góc tách trang bị khỏi người và căn cỡ theo từng bộ.

## Thử ở máy của Tuán

Mở `build/giap-7-cap/ThuGiap-Base-QS8.rbxl` trong Roblox Studio. Lúc Edit có cả 12 bộ trên hai hàng. Bấm Play vào Base rồi bấm vào vùng game. Dùng bàn phím tiếng Anh. Đầu tiên nhân vật mặc cấp 3 nhẹ.

| Phím | Thao tác |
|---|---|
| `-` và `=` | Về bộ trước và sang bộ sau. Qua bộ cuối quay về bộ đầu. |
| `[` và `]` | Mặc nhanh cấp 3 nhẹ và nặng. |
| `U` và `\` | Tháo hoặc mặc riêng giáp và mũ. |
| `P` | Đổi qua trước, nghiêng, sau rồi về camera chơi. |
| `G` | Cầm hoặc cất M4A1 thử trong Base. |
| `I` | Inspect khi cầm súng. Trở về camera chơi trước khi thử. Bấm lại để ngắt. |

Góc P tạm nhường camera cho Inspect và tự hiện lại khi động tác kết thúc. Thử với vật phẩm tạm và bốn mô-đun lưu bị khóa. Ô HUD vẫn phản ánh đồ trong kho, có thể hiện chưa mặc giáp/mũ. Dừng Play để bỏ thay đổi tạm.

## Dữ liệu xuất

- [Danh mục 24 GLB, các điểm gắn và tên icon](../../../../assets/source/giap-mu/quan-su-v2/index.json) · [24 PNG trong suốt 512 × 512](../../../../assets/export/icons/giap-mu/quan-su-v2/) · [Bảng mã GT và MU](../../GD4-giap-mu.md).
- Tên q1, q2, q3a đến q7b khớp khóa của `Icons.itemKey`. Mỗi GLB có bảng màu UV nhúng. Lớp `_Vien` lật mặt để tạo nét ngoài. Khi xem bằng công cụ khác cần bật loại mặt sau. Kính trong của cấp 4 và 5 có độ trong 35% trong Studio và GLB.
- Giáp trước và sau theo thân trên. Đai theo thân dưới. Vai nặng theo từng cánh tay trên. Mũ và kính theo đầu. Tất cả mảnh ghép không tính khối lượng, va chạm, tiếp xúc hoặc truy vấn.
- Icon dùng dữ liệu tam giác cùng công thức với GLB. Bộ dựng tạo lớp màu, hướng mặt, chiều sâu, ánh sáng và phát sáng rồi gọi `compose` kiểu B hiện có của game. Thu vai vào và tô tối lỗ tay, cổ trong ảnh kho. Bảng màu cấp chỉ xuất hiện trong trang xem.
- Trang xem độc lập `build/giap-7-cap/Giap-va-mu-QS8.html` có chín thẻ. Chọn Icon rồi bấm một ảnh để tải PNG gốc. Đã thử 24 ảnh, cửa sổ phóng to, tên tải xuống, cỡ 62 px và chiều rộng 390 px trong Chromium.

## Bài thử

1. Mốc A5 ở Base với M4A1 gồm [giáp nhẹ](Nhe-Sung.png), [giáp nặng](Nang-Sung.png), [ngắm](aim-cu.png), [nạp](reload-cu.png) và [Inspect cũ](inspect-cu.png).
2. [Inspect mới](inspect-moi.png) dùng bàn tay, cẳng tay và bắp tay riêng. Cổ tay xoay quanh điểm tiếp xúc. Khuỷu theo vị trí nắm và độ sâu của súng. Chuyển động góc nhìn người cầm tính trực tiếp theo camera. R15 khối chuẩn dùng màu da và tay áo 2D. Với R6 hoặc gói tay lạ, dùng khối màu da dự phòng. Giữ cách diễn của 14 món sưu tầm và người quan sát.
3. Ở QS8, đổi lần lượt đủ 12 bộ khi cầm M4A1. Kiểm 62 mảnh, sai lệch vị trí điểm gắn ghi nhận tối đa khoảng 0,00001 stud ở những thời điểm đo. Với GT12/MU12, tháo mũ, tháo tiếp giáp, đội lại mũ và mặc lại giáp cho số mảnh lần lượt 5, 0, 1 và 6. Tóc mẫu xuất hiện khi tháo cả hai. Mũ 1 và 2 đã nâng vành. Vai nặng đã nới ở góc tay áo.
4. Đổi liên tiếp GT4–GT8 trong Inspect và thử hủy. Mảnh tải vào giữa động tác được ẩn ở camera người cầm rồi hiện lại. Từng có lúc điểm cầm đến trước 18 mảnh của M4A1, khiến báng ra khỏi khung. GunAnimController cập nhật danh sách mảnh khi cây súng thay đổi. Bài thử sau sửa đo thêm tâm các mảnh nhìn thấy.
5. [Bài đo từng khẩu](../../../../tools/models/giap/dong_bo/check-equipped.luau) dùng LocalScript tạm trong PlayerGui của bản cục bộ khi đang cầm súng. Kiểm giữa clip, trừ 0,35 giây mỗi đầu. Đo liên tục vị trí tay, độ che trang bị, màu, tâm các mảnh súng trong khung, thời lượng và dọn tay thay thế. Phép đo tâm không bắt mọi trường hợp một mép nhỏ bị cắt.
6. Đọc lại 24 GLB bằng trimesh, ghép điểm trùng ở đường UV trước khi xét cạnh, kiểm hướng từng khối kể cả lớp viền và đối chiếu 24 PNG khác nhau. Qua giới hạn tam giác của nhóm. Blender qua local-asset-3d kiểm thêm GT12, MU10, đều không có cạnh hở sau ghép, mặt sai hướng hay tam giác suy biến. Dấu thể tích của lớp viền âm là chủ ý. Đã kiểm tệp Base và Raid bằng Lune, mỗi tệp 62 điểm gắn và bốn mô-đun lưu bị khóa.

## Kết quả kiểm QS8

Trong Base Studio, chạy đủ 20 khẩu và lần lượt đổi bộ giữa các lần chạy. Có 14.127 khung được đo trong đoạn giữa của các clip. Tất cả đều qua điều kiện của bài kiểm. [Xem M4A1 lúc xoay](qs8-inspect-dung.png) · [Cấp 7 nặng trên nhân vật](qs8-cap7.png) · [Cầm M4A1](qs8-cam-sung.png).

| Kiểm | Kết quả |
|---|---|
| Rojo, Lune cho Base và Raid, kiểm 62 mảnh mỗi place | Đạt |
| `lune run tests/run` | 942/942, 120 tệp |
| `stylua --check src tests tools`, `selene src tests tools`, `luau-lsp analyze` với sourcemap, `git diff --check` | Mã thoát 0 |
| `tools/validate` | Không có công cụ này trong nhánh. Kiểm riêng bằng `verify.py` và `cap3/check.luau`. |

<details><summary>Chi tiết chạy với súng, số khung và số giây thực tế so với clip</summary>

```text
Kit4 PASS m4a1 684 12.18/12.17 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit5 PASS ak_47 702 12.41/12.40 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit6 PASS glock_17 558 10.01/10.00 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit7 PASS desert_eagle 742 13.08/13.07 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit8 PASS colt_python 734 12.95/12.93 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit9 PASS uzi 704 12.48/12.47 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit10 PASS mp5 735 12.98/12.97 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit11 PASS p90 727 13.01/13.00 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit12 PASS vector 690 12.21/12.20 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit1 PASS hai_nong 700 12.37/12.37 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit2 PASS remington_870 617 11.08/11.07 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit3 PASS spas_12 690 12.27/12.27 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit4 PASS aug 712 12.58/12.57 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit5 PASS scar_l 616 10.98/10.97 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit6 PASS kar98k 870 15.21/15.20 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit7 PASS svd 666 11.81/11.80 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit8 PASS awm 688 12.18/12.17 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit9 PASS rpk 630 11.21/11.20 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit10 PASS m249 806 14.15/14.13 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
Kit11 PASS m134 856 14.98/14.97 gap0 skin0 miss0 cleantrue off0 bodyOff0 empty0
```

</details>

## Dựng lại

Từ gốc nhánh có các gói Wally, bản đồ Base16B cục bộ và Studio, dùng PowerShell. Cần Python có NumPy, Pillow, SciPy và trimesh. Chạy theo thứ tự sau.

```powershell
rojo build base.project.json --output build/Base16B-16.04/Seed.rbxl
rojo build default.project.json --output build/Base16B-16.04/ExtractionGame.rbxl
lune run tools/base16/build
& ./tools/models/giap/cap3/Build.ps1 -All -Version QS8
python -B tools/models/giap/dong_bo/render.py
python -B tools/models/giap/dong_bo/verify.py
python -B tools/models/giap/dong_bo/gallery.py
```

Studio trên máy này đọc mesh từ `content/DesertR15/QS8` của phiên bản đã cài. Khi đổi phiên bản Studio cần tạo lại bản thử để đặt lại thư mục mesh. Nhật ký kiểm ở `build/giap-7-cap/`. Tệp thử không phải bản phát hành.

## Giới hạn

Chỉ Play Base trên máy tính. Chưa Play bản Raid, kiểm điện thoại thật, mọi tóc và đầu, trang phục nhiều lớp, balo, hồi sinh, nhiều người hoặc tất cả tổ hợp súng với giáp. Kiểm thêm khi ngẩng, nghiêng, kề báng vì đệm gáy, cổ, má và vai có thể chạm. Studio đã có cảnh báo mạng TexturePack 429 ở lần thử A5. Chưa chuyển danh mục 14 model đang dùng sang 24 biến thể ở game phát hành, chưa thay kho và dữ liệu icon trực tuyến, chưa tải lên Roblox, chưa mở PR hoặc chạy CI.

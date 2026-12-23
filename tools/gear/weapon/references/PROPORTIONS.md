# Tỷ lệ ngoại hình · Field Weapon R6

Mục tiêu là nhận đúng mẫu từ đường bao trước khi có màu. Đối chiếu biến thể, chiều dài và hình dáng riêng. Giữ phong cách bộ sưu tập ở cách chia mặt, vát cạnh, nét cọ và ánh sáng. Tránh làm ngắn báng, phình thân hoặc tăng cỡ mọi chi tiết chỉ để tạo cảm giác low-poly.

## Đọc hồ sơ

Chạy Python 3.9+ từ thư mục skill. [Công cụ](../scripts/proportions.py) chỉ đọc [dữ liệu](proportions.json), không cần Blender hay gói ngoài. Dùng mã mẫu hoặc tên gần đúng về cách viết, có thể bỏ khoảng trắng và dấu gạch. Tên biến thể ngoài danh sách cần đối chiếu riêng.

~~~powershell
python -X utf8 scripts/proportions.py --list
python -X utf8 scripts/proportions.py --model double-barrel --prompt
python -X utf8 scripts/proportions.py --model m4a1-closed --scale 1:1 --json
~~~

**Thứ tự ưu tiên.** Theo biến thể và hướng dẫn cụ thể của người dùng. Với mẫu đã duyệt, giữ số đo bản duyệt. Với mẫu mới, chọn đúng dòng dưới đây, xem nguồn chiều dài và ảnh nhìn ngang cùng cấu hình. Khi có khác biệt, giữ riêng từng cấu hình, không lấy trung bình hoặc ghép ảnh báng gập với chiều dài lúc mở. Nếu chưa thấy ảnh ngang đáng tin, nêu rõ phần nào mới là gợi ý tạo hình.

| Mã mẫu | Cấu hình và nguồn chiều dài toàn bộ | Dấu hiệu cần giữ và nguồn đối chiếu |
|---|---|---|
| `uzi` · `uzi-folded` | [Small Arms Survey, Uzi cỡ đầy đủ](https://www.smallarmssurvey.org/sites/default/files/SAS_weapons-sub-machine-guns-Uzi.pdf#page=1) 650 mm mở, 470 mm gập | Thân hộp có gân, gờ ngắm trên hai đầu, hộp tiếp đạn trong tay cầm. Báng mở có khoảng rỗng. Phân biệt với Mini, Micro và Pro. |
| `mp5` | [H&K, dòng MP5A2 FS](https://hk-usa.com/wp-content/uploads/HK-USA-Combo-Milt-LE-Civilian-Catalog-04102015sfs.pdf#page=22) dài 680, rộng 50, cao 260 mm | Báng đặc cố định, ốp thuôn, vòng ngắm nhỏ, hộp cong trước tay cầm. [Trang họ MP5](https://www.heckler-koch.com/en/Products/Military%20and%20Law%20Enforcement/Submachine%20guns/MP5) có cả MLI, K và SD. Tránh lấy báng của ảnh bìa MLI cho A2. |
| `m4a1` · `m4a1-closed` | [U.S. Army, M4A1 Carbine](https://cpeground.army.mil/Equipment/Equipment-Portfolio/PM-SL-Portfolio/M4A1-Carbine/) 33 in mở, 29,75 in thu | [PEO Soldier, tr. PDF 198](https://cpeground.army.mil/Portals/53/files/PEO%20Portfolio%20pages-2018.pdf#page=198). Đỉnh ngang, báng thu có khoảng âm, hộp cong nhẹ. Đổi độ dài báng, giữ phần trước ở cùng thước. |
| `mosin-nagant` | [Australian War Memorial, RELAWM40269](https://collection.awm.gov.au/C153687) M1891/30 PU, 1.230 mm | Hiện vật dùng đo chiều dài thiếu kính. Xem [REL/10150 có kính PU](https://collection.awm.gov.au/C238955). Gỗ liền kéo xa về trước, cổ cong nhẹ, kính nhỏ, thân thấp. Tránh dáng carbine M44. |
| `m249` | [U.S. Army, Standard M249](https://cpeground.army.mil/Equipment/Equipment-Portfolio/PM-SL-Portfolio/M249-Squad-Automatic-Weapon/) 40,75 in | [PEO Soldier, tr. PDF 244](https://cpeground.army.mil/Portals/53/files/PEO%20Portfolio%20pages-2018.pdf#page=244). Khối trung tâm dày, hộp dưới thân, tay xách, chân gập. Giữ dáng dài bản chuẩn. Tư thế chân, hộp và tay xách ảnh hưởng chiều cao. |
| `awm` | [British Army, L115A3](https://www.army.mod.uk/learn-and-explore/equipment/small-arms-and-support-weapons/l115a3-long-range-sniper-rifle/) 1.300 mm | [National Army Museum](https://collection.nam.ac.uk/detail.php?acc=2016-04-106--343) xác nhận tên AWM L115A3. Báng có lỗ, kính vừa, phần trước dài. Ảnh bảo tàng có thêm phụ kiện đầu nòng, chỉ dùng nhận diện. |
| `double-barrel` | [CZ-USA 2022, dòng 06401 Sharp-Tail](https://cz-usa.com/wp-content/uploads/2022/06/9996-CZ-2022-CatalogDIGITAL_6-15-22.pdf#page=49) 45,75 in | [CZ Sharp-Tail](https://www.czfirearms.com/en-us/products/shotguns/cz-sharp-tail). Hai nòng ngang cùng cao, hai miệng nhỏ, thân sáng gọn, đỉnh thấp, cổ báng cong, ốp ngắn. Tránh nòng xếp dọc và hai búa nhô lớn. |
| `single-barrel` | [Henry, H015-12](https://www.henryusa.com/wp-content/uploads/2021/04/Henry-H015-Shotgun-Series-User-Manual.pdf#page=6) 43,5 in | [H015, mô tả ngoại hình](https://www.henryusa.com/wp-content/uploads/2021/04/Henry-H015-Shotgun-Series-User-Manual.pdf#page=5). Một ống thẳng, đệm báng tối, cổ cong, ốp gỗ riêng, thân hẹp. Tránh ống phụ và ốp dài kiểu pump. |

Dùng số gốc trong `length`, đổi 1 in = 25,4 mm một lần. Hai shotgun là hai mẫu đại diện có báng đầy đủ, không phải kích thước chung cho cả nhóm. Một số liên kết CZ, H&K hoặc U.S. Army có thể chuyển trang theo vùng hoặc đổi đường dẫn. Nếu cần kiểm lại, tìm tiêu đề và dòng model trong bảng thông số của đúng ấn bản. Ghi lại đường dẫn, cấu hình và góc nhìn khi thay nguồn. Không gán tỷ lệ đo từ ảnh của biến thể khác.

## Ba loại số đo

- **Bản đã duyệt.** Đo bao đỉnh FBX trong hệ trục dự án sau khi áp biến đổi. Thứ tự X rộng, Y dài theo trục chính, Z cao. AK-47 V2.3 là 0,3273 × 3,5996 × 1,4165 stud, Glock 17 là 0,2489 × 1,3296 × 0,8081. Mã SHA-256 trong JSON xác định đúng hai tệp đã đo. Glock là mốc súng ngắn và cách xử lý kim loại. Giữ nguyên hai bản này.
- **Đổi thẳng 1:1.** Theo dự án, 1 stud = 280 mm. Dùng `--scale 1:1` khi cần quy đổi trực tiếp. Chiều dài danh nghĩa gồm cả báng theo trạng thái đã chọn. Chiều dài nòng ghi trong catalog có thể bao gồm phần bị thân che. Không dùng nó làm đoạn nòng lộ ra.
- **Bộ R6.** Với tám mẫu mới, mặc định đề xuất `Y = 3,5996 × chiều dài tham chiếu (mm) / 880`. Chọn [AK-47 báng cố định 880 mm](https://www.smallarmssurvey.org/sites/default/files/SAS-weapons-assault-rifles-Kalashnikov-AK-47.pdf#page=1) làm mẫu so tương đối. Hệ số đã tính cả phần phóng đại của AK. Không nhân hai lần. Đây là quyết định mỹ thuật cần duyệt. Khi có rig, kiểm tra tư thế riêng rồi chốt số đo. Giữ tỷ lệ trục dọc nếu cần thu phóng toàn vật.

## Từ nguồn tới concept

1. **Đúng ảnh.** Chọn hình ngang rõ cả hai đầu, nhìn vuông góc với mặt bên. Căn trục dài nằm ngang, loại nền, bóng, dây đeo và phần rời. Giữ nguyên trạng thái báng, hộp, kính và chân đỡ. Dùng ảnh thật để đọc đường bao, dùng render đã duyệt để đọc chất liệu. Chụp cả hai mặt khi có bất đối xứng. Không chép chữ, nhãn hiệu, họa tiết hay cơ cấu trong.
2. **Dựng mốc phẳng.** Chia chiều dài chiếu dọc thành ba khoảng kề nhau theo dòng `landmarks` của mẫu, từ sau tới trước, kể cả khi ảnh quay trái. Đo **độ dài từng đoạn** giữa các mốc, không nhập tọa độ tuyệt đối. Phần trước bao gồm ốp và nòng, không cộng lặp. Đo chiều cao vuông góc trục dài trên cùng ảnh. Đo rộng trên hình trên riêng. Ưu tiên `--ref-side` nếu đã đo được ảnh ngang đáng tin. Ghi mã ảnh hoặc URL cùng bốn giá trị trong ghi chú làm việc.
3. **Đặt tỷ lệ trước màu.** Khi chỉ có concept, dùng đường bao phẳng tạm trong vùng làm việc hoặc phác bằng mốc phần trăm. Nếu có cả mẫu hình học và mẫu màu, chỉ rõ vai trò từng ảnh trong prompt. Dùng `--prompt` làm gợi ý rồi áp đúng brief, góc nhìn và phụ kiện người dùng chọn. Các tỷ lệ là chỉ dẫn bố cục, không in lên ảnh. Giữ trục dài, cổ báng, bề dày và khoảng trống khi đổi sang góc 3/4. Nếu hai miệng chồng nhau, đổi góc máy trước khi đổi bề rộng.
4. **Duyệt.** So bóng đen ở 240 px với mẫu ngang. Chỉ ra tối thiểu dấu hiệu phân biệt mẫu gần nhất, ví dụ hộp của Uzi và MP5 hoặc số ống ở hai shotgun. Kiểm tra hướng và độ thẳng song song, tiếp giáp gỗ–thép, khoảng âm, nhịp dải sáng và mép ở 100%. Nếu sai dáng, sửa mảng lớn rồi mới chỉnh nét vẽ. Ảnh 3/4 chỉ đủ nhận xét bằng mắt. Không công bố đã đo hoặc thử R6 nếu chỉ có concept.

## Kiểm tỷ lệ bằng số đo

Ví dụ dưới đây dùng **dữ liệu giả lập** theo pixel để thử công cụ. Mỗi ảnh có thể có độ phân giải khác nhau. `--ref-side` là mẫu chuẩn ngang, `--side` là bản vẽ ngang cần kiểm. Cả hai theo thứ tự sau, thân, trước, cao. `--top` theo thứ tự dài, rộng.

~~~powershell
python -X utf8 scripts/proportions.py --model double-barrel --ref-side 340 78 582 148 --side 670 160 1170 300 --forearm 350 --tube 54 --top 800 48 --openings 2 --studs 4.75
python -X utf8 scripts/proportions.py --model single-barrel --projection three-quarter --openings 1
python -X utf8 scripts/proportions.py --model mp5 --bounds 0.23 2.78 1.06
~~~

- `zones`, `h`, `w`, `forearm`, `tube` là **gợi ý mỹ thuật theo % tổng dài**, không phải số đo hãng. `--ref-side` thay ba tỷ lệ dọc và tỷ lệ cao của riêng lượt đó. `--tube` đo bề dày ngoài của một ống ở đoạn thẳng trên hình bên. `--forearm` là chiều dài phần gỗ phía trước. Cả hai dùng cùng thước với `--side`. `--openings` đếm miệng nhìn rõ ở góc trước. Công cụ không tự đọc ảnh.
- Ngưỡng nhắc xem lại do dự án đề xuất là ±3 điểm phần trăm mỗi vùng, ±2 cho thân shotgun, 0 cho phần báng gập không nhô. Chiều cao theo ảnh đối chiếu có biên ±5% tương đối. Dài Y trong game có biên ±3% theo chế độ thước đã chọn. X, Z dự kiến tính từ Y và dải tỷ lệ. Khi người dùng chốt ngoại lệ, theo bản chốt của họ.
- Mã thoát 0 khi xem hồ sơ hoặc các mục được kiểm nằm trong khoảng, 1 khi có `REVIEW`, 2 khi sai đầu vào. Không suy rộng kết quả cho phần chưa đo. Công cụ không kiểm tra lưới hay xuất FBX.
- Khi có 3D, lấy bao đỉnh đã áp biến đổi ở đúng trục. Nhập `--bounds X Y Z` theo stud để kiểm rộng/dài, cao/dài và độ dài. Nếu lấy từ Blender, dùng độ chênh lớn nhất trừ nhỏ nhất của tọa độ đỉnh trong không gian thế giới trên từng trục rồi chia số mét cho 0,28. Dùng cùng cấu hình trước xuất và sau khi nhập lại. Đừng dùng kích thước hộp bao theo trục thế giới khi model đang xoay tạo dáng. `--studs` chỉ kiểm một chiều dài, dùng khi thiếu X và Z. So với AK-47 trong cùng một cảnh, cùng camera trực giao và cùng tỷ lệ khung. `preview.py` tự căn từng model vào 83% khung, nên không thể so kích thước tuyệt đối bằng hai PNG riêng. Kiểm lại sau nhập FBX, vị trí tay và điểm tựa trên R6 trước khi xác nhận. Không thay dung sai hay số mesh của AK-47.

## Khi thêm biến thể

Bổ sung hồ sơ vào `proportions.json` khi có yêu cầu. Ghi rõ số đo nguồn, đơn vị, trạng thái, URL, dấu hiệu phân biệt, mốc chia và phần suy luận. Mỗi bộ ba vùng cộng thành 100. Chạy `--list`, một phép đo đúng và một phép đo sai. Hồ sơ concept độc lập với registry Blender trong `design.py`.

# Ba lô chiến thuật 01–05 và 07–24

Hai bộ ảnh có cùng độ phân giải nhưng khác góc máy. Chọn [Vol.02, mẫu 10–24](VOL02.md) khi bảng có 5 cột. Bảng 3 cột của Vol.01 dùng phần dưới đây.

## Vol.01 — Đọc ảnh trước khi dựng

Bảng Tactical Backpack Collection 1344 × 756 có 3 hàng, mỗi hàng 3 mẫu riêng. Vol.01 dùng tám mẫu 01–05 và 07–09, giữ mã theo vị trí gốc. Các số đo dưới đây là khung bao gần đúng trên ảnh gốc, gồm cả dây thừa nhưng bỏ bóng, tên và tiêu đề. Khi thay ảnh, đo lại khung thân, độ nhô, khoảng hở quai và vị trí điểm neo cho từng mẫu trước khi sửa hình học.

| Mã và dung tích | Rộng × cao (px) | Dấu hiệu nhìn thấy và cách tách khối |
| --- | --- | --- |
| 01 Stingray 8 L | 108 × 144 | Túi nước ô-liu rất mỏng, vai xòe chữ Y, hai quai dài hở lưng. Huy hiệu tròn có đuôi dọc ở nửa trên, ngăn dưới phồng, đường kéo cong, hai đường may đứng và nhãn nhỏ. Ống trong chạy theo quai trái của ảnh, khớp xanh và đầu ngậm xiên. |
| 02 Sidewinder 12 L | 122 × 147 | Túi đeo chéo xanh rêu, đáy tròn gần ngang, đỉnh lệch phải. Cạnh trái dốc lớn, quai đơn bản rộng tạo khoảng âm tam giác. Hai khóa kéo chéo song song lệch cao độ, đai nâu cắt sang góc dưới phải, khóa trên và khóa chân. |
| 03 Sand Fox 20 L | 142 × 145 | Thân cát sáng bo vòm, tay xách, đôi con kéo ở nóc, miếng gai chữ nhật màu nâu. Ngăn ngoài nhô ở nửa dưới, ba hàng đai ngang chia ô. Hai đai nén bên hông, dây đuôi rủ xuống. |
| 04 Nomad 28 L | 145 × 153 | Bao vải kaki rêu mềm, đáy nâu dày. Nắp cong phủ miệng có hai đai dọc và khóa, hai dây rút giữa. Một túi trước rộng hai đai, hai túi hông nhỏ có nắp và một đai mỗi túi. |
| 05 Raptor 35 L | 124 × 154 | Thân thuôn, phần đế nở. Camo loang cát, nâu và rêu. Hai nhánh khóa từ vai hội tụ giữa mặt ở khoảng 1/3 chiều cao rồi đi thẳng xuống đáy. Hai dãy khe ngang, túi hông thấp mép xiên, đai nén ngang cao. |
| 07 Grizzly 65 L | 170 × 177 | Thân nâu đất hình chữ nhật, nắp vòm có nhãn trơn, hai đai dọc xanh sẫm ôm qua nắp và đáy. Hai túi hông cao nổi, khóa kéo chạy dọc, hai đai nén ngang, hàng đai trước và hông. Đáy và đai bụng dày. |
| 08 Mammoth 80 L | 162 × 190 | Thân cao, hẹp, nắp lớn có đường cong hõm giữa, họa tiết rừng mảng lớn xanh, nâu và đen. Túi ngoài có các hàng đai và cặp đai dọc. Cuộn đệm tròn nằm ngang phía dưới có hai dây siết, nhìn thấy xoắn ốc ở đầu trái. |
| 09 Behemoth 100 L | 182 × 189 | Khung ống tối uốn bo lộ trên đỉnh và dưới đáy, nắp hộp nổi riêng, camo điểm nhỏ xanh rêu. Hai túi hông ngắn, hai đai dọc qua nắp, khóa lớn, hàng đai trước. Cuộn đệm ở đáy có lõi xoắn và hai đai. |

Góc chụp thấy mặt ngoài và hông trái của ảnh, hơi nhìn từ trên. Hình mặt áp lưng, cấu trúc đệm, độ sâu, mặt bị che, vị trí chính xác từng mảng ngụy trang và kích thước tuyệt đối được ước lượng. Dung tích là tên biến thể trong ảnh. Không suy ra thể tích vật lý từ khung bao. Dùng màu, khoảng âm và điểm neo để đối chiếu hình chiếu, tránh kết luận độ khớp ba chiều theo phần trăm.

## Dựng lại và kiểm tra

Dùng [generate.py](scripts/generate.py) trong Blender 5.3. Từ thư mục chứa hướng dẫn này, chạy các lệnh dưới đây. Khi gọi bằng lệnh chung của Roblox Field, thêm backpack ngay sau dấu --.

~~~powershell
$b = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$g = (Resolve-Path './scripts/generate.py').Path
$out = Join-Path $env:TEMP ('field-balo-' + [guid]::NewGuid().ToString('N'))
& $b -b --factory-startup --python-exit-code 1 -P $g -- --out $out --model all
& $b -b --factory-startup --python-exit-code 1 -P $g -- --out $out --model all --verify-only
~~~

- Chọn mã 01–05 hoặc 07–24, tên như Sidewinder hoặc Titan, danh sách như 01,04,07,12 hoặc vol1 (8), vol2 (15), all (23). Đường dẫn xuất là thư mục cha. Dùng --draft để render thử 448 px. Bản chuẩn 1024 px. Dùng cùng cờ khi kiểm lại. Thêm --mesh-only để bỏ bước render và chỉ xuất BLEND, FBX cùng atlas cho kiểm thử hình học.
- Mặc định quai buông sát túi theo ảnh. Dùng --worn trong thư mục khác để mở khoảng vai và đai cho khung R15 Classic. Tùy chọn này cũng phải có khi kiểm lại bản đã mở quai.
- Ở chế độ chuẩn, mỗi thư mục dạng 05_Raptor_35L có backpack.blend, backpack.fbx, palette.png và preview.png. Cấu hình lưu ở thuộc tính Field backpack của cảnh Blender, gồm mã mẫu, tên, dung tích, góc máy, tư thế quai và seed vật liệu 2601–2605 và 2607–2624. Kiểm tra dữ liệu hiện có trước khi dùng lại. Để áp dụng thay đổi script, xuất sang thư mục mới.
- Lấy bản hoàn chỉnh vào D:\wd c sang d\Documents\Model Game\balo. Khi lưu trữ trên Git theo yêu cầu, dùng assets/models/Model Game/balo. Không thêm bản nháp và thư mục kiểm thử vào đó.

## Độ phồng và bản cũ

Mặc định 01–05 và 07–24 dùng recipe phiên bản 2. [volume.py](scripts/volume.py) thêm các hàng đỉnh theo hai trục và cho vải, nhãn, các hàng đai cùng cong theo từng ngăn. Xem [quy trình tạo độ phồng](../../FABRIC.md). Giữ giới hạn 4.000 tam giác cho từng bản. Nếu thay đổi quai hoặc số đoạn, tính lại chênh lệch số tam giác giữa hai tư thế và so tọa độ thân, túi ngoài, nắp của cả hai.

Dùng `--flat` khi dựng hoặc kiểm recipe phiên bản 1. Xuất vào thư mục trống. Để kiểm cả 23 mẫu phiên bản 2 sau khi xuất, chạy lệnh sau ở thư mục mô-đun.

~~~powershell
& $b -b --factory-startup --python-exit-code 1 -P ./scripts/review.py -- $out "$out-review" --model 01,02,03,04,05,07,08,09,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24 --skip-images
~~~

Với bản mở quai dùng `--model vol2 --worn --mesh-only` trong lệnh dựng và kiểm. Dùng đúng thư mục mở quai làm nguồn cho review.py với `--model vol2`. Đọc lại zero_uv, kích thước và tâm từ FBX.

## Chỉnh hình và vật liệu

- [light.py](scripts/light.py) cho 01–03, [patrol.py](scripts/patrol.py) cho 04–05 và [expedition.py](scripts/expedition.py) cho 07–09. Sửa đường bao chính trước khi dời đai và điểm tiếp xúc. Cặp túi hoặc quai không nhất thiết đối xứng với mẫu đeo chéo.
- [shape.py](scripts/shape.py) tạo các vỏ kín, đường may, khóa, ống và đai. Tọa độ đầu vào lần lượt là hướng phải trên ảnh, độ nhô khỏi lưng và chiều cao tính từ chân, đơn vị stud. Trục thứ nhất đổi dấu khi tạo mesh. [harness.py](scripts/harness.py) điều khiển quai, đệm và đai hông.
- [fabric.py](scripts/fabric.py) dựng atlas sRGB 1024² với các họa tiết riêng cho 05, 08, 09, 13, 16, 17, 19, 21 và 23. [catalog.py](scripts/catalog.py) đặt đèn, máy ảnh và nền. Thử góc khác trong vùng làm việc để kiểm hông và phần áp lưng. Dùng ảnh đã nhập lại FBX để duyệt.
- Bản Blender giữ chi tiết riêng trong LOW, camera và đèn thuộc Studio. Bản xuất có một mesh Backpack, UV, atlas nhúng và Empty BodyBackAttachment. Gốc ở (0, 0.5, 3.2) stud theo khung đứng của bộ giáp, lưng +Y, đỉnh +Z. Bộ xuất dùng 0,28 m/stud.
- Khi đưa vào Studio, căn với UpperTorso.BodyBackAttachment của rig thực. Nếu tạo Accessory, đặt Attachment trong Handle và kiểm offset sau nhập. Empty chỉ là mốc tham chiếu. Kiểm lại cổ, vai, nách, hông, giáp mặc kèm và tư thế ngồi theo [quy cách phụ kiện cứng của Roblox](https://create.roblox.com/docs/avatar/rigid-accessories/specifications). Kiểm trong Blender chưa chứng minh đạt duyệt Marketplace.

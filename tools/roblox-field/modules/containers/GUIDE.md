# Field · Hòm và vật chứa đồ L01–L15

## Đọc ảnh trước khi dựng

Một bảng 1344 × 756 px, năm cột và ba hàng. Đo khung bao gần đúng sau khi bỏ bóng và chữ. Dùng tỷ lệ ngang / cao để kiểm hình chiếu, không dùng khoảng cách giữa các ô làm thước thế giới. Nắp, tay cầm, bánh và chân đều tính vào đường bao. Mỗi mẫu chỉ có một góc nhìn từ trên, phía trước bên trái. Suy ra độ sâu, mặt sau, lòng, bản lề và kích thước game. Không đưa bệ, bóng và chú thích vào FBX.

| ID | Khung px | Dấu hiệu cần giữ khi dựng và kiểm |
|---|---|---|
| L01 Wooden Crate | 190 × 149 | Ván nâu nằm ngang, khung đậm, giằng chéo lên phải trên mặt trước và nắp, tám bọc góc thép, quai thừng võng ở hông. |
| L02 Supply Crate | 202 × 141 | Vỏ cát, nắp tròn vai, hai gân qua nắp nối hai khóa gập, đường gioăng ngang, lỗ tròn và tay xách chữ U tối. Hông có tay phụ. |
| L03 Military Crate | 198 × 146 | Lục rêu, hộp vuông cạnh, ô mặt lõm, hai đai khung, hai lẫy bạc mảnh, góc thép có đinh và quai hông bạc. |
| L04 Weapon Case | 233 × 115 | Hộp đen dài, nông, khe nắp gần giữa, bốn đai và khóa, quai chìm nằm giữa cặp trong, hông có rãnh. |
| L05 Ammo Box | 156 × 135 | Thùng tôn ô liu hẹp, nắp trùm nhô, quai trên rỗng, lẫy và vòng thép ở đầu trái. Hai dòng vàng AMMO và 5.56×45mm cho bản in. |
| L06 Medical Container | 189 × 139 | Vỏ ngà, hai dấu cộng đỏ trên nắp và hông trái, lẫy và tay xách đỏ, dây nẹp trắng. Chừa mặt trước cho khóa tròn. |
| L07 Equipment Case | 206 × 149 | Vỏ than chì bo dày, lẫy cam, đệm góc dưới cam nâu, quai trước và hông có bọc cam, gờ tối ôm nắp. |
| L08 Toolbox | 168 × 132 | Tôn đỏ gạch, nóc vát hai vai theo chiều dài, tay đen trên hai đế sáng, hai khóa bạc dọc và viền chân sẫm. |
| L09 Food Container | 156 × 157 | Thùng lạnh xanh thu đáy, mảng bậc ở chân, nắp kem có ô lõm, lẫy giữa, quai kem vươn khỏi nắp với ống nắm xanh. |
| L10 Travel Suitcase | 95 × 165 | Vali đứng xanh đen, bốn bánh, hai ống kéo hở, gân mặt dọc thành hai cặp, nhãn bạc, góc bọc và đường khóa chạy sát lưng. |
| L11 Duffel Bag | 192 × 147 | Túi cát mềm vồng, đáy và hông nâu, hai đai chạy vòng, hai quai vải gặp nhau ở đệm nắm, khóa kéo nóc và ngăn ngang trước. |
| L12 Metal Locker | 84 × 164 | Tủ đơn xanh xám, chân rời, bảng tên trên, hai cụm bốn lá gió, tay âm trái, bản lề bên phải. |
| L13 Safe | 146 × 156 | Két xám nặng gần lập phương, khe cửa đen, hai bản lề nổi bên phải, núm số đồng tâm có vạch, cần gạt trái, ổ tròn nhỏ và bốn chân thấp. |
| L14 Document Case | 146 × 140 | Cặp da nâu đứng, mỏng, đường chỉ quanh mặt, góc đồng, hai khóa trên và quai da ngắn dựng giữa. |
| L15 Dropped Cache | 180 × 134 | Túi xanh than rằn ri mảng lớn theo mẫu, thành nhăn, đáy ngang dày, hai dây ôm và khóa vuông, quai nóc ngắn, thẻ vàng nghiêng treo lệch tâm. |

Đối với L11 và L15, đọc [quy trình vải](../../FABRIC.md). Kiểm hai mặt cắt qua phần thân, theo dõi tiếp xúc của đai với vai cong và đáy, giữ khóa cứng. L06 là hộp cứng.

## Dựng và kiểm

Chạy từ thư mục skill bằng Python 3.10+ có Pillow, Blender 5.3 trong PATH hoặc biến BLENDER_BIN. Tên thư mục con theo dạng L01_Wooden_Crate. Chọn bằng số, ID, tên đầy đủ hoặc danh sách phân cách bằng dấu phẩy. Giữ thư mục đầu ra mới cho từng lần dựng để bảo toàn bản chỉnh tay.

~~~powershell
python -X utf8 scripts/generate.py containers --list
python -X utf8 scripts/generate.py containers --model L01,L11 --draft --out work/test
python -X utf8 scripts/generate.py containers --model L01,L11 --draft --out work/test --verify-only
python -X utf8 scripts/generate.py containers --model all --style print --out work/local
python -X utf8 scripts/generate.py containers --model all --style print --out work/local --verify-only
python -X utf8 scripts/generate.py containers --model 05 --out work/symbols
python -X utf8 scripts/generate.py containers --model 05 --out work/symbols --verify-only
~~~

Mỗi mẫu có container.blend, container.fbx, atlas.png và preview.png. Bản in của L05 dùng Arial Narrow Bold trên Windows. Các mẫu còn lại giống nhau giữa hai kiểu. Khi lưu lên kho, dùng ký hiệu cho L05 và tải các tệp nhị phân bằng Git LFS để kiểm. Ảnh thử 384 px, ảnh cuối 896 px, atlas 1024 px. Không gắn ảnh tham chiếu vào lưới.

- Mặt trước hướng −Y trong Blender. Gốc Empty ở sàn, tỷ lệ 0,28 m/stud. Đo hộp bao cả tay cầm và khóa sau khi nhập FBX. Chiều rộng trong catalog.py chỉ tính phần thân danh nghĩa.
- Body là thân. Lid của L01–L04 và L06–L09 xoay quanh X tại mép sau. L05 xoay quanh Y tại đầu phải. L09 có Bail xoay quanh X, gạt quai trước khi mở. Door của L12–L13 và Front của L10 xoay quanh Z bên phải. Front của L14 xoay quanh X ở đáy. Trục ghi theo Blender, kiểm lại sau khi đưa vào engine.
- L11 và L15 là túi tĩnh. Zipper tách riêng gồm đường khóa và đầu kéo. Không dùng phần này như một nắp cứng. Không có chuyển động vải, mã mở hòm hay bảng vật phẩm.
- Sửa tỷ lệ, góc máy và màu ở catalog.py. Sửa họa tiết ở paint.py, lưới ở cases.py, standing.py hoặc bags.py. Dùng forms.py để tạo thêm mặt cắt và gân. Giữ các vòng kín, tránh trùng hai đầu dây. Không đổi tên mesh mà quên cập nhật audit.py.
- Khi kiểm, audit.py mở BLEND và nhập FBX tách khỏi atlas ngoài. Đối chiếu texture nhúng, UV, mặt suy biến, cạnh hở, tự cắt trong từng khối, số tam giác, gốc, giới hạn hộp bao và mặt cắt túi. Những khối ghép như khóa, đinh và vỏ có thể lồng mép vào nhau. Kiểm góc tham chiếu, mặt sau và độ hở của nắp trước khi dùng. Báo riêng nếu chưa thử trong Studio.

# Field · Vật liệu chế tạo và đồ giá trị

Dùng Python 3.10 trở lên, Pillow, NumPy và Blender 5.3 trong PATH hoặc biến môi trường BLENDER_BIN. Chạy lệnh từ thư mục roblox-field bằng Python thường. Bộ dựng tự gọi Blender ở chế độ nền.

~~~powershell
python -X utf8 scripts/generate.py loot --list
python -X utf8 scripts/generate.py loot --model V01,M04 --out work/check
python -X utf8 scripts/generate.py loot --model V01,M04 --out work/check --verify-only
python -X utf8 scripts/generate.py loot --model all --style print --out work/collection
python -X utf8 scripts/generate.py loot --model all --style print --out work/collection --verify-only
python -X utf8 scripts/loot_index.py work/collection
~~~

`--out` là thư mục cha của `Valuables` và `Crafting Materials`. Dùng thư mục mới khi dựng. Lệnh dừng nếu đã có thư mục trùng mã. Để tra một nhóm, dùng `--model valuables` hoặc `--model crafting`. Bộ tạo mục lục cần đủ cả hai nhóm. Nó tạo README.md và index.html trong từng nhóm.

Bản mặc định `symbols` dùng ký hiệu cho thư viện trong kho. Bản `print` thêm số ở mặt đồng hồ V01, dấu hàm lượng V05 và mệnh giá minh họa V15. Dùng Times New Roman, Arial Bold trên Windows và cùng phiên bản Pillow, NumPy khi đối chiếu từng pixel. Hai chế độ dùng chung vật liệu M01–M18. Ảnh mặc định 896 × 896. Dùng `--size 320` hoặc `--size 512` để thử nhanh rồi kiểm với cùng tham số.

## Nhận diện trước khi dựng

Đọc từng hàng từ trái qua phải. Ảnh thứ nhất gồm 5 cột, ảnh thứ hai 6 cột. Cột pixel là chiều rộng và chiều cao khung bao phần tối của vật phẩm trong ảnh 1344 × 756, ước lượng sau khi bỏ tiêu đề, nhãn ô và bóng mờ. Hướng máy ảnh gồm góc phương vị tính từ −Y về +X và góc nâng. Mỗi ô có tỷ lệ riêng. Mặt khuất, chiều sâu, vị trí cầm và kích thước thế giới là ước lượng. Bó tiền dùng họa tiết giả tưởng. Các chi tiết nhỏ hoặc khuất được giản lược.

| Mã | Mẫu | Pixel | Góc (°) | Cạnh dài (stud) | Hình khối và bề mặt |
|---|---|---|---|---|---|
| V01 | Đồng hồ cổ | 128 × 153 | 29, 26 | 0.38 | Dây da nâu vòng đứng, lót da sáng đục lỗ, đỉa và chỉ vàng. Vỏ bạc, mặt ngà, giây phụ ở vị trí 6 giờ và núm bên phải. |
| V02 | Đồng hồ vàng | 130 × 151 | 31, 25 | 0.39 | Vòng mắt kim loại vàng ba hàng, khe tối giữa mắt. Mặt than chì, cọc và kim vàng, viền tròn hai tầng. |
| V03 | Nhẫn vàng | 115 × 129 | -41, 30 | 0.15 | Nhẫn trơn đặt đứng, lỗ xuyên rộng, lưng cong lồi, lòng sẫm, hai mép bắt sáng, không đính đá. |
| V04 | Dây chuyền vàng | 170 × 144 | 35, 42 | 0.95 | Dây khép thành giọt nước nằm chéo. Mắt bầu dục luân phiên, khoen nhỏ nối mặt dây hình lá có gờ và hạt vàng. |
| V05 | Vàng thỏi | 179 × 136 | 37, 35 | 0.58 | Khối thang thu về mặt trên, chân rộng, gờ vát sáng. Dấu hàm lượng gần đầu xa, vệt phản quang chéo. |
| V06 | Máy ảnh số | 162 × 140 | 30, 22 | 0.61 | Thân đen, ốp trên xám bạc và gù ngắm nhô. Báng trái, núm răng, nút chụp và ống kính nhiều vành có ánh xanh. |
| V07 | Điện thoại | 193 × 130 | 36, 33 | 0.56 | Máy mỏng bo góc, viền graphite, kính tối vát sáng, ba mắt và đèn ở góc xa trái. Cạnh gần có cổng sạc và lỗ loa. |
| V08 | Máy tính bảng | 219 × 134 | 40, 34 | 0.91 | Tỷ lệ rộng hơn điện thoại. Mép bạc lớn, màn hình sẫm phản sáng chéo, camera giữa cạnh xa và phím tròn ở cạnh gần. |
| V09 | Máy tính xách tay | 190 × 156 | 31, 26 | 1.25 | Nắp mở quá vuông, màn tối có camera. Vỏ bạc, hai bản lề, sáu hàng phím rời, bàn rê chuột và khe nối bên phải. |
| V10 | Ổ cứng | 186 × 126 | 40, 33 | 0.55 | Đế nhựa đen có cổng lõm và chân tiếp xúc, nắp thép dập theo đa giác, vít quanh viền, nhãn trắng có mã vạch. |
| V11 | USB | 156 × 112 | 40, 34 | 0.27 | Đầu kim loại nhô với hai cửa đen và miệng cắm. Vỏ đỏ rượu bo vai, rãnh trượt bạc chữ U và khoen sau. |
| V12 | Tượng cổ | 90 × 161 | 29, 19 | 1.08 | Tượng đồng xanh ngồi xếp bằng trên bệ chữ nhật hai cấp. Tóc búi, tai dài, mắt khép, áo vắt vai, một tay hạ xuống gối. |
| V13 | Bình cổ | 100 × 153 | 24, 19 | 1.21 | Bình sứ men ngà miệng loe rỗng, cổ thắt, vai nở và đế vòng. Họa tiết lam gồm lá cổ, dây cuốn, hoa lớn và cánh sen quanh chân. |
| V14 | Đá quý | 137 × 119 | 27, 22 | 0.25 | Đá màu lục cắt nhiều mặt tam giác, bàn nhỏ, vành rộng ngang, chóp dưới nhọn. Đổi sắc từng mặt từ xanh thẫm sang bạc hà. |
| V15 | Bó tiền | 183 × 144 | 40, 34 | 0.59 | Xấp giấy xanh khaki nhiều mép lệch, hình trang trí in chìm và khung kép. Đai giấy kem có hai viền vàng ôm ngang tâm. |
| M01 | Sắt vụn | 172 × 126 | 36, 44 | 0.94 | Chồng mảnh thép cắt xéo và gập mép, bề rộng khác nhau, vết gỉ cam theo mảng. Vài mẩu vụn văng ở trước. |
| M02 | Thép tấm | 168 × 133 | 40, 36 | 0.98 | Ba tấm thép xám xanh có độ dày, xếp hơi lệch, bốn lỗ góc, cạnh vát sáng và vệt mài trên mặt. |
| M03 | Bó nhôm | 162 × 133 | 45, 29 | 0.94 | Hai thanh vuông ở dưới và một thanh ở trên giữa, đầu bạc vát cạnh. Hai đai xám sẫm quấn đủ vòng. |
| M04 | Dây đồng | 166 × 131 | 29, 42 | 0.72 | Chùm dây trần đỏ đồng gập hai thùy dài, nhiều vòng lồng lệch nhau, quấn chặt ở eo và thừa đầu dây ở hai bên. |
| M05 | Cuộn dây điện | 155 × 127 | 0, 39 | 0.91 | Nhiều tầng cáp đen xen đỏ có lõi trống. Bốn dây siết, hai nhánh tách đỏ xanh lộ đồng ở hai góc trước. |
| M06 | Linh kiện điện tử | 166 × 129 | 39, 37 | 0.66 | Đế mạch nhỏ màu xám, tụ trụ xanh đứng và nằm, thạch anh bạc, IC, cọc xanh. IC chân lược, tụ và điện trở rời ở phía trước. |
| M07 | Bo mạch | 180 × 124 | 44, 42 | 0.69 | PCB xanh, bốn lỗ mạ, chân vàng chia nhóm trên mép khuyết. Vệt mạch gãy góc từ chip vuông nhiều chân đến các IC phụ. |
| M08 | Pin rời | 135 × 137 | 29, 26 | 0.39 | Bốn pin đứng thành cụm, một pin nằm chéo lộ cực dương. Thân đen, đai vàng có dấu cộng, đầu bạc lõm và nút tròn. |
| M09 | Ắc quy | 144 × 144 | 51, 30 | 1.1 | Thân hộp than chì có chân và gờ nắp, hai cực đỏ xám. Quai xếp chìm hình chữ U, nhãn sáng có vạch đỏ. |
| M10 | Bánh răng | 150 × 130 | 26, 49 | 0.56 | Bánh răng thép dày, răng thẳng bản rộng, mặt giữa hạ bậc và may-ơ nổi. Lỗ trục xuyên có rãnh then chữ nhật. |
| M11 | Vòng bi | 137 × 122 | 36, 51 | 0.43 | Hai vòng thép đồng tâm vát sáng, rãnh đen hở có dãy bi bạc đều nhau. Lỗ giữa xuyên suốt. |
| M12 | Bu lông và đai ốc | 159 × 125 | 11, 39 | 0.51 | Hai bu lông bắt chéo có ren và đầu sáu cạnh, hai đai ốc rời có lỗ ren cùng một vòng đệm mỏng phía trước. |
| M13 | Cao su | 166 × 132 | 40, 31 | 0.86 | Hai dải cao su than chì gập dẹt nhiều lớp, đầu hồi uốn chữ U và mép trong sẫm. Một đai nhỏ ôm cả chồng. |
| M14 | Vải | 167 × 132 | 37, 30 | 0.87 | Hai tấm vải gấp màu cát và ô liu, lớp giữa phồng, đầu cuộn lộ nếp. Lớp trên lật góc màu kem có đường may. |
| M15 | Da thuộc | 168 × 137 | 40, 27 | 0.83 | Tấm da nâu cuộn xoắn, mép trên xé lượn và đuôi phẳng xòe. Dây da mảnh buộc hai vòng ở giữa. |
| M16 | Băng keo bạc | 145 × 132 | 30, 35 | 0.46 | Cuộn bạc thành dày, lõi bìa nâu xuyên, mặt trên nhiều vòng mảnh. Đầu băng dính bong phía trước, cong xuống và rách răng cưa. |
| M17 | Chai dầu | 79 × 149 | -42, 23 | 0.84 | Chai nhựa xanh navy, hai hông có rãnh, vai vát lệch về vòi. Nắp vàng có khía, nhãn xám đậm với sọc và ô vàng. |
| M18 | Bộ dụng cụ sửa chữa | 196 × 136 | 23, 53 | 1.24 | Túi vải ô liu trải mở viền may nổi và tai hai bên. Một cờ lê vòng miệng, tua vít và hai kìm có đai vải giữ cán. |

## Tạo biến thể và kiểm

Giữ mã, thông số, trật tự và góc trong [danh mục](../scripts/loot_catalog.py). Chỉnh hình tại [đồ giá trị](../scripts/loot_valuables.py) hoặc [vật liệu](../scripts/loot_materials.py). Dùng [lưới](../scripts/loot_mesh.py) cho khối kín, đường dây, dải và mặt xoay. M14 và M18 có tiết diện biến thiên, đối chiếu [quy trình vải](../FABRIC.md). Tách lớp sơn trong [bộ vẽ](../scripts/loot_paint.py) và [bảng màu](../scripts/loot_colors.py). Mỗi mẫu dùng một atlas 1024 × 1024. UV chi tiết dùng phần hình lớn, các mặt phẳng cùng màu có thể dùng chung ô. Mở rộng phần xử lý tỷ lệ trong [bộ xuất](../scripts/loot_blender.py) nếu cần.

Mỗi ID có BLEND chỉnh sửa được, FBX trục −Z/Y, ảnh PNG từ FBX nhập lại, palette.png và model.json. Tỷ lệ 0,28 m/stud. Gốc đặt ở tâm đáy hộp bao. RightGripAttachment là mốc tham khảo cho vật phẩm tĩnh. Khi thêm tương tác, kiểm mốc cầm trên rig cụ thể trong Studio.

Bước kiểm mở lại BLEND và nhập riêng FBX khi không có texture bên cạnh. Đối chiếu lưới kín, hướng cạnh, tam giác, giới hạn UV, ảnh nhúng, mốc cầm và hộp bao. Xem thêm ảnh thực tế để nhận biết lỗi giao nhau hoặc chi tiết tách rời. Số tam giác tính cả các phần rời của một vật phẩm. Chạy lại một mã cũ và mới trước khi cài. Chỉ chép thư mục đã kiểm vào thư viện.

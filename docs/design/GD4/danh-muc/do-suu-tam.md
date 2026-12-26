# Danh mục đồ sưu tầm (GĐ4, nhóm 1)

> **Bản chép ngày 26/12/2026** từ tài liệu gốc https://claude.ai/artifact/9GTiZnvHEkPmucAEcEk58d (chỉ mở được bằng tài khoản của Tuán). Đọc ở đây là đủ, không cần mở bản gốc. Không sửa luật trong tệp này: quyết định mới ghi vào `docs/design/quyet-dinh-moi.md`. Tỷ lệ hòm H5 đến H7 là đề xuất, **Tuán chưa duyệt**. Bảng phân nhóm ở đầu tệp viết trước khi bỏ đèn (D-117) và bỏ chỗ gắn dưới nòng (D-126).

24 thg 12, 2026

Bản 3, 200 món, theo danh sách bạn gửi ngày 24/12. Mã đã đổi so với bản 2. Muốn bỏ hay sửa món nào thì ghi mã, ví dụ “bỏ GD2, MN8 lên bậc 5”.

## Khung phân loại của mọi item

Mọi item trong game nằm ở một trong bảy nhóm. Tài liệu này làm hai nhóm: đồ sưu tầm và đồ chung.

| Nhóm | Gồm | Thiết kế ở |
| --- | --- | --- |
| Đồ sưu tầm | Điện tử, y tế, dụng cụ, gia dụng, mỹ nghệ, tình báo, nhiên liệu | Tài liệu này |
| Đồ chung | Vật liệu, đồ từ quái, tiền, đồ đặc biệt (bản vẽ súng, sách kinh nghiệm, đồ nhiệm vụ) | Tài liệu này |
| Vật phẩm tiêu thụ | Đồ hồi máu và chữa trạng thái xấu, đồ ăn, nước uống | Nhóm 2 |
| Trang bị | Mũ, giáp, túi đeo ngực, balo; thêm đèn và đồ sửa giáp | Nhóm 3 |
| Vũ khí | Các nhóm súng, dao | Nhóm 4 |
| Phụ kiện | Băng đạn, ống ngắm, ốp nòng, nòng súng, miệng nòng, báng súng, tay cầm trước, tay cầm sau, chức năng (đèn, laser) | Nhóm 4 |
| Đạn | Mỗi nhóm súng một loại đạn, đủ các cấp (D-020) | Nhóm 4 |

## Luật của nhóm

**Đã chốt với Tuán ngày 24/12:**

- Đồ sưu tầm bán được, tháo được, và vài món được nhiệm vụ hoặc nâng cấp bàn đòi đích danh. Tuán tự chọn các món đó khi thiết kế tới phần ấy.
- Đồ sưu tầm có bảy loại, cộng lại 14 món cấp 7. Gia dụng có một món, mỹ nghệ có ba, các loại khác hai.
- Hòm theo cách kế thừa: mỗi cấp hòm có một hòm mẫu dùng chung cả game. Hòm mẫu ra đồ chung (vật liệu, tiền, đồ đặc biệt); đồ sưu tầm ra theo tag của bảy loại.
- Hòm cấp nào cũng ra được mọi bậc, bậc cao thì tỷ lệ thấp. Cấp 7 cực hiếm; mức độ càng khó tỷ lệ càng cao.
- Chỉ súng cần bản vẽ. Phụ kiện không cần bản vẽ.
- Đồ sưu tầm chỉ hiện là icon trong ô. Riêng món cấp 7 có model thật và động tác inspect để khoe.
- Inspect được trong trận và ở căn cứ, người đứng gần nhìn thấy, trong lúc đó không bắn được.
- Mọi icon trong game chung một phong cách, duyệt kỹ phong cách trước rồi mới làm hàng loạt.

**Claude đề xuất thêm, duyệt như một dòng của danh mục:**

| Mã | Đề xuất |
| --- | --- |
| L1 | Đồ y tế trong nhóm sưu tầm không dùng để hồi máu, chỉ bán, tháo hoặc giữ. Đồ hồi máu thật nằm ở vật phẩm tiêu thụ. |
| L2 | Dụng cụ trong nhóm sưu tầm khác vật liệu: dụng cụ chiếm một ô và để bán hoặc tháo, vật liệu xếp chồng được và để chế đồ. |
| L3 | Đồ mỹ nghệ không tháo được, chỉ bán hoặc giữ. Các loại khác tháo được, trừ món ghi “Không tháo”. |
| L4 | Đang inspect vẫn đi bộ được. Chạy nhanh, lăn, đổi vũ khí hoặc trúng đạn thì động tác dừng, món vẫn còn nguyên. |
| L5 | Món nặng là một lựa chọn: thỏi vàng, pin xe điện đáng tiền nhưng làm balo nặng hẳn. |

## Đồ sưu tầm: 200 món, 7 loại

Mỗi món chiếm một ô và không xếp chồng. Bậc cho biết món đáng giá và hiếm cỡ nào; cân nặng là thông số tạm. Giá để lượt kinh tế. Món nào dành cho nhiệm vụ và nâng cấp bàn thì Tuán tự chọn khi tới lượt hai phần đó. “Có sẵn” là món đang có trong game, giữ nguyên mã, chỉ đổi bậc.

Đồ bậc thấp nhiều món, bậc cao ít món, vì đồ bậc thấp và trung ra nhiều ở map dễ:

| Loại | Bậc 1 | Bậc 2 | Bậc 3 | Bậc 4 | Bậc 5 | Bậc 6 | Bậc 7 | Tổng |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Điện tử (ĐT) | 7 | 7 | 6 | 4 | 3 | 2 | 2 | 31 |
| Y tế (YT) | 7 | 6 | 5 | 4 | 2 | 2 | 2 | 28 |
| Dụng cụ (DC) | 8 | 7 | 6 | 4 | 2 | 2 | 2 | 31 |
| Gia dụng (GD) | 9 | 8 | 6 | 3 | 1 | 1 | 1 | 29 |
| Mỹ nghệ (MN) | 5 | 5 | 5 | 5 | 4 | 3 | 3 | 30 |
| Tình báo (TB) | 7 | 5 | 4 | 3 | 2 | 2 | 2 | 25 |
| Nhiên liệu (NL) | 7 | 6 | 4 | 3 | 2 | 2 | 2 | 26 |
| **Cả game** | **50** | **44** | **36** | **26** | **16** | **14** | **14** | **200** |

### Đồ điện tử (ĐT): 31 món

| Mã | Tên | Tên tiếng Anh | Bậc | Nặng (kg) | Tháo ra | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- |
| ĐT1 | USB | USB drive | 1 | 0,1 | Nhựa | Có sẵn |
| ĐT2 | Linh kiện | Parts | 1 | 0,5 | Bu lông, dây đồng | Có sẵn |
| ĐT9 | Dây sạc | Charging cable | 1 | 0,1 | Dây đồng | Mới |
| ĐT10 | Chuột máy tính | Computer mouse | 1 | 0,1 | Nhựa | Mới |
| ĐT11 | Dây mạng LAN | Network cable | 1 | 0,2 | Dây đồng, nhựa | Mới |
| ĐT12 | Bóng đèn LED | LED bulb | 1 | 0,1 | Nhựa, dây đồng | Mới |
| ĐT13 | Điều khiển từ xa | Remote control | 1 | 0,2 | Nhựa, pin | Mới |
| ĐT3 | Ổ cứng | Hard drive | 2 | 0,6 | Bo mạch | Có sẵn |
| ĐT4 | Tai nghe | Headphones | 2 | 0,3 | Nhựa, dây đồng | Mới |
| ĐT14 | Bàn phím | Keyboard | 2 | 0,8 | Nhựa, dây đồng | Mới |
| ĐT15 | Bộ phát Wi-Fi | Wi-Fi router | 2 | 0,4 | Bo mạch, nhựa | Mới |
| ĐT16 | Thẻ nhớ | Memory card | 2 | 0,1 | Nhựa | Mới |
| ĐT17 | Ổ đĩa DVD | DVD drive | 2 | 0,5 | Bo mạch, sắt vụn | Mới |
| ĐT18 | Radio cầm tay | Portable radio | 2 | 0,7 | Dây đồng, pin | Mới |
| ĐT5 | Điện thoại | Smartphone | 3 | 0,2 | Pin, bo mạch | Có sẵn |
| ĐT6 | Máy ảnh | Camera | 3 | 0,8 | Kính quang học | Có sẵn |
| ĐT19 | Đồng hồ thông minh | Smartwatch | 3 | 0,1 | Pin, bo mạch | Mới |
| ĐT20 | Loa di động | Portable speaker | 3 | 0,8 | Pin, dây đồng | Mới |
| ĐT21 | Tay cầm chơi game | Game controller | 3 | 0,3 | Nhựa, bo mạch | Mới |
| ĐT22 | Màn hình LCD nhỏ | Compact LCD screen | 3 | 0,9 | Kính quang học, bo mạch | Mới |
| ĐT7 | Máy tính bảng | Tablet | 4 | 0,6 | Pin, bo mạch | Có sẵn |
| ĐT8 | Laptop | Laptop | 4 | 2,0 | Pin, bo mạch, dây đồng | Có sẵn |
| ĐT23 | Ổ SSD tốc độ cao | High-speed SSD | 4 | 0,2 | Bo mạch | Mới |
| ĐT24 | Ống kính máy ảnh | Camera lens | 4 | 0,9 | Kính quang học | Mới |
| ĐT25 | Card đồ họa | Graphics card | 5 | 1,0 | Bo mạch, dây đồng | Mới |
| ĐT26 | Vi xử lý máy tính | CPU | 5 | 0,2 | Bo mạch, hợp kim nhẹ | Mới |
| ĐT27 | Flycam trinh sát | Recon drone | 5 | 1,2 | Pin, kính quang học | Mới |
| ĐT28 | Máy chủ phiến | Blade server | 6 | 3,5 | Bo mạch, hợp kim nhẹ | Mới, nặng |
| ĐT29 | Camera ảnh nhiệt quân sự | Thermal imager | 6 | 1,0 | Kính quang học, hợp kim nhẹ | Mới |
| **ĐT30** | **Lõi lưu trữ lượng tử** | **Quantum storage** | **7** | **0,6** | **Không tháo** | **Mới, inspect** |
| **ĐT31** | **Khối siêu tính toán** | **Supercomputing unit** | **7** | **2,5** | **Không tháo** | **Mới, nặng, inspect** |

### Vật phẩm y tế (YT): 28 món

| Mã | Tên | Tên tiếng Anh | Bậc | Nặng (kg) | Tháo ra | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- |
| YT1 | Găng tay y tế | Surgical gloves | 1 | 0,1 | Cao su | Mới |
| YT2 | Hộp khẩu trang | Box of masks | 1 | 0,2 | Vải | Mới |
| YT3 | Ống nghiệm mẫu | Sample test tube | 1 | 0,1 | Không tháo | Mới |
| YT4 | Kéo phẫu thuật | Surgical scissors | 1 | 0,1 | Sắt vụn | Mới |
| YT5 | Bông y tế | Cotton balls | 1 | 0,1 | Vải | Mới |
| YT6 | Que thử nhanh | Test strips | 1 | 0,1 | Không tháo | Mới |
| YT7 | Chai nước muối sinh lý | Saline solution | 1 | 0,5 | Không tháo | Mới |
| YT8 | Nhiệt kế y tế | Medical thermometer | 2 | 0,1 | Nhựa | Mới |
| YT9 | Kẹp phẫu thuật | Surgical forceps | 2 | 0,1 | Sắt vụn | Mới |
| YT10 | Bộ dây truyền dịch | Infusion set | 2 | 0,3 | Nhựa, cao su | Mới |
| YT11 | Ống nghe | Stethoscope | 2 | 0,3 | Cao su | Mới |
| YT12 | Nẹp cổ y tế | Neck brace | 2 | 0,4 | Vải, nhựa | Mới |
| YT13 | Đèn soi khám | Exam penlight | 2 | 0,1 | Pin, nhựa | Mới |
| YT14 | Cồn y tế | Medical alcohol | 3 | 0,5 | Dung dịch sát trùng | Mới |
| YT15 | Máy đo huyết áp | Blood pressure meter | 3 | 0,6 | Cao su, pin | Mới |
| YT16 | Bộ dụng cụ phẫu thuật | Surgical tool kit | 3 | 0,8 | Thép tấm, dung dịch sát trùng | Mới |
| YT17 | Máy đo đường huyết | Glucose meter | 3 | 0,2 | Pin, nhựa | Mới |
| YT18 | Máy xông mũi họng | Nebulizer | 3 | 1,2 | Nhựa, dây đồng | Mới |
| YT19 | Máy đo nồng độ oxy | Oximeter | 4 | 0,2 | Bo mạch, pin | Mới |
| YT20 | Kính hiển vi | Microscope | 4 | 3,0 | Kính quang học | Mới, nặng |
| YT21 | Máy ly tâm | Centrifuge | 4 | 3,5 | Vòng bi, dây đồng | Mới, nặng |
| YT22 | Bộ băng gạc vô trùng | Sterile dressing pack | 4 | 0,4 | Vải, dung dịch sát trùng | Mới |
| YT23 | Máy siêu âm cầm tay | Handheld ultrasound | 5 | 0,8 | Bo mạch, pin | Mới |
| YT24 | Ống mẫu sinh học lạnh | Cryo bio-sample | 5 | 1,0 | Hoạt chất y tế | Mới |
| YT25 | Hộp vắc-xin lạnh | Vaccine cooler | 6 | 2,0 | Hoạt chất y tế | Mới |
| YT26 | Máy sốc tim tự động | AED defibrillator | 6 | 3,0 | Pin, bo mạch | Mới, nặng |
| **YT27** | **Máy thở hồi sức di động** | **Medical ventilator** | **7** | **3,5** | **Không tháo** | **Mới, nặng, inspect** |
| **YT28** | **Tim nhân tạo sinh học** | **Artificial heart** | **7** | **0,6** | **Không tháo** | **Mới, inspect** |

### Dụng cụ (DC): 31 món

| Mã | Tên | Tên tiếng Anh | Bậc | Nặng (kg) | Tháo ra | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- |
| DC1 | Búa nhổ đinh | Claw hammer | 1 | 0,8 | Sắt vụn, gỗ | Mới |
| DC2 | Cuộn dây điện | Wire coil | 1 | 1,0 | Dây đồng | Đã có model |
| DC3 | Hộp đinh | Box of nails | 1 | 0,5 | Sắt vụn | Mới |
| DC5 | Tua vít | Screwdriver | 1 | 0,2 | Sắt vụn | Mới |
| DC6 | Cọ sơn | Paint brush | 1 | 0,1 | Gỗ | Mới |
| DC7 | Găng bảo hộ | Work gloves | 1 | 0,2 | Vải, cao su | Mới |
| DC8 | Khóa móc | Padlock | 1 | 0,3 | Sắt vụn | Mới |
| DC9 | Thước cuộn | Tape measure | 1 | 0,3 | Nhựa, lò xo | Mới |
| DC4 | Bộ đồ nghề | Tool kit | 2 | 2,0 | Sắt vụn, bu lông | Đã có model |
| DC10 | Kìm mũi nhọn | Needle-nose pliers | 2 | 0,4 | Sắt vụn, cao su | Mới |
| DC11 | Cưa tay | Handsaw | 2 | 0,7 | Sắt vụn, gỗ | Mới |
| DC12 | Mỏ lết | Adjustable wrench | 2 | 0,6 | Sắt vụn | Mới |
| DC13 | Kính bảo hộ | Safety goggles | 2 | 0,1 | Nhựa | Mới |
| DC14 | Keo dán đa năng | Super glue | 2 | 0,1 | Nhựa | Mới |
| DC15 | Bình sơn xịt | Spray paint | 2 | 0,4 | Sắt vụn | Mới |
| DC16 | Máy khoan pin | Cordless drill | 3 | 1,5 | Pin, bánh răng | Mới |
| DC17 | Máy mài góc | Angle grinder | 3 | 1,8 | Bánh răng, dây đồng | Mới |
| DC18 | Đồng hồ đo điện | Multimeter | 3 | 0,4 | Bo mạch, dây đồng | Mới |
| DC19 | Thước cặp điện tử | Digital caliper | 3 | 0,3 | Thép tấm, pin | Mới |
| DC20 | Mỏ hàn thiếc | Soldering iron | 3 | 0,3 | Dây đồng, nhựa | Mới |
| DC21 | Mặt nạ hàn | Welding mask | 3 | 0,6 | Nhựa, sắt vụn | Mới |
| DC22 | Đèn khò gas | Gas torch | 4 | 0,8 | Thép tấm, dây đồng | Mới |
| DC23 | Máy cân bằng laser | Laser level | 4 | 0,9 | Kính quang học, pin | Mới |
| DC24 | Kích thủy lực | Hydraulic jack | 4 | 4,0 | Thép tấm, dầu máy | Mới, nặng |
| DC25 | Máy dò kim loại | Metal detector | 4 | 1,6 | Bo mạch, dây đồng | Mới |
| DC26 | Mũi khoan kim cương | Diamond drill bit | 5 | 0,5 | Hợp kim nhẹ | Mới |
| DC27 | Máy cắt plasma | Plasma cutter | 5 | 4,0 | Bo mạch, thép tấm | Mới, nặng |
| DC28 | Khuôn đúc hợp kim chính xác | Precision mold | 6 | 3,0 | Hợp kim đặc chủng | Mới, nặng |
| DC29 | Tấm sợi carbon gia cường | Reinforced carbon fiberboard | 6 | 2,5 | Sợi carbon | Mới, nặng |
| **DC30** | **Cánh tay máy chính xác** | **Robotic arm** | **7** | **4,0** | **Không tháo** | **Mới, nặng, inspect** |
| **DC31** | **Máy cắt laser công nghiệp** | **Industrial laser cutter** | **7** | **2,8** | **Không tháo** | **Mới, nặng, inspect** |

### Đồ gia dụng (GD): 29 món

| Mã | Tên | Tên tiếng Anh | Bậc | Nặng (kg) | Tháo ra | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- |
| GD1 | Cốc sứ | Ceramic mug | 1 | 0,3 | Không tháo | Mới |
| GD2 | Bật lửa thường | Lighter | 1 | 0,1 | Sắt vụn | Mới |
| GD3 | Kem đánh răng | Toothpaste | 1 | 0,1 | Nhựa | Mới |
| GD4 | Khung ảnh | Photo frame | 1 | 0,3 | Gỗ | Mới |
| GD5 | Ô gấp | Folding umbrella | 1 | 0,4 | Vải | Mới |
| GD6 | Cục xà phòng | Soap bar | 1 | 0,2 | Không tháo | Mới |
| GD7 | Đồng hồ báo thức | Alarm clock | 1 | 0,3 | Sắt vụn, nhựa | Mới |
| GD8 | Cuộn len | Ball of yarn | 1 | 0,1 | Vải | Mới |
| GD9 | Chùm chìa khóa | Key ring | 1 | 0,1 | Sắt vụn | Mới |
| GD10 | Ấm đun nước | Kettle | 2 | 1,0 | Sắt vụn | Mới |
| GD11 | Chảo gang | Cast iron pan | 2 | 1,8 | Sắt vụn | Mới |
| GD12 | Máy sấy tóc | Hair dryer | 2 | 0,6 | Nhựa, dây đồng | Mới |
| GD13 | Quạt máy nhỏ | Small fan | 2 | 1,5 | Nhựa, dây đồng | Mới |
| GD14 | Chai dầu gội | Shampoo bottle | 2 | 0,4 | Nhựa | Mới |
| GD15 | Gấu bông | Teddy bear | 2 | 0,3 | Vải | Mới |
| GD16 | Kính râm thường | Sunglasses | 2 | 0,1 | Nhựa | Mới |
| GD17 | Bộ hũ gia vị | Seasoning set | 2 | 0,5 | Không tháo | Mới |
| GD18 | Ấm pha cà phê Moka | Moka pot | 3 | 0,6 | Thép tấm | Mới |
| GD19 | Bộ dao nĩa bạc | Silver cutlery | 3 | 0,8 | Không tháo | Mới |
| GD20 | Kính râm phi công | Aviator sunglasses | 3 | 0,1 | Kính quang học | Mới |
| GD21 | Bộ cờ vua gỗ | Chess set | 3 | 1,2 | Gỗ | Mới |
| GD22 | Máy pha cà phê lọc | Drip coffee maker | 3 | 2,0 | Nhựa, dây đồng | Mới |
| GD23 | Bàn là hơi nước | Steam iron | 3 | 1,4 | Thép tấm, dây đồng | Mới |
| GD24 | Máy pha cà phê viên nén | Capsule coffee machine | 4 | 2,5 | Nhựa, dây đồng | Mới |
| GD25 | Bộ ấm trà sứ cao cấp | Fine porcelain tea set | 4 | 1,2 | Không tháo | Mới |
| GD26 | Đàn vĩ cầm | Violin | 4 | 0,7 | Không tháo | Mới |
| GD27 | Lọ nước hoa pha lê | Luxury fragrance | 5 | 0,3 | Không tháo | Mới |
| GD28 | Máy hút bụi công suất cao | High-power vacuum cleaner | 6 | 3,2 | Bo mạch, hợp kim nhẹ | Mới, nặng |
| **GD29** | **Robot hút bụi thông minh** | **Robot cleaner** | **7** | **2,5** | **Không tháo** | **Mới, inspect** |

### Đồ mỹ nghệ và kho báu (MN): 30 món

Loại này không tháo được (L3), chuyên để bán giá cao và săn từ két sắt (X5).

| Mã | Tên | Tên tiếng Anh | Bậc | Nặng (kg) | Ghi chú |
| --- | --- | --- | --- | --- | --- |
| MN1 | Đồng xu đồng gỉ | Rusty copper coin | 1 | 0,1 | Mới |
| MN2 | Vòng tay hạt | Beaded bracelet | 1 | 0,1 | Mới |
| MN3 | Lọ gốm nhỏ | Small clay pot | 1 | 0,5 | Mới |
| MN4 | Trâm cài tóc thường | Hairpin | 1 | 0,1 | Mới |
| MN5 | Cúc áo cổ | Antique button | 1 | 0,1 | Mới |
| MN6 | Tượng gỗ khắc tay | Wood sculpture | 2 | 0,4 | Mới |
| MN7 | Đĩa sứ hoa văn | Painted porcelain plate | 2 | 0,4 | Mới |
| MN8 | Hộp sơn mài | Lacquer box | 2 | 0,5 | Mới |
| MN9 | Quạt giấy vẽ tay | Painted fan | 2 | 0,1 | Mới |
| MN10 | Ống bút chạm gỗ | Carved pen holder | 2 | 0,3 | Mới |
| MN11 | Nhẫn bạc | Silver ring | 3 | 0,1 | Mới |
| MN12 | Vòng tay bạc | Silver bracelet | 3 | 0,1 | Mới |
| MN13 | Đồng xu bạc cổ | Antique silver coin | 3 | 0,1 | Mới |
| MN14 | Đồng hồ đeo tay cổ điển | Classic wristwatch | 3 | 0,1 | Có sẵn (đồng hồ cũ) |
| MN15 | Chuông đồng cổ | Antique bronze bell | 3 | 0,9 | Mới |
| MN16 | Khuyên tai ngọc trai | Pearl earrings | 4 | 0,1 | Mới |
| MN17 | Mặt dây ngọc bích | Jade pendant | 4 | 0,1 | Mới |
| MN18 | Bình gốm cổ | Antique vase | 4 | 2,0 | Có sẵn |
| MN19 | Dao găm nghi lễ | Ceremonial dagger | 4 | 0,6 | Mới |
| MN20 | Hộp nhạc chạm khắc | Carved music box | 4 | 0,8 | Mới |
| MN21 | Nhẫn vàng | Gold ring | 5 | 0,1 | Có sẵn |
| MN22 | Dây chuyền vàng | Gold necklace | 5 | 0,2 | Có sẵn |
| MN23 | Bật lửa vàng nguyên khối | Pure gold lighter | 5 | 0,2 | Mới |
| MN24 | Đồng hồ để bàn cổ | Mantel clock | 5 | 2,5 | Mới, nặng |
| MN25 | Đồng hồ cơ vàng xa xỉ | Luxury mechanical watch | 6 | 0,2 | Có sẵn (đồng hồ vàng) |
| MN26 | Tượng linh dương vàng | Golden gazelle statue | 6 | 1,5 | Mới |
| MN27 | Tượng bán thân cổ đại | Ancient bust statue | 6 | 3,5 | Mới, nặng |
| **MN28** | **Thỏi vàng 999.9** | **999.9 Gold bar** | **7** | **3,0** | **Có sẵn, nặng, inspect** |
| **MN29** | **Kim cương hoàn mỹ** | **Flawless diamond** | **7** | **0,1** | **Mới, inspect** |
| **MN30** | **Vương miện cổ nạm ngọc** | **Jeweled royal crown** | **7** | **1,2** | **Mới, inspect** |

### Đồ tình báo (TB): 25 món

| Mã | Tên | Tên tiếng Anh | Bậc | Nặng (kg) | Tháo ra | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- |
| TB1 | Thẻ tên lính | Soldier dog tag | 1 | 0,1 | Sắt vụn | Mới, hay ra từ xác lính |
| TB2 | Tờ báo địa phương | Local newspaper | 1 | 0,1 | Không tháo | Mới |
| TB3 | Mảnh tài liệu rách | Document fragment | 1 | 0,1 | Không tháo | Mới |
| TB4 | Sổ ghi chép dã chiến | Field notebook | 1 | 0,2 | Không tháo | Mới |
| TB5 | Phù hiệu đơn vị | Unit patch | 1 | 0,1 | Vải | Mới |
| TB6 | Lá thư chưa gửi | Unsent letter | 1 | 0,1 | Không tháo | Mới |
| TB7 | Phiếu giao dịch cũ | Transaction sheet | 1 | 0,1 | Không tháo | Mới |
| TB8 | Bản đồ quân sự | Military map | 2 | 0,1 | Không tháo | Mới |
| TB9 | Ảnh trinh sát | Recon photos | 2 | 0,1 | Không tháo | Mới |
| TB10 | La bàn | Compass | 2 | 0,2 | Sắt vụn | Mới |
| TB11 | Thẻ nhân viên | Staff ID card | 2 | 0,1 | Nhựa | Mới |
| TB12 | Lịch tuần tra | Patrol schedule | 2 | 0,1 | Không tháo | Mới |
| TB13 | Ống nhòm | Binoculars | 3 | 0,9 | Kính quang học | Mới |
| TB14 | Máy ghi âm | Intel recorder | 3 | 0,2 | Pin, nhựa | Mới |
| TB15 | Hồ sơ giao dịch | Trade documents | 3 | 0,2 | Không tháo | Mới |
| TB16 | Sơ đồ căn cứ | Base blueprint | 3 | 0,1 | Không tháo | Mới |
| TB17 | Bút ghi hình gián điệp | Spy pen | 4 | 0,1 | Kính quang học, pin | Mới |
| TB18 | Bộ đàm mã hóa | Encrypted radio | 4 | 1,0 | Bo mạch, pin | Mới |
| TB19 | Điện thoại vệ tinh | Satellite phone | 4 | 0,5 | Bo mạch, pin | Mới |
| TB20 | Tập hồ sơ tuyệt mật | Confidential files | 5 | 0,5 | Không tháo | Mới |
| TB21 | Thiết bị liên lạc vệ tinh | Satellite comm device | 5 | 1,5 | Bo mạch, hợp kim nhẹ | Mới |
| TB22 | Máy chủ dữ liệu mật | Top secret server | 6 | 3,0 | Bo mạch, sợi carbon | Mới, nặng |
| TB23 | Hộp đen máy bay | Flight recorder | 6 | 3,0 | Bo mạch, hợp kim nhẹ | Mới, nặng |
| **TB24** | **Vali chỉ huy tối mật** | **Command briefcase** | **7** | **2,5** | **Không tháo** | **Mới, inspect** |
| **TB25** | **Radar quân sự xách tay** | **Portable military radar** | **7** | **3,5** | **Không tháo** | **Mới, nặng, inspect** |

### Nhiên liệu, năng lượng (NL): 26 món

| Mã | Tên | Tên tiếng Anh | Bậc | Nặng (kg) | Tháo ra | Ghi chú |
| --- | --- | --- | --- | --- | --- | --- |
| NL1 | Hộp diêm | Matches | 1 | 0,1 | Gỗ | Mới |
| NL2 | Hộp nến | Boxed candles | 1 | 0,3 | Không tháo | Mới |
| NL3 | Túi than củi | Bag of charcoal | 1 | 1,5 | Không tháo | Mới |
| NL4 | Cồn khô | Solid fuel tablets | 1 | 0,2 | Không tháo | Mới |
| NL5 | Pin tiểu | AA batteries | 1 | 0,1 | Pin | Mới |
| NL7 | Bó củi khô | Firewood bundle | 1 | 1,5 | Gỗ | Mới |
| NL8 | Pin cúc áo | Button cells | 1 | 0,1 | Không tháo | Mới |
| NL9 | Pin 9V | 9V battery | 2 | 0,1 | Pin | Mới |
| NL10 | Bình gas mini | Camping gas | 2 | 0,5 | Sắt vụn | Mới |
| NL11 | Sạc dự phòng | Power bank | 2 | 0,4 | Pin | Mới |
| NL12 | Can xăng nhỏ | Small fuel can | 2 | 2,0 | Dầu máy, nhựa | Mới |
| NL13 | Chai dầu hỏa | Bottle of lamp oil | 2 | 1,0 | Dầu máy | Mới |
| NL14 | Bugi đánh lửa | Spark plugs | 2 | 0,2 | Sắt vụn | Mới |
| NL15 | Tấm pin mặt trời | Solar panel | 3 | 1,2 | Dây đồng, pin | Mới |
| NL16 | Bình khí nén | Gas tank | 3 | 3,0 | Thép tấm | Mới, nặng |
| NL17 | Bếp gas dã ngoại | Outdoor stove | 3 | 1,5 | Sắt vụn, bu lông | Mới |
| NL18 | Can dầu diesel | Diesel can | 3 | 4,0 | Dầu máy | Mới, nặng |
| NL6 | Ắc quy xe | Car battery | 4 | 8,0 | Pin, dây đồng | Đã có model, rất nặng |
| NL19 | Pin xe điện | EV battery | 4 | 5,0 | Pin, bo mạch | Mới, nặng |
| NL20 | Can nhiên liệu cao cấp | Premium fuel | 4 | 4,0 | Dầu máy | Mới, nặng |
| NL21 | Pin nhiên liệu | Fuel cell | 5 | 1,5 | Pin, hợp kim nhẹ | Mới |
| NL22 | Khối nhiên liệu đặc | Solid fuel block | 5 | 2,0 | Hợp kim nhẹ | Mới |
| NL23 | Ắc quy xe bọc thép | Armored vehicle battery | 6 | 7,0 | Pin, hợp kim đặc chủng | Mới, rất nặng |
| NL24 | Bộ pin công suất lớn | Power battery pack | 6 | 5,5 | Bo mạch, sợi carbon | Mới, rất nặng |
| **NL25** | **Bình nhiên liệu tên lửa** | **Rocket fuel** | **7** | **4,5** | **Không tháo** | **Mới, nặng, inspect** |
| **NL26** | **Lò phản ứng mini** | **Micro reactor** | **7** | **3,5** | **Không tháo** | **Mới, nặng, inspect** |

Tuán chốt ngày 24/12: giữ nguyên tên của 16 món trùng với Delta Force (ĐT30, ĐT31, YT27, DC29, GD28, GD29, MN25 đến MN28, TB22, TB25, NL23 đến NL26). Dáng model và icon của các món này vẫn tự thiết kế, không chép theo game đó.

## Động tác inspect của 14 món cấp 7

Món nào cũng cầm trên tay, camera của người chơi áp sát. Mỗi món một động tác riêng, dài khoảng 4 đến 6 giây (thông số tạm). Bản Blender gửi duyệt trước, rồi mới đưa vào Roblox.

| Mã | Món | Động tác |
| --- | --- | --- |
| ĐT30 | Lõi lưu trữ lượng tử | Đặt trên lòng bàn tay, lật nắp bảo vệ; lõi lượng tử bên trong sáng dần, xoay một vòng rồi đóng nắp. |
| ĐT31 | Khối siêu tính toán | Nâng bằng hai tay, gạt công tắc hông; dải đèn trạng thái chạy dọc khung tản nhiệt rồi chuyển xanh ổn định. |
| YT27 | Máy thở hồi sức di động | Đỡ thân máy bằng tay trái, tay phải bấm khởi động; màn hình hiện nhịp sóng sinh hiệu và ống dẫn phập phồng nhẹ hai nhịp. |
| YT28 | Tim nhân tạo sinh học | Nâng bằng hai tay, tim đập vài nhịp có đèn chạy theo đường mạch, rồi tắt dần. |
| DC30 | Cánh tay máy chính xác | Đỡ bằng một tay, các ngón máy mở ra khép lại lần lượt, rồi nắm thành nắm đấm. |
| DC31 | Máy cắt laser công nghiệp | Cầm tay cầm, gạt chốt an toàn; đầu phát chiếu tia định vị đỏ mảnh quét nhẹ trước mặt rồi tắt. |
| GD29 | Robot hút bụi thông minh | Đặt trên lòng bàn tay, bấm nút đỉnh; vòng LED xanh quét một vòng, hai chổi mini quay vù vù rồi dừng lại. |
| MN28 | Thỏi vàng 999.9 | Nâng bằng hai tay, nghiêng qua lại cho ánh vàng hắt sáng; tay phải gõ nhẹ lên mặt thỏi vàng. |
| MN29 | Kim cương hoàn mỹ | Kẹp giữa hai ngón, giơ lên phía ánh sáng, xoay chậm cho các mặt lóe sáng lấp lánh rồi nắm lại. |
| MN30 | Vương miện cổ nạm ngọc | Nâng bằng hai tay, xoay chậm một vòng khoe viên ngọc chính ở trung tâm rồi hạ xuống. |
| TB24 | Vali chỉ huy tối mật | Đỡ bằng tay trái, bật hai khóa, hé nắp cho ánh đèn bảng điều khiển bên trong hắt ra, rồi đóng sập. |
| TB25 | Radar quân sự xách tay | Mở khóa nắp hộp, chảo radar mini dựng lên xoay quét một vòng kèm đèn báo chớp xanh rồi gập gọn lại. |
| NL25 | Bình nhiên liệu tên lửa | Nâng hai tay, gạt nắp kiểm tra đồng hồ áp suất; kim nhảy vạch đỏ và van xả nhẹ một làn hơi lạnh trắng. |
| NL26 | Lò phản ứng mini | Vặn chốt an toàn nắp trên; các lá tản nhiệt mở hé lộ lõi sáng xanh dịu rồi xoay khóa lại. |

## Đồ chung: vật liệu, đồ từ quái và tiền

Vật liệu và tiền xếp chồng được (D-020). Vật liệu dừng ở bậc 6, vì các trường hợp có đồ cấp 7 làm sau (D-020). Cột “Dùng ở” là hướng dùng; công thức cụ thể làm ở lượt bàn chế.

### Vật liệu: 25 món

| Mã | Tên | Tên tiếng Anh | Bậc | Dùng ở | Ghi chú |
| --- | --- | --- | --- | --- | --- |
| M1 | Sắt vụn | Scrap metal | 1 | Mọi bàn | Có sẵn |
| M2 | Vải | Fabric | 1 | Y tế, trang bị | Có sẵn |
| M3 | Bu lông | Bolts | 1 | Chế tạo, vũ khí | Có sẵn |
| M4 | Băng keo | Duct tape | 1 | Mọi bàn | Có sẵn |
| M5 | Gỗ | Wood | 1 | Chế tạo, bếp | Mới |
| M6 | Nhựa | Plastic | 1 | Chế tạo, trang bị | Mới |
| M7 | Dây đồng | Copper wire | 2 | Chế tạo, nâng cấp bàn | Có sẵn |
| M8 | Pin | Batteries | 2 | Trang bị (đèn) | Có sẵn |
| M9 | Da thuộc | Leather | 2 | Trang bị | Đã có model, làm từ da thú |
| M10 | Dung dịch sát trùng | Antiseptic | 2 | Y tế | Mới |
| M11 | Thuốc súng | Gunpowder | 2 | Vũ khí (đạn) | Mới |
| M12 | Lò xo | Springs | 3 | Vũ khí | Mới |
| M13 | Thép tấm | Steel plate | 3 | Trang bị, vũ khí | Đã có model |
| M14 | Bo mạch | Circuit board | 3 | Nâng cấp bàn, phụ kiện súng | Đã có model |
| M15 | Hoạt chất y tế | Medical compound | 3 | Y tế | Mới |
| M16 | Kính quang học | Optical lens | 4 | Vũ khí (ống ngắm) | Mới |
| M17 | Sợi chống đạn | Ballistic fiber | 4 | Trang bị | Mới |
| M18 | Tấm gốm chịu lực | Ceramic plate | 5 | Trang bị | Mới |
| M19 | Hợp kim nhẹ | Light alloy | 5 | Vũ khí, trang bị | Đã có model (thỏi nhôm) |
| M20 | Sợi carbon | Carbon fiber | 6 | Đồ cấp 6 | Mới |
| M21 | Hợp kim đặc chủng | Special alloy | 6 | Đồ cấp 6 | Mới |
| M22 | Cao su | Rubber | 1 | Trang bị, chế tạo | Đã có model |
| M23 | Bánh răng | Gear | 2 | Nâng cấp bàn | Đã có model |
| M24 | Dầu máy | Machine oil | 2 | Vũ khí | Đã có model |
| M25 | Vòng bi | Ball bearing | 3 | Vũ khí, nâng cấp bàn | Đã có model |

### Đồ từ quái: 4 món

Quái riêng của từng map sẽ có món riêng khi thiết kế quái ở GĐ5.

| Mã | Tên | Tên tiếng Anh | Bậc | Dùng để | Ghi chú |
| --- | --- | --- | --- | --- | --- |
| Q1 | Thịt sống | Raw meat | 1 | Nấu ở bếp, hoặc bán | Có sẵn |
| Q2 | Xương | Bone | 1 | Bán, hoặc tháo ở trạm tách đồ | Có sẵn |
| Q3 | Da thú | Hide | 1 | Làm da thuộc, hoặc bán | Có sẵn |
| Q4 | Răng thú | Teeth | 2 | Bán | Có sẵn |

### Tiền: 3 món

| Mã | Tên | Tên tiếng Anh | Bậc | Ghi chú |
| --- | --- | --- | --- | --- |
| N1 | Tiền lẻ | Loose cash | 1 | Mới |
| N2 | Bó tiền | Cash bundle | 2 | Có sẵn |
| N3 | Túi tiền niêm phong | Sealed cash bag | 4 | Mới, hay ra ở hòm cấp 3 và 4 |

## Đồ chung: đồ đặc biệt

Bản vẽ súng và sách kinh nghiệm ra được từ hòm mẫu với tỷ lệ thấp, ngoài nguồn nhiệm vụ, NPC và balo của xác lính. Điều này mở rộng D-105, vốn chỉ cho hòm ra đồ giá trị, vật liệu và tiền; súng, đạn, giáp, đồ y tế và đồ ăn vẫn không nằm trong hòm. Đồ nhiệm vụ không ra từ hòm mẫu.

| Mã | Tên | Tên tiếng Anh | Bậc | Nội dung |
| --- | --- | --- | --- | --- |
| B1 | Bản vẽ súng | Weapon blueprint | Theo độ hiếm của bản vẽ | Mỗi khẩu chế được có một bản vẽ riêng, dùng xong là mất (D-018). Danh sách chốt ở nhóm súng. Phụ kiện không có bản vẽ. |
| K1 | Sổ tay sinh tồn | Survival handbook | 3 | Đọc để nhận ít kinh nghiệm. |
| K2 | Giáo trình chiến đấu | Combat manual | 5 | Đọc để nhận kinh nghiệm vừa. |
| K3 | Nhật ký chỉ huy | Commander’s journal | 6 | Đọc để nhận nhiều kinh nghiệm. |
| V1 | Đồ nhiệm vụ | Quest item | Không có bậc | Khung chung: không bán, không tháo, có dấu riêng trên icon. Từng món làm khi thiết kế nhiệm vụ. |

Đọc sách chỉ làm ở căn cứ: nhân vật mở sách, lật vài trang rồi sách biến mất.

## Hòm mẫu và tag theo khu của Marlow Lake

Mỗi lần hòm ra một món có hai bước. Bước một chọn đồ chung hay đồ sưu tầm. Bước hai chọn bậc theo cấp hòm; nếu là đồ sưu tầm thì chỉ lấy trong các loại mà hòm có tag.

### Tỷ lệ bậc của hòm mẫu

Số là phần trăm, đều là thông số tạm trong Config. Mức độ khó nhân thêm cho các bậc cao.

| Mã | Hòm mẫu | Bậc 1 | Bậc 2 | Bậc 3 | Bậc 4 | Bậc 5 | Bậc 6 | Bậc 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| H1 | Cấp 1 | 55 | 28 | 11 | 4 | 1,5 | 0,49 | 0,01 |
| H2 | Cấp 2 | 35 | 32 | 19 | 9 | 3,9 | 1,08 | 0,02 |
| H3 | Cấp 3 | 12 | 24 | 30 | 20 | 10 | 3,9 | 0,1 |
| H4 | Cấp 4 | 4 | 10 | 24 | 28 | 22 | 11,5 | 0,5 |
| H5 | Cấp 5 | 2 | 6 | 16 | 28 | 28 | 19 | 1 |
| H6 | Cấp 6 | 1 | 3 | 9 | 24 | 33 | 28 | 2 |
| H7 | Cấp 7 | 0,5 | 1,5 | 5 | 17 | 33 | 39 | 4 |

Mỗi cấp hòm có 3 dáng, cùng cấp thì cùng tỷ lệ (D-133). Marlow Lake chỉ dùng H1 đến H4; H5 đến H7 dành cho map khó hơn (D-135). Số của H5 đến H7 do Claude đề xuất ngày 26/12, bạn chưa duyệt.

Với số hòm của bản demo GĐ3 và một nửa số món là đồ sưu tầm, các số này cho khoảng một món cấp 7 trên toàn map sau mỗi ba trận. Một người chỉ mở một phần nhỏ số hòm nên gặp ít hơn nhiều.

### Tag của từng khu

Tag chính ra nhiều hơn tag phụ. Loại không có tag thì hòm thường của khu đó không ra; hòm đặc biệt thì vẫn ra loại của nó.

| Mã | Khu | Tag chính | Tag phụ |
| --- | --- | --- | --- |
| R1 | Đài radio | Điện tử | Tình báo |
| R2 | Trạm bơm | Dụng cụ | Nhiên liệu |
| R3 | Đập cũ | Nhiên liệu | Điện tử |
| R4 | Trại ven hồ | Tình báo | Y tế |
| R5 | Trại kiểm lâm | Y tế | Tình báo |
| R6 | Nông trại | Gia dụng | Dụng cụ |
| R7 | Bến cá | Gia dụng | Nhiên liệu |
| R8 | Làng tre | Mỹ nghệ | Gia dụng |
| R9 | Cối xay | Mỹ nghệ | Gia dụng |
| R10 | Chợ đồi | Mỹ nghệ | Điện tử |
| R11 | Xưởng máy | Dụng cụ | Điện tử |
| R12 | Xưởng cưa | Dụng cụ | Nhiên liệu |
| R13 | Mỏ đá | Dụng cụ | Nhiên liệu |
| R14 | Ga hàng | Điện tử | Y tế |
| R15 | Bãi xe | Nhiên liệu | Dụng cụ |
| R16 | Trạm xăng | Nhiên liệu | Gia dụng |
| R17 | Tháp nước | Không có, chỉ ra đồ chung | Không có |

### Hòm đặc biệt

Hòm thường ra theo tag của khu. Hòm đặc biệt là hòm có gắn thẻ loại, luôn ra đúng loại đó, nằm ở đâu cũng vậy (Tuán chốt 24/12, D-133). Hòm đặc biệt vẫn có cấp như hòm thường.

| Mã | Hòm đặc biệt | Luôn ra | Model |
| --- | --- | --- | --- |
| X1 | Vali thiết bị | Đồ điện tử | Đã có |
| X2 | Thùng y tế | Vật phẩm y tế | Đã có |
| X3 | Hộp đồ nghề | Dụng cụ | Đã có |
| X4 | Vali du lịch | Đồ gia dụng | Đã có |
| X5 | Két sắt | Đồ mỹ nghệ và tiền | Đã có |
| X6 | Cặp tài liệu | Đồ tình báo | Đã có |
| X7 | Thùng nhiên liệu | Nhiên liệu, năng lượng | Chưa có, cần dựng |

Hòm thường dùng các model còn lại: thùng gỗ, thùng tiếp tế, thùng quân sự, túi trống, tủ sắt, túi đồ thả.

## Phong cách icon, model và ảnh mẫu

Mọi icon đồ theo **kiểu B, hoạt hình viền đậm** (bạn chọn ngày 24/12): viền tối quanh món, bóng chia mảng, màu tươi hơn model.

1. Khung icon đã viết thành số đo, kèm công cụ làm icon thẳng từ model, ở [PR 174](https://github.com/thanhtuanfptse05/extraction-game/pull/174).
2. Danh mục này duyệt xong thì mình làm icon hàng loạt cho từng loại đồ và gửi bạn xem theo bảng.
3. Icon đã có mà khác kiểu B thì làm lại.

Bộ phong cách faceted-clay-daylight chỉ dùng cho môi trường của map, không dùng cho đồ, súng và icon.

14 món cấp 7 được nhìn thật gần nên ưu tiên ảnh mẫu của Tuán. Các món khác Claude thử tự dựng theo khung; không ra đúng phong cách thì quay về cách gửi ảnh cho từng món.

Kho model đã có hình cho mọi món “có sẵn” (trừ thịt, xương, răng và da thú) và các món ghi “đã có model”. 184 món sưu tầm còn lại chưa có hình.

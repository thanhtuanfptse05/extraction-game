# Khung phong cách nhóm súng

Trạng thái (18/12/2026): bản phân tích khẩu đầu tiên đã được chủ dự án duyệt. **Phần A đã chốt.** Phần B là cách làm dự kiến, sẽ sửa theo kết quả thật khi khẩu đầu qua duyệt lần hai. Ghi ngày mỗi lần sửa.

Ảnh mẫu của nhóm: một khẩu súng trường low-poly thân mập, kim loại xám ngả xanh tím, gỗ cam, bề mặt có nét cọ khô. Bản phân tích đã duyệt: `docs/design/model/wpn_rifle_sample-phan-tich.png`. Sơ đồ khối (ô 4) của bản đó đã được đo lại ngày 18/12/2026; số đúng nằm trong `docs/tasks/X1-wpn-rifle-sample.md`, bằng chứng ở `docs/design/model/wpn_rifle_sample-do-lai.png`. Bản gốc của tệp này nằm trong kho kinh nghiệm (skill `roblox-model-analysis`); sửa thì sửa cả hai nơi.

## A. Đã chốt

### A1. Phong cách một câu

Súng low-poly thân mập và ngắn, mặt phẳng lớn, cạnh vát một nấc, chỉ vài chi tiết lớn; mỗi chất liệu ba tông, trên các mặt lớn có **nét cọ khô quét chéo làm ánh phản chiếu giả**, nên cả gỗ cũng trông bóng mà vẫn là gỗ. Không dùng độ bóng hay phản chiếu thật của Roblox.

### A2. Hình khối

- Mọi bộ phận dày hơn súng thật. Khẩu súng trường mẫu: dài 3,0 stud, cao 1,26 (tính cả băng đạn và đầu ruồi; số 1,45 lúc đầu là ước lượng sai, đo lại 18/12/2026), thân dày 0,30 (tính cả tay kéo nhô ra là 0,36), báng dày 0,26, băng đạn dày 0,18, nòng đường kính 0,14.
- Từ đó suy ra tỉ lệ giữ cho cả nhóm: thân dày khoảng một phần mười chiều dài súng trường; nòng không mảnh hơn nửa bề dày thân; nòng ngắn, chiếm khoảng một phần tư chiều dài.
- Mặt phẳng lớn. Cạnh vát **một nấc**: khối lớn rộng 0,03 đến 0,05 stud, khối cỡ vừa (cạnh ngắn nhất dưới 0,25) rộng 0,02, vì vát to trên khối nhỏ làm khối thành hình đai ốc. Phần trụ 10 cạnh, tô mịn.
- Chi tiết nổi nhỏ nhất 0,06 stud; chỗ mỏng nhất 0,04 stud. Nhỏ hơn thì thành nét vẽ.
- **Bảng số của mỗi khẩu phải đo trên ảnh mẫu bằng lưới stud, chồng đường bao lên ảnh và dựng thử trước khi giao dựng.** Không ước lượng vị trí bộ phận bằng mắt (bài học của khẩu đầu: bảng ước lượng lệch 0,2 stud làm model không giống mẫu).
- **Bề dày ở dòng đầu đang xem lại (18/12/2026).** Các số dày suy từ góc chụp ước sai (14° và 10°; máy ảnh khớp thật là xoay ngang 20,5°, ngẩng 13,4°) nên dư: quy về cùng chiều dài, model tham chiếu khớp ảnh mẫu có thân dày khoảng 0,21, báng 0,18, ốp tay 0,19, băng đạn 0,14, cả khẩu cao 1,18. Số chính thức điền lại sau vòng sửa 2 của khẩu đầu.
- **Mỗi bộ phận một lưới rời, tiết diện và độ vát riêng.** Không gộp boolean; ghép theo số mesh ở bước xuất. Các chi tiết làm nên dáng (gân băng đạn, nẹp thân, rãnh đầu nòng, khối nổi bên thân) là hình khối thật khi còn trên ngưỡng.
- **Độ giống ảnh mẫu là điều kiện đạt.** Render xám ở máy ảnh đã khớp, đo bằng `tools/likeness.py`: đường bao trùng từ **93%** trở lên (số tạm, Tuán sửa được; model tham chiếu đạt 96%, bản dựng theo bảng hộp đạt 83%). Bằng chứng: `wpn_rifle_sample-so-sanh-vong-2.png`.
- Kích thước của loại súng khác (súng lục, súng săn...) quyết trong bản phân tích của chính nó, đặt cạnh khẩu mẫu để so.

### A3. Giới hạn

| Mục | Số |
|---|---|
| Tam giác | tối đa 2.500 cho súng trường; súng nhỏ hơn thì ít hơn |
| Texture | một ảnh 512 × 512 cho cả khẩu |
| Mesh | hai: thân súng và băng đạn (rời để làm hoạt ảnh thay đạn) |
| Vật liệu | một, không PBR |

### A4. Bộ phận của súng trường mẫu và cách xử lý

| Bộ phận | Chất | Xử lý |
|---|---|---|
| Hộp thân, nắp thân vát chéo | kim loại | hình khối |
| Báng, tay cầm, ốp tay | gỗ | hình khối; hai khe thuôn trên ốp tay lõm nông, tô tông khe |
| Đế báng | kim loại | hình khối |
| Ống trên nòng và hai khối kẹp, khối thước ngắm | kim loại | gộp thành ống và khối đơn giản |
| Nòng, loa nòng | kim loại | trụ; khe loa nòng và lòng nòng chỉ tô tối |
| Khối đầu ruồi | kim loại | lỗ tam giác khoét thật, là nét nhận dạng |
| Băng đạn cong | kim loại tông tối | mesh rời; hai gân là nét vẽ |
| Vòng cò, cò, cần gạt, tay kéo | kim loại | hình khối, làm dày cho đủ ngưỡng; khe nhả vỏ tô tối |
| Đinh tán, chốt nhỏ | | chỉ là chấm trong texture |
| Mặt phía trong không nhìn thấy | | không làm |

Mỗi khẩu giữ **ba tới năm nét nhận dạng** làm hình khối thật; phần còn lại theo ngưỡng.

### A5. Điểm gắn chuẩn của nhóm

| Tên | Ở đâu | Dùng cho |
|---|---|---|
| Grip | giữa tay cầm | tay phải nắm |
| Support | dưới ốp tay | tay trái đỡ |
| Muzzle | tâm đầu nòng, trục hướng ra trước | đường đạn, tia lửa |
| Mag | miệng hộp băng đạn | băng đạn cắm vào |
| Eject | khe nhả vỏ | vỏ đạn văng ra |
| Back | giữa thân, mặt trái | áp vào lưng khi đeo |

Súng không có băng đạn rời hoặc không nhả vỏ thì bỏ điểm tương ứng, không đặt điểm giả.

### A6. Bề mặt

- Mỗi chất liệu: tông nền, tông sáng, tông tối cùng họ màu, và một tông khe.
- **Nét sáng:** cọ khô, quét chéo, **cùng một hướng trên cả khẩu**, nằm giữa các mặt lớn, chiếm một phần tư tới một phần ba mặt, mép xơ. Vai trò: ánh phản chiếu giả.
- **Nét tối:** ít hơn, xen giữa nét sáng.
- Bộ phận nhỏ không có nét.
- Cạnh vát phía trên tô tông sáng, cạnh dưới tô tông tối. Khe và lỗ tô tông khe.

### A7. Bảng màu gốc (lấy mẫu từ ảnh)

| Chất | Nền | Sáng | Tối | Khe |
|---|---|---|---|---|
| Kim loại | #615f72 | #8a879c | #4a4855 | #39383e |
| Gỗ | #d97b2e | #eea25a | #b04f26 | #98482c |

Bảng màu mới thêm vào đây theo cùng cấu trúc, đặt tên ngắn. Súng trong game này không có cấp hay độ hiếm, nên màu không mang nghĩa cấp.

## B. Dự kiến, chờ khẩu đầu

- **Dựng:** script Blender, mọi kích thước là số ở đầu tệp; mỗi bộ phận gán vật liệu tạm theo tên chất (`kim_loai`, `go`, `khe`) để bước tô biết vùng.
- **Tô:** trải UV không chồng; script vẽ lớp vùng chất liệu và lớp nét, rồi tra bảng màu ra ảnh màu. Điểm xuất phát cho bộ sinh nét là công cụ sơn nét cọ bằng số trong kho kinh nghiệm. Khác biệt cần làm: nét phải theo hướng trên **mặt của model** chứ không theo ô ảnh, và nét sáng phải tập trung như một dải phản chiếu.
- **Chưa chắc:** nét do script sinh có thể đều tay hơn nét vẽ thật. Nếu khẩu đầu chưa đạt, chỉnh bộ sinh trước khi coi khung là xong.
- **Việc sẽ điền vào đây sau khẩu đầu:** tham số bộ sinh nét (số nét, độ dài, độ rộng, góc), tên script dựng và script tô, ảnh render chuẩn để so, số tam giác thật.

## Bài thử khung

Khẩu thứ hai khác loại, tạo chỉ từ một ảnh và tệp này. Đặt hai khẩu chung một ảnh render: người dùng thấy cùng chất mà không ai phải sửa tay thì khung đạt.

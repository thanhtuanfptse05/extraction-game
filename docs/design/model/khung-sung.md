# Khung phong cách nhóm súng

> **Khung cũ (24/12/2026).** Game đã chọn bộ phong cách `style/` (faceted-clay-daylight); súng được dựng lại theo bộ đó. Giữ tệp này để tra số đo của model đang chạy, không dùng cho món mới.

Trạng thái (18/12/2026): khung lấy từ **khuôn súng trường mẫu** (`assets/source/templates/weapon/sung-truong-mau.blend`), bản chủ dự án đã chốt sau ba vòng dựng và so với ảnh mẫu (`assets/source/templates/weapon/sung-truong-mau-anh-mau.png`). Mọi số dưới đây đo từ khuôn. Bản khung viết trước đó từ một lần đọc ảnh có nhiều số sai (thân dày gấp rưỡi, trụ 10 cạnh, ngưỡng gờ nổi 0,06 stud); tệp này thay bản đó. Ghi ngày mỗi lần sửa. Cùng nội dung này nằm ở kho kinh nghiệm (`kb/model/groups/weapon-frame.md`); sửa thì sửa cả hai nơi. Bảng tô màu của nhóm: `docs/design/model/bang-to-mau-sung.md`.

## 1. Phong cách một câu

Súng low-poly thân mập và ngắn, mặt phẳng lớn, mỗi cạnh một mặt vát phẳng, vài chi tiết nổi thật; gỗ cam và thép sơn xám tím, trên các mặt lớn có **nét cọ khô có hướng làm ánh phản chiếu giả**, nên cả gỗ cũng trông bóng mà vẫn là gỗ. Không gương, không bản đồ PBR, không bóng dài vẽ cứng.

## 2. Hình khối

- **Mỗi bộ phận một lưới rời**, dựng từ tiết diện của chính nó. Không gộp boolean. Khuôn có 31 lưới, 3.144 tam giác.
- **Một mặt vát phẳng ở mỗi cạnh**, một đoạn, đã áp thẳng vào lưới (không để modifier). Ba kiểu, chọn theo bộ phận:
  - vát mép ngoài: khối hộp lớn (thân, khối thước ngắm, đế tay cầm, đế băng đạn, guốc băng đạn, ốp trước, cầu nối, khối trước, đai bên);
  - cắt thẳng trên biên dạng: khối có biên dạng riêng (đệm báng, tay cầm, đai ốp, đế đầu ruồi);
  - chỉ cắt hai đầu: khối dài có dốc thiết kế (báng, nắp thân);
  - không vát: ống, đầu nòng, lá ngắm, băng đạn cong, gân và chi tiết mảnh.
- Bề rộng vát đi theo cỡ khối; không dùng một cỡ cho mọi khối, không đổi mọi lưới bằng một modifier.
- **Phần trụ 12 cạnh, tô phẳng từng mặt** (không tô mịn).
- **Dùng hình học** cho thứ làm đổi đường bao, phần nhô cao hoặc hõm sâu: gân băng đạn, nẹp và nút bên thân, đai, rãnh đầu nòng, hai hốc trên ốp trước, lỗ tam giác ở đầu ruồi. **Dùng màu** cho nét xước, khe tiếp xúc và ánh hắt nhỏ.
- Mặt khuất vẫn phải có chi tiết: xoay vật để kiểm, không vẽ mảng sáng cứng theo một máy ảnh.

## 3. Tỉ lệ của khuôn (phần trăm so với chiều dài cả khẩu)

Cả khẩu: cao 39,4; dày 9,1 tính cả chi tiết nổi (khối dày nhất không tính chi tiết nổi là 6,9).

| Bộ phận | Dài | Cao | Dày hoặc đường kính |
|---|---|---|---|
| Thân | 29,6 | 9,0 | 6,9 |
| Nắp thân | 20,9 | 3,5 | 6,6 |
| Báng | 17,5 | 16,5 | 6,0 |
| Đệm báng | 3,0 | 17,5 | 6,6 |
| Tay cầm | 10,7 | 13,3 | 5,2 |
| Ốp trước | 23,9 | 9,2 | 6,3 |
| Băng đạn cong | 15,5 | 22,9 | 4,6 (guốc 5,3) |
| Nòng | 20,0 | | Ø 4,2 |
| Đầu nòng | 7,7 | | Ø 6,0 |
| Ống trên | 24,9 | | Ø 2,9 |
| Vòng cò | 11,7 | 5,8 | 2,3 |
| Cò | 2,4 | 3,7 | 1,7 |
| Lá đầu ruồi | 8,7 | 8,3 | 3,1 |
| Gân, nẹp, đai, nút | | | nhô 0,4 đến 1,1 |

Giữ cho cả nhóm: thân dày khoảng 7% chiều dài súng trường; gỗ mỏng hơn thân một chút; băng đạn mỏng bằng hai phần ba thân; nòng dày bằng sáu phần mười thân; chi tiết nổi chỉ nhô chừng 1%. Loại súng khác đổi chiều dài và bố cục, **giữ bề dày tuyệt đối của các khối cùng vai** (tay cầm, thân, nòng), vì bàn tay nhân vật không đổi.

## 4. Giới hạn

| Mục | Khuôn | Ghi chú |
|---|---|---|
| Tam giác | 3.144 | súng nhỏ hơn thì ít hơn; dự án có trần riêng thì trần của dự án thắng |
| Lưới | 31 lưới rời | ghép theo phần chuyển động lúc xuất nếu dự án giới hạn số mesh |
| Ảnh màu | một atlas 2.048 × 2.048 sRGB | thu về 512 vẫn đọc được nét cọ (đã thử bằng render) |
| Vật liệu | hai, dùng chung atlas: gỗ (nhám 0,84) và thép sơn (nhám 0,605), Metallic 0 | trong Roblox: một ảnh màu, không PBR |
| Cỡ | khuôn dựng theo mét, 0,28 m một stud, dài 3,6 stud | cỡ trong game do dự án quyết |
| Gốc, hướng | Empty tại tay cầm, +Y hướng trước, +Z lên | xuất FBX: -Z trước, Y lên |

## 5. Điểm gắn chuẩn của nhóm

| Tên | Ở đâu | Dùng cho |
|---|---|---|
| Grip | giữa tay cầm | tay phải nắm |
| Support | dưới ốp tay | tay trái đỡ |
| Muzzle | tâm đầu nòng, trục hướng ra trước | đường đạn, tia lửa |
| Mag | miệng hộp băng đạn | băng đạn cắm vào |
| Eject | khe nhả vỏ | vỏ đạn văng ra |
| Back | giữa thân, mặt trái | áp vào lưng khi đeo |

Súng không có băng đạn rời hoặc không nhả vỏ thì bỏ điểm tương ứng, không đặt điểm giả. Vị trí và số đo của điểm gắn do người làm phần Roblox quyết, không phải người dựng hình.

## 6. Bề mặt

Chi tiết từng vùng: `bang-to-mau.md` cùng thư mục. Tóm tắt:

- Mỗi vùng có nền cục bộ, một mảng trung độ lớn, nét cọ có hướng, bóng có sắc, và AO mảnh sát khe.
- **Gỗ** sáng theo thớ và theo mảng lớn; sáng giữ sắc vàng đào, tối dần qua đỏ gạch rồi nâu tím ở mối nối.
- **Thép sơn** có dải sáng hẹp hơn, ít bão hòa, đi theo tiết diện và ngắt ở chân đỡ; tối dần từ tím xám sang tím than.
- Nét cọ: đầu gãy hoặc xơ, xếp lớp, có khoảng nghỉ; không phủ nhiễu kín mặt. Bộ phận nhỏ để một nét hoặc để trống.
- Không viền trắng nguyên. Một chút ấm trên thép sát gỗ, một chút tím xám trên gỗ sát thép, giảm nhanh theo khoảng cách.
- Nét cọ bám UV. Cạnh bắt sáng thật là việc của mặt vát và đèn: đổi hướng đèn thì chỗ bắt sáng đổi, nét cọ đứng yên.

## 7. Bảng màu gốc (đo trên ảnh mẫu, đã có ảnh hưởng của đèn)

| Chất | Tối | Giữa | Sáng | Khe |
|---|---|---|---|---|
| Gỗ (báng) | #D3581A | #E47123 | #EA8B3F | #8E3716 |
| Gỗ (tay cầm, đậm hơn) | #BC4617 | #D75B1C | #EB8B3F | |
| Thép sơn (thân) | #4D4B5B | #514F5E | #6A697B | #131215 |
| Thép sơn (ống, nòng, sáng hơn) | #4D4B59 | #807F95 | #A1A0B5 | |

Bảng màu mới thêm vào đây theo cùng cấu trúc, đặt tên ngắn. Đổi màu là tô lại atlas theo bảng mới, giữ nguyên nét và hình.

## 8. Bài kiểm riêng của nhóm

- Thu ảnh render về chiều dài khoảng 240 điểm ảnh: gỗ vẫn tách khỏi thân, băng đạn là một mảng, nòng không hòa vào nền.
- Xem ảnh xám (bỏ màu) cạnh ảnh mẫu: dáng đã đúng trước khi tô.
- Xoay sang mặt bên kia và nhìn từ trên: không lệch trục, không mặt khuất trống trơn.
- Đặt khẩu mới cạnh khuôn trong một ảnh render: cùng độ vát, cùng mức chi tiết, cùng nét cọ.

## 9. Chưa chắc

- Chưa thử trong Roblox Studio: sắc độ dưới đèn của game, cỡ cầm trên nhân vật, số mesh sau khi ghép.
- Bộ sinh nét cọ cho bộ phận mới chưa viết thành script dùng chung; hiện dùng lại ô atlas của bộ phận cùng vai.

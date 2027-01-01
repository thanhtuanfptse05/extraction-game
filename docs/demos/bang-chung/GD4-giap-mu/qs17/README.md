# QS17 · Vật liệu giáp, mũ và súng

[So PBR với ảnh dự phòng trong Studio](index.html) · [Số đo](play.json) · [12 bộ](../qs16/index.html) · [Phiếu](../../../GD4-giap-mu.md)

## Phạm vi

02/01/2027 · D-210 · PR 203. Dùng hai bản thử cục bộ Base và Raid với hồ sơ giả. Không xuất bản game. Không thay quyền Use, giá, độ bền, kiểu dáng hoặc điểm gắn. Đã kiểm 81 gói nạp qua ModelService và GunModelService.

| Nhóm | Gói | Mảnh | Mảnh có PBR | Mảnh có ảnh màu |
|---|---:|---:|---:|---:|
| Giáp và mũ | 24 | 62 | 62 | 62 |
| 20 súng, phụ kiện chung và kính | 22 | 534 | 509 | 534 |
| Balo, đồ sửa, đồ y tế, vật tư và vũ khí mẫu | 35 | 35 | 0 | 35 |
| Tổng | 81 | 631 | 571 | 631 |

Cảnh báo 429 trước đây không nêu món cụ thể. Ở hai lượt kiểm cuối, cả máy chủ và máy khách đều không ghi nhận lỗi tạo TexturePack hoặc HTTP 429. 35 món ở dòng cuối dùng ảnh đơn nên không cần tạo TexturePack PBR. Mỗi bản dựng giữ đủ 461 mẫu vật liệu đã đóng gói, gồm 3 mẫu giáp và mũ cùng 458 mẫu súng và phụ kiện. Vỏ và kính dùng chung ảnh màu nhưng khác chế độ alpha.

## Ảnh chụp tại cùng góc máy

| Cảnh | PBR | Dự phòng |
|---|---|---|
| Chính diện · Base | [Xem](basePbr.jpg) | [Xem](baseColor.jpg) |
| Vai và ngực · Base | [Xem](detailPbr.jpg) | [Xem](detailColor.jpg) |
| Mũ · Base | [Xem](visorPbr.jpg) | [Xem](visorColor.jpg) |
| Cầm súng · Raid | [Xem](gunPbr.jpg) | [Xem](gunColor.jpg) |
| M4A1 · Raid | [Xem](profilePbr.jpg) | [Xem](profileColor.jpg) |
| Mũ · Raid | [Xem](helmetPbr.jpg) | [Xem](helmetColor.jpg) |
| Trước vai · Raid | [Xem](frontPbr.jpg) | [Xem](frontColor.jpg) |
| Balo · Raid | [Xem](backPbr.jpg) | [Xem](backColor.jpg) |

Ảnh bên trái dùng SurfaceAppearance với lớp phản sáng và độ nhám. Bên phải giả lập lỗi tải bằng cách gọi chính hàm nhận lỗi của máy khách cho các mã đang mặc, không gây 429 thật. Bản dự phòng dùng ảnh màu theo UV đã có chi tiết cạnh và chất vải, nền Plastic ít bóng. So vùng vát ở vai, mảng tối ở đầu và độ phản sáng trên nắp hộp khóa nòng. Cận súng dùng bản sao cố định của khẩu nhân vật đang cầm trong Raid.

## Cách kiểm

- ModelAssets giữ SurfaceAppearance thô ngoài cây hiển thị, đối chiếu mã màu, ảnh độ nhám, ảnh kim loại, pháp tuyến, màu và alpha trước khi sao mẫu. Món thiếu mẫu khớp dùng ảnh màu. Hàng đợi dùng chung tối đa 5 lượt, cách nhau tối thiểu 0,06 giây. Khi InsertService lỗi tạm thời thì thử lại tối đa hai lần sau 1,5 và 3 giây. Hàng đợi này không tải lại model khi TexturePack lỗi.
- [Công cụ Studio](../../../../../tools/models/materials/studio.luau) chạy ở Edit cục bộ, gom vật liệu từ mã trong danh mục. Đợi Studio tạo xong, kiểm Output, lưu tệp thử. Chạy `lune run tools/models/materials/export <lab.rbxl>` từ gốc. [Bộ xuất](../../../../../tools/models/materials/export.luau) từ chối mẫu thiếu mã. Khi danh mục thay đổi, kiểm số lượng và cập nhật bài thử.
- Sau khi Play, đợi đủ 81 model. Chạy [check-live](../../../../../tools/models/giap/dong_bo/check-live.luau) ở máy chủ thử đã chặn lưu. Kiểm 12 bộ và 6 lượt phối, tháo, mặc lại trong từng place. Gọi trình xử lý lỗi từ LocalScript thử với mã gói của các mảnh đang đeo. Kiểm số lớp PBR còn lại ở máy khách và máy chủ, lặp lại 18 lượt. Việc chuyển sang dự phòng chỉ ảnh hưởng máy gặp lỗi. Khi thay đồ, đợi hoàn tất sao chép rồi hạ lớp PBR lỗi. Độ trong suốt ban đầu của tóc lưu trên từng Handle để còn khôi phục sau nhiều lượt.
- Máy khách có thể trả về trạng thái None cho mã gói nội bộ ngay khi Studio đang hiển thị vật liệu. Số đo kiểm số lớp, mã đã lưu, ảnh màu và ảnh trong game. Không dùng None làm dấu hiệu tải hỏng. Nếu Roblox không phát tín hiệu tải lỗi, máy khách không thể tự kết luận từ một ảnh chụp. Việc kiểm trên máy chủ Dev sau publish và thiết bị thật vẫn là bước riêng.

# QS14 · Độ nét khi chơi trong Base

[So ảnh bằng thanh kéo](QS14-goc-nhin.html) · [Bản dựng và phím thử](QS14.md) · [Kiểm đổi bộ trong lúc ngắm](../../../../tools/models/giap/dong_bo/check-view.luau)

Ngày 01/01/2027, Play Base cục bộ trên PC. Thuật ngữ “vỡ nét” ở đây gồm bậc ở cạnh chéo, họa tiết không đọc được từ xa và mảnh trang bị che ống kính. Ba trường hợp có nguyên nhân khác nhau.

## Quan sát trong Play

| Tình huống | Kết quả trong phạm vi đo | Bằng chứng |
|---|---|---|
| Góc thứ ba, đứng | Hình khối và viền còn rõ. Chi tiết ở đỉnh mũ và viền lưng cấp 7 có bậc nhỏ. | [Cấp 3](qs14-play-cap3.jpg) · [Cấp 7 nhẹ](qs14-play-cap7-nhe.jpg) · [Cấp 7 nặng](qs14-play-thu-ba.jpg) |
| Chuyển động | Nhận ra kính, màu và vai. Không thấy mất tấm hoặc mất vật liệu trong khung lấy mẫu. Chưa loại trừ nhấp nháy rất ngắn. | [Đi](qs14-play-di.jpg) · [Chạy 18,8 stud/s](qs14-play-chay.jpg) · [Hạ súng](qs14-play-ha-sung.jpg) |
| So đồ họa | Mức 03 lộ bậc rõ hơn ở viền vàng, mép mũ và cả đường dây phía xa. Mức 21 làm dịu cạnh. Tăng độ phân giải ảnh màu chưa có cơ sở để xử lý riêng bậc ở biên hình. | [03](qs14-play-thap.jpg) · [Tự động](qs14-play-tu-dong.jpg) · [21](qs14-play-cao.jpg) |
| Nhìn người khác | Đặt ba hình nộm cục bộ cùng giáp 7 nặng cách camera 32, 16, 8 stud theo mặt phẳng ngang, từ trái sang phải. Ở xa còn đọc được kính và dáng vai, khó phân biệt chốt và vân mảnh. | [Sau vai](qs14-play-khoang-cach.jpg) · [Qua thước ngắm](qs14-play-ngam-xa.jpg) |
| Ngắm M4A1 | ĐẠT ở góc ngắm ổn định. 12/12 bộ ẩn trên máy của người mặc, hạ súng hiện lại. FOV 65° về 54°. | [Đứng](qs14-play-ngam.jpg) · [Di chuyển](qs14-play-di-ngam.jpg) |
| Inspect | ĐẠT cho lần đổi cấp 7 nhẹ sang nặng khi Inspect M4A1. 6/6 mảnh ẩn khi xem súng và hiện lại sau động tác. | [Inspect](qs14-play-inspect.jpg) · [Đổi bộ](qs14-play-doi-inspect.jpg) · [Sau động tác](qs14-play-het-inspect.jpg) |

So đồ họa ở cùng vị trí, hướng camera, ánh sáng và khoảng cách, có chuyển động thở. Ảnh chụp JPEG 1.360 × 685, camera báo 1.088 × 548. Đây là đánh giá bằng mắt, chưa đo độ phân giải kết xuất nội bộ. Clip cục bộ `build/giap-7-cap/QS14-chay-ngam.mp4` dài 6,37 giây, ghi ở lần thử giải pháp trong Play, trước khi đóng gói. Công cụ có báo rớt khung khi ghi nên không dùng clip để đo FPS.

## Lỗi che khuất

**P2 · Đổi đồ khi giữ ngắm trong phòng thử.** Mặc một bộ, bấm G, chờ rút M4A1, giữ ngắm, bấm dấu bằng hoặc dấu trừ. Trước sửa, 12/12 lượt bị lộ toàn bộ mảnh mới cho tới khi hạ súng. Camera áp độ ẩn khi giá trị thay đổi. Các mảnh gắn sau thời điểm đó không nhận giá trị cũ.

[Trước sửa](qs14-play-doi-khi-ngam.jpg) · [Kiểm lại sau khi mở tệp](qs14-play-da-sua.jpg) · [Lần thử bản nặng](qs14-play-sau-doi.jpg)

[Client phòng thử](../../../../tools/models/giap/cap3/client.luau) truyền độ ẩn của đầu cho phần giáp, mũ và tóc mới gắn của người mặc. Khi Inspect, mã tay súng vẫn tự ẩn và trả lại trạng thái. Đã dựng lại cả Base và Raid QS14. Mở lại Base từ tệp, chờ FieldReady, trang bị M4A1, chạy check-view.luau trong LocalScript tạm ở PlayerGui. ĐẠT 12/12 lượt, không mảnh nào trong tổng số 62 mảnh bị lộ khi lấy mẫu sau đổi hoặc kẹt ẩn sau hạ súng. Chỉ áp dụng cho phòng thử. Khi tích hợp kho cần kiểm lại đường gắn đồ chung.

**P2 · Tường ép camera, còn mở.** Đặt vật cản tạm phía sau trong Play sao cho khoảng cách camera đến điểm nhìn giảm từ 4 xuống 0,85 stud. Ở góc thứ ba, đầu và cả 6 mảnh cùng có LocalTransparencyModifier khoảng 0,433. Các lớp bán trong suốt chồng lên tâm ngắm. Nhả ngắm mà vẫn sát tường thì hiện tượng quay lại. Khi bỏ vật cản, khoảng cách và độ ẩn về bình thường. Thử ẩn hẳn nhân vật cục bộ ở đúng góc đó đã làm tâm rõ. Phương án này có thể làm mất cả súng đang cầm, chưa áp dụng cho camera chính. Đề xuất xử lý riêng phần cơ thể và trang bị nằm giữa mắt và tâm trước khi thay đổi luật camera.

[Sát tường](qs14-play-sat-tuong.jpg) · [Ngắm sát tường](qs14-play-tuong-ngam.jpg) · [Thử ẩn hẳn trong Play](qs14-play-thu-an.jpg) · [Rời tường](qs14-play-roi-tuong.jpg)

## Giới hạn và khép lượt

- ĐẠT kiểm tệp Base và Raid, 62 cụm và bốn mô-đun lưu đã chặn ở mỗi tệp. Bản thử cục bộ không có ID game hoặc place. 942/942 bài kiểm đạt, StyLua và Selene đạt. Nhật ký ở `build/giap-7-cap/logs14/views-*.log`.
- Studio báo 429 ở TexturePack và cảnh báo tài nguyên của place cục bộ. Hai nhóm vật liệu nạp được, FieldReady đúng, từng mảnh đều có FieldFinish. Cảnh báo quyền cho 118935571621124 thuộc icon túi ngực gear_rig_standard trong UploadedIcons. HUD đọc đồ trong kho, khác bộ mặc từ phím thử.
- P6 đã bỏ vật cản và hình nộm tạm, dừng Play, kiểm lại camera, ánh sáng, 71.478 đối tượng con trong Workspace và mức đồ họa tự động. Chỉ thay công cụ kiểm và bản thử, giữ nguyên lưới và chất liệu.
- CHƯA ĐO Play Raid, điện thoại thật, nhiều người và mọi tổ hợp súng. TEST-T1 chưa nghiệm thu. TEST-T2 và TEST-T3 ngoài phạm vi. Chưa phát hành.

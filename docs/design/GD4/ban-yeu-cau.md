# Bản yêu cầu: Kế hoạch thiết kế 2 (GĐ4 và hệ item thật)

> **Bản chép ngày 26/12/2026** từ kho tệp của dự án (chỗ Codex không vào được). Tuán đã xác nhận. Nơi nào ghi "đèn" thì bỏ (D-117).

Tuán xác nhận 24/12/2026 00:05 (luồng "Kế hoạch thiết kế 2"), sau phỏng vấn từng câu một.

## Mục tiêu
Xong GĐ4 thì game có đủ toàn bộ item của bản ra mắt, mua, bán, chế được, có hình và hoạt ảnh thật; sau đó chỉ còn làm nốt phần khác và cải thiện.
Lý do: đồ mẫu làm việc chơi thử vướng cả ba chỗ: không có cách lấy súng, giáp khác; đồ nhặt về không để làm gì; đồ mẫu giống nhau.

## Phạm vi, theo thứ tự
1. Thiết kế từng nhóm item, dễ trước khó sau: đồ loot, đồ tiêu hao, đồ trang bị, súng (kèm phụ kiện súng). Mỗi nhóm gồm danh mục, chỉ số, cách dùng, hoạt ảnh, thao tác.
2. Sau khi xong mọi nhóm item: sáu thương nhân, bàn chế và công thức (kể cả chi tiết từng bàn), giá, nhiệm vụ, kinh nghiệm và cây kỹ năng, khu y tế, quán rượu.
3. Thiết kế và duyệt xong toàn bộ rồi mới code.
4. Mỗi nhóm duyệt xong thì làm model và icon (Codex dựng hình theo brief của Claude; Claude kiểm, tô màu, làm icon).
5. Bảng thử chỉ ở game Dev: tài khoản được phép lấy món bất kỳ và tiền; game chính không bao giờ có.

## Quyết định đã chốt
- Danh mục đầy đủ như bản ra mắt; Claude đề xuất, Tuán giữ, bỏ hoặc sửa từng dòng.
- Kinh tế khắt khe: chết là lùi mạnh, phải đi vài trận đồ rẻ mới gỡ lại.
- Mỗi kiểu lính mang một nhóm súng, lính tinh anh súng tốt hơn, xác rơi súng theo tỷ lệ.
- Ảnh mẫu: mặc định Tuán gửi cho từng món; nếu Claude làm đúng phong cách chỉ từ khung của nhóm thì chuyển sang một ảnh mỗi nhóm, thử ở nhóm đầu.
- Hoạt ảnh duyệt hai lần: bản Blender (video), rồi bản trong Roblox xem có lỗi không, rồi chỉnh cho hoàn chỉnh.

## Tiêu chí xong
- Mọi món trong danh mục đã duyệt đều có trong game, có model, icon, hoạt ảnh dùng.
- Mỗi món có ít nhất một nguồn: NPC bán, bàn chế, xác địch hoặc hòm.
- Bán đồ loot ra tiền, mua và chế được bằng tiền đó.
- Mọi chữ qua khóa chuỗi, đổi sang tiếng Anh không tràn.

## Giả định (Claude tự điền)
- Đạn đi cùng nhóm súng. Balo, túi đeo ngực, đèn, đồ sửa giáp đi cùng nhóm trang bị. Vật liệu, bản vẽ, sách kinh nghiệm, đồ nhiệm vụ đi cùng nhóm đồ loot.
- Mỗi nhóm bắt đầu bằng vài câu hỏi cơ chế, mỗi lượt một câu, rồi mới tới danh mục đề xuất.
- Giá, sát thương, thời gian dùng là thông số tạm trong Config, chỉnh khi chơi thử.
- Mọi màn UI mới (cửa hàng, bàn chế, bảng nhiệm vụ, bảng thử) có bản vẽ để Tuán duyệt trước.
- Đồ mẫu hiện có được thay bằng danh mục mới; món nào trùng thì giữ mã cũ.
- Kết quả từng nhóm ghi vào Nhật ký (từ D-108) và Bản thiết kế hợp nhất khi Tuán chốt nhóm đó.

## Rủi ro và điểm còn mở
- Thiết kế hết rồi mới code nghĩa là lâu nữa bản chơi thử mới có đồ thật. Cách giảm: dựng bảng thử ở game Dev trước. Câu này Tuán CHƯA trả lời.
- Ảnh cho từng món là nhiều ảnh (có thể vài trăm món).

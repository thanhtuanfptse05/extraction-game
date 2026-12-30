# 06.01 · **Nhật ký J** · Nhận chuỗi hướng dẫn, chọn theo dõi, so tiến độ trên bảng và HUD.

Đã duyệt theo CX-043 và CX-020. Nền 3c7e160, nguồn b72c146. [Thiết kế](../design/GD4/nhiem-vu.md). Kiểm Bảng Nhiệm Vụ, nhật ký J và ghim trên HUD. Kiểm hồi quy hòm khi vào game.

06.01-A · CX-043. Tab tự giãn thành 740 px, bảng có thể mở lại sau phản hồi khi thiếu điểm tương tác. Đo nhãn độc lập và kiểm khoảng cách khi mở lại.

## 31/12/2026, 00:09 · Cần quyết định

06.01 chờ Tuán chốt cách tính khi đã nhận gói trước nhiệm vụ. HUD còn 0/1, NPC không cấp lại. Chưa sửa luật và chưa tính đạt. Đề xuất công nhận gói đã nhận, không phát thêm đồ. Giữ nguyên điều kiện trả tại bảng, chỉ nhận thưởng một lần.

- [Studio PC](bang-chung/GD4-06.01/studio.json) · Đã kiểm F, J, ghim, bỏ ghim, nhận nhiệm vụ trước gói và trả thưởng đúng một lần. Đã tái hiện trường hợp ngược lại trên hồ sơ thử mới. Hòm có một món lúc vào hiển thị đúng. Tám tab rộng 40–90 px ở khung thử thay vì 740 px mỗi tab. Đã kiểm bảng đóng khi rời xa và chữ Mục tiêu, Phần thưởng sau sửa.
- [Thử trước 06.02](bang-chung/GD4-06.01/thu-truoc-06.02.json) · Nhiệm vụ ngày và tuần dùng tiến độ mô phỏng, không nhận lại cùng chu kỳ. Mức 2 từ ba sự kiện hạ địch mô phỏng. Mức 3 dùng dữ liệu giả vì nhiệm vụ mẫu chỉ thưởng cấp 2. Quầy chặn súng mẫu cấp 1, cho thêm vào giỏ ở cấp 2 và 3. Mua 23 viên hết 11, bán vật liệu nhận 80.
- [Thử trước 06.03](bang-chung/GD4-06.01/thu-truoc-06.03.json) · Mô phỏng sự kiện rút. Túi 20/20 ô. Hòm tăng 1 lên 2, cộng 300 tiền và 100 XP một lần. Chưa nghiệm thu riêng 06.02–03.
- 834/834 Lune, StyLua, Selene, build hai place, check-places, export-localization đạt. Chỉ dùng Studio PC với hồ sơ giả, không ghi dữ liệu thật. Đã xóa QA05.rbxl.

## CX-049 · 06.01 · 31/12/2026, 01:21 · Đã duyệt

> oke duyệt toàn bộ bản thiết kế và thông số TẠM nhé, bắt đầu triển khai, test lại các mục bị ảnh hưởng và 06.01 trong Studio, cập nhật tiến độ rồi tiếp tục chạy liên tục đi. nhớ xóa các file rbxl dư thừa sau khi test xong nhé.

Áp dụng docs/design/GD4/vien-tro-khoi-dau.md. Thay quyền nhận sau khi chết bằng quà nhiệm vụ một lần và Viện Trợ Chỉ Huy. Kiểm lại 01.01, 01.03, 01.05, 01.07 và 06.01. Không reset dữ liệu.

## 31/12/2026, 01:29 · Đạt theo CX-043

Nhật ký J, ghim HUD, quà một lần và viện trợ đạt. Đã kiểm lại 01.01, 01.03, 01.05 và 01.07. F nhận 17+43 viên, 150 tiền và 50 XP. Mô phỏng hai lần chết sớm và nạp lại hồ sơ cho đúng một bộ 17+23 viên và một băng cá nhân. Tháo 10 viên khóa tách 20 thường, chặn bán đạn khóa, bán súng rỗng được 115. Túi đầy giữ 32 ô. Còn cảnh báo TexturePack 429 thuộc DEV-02. Chưa thử chuyển place thật, trao đổi và hòm xác kiểm tiếp ở nhóm 09 và 11.

[Studio PC cục bộ](bang-chung/GD4-06.01/studio-cx049.json) · Hồ sơ giả. 837/837 Lune, StyLua, Selene, hai build, check-places và export-localization đạt. Chưa thử lưu bền Dev.

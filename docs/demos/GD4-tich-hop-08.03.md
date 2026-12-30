# 08.03 · Độ bền thuốc

Đã duyệt theo CX-043. Nguồn 9c2cb03, nền 9532ddf. [D-112](../design/GD4/co-che-tieu-hao.md). Kiểm điều kiện dùng, tiêu hao, thời gian và tác động lên trạng thái với hồ sơ giả.

**31/12/2026, 01:42 · Tạm dừng theo Tuán tại 08.03 · 41/97 đạt.** Mốc xanh 9532ddf. Đang ghép 9c2cb03, CX-052 cho CT4 và quà dùng chung med_bandage (50 HP). Lune 849/851. Khi tiếp tục, đối chiếu tests/Data.spec.luau dòng 89 (độ bền thuốc) và 302 (chữa hết) với D-112, kiểm tra tương thích hồ sơ cũ, ngưỡng thể lực, chạy lại các cổng và thử Studio. Chưa nghiệm thu 08.03–08.06. Đã dọn QA06.rbxl, còn hai build chuẩn của 08.02.

## Tiếp tục theo CX-053 · Đã duyệt theo CX-043

Codex đối chiếu [danh mục](../design/GD4/danh-muc/do-tieu-hao.md), sổ kinh tế và chỉ số súng GĐ4. Kiểm chuyển mã trên hồ sơ giả, số món, giao dịch, chế tạo, quà, thuốc, quan hệ và hai place. Không sửa bản đồ hay dữ liệu đám mây.

## 31/12/2026, 02:00 · Đạt theo CX-043

CN4 còn 30 cầm máu và hồi đúng 5 HP. Đổi UID khi dùng không trừ túi mới.

[Đo trong Studio](bang-chung/GD4-08.03/studio.json). Hồ sơ giả, gọi UseItem từ client, đo trạng thái server. Tua riêng đồng hồ hiệu ứng ở place trận để đo hết hạn. Chưa thử thiết bị thật hoặc lưu bền Dev.

### Đối chiếu CX-053

- Danh mục chung gồm 540 định nghĩa, 193 từ CatalogGD4. Có 305 mã quầy và công thức, gồm 86 phụ kiện lắp được. Studio thử hàm checkout phía server với túi và ví mới cho từng dòng có người bán. 281/281 thành công ở quan hệ cấp 1. Đối chiếu 483 giá thu mua ngoài đạn và cận chiến với sổ kinh tế. CT4 dùng chung mã med_ct4, giá mua 66, hồi tối đa 50.
- Nguồn vật phẩm GĐ4 dùng ở cả hai place. Bỏ sáu súng mẫu, bỏ đường tạo item_demo_, không mở bán súng theo nhiệm vụ cấp 2. Các khóa cũ trong Catalog model và UploadedIcons chỉ phục vụ hình ảnh. Đèn cũ vẫn đọc theo D-118. Hai kiện nội thất dùng tên khi thiếu ảnh.
- Hồ sơ 3 lên 4 chuyển mã, giữ UID, khóa, đạn, phụ kiện đang gắn. Ô nhanh vượt giới hạn chuyển vào túi nếu đủ chỗ. Phụ kiện rời cũ không xác định được biến thể giữ nguyên để khôi phục, không đoán súng. Thử hồ sơ giả v3 ở trận được M4A1, 4 viên D4-1, CT4 khóa, 0 lỗi và 0 món dư.
- Lỗi trước sửa ở nhịp hồi cuối của CN4 cho 53,28 HP từ 40. Sau sửa 45 HP. Bằng chứng giữ cả hai lần. Studio báo TexturePack HTTP 429, chưa xác nhận hình ảnh toàn bộ tài nguyên. Không publish.
- Lune 854/854, StyLua, Selene, hai build Rojo, check-places và export-localization đạt. Không có tools/validate.luau. Đã dọn QA08.rbxl, giữ cặp build chuẩn.

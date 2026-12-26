# Phiếu demo GĐ6.2-ban-do — Bản đồ và đánh dấu tổ đội

- **Mã task:** `GD6.2-ban-do`
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd6-ban-do`
- **Bản thiết kế:** [BD-1 PC](../design/GD3-ban-do/BD-1-ban-do-lon-pc.png), [BD-2 bản đồ nhỏ](../design/GD3-ban-do/BD-2-ban-do-nho.png), [BD-3 điện thoại](../design/GD3-ban-do/BD-3-ban-do-dien-thoai.png). [Bản vẽ dấu tổ đội](../design/GD6/dau-to-doi.html) chờ duyệt riêng.
- **Trạng thái:** Chờ duyệt

## Mục tiêu

Xác nhận bản đồ đã duyệt hoạt động với Hồ Marlow mới. Chuẩn bị dấu vị trí dùng chung giữa đồng đội theo D-026 và D-051.

## Sẽ làm

- Giữ khung tròn, bắc ở trên và phạm vi 192 stud trên bản đồ nhỏ. Kiểm bản đồ lớn 780 theo bản PC, 296 theo bản điện thoại và phóng đại 2,5 lần theo [GĐ3.7](GD3.7-ban-do-tong-the.md).
- Trên Map1 đang dùng cấu hình Hồ Marlow, đối chiếu vị trí ở ít nhất 3 mốc, 2 điểm rút mở, đường nối ô ảnh và danh sách chú thích. Thử phóng to bằng nút, lăn chuột, chụm 2 ngón và kéo.
- So chấm đỏ với D-025/D-088: chỉ hiện địch thật sự thấy được trên màn hình. Kiểm địch bị địa hình che và địch ở sau lưng.
- Sau khi duyệt hình dấu, thử 2 người cùng đội và 1 người ở phiên độc lập. Dấu tự hết theo số tạm ghi trong cấu hình khi triển khai. GĐ4/GĐ5 cung cấp dữ liệu vùng nhiệm vụ khi sẵn sàng.

## Không làm trong task này

Kinh tế GĐ4, rương kho, menu Dev, nội dung map, tạo place và publish. Không triển khai Luau trong lượt xin duyệt.

## File sẽ sửa

- `MinimapController`, `MapScreen`, `Minimap`, `MapMarks` và cấu hình hiển thị nếu có lỗi đã tái hiện.
- Phím và nút cảm ứng đánh dấu, hợp đồng gửi dấu và kiểm tra phía máy chủ chỉ sau khi hình dấu và điều kiện phát được duyệt.

## Cách xem

1. Chuyển sang nhánh `codex/tiep-quan-gd6-ban-do`. Mở bản vẽ ở đầu phiếu.
2. Khi triển khai được duyệt, đồng bộ Rojo vào place sẵn có. Luồng căn cứ dùng ExtractionDemo (34873), luồng trận dùng Map1 (34872). Xác minh đúng tên project trước khi chấp nhận đồng bộ.
3. Thử trên PC và giả lập ngang trong Studio. Phần thao tác cảm ứng cần kiểm thêm trên điện thoại thật ở bản được Tuán chỉ định.

## Bằng chứng đính trong PR

[Xem ảnh bản vẽ](../design/GD6/dau-to-doi.png). Bản HTML đã được kiểm trên Chrome ở chiều rộng 1280, 844 và 390 px.

Bản vẽ duyệt, ảnh hoặc video Studio so cùng kích thước, thiết bị đã thử, Output và kết quả kiểm mã. Đã nhận diện place căn cứ 132677191436065 ở chế độ Edit. Map1 chưa xuất hiện trong danh sách kết nối.

## Tiêu chí đạt

- [ ] Dấu vị trí đúng ở ít nhất 3 mốc và hiển thị đúng 2 điểm rút. Ảnh không hở mép, không kéo quá biên.
- [ ] Địch ngoài màn hình hoặc bị vật cản che không tạo chấm đỏ.
- [ ] Đồng đội thấy dấu trên cảnh và bản đồ nhỏ. Dấu tự hết và không phát sang tổ đội khác.
- [ ] English và một ngôn ngữ khác vừa màn, chữ hiển thị qua khóa dịch.
- [ ] Output Studio không có lỗi mới. CI xanh.

## Cổng duyệt và bàn giao

| Cổng | Kết quả |
| --- | --- |
| P1 — Nhánh và quyền sở hữu | ĐÃ KIỂM. Gốc `main` 3d4cbff, PR đang mở #183 và #184 thuộc GĐ4. |
| G0 — Duyệt phiếu | CHỜ DUYỆT |
| G1 — Duyệt bản vẽ | ĐÃ DUYỆT cho bản đồ hiện hữu. Dấu tổ đội chờ duyệt. |
| G2 — Kiểm mã và Studio | CHƯA ĐO trong Play. Đã xác minh place căn cứ ở Edit. |
| G3 — Nghiệm thu | CHƯA ĐO |

Điểm dừng là phiếu và bản vẽ để duyệt. Bước tiếp theo là kiểm đường chơi hiện tại trong Studio sau khi qua cổng duyệt. Các tài liệu này có thể hoàn tác bằng revert commit tài liệu trên nhánh của cụm.

# Phiếu demo GĐ6.1-cam-ung-hud — Cảm ứng và HUD

- **Mã task:** `GD6.1-cam-ung-hud`
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd6-cam-ung-hud`
- **Bản thiết kế:** [HUD điện thoại 9b](../design/GD1/GD1.6-9b-hud-dien-thoai.png), [bảng nút 9c](../design/GD1/GD1.6-9c-nut-cam-ung.png), [HUD căn cứ 9d](../design/GD1/GD1.6-9d-hud-can-cu.png), [phiếu HUD PC cập nhật 23/12](GD2.8-hud-hai-ben.md).
- **Trạng thái:** Chờ duyệt

## Mục tiêu

Kiểm lại cụm cảm ứng và HUD đã dựng ở GĐ2 trên bản hiện tại. Sửa lệch bản vẽ và lỗi thao tác tái hiện được.

## Sẽ làm

- Đo bố cục ở vùng chơi 844 × 390 và 749 × 388 theo hồ sơ GĐ2.9, thêm một lượt màn ngang máy tính bảng. Đối chiếu cỡ vùng chạm đã chốt trong bản 9c, các vùng điều khiển và khoảng trống cho ngón vuốt.
- Kiểm đủ đường đi, xoay camera, ngắm, bắn, thay đạn nhanh, kéo chọn cấp đạn, chạy, lăn, tương tác, đổi súng, mở balo, dùng nhanh và hủy. Kiểm lên xe ở căn cứ, tới điểm rút bằng cảm ứng và tùy chọn hỗ trợ ngắm hiện tại.
- Đối chiếu nút đèn cũ với D-117/D-118 và dữ liệu mẫu hiện tại. Ghi nhận nếu còn hiện trong vòng chơi. Việc chuyển đồ mẫu sang bộ thật thuộc GĐ4.
- Đo tốc độ khung hình khi có điện thoại tầm trung. Ghi model thiết bị, vùng chơi, FPS và các đoạn tụt khung hình.

## Không làm trong task này

Kinh tế GĐ4, rương kho, menu Dev, nội dung map, tạo place và publish. Không triển khai Luau trong lượt xin duyệt.

## File sẽ sửa

- `TouchController`, `CombatHudController`, `src/Client/UI/Touch/`, HUD và cấu hình cảm ứng liên quan nếu tái hiện sai bản đã duyệt. Ghi lỗi và danh sách tệp chính xác trước khi sửa.
- [Phiếu GĐ2.9](GD2.9-dieu-khien-cam-ung.md) ghi lần chạy giả lập trước và các mục còn thiếu.

## Cách xem

1. Chuyển sang nhánh `codex/tiep-quan-gd6-cam-ung-hud`. Mở bản vẽ ở đầu phiếu.
2. Khi triển khai được duyệt, đồng bộ Rojo vào place sẵn có. Luồng căn cứ dùng ExtractionDemo (34873), luồng trận dùng Map1 (34872). Xác minh đúng tên project trước khi chấp nhận đồng bộ.
3. Thử trên PC và giả lập ngang trong Studio. Phần thao tác cảm ứng cần kiểm thêm trên điện thoại thật ở bản được Tuán chỉ định.

## Bằng chứng đính trong PR

Bản vẽ duyệt, ảnh hoặc video Studio so cùng kích thước, thiết bị đã thử, Output và kết quả kiểm mã. Đã nhận diện place căn cứ 132677191436065 ở chế độ Edit. Map1 chưa xuất hiện trong danh sách kết nối.

## Tiêu chí đạt

- [ ] Chơi hết một vòng PvE bằng cảm ứng, từ lên xe đến rút. Có kết quả giả lập và điện thoại thật ghi riêng.
- [ ] Kéo trên bảng chọn đạn hoặc cửa sổ đang mở giữ nguyên góc camera. Thả trong vùng cấp đạn thực hiện đúng một lượt thay đạn.
- [ ] So hai ảnh HUD căn cứ và trận với bản vẽ cùng vùng chơi. Dùng chuột bàn phím vẫn được khi quay về PC.
- [ ] English và một ngôn ngữ khác vừa màn, chữ hiển thị qua khóa dịch.
- [ ] Output Studio không có lỗi mới. CI xanh.

## Cổng duyệt và bàn giao

| Cổng | Kết quả |
| --- | --- |
| P1 — Nhánh và quyền sở hữu | ĐÃ KIỂM. Gốc `main` 3d4cbff, PR đang mở #183 và #184 thuộc GĐ4. |
| G0 — Duyệt phiếu | CHỜ DUYỆT |
| G1 — Duyệt bản vẽ | ĐÃ DUYỆT cho các màn hiện hữu |
| G2 — Kiểm mã và Studio | CHƯA ĐO trong Play. Đã xác minh place căn cứ ở Edit. |
| G3 — Nghiệm thu | CHƯA ĐO |

Điểm dừng là phiếu và bản vẽ để duyệt. Bước tiếp theo là kiểm đường chơi hiện tại trong Studio sau khi qua cổng duyệt. Các tài liệu này có thể hoàn tác bằng revert commit tài liệu trên nhánh của cụm.

## Bàn giao

Tuán giao nguyên văn:

> Tiếp quản mảng giao diện người chơi GĐ6. Kéo main, đọc docs/TIEN-DO.md, mục GĐ6 trong docs/ke-hoach-trien-khai.md và bản vẽ liên quan. Làm theo từng cụm: cảm ứng/HUD, bản đồ, cài đặt, phản hồi chiến đấu. Bắt đầu với các màn đã có bản vẽ duyệt, đồng thời chuẩn bị bản vẽ cho màn mới. Mỗi cụm một nhánh codex/tiep-quan-gd6-\* và một PR. Kinh tế GĐ4, rương kho và menu Dev do máy chính giữ. Dùng place Studio có sẵn, không tạo thêm .rbxl, không tự merge hay publish.

| Vai | Phạm vi |
| --- | --- |
| Codex phiên này | Giao diện người chơi GĐ6, triển khai từng cụm |
| Máy chính | Kinh tế GĐ4, rương kho và menu Dev |
| Tuán | Duyệt phiếu, bản vẽ và PR |

Ghi lời giao tại phiếu trong lúc PR #183 và #184 cùng sửa `docs/TIEN-DO.md` và `docs/design/quyet-dinh-moi.md`. Chuyển vào sổ quyết định và cập nhật tiến độ tập trung sau khi các tệp được bàn giao.

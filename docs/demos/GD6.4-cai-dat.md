# Phiếu demo GĐ6.4-cai-dat — Màn cài đặt

- **Mã task:** `GD6.4-cai-dat`
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd6-cai-dat`
- **Bản thiết kế:** Chờ duyệt [bản vẽ cài đặt](../design/GD6/cai-dat.html), theo D-027 và D-061.
- **Trạng thái:** Chờ duyệt

## Mục tiêu

Cho người chơi chỉnh điều khiển, âm thanh, ngôn ngữ và phản hồi chiến đấu trong cùng một màn.

## Sẽ làm

- Vẽ ở 1280 × 720 trên PC và 844 × 390 trên điện thoại ngang. Một mục được chọn mỗi lần. Vùng chạm đề xuất tối thiểu 44 × 44 px, nhãn dài được xuống dòng. Có ví dụ Việt, Anh và Đức.
- Điều khiển gồm độ nhạy khi ngắm và đổi phím trên PC. Âm thanh có 4 thanh riêng: hiệu ứng, môi trường, giao diện, nhạc. Giao diện có ngôn ngữ và 2 công tắc cho số sát thương, dấu chỉ hướng.
- Vẽ trạng thái chọn ngôn ngữ, đang chờ phím, phím đã dùng, trang cuộn và lưu lỗi. Mở từ màn người chơi trong căn cứ và trận. Xác nhận cách mở, quy tắc phím trùng và nơi lưu trước khi viết code.

## Không làm trong task này

Kinh tế GĐ4, rương kho, menu Dev, nội dung map, tạo place và publish. Không triển khai Luau trong lượt xin duyệt.

## File sẽ sửa

- Sau khi duyệt, thêm màn và controller cài đặt, dùng lại hệ nhập, module dịch, cấu hình âm thanh và hồ sơ người chơi theo brief đã chốt.
- Mục âm lượng nhạc dùng với nhạc căn cứ khi nguồn nhạc GĐ6.3 được duyệt.

## Cách xem

1. Chuyển sang nhánh `codex/tiep-quan-gd6-cai-dat`. Mở bản vẽ ở đầu phiếu.
2. Khi triển khai được duyệt, đồng bộ Rojo vào place sẵn có. Luồng căn cứ dùng ExtractionDemo (34873), luồng trận dùng Map1 (34872). Xác minh đúng tên project trước khi chấp nhận đồng bộ.
3. Thử trên PC và giả lập ngang trong Studio. Phần thao tác cảm ứng cần kiểm thêm trên điện thoại thật ở bản được Tuán chỉ định.

## Bằng chứng đính trong PR

[Xem ảnh bản vẽ](../design/GD6/cai-dat.png). Bản HTML đã được kiểm trên Chrome ở chiều rộng 1280, 844 và 390 px.

Bản vẽ duyệt, ảnh hoặc video Studio so cùng kích thước, thiết bị đã thử, Output và kết quả kiểm mã. Đã nhận diện place căn cứ 132677191436065 ở chế độ Edit. Map1 chưa xuất hiện trong danh sách kết nối.

## Tiêu chí đạt

- [ ] Mỗi thanh âm lượng chỉ đổi kênh tương ứng. Cả 2 công tắc đổi đúng hiệu ứng đã chọn.
- [ ] Phím bị trùng có phản hồi rõ ràng. Cài đặt còn đúng sau khi vào lại theo quy tắc được duyệt.
- [ ] Trên điện thoại ngang, cuộn tới được hàng cuối và đóng được màn.
- [ ] English và một ngôn ngữ khác vừa màn, chữ hiển thị qua khóa dịch.
- [ ] Output Studio không có lỗi mới. CI xanh.

## Cổng duyệt và bàn giao

| Cổng | Kết quả |
| --- | --- |
| P1 — Nhánh và quyền sở hữu | ĐÃ KIỂM. Gốc `main` 3d4cbff, PR đang mở #183 và #184 thuộc GĐ4. |
| G0 — Duyệt phiếu | CHỜ DUYỆT |
| G1 — Duyệt bản vẽ | CHỜ DUYỆT |
| G2 — Kiểm mã và Studio | CHƯA ĐO trong Play. Đã xác minh place căn cứ ở Edit. |
| G3 — Nghiệm thu | CHƯA ĐO |

Điểm dừng là phiếu và bản vẽ để duyệt. Bước tiếp theo là kiểm đường chơi hiện tại trong Studio sau khi qua cổng duyệt. Các tài liệu này có thể hoàn tác bằng revert commit tài liệu trên nhánh của cụm.

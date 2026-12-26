# Phiếu demo GĐ6.2-phan-hoi-chien-dau — Phản hồi chiến đấu

- **Mã task:** `GD6.2-phan-hoi-chien-dau`
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd6-phan-hoi-chien-dau`
- **Bản thiết kế:** Chờ duyệt [bản vẽ phản hồi chiến đấu](../design/GD6/phan-hoi-chien-dau.html), theo D-025, D-026, D-027, D-088.
- **Trạng thái:** Chờ duyệt

## Mục tiêu

Hiển thị sát thương xác nhận và hướng nguy hiểm trong trận. Bảo toàn vùng nhìn và cụm nút cảm ứng.

## Sẽ làm

- Vẽ các trạng thái ở 1280 × 720 và 844 × 390: đánh trúng, bị bắn từ ngoài màn hình, nghe tiếng súng, hai hướng tới gần nhau và tắt từng nhóm hiệu ứng. Vị trí và thời gian tồn tại là số đề xuất trong bản vẽ, chờ xác nhận.
- Số sát thương từ kết quả bắn máy chủ. Thanh máu hiện ngắn trên lính và quái khi bị trúng. Kiểm mục tiêu đang thấy, khuất và nguồn bắn phía sau. Giữ phân biệt dấu hướng viên đạn và hướng tiếng súng bằng hình.
- Ghép hai công tắc ở cụm cài đặt. GĐ6.3 còn cần tiếng súng xa/gần, âm thanh riêng của quái, âm thanh môi trường và nhạc căn cứ. Nguồn âm và phối âm có phiếu riêng trước khi tích hợp.

## Không làm trong task này

Kinh tế GĐ4, rương kho, menu Dev, nội dung map, tạo place và publish. Không triển khai Luau trong lượt xin duyệt.

## File sẽ sửa

- Sau khi duyệt, thêm phần hiển thị và controller phản hồi dùng kết quả Combat từ máy chủ. Dùng lại các cấu hình và hệ dịch đang có.
- Giữ riêng dấu nghi ngờ/phát hiện AI và các nhánh PvP cho tới khi có dữ liệu và đủ điều kiện thử.

## Cách xem

1. Chuyển sang nhánh `codex/tiep-quan-gd6-phan-hoi-chien-dau`. Mở bản vẽ ở đầu phiếu.
2. Khi triển khai được duyệt, đồng bộ Rojo vào place sẵn có. Luồng căn cứ dùng ExtractionDemo (34873), luồng trận dùng Map1 (34872). Xác minh đúng tên project trước khi chấp nhận đồng bộ.
3. Thử trên PC và giả lập ngang trong Studio. Phần thao tác cảm ứng cần kiểm thêm trên điện thoại thật ở bản được Tuán chỉ định.

## Bằng chứng đính trong PR

[Xem ảnh bản vẽ](../design/GD6/phan-hoi-chien-dau.png). Bản HTML đã được kiểm trên Chrome ở chiều rộng 1280, 844 và 390 px.

Bản vẽ duyệt, ảnh hoặc video Studio so cùng kích thước, thiết bị đã thử, Output và kết quả kiểm mã. Đã nhận diện place căn cứ 132677191436065 ở chế độ Edit. Map1 chưa xuất hiện trong danh sách kết nối.

## Tiêu chí đạt

- [ ] Bắn hụt không sinh số sát thương. Bắn trúng hiển thị đúng số đã xác nhận. Thanh máu trên đầu dùng cho lính và quái.
- [ ] Hướng đúng khi nguồn ở trước, sau, trái và phải. Đi bộ và chạy không sinh dấu âm thanh.
- [ ] Cả 2 công tắc tác động độc lập. Trên điện thoại không che tâm ngắm, cần và nút.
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

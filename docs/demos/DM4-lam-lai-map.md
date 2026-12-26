# Phiếu demo DM4: làm lại toàn bộ map Hồ Marlow

- **Mã task:** DM4
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-zztglf`
- **Bản thiết kế đã duyệt:** kế hoạch [Plan làm lại toàn bộ map Hồ Marlow](https://claude.ai/artifact/8dvrnqomudvz9qUAZWn7ac) (Tuán duyệt 25/12/2026). Mặt bằng tổng [Mặt bằng tổng Hồ Marlow](https://claude.ai/artifact/3CizFsX8jh64MrWBkN9zmf) (Tuán duyệt 25/12/2026).
- **Trạng thái:** Đã duyệt (25/12/2026, theo kế hoạch). Chưa dựng gì trong Studio trước khi Tuán duyệt mặt bằng tổng.

## Mục tiêu
Map trận mới, dựng từ nền trống theo bộ phong cách `faceted-clay-daylight@0.2.0`: nhà và sân chơi được, mỗi điểm ra đúng loại nơi, trại lính và ổ quái là nơi thật.

## Sẽ làm
- Chặng 0: đo map cũ, gom công cụ vào `tools/map-rework/`.
- Chặng 1: mặt bằng tổng tới từng nhà, phòng và món đồ (`tools/map-rework/bo-cuc/`), Tuán duyệt một lần.
- Chặng 2 đến 5: tải 97 model và các ô nền lên game Dev; dựng nền, nước, đường, đồi, 17 điểm, 8 trại, 7 ổ quái, rừng và chỗ nấp trong place Map Test 1.
- Chặng 6: kiểm cả map, điểm dừng 1 (Tuán đi một vòng).
- Chặng 7: sửa theo góp ý, đặt lớp game, điểm dừng 2 (Tuán chơi một trận).
- Chặng 8: đưa thành map trận của game Dev khi Tuán gõ lệnh publish.

Luật dựng có số đo:
- Lối trong nhà từ 6 stud, cửa từ 5, phòng nhỏ nhất 16 x 16, giữa phòng có khoảng trống 12 x 12.
- Mỗi điểm có lính trong nhà và ngoài sân, đứng theo toán.
- Trại và ổ quái cách mép đường 40 đến 70 stud (TẠM), có vật chắn giữa trại và đường.
- Ngân sách điện thoại (TẠM): 12.000 part, 300 nghìn tam giác trong tầm nhìn, nền dưới 150 nghìn tam giác, 1.000 MB, 30 khung hình mỗi giây.

## Không làm trong task này
Ban đêm; item, súng, giáp, icon; thêm bớt điểm, cầu, đổi hình hồ hay cỡ map; tầng hai và chỗ leo cao; sửa Map1 hay map gốc; phát hành công khai.

## File sẽ sửa
`tools/map-rework/`, phiếu này. Ở chặng 7 và 8: `src/Shared/Config/{Map08,Map08Sites,RaidMaps,Places}.luau`, `tests/`.

## Cách xem (Tuán tự làm)
1. Mở trang mặt bằng tổng, bấm từng nơi, xem ảnh dựng thử và bật các lớp.
2. Sau chặng 6: mở place Map Test 1, bấm Play, đi hết các đường lớn và vào nhà ở từng điểm.
3. Sau chặng 7: chơi một trận từ điểm vào tới điểm rút.

## Bằng chứng đính trong PR
Kết quả tự kiểm của `tools/map-rework/bo-cuc/`, ảnh dựng thử; từ chặng 3 thêm ảnh chụp Studio và số đo tải.

## Giả thuyết cần thử
- Đi trên đường vẫn thấy có nơi để rẽ vào mà không bị bắn từ xa.
- Đánh nhau trong nhà không bị camera kẹt với mức thoáng mới.

## Tiêu chí đạt
- [ ] Mọi cửa và lối đi thông với thân người 2 stud, đo trong Studio
- [ ] Mọi phòng đạt số ở mục "Sẽ làm"
- [ ] Mỗi điểm có một mốc nhận ra từ xa, không còn mảnh kiểu cũ
- [ ] Số đo tải nằm trong ngân sách đã chốt
- [ ] Tuán chơi trọn một trận từ vào đến rút
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

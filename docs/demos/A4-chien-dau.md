# Phiếu demo A4: chiến đấu (kèm hợp đồng đợt 2)

- **Mã task:** A4
- **Người làm:** Claude
- **Nhánh:** `claude/a4-hop-dong-chien-dau`
- **Bản thiết kế đã duyệt:** docs/design/ui-chang-a.png (màn 1: thanh máu, tâm ngắm, ô vũ khí)
- **Trạng thái:** Đã duyệt (kế hoạch chặng A, Tuán duyệt 16/12; ngoại lệ chặng A trong CLAUDE.md)

## Mục tiêu
Bắn súng mẫu, đánh dao, mất máu, chết; server quyết định trúng trượt. Kèm hợp đồng chung đợt 2 (kiểu dữ liệu, Remote, dữ liệu mẫu) để A5, A6 dùng.

## Sẽ làm
- Hợp đồng v1: `Contracts/Types` (vật phẩm, vũ khí, kẻ địch, bảng tỉ lệ, túi đồ), `Contracts/Remotes`; dữ liệu mẫu chặng A trong `Data/`.
- Logic thuần có test: túi đồ (chống mất, nhân đôi đồ), sát thương, độ lệch, bốc đồ, giới hạn tần suất.
- Súng mẫu: 25 sát thương, 600 phát/phút, băng 30, thay đạn 2,2 giây (lấy đạn trong balo), đạn bay 600 stud/giây, vệt đạn, không rơi.
- Độ lệch: đứng 0,5°, đi 1,5°, chạy nhanh 4°; ngắm (giữ chuột phải) giảm một nửa, camera gần lại, đi chậm 40%; bắn liên tục tản thêm, có giật. Tâm ngắm to nhỏ đúng theo độ lệch.
- Dao (phím 3): 35 sát thương, tầm 5 stud, 0,6 giây một nhát. Phím 1, 2 chọn súng.
- Máu 100, không tự hồi; trúng đầu +50%; vật nấp chặn đạn; đang lăn né thì đạn và đòn không trúng.
- Hình nộm xám trước điểm vào trận, hồi đầy máu sau 3 giây không bị bắn.
- Chừa khung trạng thái xấu (CombatService.applyStatus).

## Không làm trong task này
Kẻ địch (A5), lục đồ và màn balo (A6), màn chết (A7), mô hình súng trên tay, âm thanh.

## Cách xem (Tuán tự làm)
1. `git checkout claude/a4-hop-dong-chien-dau`, bật Rojo, bấm Play.
2. Hình nộm đứng trước mặt. Bắn: thấy vệt đạn, tâm ngắm lóe đỏ khi trúng; ô góc dưới phải giảm số đạn.
3. Giữ chuột phải: camera gần lại, tâm ngắm nhỏ lại. Chạy (Shift) mà bắn: tâm ngắm to ra.
4. Bấm R: chữ "Đang thay đạn" và thanh cam, xong thì băng đầy, đạn trong balo giảm.
5. Đứng sau vật nấp thấp bắn qua: đạn chạm vật nấp thì dừng.
6. Phím 3 rồi bấm chuột trái sát hình nộm: dao trúng.

## Bằng chứng đính trong PR
Ảnh Studio lúc bắn hình nộm; output `lune run tests/run`.

## Giả thuyết cần thử
Đạn do server tự bay có tạo cảm giác trễ khi bắn không.

## Tiêu chí đạt
- [ ] Bắn, ngắm, thay đạn, đổi vũ khí, dao đúng như trên
- [ ] Tâm ngắm to khi chạy, nhỏ khi ngắm
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

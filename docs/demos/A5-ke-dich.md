# Phiếu demo A5: kẻ địch

- **Mã task:** A5
- **Người làm:** Claude
- **Nhánh:** `claude/a5-ke-dich` (tách từ `claude/a4-hop-dong-chien-dau`)
- **Trạng thái:** Đã duyệt (kế hoạch chặng A, Tuán duyệt 16/12)

## Mục tiêu
Map có lính và quái hoang; chúng thấy, nghe, đuổi, bắn, cắn người chơi và để lại xác.

## Sẽ làm
- Lính: máu 100, súng mẫu nhưng lệch thêm 5° và bắn 0,7 giây một phát (thông số tạm), không hết đạn. Quái: máu 80, cắn 20, chạy 16 stud/giây (nhanh hơn người chơi đi bộ 12).
- Vùng nhìn 50 stud, nón 90°, bị vật cản che; ban đêm lính nhìn ngắn đi 40%, quái không.
- Nghe tiếng súng của người chơi trong 80 stud: đi tới gần chỗ đó, lệch ngẫu nhiên tới 10 stud. Không nghe bước chân.
- Chưa thấy ai: lính đi tuần quanh chỗ đứng (14 stud), quái lang thang quanh chỗ của nó (18 stud).
- Thấy người chơi: quái lao vào cắn; lính đứng giữ chỗ, gọi lính khác trong 30 stud, quay người 0,6 giây rồi bắn. Mất dấu 8 giây thì quay về.
- Trại lớn 5 lính, trại nhỏ 2 lính, mỗi chỗ quái 2 con. Không hồi sinh. Chết để lại xác (lục ở A6).
- Lính và quái không bắn nhau (chừa khung). Tìm đường bằng bộ tìm đường của Roblox.

## Không làm trong task này
Trùm, lính và quái đánh nhau, mô hình thật, hoạt ảnh, âm thanh.

## Cách xem (Tuán tự làm)
1. `git checkout claude/a5-ke-dich`, bật Rojo, bấm Play. Output có dòng "Kẻ địch: N lính, M quái".
2. Đi về phía trại lớn (giữa phía bắc map). Lính thấy bạn thì đứng lại, vài lính khác kéo tới, rồi bắn.
3. Bắn một phát ở xa trại: lính quanh đó đi về phía tiếng súng.
4. Tới chỗ quái: chúng lao vào cắn, máu giảm 20 mỗi lần.
5. Hạ một con: xác nằm lại.

## Bằng chứng đính trong PR
Ảnh Studio lúc đánh nhau với lính hoặc quái.

## Giả thuyết cần thử
Lính gọi đồng bọn rồi bắn có tạo cảm giác căng thẳng mà vẫn né được bằng vật nấp và lăn không.

## Tiêu chí đạt
- [ ] Lính và quái làm đúng như trên
- [ ] Không kẹt vào vật cản quá lâu
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

# Phiếu demo GĐ3.11: server tự kiểm thể lực khi lăn né

- **Mã task:** GĐ3.11 (sửa lỗi P2 tìm thấy ở lượt rà soát code 23/12)
- **Người làm:** Claude
- **Nhánh:** `claude/gd3-the-luc-server`
- **Trạng thái:** Đã duyệt (sửa lỗi, không đổi luật)

## Mục tiêu
Client bị sửa không lăn né liên tục để đạn và đòn không trúng được nữa.

## Sẽ làm
Server giữ số thể lực riêng cho lăn né (`Util/RollGuard`): mỗi lần lăn trừ đúng số như máy người chơi, còn lại hồi hết tốc độ. Không đủ thì lần lăn đó không né được đòn. Người chơi thật không bị ảnh hưởng.

## Không làm trong task này
Kiểm chạy nhanh, tốc độ đi, trọng lượng ở server (để GĐ7, khi có PvP).

## Cách xem (Tuán tự làm)
Lăn liên tục tới khi hết thể lực, chờ hồi rồi lăn tiếp: mọi thứ như cũ.

## Tiêu chí đạt
- [ ] Lăn né như cũ, không lần nào bị trúng đòn oan
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

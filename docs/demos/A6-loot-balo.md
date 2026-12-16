# Phiếu demo A6: nhặt đồ và balo

- **Mã task:** A6
- **Người làm:** Claude
- **Nhánh:** `claude/a6-loot-balo` (tách từ `claude/a5-ke-dich`)
- **Bản thiết kế đã duyệt:** docs/design/ui-chang-a.png (màn 1: ô dùng nhanh, thanh tiến trình; màn 2 và 3: màn lục đồ)
- **Trạng thái:** Đã duyệt (kế hoạch chặng A, Tuán duyệt 16/12)

## Mục tiêu
Lục rương và xác, chuyển đồ giữa vật chứa và balo, trang bị, vứt và nhặt lại, dùng băng và nước từ ô dùng nhanh.

## Sẽ làm
- Vật chứa: thùng gỗ ở các trại (trại lớn 3 thùng, bảng tỉ lệ tốt hơn; trại nhỏ 1 thùng), 8 thùng rải rác, xác lính, xác quái. Viền cam chỉ hiện khi vật nằm trong vùng nhìn rõ và không bị che; đã lục hết thì viền xám. Rương đã lục không ra đồ mới.
- Mở: đứng gần (7 stud), quay về phía vật, bấm F; chờ 1,5 giây có thanh tiến trình dưới tâm ngắm, phải đứng yên, vẫn bị đánh. Rồi mở màn chuyển đồ; đi xa quá 10 stud thì tự đóng.
- Màn lục đồ: trái là trang bị (balo, súng 1, súng 2, dao) và các ô balo, giữa là thông tin món, phải là vật chứa. Lấy (F), Lấy hết, Bỏ vào, Trang bị, Tháo, Vứt, gán ô dùng nhanh. Tab mở màn balo khi không lục gì.
- Balo: mỗi món một ô; không balo 6 ô, balo mẫu thêm 14 ô và 15 kg sức mang; đạn chồng 60 viên một ô. Trọng lượng thật đổi tốc độ và thể lực (A2).
- Xác lính có súng mẫu (băng rỗng) và 10 đến 25 viên đạn; xác quái có thịt, da, xương, răng.
- 4 ô dùng nhanh, phím 4 đến 7. Băng cá nhân hồi 30 máu trong 3 giây, nước tăng lực hồi 40 thể lực trong 2 giây; đang dùng thì đi chậm; chạy nhanh, lăn, bắn, đổi vũ khí thì ngắt; trúng đòn không ngắt.
- Vứt đồ ra đất trước mặt; bấm F gần đó để nhặt lại.
- Bộ đồ mẫu lúc vào trận: súng mẫu, balo mẫu, dao, 90 viên, 2 băng, 2 nước, 2 món loot.
- Server giữ toàn bộ túi đồ; mọi lệnh được server kiểm. Test Lune chống mất và nhân đôi đồ.

## Không làm trong task này
Icon vật phẩm (giai đoạn làm đẹp), kéo thả, kho và cửa hàng, rút và chết (A7).

## TẠM, cần Tuán xem khi chơi thử
- Món đồ bị trừ ngay khi bắt đầu dùng; bị ngắt thì phần tác dụng còn lại mất. Thiết kế chưa nói điều này.

## Cách xem (Tuán tự làm)
1. `git checkout claude/a6-loot-balo`, bật Rojo, bấm Play.
2. Tab: màn balo mở, thấy bộ đồ mẫu (9 / 20 ô... tùy số món), trọng lượng ở dưới. Chọn một món: cột giữa hiện thông tin và nút.
3. Tới thùng gỗ gần nhất: viền cam khi thấy, gợi ý "F Lục Thùng gỗ". Bấm F, đứng yên 1,5 giây: màn lục đồ mở. Lấy hết.
4. Bấm 4: dùng băng cá nhân, thanh tiến trình, máu tăng dần (nếu đã mất máu).
5. Tab, chọn một món, Vứt: khối nhỏ nằm trước mặt; F để nhặt lại.
6. Hạ một lính, lục xác: có súng mẫu và đạn.

## Bằng chứng đính trong PR
Ảnh màn lục đồ; output `lune run tests/run`.

## Tiêu chí đạt
- [ ] Lục, chuyển đồ, trang bị, vứt, nhặt, dùng đồ đúng như trên
- [ ] Không mất, không nhân đôi đồ
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

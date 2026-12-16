# Phiếu demo A7: rút, chết, mini map, tổng kết

- **Mã task:** A7
- **Người làm:** Claude
- **Nhánh:** `claude/a7-rut-chet-tong-ket` (tách từ main sau khi merge A6)
- **Bản thiết kế đã duyệt:** docs/design/ui-chang-a.png (màn 1: đồng hồ rút giữa trên, mini map góc trên phải; màn 4: màn sau trận)
- **Trạng thái:** Đã duyệt (kế hoạch chặng A, Tuán duyệt 16/12)

## Mục tiêu
Khép vòng một trận: vào trận, lục, đánh, rồi rút hoặc chết, xem tổng kết, vào trận mới. Đây là trận trọn vẹn đầu tiên của chặng A.

## Sẽ làm
- Hai vòng rút cố định (bán kính 6 stud). Đứng trong vòng đủ 10 giây thì tự rút; đồng hồ đếm ngược giữa phía trên ("Đang rút 6,4"). Ra khỏi vòng thì tắt và đếm lại từ đầu. Trong lúc chờ vẫn bắn, đánh và bị đánh như thường.
- Rút: giữ toàn bộ đồ, nhân vật rời map, hiện màn "RÚT THÀNH CÔNG".
- Chết (hết máu là chết ngay): mất hết đồ trừ dao, nhân vật nằm lại, sau 2 giây hiện màn "BẠN ĐÃ CHẾT" chữ đỏ, dòng "Mất toàn bộ đồ, trừ dao". Không tự hồi sinh giữa trận.
- Thoát game giữa trận tính là chết (chặng A không lưu gì nên chỉ ghi log).
- Mini map góc trên phải: nhìn từ trên xuống, vật cản và vật nấp cố định, khung trại lớn, điểm rút (tròn xanh lá), khu nhiệm vụ (vuông cam), chấm trắng có mũi chỉ hướng nhìn là người chơi. Không hiện kẻ địch, rương, trại nhỏ (trại nhỏ đổi chỗ mỗi trận).
- Màn tổng kết: nền đen, thời gian trận, số địch đã hạ, giá trị đồ mang về (chết thì 0), dòng kinh nghiệm chừa khung. Nút "Vào trận mới": map dựng lại với khu ngẫu nhiên mới, kẻ địch mới, trời lại buổi sáng, điểm vào ngẫu nhiên, bộ đồ mẫu.
- Hợp đồng đợt 3 (chỉ thêm, không tăng version): kiểu `RaidStatus`, `RaidSummary`; Remote `NewRaid`, `ExtractState`, `RaidEnded`, `RaidStarted`.
- Logic thuần trong `Util/Raid` có test Lune: vòng rút, đếm 10 giây và đếm lại, mất đồ khi chết, số liệu tổng kết.

## Không làm trong task này
Kinh nghiệm và cấp (chỉ chừa khung), ngã gục chờ cứu, xác người chơi lục được, vào lại trận đang chơi, kho đồ giữa các trận (chặng B), đói và khát (A8).

## TẠM, cần Tuán xem khi chơi thử
- "Giá trị đồ mang về" tính tổng giá trị mọi thứ đang mang khi rút, gồm cả bộ đồ mẫu (súng 300, balo 80...), không chỉ đồ nhặt được. Thiết kế chưa nói rõ.
- Màn chết hiện sau 2 giây, màn rút sau 0,5 giây (`Config/Raid`).
- Nhiều người cùng server: map chỉ dựng lại khi không còn ai đang trong trận; người vào sau dùng lại map hiện có. Chặng A thử một người.

## Cách xem (Tuán tự làm)
1. `git checkout claude/a7-rut-chet-tong-ket`, `git pull`, bật Rojo, bấm Play.
2. Góc trên phải có mini map; tam giác trắng quay theo chuột. Hai chấm xanh lá là điểm rút.
3. Đi tới chấm xanh gần nhất, đứng trong vòng tròn trên đất: "Đang rút" đếm từ 10. Bước ra: đồng hồ tắt. Vào lại: đếm từ 10.
4. Đứng đủ 10 giây: màn "RÚT THÀNH CÔNG", số địch đã hạ, giá trị đồ.
5. Bấm "Vào trận mới": vào ở điểm ngẫu nhiên, đủ bộ đồ mẫu, trời sáng.
6. Đi vào trại lính cho bị bắn chết: nhân vật ngã, sau 2 giây màn "BẠN ĐÃ CHẾT" chữ đỏ, giá trị 0. Tab không mở balo khi đang ở màn này.

## Bằng chứng đính trong PR
Ảnh đồng hồ rút và mini map, ảnh màn tổng kết; output `lune run tests/run`.

## Giả thuyết cần thử
- 10 giây đứng trong vòng rút có đủ căng khi có địch gần không?
- Mini map ít chi tiết có đủ để tìm đường tới điểm rút không?

## Tiêu chí đạt
- [ ] Rút đúng sau 10 giây trong vòng, ra khỏi vòng thì đếm lại
- [ ] Chết: mất hết đồ trừ dao, không tự hồi sinh, hiện màn chết
- [ ] Màn tổng kết đúng số địch đã hạ; vào trận mới được nhiều lần liên tiếp
- [ ] Mini map đúng vị trí và hướng, không hiện địch hay rương
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

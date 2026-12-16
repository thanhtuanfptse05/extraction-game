# Phiếu demo A1: Thử tầm nhìn giới hạn

- **Mã task:** A1
- **Người làm:** Claude
- **Nhánh:** `claude/a1-tam-nhin`
- **Brief:** không có
- **Bản thiết kế đã duyệt:** không cần (không có UI, không có model; chỉ khối xám tạm)
- **Trạng thái:** Đã duyệt (Tuán, 2026-12-16)

## Mục tiêu
Thử xem Roblox làm được tầm nhìn giới hạn đúng như thiết kế (bản giao phần 1, D-005) hay không, trước khi dựng các phần dựa vào nó. Xong việc này bạn đi trong một bãi thử xám và thấy: phía trước rõ, quanh người một vòng nhỏ, bên ngoài tối dần, sau tường tối hẳn và kẻ địch nấp sau tường bị ẩn.

## Sẽ làm
Cách làm (cần thử thật mới biết đạt không):
- Thế giới tối như ban đêm. Nhân vật mang ba nguồn sáng có đổ bóng, bóng do tường tạo ra chính là mảng tối sau vật cản:
  - một đèn hình nón chiếu phía trước mặt: vùng nhìn rõ;
  - một đèn tròn nhỏ quanh thân: vòng nhìn thấy sát người;
  - một đèn tròn rộng và yếu: bên ngoài tối dần theo khoảng cách, vật đang chạy còn nhận ra.
- Vật động (khối di chuyển thay cho kẻ địch) nằm sau vật cản so với nhân vật thì ẩn hẳn: kiểm tra bằng tia từ đầu nhân vật tới vật, 10 lần mỗi giây.
- Vùng nhìn tính từ nhân vật, không tính từ camera.
- Mọi con số để trong `Config/Vision.luau`, ghi rõ là tạm. Giá trị ban đầu: nhìn rõ 60 stud (mức tối đa Roblox cho một đèn), nón 70 độ, vòng quanh thân 8 stud, đèn rộng sáng 15% so với đèn nón.
- Bãi thử xám dựng bằng code, chỉ bật khi chạy trong Studio: sàn 200 x 200 stud, 4 bức tường cao 12 stud, 3 vật nấp thấp 3 stud, 2 khối đứng yên, 2 khối chạy đi chạy lại (lúc qua sau tường, lúc ra chỗ trống).
- Phần tính toán thuần (điểm có trong nón không, độ sáng theo khoảng cách) tách riêng và có test Lune.

## Không làm trong task này
- Camera sau lưng, nhân vật quay theo camera, chạy nhanh, lăn né, tắt nhảy: để A2. Ở A1 dùng camera và di chuyển mặc định của Roblox, nên nhân vật quay theo hướng đi chứ chưa theo camera.
- Ngày và đêm, nguồn sáng trên map: để A3. A1 luôn tối.
- Kẻ địch thật, viền sáng của đồ: để A5, A6.
- Chống gian lận cho vùng nhìn (chỉ cần khi có PvP).

## File sẽ sửa
- `src/Client/Controllers/VisionController.luau` (mới)
- `src/Server/Services/VisionTestSceneService.luau` (mới, bãi thử xám)
- `src/Shared/Config/Vision.luau` (mới)
- `src/Shared/Util/VisionMath.luau` (mới), `tests/VisionMath.spec.luau` (mới)
- `docs/demos/bang-chung/A1/` (ảnh)

## Cách xem (Tuán tự làm)
1. `git fetch`, `git checkout claude/a1-tam-nhin`, `rojo serve`.
2. Studio, Baseplate, Connect Rojo, Play.
3. Thấy bãi thử tối, trước mặt sáng hình nón, quanh chân một vòng sáng nhỏ.
4. Đi tới sau một bức tường rồi nhìn ra: phía bên kia tường tối hẳn; khối đang chạy ở sau tường không thấy, ra khỏi tường thì hiện lại.
5. Quay lưng lại khối đang chạy ở xa: vẫn lờ mờ nhận ra nó chuyển động; khối đứng yên ở xa gần như không thấy.

## Bằng chứng đính trong PR
- 2 ảnh Studio: nhìn ra chỗ trống, và đứng sau tường.
- CI xanh.

## Giả thuyết cần thử
Tầm nhìn tối và mảng tối sau vật cản tạo căng thẳng thú vị, hay chỉ gây khó chịu? (câu 1 ở phần 5 của lộ trình)

## Tiêu chí đạt
- [ ] Phía trước nhìn rõ, quanh thân có vòng nhỏ, bên ngoài tối dần
- [ ] Sau tường thành mảng tối; khối chạy nấp sau tường thì ẩn, ra thì hiện
- [ ] Khối đang chạy ở chỗ tối còn nhận ra, khối đứng yên rất khó thấy
- [ ] Không giật, khung hình ổn định khi chạy quanh
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán
- Một đèn của Roblox chỉ chiếu xa tối đa 60 stud (khoảng 12 lần chiều cao nhân vật), nên vùng nhìn rõ ở A1 xa nhất 60 stud. Nếu bạn muốn xa hơn, tôi phải đổi cách làm khác, nặng hơn. Bạn cứ duyệt để thử, xem rồi nói xa thế đủ chưa.
- Nếu cách làm này không đạt độ đẹp bạn muốn, tôi chụp ảnh các cách khác để bạn chọn chứ không tự đổi.

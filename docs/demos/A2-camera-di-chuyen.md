# Phiếu demo A2: Camera, di chuyển, thể lực, trọng lượng

- **Mã task:** A2
- **Người làm:** Claude
- **Nhánh:** `claude/a2-camera-di-chuyen`
- **Brief:** không có
- **Bản thiết kế đã duyệt:** `docs/design/A2/hud-the-luc-trong-luong.png` (chờ duyệt cùng phiếu này)
- **Trạng thái:** Chờ duyệt

## Mục tiêu
Điều khiển nhân vật đúng bản giao phần 1 (D-005): camera sau lưng, nhân vật quay theo camera, đi, chạy nhanh, lăn né, không nhảy, có thanh thể lực và thanh trọng lượng bốn mức. Chạy được cùng tầm nhìn của A1.

## Sẽ làm
Mọi con số là thông số tạm trong `Config/Movement.luau`, chỉnh khi test.
- **Camera:** góc thứ ba sau lưng, lệch sang phải 1,5 stud để sau này ngắm không bị đầu nhân vật che. Chuột khóa giữa màn hình, xoay chuột là xoay camera. Lăn chuột thu phóng trong khoảng 8 đến 14 stud. Tường chặn camera (Roblox có sẵn).
- **Quay theo camera:** nhân vật luôn quay mặt theo hướng camera, kể cả lúc bước lùi, bước ngang. Nón sáng của A1 quay theo.
- **Đi:** 12 stud/giây. **Chạy nhanh:** 20 stud/giây, tốn 15 thể lực/giây. **Không nhảy, không cúi.**
- **Lăn né:** đi 10 stud trong 0,4 giây, tốn 30 thể lực, chờ 0,6 giây mới lăn lại được. Thể lực không đủ thì không lăn. Trong lúc lăn có cờ "đang lăn" để A4 dùng cho việc đạn không trúng.
- **Thể lực:** tối đa 100. Tự hồi cả khi đứng và khi đi bộ, không hồi khi đang chạy nhanh. Còn trên 30% hồi 20/giây, dưới 30% hồi 8/giây (thấp thì hồi chậm). Về 0 thì chỉ đi bộ được, hồi lên 20 mới chạy lại được.
- **Trọng lượng:** sức mang tối đa 30 kg (balo cộng thêm ở A6). Bốn mức theo phần trăm:

  | Mức | Ngưỡng | Tốc độ | Thể lực tốn khi chạy và lăn |
  |---|---|---|---|
  | Nhẹ | dưới 50% | 100% | 100% |
  | Trung bình | 50% đến 80% | 95% | 125% |
  | Nặng | 80% đến 100% | 80% | 160% |
  | Quá tải | trên 100% | 40% | 250% |

  Đi bộ không bao giờ tốn thể lực.
- **HUD:** bảng thể lực và trọng lượng ở góc dưới trái, theo bản thiết kế. Chữ qua bảng chuỗi en/vi.
- **Phím thử trong Studio** (chỉ trong Studio, vì A2 chưa có đồ): `]` thêm 5 kg, `[` bớt 5 kg, để bạn thử đủ bốn mức.
- Phần tính toán thuần (hồi thể lực, chi phí, mức trọng lượng) có test Lune.

## Không làm trong task này
- Bắn, ngắm, thay đạn, đổi vũ khí (A4). Đạn không trúng khi lăn: A2 chỉ có cờ, A4 mới dùng.
- Đồ thật, balo, vật phẩm hồi thể lực (A6). Trọng lượng ở A2 chỉ đổi bằng phím thử.
- Server kiểm tra tốc độ và thể lực để chống gian lận: bản này PvE một người, để khi có PvP.
- Điều khiển điện thoại, tay cầm.
- Map thử thật (A3). A2 vẫn dùng bãi thử của A1.

## File sẽ sửa
- `src/Client/Controllers/CameraController.luau`, `MovementController.luau`, `src/Client/UI/StatusHud.luau` (mới)
- `src/Shared/Config/Movement.luau`, `src/Shared/Util/Stamina.luau`, `tests/Stamina.spec.luau` (mới)
- `src/Shared/Localization/Strings.luau` (thêm khóa `hud.stamina`, `hud.weight`, `hud.weight_value`, `hud.weight_tier.*`)
- `docs/design/A2/`, `docs/demos/bang-chung/A2/`

## Cách xem (Tuán tự làm)
1. `git fetch`, `git checkout claude/a2-camera-di-chuyen`, `rojo serve`, Connect, Play.
2. Xoay chuột: camera xoay, nhân vật quay theo. Giữ S: bước lùi mà mặt vẫn nhìn theo camera.
3. Giữ Shift: chạy nhanh, thanh thể lực tụt; thả ra thì hồi, hồi chậm hơn khi thanh thấp. Chạy tới 0: chỉ đi được.
4. Bấm Space: lăn né theo phím đang giữ. Bấm Space không nhảy.
5. Bấm `]` vài lần: thanh trọng lượng đổi mức Nhẹ, Trung bình, Nặng, Quá tải; đi chậm dần, chạy và lăn tốn thể lực hơn.
6. Lăn chuột: thu phóng trong khoảng hẹp. Đi sát tường: camera không xuyên tường.
7. Đổi ngôn ngữ test sang English: chữ trên HUD đổi, không tràn.

## Bằng chứng đính trong PR
- 2 ảnh: HUD mức Nhẹ (tiếng Việt), HUD mức Quá tải (English).
- CI xanh.

## Giả thuyết cần thử
Chạy, lăn né và giới hạn thể lực có tạo cảm giác phải tính toán, hay chỉ làm chậm người chơi?

## Tiêu chí đạt
- [ ] Camera sau lưng, nhân vật luôn quay theo camera
- [ ] Đi, chạy nhanh, lăn né đúng luật thể lực; không nhảy được
- [ ] Bốn mức trọng lượng đổi tốc độ và chi phí thể lực
- [ ] HUD giống bản thiết kế; đổi sang English chữ không tràn, không còn chữ viết cứng
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán
1. **Bảng phím** (A2 dùng 3 dòng đầu, các dòng sau đặt sẵn cho A4 đến A7 để không trùng):

   | Việc | Phím đề xuất |
   |---|---|
   | Đi | W A S D |
   | Chạy nhanh | giữ Shift trái |
   | Lăn né | Space (không nhảy nên phím này rảnh) |
   | Bắn / ngắm | chuột trái / giữ chuột phải |
   | Thay đạn | R |
   | Súng 1, súng 2, dao | 1, 2, 3 |
   | Lục đồ, nhặt | F |
   | Mở balo | Tab |
   | Ô dùng nhanh | 4, 5, 6, 7 |
   | Nhả chuột ra khỏi màn hình | Alt trái (giữ) |

2. **Hướng lăn né:** tôi đề xuất lăn theo phím di chuyển đang giữ (giữ A rồi Space là lăn sang trái), không giữ phím nào thì lăn về phía trước. Cách khác là luôn lăn theo hướng nhìn.
3. **Bản thiết kế HUD:** ảnh `docs/design/A2/hud-the-luc-trong-luong.png`. Duyệt phiếu là duyệt luôn bản này.

# Phiếu demo GĐ2.9: điều khiển cảm ứng trên điện thoại

- **Mã task:** GĐ2.9
- **Người làm:** Claude (luồng phòng riêng)
- **Nhánh:** `claude/gd2-cam-ung` (dựng trên `claude/gd2-hud-hai-ben`, PR 109, và PR 108 hợp đồng `UIActions`, `InputActions`)
- **Bản thiết kế đã duyệt:** `docs/design/GD1/GD1.6-9b-hud-dien-thoai.png`, `GD1.6-9c-nut-cam-ung.png`, `GD1.6-9d-hud-can-cu.png` (Tuán duyệt 22/12, D-097); nguồn số đo `docs/design/GD1/nguon/ban-9-hud-hai-ben.html`, hàm `phone2`
- **Trạng thái:** Đã duyệt (giai đoạn GĐ2 duyệt một lần; luồng điều phối giao 22/12, không dừng chờ)

## Mục tiêu

Chơi trọn một vòng trên điện thoại chỉ bằng cảm ứng, theo bản vẽ 9b: đi, chạy, lăn, bắn, ngắm, thay đạn, dùng đồ, tương tác, mở balo, bật đèn, xoay camera.

## Sẽ làm

Mọi nút chỉ gọi `InputActions.trigger` và ẩn hay hiện theo `InputActions.onAvailableChanged`. Luồng căn cứ bind các hành động trong PR 109. Vị trí tính trên màn 844 × 390, đo tới mép vùng an toàn: trái 47, phải 47, trên 44, dưới 21 (`Config/Touch.spots`).

| Nút | Cỡ | Làm gì | Ghi chú |
|---|---|---|---|
| Cần di chuyển | 120 | Tự làm, không dùng cần mặc định của Roblox. Đi theo hướng camera. Đẩy nhẹ thì đi chậm. | Nút di chuyển và nút nhảy mặc định của Roblox tắt. |
| Khóa chạy | 44 | Đẩy núm lên quá mép cần tới chốt thì chạy nhanh mà không nhấc ngón. Kéo cần về thấp hoặc thả thì thôi chạy. | Hết thể lực hay gãy xương thì chốt mờ. |
| Bắn | 84 | Giữ để bắn. Kéo ngón trên nút thì vừa bắn vừa xoay camera. | |
| Ngắm | 56 | Chạm bật, chạm tắt. Đang ngắm thì có hỗ trợ ngắm nhẹ về địch gần tâm. | Chỉ địch, chỉ khi nhìn thấy, trong 120 stud. |
| Thay đạn | 56 | Chạm là thay. Giữ 0,3 giây hoặc kéo 14 điểm ảnh thì mở quạt cấp đạn đang mang, thả trên ô nào thì thay cấp đó. | Ô số góc nút là cấp đạn trong băng. |
| Lăn né | 56 | Chạm là lăn, theo hướng cần. | Lúc chờ có kim quét. Gãy xương thì mờ và có dấu cấm. |
| Dùng nhanh | 56 | Nút hiện món đang cần nhất. Chạm là dùng món đó. Giữ thì mở bảng các ngăn (4 cột, ngăn 1 đến 4 ở hàng dưới), kéo tới món rồi thả. Thả ngoài bảng thì không dùng gì. | Khi gấp thì viền đỏ và có chữ, ví dụ "Cầm máu". |
| Tương tác | 60 | Chỉ hiện khi đứng gần vật, kèm chữ việc sẽ làm. Ưu tiên vật lục đồ (hành động `interact`). Không có thì bấm nhắc đang hiện (thang máy, NPC, xe, giường). | Trên máy cảm ứng, giao diện nhắc bấm mặc định của Roblox bị ẩn. |
| Balo | 46 | Chạm mở hoặc đóng túi đồ. Vành ngoài 60 là trọng lượng trên sức mang, đỏ khi quá tải. | |
| Đèn | 44 | Chạm bật hoặc tắt. Vành ngoài 58 là pin. Không mang đèn thì ẩn. | |
| Vuốt nửa phải màn | | Xoay camera, 0,3 độ cho mỗi điểm ảnh. | |

- **Căn cứ (9d):** ngoài khu tập bắn không có nút bắn, ngắm, thay đạn, vì hành động không dùng được nên nút tự ẩn. Không có nút đèn. Trong khu tập bắn các nút vũ khí hiện lại.
- **Ẩn hết** khi đang mở một màn phủ cả màn (túi đồ, rương, giá treo). Ngón đang giữ được thả ra để không kẹt.
- **"Món đang cần nhất"** (TẠM, chưa có luật, `Config/Touch.quickPick`), xét theo thứ tự:
  1. Trạng thái xấu có món chữa trong ngăn.
  2. Máu dưới 50%: món hồi máu.
  3. Khát dưới 25%: món giải khát.
  4. Đói dưới 25%: món ăn.
  5. Không có trường hợp nào ở trên: món hồi máu đầu tiên, rồi món đầu tiên.
  
  Bốn trường hợp đầu là "gấp": nút có viền đỏ và có chữ.
- **Số TẠM khác trong `Config/Touch`:** cỡ co giãn (0,9 đến 1,5 theo chiều cao màn), vùng chết của cần, chỗ vào và giữ chốt khóa chạy, tốc độ xoay camera, bán kính và lực hỗ trợ ngắm, thời gian giữ, quạt cấp đạn.
- **Khóa chuỗi mới (en, vi):**
  - `touch.quick.cure`, `touch.quick.cure.bleeding`, `.fracture`, `.heavy_wound`, `.pain`
  - `touch.quick.heal`, `touch.quick.drink`, `touch.quick.eat`
  - `touch.quick.panel_hint`
- **Hàm nhỏ thêm vào file GĐ1** (đã thống nhất với luồng căn cứ):
  - `MovementController.setStick`
  - `CameraController.turn`, và `CameraController.mouseLocked()` trả true trên máy cảm ứng khi không mở màn
  - `InteractController.onFocus`. Trên máy cảm ứng, gợi ý dưới tâm ngắm không hiện vì chữ đã nằm cạnh nút.

## Không làm trong task này

- Phần HUD trên điện thoại do luồng căn cứ làm ở GĐ2.8:
  - Dải giáp, máu và thể lực giữa đáy
  - Thanh vũ khí: chạm ô để đổi món, nút chế độ bắn
  - Ô đói và khát cạnh balo
  - Bản đồ nhỏ
  - Ẩn thanh dùng nhanh của PC
- Ảnh icon nút: đã vẽ từ bản vẽ ra 8 tệp PNG `ui_touch_*.png` (128 × 128, trắng trên nền trong) nằm trong thư mục dự án `trien-khai/GD2/GD2.9/icons/`. Tệp chưa vào repo, vì máy dựng không đẩy được Git LFS. Chép vào `assets/export/icons/` rồi tải lên Roblox bằng `tools/models/tai_len.py` với khóa API của Tuán, rồi ghi mã ảnh vào `Config/Touch.icons`. Chưa có mã ảnh thì nút hiện ký tự tạm.
- Tay cầm (gamepad).
- PvP. Hỗ trợ ngắm chỉ kéo về kẻ địch (PvE).

## File sẽ sửa

- Mới:
  - `src/Client/Controllers/TouchController.luau`
  - `src/Client/UI/Touch/Widgets.luau`, `src/Client/UI/Touch/HoldPicker.luau`
  - `src/Shared/Config/Touch.luau`
  - `src/Shared/Util/TouchMath.luau`, `src/Shared/Util/QuickPick.luau`
  - `tests/TouchMath.spec.luau`, `tests/QuickPick.spec.luau`
- Thêm hàm ở cuối file:
  - `src/Client/Controllers/MovementController.luau`
  - `src/Client/Controllers/CameraController.luau`
  - `src/Client/Controllers/InteractController.luau`
- `src/Shared/Localization/Strings.luau`: thêm khóa `touch.*`.

## Cách xem (Tuán tự làm)

1. `git checkout claude/gd2-cam-ung`, bật lại hai `rojo serve`, mở place trận trong Studio.
2. Tab Test, chọn Device: một điện thoại ngang 844 × 390 (ví dụ iPhone 14 xoay ngang), rồi Play.
3. Sẽ thấy cần di chuyển góc dưới trái và cụm nút góc dưới phải như bản 9b. Không có nút nhảy, không có cần mặc định của Roblox.
4. Kéo cần: nhân vật đi theo hướng camera. Đẩy núm lên chốt chạy: nhân vật chạy, chốt sáng. Kéo cần về: thôi chạy.
5. Vuốt nửa phải màn: camera xoay. Giữ nút bắn và kéo ngón: vừa bắn vừa xoay.
6. Chạm ngắm: nút sáng, camera gần lại. Đứng gần một con địch lệch tâm một chút: tâm ngắm trôi nhẹ về địch.
7. Giữ nút thay đạn khi mang hai cấp đạn: quạt cấp đạn hiện, thả trên ô cấp khác thì thay cấp đó.
8. Dính chảy máu khi có băng trong ngăn: nút dùng nhanh hiện băng, viền đỏ, chữ "Cầm máu". Chạm là dùng. Giữ nút: bảng các ngăn hiện, kéo tới món rồi thả.
9. Đứng gần thùng: nút tương tác hiện, chữ "Lục ...". Chạm là mở.
10. Về căn cứ: không có nút bắn, ngắm, thay đạn, đèn. Đứng trước thang máy: nút tương tác hiện chữ của thang máy, chạm là mở bảng thang máy. Vào khu tập bắn: nút vũ khí hiện lại.
11. Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ cạnh nút co theo độ dài, không tràn.
12. Đổi Device sang một máy tính bảng: nút to theo màn, không chồng nhau.

## Bằng chứng đính trong PR

Ảnh Studio Device Emulator (điện thoại 844 × 390 và một máy tính bảng) ở trận và ở căn cứ, đặt cạnh bản 9b, 9d. Output test Lune.

## Giả thuyết cần thử

- Một nút dùng nhanh có đủ không, hay người chơi vẫn muốn thấy cả hàng ngăn?
- Khóa chạy bằng cách đẩy cần có dễ hơn một nút chạy riêng không?

## Tiêu chí đạt

- [ ] Trên điện thoại 844 × 390 chơi trọn một trận chỉ bằng cảm ứng: đi, chạy, lăn, bắn, ngắm, thay đạn, chọn cấp đạn, dùng đồ, lục thùng, mở balo, bật đèn, rút.
- [ ] Ở căn cứ: đi thang máy, nói chuyện NPC, vào xe bằng nút tương tác.
- [ ] Nút đúng chỗ, đúng cỡ như bản 9b, 9d. Không có nút nhảy.
- [ ] PC không đổi gì: không hiện nút cảm ứng.
- [ ] Output Studio không có dòng đỏ.
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ tiếng Việt viết cứng.
- [ ] CI xanh.

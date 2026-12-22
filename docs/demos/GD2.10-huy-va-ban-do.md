# Phiếu demo GĐ2.10: nút hủy khi đang dùng đồ và bản đồ toàn màn

- **Mã task:** GĐ2.10
- **Người làm:** Claude (luồng "GĐ2 căn cứ và vòng trận")
- **Nhánh:** `claude/gd2-huy-va-ban-do` (dựng trên PR 111 `claude/gd2-hud-bo-cuc`)
- **Bản thiết kế đã duyệt:** GĐ1.6-9e (nút hủy), 9f (bản đồ PC), 9g (bản đồ điện thoại), Tuán duyệt 22/12 lúc 18:21 UTC, phím X và M. Ảnh trong PR 107 (`docs/design/GD1/GD1.6-9e-nut-huy.png`, `GD1.6-9f-ban-do-pc.png`, `GD1.6-9g-ban-do-dien-thoai.png`), mô tả ở `docs/demos/GD1.6-ban-ve-ui.md` mục "Bổ sung 22/12: nút hủy khi đang dùng đồ và bản đồ toàn màn".
- **Trạng thái:** Đã duyệt (theo bản vẽ đã duyệt; luồng dựng không dừng chờ)

## Mục tiêu
Đang dùng đồ, lục đồ hay thay đạn thì hủy được bằng nút hoặc phím X, trên cả PC lẫn điện thoại. Bấm bản đồ nhỏ hay phím M thì thấy cả bản đồ.

## Sẽ làm
- **Nút hủy (9e):**
  - Nút tròn đỏ 44, dấu ✕ (`UI/RedButton`), bên phải bảng tiến độ dưới tâm ngắm (`UI/ProgressHud`, khe 8). Bảng hiện thì nút hiện.
  - Một bảng dùng chung cho dùng đồ, lục đồ và thay đạn, đúng như 9e. Thay đạn trước đây có thanh riêng trên cụm vũ khí; giờ nó hiện ở bảng chung ("Đang thay đạn" kèm số giây), qua `UI/ProgressState`. Thanh trên cụm vũ khí chỉ còn cho lúc cầm súng lên (việc này không hủy được).
  - Bấm chuột hay chạm đều được. Trên PC thêm phím X (hành động `cancel`), chữ phím ở góc dưới phải nút, chỉ hiện khi chơi bằng bàn phím.
  - Máy chủ hủy việc qua Remote `CancelAction`: ActionService (dùng đồ, lục đồ) và WeaponService (thay đạn, qua `ActionService.onCancelRequest`). Băng đạn giữ số cũ.
  - Món không bị trừ khi hủy (9e). Chạy thử 22/12 thấy luật tạm cũ trừ món lúc bắt đầu dùng, nên hủy vẫn mất món. **Tuán chốt 22/12, D-098** (thẻ chọn "Giữ món, hồi lúc dùng xong"): món chỉ bị trừ khi dùng đủ thời gian, lúc đó mới có trọn tác dụng; hủy hay bị ngắt (chạy, lăn, bắn) đều giữ món, không có tác dụng. Món bị dời hay mất trong lúc dùng thì không có tác dụng (`Inventory.consumeUsed`).
  - Hủy xong thì hiện báo ngắn "Đã hủy" (`action.cancelled`). Hành động `cancel` chỉ bật khi có việc hủy được (`UI/CancelState`).
  - Điện thoại: bảng tiến độ rộng 216, góc trên trái ở (300, 214) trên màn 844 × 390, chữ cỡ 12. Phần ẩn chữ gợi ý cạnh nút dùng nhanh do luồng nút cảm ứng làm (PR 110, theo thuộc tính Busy).
- **Bản đồ toàn màn (9f, 9g; `UI/MapScreen`):**
  - Mở bằng cách bấm hay chạm bản đồ nhỏ, hoặc phím M (hành động `map`). Chữ M nằm dưới bản đồ nhỏ, chỉ trên PC.
  - Bảng khung kem giữa màn, nền tối 45%, game không dừng. Bản đồ vuông thấy cả map, bắc ở trên, không xoay. PC: cạnh 640, cột chú thích 230, đệm 14. Điện thoại: cạnh 276, cột 150, đệm 10.
  - Cột phải: tiêu đề "Bản đồ", tên place ("Map thử · trận" hoặc "Căn cứ"), nút đóng tròn đỏ (PC 40 kèm M, điện thoại 44). Chú thích chỉ ghi những thứ có trên bản đồ của place đó.
  - Trận: vật cản, chỗ nấp, khung trại lớn, khu nhiệm vụ, điểm rút A, B kèm tên. Điện thoại ẩn tên; chạm một điểm rút thì hiện tên điểm đó.
  - Căn cứ: các khối khu tag `BaseZone` kèm tên khu, mỗi khu một màu nhạt. Sảnh dựng lại thì bản đồ tự đổi theo.
  - Mũi tên trắng là mình và hướng nhìn. Vòng tròn quanh mũi tên là vùng bản đồ nhỏ đang thấy (`Config/Hud.minimap.viewStuds`).
  - Đóng bằng nút ✕, phím M lần nữa, hoặc bấm hay chạm ra ngoài bảng. Chạm vào nút của game (cần di chuyển) thì không đóng.
  - Tự đóng khi mở túi đồ hay màn khác, khi bị trúng đạn (máu giảm), khi chết, khi vào phòng riêng.
  - Đang mở vẫn đi lại được. Màn "map" trong UIState chặn bắn, ngắm, dùng nhanh, thay đạn, tương tác (các controller đó không nhận khi có màn mở) và nhả chuột để bấm. HUD không ẩn (HudHideController bỏ qua "map"). Cụm cảm ứng giữ cần di chuyển (PR 110).
  - Trong phòng riêng không có bản đồ nhỏ và không mở được bản đồ.

## Khác bản vẽ
- Khung trại lớn và vòng vùng bản đồ nhỏ là nét liền thay cho nét đứt, vì `UIStroke` của Roblox chưa có nét đứt.

## Không làm trong task này
- Phóng to, kéo bản đồ, đánh dấu điểm (bản vẽ để sau).
- Đổi luật việc gì làm đứt việc đang làm.

## File sẽ sửa
- Mới: `src/Client/UI/{RedButton,KeyChip,CancelState,ProgressState,MapScreen}.luau`, `src/Client/Controllers/CancelController.luau`.
- Sửa UI: `src/Client/UI/{ProgressHud,CombatHud,Minimap,RedButton,UIState}.luau`.
- Sửa controller: `src/Client/Controllers/{MinimapController,HudHideController,QuickBarController}.luau`.
- Sửa server: `src/Server/Services/{ActionService,WeaponService,ItemUseService}.luau`.
- `src/Shared/Util/Inventory.luau` (`consumeUsed`), `src/Shared/Util/MinimapShapes.luau` (tên trên bản đồ, vùng bao), `src/Shared/Config/Keys.luau` (X, M), `src/Shared/Localization/Strings.luau`, `tests/{Keys,MinimapShapes,QuickSlots}.spec.luau`.

## Cách xem (Tuán tự làm)
1. `git checkout claude/gd2-huy-va-ban-do`, rồi bật Rojo hai place.
2. Place trận, Play trên PC. Dùng băng gạc: bảng tiến độ có nút đỏ ✕ với chữ X. Bấm nút (hoặc phím X) thì bảng tắt, băng gạc còn nguyên, hiện "Đã hủy" giữa mép trên.
3. Bấm R thay đạn: "Đang thay đạn" hiện ở cùng bảng dưới tâm ngắm, có nút hủy. Bấm X: bảng tắt, băng giữ số viên cũ.
4. Lục một thùng, bấm X: dừng lục.
5. Bấm M (hoặc bấm bản đồ nhỏ): bảng bản đồ hiện, có điểm rút A và B, khu nhiệm vụ, trại lớn, mũi tên của mình kèm vòng tròn. Vừa đi vừa xem mũi tên chạy. Bấm chuột trái không bắn. Bấm M, ✕, hoặc bấm ra ngoài bảng để đóng. Mở bản đồ rồi bấm Tab: bản đồ đóng, túi đồ mở.
6. Place căn cứ: bấm M thấy các khu của sảnh kèm tên. Vào phòng riêng: không còn bản đồ nhỏ, M không mở gì.
7. Device Emulator (điện thoại ngang): dùng băng gạc, nút hủy cạnh bảng ở giữa màn. Chạm bản đồ nhỏ để mở bản đồ: cần di chuyển vẫn dùng được, chạm điểm rút thì hiện tên.
8. Đổi ngôn ngữ sang English và một ngôn ngữ khác.

## Bằng chứng đính trong PR
Output test Lune, kiểm kiểu, selene. Phần điện thoại do luồng nút cảm ứng chụp.

Chạy thử PC 22/12 trên TJOL (f10d615): PR 111 đạt; PR 112 đạt thay đạn, lục thùng, bản đồ (mở, bốn cách đóng, tự đóng khi mở túi đồ và mất máu), căn cứ (7 khu, phòng riêng không có bản đồ), English. Không đạt: hủy dùng đồ vẫn mất món. Lỗi hình: nút đỏ bị bóng đè thành xám, chữ bản đồ nhỏ, chú thích "Bạn" đè tên place, dấu mình chưa phải mũi tên. Đã sửa sau lượt đó, chờ chạy lại. Chưa sửa: trên khung nhìn Studio thấp (548) báo "Đã hủy" bị đẩy xuống dưới khung chat nên chạm tâm ngắm. Ảnh để trên TJOL (`extraction-game-chay-thu\gd2-huy-ban-do`), chưa đẩy lên.

## Tiêu chí đạt
- [ ] (thay đạn, lục đồ đạt; giữ món sửa ở b40fa8a, chờ chạy lại) Nút hủy và phím X hủy được dùng đồ, lục đồ, thay đạn; món không bị trừ; hiện "Đã hủy"
- [x] Bản đồ toàn màn mở, đóng đúng mọi cách trong bản vẽ; tự đóng khi mở túi đồ hay trúng đạn
- [x] Đang mở bản đồ: đi được, không bắn, không dùng đồ
- [ ] (lỗi hình đã sửa ở b40fa8a, chờ chạy lại PC; điện thoại do luồng nút cảm ứng) Bản đồ giống 9f (PC), 9g (điện thoại), ở cả trận và căn cứ
- [x] Output Studio không có dòng đỏ
- [x] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [x] CI xanh

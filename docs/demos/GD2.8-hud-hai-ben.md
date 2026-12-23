# Phiếu demo GĐ2.8: HUD chừa hai bên và bảng hành động

- **Mã task:** GĐ2.8
- **Người làm:** Claude (luồng căn cứ)
- **Nhánh:** `claude/gd2-hud-hai-ben` (phần 1, phím), nhánh sau cho phần 2 (bố cục HUD)
- **Bản thiết kế đã duyệt:** GĐ1.6 bản 9a đến 9d (`docs/design/GD1/GD1.6-9a-hud-hai-ben-pc.png`, `9b-hud-dien-thoai`, `9c-nut-cam-ung`, `9d-hud-can-cu`; PR 107; Tuán duyệt 22/12, D-097). Hợp đồng: PR 108 (`Contracts/UIActions`, `Util/InputActions`).
- **Trạng thái:** Đã duyệt (GĐ2 duyệt một lần; phần bổ sung 22/12 theo bản vẽ 9 đã duyệt, viết phiếu không dừng chờ)

## Mục tiêu

Phím, chuột và nút cảm ứng cùng đi qua một bảng hành động. HUD trên PC chừa trống nửa dưới hai bên màn; trên điện thoại máu, giáp và thanh vũ khí gom vào một dải giữa đáy, để chỗ cho cần di chuyển và cụm nút cảm ứng (GĐ2.9, luồng phòng riêng).

## Sẽ làm

### Phần 1: phím sang bảng hành động

- `Config/Keys` là bảng phím PC duy nhất cho các hành động của `Contracts/UIActions`:
  - `sprint` = Shift trái; `roll` = Space (vẫn chặn nhảy).
  - `fire` = chuột trái; `aim` = chuột phải; `reload` = R; `fire_mode` = B; `ammo_tier` = T.
  - `weapon` = 1, 2, 3 (gun1, gun2, melee).
  - `interact` = F; `bag` = Tab; `quick_use` = 4 đến 9 và 0 (arg là số trên ô); `light` = L.
- `KeyboardController` mới là chỗ duy nhất đọc các phím đó và gọi `InputActions.trigger`. Mỗi controller làm hành động thì gọi `InputActions.bind`:
  - `MovementController`: sprint, roll.
  - `CombatController`: fire, aim, reload (arg cấp đạn thì đổi sang cấp đó rồi thay đạn), fire_mode, ammo_tier, weapon.
  - `InteractController`: interact. `LootController`: bag. `QuickBarController`: quick_use. `LightController`: light.
- Chỗ không dùng được thì `setAvailable(false)`, để màn cảm ứng ẩn nút:
  - Ở căn cứ ngoài khu tập bắn: weapon, fire, aim, reload, fire_mode.
  - Không cầm súng: aim, reload, fire_mode, ammo_tier.
  - Không có vật để tương tác, hoặc đang mở màn: interact.
  - Không mang đèn: light. Hết trận (màn tổng kết): bag.
- Phím riêng của từng màn giữ nguyên: Enter và Esc trong hộp thoại, F lấy món khi balo mở, B và R khi xếp phòng, F trong bảng xe và bảng NPC. Điện thoại chọn cấp đạn bằng cách kéo nút thay đạn (reload kèm cấp).
- `UI/InputMode` mới: `touchOnly()` (có cảm ứng và không có bàn phím) và `onChanged`. HUD và màn cảm ứng dùng chung.

### Phần 2: bố cục HUD (bản 9a, 9b, 9d)

- **PC (9a):**
  - Cụm trạng thái (`StatusHud`: icon trạng thái xấu, hai thẻ giáp, máu, thể lực kèm chờ lăn, đói, khát, trọng lượng) lên góc trên trái.
  - Giữa đáy: thanh vũ khí chồng ngay trên thanh dùng nhanh, cách nhau 6, cùng rộng 512.
    - Ô súng đang cầm chứa cấp đạn, số viên trong băng cỡ 26, số mang theo cỡ 15, và hình chế độ bắn.
    - Dòng chữ nhỏ phía trên: tên súng, phím B chế độ bắn, phím T cấp đạn.
  - Ô balo 54 cuối thanh dùng nhanh: bấm được, mở túi đồ (hành động bag).
  - Báo ngắn ra giữa mép trên. Chỉ báo đèn dưới bản đồ nhỏ, góc trên phải.
  - Không đặt gì vào vùng chừa: nửa dưới mỗi bên rộng 500, cao 450 trên màn 1600 × 900 (thông số tạm trong Config).
- **Điện thoại (9b; `InputMode.touchOnly()`; tọa độ theo màn 844 × 390):**
  - Dải giữa đáy rộng 316: hai ô giáp nhỏ, thanh máu kèm số, thanh thể lực mảnh chỉ hiện khi đang hao, icon trạng thái xấu ngay trên.
  - Dưới cùng là thanh vũ khí: ô đang cầm có cấp đạn, số đạn và nút chế độ bắn; rồi ô súng kia và ô dao.
  - Chạm ô thì gọi hành động weapon; chạm nút chế độ thì gọi fire_mode. Vùng chạm tối thiểu 44.
  - Không có hàng ngăn dùng nhanh và không có cụm trạng thái góc trên trái: nút dùng nhanh, balo và đèn là việc của GĐ2.9.
  - Đói, khát chỉ hiện ô nhỏ cạnh nút balo khi thấp; phần này làm chung với GĐ2.9.
- **Căn cứ (9d):** ẩn thanh vũ khí, chỉ báo đèn và thanh thể lực; trong khu tập bắn thì thanh vũ khí hiện lại, số mang theo ghi ∞.
- **Bản đồ nhỏ (9a, 9b, 9d):** khung tròn nền xanh nhạt, người chơi luôn ở giữa, bắc ở trên; khung thấy `Config/Hud.minimap.viewStuds` 160 stud (TẠM). Có ở cả căn cứ: hình là các khối khu (tag `BaseZone`), nên sảnh dựng lại tự đổi theo. Hình do place cấp qua `Util/MinimapShapes`.
- **Chữ phím chỉ khi chơi bằng bàn phím:** mọi chỗ (thanh vũ khí, đèn, dùng nhanh, nút của bộ khung UI, LootPicker, dòng phím của túi đồ) xét `UI/InputMode.touchOnly()` (theo `PreferredInput`), không xét `KeyboardEnabled`.
- **Túi đồ trên màn hẹp:** hàng bảng thu nhỏ vừa màn khi hẹp hơn hai bảng (điện thoại 749 × 388 tràn 5 px mỗi bên lúc chạy thử 22/12).
- **Chỗ bản vẽ không nói, luồng dựng chọn (Tuán xem lại khi chơi thử):**
  - Nhãn khu ở căn cứ dời từ góc trên trái ra giữa mép trên, vì góc trên trái giờ là cụm trạng thái; báo ngắn nằm ngay dưới nhãn.
  - Báo trạng thái mới (chảy máu...) đi chung báo ngắn giữa mép trên, như bản 9a ô 2.
- **Khung chat của Roblox (Tuán chọn 22/12 trên thẻ "Dời khung chat ra giữa mép trên"):** code căn khung chat giữa mép trên (`UI/ChatSpace`, `ChatPlacementController`, cả hai place); cụm trạng thái giữ góc trên trái. Roblox chỉ cho căn khung chat theo mép, không cho dời bằng điểm ảnh, nên khung chat sát mép trên và nhãn khu, báo ngắn đứng ngay dưới khung chat khi khung đang có (khe `Config/Hud.toast.belowChat` 8, TẠM).
  - PC: chữ phím Tab trên ô balo nằm ở góc trên trái (kiểu chữ góc của ô đồ), bản vẽ để góc trên phải.

## Không làm trong task này

- Nút cảm ứng, cần di chuyển, vuốt camera, nút dùng nhanh, hỗ trợ ngắm (GĐ2.9, luồng phòng riêng).
- Màn túi đồ, rương, giá đồ: vẫn phủ cả màn, không đổi.
- Đổi phím trong cài đặt (GĐ6).

## File sẽ sửa

- Phần 1:
  - Mới: `src/Shared/Config/Keys.luau`, `src/Client/Controllers/KeyboardController.luau`, `src/Client/UI/InputMode.luau`, `tests/Keys.spec.luau`.
  - Sửa: `src/Client/Controllers/{Movement,Combat,CombatHud,Interact,Loot,QuickBar,Light}Controller.luau`.
- Phần 2:
  - Mới: `src/Client/UI/Dock.luau` (cột giữa đáy), `src/Client/UI/WeaponGlyphs.luau` (ô cấp đạn, hình chế độ bắn dùng chung).
  - Sửa UI: `src/Client/UI/{StatusHud,CombatHud,WeaponBar,ArmorPills,LightHud,Minimap,Toast,BaseHud}.luau`.
  - Sửa controller: `src/Client/Controllers/{CombatHud,QuickBar,Light,ArmorHud,HudHide}Controller.luau`.
  - `Config/Hud` (dock, status, phoneMinimap: TẠM) và khóa chuỗi `hud.ammo_tier_chip`.

## Cách xem (Tuán tự làm)

1. `git checkout claude/gd2-hud-hai-ben`, bật `rojo serve`, mở place trận, bấm Play.
2. Phần 1: mọi phím chạy như trước.
   - Shift chạy; Space lăn và không nhảy.
   - Chuột trái bắn, chuột phải ngắm; R thay đạn; B đổi chế độ; T đổi cấp đạn.
   - 1, 2, 3 đổi món; F lục đồ; Tab mở túi; 4 đến 0 dùng ngăn; L bật đèn.
3. Ở căn cứ, ngoài khu tập bắn: 1, chuột trái không rút súng, không bắn. Vào khu tập bắn thì dùng được.
4. Phần 2:
   - PC: trạng thái ở góc trên trái; thanh vũ khí và thanh dùng nhanh ở giữa đáy; nửa dưới hai bên trống.
   - Điện thoại: Studio, Device Emulator, chọn một điện thoại ngang 844 × 390 và một máy tính bảng. Dải giữa đáy như bản 9b.
5. Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn.

## Bằng chứng đính trong PR

Output test Lune, ảnh Studio PC và Device Emulator so với bản 9a, 9b, 9d.

## Giả thuyết cần thử

Nửa dưới hai bên trống thì trên PC vẫn đọc máu và đạn nhanh như trước không (mắt phải nhìn góc trên trái thay vì góc dưới).

## Tiêu chí đạt

- [x] Mọi phím ở bước 2 chạy như trước GĐ2.8
- [x] Ở căn cứ ngoài khu tập bắn không rút súng, không bắn được
- [x] HUD PC giống bản 9a, 9d; nửa dưới hai bên trống
- [ ] (luồng nút cảm ứng chạy thử điện thoại) Điện thoại: dải giữa đáy giống bản 9b
- [x] Output Studio không có dòng đỏ
- [x] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ tiếng Việt viết cứng
- [x] CI xanh

## Kết quả (đóng GĐ2, 22/12/2026)
- Lượt chạy thử PC thứ nhất trên TJOL (nhánh thử `claude/gd2-chay-thu-hud`): phím, nút bấm chuột và căn cứ đều đạt. Ảnh ở nhánh `claude/gd2-bang-chung-hud`, `docs/demos/bang-chung/GD2.8/`. Lượt này tìm ra hai lỗi, đã sửa ở ae3a2f9:
  - số đạn trong ô súng bị che (Dock để ZIndexBehavior Global);
  - báo ngắn và nhãn khu đè lên thanh gõ chat.
- Lượt PC thứ hai trên nhánh PR 112 (f10d615, có PR 111):
  - số đạn hiện trong ô súng đang cầm;
  - nhãn khu và báo ngắn nằm dưới khung chat;
  - bản đồ nhỏ tròn, lấy mình làm tâm, căn cứ có vẽ các khu;
  - English không tràn;
  - không có dòng đỏ từ code game. Có dòng `ContentId 203785492` đến từ file place, không nằm trong repo (PR 104).
- Điện thoại: luồng nút cảm ứng chạy và đánh dấu mục 9b.
- Ở khung nhìn Studio thấp (548), nhãn khu ở căn cứ luôn nằm dưới khung chat, khoảng y 199. Đây là giới hạn của Roblox: khung chat chỉ canh lề được, không dời được. Mục này đã vào danh sách chờ Tuán xem lại.

## Sửa 23/12/2026: HUD trên PC theo bản 3
Tuán xem ảnh chụp PC và chọn lại bố cục PC theo bản vẽ `docs/design/GD1/GD1.6-3a-hud-pc.png` ("bản PC cần thiết kế lại, thì để như này cũng khá ổn"). Ghi trong Nhật ký quyết định là **D-099**: HUD PC theo bố cục bản 3a, điện thoại giữ bản 9b, luật chừa hai bên của D-097 (9a ô 6) từ nay chỉ áp cho điện thoại.
- Cụm trạng thái: góc dưới trái (3a mục 1 đến 4).
- Thanh dùng nhanh và ô balo: giữa đáy.
- Cụm vũ khí: góc dưới phải, như bản 8. Thanh rộng 332; số đạn to nằm ngoài ô, cạnh cột cấp đạn và phím T. Tên súng và chip chế độ bắn nằm phía trên.
- Chỉ báo đèn: ngay trên cụm vũ khí (3a mục 5).
- Bản đồ nhỏ: góc trên phải.
- Báo ngắn: góc trên trái (3a mục 7). Khung chat của Roblox vẫn giữa mép trên.
- Bảng chọn cấp đạn: sát bên trái cụm vũ khí.

Khác bản vẽ:
- Ô balo (Tab) cạnh thanh dùng nhanh: bản 3 không vẽ ô này; giữ theo 9a, 9d vì đây là nút mở balo duy nhất trên màn.

# Phiếu demo GĐ4.2: Hệ thống Nhiệm vụ

- **Mã task:** GĐ4.2
- **Người làm:** Antigravity / Codex
- **Nhánh:** `codex/tiep-quan-gd4-nhiem-vu`
- **Brief:** [Thiết kế GĐ4.2](../design/GD4/nhiem-vu.md)
- **Bản thiết kế chờ duyệt:**
  - [Quest Board — PC (1280×720)](../design/GD4/GD4.2-bang-nhiem-vu-pc.png)
  - [Active Quests (J) & HUD Tracker — PC (1280×720)](../design/GD4/GD4.2-theo-doi-pc.png)
  - [Active Quests — Điện thoại (844×390)](../design/GD4/GD4.2-dien-thoai.png)
  - [HUD Nhiệm vụ — Điện thoại (844×390)](../design/GD4/GD4.2-hud-dien-thoai.png)
  - Nguồn HTML: [nhiem-vu-ui.html](../design/GD4/nhiem-vu-ui.html)
- **Trạng thái:** Đã duyệt (28/12/2026 — Tuán duyệt Cổng 1 và yêu cầu thu gọn/làm nhỏ hơn nút mở nhiệm vụ trên HUD điện thoại).

## Mục tiêu

Dựng khung hệ thống nhiệm vụ hướng dữ liệu (data-driven) cho toàn game, kèm chuỗi khởi đầu 4 nhiệm vụ dạy cơ chế và 5 nhiệm vụ mẫu phủ đủ mọi kiểu mục tiêu (bao gồm nâng mức quan hệ NPC Vũ Khí nối trực tiếp vào `ShopService` GĐ4.1, đồ nhiệm vụ D-074, khu nhiệm vụ trên bản đồ D-025, lặp Ngày/Tuần UTC, và đồng bộ tiến độ nhiệm vụ bàn cấp 3 GĐ4.4).

## Sẽ làm

1. **Dữ liệu, cấu hình và logic thuần (test bằng Lune):**
   - Khai báo `src/Shared/Data/Quests.luau` gồm 4 nhiệm vụ khởi đầu (`q_start_01` → `q_start_04`) và 5 nhiệm vụ mẫu (`q_sample_weapons_rep`, `q_sample_zone`, `q_sample_qitem`, `q_daily_loot`, `q_weekly_combat`) với 7 kiểu mục tiêu: `base_action`, `extract`, `kill`, `loot_raid`, `deliver`, `visit_zone`, `quest_item`.
   - Thêm vật phẩm nhiệm vụ mẫu `quest_beacon_sample` (`kind = "quest"`, `lock = "quest"`, không bán/xóa được).
   - Khai báo `src/Shared/Config/Quests.luau` (mốc reset UTC ngày/tuần, giới hạn ghim HUD = 1, phím mở bảng mặc định `J` trong `Config/Keys.luau` — TẠM).
   - Viết logic thuần `src/Shared/Util/Quests.luau`: kiểm điều kiện nhận, chu kỳ `daily`/`weekly`, tiến độ, reset khi chết, kiểm tra & trừ đồ nộp (balo trước rồi kho), trao đủ 5 loại thưởng (tràn đồ vào `mailbox`), luật nhận lại đồ nhiệm vụ NPC giao (D-074).
   - Mở rộng trường tùy chọn trên `Profile.Quests` (`standing`, `repeatables`, `pinned`, `unlocks`, `acceptedAt`, `period`) tương thích hồ sơ cũ.
2. **Server & kết nối hệ thống có sẵn:**
   - Thêm `src/Server/Services/QuestService.luau` xử lý Remote (kiểm kiểu, tần suất, khoảng cách tới Bảng Nhiệm Vụ khi nhận/trả/nhận lại đồ, trạng thái trận). Mọi đổi đồ/tiền/thưởng đi qua `TransactionService.run`.
   - Nối `ShopService.luau` đọc mức quan hệ thật từ `Profile.quests.standing[npcId]` thay cho thuộc tính tạm `ShopLevel_*`.
   - Nối sự kiện căn cứ (`StarterService`, `StashService`, `ShopService`, `CraftingService`) và sự kiện trận (`RaidService`, `EnemyService`/`CombatService`, vùng nhiệm vụ `questZone` trên map) để cập nhật tiến độ riêng từng người trong tổ đội (D-016).
   - Ghi nhận đồ `loot_raid` tạm trong phiên trận và chỉ cộng tiến độ khi người chơi rút an toàn.
3. **Client & UI (chuẩn Tactical Comic-Tactile, đa ngôn ngữ `en`/`vi`):**
   - Thêm `src/Shared/Localization/QuestStrings.luau` (đầy đủ `en` và `vi`, không viết cứng chữ hiển thị).
   - Thêm `src/Client/Controllers/QuestController.luau`, `src/Client/UI/QuestBoardScreen.luau` (nhận/trả/nhận lại đồ tại căn cứ), `src/Client/UI/QuestJournalScreen.luau` (mở bằng phím `J` hoặc nút HUD, 3 tab `Active` / `Bench Lv.3` / `Completed`), `src/Client/UI/QuestTrackerHud.luau` (ghim tối đa 1 nhiệm vụ có nút thu gọn, mặc định thu gọn trên điện thoại, kèm nút mở bảng nhiệm vụ và toast).
   - Dùng `MinimapShapes` / dấu khu nhiệm vụ sẵn có để đánh dấu khu nhiệm vụ đang nhận (D-025).
4. **Kiểm thử tự động:**
   - Thêm `tests/Quests.spec.luau` kiểm toàn bộ logic thuần: nhận/trả, `loot_raid` vs `deliver`, trừ từ balo rồi kho, tràn đồ vào `mailbox`, nhận thưởng lặp lại (idempotent), `resetOnDeath`, luật D-074 nhận lại đồ nhiệm vụ, reset Daily/Weekly UTC, tăng `standing` NPC, hủy nhiệm vụ lặp, tương thích hồ sơ cũ.

## Không làm trong task này

- Không viết danh sách đầy đủ nhiệm vụ lên mức Quen thuộc và Tin tưởng cho cả 6 thương nhân (chờ chốt lính/quái & điểm trên map ở GĐ5).
- Không làm nhiệm vụ chuyên biệt mở đồ cấp 6 (GĐ5) và nhiệm vụ PvP (GĐ7).
- Không dựng UI lên cấp / cây kỹ năng tiêu điểm XP (GĐ4.3 — GĐ4.2 chỉ cộng XP vào `Profile.progress.xp`).
- Không sửa giao diện/bố cục 6 quầy bán hàng (nhánh GĐ4.1 / `ui-quay`).
- Không đụng `assets/maps/`, `extraction-game` gốc đang giữ nhánh `menu-dev-v2`, hay `extraction-game-sanh-can-cu`.

## File đã tạo và đã sửa

- **Mới:** `src/Shared/Data/Quests.luau`, `src/Shared/Config/Quests.luau`, `src/Shared/Util/Quests.luau`, `src/Shared/Localization/QuestStrings.luau`, `src/Server/Services/QuestService.luau`, `src/Server/Services/QuestRaidService.luau`, `src/Client/Controllers/QuestController.luau`, `src/Client/UI/QuestWidgets.luau`, `src/Client/UI/QuestBoardScreen.luau`, `src/Client/UI/QuestJournalScreen.luau`, `src/Client/UI/QuestTrackerHud.luau`, `tests/Quests.spec.luau`, `docs/design/GD4/nhiem-vu.md`, `docs/design/GD4/nhiem-vu-ui.html`, `docs/design/GD4/GD4.2-*.png`, `docs/demos/GD4.2-nhiem-vu.md`.
- **Cập nhật tối thiểu:** `src/Shared/Contracts/Remotes.luau`, `src/Shared/Contracts/UIActions.luau`, `src/Shared/Config/Keys.luau`, `src/Shared/Config/Base.luau`, `src/Shared/Util/Profile.luau`, `src/Shared/Data/ItemGroups/Loot.luau`, `src/Shared/Models/Icons.luau`, `src/Shared/Localization/Strings.luau`, `src/Server/Services/ShopService.luau`, `src/Server/Services/StarterService.luau`, `src/Server/Services/StashService.luau`, `src/Server/Services/RaidService.luau`, `docs/design/quyet-dinh-moi.md`, `docs/TIEN-DO.md`.

## Cách xem (Tuán tự làm sau khi triển khai)

1. `git checkout codex/tiep-quan-gd4-nhiem-vu` và đồng bộ qua Rojo vào đúng place (`base.project.json` cổng 34873 cho ExtractionDemo, `default.project.json` cổng 34872 cho Map1).
2. Tại căn cứ (ExtractionDemo), tới Bảng Nhiệm Vụ ở khu nhiệm vụ, mở tab `Starter`, lần lượt hoàn thành `q_start_01` → `q_start_04`.
3. Kiểm các tab mở khóa (`Weapons`, `Gear`, `Materials`, `Daily / Weekly`), bấm nhận `q_sample_weapons_rep`, `q_sample_zone`, `q_sample_qitem`, `q_daily_loot`, ghim 1 nhiệm vụ lên HUD.
4. Nhấn phím `J` (hoặc bấm nút `Quests` trên HUD) để xem 3 tab `Active`, `Bench Lv.3`, `Completed`.
5. Vào trận (Map1): kiểm dấu khu nhiệm vụ trên minimap, hạ địch, nhặt vật liệu `loot_raid`, mang `quest_beacon_sample` vào khu nhiệm vụ; thử chết để xác nhận `q_sample_zone` reset tiến độ và `quest_beacon_sample` nhận lại miễn phí tại Bảng Nhiệm Vụ.
6. Hoàn thành `q_sample_weapons_rep`, trả tại Bảng Nhiệm Vụ → mở quầy Vũ Khí kiểm `wpn_pistol_sample` đã mở khóa theo standing Lv.2.
7. Bật giả lập điện thoại (844×390): xác nhận hộp ghim mặc định thu gọn, nút mở bảng rõ ràng, không che cụm điều khiển.

## Bằng chứng đính trong PR (khi hoàn thành Cổng 2)

- Ảnh Play PC (Bảng Nhiệm Vụ, Active Quests `J`, HUD Tracker + Toast) và Play giả lập điện thoại (844×390) ở cả `en-us` và `vi-vn`.
- Output `lune run tests/run`, `stylua --check src tests tools scripts`, `selene src tests tools scripts`, `rojo build` hai place và `lune run scripts/check-places`.

## Giả thuyết cần thử

- Gom nhận/trả nhiệm vụ về một Bảng Nhiệm Vụ chung có giúp vòng đi sau trận ở căn cứ (Bán → Cất → Trả/Nhận nhiệm vụ → Vào trận) nhanh và dễ tìm hơn không?
- Hộp ghim 1 nhiệm vụ dạng thu gọn trên điện thoại + nút mở nhanh Bảng nhiệm vụ có đủ rõ mà không che tầm nhìn khi giao tranh không?

## Tiêu chí đạt

- [ ] Mọi thao tác nhận, trả và nhận lại đồ nhiệm vụ chỉ thực hiện tại Bảng Nhiệm Vụ chung; 6 quầy mua bán không có tab nhiệm vụ.
- [ ] Phân biệt chính xác `loot_raid` (chỉ tính đồ nhặt trong trận và rút an toàn) và `deliver` (trừ từ balo rồi kho trong cùng giao dịch).
- [ ] Đủ 5 loại thưởng, tràn đồ chuyển vào `mailbox`, trả lặp lại (gửi trùng Remote) không nhân đôi thưởng.
- [ ] Luật D-074 hoạt động đúng: đồ nhiệm vụ không bán/xóa được; chết thì đồ NPC giao nhận lại miễn phí tại Bảng Nhiệm Vụ.
- [ ] `ShopService` mở khóa `wpn_pistol_sample` dựa trên `Profile.quests.standing.weapons >= 2` sau khi trả `q_sample_weapons_rep`.
- [ ] Nhiệm vụ lặp Daily/Weekly reset đúng mốc 00:00 UTC / Thứ Hai 00:00 UTC và hủy được; chuỗi khởi đầu không hủy được.
- [ ] Phím `J` / nút HUD mở bảng 3 tab (`Active`, `Bench Lv.3`, `Completed`); HUD ghim tối đa 1 nhiệm vụ, điện thoại mặc định thu gọn kèm toast.
- [ ] Output Studio không có dòng đỏ.
- [ ] Đổi ngôn ngữ sang English và Tiếng Việt: chữ không tràn, không còn chữ viết cứng.
- [ ] CI xanh.

## Câu hỏi cho Tuán (nếu có)

- Anh duyệt thiết kế và 4 bản vẽ UI ở trên để bắt đầu triển khai code Cổng 2 trên nhánh `codex/tiep-quan-gd4-nhiem-vu` chứ?
- Phím mở nhanh Bảng nhiệm vụ đang để tạm `J` (PC) — anh có muốn đổi phím khác không?

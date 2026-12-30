# GĐ4.2 · Hệ thống Nhiệm vụ

**Trạng thái:** Đã duyệt Cổng 1 (28/12/2026; ghi chú điều chỉnh HUD điện thoại: thu gọn và làm nhỏ hơn nút mở bảng nhiệm vụ).
**Tham chiếu:** D-015, D-016, D-018, D-025, D-052, D-074, CX-010, CX-012, CX-020. · [Phiếu demo](../../demos/GD4.2-nhiem-vu.md)

## 1. Bản vẽ UI chờ duyệt

Chuẩn đồ họa theo `UI-STYLE-RULE.md` (Tactical Comic-Tactile, vỏ tối `#2C323D`, thân `#F2EFE7` chấm bi, ô đồ nền trắng `#FFFFFF`, không gắn stroke lên chữ, giao diện demo dùng tiếng Anh kèm khóa chuỗi `en`/`vi`).

| Màn hình | Tệp | Minh họa |
|---|---|---|
| Quest Board — PC (1280×720) | [GD4.2-bang-nhiem-vu-pc.png](GD4.2-bang-nhiem-vu-pc.png) | Bảng nhận/trả nhiệm vụ chung tại căn cứ, chia tab theo NPC (`Starter`, 6 thương nhân, `Daily / Weekly`), chọn `Range & Field Test` sẵn sàng nhận thưởng mở quan hệ NPC Vũ Khí. |
| Active Quests (`J`) & HUD Tracker — PC (1280×720) | [GD4.2-theo-doi-pc.png](GD4.2-theo-doi-pc.png) | Hộp ghim 1 nhiệm vụ trên HUD kèm nút mở bảng nhiệm vụ, toast tiến độ, và cửa sổ `Active Quests` 3 tab (`Active`, `Bench Lv.3`, `Completed`). |
| Quest Board / Active Quests — Điện thoại (844×390) | [GD4.2-dien-thoai.png](GD4.2-dien-thoai.png) | Giao diện cảm ứng 2 cột gọn, nút lớn ≥ 44px, chữ không tràn. |
| HUD nhiệm vụ — Điện thoại (844×390) | [GD4.2-hud-dien-thoai.png](GD4.2-hud-dien-thoai.png) | Khung ghim mặc định thu gọn thành nút nhỏ kèm nút mở Bảng nhiệm vụ đang nhận và toast gọn, không che cụm nút bắn/di chuyển. |

Nguồn vẽ HTML: [nhiem-vu-ui.html](nhiem-vu-ui.html).

## 2. Khung dữ liệu nhiệm vụ (Data-driven)

Mọi nhiệm vụ khai báo bằng dữ liệu thuần trong `src/Shared/Data/Quests.luau`, dùng chung giữa server, client và test Lune:

| Trường | Kiểu | Ý nghĩa |
|---|---|---|
| `id` | `string` | Mã duy nhất (snake_case, ví dụ `q_start_01`). |
| `giver` | `string` | Tab NPC sở hữu: `starter`, `weapons`, `gear`, `medic_trader`, `supplies`, `materials`, `misc`. |
| `category` | `"starter" \| "trader" \| "daily" \| "weekly" \| "special"` | Nhóm hiển thị trên bảng và lọc. |
| `repeatable` | `"none" \| "daily" \| "weekly"` | Một lần hay làm mới theo chu kỳ Ngày / Tuần (UTC). |
| `prereqs` | `{ quests?: { string }, standing?: { [string]: number } }` | Điều kiện nhận: nhiệm vụ trước phải xong và/hoặc mức quan hệ NPC tối thiểu. |
| `resetOnDeath` | `boolean` | `true` thì khi chết trong trận, tiến độ chưa trả của nhiệm vụ bị đặt lại về `0`. |
| `map` | `string?` | Giới hạn map (nếu có); `nil` là làm được ở mọi map. |
| `questItemGrant` | `{ id: string, count: number }?` | Món nhiệm vụ NPC giao miễn phí khi nhận (gắn `lock = "quest"`, `quest = questId`). |
| `objectives` | `{ ObjectiveDef }` | Danh sách mục tiêu (mọi mục tiêu đạt mới đủ điều kiện trả). |
| `rewards` | `RewardDef` | Đủ 5 loại: `money`, `xp`, `items`, `standing` (`{ npc, level }`), `unlocks` (mã hàng/tính năng). |

### Bảy kiểu mục tiêu chuẩn

| Kiểu (`kind`) | Luật tính tiến độ | Lưu ý |
|---|---|---|
| `base_action` | Sự kiện tại căn cứ: `claim_starter`, `stash_item`, `sell_item`, `buy_item`, `craft_item`. | Server bắn sự kiện ngay sau khi giao dịch thành công. |
| `extract` | Rút an toàn khỏi trận (có thể lọc `map`). | Chỉ cộng khi server trận xác nhận rút thành công. |
| `kill` | Hạ kẻ địch trong trận (lọc `soldier` / `monster` hoặc `enemyId`). | Tiến độ tính riêng từng người trong tổ đội (D-016). |
| `loot_raid` | **Thu thập trong trận:** đếm khi nhặt món trong trận và **mang rút an toàn về căn cứ** (lọc `itemId` hoặc `itemKind`). | **Đồ mua ở quầy NPC không tính.** Chết hoặc vứt trước khi rút thì không cộng. |
| `deliver` | **Nộp vật phẩm:** kiểm tra và trừ khi bấm trả nhiệm vụ tại Bảng Nhiệm Vụ. | Chấp nhận đồ từ **balo trước, rồi tới rương kho**. Trừ trong cùng giao dịch `TransactionService.run` với cộng thưởng. |
| `visit_zone` | Bước vào khu nhiệm vụ trên map (`zoneId`). | Khu nhiệm vụ đang nhận tự hiện dấu trên bản đồ lớn & minimap (D-025). |
| `quest_item` | `mode = "deliver_to_zone"`: mang món NPC giao tới khu nhiệm vụ; `mode = "find_in_raid"`: nhặt đồ nhiệm vụ đặc biệt trong map mang về. | Áp luật chung **D-074**: chết thì đồ NPC giao nhận lại miễn phí tại Bảng Nhiệm Vụ; đồ tìm trong map bị mất phải tìm lại. |

## 3. Luồng tương tác & quy tắc vận hành

1. **Khu / Bảng Nhiệm Vụ chung tại căn cứ (CX-020):**
   - Toàn bộ thao tác **Nhận nhiệm vụ**, **Trả nhiệm vụ**, **Nhận lại đồ nhiệm vụ khi chết** và **Hủy nhiệm vụ lặp** đều nằm ở **Bảng Nhiệm Vụ chung** ở khu nhiệm vụ (chia tab: `Starter`, `Weapons`, `Gear`, `Medical`, `Supplies`, `Materials`, `Misc`, `Daily / Weekly`).
   - Không mở tab nhiệm vụ ở 6 quầy mua bán (GĐ4.1); sáu quầy chỉ đọc mức quan hệ từ hồ sơ.
2. **Bảng theo dõi nhiệm vụ đang nhận (mở mọi lúc):**
   - Mở/đóng ở cả căn cứ lẫn trong trận bằng phím **`J`** (thông số TẠM trong `src/Shared/Config/Keys.luau`) hoặc nút biểu tượng nhiệm vụ trên HUD.
   - Ba tab: **`Active`** (đang nhận, gồm nút `Pin` / `Unpin` và nút `Abandon` cho nhiệm vụ lặp), **`Bench Lv.3`** (đọc đồng bộ tiến độ nhiệm vụ nâng cấp 3 từ `room.stations` của GĐ4.4; vẫn nhận trực tiếp tại menu nâng bàn), **`Completed`** (đã hoàn thành).
3. **HUD theo dõi & Toast (CX-020):**
   - Ghim **tối đa 1 nhiệm vụ** dạng hộp gọn ở góc màn hình, có nút thu gọn/mở rộng và **nút mở Bảng nhiệm vụ đang nhận**.
   - Trên điện thoại, hộp ghim **mặc định thu gọn** thành nút nhỏ cạnh nút mở bảng để không che tầm nhìn và cụm nút điều khiển.
   - Hiện **toast** gọn khi tiến độ mục tiêu tăng, hoàn thành nhiệm vụ, hoặc khi mở khóa chu kỳ Ngày/Tuần mới.
4. **Hủy nhiệm vụ:**
   - Nhiệm vụ lặp Ngày/Tuần được phép hủy (mất tiến độ đang làm, thu hồi đồ nhiệm vụ NPC giao nếu có, vẫn giữ cờ `lastPeriod` nếu đã nhận/trả trong chu kỳ theo cấu hình).
   - Chuỗi khởi đầu (`starter`) không có nút hủy.
5. **Chu kỳ Ngày / Tuần (CX-020):**
   - `daily`: làm mới lúc **00:00 UTC** hằng ngày (`YYYY-MM-DD`).
   - `weekly`: làm mới lúc **Thứ Hai 00:00 UTC** hằng tuần (`YYYY-Www`).
   - Server kiểm tra mã chu kỳ mỗi lần mở bảng hoặc nạp hồ sơ; không cần tác vụ nền chạy định kỳ.
6. **Năm loại thưởng & an toàn giao dịch:**
   - Toàn bộ bước kiểm điều kiện → trừ đồ `deliver` (nếu có) → cộng `money`, `xp` (vào `progress.xp`), `items` (vào balo, phần dư chuyển sang `mailbox`), cập nhật `standing[npcId]` (1 → 2 → 3) và `unlocks` chạy trong **một** `TransactionService.run`.
   - `ShopService.luau` đọc mức quan hệ thật từ `Profile.quests.standing[npcId]` thay cho thuộc tính tạm `ShopLevel_*`. (Với test dev vẫn giữ fallback cấu hình dev nếu cần.)
7. **Tổ đội (D-016):**
   - Mỗi người có tiến độ nhiệm vụ riêng; hạ địch hoặc vào khu chỉ cộng cho người đạt điều kiện tương ứng (riêng `kill` tính người có tham gia hạ/sở hữu phát bắn kết liễu theo luật server).
8. **Không giới hạn số nhiệm vụ nhận cùng lúc (D-016).**
9. **Đồ nhiệm vụ (D-052, D-074):**
   - Chiếm ô như đồ thường, mang `lock = "quest"`, `quest = questId`; không bán, không xóa vào thùng rác, không lục được từ xác.
   - Nếu chết khi đang mang đồ nhiệm vụ do NPC giao, Bảng Nhiệm Vụ hiện nút `Reclaim Quest Item` để nhận lại miễn phí (vào balo hoặc `mailbox` nếu balo đầy).

## 4. Bộ nhiệm vụ đợt GĐ4.2 (Chuỗi khởi đầu + mẫu đủ kiểu)

Số tiền, XP và số lượng vật phẩm bên dưới là **số TẠM** trong `src/Shared/Data/Quests.luau` (dễ chỉnh khi test kinh tế).

### Chuỗi khởi đầu (`starter` — dạy cơ chế cơ bản)

| Mã | Tên (EN) | Mục tiêu | Luật | Thưởng (TẠM) |
|---|---|---|---|---|
| `q_start_01` | First Kit | `base_action`: nhận gói khởi đầu (`claim_starter` × 1) | Không reset khi chết | 150 tiền · 50 XP |
| `q_start_02` | First Run | `extract`: vào trận và rút an toàn × 1 | Cần `q_start_01` | 300 tiền · 100 XP · 1 `med_bandage` |
| `q_start_03` | Pack & Stash | `loot_raid`: thu thập 2 vật liệu trong trận mang về + `base_action`: cất 1 món vào rương kho | Cần `q_start_02` | 400 tiền · 120 XP |
| `q_start_04` | Trade Basics | `base_action`: bán 1 món cho NPC thu mua **+ `deliver`**: nộp 2 `item_scrap_metal` (balo/kho) | Cần `q_start_03` | 500 tiền · 150 XP · mở khóa tab thương nhân & Daily/Weekly |

### Nhiệm vụ mẫu phủ đủ mọi kiểu còn lại (5 nhiệm vụ)

| Mã | Tab | Tên (EN) | Kiểu mục tiêu chính | Luật / Mục đích kiểm | Thưởng (TẠM) |
|---|---|---|---|---|---|
| `q_sample_weapons_rep` | `weapons` | Range & Field Test | `kill`: hạ 3 địch bất kỳ | Cần `q_start_04`. Kiểm mở khóa hàng GĐ4.1 (`wpn_pistol_sample`). | 600 tiền · 180 XP · 1 `med_bandage` · **Weapons standing 1 → 2** · mở khóa `wpn_pistol_sample` |
| `q_sample_zone` | `gear` | Marlow Recon | `visit_zone`: vào khu nhiệm vụ trên map + `extract`: rút an toàn × 1 | Cần `q_start_04`. **`resetOnDeath = true`**. Kiểm dấu khu nhiệm vụ trên map (D-025) và reset khi chết. | 450 tiền · 150 XP |
| `q_sample_qitem` | `materials` | Signal Beacon | `quest_item` (`deliver_to_zone`): mang món nhiệm vụ `quest_beacon_sample` NPC giao tới khu nhiệm vụ | Cần `q_start_04`. Kiểm luật **D-074** (khóa bán/xóa, chết thì nhận lại ở Bảng Nhiệm Vụ). | 550 tiền · 160 XP · 2 `item_scrap_metal` |
| `q_daily_loot` | `daily` | Daily Scavenger | `loot_raid`: thu thập 3 vật liệu trong trận mang về | Cần `q_start_04`. Lặp **Daily** (00:00 UTC). Kiểm nút hủy & chu kỳ ngày. | 400 tiền · 100 XP |
| `q_weekly_combat` | `weekly` | Weekly Patrol | `kill`: hạ 10 địch + `extract`: rút an toàn × 2 | Cần `q_start_04`. Lặp **Weekly** (Thứ Hai 00:00 UTC). Kiểm chu kỳ tuần. | 1.200 tiền · 400 XP · 2 `med_bandage` |

## 5. Lưu trữ dữ liệu (`Profile.luau`)

Mở rộng **tùy chọn** trên `Profile.Quests` (tương thích hồ sơ cũ, không làm mất dữ liệu):

```luau
export type QuestState = {
	counts: { [string]: number },
	acceptedAt: number?, -- mốc thời gian UTC khi nhận
	period: string?, -- mã chu kỳ daily/weekly lúc nhận
}

export type Quests = {
	active: { [string]: QuestState },
	done: { [string]: boolean },
	standing: { [string]: number }?, -- npcId -> 1 (Stranger) | 2 (Familiar) | 3 (Trusted); mặc định 1
	repeatables: { [string]: { lastPeriod: string } }?, -- questId -> chu kỳ đã trả gần nhất
	pinned: string?, -- tối đa 1 questId ghim trên HUD
	unlocks: { [string]: boolean }?, -- cờ mở khóa hàng/nhóm nhiệm vụ từ phần thưởng
}
```

Đồ thu thập trong trận (`loot_raid`) được server trận ghi nhận tạm trên phiên trận (`pickedInRaid`), chỉ cộng vào `counts` khi người chơi **rút an toàn** (nếu chết hoặc rời trận thì bỏ).

## 6. Ngoài phạm vi GĐ4.2

- Danh sách đầy đủ nhiệm vụ lên mức Quen thuộc và Tin tưởng cho cả 6 thương nhân (viết sau GĐ5 khi chốt lính, quái và các khu trên Hồ Marlow).
- Nhiệm vụ chuyên biệt mở đồ cấp 6 (GĐ5) và nhiệm vụ PvP (GĐ7).
- Giao diện lên cấp và cây kỹ năng tiêu điểm XP (GĐ4.3 — GĐ4.2 chỉ cộng XP vào `Profile.progress.xp`).
- Thay đổi bố cục/UI của 6 quầy mua bán (giữ nguyên nhánh GĐ4.1 / `ui-quay`, chỉ nối hàm đọc `standing` trong `ShopService.luau`).

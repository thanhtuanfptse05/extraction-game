# Phiếu demo GĐ4.3: Kinh nghiệm, Cấp độ, Sách XP & Khung Cây kỹ năng

- **Mã task:** GĐ4.3
- **Người làm:** Antigravity / Codex
- **Nhánh:** `codex/tiep-quan-gd4-ky-nang`
- **Brief:** [Thiết kế GĐ4.3](../design/GD4/kinh-nghiem-ky-nang.md)
- **Bản thiết kế chờ duyệt:**
  - [Skill Tree Radial Framework — PC (1280×720)](../design/GD4/GD4.3-ky-nang-pc.png)
  - [Skill Tree Radial Framework — Điện thoại (844×390)](../design/GD4/GD4.3-ky-nang-dien-thoai.png)
  - Nguồn HTML: [ky-nang-ui.html](../design/GD4/ky-nang-ui.html)
- **Trạng thái:** Đã duyệt

## Mục tiêu

Dựng hệ thống **Kinh nghiệm (XP), Cấp độ, Sách kinh nghiệm** và **khung 3 nhánh Cây kỹ năng** (chỉ dựng khung và luồng cộng/rút điểm theo `CX-023`, chưa điền hiệu ứng chi tiết từng kỹ năng cho tới khi hoàn thiện toàn bộ gameplay).

## Sẽ làm (sau khi duyệt Cổng 1)

1. **Cấu hình, dữ liệu & logic thuần (`tests/Progression.spec.luau`):**
   - `src/Shared/Config/Progression.luau`: cấp tối đa TẠM (`30`), bảng XP lên cấp, nguồn XP trận TẠM (hạ lính, hạ quái, rút an toàn), phí Respec mỗi điểm đã cộng TẠM (`200`), 3 bậc Sách XP (`+150` / `+500` / `+1.500`), sơ đồ khung tỏa tròn từ `CORE` ra 3 nhánh (`combat`, `survival`, `scavenging`) × 6 nút phân nhánh × 3 bậc = 54 điểm tối đa (kèm tọa độ `(x, y)` và liên kết `requires`).
   - `src/Shared/Util/Progression.luau`: cộng XP (hỗ trợ hệ số `xpMultiplier` cho đồ tăng tốc GĐ8.3), tự lên cấp và cấp điểm kỹ năng (`Profile.progress`), cộng điểm vào ô khung (kiểm điều kiện ô trước & điểm còn lại), Respec toàn bộ mất tiền qua `Transaction.run`, dùng Sách XP ở căn cứ qua `Transaction.run`.
   - Thêm 3 món Sách XP (`item_xp_book_small`, `item_xp_book_medium`, `item_xp_book_large`, `kind = "loot"`, cất được vào ô an toàn) trong `ItemGroups/Loot.luau` + icon tạm trong `Models/Icons.luau`.
2. **Server (cả hai place):**
   - `src/Server/Services/ProgressionService.luau` (`base` + `raid` chung): đồng bộ `ProgressState`, xử lý cộng điểm, Respec (chỉ ở `base`), dùng Sách XP (chỉ ở `base`, `TransactionService.run`), và ghi nhận XP trận (hạ địch, rút an toàn — chết vẫn giữ nguyên XP đã kiếm theo D-017).
   - `src/Server/Services/ProgressionRaidService.luau` (`Places = { "raid" }`): nghe `CombatService.onKilled` để cộng XP hạ địch (tách riêng theo `PlaceRole.spec.luau`), và nối `RaidService` thưởng XP khi rút an toàn.
3. **Client UI & đa ngôn ngữ (`en`/`vi`):**
   - `src/Shared/Localization/ProgressionStrings.luau` (gộp vào `Strings.luau`).
   - Thêm hành động `skills` trong `Contracts/UIActions.luau` và phím tạm **`K`** trong `Config/Keys.luau`.
   - `src/Client/Controllers/ProgressionController.luau`, `src/Client/UI/SkillTreeScreen.luau` (bảng mạch sơ đồ nút tỏa tròn kéo-thả pan + phóng to/thu nhỏ, đường nối sáng theo nhánh, chuẩn Tactical Comic-Tactile theo 2 bản vẽ PC & điện thoại).

## Không làm trong task này

- Không điền chi tiết từng kỹ năng hay cộng chỉ số thật vào combat/di chuyển/lục đồ (để sau khi hoàn thiện hết gameplay theo `CX-023`).
- Không bán Đồ tăng tốc XP bằng Robux (thuộc GĐ8.3; chỉ chừa hệ số nhân `xpMultiplier`).
- Không làm danh hiệu, huy hiệu hay bảng xếp hạng (để sau theo D-017).

## File sẽ sửa (khi duyệt Cổng 1)

- Mới: `src/Shared/Config/Progression.luau`, `src/Shared/Util/Progression.luau`, `src/Shared/Localization/ProgressionStrings.luau`, `src/Server/Services/ProgressionService.luau`, `src/Server/Services/ProgressionRaidService.luau`, `src/Client/Controllers/ProgressionController.luau`, `src/Client/UI/SkillTreeScreen.luau`, `tests/Progression.spec.luau`.
- Cập nhật tối thiểu: `src/Shared/Contracts/Remotes.luau`, `src/Shared/Contracts/UIActions.luau`, `src/Shared/Config/Keys.luau`, `src/Shared/Data/ItemGroups/Loot.luau`, `src/Shared/Models/Icons.luau`, `src/Shared/Localization/Strings.luau`, `src/Server/Services/RaidService.luau`, `docs/TIEN-DO.md`.

## Cách xem (Tuán tự làm sau khi triển khai)

1. `git checkout codex/tiep-quan-gd4-ky-nang` và đồng bộ Rojo vào ExtractionDemo (34873) / Map1 (34872).
2. Nhấn **`K`** để mở màn `Level & Skills`: xem cấp độ, thanh XP, điểm kỹ năng, khung 3 nhánh (`Combat`, `Survival`, `Scavenging`).
3. Dùng Sách XP ở căn cứ → kiểm XP tăng, tự lên cấp và nhận điểm kỹ năng; thử cộng điểm vào ô khung rồi bấm `Respec All` kiểm trừ tiền và hoàn lại toàn bộ điểm.
4. Vào trận hạ địch hoặc rút an toàn → kiểm XP giữ nguyên kể cả khi chết.

## Tiêu chí đạt

- [ ] Cộng XP tự lên cấp và cấp điểm kỹ năng đúng bảng Config (cấp tối đa 30, không mất XP khi chết).
- [ ] Sách XP chỉ dùng được ở căn cứ qua `TransactionService.run`, trong trận cất được vào ô an toàn.
- [ ] Khung sơ đồ tỏa tròn 3 nhánh × 6 nút phân nhánh × 3 bậc cộng điểm đúng điều kiện nút cha, kéo-thả pan/zoom mượt; Respec chỉ ở căn cứ và trừ tiền qua `TransactionService.run`.
- [ ] Phím `K` mở/đóng bảng; UI chạy tốt trên PC và điện thoại (844×390), đổi `en`/`vi` không tràn chữ; CI xanh.

## Câu hỏi cho Tuán (nếu có)

- Anh duyệt 2 bản vẽ khung UI và phiếu GĐ4.3 này (phím mở tạm **`K`**) để tôi triển khai code + test Lune luôn chứ?

## Bổ sung 01/01/2027: dựng bản điện thoại theo bản vẽ

Tuán: “sửa lại cây kỹ năng trên điện thoại chữ vẫn quá nhỏ”. Bản đang chạy thu cả bảng máy tính còn một nửa nên chữ chỉ cao 6 đến 8 điểm. Nay dựng riêng theo [bản vẽ điện thoại đã duyệt](../design/GD4/GD4.3-ky-nang-dien-thoai.png) (`src/Client/UI/SkillTreeCompact.luau`): chữ từ 13 trở lên, nút chính cao 44, máy tính giữ nguyên.

Khác bản vẽ, vì bản vẽ có 3 nút mỗi nhánh còn game có 6:

- Tên nhánh Scavenging nằm trên nút thấp nhất bên trái thay vì sát góc; hai nút phóng to, thu nhỏ xếp dọc.
- Thanh tiêu đề có thêm số XP tới cấp sau; nút Respec ghi luôn số tiền.
- Có dòng nói nút đang chọn cộng được chưa và thiếu gì.

## Bổ sung 01/01/2027: chỉ mở ở căn cứ, thêm nút trên điện thoại (D-193)

Duyệt: Tuán chọn “Chỉ ở căn cứ” trên thẻ, kèm [bản vẽ nút](../design/GD4/GD4.3-nut-ky-nang-dien-thoai.png).

| Câu hỏi | Trả lời |
|---|---|
| Kích hoạt | Ở căn cứ, không mở màn nào khác: phím K trên máy tính, nút tròn cạnh ô nhiệm vụ trên điện thoại. |
| Khi nào không được | Trong trận: nút không hiện, bấm K không có gì xảy ra. Lệnh cộng điểm gửi từ trận bị server từ chối, báo “Only available at the base.” |
| Trạng thái của nút | Có điểm chưa cộng: ô số vàng. Hết điểm: không có ô số. Đang bấm: nền vàng. |
| Chỉnh HUD | Nút dời, đổi cỡ, làm mờ được như các nút khác. Mẫu người chơi đã lưu vẫn giữ; nút mới nằm ở chỗ mặc định, vướng thì tự sang ô trống gần nhất. |

Cách xem: ở căn cứ trên điện thoại (hoặc máy giả lập 844 × 390), chạm nút cạnh Quests, cộng một điểm, đóng lại thì số trên nút giảm một. Vào trận, bấm K không mở gì.

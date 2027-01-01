# Phiếu demo GĐ5.1: Khung Cơ chế Kẻ địch đầy đủ (CX-024)

- **Mã task:** GĐ5.1
- **Người làm:** Antigravity / Codex
- **Nhánh:** `codex/tiep-quan-gd5-ke-dich`
- **Brief:** [Thiết kế cơ chế GĐ5.1](../design/GD5/ke-dich.md)
- **Trạng thái:** Đã chốt cơ chế (`CX-024`) — chỉ số kẻ địch & tỷ lệ rơi đồ là **TẠM**

## Mục tiêu

Triển khai đầy đủ **khung cơ chế kẻ địch GĐ5.1** (không đụng hình ảnh/model/trau chuốt UI):
- Phát hiện tức thì (`!` khi nhìn thấy, `?` khi nghe tiếng/tìm vị trí cuối) + phản ứng bị bắn tỉa từ xa.
- Chiến thuật Lính: tìm vật nấp thật, chia vai bọc sườn `45°–75°` khi có ≥ 2 lính, và đủ 3 phản ứng với đồ ném (khói, lửa, né lựu đạn nổ <10 stud).
- Tương tác Lính–Quái hạn chế ở cự ly gần (đánh xong mục tiêu đang đánh rồi vòng sau ưu tiên người chơi).
- Lớp vỏ thân Quái **vĩnh viễn không vỡ**, bắn trúng đầu xuyên 100% (`CombatService.wearShell`).
- 6 kiểu địch (3 Lính + 3 Quái có chiêu húc thẳng / gọi bầy) + khung móc sẵn cho Trùm (thiết kế Trùm sau) + 3 tầng rơi đồ & XP **TẠM**.
- Khung hiển thị tối giản trên đầu địch (`?`/`!`, thanh máu hiện `5s` sau trúng, `AlwaysOnTop = false` không xuyên tường).

## File triển khai

- Mới: `src/Shared/Util/EnemyTactics.luau`, `src/Shared/Localization/EnemyStrings.luau`, `src/Client/Controllers/EnemyOverheadController.luau`, `tests/EnemyTactics.spec.luau`.
- Cập nhật: `src/Shared/Contracts/Attributes.luau`, `src/Shared/Contracts/Types.luau`, `src/Shared/Util/CombatMath.luau`, `src/Shared/Config/Enemies.luau`, `src/Shared/Data/Enemies.luau`, `src/Shared/Data/LootTables.luau`, `src/Shared/Localization/Strings.luau`, `src/Server/Services/CombatService.luau`, `src/Server/Services/EnemyService.luau`, `docs/design/quyet-dinh-moi.md`, `docs/TIEN-DO.md`.

## Tiêu chí đạt

- [ ] Toàn bộ cơ chế `CX-024` có logic thuần kiểm bằng Lune (`tests/EnemyTactics.spec.luau`).
- [ ] Mọi chỉ số kẻ địch, tỷ lệ rơi và XP đều ghi rõ `TẠM` trong Config/Data.
- [ ] StyLua, Selene (0 lỗi, 0 cảnh báo), Lune toàn bộ suite, Rojo build 2 place & `check-places` xanh.

# GĐ5.1 · Khung Cơ chế Kẻ địch đầy đủ (Lính & Quái)

**Trạng thái:** Đã chốt cơ chế (`CX-024`) — đang triển khai code + test Lune.
**Lưu ý quan trọng (`CX-024`):** Giai đoạn này **chỉ chốt cơ chế và thiết kế mềm** (không đụng hình ảnh/model/trau chuốt UI). **Mọi chỉ số kẻ địch** (máu, tốc độ, sát thương, tầm nhìn, hồi chiêu, cấp vỏ) **và mọi tỷ lệ rơi đồ / XP đều là TẠM** trong `Config/Enemies.luau`, `Data/Enemies.luau` và `Data/LootTables.luau` để cân bằng lại sau khi nối toàn bộ item thật.
**Tham chiếu:** D-008, D-019, D-021, D-025, D-088, D-104, D-105, D-117, CX-024. · [Phiếu demo](../../demos/GD5.1-ke-dich.md)

## 1. Phát hiện (`?` / `!`) & Phản ứng Bắn tỉa

- **Nhìn thấy mục tiêu:** Chuyển thẳng **`!`** (`alerted`) và giao chiến ngay sau độ trễ quay người (`soldierFaceTime = 0.6s`, TẠM) — **không** dùng thanh nghi ngờ dâng chậm khi nhìn thấy.
- **Nghe tiếng súng / tiếng nổ / đi tìm vị trí cuối:** Chuyển **`?`** (`suspicious`) và di chuyển kiểm tra.
- **Bị bắn từ ngoài tầm nhìn (>50 stud):** Lập tức chuyển **`!`**, tìm vật nấp chắn hướng đạn, gọi đồng đội trong `30` stud; tạm mở hướng quan sát về phía viên đạn trong `8s` để bắn trả nếu thấy, không thấy thì giữ nấp quan sát.
- **Trời luôn sáng (D-117):** Bỏ hoàn toàn hệ số tối/ban đêm trong `EnemyService`.

## 2. Chiến thuật Lính: Tìm vật nấp, Bọc sườn & Phản ứng Đồ ném

- **Chia vai động khi có ≥ 2 lính cùng giao chiến:** `1–2` lính tìm vật nấp thật gần nhất (`12–20` stud, nấp chắn hướng mục tiêu rồi ló bắn từng loạt), đồng thời `1` lính (ưu tiên Trinh sát) tìm đường vòng trái/phải `45°–75°` để bọc sườn.
- **Đủ 3 phản ứng với Đồ ném (móc sẵn `EnemyService.registerHazard` / `clearHazard`):**
  1. **Khói:** Mất tầm nhìn xuyên qua vùng khói → đi tới vị trí thấy lần cuối (N5).
  2. **Lửa:** Tự di chuyển thoát ra ngoài bán kính vùng cháy.
  3. **Lựu đạn nổ rơi gần chân (<10 stud):** Lính tản chạy ra ngoài tầm nổ trước khi kích nổ.

## 3. Tương tác Lính – Quái (D-008)

- Lính và Quái chỉ tấn công nhau ở **cự ly gần (`20–25` stud, TẠM)** khi chưa có mục tiêu người chơi.
- **Nếu đang đánh nhau dở:** Đánh xong mục tiêu hiện tại trước, sau đó ở **vòng chọn mục tiêu kế tiếp** luôn ưu tiên người chơi.

## 4. 6 kiểu Kẻ địch, Lớp vỏ Quái & Khung chờ Trùm

*(Mọi con số bên dưới là **TẠM**, đánh dấu rõ trong Config/Data để cân bằng sau.)*

### Nhóm Lính (3 kiểu)
1. **Lính Trinh sát (`enemy_soldier_scout`):** SMG/Lục, giáp T1 (TẠM), cơ động cao, ưu tiên vai bọc sườn.
2. **Lính Súng trường (`enemy_soldier_basic`):** Súng trường, giáp T2–T3 (TẠM), tìm vật nấp & gọi đồng đội.
3. **Lính Hạng nặng tinh anh (`enemy_soldier_heavy`):** Giáp T4–T5 (TẠM), đạn T4, máu `130` (TẠM), áp chế hỏa lực.

### Nhóm Quái (3 kiểu — Lớp vỏ thân vĩnh viễn không vỡ, bắn đầu xuyên 100%)
4. **Chó hoang (`enemy_monster_basic`):** Nhanh, không vỏ (`shellTier = 0`), xuyên T1, cắn gây chảy máu.
5. **Heo rừng bọc giáp (`enemy_monster_boar`):** **Vỏ thân T2 vĩnh viễn** (đầu xuyên 100%), **lao húc thẳng** ở cự ly `12–18` stud gây gãy xương, xuyên T2.
6. **Thú săn đầu đàn (`enemy_monster_alpha`):** **Vỏ thân T3 vĩnh viễn** (đầu xuyên 100%), **gọi bầy quái trong `30` stud** khi phát hiện mục tiêu, xuyên T3, gây chảy máu + chấn thương.

### Khung chờ Trùm (Boss)
- Chưa thiết kế Trùm cụ thể (để sau theo `CX-024`). Chỉ chừa sẵn cờ `isBoss = true`, tầng thưởng `rewardTier = "boss"` (`250 XP` TẠM) và bảng `loot_boss_corpse` (TẠM).

## 5. Rơi đồ, XP (TẠM) & Khung hiển thị trên đầu cơ bản

- **3 tầng rơi đồ & XP (TẠM):** Thường (`40 XP`), Tinh anh/Đầu đàn (`90 XP`), Khung Trùm (`250 XP`). Giữ luật D-105 không bao giờ rơi đầy 100% mọi ô.
- **Hiển thị khung cơ bản (`EnemyOverheadController.luau`):** Server đồng bộ `EnemyAlert`, `EnemyLastHit`, `EnemyArmorTier`, `EnemyShellTier`; Client gắn `BillboardGui` tối giản (`?` / `!` và thanh máu hiện `5s` sau khi trúng đòn, `AlwaysOnTop = false` không xuyên tường). Giao diện đẹp để sau.

# Cơ chế Phòng riêng, Nâng cấp phòng, Bàn Nâng Cấp, Sửa tại bàn, Bản vẽ & Hòm nhận đồ (`D-018`, `CX-028`)

> **Lưu ý:** Chỉ triển khai **cơ chế & logic thuần**, không động mỹ thuật/UI. Mọi con số (số ô từng bậc phòng, giá nâng cấp, phí sửa tại bàn, danh mục công thức cần bản vẽ) đều là **TẠM**.

## 1. Nâng cấp Phòng riêng 5 bậc (`Config/Room`, `Util/RoomUpgrade`, `RoomService`)

- 5 bậc phòng (TẠM):
  - Bậc 1: `6 × 5` (mặc định)
  - Bậc 2: `7 × 6` — phí `5.000` (TẠM)
  - Bậc 3: `8 × 7` — phí `15.000` (TẠM)
  - Bậc 4: `9 × 8` — phí `35.000` (TẠM)
  - Bậc 5: `10 × 9` — phí `75.000` (TẠM)
- **Chỉ tốn Tiền** (`data.money`, qua `TransactionService.run`), nâng ngay lập tức khi chủ phòng đứng trong phòng mình (`RoomUpgrade` remote), giữ nguyên toàn bộ vị trí các món đã đặt trên lưới.

## 2. Khung Bàn Nâng Cấp (`bench_upgrade`)

- Giữ trong `Data/RoomObjects` (`size = 2 × 1`) và `Config/Crafting` để dựng, đặt, dời, xoay và nâng cấp trong phòng riêng như các bàn khác; nội dung nâng cấp cụ thể để Tuán mở rộng về sau (`CX-028`).

## 3. Sửa giáp thân & mũ tại Bàn trang bị (`Util/BenchRepair`, `BenchRepairService`)

- Sửa trực tiếp giáp thân (`armor`) hoặc mũ (`helmet`) đang mặc hoặc nằm trong balo khi đứng cạnh **Bàn trang bị (`bench_gear`)** trong phòng riêng.
- Phí bằng **Tiền** theo công thức `ceil(điểm_hồi × phí_cơ_bản × cấp_giáp)` (TẠM).
- Độ bền tối đa tụt **giảm 1/2 (`0.5×`)** so với tự sửa ngoài trận bằng bộ sửa cùng cấp (vẫn nhân `brokenRepairMul` nếu để hỏng về `0` theo D-019).

## 4. Bản vẽ mở công thức (`Config/Blueprints`, `Util/Blueprints`, `BlueprintService`)

- Lưu danh sách công thức đã học vĩnh viễn trong `Profile.data.blueprints` (`{ [recipeId]: boolean }`).
- Bấm **Dùng** bản vẽ từ balo, ngăn dùng nhanh hoặc rương kho (`LearnBlueprint` remote) → trừ 1 bản vẽ qua `TransactionService`, mở vĩnh viễn công thức.
- Bản vẽ của công thức đã học rồi bị chặn không cho dùng lại (`blueprint.already_learned`) để người chơi đem bán NPC hoặc trao đổi tại quán rượu.
- `CraftingService` kiểm tra `Blueprints.canCraft` trước khi cho chế các công thức có gắn yêu cầu bản vẽ.

## 5. Thông báo Hòm nhận đồ (`MailboxNotifyService`, `MailboxBadgeController`)

- Server theo dõi số món trong `data.mailbox` lúc vào căn cứ và sau mỗi giao dịch (`TransactionService.onCommit`), gửi `MailboxCount(count, justAdded)` về client.
- Client hiện chấm đỏ + số món nhỏ trên HUD căn cứ khi `count > 0`, và hiện báo ngắn (Toast) khi có món mới vừa gửi vào hòm (`justAdded > 0`).

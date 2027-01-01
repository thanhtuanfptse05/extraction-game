# Cơ chế Nhiệm vụ gắn Map thật & Luật Đồ nhiệm vụ (`D-016`, `D-074`, `CX-030`)

> **Lưu ý:** Chỉ triển khai cơ chế & logic thuần, không làm mỹ thuật/UI và chưa dựng khung `HazardZone` (để map thứ 2 theo `CX-030 A4`). Mọi tọa độ, bán kính, thời gian đứng/giữ đều là **TẠM**.

## 1. Hai kiểu vùng nhiệm vụ trên map (`Config/QuestZones`, `Util/QuestZones`, `QuestZoneService`)

- **Thăm dò (`visit_zone`):** Người chơi đang nhận nhiệm vụ bước vào vùng và đứng trong vùng đủ `3s` (TẠM) thì tự đánh dấu xong; bước ra ngoài trước khi đủ giờ thì đếm lại từ đầu.
- **Đặt/Tương tác (`interact_zone`):** Đứng trong vùng và bấm giữ tương tác (`QuestZoneInteract`, `3–5s` TẠM qua `ActionService`): chạy nhanh, lăn, bắn hoặc bước ra ngoài sẽ hủy và **giữ nguyên món nhiệm vụ**; hoàn thành đủ thời gian mới tiêu hao món nhiệm vụ (nếu yêu cầu) trong `TransactionService.run` và ghi nhận tiến độ.
- **Riêng từng người trong tổ đội (`CX-030 A3`, `D-016`):** Server gửi `QuestZonesState` riêng cho từng người chơi (chỉ hiện các vùng thuộc nhiệm vụ chính người đó đang nhận và chưa xong trên bản đồ nhỏ/lớn); đồng đội không nhìn thấy vùng nhiệm vụ của nhau và không làm hộ tiến độ.

## 2. Luật Đồ nhiệm vụ & Ô an toàn (`CX-030 A2`, `D-074`)

- **Cấm cất vào Ô an toàn (`safe`):** Mọi món có `def.kind == "quest"` hoặc `stack.lock == "quest"` bị chặn ngay tại `Inventory.safeAllows`, `InventoryMove` và `Inventory.validate` — bắt buộc để trong balo/ngăn dùng nhanh để ép người chơi rút thành công.
- **Nhận lại đồ NPC giao khi chết (`D-074`, `QuestReclaimService`):**
  - Đồ nằm trong `QuestZones.npcQuestItems` (đồ NPC giao để mang vào trận): nếu chết bị mất trong trận, về căn cứ gọi `ReclaimQuestItem` để nhận lại miễn phí (server kiểm tổng trên người + mọi rương kho để chống nhận trùng).
  - Đồ nhiệm vụ tìm trong map (không nằm trong `npcQuestItems`): chết là mất và phải vào map tìm lại.

## Tích hợp nhóm 07

Dùng QuestRaidService, QuestService và Quests của nhánh tích hợp cho cùng chức năng, giữ item_quest_beacon. Tên module trong bản gốc phía trên là nguồn đối chiếu.

# Phiếu demo GĐ6: Cơ chế HUD chiến đấu, La bàn sóng âm ĐT, Ping, Cài đặt & Khung Âm thanh

- **Mã task:** GĐ6 (6.1–6.4 phần cơ chế)
- **Người làm:** Antigravity / Codex
- **Nhánh:** `codex/tiep-quan-gd6-co-che`
- **Brief:** [Thiết kế GĐ6](../design/GD6/co-che-hud-cai-dat.md)
- **Trạng thái:** Đã chốt cơ chế (`CX-025`) — mọi số cân bằng là **TẠM**

## Mục tiêu

Hoàn thiện toàn bộ **khung cơ chế GĐ6** (không đụng mỹ thuật/hình ảnh):
1. **Cài đặt lưu hồ sơ (`Profile.data.settings`)** + khung `SettingsScreen` (độ nhạy, 4 kênh âm lượng, đổi phím, ngôn ngữ, công tắc HUD/Aim Assist) + `AudioController` 4 `SoundGroup`.
2. **HUD chiến đấu (D-025, D-026):** số sát thương bật lên, cung đỏ chỉ hướng bị bắn có mũi tên ở giữa, **thanh la bàn sóng âm kiểu Delta Force chỉ hiện trên điện thoại**.
3. **Đánh dấu vị trí tổ đội (`PingService` / `PingController`):** có nút riêng trên HUD (PC kèm nhãn phím `Z`), phân biệt vị trí / nguy hiểm, chỉ đồng đội thấy, tự tắt sau 12s.
4. **Hỗ trợ ngắm nhẹ 2 lớp trên điện thoại (`AimAssist`):** slow-down + soft pull (chỉ bật khi `touchOnly`, tắt được trong Cài đặt).

## Tiêu chí đạt

- [ ] Toàn bộ logic thuần (chuẩn hóa Settings, tính góc la bàn sóng âm Delta Force, tính góc cung mũi tên bị bắn, toán Aim Assist 2 lớp, quản lý Ping) có test Lune (`tests/Gd6Mechanics.spec.luau`).
- [ ] Thanh la bàn sóng âm ẩn hoàn toàn trên PC, chỉ chạy khi `touchOnly()`.
- [ ] StyLua, Selene (0 lỗi, 0 cảnh báo), Lune toàn bộ suite, Rojo build 2 place & `check-places` xanh.

# GĐ6 · Cơ chế HUD chiến đấu, La bàn sóng âm ĐT, Ping tổ đội, Cài đặt & Khung Âm thanh

**Trạng thái:** Đã chốt cơ chế (`CX-025`) — triển khai khung code + test Lune (mọi thông số là **TẠM**, hình ảnh/mỹ thuật UI làm sau).
**Tham chiếu:** D-025, D-026, D-027, D-051 (G18, G19), D-061, CX-025. · [Phiếu demo](../../demos/GD6-co-che-hud-cai-dat.md)

## 1. Dấu chỉ hướng bị bắn trúng & La bàn sóng âm kiểu Delta Force

- **Bị bắn trúng (Damage Direction Indicator — PC & Điện thoại):** Cung đỏ quay quanh tâm ngắm **có mũi tên ở giữa cung** chỉ thẳng về hướng kẻ địch vừa gây sát thương, tự mờ trong `1.8s` (TẠM). Tắt được trong Cài đặt (`showDamageIndicator`).
- **Thanh la bàn sóng âm tiếng súng kiểu Delta Force (Sound Compass — CHỈ TRÊN ĐIỆN THOẠI, ẩn hoàn toàn trên PC):**
  - Thanh ngang kiểu la bàn ở phần trên màn hình; vị trí ngang ánh xạ góc tương đối `-90°..+90°` so với hướng nhìn (`0°` = chính giữa trước mặt; âm thanh sau lưng kẹp sang mũi tên trái `«` / phải `»`).
  - Độ cao cột sóng đỏ & độ đậm tỷ lệ với độ ồn và khoảng cách nguồn tiếng súng/nổ (bỏ qua tiếng mình và đồng đội), tự tắt sau `1.2s` (TẠM). Tắt được trong Cài đặt trên điện thoại (`showSoundCompass`).

## 2. Số sát thương bay lên (Damage Numbers — D-025)

- Hiện khi bắn trúng mọi mục tiêu (địch, người chơi khác ở PvP, hình nộm): phân biệt màu thường (trắng), headshot (vàng/đỏ), bị giáp chặn (xám nhạt). Tắt được trong Cài đặt (`showDamageNumbers`).

## 3. Đánh dấu vị trí tổ đội (Ping — D-026, D-051 G18)

- **Có nút riêng trên HUD** (cả PC và điện thoại); trên PC hiện thêm ghi chú phím bấm hỗ trợ (**`Z`**, TẠM trong `Config/Keys.luau`).
- Bấm 1 lần = đánh dấu vị trí (vàng); bấm đúp nhanh (`<= 0.35s`) hoặc chĩa thẳng vào kẻ địch = đánh dấu nguy hiểm (đỏ).
- Mỗi người tối đa **1 dấu cùng lúc** (đặt mới thay dấu cũ), tự biến mất sau **`12s`** (TẠM), chỉ đồng đội cùng tổ đội thấy (`PingService` + `PingController`).

## 4. Hỗ trợ ngắm nhẹ cho điện thoại (Aim Assist — D-027)

- **Chỉ hoạt động khi `InputMode.touchOnly()`**, tắt hoàn toàn trên PC.
- **2 lớp nhẹ (tắt được trong Cài đặt `aimAssist`):**
  1. **Slow-down:** giảm nhẹ độ nhạy kéo camera (`0.65×` TẠM) khi tâm quét sát mục tiêu trong nón `6°` (TẠM).
  2. **Soft pull:** kéo nhẹ tâm bám về phần thân mục tiêu khi đang ngắm/bắn (không tự khóa đầu, không xuyên vật cản).

## 5. Cài đặt lưu trong hồ sơ (`Profile.data.settings`) & Khung Âm thanh 4 kênh

- Lưu bền vững trong `Profile.data.settings` (đồng bộ qua `SettingsState` / `SettingsSave`):
  - Độ nhạy thường (`sensitivity`) & độ nhạy khi ngắm (`aimSensitivity`) — áp vào `CameraController` & cảm ứng.
  - 4 kênh âm lượng (`sfx`, `ambient`, `ui`, `music`, `0..1`) nối thẳng vào 4 `SoundGroup` của `AudioController` (`Config/Audio.luau` chừa sẵn bảng ID âm thanh `TẠM`).
  - Đổi phím (`keybinds`) nối vào `KeyboardController`, chọn ngôn ngữ (`en` / `vi`), và các công tắc `showDamageNumbers`, `showDamageIndicator`, `showSoundCompass`, `aimAssist`.
- Phím mở nhanh Cài đặt trên PC: **`O`** (TẠM) + nút bánh răng Cài đặt trên HUD.

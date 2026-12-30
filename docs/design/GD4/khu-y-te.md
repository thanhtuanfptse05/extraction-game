# GĐ4.5 · Khu y tế (NPC Chữa trị & Giường hồi máu)

**Trạng thái:** Đã duyệt Cổng 1 (28/12/2026).
**Tham chiếu:** D-018, D-021, D-033, D-043, D-053, D-069, CX-021. · [Phiếu demo](../../demos/GD4.5-khu-y-te.md)

## 1. Bản vẽ UI chờ duyệt

Chuẩn đồ họa Tactical Comic-Tactile (`UI-STYLE-RULE.md`, tiếng Anh demo kèm khóa chuỗi `en`/`vi`, không gắn stroke lên chữ).

| Màn hình | Tệp | Minh họa |
|---|---|---|
| Medical Clinic + Bed Rest — PC (1280×720) | [GD4.5-khu-y-te-pc.png](GD4.5-khu-y-te-pc.png) | Bảng NPC Chữa trị tick chọn lẻ Máu / từng trạng thái xấu + nút `Select All` + giá rẻ hơn 30% quầy + nút `Confirm Treatment`, kèm xem trước hộp trạng thái nằm giường cấp 2. |
| Medical Clinic — Điện thoại (844×390) | [GD4.5-khu-y-te-dien-thoai.png](GD4.5-khu-y-te-dien-thoai.png) | Giao diện cảm ứng gọn 2 cột, nút hành động ≥ 44px, chữ không tràn. |

Nguồn vẽ HTML: [khu-y-te-ui.html](khu-y-te-ui.html).

## 2. NPC Chữa trị (`healer`)

- Đứng chung Khu y tế với NPC bán đồ y tế (`medic_trader`, `Config/Base.luau` zone `medical`).
- **Phạm vi:** Chỉ chữa **Máu** và các **Trạng thái xấu** (`bleeding`, `fracture`, chấn thương `stun` / `pain` / `heavy_wound`). **Không** hồi Đói và Khát (giữ vai trò của NPC Nhu yếu phẩm & Bếp).
- **Chọn lẻ hoặc chữa tất cả:**
  - Người chơi tick chọn từng mục cần chữa (Hồi đầy máu; từng trạng thái xấu đang dính) hoặc bấm nút chọn nhanh **Chữa tất cả** (`Select All`).
  - Mục nào đang đầy / không dính thì không hiện hoặc ở trạng thái khỏe mạnh.
  - Bấm **Xác nhận chữa trị** → trừ tiền qua `TransactionService.run`, hồi máu và xóa đúng các trạng thái đã chọn **tức thì**, lưu ngay vào hồ sơ (`VitalsService.save`, `DataService.setStatuses`).
- **Công thức giá (rẻ hơn 30% so với mua đồ y tế ở quầy — tức bằng 70%, số TẠM trong `Config/Medical.luau`):**
  - Mục **Hồi đầy máu**: tính theo lượng máu thiếu `missingHp = math.ceil(maxHealth - health)`, nhân đơn giá TẠM mỗi HP (ví dụ 70% đơn giá hồi máu của băng gạc/túi cứu thương → ~`1.5` tiền/HP, làm tròn lên tối thiểu `1` tiền).
  - CX-051 · Lấy 70% giá quầy, làm tròn lên. Hiện tại chảy máu 28, gãy xương 34, đau và choáng 34, vết thương nặng 168.


## 3. Giường hồi máu 3 cấp trong phòng riêng

Mở rộng từ giường cơ bản GĐ2.2 (`RoomService.luau` / `BedRest`), nâng trực tiếp trong menu xây dựng phòng **chỉ bằng vật liệu** (lấy từ balo và rương kho như GĐ4.4, không cần nhiệm vụ riêng):

| Cấp giường | Tên (EN / VI) | Hồi máu (TẠM) | Hồi thể lực (TẠM) | Điều kiện nâng (TẠM) |
|---|---|---|---|---|
| 1 | Basic Bed / Giường cơ bản | `3` HP/giây | `20`/giây | Có sẵn trong phòng |
| 2 | Cozy Bed / Giường êm ái | `6` HP/giây | `30`/giây | Vật liệu ~2–3 trận đồ rẻ (TẠM: 12 vải, 8 gỗ, 6 bu lông) |
| 3 | Field Cot / Giường quân y | `12` HP/giây | `40`/giây | Vật liệu ~5–6 trận đồ rẻ (TẠM: 10 da thuộc, 8 thép tấm, 8 băng keo, 6 lò xo) |

- **Luật bất biến:** Nằm giường hoàn toàn **miễn phí**, **không** chữa trạng thái xấu, **không** hồi đói/khát. Rời khỏi giường hoặc di chuyển xa là tự đứng dậy.
- **Hiển thị khi nằm:** Thanh gọn báo cấp giường đang nằm, tốc độ hồi (`+X HP/s`), lượng máu hiện tại và ước lượng số giây tới khi đầy máu.

## 4. Lưu trữ dữ liệu (`Profile.luau`)

- Dùng chung `data.room.stations["bed"]` (hoặc trường tùy chọn `data.room.bedLevel: number?`, mặc định `1`, kẹp `1..3`) — không phá hồ sơ cũ, không cần tăng `Profile.VERSION`.

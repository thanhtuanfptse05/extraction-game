# Cơ chế Đồ cứu thương độ bền, Hồi máu dần (HoT) & Ống tiêm tăng sức (`D-112`, `CX-027`)

> **Lưu ý:** Chỉ triển khai **cơ chế & logic thuần**, không động mỹ thuật/UI. Mọi con số (độ bền, điểm chữa vết thương, tốc độ hồi/giây, thời lượng buff, thời gian Mệt) đều là **TẠM**.

## 1. Đồ cứu thương có độ bền (`Util/MedDurability`)

- **T1–T2:** Đồ cứu thương (CT1–CT15, CN1–CN4) dùng thanh độ bền (`stack.durability`), dùng xong trọn thời gian mới trừ độ bền; hủy/bị ngắt thì không trừ. Hết độ bền (`<= 0`) thì xóa món.
- **T3 & T6:** Khi đủ độ bền cho mọi vết đang có, chữa theo thứ tự: `gãy xương (35)` → `vết thương nặng (40)` → `đau (20)` → `chảy máu (25)` → `hồi máu (1 độ bền / 1 HP)` → `hồi thể lực (15 độ bền, chỉ hồi khi thể lực < 50% trừ CT5/CT9 luôn hồi)`.
- **T5 (Thiếu độ bền):** Cầm máu (`bleeding`) trước rồi mới xét tiếp thứ tự T3 (vết nào không đủ thì bỏ qua).
  - Món có hồi máu: độ bền dư đổ sang hồi máu (chỉ tính phần máu còn thiếu ngoài lượng HoT đang chạy, T4).
  - Món **không hồi máu** mà không đủ độ bền cho vết nào: vẫn chữa **1 vết** theo ưu tiên ngược (`bleeding → pain → heavy_wound → fracture`) rồi hết hẳn món.
- **T14:** Đồ cứu thương bấm lúc nào cũng được; nếu không có gì để chữa/hồi (`spent == 0`), chỉ mất thời gian dùng và **không trừ độ bền**.
- **T15:** Hàm chọn món nhanh cho điện thoại chọn món rẻ nhất (`value` nhỏ nhất) mà vẫn chữa đủ nhu cầu hiện tại.

## 2. Hồi máu dần (`Util/HealOverTime`, `CX-027`)

- **T4 & T12:** Dùng xong vết thương khỏi ngay, máu hồi dần trong lúc vẫn chạy/lăn/bắn được; trúng đạn vẫn hồi tiếp. Nhiều nguồn hồi chạy cùng lúc thì lấy **tốc độ cao nhất** (không cộng dồn tốc độ).
- **Máu đầy:** Hủy ngay mọi pool HoT của đồ cứu thương (T12); riêng ống **Tái tạo (`TS9`)** vẫn giữ đồng hồ 120s chạy tiếp để hồi lại nếu dính đạn (`CX-027`).
- **T13 & `CX-027`:** Bị gục, chết hoặc rời trận/chuyển từ căn cứ vào trận thì hủy sạch phần máu cứu thương chưa kịp hồi (độ bền đã trừ không hoàn lại). Ở căn cứ vẫn hồi máu dần như trong trận.

## 3. Ống tiêm tăng sức (`TS1–TS9`), Đồ tăng lực & Trạng thái Mệt (`Util/ConsumableBuffs`, `CX-027`)

- **6 nhóm ống tăng sức (cấm dùng ở căn cứ):**
  1. `carry`: `TS1` (+20% sức mang, 300s), `TS2` (+35%, 300s) — hết giờ tự nhảy về luật trọng lượng thường (có thể thành Quá tải).
  2. `endurance`: `TS3` (+25% hồi thể lực, 180s), `TS4` (+40% hồi thể lực & +20% thể lực tối đa, 180s).
  3. `pain_guard`: `TS5` (**xóa hẳn Đau đang có** + miễn nhiễm Đau 120s + cho phép chạy nhanh khi đang gãy xương nhưng chưa lăn được, `CX-027`).
  4. `clotting`: `TS6` (cầm ngay chảy máu + miễn nhiễm chảy máu 300s).
  5. `combat`: `TS7` (-15% độ lệch súng, 180s), `TS8` (-15% độ lệch súng & -15% thời gian thay đạn, 180s).
  6. `regen`: `TS9` (hồi 2 máu/s trong 120s, máu đầy vẫn chạy đồng hồ).
- **Cộng dồn & Mệt:** Khác nhóm cộng dồn; cùng nhóm lấy ống bậc cao nhất đang còn giờ; dùng lại cùng ống chỉ làm mới đồng hồ. Hết **mọi** ống tăng sức đang chạy thì dính **Mệt** (`-25%` tốc độ hồi thể lực trong `60s` TẠM); dùng ống TS mới khi đang Mệt thì xóa Mệt ngay.
- **Gục (`CX-027`):** Gục trong trận vẫn giữ buff ống tăng sức đang chạy; chỉ xóa sạch khi chết hoặc rời trận.
- **Đồ tăng lực (`CT5`, `CT9`, `NU6`, `NU7`):** Giảm `30%` thể lực khi chạy/lăn trong `30s` (TẠM); dùng liên tiếp chỉ làm mới 30s và **không** gây Mệt.

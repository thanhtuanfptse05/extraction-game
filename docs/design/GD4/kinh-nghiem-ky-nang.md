# GĐ4.3 · Kinh nghiệm, Cấp độ & Khung Cây kỹ năng

**Trạng thái:** Đã duyệt Cổng 1 (thiết kế + bản vẽ UI khung tỏa tròn).
**Lưu ý quan trọng (`CX-023`):** Phần Cây kỹ năng hiện **chỉ dựng khung 3 nhánh**, chưa điền danh sách kỹ năng chi tiết cho tới khi game hoàn thiện đủ các hệ thống gameplay.
**Tham chiếu:** D-017, D-024, D-028, D-029, D-050, D-053, D-056, CX-023. · [Phiếu demo](../../demos/GD4.3-ky-nang.md)

## 1. Bản vẽ UI chờ duyệt

Chuẩn đồ họa Tactical Comic-Tactile (`UI-STYLE-RULE.md`, tiếng Anh demo kèm khóa chuỗi `en`/`vi`, không gắn stroke lên chữ).

| Màn hình | Tệp | Minh họa |
|---|---|---|
| Skill Tree Radial Framework — PC (1280×720) | [GD4.3-ky-nang-pc.png](GD4.3-ky-nang-pc.png) | Bảng mạch sơ đồ nút tỏa tròn từ nút trung tâm `CORE` ra 3 nhánh (`Combat` đỏ, `Survival` xanh lá, `Scavenging & Economy` vàng), kéo-thả pan + phóng to/thu nhỏ, đường nối phát sáng khi mở khóa, thẻ chi tiết cộng điểm / dùng Sách XP / Respec mất tiền bên phải. |
| Skill Tree Radial Framework — Điện thoại (844×390) | [GD4.3-ky-nang-dien-thoai.png](GD4.3-ky-nang-dien-thoai.png) | Bố cục cảm ứng: bản đồ nút tỏa tròn kéo-thả & nút `−/+` bên trái, bảng cộng điểm / Respec ≥ 44px và dùng Sách XP bên phải. |

Nguồn vẽ HTML: [ky-nang-ui.html](ky-nang-ui.html).

## 2. Kinh nghiệm (XP) và Cấp độ

- **Nguồn XP (D-017, D-056):**
  1. Hạ kẻ địch trong trận (lính, quái, và người chơi đội khác ở PvP).
  2. Rút lui an toàn khỏi trận.
  3. Phần thưởng nhiệm vụ (GĐ4.2 cộng thẳng vào `Profile.progress.xp`).
  4. Dùng **Sách kinh nghiệm** tại căn cứ.
- **Bảo toàn tiến trình:** Chết trong trận vẫn giữ nguyên XP kiếm được trong trận đó (D-017). Cấp độ không làm điều kiện chặn vào trận hay mua hàng, và không bao giờ xóa (D-029).
- **Màn tổng kết sau trận (`SummaryScreen`):** Bổ sung hiển thị tách dòng XP kiếm được theo từng nguồn (hạ địch, rút an toàn).
- **Cấp tối đa & bảng XP (TẠM trong `Config/Progression.luau`):** Cấp tối đa `30` (lên từ Lv.2 → Lv.30 nhận `1` điểm/cấp = `29` điểm tổng; tổng khung 3 nhánh tỏa tròn = `54` điểm để người chơi chọn hướng, mở được ~54% cây).
- **Hook đồ tăng tốc XP (D-028, D-050):** Chuẩn bị hệ số nhân `xpMultiplier` ở logic thuần; sản phẩm Robux thuộc GĐ8.3.

## 3. Sách kinh nghiệm (XP Books, CX-023)

Ba món vật phẩm thường (`item_xp_book_small`, `item_xp_book_medium`, `item_xp_book_large`, `stack = 1`):
- Nhỏ (`+150` XP, TẠM) · Vừa (`+500` XP, TẠM) · Lớn (`+1.500` XP, TẠM).
- **Chỉ dùng được ở căn cứ** (bấm Dùng trong màn Skills hoặc Balo → tiêu thụ sách và cộng thẳng XP tức thì qua `TransactionService.run`).
- Trong trận là đồ thường: chết mất nếu ở balo, **cất được vào ô an toàn**.

## 4. Khung Cây kỹ năng tỏa tròn 3 nhánh & Rút điểm (Respec)

- **Bố cục bản đồ mạch tỏa tròn (Radial Node-Graph):** Một nút trung tâm **`CORE`** phát ra **3 nhánh rẽ tách biệt** trên nền lưới bản vẽ chiến thuật (kéo-thả để di chuyển vùng nhìn, cuộn chuột hoặc nút `−/+`/`Reset` để phóng to/thu nhỏ):
  - **Trên-trái (`combat`, đỏ):** Chiến đấu.
  - **Trên-phải (`survival`, xanh lá):** Sinh tồn & Cơ động.
  - **Dưới (`scavenging`, vàng):** Lục đồ & Kinh tế.
- Mỗi nhánh có sẵn **6 nút khung phân nhánh** (1 nút gốc Tier 1 → rẽ ra 2 nút Tier 2 → rẽ ra 3 nút Tier 3, tối đa `3` bậc mỗi nút = `18` điểm/nhánh, tổng `54` điểm). Dây nối sáng màu theo nhánh khi nút cha đã có điểm; dữ liệu tọa độ `(x, y)` và điều kiện `requires` nằm gọn trong `Config/Progression.luau`, tiến độ lưu trong `Profile.progress.skills[nodeId]`.
- Giai đoạn này các nút khung **chưa gắn hiệu ứng số thật** (chỉ giữ khung sơ đồ + cơ chế mở khóa dây chuyền, mô tả chờ điền sau khi hoàn thiện hết gameplay).
- **Rút điểm cộng lại (Respec, CX-023):** Chỉ thực hiện ở **căn cứ**, **mất tiền trong game** qua `TransactionService.run` (`respecCostPerPoint = 200` tiền/điểm TẠM trong Config). Phím mở nhanh trên PC: **`K`** (TẠM trong `Config/Keys.luau`).

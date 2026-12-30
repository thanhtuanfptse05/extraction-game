# GĐ4.6 · Giao dịch ở Quán rượu

**Trạng thái:** Đã duyệt Cổng 1 (28/12/2026).
**Tham chiếu:** D-015, D-018, D-028, D-062, D-065, D-070 (K2), D-072, CX-022. · [Phiếu demo](../../demos/GD4.6-quan-ruou.md)

## 1. Bản vẽ UI chờ duyệt

Chuẩn đồ họa Tactical Comic-Tactile (`UI-STYLE-RULE.md`), lấy ý tưởng bố cục đối xứng 2 bên từ ảnh tham khảo, tiếng Anh demo kèm khóa chuỗi `en`/`vi`, không gắn stroke lên chữ.

| Màn hình | Tệp | Minh họa |
|---|---|---|
| Tavern Trade — PC (1280×720) | [GD4.6-quan-ruou-pc.png](GD4.6-quan-ruou-pc.png) | Hai cột đối xứng (Your Offer ↔ Partner Offer), 8 ô/bên + nút `+` thêm từ balo, nhập tiền, trạng thái Ready, Value + phí 2,5% mỗi bên, thanh báo `Value Difference (Max 30%)`, nút `Accept` / `Cancel` và đếm ngược 5 giây. |
| Tavern Trade — Điện thoại (844×390) | [GD4.6-quan-ruou-dien-thoai.png](GD4.6-quan-ruou-dien-thoai.png) | Bố cục cảm ứng 2 cột gọn, nút `Accept`/`Cancel` ≥ 44px, chữ không tràn. |

Nguồn vẽ HTML: [quan-ruou-ui.html](quan-ruou-ui.html).

## 2. Quy tắc cốt lõi

- **Vị trí & đối thoại:** Diễn ra tại bàn trao đổi trong Quán rượu (`tavern`). Hai người ngồi đối diện vào bàn thì mở phiên giao dịch; Chủ quán rượu giải thích luật và phí, không bán hàng (D-018).
- **Cờ Roblox (D-065, D-072):** Server kiểm `PolicyService:GetPolicyInfoForPlayerAsync(player).IsPaidItemTradingAllowed`. Ai bị chặn thì không mở được bàn trao đổi. Thả/nhặt đồ trong trận không bị cờ này chặn.
- **Nguồn đồ & sức chứa (CX-022):**
  - Chỉ đặt được đồ đang nằm trong **Balo trên người** (không đặt đồ mang mác khóa `starter`/`quest`, không đặt vũ khí cận chiến mặc định). Tối đa **8 ô đồ** mỗi bên trong một phiên.
  - Đồ đặt lên bàn chuyển sang khay tạm của phiên (giải phóng ô balo). Nếu hủy, rời bàn hoặc mất kết nối trước khi chốt, trả đồ vào balo trước, phần không vừa chuyển về **Hòm nhận đồ (`mailbox`)**.
  - Khi giao dịch chốt thành công, đồ nhận vào balo trước, phần không vừa chuyển sang `mailbox`.

## 3. Chênh lệch giá trị ≤ 30% & Phí 5% (CX-022, sửa D-015)

- **Giá trị mỗi bên (`Value`):**
  `Value = tổng giá NPC mua lại của các món đặt lên bàn (có xét độ mòn) + số tiền mặt đặt lên bàn.`
  Món không có giá NPC mua lại (skin Robux) dùng giá tính phí riêng theo D-062.
- **Giới hạn chênh lệch ≤ 30%:**
  - Cả hai bên bắt buộc phải có `Value > 0` (**bỏ hình thức tặng không 1 chiều** của D-015 cũ để chặn chuyển đồ qua tài khoản phụ / RMT).
  - Tỷ lệ chênh lệch: `diff = |ValueA - ValueB| / math.max(ValueA, ValueB)`.
  - Chỉ cho bấm `Accept` khi `diff <= 0.30` (30%). Khi vượt quá 30%, thanh cảnh báo đỏ hiện `%` chênh lệch hiện tại và mốc tối đa `30%`.
- **Phí giao dịch 5% (D-015):**
  - Tổng phí = `5%` của `(ValueA + ValueB)`, chia đôi trừ vào ví tài khoản của từng bên: `feeEach = math.max(1, math.ceil((ValueA + ValueB) * 0.025))`.
  - Cả hai bên phải có đủ tiền trong ví trả `tiền đặt lên bàn + feeEach` mới xác nhận được.

## 4. Chống tráo đồ & Giao dịch nguyên tử

- Mọi thay đổi đồ hoặc tiền trên bàn **xóa ngay trạng thái `Ready` của cả hai bên** (D-070 K2).
- Khi cả hai cùng bấm `Accept`, chạy **đếm ngược 5 giây** ở server. Trong 5 giây đó bất kỳ ai sửa bàn, bấm `Cancel`, rời bàn hoặc rớt mạng đều hủy đếm ngược ngay lập tức.
- Hết 5 giây, server chạy **giao dịch nguyên tử** kiểm tra lại toàn bộ (đồ, tiền, phí, ≤ 30%, cờ Roblox) qua `TransactionService.run` cho cả hai người chơi; lỗi thì hoàn nguyên 100%.

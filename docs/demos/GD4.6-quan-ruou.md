# Phiếu demo GĐ4.6: Giao dịch ở Quán rượu

- **Mã task:** GĐ4.6
- **Người làm:** Antigravity / Codex
- **Nhánh:** `codex/tiep-quan-gd4-quan-ruou`
- **Brief:** [Thiết kế GĐ4.6](../design/GD4/giao-dich-quan-ruou.md)
- **Bản thiết kế chờ duyệt:**
  - [Tavern Trade — PC (1280×720)](../design/GD4/GD4.6-quan-ruou-pc.png)
  - [Tavern Trade — Điện thoại (844×390)](../design/GD4/GD4.6-quan-ruou-dien-thoai.png)
  - Nguồn HTML: [quan-ruou-ui.html](../design/GD4/quan-ruou-ui.html)
- **Trạng thái:** Đã duyệt (28/12/2026 — Tuán duyệt Cổng 1).

## Mục tiêu

Dựng hệ thống giao dịch giữa hai người chơi tại bàn trao đổi trong Quán rượu (`tavern`), theo đúng luật `CX-022` (sửa D-015) và các luật D-062, D-065, D-070 K2:
- Bố cục đối xứng 2 bên (tối đa 8 ô mỗi bên + ô tiền mặt).
- Chỉ đặt đồ từ Balo (đồ nhận dư chuyển về `mailbox`), khay tạm trả đủ đồ khi hủy / mất kết nối.
- Bắt buộc chênh lệch giá trị 2 bên **≤ 30%** (bỏ tặng không 1 chiều), phí **5%** tổng giá trị 2 bên chia đôi trừ ví mỗi bên (tối thiểu 1 tiền).
- Xóa xác nhận của cả hai ngay khi có thay đổi (D-070 K2), **đếm ngược 5 giây** sau khi cả hai cùng `Accept`, và kiểm cờ `PolicyService.IsPaidItemTradingAllowed` (D-065).

## Sẽ làm (sau khi duyệt Cổng 1)

1. **Cấu hình & logic thuần (`tests/Trade.spec.luau`):**
   - `src/Shared/Config/Trade.luau`: `maxSlots = 8`, `maxDiffRatio = 0.30`, `feeRate = 0.05`, `minFeeEach = 1`, `countdownSeconds = 5`, `interactRange`, `closeDistance`.
   - `src/Shared/Util/Trade.luau`: tính `Value` từng bên (giá NPC mua lại có xét độ mòn + tiền mặt đặt lên; chặn đồ mác khóa & cận chiến), tính `%` chênh lệch (`|A - B| / max(A, B)`), tính phí chia đôi `math.max(1, math.ceil((A + B) * 0.025))`, kiểm điều kiện hợp lệ của cả hai bên (value > 0, diff ≤ 30%, ví đủ trả `cash + fee`), đổi đồ/tiền xóa Ready & hủy đếm ngược, hoàn đồ về balo rồi `mailbox`, và chốt giao dịch nguyên tử 2 người chơi.
2. **Server (`base`):**
   - `src/Server/Services/TradeService.luau`: gắn `ProximityPrompt` vào bàn trao đổi trong khu `tavern` (hỗ trợ cả khối xám `BaseMapService` lẫn tag `TradeTable` trên `prop_tavern` mới của Codex), kiểm cờ `PolicyService` (có cache theo người chơi), ghép 2 người vào phiên, chạy đếm ngược 5 giây ở server, chốt bằng giao dịch nguyên tử `TransactionService.run` (hoặc hoàn nguyên sạch khi 1 trong 2 người thoát/rớt mạng).
   - Chủ quán rượu (`bartender` / khu `tavern`): nhắc ngắn luật phí 5% & chênh lệch ≤ 30%.
3. **Client UI & đa ngôn ngữ (`en`/`vi`):**
   - `src/Shared/Localization/TradeStrings.luau` (gộp vào `Strings.luau`).
   - `src/Client/Controllers/TradeController.luau`, `src/Client/UI/TradeScreen.luau` (chuẩn Tactical Comic-Tactile theo 2 bản vẽ PC & điện thoại, kèm ngăn chọn đồ nhanh từ Balo khi bấm `+`).

## Không làm trong task này

- Không cho đặt đồ trực tiếp từ Rương kho trong phòng riêng (chỉ đặt từ Balo).
- Không hỗ trợ tặng không 1 chiều (đã bỏ theo `CX-022`).
- Không thay đổi luật thả/nhặt đồ trong trận (D-072).

## File sẽ sửa (khi duyệt Cổng 1)

- Mới: `src/Shared/Config/Trade.luau`, `src/Shared/Util/Trade.luau`, `src/Shared/Localization/TradeStrings.luau`, `src/Server/Services/TradeService.luau`, `src/Client/Controllers/TradeController.luau`, `src/Client/UI/TradeScreen.luau`, `tests/Trade.spec.luau`.
- Cập nhật tối thiểu: `src/Shared/Contracts/Remotes.luau`, `src/Shared/Config/Base.luau` (thêm bàn trao đổi / chủ quán trong khu `tavern` nếu chưa có), `src/Shared/Localization/Strings.luau`, `docs/TIEN-DO.md`.

## Cách xem (Tuán tự làm sau khi triển khai)

1. `git checkout codex/tiep-quan-gd4-quan-ruou` và đồng bộ `base.project.json` (34873) vào ExtractionDemo.
2. Chạy Play 2 người chơi trong Studio, cùng vào Quán rượu và bấm `F` vào bàn trao đổi.
3. Thử đặt đồ có chênh lệch > 30% → xác nhận thanh báo đỏ và nút `Accept` bị khóa.
4. Điều chỉnh đồ/tiền để chênh lệch ≤ 30%, cả hai bấm `Accept` → kiểm đếm ngược 5 giây; thử đổi đồ ở giây thứ 2 → xác nhận đếm ngược hủy và mất Ready của cả hai.
5. Bấm `Accept` lại đủ 5 giây → kiểm đồ sang đúng người (tràn vào `mailbox`), tiền và phí 2,5% trừ đúng ví cả hai bên.

## Tiêu chí đạt

- [ ] Người bị Roblox chặn `IsPaidItemTradingAllowed == false` không mở được bàn trao đổi.
- [ ] Đồ mác khóa (`starter`, `quest`) và cận chiến không đặt lên bàn được; tối đa 8 ô/bên.
- [ ] Chênh lệch > 30% hoặc một bên `Value == 0` thì chặn `Accept`.
- [ ] Phí 5% chia đôi (tối thiểu 1 tiền mỗi bên) trừ đúng ví cả hai bên; thiếu tiền trả phí bị chặn.
- [ ] Đổi bất kỳ gì xóa Ready của cả hai và hủy đếm ngược 5 giây.
- [ ] Hủy hoặc rớt mạng trả đủ đồ về balo rồi `mailbox`, không mất/nhân đôi đồ.
- [ ] Output Studio không có dòng đỏ; đổi `en`/`vi` không tràn chữ; CI xanh.

## Câu hỏi cho Tuán (nếu có)

- Anh duyệt 2 bản vẽ UI và phiếu GĐ4.6 này để tôi triển khai code + test Lune luôn chứ?

# 09.02 · Chênh lệch

Đã duyệt theo CX-043, CX-054 và [CX-022](../design/GD4/giao-dich-quan-ruou.md). Nguồn 38a063e, nền 8b9f316. Codex giữ Trade, Transaction, dịch vụ, UI và test liên quan. So hai chiều ở sát ngưỡng 30%. Đồng bộ cảnh báo và quyết định của server. Kiểm Lune và Studio cục bộ, tách [DEV-03](../tasks/GD4-giao-dich-Dev.md).

Đã đọc L-20261223-workflow (0d39, 474f, 4fc1, 7d0c, 870b, d114, fb9a), systems (0bb5, 0f60, 5b25, 7738, 83bd, af7a, d9ea), test (3b5a, 749b, e358).

## 31/12/2026, 02:28 · Đạt theo CX-043

29,99% và 30,00% đạt. Chặn 30,01% và lệch thêm một đồng ở mốc hai tỷ.

Tái hiện 859/860 trước sửa. Bỏ dung sai 1e-9. Server đánh giá hai đề nghị giả và gửi TradeState cho một client Play. Đọc trực tiếp nhãn tiếng Việt. Lune 860/860, định dạng, lint, hai build, vai place và xuất chuỗi đạt. [Bằng chứng](bang-chung/GD4-09.02/studio.json). Hai người thật chờ DEV-03. Đã dọn bản QA tạm.

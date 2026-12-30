# 09.03 · Chốt giao dịch

Đã duyệt theo CX-043, CX-054 và [CX-022](../design/GD4/giao-dich-quan-ruou.md). Nguồn 38a063e, nền 8b9f316. Codex giữ Trade, Transaction, dịch vụ, UI và test liên quan. Kiểm đủ 5 giây, hủy, quyền, phí 5%, hoàn nguyên hai ví, túi và hòm. Kiểm Lune và Studio cục bộ, tách [DEV-03](../tasks/GD4-giao-dich-Dev.md).

Đã đọc L-20261223-workflow (0d39, 474f, 4fc1, 7d0c, 870b, d114, fb9a), systems (0bb5, 0f60, 5b25, 7738, 83bd, af7a, d9ea), test (3b5a, 749b, e358).

## 31/12/2026, 02:30 · Đạt theo CX-043

Hai ví và đồ cùng hoàn nguyên. Chốt sau 5 giây, phí 6 mỗi bên. Hủy hoặc mất quyền trả lại đúng UID.

Studio Play chạy bản sao TradeService với hai người giả, thay nguồn quyền, kho, kết nối và thông báo. Dùng TransactionService thật trong bộ nhớ. Trước 4,67 giây hai ví vẫn 1.000, lúc 5,82 giây còn 989 và 999. Lune kiểm lỗi sau khi chuyển cả hai ví. 861/861 và các cổng đạt. Không xác minh lưu bền liên máy chủ. [Bằng chứng](bang-chung/GD4-09.03/studio.json). Hai người thật chờ DEV-03. Đã dọn bản QA tạm.

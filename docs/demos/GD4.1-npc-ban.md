# Phiếu demo GĐ4.1 · Quầy bán và NPC thu mua

- **Mã task:** GĐ4.1
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd4-npc-ban`
- **Brief:** [GĐ4 kinh tế](../tasks/GD4-kinh-te.md)
- **Thiết kế tham chiếu:** [Luật GĐ4.1 đã chốt](../design/GD4/kinh-te/npc-ban-va-thu-mua.md), [giá demo](../design/GD4/kinh-te/bang-gia.md). Bản vẽ quầy và giao diện giao dịch chờ duyệt.
- **Trạng thái:** Đã duyệt cả hai bản vẽ và triển khai ngày 27/12/2026.

## Bản vẽ PC chờ duyệt

- [Mua ở quầy Vật Liệu](../design/GD4/GD4.1-mua.png) · 4 gỗ × 20 + 2 dây đồng × 44 + 1 bo mạch × 96 = 264. Bánh răng đang được xem.
- [Bán cho NPC thu mua](../design/GD4/GD4.1-ban.png) · Nhẫn vàng 1.700 + ổ cứng 100 + máy tính bảng 580 = 2.380. Máy ảnh vẫn trong balo.

Thanh dưới minh họa tám ô đang hiển thị. Dấu × trên mỗi ô bỏ món khỏi giỏ mua hoặc trả món từ ngăn bán về balo. Nút xanh dương thao tác với món đang chọn. Nút xanh lá xác nhận toàn bộ giao dịch. Số ô và số dư ví trong hình là ví dụ.

## Mục tiêu

Làm NPC bán ở căn cứ trước GĐ4.4. Người chơi mua đồ từ các quầy bán, trong đó có quầy Linh Tinh, và đem đồ tới đúng một NPC thu mua riêng.

## Sẽ làm

- Gắn đầy đủ danh mục hàng thường bậc 1–5 vào sáu quầy bán, mỗi món một quầy. Đối chiếu mã món với danh mục item của GĐ4.0 trong PR #190.
- Giữ ba mức quan hệ và thử một món đặc biệt. Món khóa hiện tên, hình và yêu cầu, hàng thường mở ngay.
- Dựng luồng mua nhiều món qua một giỏ và luồng bán qua ngăn tạm của đúng một NPC thu mua. Lên bản vẽ hai luồng để duyệt.
- Khi triển khai, server xác thực điều kiện giao dịch và đổi đồ, tiền qua `TransactionService.run`. Ngăn tạm phải trả đồ về balo rồi tới hòm nhận đồ nếu giao dịch bị hủy hoặc mất kết nối.

## Phạm vi để sau

Nhiệm vụ mở quan hệ thuộc GĐ4.2. Kho Skin theo phiếu riêng. Bàn chế, nguồn đồ cấp 7 và công thức rương kho tiếp tục theo hồ sơ riêng.

## File sẽ sửa

Phiếu này, tài liệu thiết kế GĐ4.1, brief kinh tế, `docs/TIEN-DO.md` và sổ quyết định cho bước chuẩn bị. Danh sách file code bổ sung vào phiếu khi phạm vi quầy được duyệt.

## Cách xem bản thử sau khi triển khai

1. Checkout nhánh trong phiếu và đồng bộ vào ExtractionDemo đang mở qua Rojo.
2. Đến quầy bán, mua một món có sẵn và kiểm tiền cùng món trong balo.
3. Đến NPC thu mua, bán lại một món hợp lệ và kiểm tiền cùng balo.

## Tiêu chí đạt

- [ ] Quầy Linh Tinh có danh mục hàng bán riêng. Tại căn cứ có đúng một NPC nhận đồ người chơi bán lại. Luồng mua và thu mua mở đúng ở từng NPC.
- [ ] Sáu quầy hiển thị đầy đủ hàng thường theo danh mục demo, mỗi món thuộc một quầy và có ID hợp lệ. Món đặc biệt mẫu hiện đúng tên, hình và mức quan hệ yêu cầu.
- [ ] Giỏ mua xác nhận toàn bộ một lần. Thiếu tiền, thiếu chỗ hoặc có hàng khóa thì đồ và tiền giữ nguyên.
- [ ] Chuyển nhiều món từ balo vào ngăn bán giải phóng ô thật. Xác nhận một lần nhận đúng tổng giá mua lại. Gửi lại xác nhận không trả tiền lần hai.
- [ ] Hủy, đóng quầy hoặc mất kết nối trước khi xác nhận trả đủ đồ về balo hoặc hòm nhận đồ.
- [ ] Giao diện có chuỗi en/vi, chạy thử với dữ liệu giả. PR có kết quả kiểm repo và ảnh luồng trong Studio.

## Bằng chứng hiện tại

Thiết kế đã chốt theo CX-012. Cổng duyệt triển khai phiếu và bản vẽ đang chờ. Bước này mới cập nhật tài liệu. Bài học quy trình đã rà: L-20261223-workflow-474f, L-20261223-workflow-7d0c, L-20261223-workflow-0d39, L-20261223-workflow-d114, L-20261223-workflow-870b, L-20261223-workflow-fb9a, L-20261223-workflow-4fc1.

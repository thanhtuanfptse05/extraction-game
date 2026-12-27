# Phiếu demo GĐ4.1 · Quầy bán và NPC thu mua

- **Mã task:** GĐ4.1
- **Người làm:** Codex
- **Nhánh:** `codex/tiep-quan-gd4-npc-ban`
- **Brief:** [GĐ4 kinh tế](../tasks/GD4-kinh-te.md)
- **Thiết kế tham chiếu:** [Khu thương nhân](../design/GD4/can-cu-ban-npc.md), [giá demo](../design/GD4/kinh-te/bang-gia.md). Bản vẽ quầy và giao diện giao dịch chờ duyệt.
- **Trạng thái:** Chờ duyệt

## Mục tiêu

Làm NPC bán ở căn cứ trước GĐ4.4. Người chơi mua đồ từ các quầy bán, trong đó có quầy Linh Tinh, và đem đồ tới đúng một NPC thu mua riêng.

## Sẽ làm

- Giữ quầy Linh Tinh bán hàng riêng. Rà tiếp năm nhóm quầy còn lại trong thiết kế hiện có gồm vũ khí, nhu yếu phẩm, y tế, trang bị và vật liệu. Chốt danh sách quầy bán trước khi gắn hàng.
- Giữ ba mức quan hệ của quầy bán và bảng hàng demo cấp 1–5 làm dữ liệu tham chiếu. Dùng danh mục item GĐ4.0 của PR #190. Đối chiếu mã món với item trong game trước khi mở bán.
- Tách đúng một NPC thu mua. Rà danh sách món nhận và giá mua lại theo bảng demo, gồm ảnh hưởng độ mòn theo luật GĐ4.1.
- Lên bản vẽ cho hai luồng mua và bán lại. Khi triển khai, server xác thực món, giá và điều kiện giao dịch, rồi đổi đồ và tiền qua `TransactionService.run`.

## Phạm vi để sau

Nhiệm vụ mở quan hệ thuộc GĐ4.2. Bàn chế, nguồn đồ cấp 7 và công thức rương kho tiếp tục theo hồ sơ riêng.

## File sẽ sửa

Phiếu này, `docs/TIEN-DO.md` và sổ quyết định cho bước chuẩn bị. Danh sách file code bổ sung vào phiếu khi phạm vi quầy được duyệt.

## Cách xem bản thử sau khi triển khai

1. Checkout nhánh trong phiếu và đồng bộ vào ExtractionDemo đang mở qua Rojo.
2. Đến quầy bán, mua một món có sẵn và kiểm tiền cùng món trong balo.
3. Đến NPC thu mua, bán lại một món hợp lệ và kiểm tiền cùng balo.

## Tiêu chí đạt

- [ ] Quầy Linh Tinh có danh mục hàng bán riêng. Tại căn cứ có đúng một NPC nhận đồ người chơi bán lại. Luồng mua và thu mua mở đúng ở từng NPC.
- [ ] Mỗi quầy hiển thị đúng món và khóa hàng theo ba mức quan hệ đã chốt. Hàng hiển thị có ID item hợp lệ.
- [ ] Mua, bán thành công đổi đúng số tiền và món. Hết chỗ, thiếu tiền, hàng khóa hoặc giao dịch lặp sai trạng thái giữ nguyên đồ và tiền.
- [ ] Giao diện có chuỗi en/vi, chạy thử với dữ liệu giả. PR có kết quả kiểm repo và ảnh luồng trong Studio.

## Bằng chứng hiện tại

Cổng duyệt phiếu và bản vẽ đang chờ. Bước này mới cập nhật tài liệu. Bài học quy trình đã rà: L-20261223-workflow-474f, L-20261223-workflow-7d0c, L-20261223-workflow-0d39, L-20261223-workflow-d114, L-20261223-workflow-870b, L-20261223-workflow-fb9a, L-20261223-workflow-4fc1.

# Phiếu demo GĐ4-MENU-DEV: phần Đồ vật và phần Kinh tế của menu dev

- **Mã task:** GĐ4-MENU-DEV
- **Người làm:** Codex cho [GĐ4.0 đợt 1](GD4.0-do-suu-tam.md).
- **Bản thiết kế đã duyệt:** `docs/design/GD4/GD4-menu-dev-1-do-vat.png`, `GD4-menu-dev-2-kinh-te.png`, `GD4-menu-dev-3-dien-thoai.png` (Tuán duyệt 26/12/2026). Phần Súng theo `docs/demos/GD4-chinh-sung.md`.
- **Trạng thái:** Bản vẽ đã duyệt. Tuán bổ sung menu Dev vào phạm vi GĐ4.0 đợt 1 ngày 26/12/2026. Hai tab dùng danh mục của đợt này sau khi PR #184 và #185 vào `main`.

## Nghiệm thu đợt 1

- Tab Đồ vật cho tìm và lấy đồ sưu tầm, vật liệu và tiền. Tab Kinh tế dùng chung bộ số thử với trang web, cho chỉnh, kiểm tra hở giá, khôi phục và xuất nhập số.
- Kiểm ngay trên khung menu F4 hiện có, với một trường số item và một trường số kinh tế. Điều kiện mua bán NPC, bàn chế và trạm tách đồ được kiểm ở đợt có các hệ tương ứng.
- Mục Cách xem bên dưới mô tả lượt nghiệm thu đầy đủ khi đã có NPC và thêm nhóm trang bị. Dùng [phiếu GĐ4.0](GD4.0-do-suu-tam.md#nghiệm-thu) để kiểm đợt đầu.

## Bản đồng bộ ExtractionDemo

- Ba tab giữ nội dung, vị trí cuộn và mục đang chọn khi đổi qua lại trong cùng bố cục. Tab Súng cập nhật nhãn phụ kiện chỉ đổi chỉ số khi đổi ngôn ngữ.
- Tab Đồ vật dùng hai atlas cục bộ cho Studio, gồm 200 ảnh sưu tầm đã duyệt và 21 ảnh vật liệu, tiền mới. Bảy ảnh vật liệu và tiền đã có mã Roblox được dùng trực tiếp. Đủ nguồn ảnh cho cả 228 món trong Studio. Ngoài Studio, thẻ dùng mã ảnh Roblox đã có.
- 21 ảnh mới nằm ở `assets/export/icons/vat-lieu-tien/`. Tám ảnh chụp từ model của dự án, 13 ảnh chụp từ hình dựng riêng cho icon bằng `tools/icons/chup_vat_lieu_tien.py`. Chạy `python tools/economy/xuat-icon-studio.py` với Pillow và Node có Zstandard để đóng lại atlas từ ảnh gốc.
- Tab Kinh tế hiển thị tên và mã món bị hở theo phép tính giá thử hiện tại.
- Lượt đồng bộ này bỏ qua Play và kiểm thử theo yêu cầu của Tuán.

## Mục tiêu
Trong game Dev, Tuán mở một menu duy nhất để lấy bất kỳ món nào, sửa số của nó và chỉnh các số kinh tế chung, thử được ngay lúc đang chơi.

## Sẽ làm
- Thêm hai phần vào khung menu có sẵn (`src/Client/UI/DevMenu.luau`, làm ở phiếu GĐ4-SÚNG): **Đồ vật** và **Kinh tế**. Phần Súng không đổi. F4 hoặc nút trên điện thoại để bật, tắt.
- **Sửa khung cho khớp bản vẽ** (PR 179 để lại cho phiếu này):
  - Menu đang tạo trong `GunTuningController`; tách ra một controller riêng, chỉ giữ một menu, ba phần gắn vào bằng `addSection`.
  - PC: rộng 790 thay vì 640, tiêu đề luôn là "Menu dev", nút chọn phần nằm ở cột trái. Điện thoại đã có hàng nút ở trên cùng.
  - Quyền mở menu đang theo phần súng (`Util/GunTuning.allowed`); dùng lại hàm đó, và server tự kiểm quyền cho từng lệnh của hai phần mới.
- **Đồ vật:** tìm theo tên, mã hoặc nhóm; chấm cam là món khác số gốc. Lấy vào balo hoặc thả ra đất theo số lượng, đi qua `TransactionService.run`; balo đầy thì báo, không mất đồ đang có. Ba mục chỉnh: Giá, Chỉ số (cân nặng, số ô, độ bền, máu hồi, tùy loại), Chế và tháo.
- **Kinh tế:** cùng các số chung với trang [Mạng lưới đồ vật](https://claude.ai/artifact/JK1X9DUUdjCrsW61mZiyR6). Đổi xong áp cho cả server đang chơi. Báo số món đổi giá, món bị hở giá, và lệch bao nhiêu so với các mốc Tuán chốt.
- **Bản số:** bản Gốc không sửa được, các bản lưu còn nguyên ở lần chơi sau. Món bị hở giá vẫn lưu được, hiện đỏ, và chưa đưa vào game chính khi còn đỏ.
- **Xuất, nhập số:** cùng một đoạn chữ với trang Mạng lưới đồ vật, chép qua lại được hai chiều.
- Server kiểm place, người trong danh sách và giới hạn từng số. Game chính không dựng menu, không nhận lệnh.

## Không làm trong task này
- Số của súng và phụ kiện (phiếu GĐ4-SÚNG).
- Nhiệm vụ, nâng cấp bàn, cây kỹ năng.

## Cách xem (Tuán tự làm)
1. Mở game Dev, bấm Play, bấm F4, chọn Đồ vật, nhóm Giáp.
2. Chọn một áo giáp, bấm Lấy vào balo: món nằm trong balo.
3. Đổi Giá trị, tới NPC linh tinh bán món đó: nhận đúng số tiền mới.
4. Sang Kinh tế, đổi "NPC bán gấp mấy lần" từ 2 xuống 1,6: giá ở NPC đổi ngay, menu báo món bị hở.
5. Bấm Nạp bản gốc: mọi giá về như cũ.

## Giả thuyết cần thử
- Chơi thật một người mở được mấy hòm mỗi trận? Mọi mốc giá đang giả định 4 hòm ở map dễ và 2 hòm ở map khó.

## Tiêu chí đạt
- [ ] Lấy được mọi món trong dữ liệu; balo đầy không làm mất đồ
- [ ] Đổi số thì NPC, bàn chế và trạm tách đồ dùng số mới ngay
- [ ] Bảng số xuất từ trang web nhập được vào menu, và ngược lại
- [ ] Người ngoài danh sách không mở được; game chính không có menu (có test)
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] Output Studio không có dòng đỏ, CI xanh

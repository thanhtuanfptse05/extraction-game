# Phiếu demo GĐ4.0 đợt 1 · Đồ sưu tầm, vật liệu, tiền và menu Dev

- **Mã task** GĐ4.0 đợt 1.
- **Người làm** Codex.
- **Nhánh** `codex/tiep-quan-gd4-item-dot-1`.
- **Trạng thái** Đã duyệt phạm vi ngày 26/12/2026. Tuán giao triển khai và commit trên nhánh riêng trong khi PR #184 và #185 chờ merge.
- **Nguồn đã duyệt** [Danh mục đồ sưu tầm](../design/GD4/danh-muc/do-suu-tam.md), [tỷ lệ hòm](../design/GD4/kinh-te/ty-le-hom.md) và [bộ số kinh tế](../design/GD4/kinh-te/so-kinh-te.json).

## Mục tiêu

Người chơi trên Dev tìm được đồ thật trong hòm, nhặt vào balo, rút về căn cứ rồi cất vào rương kho. Tài khoản thử được phép dùng menu Dev để lấy trực tiếp một món và chỉnh bộ số thử.

## Phạm vi

- Nhập 200 món sưu tầm, 25 vật liệu và 3 món tiền từ bộ số đã duyệt. Đối chiếu mã thiết kế với ID trong game, dùng lại ID cũ khi là cùng món. Bảo toàn item đã lưu trong balo và rương, kể cả món mẫu chưa có ánh xạ tương đương.
- Dùng dữ liệu của bảy cấp hòm từ bảng thử. Giữ quy tắc hòm có thẻ, khả năng ra đồ sưu tầm bậc 7 ở map dễ và mốc khoảng 2–3 lượt mỗi hòm. Nhà thiết kế có thể tiếp tục chỉnh số từ bộ nguồn kinh tế.
- Dùng biểu tượng đã có và khóa chuỗi EN/VI. Tái sử dụng luồng lục hòm, chuyển đồ, rút và kho hiện có. Mọi thay đổi đồ trong lượt thử phải đi qua giao dịch hiện tại.
- Thêm tab **Đồ vật** và **Kinh tế** vào menu F4 hiện có theo [phiếu menu Dev](GD4-menu-dev.md). Kiểm tra quyền ở server, lấy đồ qua giao dịch, chỉnh số, khôi phục bản gốc và chép bộ số qua lại với trang Mạng lưới đồ vật.
- Nguồn 12 món trang bị và đạn cấp 7 cùng các nhóm item ngoài phạm vi được giữ cho đợt riêng.

## Phần cần đối chiếu khi bắt đầu

- `src/Shared/Data/ItemGroups/Loot.luau` hiện chứa cả mẫu trong hòm lẫn các mã xác địch. `src/Shared/Data/LootTables.luau` hiện có bốn cấp hòm và hai bảng xác. Tách phần thay dữ liệu hòm khỏi đường rơi của xác để giữ các tham chiếu hiện có.
- Bộ mô phỏng có 2,5% lượt ra sách hoặc bản vẽ. Trong cấu hình Dev đợt 1, các lượt này cho vật liệu. Tỷ lệ đồ sưu tầm và tiền giữ theo bảng demo.
- Tiền nhặt trong hòm dùng dưới dạng item để kiểm được việc nhặt, rút và cất. Cơ chế bán hoặc đổi ra ví thuộc GĐ4.1.

## Nghiệm thu

1. Đồng bộ bằng Rojo vào các place Dev hiện có, đúng vai trận và căn cứ. Kiểm kê 228 món thuộc ba nhóm và xác nhận ID cũ cần giữ vẫn tải được.
2. Trên place trận, mở hòm, nhặt đồ vào balo và rút. Đối chiếu tên, icon, bậc, số lượng và các món có thể xếp chồng.
3. Qua căn cứ, mở rương kho và cất các món vừa rút. Xác nhận số lượng chuyển khỏi balo đúng bằng số tăng trong rương. Mở lại rương và so dữ liệu sau khi vào lại.
4. Kiểm thêm balo đầy, rương đầy, item cũ trong hồ sơ và mở lại hòm đã lục. Mỗi trường hợp phải giữ đúng số lượng, không nhân đôi hoặc mất đồ.
5. Kiểm riêng trong Studio bằng kho giả. Thử chuyển thật giữa hai place dùng bản Dev chung do Tuán publish và tài khoản thử. Ghi riêng kết quả mô phỏng, Studio và chuyển place thật trong PR.
6. Bấm F4 và mở từng tab. Tìm và lấy một món thuộc mỗi nhóm, thử lấy lúc đầy balo, chỉnh một số item và một số kinh tế, đối chiếu kết quả với trang web, rồi nạp bản gốc. Kiểm quyền từ tài khoản ngoài danh sách và từ game chính.

Bằng chứng gồm kết quả Lune và validator có sẵn, Output Studio, cùng ảnh hoặc video của lượt nhặt, rút và cất trong Dev.

## Kết quả trên nhánh

- **Đạt trong Lune:** 802/802. Ca mới bốc đồ từ hòm, chuyển vào balo, lưu và tải lại hồ sơ sau khi rút, rồi cất vào rương qua giao dịch. Ca kiểm cùng ID, UID và số lượng. Các ca riêng kiểm lượt đúng thẻ, bộ số nhập và báo hở giá.
- **Đạt kiểm tĩnh:** StyLua, Selene, kiểu Luau với cây Rojo của cả hai place, bảng sinh 228 món và bộ số kinh tế.
- **Đạt kiểm trong ExtractionDemo qua Rojo:** F4 → Súng → Phụ kiện. Hình được dựng từ model game. Đã thử lắp và tháo kính chấm đỏ nhỏ trên M4A1. Dữ liệu có 276 cặp súng và phụ kiện có model phù hợp trong 279 cặp tương thích. Hai kính chấm đỏ nhỏ và chấm đỏ hộp của AK-47 cùng kính xa của AUG được ghi rõ là chỉ đổi chỉ số.
- **Ảnh đạn:** 22 item dùng sáu hộp có màu riêng, in bóng Desert Eagle, AK-47, MP5, súng săn hai nòng, AWM hoặc M134 từ model dự án. Ô nền trắng và cấp ở vạch đáy, cấp 7 dùng cầu vồng. Nguồn đồ cấp 7 vẫn theo phạm vi riêng. Atlas ảnh mới dùng trong Studio, mã ảnh Roblox cũ làm dự phòng.
- **Ảnh Đồ vật:** Trong Studio, F4 và ô dùng chung của balo, hòm loot, rương kho và thẻ chi tiết đọc cùng atlas. Ngoài Studio, 11/200 đồ sưu tầm, 6/25 vật liệu và 1/3 món tiền đã có mã ảnh Roblox. Việc cấp mã ảnh cho 210 món còn mở.
- **Còn nghiệm thu:** kiểm trực tiếp giao diện cảm ứng, lưu bộ số trên Dev và lượt chuyển place thật.

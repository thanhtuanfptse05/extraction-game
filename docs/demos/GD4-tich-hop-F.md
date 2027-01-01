# F · Kiểm tra xuyên suốt trước nghiệm thu

Đã duyệt thực hiện theo CX-043 và lời giao tiếp tục toàn bộ của Tuán. Codex, nhánh codex/tiep-quan-gd4-tich-hop. Mốc trước e55b0b5c. P1 đạt. Dùng tuyến thử sau [nhóm 17](../tasks/GD4-tich-hop.md) theo [bàn giao](../BAN-GIAO-AI.md). Kiểm người mới, rút, chết và mất đồ, tổ đội, PvP, giao dịch và ngắt kết nối. Tách Studio và mô phỏng, có khóa đọc ghi, không chạm kho thật, không publish. Không tự duyệt thay Tuán hoặc đóng 15.03 khi chưa có thiết bị thật.

## Kết quả trên máy thử ngày 01/01/2027

**96/97 mục, còn 15.03.** F là lượt kiểm thêm, không tính thành mục thứ 98. Chưa nghiệm thu phát hành.

| Ca | Cách thử | Kết quả |
|---|---|---|
| Người mới | Hai client Studio trong Base nền, gọi StarterClaim hai lần cạnh NPC | Người thử A từ 0 lên 150 tiền, hoàn thành q_start_01. Lượt thứ hai giữ đúng túi, 43 viên đạn dự trữ, 2 CT4 và 150 tiền |
| Tổ đội | A mời B qua SquadInvite, B nhận qua SquadAnswer | Hai client có cùng mã đội, còn một thành viên sau lúc B thoát |
| Hạ đối thủ | [Hai client PvP](GD4-tich-hop-17.02.md) và [bản đồ](GD4-tich-hop-17.04.md) | 1 mạng, không cộng đúp khi đánh lại. Đúng lối rút, không thấy ping đội khác |
| Rút và vào lại | [Cùng một hồ sơ qua Base giả lập và Raid Play](GD4-tich-hop-17.06.md) | 1 lượt rút, đúng lệnh thưởng, ví 9.120. Cấp nhân vật 2 và phòng cấp 2 |
| Chết | Ở lượt Play mới sau 17.06, trang bị dao, đặt vải vào ô an toàn rồi cho máu về 0 | Mất giáp T1, CT1 và CT4. Giữ nguyên mã cá thể của dao và vải. Ví vẫn 9.120. Bộ đếm rút 1, chết 1 |
| Giao dịch | Mỗi bên đặt một CT4 có mã riêng. Dùng hai client, gửi lệnh thật tới TradeService | Sau 3 giây mỗi khay vẫn giữ một món. Chốt thành công, hai mã đổi chủ và phí mỗi bên 2, ví 150 → 148 |
| Ngắt giữa lượt sau | Đặt lại hai món, cùng xác nhận và cho B rời phiên sau 0,6 giây. Đợi qua hạn chốt | A giữ đúng một món vừa nhận ở lượt đầu, số dư 148. Không phát sinh lượt đổi thứ hai |
| Khôi phục khay | Lưu bản sao JSON của B lúc đồ còn trên khay, nạp riêng qua DataService và InventoryService trong hai phiên Play liên tiếp | Cả hai lần giữ một bản của đúng mã, không giữ nhầm mã của đối tác, khay trống, hòm nhận trống, ví 148 |

[Số liệu F](bang-chung/Integration17/F.json) · [Hồ sơ v3](GD4-tich-hop-17.05.md) · [Kiểm màu và camera](GD4-tich-hop-16.04.md)

Bài tổ đội và giao dịch dùng Base nền do Rojo dựng trước khi ghép hình 16B để giảm tải. Dựng một bàn thử có tag TradeTable, thêm mỗi bên một CT4 không khóa. Không thay mã dịch vụ hay kết quả kiểm quyền. Chỉ nạp hồ sơ giả trong bản QA có bốn khóa DataStore. Hai lần khôi phục dùng bản sao trước ngắt rồi dùng kết quả lần đầu. Đây là kiểm xử lý khay treo, chưa xác minh máy chủ thật lưu đúng lúc mất mạng. Chi tiết đường đi tại quán nằm ở 16.02.

## Bản phục hồi và phần còn mở

- 925/925 bài trong 118 tệp, StyLua, Selene và git diff --check đạt. Không có tools/validate. Đã đối chiếu 97 mã duy nhất thuộc 17 nhóm. Tuán duyệt 10, Codex kiểm 86. Nhóm 16 đạt 4/4, nhóm 17 đạt 6/6.
- Đã kiểm SHA-256 tệp ZIP của bản 197d95cc và 1.267 tệp bên trong. Trích hai place vào thư mục riêng, kiểm 33 mốc, vai Base và Raid mỗi bên 64 dịch vụ và xuất 1.813 khóa. Bàn HTML đang dùng trùng bản trong gói. Đã đóng các phiên QA do Codex mở, xóa bản thử tạm. Giữ hai place chính và ZIP trong build/Base16B-16.04.
- [15.03](GD4-tich-hop-15.03.md) cần điện thoại thật. Chuyển Anh và Việt, xem chữ dài, thao tác chạm, kho, khay giao dịch, hai vòng chọn, lưu HUD rồi vào lại. [Lượt PC C86](GD4-tich-hop-16.01.md) và [iPhone 7 giả lập](GD4-tich-hop-17.01.md) không thay thế lượt này.
- Còn kiểm độ dễ thấy của phím F tại quán. Ba mã âm thanh trong 17.01 còn trống. Studio có cảnh báo TexturePack ở bản Raid cục bộ. Giữ riêng các ca DEV-01 đến DEV-05, gồm lưu bền, nhiều thiết bị, chuyển place, kiểm giao dịch thật và hòm GLB. Chưa tạo PR, merge hay publish.

## Bàn giao sau F · 01/01/2027

Tuán giao “Xong rồi ghi hết vào bàn giao đi để tôi sẽ chỉ phải gửi 1 đoạn này cho phiên ai mới”. Codex tiếp tục hồ sơ F từ e7719542. Đã duyệt cập nhật tài liệu theo yêu cầu. Phạm vi gồm [một đầu mối bàn giao](../BAN-GIAO-AI.md), hai sổ tiến độ, phiếu này và mốc sao lưu. Giữ nguyên [đoạn nhắn mẫu](../PROMPT-TIEP-TUC.md). Đối chiếu 97 mã, các đường dẫn, bản dựng và bằng chứng. Không sửa game, chạy Play hay đổi trạng thái nghiệm thu.

P1 đạt. Đã đối chiếu nhánh tích hợp, lịch sử và thay đổi ngoài Git. Bài học L-20261223-workflow gồm 474f, 7d0c, 0d39, d114, 870b, fb9a và 4fc1.

Đã kiểm đúng đoạn nhắn và đường dẫn tuyệt đối, 111 liên kết trong bàn giao, 97 mã duy nhất, các mốc Git và 7 giá trị băm của hai place, hai bản HTML, hai ZIP và gói Git tổng hợp. Gói Tich-hop-C86-F-e7719542.bundle đã qua git bundle verify, danh sách LFS trùng mốc F. Đây là lượt tài liệu, không chạy lại game.

## Tổng hợp từ ngày Codex tiếp quản · 01/01/2027

Tuán mở rộng phạm vi bàn giao sau F theo lời giao dưới đây.

> Lần này là tổng hợp hết tất cả việc làm trên codex các thứ từ 26/12 vào luôn. thì cái kế hoạch và task tiến độ cũng hoàn thiện rồi.

Đã duyệt phần hồ sơ theo yêu cầu trên. Đối chiếu từ 26/12/2026 đến mốc `15e5fabb`, kể cả nhánh riêng, phiếu cục bộ và thay đổi đã được thay thế. Đồng bộ [bàn giao](../BAN-GIAO-AI.md), [lịch sử](../LICH-SU-CODEX.md), [kế hoạch](../ke-hoach-trien-khai.md), [task](../TASKS.md), [tiến độ](../TIEN-DO.md), [bảng tích hợp](../TIEN-DO-TICH-HOP.md), [sổ 97 mục](../tasks/GD4-tich-hop.md), [quyết định](../design/quyet-dinh-moi.md) và phiếu này. Giữ nguyên đoạn nhắn mẫu, mã game, bằng chứng, phân quyền và kết quả nghiệm thu. Kiểm số mục, nguồn, liên kết, mốc Git, bản dựng và sao lưu.

Đã đối chiếu 39 tên nhánh tại 28 mốc, 232 mã Git khác nhau, phiếu ngoài Git và PR 183–192. Có 97 mã và 97 đường dẫn tới phiếu đúng nhóm, 10 mục Tuán duyệt, 86 mục Codex kiểm, 15.03 chờ. Đã đưa 02.02-A và 02.04-A về bảng lỗi, đối chiếu dòng 01.05-A lúc 20:21 với `e1a3e466` và bỏ dòng 01.07 lặp.

Đã kiểm 880 lượt liên kết tệp và mục trong chín tài liệu, gồm 146 trong bàn giao. Hai dẫn chiếu hội thoại Codex cũ trong lời Tuán được giữ nguyên, không dùng để xác nhận tiến độ. Đã kiểm đoạn nhắn và mã băm của hai place, hai bản HTML, hai ZIP, hai gói Git trước lượt này. Bản sau F `15e5fabb` qua kiểm tra gói. Lượt tổng hợp chỉ sửa tài liệu, giữ kết quả game tại F.

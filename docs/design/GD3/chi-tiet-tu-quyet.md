# GĐ3: các chi tiết nhỏ Claude tự quyết

> **Bản chép ngày 26/12/2026** từ kho tệp của dự án (chỗ Codex không vào được). Số ghi TẠM chỉnh khi chơi thử.

Mỗi luồng thêm mục của mình; Tuán xem lại khi chơi thử cuối GĐ3. Số ghi TẠM nằm trong Config, đổi được mà không sửa code.

## Luồng "GĐ3 gục, cứu và đồng đội" (GĐ3.5, GĐ3.6)
Số nằm ở `src/Shared/Config/Downed.luau`; luật ở `src/Shared/Util/Downed.luau`.

| # | Chi tiết | Claude chọn | Vì sao |
|---|---|---|---|
| G1 | "Đồng đội gục, chết hoặc rút thì người gục chết" khi sau này có 3 người | Người gục chết khi không còn đồng đội nào đứng | Với 2 người đúng như luật Tuán; 3 người thì còn người đứng vẫn cứu được |
| G2 | Khoảng cách tối đa để cứu | 5 stud (TẠM) | Bằng khoảng đứng sát người nằm, như bản vẽ bảng 4 |
| G3 | "Nhích đi" là bao nhiêu | Lệch quá 1 stud (theo mặt đất) khỏi chỗ đứng lúc bắt đầu cứu (TẠM); nhảy tại chỗ không tính | Chừa sai số vị trí qua mạng |
| G4 | Giữ phím bỏ cuộc | 2 giây liên tục (TẠM), thả ra thì đếm lại | Tuán nói "khoảng 2 giây" |
| G5 | Mấy người cứu một người | Một người gục chỉ một người cứu; một người chỉ cứu một người một lúc | Tổ đội 2 người không cần hơn |
| G6 | Bỏ cuộc khi đang được cứu | Được; lần cứu dừng rồi người gục chết | Luật không cấm, người gục luôn có lối ra |
| G7 | Máu của người gục | Giữ 1 máu, Humanoid không chết cho tới khi được cứu hay chết hẳn (kỹ thuật) | Tránh Roblox tự hủy nhân vật khi máu về 0 |
| G8 | Người đã chết hoặc rút, được xem ai | Đồng đội còn trong trận, kể cả đang gục; người đó ra khỏi trận thì sang người kế, hết người thì thôi xem | Bản vẽ bảng 5 |

## Luồng "GĐ3 tổ đội và bảng điều khiển" (GĐ3.2, GĐ3.3, GĐ3.4)
Số nằm ở `src/Shared/Config/Squad.luau` (và luật từng map, mức độ ở `Config/RaidMaps`); luật ở `src/Shared/Util/Squad.luau`, `SquadInvites.luau`, `RaidPick.luau`, `EntryRules.luau`.

| # | Chi tiết | Claude chọn | Vì sao |
|---|---|---|---|
| T1 | Đi một mình | Là tổ đội 1 người; trưởng bấm vào trận ngay, không có bước sẵn sàng | Một bảng, một đường cho cả hai cách đi (D-013) |
| T2 | Ai mời được | Chỉ trưởng; tổ đội đủ người theo trận đang chọn thì không mời thêm | "Trưởng tổ đội quyết định" (D-013) |
| T3 | Trưởng có bấm sẵn sàng không | Không; nút của trưởng là "Vào trận", sáng khi mọi người khác đã sẵn sàng | Bản vẽ 1a đã duyệt |
| T4 | Đổi trưởng, hoặc đổi map, mức độ, chế độ | Mọi người phải sẵn sàng lại; chọn lại đúng trận cũ thì giữ | Phiếu GĐ3 (đổi lựa chọn thì sẵn sàng lại) |
| T5 | Trưởng thoát hay rời | Quyền sang người vào tổ đội sớm nhất trong những người còn lại | Với 2 người là người còn lại (luật Tuán) |
| T6 | Thoát game ở căn cứ | Tính là rời tổ đội, bỏ mọi lời mời đang gửi và đang nhận | Tổ đội chỉ có ý nghĩa khi cả hai đang chơi |
| T7 | Nhiều lời mời cùng lúc | Một người nhận được nhiều lời mời; nhận một lời thì các lời khác bỏ đi | Không phải chặn người mời thứ hai |
| T8 | Hủy sẵn sàng | Lúc nào cũng được, kể cả khi đã đi khỏi bãi xe | Luật chỉ chặn bấm sẵn sàng khi không ở bãi xe |
| T9 | Giá món mòn | Giá NPC mua lại x (0,2 + 0,8 x độ bền còn lại / độ bền khi mới); hết độ bền còn 20% giá (TẠM) | Tuán: "theo độ bền còn lại"; thiết kế để mức giảm là thông số tạm |
| T10 | Đạn đang nằm trong băng súng | Tính vào giới hạn trên về cấp; băng rỗng thì không | Đạn trong băng là đạn mang vào trận |
| T11 | Giáp thân hết độ bền đang mặc | Vẫn tính cấp của nó cho giới hạn dưới | Giáp hết độ bền vẫn nằm trên người (D-051 G4); giá của nó đã giảm theo T9 |
| T12 | "Đồ đang cầm" cho sàn giá trị | Chỉ các ô trang bị (súng, giáp, vật đội đầu, balo, túi đeo ngực); đèn pin đang cầm nằm ở ô dùng nhanh nên chỉ tính vào trần | Đèn pin không có ô riêng (D-083, D-087) |
| T13 | Dòng điều kiện "cấp 3 đến 5" ở map khó (bản vẽ 1a) | Tách hai dòng: "Giáp, đạn, đồ sửa giáp: tối đa cấp N" và "Giáp thân: tối thiểu cấp M", mỗi dòng có số của mình | Luật Tuán 23/12: giới hạn dưới chỉ xét giáp thân; ghép chung một dòng thì đọc ra là mọi món phải từ cấp M |
| T14 | Nút Trao quyền trưởng trên điện thoại | Có, nằm dưới thẻ thành viên; nút Rời tổ đội ở đầu khung Tổ đội như bản vẽ 1b | Bản vẽ 1b bỏ nút này vì chật; không có thì trưởng chơi điện thoại không trao quyền được |
| T15 | "Đã mời · 24 s" trong danh sách mời | Máy người mời tự đếm 30 giây từ lúc bấm Mời; mở lại danh sách mà server báo còn mời thì hiện "Đã mời" | Hợp đồng chỉ có cờ đã mời, không có giờ hết hạn |

## Luồng "Điều phối GĐ3" (GĐ3.0, bản vẽ)

| # | Chi tiết | Claude chọn | Vì sao |
|---|---|---|---|
| Đ1 | Phím bỏ cuộc trên PC | Giữ X (phím hủy đang có, D-098); điện thoại giữ nút đỏ ✕ ở chỗ nút tương tác | Người gục không dùng đồ nên phím hủy rảnh; không thêm phím mới |
| Đ2 | Thông tin trận sang server trận | MemoryStore, mỗi người một bản theo userId, giữ 10 phút (TẠM); bản sai hay của trận khác thì người đó đi một mình | Không đi qua máy người chơi; không phụ thuộc mã server riêng |
| Đ3 | Luật vào MAP08 và map thử | MAP08 dễ: tối đa cấp 3, trần 3.000; map thử khó (chỉ game Dev): cấp giáp thân 2 đến 7, sàn 500, trần 20.000 (TẠM) | Để thử được trần, sàn và giới hạn dưới |
| Đ4 | Số người tối đa mức khó trong GĐ3 | Để 2 trong Config, ghi chú D-102 là 3 | GĐ3 chỉ làm và thử cho 2 người |
| G9 | Người gục làm gì với túi đồ | **Tuán chốt 23/12:** người gục chỉ chờ hoặc giữ bỏ cuộc; không mở balo, không xếp, vứt, lấy, cất đồ, không bật đèn. Đang mở balo mà gục thì màn tự đóng | Tuán: mở balo khi gục "tạo nhiều vấn đề" |
| G10 | Bắn trúng đồng đội | Trận PvE: người chơi không gây sát thương cho nhau | Mọi người trong một server trận PvE là một tổ đội |
| G11 | Tư thế người gục | Tạm nằm ngửa tại chỗ, tới khi có hoạt ảnh nằm | Chưa có hoạt ảnh; đủ để thấy ai đang gục |
| G12 | Hồi máu khi đang gục | Không hồi bằng đồ; chỉ dậy khi được cứu, còn 25% | Người gục không dùng đồ, đồng đội không dùng đồ lên người khác |
| G13 | Gục là gì với địch | **Tuán làm rõ 23/12:** gục là trạng thái riêng, coi như đã chết: địch xử như người vừa bị giết (không còn là mục tiêu, về chỗ, thấy người khác thì đánh). Chỉ khác chết thật ở chỗ đồng đội còn đứng cứu được trong 90 giây nếu chưa quá 2 lần gục | Code địch đã đi cùng một đường cho người gục và người chết |
| G14 | Mét trên dấu đồng đội gục | 1 stud = 0,28 m (TẠM, `Config/Downed.metersPerStud`) | Cỡ nhân vật Roblox cao khoảng 5 stud |
| G15 | Phím F cứu trùng phím tương tác | Gần đồng đội gục thì F và nút tương tác dành cho việc cứu, lục đồ chờ cứu xong | Bản vẽ 4 đặt dòng "Giữ F để cứu" ở chỗ dòng tương tác |
| G16 | Camera khi xem đồng đội | Đi theo hướng nhìn của đồng đội, góc hơi cúi; người xem không xoay được | Luật: người xem không điều khiển camera |
| G17 | Chú thích bản đồ lớn | Thêm dòng "Đồng đội" với chấm xanh lam ở bản đồ trận | Bản đồ lớn có chú thích cho mọi dấu |
| G18 | Tầm thấy tên trên đầu đồng đội | 250 stud (TẠM, `Config/Downed.mateTagDistance`); vật cản che thì ẩn | Bản vẽ 3 chỉ nói bị che thì ẩn |
| G19 | Thẻ đồng đội khi mình đã chết và đang xem | Vẫn hiện thẻ của đồng đội | Người xem vẫn cần biết đồng đội gục hay còn sống |

## Đợt rà soát toàn bộ code (23/12, PR 159)

| # | Chi tiết | Claude chọn | Vì sao |
|---|---|---|---|
| R1 | Người gục mở bản đồ toàn màn | Không mở được; đang mở mà gục thì tự đóng | Suy từ câu của Tuán ở G9: người gục chỉ chờ hoặc giữ bỏ cuộc |
| R2 | Người nhận lời mời từ căn cứ khác nhưng không tới | Bỏ khỏi tổ đội sau 60 giây (TẠM, `Config/Squad.arriveTimeout`) | Không có hạn thì chỗ trong tổ đội bị giữ mãi |
| R3 | Địch đi tới chỗ không tới được | Thôi sau 45 giây (TẠM, `Config/Enemies.walkTimeout`) | Trước đây đi mãi, không ngủ, tốn sức server |
| R4 | Độ cao khi lục đồ, cứu người (PR 160) | Lục được khi chênh cao tối đa 8 stud, cứu tối đa 6 stud (TẠM) | Trước đây không xét độ cao: lục và cứu xuyên sàn được |
| R5 | Đạn gặp người gục và xác (PR 160) | Bay xuyên qua | Người gục coi như vô hình với đòn đánh (Tuán); xác theo cùng đường |
| R6 | Đồ cũ khi hạ số chồng, số ô, độ bền (PR 160) | Tách chồng, dời sang ô trống; hết ô thì cất riêng trong hồ sơ, không xóa | Không để ai mất đồ vì đổi số liệu |

**R7 (Tuán đã trả lời, 23/12, D-105):** hòm chỉ ra đồ giá trị, vật liệu và tiền; cấp hòm là độ hiếm. Đồ chiến đấu chỉ lấy từ xác, mỗi món một tỷ lệ. Không còn câu hỏi về cấp đồ trong hòm.

**Số TẠM của các PR 163 đến 167 (bản chốt 23/12), chỉnh khi chơi thử:** giáp lính cấp 1 đến 4 là 40/30/20/10%; tỷ lệ còn lại trong xác ở `Config/Enemies.corpseKeep`; bảng hòm ở `Data/LootTables`; ngồi thấp 1,1 stud, lệch súng còn 70%, đi chậm còn 50%, phím C bấm bật tắt ở `Config/Movement.crouch`; khi ngắm mới hiện khẩu súng, chưa có tay.

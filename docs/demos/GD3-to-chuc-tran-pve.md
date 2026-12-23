# Phiếu giai đoạn GĐ3: Tổ chức trận PvE

- **Mã:** GĐ3 (phiếu con GĐ3.0 đến GĐ3.6)
- **Nguồn:** [Kế hoạch triển khai cả game](https://claude.ai/artifact/B8rdkmC7S5w87NKb5Lgm5j), mục GĐ3; [Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo), mục 6, 8, 9, 13
- **Trạng thái:** Đã duyệt. Tuán chốt bản yêu cầu ngày 23/12/2026, 18:02 giờ Việt Nam, sau buổi phỏng vấn tám câu. Mục "Luật Tuán đặt cho GĐ3" thắng mọi chỗ khác của phiếu và bản vẽ
- **Người làm:** ba luồng mới, chia việc ở `GD3-chia-viec.md` cùng thư mục
- **Bản thiết kế UI:** sáu bảng GĐ3.1 Tuán đã duyệt 23/12 (thẻ "Duyệt hết"), ở `docs/design/GD3/`, phiếu `docs/demos/GD3.1-ban-ve-ui.md` (PR 141).
- **Bắt đầu code khi:** map demo (PR 139) đã vào `main` và các lỗi nhỏ còn lại của GĐ2 đã sửa.

## Mục tiêu
Cuối GĐ3, Tuán và một người bạn ở cùng căn cứ (hoặc bạn được mời từ căn cứ khác sang) lập tổ đội 2 người, ra bãi xe mở bảng điều khiển, chọn map và mức độ, cùng sẵn sàng rồi vào chung một trận riêng. Trong trận, một người hết máu thì gục và người kia cứu được. Người chết hoặc rút trước xem được góc nhìn đồng đội. Hết trận cả hai về bãi xe, vẫn còn tổ đội. Đi một mình cũng dùng đúng bảng đó.

## Phiếu con

| Mã | Việc | Luật |
|---|---|---|
| GĐ3.0 | Hợp đồng: kiểu tổ đội, lời mời, lựa chọn trận (map, mức độ, chế độ), điều kiện vào; Remote mới; thông tin trận (tổ đội, map, mức độ) do server căn cứ gửi sang server trận, server trận không tin số liệu từ máy người chơi | D-013 |
| GĐ3.1 | **Xong 23/12.** Bản vẽ UI, Tuán duyệt trước khi dựng: bảng điều khiển (một mình, tổ đội, chưa đủ điều kiện), mời và nhận lời mời, sẵn sàng, HUD đồng đội, gục và cứu (cả hai phía), xem đồng đội; mỗi màn có bản PC và điện thoại | D-025, D-097, D-099 |
| GĐ3.2 | Tổ đội 2 người: mời từ danh sách bạn bè và người cùng căn cứ, nhận hoặc từ chối, rời, trao quyền trưởng, trưởng thoát thì quyền tự chuyển; tên căn cứ do game đặt; bạn ở căn cứ khác nhận lời thì được chuyển sang căn cứ của người mời; hết trận tổ đội giữ nguyên | D-013 |
| GĐ3.3 | Bảng điều khiển ở bãi xe thay bảng "Vào trận" hiện tại: chọn map, mức độ, chế độ; bước sẵn sàng; đưa cả tổ đội vào cùng một trận riêng, hiện ở cùng một điểm vào | D-002, D-003, D-013, D-023 |
| GĐ3.4 | Điều kiện vào trận: giới hạn trên về cấp xét mọi giáp, đạn, đồ sửa giáp mang theo, cả ô an toàn; giới hạn dưới chỉ xét giáp thân đang mặc; sàn giá trị tính đồ đang mặc và cầm; trần giá trị tính mọi món của nhóm mang theo; món mòn tính giá thấp hơn; map dễ chỉ có trần. Một người thiếu thì cả tổ đội không vào được, bảng nói rõ ai thiếu gì. Server kiểm lại lúc đưa vào trận | D-013, D-014, D-020, D-048, D-067, D-087 |
| GĐ3.5 | Gục và cứu: đi một mình thì hết máu là chết; đi tổ đội thì gục, không bắn, không dùng đồ, địch bỏ qua và không nhận sát thương; cả hai gục thì cả hai chết; giữ phím để bỏ cuộc; rời trận là chết. Đồng đội không gây sát thương cho nhau | D-023, D-035, D-051, D-101, D-102 |
| GĐ3.6 | Thông tin đồng đội: vị trí trên mini map và bản đồ lớn, thanh máu, tên, dấu gục kèm hướng; xem góc nhìn đồng đội hoặc rời; tổng kết riêng từng người; không lục được xác đồng đội | D-013, D-023, D-025, D-051 |

## Ba đợt
1. **Đợt 1 (chuẩn bị):** bản vẽ GĐ3.1 và hợp đồng GĐ3.0. Bản vẽ làm được ngay trong lúc chờ map, vì không đụng code và không cần máy. Bản vẽ đã duyệt 23/12, còn lại hợp đồng GĐ3.0.
2. **Đợt 2:** GĐ3.2, GĐ3.3, GĐ3.4. Hết đợt phải chạy được: hai người lập tổ đội, chọn map, vào cùng một trận, rút về vẫn còn tổ đội. Một mình vẫn chơi như cũ.
3. **Đợt 3:** GĐ3.5, GĐ3.6. Hết đợt Tuán chơi trọn vòng hai người, có gục, cứu, xem đồng đội.

Claude chạy thử trong Studio một lần ở cuối mỗi đợt, không chạy sau từng PR. Tuán chỉ phải dừng xem một lần, ở cuối GĐ3. Chuyển place cần game Dev, và phần hai người cần hai tài khoản thật, nên hai phần này gom vào một buổi Tuán chơi thử.

## Không làm trong GĐ3
- PvP: hàng chờ, đồng hồ, tách PC và điện thoại (GĐ7). Trong bảng, PvP hiện nhưng khóa, ghi "sắp có".
- Phím đánh dấu cho đồng đội (GĐ6, theo kế hoạch).
- Team căn cứ (clan), tổ đội 3 người, ghép người tự động.
- Kinh nghiệm, nhiệm vụ, mua bán (GĐ4). Map thứ hai (theo luồng map).
- Publish công khai.

## Cách làm Claude sẽ theo nếu Tuán không nói khác
- Trần và sàn giá trị trang bị là thông số tạm trong Config.
- Trưởng chọn map và mức độ, người kia thấy lựa chọn đó. Trưởng bấm vào trận khi người kia đã sẵn sàng; đổi map hoặc mức độ thì phải sẵn sàng lại.
- Người đang trong trận, hoặc không mở game, thì không mời được. Căn cứ của người mời đã đầy thì báo cho cả hai và giữ họ ở chỗ cũ.
- Đồng đội đã chết hoặc đã rút mà mình còn đứng thì người còn lại tính như đi một mình: hết máu là chết ngay.
- Bản game hiện có một map (MAP08), xếp mức dễ, nên chỉ có trần. Để thử sàn và giới hạn dưới, dùng map xám làm một dòng "map thử" mức khó, chỉ hiện ở game Dev.

## Cách xem (Tuán, một lần ở cuối GĐ3)
1. Hai tài khoản vào game Dev "Extraction Dev".
2. Đợt 2: mời nhau, ra bãi xe, chọn map, sẵn sàng, vào trận, rút, về bãi xe.
3. Đợt 3: một người để hết máu, người kia cứu; làm lại nhưng không cứu; một người rút trước rồi xem người kia.

## Giả thuyết cần thử
- Người chơi có tự hiểu phải ra xe để chọn trận và rủ bạn không.
- Khoảng thời gian cứu có đủ căng mà vẫn cứu kịp không.
- Khi không vào được vì thiếu điều kiện, người chơi có hiểu ngay phải đổi món gì không.

## Kết quả chạy thử của Claude (23/12, Studio trên máy TJOL, kho giả)
- Một người (main 5d704e6): cả hai place không có dòng đỏ của code game. Lỗi P1 bảng điều khiển tràn màn trên điện thoại 749x388 (không vào trận được) đã sửa ở PR 155, chụp lại đạt.
- Hai người (main ed6f6c3): mời, từ chối, hết hạn 30 giây, nhận lời, Sẵn sàng, Trao quyền trưởng, Rời tổ đội, bảng 2/2 trên PC và điện thoại đạt; gục, cứu 7 giây dậy 25% máu, đồng đội rút thì người gục chết, màn "Bạn đã chết" có Xem đồng đội và Về căn cứ đạt. Bốn lỗi P2, P3 sửa ở PR 156.
- Chưa thử được trong Studio (cần game Dev, hai tài khoản thật hoặc điện thoại thật): mời bạn ở căn cứ khác, cả tổ đội vào chung một server trận, về căn cứ của trưởng, giữ cứu bằng ngón chạm. Các mục này nằm trong buổi Tuán chơi thử.
- Chi tiết nhỏ Claude tự quyết (T1 đến T15, G1 đến G19, Đ1 đến Đ4): `/mnt/project-files/trien-khai/GD3/GD3-can-quyet-dinh.md`.

## Tiêu chí đạt
- [ ] Hai người lập, rời, trao quyền trưởng; trưởng thoát thì quyền tự chuyển
- [ ] Bạn ở căn cứ khác nhận lời mời thì sang đúng căn cứ của người mời
- [ ] Cả tổ đội vào cùng một trận riêng, cùng điểm vào; người ngoài không vào được
- [ ] Một người thiếu điều kiện thì cả tổ đội không vào được, bảng nói đúng ai thiếu gì
- [ ] Gục, cứu, địch bỏ qua người gục, bỏ cuộc, hết 90 giây, hết máu lần thứ ba, cả hai cùng gục, thoát game khi gục: đúng luật, đồ khớp nhật ký giao dịch
- [ ] Người chết hoặc rút trước về căn cứ thì chưa vào được trận mới tới khi đồng đội về hoặc rời tổ đội
- [ ] Người chết hoặc rút trước xem được đồng đội, rời được; hết trận tổ đội còn nguyên
- [ ] Đi một mình không khác GĐ2
- [ ] Test Lune xanh cho tổ đội, điều kiện vào, gục và cứu; CI xanh; Output không có dòng đỏ
- [ ] English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng

## Luật Tuán đặt cho GĐ3 (chốt 23/12; Nhật ký D-101, D-102)
**Gục và cứu**
- Người gục nằm yên, không bò, không bắn, không dùng đồ, không mở túi đồ. Người gục không mất máu thêm; chảy máu tạm dừng.
- Gục là một trạng thái riêng, không phải bị địch "thôi đánh" (Tuán làm rõ 23/12): người bị hạ coi như đã chết. Địch xử người gục như người vừa bị giết (không còn là mục tiêu, về chỗ, thấy người khác thì đánh người đó); người gục không nhận sát thương và không làm gì ngoài chờ hoặc giữ bỏ cuộc. Khác chết thật ở một điểm: còn đồng đội đứng và chưa quá 2 lần gục trong trận thì đồng đội cứu dậy được trong 90 giây. Đi một mình, đồng đội đều gục hay đã ra khỏi trận, hoặc hết máu lần thứ ba, thì là chết thật.
- Mỗi người gục tối đa 2 lần một trận; hết máu lần thứ ba là chết ngay. Được cứu không hồi lại số lần.
- Còn cứu được trong 90 giây; đồng hồ tạm dừng khi đang được cứu, dừng cứu thì chạy tiếp từ chỗ đó.
- Người gục chết khi: hết 90 giây; đồng đội gục, chết hoặc rút; thoát game; hoặc tự giữ một phím khoảng 2 giây (TẠM) để bỏ cuộc. Nút bỏ cuộc chưa có trong bản vẽ bảng 4, phải thêm.
- Gục trong vòng rút thì không rút được.
- Cứu mất 7 giây: giữ F hoặc nút tương tác, đứng yên. Thả ra hoặc nhích đi thì lần sau cứu lại từ đầu. Bị bắn vẫn cứu tiếp. Cứu không tốn đồ.
- Cứu dậy còn 25% máu, mọi trạng thái xấu còn nguyên, bị bắn ngay như thường, không có vài giây bảo vệ.
- Bản vẽ GĐ3.1: bỏ dòng "Bò chậm được" (`down.crawl`).

**Tổ đội**
- Số người tối đa đọc theo map và mức độ: dễ 2 người, đi một mình vẫn được; thường và khó 3 người, làm sau GĐ3. Trong GĐ3, giao diện và thử nghiệm chỉ cho 2 người.
- Chết hoặc rút trước rồi về căn cứ thì tổ đội vẫn giữ; phải chờ đồng đội về mới vào trận mới. Muốn đi một mình thì rời tổ đội.
- Lời mời hết hạn sau 30 giây.
- Phải đứng ở bãi xe mới sẵn sàng được; đi khỏi thì mất sẵn sàng.
- Bạn được mời từ căn cứ khác thì sau trận về cùng căn cứ với trưởng.
- Trưởng thoát game, kể cả khi đang trong trận, thì quyền chuyển ngay cho người còn lại.
- Tên căn cứ dạng "Căn cứ" kèm một số, do game đặt.
- Người xem đồng đội không điều khiển camera và không mở bản đồ lớn.

**Điều kiện vào map**
- Giới hạn dưới về cấp chỉ xét giáp thân đang mặc; không mặc giáp là không đạt. Mũ, đạn, đồ sửa giáp cấp thấp vẫn mang được.
- Giới hạn trên về cấp, sàn và trần giá trị giữ như thiết kế. Trần và sàn tính riêng từng người. Món mòn tính giá theo độ bền còn lại. Các số là TẠM.

## Rủi ro đã nêu, xem lại khi chơi thử
- Cứu dậy với 25% máu gần trại lính dễ gục lại ngay (Tuán chọn giữ).
- Người gục không bị đánh nên chơi hai người có thể dễ hơn hẳn một mình.
- Lỗi phần hai người có thể tới cuối mới lộ ra.

## Câu hỏi cho Tuán
1. **Ai làm.** Tuán chọn B: mở luồng mới, "để ko bị quá context cũng như là chia việc rõ ràng hơn".

Không còn câu nào đang chờ.

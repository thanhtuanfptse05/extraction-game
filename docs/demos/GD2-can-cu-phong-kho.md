# Phiếu giai đoạn GĐ2: Căn cứ, phòng riêng, kho

- **Mã:** GĐ2 (phiếu con GĐ2.0 đến GĐ2.7)
- **Người làm:** Claude, ba luồng (Tuán chọn 22/12): "Điều phối và triển khai GĐ2" (điều phối, hợp đồng GĐ2.0, bản vẽ GĐ2.6, kiểm PR), "GĐ2 căn cứ và vòng trận" (GĐ2.1, 2.3, 2.5), "GĐ2 phòng riêng và rương kho" (GĐ2.2, 2.4)
- **Nguồn:** [Kế hoạch triển khai cả game](https://claude.ai/artifact/B8rdkmC7S5w87NKb5Lgm5j), mục 5 "GĐ2" và mục 6; [Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo), mục 6, 7 và 10 (bố cục căn cứ)
- **Bản thiết kế đã duyệt:** chưa có. Bản vẽ UI của phiếu GĐ2.6 phải được Tuán duyệt rồi mới dựng UI. Căn cứ và phòng dùng khối xám (ngoại lệ của luật thiết kế trước, làm sau).
- **Trạng thái:** Xong 23/12/2026: mọi PR đã vào main. Phần còn để Tuán tự thử: vòng đủ qua dịch chuyển giữa hai place trên game Dev, 10 trận liên tiếp trên game Dev, hai người ở khu tập bắn. Đã duyệt 22/12/2026. Tuán chọn ba luồng trên thẻ (12:50), trả lời năm câu hỏi (12:57), rồi ghi "2 vẫn có thùng rác để vứt vào thì đồ bị xóa luôn. xác nhận" (13:14 giờ Việt Nam).

## Mục tiêu
Cuối GĐ2 Tuán mở game là vào căn cứ, đi lên phòng riêng bằng thang máy, cất đồ vào rương kho, soạn đồ, lên xe ở bãi xe vào trận một mình, rút hoặc chết rồi về lại bãi xe đúng trạng thái: rút thì giữ đồ trên người và giữ máu, đói, khát; chết thì mất đồ theo luật, về đầy máu.

## Phiếu con

| Mã | Việc | Luật |
|---|---|---|
| GĐ2.0 | Hợp đồng GĐ2: kiểu dữ liệu của phòng (loại đồ đặt trên lưới, chỗ chiếm), rương kho, hòm nhận đồ, giá treo; Remote mới (mở rương, đặt và xoay đồ trong phòng, thang máy, giường, giá treo, lấy đồ ở hòm, nhận gói khởi đầu); hồ sơ giữ máu, đói, khát lúc rút (trường tùy chọn) | D-012, D-018, D-043 |
| GĐ2.1 | Căn cứ khối xám: các khu xếp theo vòng đi sau trận (bãi xe, NPC linh tinh giữa khu thương nhân, thang máy, về bãi xe; khu nhiệm vụ sát lối đi; khu y tế; quán rượu và khu tập bắn ở vòng ngoài); NPC là khối xám có tên; xe ở bãi xe thay cổng tạm của GĐ0; mở game là vào căn cứ, người mới hiện cạnh NPC nhiệm vụ khởi đầu. Căn cứ có những gì của người chơi: camera sau lưng, di chuyển, thể lực, túi đồ (ở căn cứ không vứt đồ ra đất; có thùng rác, bỏ món vào là món đó bị xóa hẳn), ăn uống, đồ y tế, đồ hiện trên người, HUD máu, đói, khát | D-012, D-018, D-027, D-046 |
| GĐ2.2 | Phòng riêng: mỗi người một phòng trong server căn cứ; lưới ô, người chơi tự đặt và xoay đồ; phòng mặc định có 1 rương kho, 1 bàn chế tạo, 1 giường; giá treo bộ đồ; hòm nhận đồ (chỉ lấy ra, không giới hạn ô); thang máy bấm F hiện danh sách phòng được vào; bạn bè Roblox ở cùng căn cứ thấy phòng trong danh sách và vào chỉ nhìn, người khác thì chủ phòng mời từng người; chỉ vào được khi chủ phòng online cùng căn cứ; vào game lại thì hiện trong phòng riêng; rương chỉ mở trong phòng của chủ | D-012, D-018, D-059, D-070 |
| GĐ2.3 | Vòng căn cứ và trận cho một người: vào trận từ xe ở bãi xe; rút thì đồ nằm trên người, phải về phòng cất mới giữ; máu, đói, khát và trạng thái xấu giữ như lúc rút; chết thì về bãi xe đầy máu, đói, khát, xóa trạng thái xấu, mất đồ trừ dao và ô an toàn | D-010, D-012, D-033, D-043, D-069 |
| GĐ2.4 | Gói khởi đầu ở NPC nhiệm vụ khởi đầu: người mới có sẵn một lần nhận; công tắc bật khi chết, tắt khi nhận; đồ trong gói mang mác khóa; nhận gói mới thì thu lại mọi món khởi đầu cũ ở trên người, rương kho, ô an toàn. Bỏ cách tạm của GĐ0.4 (tự phát bộ mẫu lúc vào trận) | D-012, D-051 G1, D-066, D-082 |
| GĐ2.5 | Rời trận, rớt mạng, server sập, lỗi của game giữa trận đều tính là chết; không vào lại trận đang chạy. Thử 10 trận liên tiếp: đồ trước và sau mỗi trận khớp nhật ký giao dịch; thử rút dây mạng giữa trận | D-035, D-044, D-063, D-081 |
| GĐ2.6 | Bản vẽ UI theo bộ khung mẫu C, Tuán duyệt trước khi dựng: rương kho (túi đồ ba cột, cột 3 là rương), sắp xếp lưới phòng, hòm nhận đồ, thang máy (danh sách phòng), giá treo, giường, mời vào phòng, thùng rác, nhận gói khởi đầu, HUD ở căn cứ. Thêm một sơ đồ nhìn từ trên xuống của căn cứ khối xám để Tuán xem vị trí các khu | D-018, D-027 |
| GĐ2.7 | Khu tập bắn: chỉ trong khu này mới rút súng và bắn được, bắn vào bia, không tốn đạn; ra khỏi khu thì súng về lưng. Ngoài khu tập bắn, ở căn cứ không rút súng được | Tuán trả lời 22/12, câu 1 |

## Ba đợt
1. **Đợt 1:** hợp đồng GĐ2.0 vào main; căn cứ khối xám có đủ khu; túi đồ, di chuyển, ăn uống chạy ở căn cứ; máu, đói, khát giữ qua lần rút; gửi bản vẽ GĐ2.6 cho Tuán duyệt. Hết đợt Tuán chơi: vào game ở căn cứ, đi một vòng các khu, lên xe vào trận, rút về thấy đúng máu, đói, khát, mở túi đồ và ăn uống ở căn cứ.
2. **Đợt 2:** phòng riêng, lưới ô, rương kho, thang máy dựng theo bản vẽ đã duyệt; gói khởi đầu và mác khóa. Hết đợt Tuán chơi: lên phòng, cất đồ vào rương, soạn đồ, vào trận, chết, nhận lại gói khởi đầu.
3. **Đợt 3:** giường, giá treo, hòm nhận đồ, vào phòng bạn và mời vào phòng (hai người); khu tập bắn; các trường hợp rời trận tính là chết; 10 trận liên tiếp khớp nhật ký. Hết đợt Tuán chơi cả GĐ2 trên game Dev "Extraction Dev".

## Không làm trong GĐ2
- Bảng điều khiển ở bãi xe, chọn map và mức độ, tổ đội, tên căn cứ, mời bạn sang căn cứ khác (GĐ3).
- Chế tạo, chế rương mới, nâng cấp bàn và phòng, mua bán, NPC thương nhân có chức năng, NPC chữa trị, nhiệm vụ (GĐ4). Bàn chế tạo trong phòng chỉ là khối xám.
- Gói mở rộng lưới phòng, ô an toàn VIP (GĐ8). Phòng của team căn cứ (clan, để sau khi game hoàn chỉnh).
- Model đồ căn cứ và NPC (GĐ6); căn cứ thật do Tuán dựng (khi nào là việc của Tuán).
- Cách báo có đồ gửi về hòm nhận đồ (thiết kế để sau, D-018).
- Publish. Tuán tự publish game Dev.

## Cách duyệt trong GĐ2 (Tuán xác nhận 22/12, giống GĐ0 và GĐ1)
Tuán đã duyệt một lần cho cả GĐ2. Mỗi phiếu con vẫn viết vào `docs/demos/GD2.x-*.md` nhưng không dừng chờ duyệt. Dừng hỏi Tuán khi: bug P0 hoặc P1; phải làm khác phiếu này; hết mỗi đợt để Tuán chơi thử; tới việc của Tuán (merge, publish). Bản vẽ UI vẫn duyệt riêng theo luật thiết kế trước, làm sau.

## Cách làm Claude sẽ theo nếu Tuán không nói khác
- Số thiết kế chưa có (số ô rương mặc định, cỡ lưới phòng, chỗ chiếm của rương, bàn, giường, tốc độ hồi khi nằm giường, số người mỗi server căn cứ) là thông số tạm trong Config, giống câu trả lời 2 của GĐ1.
- Ở căn cứ: đói và khát đứng yên; máu không tự hồi, chỉ hồi bằng giường (và NPC chữa trị ở GĐ4.5); thể lực và trọng lượng như trong trận; ăn uống và đồ y tế dùng được như trong trận; trạng thái xấu tạm dừng (đã có từ GĐ1.4).
- Lên xe ở bãi xe là vào trận một mình trên map xám hiện có, cho tới khi có bảng điều khiển ở GĐ3.2.
- Chỉ NPC nhiệm vụ khởi đầu có chức năng (phát gói); các NPC khác là khối xám có tên, chức năng ở GĐ4.
- Gói khởi đầu tạm dùng bộ mẫu hiện có trong `Data/Kit.luau`, thêm mác khóa. Đồ thật của gói làm ở vòng thiết kế map.
- Hòm nhận đồ đặt cố định trong phòng, không chiếm ô lưới.
- Chủ phòng rời căn cứ thì người đang ở trong phòng đó được đưa về sảnh thang máy.
- Ở căn cứ không ai gây sát thương cho ai, kể cả trong khu tập bắn: đạn chỉ trúng bia.
- Thùng rác hiện thế nào (một ô trong màn túi đồ ở căn cứ, thay chỗ vùng vứt đồ của trận; có bước hỏi lại trước khi xóa hay không) là việc của bản vẽ GĐ2.6, Tuán duyệt ở đó. Món mác khóa cũng bỏ vào thùng rác được.
- Khu tập bắn: bắn không trừ đạn trong băng và trong túi, nên không có viên nào vẫn bắn được; bia là khối xám, trúng thì có dấu trúng như trong trận. Số sát thương hiện trên bia là việc của GĐ6.2.
- Giá treo: có đủ ô trang bị như trên người (hai súng, giáp thân, đội đầu, balo, túi đeo ngực); không có ô cận chiến và ô an toàn. Bấm "Mặc" là đổi chỗ từng ô giữa người và giá.
- Lời mời vào phòng chỉ có hiệu lực trong lần chủ phòng đang ở căn cứ đó; chủ phòng rời căn cứ thì hết.
- PR của các luồng đặt base thẳng vào `main` và merge theo từng đợt, không xếp chồng nhiều tầng như GĐ1.

## Cách xem (Tuán tự làm, cuối mỗi đợt)
1. Trên máy TJOL, trong thư mục repo: `git checkout main`, `git pull`, dừng Rojo, `wally install`, chạy lại hai `rojo serve` (34873 căn cứ, 34872 trận).
2. Mở place căn cứ trong Studio, Play. Mỗi đợt có danh sách bước riêng trong tin nhắn cuối đợt.
3. Đợt 3: vào game Dev "Extraction Dev" bằng Roblox, chơi cả vòng căn cứ, phòng, trận, về căn cứ; một lần với hai người để thử vào phòng bạn.

## Giả thuyết cần thử
- Vòng đi sau trận (bãi xe, khu thương nhân, thang máy, về bãi xe) có ngắn và dễ nhớ không, hay người chơi phải tìm đường.
- Phải lên phòng mới cất được đồ có làm việc soạn đồ giữa các trận chậm quá không.
- Người mới có hiểu phải tới NPC khởi đầu để nhận gói không, khi chưa có chuỗi nhiệm vụ đầu.

## Tiêu chí đạt
- [x] Mở game là vào căn cứ; người mới hiện cạnh NPC khởi đầu, nhận được gói một lần
- [x] Lên phòng bằng thang máy, cất và lấy đồ ở rương kho, rương đầy thì không cất thêm được
- [x] Ở căn cứ: bỏ món vào thùng rác thì món mất hẳn; chỉ rút súng và bắn được trong khu tập bắn, bắn không tốn đạn
- [x] Rút về bãi xe giữ đồ trên người, máu, đói, khát và trạng thái xấu; chết về đầy, mất đồ trừ dao và ô an toàn
- [x] Nhận gói mới thì món khởi đầu cũ ở mọi chỗ bị thu lại
- [ ] 10 trận liên tiếp: đồ trước và sau mỗi trận khớp nhật ký giao dịch; rút dây mạng giữa trận tính là chết
- [x] Test Lune xanh cho rương kho, lưới phòng, gói khởi đầu, thu lại đồ khởi đầu, giữ máu, đói, khát
- [x] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ tiếng Việt viết cứng
- [ ] Output Studio không có dòng đỏ, CI xanh

## Kết quả (23/12/2026)
- Tuán duyệt cả GĐ2 ngày 22/12 và giao ngày 23/12 cho Claude tự quyết phần còn lại; các điểm Claude tự quyết nằm trong danh sách chờ Tuán xem lại (`/mnt/project-files/trien-khai/GD2/GD2-can-quyet-dinh.md`).
- Thêm trong GĐ2 sau buổi Tuán chơi thử 22/12: GĐ2.8 HUD chừa hai bên màn, GĐ2.9 điều khiển cảm ứng (D-097), GĐ2.10 nút hủy và bản đồ toàn màn (D-098); sảnh căn cứ và phòng tìm nhau qua tag để thay từng phần (`docs/base-map.md`).
- Đã merge vào main: PR 89 đến 98, 100, 102 đến 116.
- Đã chạy trong Studio với kho thật của game Dev (23/12, `docs/demos/bang-chung/GD2.5/chay-thu-studio-2026-12-23.md`): rút giữ đồ, đóng máy khách giữa trận và server dừng giữa trận đều tính là chết, căn cứ giữ máu, đói, khát, bảng xe, vào lại vào phòng riêng. 10 trận đối chiếu nhật ký giao dịch có test Lune (`tests/RaidSoak.spec.luau`); 8 icon cảm ứng đã tải lên (PR 129); game Dev đã publish riêng tư.
- Còn mở: Tuán tự thử 10 trận trên game Dev, vòng đủ qua dịch chuyển giữa hai place, hai người ở khu tập bắn (máy thiếu RAM); hai lỗi P3 (dòng log giao dịch move để trống chi tiết; chuột bị giữ giữa màn sau khi bấm Vào trận ở máy khách Studio); đặt ngôn ngữ nguồn English trên Creator Dashboard (Tuán).

## Câu hỏi cho Tuán
Tuán đã trả lời cả năm câu ngày 22/12 (12:57): "1 B tập bắn ko tốn đạn, 2 A, 3 A, 4 A, 5 B". Dưới đây giữ lại câu hỏi để đối chiếu; câu trả lời ghi ở cuối mỗi câu.

0. **Chia luồng.** Đã chọn ngày 22/12: A. Các lựa chọn từng có: A ba luồng (luồng này điều phối, giữ hợp đồng, vẽ UI, kiểm PR; "GĐ2 căn cứ và vòng trận" làm GĐ2.1, 2.3, 2.5; "GĐ2 phòng riêng và rương kho" làm GĐ2.2, 2.4), B hai luồng (luồng này vừa điều phối, vẽ UI vừa làm GĐ2.2, 2.4), C một luồng làm lần lượt.
1. **Súng ở căn cứ.** Vừa rút về bãi xe, tay đang cầm súng. A: ở căn cứ không rút súng ra được, súng nằm trên lưng; khu tập bắn chỉ dựng khối xám, chức năng làm sau. B: chỉ rút và bắn trong khu tập bắn, bắn vào bia, có tốn đạn. Claude nghiêng về A, vì thiết kế chưa có luật cho khu tập bắn và GĐ2 tập trung vào vòng cất đồ. **Tuán chọn B, sửa: tập bắn không tốn đạn.**
2. **Vứt đồ ở căn cứ.** Balo đầy đồ khởi đầu mác khóa (không bán, không tháo được), muốn bỏ bớt. A: ở căn cứ không vứt được, chỉ cất rương. B: vứt ở căn cứ là hủy hẳn món đó, có hỏi lại trước khi hủy, không ai nhặt được. C: vứt thành rương đồ rơi như trong trận, người khác nhặt được. Claude nghiêng về B: C thành đường trao đổi ngoài bàn ở quán rượu, né phí 5% và cờ chặn của Roblox (D-015, D-065); A làm đồ mác khóa kẹt mãi trong rương. **Tuán chọn A, rồi bổ sung (13:14): vẫn có thùng rác để vứt vào, đồ vứt vào bị xóa luôn.**
3. **Giá treo bộ đồ.** Bạn có một bộ để đi map khó: súng, giáp, mũ, balo, túi đeo ngực. A: giá giữ đồ thật, có đủ ô trang bị; bấm "Mặc" thì đổi cả bộ đang mặc với bộ trên giá, đồ trong balo đi theo balo. B: giá chỉ nhớ danh sách món; bấm "Mặc" thì game tìm đúng các món đó trong các rương của phòng rồi mặc vào. Claude nghiêng về A: không có trường hợp thiếu món, một món không nằm ở hai chỗ. Phòng mặc định của GĐ2 đặt sẵn 1 giá để thử; giá có phải chế hay không thì quyết ở GĐ4. **Tuán chọn A: giá giữ đồ thật.**
4. **Ai thấy phòng của mình ở thang máy.** Bạn bè Roblox của bạn đang ở cùng căn cứ bấm F ở thang máy. A: thấy phòng bạn trong danh sách ngay, vào chỉ nhìn; người không phải bạn bè thì chủ phòng mời từng người. B: chỉ người được chủ phòng mời mới thấy, bạn bè cũng phải mời. C: chỉ bạn bè Roblox, không có mời. Claude nghiêng về A, vì D-012 ghi danh sách gồm "phòng của bạn" và mục 8 tách bạn bè với khách được mời. **Tuán chọn A.**
5. **Vào game lại thì hiện ở đâu.** Hôm qua bạn thoát game khi đang ở căn cứ. A: ở bãi xe, như sau mỗi trận. B: trong phòng riêng. Claude nghiêng về B: phòng là nhà và là chỗ cất đồ, vào game thường để soạn đồ. Người mới vẫn hiện cạnh NPC khởi đầu (D-018). **Tuán chọn B: trong phòng riêng.**

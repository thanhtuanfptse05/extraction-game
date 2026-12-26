# Kế hoạch triển khai cả game

> Kế hoạch gốc viết ngày 19/12/2026, Tuán duyệt chạy từ GĐ0. Tệp này lấy từ bản đó ngày 26/12/2026 và đã sửa theo các quyết định mới hơn (bỏ ban đêm, map làm trước GĐ5, model làm trong GĐ4). Hôm nay đang ở đâu và làm gì tiếp: `docs/TIEN-DO.md`.

## 1. Mục tiêu và phạm vi

Kế hoạch này dựng cả game theo [Bản thiết kế hợp nhất](design/thiet-ke-hop-nhat.md) (D-001 đến D-138), đi thẳng từ code đang có tới bản ra mắt, không còn chặng prototype (D-031). Game chia thành 10 giai đoạn, từ GĐ0 đến GĐ9; mỗi giai đoạn kết thúc bằng một bản chơi được để Tuán thử.

Trong phạm vi: mọi luật của 14 mục thiết kế, trên PC và điện thoại, tiếng Anh và tiếng Việt viết tay, PvE trước rồi PvP, phần kiếm tiền, test kín rồi mở công khai.

Ngoài phạm vi, vì thiết kế đã để sau: clan, trùm, nhảy, tổ đội 3 người, tay cầm, chi tiết danh hiệu và bộ sưu tập, các trường hợp có đồ cấp 7.

Kế hoạch này chưa quyết một điều gì về thiết kế. Chỗ thiết kế chưa có số thì đặt thông số tạm trong Config và ghi rõ là tạm (D-053); chỗ thiết kế chưa có luật thì dừng hỏi Tuán.

## 2. Nguyên tắc triển khai

Các luật Tuán đã đặt trong `CLAUDE.md` của repo giữ nguyên; kế hoạch này chỉ nói cách áp chúng cho một game lớn hơn chặng A.

- **Hai cổng duyệt.** Mỗi việc có phiếu demo trước khi làm và bằng chứng demo trước khi merge. Tuán merge và publish.
- **Thiết kế trước, làm sau.** Mọi màn UI có bản vẽ được duyệt trước khi dựng; mọi model theo quy trình model theo nhóm.
- **Không tự đặt luật thiết kế.** Số chưa có thì là thông số tạm trong Config; luật chưa có thì hỏi.
- **Bug.** P0 sửa trong ngày, P1 sửa trước việc mới; còn P0 hoặc P1 thì không sang giai đoạn mới; hơn 5 P2 thì buổi sau chỉ sửa bug.
- **Đa ngôn ngữ từ dòng đầu.** Mọi chữ qua khóa chuỗi, UI co giãn, không vẽ chữ vào ảnh.
- **Server không tin client.** Mọi Remote kiểm kiểu, tần suất, quyền, khoảng cách, trạng thái. Việc đụng tới đồ và tiền chỉ chạy ở server.
- **Logic thuần tách khỏi engine** để test bằng Lune: túi đồ, giáp và đạn, giá, kinh nghiệm, điều kiện vào trận.
- **Game Dev riêng.** Mọi thứ thử trên game Dev (DataStore tên khác) trước khi lên game chính.

Ba điều kế hoạch này thêm, vì game giờ có lưu dữ liệu thật và có tiền:

1. **Mọi thao tác với đồ và tiền đi qua một lớp giao dịch duy nhất ở server.** Chuyển đồ, mua, bán, chế, trao đổi đều là một giao dịch: hoặc xong hết, hoặc không đổi gì. Đây là chỗ chặn lỗi mất đồ và nhân đôi đồ (P0).
2. **Mẫu dữ liệu người chơi có số phiên bản và bước nâng cấp** từ ngày đầu, vì thiết kế không bao giờ xóa kho đồ và cấp độ (D-029).
3. **UI dựng cho cảm ứng ngay từ đầu.** Mỗi màn mới phải bấm được bằng ngón tay và không có thao tác chỉ làm được bằng chuột phải hay rê chuột (D-027), để giai đoạn điện thoại không phải dựng lại UI.

## 3. Các giai đoạn và thứ tự

**Tiến độ:** xem `docs/TIEN-DO.md`.

Mười giai đoạn chạy nối tiếp, PvE xong hẳn rồi mới tới PvP (D-002). Thứ tự xếp theo phụ thuộc: thứ gì nhiều hệ thống khác dựa vào thì làm trước. Mã cũ G2.1 (nền lưu dữ liệu) thuộc lộ trình cũ; từ đây dùng mã GĐ.

| Mã | Giai đoạn | Mục thiết kế | Xong thì chơi được gì | Cần có trước |
| --- | --- | --- | --- | --- |
| GĐ0 | Dọn nền | Nền chung | Như chặng A, nhưng chạy trên nền mới: hai place, lưu thật, lớp giao dịch đồ | Game Dev trên Roblox |
| GĐ1 | Vật phẩm và chiến đấu đầy đủ | 1, 3, 5, 11 | Một trận trên map xám với giáp, cấp đạn, trạng thái xấu, đồ y tế, đủ ô trang bị, rương đồ rơi | GĐ0; bản vẽ UI túi đồ |
| GĐ2 | Căn cứ, phòng riêng, kho | 7 | Vào game ở căn cứ, lên phòng, cất đồ vào rương, soạn đồ, vào trận một mình, rút hoặc chết rồi về bãi xe | GĐ1; bản vẽ UI căn cứ; khối xám căn cứ |
| GĐ3 | Tổ chức trận PvE | 6, 8, 9 | Hai người lập tổ đội, chọn map và mức độ, sẵn sàng, vào trận riêng, gục và cứu, xem đồng đội | GĐ2 |
| GĐ4 | Hệ item thật, kinh tế và tiến trình | 10, 11 | Có đủ item của bản ra mắt với model và hoạt ảnh thật; bán đồ, mua đồ, nhận và trả nhiệm vụ, lên cấp, chế tạo, sửa, tháo, chữa trị, trao đổi ở quán rượu | GĐ3 |
| GĐ5 | Kẻ địch đầy đủ và map đầu tiên | 2, 4 | Map thật với lính, quái, trại, khu nhiệm vụ, nội dung thật thay dữ liệu mẫu | GĐ4; vòng thiết kế map đầu tiên (D-042); model |
| GĐ6 | Điện thoại, HUD đầy đủ, âm thanh, cài đặt | 13, 14 | Chơi trọn vòng PvE trên điện thoại; bản đồ lớn, số sát thương, dấu chỉ hướng, phím đánh dấu, âm thanh | GĐ5 |
| GĐ7 | PvP | 8, 12 | Xếp hàng, nhiều tổ đội chung trận, đồng hồ, điểm rút riêng, lục xác người chơi, tách PC và điện thoại | GĐ6 |
| GĐ8 | Kiếm tiền | 14 | Skin và kho súng, mở rộng phòng, ô an toàn VIP, tiền trong game, vé mùa, rương ngẫu nhiên, đồ tăng tốc, NPC sự kiện | GĐ7 |
| GĐ9 | Test kín và ra mắt | 14 | Bản công khai | GĐ8; không còn P0, P1 |

Ba việc chạy song song với các giai đoạn trên, không chặn code cho tới khi code cần tới chúng:

- **Vòng thiết kế map đầu tiên** (D-042): phần map đã xong (Hồ Marlow). Còn kiểu lính và quái, nhiệm vụ gắn với map, trần và sàn: GĐ5 cần. GĐ1 đến GĐ4 dùng dữ liệu mẫu ghi rõ là tạm.
- **Bản vẽ UI** theo bộ khung mẫu C: mỗi giai đoạn cần bản vẽ các màn của nó được duyệt trước khi dựng.
- **Model** theo quy trình model theo nhóm: súng, giáp theo cấp, balo, mũ, vật chứa, đồ trong căn cứ, lính, quái. Model của item làm trong GĐ4; model lính, quái vào ở GĐ5.

Kế hoạch này không ghi ngày. Tốc độ thật phụ thuộc vào ba thứ Claude không quyết: Tuán duyệt bản vẽ, Tuán chơi thử cuối mỗi đợt, và vòng thiết kế map. Mỗi giai đoạn chia thành các đợt; một đợt là vài PR và kết thúc bằng một lần Tuán chơi thử.

## 4. Chi tiết từng giai đoạn

Mỗi dòng đánh mã là một phiếu demo (một PR hoặc vài PR nhỏ). Phiếu viết chi tiết khi tới lượt; danh sách dưới đây là phạm vi của từng phiếu.

### GĐ0. Dọn nền (2 đợt)

GĐ0 đổi nền kỹ thuật để các giai đoạn sau không phải làm lại; người chơi gần như không thấy gì mới.

- GĐ0.1 Đóng việc cũ: merge hoặc đóng PR 14, 15, 16; cập nhật `docs/TASKS.md`; thử lưu thật trên game Dev.
- GĐ0.2 Hợp đồng vật phẩm bản 3: cấp, bậc, độ bền và độ bền tối đa, mác khóa, xếp chồng, nhóm đồ, loại đạn, ô trang bị (gồm ô túi đeo ngực), ô dùng nhanh là ngăn chứa đồ. Mỗi món trong kho là một bản ghi có mã riêng để lần được khi mất hay nhân đôi.
- GĐ0.3 Lớp giao dịch đồ và tiền ở server: mọi thay đổi túi đồ, rương, tiền đi qua một chỗ, có nhật ký, test bằng Lune.
- GĐ0.4 Mẫu dữ liệu người chơi bản 2: đồ trên người, ô an toàn, rương kho, phòng, tiền, nhiệm vụ, kinh nghiệm, cờ đang trong trận; có bước nâng cấp từ bản 1.
- GĐ0.5 Tách hai place trong một game: place căn cứ (server chung) và place trận (server riêng cho từng trận), chuyển người chơi qua lại kèm dữ liệu, khóa phiên khi chuyển.
- GĐ0.6 Bộ khung UI mẫu C thành `Theme` và các mảnh dùng chung (bảng, nút, ô đồ, thanh), dựng cho cả chuột và cảm ứng.

Điều kiện xong: chặng A chạy lại được trên nền mới; lưu thật qua hai lần Play; test Lune xanh cho lớp giao dịch (không mất, không nhân đôi khi lỗi giữa chừng).

### GĐ1. Vật phẩm và chiến đấu đầy đủ (4 đợt)

- GĐ1.1 Túi đồ đầy đủ: đủ ô trang bị (hai súng, cận chiến, giáp thân, ô đội đầu, balo, túi đeo ngực), ô an toàn 2 ô, tách chồng, chuyển nhanh, chọn giữa nhiều vật lục, rương đồ rơi (D-009, D-012, D-020, D-026, D-030). Túi đeo ngực và ô dùng nhanh: mỗi ô dùng nhanh là một ngăn chứa đồ thật, thay cho 4 ô phím tắt hiện có; không đeo túi vẫn có vài ô cố định; túi thêm ngăn nhưng không cộng sức mang, đồ trong ngăn tính vào trọng lượng; chỉ tháo hoặc đổi túi khi đồ ở ngăn thừa có chỗ chuyển; túi không hiện trên nhân vật; chết thì mất cả túi và đồ trong các ngăn. Số ô cố định và số ngăn của từng túi là thông số tạm (D-084 đến D-087).
- GĐ1.2 Giáp và đạn: 7 cấp, ba trường hợp đạn gặp giáp, hai vùng trúng, mòn giáp, đồ sửa giáp, dấu trúng báo xuyên hay bị chặn, đổi cấp đạn (D-019, D-020).
- GĐ1.3 Sáu nhóm súng dạng khung: loại đạn riêng, giảm sát thương theo cự ly, độ ồn, thời gian cầm súng lên, đổi chế độ bắn, đặc tính; mỗi nhóm một khẩu mẫu (D-022).
- GĐ1.4 Trạng thái xấu và đồ y tế: chảy máu, gãy xương, ba mức chấn thương, món chữa riêng và món chữa hết (D-021, D-033).
- GĐ1.5 Phần còn lại: thời gian chờ của lăn né (D-032), vật nấp, đèn pin cầm tay và mũ có đèn với độ bền (D-014, D-083), đồ hiện trên nhân vật bằng khối xám (D-026).

Điều kiện xong: một trận trên map xám dùng đủ các luật trên; test Lune cho bảng đạn gặp giáp, sửa giáp, trạng thái xấu, tháo và đổi túi đeo ngực.

### GĐ2. Căn cứ, phòng riêng, kho (3 đợt)

- GĐ2.1 Căn cứ khối xám: các khu theo bố cục đã duyệt (D-018), bãi xe, thang máy; mở game là vào căn cứ (D-027).
- GĐ2.2 Phòng riêng: lưới ô, rương kho, giường, giá treo bộ đồ, hòm nhận đồ, quyền vào phòng bạn (D-012, D-018).
- GĐ2.3 Vòng căn cứ và trận cho một người: vào trận từ bãi xe, rút thì đồ nằm trên người, chết thì mất đồ theo luật, về bãi xe đúng trạng thái máu, đói, khát (D-010, D-012, D-043, D-069).
- GĐ2.4 Gói khởi đầu và mác khóa: công tắc quyền nhận, thu lại bộ cũ (D-012, D-066, D-082).
- GĐ2.5 Rời trận, rớt mạng, server sập đều tính là chết (D-035, D-044, D-063, D-081).

Điều kiện xong: chơi 10 trận liên tiếp, đồ trước và sau mỗi trận khớp với nhật ký giao dịch; thử rút dây mạng giữa trận.

### GĐ3. Tổ chức trận PvE (3 đợt)

- GĐ3.1 Tổ đội 2 người: mời từ bạn bè và người cùng căn cứ, trưởng tổ đội, tên căn cứ, chuyển bạn sang căn cứ của người mời (D-013).
- GĐ3.2 Bảng điều khiển ở bãi xe: chọn map, mức độ, chế độ; bước sẵn sàng; trận riêng cho tổ đội (D-013).
- GĐ3.3 Điều kiện vào trận: cấp trên và dưới, sàn và trần giá trị trang bị (tính cả túi đeo ngực, D-087), xét cả ô an toàn; một người không đủ thì cả tổ đội không vào (D-014, D-020, D-048, D-067).
- GĐ3.4 Gục và cứu, xem góc nhìn đồng đội, không bắn trúng đồng đội, dấu gục và vị trí đồng đội (D-023, D-025).

Điều kiện xong: hai người thật chơi trọn một trận từ căn cứ tới căn cứ; đây là vòng chơi thử đầu tiên với người ngoài.

### GĐ4. Hệ item thật, kinh tế và tiến trình

Xong GĐ4 thì game có đủ item của bản ra mắt, có model, icon và hoạt ảnh thật, mua, bán và chế được. Phạm vi này Tuán xác nhận ngày 24/12/2026.

**Phần thiết kế, làm và duyệt hết trước khi code:**

1. Đồ loot: đồ giá trị, vật liệu, bản vẽ, sách kinh nghiệm, đồ nhiệm vụ.
2. Đồ tiêu hao: đồ y tế, đồ ăn, nước.
3. Đồ trang bị: giáp, mũ, balo, túi đeo ngực, đèn, đồ sửa giáp.
4. Súng, đạn và phụ kiện súng.
5. Sau cả bốn nhóm: thương nhân, bàn chế và công thức, giá, nhiệm vụ, kinh nghiệm và cây kỹ năng, khu y tế, quán rượu.

Mỗi nhóm item gồm danh mục, chỉ số, cách dùng, thao tác và hoạt ảnh. Claude đề xuất, Tuán giữ, bỏ hoặc sửa từng dòng. Nhóm nào duyệt xong thì làm luôn model và icon. Hoạt ảnh duyệt hai lần: video bản Blender, rồi bản chạy trong Roblox.

Hai luật Tuán chọn cho phần này: kinh tế khắt khe, chết là lùi mạnh và phải đi vài trận đồ rẻ mới gỡ lại; mỗi kiểu lính mang một nhóm súng, xác rơi súng theo tỷ lệ.

**Phần dựng, sau khi thiết kế đã duyệt:**

- GĐ4.0 Đưa danh mục item đã duyệt vào game thay đồ mẫu, và bảng thử chỉ có ở game Dev để tài khoản được phép lấy món bất kỳ và tiền.
- GĐ4.1 Tiền và sáu thương nhân: giá cố định, bán gấp đôi giá mua lại, chỉ NPC linh tinh mua đồ, giá giảm theo độ mòn, ba mức quan hệ, hàng khóa (D-015, D-047, D-075).
- GĐ4.2 Khung nhiệm vụ: khai báo nhiệm vụ bằng dữ liệu, bảng theo dõi, năm loại thưởng, đồ nhiệm vụ, chuỗi nhiệm vụ đầu dạy cơ chế (D-016, D-074).
- GĐ4.3 Kinh nghiệm, cấp độ, điểm kỹ năng và cây kỹ năng đủ nội dung, sách kinh nghiệm, màn tổng kết theo từng nguồn (D-017).
- GĐ4.4 Bàn và chế tạo: bảy loại bàn theo thiết kế chi tiết từng bàn, công thức, bản vẽ, sửa đồ, tách đồ, chế túi đeo ngực ở bàn trang bị (D-087), kiểm luật giá chống vòng tiền vô hạn bằng test (D-018, D-041, D-055).
- GĐ4.5 Khu y tế: NPC chữa trị, giường hồi máu (D-018, D-021).
- GĐ4.6 Giao dịch ở quán rượu: bàn trao đổi, xác nhận hai bên, phí 5%, cờ cho phép của Roblox (D-015, D-062, D-065, D-070). Cờ này chỉ khóa bàn trao đổi, kể cả nhận quà; thả và nhặt đồ trong trận không kiểm tra cờ (D-072).

Điều kiện xong: mọi món đã duyệt có trong game, có model, icon, hoạt ảnh dùng và ít nhất một nguồn; bán đồ loot ra tiền rồi mua, chế được bằng tiền đó; một người mới đi hết chuỗi nhiệm vụ đầu mà không cần ai chỉ; soát kinh tế bằng bảng tính trước khi sang GĐ5.

### GĐ5. Kẻ địch đầy đủ và map đầu tiên (4 đợt)

- GĐ5.1 Khung kẻ địch đầy đủ: dấu nghi ngờ và phát hiện, lính giữ vị trí và gọi đồng bọn, mất dấu quay về, giáp và đạn của lính, cấp xuyên và lớp vỏ của quái, trạng thái xấu, thanh máu sau khi trúng (D-008, D-019, D-021, D-025).
- GĐ5.2 (bỏ) Ban đêm: Tuán bỏ hẳn ngày 25/12/2026, trời luôn sáng (D-117). Code ngày đêm và đèn của GĐ1.5 còn trong repo, gỡ khi làm GĐ4 hoặc GĐ5.
- GĐ5.3 Khung map: điểm vào ngẫu nhiên, trại lớn cố định, trại nhỏ ngẫu nhiên, khu nhiệm vụ, điểm rút, rìa map, bảng tỉ lệ đồ theo vật chứa (D-006, D-009). Địa hình và cách đặt vật cản phải lo phần che khuất tầm nhìn, vì người chơi không còn vùng nhìn giới hạn (Tuán quyết ngày 22/12).
- GĐ5.4 Map đầu tiên: map Hồ Marlow đã làm sớm và làm lại xong ngày 26/12/2026 (PR 175, đã vào `main`). Còn lại cho GĐ5: thiết kế từng kiểu lính, quái và hành vi của chúng, nhiệm vụ gắn với map, trần và sàn thật.

Điều kiện xong: vòng chơi thử với 3 đến 5 người trên map thật; đo thời gian trung bình một trận (D-008 cần số này).

### GĐ6. Điện thoại, HUD đầy đủ, âm thanh, cài đặt (3 đợt)

- GĐ6.1 Điều khiển cảm ứng cho mọi thao tác, kéo nút thay đạn để chọn cấp đạn, hỗ trợ ngắm nhẹ (D-027).
- GĐ6.2 HUD còn lại: số sát thương, dấu chỉ hướng đạn và tiếng súng, bản đồ lớn, chấm đỏ cho kẻ địch thấy trên màn hình, phím đánh dấu (D-025, D-026).
- GĐ6.3 Âm thanh: tiếng súng theo khoảng cách, tiếng riêng của quái, tiếng môi trường, nhạc căn cứ (D-026, D-061).
- GĐ6.4 Màn cài đặt: độ nhạy, bốn loại âm lượng, đổi phím, ngôn ngữ, bật tắt số sát thương và dấu chỉ hướng (D-027, D-061).

Điều kiện xong: chơi trọn vòng PvE trên một điện thoại tầm trung, tốc độ khung hình chấp nhận được; chuyển sang tiếng Anh và một ngôn ngữ khác không tràn chữ.

### GĐ7. PvP (3 đợt)

- GĐ7.1 Hàng chờ theo map, mức độ, chế độ; tách PC và điện thoại; mở trận khi đủ hoặc hết thời gian chờ; xét lại điều kiện lúc vào trận (D-023, D-060, D-073).
- GĐ7.2 Trận nhiều tổ đội: tổ hợp điểm vào và điểm rút riêng, đồng hồ, ẩn tên tổ đội khác, tiếng bước chân khi chạy (D-023, D-024, D-025, D-026).
- GĐ7.3 Xác người chơi và luật lục, kinh nghiệm hạ người chơi, nhiệm vụ PvP dạng khung (D-023, D-045, D-052, D-056).
- GĐ7.4 Nhật ký mất đồ mỗi trận và công cụ trả đồ khi kẻ gian lận bị khóa (D-029, D-064).

Điều kiện xong: một trận PvP có ít nhất 3 tổ đội người thật; kiểm tra bảo mật mọi Remote của trận.

### GĐ8. Kiếm tiền (4 đợt)

- GĐ8.1 Skin và kho súng (D-045, D-068, D-080).
- GĐ8.2 Mở rộng lưới phòng, ô an toàn VIP mua và thuê, vũ khí cận chiến mua thêm, tiền trong game (D-028, D-036, D-076, D-077).
- GĐ8.3 Đồ tăng tốc, vé mùa, NPC sự kiện (D-050, D-078, D-079).
- GĐ8.4 Rương ngẫu nhiên: hiện mọi món và tỉ lệ trước khi mua, ẩn với người bị Roblox chặn; soát lại rủi ro D-071 theo quy định Roblox lúc đó (D-028, D-065, D-071).

Điều kiện xong: mọi lần mua thử trên game Dev được ghi nhận đúng một lần, kể cả khi rớt mạng giữa lúc mua.

### GĐ9. Test kín và ra mắt (2 đợt)

- GĐ9.1 Test kín với bạn bè trên game Dev: soát kỹ kinh tế, vì không bao giờ xóa kho đồ nên lỗi giá sẽ ở lại mãi (D-029).
- GĐ9.2 Chuẩn bị game chính: kho dữ liệu chính, trang game, nhãn độ tuổi, bảng dịch, theo dõi lỗi và số liệu.
- GĐ9.3 Mở công khai; Tuán bấm publish.

## 5. Model, UI và phần việc của Codex

Model và bản vẽ UI chạy song song với code và chỉ chặn code ở đúng giai đoạn cần tới chúng. Trước lúc đó game dùng khối xám (ngoại lệ đã có trong luật thiết kế trước, làm sau).

| Giai đoạn | Bản vẽ UI cần duyệt trước | Model cần có |
| --- | --- | --- |
| GĐ0 | Bộ khung UI mẫu C với tổ hợp màu Tuán chọn | Không |
| GĐ1 | Màn balo vẽ lại: có ô túi đeo ngực, các ngăn dùng nhanh và phím của từng ngăn (D-087); lục đồ, HUD trạng thái xấu, đổi cấp đạn | Khối xám |
| GĐ2 | Rương kho, lưới phòng, hòm nhận đồ, thang máy | Khối xám căn cứ và phòng |
| GĐ3 | Bảng điều khiển, tổ đội, mời, gục và cứu, xem đồng đội | Không |
| GĐ4 | Cửa hàng, nhiệm vụ, cây kỹ năng, chế tạo, bàn trao đổi, màn tổng kết, bảng thử của game Dev, menu chỉnh súng | Mọi item: súng, phụ kiện, giáp, mũ, balo, đồ tiêu hao, đồ ném, đồ sưu tầm bậc 7 |
| GĐ5 | Dấu trên đầu kẻ địch, thanh máu địch | Lính, quái |
| GĐ6 | Nút cảm ứng, bản đồ lớn, cài đặt | Đồ căn cứ, NPC |
| GĐ7 | Hàng chờ, đồng hồ PvP | Không |
| GĐ8 | Cửa hàng Robux, kho súng, vé mùa, rương ngẫu nhiên | Skin |

Phân vai giữ như `CLAUDE.md`: Codex chỉ dựng hình khối theo brief; kích thước, điểm cầm, điểm gắn và việc đưa vào game là của Claude. Mỗi nhóm đồ có khung phong cách riêng ở `docs/design/model/khung-<nhóm>.md`. Dữ liệu trong `src/Shared/Data` do Claude viết ở dạng mẫu tới hết GĐ4; riêng danh mục item là dữ liệu thật ngay trong GĐ4; dữ liệu map và địch vào ở GĐ5 theo vòng thiết kế map.

**Phong cách (Tuán chốt 24 đến 25/12/2026), mỗi loại một kiểu, không trộn:**

| Loại | Phong cách | Nằm ở |
| --- | --- | --- |
| Môi trường của map | Bộ `faceted-clay-daylight` 0.2.0: khối đẽo mặt phẳng, đất sét lì, không viền | `style/` |
| Icon mọi món | Kiểu B: hoạt hình, viền đậm (D-110) | `docs/design/model/khung-icon.md` |
| Giáp, mũ, balo, ống tiêm, đồ bậc 7 | Màu phẳng, viền đậm (D-111, D-119) | `docs/design/model/khung-*.md` |
| Súng, đồ ném, cận chiến | Khối vát cạnh sắc, không viền (D-125, D-129) | `khung-sung.md`, `khung-do-nem.md` |
| Màu 7 cấp | Trắng, lục, lam, tím, vàng, đỏ, cầu vồng (D-120) | `Tokens.tier`, `Tokens.tierRainbow` |

Phần âm thanh chốt trước mục âm thanh của GĐ6. Kho `roblox-kb` chỉ giữ cách làm và mẫu trống; mượn từ dự án khác phải qua PR có duyệt và ghi nguồn.

## 6. Kiểm thử, chơi thử và điều kiện sang giai đoạn

Một giai đoạn chỉ đóng khi đủ bốn điều: mọi phiếu của nó đã merge, không còn P0 hay P1, điều kiện xong ghi ở mục 4 đã đạt, và Tuán đã chơi bản đó.

- **Test tự động (Lune, chạy trên CI):** mọi logic thuần. Bắt buộc có test cho lớp giao dịch đồ, đạn gặp giáp, điều kiện vào trận, giá và luật chống vòng tiền, nâng cấp mẫu dữ liệu.
- **Chạy trong Studio:** mỗi phiếu có phần nhìn thấy được thì một lần Play và một ảnh. Thử sâu chỉ dành cho việc lưu, mất đồ và trước khi phát hành, theo góp ý của Tuán ngày 16/12.
- **Chơi thử với người khác:** từ GĐ3, mỗi giai đoạn ít nhất một vòng 1 đến 5 người, ghi vào `docs/playtests/`, và làm ít nhất một việc từ kết quả. Mỗi phiếu có mục giả thuyết cần thử.
- **Soát kinh tế:** cuối GĐ4, GĐ5 và trong GĐ9, bằng bảng tính giá mua, giá bán, công thức và tỉ lệ ra đồ.
- **Soát bảo mật Remote:** cuối GĐ4 và cuối GĐ7.
- **Thử trên điện thoại:** bắt buộc từ GĐ6; trước đó mỗi giai đoạn mở thử một lần để bắt lỗi UI sớm.

## 7. Rủi ro và cách giảm

| Rủi ro | Hậu quả | Cách giảm |
| --- | --- | --- |
| Mất hoặc nhân đôi đồ khi chuyển giữa căn cứ và trận | P0, mất lòng tin của người chơi | Lớp giao dịch duy nhất, khóa phiên, cờ đang trong trận, nhật ký đồ; làm ở GĐ0 trước mọi tính năng |
| Kinh tế sai mà không được xóa dữ liệu (D-029) | Lỗi giá ở lại mãi | Test luật giá tự động, soát bằng bảng tính, test kín chỉ trên game Dev (kho riêng) |
| Vòng thiết kế map chậm | GĐ5 bị chặn | GĐ1 đến GĐ4 không phụ thuộc map; bắt đầu vòng thiết kế map sớm |
| Ánh sáng và bóng đổ nặng trên điện thoại | Không đạt yêu cầu chơi tốt trên điện thoại (D-027) | Đo tốc độ khung hình trên điện thoại ngay ở GĐ1, không đợi GĐ6 |
| Quy định Roblox đổi (rương ngẫu nhiên, trao đổi món trả tiền, nhãn độ tuổi) | Phải sửa phần kiếm tiền | Tra lại quy định ngay trước GĐ8 và trước GĐ9 |
| Giới hạn dung lượng DataStore với nhiều rương kho | Không lưu được kho lớn | Tính dung lượng mẫu dữ liệu ở GĐ0.4, đặt trần kỹ thuật nếu cần và báo Tuán |
| Tính năng nhiều người khó thử một mình | Lỗi tổ đội và PvP lọt | Thử bằng nhiều client trong Studio, rồi người thật từ GĐ3 |
| Phạm vi lớn, một người duyệt | Kéo dài, dễ dở dang | Mỗi giai đoạn kết thúc bằng bản chơi được; không mở giai đoạn mới khi còn P0, P1 |

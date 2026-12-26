# Bản yêu cầu: hoạt ảnh súng

> **Bản chép ngày 26/12/2026** từ tài liệu gốc https://claude.ai/artifact/8rpUwPZV1gTT5vN6qiVd5t (chỉ mở được bằng tài khoản của Tuán). Đọc ở đây là đủ, không cần mở bản gốc. Không sửa luật trong tệp này: quyết định mới ghi vào `docs/design/quyet-dinh-moi.md`. Yêu cầu này đã làm xong phần dựng: Tuán duyệt cả 20 khẩu ngày 26/12. Phần "Chưa khẩu nào được duyệt" bên dưới là tình trạng lúc viết.

26 thg 12, 2026

## Mục tiêu

Mọi khẩu súng trong game có hoạt ảnh cầm, di chuyển, ngắm, bắn, thay đạn và Inspect, với cảm giác trọng lượng vừa: không ì, không nhẹ như nhựa. Không ngắm thì nhìn từ sau lưng (góc thứ ba). Ngắm và Inspect thì chuyển sang góc thứ nhất và thấy tay thật của nhân vật cầm súng.

Khẩu đầu tiên là M4A1, làm thử ngay trong luồng “Thiết kế súng” để chốt chuẩn. Tuán duyệt rồi thì mỗi khẩu làm hoạt ảnh trong luồng của chính khẩu đó, Glock 17 và Kar98k trước, mười bảy khẩu còn lại sau.

## Phạm vi

Đợt làm thử gồm đủ bộ hoạt ảnh cho Glock 17 (kiểu cầm súng lục), M4A1 (súng có báng, thay băng đạn) và Kar98k (súng có báng, kéo khóa nòng). Ba khẩu này phủ hai kiểu cầm và ba kiểu thao tác.

| Hoạt ảnh | Làm cho | Người chơi thấy ở |
| --- | --- | --- |
| Đứng yên, đi bộ | Từng kiểu cầm | Góc thứ ba |
| Chạy nhanh: hai tay giữ súng thấp, nòng chúc xuống đất (súng lục: một tay hạ thấp) | Từng kiểu cầm | Góc thứ ba |
| Ngồi yên, ngồi đi | Từng kiểu cầm | Góc thứ ba |
| Nhảy, rơi, tiếp đất | Từng kiểu cầm | Góc thứ ba |
| Rút súng, cất súng | Từng kiểu cầm | Góc thứ ba |
| Nâng súng ngắm, hạ súng, ngắm đứng yên, ngắm đi | Từng kiểu cầm | Góc thứ nhất |
| Thay đạn khi còn đạn, thay đạn khi hết đạn | Từng khẩu | Góc thứ ba |
| Kéo khóa nòng sau mỗi phát (Kar98k) | Từng khẩu | Góc thứ ba |
| Bóp cò khi hết đạn, gạt chế độ bắn (khẩu có nhiều chế độ) | Từng khẩu | Cả hai |
| Inspect: nâng súng, nghiêng trái, nghiêng phải, hé khóa nòng xem buồng đạn | Từng khẩu | Góc thứ nhất |

Ngoài hoạt ảnh, đợt này còn gồm:

- Bộ phận của súng chuyển động theo tay: băng đạn rời ra, khóa nòng kéo lùi, khối trượt súng lục lùi khi bắn.
- Tay nhân vật bám đúng điểm cầm của từng khẩu.
- Chuyển góc nhìn: ngắm và Inspect vào góc thứ nhất có hiện tay; thay đạn hoặc kéo khóa nòng thì tự thoát ngắm.
- Tốc độ nâng súng và rút súng khác nhau theo dòng súng.
- Độ trễ, độ chùng và độ nảy của súng khi xoay, dừng, tiếp đất và bắn, đặt thành số chỉnh được.

## Ngoài phạm vi

- Mười bảy khẩu còn lại, kể cả kiểu cầm súng nặng (M249, M134), cho tới khi ba khẩu làm thử được duyệt.
- Tay riêng gắn theo camera. Góc thứ nhất dùng chính tay của nhân vật.
- Chế độ tự tay xoay súng khi Inspect.
- Giữ góc thứ nhất trong lúc thay đạn hay kéo khóa nòng.
- Tư thế tay cho tay cầm dọc, tay cầm góc: game đã bỏ chỗ gắn dưới nòng.
- Hoạt ảnh của dao, đồ ném, đồ hồi máu, lính và quái.
- Publish game. Việc này luôn do Tuán bấm.

## Quyết định đã chốt

Tám câu Tuán trả lời ngày 26/12/2026:

1. **Góc thứ nhất thấy tay thật của nhân vật.** Một bộ hoạt ảnh dùng cho cả hai góc nhìn, người khác thấy đúng điều người chơi làm.
2. **Dùng chung theo kiểu cầm, riêng thao tác.** Đứng, đi, chạy, ngồi, ngắm dùng chung theo kiểu cầm (súng lục, súng có báng, súng nặng). Thay đạn, lên đạn và Inspect làm riêng từng khẩu.
3. **Làm thử ba khẩu trước:** Glock 17, M4A1, Kar98k. Bổ sung lúc xác nhận: thử một khẩu trong luồng “Thiết kế súng” trước, đạt rồi mới chia; luồng này chỉ điều phối, hoạt ảnh của khẩu nào làm trong luồng của khẩu đó.
4. **Inspect là một đoạn diễn sẵn.** Bấm một nút, tự hủy khi bắn, ngắm hay chạy.
5. **Thay đạn hoặc kéo khóa nòng lúc đang ngắm thì tự thoát ngắm,** camera lùi về góc thứ ba, giống PUBG.
6. **Trọng lượng vừa.** Lời Tuán: không quá nặng, nhưng cũng không nhẹ như nhựa. Khẩu nặng nâng súng và rút súng chậm hơn, theo dòng súng: súng lục nhanh nhất, rồi tiểu liên, súng trường, bắn tỉa, súng máy chậm nhất.
7. **Chạy nhanh với súng dài:** hai tay giữ súng thấp trước bụng, nòng chúc xuống đất, người đổ về trước.
8. **Duyệt hai bước:** video ngắn từng hoạt ảnh để bắt lỗi dáng, rồi Tuán cầm thử trong Studio để duyệt cảm giác.

Các luật có từ trước vẫn giữ: không ngắm thì góc thứ ba, ngắm thì góc thứ nhất (D-091); nhân vật là R15; súng không có chỗ gắn dưới nòng; phụ kiện chỉ đổi ở căn cứ.

## Ràng buộc

- **Model phải có trước.** Ba khẩu làm thử cần model đã được Tuán duyệt và đã đưa vào Roblox. Chưa khẩu nào của bộ mới từng vào Roblox.
- **Điện thoại trước.** Mọi thao tác phải làm được trên màn cảm ứng. Nút mới trên màn hình phải qua bản vẽ UI được duyệt.
- **Server quyết định.** Thời gian thay đạn lấy từ dữ liệu súng (`reloadTime`), hoạt ảnh co giãn theo số đó. Đạn chỉ được cộng ở server, hoạt ảnh không quyết định.
- **Tay bám theo điểm trên súng.** Vị trí tay lấy từ điểm cầm và điểm đỡ đã khai trong chuẩn khớp của từng khẩu, không chỉnh tay cho từng khẩu.
- **Hoạt ảnh phải thuộc tài khoản của game.** Roblox chỉ phát hoạt ảnh do chủ game tải lên, nên bước tải lên cần tài khoản của Tuán.
- **Không viết cứng chữ hiển thị.** Tên nút và gợi ý đi qua khóa chuỗi, có tiếng Anh và tiếng Việt.
- **Luật duyệt của repo.** Có phiếu demo trước khi làm, PR kèm bằng chứng, Tuán merge.

## Tiêu chí thành công

Bước video, cho từng khẩu trong ba khẩu:

- Mỗi hoạt ảnh trong bảng Phạm vi có một video ngắn, quay từ sau lưng; ngắm và Inspect có thêm video góc thứ nhất.
- Trong mọi video, hai tay nằm đúng trên tay cầm và ốp của súng, không hở, không xuyên qua súng.
- Tuán xem và ghi “dáng đạt” cho từng khẩu.

Bước cầm thử trong Studio, trên place trận của game Dev:

- Cầm từng khẩu làm được trọn chuỗi: rút súng, đi, chạy, ngồi, nhảy, ngắm, bắn, thay đạn khi còn đạn và khi hết đạn, Inspect, cất súng. Không có lúc nào nhân vật đứng hình hay tay rời súng.
- Ngắm thì vào góc thứ nhất, thấy tay và súng, thước ngắm nằm đúng tâm ngắm. Thay đạn hoặc kéo khóa nòng lúc đang ngắm thì tự thoát ngắm.
- Inspect tự hủy khi bắn, ngắm hoặc chạy.
- Glock 17 nâng súng và rút súng nhanh hơn M4A1 thấy rõ; M4A1 nhanh hơn Kar98k.
- Đổi số độ trễ, độ nảy trong Config rồi chạy lại là thấy khác, không phải làm lại hoạt ảnh.
- Chạy với hai người chơi: người kia thấy đúng các hoạt ảnh đó.
- Chạy trên màn điện thoại giả lập: mọi thao tác bấm được.
- Tuán cầm thử và ghi “cảm giác đạt”: trọng lượng vừa, không ì, không nhẹ như nhựa.

Sau hai bước, chuẩn làm cho mười bảy khẩu còn lại được ghi thành tài liệu, và các lệnh kiểm của repo đều qua.

## Giả định

Những điều Claude tự chọn, Tuán chưa trực tiếp xác nhận:

1. **Giật khi bắn làm bằng code, không làm hoạt ảnh riêng.** Bắn liên thanh mượt hơn và chỉnh được bằng số. Khối trượt lùi và vỏ đạn văng cũng do code điều khiển.
2. **Ba kiểu cầm:** súng lục (hai tay, không báng), súng có báng tì vai (tiểu liên, súng trường, shotgun, bắn tỉa, RPK), súng nặng (M249, M134). Kiểu thứ ba làm ở đợt sau; M134 cầm ngang hông có thể phải tách thành kiểu riêng.
3. **Súng lục khi chạy nhanh:** cầm một tay, hạ thấp cạnh hông.
4. **Làm đủ danh sách hoạt ảnh Tuán gửi** ở những chỗ game có cơ chế tương ứng: có nhảy, bóp cò hết đạn, gạt chế độ bắn. Riêng tư thế đứng ngồi, đi và chạy lấy theo câu trả lời ở trên, không theo số góc trong bài tham khảo.
5. **Kar98k có hai kiểu thay đạn** theo băng đang lắp: hộp liền năm viên nạp bằng kẹp đạn từ trên, hộp rời mười viên thì tháo lắp hộp.
6. **Inspect dùng được ở mọi nơi đang cầm súng,** cả căn cứ lẫn trong trận.
7. **Số tốc độ nâng súng, rút súng theo dòng súng là số tạm** trong Config, chỉnh khi cân bằng game.
8. **Âm thanh và việc ẩn hiện băng đạn bám theo mốc trong hoạt ảnh** (rút băng, lắp băng, kéo khóa, thả khóa).
9. **Claude dựng hoạt ảnh bằng script Blender** trên khung xương R15, quay video từ Blender cho bước duyệt dáng, rồi xuất sang Roblox.
10. **Bước cầm thử chạy trong Studio trên máy TJOL,** không cần publish.

## Điểm còn mở và rủi ro

Điểm còn mở:

- **Nút Inspect.** Chưa chọn phím trên máy tính và nút trên điện thoại. Nút trên điện thoại cần bản vẽ UI được duyệt.
- **Cách tải hoạt ảnh lên tài khoản của game.** Tuán tự bấm trong Studio, hay cấp khóa tải lên để Claude làm. Quyết khi tới bước đưa vào game Dev.
- **Model của ba khẩu làm thử.** Glock 17, M4A1 và Kar98k còn chờ Tuán duyệt trong luồng của từng khẩu và chưa vào Roblox.
- **Số kiểu cầm cuối cùng** chốt sau đợt làm thử.
- **Luật mới về tốc độ nâng súng, rút súng theo dòng súng** chưa được ghi vào nhật ký quyết định thiết kế.

Rủi ro:

- **Tay thật nhìn gần kém mượt hơn tay riêng.** Tuán đã chọn tay thật để một bộ hoạt ảnh dùng cho cả hai góc nhìn.
- **Giáp, balo, túi đeo ngực có thể xuyên vào tay hoặc súng** ở vài tư thế. Kiểm ở bước cầm thử.
- **Chưa khẩu nào của bộ mới vào Roblox.** Màu, độ bóng và kích thước có thể phải chỉnh trước khi làm hoạt ảnh.
- **Đây là bộ hoạt ảnh nhân vật đầu tiên Claude dựng cho game.** Chất lượng lần đầu chưa biết; video đầu tiên là chỗ kiểm sớm.
- **Thời gian thay đạn lấy từ dữ liệu súng.** Số quá ngắn thì thao tác trông vội; khi đó phải chỉnh số, không chỉnh hoạt ảnh.

## Bước tiếp theo

1. Tuán đã xác nhận bản yêu cầu này ngày 26/12/2026.
2. Ghi các quyết định vào nhật ký thiết kế và viết phiếu demo trong repo.
3. Dựng khung xương R15 cùng M4A1 trong Blender, làm trước bốn hoạt ảnh của kiểu cầm súng có báng: đứng yên, đi bộ, chạy nhanh, nâng súng ngắm. Gửi video đầu tiên để Tuán bắt hướng sớm.
4. Làm nốt đủ bộ cho M4A1, gửi video, Tuán duyệt dáng.
5. Đưa model và hoạt ảnh M4A1 vào game Dev, Tuán cầm thử trong Studio, chỉnh số trọng lượng.
6. Ghi chuẩn thành tài liệu, giao cho luồng Glock 17 và Kar98k, rồi tới mười bảy luồng súng còn lại.

# Bản thiết kế hợp nhất

> **Bản gốc trong repo từ 01/01/2027 (D-173).** Claude và Codex cùng sửa trực tiếp tệp này: khi Tuán chốt luật mới thì thêm một dòng vào `nhat-ky-quyet-dinh.md` trước, rồi sửa mọi chỗ tương ứng ở đây trong cùng PR. Bản để đọc ở https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo là bản chép, phiên Claude cập nhật theo tệp này. Cập nhật tới D-210. Hoạt ảnh và trọng lượng súng (D-131, D-132) chỉ có trong nhật ký; số và luật chỉnh súng ở `docs/tasks/GD4-chinh-sung.md`. Vênh nhau thì nhật ký đúng.

Viết lần đầu 19/12/2026. Cập nhật lớn gần nhất 01/01/2027: đưa các luật Tuán chốt trong đợt 26/12 đến 01/01 (D-139 đến D-173) vào từng mục.

## Cách đọc

Bản này gom mọi luật đã chốt của game, từ D-001 đến D-210 trong [Nhật ký quyết định thiết kế](nhat-ky-quyet-dinh.md), vào một chỗ để bên triển khai dựng toàn game: không còn bước prototype (D-031). Cơ chế cốt lõi giữ nguyên để đối chiếu. Mỗi luật ghi mã D để lần lại; nếu bản này và Nhật ký vênh nhau thì Nhật ký đúng, và bản này phải sửa.

- Phạm vi: chỉ luật của game. Bản đồ đầu tiên và nội dung cụ thể của nó (nhiệm vụ, từng loại kẻ địch) thiết kế ở vòng sau (D-042). Vật phẩm thiết kế ở GĐ4, danh mục từng nhóm ở mục 11, phần 5. Phần team căn cứ (clan) để sau khi game hoàn chỉnh. Sáu kiểu kẻ địch đầu tiên đã có (D-152).
- Chi tiết từng cơ chế chốt trong đợt 26/12 đến 01/01 nằm ở các tệp `GD4/`, `GD5/`, `GD6/`, `GD7/` được dẫn ở từng mục. Bản này giữ luật; số trong các tệp đó đều là số tạm.
- Số mục: theo số mục 1 đến 14 của lộ trình (D-038).
- Thông số tạm: số nào ghi là thông số tạm thì bên triển khai đặt trong Config và chỉnh khi chơi thử (D-053); thiết kế chưa có số đó.
- Các câu từng ghi là cách hiểu của Claude, chưa được Tuán xác nhận, nay đều đã được Tuán xác nhận (D-075, D-081, D-082, D-083); phần cuối giữ lại danh sách các câu này để đối chiếu.
- Chỉ ghi điều Tuán đã nói hoặc đã duyệt. Giả định cũ của Claude chỉ vào bản này khi Tuán đã duyệt (D-051).

### Tên gọi (D-049, D-050, D-054)

| Từ | Nghĩa trong bản này |
| --- | --- |
| cấp | Chỉ cho món có xuyên và chặn: giáp, đạn, đồ sửa giáp. Có 7 cấp. |
| bậc | Thang giá trị 7 bậc của các món khác, trừ súng. |
| cấp độ | Cấp của người chơi. |
| cấp bàn | Cấp của một bàn chế tạo. |
| mức | Mức chấn thương, mức quan hệ với NPC. |
| loại đạn | Đạn của một nhóm súng. |
| cấp đạn | Sức xuyên của đạn; đổi bằng nút đổi cấp đạn. |
| vật chứa | Thứ lục được đặt sẵn trong map. |
| rương kho | Rương cất đồ trong phòng riêng. |
| rương đồ rơi | Đồ vứt ra một khu tự gom thành một rương. |
| hòm nhận đồ | Nơi game gửi đồ cho người chơi. |
| rương ngẫu nhiên | Rương bán bằng Robux. |
| trận riêng | Trận của riêng một tổ đội ở PvE. |
| phòng riêng | Phòng trú ẩn của một người chơi trong căn cứ. |
| lính | Kẻ địch là người. |
| quái | Mọi kẻ địch không phải người; quái hoang, dã quái, dã thú là một. |
| đồ tăng tốc | Món tăng kinh nghiệm nhận được trong một khoảng thời gian. |

## 1. Góc nhìn và di chuyển

- Camera đặt sau lưng nhân vật (góc thứ ba). Nhân vật luôn quay theo hướng camera, kể cả khi bước lùi hay bước ngang (D-005). Khi ngắm thì chuyển sang góc nhìn thứ nhất (D-091, sửa D-007; chi tiết ở mục 3).
- Camera cố định, người chơi không kéo gần hay xa; thứ đổi tầm nhìn là ống ngắm và kỹ năng (D-106, sửa D-005).
- Người chơi không bị game giới hạn tầm nhìn: không có vùng nhìn rõ và cảnh không bị làm tối thêm theo khoảng cách. Việc che khuất do thiết kế map lo, bằng địa hình và cách đặt vật cản (D-088, sửa D-005).
- Tường và vật cản chặn tầm nhìn và chặn cả camera. Thứ ở sau vật cản bị che tự nhiên, game không phủ mảng tối và không ẩn riêng (D-088). Vật cản che tầm nhìn của kẻ địch như của người chơi (D-051, G2).
- Động tác: đi, chạy nhanh, lăn, ngồi. Không có nhảy (D-005 ghi là tạm bỏ). Ngồi được thêm ngày 22/12/2026 (D-090, sửa D-005); ngồi thì thấp xuống sau vật che, bắn ít lệch hơn và đi chậm, không đổi cách địch phát hiện (D-106).
- Lăn tốn thể lực và có thời gian chờ giữa hai lần, ở cả PvE và PvP (D-007, D-024, D-032). Lăn dừng lại trước vật cản và không giúp vượt qua giới hạn của map (D-092). Thời gian chờ là thông số tạm. Động tác này trước đây ghi là lăn né; tên chốt là lăn (D-092). Lăn có hoạt ảnh cả khi tay không hoặc cầm dao; đang giữ ngắm mà lăn thì giữ góc ngắm, không bị đẩy ra góc thứ ba (D-142).
- Thể lực: thanh tự hồi đầy, hồi cả khi đang đi bộ; thanh càng thấp thì hồi càng lâu. Chạy nhanh, lăn và một số hành động khác tốn thể lực; di chuyển thường không tốn. Hết thể lực thì chỉ còn di chuyển thường. Thể lực hồi thêm nhờ đồ có ghi hồi thể lực, kỹ năng hoặc vật phẩm đặc biệt (D-005). Đói hoặc khát cạn làm tốn thể lực hơn (mục 6).
- Trọng lượng: có thanh trọng lượng; mỗi balo và một số kỹ năng cộng thêm sức mang tối đa. Mang nặng làm các hành động tốn thể lực tốn nhiều hơn. Bốn mức, tính theo phần trăm so với sức mang tối đa (D-005):
  - Nhẹ: không bị gì.
  - Trung bình: tốn thêm thể lực và giảm chút ít tốc độ.
  - Nặng: đi chậm lại, tốn nhiều thể lực hơn khi chạy và né.
  - Quá tải (vượt sức mang tối đa): di chuyển cực kỳ chậm và rất tốn thể lực.
- Gãy xương trong trận làm đi chậm, không chạy nhanh, không lăn; ở căn cứ hậu quả tạm dừng (D-021, D-033). Chi tiết ở mục 11.
- Ngưỡng phần trăm của từng mức nặng, tốc độ và lượng thể lực là thông số tạm (D-005).

## 2. Bản đồ

- Ra mắt với 1 map. Bản này chỉ giữ luật chung cho mọi map; map đầu tiên và nội dung của nó được thiết kế ở một lượt riêng sau bản này (D-042).
- Thiết kế chia hai tầng: cơ chế game dùng chung cho mọi map, và cơ chế riêng của từng map. Game không có quá nhiều map nhưng các map không giống nhau. Thông số riêng của từng map (quái, đồ, mức độ) làm cùng lúc thiết kế map đó (D-014).
- Mỗi map chơi được ở cả PvE và PvP (D-002). Mức độ của map: mục 9.
- Không gian: ngoài trời, mặt bằng phẳng, một tầng (D-006).
- Kích thước: chưa định bằng con số. Dựng vừa đủ trước rồi nới dần; hướng về sau là map to, đủ cho nội dung và việc khám phá. Kích thước thật tính sau khi có model, cảnh quan và chơi thử (D-006).
- Khu cố định: điểm rút, trại lính lớn, các khu nhiệm vụ (D-006).
- Khu ngẫu nhiên: điểm xuất hiện của người chơi, điểm xuất hiện của quái, trại lính nhỏ. Ngẫu nhiên nghĩa là mỗi trận chọn từ một danh sách vị trí đặt sẵn (D-006).
- Vào trận ở PvE: người chơi vào ở một điểm ngẫu nhiên trong khoảng 5 đến 6 điểm cho trước; cả tổ đội vào cùng một điểm (D-006).
- Điểm rút ở PvE: cố định, luôn mở, điểm nào cũng rút được. Số điểm rút của mỗi map do người thiết kế map đặt (D-004, D-006, D-023). Riêng map đầu tiên, Marlow Lake (tiếng Việt: Hồ Marlow), mỗi trận chỉ mở 2 điểm rút theo điểm vào (D-103).
- Điểm xuất hiện và điểm rút ở PvP: map chia sẵn các tổ hợp, mỗi tổ hợp gồm một chỗ xuất hiện và điểm rút đi kèm ở phía đối diện của map. Mỗi trận, mỗi tổ đội rơi ngẫu nhiên vào một tổ hợp, không có hai tổ đội nào chung tổ hợp. Số điểm rút của mỗi tổ đội tùy map. Tổ đội khác không thấy điểm rút của mình trên mini map, và đứng vào cũng không rút được (D-023).
- Vật cản: số lượng tùy theo map (map núi khác map đồng bằng). Vật cản chặn tầm nhìn và camera (mục 1).
- Vật nấp: khác vật cản. Thấp cỡ nửa người hoặc che một bên, vẫn cho nhìn và bắn được. Viên đạn trúng vào vật nấp thì bị chặn, viên đi qua chỗ hở thì trúng (D-006, D-007).
- Vật thể gameplay, kể cả bụi cây, chắn đạn và chặn người; không núp được trong bụi. Đồ trang trí nhỏ thì người và đạn đi qua (D-094).
- Giới hạn vô hình của map chỉ chặn việc đi; đạn bay qua (D-094).
- Người chơi không xuống nước (D-094).
- Mặc định không có cửa khóa động, không phá được công trình, và đạn không xuyên vật liệu của công trình hay vật cản (D-094).
- Rìa map: tường chắn theo chủ đề map, ví dụ map núi thì là dãy núi đá (D-006).
- Ngày và đêm: game không có ban đêm. Trong trận trời luôn sáng ở cả PvE và PvP; không có chu kỳ ngày đêm và không có giờ bắt đầu của trận (D-117; sửa D-006, D-024 và D-051, G13). Game không thu hẹp tầm nhìn của người chơi (D-088).

## 3. Chiến đấu

- Một bộ thông số sát thương dùng chung cho PvE và PvP, không có hệ số riêng theo loại mục tiêu (D-002). PvP không có luật chiến đấu riêng (D-024), xem mục 12.
- Kẻ địch chịu cùng luật sát thương với người chơi (D-008). Lính mặc giáp và dùng đạn có cấp theo cùng luật (D-051, G3).
- Vũ khí: súng thuộc sáu nhóm (mục 11, phần 4) và vũ khí cận chiến. Người chơi có hai ô súng và một ô vũ khí cận chiến (D-009, D-022).
- Cận chiến: một kiểu vung, không tốn thể lực (D-007). Mọi vũ khí cận chiến của người chơi chung một cấp xuyên cố định, ở mức thấp (D-019). Các loại vũ khí cận chiến mua được có skin, sát thương và chỉ số khác nhau nhưng chỉ chênh nhau một chút, giống Delta Force; có cả loại mua bằng Robux (D-010, D-036). Lúc ra mắt có 3 món: dao găm, rìu nhỏ, xẻng gấp; không món nào có đòn riêng (D-127). Ba mẫu này nằm sẵn trong Kho Skin, mỗi mẫu đổi cả ngoại hình và chỉ số (D-144). Vũ khí cận chiến không mất khi chết (D-010, D-012).
- Đồ ném: bốn loại nổ, khói, choáng, lửa, mỗi loại có bản tự chế và bản quân dụng. Lựu đạn nổ gây tối đa 110 sát thương cho người không giáp (số tạm), càng xa càng nhẹ; giáp cấp càng cao đỡ càng nhiều, vật nấp chắn được. Giáp không đỡ được lửa, và hai vùng lửa chồng lên nhau không cộng sát thương. Bị choáng thì mờ màn hình và ngắm lệch trong vài giây (D-127).
- Ngắm bắn: đạn bắn ra lệch một chút theo chỉ số súng. Đứng yên bắn chính xác nhất, di chuyển thì lệch hơn, giống Delta Force hay Valorant. Tâm ngắm thu phóng theo độ lệch. Độ lệch không được quá lớn (D-007).
- Ngắm kỹ: có. Khi ngắm thì chuyển từ góc nhìn thứ ba sang góc nhìn thứ nhất, giống PUBG (D-091, sửa D-007), và đi chậm hơn. Tác dụng của ngắm khác nhau tùy chỉ số hoặc loại súng, ví dụ giảm độ lệch (D-007). Thời gian giơ súng lên ngắm không phải một chỉ số riêng (D-051, G7). Đang ngắm thì thấy súng trên tay (D-106).
- Giật và tản: có cả hai. Vừa đi vừa bắn kém chính xác hơn; vừa chạy nhanh vừa bắn được nhưng phải luyện tay (D-007).
- Đường đạn: đạn bay có tốc độ nhưng rất nhanh, để lại vệt đủ nhìn thấy, không rơi theo quãng đường (D-007). Sát thương giảm dần theo khoảng cách, mỗi nhóm súng có tầm hiệu quả riêng (D-022). Khoảng cách chỉ làm giảm sát thương, không đổi việc đạn xuyên hay bị giáp chặn (D-051, G6).
- Đạn dược: có băng đạn và thay đạn; đạn là vật phẩm trong balo hoặc ở ô dùng nhanh, và thay đạn lấy đạn ở cả hai chỗ (D-007, D-087). Mỗi nhóm súng một loại đạn riêng, cấp đạn quyết định sức xuyên giáp (mục 11).
- Máu: một thanh máu chung. Trúng đầu tăng 50% sát thương; khi có giáp đầu, phần sát thương lọt qua giáp được tăng thêm 50% (D-007, D-019).
- Hồi máu: trong trận, máu chỉ hồi bằng vật phẩm (D-007). Dùng xong thì máu hồi dần, luật chi tiết ở mục 11, phần 3 (D-112). Ở căn cứ máu còn hồi bằng giường và NPC chữa trị (D-018, D-037). Chết thì hiện lại ở bãi xe với máu đầy (D-043, D-069).
- Giáp và cách đạn đấu với giáp: mục 11, phần 1 (D-019). Trạng thái xấu (chảy máu, gãy xương, chấn thương): mục 11, phần 3 (D-021).
- Lăn: trong lúc lăn thì né được đạn và đòn đánh. Lăn tốn nhiều thể lực và có thời gian chờ giữa hai lần, ở cả PvE và PvP (D-007, D-024, D-032). Lăn dừng lại trước vật cản và không giúp vượt qua giới hạn của map (D-092).
- Vật nấp: viên đạn trúng vào vật nấp thì bị chặn, viên đi qua chỗ hở thì trúng (D-007).
- Đồng đội: bắn đồng đội không gây sát thương, ở cả PvE và PvP (D-007, D-154). Nổ, lửa và choáng của đồ ném có tác dụng lên chính người ném, không có tác dụng lên đồng đội (D-127).
- Gục và cứu khi đi tổ đội: mục 6.
- Thông số: mọi con số của chiến đấu (sát thương, tốc độ bắn, cỡ băng đạn, độ lệch, thể lực tốn khi lăn, thời gian chờ của lăn) là thông số tạm, trừ trúng đầu tăng 50% (D-007, D-032).

## 4. Kẻ địch

- Hai loại kẻ địch: lính (người) và quái (mọi kẻ địch không phải người; quái hoang, dã quái và dã thú là một) (D-008, D-049).
- Lính và quái khác nhau ở cách đánh, vũ khí, cách di chuyển và cách phối hợp. Lính và quái có đánh nhau nhưng ở mức hạn chế: chỉ đánh nhau ở gần, khi chưa thấy người chơi (D-008, D-152). Ba kiểu lính đầu tiên: Trinh sát, Súng trường, Hạng nặng (D-152). Năm con quái đầu tiên: Sói, Lợn rừng, Sói đầu đàn, Linh miêu, Gấu (D-192). Chỉ số, tỷ lệ rơi và kinh nghiệm của từng kiểu là số tạm ở [Kẻ địch](GD5/ke-dich.md) và [Năm con quái](GD5/quai.md). Kiểu mới của các map sau làm khi thiết kế map đó (D-008, D-042).
- Quái là thú thật bị biến đổi, mọc vỏ sừng và gai xương; con càng mạnh vỏ càng dày (D-191). Mỗi con có một cấp, vỏ thân đúng bằng cấp đó: Sói 1, Linh miêu 1, Lợn rừng 2, Sói đầu đàn 3, Gấu 4 (D-192). Cách đánh:
  - Sói đi bầy: vây quanh, thay phiên mỗi lúc một hai con lao vào cắn lướt rồi chạy qua; con cuối cùng bỏ chạy về ổ (D-183).
  - Lợn rừng húc thẳng; đâm vào cây, đá, tường thì choáng, ở chỗ trống thì trượt dài rồi quay lại; bị áp sát thì hất nanh đẩy người lùi (D-184).
  - Sói đầu đàn hú gọi sói quanh đó và cho bầy lao dồn; bắn trúng đầu thì ngắt tiếng hú; nó chết thì bầy hoảng vài giây rồi đánh tiếp (D-185).
  - Linh miêu đi một mình, nấp trong bụi, vồ từ xa rồi ở lại cào tới cùng; đang nấp thì không hiện dấu gì, dấu ! chỉ hiện ngay trước khi vồ (D-186, D-194).
  - Gấu đứng lên gầm dọa trước, lùi ra thì tha; đứng lại, tới gần hay bắn thì nó tát rộng và dậm đất gây choáng, yếu máu thì nổi điên (D-187).
  - Ở Hồ Marlow mỗi chỗ quái chỉ có một loại, mỗi trận 26 con (số tạm, D-188).
- Phát hiện: nhìn thấy, và nghe thấy tiếng súng; không nghe tiếng bước chân. Nghe tiếng súng thì đi tới gần chỗ phát ra tiếng, lệch một khoảng nhất định. Kẻ địch vẫn có vùng nhìn giới hạn, chênh đôi chút tùy con (D-008, D-088). Vật cản che tầm nhìn của kẻ địch như của người chơi (D-051, G2). Mỗi khẩu súng có độ ồn riêng; súng lớn ồn hơn và gọi địch từ xa hơn (D-022).
- Trong khói, cả lính lẫn quái đều mất dấu người chơi và tới chỗ thấy lần cuối để tìm. Tiếng nổ của đồ ném kéo kẻ địch tới từ xa hơn tiếng súng trường (D-127).
- Trên đầu kẻ địch hiện dấu ! khi nó nhìn thấy người chơi (riêng Linh miêu đang nấp thì đợi tới lúc sắp vồ, D-194), rồi nó bắn sau một khoảng phản xạ. Dấu ? chỉ hiện khi nó mới nghe tiếng hoặc đang tìm ở vị trí thấy lần cuối (D-025, D-152).
- Khi chưa phát hiện: đi tuần hoặc đi lang thang, tùy loại và thiết kế của nó (D-008).
- Khi phát hiện: hành động theo thiết kế của từng con. Quái thấy là tấn công luôn, riêng Gấu gầm dọa trước (D-187); lính giữ vị trí, gọi đồng bọn ở gần rồi tấn công (D-008, D-049). Lính biết tìm vật nấp, và khi có từ 2 lính thì chia vai bọc sườn; lính phản ứng với khói, lửa và lựu đạn (D-152).
- Mất dấu: quay về (D-008).
- Trại lính lớn và trại nhỏ: trại lớn có kẻ địch mạnh hơn hoặc đồ xịn hơn, và đông hơn. Trại lớn ở vị trí cố định, trại nhỏ ở vị trí ngẫu nhiên (D-006, D-008).
- Không hồi sinh, không sinh thêm: kẻ địch chết là chết, mỗi trận chỉ có từng đó kẻ địch trên bản đồ (D-008, D-024). Việc dọn sạch map là thứ khiến người chơi rời trận PvE; xem lại khi chơi thử đo được thời gian trung bình của một trận (D-008).
- Chỉ số của quái và lính giữ nguyên suốt trận. Phần tăng theo đêm đã bỏ cùng ban đêm: quái không còn +30% ban đêm, quái và lính không còn +10% sau mỗi đêm (D-117; sửa D-024, D-049 và D-051, G14 và G15).
- Sát thương: kẻ địch chịu cùng luật sát thương với người chơi (D-008). Lính mặc giáp và dùng đạn có cấp theo cùng luật (D-051, G3). Mỗi loại quái được gán một cấp xuyên khi thiết kế, so với cấp giáp theo đúng luật của đạn; quái có thể có lớp da hoặc lớp vỏ tính như giáp có cấp, tùy từng con (D-019); ở năm con đầu tiên, vỏ thân và cấp xuyên đều bằng cấp của con quái (D-192). Vỏ thân của quái không bao giờ vỡ; bắn vào đầu thì luôn xuyên (D-152).
- Trạng thái xấu: mỗi loại quái được gán đặc tính gây trạng thái xấu theo một tỉ lệ. Lính và quái cũng dính trạng thái xấu theo cùng luật với người chơi; lính dính chảy máu thì mất máu tới chết vì không tự băng, và đó là chiến thuật hợp lệ (D-021).
- Giáp của lính: mỗi lính một cấp khác nhau, cấp càng cao càng ít; một phần nhỏ là lính tinh anh mặc giáp hạng nặng (D-104).
- Khi chết: lính và quái hết máu là hóa ngay thành hòm xác để lục; kẻ địch không có trạng thái gục (D-159, D-165). Hòm xác của địch dùng mẫu mặc định; các kiểu hòm khác về sau bán làm skin trong Kho Skin (D-159). Mỗi món kẻ địch mang (súng, đạn, giáp, đồ y tế) có một tỷ lệ còn lại trong hòm, không phải lúc nào cũng đủ; món nào đã xuất hiện thì lấy được, kể cả trang bị. Mục balo của hòm vẫn ra đồ loot (D-105, D-159; sửa D-009). Xác quái tùy con, có thể là thịt, da, xương, răng và một số món linh tinh khác (D-008, D-009).
- Âm thanh: mỗi loại quái có tiếng riêng, nghe là biết loại gì đang ở gần (D-026).
- Sau khi trúng đòn, lính và quái hiện thanh máu một lúc (D-025).
- Hạ lính và quái cho kinh nghiệm (D-017), xem mục 10.
- Trùm: thiết kế sau (D-008, D-152).
- Khoảng lệch khi kẻ địch đi tới chỗ có tiếng súng thiết lập sau (D-008). Chỉ số của kẻ địch đặt khi thiết kế từng kiểu lính và quái, và mỗi map có bộ thông số riêng cho quái (D-008, D-014, D-042); ba kiểu lính và năm con quái đầu đã có số tạm (D-152, D-188).

## 5. Lục đồ và balo

- Chỗ có đồ: đồ của map chỉ nằm trong vật chứa (thùng, hòm) và trong hòm xác của kẻ địch, không nằm lộ trên đất (D-009, D-054). Thùng, hòm chỉ ra đồ giá trị, vật liệu và tiền; cấp hòm càng cao thì càng dễ ra đồ hiếm. Đồ giá trị ở đây là đồ sưu tầm; thùng, hòm còn ra đồ đặc biệt như bản vẽ và sách (D-108, D-109). Đồ chiến đấu, đồ y tế, đồ ăn và nước trong trận chỉ lấy từ hòm xác của kẻ địch (D-105, D-159).
- Thứ gì lục được thì có viền sáng, không hiện xuyên vật cản (D-009, D-088).
- Tỉ lệ ra đồ: mỗi vật chứa có bảng tỉ lệ riêng; chỗ nguy hiểm thì vật chứa có tỉ lệ ra đồ cao hơn. Vật chứa đã lục xong thì không ra đồ mới (D-009). Mỗi cấp hòm có một hòm mẫu dùng chung cả game, mỗi khu của map chỉ ghi phần khác hòm mẫu. Hòm mẫu ra đồ mọi bậc, bậc cao thì tỉ lệ thấp. Loại đồ sưu tầm theo thẻ loại của khu; hòm có gắn thẻ loại luôn ra đúng loại đó (D-109, D-133). Hòm có 7 cấp, mỗi cấp 3 dáng (D-133). Cấp của map giới hạn cấp hòm, không giới hạn đồ trong hòm; map dễ chỉ có hòm cấp 1 đến 4 (D-135). Hồ Marlow chơi được ở cả ba mức trên cùng bản đồ và cùng chỗ đặt hòm, mỗi mức cộng một cấp cho mọi hòm: Dễ 1, 2, 3; Thường 2, 3, 4; Khó 3, 4, 5. Ở các điểm hòm xịn bốc mỗi trận: Dễ ra cấp 4; Thường ra cấp 5, riêng đúng một điểm mỗi trận ra cấp 6; Khó ra cấp 6, riêng đúng một điểm mỗi trận ra cấp 7 (D-174, D-175). Hòm được lục thì nắp mở ra và để mở tới hết trận (D-134).
- Tỷ lệ của 7 cấp hòm: hòm cấp cao chủ yếu tăng cơ hội ra đồ bậc cao, số món trung bình chỉ tăng từ 2 lên 3. Hòm còn nguyên luôn có ít nhất một món hoặc tiền. Hòm có thẻ loại bảo đảm một món đúng loại; các lượt sưu tầm còn lại có 20% cơ hội ưu tiên đúng thẻ (số demo). Mốc gặp đồ sưu tầm bậc 7: 500 trận dễ, 50 trận khó hoặc 20 hòm cấp 7; trận khó điển hình có một hòm cấp 4 và một hòm cấp 5 (D-140; thay mốc 1 trong 10 hòm cấp 7 của D-137, D-138). Từ D-175 mỗi trận Khó ở Hồ Marlow luôn có một hòm cấp 7, nên mốc 50 trận khó cần đo lại khi có số lượt mở hòm từ chơi thử. Bảng số: [Tỷ lệ hòm](GD4/kinh-te/ty-le-hom.md).
- Lục đồ: mở giao diện để chuyển đồ. Chờ một lần khi mở vật chứa, thể hiện bằng hoạt ảnh; thời gian chờ vừa đủ để hợp nền tảng và không làm giảm trải nghiệm (D-009).
- Trong lúc lục: người khác thấy nhân vật đứng yên; nhân vật không di chuyển được và vẫn bị tấn công, bị thương như thường (D-009).
- Nhiều thứ lục được ở gần nhau: người chơi lăn chuột, lướt hoặc bấm để chọn thứ muốn mở. Luật này áp cho mọi thứ lục được: vật chứa, hòm xác, rương đồ rơi (D-026; D-051, G17).
- Thao tác: chuyển đồ bằng kéo thả, có thêm một thao tác chuyển nhanh. Tách chồng được, người chơi tự chọn số lượng muốn tách (D-026).
- Vứt đồ: đồ vứt ra một khu tự gom thành một rương đồ rơi, ai mở balo ở gần cũng thấy. Đây là kiểu vứt đồ duy nhất của game, không có đồ nằm trên đất từng món (D-026, D-030). Rương đồ rơi không cần thời gian lục lần đầu và biến mất khi đã được lấy hết (D-051, G16). Rương đồ rơi chỉ có trong trận; ở căn cứ chỉ có thùng rác (mục 7, D-089).
- Giới hạn balo: bằng trọng lượng và bằng số ô. Mỗi món đồ chiếm một ô, riêng súng lớn chiếm 2 ô (D-009, D-178). Balo và một số kỹ năng cộng thêm ô và sức mang (D-005, D-009). Không có balo thì vẫn có vài ô nhặt; số ô đó là thông số tạm (D-009, D-053). Balo có 7 bậc, mỗi bậc ba kiểu gọn, cân bằng, tải nặng, tổng 21 cái; bậc chỉ nói độ hiếm, sức chứa và sức mang. Balo độc lập với giáp (D-114, D-121).
- Xếp chồng: đạn cùng loại và cùng cấp, tiền nhặt trong trận và vật liệu chế tạo xếp chồng được (D-020). Đồ ăn và nước cùng món xếp chồng 2 hoặc 3 (D-112); đồ ném xếp chồng 3 quả với bản tự chế, 2 quả với bản quân dụng (D-127). Đồ cứu thương, đồ tăng sức và bộ sửa mỗi món một ô (D-020, D-112). Giới hạn của mỗi chồng là thông số tạm (D-053).
- Trang bị trên người: balo; hai ô súng như nhau, mang được hai khẩu bất kỳ; một ô vũ khí cận chiến; giáp thân; một ô túi đeo ngực, đeo cùng lúc với giáp thân (D-087); một ô đội đầu cho giáp đầu, mũ đặc biệt không còn (D-009, D-014, D-019, D-022, D-114). Ô an toàn là một ngăn riêng nằm dưới balo, xem mục 7 (D-012).
- Túi đeo ngực và ô dùng nhanh: túi đeo ngực quyết định thanh ô dùng nhanh có bao nhiêu ô. Mỗi ô dùng nhanh là một ngăn chứa đồ thật, không phải phím tắt tới đồ trong balo; ngăn nhận mọi món trừ súng lớn (súng chiếm 2 ô), mỗi món một ngăn, đồ xếp chồng theo luật balo (D-084, D-085, D-178). Không đeo túi vẫn có vài ô dùng nhanh cố định, cũng chứa đồ thật và tách riêng với vài ô nhặt khi không có balo; túi cộng thêm ngăn ngoài số đó (D-086, D-087). Túi có bậc như mọi món, không có độ bền, chỉ thêm ngăn chứ không cộng sức mang; đồ trong túi và trong các ô cố định tính vào trọng lượng. Tháo túi hoặc đổi sang túi ít ngăn hơn chỉ được khi đồ ở các ngăn thừa chuyển được vào chỗ trống khác, không món nào tự rơi. Phím của các ngăn và cách vẽ túi trong màn balo làm khi vẽ UI (D-087). Có sẵn 2 ô cố định, túi cộng thêm 1 đến 5 ngăn tùy bậc; các số này là số tạm (D-086, D-087, D-114). Có 5 bậc, mỗi bậc hai túi chỉ khác hình (D-123).
- Đồ hiện trên nhân vật: giáp, mũ hoặc giáp đầu, balo (nhìn là biết to hay nhỏ) và khẩu súng thứ hai đeo sau lưng; vũ khí cận chiến không hiện khi không cầm (D-026). Súng sau lưng chúc nòng xuống và ép sát người: không balo thì bắt chéo trên lưng, khẩu sau lún một nửa vào khẩu trước, có balo thì kẹp hai bên túi, hiện đúng phụ kiện đang lắp (D-215). Mỗi balo hiện đúng model riêng của nó (D-216). Túi đeo ngực không hiện trên nhân vật (D-084).
- Súng lớn (mọi súng trừ súng lục) chiếm 2 ô liền nhau ở balo, hòm, xác, rương kho và bàn trao đổi: nằm ngang hoặc xoay dọc. Xoay bằng phím R khi đang kéo, hoặc nút Xoay trong thẻ món (điện thoại và PC). Kéo vào lưới thì cần đủ 2 ô trống liền nhau, chỗ đang có đồ hiện khung đỏ và không nhận. Lấy nhanh thì game tự tìm chỗ và tự xoay. Súng lục và mọi món khác chiếm 1 ô. Hai ô súng trên người và giá treo không đổi. Lưới balo 4 cột, hòm và rương 5 cột, giống nhau trên PC và điện thoại (D-178).
- Dùng đồ: có ô dùng nhanh, hiện sẵn thành một thanh dưới màn hình khi không mở balo (D-009, D-084). Ngăn có món dùng được thì bấm phím của ngăn là dùng; bấm phím của ngăn có món không dùng được thì không có gì xảy ra. Món dùng được nằm trong balo vẫn dùng được khi mở balo; ô dùng nhanh chỉ giúp dùng nhanh hơn (D-085, D-087). Dùng đồ tốn thời gian và có thể bị ngắt (D-009). Món chỉ bị trừ khi dùng đủ thời gian, lúc đó mới có trọn tác dụng, kể cả chữa trạng thái xấu. Hủy (nút hủy cạnh bảng tiến độ, phím X trên PC) hay bị ngắt (chạy nhanh, lăn, bắn, đổi vũ khí) thì giữ nguyên món và không có tác dụng gì. Dùng đồ, thay đạn và lục đồ dùng chung một bảng tiến độ có nút hủy (D-098). Đồ cứu thương có thanh độ bền, nên dùng xong chỉ trừ độ bền, hết độ bền món mới mất (D-112). Đồ ném thì chạm là ném ngay, giữ để ngắm (D-127).
- Đồ ăn và nước là một nhóm (food), gồm cả các món hồi thể lực (D-011). Luật chi tiết của từng nhóm vật phẩm: mục 11.
- Tiền nhặt trong trận chỉ là vật phẩm: chiếm ô, chết thì mất như mọi món khác; mang về bán cho NPC thì mới được cộng vào tài khoản (D-015).
- Đồ nhiệm vụ chiếm ô như đồ thường (D-016).
- Hòm xác của kẻ địch: mỗi món nó mang có một tỷ lệ còn lại, mục balo của hòm vẫn ra đồ loot (D-105, D-159); đồ trong hòm của quái tùy con (D-009). Hòm xác của người chơi: mục 6.

## 6. Rút khỏi trận, chết và mất đồ; đói và khát

### Rút khỏi trận

- Ở PvE điểm rút cố định và luôn mở (riêng Marlow Lake mở 2 điểm mỗi trận, D-103); ở PvP mỗi tổ đội có điểm rút riêng (mục 2) (D-004, D-023).
- Cách rút: đứng trong vùng rút một khoảng thời gian thì tự rút, không cần bấm; thời gian đếm hiện trên màn hình. Trong lúc chờ vẫn di chuyển, đánh và bị đánh như thường; ra khỏi vòng thì phải đợi lại từ đầu (D-010). Thời gian đứng trong vùng rút là thông số tạm (D-053).
- Tìm điểm rút: điểm rút hiện trên mini map (D-010). Luật của mini map: mục 13 (D-025).
- Rút thành công: giữ toàn bộ đồ. Người chơi xuất hiện lại ở bãi xe của căn cứ, đồ nằm nguyên trên người; máu, đói và khát giữ nguyên như lúc rút (D-010, D-012, D-018).
- PvP có đồng hồ: đồng hồ về 0 mà chưa rút thì tính là chết, mất đồ như khi chết (D-023).

### Hết máu, gục và chết

- Đi một mình: hết máu là chết ngay. Đi tổ đội: hết máu thì gục, đồng đội cứu được trong 90 giây; luật này dùng cho cả PvE và PvP (D-023, D-101). Chỉ người chơi còn đồng đội đang đứng mới được gục; lính và quái không gục (D-165). Cứu mất 7 giây, bị bắn khi đang cứu thì vẫn cứu tiếp, cứu xong còn 25% máu. Mỗi người gục tối đa 2 lần trong một trận (D-101). Mỗi người gục chỉ một đồng đội cứu cùng lúc (D-157).
- Khi gục thì không bắn, không dùng đồ và không bò được; gục trong vòng rút thì không rút được (D-101). Người cuối cùng còn đứng mà hết máu thì cả tổ đội chết; ở tổ đội 3 người, hai người gục vẫn sống khi còn một người đứng (D-051, G10; D-157, D-165). Ở PvE, địch bỏ qua người đang gục, người gục không mất máu thêm, và giữ một phím để bỏ cuộc được; cứu dậy thì trạng thái xấu còn nguyên và bị bắn ngay như thường (D-102). Ở PvP không ai kết liễu được người đang gục: họ chỉ chết khi hết giờ cứu, tự bỏ cuộc hoặc không còn đồng đội đứng (D-154, sửa D-023). Đồng đội thấy dấu gục kèm hướng tới chỗ người gục (D-025).
- Chết: mất hết đồ mang theo, trừ vũ khí cận chiến và đồ trong ô an toàn (D-010, D-012); đồ mang theo gồm cả túi đeo ngực và đồ ở các ô dùng nhanh (D-087). Chết mất như nhau ở mọi mức độ (D-014).
- Skin thuộc về tài khoản: chết không mất và không ai lục được. Món có tác dụng mua bằng Robux thì mất và bị lục như đồ thường (D-045).
- Đồ mang mác khóa mang vào trận được nhưng không lục được từ xác người chơi. Đồ nhiệm vụ do NPC giao để mang vào trận thì sau khi chết người chơi ra NPC nhận lại; đồ nhiệm vụ tìm trong map thì mất khi chết, phải tìm lại (D-052, D-074). Đồ mác khóa không thuộc nhiệm vụ, ví dụ đồ khởi đầu và đồ viện trợ, thì khi chết là mất hẳn nếu nằm ngoài ô an toàn, và không vào hòm xác (D-082, D-163). Chết không được cấp lại gói khởi đầu (D-163, thay phần cấp lại của D-012 và D-082).
- Đồ đã mất khi chết không lấy lại được, trừ khi bị một kẻ gian lận đã bị khóa hạ: người đó được trả lại mọi đồ đã mất vì kẻ đó trong 7 ngày gần nhất (7 ngày là số tạm), gửi về hòm nhận đồ (D-012, D-018, D-029, D-064, D-154).
- Xác người chơi: người chết để lại một hòm xác, dùng skin hòm của người chết (D-159). Ở PvP, tổ đội khác lục được mọi thứ người chết đã mất (toàn bộ, trừ vũ khí cận chiến, đồ trong ô an toàn, skin và đồ mác khóa). Không lục được xác đồng đội (D-023, D-037, D-045, D-052). Đồ của đồng đội đã chết hẳn: ở PvP tổ đội khác lục được, ở PvE coi như mất (D-051, G12).
- Sau khi chết: người chơi hiện lại ở bãi xe của căn cứ; máu, đói, khát đầy và mọi trạng thái xấu được xóa (D-043, D-069). Kinh nghiệm kiếm được trong trận vẫn giữ (D-017).
- Người chết hoặc rút trước được chọn xem góc nhìn đồng đội, hoặc rời (D-013).
- Người trắng tay: cầm dao vào map dễ (D-012). Người thua nhiều và cạn đồ được Viện Trợ Chỉ Huy gửi vào hòm nhận đồ (D-163). Gói khởi đầu và viện trợ: mục 7.

### Rời trận và lỗi

- Rời trận từ phía người chơi, dù là thoát game, rớt mạng hay tắt ứng dụng, đều tính là chết, ở mọi chế độ. Không có việc vào lại trận đang chạy (D-035, D-044).
- Rời trận thì để lại xác với đủ đồ như chết thường (D-070, K3).
- Server sập hoặc lỗi của game giữa trận: game không trả đồ mang vào; ai còn trong trận lúc đó mất đồ như khi chết (D-063, sửa D-044). Lỗi của game cũng không trả đồ, như server sập (D-081).

### Màn tổng kết

- Sau mỗi trận có màn tổng kết: số địch đã hạ, giá trị đồ mang về nếu sống, cấp độ, thanh kinh nghiệm và lượng kinh nghiệm kiếm được ghi theo từng nguồn, ví dụ “giết 10 địch x 10 xp” (D-010, D-017).
- Ở PvP, kinh nghiệm từ việc hạ người chơi tổ đội khác hiện thành một dòng riêng (D-056).

### Đói và khát

- Có thanh đồ ăn và thanh nước. Hai thanh tụt theo thời gian, chỉ khi đang ở trong trận, ở cả PvE và PvP; ở căn cứ hai thanh đứng yên (D-011, D-046).
- Hết một trong hai thanh thì thể lực tiêu hao gấp đôi. Hết cả hai thanh thì mất máu dần (D-011).
- Hồi bằng đồ ăn uống. Mỗi món hồi một kiểu tùy thiết kế: đói và khát, khát và thể lực, hoặc chỉ thể lực (D-011); có thêm món hồi cả đói lẫn thể lực (D-112).
- Về căn cứ thì hai thanh giữ nguyên như lúc rút, người chơi tự ăn uống cho đầy; chết thì về đầy (D-018, D-043).
- Tốc độ tụt của hai thanh, tốc độ mất máu khi cạn cả hai và lượng hồi của từng món là thông số tạm (D-011).

## 7. Căn cứ, kho đồ và mang đồ vào trận

### Căn cứ trú ẩn

- Mọi người chơi ở chung một căn cứ trú ẩn. Rút khỏi trận hay chết thì xuất hiện lại ở bãi xe của khu xuất phát (D-012, D-018, D-043).
- Mở game là vào thẳng căn cứ, không có menu chính riêng (D-027). Người mới xuất hiện lần đầu cạnh NPC nhiệm vụ khởi đầu (D-018). Người đã chơi vào game lại thì hiện trong phòng riêng (D-089).
- Các khu của căn cứ: khu thương nhân, khu nhận nhiệm vụ, khu y tế, quán rượu, khu tập bắn chung, khu xuất phát (bãi xe) và thang máy lên phòng riêng. Bố cục và các NPC: mục 10 (D-012, D-015, D-018). Căn cứ đầu tiên tên Cửa Hầm, mặt bằng theo phương án B (16B): tách làn xe và lối đi bộ ở cổng Nam, thêm lối sau chợ, 32 quầy, bãi xe là điểm về duy nhất (D-172).
- Sảnh chung của căn cứ không có bàn chế tạo; bàn nằm trong phòng riêng (D-018). Ở căn cứ chỉ rút súng và bắn được trong khu tập bắn, bắn vào bia; ngoài khu đó không ai rút súng được (D-089, D-214). Trong khu, mỗi khẩu dùng một băng tập riêng, đầy đạn: bắn vẫn vơi, nạp không giới hạn và không lấy đạn trong túi. Băng đạn thật được cất nguyên, ra khỏi khu thì số đạn và loại đạn y như lúc vào (D-214). Ở căn cứ không vứt đồ ra đất và không có rương đồ rơi; có thùng rác, bỏ món vào là món bị xóa hẳn (D-089). Ở căn cứ chạy nhanh và lăn không tốn thể lực, thanh thể lực ẩn; thời gian chờ giữa hai lần lăn và đi chậm khi quá tải giữ nguyên (D-097).

### Phòng riêng

- Mỗi người chơi có một phòng trú ẩn riêng, là nhà của họ. Vào phòng bằng thang máy của căn cứ: bấm F thì hiện danh sách các phòng mình có quyền vào, gồm phòng của mình và phòng của bạn (D-012). Bạn bè Roblox đang ở cùng căn cứ thấy phòng của nhau trong danh sách này và vào chỉ nhìn; người không phải bạn bè thì chủ phòng mời từng người (D-089). Phòng của team thuộc phần clan, để sau khi game hoàn chỉnh.
- Mời vào phòng khác với mời vào team. Người chỉ được mời vào phòng mặc định chỉ nhìn (D-012).
- Rương của ai thì chỉ mở được khi đứng trong phòng người đó. Phòng của người khác chỉ vào được khi chủ phòng đang online và ở cùng căn cứ (D-012).
- Phòng mặc định có sẵn 1 rương kho, 1 bàn chế tạo và 1 giường. Phòng dạng lưới ô, người chơi tự sắp xếp; nâng cấp được cho rộng hơn (D-018). Phòng có 5 bậc, nâng chỉ tốn tiền và giữ nguyên đồ đã đặt; cỡ lưới tạm 6×5, 7×6, 8×7, 9×8, 10×9 (D-156). Chi tiết: [Phòng riêng](GD4/co-che-phong-rieng.md).
- Giường: bấm nằm nghỉ thì nhân vật nằm xuống giường (D-181), máu và thể lực hồi từ từ, đổi lại mất thời gian chờ (D-018). Giường có 3 cấp, nâng bằng vật liệu trong menu xây dựng; cấp cao hồi nhanh hơn (tạm 3, 6, 12 máu mỗi giây) và không chữa trạng thái xấu (D-149).
- Giá treo bộ đồ: cất nguyên một bộ đồ và mặc lại nhanh (D-018). Giá giữ đồ thật; bấm mặc là đổi cả bộ đang mặc với bộ trên giá (D-089).
- Hòm nhận đồ: nơi game gửi đồ cho người chơi, gồm đồ trả lại khi bị kẻ gian lận hạ, thưởng nhiệm vụ lúc balo đầy, món giới hạn, và đồ ở các ô thêm khi hết hạn thuê ô an toàn VIP. Hòm không giới hạn số ô; người chơi chỉ lấy đồ ra, không tự cất đồ vào (D-018, D-059, D-070). Hòm còn nhận Viện Trợ Chỉ Huy (D-163), đồ dư khi đổi rương 30 ô sang 15 ô (D-139), phần dư khi chế đồ (D-145) và đồ trao đổi không vừa balo (D-150). Khi hòm có đồ, HUD căn cứ hiện chấm đỏ kèm số món, và có báo ngắn lúc đồ tới (D-156).
- Các loại bàn và việc chế tạo: mục 10.

### Kho đồ: rương kho

- Kho là rương kho đặt trong phòng riêng. Rương chế bằng vật liệu mua hoặc nhặt được (D-012, D-018). Có hai loại: rương thường 15 ô và rương tốt 30 ô, cùng chiếm 2 × 1 ô sàn; chế mới hoặc nâng rương cũ ngay trong menu xây dựng của phòng. Mốc tạm: chế rương thường tốn cỡ một trận đồ rẻ rút thành công, nâng lên rương tốt cỡ ba đến bốn trận (D-139). Chi tiết: [Rương kho](GD4/kinh-te/ruong-kho.md).
- Rương giới hạn bằng số ô. Ô giống hệt balo: mỗi món một ô, đạn và các món xếp chồng theo luật của balo. Rương khác nhau ở số ô; rương đầy thì không cất thêm được (D-012, D-018).
- Mở rộng kho bằng cách chế loại rương tốt hơn hoặc chế thêm rương. Luật không giới hạn số rương, nhưng rương chiếm ô trên lưới phòng nên số rương bị diện tích phòng giới hạn (D-012, D-018). Gói mở rộng chỗ chứa bán bằng Robux nới rộng lưới ô của phòng, nên đặt được thêm rương (D-028, D-077); gói này chưa được xem lại sau khi phòng có 5 bậc nâng bằng tiền (D-156), xem câu hỏi còn mở số 9.
- Sau khi rút, đồ nằm nguyên trên người; phải về phòng cất vào rương kho thì mới giữ được. Thoát game khi đang ở ngoài trận thì đồ trên người giữ nguyên (D-012).

### Chuẩn bị đồ trước trận

- Người chơi tự soạn đồ trước trận (D-012).
- Gói khởi đầu: quà một lần của nhiệm vụ đầu tiên. Hồ sơ mới tự nhận nhiệm vụ đầu, gặp NPC nhiệm vụ khởi đầu để hoàn thành và nhận đủ gói (D-012, D-163). Đồ trong gói là đồ kém, mang mác khóa: không bán, không trao đổi, không tháo ra vật liệu, không vứt cho người khác nhặt (D-012, D-015, D-066, D-163).
- Chết không được cấp lại gói. Luật cũ (quyền nhận bật lại sau mỗi lần chết, nhận gói mới thì thu lại bộ cũ) đã bỏ ngày 31/12/2026 (D-163; thay phần cấp lại của D-012, D-051 G1, D-066 và D-082).
- Viện Trợ Chỉ Huy: người chơi thua nhiều trận gần đây, thiếu khả năng chiến đấu và thiếu tài sản thì được game tự gửi một bộ đồ cố định vào hòm nhận đồ khi về căn cứ. Đồ viện trợ cũng mang mác khóa. Điều kiện, khoảng chờ giữa hai lần và nội dung bộ đồ là số tạm ở [Quà khởi đầu và Viện Trợ Chỉ Huy](GD4/vien-tro-khoi-dau.md) (D-163).
- Người trắng tay: cầm dao vào map dễ (D-012), hoặc dùng bộ viện trợ nếu đủ điều kiện (D-163).
- Yêu cầu tối thiểu và giới hạn cấp đồ khi vào trận: mục 9.

### Ô an toàn

- Ô an toàn là một ngăn riêng nằm dưới balo trong phần đồ trên người, như ảnh tham khảo của Tuán. Mặc định 2 ô (2x1) (D-012).
- Mỗi ô một món; món xếp chồng thì một chồng là một ô, nên một ô giữ được một chồng đầy như ô balo (D-012, D-058).
- Không chứa bất kỳ món trang bị nào: vũ khí, giáp, balo, túi đeo ngực (D-020, D-037, D-087). Mũ đặc biệt và đèn, hai thứ từng nằm trong danh sách này, đã bỏ khỏi game (D-114, D-117). Chứa được đạn và đồ sửa giáp (D-012, D-055), và sách kinh nghiệm (D-151). Đồ nhiệm vụ không cất được vào ô an toàn: phải nằm trong balo, để người chơi buộc phải rút thành công (D-158).
- Chết vẫn giữ đồ trong ô an toàn (D-012).
- Giới hạn trên về cấp khi vào trận xét cả đồ trong ô an toàn (D-067).
- Ngoài ô mặc định, loại nhiều ô hơn duy nhất là ô an toàn VIP; không có loại lớn hơn nào khác (D-012, D-076). Ô an toàn VIP có được qua nhiệm vụ, phần thưởng, hoặc mua bằng Robux; loại mua bằng Robux có loại mua một lần giữ mãi và loại thuê theo thời hạn (D-018, D-028, D-036).
- Hết hạn thuê ô an toàn VIP thì đồ ở các ô thêm chuyển về hòm nhận đồ, làm lúc người chơi đang ở căn cứ (D-070, K1).
- Số ô của ô an toàn VIP, cùng thời hạn của loại thuê, là thông số tạm (D-053, D-076).

## 8. Tổ chức một trận

### Tổ đội

- Tổ đội trận chỉ có ở bảng điều khiển khi chọn map và trong trận. Mỗi lần đi là một tổ đội hoặc đi một mình (D-013). Team căn cứ (clan) là loại đội khác, để sau khi game hoàn chỉnh.
- Số người tối đa của tổ đội theo mức độ: dễ 2 người, thường và khó 3 người (D-013, D-102, D-157). Luật gục và cứu cho 3 người: mục 6 (D-157).
- Trưởng tổ đội quyết định. Quyền trưởng trao lại được cho người khác; trưởng thoát game thì quyền tự chuyển cho người còn lại (D-013).
- Mời vào tổ đội từ danh sách bạn bè và từ những người đang ở cùng căn cứ. Chỉ mời tay, không ghép tự động (D-013). Lời mời hết hạn sau 30 giây (D-101).
- Tên căn cứ chính là tên phòng server, dùng để bạn bè tìm và vào đúng căn cứ của nhau; vì server Roblox không có tên sẵn nên game tự đặt tên cho từng căn cứ. Mời một người bạn đang ở căn cứ khác thì khi nhận lời họ được chuyển sang căn cứ của người mời (D-013).
- Hết trận, tổ đội giữ nguyên và về cùng căn cứ với trưởng. Người về trước phải chờ đồng đội về mới vào trận mới, hoặc rời tổ đội để đi một mình (D-013, D-102).

### Vào trận

- Vào trận từ khu xuất phát của căn cứ: một bãi xe địa hình đứng đợi, phong cách tận thế, sinh tồn. Tới nơi bấm nút thì hiện bảng điều khiển (D-013). Ở game Dev, nút Đi raid đưa sang place Marlow Lake với map Hồ Marlow mới, map08_new (D-146).
- Chọn map, mức độ và chế độ (PvE hoặc PvP) trong bảng điều khiển; chơi một mình cũng qua đúng bảng này (D-002, D-003, D-013).
- Có bước sẵn sàng, hiển thị trong bảng điều khiển (D-013).
- Một thành viên không đủ điều kiện của map (mục 9) thì cả tổ đội không được vào (D-013).
- Không ai vào giữa trận (D-003, D-013). Người đã rời trận không vào lại được, vì rời trận tính là chết (D-035, D-044).

### Trận PvE

- Mỗi tổ đội, hoặc người đi một mình, chơi trong một trận riêng (D-003, D-023, D-037, D-054).
- Không giới hạn thời gian (D-003). Thứ đẩy người chơi rời trận là kẻ địch và đồ hữu hạn, đói và khát (D-008, D-011, D-014, D-117).

### Trận PvP

- Nhiều tổ đội chung một trận: cùng map, cùng quái và lính như PvE, có thêm các tổ đội người chơi. Số tổ đội trong một trận là thông số của từng map (D-023, D-037).
- Ghép trận chỉ theo map, mức độ và chế độ; không ghép thêm theo giá trị trang bị hay thành tích. Trần và sàn của map là bộ lọc về đồ (D-023).
- Người đi một mình và tổ đội 2 người chung một hàng chờ (D-023).
- PC và điện thoại ghép tách hẳn: PC chỉ gặp PC, điện thoại chỉ gặp điện thoại. Tổ đội có một người PC và một người điện thoại không vào PvP được, chỉ chơi PvE cùng nhau (D-027, D-029, D-037).
- Mọi tổ đội vào cùng lúc rồi trận đóng; không có tổ đội vào muộn. Hàng chờ không đủ số tổ đội của map thì chờ hết một khoảng, rồi trận mở với số tổ đội đang có, kể cả khi chỉ có một tổ đội (D-023).
- Trong lúc chờ ghép, người chơi đi lại và mua bán trong căn cứ như thường và hủy chờ được bất cứ lúc nào; đủ người thì được đưa vào trận (D-060). Phải đứng ở bãi xe mới bật Sẵn sàng được; đã vào hàng chờ thì đi lại tự do (D-154). Đồ được tính là đồ đang mang lúc được đưa vào trận: lúc đó game xét lại điều kiện của map, và một thành viên không đủ thì cả tổ đội rời hàng chờ (D-013, D-073).
- Có đồng hồ đếm ngược, mọi tổ đội đều thấy. Đồng hồ về 0 mà chưa rút thì tính là chết (D-003, D-023; D-051, G8).
- Các luật khác của PvP (xác người chơi, điểm rút riêng, thông tin về tổ đội khác): mục 2, mục 6 và mục 12.

## 9. Độ khó và giới hạn mang đồ

### Mức độ

- Ba mức độ: dễ, thường, khó. Mỗi map có những mức nào là tùy thiết kế của map đó, thường khoảng 2 mức (D-014).
- Mức độ chỉ là nhãn xếp loại. Mỗi map có bộ thông số riêng cho quái và cho đồ, làm tay khi thiết kế map, rồi xếp vào mức phù hợp theo mức độ và cảm nhận. Cân bằng giữa các map làm lúc thiết kế và triển khai map (D-014).
- Map và mức độ không phải mở khóa (D-014).
- Đi tổ đội hay một mình thì map vẫn thế. Quái, số điểm quái và một số thứ khác ngẫu nhiên theo thiết kế từng map (D-014).
- Chết mất như nhau ở mọi mức độ (D-014).

### Giới hạn mềm của PvE

- PvE không có đồng hồ. Thứ ép người chơi rời trận là kẻ địch và đồ hữu hạn, đói và khát. Ngoài những thứ đó, PvE không có giới hạn mềm nào khác. Ban đêm và việc kẻ địch mạnh dần sau mỗi đêm đã bỏ (D-003, D-008, D-011, D-014, D-117).

### Yêu cầu tối thiểu và giới hạn khi vào trận

- Map mức dễ không có yêu cầu tối thiểu và không có sàn giá trị trang bị, chỉ có trần. Người trắng tay vẫn cầm dao vào map dễ được (D-012, D-014, D-034).
- Map cao yêu cầu cấp giáp tối thiểu và giá trị trang bị tối thiểu (D-014).
- Giới hạn về cấp: đồ mang vào có cả giới hạn trên và giới hạn dưới về cấp. Chỉ giáp, đạn và đồ sửa giáp có cấp nên chỉ ba loại này bị xét; súng không có cấp nên không bị xét về cấp (D-014, D-020). Giới hạn dưới chỉ xét giáp thân đang mặc, không mặc giáp là không đạt (D-102). Giới hạn trên xét mọi món có cấp, cả đồ trong ô an toàn (D-067). Đồ nhặt trong trận được vượt giới hạn trên (D-014).
- Giá trị trang bị tính bằng giá NPC mua lại, trên một nhóm món: súng, giáp, vật đội đầu, balo, túi đeo ngực. Vũ khí cận chiến, đạn, đồ sửa giáp và đồ y tế không tính (D-020, D-048, D-087). Đèn đã bỏ khỏi game nên không còn trong nhóm này (D-117).
- Sàn giá trị chỉ tính đồ đang mặc và cầm. Trần giá trị tính mọi món của nhóm trên mang vào trận, dù đang cầm hay nằm trong balo hoặc ô dùng nhanh (D-020, D-048, D-087). Mức trần đặt sao cho súng xịn không mang vào nổi map dễ, dù không mặc gì khác (D-020).
- Món đã mòn có giá NPC mua lại thấp hơn (mục 11), nên giáp mòn có thể làm hụt sàn của map cao (hệ quả ghi ở D-020).
- Một thành viên không đủ điều kiện thì cả tổ đội không vào được (D-013). Ở PvP, trần và sàn của map là bộ lọc về đồ khi ghép trận (D-023).

### Nguồn sáng

- Game không còn nguồn sáng của người chơi, vì không còn ban đêm: bỏ đèn pin, đèn gắn súng, mũ có đèn và chế độ nhìn đêm của mũ, cùng các luật đi kèm (đèn có độ bền, cầm đèn thì không dùng được súng, bật đèn làm lộ vị trí) (D-117, D-118; sửa D-014, D-020, D-057, D-083, D-087, D-116).
- Mũ đặc biệt không còn. Ô đội đầu chỉ dành cho giáp đầu (D-114, D-117).

## 10. NPC, mua bán, nhiệm vụ, tiến trình và chế tạo

Phần team căn cứ (clan) của mục 10 để sau khi game hoàn chỉnh, không nằm trong bản này.

### Bố cục căn cứ và NPC

- Rút khỏi trận thì xuất hiện lại ở bãi xe của khu xuất phát. Các khu xếp theo vòng đi sau mỗi trận: bãi xe, khu thương nhân với NPC thu mua, thang máy lên phòng riêng, rồi quay lại bãi xe (D-018, D-144). Khu nhiệm vụ nằm sát lối đi này. Quán rượu và khu tập bắn ở vòng ngoài (D-018).
- Sáu NPC thương nhân (sáu quầy bán): vũ khí, nhu yếu phẩm, đồ y tế, trang bị, vật liệu, đồ linh tinh (D-012, D-039), và đúng một NPC thu mua riêng (D-144).
- Khu y tế có NPC bán đồ y tế và NPC chữa trị đứng chung. Chữa ở NPC chữa trị mất tiền (D-018). NPC chỉ chữa máu và trạng thái xấu, chọn lẻ từng mục hoặc chữa tất cả, chữa tức thì; giá bằng 70% giá món chữa tương ứng ở quầy, làm tròn lên (D-021, D-149). Số tạm đang dùng: chảy máu 28, gãy xương 34, đau và choáng 34, vết thương nặng 168, hồi máu 1,5 tiền mỗi HP. Chi tiết: [Khu y tế](GD4/khu-y-te.md).
- NPC nhiệm vụ khởi đầu phát gói khởi đầu (D-012). Người mới xuất hiện lần đầu cạnh NPC này (D-018).
- Chủ quán rượu giải thích cách giao dịch và phí, không bán hàng (D-018).
- NPC sự kiện giữ các món giới hạn kiểu kỷ niệm hoặc theo mùa, tách khỏi sáu thương nhân (D-018).
- NPC gọi theo nghề, nhìn là biết bán gì hay làm gì; không có tên riêng, tính cách hay lời thoại (D-189). Cả 11 NPC dùng thân khối Roblox như người chơi và mặc đồ nghề theo [bảng đã duyệt](model/npc-can-cu.png); NPC sự kiện đổi đồ theo mùa (D-190).
- Chỗ đứng trong căn cứ 16B theo [bảng vị trí](GD4/npc-vi-tri.jpg), cách 1 (D-213): NPC vũ khí và NPC trang bị ở phòng súng và phòng giáp trong hầm; nhu yếu phẩm, vật liệu, linh tinh và thu mua tụm ở góc trái khu chợ; NPC sự kiện đứng giữa khu sự kiện.
- Ngoài 11 NPC có chức năng, căn cứ có 161 người ngoại cảnh thuộc 30 kiểu: chỉ huy, lính gác và tuần tra, người bán ở quầy trang trí, thợ, dân cư và gia đình, ở cả ngoài trời và trong hầm; 23 người trong số đó đi lại theo tuyến (D-217). Họ không có phím F. Hình: [20 kiểu](model/npc-ngoai-canh.png), [10 kiểu dân cư](model/npc-dan-cu.png).
- NPC ở quầy đứng bên trong quầy, người chơi chỉ tới được trước quầy. Phím F chỉ hiện khi đứng phía trước NPC, trong khoảng cho phép (14 stud, TẠM) và camera nhìn vào NPC (D-211).
- Không có NPC sửa đồ hay NPC chế đồ, vì hai việc đó làm ở bàn (D-018).
- Nhiệm vụ lên mức quen thuộc của mỗi thương nhân là bài dạy về nhóm hàng của NPC đó. Bảng ghép NPC với bài dạy nằm ở tài liệu Đề xuất bàn, trạm, khu và NPC của căn cứ, mã N1 (D-018).

### Tiền

- Game có một loại tiền, là một con số trong tài khoản. Tiền đến từ bán đồ, làm nhiệm vụ và mua bằng Robux (D-015, D-028, D-037).
- Tiền nhặt trong trận chỉ là vật phẩm: chiếm ô, chết thì mất, mang về bán cho NPC mới được cộng vào tài khoản (D-015).

### Mua bán với NPC

- Chỉ NPC thu mua mới mua đồ của người chơi; cả sáu quầy, kể cả quầy Linh Tinh, chỉ bán (D-144; sửa D-015, D-037). Mua qua giỏ hàng, bán qua ngăn tạm, có đường trả đồ (D-144). Chi tiết: [NPC bán và thu mua](GD4/kinh-te/npc-ban-va-thu-mua.md).
- Món NPC bán ra có giá gấp đôi giá NPC mua lại món đó; mức gấp đôi là số mặc định, chỉnh được trong menu dev (D-015, D-136, D-137). Người chơi mua bán với NPC theo giá cố định, không mất phí (D-015).
- Hàng có sẵn, không giới hạn số lượng; riêng một vài món là hàng giới hạn kiểu kỷ niệm hoặc theo mùa (D-015).
- Hàng thường bậc 1 đến 5 mở ngay, không khóa theo quan hệ. Quan hệ chỉ mở hàng đặc biệt và hàng sự kiện; món chưa mở ghi là khóa (D-144, D-164; sửa D-015). Có ba mức quan hệ: xa lạ, quen thuộc, tin tưởng, tính riêng cho từng NPC; lên mỗi mức chỉ cần làm 1 hoặc 2 nhiệm vụ ngắn (D-015).
- Đồ có cấp (giáp, đạn, đồ sửa giáp): NPC bán tới cấp 5. Cấp 6 có qua nhiệm vụ chuyên biệt hoặc tự chế. Cấp 7 cực hiếm; các trường hợp có đồ cấp 7 để khi làm map và nhiệm vụ. NPC không bán ra cấp 6 và cấp 7 nhưng vẫn mua lại (D-015, D-020, D-054). Luật bán tới cấp 5 chỉ áp cho ba loại có cấp này; balo, đồ y tế và các món chỉ có bậc thì NPC có thể bán cả bậc 6 và 7 (D-075).
- NPC vũ khí bán đủ mọi khẩu súng, không khóa theo quan hệ. Súng tốt chỉ bị chặn bởi giá và trần giá trị của map (D-047, D-144).
- NPC bán đủ cấp 1 đến 5 của nhóm hàng mình, mở ngay (D-138, D-144). NPC vũ khí bán cả đồ ném tự chế, giá đắt để tự chế mới lợi (D-138).
- Đạn mua bán được từng viên. Mua đủ 10 viên tính giá gói, viên lẻ làm tròn lên; NPC thu mua làm tròn xuống trên tổng số viên cùng mã trong khay (D-160).
- Tự chế thường rẻ hơn mua 1/4, có món tới 2/4. Giá từng món, hàng của từng NPC và công thức chế nằm ở [Mạng lưới đồ vật](GD4/kinh-te/bang-gia.md), đang là bản thử (D-137, D-138).
- Thẻ món ghi giá bán và danh sách vật liệu tháo ra, không quy vật liệu ra tiền (D-137).
- Mọi món đều bán được cho NPC, trừ đồ mang mác khóa. Đồ mác khóa, ví dụ đồ khởi đầu, không bán được và không trao đổi được giữa người chơi (D-015).
- Món đã mòn bán cho NPC thì giá giảm theo độ bền còn lại và độ bền tối đa còn lại; mức giảm là thông số tạm (D-020, D-053).

### Giao dịch giữa người chơi

- Diễn ra ở quán rượu: ngồi vào bàn trao đổi và giao dịch với người ngồi đối diện (D-015). Quán có 6 bàn, mỗi bàn hai ghế đối diện. Bấm ở ghế trống thì ngồi xuống: nhân vật ngồi im, cất súng, không dùng đồ, góc nhìn vẫn xoay được. Hai ghế đều có người thì bảng giao dịch mở cho cả hai; một người đứng dậy, bấm Hủy, thoát hay chuyển vào trận thì bảng đóng, đồ trả về cả hai, người còn lại ngồi chờ. Giao dịch xong vẫn ngồi để đổi tiếp. Chỉ phím F hoặc nút Đứng dậy mới đứng lên (D-181).
- Kiểu bày sạp: mỗi bên tự đặt đồ hoặc nhập tiền lên bàn. Đổi đồ lấy đồ hoặc đồ lấy tiền. Không còn cho không một chiều: giá trị hai bên, tính bằng giá NPC mua lại cộng tiền mặt, chênh nhau không quá 30% (D-150, sửa D-015). Mỗi bên tối đa 8 ô, xếp 4 × 2, súng lớn chiếm 2 ô (D-178), và chỉ đặt đồ từ balo; đồ nhận vào balo, không vừa thì tới hòm nhận đồ. Cả hai cùng xác nhận thì đếm ngược 5 giây rồi giao dịch xong (D-015, D-150). Chi tiết: [Giao dịch ở quán rượu](GD4/giao-dich-quan-ruou.md).
- Đổi gì trên bàn thì xác nhận của cả hai bị xóa và đếm ngược bị hủy, phải bấm lại (D-070, K2; D-150).
- Đồ cấp 6 và cấp 7 trao đổi được. Đồ tự chế bán và trao đổi như đồ thường. Món mua bằng Robux giao dịch được như đồ thường (D-015, D-018, D-028).
- Phí 5% trên tổng giá trị của cả hai bên, tính theo giá NPC mua lại, chia đôi và trừ vào tiền tài khoản của cả hai, tối thiểu 1 tiền mỗi bên, nên cả hai bên bắt buộc phải có tiền trong tài khoản (D-015, D-150). Món không có giá NPC mua lại, như skin mua bằng Robux, được gán một giá riêng chỉ để tính phí (D-062).
- Người chơi bị Roblox chặn giao dịch món trả tiền không dùng được bàn trao đổi (D-065). Trong trận họ vẫn thả và nhặt đồ như mọi người, vì việc thả đồ trong trận không tính là trao đổi (D-072). Game kiểm tra cờ cho phép của từng người trước khi cho giao dịch (D-028).

### Nhiệm vụ

- Ở tầng game chỉ có khung. Mỗi nhiệm vụ tự khai báo người giao, kiểu, điều kiện nhận, mất hay giữ tiến độ khi chết, làm một lần hay lặp lại, gắn map hay không, luật cho đồ nhiệm vụ và phần thưởng; riêng đồ nhiệm vụ khi chết theo luật chung cho mọi nhiệm vụ (D-074). Nội dung từng nhiệm vụ làm khi thiết kế NPC và map (D-016, D-042).
- Ai giao nhiệm vụ là tùy thiết kế của từng NPC. Mọi nhiệm vụ nhận và trả ở một Bảng Nhiệm vụ chung, chia tab theo NPC; không mở ở quầy bán (D-148, sửa chỗ nhận của D-016). Kiểu nhiệm vụ: hạ địch, tìm đồ mang về, đến một khu trên map, và các kiểu tương tự (D-016).
- Không giới hạn số nhiệm vụ nhận cùng lúc. Có loại làm một lần và loại lặp lại để farm; nhiệm vụ lặp làm mới theo Ngày và Tuần, tính giờ UTC (D-148). Có nhiệm vụ gắn với map, có nhiệm vụ không phụ thuộc map (D-016).
- Chuỗi nhiệm vụ đầu dạy người chơi các cơ chế cơ bản của game (D-016).
- Phần thưởng có đủ năm loại: tiền, đồ, kinh nghiệm, mức quan hệ với NPC, mở khóa hàng (D-016). Thưởng nhiệm vụ lúc balo đầy được gửi về hòm nhận đồ (D-018).
- Đi tổ đội thì tiến độ tính riêng từng người (D-016).
- Khu nhiệm vụ trên map: ai cũng vào được (D-016); dấu của vùng chỉ hiện với người đang nhận nhiệm vụ đó, trên màn hình và trên bản đồ (D-025, D-158). Vùng có hai kiểu: thăm dò (đứng trong vùng) và đặt đồ (giữ nút, bị ngắt khi chạy, lăn, bắn); đứng 3 giây và giữ 3 đến 5 giây là số tạm (D-158). Chi tiết: [Nhiệm vụ trên map](GD4/co-che-nhiem-vu-map.md).
- Đồ nhiệm vụ chiếm ô như đồ thường (D-016) và không cất được vào ô an toàn (D-158). Mục tiêu thu thập trong trận và mục tiêu nộp đồ là hai loại mục tiêu riêng (D-148). Khi người chơi chết: đồ nhiệm vụ do NPC giao để mang vào trận thì người chơi ra NPC nhận lại; đồ nhiệm vụ tìm trong map thì mất, phải tìm lại. Đây là luật chung cho mọi nhiệm vụ; trước đó D-016 để từng nhiệm vụ tự khai báo đồ nhiệm vụ cất được hay mất (D-052, D-074).
- Nhiệm vụ chuyên biệt (để có đồ cấp 6) thường do NPC trang bị hoặc NPC vũ khí giao khi người chơi đạt điều kiện. Điều kiện có nhiều loại, ví dụ đạt mức tin tưởng hoặc đã làm hơn 5 nhiệm vụ của NPC đó (D-016, D-039).
- Có bảng theo dõi nhiệm vụ hiển thị tiến độ; mở ra thì xem được chi tiết và toàn bộ nhiệm vụ đang nhận (D-016). HUD ghim tối đa 1 nhiệm vụ, thu gọn được, có nút mở bảng đang nhận (D-148). Chi tiết: [Nhiệm vụ](GD4/nhiem-vu.md).
- PvP có nhiệm vụ riêng (D-023).

### Kinh nghiệm, cấp độ và kỹ năng

- Kinh nghiệm đến từ hạ địch, rút lui an toàn và nhiệm vụ. Hạ người chơi tổ đội khác ở PvP cho kinh nghiệm như hạ lính và quái (D-017, D-056). Lượng kinh nghiệm của từng nguồn là số tạm ở [Kinh nghiệm và kỹ năng](GD4/kinh-nghiem-ky-nang.md) và [Kẻ địch](GD5/ke-dich.md) (D-151, D-152).
- Có một số vật phẩm cho kinh nghiệm, ví dụ sách kinh nghiệm. Sách kinh nghiệm là vật phẩm như mọi vật phẩm khác: có thể mua, nhận hoặc được thưởng (D-017). Sách có 3 bậc, chỉ dùng ở căn cứ, dùng tức thì; chết thì mất, cất được vào ô an toàn (D-151).
- Đồ tăng tốc (bán bằng Robux) là món tăng kinh nghiệm nhận được trong một khoảng thời gian; mức tăng và thời gian chưa có con số (D-028, D-050).
- Chết thì kinh nghiệm kiếm được trong trận vẫn giữ (D-017).
- Lên cấp thì có điểm kỹ năng, người chơi tự cộng vào cây kỹ năng. Điểm không đủ để mở hết cây nên người chơi phải chọn hướng; điểm đã cộng thì rút ra cộng lại được (D-017); việc cộng lại làm ở căn cứ và tốn tiền trong game, phí tạm 200 tiền mỗi điểm (D-151). Cây kỹ năng chỉ mở và cộng điểm ở căn cứ: phím K trên máy tính, nút tròn cạnh ô nhiệm vụ trên điện thoại, nút có số điểm chưa cộng (D-193).
- Cây kỹ năng tác động tới nhiều yếu tố và chỉ số nhưng chỉ tăng vừa đủ, không gây cảm giác quá mạnh. Chỉ số từ cây kỹ năng giữ nguyên trong PvP (D-017, D-024). Cây chia 3 nhánh: Chiến đấu, Sinh tồn và Cơ động, Lục đồ và Kinh tế. Hiện mới có khung; nội dung cây làm sau (D-017, D-151).
- Cấp độ người chơi không làm điều kiện cho việc gì. Có cấp độ tối đa; con số đó là thông số tạm (D-017, D-053).
- Kỹ năng không bị tụt, không bị mất. Tiến trình giữ mãi, không đặt lại (D-017). Không bao giờ xóa kho đồ và cấp độ của người chơi (D-029).
- Danh hiệu, huy hiệu và bảng xếp hạng thuộc phần này; PvP có danh hiệu và bảng xếp hạng riêng (D-017, D-023). Chi tiết của chúng cùng các ý về sưu tầm và khoe thành tích để sau (D-017).
- Màn tổng kết sau trận: mục 6.

### Bàn và chế tạo

- Bàn nằm trong phòng riêng; sảnh chung của căn cứ không có bàn (D-018).
- Các loại bàn: bàn chế tạo (rương, đồ linh tinh), bàn vũ khí (vũ khí, đạn), bàn y tế (đồ y tế), bàn trang bị (giáp, các món trang bị và đồ sửa giáp), bếp (đồ ăn, nước), bàn nâng cấp, và trạm tách đồ, còn gọi là trạm thu hồi (D-018, D-055). Bếp và bàn trang bị là bàn riêng, không gộp vào bàn chế tạo (D-018).
- Bàn có 3 cấp, mỗi loại một bàn mỗi phòng, dựng và nâng trong chế độ Xây dựng ngay trong phòng 3D. Cấp 2 cần cấp phòng và vật liệu cỡ 3 đến 4 trận đồ rẻ. Cấp 3 cần cấp phòng cao hơn, thêm cỡ 8 đến 10 trận và một nhiệm vụ riêng: chế ba món khác nhau từ công thức vừa mở ở cấp 2, tính từ lúc nhận nhiệm vụ (D-018, D-145). Bàn cấp 2 cần phòng bậc 2, bàn cấp 3 cần phòng bậc 4 (D-176). Riêng Bàn Chế Tạo hoãn cấp 3 vì chưa có công thức cấp 2 để làm nhiệm vụ (D-161).
- Vật liệu chế lấy từ balo và kho; thành phẩm vào balo, phần dư vào hòm nhận đồ (D-145). Chi tiết: [Bàn chế](GD4/kinh-te/ban-che.md). Trên điện thoại bảng chế có bố cục riêng: danh sách một cột và nguyên liệu ghi “đang có / cần” (D-182).
- Bàn Nâng Cấp giữ dạng khung để mở rộng sau; nó dùng để nâng cấp cái gì thì chưa thiết kế (D-018, D-156).
- Sửa đồ ở đúng bàn của nhóm đồ đó. Sửa giáp và mũ tại Bàn trang bị bằng tiền cũng được; khi đó độ bền tối đa tụt bằng một nửa so với tự sửa bằng bộ sửa (D-156). Tháo đồ ở trạm tách đồ (D-018). Đồ khởi đầu không tháo được (D-066).
- Chế được: rương (trong menu xây dựng, D-139), vũ khí, giáp, đạn, đồ y tế, đồ ăn, đồ linh tinh (D-018), và đồ sửa giáp cùng túi đeo ngực ở bàn trang bị (D-055, D-087).
- Một số món cần bản vẽ, ví dụ vũ khí. Bản vẽ học một lần là mở công thức vĩnh viễn, học xong thì mất bản vẽ; về sau chế chỉ tốn vật liệu. Luật này áp cho cả bản vẽ của 20 khẩu súng (D-162, thay luật mỗi lần chế tốn một bản vẽ của D-018). Phần lớn món cơ bản có sẵn công thức (D-018).
- Vật liệu đến từ nhặt, mua và tháo đồ. Chế xong ngay, không phải chờ. Chế đồ cấp 6 chỉ cần thêm vật liệu cấp cao (đồ hiếm) (D-018).
- Luật giá để không có vòng tiền vô hạn: giá NPC mua lại một món chế ra không vượt tổng giá mua vật liệu của nó; vật liệu tháo ra từ một món không đáng giá hơn giá mua món đó (D-018, D-041).

## 11. Vật phẩm chi tiết

### Phần 1: Cấp đồ, giáp, đạn đấu với giáp

- Vai trò của cấp: người mang đồ cấp thấp gặp địch mang đồ cấp cao thì bất lợi rõ, nhưng bắn giỏi vẫn thắng được (D-019).
- Hệ giáp và đạn dễ hiểu ở đồ cấp thấp, chiều sâu mở dần ở đồ cấp cao. Lúc đầu luật giống nhau ở mọi cấp; chiều sâu đến từ việc đồ cấp cao đắt và hiếm nên phải tính kỹ mang gì vào map nào. Về sau đồ cấp cao được mở rộng thêm đặc tính và loại mới, đồ cấp thấp vẫn dễ hiểu (D-019).
- Có 7 cấp. Chỉ giáp, đạn và đồ sửa giáp có cấp (D-014, D-054).
- Lúc ra mắt có 12 giáp thân và 12 mũ, cùng một chủ đề quân sự tác chiến. Cấp 1 và 2 mỗi cấp một kiểu; cấp 3 đến 7 mỗi cấp có bản nhẹ và bản nặng, sức chặn như nhau, bản nặng bền hơn nhưng nặng hơn nhiều (D-114, D-115, D-116).
- Mỗi cấp có cấu trúc mặt giáp và màu phối riêng trong cùng dòng quân sự. Thân giáp có tấm bảo vệ vùng bụng, không gắn túi chứa vì túi đeo ngực là món riêng. Bỏ họa tiết rằn ri trên cả mũ và giáp. Giữ màu và dấu hiệu nhận dạng chung trong mỗi cặp nhẹ và nặng (D-195).
- Giữ phong cách lính bắn súng suốt 7 cấp. Mức che phủ và độ hoàn thiện của giáp, mũ tăng dần theo cấp. Lấy [bảng 12 bộ](model/quan-su-12-bo/index.html) làm gốc. Giữ tấm giáp lớn cấp 1. Cấp 2 bỏ dây chéo. Cấp 4 bỏ hai dây dọc từ vai, giữ bụng phẳng ở bản nhẹ và xếp lớp ở bản nặng. D-206 duyệt [QS13](model/quan-su-2d-qs13/giap-hai-lop.png) làm chuẩn mặt trước thay cho hình cũ, gồm thay đổi theo D-204. Giáp nặng cấp 3–7 đều có hai lớp mỗi vai. Cả hai bản cấp 7 giữ [tấm ngực liền nguyên mẫu](model/quan-su-2d-qs13/mau-cap-7.png), thu về đáy ngắn, giữ viền vàng và vân chéo mờ. Chi tiết bổ sung nằm ngoài tấm ngực (D-205). Cấp 5 thay trang bị lặn bằng bộ lính bắn súng, kính gắn liền mũ như cấp 4. Mũ cấp 6 cùng dòng tác chiến với cấp 7, ít phụ kiện hơn và có chi tiết nhận diện riêng để dễ phân biệt hai cấp (D-196 đến D-199). Mẫu 2D gồm [mặt trước](model/quan-su-kinh-mu/da-duyet-truoc.png) và [sau lưng](model/quan-su-kinh-mu/da-duyet-sau.png) đã duyệt (D-200). Xung kích là tên đề xuất cho cấp 5.
- Cùng một món giáp hoặc mũ phải có dáng và độ vừa như nhau giữa người chơi. Tóc không xuyên mũ. Giữ màu da và quần áo 2D. Khi tháo mũ, giữ tóc nếu không vướng giáp (D-201). [Cách thử trên R15](model/giap-mu-r15.md).
- Icon giáp và mũ quân sự là hình 2D có viền, nhìn thẳng chính diện ngang tầm. Đồ mặc dùng [sơn lì sạch A](../demos/bang-chung/GD4-giap-mu/qs9-chat-lieu-3.png), cạnh vát sáng và dây vải nhám. Kính có độ phản sáng riêng (D-203).
- [QS15](../demos/bang-chung/GD4-giap-mu/qs15/README.md) đã duyệt cho cả Base và Raid. Cấp 1–2 mỗi cấp một bộ, cấp 3–7 có nhẹ và nặng. Dùng đúng model và ảnh của từng món, giữ mã vật phẩm và chỉ số hiện có (D-207, D-208). Mã và tệp QS15 được lưu trên GitHub công khai. Quyền Use trên Roblox chỉ cấp cho Extraction Dev và MCG_LTB (D-209). Chuẩn bị vật liệu dùng chung, giới hạn nạp đồng thời và giữ màu dự phòng khi PBR lỗi (D-210).
- Mũ nào cũng gắn sẵn tai nghe, giúp nghe xa hơn; mũ cấp cao nghe xa hơn (D-114). Tai nghe tác dụng lên tiếng súng, tiếng quái và tiếng chạy của người chơi khác; tầm nghe tạm 1,05 đến 1,50 lần. Mũ hết độ bền vẫn giữ tác dụng này (D-157). Chi tiết: [Tai nghe và tổ đội 3 người](GD4/co-che-tai-nghe-va-3nguoi.md).
- Súng không có cấp. Súng khác nhau ở loại và chỉ số; sát thương do khẩu súng quyết định (D-019).
- Cấp đạn chỉ quyết định sức xuyên giáp. Bắn vào người không giáp thì đạn cấp nào cũng như nhau (D-019).
- Đạn gặp giáp (D-019):
  - Đạn cao cấp hơn giáp: xuyên hẳn, mất máu như không mặc giáp.
  - Đạn bằng cấp giáp: xuyên qua, nhưng sát thương vẫn bị trừ đi một chút.
  - Đạn thấp cấp hơn giáp: giáp chặn phần lớn, người mặc vẫn mất một ít máu. Chênh càng nhiều cấp thì càng ít sát thương lọt qua.
  - Trong cả ba trường hợp giáp đều mòn khi trúng đạn. Đạn cấp càng cao thì giáp mòn càng nhiều, đạn yếu chỉ làm mòn chút ít.
- Độ bền: giáp đã mòn vẫn chặn y như mới cho tới khi hết độ bền, rồi mất hẳn tác dụng (D-019). Giáp hết độ bền vẫn nằm trên người, chỉ không chặn được gì (D-051, G4).
- Sửa giáp: mỗi lần sửa thì độ bền tối đa giảm đi; để giáp hết hẳn độ bền rồi mới sửa thì mất gấp đôi. Giáp cũ dần rồi cũng phải thay (D-019). Mức giảm mỗi lần sửa là thông số tạm (D-053).
- Đồ sửa giáp dùng được ngay trong trận: hồi độ bền tại chỗ, và cũng làm giảm độ bền tối đa theo đúng luật sửa ở trên (D-019).
- Đồ sửa giáp cùng cấp với giáp thì hồi 1 đổi 1. Thấp hơn giáp mỗi cấp thì độ hồi giảm 1/3 và phần độ bền tối đa bị mất tăng thêm 1/3; thấp hơn 2 cấp là 2/3; thấp hơn 3 cấp trở lên thì không sửa được gì (D-019). Đồ sửa giáp cao cấp hơn giáp thì tính như cùng cấp (D-051, G5).
- Đồ sửa giáp gồm hai loại riêng, mỗi loại 7 cấp: bộ sửa giáp chỉ sửa giáp thân, bộ sửa mũ chỉ sửa mũ (D-114, D-124).
- Vùng trúng: hai vùng. Giáp đầu che đầu, giáp thân che toàn bộ phần còn lại, kể cả tay chân. Trúng đầu khi có giáp đầu thì phần sát thương lọt qua giáp được tăng thêm 50% (D-019).
- Phản hồi: người bắn biết ngay viên đạn xuyên hay bị chặn, qua dấu trúng đổi màu hoặc tiếng khác đi (D-019).
- Giáp hiện trên người nhân vật, nên nhìn địch có thể đoán được cấp giáp; mỗi cấp giáp thân và giáp đầu vì vậy phải trông khác nhau (D-019). Skin của giáp và balo chỉ đổi màu và họa tiết; hình dáng, dấu cấp của giáp và cỡ balo giữ nguyên (D-068).
- Cận chiến và quái: mỗi con quái và mỗi vũ khí cận chiến được gán một cấp xuyên khi thiết kế, so với cấp giáp theo đúng luật của đạn. Mọi vũ khí cận chiến của người chơi chung một cấp xuyên cố định ở mức thấp; cấp đó là thông số tạm. Quái có thể có lớp da hoặc lớp vỏ tính như giáp có cấp, tùy từng con (D-019, D-053); năm con đầu tiên có vỏ và cấp xuyên bằng cấp của nó (D-192).
- Lính mặc giáp và dùng đạn có cấp theo đúng luật này (D-051, G3).
- Cái giá của giáp cấp cao: chỉ nặng hơn, tốn thể lực hơn theo luật trọng lượng của mục 1, không thêm luật mới (D-019).

### Phần 2: Các luật còn lại của vật phẩm

- Mọi món trừ súng dùng chung một thang 7 bậc và một bộ màu. Với giáp, đạn và đồ sửa giáp thì bậc chính là cấp; với món khác bậc chỉ cho biết món đáng giá cỡ nào (D-020, D-054). Màu từ bậc 1 đến 7: trắng, lục, lam, tím, vàng, đỏ, cầu vồng; màu chỉ báo bậc, không nhuộm vào model hay icon (D-120).
- Súng không có độ hiếm và không có cấp; súng hơn nhau ở chỉ số, súng có chỉ số tốt thì rất đắt (D-020).
- Đồ hồi máu không có cấp theo nghĩa xuyên và chặn, và không bị trần sàn của map xét. Món rẻ và món đắt khác nhau ở độ bền, số thứ chữa được, lượng và tốc độ hồi, thời gian dùng (D-112, sửa D-020).
- Các trường hợp có đồ cấp 7: để khi làm map và nhiệm vụ (D-020).
- Đạn: mỗi nhóm súng một loại đạn riêng, ví dụ đạn súng lục, đạn súng trường, đạn súng săn; không dùng lẫn. Loại đạn nào cũng có các cấp (D-020).
- Mang nhiều cấp đạn cho cùng một khẩu thì người chơi tự chọn cấp đang dùng bằng nút đổi cấp đạn; thay đạn sẽ nạp đúng cấp đó (D-020, D-054).
- Phụ kiện súng là vật phẩm bình thường: người chơi lấy từng món rồi tự lắp hoặc tháo trong balo, chọn khẩu súng rồi vào phần Phụ kiện (D-126, D-141; sửa D-020). Hiện có 86 phụ kiện; luật lắp và số ở `docs/tasks/GD4-chinh-sung.md`. Đèn gắn súng không còn nằm trong phụ kiện (D-117, sửa D-057).
- Độ bền: trong đồ trang bị, chỉ giáp thân và mũ có độ bền. Đồ cứu thương có thanh độ bền riêng để tính lượt dùng (D-112). Súng, vũ khí cận chiến, balo và túi đeo ngực không có độ bền (D-020, D-087). Đèn và mũ đặc biệt, hai thứ từng có độ bền, đã bỏ khỏi game (D-114, D-117).
- Món đã mòn bán cho NPC thì giá giảm theo độ bền còn lại và độ bền tối đa còn lại; mức giảm là thông số tạm (D-020, D-053).
- Xếp chồng: đạn cùng loại và cùng cấp, tiền nhặt trong trận, vật liệu chế tạo (D-020); đồ ăn và nước (D-112); đồ ném (D-127). Đồ cứu thương, đồ tăng sức và bộ sửa mỗi món một ô (D-020, D-112). Giới hạn mỗi chồng là thông số tạm (D-053).
- Đồ sửa giáp thuộc nhóm trang bị: chế ở bàn trang bị, NPC trang bị bán. Chỉ gọi là đồ sửa giáp (D-055). Túi đeo ngực cũng thuộc nhóm trang bị (D-087).
- Ô an toàn: mục 7. Giá trị trang bị, trần và sàn: mục 9.

### Phần 3: Trạng thái xấu và đồ y tế

- Vai trò: trạng thái xấu buộc người chơi mang đúng đồ y tế. Mỗi trạng thái cần một món chữa riêng, thiếu món đó thì phải chịu (D-021).
- Ba trạng thái của tầng game (D-021):
  - Chảy máu: mất máu dần, không tự hết. Không chữa thì chết.
  - Gãy xương: một loại duy nhất, đánh vào di chuyển. Trong trận thì đi chậm, không chạy nhanh, không lăn (D-033).
  - Chấn thương: ba mức nặng dần. Choáng: màn hình mờ hoặc rung, ngắm lệch trong một lúc. Đau: mọi hành động tốn thể lực hơn cho tới khi dùng thuốc. Vết thương nặng: máu tối đa bị giảm cho tới khi chữa. Dính mức nào là do đòn đánh quyết định: đòn nhẹ gây choáng, đòn nặng gây thẳng vết thương nặng.
- Tầng game chỉ định nghĩa ba trạng thái này; mỗi map có thể thêm trạng thái riêng (D-021).
- Nguyên nhân: mỗi vũ khí và mỗi loại quái được gán đặc tính gây trạng thái khi thiết kế, xảy ra theo một tỉ lệ nhất định. Đạn bị giáp chặn thì không gây trạng thái xấu; chỉ đòn xuyên được giáp, hoặc trúng người không giáp, mới có tỉ lệ gây trạng thái. Súng xịn có thể có đặc tính (D-021).
- Lính và quái cũng dính trạng thái xấu theo cùng luật với người chơi (D-021), xem mục 4.
- Chữa: món rẻ chỉ chữa một trạng thái; có món đắt chữa được mọi trạng thái trong một lần dùng (D-021). Ở giữa có món chữa được hai loại (D-112).
- Dùng đồ cứu thương: phải dùng đủ thời gian mới có tác dụng. Một lần bấm chữa mọi thứ món đó chữa được, theo thứ tự gãy xương, chấn thương, chảy máu, hồi máu, thể lực; thiếu độ bền thì cầm máu trước (D-112).
- Vết thương khỏi ngay, còn máu hồi dần; trong lúc hồi vẫn chạy và bắn được. Dùng nhiều món thì lấy tốc độ nhanh nhất. Phần máu chưa hồi sẽ mất khi gục, chết hoặc rời trận (D-112).
- Đồ tăng sức dùng một lần là hết: khác loại thì cộng tác dụng, cùng loại thì lấy bậc cao nhất. Không dùng đồ tiêu hao cho đồng đội được (D-112).
- Ở căn cứ, máu vẫn hồi dần sau khi dùng đồ cứu thương; bấm Vào trận giữa chừng thì hủy phần chưa hồi. Ống tái tạo và đồ cứu thương cùng chạy thì lấy tốc độ cao nhất. Gục vẫn giữ tác dụng của ống tăng sức; chết hoặc rời trận mới mất. Ống chịu đau xóa trạng thái Đau rồi miễn nhiễm 120 giây, cho chạy nhanh khi gãy xương nhưng chưa lăn được. Hết tác dụng của ống sức mang thì tính quá tải như thường (D-155). Chi tiết: [Đồ tiêu hao](GD4/co-che-tieu-hao.md).
- Trạng thái xấu theo về căn cứ, như máu, đói và khát. Chữa bằng đồ, hoặc trả tiền cho NPC chữa trị (D-021).
- Ở căn cứ mọi hậu quả của trạng thái xấu tạm dừng: không mất máu vì chảy máu, gãy xương vẫn chạy nhanh và lăn được. Trạng thái vẫn còn đó, vào trận là chạy lại (D-021, D-033).
- Chết thì mọi trạng thái xấu được xóa (D-043, D-069).

### Phần 4: Các nhóm súng

- Mỗi nhóm súng hợp một cự ly, và trong mỗi nhóm có khẩu rẻ lẫn khẩu đắt (D-022).
- Sáu nhóm: súng lục, tiểu liên, súng săn bắn chùm, súng trường tấn công, súng bắn tỉa, súng máy. Mỗi nhóm dùng một loại đạn riêng (D-020, D-022).
- Hai ô súng như nhau, mang được hai khẩu bất kỳ (D-022).
- Chỉ số làm các khẩu khác nhau: sát thương mỗi viên; tốc độ bắn; độ lệch và độ giật; cỡ băng đạn và thời gian thay đạn; trọng lượng; thời gian cầm súng lên (D-022).
- Thời gian cầm súng lên: đang cầm món khác rồi cầm lại súng thì có thời gian chờ, súng lớn lâu hơn súng lục (D-022).
- Sát thương giảm dần theo khoảng cách, mỗi nhóm súng có tầm hiệu quả riêng. Khoảng cách không đổi việc đạn xuyên hay bị giáp chặn (D-022; D-051, G6).
- Mỗi khẩu có độ ồn riêng; súng lớn ồn hơn và gọi địch từ xa hơn (D-022).
- Đặc tính của súng gồm khả năng gây trạng thái xấu theo tỉ lệ, và các đặc tính khác, ví dụ bắn xuyên nhiều mục tiêu (D-022).
- Một số khẩu đổi được chế độ bắn bằng một nút. Nút đổi chế độ bắn và nút đổi cấp đạn là hai nút khác nhau (D-022, D-054).
- Có súng: mua ở NPC vũ khí (bán đủ mọi khẩu, không khóa theo quan hệ), chế sau khi học bản vẽ, hoặc nhặt trong trận (D-009, D-018, D-047, D-144, D-162).
- Lúc ra mắt có 20 khẩu dựa trên súng thật, danh sách gốc đã chốt; tên trong game và chỉ số chưa đặt (D-128, sửa D-042).

### Phần 5: Danh mục vật phẩm

Tên, mã và chỉ số từng món nằm trong danh mục của nhóm. Mọi con số trong đó là số tạm, chỉnh khi chơi thử.

| Nhóm | Gồm | Danh mục | Quyết định |
| --- | --- | --- | --- |
| Đồ sưu tầm | 200 món, 7 loại, 7 bậc | [Danh mục đồ loot](GD4/danh-muc/do-suu-tam.md) | D-108, D-109, D-111 |
| Đồ tiêu hao | 52 món: 15 đồ cứu thương, 4 đồ cứu thương nhanh, 9 ống tăng sức, 24 đồ ăn và nước | [Danh mục đồ tiêu hao](GD4/danh-muc/do-tieu-hao.md) | D-112, D-113 |
| Đồ trang bị | 12 giáp, 12 mũ, 21 balo, 10 túi đeo ngực, 14 bộ sửa | [Danh mục đồ trang bị](GD4/danh-muc/trang-bi.md) | D-114 đến D-124 |
| Đồ ném và cận chiến | 8 đồ ném, 3 vũ khí cận chiến | [Danh mục đồ ném và cận chiến](GD4/danh-muc/do-nem-can-chien.md) | D-127, D-129, D-130 |
| Súng và phụ kiện | 20 khẩu, 86 phụ kiện | [Bảng số súng](GD4/sung/bang-so.md), `docs/tasks/GD4-chinh-sung.md` | D-125, D-126, D-128, D-141 |

- Đồ sưu tầm dùng để bán, tháo lấy nguyên liệu, hoặc giữ cho nhiệm vụ và nâng cấp. 14 món bậc 7 có động tác ngắm món đồ, làm được cả trong trận lẫn căn cứ, người ở gần đều thấy (D-108, D-111). Động tác này (Inspect) chỉ có cho súng và 14 món sưu tầm bậc 7, mở bằng nút mắt trên HUD; tay là khối kiểu R15 chung cho mọi nhân vật, lấy màu của nhân vật, không có ngón; người cầm súng thấy bàn tay, cẳng tay và bắp tay rời, có tay áo; người cầm món cấp 7 thấy tay khối vuông thẳng, chỉ đỡ hoặc bấm; người ngoài thấy tay nhân vật duỗi ra trước và súng cầm ngang trước ngực (D-169, D-202, D-212).
- Hoạt ảnh dùng chung: đồ tiêu hao có 4 (cứu thương, tăng sức, ăn, uống), đồ ném và cận chiến có 3 (rút chốt rồi ném, châm lửa rồi ném, vung cận chiến) (D-113, D-130).
- Icon mọi món theo một kiểu hoạt hình viền đậm (D-110). Riêng icon 20 khẩu súng và 86 phụ kiện vẽ theo mẫu C, góc ngang, không cần giống hệt model; mọi icon khác giữ bộ đã tạo ban đầu (D-170). Icon đạn: mỗi nhóm đạn một hình hộp riêng in bóng khẩu súng đại diện, màu hộp theo nhóm, ô nền trắng, cấp chỉ hiện ở vạch đáy (D-143). Model đồ bậc 7, ống tiêm, giáp, mũ và balo tô màu phẳng, viền đậm; súng, đồ ném và vũ khí cận chiến là khối vát cạnh sắc, không viền (D-111, D-119, D-125, D-129).
- Danh mục GĐ4 là bộ vật phẩm duy nhất của game: đồ demo cũ đã xóa, mã cũ trong hồ sơ đổi sang mã mới (D-164).
- Giá, chỗ mua và công thức chế của mọi nhóm là số tạm ở [Mạng lưới đồ vật](GD4/kinh-te/bang-gia.md) (D-137, D-138).

## 12. PvE và PvP

### Hai chế độ

- Game có cả PvE và PvP. Làm PvE trước; PvP thêm sau khi phần PvE hoàn thiện, là chế độ người chơi tự chọn. Mỗi map cho chọn mức độ và chế độ ở bảng điều khiển, nên map phải chơi được ở cả hai chế độ (D-002, D-013).
- PvP là PvEvP: cùng map, cùng quái và lính như PvE, có thêm các tổ đội người chơi khác. Ai cũng vào để loot rồi rút, gặp nhau thì đánh (D-023).
- Quái mạnh như nhau ở hai chế độ. Một bộ thông số sát thương dùng chung, không có hệ số riêng cho mục tiêu là người chơi (D-002, D-037, D-117).
- Đồ trong map như nhau ở hai chế độ. Phần hơn của PvP là đồ lấy từ người chơi khác, cùng nhiệm vụ, danh hiệu và bảng xếp hạng riêng (D-023).
- Trận PvE là trận riêng của một tổ đội, không đồng hồ; trận PvP có nhiều tổ đội và có đồng hồ (mục 8) (D-003, D-023, D-037).

### Một trận PvP

- Ghép trận, hàng chờ và đồng hồ: mục 8. Điểm xuất hiện và điểm rút riêng của từng tổ đội: mục 2 (D-023, D-027, D-060).
- Xác người chơi tổ đội khác lục được mọi thứ họ mất khi chết; không lục được xác đồng đội. Đồ của đồng đội đã chết hẳn thì tổ đội khác lục được (D-023; D-051, G12). Chi tiết: mục 6.
- Gục và cứu: mục 6; ở PvP không ai kết liễu được người đang gục (D-154). Chi tiết PvP: [Cơ chế PvP](GD7/co-che-pvp.md). Người đi một mình trong PvP chịu hai bất lợi (một chọi hai, không có gục); Tuán giữ nguyên, không bù (D-023).
- Hạ người chơi tổ đội khác cho kinh nghiệm như hạ lính và quái, và hiện thành một dòng riêng trên màn tổng kết (D-056).

### Ban đêm (đã bỏ)

- Game không còn ban đêm, ở cả PvE và PvP: không có chu kỳ ngày đêm, không có giờ vào trận, không có phần tăng chỉ số theo đêm và không có thay đổi ban đêm riêng của map (D-117, sửa D-024). Giới hạn mềm của PvE: mục 9.
- Kẻ địch không sinh thêm (D-008, D-024).

### Cân bằng PvP

- Không có luật riêng cho PvP. Giáp, đạn, trần và sàn của map giữ hai bên gần nhau (D-002, D-024).
- Chỉ số cộng từ cây kỹ năng giữ nguyên trong PvP (D-024).
- Lăn giữ nguyên ở PvP, có thời gian chờ như ở PvE (D-024, D-032).

### Áp lực và thông tin trong trận PvP

- Ngoài đồng hồ, không có thứ gì khác ép người chơi di chuyển hay rút (D-024). Thanh đói và khát vẫn tụt như ở PvE (D-046).
- Người chơi không biết còn mấy tổ đội và không có thông báo ai hạ ai (D-024). Chấm đỏ trên mini map cho người chơi tổ đội khác đang thấy được trên màn hình, và la bàn tiếng súng (chỉ có trên điện thoại), vẫn có (D-025, D-026, D-037, D-153).
- Tên của người thuộc tổ đội khác ẩn hẳn, chỉ đồng đội hiện tên. Người chơi khác không bao giờ hiện thanh máu (D-025).
- Nghe được tiếng súng của người chơi khác, xa gần nghe khác nhau, và tiếng bước chân khi họ chạy; đi bộ thì êm. Chỉ tiếng súng có dấu chỉ hướng, là la bàn tiếng súng trên điện thoại (D-026, D-153).
- Bị kẻ gian lận hạ: mục 14, phần 3.

## 13. Giao diện, đồ họa, âm thanh

Phong cách, model và bản vẽ UI thuộc luồng Thiết kế UI và Luồng Model, không nằm trong tài liệu này. Mục này chỉ ghi luật thiết kế (D-025).

- Toàn bộ UI theo mẫu C: đúng hai kiểu viền tiêu đề, đồng xu vàng chữ B cho tiền, một font chung, chữ căn giữa nút; cụm góc trái HUD không có bảng nền (D-167).
- Màn mua đồ có lọc theo nhóm ngay trên danh sách và ba khung: danh sách, chi tiết món, giỏ hàng. Món trong giỏ có ảnh. Trên điện thoại nút con nhỏ hơn nút cha (D-168).

### Mức thông tin và HUD

- Mức thông tin vừa phải: ngoài thông tin về bản thân, người chơi có thêm vài trợ giúp để đọc được trận đánh (D-025).
- HUD trong trận gồm các thứ đã có ở những mục trước: thanh máu, thể lực, trọng lượng, đói, khát; tâm ngắm nở theo độ lệch; ô vũ khí và đạn; ô dùng nhanh; thanh tiến độ hành động; gợi ý tương tác; đồng hồ rút; bảng theo dõi nhiệm vụ; icon trạng thái xấu. Luật của từng thứ nằm ở mục của nó.
- HUD điện thoại theo bản Precision: nút bắn ở dưới, nút ngắm ngay phía trên, các nút xếp cụm. Giữ nút thì hiện vòng chọn, có hai vòng: đạn và dùng nhanh. Người chơi tự kéo vị trí, chỉnh cỡ và độ mờ từng nút. Bản này chưa được kiểm trên điện thoại thật (D-171). Chi tiết HUD và cài đặt: [Cơ chế HUD và cài đặt](GD6/co-che-hud-cai-dat.md).

### Mini map và bản đồ lớn

- Mini map kiểu vệ tinh, hiện vật cản tĩnh, vị trí của mình và các điểm rút; không hiện đồ (D-010).
- Mini map hiện chấm đỏ cho kẻ địch đang thấy được trên màn hình: thấy trên màn hình thì cũng thấy trên mini map. Luật này áp cho lính, quái và người chơi tổ đội khác. Kẻ địch khuất sau vật cản thì không có chấm (D-025, sửa D-010; D-088).
- Vị trí đồng đội hiện trên mini map (D-025). Dấu đánh dấu của đồng đội hiện trên màn hình và mini map (D-026).
- Bản đồ lớn mở toàn màn hình bằng một phím, cùng kiểu vệ tinh và cùng luật với mini map. Mọi khu nhiệm vụ đang nhận đều được đánh dấu trên bản đồ, chỉ với người đang nhận (D-025, D-158).

### Khi bắn trúng và khi bị bắn

- Bắn trúng thì biết ngay đạn xuyên hay bị giáp chặn (D-019).
- Sau khi trúng đòn, lính và quái hiện thanh máu trên đầu một lúc. Người chơi khác không bao giờ hiện thanh máu (D-025).
- Số sát thương bay ra khi bắn trúng, với mọi mục tiêu, kể cả người chơi khác (D-025).
- Bị bắn trúng thì màn hình hiện một cung đỏ có mũi tên chỉ về phía người bắn (D-153, cụ thể hóa D-025).
- Người chơi tắt được số sát thương và các dấu chỉ hướng trong cài đặt (D-027).

### Tên, đồng đội, kẻ địch

- Trong trận PvP, tên của người thuộc tổ đội khác ẩn hẳn, chỉ đồng đội hiện tên (D-025).
- Về đồng đội, người chơi thấy vị trí trên mini map, thanh máu trên màn hình, và khi đồng đội gục thì có dấu báo kèm hướng tới chỗ họ (D-025).
- Trên đầu kẻ địch hiện dấu ! khi nó nhìn thấy người chơi, dấu ? khi nó mới nghe tiếng hoặc đang tìm (D-025, D-152).

### Đồ trên người và trên đất

- Giáp hiện trên người; mỗi cấp giáp thân và giáp đầu trông khác nhau (D-019).
- Ngoài giáp, trên nhân vật hiện mũ hoặc giáp đầu, balo (nhìn là biết to hay nhỏ) và khẩu súng thứ hai đeo sau lưng. Khi đeo balo, đồ gài sau lưng giáp ẩn đi, túi dời ra sau và quai nới ra ngoài giáp (D-122, D-216). Cách đeo súng sau lưng: mục 5 (D-215). Vũ khí cận chiến không hiện khi không cầm (D-026). Túi đeo ngực không hiện, nên không có skin (D-084, D-087).
- Skin giáp và balo chỉ đổi màu và họa tiết; hình dáng, dấu cấp của giáp và cỡ balo giữ nguyên (D-068).
- Một thang 7 bậc với một bộ màu dùng cho mọi món trừ súng (D-020, D-054).
- Vật lục được có viền sáng, không hiện xuyên vật cản (D-009, D-088).
- Đồ vứt ra không hiện bằng model của từng món mà gom thành rương đồ rơi. Chọn giữa nhiều vật lục được ở gần, kéo thả, chuyển nhanh và tách chồng: mục 5 (D-026, D-030).

### Âm thanh

- Kẻ địch nghe tiếng súng, không nghe tiếng bước chân. Mỗi khẩu súng có độ ồn riêng (D-008, D-022).
- Trong PvP, người chơi nghe được từ người chơi khác: tiếng súng, xa gần nghe khác nhau, và tiếng bước chân khi họ chạy; đi bộ thì không nghe thấy (D-026).
- Chỉ tiếng súng có dấu chỉ hướng; tiếng bước chân chỉ để nghe (D-026). Dấu này là la bàn tiếng súng: cho biết tiếng ở hướng nào, to hay nhỏ. La bàn chỉ có trên điện thoại, ẩn hẳn trên PC (D-153).
- Mỗi loại quái có tiếng riêng, nghe là biết loại gì đang ở gần (D-026, D-049).
- Trong trận không có nhạc, chỉ có tiếng môi trường (D-026). Căn cứ có nhạc nền (D-061).
- Âm lượng tách riêng trong cài đặt: mục 14 (D-027, D-061).

### Liên lạc trong tổ đội

- Ngoài chat có sẵn của Roblox, có nút đánh dấu riêng trên HUD (PC thêm phím): bấm vào một chỗ thì đồng đội thấy dấu đó trên màn hình và mini map (D-026, D-153). Có hai loại dấu: vị trí và nguy hiểm; mỗi người 1 dấu cùng lúc (D-153).
- Dấu đánh dấu chỉ đồng đội thấy và tự mất sau một lúc (D-051, G18); đang là 12 giây, số tạm (D-153).

## 14. Người chơi mục tiêu, thiết bị, kiếm tiền, vận hành

### Người chơi mục tiêu

- Lõi của game dành cho người chơi 16+, giữ các ràng buộc để sau này mở được cho nhóm Select (D-001).
- Game làm cho cả người đã quen extraction lẫn người chơi Roblox mới gặp thể loại này. Khi hai bên kéo ngược nhau thì ưu tiên người mới (D-027).
- Máu kiểu hoạt hình, nhìn là biết không thật (D-027).

### Thiết bị và điều khiển

- Ngày ra mắt, game phải chơi tốt trên cả PC và điện thoại (D-027). Mọi thiết bị đều là đích, nhưng làm và đo trên điện thoại trước; PC chưa nâng hình ảnh, trước mắt là cả hai chơi tốt (D-093). PC dùng bàn phím và chuột, điện thoại dùng cảm ứng; tay cầm không nằm trong bản ra mắt (D-040).
- Ô trang bị trống (trên người, xác, giá treo) chỉ hiện bóng một màu của món, không có chi tiết (D-180).
- Mọi chỗ tương tác nói rõ: kích hoạt thế nào, khi nào bị từ chối và báo lý do gì, đang ở trạng thái gì, xong thì sao, bị ngắt thì sao. Không có chỗ nào bấm mà im lặng; bảng mở ở một chỗ thì tự đóng khi người chơi đi xa (D-181).
- Danh sách dài dùng thanh kéo dọc bên phải, không dùng nút sang trang. Ở cửa hàng, lưới hàng và hàng chọn bộ lọc đều cuộn được (D-179).
- UI chừa sẵn cho màn cảm ứng: nút đủ to, không có thao tác nào chỉ làm được bằng chuột phải hay rê chuột (D-027). Khi đang chơi trên điện thoại, nửa dưới hai bên màn để trống (cần di chuyển bên trái, cụm nút bên phải), góc trên đặt bản đồ nhỏ và trạng thái (D-097). Trên PC, trạng thái ở góc dưới trái, thanh dùng nhanh và ô balo giữa đáy, cụm vũ khí góc dưới phải, bản đồ nhỏ góc trên phải, báo ngắn góc trên trái (D-099); màn túi đồ, rương, giá vẫn phủ cả màn khi mở (D-097). Bản đồ nhỏ tròn, chỉ hiện một vùng quanh nhân vật; bấm vào (hoặc phím M trên PC) thì mở bản đồ toàn màn: hình tổng thể 2D của cả map nhìn từ trên xuống, bắc ở trên, không xoay, phóng to được (D-107), có tên khu, vị trí mình, vùng bản đồ nhỏ thấy, điểm rút kèm tên; bản đồ nhỏ dùng cùng hình đó; ở căn cứ hiện các khu. Không hiện địch, rương, người chơi khác. Đang mở vẫn đi được nhưng không bắn, không dùng đồ, game không dừng; tự đóng khi mở túi đồ hay bị trúng đạn. Phòng riêng không có bản đồ (D-098).
- Điện thoại giữ đủ mọi thao tác như PC, nên mọi phím đều có nút cảm ứng tương ứng, và dùng thêm cách bấm riêng của cảm ứng, ví dụ kéo nút thay đạn thì hiện các cấp đạn để chọn (D-027; tên gọi theo D-054). Điều khiển cảm ứng đầy đủ, kèm hỗ trợ ngắm nhẹ, làm ngay từ GĐ2 (D-097).
- Các phím đã có ở các mục khác: nút đổi cấp đạn và nút đổi chế độ bắn (mục 11), phím đánh dấu và phím mở bản đồ lớn (mục 13), menu và cài đặt.
- Điện thoại có hỗ trợ ngắm nhẹ: tâm ngắm tự bám một chút khi ở gần mục tiêu (D-027). Tắt được trong cài đặt; không khóa đầu, không bám xuyên tường (D-153).
- Luật chơi như nhau trên mọi thiết bị (D-051, G19).
- PvP tách hẳn PC và điện thoại; tổ đội lẫn PC và điện thoại chỉ chơi PvE cùng nhau. Chi tiết: mục 8 (D-027, D-029).

### Vào game và cài đặt

- Mở game là vào thẳng căn cứ, không có menu chính riêng (D-027).
- Màn cài đặt có: độ nhạy chuột khi ngắm; âm lượng tách riêng cho hiệu ứng, môi trường, giao diện (D-027) và nhạc (D-061); đổi phím; ngôn ngữ; bật tắt số sát thương và các dấu chỉ hướng (D-027). Cài đặt lưu trong hồ sơ người chơi; âm lượng chia đúng 4 kênh: hiệu ứng, môi trường, giao diện, nhạc (D-153).

### Kiếm tiền

- Nguyên tắc: Robux mua được ngoại hình, tiện lợi và lợi thế nhẹ ngoài trận; súng, giáp, đạn không bán bằng Robux, ngoại lệ duy nhất là vé mùa (D-028, D-079). Túi đeo ngực cũng không bán thẳng bằng Robux; vé mùa có thể có túi như mọi vật phẩm (D-087).
- Hai món có tác dụng trong trận vẫn bán bằng Robux: một số vũ khí cận chiến mua thêm và ô an toàn VIP; cụm “ngoài trận” được hiểu là nói gần đúng (D-036). Vé mùa cũng được chứa súng, giáp, đạn; đây là chỗ duy nhất câu nguyên tắc được sửa (D-078, D-079).
- Bán bằng Robux: ngoại hình cho súng, giáp, balo; mở rộng chỗ chứa; tiền trong game; vé mùa; rương ngẫu nhiên; đồ tăng tốc; đồ giới hạn theo mùa ở NPC sự kiện (D-028). Gói mở rộng chỗ chứa nới rộng lưới ô của phòng riêng; rương vẫn chế ở bàn, phòng vẫn nâng cấp được theo cách thường, và gói không thêm ô vào rương kho (D-012, D-018, D-077). Gói này chưa được xem lại sau khi phòng có 5 bậc nâng bằng tiền (D-156): câu hỏi còn mở số 9. Vé mùa có đủ loại: skin, vật phẩm, đồ tăng tốc, tiền trong game; mỗi thứ không quá nhiều, chủ yếu là đa dạng và giá vừa phải, giống battle pass của nhiều game khác (D-078). Vật phẩm trong vé được gồm cả súng, giáp, đạn (D-079).
- Ô an toàn VIP có loại mua một lần giữ mãi và loại thuê theo thời hạn (D-028). Khi hết hạn thuê: mục 7 (D-070).
- Vũ khí cận chiến mua thêm: một số bằng Robux, số còn lại bằng tiền trong game hoặc qua nhiệm vụ (D-028).
- Vẫn bán tiền trong game bằng Robux. Tuán chấp nhận đó là bán sức mạnh theo đường vòng, vì tiền mua được đồ ở NPC; trần giá trị của map vẫn chặn đồ xịn vào map dễ (D-028).
- Đồ tăng tốc là món tăng kinh nghiệm: dùng thì trong một khoảng thời gian, kinh nghiệm nhận được nhiều hơn. Không đổi gì khác trong trận (D-050).
- Cách Tuán nhìn món trả tiền: game không bán thẳng đồ VIP mà bán quyền, như một tấm vé mở khóa vật phẩm. Người chơi dùng vé hay món của mình thế nào là quyền của họ (D-028).
- Skin thuộc về tài khoản: chết không mất, không ai lục được. Món có tác dụng mua bằng Robux thì mất và bị lục như đồ thường (D-045). Skin giáp và balo chỉ đổi màu và họa tiết (D-068).
- Món mua bằng Robux giao dịch được như đồ thường (D-028). Món không có giá NPC mua lại được gán một giá riêng chỉ để tính phí 5% (D-062). Chi tiết giao dịch: mục 10.
- Game kiểm tra cờ cho phép giao dịch món trả tiền của từng người chơi (D-028). Người mà Roblox không cho trao đổi món trả tiền thì không dùng được bàn trao đổi ở quán (D-065). Trong trận họ vẫn thả và nhặt đồ như mọi người; Tuán chấp nhận rủi ro Roblox coi việc đó là trao đổi (D-072).

### Rương ngẫu nhiên

- Rương ra gì là tùy thiết kế từng rương (D-028).
- Trước khi mua, rương phải hiện mọi món có thể ra kèm tỉ lệ bằng số. Luật này áp cả cho rương mua bằng tiền trong game mà tiền đó mua từ Robux (D-028, theo quy định của Roblox tra ngày 18/12/2026).
- Người bị Roblox chặn rương ngẫu nhiên trả tiền thì không thấy rương ngẫu nhiên (D-065).
- Skin súng trong rương ra theo tỷ lệ đã ghi rõ, kể cả skin cho súng người chơi chưa có; khi đó skin được mở khóa trong kho skin. Tuán ví như Delta Force: có kho súng và kho skin cho từng súng (D-070, D-071). Kho súng là một màn liệt kê mọi khẩu súng để xem và chọn skin, không phải chỗ chứa; súng vẫn là vật phẩm và mất khi chết như đồ thường (D-080).
- Rủi ro Tuán đã chấp nhận: trang paid random items của Roblox ghi mỗi lần mua phải cho người chơi lợi khác 0, và skin cho vũ khí người chơi không có thì không tính; Roblox có thể coi lần mở chỉ ra skin cho súng chưa có là lần mua không có lợi. Claude đề nghị soát lại điểm này khi thiết kế từng rương (D-071).

### Phát hành và vận hành

- Test kín với bạn bè, thấy ổn thì mở công khai luôn (D-029).
- Không bao giờ xóa kho đồ và cấp của người chơi (D-029). Claude nêu khi chốt: vì vậy lỗi kinh tế lúc đầu (giá, loot quá nhiều) sẽ ở lại mãi, chỉ chỉnh dần được, nên test kín cần soát kỹ phần kinh tế.
- Bị kẻ gian lận hạ, kẻ đó bị khóa, thì người bị hạ được trả mọi đồ đã mất vì kẻ đó trong 7 ngày gần nhất, số tạm (D-029, D-064, D-154). Tuán chấp nhận đường nhân đôi đồ qua tài khoản phụ mà Claude nêu khi rà soát (D-064). Chi tiết: mục 6.
- Để trả được đồ, game cần ghi lại mỗi người mất gì trong mỗi trận PvP và biết ai bị khóa vì gian lận (Claude nêu khi chốt D-029).
- Server sập hoặc lỗi của game giữa trận thì không trả đồ. Chi tiết: mục 6 (D-063, D-081).
- Tạm thời báo gian lận bằng nút báo cáo sẵn có của Roblox, báo lỗi qua nhóm cộng đồng (D-029).
- Server tự soát tốc độ chạy và thể lực khi chạy nhanh. Máy chạy quá tốc độ luật cho phép thì chỉ bị ghi lại, chưa bị kéo lại; công tắc bật kéo lại nằm trong `Config`, bật sau khi chơi thử nhiều người cho thấy không bắt nhầm. Ngưỡng là số tạm (D-219).
- Tiếng Anh là ngôn ngữ chính và là ngôn ngữ mặc định của game; tiếng Việt viết tay, các ngôn ngữ khác để Roblox tự dịch (D-029, D-166).
- Menu Dev là công cụ thử, chỉ có ở game Dev: bản 2 giữ 4 tab, đi từ món tới chỉnh số; cấp và xóa đồ chỉ với hồ sơ thử; chỉ có trên PC, ẩn hẳn trên điện thoại (D-136, D-147).

## Những phần để sau

Tuán đã để các phần dưới đây lại sau. Ngoài những câu ghi ở đây, chúng chưa có luật.

### Để sau khi game hoàn chỉnh

- Team căn cứ (clan). Tuán để sau khi game hoàn chỉnh, vì đây chỉ là phần mở rộng và các cơ chế khác không phụ thuộc vào nó. Tuán quyết ngày 18/12/2026, chưa có mã D; ghi ở Khung thiết kế game (phần Sau khi game hoàn chỉnh) và Cơ chế cốt lõi (mục 10, phần 5).
- Danh hiệu, bộ sưu tập, khoe đồ: Tuán để sau khi làm xong game (Cơ chế cốt lõi, mục 14). D-017 ghi các ý khác về sưu tầm và khoe thành tích để về sau. Khung danh hiệu, huy hiệu và bảng xếp hạng đã có ở mục 10 (D-017, D-023).

### Để tới vòng thiết kế map đầu tiên

Ngay sau bản này là một vòng thiết kế riêng cho map đầu tiên và nội dung của map đó (D-042). Các phần chờ vòng đó:

- Map thật và từng nhiệm vụ (D-042); ba kiểu lính và năm con quái đầu tiên đã có (D-152, D-192). Danh sách súng đã chuyển sang GĐ4 (D-128). Nội dung từng nhiệm vụ làm khi thiết kế NPC và map (D-016).
- Thông số của map: kích thước (D-006); số và vị trí điểm rút, điểm xuất hiện (D-006, D-023); bộ thông số quái và đồ, rồi xếp map vào mức độ phù hợp (D-014); trần và sàn giá trị khi vào trận (D-014); số tổ đội trong một trận PvP (D-023).
- Nếu map có: trạng thái xấu riêng của map (D-021).

### Để sau, chưa định lúc nào

- Nội dung cây kỹ năng (D-017); khung 3 nhánh đã có (D-151).
- Các trường hợp có đồ cấp 7: cấp 7 cực hiếm, chỉ có trong một vài trường hợp, Tuán sẽ nói sau (D-015, D-020). Riêng đồ sưu tầm bậc 7 đã chốt: ra ở mọi độ khó nhưng cực hiếm (D-108). Tuán xác nhận lại ngày 01/01/2027: nguồn của 12 mã trang bị cấp 7 (GT11, GT12, MU11, MU12, SG7, SM7, D1-7 đến D6-7) vẫn để sau; hòm cấp 7 ở mức Khó không ra các món này vì hòm chỉ ra đồ giá trị, vật liệu và tiền (D-105).
- Thiết kế chi tiết từng bàn: khung 3 cấp đã có (D-145). Còn lại: Bàn Nâng Cấp dùng để nâng cấp cái gì (D-018, D-156), và cấp 3 của Bàn Chế Tạo (D-161). Mốc cấp phòng của từng cấp bàn đã chốt ngày 01/01/2027 (D-176).
- Phụ kiện súng: không còn để sau, đang thiết kế cùng nhóm súng ở GĐ4 (D-126); đèn gắn lên súng đã bỏ (D-117).
- Cách báo có đồ gửi về hòm nhận đồ: không còn để sau, đã chốt chấm đỏ kèm số món và báo ngắn (D-156).
- Tổ đội 3 người: không còn để sau, luật ở mục 6 và mục 8 (D-157).
- Trùm: thiết kế sau (D-008, D-152).
- Nhảy: tạm thời bỏ hẳn (D-005). Cúi nay là ngồi và đã được thêm vào mục 1 (D-090).
- Lính và quái đánh nhau: có nhưng hạn chế, chỉ ở gần khi chưa thấy người chơi (D-008, D-152).
- Nội dung từng rương ngẫu nhiên, làm khi thiết kế từng rương, cùng lúc soát lại rủi ro ở D-071 (D-028, D-071).
- Xem lại việc kẻ địch không hồi sinh khi test đo được thời gian trung bình của một trận (D-008).

## Thông số tạm và chỗ còn chưa rõ

### Mười thông số tạm của D-053

D-053 gọi mười số này là thông số chỉnh khi test: bên triển khai đặt trong Config, ghi rõ là tạm và chỉnh khi chơi thử.

- Giới hạn mỗi chồng của đạn, tiền nhặt và vật liệu.
- Cấp độ tối đa của người chơi.
- Cấp xuyên của vũ khí cận chiến.
- Độ dài một ngày đêm và giờ bắt đầu của mỗi trận. Đã bỏ ngày 25/12/2026 cùng ban đêm, không còn là thông số (D-117).
- Số ô của ô an toàn VIP, cùng thời hạn của loại thuê (D-076: không có loại ô an toàn lớn hơn nào khác).
- Số ô khi không có balo.
- Thời gian phải đứng trong vùng rút.
- Mức giảm giá theo độ mòn.
- Mức giảm độ bền tối đa mỗi lần sửa.
- Giá chữa trị ở NPC. Nay tính bằng 70% giá quầy (D-149).

### Thông số tạm thêm sau D-053

- Số ô dùng nhanh cố định khi không đeo túi đeo ngực, và số ngăn của từng túi đeo ngực (D-086, D-087).
- Từ đợt 26/12 đến 01/01, mọi số dưới đây là số tạm, nằm trong tệp chi tiết của từng cơ chế: tỷ lệ hòm và 20% ưu tiên thẻ (D-140); mốc chế và nâng rương (D-139); vật liệu nâng bàn (D-145) và nâng giường, tốc độ hồi của giường 3, 6, 12 máu mỗi giây (D-149); giá chữa trị (D-149); cỡ và giá 5 bậc phòng (D-156); phí cộng lại kỹ năng 200 tiền mỗi điểm và lượng kinh nghiệm từng nguồn (D-151); chỉ số, tỷ lệ rơi và kinh nghiệm của sáu kiểu địch (D-152); dấu đánh dấu 12 giây (D-153); 7 ngày hoàn đồ khi kẻ gian lận bị khóa (D-154); miễn nhiễm đau 120 giây (D-155); tầm nghe của mũ 1,05 đến 1,50 lần (D-157); đứng 3 giây, giữ 3 đến 5 giây ở vùng nhiệm vụ (D-158); điều kiện và nội dung Viện Trợ Chỉ Huy (D-163).

### Số mà quyết định gốc đã ghi là chỉnh khi test

- Mọi con số của góc nhìn và di chuyển, như ngưỡng phần trăm từng mức trọng lượng, tốc độ, lượng thể lực (D-005). Số tạm đang dùng từ 22/12/2026: đi 12, chạy 20 stud mỗi giây; lăn 10 stud trong 0,4 giây, chờ 0,6 giây; camera sau lưng 4 stud, lệch phải 1,25 stud, góc nhìn 65° (D-095).
- Mọi con số của chiến đấu, như sát thương, tốc độ bắn, cỡ băng đạn, độ lệch, thể lực tốn khi lăn; riêng trúng đầu tăng 50% là số của Tuán (D-007). Thời gian chờ của lăn do D-024 thêm vào mục 3 sau D-007; Claude xếp nó vào nhóm này (D-024, D-032).
- Mọi con số của đói và khát: tốc độ tụt của hai thanh, tốc độ mất máu khi cạn cả hai, lượng hồi của từng món (D-011).

### Số chưa có giá trị

Thiết kế có nhắc các số dưới đây nhưng chưa có giá trị, và chưa có quyết định nào xếp chúng là thông số tạm. Vài số được Cơ chế cốt lõi ghi là thông số chỉnh khi test hoặc thông số của map, nhưng các câu đó nằm trong phần giả định của Claude, chưa thành quyết định. Luật của dự án trong CLAUDE.md của repo game: điều tài liệu thiết kế không nói thì hoặc là thông số test, đặt trong Config và ghi rõ là tạm, hoặc hỏi Tuán.

- Thời lượng đồng hồ của trận PvP (D-023). Phần giả định ở Cơ chế cốt lõi, mục 12, ghi là thông số của map.
- Thời gian đồng đội còn cứu được người gục, và thời gian cứu (D-023): đã có giá trị ở D-101, xem mục 6.
- Thời gian chờ trước khi mở trận PvP thiếu người (D-023). Phần giả định ở mục 12 ghi là thông số chỉnh khi test.
- Lượng sát thương bị giáp trừ, lượng lọt qua và lượng mòn (D-019). Phần giả định ở mục 11, phần 1, ghi là thông số chỉnh khi test.
- Khu vực rộng bao nhiêu thì đồ vứt ra gom chung một rương đồ rơi (D-026, D-030). Phần giả định ở mục 13 ghi là thông số chỉnh khi test.
- Khoảng lệch khi kẻ địch đi tới chỗ có tiếng súng; D-008 ghi “thiết lập sau”.
- Lượng kinh nghiệm của từng nguồn (D-017): đã có số tạm (D-151, D-152).
- Mức tăng và thời lượng của đồ tăng tốc (D-050).
- Giá tính phí của từng món không có giá NPC mua lại; D-062 ghi đặt khi làm món đó.

### Chỗ Claude hiểu, nay Tuán đã xác nhận

- Đồ mác khóa không thuộc nhiệm vụ, ví dụ đồ khởi đầu, thì khi chết là mất hẳn (D-052; mục 6). Tuán đã xác nhận ngày 19/12 (D-082). Phần “sau đó lại nhận được gói khởi đầu” của D-082 đã bị D-163 thay ngày 31/12/2026.
- Lỗi của game giữa trận cũng không trả đồ, như server sập (D-063; mục 6). Tuán đã xác nhận ngày 19/12 (D-081).
- Đèn pin không có ô riêng trên người; nó nằm trong balo và được lấy ra cầm như các món dùng được khác (D-057; mục 9). Tuán đã xác nhận ngày 19/12 (D-083). Sau khi có túi đeo ngực, đèn pin nằm trong balo hoặc ở một ô dùng nhanh (D-087). Ngày 25/12/2026 đèn pin bị bỏ khỏi game cùng ban đêm (D-117, D-118).
- Luật NPC bán tới cấp 5 chỉ áp cho giáp, đạn và đồ sửa giáp (D-015, D-020; mục 10). Tuán đã xác nhận ngày 19/12 ở câu hỏi 4 (D-075).

### Câu hỏi còn mở

Tài liệu hiện không đủ thông tin để kết luận các điểm dưới đây, xếp từ nặng tới nhẹ. Tuán chốt câu nào thì Claude ghi thành một dòng mới trong Nhật ký, từ D-072, rồi sửa chỗ tương ứng trong tài liệu này.

1. Người bị Roblox chặn trao đổi món trả tiền có được thả đồ cho đồng đội trong trận, và nhặt đồ đồng đội thả ra, không? D-065 ghi là chưa rõ, chưa quyết, vì trang của Roblox không nói việc chuyển đồ trong trận có tính là trao đổi không. Đã chốt ngày 19/12: thả và nhặt như thường (D-072).
2. Người đang chờ ghép trận PvP mà đổi đồ mang theo thì đồ nào được tính lúc vào trận? D-060 ghi là chưa có luật. Đã chốt ngày 19/12: xét đồ đang mang lúc được đưa vào trận (D-073).
3. D-016 ghi mỗi nhiệm vụ tự khai báo luật cho đồ nhiệm vụ, cất được hay mất là tùy nhiệm vụ; D-052 ghi đồ của nhiệm vụ thì khi chết người chơi ra NPC nhận lại. D-052 áp cho mọi đồ nhiệm vụ, hay mỗi nhiệm vụ vẫn tự khai báo như D-016? Đã chốt ngày 19/12: chỉ đồ nhiệm vụ do NPC giao được nhận lại ở NPC, đồ nhiệm vụ tìm trong map thì mất; đây là luật chung cho mọi nhiệm vụ (D-074).
4. Luật “NPC bán tới cấp 5; cấp 6 từ nhiệm vụ chuyên biệt hoặc tự chế” của D-015 viết trước thang 7 bậc của D-020. Các món chỉ có bậc, như balo hay đồ y tế, có theo cùng luật không? Đã chốt ngày 19/12: không, luật chỉ áp cho giáp, đạn và đồ sửa giáp; NPC có thể bán balo, đồ y tế và các món chỉ có bậc ở cả bậc 6 và 7 (D-075).
5. Các loại ô an toàn lớn hơn, không phải VIP, người chơi có bằng cách nào? D-012 chỉ ghi về sau chọn được loại nhiều ô hơn. Đã chốt ngày 19/12: không có loại nào như vậy; ngoài ô mặc định chỉ có loại VIP (D-076).
6. Gói mở rộng chỗ chứa bán bằng Robux (D-028) mở rộng thứ gì: lưới phòng, rương kho hay thứ khác? Đã chốt ngày 19/12: nới lưới ô của phòng riêng (D-077).
7. Vé mùa bán bằng Robux (D-028) gồm những gì? Đã trả lời ngày 19/12: có đủ skin, vật phẩm, đồ tăng tốc, tiền trong game, mỗi thứ không quá nhiều (D-078). Ý còn hỏi đã chốt cùng ngày: vật phẩm trong vé được gồm cả súng, giáp, đạn (D-079).
8. “Kho súng” trong câu ví với Delta Force (D-070) là một màn liệt kê mọi khẩu súng để xem skin, hay là một chỗ chứa súng mới bên cạnh rương kho? Đã chốt ngày 19/12: là màn liệt kê mọi khẩu súng để xem và chọn skin (D-080).
9. Gói mở rộng chỗ chứa bán bằng Robux nới lưới ô của phòng riêng (D-028, D-077), trong khi phòng nay có 5 bậc nâng chỉ bằng tiền (D-156). Hai đường này cùng tồn tại thế nào? Đã chốt ngày 01/01/2027: chưa làm phần nào dính tới Robux cho tới khi game xong, coi như bản mở rộng về sau; phòng nâng 5 bậc bằng tiền là đường đang dùng (D-177).

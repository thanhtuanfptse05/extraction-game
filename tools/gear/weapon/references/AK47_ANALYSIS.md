# AK-47 · Phân tích hình ảnh nguyên mẫu V2

> Tư liệu lịch sử cho [chuẩn mỹ thuật](ART_DIRECTION.md). Các mục V1 và V2 bên dưới nói về các prototype trước V2.3. Chỉ dẫn điều khiển và giao tệp hiện hành nằm trong [hồ sơ V2.3](MODEL_GUIDELINES.md). Các tên hàm là ghi chú về quá trình vẽ atlas ban đầu. Bộ sinh V1 dùng trực tiếp atlas đã duyệt.

**Mục tiêu** — Giữ cảm giác minh họa 2D khi xoay vật phẩm 3D. Khi thu nhỏ ảnh, ba thứ cần đọc được đầu tiên là hình khối, ba mảng gỗ cam và nhịp sáng tối của kim loại xám tím. Khi nhìn gần mới thấy nét cọ, sắc hắt và các khe.

## Cách đọc bằng chứng

Ảnh đối chiếu chính là [concept đã duyệt](concept.png), 1.672 × 941 px, báng bên trái. V1 là ảnh Cycles cùng góc và cùng kích thước. Tọa độ tính từ góc trái trên. Các màu dưới đây là sRGB lấy từ ảnh, tức đã có ảnh hưởng của ánh sáng. Màu trên ảnh không phải giá trị albedo đo được của vật liệu.

- **Quan sát** gồm màu pixel, vị trí, biên độ, hình nét và hình chiếu. Bảng lấy các vùng mẫu nhỏ có cả chi tiết. Ba mẫu mỗi vùng là trung vị các nhóm pixel quanh phân vị 5%, 50%, 95% khi xếp theo độ sáng biểu kiến. Không lấy trắng nền làm mốc highlight.
- **Suy luận** gồm nguồn sáng, độ nhám, AO, phản xạ, bounce light, color bleeding và cách tác giả đặt cọ. Một hình duy nhất không đủ để xác nhận mô hình chiếu sáng, loại shader hoặc quy trình vẽ. Nét sáng có thể do tô tay. Màu nóng ở khe cũng có thể là màu tác giả chọn.
- **Quyết định V2** là cách tái hiện. Các vùng bị khuất, mặt còn lại và độ sâu là diễn giải từ V1. Chỉ một vật phẩm tĩnh. Mỗi mesh sử dụng một vật liệu và cả hai vật liệu dùng chung texture.

[Mẫu chốt V2.3 cùng góc concept](approved.png)

## 1 · Đo màu trên ảnh và so với V1

| Bộ phận | Vùng mẫu x, y, rộng × cao | Concept tối · giữa · sáng | V1 tối · giữa · sáng |
|---|---|---|---|
| Báng | 227, 275, 96 × 137 | D3581A · E47123 · EA8B3F | D2531E · EF7D30 · F28B3D |
| Tay cầm | 460, 432, 39 × 93 | BC4617 · D75B1C · EB8B3F | B2401A · D95E1D · FF9535 |
| Thân | 443, 310, 133 × 61 | 4D4B5B · 514F5E · 6A697B | 2E2D38 · 514F60 · 6F6C81 |
| Nắp trên | 497, 229, 95 × 30 | 4F4D5D · 635F71 · 848298 | 514F61 · 706E85 · 9B9AB3 |
| Băng đạn | 740, 473, 85 × 89 | 4A4857 · 4E4D5B · 747387 | 4D4B5B · 504E5E · 747285 |
| Ốp trước, gồm cả hốc | 907, 341, 175 × 85 | 8E3716 · D75C1C · FEAC5F | 7B2B11 · D7581E · F99541 |
| Ống trên | 982, 271, 141 × 23 | 504954 · 818095 · 9C9BB1 | 4C404D · 605C6F · 78758D |
| Nòng | 1262, 386, 73 × 36 | 4D4B59 · 807F95 · A1A0B5 | 545264 · 5E5C71 · 747289 |
| Đầu nòng, gồm rãnh | 1494, 402, 68 × 57 | 131215 · 656275 · 9695AA | 19181F · 5F5D72 · 74728A |
| Nẹp nhỏ bên thân | 800, 324, 29 × 76 | 4D4B5A · 4F4D5D · 514F5E | 5D5A6F · 5E5C70 · 5F5D71 |

Đọc các giá trị này cùng hình. Chẳng hạn, vùng tối thân V1 có một phần hốc lọt vào ô đo. Nếu nâng sáng toàn bộ thân theo giá trị tối nhất, màu nền đang đúng sẽ bị nhạt. Ở đầu nòng, pixel gần đen là lòng rãnh. Đây không phải màu đổ bóng chuẩn trên mặt ngoài.

## 2 · Phân tích riêng nòng súng

Lấy trung vị 25 cột quanh x = 1.290. Dịch hàng lấy mẫu theo độ dốc 0,087 px/px của trục vật phẩm để tránh làm nhòe dải sáng. Chiều cao ống trên ảnh khoảng 63 px, từ y ≈ 372 đến 434.

| Hàng y | Concept | V1 | Cách đọc |
|---|---|---|---|
| 374 | #9795AC | #8C8B9F | Gờ sáng rất hẹp, tách khỏi dải chính |
| 380 | #767388 | #737088 | Mảng trung gian phía trên |
| 384 | #858398 | #737188 | Bắt đầu cụm nét phản chiếu |
| 388–392 | #9F9FB4 đến #A09FB5 | #615F74 đến #6E6B82 | Lõi sáng lệch lên trên tâm, không nằm ở đường bao |
| 396 | #9291A7 | #6F6C83 | Chuyển sắc nhanh trong vài pixel |
| 402–404 | #848399 đến #848398 | #615F73 đến #5C5A6F | Mảng sáng phụ rộng, mép dưới có bậc |
| 408 | #5C5A6C | #5C5A6E | Trở về trung độ |
| 422–426 | #4C4A58 đến #4C4A57 | #484656 | Bóng tím than |
| 432 | #46424D | #4A4956 | Mặt dưới rất tối, vẫn giữ sắc |

**Quan sát.** Lõi sáng tập trung gần y = 390, khoảng 29% chiều cao tính từ đỉnh. Lõi rộng xấp xỉ 6–8 px, vùng sáng có vai rộng khoảng 20 px, một phần ba chiều cao. Tương phản giữa lõi và mặt dưới khoảng 84–94 mức mỗi kênh trên thang 255. Vệt bám theo chiều dài nòng, có đầu vát, một vài nét ngắn lệch nhau và độ rộng biến thiên. Ở x = 1.240 gần khối đỡ, chỉ vài pixel đạt ngưỡng sáng, ở giữa rõ hơn, rồi giảm gần x = 1.341. Viền trên tách khỏi lõi bởi một dải trung độ. Không thấy hình ảnh môi trường sắc nét trong vùng phản chiếu.

**Suy luận.** Cách đọc này phù hợp với một vùng phản xạ nguồn sáng lớn được giản lược thành các bậc màu và dặm cọ. Không thể suy ra chắc chắn HDRI, roughness hoặc góc đèn vật lý từ đây. V1 đã có mặt dưới đủ tối. Tăng phơi sáng toàn cảnh để sửa phần ống sẽ làm mất màu gỗ.

**Áp dụng.** Bố trí dải sắc tím bạc quấn theo mặt trụ, độ rộng giảm ở hai đầu. Giữ một lõi ngắn, vai rộng và gờ mảnh tách biệt. Độ sáng cuối cùng phụ thuộc pháp tuyến, hướng đèn và độ nhám. Chỉ vẽ nhịp sáng vừa phải lên albedo. Khe và bóng tiếp xúc có tầm ảnh hưởng ngắn, không có bóng đèn kéo dài hoặc vệt trắng theo góc nhìn camera.

## 3 · Đọc từng vật liệu

Các mục sau bao quát 14 dấu hiệu theo nhóm. **Màu nền, biến thiên màu và chuyển sắc** tương ứng Base Color, Color Variation, Gradient Shading. **Mảng vẽ và nét cọ** là Hand-painted Shading, Brush Stroke Texture. **Ánh sáng** gồm Specular Highlight, Edge Highlight, Stylized Reflection và Material Roughness. **Vùng khuất** gồm Ambient Occlusion, Bounce Light, Color Bleeding, Hue Shifting và Shadow Tint. Độ nhám trong phần áp dụng là lựa chọn thử nghiệm trong Blender.

### 01 · Báng gỗ

- **Quan sát.** Nền cam quýt, dải mật ong chéo rộng từ dưới trái lên cổ báng, vài đầu nét khô, một mảng đỏ gạch bên dưới. Mặt trên đổi sáng theo đoạn gấp. Mép sát tấm đệm và thân có tông tối hơn.
- **Suy luận.** Vệt rộng có hướng vân và đi qua mặt phẳng, phù hợp với tô cọ nhiều lớp hơn một điểm specular. Màu chuyển từ vàng cam sang đỏ nâu khi tối. Gỗ đọc như bề mặt nhám. Khe tối gợi ý AO, bằng chứng cho tím phản chiếu trên gỗ khá yếu.
- **V1.** Nét giữa sáng và đều hơn, mép trên giống dải màu liên tục. Mảng chuyển tiếp hẹp ở cổ báng còn thiếu.
- **V2 và Roblox.** Tách mảng thớ thành nét chính và hai nét đứt, cho một điểm sáng ở chỗ gãy, hạ bão hòa bằng tím xám sát hai đầu. Giữ hướng cọ và màu lõi trong UV riêng của báng. Bóng trên mặt dưới thay đổi cùng môi trường.

### 02 · Tay cầm

- **Quan sát.** Cam đậm hơn báng. Cụm nét sáng dựng theo độ nghiêng tay cầm, đầu xơ. Phía sau có tam giác nâu đỏ và một vệt sáng rất hẹp. Đỉnh khuất dưới đế.
- **Suy luận.** Lớp cọ vàng đào trên nền đỏ cam tạo tương phản vật liệu nhám, không đủ dấu hiệu của phản xạ bóng. Giao tuyến tối có thể là che khuất. Sắc hắt từ đế chỉ nên là một biến đổi nhẹ của màu tối.
- **V1.** Vùng sáng nghiêng vàng gắt, mảng tối đỏ hơi nặng. Khe trên chưa tách rõ khỏi đế.
- **V2 và Roblox.** Hạ đỉnh vàng, thêm sắc đào, một nét phụ ngắn và dải tối tím nâu tại đỉnh. Giữ vệt sáng lớn lệch trục trong texture, dành cạnh bắt sáng cho mặt vát.

### 03 · Thân kim loại

- **Quan sát.** Xám tím ít bão hòa. Vệt cọ chéo đan nhau theo cụm. Nửa dưới lạnh và tối. Một điểm nâu xám rất nhẹ gần báng, bóng sát nẹp và lẫy.
- **Suy luận.** Vệt xước khổ lớn giả phản xạ của bề mặt sơn nhám. Độ chênh khá nhỏ. Điểm ấm có thể là phản xạ gỗ hoặc lựa chọn phối màu. Chỗ khuất có thể là AO tô tay. Không có dấu hiệu kim loại soi gương.
- **V1.** Màu trung vị gần đúng nhưng cạnh thân và hốc thẳng, thiếu thay đổi cục bộ. Một số mặt nẹp sáng quá.
- **V2 và Roblox.** Giữ nền lạnh, đổi sắc cục bộ về đồng xám ở phía báng, đế tay cầm và phía ốp. Tô khe theo khoảng cách đến hình nổi, chỉ ở mặt có lẫy. Dùng UV riêng cho hai mặt để tránh bóng lẫy xuất hiện sai phía.

### 04 · Nắp trên thân

- **Quan sát.** Hai mặt phẳng sáng tối rộng, phần lưng chuyển từ xám tím sáng xuống xanh than. Có vệt sáng ngắn trên đỉnh và chỗ vát, chân nắp có đường tối.
- **Suy luận.** Cạnh thật và nét cọ xếp lớp có thể cùng tạo cảm giác phản chiếu mờ. Không có vệt cam rõ. Chân tối phù hợp với AO, không cần hiệu ứng hắt màu riêng ở đỉnh.
- **V1.** Mặt nghiêng có đỉnh sáng quá cao, trung vị cao hơn khoảng 13–20 mức. Các vệt trên đỉnh hơi lặp lại.
- **V2 và Roblox.** Giảm màu nền nắp và độ dài gờ sáng. Dùng mảng xám tím trung gian nối hai góc vát và dải sẫm ở chân. Cho pháp tuyến mặt rộng quyết định độ sáng khi xoay. Giữ gờ đứt trong atlas.

### 05 · Băng đạn

- **Quan sát.** Màu than tím gần như đồng đều, gân cong sáng một bên, sẫm một bên. Nét cọ hẹp gần miệng và cạnh trước. Có dải tối dưới đế và ngay trước guốc đáy.
- **Suy luận.** Biên độ thấp, phù hợp với kim loại sơn nhám. Gân nổi tạo highlight nhỏ. Khe gân gợi AO nhẹ. Không đủ bằng chứng để nhuộm cam toàn bộ băng đạn.
- **V1.** Nền đã gần đúng. Viền kéo dài và ít thay đổi, đầu gân chưa có cảm giác ăn vào thân.
- **V2 và Roblox.** Vẽ dải tối theo đường cong gân, thêm cọ ngắn ở mép, đổi nhẹ từ tím than sang tím lạnh. Tận dụng gân 3D và vát thật để ánh sáng thay đổi. Dùng vùng UV riêng cho nếp cong, không vẽ giả gân thứ hai.

### 06 · Ốp gỗ trước

- **Quan sát.** Màu giữa gần tay cầm. Vệt cam đào sáng rộng chạy ngang 1/3 phía trên, sáng hơn ở bên phải. Dưới hai hốc có mảng đỏ sẫm, góc phải có đầu nét gãy và cam vàng.
- **Suy luận.** Vùng sáng không trắng và vẫn giữ cam nên có thể là mảng sáng tô trên gỗ nhám. Hốc tối có chuyển sắc nâu. Sắc tím ở bóng viền khó xác nhận, chỉ dùng vừa đủ giảm độ bão hòa.
- **V1.** Dải sáng mỏng, hốc tối hơn mẫu và hai đầu gỗ cắt khá thẳng.
- **V2 và Roblox.** Mở rộng vệt đào thành hai lớp, thêm điểm sáng ngắt ở góc phải. Dùng khoảng cách đến miệng hốc và hai đai làm AO ngắn. Chuyển nâu sang tím xám nhẹ tại khe. Màu trong hốc nằm trong atlas, các lỗ lõm là hình học.

### 07 · Ống kim loại phía trên

- **Quan sát.** Dải tím bạc dài, mảnh hơn nòng, lõi gần #9B9BB1 ở x = 1.040, y = 272. Đến y = 284 đã về #615E71, đáy xấp xỉ #44363D. Mặt dưới gần gỗ ấm hơn mặt trên.
- **Suy luận.** Có thể là vùng phản xạ mờ và ánh cam dội từ ốp. Màu ấm không chứng minh tác giả đã mô phỏng GI. Nét cọ chạy dọc, tương phản thay đổi quanh tiết diện.
- **V1.** Dải trên tối và ngắn, vùng ấm dưới ống hơi đỏ. Khe sáng với phần gỗ cần giữ thông.
- **V2 và Roblox.** Dải hẹp sáng cao hơn dải ở nòng, hai đầu giảm gần khối đỡ. Đáy mang tông mận xám nhẹ, không cam rực. Dùng tọa độ góc quanh ống để tránh lặp từng mặt, giữ vùng sáng chính biến thiên theo ánh sáng thật.

### 08 · Nòng súng

- **Quan sát.** Xem mặt cắt ở mục 2. Biên sáng phụ, lõi màu bạc pha tím và bóng than có bậc riêng. Các nét sáng không đi hết chiều dài.
- **Suy luận.** Bề mặt đọc mịn hơn gỗ. Vệt sáng định hình độ cong dù số mặt ít. Màu cam yếu ở phần này, không có căn cứ thêm viền đồng chạy dọc.
- **V1.** Vùng giữa thiếu khoảng 34–37 mức RGB so với mẫu trong ô đo, mặt dưới gần đạt.
- **V2 và Roblox.** Dùng gradient theo tiết diện cộng các đầu nét cọ xô lệch và vùng tiếp xúc ngắn ở hai đầu. Tách highlight đèn khỏi sắc độ dạng dải. Giữ vật liệu ít bóng và silhouette tròn đa giác.

### 09 · Đầu nòng

- **Quan sát.** Khối lớn hơn nòng. Hai nét sáng ngắn ở nửa trên, ngắt bởi nền tím trung độ. Tại x = 1.522 có hai vùng sáng quanh y = 409 và 417. Rãnh hông gần đen và mép trước sáng từng đoạn.
- **Suy luận.** Nét phản chiếu được tách đôi để tả mặt cong. Chuyển từ oải hương sang tím than, không cần màu hắt từ gỗ ở xa. Vành có thể do vát bắt sáng hoặc đường vẽ mảnh.
- **V1.** Vệt sáng yếu, vành trước đều, lòng rãnh quá đồng nhất.
- **V2 và Roblox.** Tạo hai dải nét lệch độ dài trên cùng tiết diện, hạ sáng viền dưới theo mặt vát, tăng phân cấp rãnh bằng màu khoang. Giữ hốc thật, không vẽ đốm trắng lên miệng.

### 10 · Nẹp, gờ, nút, vòng bảo vệ và khối đỡ

- **Quan sát.** Mặt bên tối gần màu thân. Nút tròn sáng một phần chu vi, vài nét xiên trên các khối đứng. Bệ trước có một mặt nghiêng và một bậc ngang hứng sáng. Chỗ tiếp xúc gỗ có tông hơi ấm.
- **Suy luận.** Phản xạ cách điệu bằng gờ vát cục bộ và nét cọ, AO ngắn quanh chân. Không đủ dữ kiện để gán roughness riêng cho từng nút. Một số mặt không có nét cọ rõ.
- **V1.** Nẹp bên thân sáng hơn khoảng 14–19 mức, các cạnh có xu hướng sáng đều và bệ trước trông vuông.
- **V2 và Roblox.** Hạ trung độ nẹp, thay đổi độ rộng vát, chia lại mặt nghiêng ở bệ. Tô ấm ở chân gần gỗ và lạnh ở cạnh khuất. Chi tiết nhỏ dùng chung dải màu, giữ khoảng nghỉ giữa các điểm sáng.

## 4 · Quy tắc phối màu theo vật liệu

Gỗ sáng theo thớ và theo mảng lớn. Highlight giữ sắc vàng đào, hạ sáng bằng đỏ gạch rồi tím nâu ở mối nối. Kim loại có dải sáng hẹp hơn, ít bão hòa hơn, đi theo mặt cong và bị ngắt ở chân đỡ. Cùng một đèn, kim loại có thể đổi tương phản mạnh hơn gỗ. Không lấy màu trắng nguyên làm viền. Khi xem xám ở kích thước nhỏ, gỗ vẫn phải tách khỏi thân, băng đạn giữ một mảng và nòng không hòa với nền.

## 5 · Bảng quyết định cho các lần dựng sau

Đây là cách phân việc giữa hình học, màu texture và ánh sáng. Mỗi hàng là một lựa chọn cho V2, không phải khẳng định về công cụ vẽ concept. Các mã màu gốc ở mục 1 chỉ là mốc so ảnh dưới đèn studio.

| Vùng | Base color và biến thiên | Mảng vẽ tay và chuyển sắc | Nét cọ | Highlight phản chiếu | Highlight cạnh |
|---|---|---|---|---|---|
| Báng | Cam, vàng mật, đỏ gạch | Mặt lớn chéo, thu về cổ báng | Bản rộng, xơ ở hai đầu | Mờ, không có lõi trắng | Ngắt ở hai chỗ đổi góc |
| Tay cầm | Cam đậm, nâu đỏ | Nêm sáng dọc mặt chính | Nét dài song song, đầu khô | Ít và rộng | Một cạnh chính, đáy chìm |
| Thân | Xám tím, mảng tím lam | Nền chuyển nhẹ theo chiều cao | Ba cụm xiên, lệch độ dài | Khuếch tán, tương phản thấp | Ưu tiên đường đỉnh và mép lẫy |
| Nắp | Tím than, xanh xám | Hai bậc theo độ dốc | Vệt ngắn trên hai mặt lớn | Hẹp hơn thân | Gãy ở góc dốc |
| Băng đạn | Than tím, lạnh ở mép | Theo cung và chân gân | Nét ngắn, không lặp từng đoạn | Yếu | Đứt quãng dọc gân và guốc |
| Ốp | Cam vàng, đỏ nâu | Hai mảng đào và đỏ ở dưới | Chạy ngang, chặn bên phải | Mảng rộng giữ màu gỗ | Vài điểm cạnh hốc |
| Ống trên | Tím bạc, mận nhạt dưới đáy | Dải dài theo tiết diện | Mép hơi xô | Lõi hẹp phía trên | Thưa ở chân đỡ |
| Nòng | Bạc tím lạnh, than | Lõi, vai, giữa và đáy tách bậc | Thuôn theo trục | Dải chính ở gần 1/3 chiều cao | Gờ mảnh tách khỏi lõi |
| Đầu nòng | Xám tím, khe gần đen | Tách hai vệt ngắn | Khác chiều dài | Hai phản xạ phụ | Sáng một phần vành |
| Chi tiết | Dùng lại màu thân | Vài mảng theo hướng mặt | Một nét hoặc để trống | Nhẹ ở nút | Một phần chu vi hoặc góc |

| Vùng | AO cục bộ | Bounce light và color bleeding | Dịch sắc và màu bóng | Độ nhám cảm nhận và phản xạ cách điệu |
|---|---|---|---|---|
| Báng | Gần tấm đệm và cổ | Tím xám rất ít sát thép | Vàng cam → đỏ nâu → nâu tím | Nhám, mảng sáng giống vân |
| Tay cầm | Dưới đế và gần vòng | Giảm bão hòa ngay khe | Cam đỏ → nâu lạnh | Nhám, nét xiên ngắn |
| Thân | Lẫy, nẹp, chân nắp | Nâu đồng sát gỗ, vắng ở giữa | Tím xám → tím than | Mờ, phản xạ thành cụm cọ |
| Nắp | Chân nắp | Không đủ dấu hiệu hắt cam | Lam tím → than | Vệt ngang mờ trên mặt phẳng |
| Băng đạn | Miệng, gân, đáy | Không nhuộm màu gỗ | Tím tro → tím lạnh | Gân bắt sáng nhiều hơn mặt lớn |
| Ốp | Miệng hốc và đai hai đầu | Tím nhẹ sát đai, đáy hốc vẫn nâu | Cam → gạch → nâu tím | Nhám, sáng rộng |
| Ống trên | Chân khối đỡ | Hơi ấm ở mặt hướng về gỗ | Bạc lạnh → xám mận | Dải mịn, suy giảm ở hai đầu |
| Nòng | Bị giảm sáng ở chỗ ghép | Không kéo sắc cam qua toàn ống | Tím bạc → tím than | Mịn hơn gỗ, dải sáng rộng có lõi |
| Đầu nòng | Trong các rãnh | Không áp màu cam ở xa | Tím bạc → than tím sẫm | Hai vệt ngắn, không bóng gương |
| Chi tiết | Chân các khối, sát nút | Chỉ tô ấm ở chi tiết sát gỗ | Trung độ xám → lạnh trong khe | Dùng chung độ nhám của thân |

## 6 · Cấu hình V2 và ranh giới giữa màu vẽ và ánh sáng

- **Base color** là nền cục bộ trong `paint()`. **Midtone** là mảng trung độ chính còn lại sau khi thêm nét cọ. **Shadow** là dải tối có sắc, cộng AO mảnh theo khoảng cách tới khe. **Reflected light** là sắc hắt ở mặt đối diện vật liệu khác, giảm nhanh khi ra xa. **Highlight** gồm nét vẽ gợi bề mặt và thành phần sáng thật do đèn, độ nhám và hướng mặt quyết định.
- Atlas `palette.png` dùng sRGB 2.048 × 2.048. Ba hàng đầu gồm 12 ô 512 × 512, theo thứ tự báng, tay cầm, ốp, thân sau, nắp, băng đạn, đệm báng, khối sau, cầu nối, khối trước, đai, lá ngắm. Phần tư dưới có thêm một ô 512 × 256 cho thân phía lẫy và 28 dải 256 × 128. Mở `trim_rect()` và `trims` để tìm vị trí dải. Một số mặt đối xứng và cạnh dùng lại UV có chủ đích. Sửa một dải dùng chung sẽ ảnh hưởng nhiều mặt.
- Trong script, `steel_bounce()` và `wood_bounce()` đổi màu gần mối nối. `ao()` giảm sáng theo khoảng cách, không lưu bóng đổ dài. `face_latch()` giới hạn bóng lẫy ở đúng phía. `round_paint()` và `bind_uv()` dùng tọa độ góc quanh tiết diện. Đây là cách vẽ có chủ đích dựa trên từng vùng của mẫu, chưa phải hệ thống GI tự động.
- Hai vật liệu chia sẻ một atlas. Gỗ có Roughness 0,84 và Specular IOR Level 0,082. Kim loại sơn có Roughness 0,605 và Specular IOR Level 0,115. Metallic bằng 0 ở cả hai để giữ phản xạ dịu. Những giá trị này dành cho Principled BSDF trong tệp Blender, không phải số liệu khôi phục từ ảnh.
- Các góc vát có một đoạn, đã áp dụng vào lưới. Đế ngắm trước có hai mặt nghiêng lớn. Một số vùng đỉnh và góc khuất dùng tông trung gian thay cho viền sáng. Các nét trên băng đạn dùng chung tọa độ dọc cung để tránh lặp theo từng mặt.
- Camera chính trực giao, phương vị lệch 20,5° về phía đầu nòng và cao 13,4°. Cycles, Standard, nền trắng. Không dùng ảnh concept trong vật liệu hoặc cảnh render. Chỉ dùng chế độ phát sáng tạm thời cho ảnh chẩn đoán `albedo.png` sau khi lưu tệp chính.

## 7 · Kết quả kiểm tra dưới ánh sáng thay đổi

[Xem atlas dùng trong skill](../assets/textures/palette.png)

Các số sau lấy trung vị RGB trên 25 cột đã bù độ dốc. Đèn chính chuyển từ phía cao xuống thấp, giữ nguyên công suất, khoảng cách tới tâm, camera, texture và các đèn còn lại.

| Vị trí | Concept | V1 | V2 studio | V2 đổi đèn | Màu gốc V2 |
|---|---|---|---|---|---|
| Ống trên, (1040, 272) | #9B9BB1 | #78768E | #9999B1 | #7C7C91 | #808096 |
| Lõi nòng, (1290, 390) | #A09FB5 | #605E73 | #A2A1B8 | #88879B | #8D8DA1 |
| Vai sáng, (1290, 402) | #848399 | #615F73 | #88869D | #727084 | #747287 |
| Nửa dưới, (1290, 426) | #4C4A57 | #484757 | #444350 | #5B596A | #4F4D5E |
| Vệt trên đầu nòng, (1522, 409) | #9998AD | #726F87 | #9A98B1 | #807E94 | #7D7C91 |
| Vệt dưới đầu nòng, (1522, 417) | #9292A7 | #7E7B93 | #908EA3 | #7F7C91 | #7F7D91 |

**Diễn giải.** Lõi trên nòng giảm 26, 26, 29 mức RGB khi đổi đèn. Nửa dưới sáng lên 23, 22, 26 mức. Nét cọ và bậc màu trong albedo vẫn ở nguyên vị trí trên bề mặt. Phần chiếu sáng và specular thay đổi, không phải toàn bộ dải vẽ di chuyển. Trên vùng nòng 73 × 36 px, mẫu sáng quanh phân vị 95% là #A1A0B5 ở concept, #747289 ở V1 và #A09FB6 ở V2. Không dùng một điểm màu để kết luận toàn bộ model đã giống mẫu.

**Sai khác còn lại.** Ảnh gốc có vài nét vỡ tự do hơn. Một số mảng trên cạnh và góc khuất V2 còn đều do dùng lại UV. Gỗ tay cầm thiên cam sáng, nắp còn có điểm sáng cao hơn mẫu và rìa dưới ống trên có sắc nâu ấm rõ hơn. Khe trên ốp và vị trí một số gân không trùng từng pixel. Tỷ lệ diện tích giao trên hợp (IoU) của vùng vật phẩm chính đạt **95,93%** khi lấy pixel có ít nhất một kênh dưới 181 để loại nền và bóng nhạt, không dịch hay co giãn ảnh. Phép đo này chỉ phản ánh hình chiếu.

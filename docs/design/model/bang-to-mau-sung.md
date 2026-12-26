# Tô màu súng: việc của hình học, của ảnh màu và của đèn

> **Kiểu cũ, không dùng cho súng mới.** Tệp này thuộc khung súng ngày 18/12/2026 (nét cọ trên ảnh màu). Từ 25/12/2026 nhóm súng theo [`khung-sung.md`](khung-sung.md): tô phẳng từng mặt, vật liệu cố định, không vẽ nét cọ. Giữ lại để tra cách đọc ảnh mẫu và đo màu.

Rút từ quá trình tô khẩu súng trường mẫu (ba vòng, so với ảnh mẫu ở cùng máy ảnh và cùng cỡ ảnh). Đây là các **quyết định tái hiện đã kiểm**, không phải khẳng định về cách ảnh mẫu được vẽ: một ảnh đơn không cho biết chắc cường độ đèn, loại cọ hay độ nhám.

## Cách đọc ảnh mẫu

- Đọc hình khối trước, sắc độ sau. Thu ảnh về chiều dài khoảng 240 điểm ảnh để xem các nhóm vật liệu; mở 100% để xem nét cọ, UV và chỗ tiếp xúc; cuối cùng xoay vật để tìm mặt khuất thiếu chi tiết.
- Đo màu bằng code trên các ô nhỏ có cả chi tiết. Mỗi ô lấy ba mẫu: trung vị các điểm ảnh quanh phân vị 5%, 50%, 95% theo độ sáng. Không lấy trắng nền làm mốc sáng.
- Màu đo trên ảnh đã có đèn, không phải màu gốc của vật liệu. Một ô đo lọt vào hốc hay rãnh sẽ cho mẫu tối sai: đọc số cùng với hình.
- Tách ba thứ: **quan sát** (màu, vị trí, hình nét), **suy luận** (đèn, độ nhám, ánh hắt), **quyết định** (cách tái hiện).

## Ai làm gì

| Thành phần | Cách đã dùng | Cách kiểm |
|---|---|---|
| Màu nền, trung độ, biến thiên | Một atlas sRGB; từng vùng có nền cục bộ và mảng trung độ lớn | Xem ở chế độ phẳng có ảnh màu; các chất vẫn tách nhau khi thu nhỏ |
| Mảng vẽ tay, chuyển sắc, nét cọ | Nét có đầu gãy, xếp lớp theo thớ gỗ hoặc theo hướng mặt thép; một chuyển sắc nhẹ nối hai mảng | Không nhiễu phủ kín; có khoảng nghỉ; hướng nét có chủ đích |
| Dịch sắc, màu bóng | Bóng ngả lạnh hoặc đỏ nâu theo chất, vùng tối vẫn có màu | Xem mặt khuất và chân đế ở phía bên kia |
| Che khuất (AO) | Tô sẫm cục bộ sát mối nối và hốc, giảm theo khoảng cách tới khe; không lưu bóng đổ dài | Xoay mặt mà đường đen còn nặng thì thu ngắn vùng tối |
| Ánh hắt giữa hai chất | Chút ấm trên thép sát gỗ, chút tím xám trên gỗ sát thép | Chỉ gần chất bên cạnh, giảm nhanh; không nhuộm cả khối |
| Phản xạ cách điệu | Dải sắc hơi sáng quấn theo tiết diện, lõi ngắn, vai rộng | Gỗ dịu và rộng; thép hẹp hơn; không ảnh môi trường sắc nét |
| Sáng ở cạnh | Nét sáng chọn lọc trong atlas, cộng mặt vát và đèn diện tích | Đổi hướng đèn: chỗ bắt sáng phải đổi, nét cọ vẫn bám UV |

## Theo từng vùng

| Vùng | Nền và biến thiên | Mảng và chuyển sắc | Nét cọ | Sáng phản chiếu | Sáng ở cạnh |
|---|---|---|---|---|---|
| Báng gỗ | Cam, vàng mật, đỏ gạch | Mặt lớn chéo, thu về cổ báng | Bản rộng, xơ hai đầu | Mờ, không lõi trắng | Ngắt ở hai chỗ đổi góc |
| Tay cầm | Cam đậm, nâu đỏ | Nêm sáng dọc mặt chính | Nét dài song song, đầu khô | Ít và rộng | Một cạnh chính, đáy chìm |
| Thân | Xám tím, mảng tím lam | Nền chuyển nhẹ theo chiều cao | Ba cụm xiên, dài ngắn lệch nhau | Khuếch tán, tương phản thấp | Đường đỉnh và mép cần gạt |
| Nắp thân | Tím than, xanh xám | Hai bậc theo độ dốc | Vệt ngắn trên hai mặt lớn | Hẹp hơn thân | Gãy ở góc dốc |
| Băng đạn | Than tím, lạnh ở mép | Theo cung và chân gân | Nét ngắn, không lặp từng đoạn | Yếu | Đứt quãng dọc gân và guốc |
| Ốp gỗ trước | Cam vàng, đỏ nâu | Hai mảng đào và đỏ ở dưới | Chạy ngang, chặn bên phải | Mảng rộng giữ màu gỗ | Vài điểm cạnh hốc |
| Ống trên | Tím bạc, mận nhạt dưới đáy | Dải dài theo tiết diện | Mép hơi xô | Lõi hẹp phía trên | Thưa ở chân đỡ |
| Nòng | Bạc tím lạnh, than | Lõi, vai, giữa, đáy tách bậc | Thuôn theo trục | Dải chính ở gần một phần ba chiều cao | Gờ mảnh tách khỏi lõi |
| Đầu nòng | Xám tím, khe gần đen | Hai vệt ngắn tách nhau | Dài ngắn khác nhau | Hai phản xạ phụ | Sáng một phần vành |
| Chi tiết nhỏ | Dùng lại màu thân | Vài mảng theo hướng mặt | Một nét hoặc để trống | Nhẹ ở nút | Một phần chu vi hoặc góc |

| Vùng | Che khuất cục bộ | Ánh hắt | Dịch sắc khi tối dần | Cảm giác bề mặt |
|---|---|---|---|---|
| Báng gỗ | Gần tấm đệm và cổ | Tím xám rất ít sát thép | Vàng cam, đỏ nâu, nâu tím | Nhám, mảng sáng giống vân |
| Tay cầm | Dưới đế và gần vòng cò | Giảm bão hòa ngay khe | Cam đỏ, nâu lạnh | Nhám, nét xiên ngắn |
| Thân | Cần gạt, nẹp, chân nắp | Nâu đồng sát gỗ, vắng ở giữa | Tím xám, tím than | Mờ, phản xạ thành cụm cọ |
| Băng đạn | Miệng, gân, đáy | Không nhuộm màu gỗ | Tím tro, tím lạnh | Gân bắt sáng hơn mặt lớn |
| Ốp gỗ trước | Miệng hốc và đai hai đầu | Tím nhẹ sát đai, đáy hốc vẫn nâu | Cam, gạch, nâu tím | Nhám, sáng rộng |
| Ống, nòng | Chân khối đỡ, chỗ ghép | Hơi ấm ở mặt hướng về gỗ, không kéo cam qua cả ống | Bạc lạnh, xám mận, tím than | Mịn hơn gỗ, dải sáng có lõi |
| Đầu nòng | Trong các rãnh | Không | Tím bạc, than tím sẫm | Hai vệt ngắn, không gương |

## Atlas của khuôn

- Một ảnh 2.048 × 2.048 sRGB, đóng gói trong tệp khuôn. Ba hàng trên là 12 ô 512 × 512, theo thứ tự: báng, tay cầm, ốp trước, thân sau, nắp thân, băng đạn, đệm báng, khối thước ngắm, cầu nối, khối trước, đai, lá ngắm. Phần tư dưới có một ô 512 × 256 cho mặt thân phía cần gạt và 28 dải 256 × 128 cho ống, nòng, gờ và chi tiết nhỏ.
- Mặt đối xứng và cạnh dùng lại UV có chủ đích: sửa một dải dùng chung là sửa nhiều mặt. Mặt nào có chi tiết chỉ ở một phía (bóng cần gạt) thì có UV riêng.
- Phần trụ trải UV theo góc quanh tiết diện, để dải sáng quấn đúng quanh ống. Nét trên băng đạn dùng chung tọa độ dọc cung, tránh lặp theo từng mặt.
- Vật liệu trong Blender: gỗ nhám 0,84, thép sơn nhám 0,605, Metallic 0 ở cả hai để phản xạ dịu.

## Bộ phận mới của một khẩu khác

1. Tìm bộ phận **cùng vai, cùng chất** trong khuôn (mặt gỗ lớn, mặt thép lớn, trụ, chi tiết nhỏ) và trải UV của bộ phận mới vào ô hoặc dải của nó, giữ hướng nét: gỗ theo thớ dọc khối, thép xiên theo mặt, trụ theo góc quanh tiết diện.
2. Bộ phận dài hơn ô gốc quá 1,3 lần thì không kéo giãn UV (nét cọ sẽ bị kéo dài thấy rõ): chia mặt thành hai đoạn dùng hai ô, hoặc vẽ ô mới theo bảng trên.
3. Vẽ ô mới: nền cục bộ, mảng trung độ, hai tới bốn nét có đầu gãy, bóng có sắc sát khe, rồi mới tới nét sáng. Không lấy màu trắng làm viền.
4. Render cạnh khuôn, cùng đèn. Nhìn ra chỗ nào "vẽ mới" thì chưa đạt.

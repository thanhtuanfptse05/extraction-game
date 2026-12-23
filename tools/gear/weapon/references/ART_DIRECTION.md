# Chuẩn mỹ thuật dùng chung · Field Weapon 1.0

Đọc hình khối trước, đọc sắc độ sau. Thu ảnh về chiều dài khoảng 240 px để kiểm tra các nhóm vật liệu. Mở ở 100% để nhìn vệt cọ, UV và điểm tiếp xúc. Cuối cùng xoay vật phẩm để phát hiện mặt khuất thiếu chi tiết hoặc mảng sáng bị vẽ cứng theo camera.

## Khối và đường bao

Với mẫu mới, đặt [tỷ lệ ngoại hình](PROPORTIONS.md) trước khi chọn độ dày mặt vát. Đường bao lấy từ đúng biến thể. Dùng chung cách vẽ và chất liệu với AK-47, Glock 17. Nếu chi tiết biến mất khi thu nhỏ, thử đổi tương phản, khoảng âm hoặc góc máy trước khi tăng kích thước khối. Với shotgun hai nòng ngang, giữ hai vệt phản sáng riêng và hai tâm miệng cùng cao trong không gian vật phẩm.

- Ưu tiên khối chính có bề dày thật, mặt lớn yên, tiết diện ít cạnh có chủ đích. Kiểm tra đường bao cả hai mặt và từ trên. Giữ đặc điểm riêng của từng mẫu, kể cả các khoảng trống nhìn xuyên.
- Một mặt vát phẳng nối hai mặt kề. Tăng bề rộng theo độ lùi trên hai mặt. Giữ hướng các dốc tạo hình, cổ thắt, rãnh và thành mỏng. Cạnh gần vuông có thể cắt trực tiếp bằng hai đầu đoạn chéo. Khi thêm góc mới, kiểm tra giao lưới, vị trí đỉnh và UV ở cả hai đầu dải.
- Dùng hình học cho vùng làm đổi silhouette, phần nhô cao hoặc hõm sâu. Dùng màu cho nét xước, khe tiếp xúc và ánh hắt nhỏ. Ngân sách tam giác phải dựa trên hình chiếu và mức chi tiết của từng mẫu. Với AK-47, số đỉnh và tam giác đã được khóa theo [hồ sơ mẫu](MODEL_GUIDELINES.md).

## Phân công giữa texture và ánh sáng

| Thành phần | Cách đã dùng ở mẫu đầu tiên | Cách kiểm tra khi áp vào mẫu khác |
|---|---|---|
| Base color, midtone và biến thiên | Một atlas sRGB, từng vùng có nền cục bộ và mảng trung độ lớn | Xem ở chế độ Flat + Texture. Duy trì độ tách giữa các vật liệu khi thu nhỏ |
| Hand-painted shading, gradient, brush stroke | Nét cọ có đầu gãy, xếp lớp theo thớ gỗ hoặc hướng mặt kim loại. Một chuyển sắc nhẹ nối hai mảng | Tránh nhiễu phủ kín. Giữ khoảng nghỉ và hướng nét có chủ đích |
| Hue shifting, shadow tint | Dịch sắc bóng về phía lạnh hoặc đỏ nâu theo chất liệu, giữ màu trong vùng tối | Kiểm tra các mặt khuất và chân đế ở phía đối diện |
| Ambient occlusion | Màu vẽ sẫm cục bộ sát mối nối và hốc. Sàn studio dùng AO tạo bóng tiếp xúc riêng | Thu ngắn vùng tối nếu xoay mặt mà đường đen vẫn quá nặng |
| Bounce light, color bleeding | Một chút ấm trên kim loại áp gỗ và một chút tím xám phía gỗ áp thép | Chỉ đặt gần vật liệu lân cận, giảm nhanh theo khoảng cách. Không nhuộm cả khối |
| Phản xạ cách điệu, độ nhám | Dải sắc hơi sáng quấn theo tiết diện, lõi ngắn và vai rộng. Độ nhám và specular riêng theo chất liệu | Giữ gỗ dịu và rộng. Kim loại bắt sáng hẹp hơn, tránh ảnh môi trường sắc nét |
| Edge highlight, specular highlight | Nét sáng chọn lọc trong atlas kết hợp pháp tuyến mặt vát và đèn diện tích | Đổi hướng sáng trên bản kiểm tra. Phần bắt sáng phải thay đổi, nét cọ vẫn bám UV |

**Bằng chứng và suy luận.** Hình minh họa cho thấy vị trí và bề rộng mảng sáng. Một ảnh đơn không cho biết chắc chắn cường độ GI, góc đèn, loại cọ hay độ nhám. Các tham số Blender là quyết định tái hiện đã kiểm tra. Chỉ dùng phản chiếu gương, bản đồ PBR hay bóng dài cố định khi có phê duyệt riêng cho hướng mỹ thuật mới. Mẫu hiện tại không dùng các hiệu ứng đó.

## Duyệt ảnh và chuyển sang môi trường khác

Giữ nền trắng, bóng tiếp xúc mỏng, camera trực giao và khoảng trống hai đầu. Duyệt góc ba phần tư để thấy độ dày, hai mặt bên để so đường bao và mặt trên để phát hiện lệch trục. Đọc atlas như màu bề mặt sRGB. Đèn Blender, bóng sàn và đáp ứng specular phụ thuộc môi trường. Khi thử trong Studio, xem cả vùng sáng lẫn vùng râm và kiểm tra độ tương phản ở khoảng cách chơi.

[Phân tích 10 bộ phận AK-47](AK47_ANALYSIS.md) lưu các quan sát, dải màu, phép thử đổi đèn và cách diễn giải từng vùng. Tọa độ điểm ảnh, bảng màu, góc và số đo trong đó là dữ liệu của nguyên mẫu. [Hồ sơ V2.3](MODEL_GUIDELINES.md) quyết định cấu hình hiện hành.

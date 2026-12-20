# Dựng túi vải có độ phồng

Bắt đầu từ ô tham chiếu gần nhất. Ghi kích thước miệng, thân, đáy và đường may theo chiều rộng, sâu, cao. Đánh dấu tấm cứng, vị trí dây căng, túi rỗng, túi chứa đồ và phía áp người. Mặt trước của ba lô hướng +Y trong Blender. Mặt trước của giáp và bộ dụng cụ hướng −Y.

## Quy trình

1. Đo mặt giữa theo hai đường cắt ngang và dọc. Nếu chỉ bo bốn cạnh, các điểm giữa vẫn đồng phẳng. Tạo thêm hàng đỉnh theo cả hai trục, ưu tiên lớp ngoài và những đai chạy qua tâm.
2. Tạo độ cong từ mép may vào giữa. Trong khung cục bộ của từng ngăn, đặt u và v từ −1 đến 1 và đẩy theo pháp tuyến ngoài. Dùng g = max(0, 1 − u²) × max(0, 1 − v²). Khởi điểm cho túi mềm là g mũ 1,2 nhân 7–14% cạnh ngắn của mặt túi. Đây là khoảng thử riêng của bộ Field. Điều chỉnh theo ảnh, độ cứng và phần nhô sẵn của thân. Tránh cộng hai lần khi thân và nắp lồng nhau.
3. Giữ mép ráp thấp và giảm biên độ dưới dây nén hoặc khóa kéo. Đẩy lệch đỉnh nhẹ theo trọng lượng đồ bên trong. Giữ đường vai, tấm lưng, khung và mốc gắn. Với túi hông, đổi trục theo pháp tuyến túi. Kiểm đường bao từ cạnh và trên xuống.
4. Cho lớp lót, nắp, nhãn và đai mềm đi theo cùng trường biến dạng tại vị trí thực của mỗi đỉnh. Chia đoạn đai dọc theo hướng cong. Khóa cứng di chuyển theo điểm bắt chung hoặc giữ nguyên với phần neo. Không uốn răng khóa. Kiểm độ hở ở hai mép và giữa từng dải, nhất là ba hàng MOLLE ở Sand Fox và Jackal.
5. Kiểm giao chạm giữa các khối, tự cắt trong từng khối, mép kín, hướng mặt và UV trên cả hai đường chéo của quad. Đếm tam giác sau khi xuất. Nếu thiếu ngân sách, ưu tiên mặt túi và chi tiết nhận diện, tiết giảm các đoạn khuất. Đối chiếu ảnh trước và sau ở cùng góc. Kích thước hộp bao chịu ảnh hưởng của quai, tay cầm và khung nên có thể giữ nguyên dù mặt đã cong.
6. Mở lại BLEND và nhập lại FBX. Đo lại tâm hộp bao, mốc gắn và kích thước theo stud. Khi có bản đeo, kiểm cả hai tư thế. Kết quả thử trong Studio thuộc đúng file và rig đã thử. Không gán số đo sau khi đeo của bản cũ cho bản mới.

## Phạm vi

| Nhóm | Áp dụng | Giữ nguyên |
| --- | --- | --- |
| Ba lô | Vỏ mềm, ngăn phụ, nắp và đai đi kèm. Ưu tiên ngăn ngoài của mẫu chống va đập | Tấm chắn cứng, khung, đệm áp lưng và mốc BodyBackAttachment |
| Hòm và vật chứa đồ | L11 và L15 dùng tiết diện phồng, đai theo thân và đệm đáy | Tay xách cứng, khóa, thẻ, L06 và các vỏ hộp cứng |
| Túi ngực T01–T06 | Thân các ngăn, nắp túi và túi dưới | Quai, khóa, thiết bị, kẹp, ăng-ten và điểm gắn. Mặt trước hướng −Y |
| Giáp Master | Chỉ tạo độ dày cho đệm vai và các đai | Mặt ngực để trống túi. Giữ nguyên tấm cứng, cổ, tay và khớp |
| Y tế | FirstAidPouch, LargeFirstAidBag, MilitaryMedicPack, TraumaKit, túi bên RecoveryKit | Hộp cứng, lọ thuốc, dụng cụ bên trong và phần cứng của tay cầm |
| Sửa chữa | Thân vải, túi phụ, má hông, đai và phù hiệu vải | Quai cầm, gờ bảo vệ, chốt và khóa |

Không áp mặc định cho vỏ mũ, báng súng, lưỡi dao, đồ hộp hay chai. Với model mới, xác định vật liệu và khu vực cần độ phồng trước khi thêm tên chi tiết vào bộ dựng.

## Cơ sở kỹ thuật

Tham khảo hướng dẫn Blender về [áp lực trên vải](https://docs.blender.org/manual/nl/4.2/physics/cloth/settings/physical_properties.html), [ghim đỉnh tại mép](https://docs.blender.org/manual/en/4.4/physics/cloth/settings/shape.html) và [biến dạng lưới](https://docs.blender.org/manual/nl/5.3/modeling/modifiers/deform/mesh_deform.html). Các hàm Field tính trực tiếp tọa độ đỉnh để giữ kết quả dựng ổn định và xuất lưới tĩnh cho game. Các hệ số trong mã là lựa chọn tạo hình theo ảnh.

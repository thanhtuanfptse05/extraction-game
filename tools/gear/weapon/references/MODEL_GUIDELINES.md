# Hồ sơ mẫu · AK-47 V2.3

## Mốc duyệt

V2.3 là bản người dùng chốt. Nguyên mẫu thử có `chamfer_scale = 1.30`. Tệp [ak47.blend](../assets/ak47.blend) giữ đúng hình học khi hiển thị của V2.3, đổi số mặc định về 1.00, thêm hai camera bên, chọn và ghim `WP_AK47_Grip` trong bảng Properties. Bốn camera cũ, đèn, UV và atlas được giữ. `Concept` là góc đối chiếu lịch sử. Tệp kết quả mở với camera render `Three-quarter`.

| Thuộc tính | Cấu hình đã duyệt |
|---|---|
| Lưới | 31 mesh độc lập trong `LOW`, 1.632 đỉnh, 3.144 tam giác khi xuất. Thứ tự trục X, Y, Z tương ứng 0,3273 × 3,5996 × 1,4165 stud |
| Tâm | Empty `WP_AK47_Grip` tại gốc, +Y hướng trước, +Z hướng lên, quy ước dự án 0,28 m/stud |
| Gỗ | Ba mảng cam, nét mật ong và đỏ gạch. Roughness 0,84. Specular IOR Level 0,082 |
| Thép sơn | Xám tím và dải bạc ngắt đoạn theo tiết diện. Roughness 0,605. Specular IOR Level 0,115 |
| Atlas | [palette.png](../assets/textures/palette.png), 2.048 × 2.048 sRGB. Hai vật liệu đều có Metallic 0 |
| Studio | Cycles CPU, 16 samples, Standard, đèn Softbox 35 W, Fill 26 W và Rim 13 W. Bốn ảnh trực giao |

## Chỉnh vát trong Blender với bản đầy đủ (`--full`)

Mở `weapon.blend` trong thư mục đã tạo. Trong cột bên phải chọn hình vuông màu cam Object Properties, mở Custom Properties hoặc gõ `chamfer` vào ô tìm của bảng này. Nếu chưa thấy, chọn `WP_AK47_Grip` trong Outliner. Nhấp đúp ô `chamfer_scale`, gõ `1.05` và nhấn Enter. Nếu cần xem thông số của bộ phận khác, bỏ ghim ở đầu bảng. Để trả về mẫu đã duyệt, nhập `1.00`. Không chuyển thang thử cũ 1.30 vào ô này.

- Hai shape key lưu hình học V2 và đích V2.3. Driver số học cho trọng số `1 + (s - 1) × 13/3`. Với `s = 1.00`, trọng số là 1, khớp V2.3. Với `s > 1`, dùng ngoại suy tuyến tính có giới hạn. Kiểm tra lại giao mặt ở mỗi lần sinh.
- **9 khối vát ngoài** gồm Body, RearSight, GripSeat, MagazineSeat, Shoe, Forewood, Bridge, ForwardBlock, SideBand. Ví dụ ForwardBlock có offset nguyên mẫu 7 đơn vị dựng, V2.3 tương ứng 9,1. Rãnh trong ốp trước giữ nguyên.
- **4 tiết diện cắt trực tiếp** gồm Heel, Handle, Ferrule, SightBase. Hai mặt trên bệ ngắm từng có độ lùi 17 và 26, mức duyệt là 22,1 và 33,8. Chỉ thay các đầu đoạn đã đánh dấu. **2 mút chọn riêng** của Stock và Cover giữ nguyên dốc thiết kế.
- **16 mesh giữ nguyên** gồm ống, đầu nòng, lá ngắm, băng đạn cong, gân và các chi tiết mảnh. Không còn Bevel Modifier sống trong mẫu. Mặt vát đã áp vào lưới với một segment. Giữ nguyên topology, hướng cắt và UV. Hệ số điều chỉnh độ lùi danh nghĩa, một số góc có bevel phụ cố định nên bề rộng nhìn thấy không tăng tuyến tính tuyệt đối.
- Dải V1 là 0.80–1.20. Để đổi một góc ngoài danh sách, cần tạo lại cặp shape key đã duyệt và xác minh lại UV cùng khoảng hở. Đừng đổi tất cả mesh bằng một modifier.

## Dựng, xuất và kiểm tra

[design.py](../scripts/design.py) lưu registry và phiên bản. [reference.py](../scripts/reference.py) sao chép và kiểm SHA-256 của hai tài nguyên trước khi mở. [geometry.py](../scripts/geometry.py) kiểm tra driver, sau đó [materials.py](../scripts/materials.py) kiểm hai liên kết Base Color. Mẫu được lưu trong vùng tạm, chỉ đưa ra thư mục kết quả sau khi hoàn thành.

[export.py](../scripts/export.py) lấy lưới đã tính shape key, xuất 31 mesh và một Empty gốc, FBX tĩnh -Z forward, Y up. [validation.py](../scripts/validation.py) kiểm vị trí, UV theo đỉnh và đường nối, tâm, vật liệu, mép hở, hướng mặt, thể tích có dấu, đỉnh trùng, mặt suy biến, tự cắt, kết nối và kích thước. Tệp FBX được nhập vào cảnh trống, ngắt dò ảnh ngoài thư mục. Đặt PNG bên cạnh FBX khi di chuyển. Sắc độ khi chơi cần được đánh giá trong môi trường đích.

[studio.py](../scripts/studio.py) mở lại kết quả đã lưu trước khi render. Góc ba phần tư dùng camera gốc, hai góc bên nhìn từ ±X nâng 4° để thấy bóng, ảnh trên dùng Overhead. Sàn AO chỉ giãn theo X ba lần lúc render hai góc thấp để giữ nền trắng. Để render thủ công hai góc này trong Blender, chọn `Studio floor` và đặt Scale X bằng 3 trong bản sao. Các ảnh có kích thước 1.672 × 941, riêng ảnh trên 1.672 × 480.

## Recipe và giới hạn

Recipe v1 lưu `design`, seed, phiên bản, mã kiểm tra template và atlas, `chamfer`, `surface`, `studio`, `statistics`, `fbx` và SHA-256 của bảy đầu ra. `record_hash` tính trên JSON chuẩn hóa trước khi thêm trường này. Replay cần recipe tương thích và đúng gói skill. Tệp Blender và FBX có thể khác byte khi lưu lại do metadata. So sánh hình học đã tính, UV, chất liệu và ảnh đã giải mã. Mã kiểm tra dùng phát hiện thay đổi, không xác thực tác giả.

Trình xuất lại yêu cầu tệp chỉnh sửa vẫn đúng hệ phân cấp, tên mesh, atlas đóng gói, hai vật liệu, ngân sách hình học và kích thước trong dung sai 0,003 stud mỗi trục. Chỉnh thanh vát rồi lưu bản sao là trường hợp được hỗ trợ. V1 chưa xử lý bất kỳ tệp Blender tùy ý nào. Khi thêm mẫu khác, khai báo registry, đường dẫn tương đối, các phần được phép chỉnh và quy tắc kiểm riêng. Dùng phiên bản mẫu mới khi thay hình học hoặc texture.

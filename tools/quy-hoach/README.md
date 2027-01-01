# Bàn quy hoạch Cửa Hầm

Mở trực tiếp `build/Quy-hoach-Cua-Ham.html` bằng Chrome hoặc Edge. Trang đã có thư viện, không cần máy chủ. Lần đầu mở 04, khu định cư chân vách. Tab 03 giữ phương án chữ nhật. Bấm 01 để xem danh mục bên trái và lưới trống. Bấm **02** để xem bố cục cũ đã lỗi thời. Dùng **Đã đặt** để chọn khu bị che, **Vùng lỗi** để bật/tắt tô đỏ. Nhãn nhỏ có thể tự ẩn khi thu xa. Chọn thẻ để xem đầy đủ.

Nút **Xuất dự án** có bốn lựa chọn. Gói ZIP chứa bản sao HTML ngoại tuyến, JSON bốn bản, CSV, GLB từng cụm và cảnh ghép, PNG, báo cáo, hướng dẫn phân tích. Lúc chưa xếp gì ở bản 01 thì cảnh đó rỗng. Bản lưu trình duyệt gắn với đường dẫn và hồ sơ trình duyệt. Sao lưu JSON trước khi chuyển máy hoặc cập nhật. Nhập lại sẽ thay các bản có trong tệp.

## Tạo lại khi cập nhật model

Từ gốc worktree quy hoạch, đặt các worktree nguồn cạnh nhau. Tên thư mục và danh sách nguồn trong extract.py. Cần Blender 5.3, Python với NumPy, Shapely 2, Playwright Chromium và npm. Không sửa nguồn. Mỗi lần chạy kiểm tra trình duyệt tạo lại gói ví dụ trong build, lưu riêng các bản đã chỉnh.

```powershell
New-Item -ItemType Directory -Force build/qh
npm.cmd install --prefix build/qh --no-audit --no-fund clipper-lib@6.4.2 fflate@0.8.2
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b -t 6 --disable-autoexec --python-exit-code 1 -P tools/quy-hoach/extract.py
python -B tools/quy-hoach/measure.py
python -B tools/quy-hoach/build.py
python -B -X utf8 tools/quy-hoach/test_ui.py
```

Bộ trích lấy prop_base_yard.blend từ Can-Cu-85-Bao-Duong.zip, giữ hệ số có sẵn. Lọc nền chụp, thư viện rời, bản cũ và bản trưng bày. Đường bao là hợp các tam giác chiếu theo trục đứng, lưới tính 0,001 stud, dung sai giản lược 0,012 stud. Đo chiều dài, rộng và cao bằng cực trị đỉnh trước khi giản lược. X về đông, Z về nam, Y lên. Gốc XZ ở tâm hộp bao, cao độ theo nguồn. Mỗi GLB giữ tam giác và màu đỉnh gần đúng. Bộ này phục vụ phân tích, không thay cho bản nguồn có vật liệu, phân cấp, tương tác và va chạm.

Danh mục cập nhật khi chạy lại bộ sinh. Muốn thêm họ model mới cần khai báo nguồn, tên, nhóm và cách ghép. Mốc ghép tường lấy theo tim, có phần chân cột lồng nhau. Cảnh báo hình chiếu không chứng minh nhân vật có đi qua được hay không.

## Bản 03
Khung 896 × 712 stud, tim tường 888 × 704. Dùng 196 nhịp 16 stud, trong đó có 17 tháp và 4 nhịp góc, thêm hai cổng 24 stud và hai cột kết thúc. Tường khóa theo nhóm khi mở, có thể mở khóa rồi tách. Vị trí ăn khớp đầu nối được kiểm độc lập với diện tích giao của chân cột. Nút Đường cho sửa điểm tim, Esc thoát. Đường và sân là lớp đề xuất nằm trên mặt phẳng, không tự tìm đường khi di chuyển công trình. Màu vàng là trục chính, cam là đường xe, xanh ngọc là lối đi bộ, xanh lam là hậu cần.

Bản 03 dùng chung thư viện model với bản 01 và 02. Tệp lưu chỉ có hai bản vẫn nhập được, 03 sẽ được tạo mặc định. Bấm Xuất dự án để tải prompt riêng hoặc ZIP có PHAN-TICH-AI.md và duong-di.json. Khi dựng lại, extract.py trích thêm nhịp tường góc từ prop_perimeter.blend, tham số --edge chỉ cập nhật phần này nếu đã có dữ liệu cũ.

## Bản 04

Mặt vách là đường Z = 0. Đo riêng hầm cùng cửa và 21 mô-đun hạ tầng bằng extract.py -- --foothill khi chỉ cập nhật nhóm này. Chạy lại measure.py, build.py rồi test_ui.py. Không đặt khối núi cũ đè lên hầm. Hai đầu tường chạm vách, các chân trụ được phép ăn vào đá. Khóa sẵn tường, hầm và trường bắn. Chọn Đã đặt để mở khóa nếu cần. Khi thu nhỏ, một số nhãn nhường chỗ cho đường đi.

Diện tích ngoài trời chỉ tính phần mặt đất phía trước vách của hầm và trường bắn. Kiểm chồng lấn vẫn xét cả phần ngầm. Chiều dài mạng đường là tổng chiều dài các tuyến tim. Hình chiếu đường tính hợp với sân. Mở duong-di.json để xem ống và hàng rào minh họa. Những nét này cố định theo tọa độ, không đi theo cụm khi kéo. Cảnh GLB không chứa vách núi dự kiến, ghim, ống hay rào mềm.

Bản 04 mở rộng lưu riêng với khóa districts04. Bỏ chọn để hiện Xem xóm dân và Xem chợ. Vừa khung đưa về toàn cảnh. Các nút xem gần dùng vị trí thực của nhà phía tây và quầy đang hiện. Sân giao dịch là đoạn đi bộ rộng 60 stud. Khi nhập JSON cũ có 04, bố cục nhập sẽ thay bản đang xem.

## Bổ sung sinh hoạt ở bản 04

Trang lưu vào khóa daily04 để không ghi đè bản cũ. Bấm vào vùng trống rồi chọn Khu sinh hoạt để xem gần các cụm giữa. Mỗi cụm kéo được độc lập. Tách cụm để đổi từng mô-đun. Đường và ống nước không tự đi theo khi kéo. Nguồn 16 mô-đun bổ sung nằm trong daily.json. Khi chỉ thay nhóm này, chạy lệnh Blender ở trên với tham số -- --daily rồi chạy lại các bước đo, dựng HTML và kiểm. Bản trích toàn bộ đã bao gồm nhóm này.

Bản 04 đổi chỗ lưu riêng bằng khóa south04. Xem xóm dân phóng gần 18 nhà ở cung tường Nam. Góc sản xuất & sinh hoạt phóng gần các cụm phía tây khu chỉ huy. Hình và dữ liệu gửi phân tích đã đổi theo vị trí này.

Bản chỉnh đường dùng khóa lanes04. Chọn Xem xóm dân để thấy P1, P2, P3. Hai lối đầu qua dãy giữa, lối thứ ba hướng quán rượu. Chọn Góc sản xuất & sinh hoạt để xem trục đường vàng giữa các cụm.

Bản 04 điều chỉnh trường bắn lưu riêng bằng khóa recess04. Chọn Trường bắn để xem cửa, sảnh và vạch bắn. Theo prop_range.py, mặt cửa ở Y cục bộ bằng 0 và sân sâu 22 stud. Khi đổi địa hình cần chừa hốc cửa, lối vào và hai mái che. Hình vách chỉ là ký hiệu quy hoạch.

Bản mở chợ lưu riêng dưới khóa trade04. Chọn Xem chợ để thấy mũi tên chỉ hướng quầy, Góc Đông Nam để xem các trạm. Khối sân đáp là mặt dự kiến, tính trong đường và sân. Dùng -- --east với extract.py để cập nhật riêng 13 mô-đun chỉ huy và trường bắn 04. Bản trích đầy đủ đã có bước này.
Bản gọn đường lưu dưới khóa avenue04. Mặt chợ tiếp cận từ phố vàng. Các khối Đông Nam vẫn là bố trí minh họa trong khi chờ duyệt mẫu.

04S dùng khóa openPlaza04S. Bấm Sảnh để xem vòng và Điện để đổi lớp hiển thị. Lưu bố trí trụ trong power, xuất các dây nhánh trong dien-va-sanh.json. Hình 3D chỉ dùng các chi tiết đã có. build.py dùng power04s.json. Chạy review04s.py sau build để xuất current-04s.json và kiểm lưu trụ. Muốn tính lại vị trí, dùng bản sao current-04s.json tại build/qh/04s/check.json cho power04s.py rồi build và kiểm lại. Không ghi đè current.json của 04R.

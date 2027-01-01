# 15.03 · Icon súng mẫu C trong kho · Bộ 20

**Tuán đã duyệt cả 20 khẩu và giao thay vào game** · Codex · codex/tiep-quan-gd4-tich-hop · nền d67b55a0. [Sổ](../tasks/GD4-tich-hop.md) · [Mẫu C đã duyệt và bốn mã SHA-256](GD4-tich-hop-15.03-Icon-Sung-Kho.md).

> oke vẽ tiếp 16 khẩu còn lại theo mẫu C rồi đặt chung cả 20 khẩu với mấy icon khác trong kho đồ cho tôi xem nhé.

Giữ đúng 4 PNG mẫu C, chiếu ngang model 16 khẩu còn lại và vẽ minh họa 512 × 512 px theo màu, viền, ánh sáng và độ dày từng phần của C. So đủ 20 khẩu trên cùng lưới kho có vật phẩm gốc, xem gần và xem ô 62/96 px. Kiểm đường bao, tính duy nhất, chỗ trống, nguồn và kích thước trên trình duyệt. Ở bước vẽ thử chỉ dùng phiếu này và docs/design/GD4/ui15/icon-sung-c20. Không thay ảnh game, phụ kiện, model, HUD, luật, kho dữ liệu hoặc sổ đang có phiên HUD giữ. Chưa sang 16.01.

G0 ĐẠT theo lời giao, G1 ĐẠT theo mẫu C. P1 ĐẠT cho bản vẽ ngoại tuyến, đã kiểm nhánh, PR, nguồn, Blender, Python, Chrome. P2–P6 và Studio NGOÀI PHẠM VI. Bài học L-20261223-workflow-{0d39,474f,7d0c,870b,d114,fb9a,4fc1}, L-20261223-ui-{352c,63da,76fc,a344,effc,f82d}, L-20261231-ui-{4a53,5e22,7a4c}.

## Bản vẽ 01/01/2027

[Mở kho tương tác](../design/GD4/ui15/icon-sung-c20/index.html) từ thư mục tích hợp. Chọn từng khẩu để so bộ 92 với C. Phím trái và phải đổi súng, Esc đóng. Ở màn kho, phím A và C đổi cả bộ. Ô thu theo màn hình nếu không đủ chỗ.

[Kho 96 px](../design/GD4/ui15/icon-sung-c20/kho.png) · [Kho 62 px](../design/GD4/ui15/icon-sung-c20/kho-62.png) · [Xem gần](../design/GD4/ui15/icon-sung-c20/chi-tiet.png) · [Nền tối](../design/GD4/ui15/icon-sung-c20/nen-toi.png) · [Điện thoại ngang mô phỏng](../design/GD4/ui15/icon-sung-c20/dien-thoai.png) · [Bản hiện tại cùng vị trí](../design/GD4/ui15/icon-sung-c20/hien-tai.png)

- G2 ĐẠT cho bản vẽ. Có 20 PNG RGBA khác nhau, mỗi tệp 512 × 512 có lề. Dùng trực tiếp bốn PNG từ phiếu gốc, SHA-256 khớp 4/4. Vẽ thêm 16 khẩu từ đường bao từng phần model. Giữ góc ngang, màu theo vật liệu, thu gọn chi tiết và điều chỉnh độ dày riêng từng khẩu. Số đạn hiển thị băng đầy theo GunDefs, các món và số lượng xung quanh dùng để minh họa.
- Đã kiểm 120/120 tổ hợp Chrome của 5 khổ màn hình, VI và EN, nền sáng và tối, bộ cũ và mới, ô 62 px, 96 px và xem gần. Kiểm tải ảnh, số ô, biên ảnh và số đạn, chuyển 20 cặp ảnh. Cỡ 62 px và 96 px là cỡ thiết kế. Trên nền tối, báng SPAS-12 và M249 ít nổi hơn trên nền trắng. Chưa kiểm trong Studio hay điện thoại thật.
- G3 ĐẠT cho bộ bản vẽ theo xác nhận bên dưới. Trước tích hợp, game dùng bộ 92. Để bỏ bản vẽ chỉ cần bỏ phiếu và thư mục mẫu riêng. Sổ chung đang do phiên HUD giữ.

Tái tạo từ gốc tích hợp bằng Blender 5.3, Python có NumPy, Shapely, Playwright, Pillow và Chrome. Hai lệnh đầu chỉ cần khi tạo lại đường bao từ build/all79.json và GLB dự án.

~~~powershell
$d = 'docs/design/GD4/ui15/icon-sung-c20'
blender -b --factory-startup --python-exit-code 1 -P "$d/project.py"
python "$d/contours.py"
python "$d/render.py"
python "$d/check.py"
~~~

## 01/01/2027 · Áp dụng mẫu C cho 20 khẩu

> oke duyệt cả 20 khẩu mẫu C, giờ thay vào game là được ( ko cần test ) nhưng mà nhớ là đừng để nó bị vỡ ảnh hay các thứ như đã đề cập trong [Tổng hợp 4](codex://threads/01a2ccb2-db77-7ae0-b37e-e6916b690343)

Tuán duyệt bộ 20 và giao thay vào game. G0 và G1 ĐẠT. Phạm vi bổ sung gồm 20 ảnh wpn_ trong assets/export/icons/cx074, tools/icons/pack79.py, dữ liệu sinh trong src/Client/UI/IconPixels và hai build cục bộ riêng. Giữ nguyên tên ID, ảnh vật phẩm khác, các cỡ 256/144/96/60 px, liên kết góc ngang, lọc theo vùng vẽ CX-082, nén và kênh alpha của Trade. Bỏ UnsharpMask khi thu ảnh súng C. Theo lời Tuán không chạy bộ test hoặc Play. Không publish. P1 đã đối chiếu nhánh, tệp, công cụ và phạm vi.

### Kết quả thay ảnh

- 20/20 tệp PNG nguồn trùng từng byte với mẫu C. Thay đúng 80 bản ảnh trong 1.950 bản đóng gói, gồm 20 ở mỗi cỡ 256, 144, 96 và 60 px. 1.870 bản còn lại giữ nguyên dữ liệu nén. Giữ 153 trang, 538 ID và cách chọn ảnh theo chiều rộng hiển thị trên cảm ứng. Súng C thu trực tiếp từ ảnh 512 px bằng Lanczos, không tăng nét nhân tạo. Tên “Hiện tại” trong bản vẽ A/C chỉ bộ 92 trước lúc thay.
- Tạo lại bằng python tools/icons/pack79.py từ gốc tích hợp có build/items79.json. Đầu ra 538 items, 1950 images, 153 modules, 26473504 bytes. Rojo đã dựng build/Icon-Sung-C20/ExtractionGame-Base.rbxl và build/Icon-Sung-C20/ExtractionGame.rbxl. Mỗi bản 31.255.985 byte, giảm 47.256 byte so với CX-082. Giữ nguyên Xong-CX082.
- Không chạy test hay Play theo yêu cầu. Chưa đo ảnh sau khi hiển thị trên máy thật. Không publish, 15.03 vẫn mở. Bốn sổ tiến độ và quyết định đang được phiên HUD sửa nên lưu nguyên văn xác nhận ở phiếu này để đối chiếu khi ghép. Có thể quay về bộ cũ bằng khôi phục đúng 20 PNG, pack79.py và dữ liệu IconPixels của d67b55a0.

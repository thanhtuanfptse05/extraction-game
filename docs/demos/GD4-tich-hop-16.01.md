# 15.03 C86 và 16.01 · Kiểm hình và quy hoạch

Tuán giao kiểm C86 trong Studio trước và tiếp tục 16.01 nếu hình ổn. Codex thực hiện trên bản sao. Mốc quay lại 546c3a99, mã game dace5745.

## 15.03 · Studio Base

Play cục bộ PlaceId 0, kho giả, khóa bốn đường DataStore, màn hình PC. Dùng BagScreen và TradeScreen với dữ liệu thử đặt trực tiếp ở client. SCAR-L, AWM, RPK, Vector, hai kính chấm đỏ, báng M4A1 và kính lăng kính hiện đủ trong kho và cả hai khay. Không thấy ảnh vỡ, mất hình hay cắt mép ở tám mẫu. Súng trong ô kho nhỏ nên ít chi tiết hơn ở Trade. Tiêu đề room.chest do khóa thử. [Kho](bang-chung/C86-1601/Kho.jpg) · [Trade](bang-chung/C86-1601/Trade.jpg)

Gọi HoldPicker.draw với dữ liệu thử để xem hai vòng cùng lúc. Khung thử đầu tiên che nội dung vì dùng thứ tự lớp Global. Đặt khung thử về Sibling như HUD. Vòng đạn hiện số cấp và số lượng. Vòng dùng nhanh hiện ba icon vật phẩm. Hai vòng này không có vị trí riêng cho súng hoặc phụ kiện. Đã dừng Play và đóng bản thử. Chưa kiểm thao tác giữ, thiết bị thật hay mọi mã C86. [Hai vòng](bang-chung/C86-1601/Vong-chon.jpg)

## 16.01 · Đạt đối chiếu ngoại tuyến

Nguồn extraction-game-quy-hoach tại 3d4cbff4 cùng tệp cục bộ. Chạy bản sao tools/quy-hoach/test_ui.py với HTML và ZIP trong build bằng Chromium ngoại tuyến. PASS, 130 model trong thư viện, GLB bố cục cũ có 45 node. Tab cũ có 30 cảnh báo. Tab 04 có 0 cảnh báo.

Nhập trường p của build/qh/current-04t.json vào mặt bằng thứ tư trong tệp phiên bản 3 qua bộ chọn tệp. Bản lưu đã có cờ trở về. Thử thêm một bản có mã nhận diện riêng, bỏ cờ, đưa lại arena, arrival, checkpoint và đường Trạm kiểm soát. Xác nhận mã nhận diện sau nhập. Cả hai lần đều khớp toàn bộ 26 đường mặc định, 16 + 16 quầy, 9 unit_raised_bed, duy nhất cars04t là điểm trở về. Không còn ba ký hiệu cũ, không chồng lấn hoặc vượt ranh. [Sau nhập](bang-chung/C86-1601/Legacy.png) · [Chợ](bang-chung/C86-1601/market04.png)

Phạm vi chỉ gồm quy hoạch ngoại tuyến. Kế tiếp 16.02 đối chiếu cụm công trình.

## 16.01 · Rà bố cục và model theo lượt duyệt mới

Tuán duyệt kết quả kiểm và giao Codex tiếp tục 16.01. Nhánh codex/tiep-quan-gd4-tich-hop, điểm trước thay đổi f50059e0. P1 đạt cho bản sao ngoại tuyến 04 chân núi và bộ xuất của 04W. Python 3.12, Blender 5.3. G0 đã duyệt kiểm, tối ưu và sửa lỗi trên bản sao. Hình mới chờ duyệt trước khi áp dụng vào place.

Đo đường, hướng nhìn và độ thoáng bằng hình học của dự án. So hai phương án với tuyến cũ cùng mốc đi và đến. Rà toàn bộ thư viện quy hoạch và các mesh 04W có nguồn cục bộ. Ưu tiên lỗi hình trùng, màu và vật cản. Giữ kích thước, ID, 32 quầy, 9 luống, bãi xe là điểm về duy nhất. Giao công cụ tại tools/quy-hoach-16, bản xem trong docs/design/GD4 và xuất bản sao tại build. Phạm vi dừng ở 16.01. P2–P6 ngoài phạm vi khi thử ngoại tuyến.

Bài học L-20261223 đã đọc theo miền, các mã cuối gồm map 99c8 f5b4 11d3 2304 1eae 13d5 e370 4d3b 391d 4dc6 3cd8 fb71 be53 045f fda5 f741 bdaa 8ef4 63f6 0782, model bb0c 76a6 9639 8ad8 2894, workflow 474f 7d0c 0d39 d114 870b fb9a 4fc1.

### 01/01/2027 · Đề xuất B để Tuán xem hình

[So sánh 04, A và B theo sáu hành trình](../design/GD4/quy-hoach-16/So-sanh.html) · [Toàn cảnh](../design/GD4/quy-hoach-16/Tong-the.png) · [Cổng Nam](../design/GD4/quy-hoach-16/Cong-Nam.png) · [Bàn quy hoạch](../design/GD4/quy-hoach-16/Ban-16B.png)

Mở [bản chỉnh được](../../build/QH16/Cua-Ham-16B.html) để đo, chọn cụm, bật điện, nhập hoặc xuất. [Tệp ZIP](../../build/QH16/Cua-Ham-16B.zip) chứa bốn mặt bằng và 130 model. [Cảnh 3D](../../build/QH16/Can-cu-16B.glb) có 282 vị trí và bốn lớp màu đường. Các tệp trong build chỉ có trên máy dựng. Màu đường giúp đọc bản quy hoạch. Cây được đưa vào phép đo và ảnh từ ba mesh của bộ 04W, không thêm vào thư viện gốc.

#### Các điểm quyết định

- **[Sân xe](../design/GD4/quy-hoach-16/San-xe.png).** Vạch 04U từ (89, 292) qua (76, 282) cắt qua hình chiếu dãy thùng. Camera chạm vật cản 9/150 mẫu. Đi qua (67, 292) rồi (57, 283) tới (55, 264) mất thêm 10,50 stud nhưng giữ được 5,50 stud từ tim đường đến vật cản và 0/186 mẫu chạm. Dùng lối vòng này cho cả ba bản khi so đường lên quảng trường. [Nhìn từ bãi](../design/GD4/quy-hoach-16/Loi-ra.png).
- **[Cổng Nam](../design/GD4/quy-hoach-16/Re-cong.png).** A giữ toàn bộ vị trí, kẻ đường ngắn rộng 6 stud nhưng có 18,44 stud đi trong làn xe. B giữ 281/282 vị trí, dời một bồn nước từ (23, 307) đến (23, 301). Bồn vẫn là mốc rẽ, mở lối đi bộ rộng 8 stud phía tây. Làn xe rộng 16 stud phía đông. Khoảng cách nhỏ nhất giữa hai tim đường 13,15 stud, dư khoảng 1,15 stud giữa hai mép. B chậm hơn A khoảng 1,68 giây. Phố chính kết thúc ở chỗ chia đường thay vì vẽ chồng thêm một dải đến sát cổng đóng. Hai mẫu camera chạm cổng ở cuối trục cũ đã hết. Phép đo dừng trước cổng, chưa kiểm lái xe qua cổng.
- **[Chợ](../design/GD4/quy-hoach-16/Cho.png).** Hai dãy 16 quầy giữ nguyên. Lối sau kho rộng 7 stud đi giữa cây, nhìn thấy [quầy mái vòm](../design/GD4/quy-hoach-16/Sau-cho.png) ở điểm rẽ. Quán rượu có nhánh rộng 8 stud nhập vào lối về bãi. Nên tập trung đội trong sân xe, tránh đứng đợi giữa hai lối này. Hai người bán kính 2 stud mỗi người đã dùng hết bề rộng 8 stud. Chưa thử đám đông.
- **[Quảng trường](../design/GD4/quy-hoach-16/Quang-truong.png).** Giữ [trục nhìn qua la bàn vào hầm](../design/GD4/quy-hoach-16/Nhin-ham.png) cho người mới. Bỏ ba chỗ gãy trên tuyến đông. Đổi lại đường qua quảng trường đến chợ dài thêm 1,71 stud. Thu gọn 27 nhãn còn 11 ở khung 1.600 × 920. Bật tên đầy đủ khi phóng to, mặc định ẩn điện, 82 cột vẫn còn. Giữ ngõ P1–P3. Nắn lối chuồng trại xa bàn rửa thêm 1 stud.
- **Vành và hạ tầng.** Khớp 92 đầu nối phân biệt, hai đầu tựa vách và 90 mối ghép. Có 90 nhịp dài 16 stud gồm 12 chòi, một cổng 24 stud và hai trụ. Giữ 9 luống, chỉ bãi xe có cờ trở về. Tháp tưới ở phía bắc khu sản xuất, bể xám và bãi lọc ở phía nam. Từ tâm bể xám và tâm bãi lọc đến tuyến ống gần nhất lần lượt 75,29 và 58,69 stud. Đây là khoảng cách trên sơ đồ, chưa kiểm hệ thống nước.

#### Đo cùng điểm đi và đến

| Hành trình | 04, stud | A, stud | B, stud | B, giây |
|---|---:|---:|---:|---:|
| Bãi → quảng trường → hầm | 305,95 | 305,95 | 305,95 | 25,50 |
| Bãi → quảng trường → chợ | 403,47 | 405,18 | 405,18 | 33,77 |
| Bãi → sau chợ | 123,67 | 66,10 | 66,10 | 5,51 |
| Quảng trường → chỉ huy → trường bắn | 754,04 | 754,16 | 754,16 | 62,85 |
| Quán rượu → bãi | 332,08 | 251,81 | 251,81 | 20,98 |
| Bãi → trước cổng Nam | 189,87 | 118,61 | 138,80 | 11,57 |

Đi theo tuyến chỉ dẫn ở 12 stud/giây, tính cả phần đi qua sân đã lát. Bản 04 về cổng theo lối xe, quán rượu về bãi qua quảng trường. Nếu tự cắt qua đất trống, tìm đường tám hướng trên lưới 0,5 stud cho cả ba bản cùng khoảng 120,92 stud tới cổng và 69,30 stud tới sau chợ. Lưới có sai số theo góc. Cải thiện chính là giúp tìm được lối ngắn và tách luồng.

Cả ba bản nhập được vào bàn cũ và bàn mới, 0 cảnh báo tại tab 04. Cùng cách bo góc và trừ vùng trùng, diện tích đường 04 là 49.633,60 stud², A là 51.129,85, B là 50.952,31. B tăng khoảng 2,66% so với 04 và còn 199.590,46 stud² trống. B có 30 tuyến so với 26 ở 04. Kiểm tệp 3D sau khi hợp mặt đường theo loại, 2.440 tam giác đường hướng lên và không có phần diện tích đè nhau trong cùng lớp.

Chiếu tam giác giao dải cao 0,65–5,25 stud lên lưới 0,25 stud. Thử bán kính người 1,5 và 2 stud, cột 0,5 stud. Cả 30 tim đường B cách vật cản ít nhất 4 stud. Khoảng dư nhỏ nhất so với nửa bề rộng chỉ 0,24 stud ở đầu ngõ phía tây, sát độ phân giải lưới. Khi vào Studio ưu tiên kiểm mép ngõ này. Lấy mẫu camera mỗi 2 stud ở hai chiều, thẳng và lệch 30 độ, tay đòn 4 stud, vai phải 1,25 stud, bán kính 0,4 stud, dải cao 4,75–5,25 stud. B có 0/15.660 mẫu chạm trên 30 đường và 0/6.138 trên sáu hành trình. Hai tập có phần trùng. Chưa đo độ dốc, góc ngẩng, nhân vật, xe chuyển động hay va chạm thực trong Studio.

#### Model và giới hạn

- Rà 130 GLB quy hoạch. Giảm 2.145 tam giác trên 7 model gồm cả núi lưu trữ, còn 6.730.423. Chỉnh màu hiển thị của hầm, sân trà, chỗ rửa ủng, ki-ốt trường bắn và cây trong luống theo dữ liệu 04W. Bỏ 8 chân kệ ngắn nằm lọt trong 8 chân cao cùng màu ở market8 và market11. Hai thanh giằng chéo đồng phẳng tạo [đốm đen trên bồn nước](../design/GD4/quy-hoach-16/Giang-truoc.png). Đặt hai thanh so le theo chiều sâu, [kiểm lại cùng góc nhìn](../design/GD4/quy-hoach-16/Re-cong.png), không đổi hộp bao.
- Rà 1.260 mesh 04W có bản xuất cục bộ, đối chiếu bí danh với bảng kê và dùng WCrop thay UCrop. Bỏ 370 tam giác thừa ở 5 mesh, còn 4.349.499. Tách thanh giằng tương ứng ở 3 mesh bồn. Gộp đỉnh trùng toàn bộ thuộc tính, từ 13.049.607 còn 11.321.383 đỉnh. Tổng 51 tệp GLB chứa các mesh này từ 453.347.360 còn 404.953.920 byte, giảm 10,67%. Đây là dung lượng tệp trên máy, chưa đo FPS hay băng thông Roblox.
- Đọc lại các tệp đã xuất, so đỉnh, màu, chỉ số tam giác, kích thước và số lượng. Không còn tam giác diện tích bằng 0. Khi ghép theo tọa độ, 901 mesh 04W có cạnh hở và 192 có cạnh chung trên hai mặt. Thư viện quy hoạch tương ứng 4 và 57. Có thể là đường chia lô, mối tiếp xúc hoặc mặt hở chủ ý. Giữ các trường hợp chưa đủ bằng chứng để tự vá. Blender kiểm riêng market8, market11, se_recon, unit_raised_bed và unit_cistern, cả năm không có cạnh lỗi sau ghép đường nối, mặt đảo hoặc mặt suy biến theo bộ kiểm.
- Mã game và place giữ nguyên. 924/924 bài trong 117 tệp đạt, StyLua và Selene sạch. Hai bản dựng thử ở build/QH16/build đúng vai, 64 dịch vụ mỗi place, xuất 1.813 khóa dịch. Không có tools/validate. Chưa nghiệm thu 16.02–16.04, chưa đưa lên Team Create hay publish.

#### Chạy lại từ thư mục tích hợp

Cần hai thư mục cạnh dự án là extraction-game-quy-hoach với build/Quy-hoach-Cua-Ham.html và build/Cua-Ham-Phan-Tich.zip, cùng extraction-game-sanh-can-cu có bảng kê, lô GLB và dữ liệu cây cục bộ. Dùng Python 3.12 với NumPy, OpenCV, Shapely, scikit-image, Playwright Chromium và Blender 5.3. Chạy theo thứ tự sau.

```powershell
python -B -X utf8 tools/quy-hoach-16/meshes.py
python -B -X utf8 tools/quy-hoach-16/proposals.py
python -B -X utf8 tools/quy-hoach-16/journeys.py
python -B -X utf8 tools/quy-hoach-16/planner.py --archive
python -B -X utf8 tools/quy-hoach-16/verify.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --disable-autoexec --python-exit-code 1 -P tools/quy-hoach-16/render.py
python -B -X utf8 tools/quy-hoach-16/review.py
```

Bảng đo tại build/QH16 gồm hanh-trinh.csv, tim-duong.csv, loi-ra.csv, vi-tri-B.csv, tuong.csv, audit.csv, aliases.csv và bytes.csv. Bản sửa chỉ xuất vào models và 04W trong cùng thư mục. Giữ nguồn tại hai thư mục gốc.

### 16B · Ghép vào Base và thử Studio

Đã duyệt phương án B tại 9ad6415a. P1 đúng nhánh tích hợp. Dùng bản sao Base cục bộ với mã game dace5745, tài nguyên 04W và mạng đường B. Gắn mốc theo docs/base-map.md. Chỉ Play bản QA PlaceId 0, kho giả và khóa đọc ghi. Không sửa Test 1 hoặc xuất bản. Đối chiếu đường, camera, model, thử lưu và mở lại bàn quy hoạch ở thư mục gốc. Bài học test 749b e358 3b5a 744e d3ff a69f. Cổng sang 16.02 phụ thuộc kết quả kiểm.

#### 01/01/2027 · B đã áp dụng vào Base cục bộ

[Toàn cảnh Studio](bang-chung/Base16B/Overview.jpg) · [Lối ở cổng Nam](bang-chung/Base16B/NewGate.jpg) · [Góc từ mặt đường](bang-chung/Base16B/GateView.jpg) · [Bãi xe](bang-chung/Base16B/YardView.jpg) · [Sau chợ](bang-chung/Base16B/AfterShop.jpg) · [Đường tới hầm](bang-chung/Base16B/B16Walking.jpg) · [Sảnh bản chính](bang-chung/Base16B/EditFinal.jpg)

Đã ghép 282 vị trí, 32 quầy, 9 luống, 82 cột, 30 tuyến. Dịch bồn nước 6 stud và nối lại đường điện, tách đường đi bộ khỏi làn xe ở cổng Nam. Giữ cổng đóng. Bãi xe là điểm trở về duy nhất, điểm tân thủ riêng. Dựng lại mặt đất và 3.955 khối va chạm đường từ nguồn 04U. Dùng mesh và màu 04W cục bộ, giữ các sửa lỗi ở 9ad6415a. Bản dựng thử ban đầu có kích thước mesh gốc bằng 0. Đã ghi InitialSize khi tạo MeshPart và mở lại trong Studio.

[Base](../../build/Base16B/ExtractionGame-Base.rbxl) · [Raid](../../build/Base16B/ExtractionGame.rbxl) · [Hướng dẫn dựng, cài mesh và đo](../../tools/base16/README.md) · [Bàn quy hoạch hiện dùng](../../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham.html) · [Bàn trước B](../../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham-truoc-16B.html)

Bàn hiện dùng trùng từng byte với build/QH16/Cua-Ham-16B.html, SHA-256 `76cfb1ab13c42e9d19abf34db4b115cf6bbb780386af232fe01ac840a30f7dc3`. Tách khóa lưu để giữ bản đang chỉnh cũ. Chromium ngoại tuyến so toàn bộ danh sách vị trí và đường của tab 04 với bo-cuc-B.json, 11 chú thích mặc định, 0 cảnh báo. Mở lại vẫn có 30 tuyến. Nếu còn mở tab cũ, tải lại tab để xem B.

#### Studio Play · Một nhân vật PC

Mỗi lượt đặt nhân vật tại đầu tuyến, dùng đầu vào di chuyển tới từng mốc, dung sai 0,75 stud. Lượt đầu và lượt chạy lại sau sửa mốc cùng đạt 6/6. Số dưới đây lấy từ lượt sau. [Kết quả thô](bang-chung/Base16B/routes.json) · [Điểm xuất hiện](bang-chung/Base16B/B16Start.jpg) · [Quảng trường](bang-chung/Base16B/Gate16.jpg)

| Hành trình | Thời gian | Quãng đi thực tế (stud) |
|---|---:|---:|
| Bãi xe qua quảng trường tới cửa hầm | 25,46 s | 305,04 |
| Bãi xe qua quảng trường tới lối tây chợ | 33,71 s | 403,84 |
| Bãi xe tới sau chợ | 5,48 s | 65,18 |
| Quảng trường qua hướng chỉ huy tới trường bắn | 62,80 s | 753,12 |
| Quán rượu tới bãi xe | 20,91 s | 250,35 |
| Bãi xe tới trước cổng Nam | 11,54 s | 137,83 |

Không có khung hình nhân vật mất tiếp xúc sàn hoặc camera cách tâm nhân vật dưới 3 stud ở các đoạn đo. Chạy thêm raycast và spherecast theo 30 tim đường, 5.066 mẫu sàn có chênh cao liên tiếp tối đa 0,215 stud. Không gặp khoảng hụt, trần thấp hoặc khối chắn thân. Camera bán kính 0,4 stud, tầm 4 stud, lệch vai 1,25 stud, hai chiều, thẳng và lệch 30°, góc đứng 0° và −15°. Không chạm ở 31.320 phép đo. Các phép đo này kiểm hình va chạm ở tim đường, chưa bao phủ mọi mép đường, góc xoay tự do hoặc xe đang chạy.

Studio Edit trên bản chính và Client trên bản QA đều nạp đủ 1.260 mesh bằng PreloadAsync trên MeshPart. Trong 1.629 MeshPart, 0 phần sai tỷ lệ theo ngưỡng 0,02 stud. Bản chính giữ bốn module dùng kho dữ liệu và không có Measure16B. Chỉ bản QA khóa kho. [Kiểm bản chính](bang-chung/Base16B/clean.json). Có cảnh báo TexturePack và rbxassethash trong Play cục bộ PlaceId 0. Không thấy mesh căn cứ mất hình khi nạp lại. Chưa kiểm qua mạng Roblox, điện thoại thật hoặc nhiều người.

Lune 924/924, 117 tệp. StyLua kiểm src tests tools đạt, Selene 0 lỗi và 0 cảnh báo. Không có tools/validate ở nhánh này. check-base-map 33 mốc, 0 lỗi và 0 cảnh báo. check-places đúng Base và Raid, mỗi bản 64 module dịch vụ. Xuất 1.813 khóa. Log trong build/Base16B. Đã dừng Play. Không dùng Team Create, không publish. Đạt điều kiện sang [16.02](GD4-tich-hop-16.02.md).

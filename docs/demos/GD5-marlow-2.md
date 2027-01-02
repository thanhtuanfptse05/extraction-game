# GD5-marlow-2 · Dựng bản chơi thử Hồ Marlow 2
- Codex · `codex/tiep-quan-gd5-marlow-2`
- Brief và thiết kế đã trình ở DM4 Hồ Marlow 2. Nhánh giữ [330 thay đổi của bản vẽ](../../tools/marlow2/phuong-an.json) trên [nền 2D](../design/map-moi/ban-2d/ho-marlow.json).
- **Đã duyệt** bước dựng thử theo chỉ định tiếp theo của Tuán sau khi nhận bản vẽ ngày 02/01/2027. Chưa duyệt phát hành.
> giờ dựng bản hồ Marlow 2 này lên Roblox Studio cho tôi vào chơi thử, tạo 1 bản riêng giữ nguyên map cũ nhé. tạo trong expe ExtractionDemo, vào place Marlow Lake 2 ID:78227367823729

## Mục tiêu và phạm vi
Dựng riêng trong ExtractionDemo 10788644661, place 78227367823729. Đối chiếu 4.251 món tĩnh, 280 hòm, 558 vị trí lính, 72 vị trí quái, 6 điểm vào và 6 điểm rút với bản vẽ. Dùng lại bộ mẫu, luật trận, ánh sáng và đường biên cũ. Kiểm khi Play xem nhân vật có thể đi lại, giao chiến, tìm đồ và định hướng. Không sửa place Marlow Lake 136080559577270, căn cứ, luật, dữ liệu người chơi hoặc publish.

## Tệp và cách xem
Công cụ ở tools/marlow2, bản dựng tạm trong build, phiếu này và docs/TIEN-DO.md. Mở Marlow Lake 2 trong Studio và nhấn F5. Đối chiếu với bản 2D, kiểm cảnh, điểm đứng của địch, đường rẽ và các lối tránh khi mang đồ. Quay lại bản đầu bằng cách mở Marlow Lake.
## Bằng chứng
Ghi kết quả kiểm số lượng, Play và giới hạn ở cuối phiếu. Đã đọc các bài map tại DM4 cùng build 23a6, 612d và test 3b5a, 749b, e358, 744e, a69f, d3ff.

## Cách chơi hiện tại
Mở trực tiếp Marlow Lake 2, nhấn F5. Theo [yêu cầu gỡ liên kết](GD5-marlow-2-raid.md), StudioRaidTravel tắt và StudioTestNoSave bật riêng ở 78227367823729. Workspace.RaidMap chọn marlow2, dùng Marlow2Sites. Không có lựa chọn Hồ Marlow 2 trong bảng ở căn cứ.
Đã thử vào V5 ở X 2906,25 và Z 22,25 với 100 máu, M4A1, 35 khu địch và 254 hòm trong lượt thử. Đã lưu Team Create bản 10, chưa Publish. Cảnh báo TexturePack vẫn xuất hiện trong Studio.

## Kết quả ngày 02/01/2027

Studio đã xác nhận lưu vào Team Create bản số 6, chưa Publish. Mở ExtractionDemo, chọn **Marlow Lake 2** (78227367823729), nhấn F5. Chạy thẳng trận PvE, kho giả, không đi qua sảnh. Stop rồi F5 để nhận lại trang bị mẫu từ đầu. Nút New raid giữ trạng thái túi của cùng phiên. Không kết nối Rojo mặc định của bản gốc vào place này vì sẽ thay dữ liệu vị trí riêng.

- [x] Bản dựng Rojo từ 0e5ace38 và bộ mẫu của bản lưu Tran-v86. Kiểm đủ 4.251 mã và hướng, 165 ô nền, 627 khối thân và tán, 1.733 đoạn bờ. Ba đoạn đường dùng lớp phủ không va chạm cùng vật liệu với nền.
- [x] 642/642 vị trí có mặt đứng và không giao khối thử đường kính 3,2 stud, gồm 6 vào, 6 rút, 558 lính và 72 quái. 12/12 xe không giao vật cản. Giữ nguyên tâm và hướng trạm. Lùi bốn đá và hai cây so với 2D để tránh chạm xe, giá đồ, vòng rút. Mã 1-based 5154, 5172, 5155, 5156, 5115, 3722. Số dịch và mã trạm ghi ở build/marlow2/clearance.json.
- [x] Play 1 vào V4, đi bằng W, F tìm hòm ở Q2, bị quái hạ, bấm New raid rồi rút ở R3. Play 2 vào V1, F mở hòm cấp 2 ở P01, Take all, rút thành công tại R6 với giá trị 149. Đã dùng dịch chuyển nhân vật thử trong Server để kiểm từng khu, chưa đi trọn tuyến. 35 khu địch, 254 hòm trong mỗi lượt quan sát từ 280 chỗ ứng viên. Luật chọn khu và cặp rút giữ nguyên.
- [x] Lune 988/988, kiểm Rojo hai vai và scripts/check-places đạt, StyLua, Selene và luau-lsp đạt. Repo chưa có tools/validate. Không mở PR, không merge.
- [ ] Cần Tuán đánh giá độ thoáng khi tự di chuyển. Chưa thử nhiều người và điện thoại. Nền ảnh bản đồ nhỏ và toàn màn vẫn là bộ ảnh cũ, các dấu động lấy vị trí trận mới. Studio có cảnh báo TexturePack, một số rbxassethash và asset 203785492 sai loại. Màu vật liệu PBR có thể không hiện đủ. Trận thử vẫn tải đủ 59/59 model đồ và 22/22 tệp súng trong lượt đầu.
- Ảnh tại build/marlow2 gồm Marlow2.jpg, MapTop.jpg, VaoTran.jpg, MoHom.jpg, RutR6.jpg, KetQua.jpg. Bản cũ vẫn riêng ở 136080559577270. Không thay mã đường đi từ sảnh hoặc dữ liệu người chơi.

## Nguồn dựng cục bộ

Để chơi thử, mở place Marlow Lake 2 trong Studio. Mã nguồn trên nhánh có sẵn Marlow2Sites. Bản địa hình 3D được lưu trong place Marlow Lake 2 của ExtractionDemo.

Để tái tạo dữ liệu, chạy từ gốc repo với PYTHONUTF8=1, Node.js, Python, Rojo, StyLua, Lune và ServerPackages khớp wally.lock. Lệnh `python tools/marlow2/dung.py` áp dụng 330 lệnh trong phuong-an.json lên dữ liệu 2D trong repo, kiểm thứ tự, sinh bộ điểm và tạo gói Rojo ở build/marlow2. Chỉ thêm `--update-sites` khi muốn ghi lại src/Shared/Config/Marlow2Sites.luau.

Nếu cần tách lại tài nguyên từ bản lưu cục bộ của place trận, dùng `lune run tools/marlow2/goi <đường-dẫn-bản-lưu-Tran-v86.rbxl>`. Bộ dựng riêng dùng D.san(surface), D.phan cho từng nhóm của parts với co và tan từ surface, sau đó duong.luau với roads. Các lệnh trên không tự ghi lên place.

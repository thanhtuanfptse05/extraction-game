# 16.02 · Đối chiếu cụm công trình

Đã duyệt có điều kiện sau 16.01 theo yêu cầu của Tuán. Đã qua sáu hành trình trong QA16B-Local, không có điểm cản trên tuyến trong 31.320 phép thử camera. Phạm vi theo sổ gồm sảnh, chỉ huy, quán rượu, bảo dưỡng, quầy sự kiện. So hình, kích thước, vị trí các điểm tương tác, phân biệt cụm đã có trong Base với phần còn ở Blender. Giữ nguồn 04W và các bản duyệt, không xuất bản. Trước ghép 9ad6415a, Base cục bộ PlaceId 0, đã khóa lưu. Dùng cùng hồ sơ và các bài học P1 của 16.01.

## 01/01/2027 · Đạt đối chiếu năm cụm trong Base 16B

[Toàn cảnh](bang-chung/Base16B/Overview.jpg) · [Bản dựng d9c93620](../../build/Base16B/ExtractionGame-Base.rbxl) · [Số đo hình học](bang-chung/Base16B/clusters.json) · [Nhân vật và mốc](bang-chung/Base16B/buildings.json)

Cả năm cụm có hình trong game cục bộ. Cụm bảo dưỡng và quầy sự kiện đã cùng nằm trong model số 095 của khu chỉ huy. Không còn cụm nào trong năm cụm chỉ có ở Blender. Các bản nguồn rời dùng để đối chiếu, không ghép thêm lần hai.

| Cụm | Mốc thiết kế | Kết quả trong Studio |
|---|---|---|
| Sảnh | [Hầm 04H](../../../extraction-game-sanh-can-cu/assets/export/environment/prop_bunker_04h/hall.png), 04M, 04N và màu 04W | 093, 231 MeshPart, 380 × 132,5 stud. [Trục chính](bang-chung/Base16B/Hall.jpg), [cửa](bang-chung/Base16B/EditFinal.jpg) và [y tế](bang-chung/Base16B/ClinicFinal.jpg) |
| Chỉ huy | [Sân 85%](../../../extraction-game-command11/assets/export/environment/prop_base_yard/plan.png), 153 × 136 stud, xoay 270° | 095, 14 MeshPart gồm cả hai cụm phụ. [Từ trên](bang-chung/Base16B/HQTop.jpg) và [chính diện](bang-chung/Base16B/Command16.jpg) |
| Quán rượu | [Bản 07](../../../extraction-game-sanh-can-cu/assets/export/environment/prop_tavern/corner.png), 80,02 × 61,92 stud, xoay 268° | 096, 4 MeshPart. [Mặt tiền](bang-chung/Base16B/TavernFinal.jpg), [cửa vào](bang-chung/Base16B/InsideBar.jpg) và [bên trong](bang-chung/Base16B/BarClear.jpg) |
| Bảo dưỡng | [Góc sau trái](../../../extraction-game-command11/assets/export/environment/prop_base_yard/maintenance.png) | [Lối đi](bang-chung/Base16B/MaintenanceApproach.jpg), [sân sau](bang-chung/Base16B/ServiceYard.jpg) và [jeep, lốp, máy phát](bang-chung/Base16B/Maintenance.jpg) |
| Sự kiện | [Chỉ huy và sự kiện](../../../extraction-game-command11/docs/demos/GD4-nhiem-vu-chi-huy.md) | [Hai mái, cờ, quà, cúp](bang-chung/Base16B/EventDesk.jpg) và [nhãn sau chỉnh](bang-chung/Base16B/DeskClear.jpg). Chỉ có hình và nhãn, chưa có luật hoặc thao tác sự kiện |

### Phân biệt bản quy hoạch và bản trong game

Dùng tools/base16/compare.py đọc lại chính các tệp .mesh đã cài và vị trí của scene.json. So hộp bao trên ba trục với Can-cu-16B.glb sau khi xoay và tịnh tiến. Cả ba khớp trong 0,002 stud. So thêm tâm tam giác gần nhất theo hai chiều để tìm sai khác bên trong. Phép đo này không chứng minh hai lưới trùng từng đỉnh.

- Sân chỉ huy có 160.032 tam giác sau bỏ 144 tam giác thừa. Quán có 47.120. Tương ứng 1.864 và 1.764 tâm tam giác lệch trên 0,002 stud so với bản quy hoạch. Đã đối chiếu lại với Can-Cu-04M.glb, nguồn có sửa chân ghế, đạo cụ và thiết bị. Sai lệch lớn nhất cả hai chiều dưới 0,000024 stud. Giữ sửa chữa 04M trong game.
- Sảnh có 2.746.168 tam giác, 20 phần thay từ 04N và 4 tấm kính riêng. 04N bỏ mặt nhỏ sát sàn hai tầng. Bản quy hoạch còn 19.354 tâm tam giác không khớp trong ngưỡng. Chiều ngược lại tất cả tâm tam giác sảnh trong game đều có tâm tương ứng trong bản quy hoạch. Không phục hồi chi tiết sàn đã bỏ.

### Đã sửa và thử lại

- Thay vị trí [hai nhãn chồng trên hiên](bang-chung/Base16B/Tavern.jpg) bằng [hai vị trí riêng](bang-chung/Base16B/BarClear.jpg) trên quầy và bàn. Đưa nhãn sự kiện từ chợ về trước lều. Đưa quầy thuốc và chữa trị từ khu trồng rau về A05–A06. Quay mặt tương tác thang máy về phía sảnh. Tất cả nằm trong bản dựng d9c93620.
- Chạy tám chặng ngắn, bắt đầu riêng ở từng lối vào. Tới thang máy, thềm trước chỉ huy, bàn giao dịch, sân bảo dưỡng, quầy sự kiện, phòng chữa trị, quầy thuốc và chủ quán. 8/8 tới đích, không ghi nhận mất sàn hay camera cách nhân vật dưới 3 stud. Lượt dò đầu tới sân sau đi tắt qua chân lều ở X khoảng −179, Z khoảng 128 và bị chặn bởi Outside95. Lối đi thông qua khoảng trống Z 115, rẽ ở X −222, tới gần jeep tại X −248, Z 130. Giữ va chạm lều.
- Đo được chỗ đứng trong tầm tại cả 14 mốc có ProximityPrompt. Đã [đứng ở quầy](bang-chung/Base16B/AtBar.jpg) và [gọi được hướng dẫn của chủ quán](bang-chung/Base16B/AtKeeper.jpg) bằng InputHold trong Play. Billboard phím F của game có trên client nhưng không hiện trong ảnh ở góc thử. Khi thử tắt AlwaysOnTop và nâng bảng tạm, ảnh hiện chữ. Đã hoàn tác thử nghiệm giao diện. Chưa xác nhận mức dễ thấy của phím F trên máy người chơi, chưa thử mọi giao dịch.
- 924/924 bài đạt, StyLua và Selene sạch. Tham chiếu [kết quả bản dựng](GD4-tich-hop-16.01.md). Chưa kiểm nhiều người, chưa kiểm điện thoại thật hoặc thay bản trên Roblox. Mốc tiếp theo là 16.03, đối chiếu 9 mô-đun vành và 2 cảnh ghép với V3.

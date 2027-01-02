# GD5-marlow-2-raid · Chọn Hồ Marlow 2 khi xác nhận trận

- **Trạng thái** Bỏ phần liên kết theo yêu cầu của Tuán ngày 02/01/2027. Phiếu dưới đây ghi lại lượt thử trước khi gỡ. Tuán trả lời “Đã duyệt” ngày 02/01/2027 cho bước thêm lựa chọn vào căn cứ và đích chuyển trận.
- Codex · `codex/tiep-quan-gd5-marlow-2` · 02/01/2027
- Theo [bản chơi riêng](GD5-marlow-2.md) và giao diện [GĐ3.1 đã duyệt](GD3.1-ban-ve-ui.md) trên [PC](../design/GD3/GD3.1-1a-bang-dieu-khien-pc.png) và [điện thoại](../design/GD3/GD3.1-1b-bang-dieu-khien-dien-thoai.png).
> cho nó thêm vào cái xác nhận raid map ý, tức là kiểu gần như là 1 map khác tương tự lựa chọn map marlow cũ mà ko làm hỏng gì cả, thêm số 2 phía sau.

## Trả về bản thử riêng đã duyệt
> thôi bỏ phần đấy đi, tôi tự vào place map chơi test đc, bỏ phần liên kết lựa chọn các thứ ý

Khôi phục phạm vi [GD5-marlow-2](GD5-marlow-2.md). Trả danh sách map, xác nhận, vé và chuyển place về trước khi nối bản 2. Kiểm bảng raid không còn thẻ thứ hai, F5 ở 78227367823729 mở đúng bố cục riêng với kho giả. Giữ place cũ, dữ liệu thật và main nguyên trạng.

Đã kiểm trong Studio. Căn cứ bản 169 đã khớp mã trước khi nối, nên không ghi lại căn cứ. Bảng hiện Hồ Marlow và Map thử, từ chối mã marlow2. Place riêng lưu bản 10 với chuyển trận tắt. F5 đã vào V5, máy chủ báo PlaceTravel tắt. 991/991 bài kiểm Lune đạt. Các bài kiểm riêng nay xác nhận không thể chọn marlow2 trong PvE hoặc PvP và điểm sinh riêng của bản 2 được giữ.

## Lịch sử thử liên kết đã gỡ
Bảng hiện có giữ nguyên kiểu hiển thị. Thêm một lựa chọn ngay sau Hồ Marlow, trước Map thử. Dùng cùng thẻ, cùng độ khó và điều kiện trang bị.

| Lựa chọn | English | Nơi đến trong ExtractionDemo |
|---|---|---|
| Hồ Marlow (mặc định) | Marlow Lake | 136080559577270 |
| Hồ Marlow 2 | Marlow Lake 2 | 78227367823729 |

Khi chọn dòng thứ hai, thông tin tổ đội và xác nhận hiển thị Hồ Marlow 2. Máy chủ chọn đích từ mã map của đội, giữ riêng vé, hàng chờ, dữ liệu vị trí của mỗi bản. Rút về căn cứ 132677191436065.

## Phạm vi đợt thử cũ
- Cấu hình, hàm dùng chung, chuỗi dịch trong src/Shared, luồng đi trận trong src/Server, thành phần hiển thị liên quan trong src/Client nếu cần. Kiểm thử trong tests, công cụ dựng trong tools/marlow2, phiếu và docs/TIEN-DO.md.
- Chỉ đồng bộ phần liên quan vào căn cứ và Marlow Lake 2 ở Edit, không chạm place Marlow Lake cũ. Giữ thay đổi của các phiên khác. Không Publish, không merge, không ghi kho thật. Không thay xác suất, số đồ hay luật chơi.
- Bài hệ thống 0bb5, 0f60, 5b25, 7738, 83bd, af7a, d9ea. UI 352c, 63da, 76fc, a344, effc, f82d, 4a53, 5e22, 7a4c. Workflow và test theo GD5-marlow-2.

## Tiêu chí đợt thử cũ
- [x] Tại bảng vào trận của căn cứ, chọn từng bản và kiểm tên khi xác nhận, độ khó, tổ đội và đường đi.
- [x] Tự kiểm map cũ vẫn mặc định, PvE và PvP đi đúng, vé khác map không ghép lẫn, map thử còn hoạt động.
- [x] Kiểm Lune, kiểu, build và Studio. Ghi rõ phần cần chạy bằng Roblox sau Publish.

## Kết quả trước khi gỡ
- Dùng thẻ có sẵn và khóa squad.map_marlow2. Thứ tự trong ExtractionDemo là Marlow Lake, Marlow Lake 2, Test map. Bản thứ hai chỉ có ở game Dev. Chưa cấu hình game chính. Giữ ba mức và điều kiện của bản gốc.
- Ở căn cứ, F mở bảng tại xe. Đổi thẻ 2 → 1 → 2, viền chọn và cả ba tên đúng, TextFits đạt trên Studio PC tiếng Anh. Kiểm tên Việt qua bảng dịch. F bắt đầu chuyển từ 132677191436065. Server nhận ở 78227367823729 báo marlow2, PvE, V6, vị trí X 2736,25 và Z 736,25. Ảnh cục bộ ở build/marlow2/ChonMarlow2.jpg và DenHo2.jpg.
- Kho giả dùng riêng trong lượt thử. Kết thúc đã gỡ các cờ tạm, giữ StudioRaidTravel ở cả hai place để dùng kho thử liên thông có hậu tố _StudioRaid. Căn cứ báo lưu số 162. Mở lại place thứ hai từ Team Create, kiểm 15 module so với bản dựng Rojo cùng thuộc tính RaidMap = marlow2 và 8.497 đối tượng trong Map08. Giữ nguyên place trận cũ. Chưa Publish.
- Lune từ 988/992 trước khi làm tới 992/992 đạt, gồm chuyển đúng đích, vé ba người, ba mức, hai chế độ, tách hàng chờ và đường về. Hai bản Rojo, scripts/check-places, StyLua, Selene, luau-lsp đạt. CSV cục bộ 1.892 khóa. Chưa tải lên dịch tự động.
- Chưa thử PvP nhiều người, điện thoại, chuyển ngược về căn cứ hoặc client sau Publish. Chưa thử lại một trận trên place cũ, chỉ kiểm mã đích, bộ vị trí và chọn lại thẻ cũ. Giữ nhánh riêng theo yêu cầu tiếp theo của Tuán.

## Bàn giao trước khi gỡ
Tuán yêu cầu “gộp vào đi để còn test”, sau đó làm rõ “tạo nhánh riêng ý”. Nhánh `codex/tiep-quan-gd5-marlow-2` chứa cả phần map và bảng raid. Giữ nguyên main. Không Publish.

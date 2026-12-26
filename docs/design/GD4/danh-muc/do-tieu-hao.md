# Danh mục đồ tiêu hao (GĐ4, nhóm 2)

> **Bản chép ngày 26/12/2026** từ tài liệu gốc https://claude.ai/artifact/L6Hx4JRhyvtDXt4TrhB1DS (chỉ mở được bằng tài khoản của Tuán). Đọc ở đây là đủ, không cần mở bản gốc. Không sửa luật trong tệp này: quyết định mới ghi vào `docs/design/quyet-dinh-moi.md`. Duyệt ở D-112, D-113.

24 thg 12, 2026

Bản 3, Tuán duyệt ngày 24/12/2026 (D-112). Mọi con số là số tạm, chỉnh khi chơi thử.

## Cách dùng chung

| Mã | Luật |
| --- | --- |
| T1 | Đồ cứu thương có thanh độ bền. Dùng tới đâu trừ tới đó, hết thì món biến mất. |
| T2 | Mỗi món có một thời gian dùng cố định. Hủy trong lúc đó thì không được hồi và cũng không mất gì. Hết thời gian đó mới trừ độ bền và mới có tác dụng. |
| T3 | Bấm một lần là lo hết những gì món đó chữa được, theo thứ tự: gãy xương, chấn thương (vết thương nặng trước, đau sau), chảy máu, hồi máu, cuối cùng là thể lực. Choáng tự hết sau 3 giây nên không cần món nào. |
| T4 | Game tính trước tất cả ngay khi dùng xong. Vết thương khỏi ngay lúc đó, máu thì hồi dần; trong lúc đó vẫn chạy, lăn và bắn được, trúng đạn thì máu vẫn hồi tiếp. Dùng thêm món khác khi máu đang hồi thì chỉ tính phần máu còn thiếu. |
| T5 | Không đủ độ bền cho mọi vết đang có thì cầm máu trước, rồi mới theo thứ tự ở T3; vết nào không đủ thì bỏ qua, xét vết kế tiếp. Món có hồi máu: độ bền còn lại dùng để hồi máu. Món không hồi máu mà không đủ cho vết nào: vẫn chữa một vết, chọn ngược từ ưu tiên thấp nhất (chảy máu, rồi chấn thương, rồi gãy xương), và món hết luôn. |
| T6 | Hồi 1 máu tốn 1 độ bền. Chữa gãy xương tốn 35, vết thương nặng 40, đau 20, chảy máu 25. Hồi thể lực tốn 15, và chỉ hồi khi thể lực dưới một nửa; riêng CT5 và CT9 thì lúc nào cũng hồi. |
| T7 | Đi bộ được khi đang dùng. Chạy nhanh, lăn, bắn hoặc đổi vũ khí thì hủy (theo D-098). |
| T8 | Đồ ăn, nước uống và đồ tăng sức không có thanh độ bền. Dùng một lần là hết món, tác dụng cố định như ghi trong bảng. |
| T9 | Không dùng đồ cho đồng đội được. |
| T10 | Cả nhóm chỉ có 4 hoạt ảnh dùng chung: đồ cứu thương, đồ tăng sức, đồ ăn, đồ uống. Không làm hoạt ảnh riêng cho từng món; hoạt ảnh dài theo thời gian dùng của món. Đồ tăng sức không có hiệu ứng màn hình. |
| T11 | Đồ ăn uống giống nhau thì xếp chồng trong một ô: DA1, DA2, DA3, DA6, DA7 và NU1 tối đa 3 món, các món còn lại tối đa 2. Đồ cứu thương và đồ tăng sức mỗi món một ô. Đồ cứu thương dùng dở bán rẻ hơn theo độ bền còn lại. |
| T12 | Nhiều món cùng hồi máu thì chỉ lấy tốc độ của món nhanh nhất còn đang hồi, không cộng dồn. Máu vừa đầy là mọi hiệu ứng hồi máu của đồ cứu thương kết thúc. Không có thời gian chờ giữa hai lần dùng. |
| T13 | Bị gục, chết hoặc rời trận khi máu còn đang hồi thì phần chưa hồi mất luôn, độ bền đã trừ không trả lại. |
| T14 | Lúc nào cũng bấm dùng được, kể cả khi không cần (trừ đồ tăng sức ở căn cứ). Đồ cứu thương không có gì để chữa thì chỉ mất thời gian, không mất độ bền. Đồ ăn, nước và đồ tăng sức thì vẫn mất món. |
| T15 | Bấm món nào trừ đúng món đó. Nút dùng nhanh trên điện thoại chọn món rẻ nhất mà vẫn chữa đủ. |
| T16 | Gói khởi đầu có 1 Băng gạc (CT1) và 1 Túi cứu thương (CT4), thay cho 2 băng cũ. |

**Ví dụ T5:** bạn vừa gãy xương (35) vừa chảy máu (25). Bộ cứu thương cao cấp còn 30 thì cầm máu hết 25, rồi hồi 5 máu; còn 10 thì chỉ hồi 10 máu. Bộ y tế chấn thương không hồi máu, còn 10 thì vẫn cầm được máu rồi hết.

## Đồ cứu thương (15 món)

Chia theo ảnh bạn gửi: bậc càng cao thì càng nhiều đặc tính. Cột “Hồi máu” là mức hồi nhiều nhất của một lần dùng.

| Mã | Tên | Tiếng Anh | Bậc | Hồi máu | Chữa và hồi thêm | Độ bền | Dùng (giây) | Máu mỗi giây | Nặng (kg) | Model |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| CT1 | Băng gạc | Bandage | 1 | 0 | Chảy máu | 50 | 3 | 0 | 0,1 | Có |
| CT2 | Nẹp xương | Splint | 1 | 0 | Gãy xương | 70 | 5 | 0 | 0,3 | Có |
| CT3 | Thuốc giảm đau | Pain relief | 1 | 0 | Chấn thương | 60 | 2,5 | 0 | 0,1 | Sửa |
| CT4 | Túi cứu thương | First aid pouch | 1 | 50 | Không | 50 | 4 | 10 | 0,4 | Có |
| CT5 | Thuốc hồi sức | Stamina tonic | 1 | 0 | 50 thể lực; chạy và lăn tốn ít thể lực hơn 30% trong 30 giây | 30 | 2 | 0 | 0,2 | Có |
| CT6 | Túi cứu thương lớn | Large first aid bag | 2 | 75 | Chảy máu | 100 | 5 | 12 | 0,9 | Có |
| CT7 | Bộ sơ cứu | First aid kit | 2 | 0 | Chảy máu, chấn thương | 130 | 4 | 0 | 0,7 | Có |
| CT8 | Bộ chỉnh hình | Orthopedic kit | 2 | 0 | Gãy xương, chấn thương | 150 | 5 | 0 | 1 | Có |
| CT9 | Thuốc tăng lực | Energy tonic | 2 | 40 | 50 thể lực; chạy và lăn tốn ít thể lực hơn 30% trong 30 giây | 55 | 2,5 | 12 | 0,2 | Có |
| CT10 | Gói cứu thương quân y | Field medic pack | 3 | 100 | Chảy máu, chấn thương | 200 | 6 | 18 | 1,2 | Làm lại thành gói đóng kín, không phải balo |
| CT11 | Bộ y tế chấn thương | Trauma kit | 3 | 0 | Chảy máu, gãy xương, chấn thương | 240 | 5 | 0 | 1,2 | Có |
| CT12 | Thuốc hồi phục đặc biệt | Special recovery tonic | 3 | 80 | 70 thể lực, chấn thương | 150 | 3 | 20 | 0,3 | Sửa |
| CT13 | Bộ cứu thương cao cấp | Advanced aid case | 4 | 100 | Chảy máu, gãy xương, chấn thương | 260 | 7 | 25 | 1,8 | Có |
| CT14 | Bộ hồi phục chuyên dụng | Specialist recovery kit | 4 | 100 | 100 thể lực, chảy máu, chấn thương | 260 | 6 | 25 | 1,6 | Có |
| CT15 | Bộ y tế toàn diện | Comprehensive medical kit | 5 | 100 | 100 thể lực, chảy máu, gãy xương, chấn thương | 340 | 7 | 30 | 2,5 | Có |

## Đồ cứu thương nhanh (4 món)

Loại cấp cao dùng khi đang nguy hiểm: dùng khoảng 1 giây, máu lên rất nhanh, bù lại độ bền thấp. Hình là một ống bấm nhỏ cầm vừa tay.

| Mã | Tên | Tiếng Anh | Bậc | Hồi máu | Chữa | Độ bền | Dùng (giây) | Máu mỗi giây | Nặng (kg) | Model |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| CN1 | Ống cầm máu nhanh | Quick clot tube | 3 | 25 | Chảy máu | 50 | 1 | 25 | 0,1 | Mới |
| CN2 | Ống hồi máu nhanh | Quick heal tube | 3 | 60 | Không | 60 | 1 | 30 | 0,1 | Mới |
| CN3 | Ống cấp cứu | Emergency tube | 4 | 60 | Chảy máu, chấn thương | 90 | 1 | 40 | 0,1 | Mới |
| CN4 | Ống cấp cứu đặc biệt | Elite emergency tube | 5 | 80 | Chảy máu, gãy xương, chấn thương | 120 | 1,2 | 50 | 0,15 | Mới |

## Đồ tăng sức (9 món)

Cùng một kiểu ống bấm, mỗi loại một màu. Mỗi ống dùng một lần, mất 1,5 giây. Hai dòng trợ lực và bền sức có bản thường và bản mạnh như ảnh tham khảo.

| Mã | Tên | Tiếng Anh | Bậc | Tác dụng | Kéo dài (giây) | Nặng (kg) | Model |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TS1 | Ống trợ lực | Strength booster | 3 | Sức mang thêm 20% | 300 | 0,1 | Mới |
| TS2 | Ống trợ lực mạnh | Heavy strength booster | 4 | Sức mang thêm 35% | 300 | 0,1 | Mới |
| TS3 | Ống bền sức | Endurance booster | 3 | Thể lực hồi nhanh hơn 25% | 180 | 0,1 | Mới |
| TS4 | Ống bền sức mạnh | Heavy endurance booster | 4 | Thể lực hồi nhanh hơn 40%, thể lực tối đa thêm 20% | 180 | 0,1 | Mới |
| TS5 | Ống chịu đau | Pain guard booster | 3 | Không bị đau; gãy xương vẫn chạy nhanh được nhưng chưa lăn được | 120 | 0,1 | Mới |
| TS6 | Ống chống chảy máu | Clotting booster | 3 | Cầm ngay vết đang chảy máu, sau đó không bị chảy máu | 300 | 0,1 | Mới |
| TS7 | Ống tập trung | Focus booster | 3 | Súng lệch ít hơn 15% | 180 | 0,1 | Mới |
| TS8 | Ống chiến đấu | Combat booster | 4 | Súng lệch ít hơn 15%, thay đạn nhanh hơn 15% | 180 | 0,1 | Mới |
| TS9 | Ống tái tạo | Regeneration booster | 5 | Hồi 2 máu mỗi giây, máu đầy vẫn chạy tiếp tới hết giờ | 120 | 0,1 | Mới |

- Hết tác dụng thì mệt: thể lực hồi chậm hơn 25% trong 60 giây, giống nhau cho mọi ống. Game không báo trước lúc sắp hết.
- Cùng loại thì không cộng dồn: lấy tác dụng của ống bậc cao nhất còn giờ. Dùng lại đúng ống đó thì chỉ tính lại thời gian từ đầu. Chỉ bị mệt khi không còn ống nào chạy.
- Ống khác loại thì cộng tác dụng, mỗi ống tính giờ riêng. Có sáu loại: sức mang (TS1, TS2), thể lực (TS3, TS4), chịu đau (TS5), chống chảy máu (TS6), chiến đấu (TS7, TS8), tái tạo (TS9).
- Không dùng được ở căn cứ.

## Đồ ăn, nước uống và đồ hồi thể lực (24 món)

Phần lớn dùng trong 1 đến 1,5 giây. Mỗi thanh đầy là 100; thanh đói cạn sau khoảng 15 phút, thanh khát sau khoảng 10 phút.

| Mã | Tên | Tiếng Anh | Bậc | Dùng (giây) | Đói | Khát | Thể lực | Nặng (kg) | Model |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| DA1 | Táo | Apple | 1 | 1 | +15 | +10 | 0 | 0,2 | Có |
| DA2 | Khoai tây | Potato | 1 | 1,5 | +20 | 0 | 0 | 0,3 | Có |
| DA3 | Bánh quy | Cookies | 1 | 1 | +25 | -5 | 0 | 0,2 | Có |
| DA4 | Bánh mì | Bread | 1 | 1,5 | +35 | 0 | 0 | 0,4 | Có |
| DA5 | Mì gói | Instant noodles | 1 | 1,5 | +35 | -10 | 0 | 0,1 | Có |
| DA6 | Thanh sô cô la | Chocolate bar | 2 | 1 | +20 | 0 | +30 | 0,1 | Có |
| DA7 | Thanh năng lượng | Energy bar | 2 | 1 | +30 | 0 | 0 | 0,1 | Mới |
| DA8 | Cá hộp | Canned fish | 2 | 1,5 | +50 | 0 | 0 | 0,3 | Có |
| DA9 | Thịt hộp | Canned meat | 3 | 1,5 | +65 | 0 | 0 | 0,5 | Có |
| DA10 | Xiên nướng | Grilled skewers | 3 | 1,5 | +60 | 0 | 0 | 0,4 | Có |
| DA11 | Thịt thú nướng | Roasted game meat | 3 | 1,5 | +75 | 0 | 0 | 0,7 | Mới |
| DA12 | Hộp cơm nóng | Hot meal box | 4 | 2 | +80 | +20 | 0 | 0,6 | Mới |
| DA13 | Khẩu phần dã chiến | Field ration | 4 | 2 | +100 | +30 | 0 | 0,8 | Mới |
| NU1 | Chai nước nhỏ | Small water bottle | 1 | 1 | 0 | +25 | 0 | 0,3 | Mới |
| NU2 | Chai nước | Water bottle | 1 | 1 | 0 | +45 | 0 | 0,6 | Có |
| NU3 | Nước ngọt lon | Soda | 1 | 1 | 0 | +30 | +20 | 0,35 | Có |
| NU4 | Hộp sữa | Milk carton | 2 | 1 | +20 | +30 | 0 | 0,5 | Có |
| NU5 | Nước ép trái cây | Fruit juice | 2 | 1 | +15 | +40 | 0 | 0,5 | Mới |
| NU6 | Nước tăng lực | Energy drink | 2 | 1 | 0 | +20 | +60, chạy và lăn tốn ít hơn 30% trong 30 giây | 0,35 | Có |
| NU7 | Cà phê hộp | Canned coffee | 2 | 1 | 0 | 0 | +50, chạy và lăn tốn ít hơn 30% trong 30 giây | 0,25 | Mới |
| NU8 | Nước điện giải | Electrolyte drink | 3 | 1 | 0 | +50 | +40 | 0,6 | Mới |
| NU9 | Bi đông | Canteen | 3 | 1,5 | 0 | +75 | 0 | 0,9 | Có |
| NU10 | Bình trà thảo mộc | Herbal tea flask | 4 | 1,5 | 0 | +70 | +50 | 0,8 | Mới |
| NU11 | Túi nước dã chiến | Hydration pack | 4 | 1,5 | 0 | +100 | 0 | 1,1 | Mới |

## Chỗ khác với thiết kế đã khóa

- **Mỗi món y tế dùng một lần (D-020):** đổi thành thanh độ bền.
- **Hồi máu ngay một lần (D-020):** đổi thành hồi dần sau khi dùng xong.
- **Món rẻ chữa một loại vết, món đắt chữa mọi loại (D-021):** giữ, và thêm nấc giữa chữa hai loại.
- **Đồ ăn hồi thể lực (D-011):** DA6 hồi cả đói lẫn thể lực, là kiểu chưa có trong luật cũ.
- **Đồ tăng sức và đồ cứu thương nhanh:** hai loại mới, bạn chọn ngày 24/12.
- **Phải dùng đủ thời gian mới có tác dụng (D-098):** giữ nguyên.

* Đồ ăn và nước mỗi món một ô (D-020): đổi thành xếp chồng 2 hoặc 3 món.

## Luật của Roblox và hình của món

[Tiêu chuẩn cộng đồng của Roblox](https://about.roblox.com/en-au/community-standards) cấm thể hiện dược phẩm và chất tăng lực, và mình chưa tìm thấy câu trả lời chính thức nào cho đồ cứu thương trong game bắn súng. Danh mục giữ các món bạn chọn, nhưng hình và tên làm theo hướng an toàn:

- Ống bấm kín, không thấy kim. Thuốc giảm đau là lọ đóng nắp, không bày viên thuốc; thuốc hồi phục đặc biệt bỏ ống tiêm bên cạnh.
- Không dùng tên thuốc thật và không lấy tên món của game khác.
- Dấu chữ thập đỏ đổi sang xanh hoặc trắng, như ở nhóm đồ sưu tầm.

## Xem lại các lựa chọn của bạn

Mình tính thử lại bằng luật của bản 3 với máu, súng và thể lực đang có trong game. Chưa chơi thử.

| Lựa chọn | Kết quả | Nhận xét |
| --- | --- | --- |
| Bỏ thời gian chờ chung của ống nhanh | Ổn | Máu mất bao nhiêu mới hồi bấy nhiêu. Một lính bắn trúng hết thì 8 ống CN4 giữ bạn sống khoảng 20 giây; hai lính trúng hết thì hết máu trong 1,4 giây, không kịp cứu. Giá và số ô là thứ giữ cân bằng. |
| Vừa hồi máu vừa chạy và bắn | Ổn | Súng trường của người chơi trúng 40% đã hạ trong khoảng 1 giây, nên hồi máu không cứu được giữa lúc bị bắn. |
| Hủy thì không mất gì | Ổn | Người bị hủy đã mất thời gian. |
| Chưa hồi thì mất | Ổn | Muốn khỏi phí độ bền thì đợi máu đầy rồi hãy rời trận. |
| Bấm được cả khi không cần | Ổn | Đồ cứu thương không mất gì. Đồ ăn uống lỡ tay thì vẫn hủy được trong lúc dùng. |
| Ống cùng loại chỉ tính lại thời gian | Ổn | Dùng nối nhau thì chưa bị mệt, đổi lại tốn thêm ống. |
| Xếp chồng như Minecraft | Cần chỉnh | Nếu chỉ món nhỏ xếp 3 thì 3 chai nước nhỏ hơn hẳn một chai thường và bằng một bi đông, nên món còn lại cho xếp 2. Mang đủ cho 30 phút: 5 ô món nhỏ, 4 ô món vừa hoặc 2 ô món to. |
| Món không hồi máu còn ít điểm vẫn chữa một vết | Ổn | Mỗi món chỉ lợi được một lần, chưa tới 40 điểm. |
| Gãy xương, chấn thương, rồi mới chảy máu | **Đã sửa** | Đủ điểm thì giữ thứ tự này. Thiếu điểm thì cầm máu trước, vì chảy máu là vết duy nhất làm chết người (Tuán chọn 24/12, xem T5). |

## Để lại cho phần sau

- **Tỉ lệ đồ tiêu hao rơi từ xác:** làm khi thiết kế quái. Người chơi vẫn phải tự chuẩn bị đồ trước trận.
- **Giá từng món:** làm ở phần kinh tế, sau khi xong mọi nhóm đồ.

### Việc của code khi dựng

- Hợp đồng dữ liệu cần thêm độ bền, tốc độ hồi và điểm tốn cho từng vết của đồ cứu thương.
- Bảy món y tế cũ và ba món ăn uống cũ phải đổi sang món mới, kể cả trong hồ sơ người chơi đã lưu.

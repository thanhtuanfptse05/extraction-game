# Phiếu demo GD5-BAN-2D: bản 2D đúng tỉ lệ cho mọi place

- **Mã task:** GD5-BAN-2D
- **Người làm:** Claude (luồng Thiết kế map)
- **Nhánh:** `claude/project-thread-fesw5a`
- **Bản thiết kế:** [bản mẫu màn phân tích](../design/map-moi/ban-2d/ban-mau-dong-nguoi.png) · [ba lớp xem](../design/map-moi/ban-2d/ban-mau-ba-lop.png)
- **Trạng thái:** Đã duyệt đợt 1 và 2 (Tuán chọn “Duyệt, làm liền đợt 1 và 2”, 22:57 ngày 01/01/2027). Hai đợt đã làm xong, chờ Tuán xem. Đợt 3 và 4 chưa duyệt.
- **Kết quả:** [báo cáo đợt 2](../design/map-moi/ban-2d/bao-cao-dot-2.md) · [cách dùng và cách đo](../../tools/ban-2d/README.md)

> Lời Tuán 01/01/2027: “tất cả place game mà ta làm thì sẽ đều có bản 2D 1v1 cùng kích thước stud [...] phân tích, nghiên cứu để điều chỉnh bản 2D trước để xắp xếp, bố cục nó 1 các hiệu quả trước rồi sau đó mới đối chiều sang studio game. thì nó phải phân tích 1 cách rất khoa học, chặt chẽ, tự nhiên phù hợp để nhằm tăng trải nghiệm người dùng và bố cục của map.”

## Mục tiêu

Mỗi place có một bản 2D đúng từng stud với Studio. Mọi thay đổi bố cục được thử, đo và duyệt trên bản 2D trước, rồi mới đưa sang Studio. Sau khi đưa sang thì đo ngược lại để chắc hai bên khớp nhau.

## Đang có gì

| Place | Bản 2D hiện tại | Còn thiếu |
|---|---|---|
| Căn cứ Cửa Hầm | Bàn quy hoạch 16B: kéo, xoay, đo, báo chồng lấn, 130 model đúng cỡ | Chưa đo dòng người và độ lộ ngay trong bàn; chưa so tự động với Studio. Nguồn gốc của bàn (`tools/quy-hoach`) chưa có trong repo, mới chỉ thấy trên máy TJOL |
| Hồ Marlow | Bố cục viết bằng script, có trang mặt bằng chỉ xem và bộ tự kiểm | Chưa kéo sửa được trên trang; chưa đo dòng người, độ lộ, đất chết |
| Phòng riêng (nằm trong place căn cứ) | Lưới ô trong `Config/Room` | Chưa có bản 2D để phân tích |
| Map sau này | Chưa có | Bắt đầu từ bản 2D ngay từ đầu |

## Sẽ làm

### 1. Một bàn quy hoạch chung

- Giữ kiểu dáng và thao tác của bàn Cửa Hầm mà Tuán đang dùng; thêm chỗ chọn place ở trên cùng.
- 1 đơn vị trên bản vẽ bằng 1 stud. X sang đông, Z xuống nam, góc xoay như bàn cũ. Lúc phóng to đo được tới 0,01 stud.
- Mọi place dùng chung một kiểu tệp dữ liệu trong repo: món, mã cố định, tọa độ, góc, cỡ thật, hình chiếu, chiều cao, có chặn người không, có chặn nhìn không.
- Kéo sửa theo cụm (cả khu, cả trại) hoặc tách ra từng món. Hoàn tác được. Hai phương án đặt cạnh nhau, chung một bảng số.

### 2. Bộ phân tích

Mỗi lần sửa, bàn đo lại và báo ba mức: **lỗi** (phải sửa), **cần xem** (Tuán quyết), **đạt**. Mỗi dòng bấm vào là nhảy tới đúng chỗ.

| Câu hỏi của người chơi | Cách đo | Căn cứ |
|---|---|---|
| Tôi có đi qua được không? | Lan đường đi với bề ngang thân người thật; bề rộng hẹp nhất từng lối, từng cửa | Ngưỡng đã chốt cho Hồ Marlow: hành lang từ 6, cửa từ 5, phòng nhỏ nhất 16 × 16, khoảng trống 12 × 12 |
| Đi mất bao lâu, có mấy lối khác nhau? | Đường ngắn nhất giữa các điểm; bịt thử từng chỗ hẹp xem còn lối không | Đi bộ 12, chạy 20 stud/giây trong `Config/Movement` |
| Mọi người dồn vào đâu? | Mô phỏng nhiều chuyến từ điểm vào tới điểm rút, ghé các khu | Phép đo “chỗ hay phải đi qua” trên mạng đường; giả định ghi rõ cạnh số |
| Tôi có bị lộ quá không? | Từ mỗi điểm bắn tia 360 độ, tính diện tích nhìn thấy | Phân tích vùng nhìn thấy của kiến trúc (isovist), đã được áp dụng để đọc độ căng của màn chơi lén [1] |
| Chạy tới chỗ nấp có xa không? | Khoảng cách tới vật che gần nhất, tách che đứng và che ngồi | Tầm súng, tốc độ chạy của game |
| Các điểm vào có công bằng không? | So thời gian tới khu đầu tiên, tới địch gần nhất, tới điểm rút | D-103, khoảng cách điểm vào và rút đã đặt |
| Chỗ nguy hiểm có đáng không? | So cấp hòm với số địch, độ lộ và quãng đường của từng khu | D-009: chỗ nguy hiểm thì tỉ lệ đồ cao hơn |
| Có nhận ra mình đang ở đâu không? | Ở mỗi ngã rẽ nhìn thấy công trình mốc nào | Năm yếu tố Lynch: đường, ranh, khu, nút, mốc. Một nghiên cứu nhỏ trên game thế giới mở thấy người chơi dựa vào mốc rõ nhất [2] |
| Có chỗ nào thừa không? | Đất đi được nhưng không ai cần qua và không có gì | Đất chết: mở công dụng, hoặc khép lại |
| Trông có tự nhiên không? | Độ đều của khoảng cách (chỉ số láng giềng gần nhất), món lặp lại cùng góc gần nhau, độ dày xen thưa | Cây đá và xóm nhà không xếp đều tăm tắp; quầy chợ và tường thì được phép đều |

Ngưỡng nào đã có trong luật của game thì dùng ngay. Ngưỡng chưa có thì bàn chỉ ghi số đo và so với map đang chơi, không tự kết luận tốt hay xấu; Tuán chốt dần sau khi chơi thử.

### 3. Đối chiếu với Studio

1. **Đọc:** script chỉ đọc chạy trong Studio, lấy từng món kèm tọa độ, góc và cỡ thật.
2. **So:** bàn liệt kê món lệch, thiếu, thừa. Dung sai tạm: vị trí 0,1 stud, góc 0,5 độ, cỡ 0,02 stud.
3. **Đưa sang:** chỉ sau khi Tuán duyệt bản 2D. Chỉ đổi những món có trong danh sách thay đổi, trên bản sao trước, có bản lưu để quay lại.
4. **Đo lại:** đọc Studio lần nữa, danh sách lệch phải rỗng. Sau đó cho nhân vật đi thử các tuyến chính.

Ai sửa tay trong Studio thì bước So sẽ thấy. Lúc đó Tuán chọn giữ bản nào, không bên nào tự ghi đè.

### 4. Quy trình cho mọi việc làm map từ nay

1. Ghi khu này để làm gì, cho ai, ở lại bao lâu.
2. Mở bản 2D hiện tại, chạy phân tích, liệt kê vấn đề kèm số.
3. Vẽ hai phương án khác nhau thật, đo bằng cùng bộ phép đo.
4. Tuán duyệt một phương án trên bản 2D.
5. Đưa sang Studio, đối chiếu, đi thử.
6. Chơi thử thật, lấy số thật sửa lại giả định của mô phỏng.

Quy trình này đã thêm vào `AGENTS.md` để Claude và Codex cùng theo.

### Chia đợt

| Đợt | Kết quả Tuán mở được |
|---|---|
| 1 | Bàn chung có Cửa Hầm và Hồ Marlow, đọc và so được với Studio |
| 2 | Đủ bộ phân tích cho cả hai place, kèm báo cáo vấn đề đầu tiên |
| 3 | Kéo sửa Hồ Marlow, so hai phương án, thêm phòng riêng và mẫu map mới |
| 4 | Đưa thay đổi đã duyệt từ 2D sang Studio trên bản sao |

Sau mỗi đợt dừng cho Tuán xem.

## Không làm trong task này

- Không đổi bố cục Cửa Hầm hay Hồ Marlow. Sửa bố cục là phiếu riêng sau khi có báo cáo ở đợt 2.
- Không thêm luật chơi, khu, điểm vào hay điểm rút mới.
- Không publish.
- Bản 2D không trả lời được: camera lúc ngẩng cúi, ánh sáng, tốc độ khung hình, độ vui. Các phần này vẫn phải thử trong Studio và chơi thật. Mặt đất hai map hiện phẳng một tầng nên 2D đủ dùng cho bố cục; map có nhiều tầng sau này cần mỗi tầng một lớp.

## Đã thử trước trên Hồ Marlow

> Số trong mục này là bản thử lúc viết phiếu, nay thay bằng [báo cáo đợt 2](../design/map-moi/ban-2d/bao-cao-dot-2.md). Riêng hai số về cầu (47% và 26%) **sai**: lúc đó chỉ đếm một vệt hẹp trên mặt cầu. Số đúng là 55% và 48%.

Hai ảnh mẫu vẽ từ dữ liệu dựng map trong repo (`tools/map-rework`), chưa so với bản đang mở trong Studio. Đường đi tính trên lưới 4 stud, độ lộ lấy mẫu mỗi 12 stud, 96 hướng, tầm tối đa 300 stud.

- Mô phỏng 1.800 chuyến, mỗi chuyến ghé 3 nơi: cầu bắc 47% chuyến, cầu nam 26%. Trung vị 3.672 stud, 5,1 phút nếu chỉ đi bộ và không dừng.
- Xưởng máy được ghé nhiều nhất, 21%. Làng tre và Đập cũ ít nhất, 4%.
- Chỗ trống trải nhất là hai đầu cầu và hai bờ hồ. Một nửa số điểm có vùng nhìn rộng bằng hình tròn bán kính 83 stud trở lên.
- 8,4% đất đi được là đất chết.

Các tỉ lệ ghé phụ thuộc giả định: ưu tiên nơi nhiều hòm, hòm cấp cao và ít phải vòng, chưa tính nhiệm vụ và sức mạnh địch. Chúng chỉ ra chỗ nên xem, chưa phải kết luận map sai.

## Bổ sung theo lời Tuán (01/01/2027, tối)

- “xóa các bản dư thừa đi, nó chỉ có 2 bản chính là Sảnh game và Hồ marlow thôi.” Bàn bỏ ba tab phương án 01, 02, 03 của Cửa Hầm. Bàn quy hoạch cũ trên máy giữ nguyên.
- “chả cần nút gửi hay gì đâu, chỉ cần mỗi khi tôi gửi [đường dẫn bàn 2D] và codex hay anti nó chỉnh sửa ở cái đấy mà lưu lại tất cả ai truy cập vào đều thấy thay đổi thế là đc.” Bàn nằm trong thư mục `Ban-2D` trên máy, đọc thay đổi từ `thay-doi.js` cạnh nó. Đầu tệp HTML chỉ đường cho AI tới `HUONG-DAN-AI.md`.
- 02/01/2027, 00:16: “map hồ làm gì chỉnh sửa từng cái được đâu ? nó phải là giống kiểu map sảnh ý, full toàn bộ model, kích thước, vị trí, hướng đặt, rồi là toàn bộ mọi thứ, như là 1 bản map 1v1 và điều chỉnh, chỉnh sửa được tất cả, vị trí, thêm bớt các kiểu cơ mà ?” Hồ Marlow mở trong cùng bàn sửa với Sảnh: 8.739 món vẽ bằng hình thật nhìn từ trên, kéo, xoay, đổi model, thêm, xóa, hoàn tác; có cả hòm, chỗ lính, quái, điểm vào, điểm rút; nắn được đường, nước, đồi. Phần này là việc sửa Marlow của đợt 3, làm theo lời trên. So hai phương án cạnh nhau và phòng riêng vẫn chờ.

## File sẽ sửa

- `tools/ban-2d/`: bàn quy hoạch chung, bộ phân tích, script đọc Studio, test
- `docs/design/map-moi/ban-2d/`: dữ liệu từng place, ảnh, báo cáo
- `tools/quy-hoach/`: chép nguồn bàn Cửa Hầm từ máy TJOL vào repo
- `AGENTS.md`: quy trình ở mục 4, khi phiếu được duyệt
- `docs/TIEN-DO.md`

Không đụng `src/` và `assets/maps/`.

## Cách xem (Tuán tự làm)

1. Mở `Ban-quy-hoach-2D.html` bằng Chrome hoặc Edge, bấm **Phân tích**. Cột phải hiện số đo và danh sách vấn đề.
2. Bấm một dòng cảnh báo: bản vẽ nhảy tới đúng chỗ. Thử các lớp Dòng người, Độ lộ, Bề rộng lối, Đất thừa.
3. Kéo một công trình của Cửa Hầm: khoảng một giây sau các số đo lại. Hoàn tác thì số về như cũ.
4. Bấm **Hồ Marlow** ở trên cùng. Chọn **Đo**, đo một công trình rồi đo đúng công trình đó trong Studio. Hai số phải khớp.
5. Cuộn xuống **So với Studio**, xem danh sách lệch.

## Giả thuyết cần thử

- Sửa trên 2D trước giúp bớt số lần phải dựng lại trong Studio.
- Chỗ mô phỏng báo đông và chỗ người chơi thật dồn vào là cùng một chỗ. Nếu không, sửa giả định.

## Tiêu chí đạt

- [ ] Cả hai place có bản 2D, lấy 20 món ngẫu nhiên mỗi place đo lại trong Studio, lệch không quá 0,1 stud. *Đã so toàn bộ món với tệp place tải về: Hồ Marlow 7.817/7.817, Cửa Hầm 281/282 (Trạm rửa giày lệch 0,14). Trong Studio đang mở: 20 món Cửa Hầm khớp vị trí và cỡ (tệp căn cứ 16B trên máy). Còn phải đo 20 món Hồ Marlow.*
- [x] Cố ý dời, xoay, xóa một món trên bản sao Studio thì bước So phát hiện đủ cả ba (làm trên bản sao tệp place của cả hai place)
- [x] Mỗi phép đo có bài kiểm với một mặt bằng nhỏ tính tay được
- [x] Mỗi cảnh báo bấm vào được, có số đo, có ngưỡng và ghi ngưỡng từ đâu
- [x] Kết quả mô phỏng chạy lại ra đúng như cũ và luôn kèm giả định
- [x] Bản lưu cũ của bàn Cửa Hầm vẫn nhập được
- [x] Ghi vào `thay-doi.js` thì máy đang mở và máy mở lần đầu đều thấy cùng một bố cục ở cả hai map; lưu từ trang không làm mất dòng của người khác; dòng sai thì báo đúng dòng
- [ ] CI xanh

## Nguồn

1. Phân tích vùng nhìn thấy trong các màn của Splinter Cell: Double Agent, bài lưu ở kho Đại học Nottingham: https://nottingham-repository.worktribe.com/OutputFile/722033. Bài này phân tích không gian, không đo người chơi thật.
2. The Image of the Open World Game: https://cs.wellesley.edu/~pmwh/mvmap/papers/open_world_elements/open_world_elements.html. Chỉ có 3 người tham gia được phân tích đủ nên chỉ dùng làm gợi ý.

# 15.03 · HUD Mobile · Bắn ở dưới, Ngắm ở trên

**Đã duyệt, đã tích hợp [Precision](GD4-tich-hop-15.03-HUD-Icons.md)** · Codex · codex/tiep-quan-gd4-tich-hop · nền d67b55a0 · [Sổ](../tasks/GD4-tich-hop.md) · [CX-083](GD4-tich-hop-15.03-HUD.md) · [Bản thử](../design/GD4/ui15/hud-ban-thap/index.html)

> oke chốt vòng chọn cho cả 2 nút, giờ thiết kế thêm phần tùy chỉnh HUD để người chơi tự kéo thả vị trí, chỉnh kích thước và độ mờ từng nút đi. ( mà cái mặc định thì sẽ là là kiểu nút bắn cho xuống dưới, rồi là nút ngắm bắn với các thứ thì để đẩy sang phía trên nút bắn các thứ, xếp cụm lại chút để đỡ chiếm màn nữa )

Đã chốt vòng chọn của Nạp và Dùng nhanh. Màn chỉnh, bố cục, con số và hành vi chi tiết dưới đây là đề xuất TẠM. Bản vẽ này độc lập với các phiên giữ phiếu CX-083 và HUD-Editor.

## Mục tiêu và phạm vi

- Đặt Bắn thấp bên phải. Ngắm nằm thẳng phía trên. Cụm chính chiếm bề ngang nhỏ hơn bản C. Vẫn giữ vùng bấm rộng hơn hình và chừa vùng tâm.
- Chạm chọn, kéo thả, chỉnh kích thước và độ mờ riêng. Xem thử, hoàn tác, làm lại, khôi phục và lưu ở trình duyệt. Kiểm hai vòng chọn sau khi di chuyển nút.
- Vẽ và kiểm HTML ngoại tuyến trong docs/design/GD4/ui15/hud-ban-thap, chỉ bổ sung phiếu này. Không sửa game, thông số chiến đấu, dữ liệu Roblox, phiên Studio hay tệp của phiên khác. Chưa chuyển sang 16.01.

## Cách thử và tiêu chí

1. Mở bản thử trên nhánh tích hợp. Chọn Bắn hoặc từng nút khác, kéo thả, chỉnh cỡ và độ mờ. So vị trí và giá trị các nút khác trước và sau.
2. Thử mép màn, tâm ngắm, chồng nút, hoàn tác, đặt lại và lưu. Kiểm tải lại bằng cùng trình duyệt.
3. Thử các khổ ngang với VI, EN và chữ dài. Kiểm chọn đạn và đồ bằng giữ, kéo, thả, hủy. Kiểm tra trên điện thoại thật và Studio sau duyệt.

P1 đã kiểm Git, nhánh và đầu PR ghép thử. Bài học workflow 474f, 7d0c, 0d39, d114, 870b, fb9a, 4fc1 và UI f82d, a344, effc, 352c, 63da, 76fc, 4a53, 7a4c, 5e22.


## Kết quả thiết kế · Chờ duyệt

[Mở bản tương tác](../design/GD4/ui15/hud-ban-thap/index.html) · [Màn chỉnh](../design/GD4/ui15/hud-ban-thap/Edit.png) · [Mặc định](../design/GD4/ui15/hud-ban-thap/Default.png) · [Màn nhỏ](../design/GD4/ui15/hud-ban-thap/Small.png)

Đề xuất mở từ Cài đặt → Điều khiển → Tùy chỉnh HUD. Bản HTML mở thẳng vào màn chỉnh. Cảnh, tài nguyên và các con số là minh họa. Hai nút trên cùng khi thử thuộc trình xem. Trong bản vẽ, hòm hiện lúc chỉnh để đặt vị trí cho nút Tương tác, có thể bật tắt trong chế độ thử.

### Bố cục mặc định

Đơn vị là px trên bản vẽ. Đo tâm từ mép phải và đáy vùng an toàn. Bắn nằm thấp hơn bản thử vòng chọn 61 px. Phạm vi ngang của 6 hộp bấm từ 218 xuống 200 px, bớt khoảng 8%. Chiều cao từ 148 lên 154 px. Nút hòm xuất hiện theo ngữ cảnh, không tính vào sáu nút.

| Nút | Từ phải | Từ đáy | Cạnh vùng bấm | Đường kính hình |
|---|---:|---:|---:|---:|
| Bắn | 54 | 52 | 84 | 68 |
| Ngắm | 54 | 132 | 64 | 50 |
| Nạp | 129 | 118 | 50 | 40 |
| Lăn | 129 | 54 | 52 | 42 |
| Ngồi | 187 | 107 | 48 | 38 |
| Dùng nhanh | 187 | 49 | 50 | 40 |
| Tương tác | 187 | 166 | 52 | 42 |

### Trình chỉnh

- 18 vị trí chỉnh riêng, gồm cả cần, chốt chạy, nút theo ngữ cảnh, bản đồ, túi, cài đặt, nhiệm vụ và 3 ô trang bị. Chọn trực tiếp hoặc qua danh sách. Bảng tạm ẩn khi kéo, có thể di chuyển bằng dấu bốn mũi tên hoặc đóng lại. [Kéo](../design/GD4/ui15/hud-ban-thap/Move.png) · [Đụng nút](../design/GD4/ui15/hud-ban-thap/Blocked.png).
- Cỡ thử 65–150% tùy chỗ trống. Vùng nhận chạm tối thiểu 44 × 44 px, khe giữa các hộp từ 4 px. Độ mờ 0–85% tính trên hình gốc, không ảnh hưởng vùng bấm. Không tự đẩy nút bên cạnh. Chặn thả chồng, ra ngoài hoặc vào vùng dành cho tâm, la bàn, thanh máu và cảnh báo đói khát. Nếu hết khoảng trống, giảm cỡ trước hoặc dời nút xung quanh.
- Hoàn tác, làm lại, đặt lại một nút hoặc toàn bộ, Thử và Lưu. Bản vẽ ghi riêng theo khổ vào localStorage, nếu bị chặn thì chỉ nhớ trong phiên. Chưa quyết cách lưu vào game.
- [Vòng đạn](../design/GD4/ui15/hud-ban-thap/Wheel.png) · [Vòng nhanh](../design/GD4/ui15/hud-ban-thap/Quick.png) · [Nạp chuyển trái](../design/GD4/ui15/hud-ban-thap/Left.png). Giữ 0,3 giây hoặc kéo 14 px. Mở cùng nửa màn với nút, tránh tâm ngắm. Thử hủy ở giữa hoặc ngoài vòng. Các vòng dùng dữ liệu mẫu đủ 7 khoanh, không sử dụng túi thật.

### Kiểm tra bản HTML

- Chrome, Playwright, 8 khổ từ 563 × 316 tới 932 × 430, VI/EN/DE, nền sáng và tối. 48 lượt kiểm bố cục và 96 lượt kiểm vị trí vòng, điểm giữa và điểm chọn. Kiểm bằng dữ liệu 2.160 trường hợp cỡ/độ mờ, tìm được chỗ chuyển cho từng nút trong 432 trường hợp nút × khổ × ngôn ngữ. Lượt đầu phát hiện bảng che Nhiệm vụ. Đã sửa trên hai khổ nhỏ nhất. Thu cần còn 100 × 100 px ở khổ thấp hoặc hẹp để có khoảng dịch chuyển.
- Đã thử bằng chuột và sự kiện chạm mô phỏng. Kéo Bắn, đặt cỡ 119%, mờ 37%, từ chối ba vị trí sai, hoàn tác, làm lại, đặt lại, lưu và tải lại. Đưa Nạp sang trái, chọn cấp 3. Vừa giữ cần vừa chọn băng gạc. Kéo nhanh chọn cấp 5, hủy ở tâm. Thử kéo Ngắm ở kích thước 667 × 375.
- Không đổi mã game, không sửa hồ sơ người chơi. Chưa đo Studio, máy thật, CI hoặc các lệnh kiểm game. Vùng an toàn là giả định. Chưa chứng minh độ với tay hoặc mọi tổ hợp khi người dùng tự xếp. Chưa thay kết quả 86/97. Giữ bản ghi riêng trong phiếu này do các sổ tích hợp đang được phiên khác sử dụng.

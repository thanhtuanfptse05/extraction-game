# Quyết định mới, chờ ghi vào nhật ký gốc

Nhật ký quyết định gốc nằm ngoài repo. Ghi điều Tuán chốt vào các bảng bên dưới, dòng mới nhất trên cùng trong từng bảng. Khi chép sang nhật ký gốc, điền mã `D-…` vào cột cuối.

## Kinh tế GĐ4

| Mã | Ngày | Quyết định | Lời Tuán | Sửa luật nào | Mã D |
|---|---|---|---|---|---|
| CX-004 | 26/12/2026 | Cho làm sớm GĐ4.0 trên nhánh riêng trong lúc PR #184 và #185 chờ merge. Đợt đầu trên Dev gồm đồ sưu tầm, vật liệu, tiền và menu Dev, với vòng thử mở hòm, nhặt, rút và cất kho. Nguồn đồ cấp 7 để sau. | “Ok làm GĐ4.0 sớm nhé. Sau khi #184 và #185 vào main thì đưa đồ sưu tầm, vật liệu và tiền vào Dev trước, test vòng mở hòm → nhặt → rút → cất kho. Nguồn đồ cấp 7 vẫn để sau.” Bổ sung: “và cả menu dev nữa.” Sau đó giao tiếp: “cứ làm đi, chưa cần merge vội gì cả, nhớ commit các thứ để bảo lưu là đc”. | Bổ sung thứ tự GĐ4. [Phiếu GĐ4.0 đợt 1](../demos/GD4.0-do-suu-tam.md). | |
| CX-003 | 26/12/2026 | Hòm cao chủ yếu tăng cơ hội ra đồ bậc cao, số món trung bình tăng từ 2 lên 3. Hòm còn nguyên luôn có ít nhất một món hoặc tiền. Mốc gặp đồ sưu tầm bậc 7 là 500 trận dễ, 50 trận khó hoặc 20 hòm cấp 7. Trận khó điển hình có một hòm cấp 4 và một hòm cấp 5. Hòm có thẻ bảo đảm một món đúng loại. Các lượt sưu tầm còn lại ưu tiên đúng thẻ với tỷ lệ thử 20%. | “A, hòm cấp cao chủ yếu tăng cơ hội ra đồ bậc cao, số món thì gần nhau thôi.”; “A, hòm cấp thấp khoảng 2 món, hòm cấp cao khoảng 3 món.”; “B, khoảng 50 trận rút thành công trên map khó mới gặp một món sưu tầm bậc 7.”; “B, chỉ những lượt còn lại đã ra đồ sưu tầm mới có 20% cơ hội ra đúng loại trên thẻ. Tỷ lệ tiền và vật liệu giữ nguyên, 20% là số demo thôi.”; “Ok chốt bản này nhé, ghi vào sổ quyết định rồi làm bảng tỷ lệ demo cho 7 cấp hòm và chạy mô phỏng theo các mốc đã chốt.” | Bổ sung D-109, D-133, D-135 và D-138. [Bảng thử và kết quả](GD4/kinh-te/ty-le-hom.md). | |
| CX-002 | 26/12/2026 | Rương thường 15 ô, rương tốt 30 ô, cùng chiếm 2 × 1 ô sàn. Chế rương mới hoặc nâng trực tiếp trong menu xây dựng, tận dụng rương cũ. Mốc chế rương thường một trận đồ rẻ rút thành công, nâng cấp ba đến bốn trận. Chuyển đồ dư của rương thường cũ sang hòm nhận đồ. Công thức và vật liệu để điều chỉnh về sau. | “A, vì đồ khá ít cũng như là mỗi item 1 ô thì 30ô là rất nhiều rồi”; “C, nhưng mà nâng cấp trực tiếp sẽ là kiểu bấm mở menu xây dựng rồi chọn món đồ rồi bấm nâng cấp kiểu thế.”; “Ok chốt bản này nhé, ghi lại quyết định rồi chuyển sang phần chính vì phần rương này về sau sẽ là có thể điều chỉnh chế hay nâng cấp các thứ từ đồ gì sau.” | D-012, D-018. Chi tiết ở [Rương kho GĐ4](GD4/kinh-te/ruong-kho.md). | |

## Quyết định chung

- Chỉ ghi điều **Tuán đã nói hoặc đã chọn**, kèm nguyên lời. Đề xuất của AI không phải quyết định.
- Dòng ở đây mới hơn `nhat-ky-quyet-dinh.md` và `thiet-ke-hop-nhat.md`. Vênh nhau thì theo dòng ở đây.
- Mã: `CX-001`, `CX-002`, tăng dần, không dùng lại.

| Mã | Ngày | Quyết định | Lời Tuán | Sửa luật nào | Mã D (Claude điền) |
|---|---|---|---|---|---|
| CX-008 | 27/12/2026 | Một hộp riêng cho mỗi nhóm đạn, in bóng súng đại diện. Màu hộp theo nhóm, ô nền trắng, cấp chỉ ở vạch đáy. | “sửa lại nó phải là kiểu mỗi loại đạn là hình 1 cái hộp đạn trên đấy có hình khẩu súng điển hình của loại súng đấy, sẽ là súng đại bàng, súng AK, súng MP5, súng săn 2 nòng, AWM, Súng m134. còn màu cấp thì như item ý, là viền màu bên dưới, nền tất cả là màu trắng hết, chỉ có viền bên dưới để hiển thị cấp độ, màu hộp đạn cũng khác nhau.” | Sửa CX-005. [Phiếu GĐ4.0](../demos/GD4.0-do-suu-tam.md). | |
| CX-007 | 26/12/2026 | Tay không hoặc cầm dao có hoạt ảnh lăn. Nếu giữ ngắm khi lăn thì giữ góc ngắm. | “thiếu hoạt ảnh lăn mà không cầm đồ hay là cầm dao, rồi là khi lăn mà đang ngắm bắn thì vẫn ngắm bắn tiếp được chứ ko bị đẩy ra góc thứ 3” | [Phiếu súng](../demos/GD4-dua-sung-vao-game.md). | |
| CX-006 | 26/12/2026 | Súng và phụ kiện lấy từ menu Dev phải là vật phẩm thường. Người chơi lấy hai món riêng rồi tự lắp hoặc tháo ở phần chi tiết khẩu súng trong balo. | “mà sao đồ lấy từ menu dev lại ko phải như là 1 item bình thường ? sửa lại, cũng như là cái menu đồ súng đang bị nhiều vấn đề, tái tổ chức lại, đồ thì phải kiểu như là lấy được phụ kiện và súng ra thôi rồi mới tự lắp phụ kiện vào súng”. Vị trí lắp: “A. Trong balo, chọn khẩu súng → Phụ kiện (đề xuất)”. | [Phiếu tổ chức lại tab Súng](../demos/GD4.0-f4-sung-phu-kien.md). | |
| CX-005 | 26/12/2026 | Mỗi nhóm súng dùng một hình hộp đạn chung cho các cấp. Phân biệt cấp bằng màu. Bản triển khai áp màu lên nền và viền ô. | “tạo lại full icon cho đạn nữa, mỗi loại súng 1 hình đạn thay màu cấp độ là đc. thì 1 là thay màu của icon, 2 là thay viền các thứ.” | [Kiểm ảnh đạn trên Dev](../demos/GD4.0-do-suu-tam.md#kết-quả-trên-nhánh). | |

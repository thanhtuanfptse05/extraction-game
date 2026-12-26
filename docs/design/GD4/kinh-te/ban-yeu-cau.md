# Bản yêu cầu: Giá trị và mạng lưới đồ vật toàn game

Phỏng vấn Tuán 26/12/2026, 20:29 đến 20:41. Tuán xác nhận lúc 20:42. Kết quả và chỗ đã đổi so với bản này: `docs/tasks/GD4-kinh-te.md`.

## Mục tiêu
Một bảng số duy nhất cho giá trị của mọi món trong game, kèm mạng lưới cho thấy mỗi món lấy từ đâu và dùng vào đâu. Tuán nhìn được toàn cục, kéo một số là thấy món nào bị ảnh hưởng, và game dùng đúng bảng số đó.

## Phạm vi
1. **Trang web mạng lưới:** khoảng 430 món và phụ kiện súng. Bấm một món thấy giá, nguồn, công thức làm ra nó, món chế từ nó, tháo ra gì, NPC nào bán.
2. **Bảng điều chỉnh trên trang web:** chỉnh số chung (NPC bán gấp mấy lần, mức chênh giữa các bậc, chế rẻ hơn bao nhiêu...) và sửa riêng từng món.
3. **Nội dung để duyệt theo mã:** giá mọi món, hàng của năm NPC bán, công thức chế, vật liệu tháo ra, tỷ lệ hòm cấp 5 đến 7 tính lại.
4. **Menu dev trong game Dev:** một menu duy nhất để lấy và chỉnh mọi món; phần chỉnh súng của luồng "Cân bằng chỉ số súng" nằm trong menu này. Đợt này chỉ làm bản vẽ để duyệt.

## Ngoài phạm vi
- Nhiệm vụ, nâng cấp bàn, kinh nghiệm, cây kỹ năng: mạng lưới chừa sẵn chỗ, làm lượt sau. Tuán tự chọn món cho nhiệm vụ và nâng cấp.
- Game chính không bao giờ có menu dev.
- Chưa viết code trong game.

## Quyết định đã chốt
Đơn vị đo là "trận rẻ": số tiền lời của một trận sống sót khi đi đồ rẻ.

| Điều | Mức |
|---|---|
| Mất trọn bộ đồ cấp 4 | Khoảng 4 trận rẻ mới gỡ lại |
| Một món sưu tầm cấp 7 | Khoảng 10 trận rẻ |
| Mang đồ cấp 4 đi map khó, sống sót | Lời khoảng 4 đến 5 trận rẻ |
| Chế so với mua ở NPC | Thường rẻ hơn 1/4, có món tới 2/4 |
| Súng đắt nhất so với rẻ nhất cùng nhóm | 4 đến 6 lần |
| Nguồn tiền chính | Đồ sưu tầm trong hòm |
| Hòm cấp 7 có món cấp 7 | Khoảng 1 trong 10 hòm |

- **Cách tính giá:** công thức chung theo bậc và loại, món nào sửa tay thì giữ số sửa tay.
- **Bán hay tháo:** tùy món, có món nên tháo hẳn. Thẻ món ghi giá bán và danh sách vật liệu tháo ra, không quy vật liệu ra tiền.
- **Khi giá bị hở** (chế rồi bán có lãi): bảng vẫn cho lưu và báo đỏ; còn đỏ thì không đưa vào game chính.
- **Web và menu trong game** dùng chung một bảng số.

## Ràng buộc
Các luật đã khóa trong Nhật ký vẫn giữ: chỉ NPC linh tinh mua đồ; NPC bán giáp, đạn, đồ sửa giáp tới cấp 5; đồ chiến đấu, thuốc, đồ ăn trong trận chỉ ra từ xác địch; hòm chỉ ra đồ sưu tầm, vật liệu, tiền, đồ đặc biệt; chỉ súng cần bản vẽ. Riêng "bán gấp đôi giá mua lại" thành số mặc định, chỉnh được.

## Tiêu chí thành công
- Món nào cũng có giá, ít nhất một nguồn và một chỗ dùng hoặc bán.
- Không món nào báo đỏ với bộ số ban đầu.
- Phép thử trên máy tính ra gần đúng các mốc trong bảng trên.
- Kéo một số chung thì thấy ngay các món đổi theo.

## Giả định (Claude tự điền)
- Một trận rẻ lời 1.000 tiền. Bộ đồ cấp 4 khoảng 4.000, món sưu tầm cấp 7 khoảng 10.000.
- Bộ đồ cấp 4 gồm giáp, mũ, balo, túi đeo ngực, một khẩu súng tầm giá giữa, đạn và thuốc cho một trận.
- Tiền mỗi trận chia khoảng 6 phần đồ sưu tầm, 3 phần đồ từ xác, 1 phần khác.
- Phép tính map khó dựa trên 10 trận sống 6; tỷ lệ thật phải chơi thử mới biết.
- Số sửa trong game Dev được xuất ra và nạp vào trang web, và ngược lại. Bản lưu sau cùng thắng, có nút về bản gốc.
- Mọi số là số tạm, chỉnh khi chơi thử.

## Điểm còn mở và rủi ro
- "Có món nên tháo hẳn" dễ làm người mới bán nhầm vì thẻ món không ghi vật liệu đáng bao nhiêu. Cách giảm: chỉ một số ít món như vậy, và là món nhìn vào đoán được.
- Hòm cấp 7 chỉ 1 trong 10 có món cấp 7, nên đồ cấp 5 và 6 trong đó phải đủ ngon để mở không hụt hẫng.
- NPC bán dưới 2 lần giá mua lại thì các món chế rẻ hơn 2/4 bị hở ngay; bảng sẽ báo đỏ.

## Bước tiếp theo
Dựng trang web với bộ số đầu tiên, chạy phép thử, gửi Tuán duyệt theo mã. Sau đó vẽ menu dev.

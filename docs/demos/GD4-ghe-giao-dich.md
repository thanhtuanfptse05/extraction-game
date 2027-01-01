# Phiếu demo GĐ4-GHẾ: ngồi ghế để giao dịch ở quán rượu

- **Mã task:** GĐ4-GHẾ (Tuán giao 01/01/2027, 20:07)
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-p7oh2x`
- **Bản thiết kế:** [GD4-ghe-giao-dich.png](../design/GD4/GD4-ghe-giao-dich.png). Bảng giao dịch giữ nguyên [bản đã duyệt](../design/GD4/GD4.6-quan-ruou-pc.png).
- **Trạng thái:** Đã duyệt (Tuán chọn trên thẻ 01/01/2027, 20:10: “Duyệt, sửa luôn các chỗ nhỏ”; ghi ở D-181)

Lời Tuán: “bấm vào ngồi xuống ghế, nhân vật sẽ ngồi im trên ghế, nhưng người chơi vẫn di chuyển góc nhìn được, và nếu có người nữa ngồi xuống đối diện thì cả 2 sẽ hiện bảng trade”.

## Mục tiêu

Hai ghế đối diện đều có người thì bảng giao dịch mở cho cả hai; một người đứng dậy thì bảng đóng. Hiện nay bấm F ở bàn là bảng mở ngay khi mới có một người, không có ghế và cả quán chỉ có một điểm giao dịch.

## Cơ chế

| Trạng thái | Vào khi | Trong lúc đó | Ra khi |
|---|---|---|---|
| Ghế trống | Không ai ngồi | Người đứng gần thấy “Ngồi xuống”, hoặc “Ngồi đối diện {tên}” nếu ghế kia có người | Có người ngồi |
| Ngồi chờ | Bấm F (nút tương tác trên điện thoại) ở ghế trống | Ngồi im, cất súng, xoay góc nhìn được, thấy dòng chờ và nút Đứng dậy | Đứng dậy, hoặc ghế đối diện có người |
| Đang giao dịch | Hai ghế đối diện đều có người | Bảng mở cho cả hai, luật đồ, tiền, phí, đếm ngược như cũ | Một người Hủy, đứng dậy hoặc rời; giao dịch xong thì bảng trống trở lại |

- **Điều kiện ngồi** (server kiểm): còn sống, đứng gần ghế, ghế trống, chưa ngồi ghế nào, không mở màn khác, hồ sơ đã tải, không đang chuyển place, không còn đồ của phiên trước chưa trả, Roblox cho phép trao đổi. Không đạt thì báo lý do.
- **Hủy, đứng dậy, thoát, rớt mạng, chết, chuyển vào trận:** trả đồ cả hai bên (balo, rồi hòm nhận đồ), ghế trống, người còn lại ngồi chờ và được báo.
- **Đang ngồi không được:** đi, chạy, lăn, cúi, rút súng, dùng đồ.

Claude đề xuất, Tuán chưa nói: dùng cả 6 bàn; Hủy là đứng dậy; xong thì vẫn ngồi để đổi tiếp; chỉ F hoặc nút mới đứng dậy; hiện tên người đang chờ.

## Sẽ làm

- 12 ghế theo bảng tọa độ trong Config (6 bàn, mỗi bàn 2 ghế đẩu; ghế đã có sẵn trong map, không thêm model). Mỗi bàn một phiên riêng.
- Logic ghế thuần có test Lune; `TradeService` mở phiên khi đủ hai ghế, bỏ nhắc bấm ở bàn cũ.
- Máy người chơi: tư thế ngồi, khóa đi lại, camera không kéo thân quay theo, dòng chờ, nút Đứng dậy.

Các chỗ nhỏ sửa cùng đợt ([bảng rà](../design/GD4/ra-co-che-tuong-tac.md)):

- Giường: nhân vật nằm ngửa trên giường; F hoặc phím đi thì dậy, về chỗ đứng cũ.
- Thang máy, bàn chế tạo: đi ra xa thì bảng tự đóng.
- Cửa hàng, chữa trị, bảng nhiệm vụ, NPC khởi đầu, giường, thang máy, bàn chế: chưa dùng được thì hiện lý do.
- Chủ quán rượu: câu giải thích có thêm cách ngồi ghế.

## Không làm

Không đổi bảng giao dịch (chỉ bỏ dòng chờ cũ vì không còn cảnh một người mở bảng), phí, giới hạn chênh lệch. Không làm ghế quầy.

## Cách xem

1. Bản Studio hai người chơi, vào quán rượu, người thứ nhất bấm F ở một ghế: ngồi xuống, xoay chuột thấy góc nhìn đổi còn nhân vật ngồi yên, bảng chưa mở.
2. Người thứ hai bấm F ở ghế đối diện: cả hai cùng thấy bảng.
3. Đặt đồ rồi một người bấm Hủy: người đó đứng dậy, đồ trả đủ, người kia vẫn ngồi chờ.
4. Giao dịch trọn một lần, rồi đổi tiếp lần hai mà không phải đứng dậy.

## Tiêu chí đạt

- [ ] Ngồi một mình không thấy bảng; đủ hai người thì cả hai thấy bảng
- [ ] Nhân vật ngồi yên khi xoay góc nhìn, người khác thấy đang ngồi
- [ ] Hủy, thoát, rớt mạng ở mọi lúc: không mất, không nhân đôi đồ (có test)
- [ ] Hai bàn giao dịch cùng lúc không lẫn nhau
- [ ] Mỗi lần bị từ chối đều có lý do
- [ ] Tiếng Anh và tiếng Việt không tràn chữ; điện thoại dùng được
- [ ] Output Studio không có dòng đỏ, CI xanh

## Bổ sung: rà lại phòng riêng (Tuán báo 01/01/2027, 20:57)

Lời Tuán: “khi mở bảng trong phòng thì nó bị đẩy nút ra bảng, nút bị cắt mất 1 phần, rồi là các vấn đề khác nữa, xem kỹ lại các phần liên quan đến phòng riêng”.

Đã sửa:

- Bảng thang máy: nút Close nằm gọn trong khung, danh sách cuộn được, đi xa thì tự đóng.
- Vào phòng: đứng cách cửa 3 ô nên góc nhìn không bị ép vào tường.
- Chế độ Xây dựng: không nằm dưới thanh của Roblox, bấm đúng ô, hiện số lượng vật liệu. Trên điện thoại cột chọn đồ nằm bên phải. Bản vẽ GĐ4-nâng-phòng khung 3 đặt bên trái; đổi vì cột trái che mất ô của phòng.
- Giường: thanh nằm nghỉ không đè thanh dùng nhanh và nút cảm ứng; đang nằm thì không nâng phòng được.
- Nâng phòng: người đang đứng trong phòng được dời theo lưới mới, không kẹt vào tường.
- Giá treo trống: có nút treo bộ đang mặc.
- Nhắc bấm theo đúng ngôn ngữ đang chọn.
- Bảng chế và nâng bàn trên điện thoại: bố cục mới theo [bản vẽ](../design/GD4/GD4-che-tao-dien-thoai.png), Tuán duyệt trên thẻ 21:20 “Duyệt, làm luôn” (D-182).

- Chữ căn giữa (Tuán, 21:41: “tất cả các nút, thanh hiển thị chữ hay gì thì cũng phải căn chỉnh giữa trên dưới, trái phải”): chữ trong mọi ô phím (F, M, B, T...) nằm đúng giữa ô. Soát bằng `tools/ui/soat-can-chu.luau`.
- Điện thoại: tiêu đề bảng nhiệm vụ, sổ nhiệm vụ, giao dịch, chữa trị, cửa hàng và bàn chế không còn nằm dưới nút của Roblox.

Cách xem: vào phòng riêng, mở lần lượt thang máy, bàn chế, giường, giá treo và chế độ Xây dựng, trên máy tính rồi trên điện thoại. Không nút nào bị cắt, không bảng nào đè nút khác.

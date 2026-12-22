# Phiếu demo GĐ2.6: Bản vẽ UI căn cứ, phòng riêng, rương kho

- **Mã task:** GĐ2.6
- **Người làm:** Claude (luồng "Điều phối và triển khai GĐ2")
- **Nhánh:** `claude/gd2-ban-ve-ui`
- **Bản thiết kế đã duyệt:** chính là tám bảng trong `docs/design/GD2/` (Tuán duyệt 22/12)
- **Trạng thái:** Xong 22/12/2026 (đã merge vào main). Đã duyệt 22/12/2026 (Tuán chọn "Duyệt hết" trên thẻ duyệt: cả tám bảng, tám đề xuất, và túi ngực cùng đồ trong ngăn đi lên giá treo như balo)

## Mục tiêu
Vẽ mọi màn hình mới của GĐ2 để Tuán duyệt trước khi hai luồng làm dựng UI thật. Cùng bộ khung mẫu C và cùng màn túi đồ ba cột đã duyệt ở GĐ1.6.

## Sẽ làm
Tám bảng vẽ trong `docs/design/GD2/` (nguồn HTML trong `docs/design/GD2/nguon/`, dùng lại thư viện vẽ của GĐ1.6):
- **1a, 1b. Rương kho, hòm nhận đồ, thùng rác:** rương kho là cột 3 của màn ba cột, lưới ô cố định; hàng thẻ đổi giữa các rương, hòm nhận đồ, giá; dải thùng rác dưới cột 3; hộp hỏi lại trước khi xóa; hòm nhận đồ chỉ lấy ra; rương hết ô; tiếng Anh.
- **2a, 2b. Giá treo bộ đồ:** sáu ô (đội đầu, giáp thân, túi ngực, balo, súng 1, súng 2), đồ trong balo và túi ngực trên giá, nút "Mặc bộ này" đổi cả bộ; giá trống; tiếng Anh.
- **3a, 3b. Phòng riêng:** chế độ sắp xếp phòng (lưới 6 × 5, dời, xoay, chỗ đặt được và không); bảng thang máy (phòng vào được, mời người trong căn cứ); khách chỉ xem; giường; tiếng Anh.
- **4a, 4b. Căn cứ:** HUD ở căn cứ; gói khởi đầu ở NPC (nhận, đã nhận, thu lại đồ cũ); báo khi hiện ra; khu tập bắn không tốn đạn; bảng vào trận ở bãi xe.

## Đề xuất của Claude trong bản vẽ (duyệt cùng bản vẽ)
1. Thùng rác là một dải luôn nằm dưới cột 3 của màn túi đồ khi ở căn cứ, không phải một cái thùng đặt trong cảnh; luôn hỏi lại trước khi xóa; đồ khởi đầu xóa được, đồ nhiệm vụ không. Nút "Vứt" trên thẻ món đổi thành "Xóa" ở căn cứ.
2. Hàng thẻ ở cột 3 chỉ hiện các thứ trong tầm với. Rương kho không có nút "Lấy hết".
3. Giá treo: dao và ô an toàn không lên giá; đồ trong balo và trong các ngăn túi ngực thêm đi theo món đó lên giá.
4. Sắp xếp phòng bằng phím B, chỉ trong phòng mình; GĐ2 chỉ dời và xoay món có sẵn.
5. Lời mời hết khi chủ phòng rời căn cứ; chủ rời thì khách về sảnh.
6. Giường không chữa trạng thái xấu, không hồi đói khát.
7. Nhãn khu vực góc trên trái ở căn cứ; một báo ngắn mỗi lần hiện ra.
8. Bia tập bắn là khối xám có dấu trúng.

## Không làm trong task này
- Không dựng UI thật (hai luồng làm dựng sau khi bản vẽ được duyệt).
- Sơ đồ căn cứ nhìn từ trên xuống: luồng căn cứ đang vẽ, thêm vào bản 4 khi xong.
- Bản điện thoại: dùng đúng cách xếp của GĐ1.6 bản 1c (cột 1 và 2 chung một khung cuộn, bên phải là cột 3); chỉ vẽ riêng nếu Tuán muốn.

## File sẽ sửa
`docs/design/GD2/` (8 ảnh PNG và nguồn), `docs/demos/GD2.6-ban-ve-ui.md`.

## Cách xem (Tuán tự làm)
Mở tám ảnh trong `docs/design/GD2/` (hoặc trong thư mục Thiết kế GD2 của dự án). Mỗi bảng có số chú thích ở dưới; nhãn "Đề xuất" là chỗ Claude tự đề xuất.

## Tiêu chí đạt
- [ ] Tuán duyệt cả tám bảng, hoặc ghi chỗ cần sửa
- [ ] Mỗi bảng có bản tiếng Anh; chữ không tràn
- [ ] Không vẽ chữ vào ảnh món (chữ đều là chữ của UI, đi qua khóa chuỗi khi dựng)

## Câu hỏi cho Tuán
- Túi đeo ngực và đồ trong các ngăn nó thêm có đi theo lên giá treo như balo không? Đã chốt 22/12: có (Tuán chọn "Duyệt hết", phương án ghi rõ túi ngực đi lên giá cùng đồ trong ngăn).

# Phiếu demo GD4-nang-phong-sua-giap-ui: giao diện nâng phòng và sửa giáp tại bàn

- **Mã task:** GD4-nang-phong-sua-giap-ui (sổ tích hợp 05.04, 05.06; chỗ lệch L6 của lần rà soát 01/01)
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-omyn73`
- **Brief:** [cơ chế phòng riêng](../design/GD4/co-che-phong-rieng.md), mục 1 và 3
- **Bản thiết kế đã duyệt:** chưa duyệt. Bản vẽ: [ảnh](../design/GD4/GD4-nang-phong-sua-giap-ban-ve.png), [nguồn HTML](../design/GD4/nang-phong-sua-giap-ui.html)
- **Trạng thái:** Chờ duyệt (bản vẽ)

## Mục tiêu
Người chơi nâng được phòng riêng và sửa được giáp, mũ tại Bàn Trang Bị ngay trên giao diện. Luật và Remote đã có (`RoomUpgrade`, `BenchRepair`); hiện chưa có chỗ bấm.

## Sẽ làm
Sau khi bản vẽ được duyệt:
- **Thẻ phòng** ở đầu cột trái của chế độ Xây dựng: bậc hiện tại trên 5, thanh 5 bậc có dấu bậc 2 mở bàn cấp 2 và bậc 4 mở bàn cấp 3 (D-176), lưới sàn trước và sau, phí, số tiền đang có, nút Nâng phòng. Thiếu tiền: nút mờ, ghi số còn thiếu. Bậc 5: ghi đã tối đa.
- **Hộp xác nhận** trước khi trừ tiền.
- Trên điện thoại thẻ phòng thu gọn còn tên, bậc và nút có giá; chi tiết nằm trong hộp xác nhận.
- **Thẻ Sửa** cạnh thẻ Chế tạo ở màn Bàn Trang Bị: danh sách giáp và mũ bị hỏng đang mặc hoặc trong balo; bên phải là độ bền trước và sau, mức tụt độ bền tối đa, phí, nút Sửa. Trạng thái: không có món hỏng, giáp đã hỏng về 0, thiếu tiền.
- Chuỗi mới có đủ tiếng Anh và tiếng Việt qua `Text.get`.

## Không làm trong task này
- Không đổi luật, công thức phí hay số trong Config (đều là số tạm đang có).
- Không đổi danh sách công trình, dựng, dời, xoay, nâng bàn, thẻ Chế tạo.
- Không làm Bàn Nâng Cấp, rương 15 và 30 ô, phần dính Robux.

## File sẽ sửa
`src/Client/UI/BuildRoomScreen.luau`, `src/Client/UI/CraftScreen.luau`, một tệp UI mới cho thẻ Sửa, Controller gọi hai Remote, `src/Shared/Localization/`, `tests/`.

## Cách xem (Tuán tự làm)
1. Mở [ảnh bản vẽ](../design/GD4/GD4-nang-phong-sua-giap-ban-ve.png). Khung 1 và 3 là chế độ Xây dựng trên PC và điện thoại; khung 2 và 4 là thẻ Sửa; khung 5 và 6 là các trạng thái.
2. Nhãn cam "MỚI" chỉ phần thêm vào màn đã có; nhãn không có trong game.

## Bằng chứng đính trong PR
Ảnh bản vẽ. Sau khi dựng: ảnh Studio PC và điện thoại, tiếng Anh và tiếng Việt, so với bản vẽ.

## Giả thuyết cần thử (nếu có)
Người chơi có tự tìm thấy chỗ nâng phòng trong chế độ Xây dựng mà không cần chỉ không.

## Tiêu chí đạt
- [ ] Bản vẽ được Tuán duyệt
- [ ] Nâng phòng và sửa giáp làm được trên giao diện, đúng bản vẽ, PC và điện thoại
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán (nếu có)
- Duyệt bản vẽ này, hay cần sửa chỗ nào?

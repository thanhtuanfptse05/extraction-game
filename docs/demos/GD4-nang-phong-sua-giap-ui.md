# Phiếu demo GD4-nang-phong-sua-giap-ui: giao diện nâng phòng và sửa giáp tại bàn

- **Mã task:** GD4-nang-phong-sua-giap-ui (sổ tích hợp 05.04, 05.06; chỗ lệch L6 của lần rà soát 01/01)
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-omyn73`
- **Brief:** [cơ chế phòng riêng](../design/GD4/co-che-phong-rieng.md), mục 1 và 3
- **Bản thiết kế đã duyệt:** Tuán duyệt ngày 01/01/2027. Bản vẽ: [ảnh](../design/GD4/GD4-nang-phong-sua-giap-ban-ve.png), [nguồn HTML](../design/GD4/nang-phong-sua-giap-ui.html)
- **Trạng thái:** Đã duyệt (Tuán chọn trên thẻ ngày 01/01/2027: "Duyệt, dựng luôn", kèm "mở PR kèm ảnh so với bản vẽ và merge khi CI xanh")

## Mục tiêu
Người chơi nâng được phòng riêng và sửa được giáp, mũ tại Bàn Trang Bị ngay trên giao diện. Luật và Remote đã có (`RoomUpgrade`, `BenchRepair`); hiện chưa có chỗ bấm.

## Sẽ làm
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
`src/Client/UI/RoomUpgradeCard.luau` và `RepairPane.luau` (mới), `BuildRoomScreen.luau`, `CraftScreen.luau`; `RoomController.luau`, `CraftingController.luau`; `src/Shared/Util/RoomUpgrade.luau`, `BenchRepair.luau` (số liệu cho thẻ, có test); `RoomService.luau` (gửi số tiền cho chủ phòng), `CraftingService.luau` (gửi danh sách đồ hỏng); `Contracts/Remotes.luau` (trường tùy chọn, không tăng version); `src/Shared/Localization/`; `tests/`.

## Cách xem (Tuán tự làm)
1. Mở [ảnh bản vẽ](../design/GD4/GD4-nang-phong-sua-giap-ban-ve.png). Khung 1 và 3 là chế độ Xây dựng trên PC và điện thoại; khung 2 và 4 là thẻ Sửa; khung 5 và 6 là các trạng thái.
2. Nhãn cam "MỚI" chỉ phần thêm vào màn đã có; nhãn không có trong game.
3. Place căn cứ, Play, vào phòng riêng, bấm B: thẻ phòng nằm đầu cột trái. Đủ tiền thì nút vàng; bấm ra hộp xác nhận. Xác nhận: phòng rộng ra, chế độ Xây dựng mở lại trên lưới mới, đồ đã đặt giữ chỗ, tiền bị trừ một lần.
4. Mang giáp hay mũ bị hỏng tới Bàn Trang Bị, mở màn bàn, chọn thẻ Sửa: chọn món, xem độ bền trước và sau, bấm Sửa. Món rời danh sách, số dư giảm đúng phí.

## Bằng chứng đính trong PR
Ảnh bản vẽ. Sau khi dựng: ảnh Studio PC và điện thoại, tiếng Anh và tiếng Việt, so với bản vẽ.

## Giả thuyết cần thử (nếu có)
Người chơi có tự tìm thấy chỗ nâng phòng trong chế độ Xây dựng mà không cần chỉ không.

## Tiêu chí đạt
- [x] Bản vẽ được Tuán duyệt (01/01/2027)
- [x] Nâng phòng và sửa giáp làm được trên giao diện, PC 1280 × 720 và giả lập điện thoại 844 × 390 (Studio, 6eb02962). Chưa thử trên điện thoại thật.
- [x] Output Studio không có lỗi script; dòng đỏ duy nhất là Studio tự tải TexturePack bị từ chối (HTTP 429)
- [x] Đổi ngôn ngữ English và tiếng Việt: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Ảnh Studio và chỗ còn khác bản vẽ
Ảnh: [bang-chung/GD4-L6](bang-chung/GD4-L6/). Khác nhỏ: phí sửa nằm trên nút thay vì cùng hàng; nền thanh độ bền trong danh sách màu xám nhạt; chú thích cấp bàn nằm một dòng; tiêu đề "Structures", "Damaged gear" chữ to, không in hoa.

## Nguyên nhân gốc của lỗi tìm thấy khi chạy thử
Lượt Studio đầu (0f8ba82c): cột Xây dựng không thu nhỏ, tràn khỏi màn 1280 × 720 và 844 × 390. `render()` gọi `ClearAllChildren` trên hai khung, xóa luôn `UIScale` của chúng; lỗi có sẵn trên main, thẻ phòng làm nó lộ ra. Sửa bằng hàm xóa chừa `UIScale`. Chặn lặp lại: `tests/UiScaleClear.spec.luau` (đỏ trước khi sửa, xanh sau).

## Câu hỏi cho Tuán (nếu có)
- Không còn.

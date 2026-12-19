# Phiếu demo GĐ0.6: bộ khung UI mẫu C

- **Mã task:** GĐ0.6 (Kế hoạch triển khai cả game, mục 5)
- **Người làm:** Claude
- **Nhánh:** `claude/gd0-bo-khung-ui`
- **Bản thiết kế đã duyệt:** `docs/design/ui-kit/mau-C-ban-ve.png` (mẫu C, tổ hợp màu `K12 · O20 · V12 · N6 · X1`, Tuán chốt 19/12/2026 khi trả lời thẻ "Chốt bộ khung UI mẫu C": "K12 · O20 · V12 · N6 · X1 sửa thành màu này"; nguồn HTML `docs/design/ui-kit/mau-C-nguon.html`)
- **Trạng thái:** Đã duyệt. GĐ0 duyệt một lần cho cả giai đoạn (Tuán 19/12: "Bắt đầu tạo luồng, chia việc, triển khai GĐ0 đi"), phiếu này không dừng riêng.

## Mục tiêu
Có một bộ mảnh UI dùng chung theo mẫu C (bảng, nút, ô đồ, thanh, chữ), bấm được bằng chuột và bằng ngón tay, chữ đi qua khóa chuỗi. Từ GĐ1, mọi màn mới dựng từ các mảnh này để cả game cùng một kiểu.

## Sẽ làm
Mọi số lấy từ nguồn HTML của bản vẽ (đơn vị px của bản vẽ = offset Roblox ở `UIScale` 1). Bảng số đầy đủ: `docs/design/ui-kit/README.md`.

1. **Bảng số chung** `Kit/Tokens.luau` (logic thuần, test được bằng Lune): màu, cỡ, bo góc, độ dày viền, cỡ chữ, số chuyển động.
   - Khung `#FFF6D6 → #F6E3A6` (chuyển dọc, chữ trong khung `#2F2A26`, chữ phụ `#6A6055`), ô đồ `#FFFFFF`, viền `#4A5060`, màu nhấn `#FF4D4D`.
   - Nút chính `#7BE86A → #3FC23F`, nút phụ `#5CC8FF → #2F9BF0`, nút nguy hiểm `#FF7A6A → #EF4040`, nút trung tính `#F2F5FB → #CFD8E8`, nút bị khóa `#8793AD` chữ `#D5DBE8`.
   - Thanh máu `#FF4D4D`, thể lực `#FFD23C`, đói `#FF9A3C`, khát `#4FD0FF`, trọng lượng `#FFFFFF`; rãnh thanh màu viền.
   - Chữ Kanit (Creator Store, `rbxassetid://12187373592`): đậm 800 cho tiêu đề, nút, số; 600 cho chữ thường.
   - `TextSize` của Roblox là chiều cao một dòng, còn cỡ chữ của bản vẽ là cỡ chữ; một dòng Kanit cao 1,495 lần cỡ chữ, nên `TextSize` = px bản vẽ × 1,495 (chữ nút 18 thành 27). Đã so trong Studio ngày 19/12: chữ "Take" rộng 40 px, cao 26 px ở tỉ lệ 1, khớp bản vẽ (42 px theo số đo font).
2. **Bảng** `Kit/Panel`: nền chuyển màu, viền 3, bo 18, gờ dưới 5 màu viền, đệm 14; tiêu đề 19 có viền chữ, chữ phụ bên phải.
3. **Nút** `Kit/Button`: 4 loại (chính, phụ, nguy hiểm, trung tính) × 4 trạng thái (thường, rê chuột, đang nhấn, bị khóa). Cao 44, đệm ngang 18, bo 12, viền 3, gờ dưới 4, chữ 18. Rê chuột sáng hơn; đang nhấn thì nút lún xuống bằng gờ (trạng thái này không có trong bản vẽ, thêm để ngón tay thấy đã bấm). Ô phím tắt nhỏ (F) chỉ hiện khi có bàn phím. Rộng theo chữ (`AutomaticSize`), nên chữ dịch dài không bị cắt.
4. **Ô đồ** `Kit/Cell`: 62 × 62, bo 12, viền 3. Trạng thái: trống (nền tối trong), có đồ, có số chồng, rê chuột, đang chọn (viền đỏ 4), bị khóa (ổ khóa, mờ 50%). Vạch cấp 4 px ở chân ô, màu nhận qua tham số. Chữ góc trên trái (tên ô hay phím ô dùng nhanh). Chưa có icon nên ô hiện tên món (tạm) trong chỗ trống giữa chữ góc và số chồng, chữ tự thu nhỏ cho vừa; ô dùng nhanh 54 quá chật nên ẩn tên, chỉ còn phím, số chồng và vạch cấp.
5. **Thanh** `Kit/Bar`: cao 20, viền 3, bo 9, rãnh màu viền; icon và số bên phải tùy chọn.
6. **Chữ** `Kit/Label`: các cỡ tiêu đề lớn 34, tiêu đề 19 đến 22, chữ thường 15, chữ nhỏ 12 đến 13, số lớn 40; chữ trên cảnh game có viền chữ 2 và bóng đổ xuống. Chữ luôn qua `Text.get` và tự vẽ lại khi đổi ngôn ngữ.
7. **Co giãn** `Kit/Scale`: một `UIScale` theo chiều cao màn hình như các màn hiện có (chia 900, kẹp 0,8 đến 1,5); trên máy cảm ứng không thu nhỏ dưới 1, để chỗ bấm luôn từ 44 trở lên (số tạm, chỉnh ở GĐ6).
8. **Màn xem thử** `Kit/Preview` và `Controllers/KitPreviewController`: chỉ chạy trong Studio khi bật thuộc tính `KitPreview` của workspace. Bày các mảnh theo đúng bố cục bản vẽ (HUD trên cảnh giả, màn lục đồ ba bảng, các trạng thái nút và ô, màu và chữ) để đặt cạnh bản vẽ so từng chỗ. Cột nút đầu và các hàng ô bấm được thật. Theo bảng chia việc, màn này thuộc đợt 2; làm luôn ở đây vì nó là bằng chứng của các mảnh.
9. **Test Lune** `tests/UIKit.spec.luau`: màu và cỡ trong code khớp nguồn HTML của bản vẽ (test đọc thẳng tệp nguồn), loại nút nào cũng đủ 4 trạng thái, mọi chỗ bấm từ 44 trở lên, chọn trạng thái đúng (logic thuần trong `Kit/Style.luau`).

## Không làm trong task này
- Không đổi các màn chặng A (HUD trạng thái, ô dùng nhanh, lục đồ, tổng kết) sang mẫu C. Chúng giữ `UI/Theme.luau` cũ tới khi màn đó có bản vẽ riêng ở giai đoạn của nó (GĐ1 trở đi). GĐ0 gần như không đổi thứ người chơi thấy.
- Không icon vật phẩm (render 3D làm sau).
- Không bảng màu 7 bậc của vật phẩm (thiết kế chưa chốt màu). Ô nhận màu vạch qua tham số; màn xem thử dùng 5 màu ví dụ của bản vẽ.
- Không kéo thả, tách chồng, chọn giữa nhiều vật chứa (GĐ1.1).
- Không minimap, đồng hồ rút, thông báo nhặt đồ, nhắc phím (màn riêng, theo bản vẽ của từng giai đoạn).
- Không bố cục riêng cho điện thoại (GĐ6). Ở đây chỉ bảo đảm từng mảnh bấm được bằng ngón tay.
- Không hiệu ứng cửa sổ bật ra, thẻ lần lượt hiện (làm khi dựng màn đầu tiên dùng bộ khung).

## File sẽ sửa
- `src/Client/UI/Kit/` (mới): `Tokens.luau`, `Style.luau`, `Panel.luau`, `Button.luau`, `Cell.luau`, `Bar.luau`, `Label.luau`, `Scale.luau`, `Preview.luau`
- `src/Client/Controllers/KitPreviewController.luau` (mới)
- `src/Shared/Localization/Strings.luau` (thêm `common.take` "Lấy", `common.cancel` "Hủy": nút dùng chung, phím tắt hiện riêng trong ô nhỏ; `loot.safe_hint` chú thích hàng ô an toàn)
- `src/Shared/Util/Text.luau`, `docs/localization.md`: thuộc tính `DevLocale` chỉ có tác dụng trong Studio, ép ngôn ngữ khi chụp bằng Studio MCP (MCP không bấm được Player Emulator). Thêm sau lần chụp đầu.
- `tests/UIKit.spec.luau` (mới)
- `docs/design/ui-kit/` (mới): bản vẽ, nguồn HTML, `README.md` bảng số
- `docs/demos/GD0.6-bo-khung-ui.md`, `docs/DEVLOG.md` (thêm dòng)

## Cách xem (Tuán tự làm)
1. `git fetch`, `git checkout claude/gd0-bo-khung-ui`, bật `rojo serve`, nối Studio.
2. Trong Studio, ở thanh lệnh (Command Bar) khi chưa Play: `workspace:SetAttribute("KitPreview", true)`, rồi bấm Play.
3. Giữa màn hình hiện bảng xem thử. Mở `docs/design/ui-kit/mau-C-ban-ve.png` bên cạnh: nút, ô đồ, thanh, chữ phải cùng màu, cùng dáng.
4. Rê chuột lên nút và ô: sáng lên. Giữ chuột trên nút: nút lún xuống. Bấm một ô: viền đỏ chuyển sang ô đó. Nút bị khóa không phản ứng.
5. Test tab > Device: chọn một điện thoại, Play lại: chạm vào nút và ô được, ô phím tắt F ẩn.
6. Test tab > Player Emulator: đổi sang English rồi Tiếng Việt: chữ đổi theo, không tràn, nút giãn theo chữ dài. (Hoặc khi đang Play, ở thanh lệnh phía server: `workspace:SetAttribute("DevLocale", "vi-vn")`.) Ngôn ngữ thứ ba như Deutsch chỉ thấy được sau khi publish, vì trong Studio chưa có bản dịch tự động của Roblox: Studio sẽ hiện tiếng Anh.
7. Tắt: `workspace:SetAttribute("KitPreview", nil)`. Chơi bình thường: các màn chặng A y như trước.

## Bằng chứng đính trong PR
- Ảnh Studio màn xem thử đặt cạnh bản vẽ, ghi số các chỗ lệch đã sửa.
- Ảnh ba trạng thái nút (thường, rê, nhấn), ảnh màn xem thử bằng tiếng Anh và tiếng Việt. Ảnh trên khung điện thoại Tuán tự xem ở bước 5 (Studio MCP không bật được giả lập thiết bị).
- Output `lune run tests/run`, CI xanh.

## Tiêu chí đạt
- [ ] Màn xem thử cùng màu, cùng dáng với bản vẽ (chỗ lệch còn lại ghi rõ trong PR)
- [ ] Nút có đủ 4 trạng thái; bấm bằng chuột và chạm đều chạy
- [ ] Ô đồ có đủ trạng thái trống, có đồ, có số, rê chuột, đang chọn, bị khóa, vạch cấp
- [ ] Mọi chỗ bấm từ 44 px trở lên ở `UIScale` 1
- [ ] Chơi chặng A không thấy gì khác trước
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ tiếng Việt viết cứng
- [ ] CI xanh

# Phiếu demo A8: đói và khát

- **Mã task:** A8
- **Người làm:** Claude
- **Nhánh:** `claude/a8-doi-khat`
- **Bản thiết kế:** docs/design/A8/hud-doi-khat.png (chờ duyệt cùng phiếu)
- **Trạng thái:** Chờ duyệt (A8 nằm ngoài lần duyệt kế hoạch chặng A)

## Mục tiêu
Thêm đói và khát vào trận theo phần "Bổ sung: đói và khát" của Cơ chế cốt lõi, ở mức chạy được để chơi thử. Chi tiết từng món ăn để thiết kế sau.

## Chờ Tuán chốt trước (phiếu viết theo đề xuất)
1. "Dựng 2 khung" = 2 thanh chạy thật trong trận (đề xuất), không chỉ chừa chỗ.
2. Nhóm "đồ hồi thể lực" gộp vào nhóm "đồ ăn" (đề xuất).

## Sẽ làm
- Hai thanh đói và khát, tối đa 100, vào trận đầy, giảm dần theo thời gian. Server giữ số, máy người chơi chỉ hiện.
- Một thanh cạn: thể lực tốn gấp đôi khi chạy nhanh và lăn né. Cả hai cạn: mất máu dần, có thể chết vì đói khát (tính là chết, mất đồ như A7).
- Nhóm đồ ăn: mỗi món hồi một kiểu: đói và khát, khát và thể lực, hoặc chỉ thể lực. Dùng từ ô dùng nhanh như băng cá nhân (A6): mất thời gian, bị ngắt khi chạy nhanh, lăn, bắn, đổi vũ khí.
- Đồ ăn mẫu (thông số tạm): Đồ hộp (đói +40, khát +10, 3 giây, 0,4 kg), Chai nước (khát +40, thể lực +20, 2 giây, 0,5 kg), Nước tăng lực đổi sang nhóm đồ ăn (thể lực +40, như cũ). Thêm vào rương thường và rương trại.
- Bộ đồ mẫu thêm 2 đồ hộp và 2 chai nước; ô dùng nhanh 6 và 7 tự gán.
- HUD theo bản vẽ: 2 thanh mảnh dưới thể lực, icon hình khối (không phải chữ). Thanh cạn chuyển đỏ, nhãn nhỏ phía trên bảng báo tác dụng. Bảng thông tin món liệt kê đúng thứ món đó hồi.
- Hợp đồng v2: nhóm vật phẩm `stamina` đổi thành `food`; `ItemUse` thêm `hunger`, `thirst` (tùy chọn). Tăng `Contracts/Version`, ghi CHANGELOG, sửa `Data/` trong cùng PR.

## Thông số tạm (Config/Survival, chỉnh khi chơi thử)
- Đói cạn sau 15 phút, khát cạn sau 10 phút nếu không ăn uống (vòng ngày đêm là 12 phút).
- Cả hai cạn: mất 1 máu mỗi giây.

## Không làm trong task này
Đồ ăn hỏng, nấu ăn, nhiều loại đồ ăn, đói khát kéo sang trận sau (chặng A không lưu gì), âm thanh hay hiệu ứng màn hình khi đói.

## File sẽ sửa
`src/Shared/Contracts/Types.luau`, `Version.luau`, `docs/CHANGELOG-contracts.md`, `src/Shared/Data/Items.luau`, `LootTables.luau`, `Kit.luau`, `src/Shared/Config/Survival.luau` (mới), `src/Shared/Util/Survival.luau` (mới, logic thuần), `src/Server/Services/SurvivalService.luau` (mới), `ItemUseService.luau`, `src/Client/Controllers/MovementController.luau`, `StatusHudController.luau`, `src/Client/UI/StatusHud.luau`, `LootScreen.luau`, bảng chuỗi, `tests/`.

## Cách xem (Tuán tự làm)
1. `git checkout claude/a8-doi-khat`, `git pull`, bật Rojo, bấm Play.
2. Góc dưới trái có thêm 2 thanh mảnh đói và khát, đầy lúc vào trận, giảm chậm.
3. Bấm 6 (đồ hộp) và 7 (chai nước): thanh tăng theo đúng thông tin món trong màn balo.
4. Muốn thấy thanh cạn nhanh: đặt `drainTestMul` trong `Config/Survival` thành 20 rồi Play lại. Một thanh cạn thì nhãn cam hiện, chạy nhanh hết thể lực nhanh gấp đôi; cả hai cạn thì nhãn đỏ, máu tụt dần.

## Giả thuyết cần thử
- Đói khát có làm người chơi phải tính chuyện mang đồ ăn và rút sớm không, hay chỉ thêm việc phiền?

## Tiêu chí đạt
- [ ] Hai thanh giảm theo thời gian, đồ ăn hồi đúng
- [ ] Một thanh cạn: thể lực tốn gấp đôi; cả hai cạn: mất máu dần
- [ ] Bộ đồ mẫu có đồ hộp và chai nước ở ô 6, 7
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

# Phiếu demo A9: sửa theo bảng đối chiếu thông số

- **Mã task:** A9
- **Người làm:** Claude
- **Nhánh:** `claude/a9-sua-theo-doi-chieu` (đạn 120 một ô ở nhánh riêng `tuan/dan-120-mot-o`, vì `src/Shared/Data/` là vùng của Codex)
- **Brief:** không có
- **Bản thiết kế đã duyệt:** không đổi UI hay model (chỉ đổi chữ một dòng tổng kết)
- **Trạng thái:** Đã duyệt (Tuán, 16/12: "sửa lại như đề xuất", kèm 7 ý)

## Mục tiêu

Sửa các điểm Tuán chọn sau khi đọc tài liệu "Thông số và lựa chọn của bên triển khai".

## Sẽ làm

1. Đang xem đồ trong rương, xác thì đứng yên: không đi, không chạy, không lăn. Bấm Tab đóng màn là đi lại được.
2. Rương, xác: chỉ lần mở đầu tiên phải chờ 1,5 giây (lúc này mới bốc đồ theo bảng tỉ lệ, nên mỗi lần chơi ra đồ khác). Các lần sau mở ngay như một rương chứa đồ bình thường.
3. Mỗi kẻ địch nhìn lệch đôi chút: tầm nhìn và góc nhìn nhân ngẫu nhiên 0,9 đến 1,1 lúc sinh ra (thông số tạm trong `Config/Enemies`). Chi tiết từng loài làm khi thiết kế từng con.
4. Thể lực hồi chậm dần khi thấp: 8 mỗi giây lúc cạn, đổi dần tới 20 mỗi giây lúc đầy (thay hai nấc 20 và 8 ở ngưỡng 30%). Số tạm trong `Config/Movement`.
5. Chừa sẵn trường độ hiếm `rarity` (tùy chọn) trong kiểu vật phẩm. Chưa có bậc, chưa dùng.
6. Màn tổng kết chỉ tính giá trị đồ kiếm thêm so với lúc vào trận. Đồ mang vào không tính, kể cả đã dùng hết. Dòng chữ đổi thành "Giá trị đồ kiếm thêm".
7. Đạn: 120 viên một ô (trước là 60).

Giữ nguyên theo Tuán: hai điểm vào trận gần vòng rút (để thử rút nhanh), đồ dùng nhanh trừ ngay lúc bắt đầu dùng.

## Không làm trong task này

- Bậc độ hiếm, màu theo độ hiếm, tỉ lệ ra đồ theo độ hiếm.
- Chỉ số riêng từng loài địch.

## File sẽ sửa

`ContainerService`, `MovementController`, `EnemyService`, `InventoryService`, `RaidService`, `Config/Enemies`, `Config/Movement`, `Util/Stamina`, `Util/EnemySense`, `Util/Raid`, `Contracts/Types`, `Localization/Strings`, test tương ứng. Nhánh `tuan/`: `Data/Items` và `tests/Inventory.spec`.

## Cách xem (Tuán tự làm)

1. `git fetch`, `git checkout claude/a9-sua-theo-doi-chieu`, Rojo sync, Play.
2. Mở một rương: chờ 1,5 giây. Trong lúc màn đồ mở, giữ W, Shift, bấm Space: nhân vật đứng yên. Tab đóng, đi lại được.
3. Mở lại rương đó: màn đồ hiện ngay.
4. Chạy hết thể lực rồi đứng: thanh thể lực hồi chậm lúc đầu, nhanh dần khi gần đầy.
5. Rút ngay không nhặt gì: tổng kết ghi giá trị 0. Nhặt thêm vài món rồi rút: chỉ tính các món đó.

## Bằng chứng đính trong PR

Output Lune và CI; một lần Play trong Studio có ảnh màn tổng kết và Output.

## Giả thuyết cần thử (nếu có)

Đứng yên khi lục đồ làm việc lục đồ có cảm giác rủi ro hơn mà không khó chịu.

## Tiêu chí đạt

- [ ] Đang xem đồ thì không di chuyển được; đóng màn thì đi được.
- [ ] Mở lại rương, xác đã mở: không chờ.
- [ ] Rút tay trắng: giá trị 0.
- [ ] Thể lực hồi đổi dần, không nhảy nấc.
- [ ] Đạn xếp 120 một ô.
- [ ] Đổi ngôn ngữ sang English: dòng tổng kết không tràn.
- [ ] CI xanh.

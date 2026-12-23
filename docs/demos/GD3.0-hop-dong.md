# Phiếu demo GĐ3.0: Hợp đồng tổ chức trận PvE

- **Mã task:** GĐ3.0
- **Người làm:** Claude (luồng "Điều phối GĐ3")
- **Nhánh:** `claude/gd3-hop-dong`
- **Bản thiết kế đã duyệt:** không có UI hay model trong phiếu này; tên khóa chuỗi theo bản vẽ GĐ3.1
- **Trạng thái:** Đã duyệt (Tuán duyệt cả GĐ3 và chốt bản yêu cầu 23/12/2026; phiếu giai đoạn `docs/demos/GD3-to-chuc-tran-pve.md`)

## Mục tiêu
Chốt một lần mọi tên và kiểu mà hai luồng làm GĐ3 cùng dùng (tổ đội và bảng điều khiển; gục, cứu và đồng đội), và đường gửi thông tin trận từ server căn cứ sang server trận mà không đi qua máy người chơi, để hai luồng làm song song mà không sửa cùng một file.

## Sẽ làm
- `Types`: lựa chọn trận (map, mức độ, chế độ), luật vào của một mức, bảng map, tổ đội, lời mời, lỗi điều kiện, các dạng gửi về máy người chơi (tổ đội, lời mời, danh sách mời), thông tin trận, trạng thái đồng đội.
- `Remotes`: bảng điều khiển, chọn trận, sẵn sàng, mời, trả lời, rời, trao quyền trưởng (căn cứ); danh sách đồng đội, giữ để cứu, giữ để bỏ cuộc, xem đồng đội (trận). `NewRaid` giữ nguyên tên và tham số.
- `Attributes`: trạng thái gục và cứu trên nhân vật; tổ đội và trạng thái đồng đội trên Player.
- `Config/RaidMaps.catalog`: mức có và luật vào của từng map (TẠM). `Config/Places.ticket` (TẠM).
- `Util/RaidTicket` (logic thuần, có test) và `RaidTicketService`: căn cứ ghi một bản cho mỗi thành viên vào MemoryStore trước khi chuyển place; server trận đọc, kiểm lại, xóa, đặt tổ đội. Bản đầu tiên quyết trận của server; bản sai hay của trận khác thì người đó đi một mình và có dòng cảnh báo.

## Không làm trong task này
- Không có SquadService, DownService, bảng điều khiển hay màn gục: hai luồng làm dựng trên hợp đồng này.
- Không đổi luật nào của trận đi một mình; `RaidTicketService` chưa được Service nào gọi.
- Không thêm khóa chuỗi (luồng tổ đội thêm `squad.*`, luồng gục thêm `down.*`, `mate.*`, `watch.*`).

## File sẽ sửa
`src/Shared/Contracts/{Types,Remotes,Attributes}.luau`, `src/Shared/Config/{RaidMaps,Places}.luau`, `src/Shared/Util/RaidTicket.luau` (mới), `src/Server/Services/RaidTicketService.luau` (mới), `tests/RaidTicket.spec.luau` (mới), `docs/` (phiếu này, phiếu giai đoạn GĐ3, `CHANGELOG-contracts.md`, `TASKS.md`, `DEVLOG.md`).

## Cách xem (Tuán tự làm)
Không có gì để chơi. Đọc mục "v5, bổ sung - 2026-12-23" trong `docs/CHANGELOG-contracts.md`. Test: `lune run tests/run`.

## Giả thuyết cần thử
Không có (hợp đồng). Đường MemoryStore thử ở lượt chạy cuối đợt 2 trên game Dev, khi hai người vào cùng một trận.

## Tiêu chí đạt
- [x] Test Lune xanh, có test cho thông tin trận và bảng map
- [ ] CI xanh
- [x] Không đổi tên hay kiểu đã có (không tăng version)

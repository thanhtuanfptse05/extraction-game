# Phiếu demo GĐ3.3: Bảng điều khiển ở bãi xe

- **Mã task:** GĐ3.3
- **Người làm:** Claude (luồng "GĐ3 tổ đội và bảng điều khiển")
- **Nhánh:** mỗi PR một nhánh `claude/gd3-<việc>` từ `main`. Logic thuần: `claude/gd3-logic-to-doi`
- **Bản thiết kế đã duyệt:** bản vẽ GĐ3.1 bảng 1a (PC), 1b (điện thoại), 2 (sẵn sàng) trong `docs/design/GD3/`
- **Trạng thái:** Đã duyệt cùng cả GĐ3 (23/12/2026). Không dừng chờ.

## Mục tiêu
Bảng điều khiển thay bảng "Vào trận" hiện tại ở xe: chọn map, mức độ, chế độ; bước sẵn sàng; đưa cả tổ đội vào cùng một trận riêng, cùng một điểm vào. Đi một mình dùng đúng bảng này và chơi như GĐ2.

## Luật (nguồn)
- Chọn map, mức độ, chế độ trong bảng ở bãi xe; một mình cũng qua bảng này (D-002, D-003, D-013). Ba mức độ, mỗi map có mức nào tùy map; không mở khóa (D-014).
- Có bước sẵn sàng; phải đứng ở bãi xe mới sẵn sàng được, đi khỏi thì mất (D-013, Tuán 23/12).
- Mỗi tổ đội một trận riêng; cả tổ đội vào cùng một điểm (D-003, D-006). Không ai vào giữa trận (D-013).
- Server căn cứ gửi tổ đội, map, mức độ sang server trận; server trận không tin số liệu qua máy người chơi (phiếu GĐ3.0).
- PvP hiện nhưng khóa, ghi "Sắp có" (phiếu GĐ3). "Map thử" mức khó chỉ hiện ở game Dev (bản vẽ GĐ3.1, đề xuất 1).
- Chi tiết Claude tự quyết: `GD3-can-quyet-dinh.md`, mục T1, T3, T4, T8.

## Sẽ làm
1. **Logic thuần có test (PR đầu):** `Util/RaidPick` (map hiện theo game, mức độ map có, lựa chọn mặc định, đọc và kiểm lựa chọn client gửi, luật và số người tối đa của lựa chọn). Sẵn sàng và điều kiện bấm "Vào trận" nằm ở `Util/Squad` (phiếu GĐ3.2).
2. **Nối vào game:** `UI/RaidPanel` dựng lại theo bản vẽ 1a, 1b (ba cột PC, hai cột điện thoại; mọi trạng thái: một mình, trưởng chờ, thành viên sẵn sàng, chưa đủ điều kiện, map khó); `RaidGateController`, `RaidGateService` nhận Remote mới của GĐ3.0 (chọn trận, sẵn sàng, vào trận) và kiểm theo SYSTEMS-R02; `PlaceService` đưa cả tổ đội vào cùng một server riêng (một ReservedServerId cho cả tổ đội) và gửi thông tin trận theo đường server sang server của hợp đồng GĐ3.0; `Config/RaidMaps` thêm mức độ, số người tối đa, luật vào trận cho MAP08 (dễ) và map thử (khó, chỉ game Dev).

## Tiến độ
- PR 146 (logic thuần), PR 151 (server), PR UI: `UI/RaidPanel` (bảng), `UI/SquadInviteList`, `UI/SquadInviteCard`, `UI/SquadBits` (mảnh hình chung), `Util/SquadPanel` (nội dung bảng, có test), `Controllers/RaidGateController`, `Controllers/SquadInviteController`.
- Khác bản vẽ (luật thắng bản vẽ, ghi ở `GD3-can-quyet-dinh.md` T13, T14): giáp thân tối thiểu là dòng điều kiện riêng; điện thoại vẫn có nút Trao quyền trưởng.
- Thẻ tổ đội ở căn cứ (bản vẽ 2 mục 4): `UI/SquadChip`, dưới nhãn khu vực, báo ngắn dời xuống dưới thẻ (PR 155).
- Thử hai người 23/12 trên TJOL (main ed6f6c3, kho giả): mời, từ chối, hết hạn, nhận lời, bảng 2/2 trên điện thoại và PC, Sẵn sàng, Trao quyền trưởng, Rời tổ đội, báo ngắn dưới thẻ đều đạt; không dòng đỏ nào của code game. Sửa sau lượt đó: thẻ tổ đội trống (P2), danh sách mời không tự đóng khi đủ người, ✕ khó bấm, vùng chạm ✕ nhỏ hơn 44 (P3). Ảnh: thư mục chạy thử `gd3-hai-nguoi-20261223-1932`.

## Không làm trong task này
PvP (hàng chờ, đồng hồ): GĐ7. Map thứ hai. Đổi cách chọn điểm rút (luật tạm A23 thuộc luồng map).

## File sẽ sửa
`src/Shared/Util/RaidPick.luau`, `tests/RaidPick.spec.luau`; khi nối: `UI/RaidPanel`, `Controllers/RaidGateController`, `Services/RaidGateService`, `Services/PlaceService`, `Util/Travel`, `Config/Places`, `Config/RaidMaps` (phần mức độ), `Localization/Strings.luau` (khóa `squad.`).

## Cách xem (Tuán, một lần ở cuối GĐ3)
1. `lune run tests/run`: `RaidPick.spec` xanh.
2. Một mình ở game Dev: ra xe, bấm F, bảng điều khiển hiện "Map đầu tiên" mức Dễ, PvP khóa; bấm "Vào trận" vào MAP08 như GĐ2.
3. Hai người: thành viên bấm "Sẵn sàng" ở bãi xe; đi khỏi xe thì mất sẵn sàng; trưởng đổi mức độ thì thành viên sẵn sàng lại; trưởng bấm "Vào trận" thì cả hai vào cùng một trận, đứng cùng một điểm vào.
4. Rút về: cả hai ở bãi xe, vẫn còn tổ đội.

## Bằng chứng đính trong PR
Output test; khi nối: ảnh bảng điều khiển các trạng thái so với bản vẽ 1a, 1b, bản tiếng Anh.

## Giả thuyết cần thử
Người chơi có tự hiểu phải ra xe để chọn trận không.

## Tiêu chí đạt
- [ ] Cả tổ đội vào cùng một trận riêng, cùng điểm vào; người ngoài không vào được
- [ ] Đi một mình không khác GĐ2
- [ ] PvP khóa; map thử chỉ hiện ở game Dev
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

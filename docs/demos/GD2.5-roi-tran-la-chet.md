# Phiếu demo GĐ2.5: Rời trận tính là chết, 10 trận liên tiếp khớp nhật ký

- **Mã task:** GĐ2.5
- **Người làm:** Claude (luồng "GĐ2 căn cứ và vòng trận")
- **Nhánh:** `claude/gd2-roi-tran-la-chet` (đợt 3). PR đặt base vào `main`.
- **Bản thiết kế đã duyệt:** không có UI mới (báo "Bạn đã chết" dùng bản vẽ GĐ2.6-4b ô 3 của GĐ2.3).
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md` (Tuán xác nhận 22/12/2026). Làm ở đợt 3; không dừng chờ ở phiếu con.

## Mục tiêu
Rời trận bằng bất cứ cách nào khi trận chưa xong (bấm Leave, tắt game, rớt mạng, server trận sập, lỗi của game) đều tính là chết, và không vào lại được trận đang chạy. Có bằng chứng đồ không mất, không nhân đôi qua 10 trận liên tiếp.

## Nguồn
D-010, D-035, D-044, D-063, D-081; phiếu giai đoạn GĐ2 dòng GĐ2.5.

## Luật của thiết kế (giữ nguyên)
- Thoát giữa trận, rớt mạng, server sập giữa trận: tính là chết, mất đồ trừ dao và ô an toàn, quyền nhận gói khởi đầu bật lại (D-010, D-035, D-063).
- Lỗi phía game làm mất đồ không được trả lại (D-081).
- Không vào lại trận đang chạy (D-044).

## Đã có từ GĐ0, GĐ1, GĐ2.0 (phiếu này kiểm và thêm test, không làm lại)
- Hồ sơ có dấu `inRaid` đặt lúc bắt đầu trận; tải hồ sơ mà dấu còn là lần trước rời giữa trận: `Profile.resolveQuitInRaid` áp luật chết, ghi `lastRaid = "dead"`.
- Place trận chỉ nhận người trong server riêng; vào lại game là vào place căn cứ (place bắt đầu).
- Máu, đói, khát (GĐ2.3) và trạng thái xấu (GĐ1.4) bị xóa khỏi hồ sơ lúc vào trận, nên rời giữa trận thì về căn cứ đầy, không trạng thái.

## Cách hiểu của Claude (thiết kế chưa nói; làm theo cách này trừ khi Tuán nói khác)
1. Rời trận lúc đang đứng trong vòng rút mà đồng hồ chưa hết vẫn là chết.
2. Rời trận sau khi màn tổng kết đã hiện (đã rút hay đã chết) không đổi kết quả: trận đã xong.
3. "Khớp nhật ký" nghĩa là: đồ trên người lúc vào trận, cộng các dòng giao dịch của trận đó (nhặt, vứt, dùng, chết...), bằng đồ trên người lúc về căn cứ; không món nào có uid xuất hiện hai lần.

## Sẽ làm
1. Test Lune `tests/RaidSoak.spec.luau`: 10 trận liên tiếp mô phỏng bằng logic thuần (túi đồ, giao dịch, hồ sơ đóng gói và mở lại, luật chết), trộn rút, chết, thoát giữa trận; sau mỗi trận so đồ với nhật ký giao dịch và kiểm không trùng uid.
2. Test cho các lối rời trận: thoát khi đang rút, thoát sau tổng kết, thoát khi đang chuyển place (`beginTravel` rồi mất kết nối).
3. Dòng Output cuối mỗi trận ở server trận: số ô đồ, số món mang vào, mang ra, số dòng giao dịch; dòng Output khi tải hồ sơ ở căn cứ đã có số ô đồ. Dùng để so tay trên game Dev.
4. Thử trên game Dev (cần Tuán publish và chơi cùng): 10 trận liên tiếp từ xe, chép dòng Output; một trận rút dây mạng (tắt Wi-Fi) giữa trận rồi bật lại và vào game: về bãi xe, báo "Bạn đã chết".
5. Sửa nếu thấy lệch (theo skill bug-fix: test đỏ, sửa, test xanh).

## Không làm trong task này
- Lưu nhật ký giao dịch ra DataStore (GĐ7.4). Trả đồ khi lỗi game (D-081 nói không trả).
- Tổ đội rời trận (GĐ3).

## File sẽ sửa
`tests/RaidSoak.spec.luau` (mới), có thể `src/Server/Services/RaidService.luau` (dòng Output cuối trận), `docs/demos/bang-chung/GD2.5/` (Output 10 trận).

## Cách xem (Tuán tự làm, cuối đợt 3)
1. `lune run tests/run`: phần RaidSoak xanh.
2. Trên game Dev: vào 10 trận liên tiếp từ xe, mỗi trận nhặt vài món rồi rút hoặc chết. Mỗi lần về căn cứ, số ô đồ trong Output khớp với dòng cuối trận.
3. Vào trận, tắt Wi-Fi giữa trận khoảng 1 phút, bật lại, vào game: hiện ở bãi xe, báo "Bạn đã chết", đồ chỉ còn dao và ô an toàn, máu, đói, khát đầy.
4. Bấm Leave giữa trận rồi vào lại: như bước 3.

## Bằng chứng đính trong PR
Output test Lune; Output 10 trận trên game Dev (bảng đồ trước, sau, số dòng giao dịch).

## Tiêu chí đạt
- [ ] Rời trận bằng mọi cách khi trận chưa xong đều tính là chết; không vào lại trận đang chạy
- [ ] 10 trận liên tiếp: đồ trước và sau mỗi trận khớp nhật ký giao dịch, không món trùng
- [ ] Rút dây mạng giữa trận tính là chết
- [ ] Test Lune xanh; Output không có dòng đỏ; CI xanh

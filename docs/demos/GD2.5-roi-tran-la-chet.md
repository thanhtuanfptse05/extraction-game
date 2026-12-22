# Phiếu demo GĐ2.5: Rời trận tính là chết, 10 trận liên tiếp khớp nhật ký

- **Mã task:** GĐ2.5
- **Người làm:** Claude (luồng "GĐ2 căn cứ và vòng trận")
- **Nhánh:** `claude/gd2-roi-tran-la-chet` (đợt 3). PR đặt base vào `main`.
- **Bản thiết kế đã duyệt:** không có UI mới (báo "Bạn đã chết" dùng bản vẽ GĐ2.6-4b ô 3 của GĐ2.3).
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md` (Tuán xác nhận 22/12/2026). Làm ở đợt 3; không dừng chờ ở phiếu con.
- **Đóng giai đoạn (22/12):** code và test đã vào main (PR 98). Buổi thử trên game Dev còn để ngỏ: 10 trận, rút mạng, Leave. Việc này chờ Tuán publish. Xem mục "Kết quả".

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

## Chỗ đã sửa khi làm phiếu này
- **Server trận sập trong 5 phút đầu không tính là chết.** Nguyên nhân gốc: `DataService.raidStarted` chỉ bật cờ trong trận trong bộ nhớ; ProfileStore tự lưu mỗi 300 giây, nên sập trước lần lưu đó thì bản trong kho vẫn là "không trong trận" với túi đồ trước trận, người chơi giữ nguyên đồ mang vào. Lỗi chưa lên game chính. Sửa: luồng điều phối cho `raidStarted` và `raidEnded` lưu hồ sơ ngay (PR 90, 3921b87); `RaidService` ghi chỗ hiện ở căn cứ và máu, đói, khát trước rồi mới bật cờ, để lần lưu đó có đủ (về bãi xe, đầy máu).
- **Dòng Output cuối trận đếm thiếu giao dịch chết (P3, chạy thử Studio 22/12).** Nguyên nhân gốc: `RaidService.finish` đổi trạng thái sang "dead" trước khi chạy giao dịch chết, mà bộ đếm chỉ đếm khi đang "in_raid". Sửa: đếm giao dịch chết ngay trong `finish`.

## Cách hiểu của Claude (thiết kế chưa nói; làm theo cách này trừ khi Tuán nói khác)
1. Rời trận lúc đang đứng trong vòng rút mà đồng hồ chưa hết vẫn là chết.
2. Rời trận sau khi màn tổng kết đã hiện (đã rút hay đã chết) không đổi kết quả: trận đã xong.
3. "Khớp nhật ký" nghĩa là: đồ trên người lúc vào trận, cộng các dòng giao dịch của trận đó (nhặt, vứt, dùng, chết...), bằng đồ trên người lúc về căn cứ; không món nào có uid xuất hiện hai lần.

## Sẽ làm
1. Test Lune `tests/RaidSoak.spec.luau`: 10 trận liên tiếp chạy bằng đúng logic thuần của server (túi đồ, giao dịch, hồ sơ đóng gói và mở lại, luật chết), trộn 6 lần rút, 2 lần chết, 2 lần rời giữa trận; sau mỗi trận đồ lúc vào cộng nhật ký giao dịch bằng đồ lúc ra, đóng gói rồi mở lại giữ nguyên từng món, không uid nào nằm hai chỗ. Đã thử làm hỏng luật chết khi rời trận: test đỏ.
2. Test cho các lối rời trận: rời khi đang đứng trong vòng rút, rời sau khi đã rút (đang xem tổng kết), rớt mạng lúc đang chuyển từ căn cứ (trận chưa bắt đầu).
3. Dòng Output cuối mỗi trận ở server trận: "đồ trong trận: vào X món, ra Y món, N giao dịch"; dòng Output khi tải hồ sơ ở căn cứ đã có số ô đồ và số món. Dùng để so tay trên game Dev.
4. Thử trên game Dev (cần Tuán publish và chơi cùng): 10 trận liên tiếp từ xe, chép dòng Output; một trận rút dây mạng (tắt Wi-Fi) giữa trận rồi bật lại và vào game: về bãi xe, báo "Bạn đã chết".
5. Sửa nếu thấy lệch (theo skill bug-fix: test đỏ, sửa, test xanh).

## Không làm trong task này
- Lưu nhật ký giao dịch ra DataStore (GĐ7.4). Trả đồ khi lỗi game (D-081 nói không trả).
- Tổ đội rời trận (GĐ3).

## File sẽ sửa
`tests/RaidSoak.spec.luau` (mới), `src/Server/Services/RaidService.luau` (thứ tự ghi lúc vào trận, dòng Output cuối trận), `docs/demos/bang-chung/GD2.5/` (Output 10 trận, khi thử trên game Dev). `DataService` (lưu ngay) do luồng điều phối sửa ở PR 90.

## Cách xem (Tuán tự làm, cuối đợt 3)
1. `lune run tests/run`: phần RaidSoak xanh.
2. Trên game Dev: vào 10 trận liên tiếp từ xe, mỗi trận nhặt vài món rồi rút hoặc chết. Mỗi lần về căn cứ, số ô đồ trong Output khớp với dòng cuối trận.
3. Vào trận, tắt Wi-Fi giữa trận khoảng 1 phút, bật lại, vào game: hiện ở bãi xe, báo "Bạn đã chết", đồ chỉ còn dao và ô an toàn, máu, đói, khát đầy.
4. Bấm Leave giữa trận rồi vào lại: như bước 3.
5. Server trận sập: trong Studio, đặt `StudioUseRealData` ở Edit, Play place trận, vào trận rồi bấm Stop giữa trận; xóa thuộc tính, Play lại: Output "lần trước thoát giữa trận: tính là chết".

## Bằng chứng đính trong PR
Output test Lune; Output 10 trận trên game Dev (bảng đồ trước, sau, số dòng giao dịch).

## Tiêu chí đạt
- [ ] (Studio Stop đạt; Leave và rút mạng chờ game Dev) Rời trận bằng mọi cách khi trận chưa xong đều tính là chết; không vào lại trận đang chạy
- [ ] (test Lune đạt; trên game Dev chờ) 10 trận liên tiếp: đồ trước và sau mỗi trận khớp nhật ký giao dịch, không món trùng
- [ ] (chờ game Dev) Rút dây mạng giữa trận tính là chết
- [x] Test Lune xanh; Output không có dòng đỏ; CI xanh

## Kết quả (đóng GĐ2, 22/12/2026)
- `tests/RaidSoak.spec.luau` cho 10 trận khớp nhật ký giao dịch: xanh.
- Chạy thử Studio 22/12 với kho thật của game Dev, bước 5 (`docs/demos/bang-chung/GD2.1/chay-thu-2026-12-22.md`): Stop giữa trận rồi Play lại cho dòng Output "lần trước thoát giữa trận: tính là chết", đạt.
- Dòng cuối trận đếm thiếu giao dịch chết: đã sửa ở PR 98, trước khi merge.
- **Chờ Tuán publish game Dev** (không làm được trong Studio):
  - 10 trận liên tiếp, so số món với dòng cuối trận;
  - tắt mạng giữa trận;
  - bấm Leave giữa trận.
  Ảnh và Output sẽ vào `docs/demos/bang-chung/GD2.5/`. Lần vào đầu tiên trên hồ sơ Dev của tài khoản thử sẽ tính một lần chết, vì lần chạy thử còn để lại dấu "đang trong trận". Đó không phải lỗi.

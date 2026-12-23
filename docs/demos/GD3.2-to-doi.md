# Phiếu demo GĐ3.2: Tổ đội 2 người

- **Mã task:** GĐ3.2
- **Người làm:** Claude (luồng "GĐ3 tổ đội và bảng điều khiển")
- **Nhánh:** mỗi PR một nhánh `claude/gd3-<việc>` từ `main`. Logic thuần: `claude/gd3-logic-to-doi`
- **Bản thiết kế đã duyệt:** bản vẽ GĐ3.1 bảng 1a, 1b, 2 (`docs/design/GD3/`, phiếu `docs/demos/GD3.1-ban-ve-ui.md`)
- **Trạng thái:** Đã duyệt cùng cả GĐ3 (Tuán chốt bản yêu cầu 23/12/2026; phiếu giai đoạn và chia việc ở thư mục dự án `trien-khai/GD3/`). Không dừng chờ.

## Mục tiêu
Hai người lập tổ đội ở căn cứ: mời, nhận hay từ chối, rời, trao quyền trưởng; trưởng thoát thì quyền tự chuyển; bạn ở căn cứ khác nhận lời thì sang căn cứ của người mời; hết trận tổ đội giữ nguyên.

## Luật (nguồn)
- Tổ đội tối đa theo map và mức độ: dễ 2, thường và khó 3 (làm sau GĐ3). Mời từ bạn bè và người cùng căn cứ, chỉ mời tay (D-013). Lời mời hết hạn sau 30 giây (D-101).
- Trưởng quyết định, trao quyền được; trưởng thoát game, kể cả trong trận, thì quyền chuyển ngay (D-013, Tuán 23/12).
- Tên căn cứ dạng "Căn cứ" kèm một số, do game đặt. Bạn ở căn cứ khác nhận lời thì được chuyển sang căn cứ của người mời, và sau trận về cùng căn cứ với trưởng (D-013, Tuán 23/12).
- Hết trận tổ đội giữ nguyên. Người chết hoặc rút trước về căn cứ thì chờ đồng đội về mới vào trận mới; muốn đi một mình thì rời tổ đội (Tuán 23/12).
- Chi tiết Claude tự quyết: `trien-khai/GD3/GD3-can-quyet-dinh.md`, mục T1 đến T8.

## Sẽ làm
1. **Logic thuần có test (PR đầu):** `Util/Squad` (bản ghi một tổ đội: thêm, rời, trao quyền, quyền tự chuyển, sẵn sàng, vào trận, chờ đồng đội về), `Util/SquadInvites` (ai mời được ai, hết hạn 30 giây, nhận một lời thì bỏ các lời khác, dọn khi thoát game), `Config/Squad`.
2. **Nối vào game (sau khi gói lỗi nhỏ GĐ2 vào main và có hợp đồng GĐ3.0):** service tổ đội ở place căn cứ giữ bản ghi tổ đội qua các lần đổi server (MemoryStore), nhắn lời mời sang căn cứ khác (MessagingService), tên căn cứ "Căn cứ N", đưa bạn khác căn cứ sang khi nhận lời; danh sách mời (Bạn bè, Cùng căn cứ), thẻ lời mời (phím Y, N), thẻ tổ đội trong bảng điều khiển, các báo ngắn. Khóa chuỗi `squad.*` theo bảng khóa của phiếu GĐ3.1.

## Không làm trong task này
Tổ đội 3 người (chỉ để số trong Config), team căn cứ (clan), ghép người tự động, PvP.

## File sẽ sửa
`src/Shared/Util/Squad.luau`, `src/Shared/Util/SquadInvites.luau`, `src/Shared/Config/Squad.luau`, `tests/Squad.spec.luau`, `tests/SquadInvites.spec.luau`; khi nối: service, controller, UI mới của tổ đội và lời mời, `Localization/Strings.luau` (khóa `squad.`).

## Cách xem (Tuán, một lần ở cuối GĐ3)
1. `git checkout main`, `lune run tests/run`: các file `Squad.spec`, `SquadInvites.spec` xanh.
2. Hai tài khoản vào game Dev "Extraction Dev". Người A mở bảng điều khiển ở bãi xe, bấm chỗ trống, mời người B: B thấy thẻ lời mời có thanh đếm 30 giây.
3. B nhận lời: cả hai thấy tổ đội 2/2. A trao quyền trưởng cho B; B rời tổ đội; mời lại; A thoát game thì B thành trưởng.
4. B ở căn cứ khác (server khác) nhận lời thì được chuyển sang căn cứ của A.

## Bằng chứng đính trong PR
Output `lune run tests/run`; khi nối: ảnh bảng điều khiển với tổ đội 2 người, thẻ lời mời, bản tiếng Anh.

## Giả thuyết cần thử
Người chơi có tự hiểu phải ra xe để rủ bạn không.

## Tiêu chí đạt
- [ ] Hai người lập, rời, trao quyền trưởng; trưởng thoát thì quyền tự chuyển
- [ ] Lời mời hết hạn sau 30 giây; người trong trận, không mở game, đã có tổ đội thì không mời được
- [ ] Bạn ở căn cứ khác nhận lời thì sang đúng căn cứ của người mời
- [ ] Hết trận tổ đội còn nguyên; người về trước chưa vào trận mới được tới khi đồng đội về hoặc rời tổ đội
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

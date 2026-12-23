# Phiếu demo GĐ3.4: Điều kiện vào trận

- **Mã task:** GĐ3.4
- **Người làm:** Claude (luồng "GĐ3 tổ đội và bảng điều khiển")
- **Nhánh:** mỗi PR một nhánh `claude/gd3-<việc>` từ `main`. Logic thuần: `claude/gd3-logic-to-doi`
- **Bản thiết kế đã duyệt:** bản vẽ GĐ3.1 bảng 1a, 1b (ô "Điều kiện vào trận", khung đỏ "Chưa đủ điều kiện")
- **Trạng thái:** Đã duyệt cùng cả GĐ3 (23/12/2026). Không dừng chờ.

## Mục tiêu
Bảng điều khiển hiện điều kiện của map và mức độ đang chọn kèm số của chính mình, và nói rõ ai trong tổ đội thiếu gì. Một người thiếu thì cả tổ đội không vào được. Server kiểm lại lúc đưa vào trận.

## Luật (nguồn)
- Giới hạn trên về cấp: mọi giáp, đạn, đồ sửa giáp mang theo, cả ô an toàn (D-014, D-067). Giới hạn dưới chỉ xét giáp thân đang mặc; không mặc giáp là không đạt; mũ, đạn, đồ sửa giáp cấp thấp vẫn mang được (Tuán 23/12).
- Giá trị trang bị: giá NPC mua lại của súng, giáp, vật đội đầu, balo, túi đeo ngực, đèn (D-020, D-048, D-087). Sàn tính đồ đang mặc và cầm; trần tính mọi món của nhóm mang theo. Món mòn tính giá theo độ bền còn lại (D-020, Tuán 23/12). Trần và sàn tính riêng từng người.
- Map dễ chỉ có trần (D-014). Một người thiếu thì cả tổ đội không vào (D-013).
- Chi tiết Claude tự quyết: `GD3-can-quyet-dinh.md`, mục T9 đến T12. Mọi con số (trần, sàn, cấp của từng map, giá món mòn) là TẠM trong Config.

## Sẽ làm
1. **Logic thuần có test (PR đầu):** `Util/EntryRules`: giá món theo độ bền, giá trị đang mặc và mang theo, cấp cao nhất (dòng "Bạn: cấp N"), kiểm một người và cả tổ đội, mỗi lỗi ghi ai, luật nào, món nào, số. Số giá món mòn ở `Config/Squad.entry`.
2. **Nối vào game:** bảng điều khiển hiện ba dòng điều kiện (dấu xanh, đỏ, xám) và khung đỏ "Chưa đủ điều kiện" theo bản vẽ 1a; server căn cứ gửi kết quả kiểm cho cả tổ đội mỗi khi đồ hay lựa chọn đổi; lúc trưởng bấm "Vào trận" server kiểm lại từ túi đồ thật, không tin client.

## Không làm trong task này
Bộ lọc của PvP (GĐ7). Giá bán cho NPC (GĐ4 dùng chung công thức món mòn).

## File sẽ sửa
`src/Shared/Util/EntryRules.luau`, `src/Shared/Config/Squad.luau`, `tests/EntryRules.spec.luau`; khi nối: `UI/RaidPanel`, `Services/RaidGateService`, `Config/RaidMaps` (luật từng mức), `Localization/Strings.luau`.

## Cách xem (Tuán, một lần ở cuối GĐ3)
1. `lune run tests/run`: `EntryRules.spec` xanh.
2. Game Dev, MAP08 mức Dễ: mang giáp cấp cao hơn mức cho phép (hoặc để đạn cấp cao trong ô an toàn) thì dòng cấp đỏ, khung đỏ ghi đúng món, nút "Vào trận" mờ.
3. Mang thêm súng xịn trong balo cho vượt trần: dòng giá trị đỏ, ghi vượt bao nhiêu.
4. Map thử mức Khó: không mặc giáp thì thiếu giáp tối thiểu; mặc giáp mòn thì giá trị đang mặc thấp hơn.
5. Hai người: một người thiếu thì cả hai không vào được, thẻ người đó chuyển đỏ.

## Bằng chứng đính trong PR
Output test; khi nối: ảnh khung đỏ so với bản vẽ 1a, bản tiếng Anh.

## Giả thuyết cần thử
Khi không vào được vì thiếu điều kiện, người chơi có hiểu ngay phải đổi món gì không.

## Tiêu chí đạt
- [ ] Một người thiếu điều kiện thì cả tổ đội không vào được, bảng nói đúng ai thiếu gì
- [ ] Giới hạn trên xét cả ô an toàn; giới hạn dưới chỉ xét giáp thân đang mặc
- [ ] Trần, sàn tính riêng từng người; món mòn rẻ hơn
- [ ] Server kiểm lại lúc vào trận
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

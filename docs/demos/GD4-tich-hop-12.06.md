# 12.06 · **Cài đặt O** · Đổi độ nhạy, HUD, ngôn ngữ, phím và thử phím trùng. Vào lại kiểm tra lưu.

Codex · codex/tiep-quan-gd4-tich-hop · nền a52d698. Đã duyệt cơ chế theo [CX-025](../design/GD6/co-che-hud-cai-dat.md), CX-043, CX-059. [Sổ](../tasks/GD4-tich-hop.md). Bài học như 12.02 và L-20261231-test-d3ff.

Ghép từ 34fe1ce, giữ khung UI. Kiểm riêng ping 12 s, la bàn 1,2 s, nón ngắm 6°, phím O và 4 kênh âm. Kiểm EN/VI, kho giả. Không đổi thiết kế, không nạp asset hay publish.

## Codex kiểm theo CX-043 · f81b755

Studio nhấn O mở và đóng. Gửi SettingsSave, máy chủ giữ Ping P, loại phím P trùng và Space đã dùng. Chạy lại bản QA với bản chụp settings trong template giả, thấy [P] Đánh dấu, nhạc 45%. Reset về EN và Z. Hỗ trợ chọn ngôn ngữ Roblox. Sửa nút che minimap, giới hạn khung theo viewport và sửa khóa dịch động. [Ảnh EN](bang-chung/GD4-12.06/enB.jpg) · [Ảnh VI](bang-chung/GD4-12.06/viB.jpg).

Play cục bộ kho giả, 3 đường DataStore bị khóa, Stop và xóa bản thử. 891/891 Lune, StyLua, Selene, hai build, check-places, 1.614 khóa dịch đạt. [Bằng chứng](bang-chung/GD4-12.06/studio.json). Chưa duyệt trực tiếp.

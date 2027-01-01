# 12.05 · **Hỗ trợ ngắm** · Trên điện thoại thử giảm tốc và kéo nhẹ về thân, kiểm tra cách tường. PC không tự kéo.

Codex · codex/tiep-quan-gd4-tich-hop · nền a52d698. Đã duyệt cơ chế theo [CX-025](../design/GD6/co-che-hud-cai-dat.md), CX-043, CX-059. [Sổ](../tasks/GD4-tich-hop.md). Bài học như 12.02 và L-20261231-test-d3ff.

Ghép từ 34fe1ce, giữ khung UI. Kiểm riêng ping 12 s, la bàn 1,2 s, nón ngắm 6°, phím O và 4 kênh âm. Kiểm EN/VI, kho giả. Không đổi thiết kế, không nạp asset hay publish.

## Codex kiểm theo CX-043 · f81b755

Mô phỏng InputMode.touchOnly, thân lệch 0,8 stud cách 14 stud. Vuốt 2° còn 1,3°. Có kéo khi ngắm. PC, tắt hoặc cách tường giữ 2° và không kéo. Đã nối cò súng, chưa đo riêng bắn hông.

Play cục bộ kho giả, 3 đường DataStore bị khóa, Stop và xóa bản thử. 891/891 Lune, StyLua, Selene, hai build, check-places, 1.614 khóa dịch đạt. [Bằng chứng](bang-chung/GD4-12.05/studio.json). Chưa duyệt trực tiếp.

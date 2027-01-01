# 12.03 · **Ping Z** · Bấm đơn, đúp và chỉ vào địch. Chỉ đồng đội thấy, mỗi người một dấu và tự hết hạn.

Codex · codex/tiep-quan-gd4-tich-hop · nền a52d698. Đã duyệt cơ chế theo [CX-025](../design/GD6/co-che-hud-cai-dat.md), CX-043, CX-059. [Sổ](../tasks/GD4-tich-hop.md). Bài học như 12.02 và L-20261231-test-d3ff.

Ghép từ 34fe1ce, giữ khung UI. Kiểm riêng ping 12 s, la bàn 1,2 s, nón ngắm 6°, phím O và 4 kênh âm. Kiểm EN/VI, kho giả. Không đổi thiết kế, không nạp asset hay publish.

## Codex kiểm theo CX-043 · f81b755

Phím Z thật qua Studio sinh 1 dấu. InputActions thử đơn, đúp cách 130 ms và vật thử trong Enemies. Chỉ 1 dấu, sau 12 s không còn. Lune kiểm cùng đội, khác đội, thiếu và rỗng. Chưa thử hai máy.

Play cục bộ kho giả, 3 đường DataStore bị khóa, Stop và xóa bản thử. 891/891 Lune, StyLua, Selene, hai build, check-places, 1.614 khóa dịch đạt. [Bằng chứng](bang-chung/GD4-12.03/studio.json). Chưa duyệt trực tiếp.

# 12.07 · **Bốn kênh âm** · Kiểm tra thanh hiệu ứng, môi trường, UI và nhạc. Ghi thiếu asset nếu chưa có tiếng thật.

Codex · codex/tiep-quan-gd4-tich-hop · nền a52d698. Đã duyệt cơ chế theo [CX-025](../design/GD6/co-che-hud-cai-dat.md), CX-043, CX-059. [Sổ](../tasks/GD4-tich-hop.md). Bài học như 12.02 và L-20261231-test-d3ff.

Ghép từ 34fe1ce, giữ khung UI. Kiểm riêng ping 12 s, la bàn 1,2 s, nón ngắm 6°, phím O và 4 kênh âm. Kiểm EN/VI, kho giả. Không đổi thiết kế, không nạp asset hay publish.

## Codex kiểm theo CX-043 · f81b755

Kiểm giá trị sfx, ambient, ui, music sau khi đổi settings qua Remote và đọc lại từ SoundService. Cả 8 ID trong khung nguồn để trống, chưa thử âm nghe thực.

Play cục bộ kho giả, 3 đường DataStore bị khóa, Stop và xóa bản thử. 891/891 Lune, StyLua, Selene, hai build, check-places, 1.614 khóa dịch đạt. [Bằng chứng](bang-chung/GD4-12.07/studio.json). Chưa duyệt trực tiếp.

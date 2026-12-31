# 12.04 · **La bàn âm thanh** · Thử nguồn âm trước, sau, trái và phải trên điện thoại. PC không hiện.

Codex · codex/tiep-quan-gd4-tich-hop · nền a52d698. Đã duyệt cơ chế theo [CX-025](../design/GD6/co-che-hud-cai-dat.md), CX-043, CX-059. [Sổ](../tasks/GD4-tich-hop.md). Bài học như 12.02 và L-20261231-test-d3ff.

Ghép từ 34fe1ce, giữ khung UI. Kiểm riêng ping 12 s, la bàn 1,2 s, nón ngắm 6°, phím O và 4 kênh âm. Kiểm EN/VI, kho giả. Không đổi thiết kế, không nạp asset hay publish.

## Codex kiểm theo CX-043 · f81b755

Bắn thử qua WeaponService.fireGun có tín hiệu. Phát SoundCue 0°, ±60°, ±140° để đo cột 13, 5, 21 và hai mép 1, 25. Hết 1,2 giây ẩn. PC ẩn cả 5 ca. Chưa thử thiết bị thật.

Play cục bộ kho giả, 3 đường DataStore bị khóa, Stop và xóa bản thử. 891/891 Lune, StyLua, Selene, hai build, check-places, 1.614 khóa dịch đạt. [Bằng chứng](bang-chung/GD4-12.04/studio.json). Chưa duyệt trực tiếp.

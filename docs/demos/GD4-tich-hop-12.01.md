# 12.01 · Hướng trúng đạn
Codex · codex/tiep-quan-gd4-tich-hop · nhận từ 1e01f17 sau 11.05. [Sổ](../tasks/GD4-tich-hop.md) · Đã duyệt cơ chế theo CX-025 và tích hợp theo CX-043.
Bài L-20261223 theo miền workflow 474f 7d0c 0d39 d114 870b fb9a 4fc1, build 612d 23a6, systems 0bb5 d9ea 0f60 5b25 af7a 7738 83bd, ui f82d a344 effc 352c 63da 76fc, test 749b e358 3b5a.

## Phạm vi và cách xem
Nền có onHit, thiếu DamageDirection, HUD và Settings. Ghép [cơ chế](../design/GD6/co-che-hud-cai-dat.md) từ 34fe1ce, giữ khung, chưa làm mỹ thuật PR 189, menu O để 12.06. Trong raid kho giả, thử 4 hướng, xoay camera, đo cung đỏ và mũi tên mờ trong 1,8 giây TẠM, thử tắt. Không có chữ mới, kiểm EN/VI tại menu. Không đụng Dev.

## Codex kiểm theo CX-043
- P1–P6, G2 đạt cục bộ. Raid PlaceId 0, kho giả, thay ba đường DataStoreService bằng chặn 403 trong bản thử. Đòn thử từ MCP trừ máu nhưng không kích HUD, gửi Remote trực tiếp có hiện. Đã dùng script thử cùng luồng game gọi CombatService.strike, không dùng gửi trực tiếp làm bằng chứng.
- [Ảnh EN](bang-chung/GD4-12.01/en.jpg) · [VI trước khi đổi mặc định](bang-chung/GD4-12.01/studio.jpg) · [Số đo](bang-chung/GD4-12.01/studio.json). Nguồn lần lượt -Z, +X, +Z, -X cách 35 stud. Góc đầu 28,39°, 118,39°, -151,61°, -61,61°. Xoay phải 90° giảm từng góc 90° theo modulo 360. Mỗi cung 9 đoạn và mũi tên. Mờ rồi mất sau 1,811 s. Tắt trong SettingsController, 4 đòn trúng tiếp theo không thêm cung.
- Test đầu thiếu action settings, sau đó Keys thiếu phím cho action mới. Ghép Z/O từ nguồn. Mặc định en theo CX-057, giữ DevLocale và Text.setLanguage(nil) để theo Roblox. 882/882 Lune, StyLua, Selene 0 lỗi 0 cảnh báo, 2 build, check-places đạt, xuất 1.579 khóa. Không có tools/validate. TexturePack 429 theo DEV-02. Chưa đo điện thoại, chưa duyệt trực tiếp. Hoàn tác về 1e01f17.

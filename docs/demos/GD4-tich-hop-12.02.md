# 12.02 · Số sát thương
Codex · codex/tiep-quan-gd4-tich-hop · nhận và quay về 96f0e0a. [Sổ](../tasks/GD4-tich-hop.md) · Đã duyệt cơ chế [CX-025](../design/GD6/co-che-hud-cai-dat.md), tích hợp theo CX-043. Nguồn 34fe1ce. Bài học như [12.01](GD4-tich-hop-12.01.md), thêm L-20261231-test-744e.
## Phạm vi và cách xem
Nền thiếu DamageNumber. Thử đòn 20 vào thân, đầu và giáp 3. Đo màu, số máu, mờ 0,9 s TẠM, tắt showDamageNumbers. Không làm mỹ thuật, không publish.

## Kết quả Codex kiểm theo CX-043
Studio Play PC, raid PlaceId 0, StudioTestNoSave, kho giả và chặn cả 3 đường DataStoreService trong bản thử. Probe máy chủ gọi CombatService.strike trên bốn hình nộm riêng. [Ảnh cửa sổ Play](bang-chung/GD4-12.02/studio.jpg) · [Số đo](bang-chung/GD4-12.02/studio.json).

| Ca | Máu mất | Số và màu |
|---|---:|---|
| Thân không giáp | 20 | 20 trắng |
| Đầu không mũ | 30 | 30 vàng |
| Xuyên 3 gặp giáp 3 | 16 | 16 trắng |
| Xuyên 1 gặp giáp 3 | 7 | 7 xám |

MCP chụp thiếu BillboardGui. Quan sát cửa sổ Play thấy số xám khó đọc trên trời sáng, đã thêm viền tối mờ cùng chữ rồi chụp lại. CanQuery false, dọn sau 0,951–0,967 s. Tắt showDamageNumbers ở máy khách và lặp 4 đòn, tổng nhãn vẫn là 4, không còn neo. Chưa đo PvP, điện thoại thật và thao tác menu O.

P1–P6 và G2 đạt cục bộ. StyLua đạt, Selene 0 lỗi 0 cảnh báo. Lune 883/883 trong 108 file. Rojo raid và base mỗi bên 56 module Services, check-places đạt. Xuất 1.579 khóa. Không có tools/validate. Đã dừng Play và xóa QA1202, QA1202B. Dừng theo CX-058, chưa bắt đầu 12.03.

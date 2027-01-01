# 02.05 · Giáp và đạn

Cổng 1 theo CX-043 và [thiết kế đã duyệt](GD4-chinh-sung.md). [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `559c872`.

Theo [GĐ1.2](GD1.2-giap-dan.md), dùng bia thử trong bản trận đấu cục bộ, so trúng thân và đầu, đạn dưới, bằng và trên cấp, độ bền và giáp hỏng. Không ghi kho thật.

## 30/12/2026, 21:25 · Codex kiểm đạt theo CX-043

Studio PC, kho giả, dừng AI. Gọi CombatService.strike với bia Humanoid tạm, sát thương gốc 20, đạn súng trường lấy cấp từ danh mục. Đo máu thực và độ bền trước sau trên máy chủ. 12/12 kết quả khớp cấu hình hiện tại. Thông số cân bằng còn TẠM.

| Ca | Thân | Đầu | Độ bền mất |
|---|---:|---:|---:|
| Không giáp | 20 | 30 | 0 |
| Đạn 2 gặp giáp 3 | 11 | 16,5 | 8 |
| Cùng cấp 3 | 16 | 24 | 10 |
| Đạn 4 gặp giáp 3 | 20 | 30 | 12 |
| Đạn 2, còn 1 bền | 11 | 16,5 | 1 |
| Đạn 2, giáp hỏng | 20 | 30 | 0 |

[12 ca đo](bang-chung/GD4-02.05/studio.json). Không mô phỏng đường bay hoặc hai người. Không sửa mã game. Dùng cùng 807 bài và hai build đã kiểm ở 02.04.

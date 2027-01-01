# 02.04 · Thao tác súng

Cổng 1 theo CX-043 và [thiết kế đã duyệt](GD4-chinh-sung.md). [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `b679a07`.

Bổ sung theo CX-043, sửa nhịp tạo vệt phía client và thêm test hồi quy sau khi tái hiện 3/3 lần. Nối điều khiển từ a912573 cho căn cứ Dev và Studio theo quyền F4, giữ cơ chế khu tập của tài khoản thường. Thử Inspect, ngắm, bắn, nạp đạn với balo giả. So đầu nòng và hướng vệt. Nút cấp đạn của menu Dev đi cùng luồng cấp đồ nhóm 14.

## 30/12/2026, 21:24 · Codex kiểm đạt theo CX-043

Studio PC, M4A1 cấp trong kho giả ở khu tập căn cứ. Ghi tư thế và điểm bắt đầu vệt bằng mã đo trong bộ nhớ. Trước sửa ba lần bấm nhanh trừ 3 viên nhưng vẽ 6 vệt. Vòng lặp client bù cả khoảng nghỉ trước khi bóp cò. CombatMath.clientShotDue bắt đầu tính từ phát đầu và giới hạn bù khi giữ cò. Không sửa giới hạn bắn của máy chủ.

Sau sửa, phím I hiện Inspect, chuột phải hiện ngắm. Bắn thường, ngắm bắn và bắn thường lần nữa tạo 3 vệt, 30 → 27. R nạp về 30, dự trữ 60 → 57. Giữ cò thêm 9 viên còn 21, tổng 12 vệt. Cả 12 xuất phát tại đầu nòng và hướng tới điểm đích tính ở client. Chưa đo mạng nhiều người. 807/807 Lune, StyLua, Selene, hai build, check-places và 1.007 khóa đạt.

[Inspect](bang-chung/GD4-02.04/Inspect24.jpg) · [Nạp](bang-chung/GD4-02.04/Reload24.jpg) · [Trước và sau](bang-chung/GD4-02.04/studio.json)

# 03.01 · Thiết kế kho

Cổng 1 theo CX-043 và nguồn kinh tế GĐ4. [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `44d16d7`.

Đối chiếu CX-002 ở e3e3c7c với RoomObjects, bản vẽ GĐ2 và bằng chứng 01.04. Ghi rõ phần mới có thiết kế. Không giảm ô hồ sơ.

## Đạt phần đối chiếu · CX-043

Đã nhập [thiết kế](../design/GD4/kinh-te/ruong-kho.md) và lời duyệt CX-002 từ e3e3c7c. [Bản vẽ GĐ2](../design/GD2/GD2.6-1a-ruong-kho-pc.png) và HTML có nhiều ví dụ số ô. Số chốt theo CX-002.

| Nội dung | Đang chạy | Mục tiêu GĐ4 |
|---|---|---|
| Rương ban đầu | Một chest_basic 2 × 1, 30 ô TẠM | 15 ô, cùng diện tích |
| Xếp đồ | Một món hoặc chồng hợp lệ mỗi ô. Đầy thì từ chối | Giữ nguyên |
| Rương nâng cấp | Chưa có định nghĩa riêng | 30 ô, 2 × 1, chế mới hoặc nâng tại chỗ |
| Dữ liệu cũ | Stash dùng giới hạn của RoomObjects | Giữ ô 1–15, chuyển phần dư sang hòm nhận đúng một lần |

Đối chiếu RoomObjects, RoomService, Stash và kết quả Stash.spec trong 807/807 test. [Studio 01.04](GD4-tich-hop-01.04.md) đã cất, lấy, quay về phòng và tải lại 23 viên tại ô 9. Không chạy lại Studio vì chỉ nhập tài liệu.

Chỉ mới thiết kế phần chuyển dữ liệu, chế và nâng cấp. Các mốc e3e3c7c, d4d43b9 và d0cb29b vẫn dùng 30 ô TẠM. Chưa giảm sức chứa vì phải chuyển đồ trước. Cần duyệt bản vẽ menu trước khi dựng nút nâng cấp. Khi triển khai phải kiểm rương cũ đầy, tải lặp, giữ vị trí và thuộc tính đồ.

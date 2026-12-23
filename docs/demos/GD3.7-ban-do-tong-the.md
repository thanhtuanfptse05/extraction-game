# Phiếu demo GĐ3.7: bản đồ nhỏ và bản đồ lớn nhìn từ trên xuống

- **Mã task:** GĐ3.7
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-u4q1ek`
- **Bản thiết kế đã duyệt:** `docs/design/GD3-ban-do/` (BD-1 PC, BD-2 bản đồ nhỏ, BD-3 điện thoại), thay bản 9f, 9g
- **Trạng thái:** Đã duyệt (Tuán, 23/12/2026: "sửa cho phạm vi to hơn chút, tầm 20% rồi duyệt")

## Mục tiêu
Mở bản đồ thì thấy cả map Hồ Marlow như nhìn từ trên xuống; bản đồ nhỏ dùng cùng hình đó.

## Sẽ làm
- Ảnh tổng thể 2048 × 2048 dựng từ hồ sơ map (`docs/design/GD3-ban-do/nguon/dung-hinh.py`), cắt 4 ô 1024 vì Roblox thu ảnh to về 1024. Không có chữ trong ảnh.
- Bản đồ nhỏ: khung, cỡ, vị trí giữ nguyên; đường kính nhìn thấy 160 lên 192 stud; mũi tên trắng; chấm đỏ cho địch đang ở trong khung nhìn và không bị vật của map che (D-025).
- Bản đồ lớn: cạnh 780 trên PC, 296 trên điện thoại; tên khu đặt cạnh cụm nhà; phóng to gấp 2,5 lần bằng nút, lăn chuột hoặc chụm hai ngón, kéo để xem chỗ khác; điện thoại chỉ hiện tên khu khi phóng to.
- Chú thích chỉ liệt kê thứ có trên bản đồ đang xem.
- Tên map: Marlow Lake, bản tiếng Việt ghi Hồ Marlow (Tuán đổi tên 23/12).

## Không làm trong task này
Không sửa map. Không đánh dấu điểm trên bản đồ. Bản đồ của căn cứ giữ cách vẽ cũ.

## File sẽ sửa
`src/Client/UI/{MapMarks,MapScreen,Minimap}.luau`, `src/Client/Controllers/MinimapController.luau`, `src/Shared/Util/{MapZoom,MinimapShapes,RaidLayout}.luau`, `src/Shared/Config/{Hud,Map08}.luau`, `src/Shared/Localization/Strings.luau`, `tests/`.

## Cách xem (Tuán tự làm)
1. Vào trận Map1. Góc trên phải: bản đồ nhỏ thấy đường, nhà, cây quanh mình.
2. Nhìn thẳng một toán lính ở gần: có chấm đỏ. Quay lưng lại: chấm tắt.
3. Bấm M: thấy cả map, tên 17 khu, hai điểm rút đang mở.
4. Lăn chuột hoặc bấm +, rồi kéo: xem được chỗ khác, không kéo ra ngoài mép map.

## Tiêu chí đạt
- [ ] Mũi tên trên bản đồ đứng đúng chỗ so với đường, nhà trong game (thử ít nhất 3 nơi)
- [ ] Không có vạch hở giữa các ô ảnh
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English: chữ không tràn
- [ ] CI xanh

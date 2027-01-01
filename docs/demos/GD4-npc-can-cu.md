# Phiếu demo GD4-NPC: 11 NPC ở căn cứ

- **Mã task:** GD4-NPC
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-5oxwe0`
- **Bản thiết kế đã duyệt:** [bảng 11 NPC](../design/model/npc-can-cu.png), [khung NPC](../design/model/khung-npc.md)
- **Trạng thái:** Đã duyệt hình theo bảng 11 NPC (Tuán, 01/01/2027: “tạo thử hết đi”, rồi “duyệt”). Phần làm tiếp nêu sẵn trong lời gửi duyệt: bản nhẹ cho điện thoại, động tác đứng, đưa vào căn cứ.

## Mục tiêu
Mỗi NPC ở căn cứ là một người nhìn ra nghề, có động tác đứng, thay cho chỗ trống chỉ có biển tên.

## Sẽ làm
- 11 model, mỗi người tối đa 9.000 tam giác thân và 7.000 tam giác viền, một ảnh màu 1024, tách 6 phần để cử động.
- Động tác đứng riêng cho từng người; NPC khởi đầu giơ tay vẫy khi có người trong 14 stud.
- Tải 11 model lên Roblox. Phần đặt người vào căn cứ viết sẵn nhưng để tắt (`Config/Npcs.enabled`), vì Tuán còn thiết kế và chọn vị trí: “chỉ mới tải NPC lên thôi, về sau còn phải thiết kế, chọn vị trí cho chúng nữa” (01/01/2027, 22:19).

## Không làm trong task này
- Chọn vị trí, hướng đứng và chỗ bày quanh từng NPC; cấp quyền dùng model cho game Dev. Hai việc này làm ở bước sau.
- Chức năng của NPC sự kiện (GĐ8), đồ theo mùa, lời thoại, tên riêng, giọng nói.
- Va chạm với NPC: vẫn đi xuyên được như trước.
- Lính địch trong trận.

## File sẽ sửa
- `tools/models/npc/`, `assets/export/npc/`
- `src/Shared/Config/Npcs.luau`, `src/Shared/Util/NpcIdle.luau`, `src/Shared/Models/NpcParts.luau`, `src/Shared/Models/NpcIds.luau`
- `src/Server/Services/NpcModelService.luau`, `src/Client/Controllers/NpcController.luau`
- `src/Server/Services/BaseMapService.luau`, `src/Shared/Contracts/BaseMarkers.luau` (thêm thuộc tính hướng mặt)
- `tests/NpcIdle.spec.luau`, tài liệu thiết kế

## Cách xem (Tuán tự làm)
1. Xem ảnh và ảnh động trong PR, so với bảng đã duyệt.
2. Các bước sau đây để tới khi vị trí đã chốt và `Config/Npcs.enabled` đã bật: mở place căn cứ, bấm Play, đi qua quảng trường, chợ, khu y tế, quán rượu. Mỗi chỗ có biển tên phải có một người đứng quay mặt ra phía lối đi.
3. Lại gần NPC khởi đầu: NPC giơ tay vẫy; đi xa thì buông tay.
4. Bấm F ở từng quầy: cửa hàng, chữa trị và gói khởi đầu mở như trước.

## Giả thuyết cần thử
Người chơi mới tìm đúng quầy bằng cách nhìn người, chưa cần đọc biển tên.

## Tiêu chí đạt
- [ ] Nhận ra nghề của từng người khi đứng cách khoảng 30 stud
- [ ] Không NPC nào quay lưng ra lối đi, lún xuống đất hay lơ lửng
- [ ] Động tác không giật, đồ cầm không rời tay
- [ ] Điện thoại không tụt khung hình rõ rệt ở chợ
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

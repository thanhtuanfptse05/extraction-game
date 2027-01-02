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
- Tải 11 model lên Roblox. Lúc tải lên, phần đặt người vào căn cứ để tắt vì Tuán nói: “chỉ mới tải NPC lên thôi, về sau còn phải thiết kế, chọn vị trí cho chúng nữa” (01/01/2027, 22:19). Vị trí chốt ở D-213 nên `Config/Npcs.enabled` đã bật. Người chỉ hiện ở khối đã qua công cụ đặt NPC (có `TalkRange`).
- Cấp quyền Use 11 model cho game Dev và tài khoản Studio (Tuán, 02/01/2027, 07:35: “đồng ý cấp quyền 11 NPC”): đã xong 11/11.
- Chỗ đứng theo [bảng vị trí](../design/GD4/npc-vi-tri.jpg), cách 1 (Tuán chọn trên thẻ 02/01/2027, D-213): dời bốn quầy chợ, đặt 11 NPC, bục dưới chân và vùng chặn khách bằng `tools/base16/npc.luau`.
- Phím F chỉ hiện khi đứng trước quầy, trong 14 stud (TẠM) và nhìn vào NPC (D-211). Server kiểm cùng khoảng.

## Không làm trong task này
- Chạy công cụ đặt NPC trên place căn cứ online và Publish. Làm sau khi PR vào `main`, Tuán bấm Publish.
- Chức năng của NPC sự kiện (GĐ8): NPC đứng đúng chỗ nhưng chưa có phím F.
- Đồ theo mùa, lời thoại, tên riêng, giọng nói.
- Lính địch trong trận.

## File sẽ sửa
- `tools/models/npc/`, `assets/export/npc/`
- `src/Shared/Config/Npcs.luau`, `src/Shared/Util/NpcIdle.luau`, `src/Shared/Models/NpcParts.luau`, `src/Shared/Models/NpcIds.luau`
- `src/Server/Services/NpcModelService.luau`, `src/Client/Controllers/NpcController.luau`
- `src/Server/Services/BaseMapService.luau`, `src/Shared/Contracts/BaseMarkers.luau` (thêm thuộc tính hướng mặt)
- `src/Shared/Util/NpcTalk.luau`, `src/Client/Controllers/NpcTalkController.luau`, khoảng bấm trong `ShopService`, `MedicalService`, `StarterService`, `TradeService`
- `tools/base16/npc_places.luau`, `tools/base16/npc.luau`, `tools/base16/build.luau`
- `tests/NpcIdle.spec.luau`, `tests/NpcTalk.spec.luau`, tài liệu thiết kế

## Cách xem (Tuán tự làm)
1. Xem ảnh và ảnh động trong PR, so với bảng đã duyệt.
2. Các bước sau đây cần place căn cứ đã chạy `tools/base16/npc`: mở place căn cứ, bấm Play, đi qua quảng trường, chợ, khu y tế, quán rượu. Mỗi chỗ có biển tên phải có một người đứng quay mặt ra phía lối đi.
3. Lại gần NPC khởi đầu: NPC giơ tay vẫy; đi xa thì buông tay.
4. Bấm F ở từng quầy: cửa hàng, chữa trị và gói khởi đầu mở như trước.

## Giả thuyết cần thử
Người chơi mới tìm đúng quầy bằng cách nhìn người, chưa cần đọc biển tên.

## Tiêu chí đạt
- [ ] Nhận ra nghề của từng người khi đứng cách khoảng 30 stud
- [ ] Không NPC nào quay lưng ra lối đi, lún xuống đất hay lơ lửng
- [ ] Động tác không giật, đồ cầm không rời tay
- [ ] Điện thoại không tụt khung hình rõ rệt ở chợ
- [ ] Không đi vào được bên trong quầy; đứng sau hay ngang quầy thì không hiện F
- [ ] Nhìn vào NPC từ trước quầy thì hiện F, quay đi thì F tắt, không chớp
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Kết quả thử Studio, lượt 1 (02/01/2027, bản dựng trên máy, chưa có model NPC)
Chạy trên bản sao căn cứ 16B, một người chơi. Model chưa hiện vì tài khoản Studio và game Dev chưa được cấp quyền dùng.

| Việc thử | Kết quả |
|---|---|
| Công cụ đặt NPC trên bản sao căn cứ online 154 | Dời 8 quầy, đặt 11 NPC; chạy lại dời 0 quầy; `check-base-map` 0 lỗi |
| Chân từng NPC so với mặt bục hoặc mặt sàn | Khớp ở 10 chỗ; NPC sự kiện cao hơn sàn 0,05 stud |
| Đứng trước quầy, nhìn vào NPC | F hiện ở 10/10 chỗ có chức năng |
| Quay đi; đứng cách 18 stud; đứng sau NPC | F không hiện ở 10/10 chỗ |
| Đẩy nhân vật vào quầy từ ba phía, kèm một lần nhảy | Không vào được vùng chặn ở 11/11 chỗ. Ở quán rượu, cú nhảy do script đẩy mạnh hơn nhảy thật đã lên được nóc vùng chặn (cao 10), nên vùng chặn ngoài trời đã nâng lên cao 14 sau lượt này |
| Bấm F ở khoảng 12,5 đến 13,7 stud | 7 cửa hàng, khu chữa trị, gói khởi đầu mở; chủ quán hiện lời hướng dẫn |

Model, hướng mặt, động tác: xem lượt 2.

## Kết quả thử Studio, lượt 2 (02/01/2027, sau khi cấp quyền, có model)
Cùng bản sao căn cứ trên máy, một người chơi, giao diện máy tính.

| Việc thử | Kết quả |
|---|---|
| Nạp model | 11/11 model nạp đủ mảnh |
| Chân so với mặt bục hoặc mặt sàn | Thấp hơn 0,02 đến 0,05 stud, không lơ lửng |
| Hướng mặt và phần thấy được từ chỗ khách đứng | 11/11 quay về phía khách; NPC sau quầy thấy từ ngực trở lên |
| Động tác | NPC khởi đầu giơ tay vẫy; bốn NPC ở chợ đo 3 giây, mảnh dịch nhiều nhất 0,011 stud mỗi khung, không giật. NPC ở xa đứng yên đúng như thiết kế |
| Biển tên | Biển NPC nhu yếu phẩm bị mái quầy che mất chữ đầu. Đã kéo biển tên NPC 3 stud về phía người xem, thử trong Studio thấy đủ chữ |
| Vùng chặn cao 14 ở quán rượu | Nhảy kèm đẩy vào quầy: không vào được |
| Khung hình ở chợ, máy tính | 60 khung/giây khi có và khi ẩn NPC (chạm trần 60, nên chưa đo được phần dư) |
| Output | Không có lỗi từ NPC |

Chưa thử: điện thoại thật, xoay camera bằng chuột thật (góc nhìn do script đặt), hai người chơi, chốt chỉ hiện người ở khối có `TalkRange` (thêm sau lượt này), nhìn từ khoảng 30 stud.

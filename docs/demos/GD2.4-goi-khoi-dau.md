# Phiếu demo GĐ2.4: Gói khởi đầu và mác khóa

- **Mã task:** GĐ2.4
- **Người làm:** Claude (luồng "GĐ2 phòng riêng và rương kho")
- **Nhánh:** đợt 1 `claude/gd2-phong-kho-logic`; đợt 2 `claude/gd2-goi-khoi-dau`
- **Bản thiết kế đã duyệt:** bản vẽ GĐ2.6 bảng 4a, 4b (Tuán duyệt 22/12, `docs/design/GD2/`): bảng nhận gói ở NPC khởi đầu, báo trước số món khởi đầu cũ sẽ thu lại, trạng thái "Đã nhận". NPC là khối xám có tên (luồng căn cứ dựng).
- **Trạng thái:** Xong 22/12 (Đã duyệt cùng cả GĐ2 ngày 22/12; phiếu giai đoạn `docs/demos/GD2-can-cu-phong-kho.md`). Code ở PR 92, 96 (đã merge); bảng gói khởi đầu cao theo nội dung và vừa màn điện thoại ở PR 110. Ảnh `docs/demos/bang-chung/GD2.4/`, ghi chép trong `docs/demos/bang-chung/GD2.2/chay-thu-2026-12-22.md` (bước a, lần 2 bước a). Còn mở: xem mục "Còn lại khi đóng phiếu".

## Mục tiêu
Người mới và người vừa chết nhận gói khởi đầu ở NPC nhiệm vụ khởi đầu thay cho cách tạm của GĐ0.4 (tự phát bộ mẫu lúc vào trận). Đồ trong gói mang mác khóa; mỗi người chỉ có một bộ khởi đầu.

## Luật (nguồn)
- Nhận ở NPC nhiệm vụ khởi đầu. Đồ trong gói là đồ kém, mang mác khóa: không bán, không trao đổi được (D-012, D-015).
- Người mới có sẵn một lần nhận (D-051 G1). Sau đó là công tắc: chết thì bật, nhận thì tắt, chết nhiều lần không cộng dồn (D-012).
- Nhận gói mới thì game thu lại mọi món khởi đầu cũ ở mọi chỗ (trên người, rương kho, ô an toàn). Đồ khởi đầu không tháo ra vật liệu được (D-066).
- Đồ mác khóa mang vào trận được, không lục được từ xác người chơi; đồ khởi đầu chết thì mất hẳn (D-052, D-082).

## Sẽ làm

### Đợt 1: logic thuần có test (nhánh `claude/gd2-phong-kho-logic`)
- `Util/Starter`: thu lại mọi món mác khóa `starter` ở người (cả ô an toàn, ngăn dùng nhanh), mọi rương kho (dạng hồ sơ), mọi giá treo, hòm nhận đồ; thêm gói vào người, mọi món sinh ra đã mang mác khóa ngay từ đầu (không gộp với đồ thường); trả về số đã thu và số đã thêm để khai báo `tx:destroy`, `tx:create` trong giao dịch. `Starter.countOld` đếm trước số món cũ cho bảng nhận gói.
- Công tắc quyền nhận đã có ở `Util/Profile` (`starter.claim`, `takeStarterClaim`, `raidEnded`); test lại đủ các trường hợp.

### Đợt 2: nhận gói ở NPC
- `StarterService` (mới, chỉ chạy ở căn cứ): nhận `StarterClaim`, kiểm đang đứng gần NPC khởi đầu và quyền nhận đang bật; đóng rương đang mở (`ContainerService.close`) rồi chạy một giao dịch gồm người, mọi rương, mọi giá, hòm nhận đồ; xong thì tắt công tắc, ghi rương và giá vào hồ sơ, báo bằng `Notice`. Không xong thì công tắc giữ nguyên.
- Bỏ cách tạm của GĐ0.4 trong `InventoryService.prepareRaid` (luồng căn cứ giữ file đó; hai luồng thống nhất lúc bỏ).
- Màn nhận gói theo bảng 4b; số món sẽ thu lại lấy từ `Starter.countOld`.

## Cách làm Claude theo (thiết kế không nói; Tuán đổi được)
- **Gói tạm:** bộ mẫu hiện có `Data/Kit.luau` (súng mẫu, balo mẫu, dao, túi đeo ngực nhẹ, 90 viên đạn, 2 băng, 2 nước tăng lực, 2 đồ hộp, 2 chai nước, 1 đồng hồ cũ, 1 linh kiện), thêm mác khóa lúc phát. Đồ thật của gói làm ở vòng thiết kế map.
- **Món trang bị của gói:** món trang bị vào đúng ô của gói nếu trống, không thì ô cùng nhóm còn trống, không nữa thì vào balo như món thường (ví dụ đang đeo dao của mình thì dao của gói nằm trong balo). Món dùng được vào ngăn dùng nhanh còn trống, như bộ mẫu GĐ1.
- **Không vừa balo:** phần không vừa vào hòm nhận đồ trong phòng (bản vẽ 4a, đã duyệt), nên nhận gói không bao giờ thiếu chỗ.
- **"Mọi chỗ":** người (gồm ô an toàn, ngăn dùng nhanh), rương kho, giá treo và hòm nhận đồ.
- **Balo hay túi đeo ngực khởi đầu còn đồ của người chơi** (trên người hay trên giá): khi thu lại, đồ của người chơi dồn vào balo trên người sau khi đã nhận gói mới; không vừa thì vào hòm nhận đồ. Không món nào của người chơi mất.
- **Đạn trong băng của súng khởi đầu** là số viên, không phải món, nên không mang mác khóa; tháo băng (đổi cấp đạn) thì đạn ra thành đạn thường. Ảnh hưởng tới bán đồ ở GĐ4: ghi lại để xử lý khi làm mua bán.

## Không làm trong task này
- Chuỗi nhiệm vụ đầu, nhiệm vụ của NPC khởi đầu (GĐ4). Mua bán và trao đổi (nơi mác khóa chặn bán, chặn trao đổi) là GĐ4; trạm tách đồ (chặn tháo đồ khởi đầu) là GĐ4.
- Xác người chơi ở PvP (mác khóa không lục được) là GĐ7.

## File sẽ sửa
- Đợt 1: `src/Shared/Util/Starter.luau`, `tests/Starter.spec.luau`, phiếu này.
- Đợt 2: `src/Server/Services/StarterService.luau` (mới), `src/Client/Controllers/StarterController.luau`, `src/Client/UI/StarterPanel.luau` (mới), `src/Shared/Localization/Strings.luau` (khóa `starter.`, chỉ thêm), có thể `src/Shared/Data/Kit.luau` (nhánh `claude/gd2-*`).

## Cách xem (Tuán tự làm)
- Đợt 1 là việc thuần kỹ thuật: bằng chứng là test trong PR.
- Đợt 2: mở place căn cứ, Play với hồ sơ mới (Studio mặc định dùng kho giả, mỗi lần Play là hồ sơ mới): hiện cạnh NPC khởi đầu; bấm nhận: đủ đồ của gói, mở túi đồ thấy dấu khóa trên từng món; bấm lại: không nhận được nữa. Chết trong trận rồi về căn cứ (các bước đi trận theo tin nhắn cuối đợt), tới NPC nhận lại: dao cũ và mọi món khởi đầu cũ (cả món cất trong rương) biến mất, chỉ còn đúng một bộ.

## Bằng chứng đính trong PR
Output `lune run tests/run`, `luau-lsp analyze`, `stylua --check`, `selene`, hai lần `rojo build`, `lune run scripts/check-places`. Đợt 2: ảnh Play trong Studio, dòng nhật ký giao dịch `starter.claim`.

## Giả thuyết cần thử
- Người mới có hiểu phải tới NPC khởi đầu để nhận gói không, khi chưa có chuỗi nhiệm vụ đầu.

## Tiêu chí đạt
- [x] Test Lune xanh: mọi món của gói mang mác khóa; nhận gói mới thì món khởi đầu cũ ở mọi chỗ bị thu, đồ thường còn nguyên; đồ của người chơi trong balo khởi đầu không mất; không vừa balo thì vào hòm nhận đồ; công tắc bật khi chết, tắt khi nhận, không cộng dồn, rút không bật (CI của PR 92, 96)
- [x] Người mới hiện cạnh NPC khởi đầu, nhận được gói một lần (ảnh GD2.4/01, 06, 07: giao dịch `starter.claim` 15 chồng đồ)
- [ ] Chết rồi nhận lại: chỉ còn đúng một bộ khởi đầu: có test Lune, chưa thử trong Studio
- [ ] Vào trận không còn tự phát bộ mẫu: luồng căn cứ đã bỏ bộ mẫu GĐ0.4 (PR 94), chưa chụp riêng
- [x] Đổi ngôn ngữ sang English: bảng gói khởi đầu và nhắc "Starter guide / Talk" tiếng Anh, không tràn (bước j). Chưa thử ngôn ngữ thứ ba
- [x] Output Studio không có dòng đỏ từ code game, CI xanh

## Còn lại khi đóng phiếu
- Chưa thử trong Studio: gói tràn sang hòm nhận đồ khi người không đủ chỗ; chết rồi nhận lại; vào trận sau khi nhận gói. Thử ở game Dev cùng lượt chơi thử của Tuán.

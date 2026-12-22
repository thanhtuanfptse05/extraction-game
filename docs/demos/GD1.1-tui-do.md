# Phiếu demo GĐ1.1: Túi đồ đầy đủ

- **Mã task:** GĐ1.1
- **Người làm:** Claude (luồng "Triển khai GĐ1")
- **Nhánh:** `claude/gd1-tui-do` (đợt 1: logic thuần), các nhánh sau cho phần server và giao diện
- **Bản thiết kế đã duyệt:** bản vẽ GĐ1.6 1a, 1b, 1c (túi đồ và trang bị) và 2a, 2b (lục đồ), Tuán duyệt 19/12 với bộ màu 7 bậc trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng (`docs/design/GD1/`, PR 54). Khung ba cột và túi ngực: bản 1a, 1b, 1c, 2a, 2b, 3a, 3c, 6 vẽ lại, Tuán duyệt 20/12 (PR 76, nguồn số đo `docs/design/GD1/nguon/common.js`)
- **Trạng thái:** Đã duyệt (Tuán xác nhận bản yêu cầu GĐ1 ngày 19/12, một lần cho cả giai đoạn)

## Mục tiêu
Túi đồ có đủ mọi thao tác của thiết kế: kéo thả giữa ô balo, ô trang bị, ô an toàn và vật đang lục; tách chồng; chuyển nhanh; chọn giữa nhiều thứ lục được ở gần; vứt đồ gom vào rương đồ rơi.

## Sẽ làm
**Đợt 1 (nhánh này, logic thuần có test Lune):**
- `Util/InventoryMove`: kéo thả giữa bốn chỗ (ô balo, ô an toàn, ô trang bị, vật đang mở). Thả lên món cùng loại xếp chồng được thì gộp tới giới hạn chồng (đạn 120), phần thừa ở lại; thả lên món khác thì đổi chỗ, chỉ khi cả hai món hợp chỗ mới. Ô trang bị nhận đúng nhóm (2 ô súng như nhau, cận chiến, giáp thân, 1 ô đội đầu, balo). Ô an toàn 2 ô, không nhận món trang bị và đèn. Đổi hay tháo balo chỉ được khi mọi món vừa số ô mới (D-009, D-012, D-014, D-020, D-022, D-026, D-037, D-058).
- Tách chồng: người chơi chọn số lượng, chồng mới có mã riêng mới, nằm ở ô trống đầu tiên cùng chỗ (D-026).
- Chuyển nhanh (cách Claude hiểu, xem câu hỏi 1): từ vật đang mở vào người; từ người vào vật đang mở; không mở gì thì ô balo lên ô trang bị trống, không được thì vào ô an toàn; ô an toàn và ô trang bị về balo.
- `Util/DropChest`: đồ vứt trong bán kính 6 stud (TẠM, `Config/Inventory.dropChestRadius`) gom vào rương đồ rơi gần nhất, xa hơn thì tạo rương mới; mở balo ở gần thì thấy rương; rương hết đồ thì biến mất (D-026, D-030, D-051 G16).
- `Util/LootPick`: chọn giữa nhiều thứ lục được ở gần (vật chứa, xác, rương đồ rơi). Thứ tự TẠM: gần hướng nhìn nhất trước (lệch dưới 20 độ coi như cùng hướng), cùng hướng thì gần hơn trước; lăn chuột hay lướt thì quay vòng (D-026, D-051 G17).
- Test: mỗi luật một test, cộng một phép thử 2.000 thao tác ngẫu nhiên kiểm không mất, không nhân đôi, túi luôn hợp lệ, uid không trùng.

**Phần server (cùng nhánh, làm sớm vì luồng giáp, đạn cần rương đồ rơi):** Remote `MoveItem`, `SplitStack`, `QuickMove` ở server (kiểm kiểu, tần suất, đang mở đúng vật còn trong tầm, còn sống, đi qua `TransactionService.run`); rương đồ rơi thay cho đồ vứt từng món trên đất (khối xám tạm, tên "Rương đồ rơi", mở ngay không chờ, lấy hết thì biến mất); hai móc cho luồng khác: `ContainerService.newDrop(player)` (đồ thừa rơi ra rương đồ rơi trong một giao dịch khác, ví dụ đạn cũ khi thay đạn mà balo đầy, Tuán chọn trên thẻ của luồng giáp, đạn) và `ContainerService.addOnOpen(target, stacks, reason)` (đồ có sẵn trên xác, ví dụ giáp đã mòn của lính).

**Đợt 2 (nhánh `claude/gd1-tui-do-ui`, dựng theo bản vẽ đã duyệt):**
- Màn túi đồ một bố cục cho mọi chỗ (bản vẽ 1a, 2a): bảng trái là người mình (ô trang bị đội đầu, giáp thân, balo, cận chiến 79×62, hai ô súng 164×62; lưới balo 5 cột ô 62; dòng trọng lượng; ô an toàn 2 ô), bảng giữa là thông tin món đang chọn, bảng phải là vật đang lục hoặc chỗ vứt khi không mở gì. Hàng dùng nhanh 4 ô 54 ở đáy, dòng phím ở góc dưới trái.
- Ô đồ: vạch đáy và ô số cấp theo màu bậc (bậc 7 cầu vồng bằng UIGradient), số lượng hoặc độ bền ở góc dưới phải, mác khóa vàng. Khi kéo: ô nhận được có viền xanh, ô không nhận được mờ đi và có dấu cấm (bản vẽ 1c).
- Bảng thông tin (1b): tên, loại, các dòng cấp hoặc bậc, độ bền (có thanh), độ bền tối đa, đạn trong băng, số lượng, thời gian dùng, nặng, giá; nút theo chỗ món đang nằm (Lấy, Mặc, Trang bị, Cởi ra, Dùng, Tách, Vứt), nút bị khóa ghi lý do; hàng gán phím 4 đến 7 cho món dùng được.
- Kéo thả bằng chuột (kéo quá 6 px) và chạm (giữ 0,3 giây); nhấp đúp hoặc chạm hai lần là chuyển nhanh (không bao giờ vứt); Ctrl kéo hoặc nút Tách mở bảng tách (thanh trượt, nút trừ cộng giữ để lặp, ô gõ số, Enter xác nhận, Esc hủy). Tách vào ô chỉ định: `SplitStack` thêm hai tham số tùy chọn `to`, `toKey`.
- Lục đồ (2a, 2b): xác lính hiện hàng ô trang bị rồi balo; hàng thẻ các thứ lục được ở gần khi có từ hai thứ trở lên; Lấy hết; dải "balo hết ô"; rương đồ rơi ghi "Biến mất khi đã lấy hết"; mở balo ở gần rương đồ rơi thì rương hiện ngay ở bảng phải.
- Danh sách chọn vật lục cạnh tâm ngắm (đề xuất duyệt cùng bản vẽ): hiện khi có từ hai thứ trong tầm, dòng chọn sáng và có phím F, lăn chuột đổi dòng (lúc đó lăn chuột không phóng camera), chạm hay bấm một dòng thì mở thứ đó.
- Remote mới `UseItem { item }` để nút Dùng trong túi đồ dùng được món không nằm ở ô dùng nhanh (cùng đường dùng đồ với ô dùng nhanh).
- Xem trước sửa giáp (bản vẽ 1b khung 5, nhánh `claude/gd1-xem-truoc-sua-giap` xếp trên PR đồ sửa giáp của luồng giáp): chọn đồ sửa thì bảng thông tin ghi "Giáp thân cấp 4  20 / 60 → 57 / 57" và "Độ bền tối đa −3", hoặc "Không sửa được" kèm lý do và nút Dùng bị khóa. Số lấy đúng phép tính của server (`Util/RepairKit`, `Util/Armor`); đồ sửa nằm trong balo thì xem trước theo món server sẽ dùng (cùng loại còn ít điểm nhất).
- Ô dùng nhanh trên màn chơi (phím 4 đến 7) theo bản vẽ 3a: ô đồ của bộ khung cỡ 54, số phím góc trên trái, ảnh món, số còn trong balo (hết thì 0 và mờ); chạm để dùng trên máy cảm ứng. Ô đồ hiện ảnh món khi luồng model đã tải icon lên Roblox, chưa có thì hiện tên ngắn.
- Sửa sau buổi chơi thử 20/12 (P3): trọng lượng và ô an toàn cố định ở đáy bảng trái, chỉ trang bị và lưới balo cuộn; HUD trận ẩn khi đang mở balo hay màn khác (bản vẽ 1a không có HUD phía sau); ô đồ báo độ bền dưới 25% (số cam) và hết độ bền (số đỏ, vết nứt) theo bản vẽ 1b khung 1; thanh chờ mở thùng và dùng đồ theo bản vẽ 2b khung 3 (khung kem, thanh xanh).
- Logic thuần màn túi đồ `Util/BagView` (ô hiện gì, dòng thông tin, nút nào bật và lý do, kéo được vào đâu) có test Lune.

**Ngăn dùng nhanh chứa đồ thật và túi đeo ngực (nhánh `claude/gd1-o-dung-nhanh`, hợp đồng v5):** Tuán chọn 20/12 trên thẻ "Ô dùng nhanh giữ đồ theo cách nào?": ô chứa riêng, thêm chỗ ngoài balo. Đúng D-084 đến D-087 của Bản thiết kế hợp nhất (kế hoạch mục GĐ1.1 đã có túi đeo ngực).
- Mỗi ô dùng nhanh là một ngăn chứa đồ thật như ô balo: kéo món vào thì món rời balo, nằm hẳn ở ngăn; ngăn nhận mọi món, một món một ô, xếp chồng như balo (D-085); tính vào trọng lượng; chết thì mất như ô balo (D-087 T5). Phím dùng món trong ngăn của phím đó, dùng hết thì ngăn trống; phím vào món không dùng được thì không làm gì (T8). Thay đạn lấy cả đạn trong ngăn (thiết kế mục 3), balo trước rồi ngăn (thứ tự TẠM).
- Không đeo túi đeo ngực: 4 ô cố định (TẠM, D-086, giữ đúng bản vẽ 4 ô phím 4 đến 7). Túi đeo ngực là món trang bị có ô riêng, có bậc, không độ bền, không cộng sức mang, không hiện trên nhân vật, ô an toàn không nhận; thêm 1 đến 3 ngăn (TẠM), tối đa 7 ngăn (phím 4 đến 0). Tháo hay đổi sang túi ít ngăn hơn: đồ ở ngăn thừa tự sang ô balo trống, không đủ ô trống thì không cho (T7).
- Chuyển nhanh thêm: món dùng được trong balo vào ngăn trống trước ô an toàn; món ở ngăn về balo.
- Bộ đồ mẫu đặt sẵn một chồng mỗi loại món dùng được vào ngăn trống. Nhặt đồ không tự vào ngăn (TẠM).
- Hồ sơ lên bản 3: phím tắt cũ bị xóa (đồ vẫn trong balo, không mất món).
- Màn balo: ngăn dùng nhanh là ô đồ thật, kéo vào, kéo ra, tách, vứt như ô balo. Thanh dùng nhanh trên màn chơi hiện đúng chồng trong ngăn với số của chồng đó. (Hàng nút "Cho vào ô" đã bỏ, xem mục khung ba cột.)
- Ô túi đeo ngực có ở khung ba cột (bản 6). Ba túi mẫu vào game ở nhánh `claude/gd1-tui-nguc-loot` (TẠM để chơi thử): túi nhẹ (1 ngăn) trong rương thường và đeo sẵn trong bộ đồ mẫu, túi vừa (2 ngăn) và túi nặng (3 ngăn) trong rương trại lớn.

**Màn túi đồ ba cột (nhánh `claude/gd1-tui-do-ba-cot`, xếp trên `claude/gd1-xem-truoc-sua-giap`):** Tuán ngày 20/12 đổi bố cục thành ba cột, chọn phương án A, vẽ lại cột 1, rồi duyệt các bản vẽ lại. Số đo theo màn 1600 × 900 ở UIScale 1.
- Ba bảng rộng 370, 474, 420, cách nhau 14, cách đỉnh 100, nằm giữa màn, cùng cao.
- Cột 1, trang bị mặc trên người: lưới ô 110 khe 6; đội đầu ở hàng 1 giữa, giáp thân hàng 2 giữa; súng 1 (226 × 110) hàng 3 bên trái, dao bên phải; súng 2 hàng 4. Thanh trọng lượng ở chân cột.
- Cột 2, ba khu có tiêu đề và số đếm, ngăn nhau bằng vạch 2 px: túi ngực (ô túi 100 và lưới ngăn 4 cột, phím 4 đến 7 rồi 8, 9, 0); balo (ô balo 100 và lưới 5 cột, cả cột cuộn khi balo to); ô an toàn (hình hộp và 2 ô). Mọi ngăn là ô trắng như nhau; ngăn trống hiện số phím to màu xám ở giữa, ngăn có đồ hiện số phím nhỏ ở góc trên phải.
- Cột 3: vật đang lục, hoặc chỗ vứt khi không mở gì. Trang bị của xác là hàng ô gọn 62 (đội đầu, giáp, túi ngực, balo, cận chiến), hai súng ở hàng dưới.
- Bảng thông tin giữa bỏ, thay bằng thẻ món rộng 296 mở cạnh ô vừa bấm, có mũi nhọn chỉ vào ô: món ở cột 1, 2 mở sang phải, món ở cột 3 mở sang trái, tràn màn thì lật bên. Bấm ra ngoài thẻ hoặc Esc thì thẻ đóng. Ô bị cuộn khuất thì thẻ ẩn.
- Bỏ hàng ngăn dùng nhanh ở đáy màn túi đồ và hàng nút "Cho vào ô" trên thẻ món (Tuán 20/12: "muốn dùng nhanh phải kéo đồ ở dưới vào ô của túi ngực").
- Cho món vào ngăn: kéo từ balo hay từ vật đang lục thả vào ngăn (ngăn nhận được sáng viền xanh; thả lên ngăn có đồ thì gộp hay đổi chỗ như ô balo; kéo từ ngăn xuống balo là cất lại). Nhấp đúp khi không mở gì: món dùng được (đồ y tế, ăn uống, đồ sửa giáp, đèn cầm tay; đạn không tính) vào ngăn trống đầu tiên theo phím 4, 5, 6, 7, 8, 9, 0; hết ngăn trống thì món nằm yên và báo "Ngăn dùng nhanh đã đầy". Món khác giữ luật cũ (ô trang bị trống, rồi ô an toàn). Nhấp đúp món trong ngăn thì về ô balo trống đầu tiên, balo đầy thì không làm gì. Đang lục thì nhấp đúp vẫn chuyển giữa mình và vật chứa. Điện thoại: giữ rồi kéo.
- Ô trang bị trống hiện tên ô và hình mờ của món hợp ô (khi món đó đã có icon). Nút Dùng của món trong ngăn dùng đúng món ở ngăn đó (`UseQuick`); đồ sửa giáp trong ngăn dùng được.
- Dòng phím dưới trái thẳng mép cột 1 (chỉ khi có bàn phím): Kéo, Nhấp đúp, Ctrl + Kéo, 4 … 0 dùng món trong ngăn. Nút Đóng (Tab) trên phải.
- Thanh dùng nhanh trên màn chơi (bản 3a, 6): một khung kem liền chứa các ngăn trắng 54 như nhau; đeo túi ngực thì dài thêm ngăn bên phải.
- Điện thoại (bản 1c): bảng trái cuộn dọc, cột 1 rồi cột 2; ô túi ngực và ô balo thu còn 62, lưới balo 4 cột; bảng phải là cột 3. Thẻ món bản gọn.

## Không làm trong task này
- Rương kho, phòng riêng ở căn cứ (GĐ2). Ô an toàn VIP (GĐ2 trở đi).
- Đổi luật đồ mác khóa khi bỏ vào vật chứa (xem câu hỏi 2).

## File sẽ sửa
Đợt 1: `src/Shared/Util/InventoryMove.luau`, `src/Shared/Util/DropChest.luau`, `src/Shared/Util/LootPick.luau` (mới), `src/Shared/Config/Inventory.luau`, `tests/InventoryMove.spec.luau`, `tests/DropChest.spec.luau`, `tests/LootPick.spec.luau` (mới).
Phần server: `src/Server/Services/ContainerService.luau`, `src/Client/Controllers/InteractController.luau` (bỏ đồ nằm trên đất), `src/Shared/Localization/Strings.luau`.
Khung ba cột: `src/Client/UI/BagScreen.luau` (viết lại), `BagInfo.luau` (thẻ món), `Kit/Cell.luau` (ngăn, hình mờ, chip +N, đổi cỡ), `src/Client/Controllers/QuickBarController.luau`, `LootController.luau`, `src/Shared/Util/InventoryMove.luau`, `BagView.luau`, `src/Shared/Localization/Strings.luau`, `tests/QuickSlots.spec.luau`, `tests/BagView.spec.luau`.
Đợt 2: `src/Client/Controllers/LootController.luau`, `InteractController.luau`, `CameraController.luau` (chặn lăn chuột khi đang chọn vật lục); `src/Client/UI/BagScreen.luau`, `BagInfo.luau`, `BagDrag.luau`, `SplitDialog.luau`, `LootPicker.luau` (mới), `Kit/Cell.luau` (màu bậc, ô số cấp, mác khóa, trạng thái nhận hay cấm khi kéo); bỏ `LootScreen.luau`; `src/Shared/Util/BagView.luau` (mới), `InventoryMove.luau` (tách vào ô chỉ định); `src/Shared/Contracts/Remotes.luau` (thêm tham số tùy chọn và Remote mới, không tăng version); `src/Server/Services/ContainerService.luau`, `ItemUseService.luau`; `src/Shared/Localization/Strings.luau`; `tests/BagView.spec.luau` (mới), `tests/InventoryMove.spec.luau`.

## Cách xem (Tuán tự làm)
Đợt 1 là logic thuần: bằng chứng là test Lune trong CI. Đợt 2 (trong Studio, place trận):
1. Mở balo (Tab): kéo súng sang ô súng 2, kéo giáp lên ô giáp, kéo đạn vào ô an toàn, thử kéo giáp vào ô an toàn (không được).
2. Kéo chồng đạn lên chồng cùng cấp: gộp tới 120. Tách chồng 90 viên lấy 25.
3. Đứng giữa một thùng và một xác lính: lăn chuột đổi thứ được chọn, mở đúng thứ đã chọn.
4. Vứt ba món ở cùng chỗ: thấy một rương đồ rơi; lấy hết thì rương biến mất.

## Bằng chứng đính trong PR
Đợt 1: output `lune run tests/run`. Đợt 2: ảnh Studio từng bước của mục Cách xem, chụp cùng khung với bản vẽ 1a, 1b, 2a, 2b để so.

## Chỗ khác bản vẽ (đợt 2)
- Thẻ ở hàng thẻ lục đồ là chữ (tên vật chứa), chưa có icon từng loại vật chứa.
- Viền đứt nét của chỗ vứt là viền liền (Roblox không có viền đứt nét sẵn).
- Đồ sửa giáp có thêm dòng "Điểm sửa 40 / 60" và góc ô ghi điểm còn lại, vì Tuán chọn ngày 19/12 là điểm sửa thừa ở lại trong đồ sửa (bản vẽ vẽ trước lựa chọn này). Đồ sửa nằm ngoài balo thì nút Dùng khóa, ghi "Chuyển vào balo rồi mới dùng được", vì server chỉ dùng đồ sửa trong balo.
- Hình mờ của ô trang bị trống lấy icon của món đầu tiên trong danh mục hợp ô đó; món chưa có icon thì ô chỉ ghi tên ô.
- Ô dùng nhanh hiện số của chồng trong ngăn (Tuán chọn 20/12 ngăn chứa đồ thật; dùng hết thì ngăn trống).
- Mũi nhọn của thẻ món là hình vuông xoay 45 độ nằm dưới thẻ (Roblox không vẽ tam giác sẵn), nhìn như tam giác của bản vẽ.
- Chưa có mũi tên chỉ vật đang chọn trên cảnh 3D; vật đang chọn được tô viền trắng đậm hơn các vật khác.

## Giả thuyết cần thử
- Chuyển nhanh theo luật trên có đúng chỗ người chơi chờ không, hay phải kéo tay nhiều.
- Thứ tự chọn theo hướng nhìn có tự nhiên hơn thứ tự theo khoảng cách không.

## Tiêu chí đạt
- [ ] Đủ ô trang bị, ô an toàn 2 ô giữ đúng luật, tách chồng, chuyển nhanh, chọn vật lục, rương đồ rơi
- [ ] Phép thử 2.000 thao tác ngẫu nhiên không mất, không nhân đôi đồ (gồm cả ngăn dùng nhanh và túi đeo ngực)
- [ ] Kéo băng vào ngăn 4: băng rời balo; bấm 4 dùng băng, ngăn trống; chết thì mất đồ trong ngăn
- [ ] (Khung ba cột) Màn túi đồ khớp bản vẽ 1a, 6 chụp cùng khung: ba cột, thẻ món cạnh ô, không còn hàng ngăn ở đáy
- [ ] (Khung ba cột) Nhấp đúp băng trong balo: băng vào ngăn trống đầu tiên; mọi ngăn có đồ thì băng nằm yên và hiện "Ngăn dùng nhanh đã đầy"
- [ ] (Khung ba cột) Bấm ra ngoài thẻ món hoặc Esc thì thẻ đóng
- [ ] (Đợt 2) Output Studio không có dòng đỏ
- [ ] (Đợt 2) Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán (hỏi cuối đợt, đang làm theo cách đã ghi)
1. Chuyển nhanh: thiết kế chỉ ghi "có thêm một thao tác chuyển nhanh". Phần vào ngăn dùng nhanh Tuán đã chốt ngày 20/12 (mục khung ba cột); phần còn lại Claude làm theo cách ở mục Sẽ làm, Tuán chơi thử rồi chỉnh.
2. Đồ mác khóa (gói khởi đầu, đồ nhiệm vụ) không bán, không trao đổi được. Hiện vẫn bỏ được vào thùng hay vứt ra rương đồ rơi, nên người khác cùng trận có thể nhặt. Có chặn không?

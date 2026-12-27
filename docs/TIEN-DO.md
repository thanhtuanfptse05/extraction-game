# Tiến độ và việc tiếp theo

**Codex đang làm chính toàn bộ dự án** (Tuán chuyển ngày 26/12/2026 vì Claude hết token). **Phiên mới đọc tệp này trước.** Tệp ghi game đang ở đâu, ai đang giữ việc gì, làm gì tiếp.
Cập nhật: **26/12/2026, 22:15** (giờ Việt Nam). Làm xong một bước thì sửa tệp này trong cùng PR.

## 1. Tóm tắt

- Game extraction trên Roblox, góc nhìn thứ ba, làm PvE trước. Kế hoạch có 10 giai đoạn, GĐ0 đến GĐ9.
- **GĐ0 đến GĐ3 đã code xong** và ở trong `main`. GĐ3 còn thiếu buổi chơi thử bằng hai tài khoản của Tuán.
- **Đang ở GĐ4** (hệ item thật, kinh tế, tiến trình), phần thiết kế. Các nhóm item đã duyệt xong hình và luật; giá, hàng NPC và công thức chế có bản thử; phần tiến trình (nhiệm vụ, kỹ năng...) chưa bắt đầu.
- **20 khẩu súng, map Hồ Marlow mới, model và icon của GĐ4 đã vào `main`** (PR 174 đến 177). Code chỉ số súng và menu chỉnh súng cũng đã vào (PR 179, 181).
- **Menu F4 đã mở được trong Studio ở cả căn cứ và map** (26/12), nhưng chưa thử bắn, sửa số, lưu số. Đây là việc gần nhất phải làm.

## 2. Đọc gì

| Cần biết | Đọc |
|---|---|
| Luật làm việc | `AGENTS.md` (mục đầu tiên nói vai của Codex từ 26/12), rồi cả `CLAUDE.md`: luật ở đó áp dụng cho Codex |
| Thiết kế thống nhất của cả game | `docs/design/thiet-ke-hop-nhat.md`. Dài: đọc mục "Cách đọc", rồi mục liên quan tới việc đang làm |
| Vì sao chốt như vậy, và các luật mới nhất | `docs/design/nhat-ky-quyet-dinh.md` (D-001 đến D-138), rồi `docs/design/quyet-dinh-moi.md` |
| Giai đoạn chia ra sao, điều kiện xong từng giai đoạn | `docs/ke-hoach-trien-khai.md` |
| Từng việc đã làm, PR và phiếu | `docs/TASKS.md`, `docs/demos/` |
| Danh mục item GĐ4 | `docs/design/GD4/ban-yeu-cau.md`, `docs/design/GD4/danh-muc/` |
| Súng: chỉ số, phụ kiện, menu chỉnh súng | `docs/tasks/GD4-chinh-sung.md`, `docs/demos/GD4-dua-sung-vao-game.md` |
| Kinh tế: giá, hàng NPC, công thức, đồ tháo ra | `docs/tasks/GD4-kinh-te.md`, `docs/design/GD4/kinh-te/`, `tools/economy/README.md` |
| Menu dev chung | `docs/demos/GD4-menu-dev.md` |
| Dữ liệu, giao dịch, hai place, chuỗi dịch | `docs/data.md`, `docs/transactions.md`, `docs/places.md`, `docs/localization.md` |

Hai nguồn vênh nhau thì bên mới hơn đúng: `quyet-dinh-moi.md`, rồi nhật ký (mã D lớn hơn), rồi bản hợp nhất, rồi kế hoạch.

## 3. Các giai đoạn

| Mã | Giai đoạn | Tình trạng |
|---|---|---|
| GĐ0 | Dọn nền: hai place, lưu thật, lớp giao dịch, bộ khung UI | Xong |
| GĐ1 | Vật phẩm và chiến đấu | Xong |
| GĐ2 | Căn cứ, phòng riêng, kho | Xong |
| GĐ3 | Tổ chức trận PvE: tổ đội, vào trận, gục và cứu | Code xong; **chờ Tuán chơi thử hai tài khoản** |
| GĐ4 | Hệ item thật, kinh tế, tiến trình | **Đang làm**, phần thiết kế |
| GĐ5 | Kẻ địch đầy đủ, map đầu tiên | Chưa; riêng map Hồ Marlow đã làm sớm, có trong `main` |
| GĐ6 | Điện thoại, HUD đầy đủ, âm thanh, cài đặt | Chưa |
| GĐ7 | PvP | Chưa |
| GĐ8 | Kiếm tiền | Chưa |
| GĐ9 | Test kín, ra mắt | Chưa |

## 4. GĐ4 đang tới đâu

| Phần | Thiết kế, hình | Trong game |
|---|---|---|
| Đồ sưu tầm (200 món), vật liệu, tiền | Đã duyệt: danh mục, icon, 14 model bậc 7 | Chưa |
| Đồ tiêu hao (52 món) | Đã duyệt: danh mục, icon, ống tiêm, hoạt ảnh | Chưa |
| Trang bị: giáp, mũ, balo, túi đeo ngực, đồ sửa | Đã duyệt: danh mục, icon, model | Chưa |
| Đồ ném (8), cận chiến (3) | Đã duyệt: luật, icon, model, hoạt ảnh, hiệu ứng | Chưa |
| Súng (20 khẩu), kính, đầu nòng | Đã duyệt model và hoạt ảnh; hình ngắm qua kính chưa duyệt | Đã vào `main`, đã tải lên Roblox, **chưa thử cầm, bắn** |
| Chỉ số súng, menu chỉnh súng | Duyệt làm bản thử; số phụ kiện chưa duyệt riêng | Đã vào `main`; menu mở được, **chưa thử bắn, sửa, lưu** |
| Hòm loot: 21 mẫu, 7 cấp | Đã duyệt | Có trong map mới (`main`) |
| Giá trị, hàng NPC, công thức chế, đồ tháo ra (535 món) | Duyệt làm bản thử (D-136 đến D-138), mọi số là TẠM | Chưa |
| Menu dev chung: lấy và chỉnh mọi món | Bản vẽ đã duyệt; phiếu chờ duyệt | Chưa; khung có sẵn: `src/Client/UI/DevMenu.luau` |
| Rương kho | Đã chốt loại 15 và 30 ô, cách nâng cấp và mốc chi phí. Vật liệu và công thức cụ thể để sau. [Bản yêu cầu](design/GD4/kinh-te/ruong-kho.md) | GĐ2 đang dùng sức chứa thử |
| Tỷ lệ đồ trong hòm và nguồn đồ cấp 7 | Đã chốt luật và chạy [bảng thử 7 cấp](design/GD4/kinh-te/ty-le-hom.md). Nguồn 12 món cấp 7 để sau | Chưa |
| Nhiệm vụ, nâng cấp bàn, kinh nghiệm và kỹ năng, khu y tế, quán rượu | **Mới có khung luật** (bản hợp nhất mục 10, `docs/design/GD4/can-cu-ban-npc.md`) | Chưa |

Ngoài súng, game vẫn chạy bằng đồ mẫu của GĐ1. Đồ rơi và gói khởi đầu mới dùng sáu khẩu: Glock 17, MP5, Remington 870, M4A1, AWM, M249; 14 khẩu kia lấy bằng nút "Lấy khẩu này" trong menu F4.

## 5. Việc đang mở

- PR 174 đến 181 đã vào `main`. Không còn việc nào của Claude đang dở; các nhánh `claude/*` cũ không cần làm tiếp.
- Trước khi bắt đầu, chạy `git fetch origin` rồi xem PR và nhánh đang mở, vì trang này có thể đã cũ.
- PR 18 (súng trường mẫu) đã đóng, không làm tiếp: súng dựng lại hết theo khung mới.

## 6. Làm gì tiếp, theo thứ tự

1. **Thử bắn 20 khẩu và menu chỉnh súng trong Studio**, so menu với bản vẽ, sửa lỗi. Ở căn cứ thử được luôn, không cần vào trận. Theo `docs/tasks/GD4-chinh-sung.md`: phần "Tiến độ" ghi những chỗ chưa chạy lần nào, phiếu `docs/demos/GD4-chinh-sung.md` có cách xem và tiêu chí đạt. Tuán bắn thử rồi chốt số.
2. **Thiết kế nốt GĐ4:** rương kho; tỷ lệ đồ trong 7 cấp hòm và nguồn đồ cấp 7; nhiệm vụ và nâng cấp bàn; kinh nghiệm và cây kỹ năng; khu y tế; quán rượu. Tuán chưa chọn phần nào trước; đề xuất là rương kho vì ngắn nhất. Hỏi Tuán từng câu một; màn UI mới phải có bản vẽ được duyệt.
3. **Code GĐ4.0 đến GĐ4.6** (`docs/ke-hoach-trien-khai.md`, phần GĐ4). Đầu tiên là GĐ4.0: thay đồ mẫu bằng danh mục thật với bộ số kinh tế, rồi thêm phần Đồ vật và Kinh tế vào menu dev (`docs/demos/GD4-menu-dev.md`). Tuán đã chốt là thiết kế hết GĐ4 rồi mới code, và mới cho làm sớm phần súng; muốn code GĐ4.0 sớm hơn thì hỏi Tuán.
4. **Đặt hòm có mác loại lên map**, sau khi có item thật.
5. **GĐ5:** thiết kế và làm lính, quái, nhiệm vụ gắn với map.

**Ưu tiên GĐ4 hiện tại:** Làm quầy NPC bán ở GĐ4.1 trước, sau đó quay lại bàn chế GĐ4.4. Đã chốt sáu quầy bán, một NPC thu mua riêng, hàng thường bậc 1–5 mở ngay và luật giỏ mua, ngăn bán tạm. Đã duyệt và đồng bộ qua Rojo vào ExtractionDemo. Đã mở cả sáu quầy và NPC thu mua trong Play, kiểm giỏ mua, ngăn bán và trả đồ khi đi xa. Xem bản vẽ PC [mua tại quầy](design/GD4/GD4.1-mua.png) và [bán cho NPC](design/GD4/GD4.1-ban.png). [Thiết kế GĐ4.1](design/GD4/kinh-te/npc-ban-va-thu-mua.md) · [Phiếu demo](demos/GD4.1-npc-ban.md) Đã nhập 281 mã hàng demo và hai kiện đồ phòng vào danh mục mua bán. Kiểm lại cả sáu quầy trên ExtractionDemo.

**Tiến độ bước 2:** Tuán đã chốt rương kho và luật hòm đồ. Bảng tỷ lệ thử bảy cấp đã được mô phỏng. Công thức rương kho và tỷ lệ hòm trên tuyến chơi thật còn chờ.

**Bàn chế GĐ4.4:** Đã chốt ba cấp bàn, mốc mở công thức và tháo đồ, điều kiện nâng, nguồn vật liệu và nơi nhận thành phẩm. Đã duyệt bảng vật liệu thử lên cấp 2 và 3 cho sáu bàn và trạm. Nhiệm vụ cấp 3 tính ba món khác nhau kể từ lúc nhận. Mốc cấp phòng và tên ba món của Bàn Chế Tạo để sau. Đã duyệt và triển khai bản thử theo bản vẽ [chế đồ](design/GD4/GD4.4-che-do.png) và [nâng bàn](design/GD4/GD4.4-nang-ban.png). [Thiết kế bàn chế](design/GD4/kinh-te/ban-che.md) · [Phiếu và kết quả Play](demos/GD4.4-ban-che.md) · Đã sync [xây dựng trực tiếp trong phòng 3D](demos/bang-chung/GD4.4/xay-dung-3d.jpg) vào ExtractionDemo. Kiểm tra chọn, dời, xoay, ô cấm và dựng tại ô đã chọn trong Play. Bổ sung mã bản vẽ và đồ bậc 6 để đủ 245 công thức chế và 134 lượt tách đã khai báo. Đã soát mua, chế hoặc tách rồi bán lại theo giá Dev. Nguồn rơi bản vẽ còn chờ.

**GĐ4.0 làm sớm:** Nhánh `codex/tiep-quan-gd4-item-dot-1` có 228 món, hòm Dev và menu F4 với hai phần Đồ vật, Kinh tế. Đã kiểm vòng nhặt, rút và cất kho bằng Lune. Trên ExtractionDemo đã thử menu Súng, hình phụ kiện và đủ 22 item đạn với 6 hình hộp. Phần Đồ vật còn thiếu mã ảnh Roblox cho 210/228 món. Còn nghiệm thu cả vòng chơi trên hai place Dev và giao diện cảm ứng. [Phiếu đợt 1](demos/GD4.0-do-suu-tam.md)

**Cập nhật ba tab F4:** Đã đồng bộ menu Đồ vật, Súng và Kinh tế vào ExtractionDemo qua Rojo. Chuyển tab giữ tìm kiếm, vị trí cuộn và nội dung dán. Tab Đồ vật có nguồn ảnh cho 228 món trong Studio, gồm 200 ảnh sưu tầm, 21 ảnh vật liệu và tiền mới trong atlas và 7 ảnh có mã Roblox. Tab Kinh tế liệt kê mã và tên món hở giá. Lượt đồng bộ này bỏ qua Play và kiểm thử theo yêu cầu của Tuán. [Chi tiết](demos/GD4-menu-dev.md)

**Ảnh GĐ4.0 trong kho đồ:** Dùng chung atlas Studio của F4 cho ô balo, loot, rương kho và thẻ chi tiết. Hộp đạn đã đổi sang dáng hộp giấy thấp, nhãn in phủ mặt trên và mép hộp theo ảnh tham khảo. Sáu màu theo nhóm, ô nền trắng, cấp nằm ở vạch đáy. Ngoài Studio, ảnh hộp mới cần mã Roblox.

**Lấy súng từ F4:** Tab Súng cấp súng và phụ kiện rời như item thường. Súng mới vào balo với băng rỗng. Tuán chọn tự lắp và tháo ở Balo → chọn khẩu súng → Phụ kiện. Mỗi khẩu giữ bộ phụ kiện theo UID khi chuyển chỗ và lưu hồ sơ. [Phiếu tổ chức lại tab Súng](demos/GD4.0-f4-sung-phu-kien.md)

**Sửa điều khiển sau khi lấy súng:** Tài khoản có quyền F4 cầm, Inspect và dùng đạn thật trong balo ở căn cứ Dev. F4 có nút lấy đạn của khẩu đang chọn. Khi lăn giữ góc ngắm nếu vẫn giữ nút ngắm. Tay không và cầm dao dùng lại clip lăn R15 của dự án. [Phiếu súng](demos/GD4-dua-sung-vao-game.md)

**Phiên mới bắt đầu từ đâu:** Tuán chưa giao việc cụ thể thì đề nghị làm bước 1. Phiên không điều khiển được Studio thì nhờ Tuán bấm Play và gửi Output, hoặc đề nghị bước 2.

## 7. Đang chờ Tuán

- Bắn thử súng mới, chốt số; duyệt hình ngắm qua kính và số phụ kiện.
- Chơi thử GĐ3 bằng hai tài khoản: `docs/playtests/GD3-huong-dan-choi-thu.md`.
- Chơi khoảng 10 trận trên game Dev và thử trên điện thoại thật.
- Nói rõ khi nào chuyển game Dev sang map mới và publish.
- Duyệt phiếu menu dev chung `docs/demos/GD4-menu-dev.md`.
- Đặt ngôn ngữ gốc của game là English trên Creator Dashboard.

## 8. Tình trạng các bản chạy

- **Game Dev riêng tư "Extraction Dev"** chạy commit `0da55b7` (GĐ3, đồ mẫu, map cũ), publish 24/12/2026: **chưa có** súng mới, map mới. `main` lúc viết tệp này là `b8972100`.
- Tối 26/12 Tuán được hướng dẫn publish bản có súng mới và menu F4 lên game Dev. **Chưa rõ đã bấm chưa: hỏi Tuán.**
- **Mở menu F4 ngoài Studio:** chủ game và tài khoản có UserId trong `src/Shared/Config/GunTuning.luau` (`allowUserIds`).
- **Map mới** dựng ở place riêng "Map Test 1", bản lưu 77, chưa publish. Code của map đã ở `main`; muốn bật thì đặt thuộc tính `RaidMap = "map08_new"` trên Workspace.
- ID của các place: `docs/places.md`.

**Rojo và Studio, dễ nhầm nhất:** thư mục làm việc là `extraction-game` trên máy TJOL. Mỗi place một cửa sổ Studio và một cổng Rojo:

| Cửa sổ Studio | Là | Lệnh chạy trong thư mục repo | Cổng | Tên Rojo phải hiện trước khi bấm Accept |
|---|---|---|---|---|
| ExtractionDemo | Căn cứ | `rojo serve base.project.json` | 34873 | `ExtractionGameBase` |
| Map1 | Trận | `rojo serve` | 34872 | `ExtractionGame` |

Tên không khớp thì bấm Abort: Accept nhầm là căn cứ bị ghi đè thành map trận. Chỉ bấm Connect mà chưa Accept thì code mới chưa vào Studio. Publish thì phải publish **cả hai** place, rồi mọi người thoát game vào lại.

## 9. Luật dễ quên

- **Không tự đặt luật thiết kế.** Thiếu số thì đặt số tạm trong Config và ghi TẠM; thiếu luật thì hỏi Tuán. Mỗi lần một câu, có phương án để chọn.
- Có phiếu được duyệt rồi mới làm; UI và model phải có bản vẽ được duyệt trước. Tuán tự merge.
- **Publish, xóa dữ liệu, xóa place:** chỉ khi Tuán nói rõ cho lần đó. Không đụng `assets/maps/`. Không force push.
- Đồ và tiền chỉ đổi qua `TransactionService.run`. Chữ hiển thị đi qua khóa chuỗi, có `en` và `vi`.
- Luật đã đổi, tài liệu cũ có thể còn ghi: bỏ giới hạn tầm nhìn (D-088), bỏ ban đêm và đèn (D-117, D-118), bỏ chỗ gắn dưới nòng súng (D-126).
- Test vừa đủ, theo giai đoạn. Đang sửa lỗi thì chỉ chạy lại test bị đỏ.

## 10. Thứ chưa có trong repo

Codex không mở được tài liệu Claude, bộ nhớ dự án hay kho tệp `/mnt/project-files`. Phần quan trọng đã chép vào repo. Những thứ không có:

- **File gốc của vài bảng ảnh duyệt** (icon, model, hình ngắm): chỉ để xem lại, code không cần.
- Đường dẫn `/mnt/project-files/...` trong tài liệu cũ là kho tệp đó. Cần tệp nào thì nhờ Tuán bảo một phiên Claude chép vào repo.

Trao đổi giữa Tuán và các phiên Claude cũng không có ở đây. Điều Tuán chốt trong phiên Codex phải ghi vào `docs/design/quyet-dinh-moi.md`, nếu không phiên khác sẽ không biết.

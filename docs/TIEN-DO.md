# Tiến độ và việc tiếp theo

**Phiên mới, Codex hay Claude, đọc tệp này trước.** Tệp ghi game đang ở đâu, ai đang giữ việc gì, làm gì tiếp.
Cập nhật: **26/12/2026, 21:27** (giờ Việt Nam). Làm xong một bước thì sửa tệp này trong cùng PR.

## 1. Tóm tắt

- Game extraction trên Roblox, góc nhìn thứ ba, làm PvE trước. Kế hoạch có 10 giai đoạn, GĐ0 đến GĐ9.
- **GĐ0 đến GĐ3 đã code xong** và ở trong `main`. GĐ3 còn thiếu buổi chơi thử bằng hai tài khoản của Tuán.
- **Đang ở GĐ4** (hệ item thật, kinh tế, tiến trình), phần thiết kế. Các nhóm item đã duyệt xong hình và luật; giá, hàng NPC và công thức chế có bản thử; phần tiến trình (nhiệm vụ, kỹ năng...) chưa bắt đầu.
- **20 khẩu súng, map Hồ Marlow mới, model và icon của GĐ4 đã vào `main`** (PR 174 đến 177). Code chỉ số súng và menu chỉnh súng ở PR 179, chờ merge.
- **Súng mới và menu chưa chạy trong Studio lần nào.** Đây là việc gần nhất phải làm.

## 2. Đọc gì

| Cần biết | Đọc |
|---|---|
| Luật làm việc | `AGENTS.md` (Codex), `CLAUDE.md` (Claude; mục "Luật code" và "hỗ trợ mọi ngôn ngữ" áp dụng cho cả Codex khi viết code) |
| Thiết kế thống nhất của cả game | `docs/design/thiet-ke-hop-nhat.md`. Dài: đọc mục "Cách đọc", rồi mục liên quan tới việc đang làm |
| Vì sao chốt như vậy, và các luật mới nhất | `docs/design/nhat-ky-quyet-dinh.md` (D-001 đến D-138), rồi `docs/design/quyet-dinh-moi.md` |
| Giai đoạn chia ra sao, điều kiện xong từng giai đoạn | `docs/ke-hoach-trien-khai.md` |
| Từng việc đã làm, PR và phiếu | `docs/TASKS.md`, `docs/demos/` |
| Danh mục item GĐ4 | `docs/design/GD4/ban-yeu-cau.md`, `docs/design/GD4/danh-muc/` |
| Súng: chỉ số, phụ kiện, menu chỉnh súng | `docs/tasks/GD4-chinh-sung.md` (bản mới nhất ở PR 179), `docs/demos/GD4-dua-sung-vao-game.md` |
| Kinh tế: giá, hàng NPC, công thức, đồ tháo ra | `docs/tasks/GD4-kinh-te.md`, `docs/design/GD4/kinh-te/`, `tools/economy/README.md` (cả ba ở PR 180) |
| Menu dev chung | `docs/demos/GD4-menu-dev.md` (PR 180) |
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
| Súng (20 khẩu), kính, đầu nòng | Đã duyệt model và hoạt ảnh; hình ngắm qua kính chưa duyệt | Đã vào `main`, đã tải lên Roblox, **chưa chạy thử** |
| Chỉ số súng, menu chỉnh súng | Duyệt làm bản thử; số phụ kiện chưa duyệt riêng | Code xong ở PR 179, **chưa chạy thử** |
| Hòm loot: 21 mẫu, 7 cấp | Đã duyệt | Có trong map mới (`main`) |
| Giá trị, hàng NPC, công thức chế, đồ tháo ra (535 món) | Duyệt làm bản thử (D-136 đến D-138), mọi số là TẠM | Chưa |
| Menu dev chung: lấy và chỉnh mọi món | Bản vẽ đã duyệt; phiếu chờ duyệt | Chưa; khung có sẵn ở PR 179 |
| Rương kho, tỷ lệ đồ trong hòm (đang là số demo), nguồn đồ cấp 7 | **Chưa thiết kế** | Chưa |
| Nhiệm vụ, nâng cấp bàn, kinh nghiệm và kỹ năng, khu y tế, quán rượu | **Mới có khung luật** (bản hợp nhất mục 10, `docs/design/GD4/can-cu-ban-npc.md`) | Chưa |

Ngoài súng, game vẫn chạy bằng đồ mẫu của GĐ1. Đồ rơi và gói khởi đầu mới dùng sáu khẩu: Glock 17, MP5, Remington 870, M4A1, AWM, M249; 14 khẩu kia lấy qua menu ở PR 179.

## 5. Việc đang mở

| PR | Nội dung | Nhánh | Tình trạng |
|---|---|---|---|
| 178 | Bộ tài liệu bàn giao này | `claude/project-thread-6t875q` | Chờ Tuán merge |
| 179 | Số của 20 khẩu và phụ kiện, cơ chế bắn mới, menu chỉnh súng (F4) | `claude/project-thread-8v3r2w` | CI xanh, chờ Tuán merge; chưa chạy trong Studio |
| 180 | Bản vẽ menu dev chung, bộ số kinh tế, bàn giao kinh tế | `claude/project-thread-aclgiy` | Chờ Tuán merge; chỉ có tài liệu và công cụ |

- Các phiên Claude giữ ba nhánh này đang bàn giao để phiên mới làm tiếp. Bắt đầu từ `main` sau khi đã merge, không làm tiếp trên nhánh cũ.
- Ghép thử lúc 21:27: ba nhánh ghép vào nhau không xung đột.
- **Không sửa tệp của một nhánh đang có người giữ.** Trước khi bắt đầu, chạy `git fetch origin` rồi xem PR và nhánh đang mở; bảng trên có thể đã cũ.
- PR 18 (súng trường mẫu của Codex) đã đóng, không làm tiếp: súng dựng lại hết theo khung mới.

## 6. Làm gì tiếp, theo thứ tự

1. **Merge PR 178, 179, 180.** Việc của Tuán.
2. **Chạy thử súng và menu chỉnh súng trong Studio**, so menu với bản vẽ, sửa lỗi. Theo `docs/tasks/GD4-chinh-sung.md`: phần "Tiến độ" ghi những chỗ chưa chạy lần nào, phiếu `docs/demos/GD4-chinh-sung.md` có cách xem và tiêu chí đạt. Tuán bắn thử rồi chốt số.
3. **Thiết kế nốt GĐ4:** rương kho; tỷ lệ đồ trong 7 cấp hòm và nguồn đồ cấp 7; nhiệm vụ và nâng cấp bàn; kinh nghiệm và cây kỹ năng; khu y tế; quán rượu. Tuán chưa chọn phần nào trước; đề xuất là rương kho vì ngắn nhất. Hỏi Tuán từng câu một; màn UI mới phải có bản vẽ được duyệt.
4. **Code GĐ4.0 đến GĐ4.6** (`docs/ke-hoach-trien-khai.md`, phần GĐ4). Đầu tiên là GĐ4.0: thay đồ mẫu bằng danh mục thật với bộ số kinh tế, rồi thêm phần Đồ vật và Kinh tế vào menu dev (`docs/demos/GD4-menu-dev.md`). Tuán đã chốt là thiết kế hết GĐ4 rồi mới code, và mới cho làm sớm phần súng; muốn code GĐ4.0 sớm hơn thì hỏi Tuán.
5. **Đặt hòm có mác loại lên map**, sau khi có item thật.
6. **GĐ5:** thiết kế và làm lính, quái, nhiệm vụ gắn với map.

**Phiên mới bắt đầu từ đâu:** Tuán chưa giao việc cụ thể thì xem PR 179 đã merge chưa. Rồi thì đề nghị làm bước 2. Phiên không mở được Studio thì đề nghị bước 3.

## 7. Đang chờ Tuán

- Merge ba PR ở mục 5.
- Bắn thử súng mới, chốt số; duyệt hình ngắm qua kính và số phụ kiện.
- Chơi thử GĐ3 bằng hai tài khoản: `docs/playtests/GD3-huong-dan-choi-thu.md`.
- Chơi khoảng 10 trận trên game Dev và thử trên điện thoại thật.
- Nói rõ khi nào chuyển game Dev sang map mới và publish.
- Duyệt phiếu menu dev chung `docs/demos/GD4-menu-dev.md`.
- Đặt ngôn ngữ gốc của game là English trên Creator Dashboard.

## 8. Tình trạng các bản chạy

- **Game Dev riêng tư "Extraction Dev"** chạy commit `0da55b7` (GĐ3, đồ mẫu, map cũ), publish 24/12/2026: **chưa có** súng mới, map mới. `main` lúc viết tệp này là `5398eb8e`.
- **Map mới** dựng ở place riêng "Map Test 1", bản lưu 77, chưa publish. Code của map đã ở `main`; muốn bật thì đặt thuộc tính `RaidMap = "map08_new"` trên Workspace.
- ID của các place: `docs/places.md`.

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

# Tiến độ và việc tiếp theo

**Phiên mới, Codex hay Claude, đọc tệp này trước.** Tệp ghi game đang ở đâu, ai đang giữ việc gì, làm gì tiếp.
Cập nhật: **26/12/2026, 20:17** (giờ Việt Nam). Làm xong một bước thì sửa tệp này trong cùng PR.

## 1. Tóm tắt

- Game extraction trên Roblox, góc nhìn thứ ba, làm PvE trước. Kế hoạch có 10 giai đoạn, GĐ0 đến GĐ9.
- **GĐ0 đến GĐ3 đã code xong** và ở trong `main`. GĐ3 còn thiếu buổi chơi thử bằng hai tài khoản của Tuán.
- **Đang ở GĐ4** (hệ item thật, kinh tế, tiến trình), phần thiết kế. Các nhóm item đã duyệt xong hình và luật; phần kinh tế chưa bắt đầu.
- Bốn PR đang chờ merge: 174, 175, 176, 177. Đồ của GĐ4 và map mới nằm ở đó, **chưa có trong `main`**.

## 2. Đọc gì

| Cần biết | Đọc |
|---|---|
| Luật làm việc | `AGENTS.md` (Codex), `CLAUDE.md` (Claude; mục "Luật code" và "hỗ trợ mọi ngôn ngữ" áp dụng cho cả Codex khi viết code) |
| Thiết kế thống nhất của cả game | `docs/design/thiet-ke-hop-nhat.md`. Dài: đọc mục "Cách đọc", rồi mục liên quan tới việc đang làm |
| Vì sao chốt như vậy, và các luật mới nhất | `docs/design/nhat-ky-quyet-dinh.md` (D-001 đến D-135), rồi `docs/design/quyet-dinh-moi.md` |
| Giai đoạn chia ra sao, điều kiện xong từng giai đoạn | `docs/ke-hoach-trien-khai.md` |
| Từng việc đã làm, PR và phiếu | `docs/TASKS.md`, `docs/demos/` |
| Danh mục item GĐ4 | `docs/design/GD4/ban-yeu-cau.md`, `docs/design/GD4/danh-muc/` |
| Chỉ số súng, phụ kiện, menu chỉnh súng | `docs/tasks/GD4-chinh-sung.md` (có sau khi PR 177 vào `main`) |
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
| GĐ5 | Kẻ địch đầy đủ, map đầu tiên | Chưa; riêng map Hồ Marlow đã làm sớm (PR 175) |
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
| Súng (20 khẩu), kính, đầu nòng | Đã duyệt model và hoạt ảnh; hình ngắm qua kính chưa duyệt | Đang được đưa vào |
| Chỉ số súng | Duyệt làm bản thử; số phụ kiện chưa duyệt riêng | Chưa, xem brief |
| Hòm loot: 21 mẫu, 7 cấp | Đã duyệt | Có trong map mới, chưa merge |
| Thương nhân, bàn chế và công thức, giá, nhiệm vụ, kinh nghiệm và kỹ năng, khu y tế, quán rượu | **Mới có khung luật** (bản hợp nhất mục 10, `docs/design/GD4/can-cu-ban-npc.md`), chưa có nội dung và giá | Chưa |

Game hiện vẫn chạy bằng đồ mẫu của GĐ1.

## 5. Việc đang mở và ai đang giữ

| PR | Nội dung | Nhánh | Tình trạng |
|---|---|---|---|
| 174 | Model, icon, hoạt ảnh các nhóm item GĐ4 (trừ súng); bộ phong cách `style/` | `claude/project-thread-aclgiy` | Xong, chờ Tuán merge |
| 175 | Map Hồ Marlow mới: 17 khu, 8 trại lính, 7 hang quái, hòm mới, điểm rút | `claude/project-thread-zztglf` | Xong, chờ Tuán merge |
| 176 | 20 khẩu súng, phụ kiện; vệt đạn ra từ đầu nòng | `claude/project-thread-g2ptgj` | **Một phiên Claude đang làm tiếp:** xuất súng, đưa hoạt ảnh vào repo, tải lên Roblox, ghép sẵn |
| 177 | Số cân bằng súng, bản vẽ menu, brief cho Codex | `claude/project-thread-8v3r2w` | Xong, chờ Tuán merge |

- Bốn nhánh ghép được với nhau theo thứ tự 174, 175, 176, 177. Chỉ `docs/DEVLOG.md` xung đột giữa 174 và 177 vì cả hai thêm dòng ở cuối: giữ cả hai dòng.
- **Không sửa tệp của một nhánh đang có người giữ.** Trước khi bắt đầu, chạy `git fetch origin` rồi xem PR và nhánh đang mở; bảng trên có thể đã cũ.
- PR 18 (súng trường mẫu của Codex) đã đóng, không làm tiếp: súng dựng lại hết theo khung mới.

## 6. Làm gì tiếp, theo thứ tự

1. **Merge 174, 175, 177; merge 176 khi phần súng xong.** Việc của Tuán.
2. **Đưa 20 khẩu vào Roblox.** Phiên Claude của PR 176 đang giữ. Codex chỉ làm khi Tuán nói phiên đó đã dừng. Phiếu: `docs/demos/GD4-dua-sung-vao-game.md` (trong PR 176).
3. **Code chỉ số súng, phụ kiện và menu chỉnh súng.** Theo `docs/tasks/GD4-chinh-sung.md`, nhánh `codex/gd4-sung-*`. Chỉ bắt đầu khi model súng đã vào `main` **và** Tuán ghi "Đã duyệt" vào phiếu `docs/demos/GD4-chinh-sung.md`.
4. **Thiết kế phần kinh tế của GĐ4:** sáu thương nhân, bàn chế và công thức, giá, nhiệm vụ, kinh nghiệm và cây kỹ năng, khu y tế, quán rượu. Tuán chọn "chờ xong súng" rồi mới mở. Hỏi Tuán từng câu một; mọi màn UI mới phải có bản vẽ được duyệt. Lúc này xem lại cả tỷ lệ hòm cấp 5 đến 7, vì mới là đề xuất.
5. **Code GĐ4.0 đến GĐ4.6** (`docs/ke-hoach-trien-khai.md`, phần GĐ4), sau khi toàn bộ thiết kế GĐ4 đã duyệt. Đầu tiên là GĐ4.0: thay đồ mẫu bằng danh mục thật, và bảng thử chỉ có ở game Dev. Có item thật rồi mới đặt hòm có mác loại lên map.
6. **GĐ5:** thiết kế và làm lính, quái, nhiệm vụ gắn với map.

**Codex bắt đầu từ đâu:** nếu Tuán chưa giao việc cụ thể, kiểm bước 1 và 2. Đủ điều kiện của bước 3 thì đề nghị làm bước 3. Chưa đủ thì nói rõ còn thiếu gì và hỏi Tuán có muốn mở bước 4 luôn không.

## 7. Đang chờ Tuán

- Merge bốn PR ở mục 5.
- Chơi thử GĐ3 bằng hai tài khoản: `docs/playtests/GD3-huong-dan-choi-thu.md`.
- Chơi khoảng 10 trận trên game Dev và thử trên điện thoại thật.
- Nói rõ khi nào chuyển game Dev sang map mới và publish.
- Duyệt phiếu menu chỉnh súng, hình ngắm qua kính, số phụ kiện.
- Đặt ngôn ngữ gốc của game là English trên Creator Dashboard.

## 8. Tình trạng các bản chạy

- **Game Dev riêng tư "Extraction Dev"** chạy commit `0da55b7` (GĐ3, đồ mẫu, map cũ), publish 24/12/2026. `main` lúc viết tệp này là `a0849ae`.
- **Map mới** dựng ở place riêng "Map Test 1", bản lưu 77, chưa publish. Muốn bật ở place khác thì đặt thuộc tính `RaidMap = "map08_new"` trên Workspace (sau khi PR 175 vào `main`).
- ID của các place: `docs/places.md`.

## 9. Luật dễ quên

- **Không tự đặt luật thiết kế.** Thiếu số thì đặt số tạm trong Config và ghi TẠM; thiếu luật thì hỏi Tuán. Mỗi lần một câu, có phương án để chọn.
- Có phiếu được duyệt rồi mới làm; UI và model phải có bản vẽ được duyệt trước. Tuán tự merge.
- **Publish, xóa dữ liệu, xóa place:** chỉ khi Tuán nói rõ cho lần đó. Không đụng `assets/maps/`. Không force push.
- Đồ và tiền chỉ đổi qua `TransactionService.run`. Chữ hiển thị đi qua khóa chuỗi, có `en` và `vi`.
- Luật đã đổi, tài liệu cũ có thể còn ghi: bỏ giới hạn tầm nhìn (D-088), bỏ ban đêm và đèn (D-117, D-118), bỏ chỗ gắn dưới nòng súng (D-126).
- Test vừa đủ, theo giai đoạn. Đang sửa lỗi thì chỉ chạy lại test bị đỏ.

## 10. Thứ chưa có trong repo

Codex không mở được tài liệu Claude, bộ nhớ dự án hay kho tệp `/mnt/project-files`. Phần quan trọng đã chép vào repo. Còn thiếu:

- **Hoạt ảnh của 20 khẩu:** phiên giữ PR 176 đang đưa vào repo.
- **File gốc của vài bảng ảnh duyệt** (icon, model, hình ngắm): chỉ để xem lại, code không cần.
- Đường dẫn `/mnt/project-files/...` trong tài liệu cũ là kho tệp đó. Cần tệp nào thì nhờ Tuán bảo một phiên Claude chép vào repo.

Trao đổi giữa Tuán và các phiên Claude cũng không có ở đây. Điều Tuán chốt trong phiên Codex phải ghi vào `docs/design/quyet-dinh-moi.md`, nếu không phiên khác sẽ không biết.

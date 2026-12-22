# Phiếu demo GĐ1.6: Bản vẽ UI của GĐ1

- **Mã task:** GĐ1.6
- **Người làm:** Claude (luồng "GĐ1 vẽ UI")
- **Nhánh:** `claude/gd1-ban-ve-ui`
- **Brief:** không có (Claude tự vẽ)
- **Bản thiết kế đã duyệt:** bộ khung UI mẫu C, màu K12 · O20 · V12 · N6 · X1 (`docs/design/ui-kit/`, số trong `src/Client/UI/Kit/Tokens.luau`)
- **Trạng thái:** Đã duyệt. Tuán duyệt cả năm bản vẽ ngày 19/12/2026 (thẻ quyết định trong luồng "GĐ1 vẽ UI"), rồi tự chọn bộ màu 7 cấp: trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng. Ảnh đã vẽ lại bằng bộ màu đó. Các luồng dựng UI so với ảnh trong `docs/design/GD1/`.

## Mục tiêu
Có bản vẽ đã duyệt cho mọi màn hình GĐ1 cần, để luồng túi đồ (GĐ1.1), luồng giáp, đạn và súng (GĐ1.2, GĐ1.3) và luồng trạng thái xấu (GĐ1.4, GĐ1.5) dựng UI đúng một kiểu.

## Sẽ làm
Năm bản vẽ (bốn màn hình và một bảng chọn màu), mỗi bản có các trạng thái, chuột và cảm ứng, tiếng Việt và tiếng Anh:

1. **Túi đồ và trang bị** (`GD1.6-1a`, `1b`, `1c`): sáu ô trang bị (đội đầu, giáp thân, balo, cận chiến ở hàng trên; hai ô súng rộng ở hàng dưới), lưới balo, ô an toàn 2 ô ngay dưới balo, thanh trọng lượng bốn mức, bảng giữa xem món, bảng phải là chỗ vứt (rương đồ rơi). Trạng thái: ô trống, có đồ, độ bền thấp, hết độ bền, mác khóa; kéo thả nhận được và không nhận được; tách chồng; chuyển nhanh; dùng đồ sửa giáp (xem trước kết quả, trường hợp không sửa được); không có balo; món dùng được và gán ô dùng nhanh. Điện thoại: hai bảng và thẻ thao tác. Tiếng Anh và một ô kiểm chữ tiếng Đức dài.
2. **Lục đồ** (`2a`, `2b`): cùng màn với bản 1, bảng phải là thứ đang lục (xác lính có trang bị và balo, nút Lấy hết). Chọn giữa nhiều thứ lục được ở gần: danh sách cạnh tâm ngắm, lăn chuột hoặc vuốt để đổi, F để mở. Chờ mở vật chứa, rương đồ rơi, thùng đã lấy hết, balo đầy, tiếng Anh.
3. **HUD trạng thái xấu, dấu trúng, đèn** (`3a`, `3b`, `3c`): năm trạng thái (chảy máu, gãy xương, choáng có đếm ngược, đau, vết thương nặng có phần máu bị cắt), trạng thái tạm dừng ở căn cứ, báo ngắn khi mới bị, hiệu ứng màn hình choáng (mờ và rung nhẹ, ngắm lệch), dấu trúng xuyên giáp và bị giáp chặn, trúng đầu, trúng đầu bị giáp đầu chặn, hạ gục, súng săn nhiều viên trúng cùng lúc gộp thành một dấu, chỉ báo đèn (đèn pin cầm tay hoặc mũ có đèn, bật, tắt, độ bền, hết pin), chỉ báo hồi lăn. Điện thoại và tiếng Anh.
4. **Đổi cấp đạn và chế độ bắn** (`4a`, `4b`): ô vũ khí hiện cấp đạn trong băng và cấp sẽ nạp (khác nhau tới khi thay đạn), bảng chọn cấp đạn, thay đạn, thay xong, không có cấp khác, đổi chế độ bắn (một phát, loạt, liên thanh), balo đầy khi thay đạn (đạn cũ rơi thành rương đồ rơi dưới chân, theo lựa chọn của Tuán 19/12), đang cầm súng lên. Điện thoại: giữ và kéo nút thay đạn ra hình quạt các cấp, thả để chọn. Tiếng Anh.
5. **Bộ màu 7 cấp** (`5`): bộ Tuán chọn (trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng) trên ô trắng, khung kem, HUD ngày và đêm, kèm mô phỏng người mù màu. Cấp 7 là dải cầu vồng đứng yên (UIGradient), không chạy, không nhấp nháy. Lần gửi đầu có ba phương án B1, B2, B3; Tuán chọn bộ khác nên bản 5 chỉ còn bộ đã chọn.

Mọi số lấy từ bộ khung mẫu C: ô 62 (ô dùng nhanh 54, ô trang bị 79 × 62, ô súng 164 × 62), viền 3, bo 12, nút cao 44, khoảng cách 6, viền chọn 4 màu nhấn, dải bậc 4; màn PC 1600 × 900 ở UIScale 1, điện thoại 844 × 390. Nút và ô cảm ứng tối thiểu 44, ô chọn cấp đạn trên điện thoại 64.

**Đề xuất trong bản vẽ (thiết kế chưa nói, Tuán duyệt cùng bản vẽ):**
- Bố cục sáu ô trang bị như trên; ô trống hiện tên ô và hình mờ của món hợp ô.
- Số cấp ở góc ô chỉ cho món có cấp (giáp, giáp đầu, đạn, đồ sửa); mọi món trừ súng có dải màu bậc ở đáy ô; bảng giữa luôn ghi số bậc.
- Không mở vật chứa thì bảng phải là chỗ vứt đồ; mở balo cạnh rương đồ rơi thì bảng phải là rương đó.
- Chuyển nhanh bằng nhấp đúp hoặc chạm hai lần, theo luật của GĐ1.1; không bao giờ vứt đồ.
- Tách chồng bằng nút Tách ở bảng giữa hoặc giữ Ctrl khi kéo.
- Màn lục đồ có hàng thẻ các thứ lục được ở gần, để đổi mà không đóng màn.
- Phím: **T** đổi cấp đạn (luồng giáp, đạn đã gắn), **B** đổi chế độ bắn, **L** bật tắt đèn.
- Bảng chọn cấp đạn tự ẩn sau 1,5 giây (thông số tạm); chọn cấp không tự thay đạn, trên mọi máy như nhau (D-051 G19).
- Dấu trúng: trắng là xuyên, xanh xám có hình khiên là bị chặn, đỏ đậm là hạ gục, thêm vòng tròn khi trúng đầu; các viên trúng trong 0,1 giây gộp một dấu (thông số tạm).
- Không có hiệu ứng nhấp nháy nhanh.

## Không làm trong task này
- Không dựng UI trong Roblox. Mỗi luồng dựng phần của mình sau khi bản vẽ được duyệt: túi đồ và lục đồ (luồng Triển khai GĐ1), ô vũ khí, dấu trúng, đổi cấp đạn (luồng giáp, đạn và súng), HUD trạng thái, đèn, hồi lăn (luồng trạng thái xấu).
- Nút cảm ứng thật trên HUD làm ở GĐ6; bản 3c và 4b là thiết kế cho phần đó. Màn túi đồ và lục đồ dựng ở GĐ1 đã phải dùng được bằng cảm ứng.
- Ảnh món trong bản vẽ là ảnh tạm cắt từ ảnh xem trước của model có sẵn; icon thật làm ở luồng model. Tên món là tên tạm trung tính.
- Số trên ô (số viên, độ bền, trọng lượng, thời gian) chỉ là ví dụ.

## File sẽ sửa
- `docs/demos/GD1.6-ban-ve-ui.md` (phiếu này).
- `docs/design/GD1/` (11 ảnh PNG nét gấp đôi) và `docs/design/GD1/nguon/` (mã nguồn HTML, ảnh món tạm, font Kanit để vẽ lại).
- Sau khi Tuán chọn bộ màu: `src/Client/UI/Kit/Tokens.luau` (`Tokens.tier` 6 màu cho bậc 1..6, `Tokens.tierRainbow` các mốc của bậc 7, thay `tierExample` 5 màu ví dụ), `src/Client/UI/Kit/Style.luau` (`Style.tierColors(bậc)`: một màu, hoặc các mốc cầu vồng cho bậc 7), `src/Client/UI/Kit/Preview.luau` (dùng màu mới), `tests/UIKit.spec.luau` (thêm test: màu trong code khớp bộ đã chọn trong nguồn bản vẽ).

## Cách xem (Tuán tự làm)
1. `git checkout claude/gd1-ban-ve-ui`, mở thư mục `docs/design/GD1/` (cùng ảnh có ở thư mục dự án `thiet-ke/GD1/`).
2. Đọc theo thứ tự 1a, 1b, 1c, 2a, 2b, 3a, 3b, 3c, 4a, 4b, 5. Mỗi ảnh có số chú thích và lời giải thích dưới từng khung.
3. Bản 5: bộ màu 7 cấp đã chọn và cách nó hiện trên ô, HUD.

## Bằng chứng đính trong PR
Mười một ảnh trong `docs/design/GD1/`, mã nguồn HTML trong `docs/design/GD1/nguon/` (vẽ lại bằng Playwright: `node render.js <trang>.html <thư mục ra> 2`). Output `lune run tests/run` (test bộ màu 7 bậc).

## Giả thuyết cần thử
- Người chơi mới có nhận ra ngay món nào cấp cao hơn chỉ nhờ màu và số ở góc ô không.
- Kéo nút thay đạn ra hình quạt trên điện thoại có tự nhiên không, hay người chơi không phát hiện ra.
- Dấu trúng xanh xám có khiên đủ khác dấu trắng để biết đạn không xuyên giữa lúc bắn nhanh không.

## Tiêu chí đạt
- [ ] Đủ bốn màn hình theo tệp chia việc GĐ1, mỗi màn có các trạng thái, chuột và cảm ứng, tiếng Việt và tiếng Anh
- [ ] Mọi số và màu lấy từ bộ khung mẫu C (K12 · O20 · V12 · N6 · X1)
- [ ] Không có thao tác chỉ làm được bằng chuột phải hay rê chuột; nút cảm ứng tối thiểu 44
- [ ] Chữ chừa ít nhất 40% chiều dài cho bản dịch; không có chữ vẽ trong ảnh món
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn (bản 1c có ô kiểm tiếng Đức)
- [x] Tuán chọn bộ màu 7 cấp (19/12: trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng)
- [ ] CI xanh

## Câu hỏi cho Tuán (đã trả lời)
1. Bộ màu 7 cấp: Tuán chọn trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng (19/12).
2. Các đề xuất ở mục "Sẽ làm" (phím T, B, L, hàng thẻ trong màn lục đồ...): duyệt cùng bản vẽ (19/12).

## Bổ sung 20/12: túi đeo ngực, ngăn dùng nhanh và khung túi đồ ba cột (Đã duyệt 20/12)

Tuán chọn ngày 20/12 (D-084 đến D-087): mỗi ô dùng nhanh là một ngăn chứa đồ thật, nhận mọi món như ô balo; không đeo túi có 4 ngăn cố định (phím 4 đến 7, tạm); túi đeo ngực có ô riêng, có bậc, không độ bền, không hiện trên nhân vật, thêm 1 đến 3 ngăn (tạm), tối đa 7 ngăn (phím 4, 5, 6, 7, 8, 9, 0). Luồng Triển khai GĐ1 đã làm phần code (PR 71) và cần bản vẽ trước khi dựng.

Cùng ngày Tuán sửa ba lần trên bản vẽ:

1. "Ngăn dùng nhanh thì toàn bộ phải có màu giống nhau hết": mọi ngăn là cùng một ô trắng, có đồ hay trống, cố định hay của túi; ngăn trống hiện số phím màu xám. Thanh trên HUD là một thanh khung kem liền (viền 3, bo 16, đệm 6), túi chỉ làm thanh dài thêm.
2. Màn túi đồ chia ba cột như hai ảnh mẫu Tuán gửi (chỉ lấy cách chia, không lấy hình). Tuán chọn phương án A (ô balo nằm cạnh lưới balo ở cột 2) và vẽ lại cột 1:
   - **Cột 1 · Trang bị:** đội đầu và giáp thân là ô vuông 110 × 110 chồng nhau ở giữa; súng 1 và súng 2 là ô 226 × 110; cận chiến ô 110 cạnh súng 1; trọng lượng ở chân cột.
   - **Cột 2:** túi ngực (ô túi 100 × 100, hàng trên 4 ngăn cố định, hàng dưới ngăn của túi), balo (ô balo 100 × 100, lưới 5 cột, cả cột cuộn khi balo to), ô an toàn (2 ô).
   - **Cột 3:** chỗ vứt, hoặc vật chứa đang lục (xác, thùng, rương đồ rơi).
   - Màn 1600 × 900: cột 370, 474, 420, cách nhau 14, giữa màn. Điện thoại: cột 1 và cột 2 chồng trong một bảng cuộn bên trái (ô chứa 62, lưới 4 cột), bảng phải là cột 3.
3. Bỏ hàng "Cho vào ô" trên thẻ món, ở mọi chỗ: túi ngực và balo đều là chỗ chứa đồ, muốn dùng nhanh thì kéo món từ balo vào ngăn của túi ngực. Luật Tuán chốt (hỏi đáp 20/12, giả định Tuán đồng ý "tạm được"):
   - **Kéo thả:** kéo món từ balo, hoặc từ vật chứa đang lục, thả vào ngăn. Ngăn trống thả được thì sáng viền xanh; thả lên ngăn có đồ thì gộp hoặc đổi chỗ như ô balo (GĐ1.1). Kéo món từ ngăn xuống balo là cất lại. Điện thoại: giữ ngón tay một chút rồi kéo.
   - **Nhấp đúp, không mở vật chứa:** món dùng được trong balo vào ngăn trống đầu tiên theo thứ tự phím 4, 5, 6, 7, 8, 9, 0. Món dùng được là món có nút Dùng: đồ y tế, ăn uống, đồ sửa giáp, đèn cầm tay. Đạn không tính, vì thay đạn đã lấy được đạn ở balo; đạn và món khác giữ luật GĐ1.1 (lên ô trang bị hợp, không thì vào ô an toàn).
   - **Hết ngăn trống:** món nằm yên, hiện báo ngắn "Ngăn dùng nhanh đã đầy" (khóa chuỗi mới, đề xuất `bag.quick_full`, luồng dựng chốt tên).
   - **Nhấp đúp món trong ngăn:** món về ô trống đầu tiên của balo; balo đầy thì không làm gì.
   - **Đang lục vật chứa:** nhấp đúp vẫn chuyển qua lại giữa mình và vật chứa (GĐ1.1), không tự vào ngăn.

- **Bản đã vẽ lại:** 1a, 1b, 1c, 2a, 2b, 6 theo khung ba cột; 3a, 3c theo thanh dùng nhanh một màu. Bản 6: khu túi ngực ở cột 2 (không túi, túi 1 ngăn, túi 3 ngăn), thẻ món của túi (Cởi ra và Vứt mở, hoặc cùng bị khóa với lý do `bag.reason.rig_fit`, D-087 T7), cách cho món vào ngăn (kéo từ balo, nhấp đúp, báo hết ngăn), thanh HUD 4 và 7 ngăn, tiếng Anh, kiểm chữ dài tiếng Đức.
- **Đề xuất trong phần này** (Tuán duyệt cùng bản vẽ ngày 20/12):
  - **Thẻ món** thay cho bảng giữa cũ, vì ba cột chiếm hết chỗ. Bấm một món thì thẻ mở cạnh ô, mũi nhọn chỉ vào ô. Món ở cột 1, 2 mở sang phải, món ở cột 3 mở sang trái. Bấm chỗ khác hoặc Esc thì thẻ đóng.
  - **Bỏ hàng ngăn dùng nhanh ở đáy màn túi đồ**, vì các ngăn đã ở cột 2.
  - **Chip +N** ở góc ô túi là số ngăn túi thêm.
  - **Trang bị của xác ở cột 3** dùng hàng ô gọn 62, vì cột 3 hẹp hơn cột 1.
  - **Hình hộp** bên trái ô an toàn chỉ để thẳng hàng, không bấm được.
- Ảnh túi là ảnh tạm cắt từ ảnh xem trước của model túi có sẵn (`assets/models/Model Game/chest rig/`).

## Bổ sung 22/12: cụm vũ khí và thẻ giáp trên HUD (Đã duyệt 22/12)

Tuán yêu cầu ngày 22/12: nhìn một chỗ là thấy súng đang cầm, đạn, chế độ bắn, mức giáp và máu, gọn hơn; phong cách theo game mình. Bản vẽ: `docs/design/GD1/GD1.6-8a-cum-hud-pc.png`, `GD1.6-8b-cum-hud-trang-thai.png`; bản 3a vẽ lại theo. Nguồn số đo: `nguon/common.js` (`weaponCluster`, `apill`) và cuối `nguon/style.css`.

- **Cụm vũ khí, góc dưới phải** (thay ô vũ khí cũ của 3a, 3b, 3c):
  - Thanh khung kem như thanh dùng nhanh (viền 3, bo 16, đệm 6, cách 6), ba ô trắng cao 54: súng 1 và súng 2 rộng 124, cận chiến rộng 54; số phím 1, 2, 3 ở góc trên phải.
  - Món đang cầm: hình đủ màu, viền đỏ 4. Món không cầm: hình xám mờ 45%, số viên trong băng ở góc dưới trái. Ô chưa có súng: hình mờ 16%.
  - Trên thanh, canh phải: tên súng, chế độ bắn (phím B), ô cấp đạn trong băng (phím T), số viên trong băng cỡ 40 và số đạn mang theo cỡ 20. Băng dưới 25% (tạm) thì số chuyển đỏ nhạt. Cầm dao thì chỉ còn tên.
  - Chỉ báo đèn nằm ngay trên cụm.
- **Thẻ giáp, góc dưới trái:** một hàng hai thẻ ngay trên thanh máu, mũ bên trái, giáp thân bên phải; mỗi thẻ cao 36, chia đều chiều rộng 258: hình món, ô số cấp, độ bền "còn / tối đa", vạch độ bền (xanh, dưới 25% cam, hết thì đỏ và thẻ nền đỏ nhạt), vạch màu cấp ở đáy. Không mặc: thẻ viền nét đứt, chữ `hud.no_helmet`, `hud.no_armor` (tên khóa đề xuất).
- Máu, thể lực, đói, khát, trọng lượng và hàng trạng thái xấu giữ như 3a.
- Điện thoại: không có số phím, chạm một ô trên thanh vũ khí để đổi món; bố cục nút cảm ứng làm ở GĐ6.

## Bổ sung 22/12: HUD chừa hai bên và nút cảm ứng trên điện thoại (Đã duyệt 22/12)

Tuán yêu cầu sau buổi chơi thử GĐ2 (D-097): điện thoại chơi trọn vòng bằng cảm ứng ngay ở GĐ2, nửa dưới hai bên màn để trống trên cả PC và điện thoại, màn túi đồ, rương, giá vẫn phủ cả màn. Bản vẽ: `docs/design/GD1/GD1.6-9a-hud-hai-ben-pc.png`, `GD1.6-9b-hud-dien-thoai.png`, `GD1.6-9c-nut-cam-ung.png`, `GD1.6-9d-hud-can-cu.png`. Nguồn số đo: `nguon/ban-9-hud-hai-ben.html` (`dock` cho PC, `phone2` và `strip` cho điện thoại, tọa độ theo màn 844 × 390).

Bản 9 thay bố cục HUD của bản 3a, 3b, 3c và vị trí các cụm của bản 8. Hình từng phần (thanh vũ khí, ô, thẻ giáp, icon trạng thái) vẫn theo bản 8 và bộ khung mẫu C. Bản 3 chưa vẽ lại; chỗ nào khác nhau thì bản 9 thắng.

- **PC (9a):**
  - Giáp, máu, thể lực, đói, khát, trọng lượng và trạng thái xấu ở góc trên trái. Bản đồ nhỏ ở góc trên phải, chỉ báo đèn ngay dưới.
  - Giữa đáy: thanh vũ khí chồng ngay trên thanh dùng nhanh, hai thanh rộng bằng nhau (512). Ô súng đang cầm chứa cấp đạn, số đạn và chế độ bắn. Cuối thanh dùng nhanh có ô balo bấm được (phím Tab).
  - Báo ngắn ở giữa mép trên.
  - Nửa dưới hai bên trống.
- **Điện thoại (9b):** cấu trúc khác PC, theo bản ý tưởng Tuán gửi ngày 22/12, ưu tiên tay cầm.
  - **Trái:** cần di chuyển 120; khóa chạy 44 ngay trên cần (đẩy cần lên chốt để chạy, không nhấc ngón). Cần di chuyển phải tự làm, không dùng cần mặc định của Roblox.
  - **Phải:** bắn 84, ngắm 56, thay đạn 56 (giữ và kéo để chọn cấp đạn, bản 4b), lăn né 56. Không có nút nhảy.
  - **Dùng nhanh:** một nút 56 thay hàng ngăn. Nút hiện món đang cần nhất trong các ngăn (đang chảy máu thì hiện băng cầm máu, viền đỏ, kèm chữ việc sẽ làm); chạm là dùng. Giữ thì mở bảng các ngăn, kéo tới món rồi thả; thả ngoài bảng thì không dùng gì.
  - **Tương tác:** nút 60 ở chỗ cố định, chỉ hiện khi đứng gần vật, kèm chữ việc sẽ làm.
  - **Giữa đáy, rộng 316:** hai ô giáp nhỏ (vạch màu cấp, vạch độ bền), thanh máu kèm số, thanh thể lực mảnh chỉ hiện khi đang hao, trạng thái xấu ngay trên; dưới cùng là thanh vũ khí (ô đang cầm có cấp đạn, số đạn, nút chế độ bắn; ô súng kia; ô dao).
  - **Góc trên trái:** nút balo 46, vành ngoài là trọng lượng; đói, khát chỉ hiện ô nhỏ khi thấp.
  - **Góc trên phải:** nút đèn 44, vành ngoài là pin; bản đồ nhỏ 84.
  - Vùng chạm tối thiểu 44, kể cả ô vũ khí và nút chế độ bắn vẽ nhỏ hơn.
- **Căn cứ (9d):** cùng bố cục, ẩn thanh vũ khí, các nút bắn, ngắm, thay đạn, đèn và thanh thể lực. Trong khu tập bắn thì phần vũ khí hiện lại như lúc trong trận, số đạn mang theo ghi ∞.
- **Bảng nút (9c):** từng nút cảm ứng, kích thước, phím tương ứng trên PC và các trạng thái (đang chờ, bị khóa, đang bật).
- **Khác nhau giữa hai máy** (Tuán chấp nhận khi duyệt): PC có đủ hàng ngăn dùng nhanh, điện thoại chỉ có một nút; máu và giáp trên PC ở góc trên trái, trên điện thoại ở giữa đáy.
- **Chưa có luật, luồng dựng đặt thông số tạm trong Config:** cách chọn "món đang cần nhất" cho nút dùng nhanh, và mức hỗ trợ ngắm.
- Chữ trên nút (`Cầm máu`, `Mở thùng`, `Mở rương`, câu nhắc kéo thả) đều qua khóa chuỗi; tên khóa do luồng dựng chốt.

## Bổ sung 22/12: nút hủy khi đang dùng đồ và bản đồ toàn màn (Đã duyệt 22/12)

Tuán yêu cầu ngày 22/12: đang dùng đồ phải hủy được trên cả điện thoại lẫn PC; bản đồ nhỏ là hình tròn chỉ thấy một vùng quanh nhân vật, bấm vào thì hiện cả bản đồ. Bản vẽ: `docs/design/GD1/GD1.6-9e-nut-huy.png`, `GD1.6-9f-ban-do-pc.png`, `GD1.6-9g-ban-do-dien-thoai.png`. Nguồn số đo: `nguon/ban-9-hud-hai-ben.html` (`useBar`, `mapPanel`, `raidMap`, `baseMap`).

- **Nút hủy (9e):**
  - Nút tròn đỏ 44, dấu ✕, gắn ở đầu phải bảng tiến độ dưới tâm ngắm (`UI/ProgressHud`); bảng hiện lúc nào thì nút hiện lúc đó. Dùng chung cho mọi việc có thanh tiến độ: dùng đồ, thay đạn, lục đồ.
  - Bấm bằng chuột hoặc chạm. PC thêm phím X (hành động `cancel`), chữ phím hiện ở góc nút. Không dùng Esc, không dùng chuột phải.
  - Điện thoại: bảng tiến độ rộng 216 tại (300, 214) trên màn 844 × 390, nút hủy ngay bên phải; trong lúc đó chữ gợi ý cạnh nút dùng nhanh ẩn đi.
  - Hủy xong: bảng tắt ngay, món không bị trừ, hiện báo ngắn "Đã hủy" ở giữa mép trên (khóa chuỗi mới, luồng dựng chốt tên).
  - Bản vẽ chỉ thêm cách hủy bằng nút và phím; các luật đang có về việc gì làm đứt việc đang làm thì giữ nguyên.
- **Bản đồ toàn màn (9f PC, 9g điện thoại):**
  - Mở: bấm hoặc chạm vào bản đồ nhỏ; PC thêm phím M (hành động `map`), chữ phím hiện dưới bản đồ nhỏ.
  - Bảng khung kem ở giữa màn, nền phía sau tối đi, game không dừng. Bản đồ vuông thấy cả map, hướng bắc ở trên, không xoay: PC cạnh 640, điện thoại cạnh 276. Bên phải là tiêu đề, tên place, nút đóng và chú thích; chú thích chỉ liệt kê thứ có trên bản đồ của place đó.
  - Đóng: nút ✕ (PC 40, điện thoại 44), phím M lần nữa, hoặc bấm ra ngoài bảng. Mở túi đồ hay bị trúng đạn thì bảng tự đóng.
  - Trên bản đồ: mũi tên trắng là mình và hướng đang nhìn; vòng nét đứt là vùng bản đồ nhỏ đang thấy. Trong trận có điểm rút (tròn xanh lá, kèm tên), khu nhiệm vụ, khung trại lớn, vật cản. Căn cứ có các khu của sảnh kèm tên khu. Không hiện địch, rương hay người chơi khác.
  - Điện thoại: tên trên bản đồ trong trận ẩn bớt, chạm một điểm rút thì hiện tên điểm đó; cần di chuyển vẫn dùng được, các nút bên phải và dải giữa đáy bị che.
  - Đang mở bản đồ vẫn đi lại được, không bắn và không dùng đồ.
  - Trong phòng riêng không có bản đồ (HUD căn cứ đang ẩn ở đó).
  - Chưa có phóng to, kéo bản đồ, đánh dấu điểm; map thật lớn hơn thì vẽ thêm sau.

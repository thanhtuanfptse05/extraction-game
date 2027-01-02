# Tiến độ và việc tiếp theo

**96/97 · [Kiểm tra F cục bộ](demos/GD4-tich-hop-F.md)** · Nhóm 16 và 17 đã kiểm. 942/942 bài đạt. Chờ 15.03 trên điện thoại thật. Đã lên game Dev riêng tư ngày 01/01/2027 (mục 8). Chưa nghiệm thu phát hành.

**Phiên mới** · Gửi [đoạn tiếp quản](PROMPT-TIEP-TUC.md). Phiên AI tự đọc [luật chung](../AGENTS.md) và [bàn giao hiện hành](BAN-GIAO-AI.md), kiểm đúng nhánh và đối chiếu sổ. Các mốc trước C86 và các lệnh tạm dừng cũ thuộc lịch sử.

## Ai đang giữ việc gì

Bên nào đang mở thì làm chính, mỗi lúc chỉ một bên sửa một việc (D-173). Nhận việc thì thêm một dòng; xong hoặc dừng thì xóa dòng và ghi trạng thái ở dưới.

| Việc | Bên giữ | Nhánh | Từ ngày |
|---|---|---|---|
| GĐ0.8 làm nốt 5 phần còn mở sau đợt tái cấu trúc ([phiếu](demos/GD0.8-kien-truc-phan-con-mo.md), Tuán chọn “Làm hết cả 5 phần” ngày 02/01): trạng thái xấu và thuốc về một cửa, chỉ số cộng dồn, bốn máy trạng thái, server soát tốc độ chạy, bãi tập ra khỏi `WeaponService`, máy kiểm hồ sơ. Phiếu đã duyệt 02/01. Thêm phần G ngày 03/01 theo lời Tuán: gỡ sảnh khối xám cũ, place căn cứ chỉ dùng sảnh Cửa Hầm. Code 7 phần đã xong trên nhánh (PR 216, test 1179/1179, kiểm toán 9/9 bằng 0), đã chạy thử Studio một người ngày 03/01 (kết quả ở phiếu; chưa thử các luồng hai người), **chờ Tuán merge**. Đụng `Server/Core` (trạng thái, súng, trận), `TradeService`, `PvpQueueService`, `RoomService`, `RangeService`, ba controller di chuyển và bắn | Claude | `claude/project-thread-5w3rsp` | 02/01/2027 |
| Nhận lỗi và sửa cơ chế khi Tuán chơi thử. Các PR tới 212 đã vào `main` (`3480822a`) và lên game Dev ngày 02/01: căn cứ v178 (15:50), trận v91 (16:01), gồm 13 lỗi theo lời Tuán “xem còn gì sửa hết di” ([phiếu](demos/GD4-sua-loi-02-01.md)). Chờ Tuán chơi thử | Claude | `claude/project-thread-p7oh2x` | 01/01/2027 |
| Bản 2D đúng tỉ lệ cho mọi place ([phiếu](demos/GD5-ban-2d-moi-map.md), PR 201 đã vào `main` ngày 02/01, Claude merge theo lời Tuán “tự merge đi”): đợt 1 và 2 đã xong, chờ Tuán xem [báo cáo](design/map-moi/ban-2d/bao-cao-dot-2.md). Bản dùng chung cho mọi phiên đặt ở `Roblox Design\Ban-2D` trên máy, thay đổi ghi vào `thay-doi.js`. Hồ Marlow đã sửa được từng món như Sảnh (02/01). Còn lại: đo 20 món Hồ Marlow trong Studio; phần còn lại của đợt 3 và đợt 4 chưa duyệt | Claude | `claude/project-thread-fesw5a` | 01/01/2027 |
| GĐ5.6 cơ chế năm con quái với khối tạm ([phiếu](demos/GD5.6-nam-con-quai.md), PR 198 vào `main` ngày 02/01, Claude merge theo lựa chọn “Claude merge luôn” của Tuán trên thẻ). Đã thử ba lần trong Studio trên Hồ Marlow. Còn lại: Tuán chơi thử bằng súng thật và điện thoại, chỉnh số; model, hoạt ảnh, tiếng kêu của năm con chưa có. Chưa lên game Dev | Claude | `claude/project-thread-wv25j0` | 01/01/2027 |

- **02/01/2027 · [Xếp lại toàn bộ code thành 4 lớp](demos/GD0.7-kien-truc-4-lop.md)** · Cả 8 đợt đã vào `main` (PR 213 và PR 215, `dd5727ff`). Code nay chia theo thư mục của lớp: `Shared/Core`, `Shared/Systems`, `Shared/View`, `Shared/Util`, `Server/Core`, `Server/Systems`, `Server/Presentation`; luật ở [kien-truc.md](kien-truc.md). **Nhánh viết theo đường dẫn cũ** (`Shared/Util/X`, `Server/Services/X`): merge `main` rồi chạy `lune run tools/kien-truc/chuyen ghi`. Đã chơi thử đủ vòng trong Studio bằng bản dựng cục bộ với map thử, một người chơi (mua, rương kho, sửa giáp, bắn, nhặt, trúng đạn, dùng thuốc, chết, rút): không có dòng đỏ do code game. **Chưa thử:** gục và được cứu (cần hai người chơi), đi giữa căn cứ và trận, lưu dữ liệu thật, map thật. Chi tiết ở mục "Tiêu chí đạt" của phiếu. Năm phần còn mở để Tuán chọn ở cuối mục "Tiêu chí đạt" của phiếu.
- **02/01/2027 · [Tích hợp âm thanh 20 khẩu](demos/GD6.3-tich-hop-am-thanh-sung.md)** · Mã trên `codex/gd4-sung-am-thanh`. Studio đo được tín hiệu 338/338 đoạn. Đã kiểm 20 bộ mốc, M134, 58 đường đạn, hai bản dựng và 1.012 bài thử. Đã đồng bộ 13 tệp của `e6af1c57` vào căn cứ ExtractionDemo. Mở Play ở trường bắn cho Tuán, kiểm 20 model và tín hiệu M4A1. Phím thử riêng biến mất khi dừng Play. Còn nghiệm thu nghe cùng hình, hai người và điện thoại. Chưa đồng bộ place trận, merge hay publish.
- **01/01/2027 · [Âm thanh 20 khẩu súng](demos/GD6.3-am-thanh-sung.md)** · Tuán đã chốt đủ 315 mục theo súng và 23 mục dùng chung trên nhánh `codex/gd4-sung-am-thanh`. 20 đoạn nghe nhanh chỉ để so sánh. Bộ chốt ở `extraction-game-chay-thu/GD6.3-am-thanh-sung/ABC-v2/Da-chot-20270101/` gồm phiếu gốc, bảng CSV, `manifest.json`, 338 WAV và 338 MP3 đã kiểm. Mở `Nghe-va-chon.html` ở thư mục cha để xem lại kèm hoạt ảnh. M134 dùng tiếng cơ khí đã chọn, chưa có lớp mô-tơ điện riêng. Đạt AUDIO-A3.
- **01/01/2027.** PR tổng 193 (toàn bộ đợt Codex, rà soát, sửa P0 và lỗi kiểu) đã vào `main`; PR 183 đến 192 đã đóng kèm ghi chú. Việc mới mở nhánh mới từ `main`. Đợt sửa thứ hai (ba P2, hai P3, các chỗ lệch L2 đến L5) đã vào `main` bằng PR 194; giao diện L6 bằng PR 195.
- Phiên Claude ngày 01/01 đã rà soát và đồng bộ tài liệu: [kết quả rà soát](soat-du-an-2027-01-01.md). Nhật ký quyết định có thêm D-139 đến D-217; sổ CX đã đóng.

- **Gói vật liệu của 461 mẫu PBR, tạo lại 02/01/2027.** Các gói của PR 203 thuộc tài khoản đăng nhập Studio, không thuộc tài khoản chủ game. Khi đưa code lên place căn cứ online, Studio tự tạo lại 300 gói rồi gặp 429. Đã tạo nốt 161 gói trong place đó và ghi cả 461 mã mới vào `src/Server/FieldSurfaces.rbxmx`. Play căn cứ bằng kho giả hiện đúng giáp, mũ, súng và không có dòng đỏ. Studio vẫn báo 272 dòng đỏ lúc mở place và 22 cảnh báo quyền lúc bấm Play, chưa rõ nguyên nhân: cần xem trên máy chủ thật sau khi Publish. Tạo lại gói thì mở place online của game Dev và khởi động lại Studio trước, vì trong cùng phiên Studio trả lại gói cũ.

- **[QS17 · Vật liệu trang bị](demos/bang-chung/GD4-giap-mu/qs17/README.md)** · 02/01/2027 · D-210, [PR 203](https://github.com/thanhtuanfptse05/extraction-game/pull/203). [So 8 cặp ảnh](demos/bang-chung/GD4-giap-mu/qs17/index.html). Đủ 461 mẫu PBR. Base và Raid đều nạp 81/81 gói, 631 mảnh có ảnh màu, 0 lỗi TexturePack trong lượt cuối. Thử mất PBR rồi mặc lại, khôi phục tóc khi tháo đồ. Đạt 974/974 bài. Tuán duyệt tự merge riêng PR này khi kiểm đạt. Chưa publish, còn kiểm Dev và điện thoại thật.

- **[QS16 · Giáp, mũ và icon trong Base và Raid](demos/bang-chung/GD4-giap-mu/qs16/README.md)** · 02/01/2027, `codex/tiep-quan-gd4-giap-mu` từ `81fb1ba4`. [PR 203](https://github.com/thanhtuanfptse05/extraction-game/pull/203) · D-195 đến D-209. [Xem 12 bộ](demos/bang-chung/GD4-giap-mu/qs16/index.html). Đã tích hợp 24 model, 24 icon và 96 ảnh dự phòng. Quyền Use chỉ cấp cho Extraction Dev và MCG_LTB. Play cục bộ đạt 18 lượt mỗi place và hai máy khách trong Raid. Kiểm 970/970. Studio có cảnh báo TexturePack 429. Cần kiểm trên thiết bị thật và khi Dev tải vật liệu. Xem cập nhật QS17, chưa publish.

- **[QS15 · Độ nét và camera sát tường](demos/bang-chung/GD4-giap-mu/qs15/README.md)** · [Kéo so 10 cặp ảnh](demos/bang-chung/GD4-giap-mu/qs15/index.html) · [Sau vai](demos/bang-chung/GD4-giap-mu/qs15/so-sau-vai.png) · [Sát tường](demos/bang-chung/GD4-giap-mu/qs15/so-tuong.png). 01/01/2027, `codex/tiep-quan-gd4-giap-mu`. Giữ dáng QS13, giảm cạnh sáng răng cưa trên giáp và mũ. Mức 03 còn bậc ở biên mảnh. Đã xử lý P2 che tâm khi tường ép camera. Play Base PC đạt 12/12 bộ khi ngắm, thử sát tường và Inspect đạt. Kiểm tệp Base và Raid đạt, 945/945 bài kiểm tra. Đã dọn hai bản thử QS14 và bản Base xuất kèm trong nhánh giáp. Còn cặp QS15 và hai đầu vào của bộ dựng, kiểm lại mỗi place đạt 62 cụm. Tuán đã duyệt ở QS16, chưa phát hành.
- **[QS14 · Góc chơi và độ nét](demos/bang-chung/GD4-giap-mu/QS14-goc-nhin.md)** · [So ảnh trực tiếp](demos/bang-chung/GD4-giap-mu/QS14-goc-nhin.html). Đã sửa giáp che tầm nhìn khi đổi bộ trong lúc ngắm ở phòng thử. Play Base sau khi mở lại tệp đạt 12/12 bộ. Vẫn còn răng cưa ở cạnh mảnh khi hạ đồ họa và P2 che tâm khi tường đẩy camera vào người. Đã so phương án ẩn trong Play, chưa sửa camera chính.

- **[QS14 · 12 bộ giáp và mũ trên R15](demos/bang-chung/GD4-giap-mu/QS14.md)** · [Ảnh trong Base](demos/bang-chung/GD4-giap-mu/qs14-truoc.jpg) · [Cấp 7 nặng](demos/bang-chung/GD4-giap-mu/qs14-mac-7.jpg) · [24 icon](demos/bang-chung/GD4-giap-mu/qs14-icons.png). 01/01/2027, nhánh `codex/tiep-quan-gd4-giap-mu`. Đã kiểm 24 GLB, 62 cụm trong Base và Raid, Play Base 12/12 bộ và Inspect M4A1. Cả hai bộ vật liệu nạp cục bộ dù Studio báo 429 ở TexturePack. 942/942 bài đạt. Chờ Tuán duyệt model 3D. Chưa gắn vào kho và HUD, chưa publish. Trước PR cần đối chiếu số quyết định với `origin/main` vì cùng có D-195.

- **[QS13 · Giáp cấp 7 giữ tấm ngực liền](design/model/quan-su-2d-qs13/so-cap-7.png)** · [Giáp thân cấp 3–7](design/model/quan-su-2d-qs13/giap-than.png) · [Đủ 7 cấp](design/model/quan-su-2d-qs13/tong-quan.png) · [So từng bộ](design/model/quan-su-2d-qs13/index.html). Vai nặng cấp 5–7 còn hai lớp như cấp 3–4. Đã khôi phục đúng mẫu cấp 7 Tuán chỉ, chỉ thử thêm chi tiết ở khóa sườn và đai. Tuán đã duyệt mẫu. Xem bản dựng QS14 ở trên.

- **01/01/2027 · [Dọn bản thử giáp](demos/GD4-giap-mu.md)** · Đã dọn 20 bản A1–A5, QS7–QS11, ba tệp dựng trung gian và ba khóa cũ. Kiểm lại Base/Raid QS12, 68 tệp Studio và ZIP đều đạt. Còn 46,88 MiB bộ nhớ đệm thử cũ ở thư mục cài Studio do chặn xóa.

- **01/01/2027 · [Thử răng cưa trên giáp QS12](demos/bang-chung/GD4-giap-mu/QS12-rang-cua.md)** · Trong Play Base trên PC, mép kính và viền vàng mượt hơn ở mức đồ họa cao. Trên tấm thử ở mức thấp, vạch mảnh in lên bề mặt liền nét hơn vạch dựng nổi. Đã trả cài đặt Studio về ban đầu. Chưa thay model hay đồ họa trong game.

- **01/01/2027 · [Giáp và mũ, 7 cấp](demos/GD4-giap-mu.md)** · D-200 đến D-203. [QS12 · Độ nét và đối chiếu mẫu](demos/bang-chung/GD4-giap-mu/QS12.md). Giữ sơn lì A, chỉnh chốt quai, mũ kính, góc vai và 24 icon chính diện. Đã mặc thử 12 bộ trong Base, thử M4A1 cấp 7 nặng. 942/942 bài đạt. [QS10 và phím thử](demos/bang-chung/GD4-giap-mu/QS10.md). Đã kiểm tệp Raid, chưa Play Raid và điện thoại thật. Chờ Tuán xem trước khi nối 24 mã vào kho và HUD. Chưa tải lên Roblox.

- **01/01/2027 · Bản trước của giáp cấp 3 và 7, lưu để đối chiếu.** Theo yêu cầu “tạo mẫu cấp 3 và 7 lại đi”, xem `build/giap-mu-cap-3-7/cap-3-7-v2.png` trên nhánh `codex/tiep-quan-gd4-giap-mu`. Trái là cấp 3, phải là cấp 7, trên nhẹ, dưới nặng. Giữ nét riêng từng bộ, lấy khối ngực vát cạnh và vạch chéo từ `mau-tham-chieu.png` cùng thư mục. Thay túi bằng một tấm che bụng thu về eo, không dùng rằn ri. Chỉ có ảnh ý tưởng mặt trước. Chưa sửa model, icon hay game.

## Lỗi đang mở và việc còn lại sau rà soát

Lỗi P0 trao đổi (người thứ hai mất món vừa nhận) đã thử lại trong Studio với hai người chơi ngày 01/01/2027: đổi trọn hai lần, hủy, chết, rời đều đủ đồ và tiền.

Lỗi P2 đi xuyên tường tầng trệt hai buồng thang ở căn cứ đã sửa ngày 02/01/2027 bằng sáu khối chặn trong `tools/base16/build.luau`. Đã thử trong Studio cả sáu mặt: đi, chạy và lăn đều không lọt, lên xuống thang 4/4 lượt không vướng, camera không nhìn xuyên ra ngoài.

Chi tiết, nguyên nhân gốc và kịch bản thử ở [kết quả rà soát 01/01](soat-du-an-2027-01-01.md). Đã sửa ngày 01/01: lỗi P0, lỗi kiểm kiểu, ba P2 và hai P3. Các bản sửa có test nhưng chưa bản nào được thử lại trong Studio.

| Mức | Lỗi |
|---|---|
| P3 | Căn cứ: Trạm rửa giày lệch 0,14 stud về phía bắc so với bản quy hoạch. |
| P3 | Căn cứ (sảnh Cửa Hầm): đứng tại quầy súng và quầy giáp thì tên khu chỉ hiện "Base", vì không khối khu nào phủ hai chỗ đó. Tái hiện: vào căn cứ, đi tới hai quầy, nhìn tên khu trên HUD. Thấy khi chạy thử GĐ0.8 ngày 03/01; sửa ở bản dựng sảnh (`tools/base16`), chưa sửa. |
| Cần thử | Các lỗi trong [phiếu sửa 02/01](demos/GD4-sua-loi-02-01.md): đã thử Studio một người. Còn hai người chơi thật, điện thoại thật, và nghe tiếng vỏ đạn cùng hình. |
| P3 | Căn cứ: lần đầu vào game, người ngoại cảnh ở gần có thể trắng xám hoặc thiếu mảnh dưới nửa giây. Tuán đã chấp nhận; phân tích ở [phiếu](demos/GD4-npc-ngoai-canh.md). Còn thử điện thoại thật. |
| Cần thử | Thoát game giữa trận PvP (hòm xác, điểm hạ) và bấm Về căn cứ ngay lúc chết: phần nối engine chưa có test, thử với hai tài khoản. |
| Cần thử | Cấp hòm theo mức ở Hồ Marlow: mức Khó đã đo trong Studio (254 hòm, đúng một hòm cấp 7). Còn mức Thường và cảm giác khi chơi thật. |
| P2 | Mua bán và chế tạo chỉ bật ở game Dev; phải mở cho game chính trước khi phát hành. |
| P3 | Hàm khóa kẻ gian lận chưa có nơi gọi; cần thiết kế lệnh quản trị trước. |
| P3 | Hòm cấp 6 và 7 ở Hồ Marlow cắm vào tường tới 0,35 stud tại P01, P04, P06, P08, P09, P11, P14, P16; hòm cấp 5 mức Thường 0,55 stud tại P04, P09; bốn hòm cấp 3 chạm đồ bày ở P02, P03, P06. |
| P3 | Balo: bắn vài viên rồi mở túi thì ô súng vẫn ghi số đạn cũ (ví dụ 30/30 sau khi bắn 9 viên), trong khi góc màn hình ghi đúng 21. Thay đạn xong thì ô súng đúng lại. Nguyên nhân thấy trong code: `WeaponService` trừ đạn khi bắn nhưng chỉ báo túi đồ đổi lúc thay đạn. Có từ trước đợt tái cấu trúc; thấy khi chạy thử ngày 02/01, chưa sửa. |

Tám chỗ lệch L1 đến L8: Tuán đã chọn ngày 01/01 (D-174 đến D-177). Đã làm: cấp hòm theo ba mức (L2), bậc phòng cho bàn chế (L3), vật liệu nâng giường (L4), kinh nghiệm hạ Trùm (L5), giao diện nâng phòng và sửa giáp ([phiếu](demos/GD4-nang-phong-sua-giap-ui.md), L6). Còn lại: rương 15 và 30 ô làm sau (L1); phần dính Robux để tới khi game xong (L7); nguồn 12 mã trang bị cấp 7 để sau (L8). Mốc 50 trận khó của D-140 cần đo lại vì mỗi trận Khó nay có một hòm cấp 7.

## Tiếp quản từ ngày 26/12

**Cập nhật 01/01/2027, giờ Việt Nam.** Tuán duyệt và merge. Từ 26/12 đến 01/01 Codex làm chính toàn dự án; từ 01/01/2027 bên nào đang mở thì làm chính (D-173). Trên máy TJOL làm việc ở `extraction-game-tich-hop`, nhánh `codex/tiep-quan-gd4-tich-hop`. Thư mục `extraction-game` bên cạnh giữ bản Menu DEV V2 cục bộ. Không chuyển việc sang bản đó khi đọc bàn giao.

| Cần biết | Nguồn hiện hành |
|---|---|
| Từ khi Codex tiếp quản đã làm gì | [Tổng hợp từ 26/12](LICH-SU-CODEX.md), gồm việc cục bộ, 12 nhánh cơ chế, mỹ thuật, bản thay thế, 232 commit đến `15e5fabb` |
| Tiến độ so với mục tiêu cả game | [Kế hoạch GĐ0–9](ke-hoach-trien-khai.md), [task theo giai đoạn](TASKS.md), [nhật ký quyết định](design/nhat-ky-quyet-dinh.md) (bản gốc, tới D-194) và [lời gốc trong sổ CX](design/quyet-dinh-moi.md) |
| Kết quả từng ca | [17 nhóm](TIEN-DO-TICH-HOP.md#tiến-độ-theo-thứ-tự-tích-hợp), [sổ 97 mục](tasks/GD4-tich-hop.md), [tra từng phiếu](TASKS.md#tra-từng-phiếu-trong-17-nhóm) |
| Bản để mở và cách phục hồi | [Hướng dẫn bàn giao](BAN-GIAO-AI.md), [quy trình dựng 16B](../tools/base16/README.md), [chuỗi sao lưu](BAN-GIAO-AI.md#sao-lưu-và-phục-hồi) |

### Mốc hiện hành

- **Nền dự án.** GĐ0–3 đã có trên main tại `3d4cbff4`. GĐ4–7 có phần triển khai song song và được kiểm trên nhánh tích hợp. GĐ8–9 còn trong kế hoạch. Dùng điều kiện từng giai đoạn để đánh giá mức hoàn thành sản phẩm.
- **Bản game.** C86 `dace5745` có Precision, 20 súng C và 86 phụ kiện C. Base và Raid ở `build/Base16B-16.04` theo `197d95cc`. Base cục bộ cần 1.260 mesh trên PC. [Bàn quy hoạch](../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham.html) đã theo B và vành V3.
- **Kết quả.** 10 mục Tuán duyệt và 86 mục Codex kiểm theo CX-043, tổng 96/97 (99,0%). Nhóm 15 đạt 2/3. Cả 16 và 17 đã kiểm. [Lượt F](demos/GD4-tich-hop-F.md) tại `e7719542` có 925/925 bài, hai client cục bộ và thử phục hồi. Các commit tổng hợp sau F chỉ sửa hồ sơ.

### Khi Tuán giao tiếp tục

1. Ưu tiên [15.03 trên điện thoại thật](demos/GD4-tich-hop-15.03.md). Xác định bản Dev phù hợp trước khi thử. Kiểm Anh và Việt, vùng chạm, icon kho, hai khay, hai vòng, kéo thả, Gun 2 có súng, HUD và lưu khi vào lại. Đã kiểm PC và giả lập. Giữ trạng thái chờ tới khi có bằng chứng máy thật.
2. [Danh sách việc ngoài sổ](TIEN-DO-TICH-HOP.md#việc-tồn-đọng) gồm phím F tại quán, tiếng thật, quyền tài nguyên, lưu bền, giao dịch, tổ đội và hòm GLB. Kiểm đúng điều kiện của DEV-01–05. Những ca này không làm tăng mẫu số 97.
3. Trước khi trình nghiệm thu, đối chiếu thay đổi sau mốc F, tiêu chí từng giai đoạn, CI, lỗi, hai bản dựng và phục hồi. Theo [quy định](../AGENTS.md) và [luật dự án](../CLAUDE.md). Chỉ publish khi Tuán giao rõ cho lần đó.

## Nhật ký giữ lại để tra cứu

Các đề xuất thử F4, chờ giao GĐ4 và dừng trước nhóm 16 dưới đây thuộc thời điểm cũ. Dùng bảng đầu tệp để chọn việc tiếp.

<details>
<summary>Nhật ký các lượt tích hợp trước khi kiểm C86</summary>

**Lịch sử trước kiểm Studio · 15.03 · Mã game `dace5745` · 86/97 mục.** Đã tích hợp [86 phụ kiện C](demos/GD4-tich-hop-15.03-Phu-Kien-C86.md) cùng 20 súng C và [HUD Precision](demos/GD4-tich-hop-15.03-HUD-Icons.md). Mở hai place ở `build/Icon-Phu-Kien-C86/` theo [bàn giao](BAN-GIAO-AI.md). Đã dựng bằng Rojo, không chạy test hay Play theo yêu cầu. Còn kiểm điện thoại thật. Chưa publish, dừng trước 16.01.

**Lịch sử trước C86.** Bản CX-083 ở `build/Xong-Precision` có 20 súng C và HUD Precision. Kết quả 924/924 thuộc mốc này.

**Xong · Tạm đóng gói 15.03 sau CX-082** · Game `98f47587` trên `codex/tiep-quan-gd4-tich-hop`. [Phiếu đóng gói](demos/GD4-tich-hop-15.03-Xong82.md) · [Ảnh và kết quả](demos/GD4-tich-hop-15.03-Icon102.md). 86/97 (88,7%), đạt đến 15.02. Tuán đã duyệt mẫu Mobile và giao áp dụng. 15.03 vẫn chờ kiểm điện thoại thật. Dừng báo trước 16.01, chưa publish.

**Lịch sử các lượt UI, mới trước**

[CX-082 · Icon Mobile](demos/GD4-tich-hop-15.03-Icon102.md) · Tuán duyệt mẫu CX-081. Đã dùng chung cho 538 mã, không đổi ảnh. Mỗi build giảm 20.144 byte. 918/918 bài đạt. 15.03 mở chờ máy thật, 86/97, chưa sang 16.01 hay publish. Các mốc dưới là lịch sử.

[CX-081 · Thử 24 icon Mobile](demos/GD4-tich-hop-15.03-Icon101.md) · Chỉ thử trong Studio, dùng lại ảnh 96 px. Bản game giữ f0009743. Chờ duyệt mẫu và kiểm máy thật. 15.03 mở, 86/97, chưa triển khai rộng hay publish.

[CX-080 · Nén toàn bộ icon đóng gói](demos/GD4-tich-hop-15.03-Icon100.md) · Tuán duyệt CX-079. 1.950 ảnh trùng từng byte RGBA, mỗi build giảm 3,65 MB. 917/917 bài đạt. 15.03 mở chờ máy thật, 86/97, chưa sang 16.01, chưa publish. Các mốc dưới là lịch sử.

[CX-079 · Chỉ giữ tối ưu dung lượng](demos/GD4-tich-hop-15.03-Icon99.md) · Bỏ tăng nét CX-078. Giữ nén bảng màu trên nền CX-077. Dừng thử độ nét, không chờ duyệt ảnh CX-078. 15.03 mở chờ máy thật, 86/97, chưa sang 16.01, chưa publish. Các mốc bên dưới là lịch sử.

[CX-078 · So ảnh khay Trade](demos/GD4-tich-hop-15.03-Icon98.md) · Tăng độ nét và giảm 3,55 MB mỗi build so với CX-077. 916/916 bài đạt. Chờ duyệt ảnh và thử điện thoại thật. 15.03 mở, 86/97, chưa sang 16.01, chưa publish.

[CX-077 · Độ nét Trade](demos/GD4-tich-hop-15.03-Icon97.md) · Tuán đã duyệt ảnh CX-076. Đã thêm ảnh thu nhỏ riêng cho hai khay giao dịch, 96 px PC và 25 px cảm ứng (súng 60 px). 915/915 bài đạt. Chờ duyệt CX-077 và kiểm điện thoại thật. 15.03 mở, 86/97, chưa sang 16.01, chưa publish. Mốc đóng gói CX-076 bên dưới là lịch sử.

**Xong · Tạm đóng gói 15.03 tại `8e800bfe`** · [CX-076 và ảnh kiểm tra](demos/GD4-tich-hop-15.03-Icon95.md). Đã khôi phục icon cũ, giữ nguyên 20 súng ngang và 86 phụ kiện. Dừng tại 86/97. Chờ Tuán duyệt ảnh và kiểm điện thoại thật. Chưa chuyển 16.01, chưa publish.

[CX-075 · Rà UI](demos/GD4-tich-hop-15.03-Final.md) · Đã thử hai client cùng Base, nhận và từ chối lời mời, hủy và hoàn tất giao dịch. Sửa tên dài, thẻ mời, khay giao dịch, bản đồ và chữ khi theo dõi. 15.03 mở chờ Tuán duyệt và kiểm máy thật. 86/97, dừng trước 16.01.

[CX-074 · Bộ icon](demos/GD4-tich-hop-15.03-Icon.md) · 31/12 · 15.03 mở, 86/97. Tuán duyệt icon viền mảnh b5c2266d. Đã rà 538 ID, sửa HUD và túi trong Raid, tách giỏ bên phải trên màn hình nhỏ. Tuán chốt bộ 92. Đã tích hợp 20 súng chỉ góc ngang sau 4cc9867c. Chờ duyệt Raid, shop ba khung và kiểm máy thật.

[CX-073 · Thẻ tương tác và Inspect](demos/GD4-tich-hop-15.03-Inspect.md) · Tuán đã duyệt bản vẽ. Đã triển khai thẻ PC và mobile, nút mắt cho súng đang cầm và Xem kỹ cho 14 món sưu tầm cấp 7. Camera Inspect dùng tay khối đồng nhất theo màu từng tay. 9.835 mẫu của 14 món trùng tư thế trên 5 cấu hình. Tuán duyệt kiểu tay và Inspect súng cả có lẫn không phụ kiện. Đã kiểm phụ kiện 20 khẩu trên PC và giả lập iPhone 7, 327 cấu hình mỗi bên. Sửa ẩn băng AUG và vị trí tay khi cầm băng. Mốc trước, hai client Raid đã kiểm hiện và dọn đủ 14 món với người cầm R6 và R15. 912/912 bài đạt. Giữ 15.03 mở chờ Tuán duyệt góc người đứng cạnh (40/40 PC, 40/40 HUD cảm ứng trong Studio) và kiểm thiết bị thật. Chưa publish.

[DEV-05 · GLB hòm xác Bản 4](tasks/GD5-hom-xac-GLB-Dev.md) chờ kiểm riêng trên Dev. Tiếng Anh là ngôn ngữ chính.

[Bàn giao AI · kế hoạch A–F](BAN-GIAO-AI.md) · [Prompt tiếp tục](PROMPT-TIEP-TUC.md)

CX-072 · Đã ẩn Dev trên cảm ứng, sửa viền và chữ nhiệm vụ. Dừng sau UI, 15.03 chờ máy thật. Chưa bắt đầu 16.01. Đọc hướng dẫn mới nhất trong file bàn giao trước khi tiếp tục.

**Lịch sử trước nhóm 16 · 86/97 · Đạt đến 15.02 theo CX-043. [15.03](demos/GD4-tich-hop-15.03.md) chờ điện thoại thật.**

[CX-072 · Ẩn Dev trên cảm ứng, sửa viền và chữ nhiệm vụ](demos/GD4-tich-hop-15.03-UI.md) · Base và Raid, PC và hai iPhone giả lập. 909/909 Lune. Chưa thử máy thật.

[CX-071 · Căn giữa nút và đồng bộ giao diện mobile](demos/GD4-tich-hop-15.03-UI.md) · Studio Base, PC, iPhone 7 và 17 Pro giả lập. 909/909 Lune, 1.776 khóa. Chờ điện thoại thật. Chưa sang 16.01.

Đã kiểm 13.03–14.04 trên bản sao Studio với kho giả. 901/901 bài Lune đạt, cả hai place có 63 module dịch vụ, 1.718 khóa dịch, tiếng Anh chính. DEV-05 vẫn tách riêng. Cần thử nhiều người thật, nghe bước chân sau khi có asset, kiểm hoàn đồ liên server, XP và phụ kiện rơi trên Dev, cùng thao tác chạm máy thật. Đã xóa các bản thử, giữ hai build chính.

[10.03](demos/GD4-tich-hop-10.03.md) · Sửa bản đồ lớn giữ điểm rút cũ. Sáu điểm vào đều hiện đúng hai lối rút trên cả hai bản đồ.

[10.04](demos/GD4-tich-hop-10.04.md) · Hai người cùng cứu, chỉ lượt đầu được nhận. Đổi người phải chờ lại đủ 7 giây.

[10.05](demos/GD4-tich-hop-10.05.md) · Hai người gục được cứu lần lượt. Nếu người cuối gục, chết, thoát hoặc rút thì cả hai hết cơ hội.

[10.06](demos/GD4-tich-hop-10.06.md) · Camera bám hai mục tiêu thử và trở về nhân vật. Tự đổi khi người đang xem rút.

[10.07](demos/GD4-tich-hop-10.07.md) · Rút sau 10 giây, tổng kết 11.300 và 150 XP. Nạp lại đúng UID đồ nhặt và ô an toàn.

[10.08](demos/GD4-tich-hop-10.08.md) · Sửa tổng kết chết. Giữ đúng dao và ô an toàn. Thoát mô phỏng mất 7 ô đúng một lần.

[07.01](demos/GD4-tich-hop-07.01.md) · Thăm dò đủ 3 giây mới tính. Rời sớm phải làm lại. Dấu riêng biến mất khi đủ thời gian.

[07.02](demos/GD4-tich-hop-07.02.md) · Giữ tương tác 4 giây đặt đúng một thiết bị. Nhả sớm hoặc rời vùng giữ nguyên UID.

[07.03](demos/GD4-tich-hop-07.03.md) · Chặn 5 cách cất vào ô an toàn. Bảng nhiệm vụ cấp lại miễn phí đúng một thiết bị.

[11.01](demos/GD4-tich-hop-11.01.md) · MP5 và M4A1 thay súng mẫu. Trinh sát bọc sườn, hai lính còn lại tiến đến vật nấp và ló ra.

[11.02](demos/GD4-tich-hop-11.02.md) · Chó quay lưng vẫn nhận mục tiêu khi thủ lĩnh gọi. Lợn húc từ 15 stud.

[11.03](demos/GD4-tich-hop-11.03.md) · Ba đòn thân mất 5,5 máu mỗi đòn với T2 và 3,5 với T3. Đánh đầu mất 15, vỏ giữ nguyên.

[11.04](demos/GD4-tich-hop-11.04.md) · Khói chặn tầm nhìn. Lính và quái giao chiến. Sửa thiếu dấu và thanh máu trên NPC sinh muộn.

[10.01](demos/GD4-tich-hop-10.01.md) và [10.02](demos/GD4-tich-hop-10.02.md) · Mô phỏng đội ba người và kiểm bãi xe đạt. Lune 863/863. [DEV-04](tasks/GD4-to-doi-Dev.md) theo dõi riêng ba máy khách và chuyển place thật.

[09.02](demos/GD4-tich-hop-09.02.md) · 29,99% và 30,00% đạt. Chặn 30,01% và lệch thêm một đồng ở mốc hai tỷ.

[09.03](demos/GD4-tich-hop-09.03.md) · Hai ví và đồ cùng hoàn nguyên. Chốt sau 5 giây, phí 6 mỗi bên. Hủy hoặc mất quyền trả lại đúng UID.

CX-053 thay đồ mẫu bằng GĐ4. Studio kiểm 281/281 dòng hàng có NPC bán ở quan hệ 1. [Kết quả và giới hạn](demos/GD4-tich-hop-08.03.md).

[08.02](demos/GD4-tich-hop-08.02.md) đạt theo CX-043. Đo 2,98 / 5,95 / 11,90 HP mỗi giây. Giữ 5 trạng thái, nâng cấp 3 trừ đúng 6 vật liệu túi và 30 rương.

[08.01](demos/GD4-tich-hop-08.01.md) đạt theo CX-043. Chữa 52 HP và 5 trạng thái hết 376 tiền. Chặn thiếu tiền, ngoài tầm và chữa lặp.

[06.05](demos/GD4-tich-hop-06.05.md) đạt theo CX-043. K mở ba nhánh, 18 nút. Kiểm điều kiện nút trước, hoàn hai điểm hết 400, chặn thiếu tiền và lặp.

[06.04](demos/GD4-tich-hop-06.04.md) đạt theo CX-043. Quà 50 XP, nhiệm vụ 100, sách 150/500/1.500. Hạ địch giữ 40 XP sau chết, trận kế hạ địch và rút 190 XP.

[06.03](demos/GD4-tich-hop-06.03.md) đạt theo CX-043. Túi 32/32, nhận thưởng hai lần chỉ tăng một CT4 trong hòm, 300 tiền và 100 XP.

[06.02](demos/GD4-tich-hop-06.02.md) đạt theo CX-043. Nhiệm vụ ngày và tuần chặn nhận lại cùng chu kỳ. CX-053 thay luật mẫu. Hàng cơ bản không khóa quan hệ.

[06.01](demos/GD4-tich-hop-06.01.md) đạt theo CX-043. Nhật ký J, ghim HUD, quà một lần và viện trợ đạt. Đã kiểm lại 01.01, 01.03, 01.05 và 01.07.

[05.08](demos/GD4-tich-hop-05.08.md) đạt theo CX-043. Hòm nhận 2 món, báo đúng số và chấm đỏ. Lấy từng món còn 1 rồi 0, nhận lại không nhân đồ.

[05.07](demos/GD4-tich-hop-05.07.md) đạt theo CX-043. Đặt, dời, xoay khung Bàn Nâng Cấp. Thẻ thứ bảy nằm trong bảng, gọi nâng không thay đổi cấp.

[05.06](demos/GD4-tich-hop-05.06.md) đạt theo CX-043. Giáp 20/40 sửa thành 39/39 hết 76. Mũ hỏng 0/20 thành 18/18 hết 72. Chặn thiếu tiền, sửa lặp và ngoài phòng.

[05.05](demos/GD4-tich-hop-05.05.md) đạt theo CX-043. Bấm Dùng từ rương và balo học đúng một lần. Chế S1 hai lần không trừ thêm bản vẽ. 20/20 mã khớp.

[05.04](demos/GD4-tich-hop-05.04.md) đạt theo CX-043. Nâng phòng 1–5 hết 130.000 tiền TẠM, giữ nguyên bốn đồ khi vào lại. Chặn thiếu tiền, ngoài phòng và nâng quá cấp.

[05.03](demos/GD4-tich-hop-05.03.md) đạt theo CX-043. Sáu bàn lên cấp 2, năm bàn lên cấp 3. Chặn thiếu vật liệu, phòng chưa đủ cấp, công thức khóa, nhiệm vụ lặp và nâng quá mức.

[05.02](demos/GD4-tich-hop-05.02.md) đạt theo CX-043. Studio tải 6/6 icon và trả đúng kết quả 6/6 mẫu chế hoặc tháo. Kiểm đủ công thức bậc 1–6.

[05.01](demos/GD4-tich-hop-05.01.md) đạt theo CX-043. B mở màn xây. Đặt, xoay và dời bàn đến (4,1), ra vào phòng vẫn đúng. Chặn chồng ô, vượt biên và thiếu vật liệu.

**[Bảng tiến độ tích hợp · 17 nhóm và 97 mục](TIEN-DO-TICH-HOP.md)**

</details>

<details>
<summary>Hồ sơ bàn giao cũ và trạng thái đầu kỳ 26–31/12</summary>

**Codex đang làm chính toàn bộ dự án** (Tuán chuyển ngày 26/12/2026 vì Claude hết token). **Phiên mới đọc tệp này trước.** Tệp ghi game đang ở đâu, ai đang giữ việc gì, làm gì tiếp.
Cập nhật: **31/12/2026, 01:17** (giờ Việt Nam). Làm xong một bước thì sửa tệp này trong cùng PR.

## 1. Tóm tắt

- **30/12 · Tích hợp** · Tuán đã duyệt [01.01](demos/GD4-tich-hop-01.01.md) theo CX-036. Đã sửa vị trí xuất hiện, 798/798 test đạt. Tách [DEV-01](tasks/GD4-luu-ben-Dev.md) để kiểm tra lưu bền sau. Mốc `b86a518`. [01.02](demos/GD4-tich-hop-01.02.md) đạt 9/9 ca và kiểm tra lặp trong Studio. Tuán duyệt theo CX-037. Mốc `abddeaf`. [01.03](demos/GD4-tich-hop-01.03.md) đạt 9/9 ca Starter và thử Studio PC. Tuán duyệt theo CX-038. Mốc `1e75d58`. [01.04](demos/GD4-tich-hop-01.04.md) đạt kiểm tra kho và phòng trên Studio PC. Tuán duyệt theo CX-039. Mốc `a81dd6e`. [01.05](demos/GD4-tich-hop-01.05.md) đạt thao tác túi. Đã sửa 01.05-A theo CX-040. 20/20 ô hiện tên khi ảnh bị từ chối. Tuán duyệt theo CX-041. Mốc `e1a3e46`. [01.06](demos/GD4-tich-hop-01.06.md) đạt kiểm tra hòm và xác qua 28 mốc Studio PC. Tuán duyệt theo CX-042. Mốc `7f385ca`. [01.07](demos/GD4-tich-hop-01.07.md) đạt theo CX-043, bán đúng 2.380. Nhóm 01 đạt 7/7, mốc `6455f93`. [02.01](demos/GD4-tich-hop-02.01.md) đạt theo CX-043. 20/20 khẩu đúng tư thế theo cấu hình. [02.02](demos/GD4-tich-hop-02.02.md) đạt theo CX-043. Lắp, đổi và tháo đạt 11 mốc. [02.03](demos/GD4-tich-hop-02.03.md) đạt theo CX-043. M4A1 chọn lại đúng 610 ms. [02.04](demos/GD4-tich-hop-02.04.md) đạt theo CX-043. M4A1 đạt 12 viên tương ứng 12 vệt. [02.05](demos/GD4-tich-hop-02.05.md) đạt theo CX-043. 12/12 ca đầu, thân, xuyên và hao giáp đạt. [02.06](demos/GD4-tich-hop-02.06.md) đạt theo CX-043. Di chuyển đạt, ảnh dự phòng đổi đúng 9/9 nút. [02.07](demos/GD4-tich-hop-02.07.md) đạt theo CX-043. Đạt 4 thương tích, kiểm thêm choáng và chữa. [02.08](demos/GD4-tich-hop-02.08.md) đạt theo CX-043. Đã đối chiếu 40/40 model. DEV-02 chờ xác minh PBR. [03.01](demos/GD4-tich-hop-03.01.md) đạt theo CX-043. Đã đối chiếu. Rương 15/30 ô mới là thiết kế. [03.02](demos/GD4-tich-hop-03.02.md) đạt theo CX-043. Đạt mô phỏng 14 triệu hòm. Trận còn dùng bảng GĐ3. [03.03](demos/GD4-tich-hop-03.03.md) đạt theo CX-043. Đã sửa 03.03-A. D1-1 mua 23 viên hết 11, bán lại nhận 4. [03.04](demos/GD4-tich-hop-03.04.md) đạt theo CX-043. Đạt 228 ảnh cục bộ và sáu kiểu hộp đạn. [03.05](demos/GD4-tich-hop-03.05.md) đạt theo CX-043. Studio dựng dữ liệu cho 126/126 món mới. [03.06](demos/GD4-tich-hop-03.06.md) đạt theo CX-043. 359/359 ánh xạ đúng. Đã xem 18 mẫu ở túi, kho và quầy. [03.07](demos/GD4-tich-hop-03.07.md) đạt theo CX-043. 8/8 món đạt. Vật cản chắn nổ, lửa không cộng dồn. [03.08](demos/GD4-tich-hop-03.08.md) đạt theo CX-043. Trận giữ 8 giờ, L và nút cảm ứng không bật đèn. [04.01](demos/GD4-tich-hop-04.01.md) đạt theo CX-043. Mở đủ 6 quầy bằng F, 202/23/51/24/28/2 dòng theo thứ tự vũ khí, vật liệu, trang bị, tiếp tế, y tế, linh tinh. Mẫu súng khóa cấp 1, thêm được ở cấp 2. Mốc 28c4dc1. [04.02](demos/GD4-tich-hop-04.02.md) đạt theo CX-043. Thêm, bỏ rồi mua 23 viên hết 11, còn 4.989 và nhận đúng 23 viên. Thiếu tiền và thiếu một ô đều giữ nguyên tiền, đồ và giỏ. Mốc 2c0e4f1. [04.03](demos/GD4-tich-hop-04.03.md) đạt theo CX-043. Lấy lại hoặc đóng quầy trả đủ 23 viên. Xác nhận hai lần cùng mã chỉ cộng 4 tiền một lần, từ 2.000 lên 2.004.
- Đã sao lưu 35 worktree trước tích hợp, repo cũ, dữ liệu chạy thử, tài liệu và bốn place. Xem BAO-CAO.md và RESTORE.md tại BACKUP-EXTRACTION/PRE-INTEGRATION-20261230-1813 bên cạnh các worktree. Bản lưu dành riêng cho máy dự án. Các mục cũ bên dưới mô tả nền trước tích hợp.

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
| Rương kho, tỷ lệ đồ trong hòm (đang là số demo), nguồn đồ cấp 7 | **Chưa thiết kế** | Chưa |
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

**Phiên mới bắt đầu từ đâu:** Tuán chưa giao việc cụ thể thì đề nghị làm bước 1. Phiên không điều khiển được Studio thì nhờ Tuán bấm Play và gửi Output, hoặc đề nghị bước 2.

## 7. Đang chờ Tuán

- Bắn thử súng mới, chốt số; duyệt hình ngắm qua kính và số phụ kiện.
- Chơi thử GĐ3 bằng hai tài khoản: `docs/playtests/GD3-huong-dan-choi-thu.md`.
- Chơi khoảng 10 trận trên game Dev và thử trên điện thoại thật.
- Nói rõ khi nào chuyển game Dev sang map mới và publish.
- Duyệt phiếu menu dev chung `docs/demos/GD4-menu-dev.md`.
- Đặt ngôn ngữ gốc của game là English trên Creator Dashboard.

## 8. Tình trạng các bản chạy

- **Game Dev riêng tư "Extraction Dev"** chạy `main` tại `3480822a`, Tuán publish 02/01/2027: căn cứ v178 (15:50), trận Marlow Lake v91 (16:01). Quay lại bản trước: căn cứ v176, trận v90. Không dùng nháp căn cứ v177.
- Bản 01/01: `main` tại `81fb1ba4`, Tuán publish 01/01/2027 khoảng 23:05: căn cứ v154, trận Marlow Lake v86 (place đổi tên từ "Map Test 1" ngày 01/01/2027). Căn cứ tải về khớp 712 script; bản trận chỉ so trước khi publish. Quay lại bản trước: căn cứ v153, trận v85 (`f45664a`).
- Bản trước đó: `main` tại `258fd446`, publish 01/01/2027 khoảng 17:00: căn cứ v151 (Cửa Hầm 16B, 1.260 mesh trên Roblox), trận Map Test 1 v83 (`map08_new`). 698 script mỗi place khớp bản dựng. Tuán chọn trên thẻ "Làm hết, Claude publish luôn" cho đúng lần này; các lần sau vẫn theo luật Publish do Tuán bấm.
- Đã vào thử căn cứ online: HUD, balo, quầy hàng, icon hiện. **Chưa thử online:** đi xe vào trận và về, màn Xem kỹ, hai người chơi. Quay lại bản cũ: căn cứ v148, trận v82. Bản căn cứ online dựng bằng `tools/base16/cloud.luau`.
- Game Dev cần bật Experience Settings > Security > Allow Mesh / Image APIs (Tuán đã bật 01/01); tắt thì icon và màn Xem kỹ không hiện online.
- **Mở menu F4 ngoài Studio:** chủ game và tài khoản có UserId trong `src/Shared/Config/GunTuning.luau` (`allowUserIds`).
- ID của các place: `docs/places.md`.

**Rojo và Studio, dễ nhầm nhất:** thư mục làm việc là `extraction-game` trên máy TJOL. Mỗi place một cửa sổ Studio và một cổng Rojo:

| Cửa sổ Studio | Là | Lệnh chạy trong thư mục repo | Cổng | Tên Rojo phải hiện trước khi bấm Accept |
|---|---|---|---|---|
| ExtractionDemo | Căn cứ | `rojo serve base.project.json` | 34873 | `ExtractionGameBase` |
| Marlow Lake | Trận | `rojo serve` | 34872 | `ExtractionGame` |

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

31/12 · CX-074 · [Sáu mẫu theo ảnh tham chiếu](design/GD4/ui15/icon83/mau-ngang.png) chờ Tuán duyệt màu và góc. Bản game giữ nguyên 4cc9867c.
31/12 · CX-074 · Mẫu đầu quá tối. [Hai bảng màu sáng hơn](demos/GD4-tich-hop-15.03-Icon.md) đang chờ chọn, chưa đổi bản game.
31/12 · CX-074 · [Mẫu titan hai tông và gỗ sồi](design/GD4/ui15/icon85/titan-soi.png) theo yêu cầu chỉ tham khảo màu. Chờ duyệt.
31/12 · CX-074 · [Mẫu kim loại sáng và thép Parkerized](design/GD4/ui15/icon86/park.png) thay phương án titan, chờ duyệt.
31/12 · CX-074 · [Mẫu 2D mới](design/GD4/ui15/icon87/mau.png) ưu tiên nhận diện ở 100 px, chờ duyệt.
31/12 · CX-074 · [6 icon SVG vẽ lại](design/GD4/ui15/icon87/sample.png) chờ duyệt hình dáng và màu. Chưa thay vào game.
31/12 · CX-074 · [Một mẫu AK từ model gốc](design/GD4/ui15/icon88/ak.png) đang chờ duyệt. Chưa tích hợp.
31/12 · CX-074 · Tuán đồng ý hình AK. [Mẫu tô lại](design/GD4/ui15/icon89/ak.png) chờ duyệt màu, chưa tích hợp.
31/12 · CX-074 · [AK đồng màu thép](design/GD4/ui15/icon90/ak.png) chờ duyệt, giữ dáng mẫu 88. Chưa đổi game.
31/12 · CX-074 · [AK nhìn ngang](design/GD4/ui15/icon91/ak.png) chờ duyệt. Giữ nguyên hình học, chỉ tham khảo màu. Chưa thay bộ icon trong game.
31/12 · CX-074 · [20 súng chỉ góc ngang](design/GD4/ui15/icon92/proof.png) đã chốt và tích hợp.
31/12 · [CX-076](demos/GD4-tich-hop-15.03-Icon95.md) · Dừng phương án sửa 518 mã. Giữ icon gốc các nhóm cũ và bộ súng đã duyệt. Đã khôi phục ảnh cũ, N2 xuất lại từ model gốc. 20 súng và 86 phụ kiện giữ nguyên. Đã rà 538 mã trên PC và hai máy giả lập. [Ảnh chờ duyệt](design/GD4/ui15/restore96/PC96.jpg).

</details>

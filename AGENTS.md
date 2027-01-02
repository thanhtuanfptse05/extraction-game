# Luật của dự án cho mọi phiên AI (Claude và Codex)

Game extraction (loot, bắn, rút) trên Roblox, góc nhìn thứ ba sau lưng nhân vật. Làm PvE trước, PvP là chế độ chọn thêm. Thiết kế hoàn toàn riêng: không dùng tên, nhân vật, art, map của game khác. Tên repo `extraction-game` là tên tạm.

Tệp này là luật chung cho cả Claude và Codex. `CLAUDE.md` chỉ dẫn tới tệp này, để hai bên luôn đọc cùng một bản.

- Chủ dự án và người duyệt: **Tuán**. Tuán viết tiếng Việt; trả lời bằng tiếng Việt.
- **Mở phiên mới thì đọc `docs/TIEN-DO.md` trước:** game đang ở đâu, bên nào đang giữ việc gì, làm gì tiếp. Xong một bước thì cập nhật tệp đó trong cùng PR.
- Repo này công khai. Không đưa vào repo khóa, mật khẩu, tên máy, đường dẫn có tên tài khoản (dùng `%USERPROFILE%`), hay thông tin cá nhân.

## Ai làm gì (Tuán chốt 01/01/2027, D-173)

- **Bên nào đang mở thì làm chính.** Claude và Codex đều làm được mọi việc: code, UI, AI địch, dữ liệu, model, thiết kế, tài liệu, chạy thử. Không còn việc nào gắn cố định với một bên.
- **Mỗi lúc chỉ một bên sửa.** Trước khi sửa: `git fetch origin`, xem PR và nhánh đang mở, đọc bảng "Ai đang giữ việc gì" ở đầu `docs/TIEN-DO.md`. Việc đang có bên khác giữ thì không đụng, báo Tuán.
- Nhận một việc thì ghi vào bảng đó: việc, bên giữ, nhánh, ngày. Xong hoặc dừng thì xóa dòng và ghi trạng thái, để bên sau biết bắt đầu từ đâu.
- Phiên mở ra mà chưa rõ Tuán giao gì: hỏi Tuán, đừng tự chọn việc.
- Lịch sử: từ 26/12/2026 đến 01/01/2027 Codex làm chính toàn bộ (sổ CX, dòng CX-001). Trước đó Claude làm code, Codex dựng model. Cả hai cách chia này đã hết hiệu lực.

## Tài liệu thiết kế: repo là gốc (D-173)

| Tệp | Là gì |
|---|---|
| `docs/design/nhat-ky-quyet-dinh.md` | Nhật ký quyết định, từ D-001. Dòng mới ở trên cùng. |
| `docs/design/thiet-ke-hop-nhat.md` | Mọi luật đang có hiệu lực, xếp theo mục 1 đến 14. |
| `docs/ke-hoach-trien-khai.md` | Kế hoạch cả game, GĐ0 đến GĐ9. |
| `docs/design/quyet-dinh-moi.md` | Sổ CX của đợt 26/12 đến 01/01, đã đóng. Giữ nguyên lời Tuán và bảng đối chiếu CX sang D. |

- **Khi Tuán chốt một điều về luật chơi, giao diện hay hình:** thêm một dòng vào nhật ký với mã D kế tiếp, kèm nguyên lời ngắn của Tuán; sửa mọi chỗ tương ứng trong bản hợp nhất; cả hai nằm trong cùng PR với việc đang làm. Dòng sửa một quyết định cũ thì ghi "Sửa D-xxx".
- Các Claude Docs (Nhật ký, Bản thiết kế hợp nhất, Kế hoạch triển khai) là bản chép để Tuán đọc. Phiên Claude cập nhật chúng theo repo. Vênh nhau thì repo đúng.
- **Không tự đặt luật thiết kế.** Điều tài liệu thiết kế không nói thì hoặc là thông số test (đặt trong Config, ghi rõ là TẠM), hoặc hỏi Tuán, mỗi lần một câu kèm vài phương án.
- Game làm khác tài liệu mà chưa có lời Tuán: không tự sửa bên nào cho khớp. Ghi vào danh sách chỗ lệch trong `docs/TIEN-DO.md` để Tuán chọn.

## Kho kinh nghiệm (skill dùng chung)

Skill, kiến thức, công cụ và bài học về cách làm game Roblox nằm ở kho `lethebao-op/roblox-kb`, dùng chung cho Claude và Codex. Repo này không giữ bản chép skill nào; `.roblox-kb/project.toml` ghi bản của kho mà game dùng và chỉ cho skill biết phiếu, brief, lệnh kiểm của game nằm ở đâu.

- Mọi việc vào qua skill `roblox-task-execution` (phiếu demo, cổng duyệt, sửa lỗi, bàn giao); nó gọi skill kỹ thuật theo miền: `roblox-game-systems` (code), `roblox-interface-design` (UI), `roblox-3d-modeling` (model, asset), `roblox-map-production` (map), `roblox-game-builder` (ghép các phần thành bản chơi được), `roblox-game-testing` (kiểm thử). Bảng đầy đủ: `INDEX.md` của kho.
- Phiên cloud tự cài bộ skill lúc mở phiên (`.claude/hooks/session-start.sh`) khi kho được gắn cạnh repo này. Trên máy cài một lần bằng `python tools/kb.py install` trong kho. Skill chưa hiện trong phiên thì đọc thẳng tệp trong kho.
- Luật trong tệp này là luật riêng của game và thắng mặc định của kho. Riêng luật an toàn thì bên chặt hơn thắng.
- Gặp lỗi đáng nhớ: ghi bài học bằng `python tools/kb.py log` trong kho (không ghi tên người, tên máy, ID hay lỗi chưa sửa của game vào kho).

## Luật bắt buộc: 2 cổng duyệt

1. **Trước khi làm:** viết phiếu demo `docs/demos/<MÃ>.md` theo `docs/demos/_TEMPLATE.md` (skill `roblox-task-execution`), để "Chờ duyệt", **dừng lại**. Chỉ làm khi Tuán ghi "Đã duyệt". Mã phiếu theo giai đoạn, ví dụ `GD4.1-...`.
2. **Làm đúng phiếu.** Muốn làm khác phiếu thì dừng hỏi Tuán, không tự quyết.
3. **Trước khi merge:** PR kèm bằng chứng demo (ảnh hoặc GIF Studio, output test; với model là ảnh render 4 góc, ảnh từ trên xuống đặt đầu). Tuán xem theo mục "Cách xem" của phiếu và tự merge. **AI không bao giờ tự merge.**
4. Không báo "xong" khi chưa chạy đủ lệnh tự kiểm tra.
5. Ngoại lệ chỉ có khi Tuán cho rõ cho một đợt việc, và phải được ghi lại kèm lời Tuán ở phiếu hoặc ở `docs/TIEN-DO.md`. Hai ngoại lệ đã dùng, nay đã xong: chặng A (16/12/2026) và đợt tích hợp GĐ4 làm liên tục, dừng ở mốc kế khi Tuán nói "chờ" (CX-043). Ngoại lệ của đợt nào chỉ dùng cho đợt đó.
6. Với model: brief dẫn tới bản phân tích Tuán đã duyệt thì đó là cổng thứ nhất; vẫn viết phiếu ngắn ghi "Đã duyệt theo bản phân tích" kèm đường dẫn. Cổng thứ hai là ảnh render trong PR (Tuán chốt 18/12/2026).

## Luật bắt buộc: thiết kế trước, làm sau (Tuán đặt 16/12/2026)

Trước khi làm **bất kỳ UI hay model nào**, làm bản thiết kế demo để Tuán duyệt. Chưa duyệt thì không ai làm thật.

- UI: vẽ từng màn hình trên canvas (bố cục, các trạng thái, chữ tiếng Anh và tiếng Việt). Duyệt xong mới dựng bằng UI Roblox. Mọi UI theo mẫu C (D-167).
- Model: theo mục "Quy trình model theo nhóm" bên dưới.
- PR của UI hay model phải so với bản thiết kế hoặc bản phân tích đã duyệt (ghi link trong PR).
- Ngoại lệ duy nhất: khối xám tạm trong bản chơi thử map xám (Part trơn, không màu, không chi tiết) không cần bản thiết kế.

## Luật bắt buộc: map làm trên bản 2D trước (Tuán đặt 01/01/2027)

Mọi place có một bản 2D đúng từng stud. Bố cục được đo, sửa và duyệt trên bản 2D, rồi mới đưa sang Studio. Công cụ và cách đo: `tools/ban-2d/README.md`; dữ liệu từng place: `docs/design/map-moi/ban-2d/`; phiếu GD5-BAN-2D. Bản đang dùng chung ở `%USERPROFILE%\Downloads\FreeTime\Roblox Design\Ban-2D`: sửa bố cục thì ghi vào `thay-doi.js` theo `HUONG-DAN-AI.md` trong thư mục đó, không sửa tệp HTML.

1. Ghi khu này để làm gì, cho ai, ở lại bao lâu.
2. Mở bản 2D hiện tại, chạy phân tích, liệt kê vấn đề kèm số.
3. Vẽ hai phương án khác nhau thật, đo bằng cùng bộ phép đo.
4. Tuán duyệt một phương án trên bản 2D.
5. Đưa sang Studio, đọc lại và so với bản 2D, cho nhân vật đi thử.
6. Chơi thử thật, lấy số thật sửa lại giả định của mô phỏng.

Ngưỡng chưa được Tuán chốt thì chỉ ghi số đo, không kết luận tốt xấu. Kết quả mô phỏng luôn kèm giả định. Ai sửa tay trong Studio thì báo chỗ lệch để Tuán chọn giữ bản nào, không tự ghi đè.

## Quy trình model theo nhóm (Tuán chốt 18/12/2026)

Tuán gửi một ảnh mẫu và yêu cầu; bên đang làm theo skill `roblox-3d-modeling`.

- Mỗi nhóm đồ (súng, mũ, giáp, balo, vật phẩm, đồ trong map, sinh vật) có một **khung phong cách** riêng ở `docs/design/model/khung-<nhóm>.md`, lấy từ model đầu tiên của nhóm mà Tuán ưng. Khung giữ chất (kiểu khối, độ vát, mức chi tiết, chất liệu, nét cọ); màu tách riêng thành bảng màu để chọn. Số trong khung thắng số chung trong tệp này.
- **Môi trường của map** (mặt đất, công trình, đồ bày, vật nấp, cây đá, công trình mốc) theo bộ phong cách `style/` (đọc `style/bible.md`, số ở `style/style.toml`). Súng, trang bị, đồ nhặt và icon **không** theo bộ đó (Tuán chốt 24/12/2026). Icon theo `docs/design/model/khung-icon.md`; riêng icon súng và phụ kiện theo mẫu C (D-170).
- **Màu 7 cấp của mọi món:** trắng, lục, lam, tím, vàng, đỏ, cầu vồng (cấp 1 đến 7). Mã màu ở `Tokens.tier` và `Tokens.tierRainbow`; bảng và trang gửi duyệt cũng dùng đúng bộ này.
- **Model đầu của nhóm duyệt hai lần:** bản phân tích (`docs/design/model/<id>-phan-tich.png`) trước khi dựng, rồi ảnh render. **Model sau trong nhóm duyệt một lần** ở ảnh render.
- Giữ dáng, tỉ lệ và chất của ảnh; lược chi tiết dưới ngưỡng của khung, và nói trước sẽ lược gì.
- **Kích thước theo stud, điểm cầm và điểm gắn, gốc, hướng và vị trí trong Roblox** do bên đang làm quyết và chịu trách nhiệm; không hỏi Tuán chốt các số đó. Bảng số phải đo bằng lưới trên ảnh mẫu và dựng thử trước khi dùng.
- Kiểm bằng số đo (tam giác, lưới kín, ngưỡng, kích thước, điểm gắn), tô texture, render bản đúng màu ảnh và vài bản đổi màu.
- Thiếu bản phân tích hoặc khung của nhóm thì dừng hỏi, không tự thiết kế. Làm khác bản phân tích thì hỏi trước.

## Luật asset

- **Nguồn là script.** Mỗi model có script tạo lại được: `assets/source/<id>.py` (Blender) hoặc `assets/source/<id>.luau` (Part qua Lune). Không commit model làm tay không có script. Chạy lại script phải ra đúng model đó.
- Hàm Blender dùng chung đặt ở `assets/source/lib/` (xuất FBX, render, ghi meta, gán UV palette).
- **Tên model = ID** (`Contracts/Ids.luau`: snake_case có tiền tố `char_`, `wpn_`, `enemy_`, `prop_`...). Tên từng phần đúng như `Assets.luau`.
- **Đơn vị:** 1 stud = 1 đơn vị Blender khi xuất. **Hướng:** mặt trước nhìn về -Y trong Blender (thành -Z, LookVector trong Roblox).
- **Số tam giác và ngưỡng chi tiết** theo khung của nhóm. Nhóm chưa có khung: không chi tiết nhỏ hơn 0,2 stud.
- **Điểm gắn:** Empty `Att_<Tên>`, vị trí và hướng theo bảng số đã đo.
- Phong cách: low-poly stylized, khối tròn trịa có vát cạnh thô; đồ nhân tạo góc cạnh. Nhìn từ camera góc thứ ba sau lưng nhân vật phải nhận ra được. Không giống nhân vật hay art của game khác.
- Mỗi model xuất kèm `assets/export/<id>.meta.json` theo kiểu `AssetMeta` trong `Contracts/Types.luau`, đo từ mesh thật, tọa độ theo trục Roblox.
- File nhị phân (`.rbxm`, `.rbxl`, `.fbx`, `.blend`, `.png` trong `assets/`) đi qua Git LFS (đã cấu hình). Cài Git LFS trước khi commit: `git lfs install`.
- Không vẽ chữ vào model, texture, icon hay ảnh render (biển báo, nhãn thùng dùng ký hiệu hoặc hình).

## Luật bắt buộc: chỉn chu, không để bug kéo dài

- P0 (mất hay nhân đôi đồ, mất dữ liệu, sập server, gian lận, không vào được game): dừng mọi task, sửa trong ngày. P1 (tính năng chính hỏng): sửa trước task mới. P2 (lỗi nhỏ có cách né): sửa trước demo giai đoạn. P3 (hình, chữ, cảm giác): cuối giai đoạn.
- Còn P0 hoặc P1 thì không sang giai đoạn mới. Hơn 5 P2 đang mở: buổi sau chỉ sửa bug.
- Lỗi đang mở ghi ở `docs/TIEN-DO.md`, kèm mức và cách tái hiện.
- Sửa một lỗi 2 lần vẫn chưa xong: viết phân tích nguyên nhân, hỏi Tuán trước khi thử tiếp.
- Có game Dev riêng (DataStore tên khác) để thử trước khi cập nhật game chính.

## Play test

Theo phần 5 của Lộ trình triển khai game: mỗi phiếu demo có mục "Giả thuyết cần thử"; mỗi vòng thử với người khác (1 đến 5 người) ghi vào `docs/playtests/<ngày>.md` theo `docs/playtests/_TEMPLATE.md`, và làm ít nhất một việc từ kết quả.

## Luật bắt buộc: hỗ trợ mọi ngôn ngữ

Tuán yêu cầu game hỗ trợ được mọi ngôn ngữ mà Roblox hỗ trợ. Tiếng Anh là ngôn ngữ chính và là ngôn ngữ mặc định (D-166).

- **Không viết cứng chữ hiển thị cho người chơi** trong code hay UI (`.Text = "Nhặt"` là sai). Mọi chữ đi qua khóa chuỗi, ví dụ `hud.ammo`, `loot.take_all`, tra bằng module dịch dùng chung `Shared/Util/Text` (`Text.get`, `Text.number`, `Text.onLanguageChanged`). Chi tiết: `docs/localization.md`.
- Nguồn chuỗi là một bảng duy nhất: tiếng Anh (`en`, ngôn ngữ gốc) và tiếng Việt (`vi`) viết tay. Bảng được nạp vào `LocalizationService` dưới dạng `LocalizationTable`, nên các ngôn ngữ khác dùng dịch tự động của Roblox và chỉnh tay dần trên Creator Dashboard. Mỗi người chơi thấy chữ theo ngôn ngữ họ chọn trong Roblox.
- Khóa chuỗi: `khu_vực.tên_ngắn`, chữ thường, snake_case. Không ghép câu bằng cách nối chuỗi; dùng tham số có tên: `"Còn {count} viên"`, vì thứ tự từ khác nhau giữa các ngôn ngữ. Số nhiều, ngày giờ, số và tiền định dạng qua module dịch, không tự ghép.
- **UI co giãn theo độ dài chữ:** chừa ít nhất 40% chiều dài cho chữ dịch (tiếng Đức, tiếng Nga dài hơn tiếng Anh nhiều), dùng `AutomaticSize`, `UITextSizeConstraint`, không cắt chữ. Icon thay chữ ở chỗ chật.
- Font phải có đủ ký tự cho tiếng Việt và để Roblox tự thay font cho chữ Trung, Nhật, Hàn, Ả Rập, Thái. Không vẽ chữ vào ảnh hay texture.
- Tên và mô tả item, súng, địch, nhiệm vụ trong `src/Shared/Data/` là khóa chuỗi (`item.bandage.name`), không phải chữ hiển thị.
- ScreenGui do code tạo đặt `AutoLocalize = false` (chữ đã dịch qua `Text.get`, tránh Roblox dịch lần hai).
- Chuỗi chỉ dành cho log, lỗi nội bộ, Output không cần dịch. Trường hợp hiếm phải gán chữ trực tiếp: ghi chú `-- i18n-ignore: <lý do>` trên cùng dòng.
- Mỗi phiếu demo có UI phải có tiêu chí "chuyển ngôn ngữ sang English và một ngôn ngữ khác, chữ không tràn, không còn chữ tiếng Việt viết cứng".

## Vùng được sửa

Chi tiết ở `docs/OWNERSHIP.md`. Tóm tắt:

- Claude và Codex sửa được mọi nơi như nhau, trên nhánh `claude/*` hoặc `codex/*`.
- **Không bao giờ đụng `assets/maps/`** (của Tuán). CI chặn.
- Tệp luật và CI (`AGENTS.md`, `CLAUDE.md`, `docs/OWNERSHIP.md`, `.github/`, `.claude/`, `.roblox-kb/`, tệp cấu hình ở gốc) chỉ sửa khi Tuán giao đúng việc đó hoặc việc đang làm bắt buộc phải sửa. Nêu rõ ở đầu mô tả PR để Tuán duyệt. CI in cảnh báo cho các tệp này.

## Kiến trúc 4 lớp (Tuán chốt 02/01/2027, D-218)

Luật kiến trúc đầy đủ ở `docs/kien-truc.md`. Đọc tệp đó trước khi thêm tính năng hay module. Tóm tắt:

- Code chia 4 lớp, lớp dưới không gọi lớp trên: **Dữ liệu** (hợp đồng, bảng số) → **Lõi** (trạng thái và luật của trận) → **Hệ thống** (tính năng xoay quanh lõi: nhiệm vụ, cửa hàng, phòng riêng, tổ đội, AI địch) → **Hiển thị** (UI, model, hình, tiếng, điều khiển). Mỗi lớp có thư mục riêng (bảng ở mục 1 của `docs/kien-truc.md`, máy đọc ở `tools/kien-truc/lop.luau`): thêm module thì đặt nó vào thư mục của lớp nó thuộc về.
- **Dữ liệu trước, logic sau.** Phiếu demo của tính năng mới ghi: kiểu dữ liệu mới, lệnh, đường ống đi qua, sự kiện phát ra (mục cùng tên trong `docs/demos/_TEMPLATE.md`).
- **Không đường tắt.** Hệ thống và Hiển thị không ghi vào trạng thái của Lõi; gửi lệnh vào đúng đường ống (đồ và tiền: `TransactionService.run`; sát thương: `CombatService`; các đường ống còn lại ở mục 3.3 của `docs/kien-truc.md`).
- **Dùng lại trước.** Ý mới thì thử thêm dòng vào bảng dữ liệu hoặc ghép mảnh đã có, trước khi viết luật mới.
- **Khóa lõi.** Cần thêm module vào Lõi thì sửa mục 3 của `docs/kien-truc.md` trong cùng PR và nêu ở đầu mô tả PR.
- Máy kiểm: `tests/Layers.spec.luau` chạy cùng `lune run tests/run`. Xem cả danh sách: `lune run tools/kien-truc/kiem-toan chi-tiet`. Vi phạm có từ trước nằm ở `tools/kien-truc/nen.luau`, chỉ được ngắn lại (sửa xong một chỗ thì chạy `lune run tools/kien-truc/kiem-toan ghi-nen`). **Không thêm dòng vào danh sách nền để qua test.**
- Việc xếp lại code cũ cho đúng 4 lớp đang làm theo phiếu `docs/demos/GD0.7-kien-truc-4-lop.md` (8 đợt). Đang ở đợt nào: bảng giữ việc trong `docs/TIEN-DO.md`.

## Cấu trúc

```
src/Server/Main.server.luau        điểm vào server, tự nạp ba thư mục lớp bên dưới
src/Server/Core/                   service của Lõi: trạng thái và đường ống của trận
src/Server/Systems/                service của Hệ thống: tính năng xoay quanh lõi
src/Server/Presentation/           service của Hiển thị: gắn model, hình, tiếng
                                   (mỗi Service một file, trả về bảng có Init/Start)
src/Client/Main.client.luau        điểm vào client, tự nạp Controllers/
src/Client/Controllers/            mỗi Controller một file
src/Client/UI/                     màn hình UI
src/Shared/Contracts/              hợp đồng chung (Types, Assets, Ids, Version, Remotes, UIActions)
src/Shared/Config/                 thông số; số nào chưa chốt thì ghi TẠM
src/Shared/Data/                   dữ liệu game, khai báo kiểu từ Contracts/Types
src/Shared/Core/                   luật thuần của Lõi và khung lõi (EventBus, Pipeline, Modifiers, Fsm)
src/Shared/Systems/                luật thuần của từng tính năng
src/Shared/View/                   phép tính của màn hình, dùng chung cho client
src/Shared/Util/                   đồ nghề không có luật chơi: Loader, Log, Net, Text (module dịch)...
src/Shared/Localization/           bảng chuỗi en/vi (Strings) và logic thuần (Format)
scripts/                           script Lune (xuất CSV dịch, kiểm place...)
tests/                             test Lune: tests/*.spec.luau
tools/                             công cụ kiểm, dựng và đóng gói
tools/kien-truc/                   bảng xếp lớp, danh sách nền và lệnh kiểm toán kiến trúc
```

Thêm Service, Controller hay màn UI: chỉ tạo file mới trong đúng thư mục, không sửa file "tổng". Service đặt vào thư mục của lớp nó thuộc về; chưa chắc lớp nào thì đọc mục 1 của `docs/kien-truc.md`.

Game có hai place dùng chung một bộ code (`docs/places.md`): place căn cứ (`base.project.json`) và place trận (`default.project.json`). Service hay Controller chỉ chạy ở một place thì khai báo trong bảng của nó: `local X = { Places = { "raid" } }`; không khai báo là chạy ở mọi place. Sửa cây Rojo thì sửa cả hai file project (test Lune bắt lệch).

## Luật code

- Mọi file Luau bắt đầu bằng `--!strict`. Không để cảnh báo kiểu.
- API mới: `task.wait/spawn/delay`, không `wait/spawn/delay`. Không dùng `:connect` cũ.
- Server không bao giờ tin client: mọi Remote client→server kiểm tra kiểu, giới hạn tần suất, quyền, khoảng cách, trạng thái (luật SYSTEMS-R02 của skill `roblox-game-systems`).
- Đổi đồ hay tiền của người chơi (chuyển, nhặt, vứt, dùng, mua, bán, chế, trao đổi, chết) chỉ qua `TransactionService.run` (`docs/transactions.md`); không sửa túi đồ, rương, ví trực tiếp ngoài giao dịch.
- Module dùng chung giữa Studio và Lune (Contracts, logic thuần) require bằng chuỗi tương đối `require("./Types")`, không dùng `game`/`script`.
- Logic thuần (túi đồ, loot, sát thương, kinh tế) tách khỏi code cần engine để test được bằng Lune.
- Log qua `Shared/Util/Log` (tiền tố `[Game]`).
- Tên Remote, kiểu tham số chỉ khai báo trong `Contracts/Remotes.luau`.
- Dữ liệu trong `src/Shared/Data/` khai báo kiểu từ `Contracts/Types`, ví dụ `local Items: { [string]: Types.ItemDef } = {...}`.
- Sửa bug: theo nhánh sửa lỗi của skill `roblox-task-execution` (test đỏ, sửa, test xanh, ghi nguyên nhân gốc). Không xóa hay tắt test để CI xanh.

## Hợp đồng

- Chỉ thêm trường tùy chọn: không tăng version.
- Đổi tên, xóa, đổi kiểu: tăng `Contracts/Version.luau`, ghi `docs/CHANGELOG-contracts.md`, sửa luôn các file `Data/` bị ảnh hưởng trong cùng PR.
- `docs/contract-requests.md` là cách xin đổi hợp đồng của thời hai bên chia vùng; nay giữ làm lịch sử. Cần đổi hợp đồng thì đổi thẳng theo hai dòng trên.

## Brief giao việc

Khi Tuán muốn giao một phần việc cho phiên khác: viết `docs/tasks/<MÃ>.md` theo `docs/tasks/_TEMPLATE.md`: mục tiêu, file được sửa, thông số bằng số đo, lệnh tự kiểm tra, khi nào dừng hỏi. Mỗi brief 1 đến 2 giờ việc. Brief chỉ liệt kê một số file thì chỉ sửa đúng những file đó.

Việc GĐ4-SÚNG (20 khẩu, phụ kiện, menu chỉnh súng) có bàn giao đầy đủ ở `docs/tasks/GD4-chinh-sung.md`. Sổ 97 mục của đợt tích hợp ở `docs/tasks/GD4-tich-hop.md`.

## Trước khi mở PR

```
stylua src tests
selene src tests tools
lune run tests/run
lune run tools/validate   # khi đã có
rojo build default.project.json --output build/ExtractionGame.rbxl
rojo build base.project.json --output build/ExtractionGame-Base.rbxl
lune run scripts/check-places
rojo sourcemap default.project.json --output sourcemap.json   # kiểm kiểu như CI; tệp globalTypes.d.luau tải theo lệnh trong .github/workflows/ci.yml
luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --definitions=globalTypes.d.luau --base-luaurc=.luaurc src
blender -b -P assets/source/<id>.py   # với việc model
```

- Dán output vào mô tả PR. Mô tả PR theo `.github/pull_request_template.md`.
- Nhánh: `claude/<giai-doan>-<viec>` hoặc `codex/<giai-doan>-<viec>`, ví dụ `claude/gd5-boss`, `codex/gd4-ruong-kho`. Mỗi nhánh một việc. Không force push. Không reset, rebase hay ghi đè thay đổi của bên khác.
- Bản Base có map Cửa Hầm dựng bằng `tools/base16/Build.ps1` (chỉ Rojo thì thiếu BaseMap): đọc `tools/base16/README.md`.

## Khi nào phải dừng hỏi Tuán

- Phiếu chưa ghi "Đã duyệt"; UI hay model chưa có bản thiết kế đã duyệt.
- Phải làm khác phiếu, khác kế hoạch hoặc khác tài liệu thiết kế.
- Gặp P0 hoặc P1: báo ngay.
- Cần một luật chơi mà tài liệu chưa có.
- Việc đang có bên khác giữ.
- Trước mọi bước không hoàn tác được: publish, xóa dữ liệu hay place, đổi dữ liệu người chơi thật. Chỉ làm khi Tuán nói rõ cho đúng lần đó.

## Studio và máy chạy thử

- Chạy thử trên máy TJOL của Tuán, repo ở `%USERPROFILE%\Downloads\FreeTime\Roblox Design\extraction-game` (đường dẫn có dấu cách: đặt trong ngoặc kép). Worktree riêng của một việc đặt cạnh repo trong `Roblox Design`; log và ảnh chạy thử ở `Roblox Design\extraction-game-chay-thu`. Blender 4.x đã cài; công cụ khác cài bằng `rokit install`. Phiên cloud không có Blender và không có Studio.
- Hai `rojo serve` (34873 căn cứ, 34872 trận) tắt khi khởi động lại máy: bật lại trong thư mục repo. Mỗi phiên một cửa sổ Studio. Xác nhận đúng place trước khi làm.
- Game Dev là experience "Extraction Dev" (`src/Shared/Config/Places.luau`): căn cứ là place bắt đầu 132677191436065 (`rojo serve base.project.json`, cổng 34873); trận là place Marlow Lake 136080559577270 (`rojo serve`, cổng 34872), map Hồ Marlow mới (D-146).
- Play trong Studio mặc định dùng kho giả, không ghi vào kho thật của game Dev (issue 77). Chỉ khi cần thử lưu thật mới đặt `workspace:SetAttribute("StudioUseRealData", true)` ở chế độ Edit trước Play (hồ sơ nạp lúc người chơi vào, đặt khi đang Play là muộn), và xóa ngay sau Stop. Ngoài Studio mọi thuộc tính này bị bỏ qua, server thật luôn dùng kho thật (issue 74).
- Code chỉ sửa trong repo rồi đồng bộ qua Rojo, không sửa script trực tiếp trong Studio.
- Lưu qua MCP không publish. Publish luôn do Tuán bấm.

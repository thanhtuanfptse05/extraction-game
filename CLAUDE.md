# Hướng dẫn cho Claude Code

Game extraction (loot, bắn, rút) trên Roblox, góc nhìn thứ ba sau lưng nhân vật. Làm PvE trước, PvP là chế độ chọn thêm về sau. Thiết kế hoàn toàn riêng: không dùng tên, nhân vật, art, map của game khác. Tên repo `extraction-game` là tên tạm.

- Chủ dự án và người duyệt: **Tuán** (viết tiếng Việt; trả lời bằng tiếng Việt).
- Claude: kỹ sư chính, làm **toàn bộ code** (server, mạng, combat, AI địch, lưu dữ liệu, UI), giữ hợp đồng chung, làm bản thiết kế demo cho UI, và **chịu trách nhiệm trọn mảng model và asset**: phân tích ảnh mẫu, viết brief, kiểm model, tô texture, render, icon, hoạt ảnh, đưa vào game; phần nào cần thì tự làm Blender.
- Codex: người dựng model hỗ trợ (hình khối bằng script Blender/Lune theo brief), cùng dữ liệu game và validator. Codex đọc `AGENTS.md`.
- **Từ 26/12/2026 Codex làm chính mọi việc** (Tuán chuyển vì Claude hết token), xem đầu `AGENTS.md`. Phiên Claude nào được mở sau đó: hỏi Tuán đang giao gì, đọc `docs/TIEN-DO.md` và PR đang mở trước khi sửa, đừng làm trùng Codex.
- **Tiến độ, ai giữ việc gì, làm gì tiếp: `docs/TIEN-DO.md`.** Đọc khi mở phiên, cập nhật trong cùng PR khi xong một bước. Quyết định Tuán chốt trong phiên Codex nằm ở `docs/design/quyet-dinh-moi.md`: chép sang nhật ký gốc rồi điền mã D.
- Tài liệu gốc (Claude Docs trong dự án): Bản giao triển khai prototype chặng A https://claude.ai/artifact/4quJwjgtZAmSCxh5Fi3HV5, Cơ chế cốt lõi https://claude.ai/artifact/5HPuaZ3josAA5sgAkezB7q, Nhật ký quyết định thiết kế https://claude.ai/artifact/6E8DEDAHLu13q9YMvc68wi, Lộ trình triển khai game https://claude.ai/artifact/XJrcnPPbVr9R7viFQA2aez
- **Không tự đặt luật thiết kế.** Điều tài liệu thiết kế không nói thì hoặc là thông số test (đặt trong Config, ghi rõ là tạm), hoặc hỏi Tuán.

## Kho kinh nghiệm (skill dùng chung)

Skill, kiến thức, công cụ và bài học về cách làm game Roblox nằm ở kho `lethebao-op/roblox-kb`, dùng chung cho Claude và Codex. Repo này không giữ bản chép skill nào; `.roblox-kb/project.toml` ghi bản của kho mà game dùng và chỉ cho skill biết phiếu, brief, lệnh kiểm của game nằm ở đâu.

- Mọi việc vào qua skill `roblox-task-execution` (phiếu demo, cổng duyệt, sửa lỗi, bàn giao); nó gọi skill kỹ thuật theo miền: `roblox-game-systems` (code), `roblox-interface-design` (UI), `roblox-3d-modeling` (model, asset), `roblox-map-production` (map), `roblox-game-builder` (ghép các phần thành bản chơi được), `roblox-game-testing` (kiểm thử). Bảng đầy đủ: `INDEX.md` của kho.
- Phiên cloud tự cài bộ skill lúc mở phiên (`.claude/hooks/session-start.sh`) khi kho được gắn cạnh repo này. Trên máy cài một lần bằng `python tools/kb.py install` trong kho. Skill chưa hiện trong phiên thì đọc thẳng tệp trong kho.
- Luật trong tệp này là luật riêng của game và thắng mặc định của kho. Riêng luật an toàn thì bên chặt hơn thắng.
- Gặp lỗi đáng nhớ: ghi bài học bằng `python tools/kb.py log` trong kho (không ghi tên người, tên máy, ID hay lỗi chưa sửa của game vào kho).

## Luật bắt buộc: 2 cổng duyệt

1. **Trước khi làm:** viết phiếu demo `docs/demos/<MÃ>.md` theo `docs/demos/_TEMPLATE.md` (skill `roblox-task-execution`), để "Chờ duyệt", **dừng lại**. Chỉ làm khi Tuán ghi "Đã duyệt".
2. **Làm đúng phiếu.** Muốn làm khác phiếu thì dừng hỏi Tuán, không tự quyết.
3. **Ngoại lệ chặng A (Tuán duyệt 2026-12-16):** kế hoạch [Kế hoạch dựng cả chặng A](https://claude.ai/artifact/V6a3WWNaUdYR6pK1CAPR3N) đã được duyệt một lần cho A2 đến A7 và mọi bản vẽ UI trong `docs/design/ui-chang-a.png`. Phiếu demo vẫn viết vào repo nhưng không dừng chờ. Dừng hỏi khi: bug P0, P1; phải làm khác kế hoạch; hết mỗi đợt (Tuán chơi thử). Dữ liệu mẫu trong `src/Shared/Data/` cho chặng A do Claude viết (Tuán đồng ý); Codex nhận lại vùng này từ giai đoạn sau.
4. **Trước khi merge:** PR kèm bằng chứng demo (ảnh/GIF Studio, output test). Tuán xem theo mục "Cách xem" của phiếu và tự merge. Claude không bao giờ tự merge.

## Luật bắt buộc: thiết kế trước, làm sau (Tuán đặt 2026-12-16)

Trước khi làm **bất kỳ UI hay model nào**, Claude làm bản thiết kế demo để Tuán duyệt. Chưa duyệt thì không ai làm thật.

- UI: vẽ từng màn hình trên canvas (bố cục, các trạng thái, chữ tiếng Anh và tiếng Việt). Duyệt xong Claude mới dựng bằng UI Roblox.
- Model: theo mục "Quy trình model theo nhóm" bên dưới.
- PR của UI hay model phải so với bản thiết kế hoặc bản phân tích đã duyệt (ghi link trong PR).
- Ngoại lệ duy nhất: khối xám tạm trong bản chơi thử map xám (Part trơn, không màu, không chi tiết) không cần bản thiết kế.

## Quy trình model theo nhóm (Tuán chốt 2026-12-18)

Tuán gửi một ảnh mẫu và yêu cầu; Claude làm theo skill `roblox-3d-modeling` (kho kinh nghiệm).

- Mỗi nhóm đồ (súng, mũ, giáp, balo, vật phẩm, đồ trong map, sinh vật) có một **khung phong cách** riêng ở `docs/design/model/khung-<nhóm>.md`, lấy từ model đầu tiên của nhóm mà Tuán ưng. Khung giữ chất (kiểu khối, độ vát, mức chi tiết, chất liệu, nét cọ); màu tách riêng thành bảng màu để chọn. Số trong khung thắng số chung trong `AGENTS.md`.
- **Môi trường của map** (mặt đất, công trình, đồ bày, vật nấp, cây đá, công trình mốc) theo bộ phong cách `style/` (đọc `style/bible.md`, số ở `style/style.toml`). Súng, trang bị, đồ nhặt và icon **không** theo bộ đó (Tuán chốt 2026-12-24). Icon theo `docs/design/model/khung-icon.md`.
- **Màu 7 cấp của mọi món:** trắng, lục, lam, tím, vàng, đỏ, cầu vồng (cấp 1 đến 7, Tuán chốt). Mã màu ở `Tokens.tier` và `Tokens.tierRainbow`; bảng và trang gửi duyệt cũng dùng đúng bộ này.
- **Model đầu của nhóm duyệt hai lần:** bản phân tích (`docs/design/model/<id>-phan-tich.png`) trước khi dựng, rồi ảnh render. **Model sau trong nhóm duyệt một lần** ở ảnh render.
- Giữ dáng, tỉ lệ và chất của ảnh; lược chi tiết dưới ngưỡng của khung, và nói trước sẽ lược gì.
- Codex **chỉ tạo model**: dựng hình khối theo bảng số của brief. **Kích thước theo stud, điểm cầm và điểm gắn, gốc, hướng và vị trí trong Roblox là việc của Claude (Tuán chốt 2026-12-18):** Claude quyết số, tự đặt và chịu trách nhiệm; Codex không quyết và không hỏi Tuán các số đó. Bảng số phải đo bằng lưới trên ảnh mẫu và dựng thử trước khi giao.
- Claude kiểm bằng số đo (tam giác, lưới kín, ngưỡng, kích thước, điểm gắn), tô texture, render bản đúng màu ảnh và vài bản đổi màu.
- Giai đoạn đầu Tuán chuyển brief cho Codex bằng tay; khi đường Claude tự gọi Codex chạy ổn thì chuyển sang đường đó.

## Luật bắt buộc: chỉn chu, không để bug kéo dài

- P0 (mất hay nhân đôi đồ, mất dữ liệu, sập server, gian lận, không vào được game): dừng mọi task, sửa trong ngày. P1 (tính năng chính hỏng): sửa trước task mới. P2 (lỗi nhỏ có cách né): sửa trước demo giai đoạn. P3 (hình, chữ, cảm giác): cuối giai đoạn.
- Còn P0 hoặc P1 thì không sang giai đoạn mới. Hơn 5 P2 đang mở: buổi sau chỉ sửa bug.
- Có game Dev riêng (DataStore tên khác) để thử trước khi cập nhật game chính.

## Play test

Theo phần 5 của Lộ trình triển khai game: mỗi phiếu demo có mục "Giả thuyết cần thử"; mỗi vòng thử với người khác (1 đến 5 người) ghi vào `docs/playtests/<ngày>.md` theo `docs/playtests/_TEMPLATE.md`, và làm ít nhất một việc từ kết quả.

## Luật bắt buộc: hỗ trợ mọi ngôn ngữ

Tuán yêu cầu game hỗ trợ được mọi ngôn ngữ mà Roblox hỗ trợ. Từ dòng code đầu tiên:

- **Không viết cứng chữ hiển thị cho người chơi** trong code hay UI (`.Text = "Nhặt"` là sai). Mọi chữ đi qua khóa chuỗi, ví dụ `hud.ammo`, `loot.take_all`, tra bằng module dịch dùng chung `Shared/Util/Text` (`Text.get`, `Text.number`, `Text.onLanguageChanged`). Chi tiết: `docs/localization.md`.
- Nguồn chuỗi là một bảng duy nhất: tiếng Anh (`en`, ngôn ngữ gốc) và tiếng Việt (`vi`) viết tay. Bảng được nạp vào `LocalizationService` dưới dạng `LocalizationTable`, nên các ngôn ngữ khác dùng dịch tự động của Roblox và chỉnh tay dần trên Creator Dashboard. Mỗi người chơi thấy chữ theo ngôn ngữ họ chọn trong Roblox.
- Khóa chuỗi: `khu_vực.tên_ngắn`, chữ thường, snake_case. Không ghép câu bằng cách nối chuỗi; dùng tham số có tên: `"Còn {count} viên"`, vì thứ tự từ khác nhau giữa các ngôn ngữ. Số nhiều, ngày giờ, số và tiền định dạng qua module dịch, không tự ghép.
- **UI co giãn theo độ dài chữ:** chừa ít nhất 40% chiều dài cho chữ dịch (tiếng Đức, tiếng Nga dài hơn tiếng Anh nhiều), dùng `AutomaticSize`, `UITextSizeConstraint`, không cắt chữ. Icon thay chữ ở chỗ chật.
- Font phải có đủ ký tự cho tiếng Việt và để Roblox tự thay font cho chữ Trung, Nhật, Hàn, Ả Rập, Thái. Không vẽ chữ vào ảnh hay texture.
- Tên item, súng, địch trong `Data/` là khóa chuỗi (`item.bandage.name`), không phải chữ hiển thị.
- ScreenGui do code tạo đặt `AutoLocalize = false` (chữ đã dịch qua `Text.get`, tránh Roblox dịch lần hai).
- Chuỗi chỉ dành cho log, lỗi nội bộ, Output không cần dịch. Trường hợp hiếm phải gán chữ trực tiếp: ghi chú `-- i18n-ignore: <lý do>` trên cùng dòng.
- Mỗi phiếu demo có UI phải có tiêu chí "chuyển ngôn ngữ sang English và một ngôn ngữ khác, chữ không tràn, không còn chữ tiếng Việt viết cứng".

## Vùng được sửa

Xem `docs/OWNERSHIP.md`. Tóm tắt: Claude sửa `src/Server`, `src/Client`, `src/Shared/Contracts`, `src/Shared/Util`, `src/Shared/Localization`, `scripts/`, `tests/`, `docs/tasks/`, `docs/design/`, `style/`, file cấu hình, `.github/`, `.claude/`, `.roblox-kb/`, `CLAUDE.md`, `AGENTS.md`. Từ 2026-12-18 Claude cũng sửa `assets/` (trừ `assets/maps/`) và `tools/` cho việc kiểm, tô texture, render, hoạt ảnh; file nào đang nằm trong một brief mở của Codex thì chờ Codex xong.
**Không sửa** `src/Shared/Data/` (của Codex), trừ PR đổi hợp đồng có tăng `Contracts/Version.luau`, và trừ dữ liệu mẫu GĐ1 đến GĐ4 trên nhánh `claude/gd1-*` đến `claude/gd4-*` (mỗi file một luồng giữ, xem `docs/OWNERSHIP.md`). Không bao giờ đụng `assets/maps/` (của Tuán).

## Cấu trúc

```
src/Server/Main.server.luau        điểm vào server, tự nạp Services/
src/Server/Services/               mỗi Service một file, trả về bảng có Init/Start
src/Client/Main.client.luau        điểm vào client, tự nạp Controllers/
src/Client/Controllers/            mỗi Controller một file
src/Client/UI/                     màn hình UI
src/Shared/Contracts/              hợp đồng chung với Codex (Types, Assets, Ids, Version, sau này Remotes, UIActions)
src/Shared/Data/                   dữ liệu game (Codex), khai báo kiểu từ Contracts/Types
src/Shared/Util/                   Loader, Log, Text (module dịch), tiện ích
src/Shared/Localization/           bảng chuỗi en/vi (Strings) và logic thuần (Format)
scripts/                           script Lune của Claude (xuất CSV dịch...)
tests/                             test Lune: tests/*.spec.luau
```

Thêm Service/Controller/màn UI: chỉ tạo file mới trong đúng thư mục, không sửa file "tổng".

Game có hai place dùng chung một bộ code (`docs/places.md`): place căn cứ (`base.project.json`) và place trận (`default.project.json`, cũng là place chạy chặng A trong Studio). Service/Controller chỉ chạy ở một place thì khai báo trong bảng của nó: `local X = { Places = { "raid" } }`; không khai báo là chạy ở mọi place. Sửa cây Rojo thì sửa cả hai file project (test Lune bắt lệch).

## Luật code

- Mọi file Luau bắt đầu bằng `--!strict`. Không để cảnh báo kiểu.
- API mới: `task.wait/spawn/delay`, không `wait/spawn/delay`. Không dùng `:connect` cũ.
- Server không bao giờ tin client: mọi Remote client→server kiểm tra kiểu, giới hạn tần suất, quyền, khoảng cách, trạng thái (luật SYSTEMS-R02 của skill `roblox-game-systems`).
- Đổi đồ hay tiền của người chơi (chuyển, nhặt, vứt, dùng, mua, bán, chế, trao đổi, chết) chỉ qua `TransactionService.run` (GĐ0.3, `docs/transactions.md`); không sửa túi đồ, rương, ví trực tiếp ngoài giao dịch.
- Module dùng chung giữa Studio và Lune (Contracts, logic thuần) require bằng chuỗi tương đối `require("./Types")`, không dùng `game`/`script`.
- Logic thuần (túi đồ, loot, sát thương, kinh tế) tách khỏi code cần engine để test được bằng Lune.
- Log qua `Shared/Util/Log` (tiền tố `[Game]`).
- Tên Remote, kiểu tham số chỉ khai báo trong `Contracts/Remotes.luau`.
- Sửa bug: theo nhánh sửa lỗi của skill `roblox-task-execution` (test đỏ, sửa, test xanh, ghi nguyên nhân gốc). Không xóa hay tắt test để CI xanh.

## Hợp đồng

- Chỉ thêm trường tùy chọn: không tăng version.
- Đổi tên, xóa, đổi kiểu: tăng `Contracts/Version.luau`, ghi `docs/CHANGELOG-contracts.md`, sửa luôn các file `Data/` bị ảnh hưởng trong cùng PR.
- Xử lý `docs/contract-requests.md` của Codex trong PR riêng, vào main trước task của Codex.

## Brief cho Codex

Viết `docs/tasks/<MÃ>.md` theo `docs/tasks/_TEMPLATE.md`: mục tiêu, file được sửa, thông số bằng số đo, lệnh tự kiểm tra, khi nào dừng hỏi. Mỗi brief 1-2 giờ việc.

Việc GĐ4-SÚNG (20 khẩu, phụ kiện, menu chỉnh súng) có bàn giao đầy đủ ở `docs/tasks/GD4-chinh-sung.md`; Codex hoặc Claude đều làm tiếp được, mỗi lúc một bên.

## Trước khi mở PR

```
stylua src tests
selene src tests tools
lune run tests/run
lune run tools/validate   # khi đã có
rojo build default.project.json --output build/ExtractionGame.rbxl
rojo build base.project.json --output build/ExtractionGame-Base.rbxl
lune run scripts/check-places
```

- Nhánh: `claude/<giai-doan>-<viec>`, ví dụ `claude/g1-raid-service`. Mỗi nhánh một task.
- Mô tả PR theo `.github/pull_request_template.md`.

## Studio MCP

- Chạy thử qua Remote Control trên máy TJOL của Tuán (từ 19/12/2026; trước đó là máy DESKTOP), repo ở `%USERPROFILE%\Downloads\FreeTime\Roblox Design\extraction-game` (đường dẫn có dấu cách: đặt trong ngoặc kép khi gõ lệnh). Worktree riêng của một luồng đặt cạnh repo trong `Roblox Design`, log và ảnh chạy thử ở `Roblox Design\extraction-game-chay-thu`. Hai `rojo serve` (34873 căn cứ, 34872 trận) tắt khi khởi động lại máy: bật lại trong thư mục repo. Mỗi AI một cửa sổ Studio: Claude mở place game, Codex mở place AssetGallery. Xác nhận đúng place trước khi làm.
- Game Dev là experience "Extraction Dev": căn cứ là place bắt đầu 132677191436065 (`rojo serve base.project.json`, cổng 34873), trận là place "map" 109272780454802 (`rojo serve`, cổng 34872).
- Play trong Studio mặc định dùng kho giả, không ghi vào kho thật của game Dev (issue 77). Chỉ khi cần thử lưu thật mới đặt `workspace:SetAttribute("StudioUseRealData", true)` ở chế độ Edit trước Play (hồ sơ nạp lúc người chơi vào, đặt khi đang Play là muộn), và xóa ngay sau Stop. Ngoài Studio mọi thuộc tính này bị bỏ qua, server thật luôn dùng kho thật (issue 74).
- Code chỉ sửa trong repo rồi đồng bộ qua Rojo, không sửa script trực tiếp trong Studio.
- Lưu qua MCP không publish. Publish luôn do Tuán bấm.

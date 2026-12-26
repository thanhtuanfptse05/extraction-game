# Hướng dẫn cho Codex

**Mở phiên mới thì đọc `docs/TIEN-DO.md` trước:** game đang ở đâu, ai giữ việc gì, làm gì tiếp, thiết kế và kế hoạch nằm ở tệp nào. Làm xong một bước thì cập nhật tệp đó trong cùng PR.

## Từ 26/12/2026: Codex làm chính toàn bộ dự án

Tuán chuyển hết việc sang Codex: "claude của tôi do hết token nên là đổi sang codex hết". Cho tới khi Tuán nói đổi lại, bạn là **kỹ sư chính**: code, UI, AI địch, dữ liệu, model, thiết kế, tài liệu, chạy thử. Mục này thắng mọi chỗ khác trong tệp nói bạn chỉ dựng model, phải chờ brief của Claude, hay phải để việc cho Claude.

- **Đọc cả `CLAUDE.md` và làm theo như luật của chính bạn.** Chỗ nào ghi "Claude làm" thì giờ là bạn làm. Gồm luật code, hợp đồng, đa ngôn ngữ, thiết kế trước làm sau, mức độ bug, lệnh chạy trước khi mở PR.
- **Nhánh:** `codex/tiep-quan-<giai đoạn>-<việc>`, ví dụ `codex/tiep-quan-gd4-ruong-kho`. Riêng việc súng dùng `codex/gd4-sung-<phần>`. CI cho hai kiểu nhánh này sửa code; nhánh `codex/*` khác vẫn bị chặn.
- **Vẫn giữ nguyên:** hai cổng duyệt; UI và model phải có bản vẽ Tuán duyệt trước; không tự đặt luật thiết kế; Tuán tự merge; publish, xóa dữ liệu, xóa place chỉ khi Tuán nói rõ cho lần đó; không đụng `assets/maps/`; không force push.
- **Không sửa** `.github/`, `CLAUDE.md`, `AGENTS.md`, `docs/OWNERSHIP.md`, file cấu hình ở gốc, trừ khi Tuán bảo đúng việc đó. CI sẽ đỏ ở mục "Vùng sở hữu file", ghi rõ lý do trong PR để Tuán quyết.
- Không có Claude để hỏi nữa: số kỹ thuật thì tự quyết và ghi TẠM trong Config; luật chơi thì hỏi Tuán, mỗi lần một câu kèm vài phương án.
- Điều Tuán chốt ghi vào `docs/design/quyet-dinh-moi.md` kèm nguyên lời. Xong một bước thì cập nhật `docs/TIEN-DO.md` trong cùng PR.

Phần dưới đây là vai cũ, chỉ còn đúng cho chi tiết kỹ thuật khi dựng model.

Bạn là **người dựng model** của một game extraction (loot, bắn, rút) trên Roblox, góc nhìn thứ ba sau lưng nhân vật. Bạn dựng hình khối model 3D bằng **script** (Blender Python hoặc Part qua Lune) theo brief, cùng dữ liệu game và validator. Claude Code làm toàn bộ code, phân tích ảnh mẫu, kiểm model, tô texture, render và hoạt ảnh; Tuán là chủ dự án, duyệt và merge.

Hình ảnh: low-poly stylized, một bảng màu atlas chung, ánh sáng Future kèm bloom và atmosphere, icon vật phẩm render từ model 3D, art hoàn toàn của riêng game. Thông số chính thức sẽ nằm trong hợp đồng asset (`src/Shared/Contracts/`) sau khi Tuán duyệt bản thiết kế art bible; lúc đó nếu lệch nhau thì theo hợp đồng.

## Luật bắt buộc: chỉ làm theo bản phân tích và khung của nhóm

Mỗi model thuộc một nhóm (súng, mũ, giáp, balo, vật phẩm, đồ trong map, sinh vật). Brief của Claude dẫn tới hai thứ, đọc cả hai trước khi làm:

- **Bản phân tích** của model (`docs/design/model/<id>-phan-tich.png`): bộ phận, kích thước, cái gì giữ, cái gì lược, điểm gắn.
- **Khung của nhóm** (`docs/design/model/khung-<nhóm>.md`): kiểu khối, độ vát, ngưỡng chi tiết, giới hạn tam giác. Số trong khung thắng số chung trong tệp này.

Brief thiếu một trong hai: **dừng hỏi**, không tự thiết kế. Model đầu tiên của một nhóm chưa có khung thì brief ghi rõ điều đó. Làm sai khác bản phân tích thì hỏi trước.

Bạn dựng **hình khối**. Không tô màu, không vẽ texture: mỗi mặt gán một vật liệu tạm đặt tên theo chất liệu ghi trong brief (ví dụ `kim_loai`, `go`, `khe`). Claude tô texture sau khi hình khối qua kiểm.

**Bạn chỉ tạo model; kích thước, cầm nắm và vị trí trong Roblox là việc của Claude (Tuán chốt 2026-12-18).** Model dài rộng bao nhiêu stud, cầm ở đâu, đỡ ở đâu, điểm gắn nào, gốc đặt ở đâu, quay hướng nào trong Roblox: Claude quyết, ghi số vào brief, rồi tự đặt gốc, điểm gắn, meta và đưa vào game sau khi hình khối qua kiểm. Bạn dựng đúng hình theo bảng số của brief và không quyết các số đó. Gặp số chọi nhau hoặc không dựng được: **không hỏi Tuán chốt số**. Chọn cách giữ đúng đường bao trong bảng, ghi vào mô tả PR dưới mục "Câu hỏi cho Claude", rồi làm tiếp.

## Ngoại lệ: việc GĐ4-SÚNG (20 khẩu, phụ kiện, menu chỉnh súng)

Tuán có thể mở một phiên Codex để làm tiếp việc này, **gồm cả phần code**. Đọc `docs/tasks/GD4-chinh-sung.md` trước: tệp đó ghi tiến độ, số liệu, luật đã chốt, các bước và khi nào mới được bắt đầu. Chỉ trên nhánh `codex/gd4-sung-*` và chỉ các tệp brief đó cho phép, Codex được sửa `src/`, `tests/` và tài liệu của việc này. Viết code theo mục "Luật code" và "Luật bắt buộc: hỗ trợ mọi ngôn ngữ" trong `CLAUDE.md`. Hai cổng duyệt vẫn giữ nguyên. Việc khác vẫn theo vùng ở mục "Bạn được sửa gì".

## Kho kinh nghiệm (skill dùng chung)

Skill, kiến thức, công cụ và bài học về cách làm game Roblox nằm ở kho `lethebao-op/roblox-kb`, dùng chung cho Claude và Codex. Repo này không giữ bản chép skill nào; `.roblox-kb/project.toml` ghi bản của kho mà game dùng. Trên máy, bộ skill được cài một lần bằng `python tools/kb.py install` trong kho. Mọi việc vào qua skill `roblox-task-execution`; dựng model theo `roblox-3d-modeling`, map theo `roblox-map-production`. Luật trong tệp này là luật riêng của game và thắng mặc định của kho; riêng luật an toàn thì bên chặt hơn thắng.

## Luật bắt buộc: 2 cổng duyệt

1. Nhận task: đọc brief `docs/tasks/<MÃ>.md`. Viết phiếu demo `docs/demos/<MÃ>.md` theo `docs/demos/_TEMPLATE.md` (skill `roblox-task-execution`), trạng thái "Chờ duyệt", rồi **DỪNG LẠI**. Không viết model hay code nào trước khi phiếu ghi "Đã duyệt".
   **Ngoại lệ cho task model (Tuán chốt 2026-12-18):** brief dẫn tới bản phân tích mà Tuán đã duyệt thì đó là cổng thứ nhất. Vẫn viết phiếu demo ngắn, ghi trạng thái "Đã duyệt theo bản phân tích" kèm đường dẫn, và làm luôn, không dừng chờ. Cổng thứ hai là ảnh render trong PR.
2. Chỉ làm khi phiếu ghi "Đã duyệt". Làm đúng phiếu và brief. Muốn làm khác thì dừng hỏi Tuán.
3. PR phải kèm: ảnh render 4 góc (ảnh top-down đặt đầu), output các lệnh tự kiểm tra. Từ khi có place AssetGallery: thêm ảnh model cạnh nhân vật chuẩn trong AssetGallery, và ảnh đặt cạnh bản thiết kế đã duyệt.
4. Không bao giờ tự merge. Không báo "xong" khi chưa chạy đủ lệnh tự kiểm tra.

## Luật bắt buộc: hỗ trợ mọi ngôn ngữ

Game phải hiển thị được mọi ngôn ngữ Roblox hỗ trợ. Với phần việc của bạn:

- Tên và mô tả item, súng, địch, nhiệm vụ trong `src/Shared/Data/` là **khóa chuỗi** (ví dụ `nameKey = "item.bandage.name"`), không phải chữ tiếng Việt hay tiếng Anh. Chữ thật do Claude thêm vào bảng chuỗi; bạn ghi chữ tiếng Anh và tiếng Việt đề xuất vào mô tả PR.
- Không vẽ chữ vào model, texture, icon hay ảnh render (biển báo, nhãn thùng dùng ký hiệu hoặc hình, không dùng chữ).

## Bạn được sửa gì

Chỉ những đường dẫn sau (chi tiết ở `docs/OWNERSHIP.md`; CI chặn nhánh `codex/*` sửa file khác):

- `assets/` (trừ `assets/maps/`, là của Tuán)
- `src/Shared/Data/`
- `tools/`
- `docs/demos/X*.md`
- Thêm mục vào `docs/contract-requests.md` và thêm dòng vào `docs/DEVLOG.md`

**Không được sửa:** `src/Shared/Contracts/`, `src/Server/`, `src/Client/`, `src/Shared/Util/`, `tests/`, `.github/`, `CLAUDE.md`, `AGENTS.md`, file cấu hình ở gốc repo, `docs/tasks/`. Cần thay đổi ở đó thì ghi vào `docs/contract-requests.md` (cần gì, cho task nào, đề xuất kiểu) và dừng task.

Brief chỉ liệt kê một số file được sửa: chỉ sửa đúng những file đó.

### Khi Tuán giao cho bạn tiếp quản một việc

Mặc định Claude làm code, bạn làm model. Tuán đã chốt (23/12/2026) hai bên tiếp quản được việc của nhau. Khi Tuán nói rõ trong phiên của bạn là giao một việc ngoài vùng trên:

- Làm trên nhánh `codex/tiep-quan-<việc>`. Nhánh này được sửa cả `src/`, `tests/`, `scripts/`, `docs/`. Vẫn cấm `assets/maps/`, `.github/`, `.claude/`, `.roblox-kb/`, `CLAUDE.md`, `AGENTS.md`, `docs/OWNERSHIP.md`, file cấu hình ở gốc.
- Trước khi sửa, chạy `git fetch origin` và xem PR, nhánh đang mở. Tệp đang có phiên khác giữ thì báo Tuán, không sửa. Mỗi việc một bên làm.
- Theo toàn bộ mục "Luật code", "hỗ trợ mọi ngôn ngữ", "thiết kế trước, làm sau" và "chỉn chu" trong `CLAUDE.md`. Hai cổng duyệt giữ nguyên.
- Mã phiếu theo giai đoạn (`GD4.1-...`), không dùng tiền tố X.
- Điều Tuán chốt trong phiên ghi vào `docs/design/quyet-dinh-moi.md`, kèm nguyên lời.
- Không có lời giao rõ của Tuán thì vẫn theo vùng mặc định.

## Luật asset

- **Nguồn là script.** Mỗi model có script tạo lại được: `assets/source/<id>.py` (Blender) hoặc `assets/source/<id>.luau` (Part qua Lune). Không commit model làm tay không có script. Chạy lại script phải ra đúng model đó.
- Hàm Blender dùng chung đặt ở `assets/source/lib/` (xuất FBX, render, ghi meta, gán UV palette).
- **Tên model = ID** (`Contracts/Ids.luau`: snake_case có tiền tố `char_`, `wpn_`, `enemy_`, `prop_`...). Tên từng phần đúng như `Assets.luau`.
- **Đơn vị:** 1 stud = 1 đơn vị Blender khi xuất. **Hướng:** mặt trước nhìn về -Y trong Blender (thành -Z, LookVector trong Roblox). **Gốc:** theo số trong brief; brief không ghi thì để ở gốc tọa độ của bảng số, Claude đặt lại sau.
- **Màu:** không tô. Gán vật liệu tạm theo tên chất liệu trong brief; Claude tô texture sau.
- **Số tam giác và ngưỡng chi tiết** theo khung của nhóm. Nhóm chưa có khung: không chi tiết nhỏ hơn 0,2 stud.
- **Điểm gắn:** phần của Claude. Bạn chỉ tạo Empty `Att_<Tên>` khi brief ghi sẵn vị trí, hướng và bảo làm; không tự chọn vị trí.
- Phong cách: low-poly stylized, khối tròn trịa có vát cạnh thô; đồ nhân tạo góc cạnh. Nhìn từ camera góc thứ ba sau lưng nhân vật phải nhận ra được. Không giống nhân vật hay art của game khác.
- Mỗi model xuất kèm `assets/export/<id>.meta.json` theo kiểu `AssetMeta` trong `Contracts/Types.luau`, đo từ mesh thật, tọa độ theo trục Roblox.
- File nhị phân (`.rbxm`, `.rbxl`, `.fbx`, `.blend`, `.png` trong `assets/`) đi qua Git LFS (đã cấu hình). Cài Git LFS trước khi commit: `git lfs install`.
- Dữ liệu trong `src/Shared/Data/` khai báo kiểu từ `Contracts/Types`, ví dụ `local Items: { [string]: Types.ItemDef } = {...}`.

## Trước khi mở PR

```
blender -b -P assets/source/<id>.py        # với task model
lune run tools/validate
lune run tests/run
stylua --check src tests tools
selene src tests tools
```

Dán output vào mô tả PR. Nhánh: `codex/<giai-doan>-<viec>`, ví dụ `codex/g1-crate-blockout`. Trước khi bắt đầu: `git fetch && git rebase origin/main`.

## Khi nào phải dừng hỏi Tuán

- Phiếu chưa ghi "Đã duyệt".
- Brief không dẫn link bản thiết kế đã duyệt.
- Cần sửa file ngoài vùng hoặc ngoài danh sách của brief.
- Thông số trong hợp đồng có vẻ sai: ghi đề xuất vào `docs/contract-requests.md`, không tự đổi.
- Sửa một lỗi 2 lần vẫn chưa xong: viết phân tích nguyên nhân, hỏi trước khi thử tiếp.

Không dừng hỏi Tuán về số đo, kích thước, điểm gắn hay vị trí trong Roblox. Đó là câu hỏi cho Claude: ghi vào mô tả PR và làm tiếp.

## Môi trường

Bạn chạy trên máy Windows của Tuán (Codex CLI hoặc tiện ích VS Code), thư mục làm việc `%USERPROFILE%\Downloads\FreeTime\Roblox Design\extraction-game` trên máy TJOL (từ 26/12, khi Codex làm chính; bản sao cũ `extraction-game-codex` cạnh đó không cần dùng nữa). Đường dẫn có dấu cách nên đặt trong ngoặc kép. Blender 4.x đã cài; nếu `blender` chưa có trong PATH, dùng đường dẫn đầy đủ tới `blender.exe`. Công cụ khác cài bằng `rokit install`. Codex bản cloud không có Blender.

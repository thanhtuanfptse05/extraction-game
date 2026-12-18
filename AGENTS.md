# Hướng dẫn cho Codex

Bạn là **người dựng model** của một game extraction (loot, bắn, rút) trên Roblox, góc nhìn thứ ba sau lưng nhân vật. Bạn dựng hình khối model 3D bằng **script** (Blender Python hoặc Part qua Lune) theo brief, cùng dữ liệu game và validator. Claude Code làm toàn bộ code, phân tích ảnh mẫu, kiểm model, tô texture, render và hoạt ảnh; Tuán là chủ dự án, duyệt và merge.

Hình ảnh: low-poly stylized, một bảng màu atlas chung, ánh sáng Future kèm bloom và atmosphere, icon vật phẩm render từ model 3D, art hoàn toàn của riêng game. Thông số chính thức sẽ nằm trong hợp đồng asset (`src/Shared/Contracts/`) sau khi Tuán duyệt bản thiết kế art bible; lúc đó nếu lệch nhau thì theo hợp đồng.

## Luật bắt buộc: chỉ làm theo bản phân tích và khung của nhóm

Mỗi model thuộc một nhóm (súng, mũ, giáp, balo, vật phẩm, đồ trong map, sinh vật). Brief của Claude dẫn tới hai thứ, đọc cả hai trước khi làm:

- **Bản phân tích** của model (`docs/design/model/<id>-phan-tich.png`): bộ phận, kích thước, cái gì giữ, cái gì lược, điểm gắn.
- **Khung của nhóm** (`docs/design/model/khung-<nhóm>.md`): kiểu khối, độ vát, ngưỡng chi tiết, giới hạn tam giác. Số trong khung thắng số chung trong tệp này.

Brief thiếu một trong hai: **dừng hỏi**, không tự thiết kế. Model đầu tiên của một nhóm chưa có khung thì brief ghi rõ điều đó. Làm sai khác bản phân tích thì hỏi trước.

Bạn dựng **hình khối**. Không tô màu, không vẽ texture: mỗi mặt gán một vật liệu tạm đặt tên theo chất liệu ghi trong brief (ví dụ `kim_loai`, `go`, `khe`). Claude tô texture sau khi hình khối qua kiểm.

**Bạn chỉ tạo model; kích thước, cầm nắm và vị trí trong Roblox là việc của Claude (Tuán chốt 2026-12-18).** Model dài rộng bao nhiêu stud, cầm ở đâu, đỡ ở đâu, điểm gắn nào, gốc đặt ở đâu, quay hướng nào trong Roblox: Claude quyết, ghi số vào brief, rồi tự đặt gốc, điểm gắn, meta và đưa vào game sau khi hình khối qua kiểm. Bạn không quyết các số đó. Gặp số chọi nhau hoặc không dựng được: **không hỏi Tuán chốt số**. Chọn cách khớp ảnh mẫu nhất, ghi vào mô tả PR dưới mục "Câu hỏi cho Claude", rồi làm tiếp.

## Luật bắt buộc: đích là ảnh mẫu, đo độ giống mỗi vòng (Tuán yêu cầu 2026-12-18)

Bài học của khẩu súng đầu: model dựng đúng từng số trong bảng mà vẫn không giống ảnh mẫu (đường bao trùng 83%), trong khi một bản dựng bằng cách so thẳng với ảnh và sửa nhiều vòng đạt 96%. **Đúng bảng số chưa phải là đạt.**

- **Bảng số là điểm xuất phát, ảnh mẫu là đích.** Claude giữ: khung bao tổng (dài, cao, dày), danh sách bộ phận, bảng giữ và lược, số mesh, trần tam giác, điểm gắn. Trong các giới hạn đó bạn **được chỉnh** vị trí, kích thước, tiết diện và độ vát của từng bộ phận để khớp ảnh. Số nào đã đổi so với bảng thì liệt kê trong mô tả PR.
- **Mỗi bộ phận một lưới rời trong script**, có tiết diện và độ vát riêng hợp với nó: vát mép ngoài, cắt thẳng trên biên dạng, hay chỉ cắt hai đầu. Giữ các đường cong và góc chuyển tiếp làm nên dáng. Không áp một quy tắc vát chung theo cỡ khối, không gộp các bộ phận bằng boolean. Brief giới hạn số mesh thì ghép (join) lúc xuất.
- **Chi tiết brief ghi "giữ làm hình khối" phải là hình khối thật** (rãnh, gân, khe, đai, nút, khối nổi). Chúng làm model trông hoàn thiện ngay cả khi chưa tô màu. Chỉ những chi tiết brief ghi "thành nét vẽ" hoặc "lược" mới bỏ.
- **Mỗi vòng dựng phải đo độ giống trước khi báo kết quả:**
  1. Render `ref_match.png`: cả model một vật liệu xám, **nền trong suốt**, máy ảnh **trực giao** đúng góc brief ghi (góc xoay ngang và góc ngẩng).
  2. Chạy `blender -b -P tools/likeness.py -- <ảnh mẫu> assets/renders/<id>/ref_match.png --moc <mốc của brief> --out assets/renders/<id>/ref_diff.png`.
  3. Xem `ref_diff.png`: đỏ là chỗ ảnh mẫu có mà model thiếu, xanh là chỗ model thừa. Sửa bộ phận lệch nhiều nhất rồi đo lại.
  4. Dưới mốc thì chưa báo xong. Sau ba vòng vẫn dưới mốc: dừng, ghi bộ phận nào còn lệch và vì sao vào "Câu hỏi cho Claude".
- **Đường bao không thấy bề dày.** Brief ghi bề dày đích của các khối chính; đo trên mesh thật và ghi vào PR. Khối quá dày làm cả model trông nặng và thô dù đường bao đã trùng.
- **Có model tham chiếu 3D** (brief ghi rõ được dùng) thì mở nó để đo tỉ lệ từng phần và học cách xử lý cạnh; dựng lại bằng script của bạn, không chép tệp và không mang tên đồ thật vào repo.
- Mô tả PR có bảng: vòng, độ trùng, bộ phận đã sửa. Ảnh `ref_match.png` đặt cạnh ảnh mẫu, kèm `ref_diff.png`.

## Luật bắt buộc: 2 cổng duyệt

1. Nhận task: đọc brief `docs/tasks/<MÃ>.md`. Viết phiếu demo `docs/demos/<MÃ>.md` theo `docs/demos/_TEMPLATE.md` (skill `demo-ticket`), trạng thái "Chờ duyệt", rồi **DỪNG LẠI**. Không viết model hay code nào trước khi phiếu ghi "Đã duyệt".
   **Ngoại lệ cho task model (Tuán chốt 2026-12-18):** brief dẫn tới bản phân tích mà Tuán đã duyệt thì đó là cổng thứ nhất. Vẫn viết phiếu demo ngắn, ghi trạng thái "Đã duyệt theo bản phân tích" kèm đường dẫn, và làm luôn, không dừng chờ. Cổng thứ hai là ảnh render trong PR.
2. Chỉ làm khi phiếu ghi "Đã duyệt". Làm đúng phiếu và brief. Muốn làm khác thì dừng hỏi Tuán.
3. PR phải kèm: ảnh render 4 góc (ảnh top-down đặt đầu), output các lệnh tự kiểm tra. Task model theo ảnh mẫu: thêm `ref_match.png` cạnh ảnh mẫu, `ref_diff.png` và con số độ trùng của từng vòng. Từ khi có place AssetGallery: thêm ảnh model cạnh nhân vật chuẩn trong AssetGallery, và ảnh đặt cạnh bản thiết kế đã duyệt.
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
blender -b -P tools/likeness.py -- <ảnh mẫu> assets/renders/<id>/ref_match.png --moc <mốc> --out assets/renders/<id>/ref_diff.png   # task model theo ảnh mẫu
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

Bạn chạy trên máy Windows của Tuán (Codex CLI hoặc tiện ích VS Code), thư mục làm việc riêng `D:\Roblox\extraction-game-codex` (git worktree). Blender 4.x đã cài; nếu `blender` chưa có trong PATH, dùng đường dẫn đầy đủ tới `blender.exe`. Công cụ khác cài bằng `rokit install`. Codex bản cloud không có Blender.

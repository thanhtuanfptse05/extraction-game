# Phiếu demo S0: Dựng khung dự án (gộp đa ngôn ngữ)

- **Mã task:** S0 (giai đoạn 0 trong lộ trình)
- **Người làm:** Claude
- **Nhánh:** `claude/s0-khung-du-an`
- **Repo:** `thanhtuanfptse05/extraction-game` (riêng tư, tên tạm, đổi được khi bạn chốt tên game)
- **Trạng thái:** Đã duyệt (Tuán, 2026-12-16)

## Mục tiêu

Repo có đủ khung để Claude và Codex làm song song không đụng nhau: mở được trong Studio qua Rojo, công cụ ghim phiên bản, hợp đồng chung, hướng dẫn cho từng AI, đa ngôn ngữ từ đầu, và CI tự kiểm tra mọi PR. Chưa có gameplay. Khung chép từ phần đã chạy được của repo coldfeather (nhánh khung S0 và S0.1), đổi tên và bỏ phần riêng của game đó.

## Sẽ làm

1. **Công cụ (Rokit):** `rokit.toml` ghim rojo 7.7.x, wally, selene, stylua, lune, luau-lsp; cấu hình `selene.toml`, `stylua.toml`, `.luaurc` (bật `--!strict`), `.vscode/` gợi ý extension.
2. **Rojo:** `default.project.json` nối `src/Server`, `src/Client`, `src/Shared` vào ServerScriptService, StarterPlayerScripts, ReplicatedStorage.
3. **Khung code chạy được:** server tự nạp mọi file trong `Services/`, in `[Game] Server started v0.0.1`; client tự nạp `Controllers/`, in `[Game] Client started v0.0.1` và hiện số phiên bản nhỏ ở góc dưới phải. Thêm Service, Controller, màn UI mới chỉ cần đặt file vào thư mục, không sửa file tổng nào. Thu lỗi qua `ScriptContext.Error` và `LogService`.
4. **Đa ngôn ngữ:** bảng chuỗi `src/Shared/Localization/Strings.luau` (mỗi khóa có `en` và `vi` viết tay), module `Text.get(key, args)`, `Text.number(n)`, `Text.onLanguageChanged`, nạp thành `LocalizationTable` để Roblox tự dịch các ngôn ngữ khác. Nhãn phiên bản dùng khóa `hud.version`: tiếng Việt "Phiên bản 0.0.1", tiếng Anh "Version 0.0.1".
5. **Hợp đồng v0** (`src/Shared/Contracts/`): `Version`, `Ids` (quy ước tên), `Types` (khung trống). Chưa có hợp đồng model, vì theo luật của bạn model phải có bản thiết kế được duyệt trước.
6. **Thư mục và vùng sở hữu:** `assets/` (Codex, trừ `assets/maps/` là của bạn), `src/Shared/Data/` và `tools/` (Codex), còn lại của Claude. Ghi trong `docs/OWNERSHIP.md`. Git LFS cho `.rbxm`, `.fbx`, `.blend`, `.png` trong `assets/`.
7. **Hướng dẫn cho AI:** `CLAUDE.md` và `AGENTS.md` bằng tiếng Việt: hai cổng duyệt, cổng thiết kế trước (UI và model phải có bản thiết kế bạn duyệt rồi mới làm), bug P0 đến P3, đa ngôn ngữ, vùng sở hữu, lệnh tự kiểm tra trước khi mở PR, khi nào phải dừng hỏi. Skill trong `.claude/skills/` và `.agents/skills/`: demo-ticket, bug-fix, luau-style, asset-review, blender-lowpoly-asset.
8. **Mẫu tài liệu:** phiếu demo, brief Codex, báo bug (GitHub Issue), PR, `docs/contract-requests.md`, `docs/CHANGELOG-contracts.md`, `docs/DEVLOG.md`, và mới thêm `docs/playtests/_TEMPLATE.md` (giả thuyết, ai chơi, thấy gì, việc cần làm) theo phần 5 của lộ trình.
9. **CI (GitHub Actions), 6 bước cho mọi PR và main:** `stylua --check`; `selene`; `luau-lsp analyze` strict; test Lune (gồm kiểm bảng chuỗi đủ en/vi, tham số khớp, khóa đã khai báo, không có chữ viết cứng trong `src/Client` và `src/Server`); `rojo build` ra file place và xuất `localization.csv`; kiểm vùng sở hữu (nhánh `codex/*` sửa ngoài vùng Codex thì đỏ).
10. **README.md:** cách cài và chạy lần đầu.

## Không làm trong task này

Gameplay, tầm nhìn, map, UI thật, model, art bible, ProfileStore (thêm ở giai đoạn 2), game Dev và game chính trên Roblox (bạn tự tạo khi tới lúc). Chưa có brief nào cho Codex: brief đầu tiên đến sau khi bạn duyệt bản thiết kế art bible.

## File sẽ sửa

Toàn bộ là file mới trong repo `extraction-game`: các file cấu hình ở gốc, `.github/`, `.claude/`, `.agents/`, `.vscode/`, `docs/`, `src/`, `tests/`, `scripts/`, các thư mục rỗng trong `assets/` và `tools/`.

## Cách xem (bạn tự làm, khoảng 10 phút)

1. Trên GitHub mở PR của nhánh `claude/s0-khung-du-an`: 6 dấu tích CI đều xanh.
2. Trên máy, trong `D:\Roblox\extraction-game`:
   ```
   git fetch
   git checkout claude/s0-khung-du-an
   rokit install
   wally install
   rojo serve
   ```
3. Mở Studio, tạo Baseplate, bấm Connect trong plugin Rojo, bấm Play.
4. Output có 2 dòng `Server started v0.0.1` và `Client started v0.0.1`, không có dòng đỏ. Góc dưới phải hiện "Phiên bản 0.0.1" hoặc "Version 0.0.1".
5. Đổi ngôn ngữ test sang English rồi Play lại: chữ đổi theo.
6. Đọc lướt `CLAUDE.md`, `AGENTS.md`, `docs/OWNERSHIP.md`.

## Bằng chứng đính trong PR

CI xanh; ảnh một lần CI đỏ có chủ đích (thêm `.Text = "Nhặt"` vào một file thử); output `rojo build`; nếu Studio MCP đã bật thì thêm ảnh chụp Play trong Studio do tôi chạy qua phiên điều khiển máy.

## Tiêu chí đạt

- [ ] CI xanh cả 6 bước trên PR, và đỏ khi có chữ viết cứng
- [ ] Máy bạn chạy được `rokit install`, `wally install`, `rojo serve` không lỗi
- [ ] Play trong Studio thấy 2 dòng "started" và số phiên bản, Output không có dòng đỏ
- [ ] Nhãn phiên bản đổi chữ khi đổi ngôn ngữ
- [ ] Mỗi thư mục có đúng một chủ trong `docs/OWNERSHIP.md`
- [ ] `CLAUDE.md` và `AGENTS.md` ghi đúng các luật của bạn, gồm cổng thiết kế trước

## Câu hỏi cho bạn

1. Tên tạm `extraction-game` cho repo được không, hay bạn có tên khác?
2. Ba đề xuất ở phần 2 của lộ trình (ProfileStore từ giai đoạn 2; smoke test 2 người là hai trận riêng; đa ngôn ngữ ngay từ khung) bạn đồng ý không?

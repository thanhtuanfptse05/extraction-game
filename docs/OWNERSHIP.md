# Vùng sở hữu file

Mỗi thư mục có đúng một chủ. Hai AI không bao giờ sửa cùng một file, nên Git không có xung đột.
CI (job "Vùng sở hữu file", script `.github/scripts/check-ownership.sh`) chặn PR sửa ngoài vùng, dựa vào tên nhánh `claude/*` hoặc `codex/*`.

| Đường dẫn | Chủ | Ghi chú |
|---|---|---|
| `src/Server/`, `src/Client/` | Claude | Service, Controller, UI |
| `src/Shared/Contracts/` | Claude | Hợp đồng chung. Codex chỉ đọc, cần gì thì ghi `docs/contract-requests.md` |
| `src/Shared/Util/`, `src/Shared/GameVersion.luau` | Claude | |
| `src/Shared/Localization/` | Claude | Bảng chuỗi en/vi. Codex đề xuất chữ trong mô tả PR |
| `scripts/` | Claude | Script Lune (xuất CSV dịch...) |
| `src/Shared/Data/` | Codex | Dữ liệu item, súng, địch, loot. Claude chỉ sửa trong PR đổi hợp đồng, và tới hết GĐ4 trên nhánh `claude/gd1-*` đến `claude/gd4-*` (mục dưới) |
| `src/Shared/Models/` | Claude | Danh mục model của các món (hợp đồng ở `Contracts/Assets.luau`), luồng đưa model vào game giữ |
| `assets/` (trừ `assets/maps/`) | Codex và Claude | Codex: script dựng hình khối, file xuất. Claude: kiểm, kích thước theo stud, gốc, điểm gắn, meta, texture, bảng màu, render, hoạt ảnh, đưa vào game. File đang nằm trong một brief mở của Codex thì Claude chờ Codex xong (Tuán chốt 2026-12-18) |
| `assets/maps/` | Tuán | Map. AI không đụng |
| `tools/` | Codex và Claude | Validator (`tools/validate.luau` được CI chạy), công cụ kiểm và tô model |
| `tests/` | Claude | Test Lune cho code |
| `docs/demos/A*.md`, `docs/demos/C*.md`, `docs/demos/S*.md` | Claude | Phiếu demo của Claude |
| `docs/playtests/` | Claude ghi, Tuán sửa được | Ghi chú các vòng chơi thử |
| `docs/demos/X*.md` | Codex | Phiếu demo của Codex |
| `docs/tasks/` | Claude | Brief giao việc cho Codex |
| `docs/design/` | Claude | Bản vẽ UI, bản phân tích model, khung phong cách của từng nhóm |
| `style/` | Claude | Bộ phong cách môi trường của map. Đổi giá trị thì tăng `version`, Tuán duyệt |
| `docs/contract-requests.md` | Codex thêm, Claude xử lý | |
| `docs/DEVLOG.md` | Cả ba thêm dòng | Không sửa dòng cũ |
| `docs/TIEN-DO.md`, `docs/design/quyet-dinh-moi.md` | Cả ba cập nhật | Tiến độ chung và quyết định mới. Kéo `main` về trước khi sửa |
| `docs/ke-hoach-trien-khai.md` | Claude | Kế hoạch cả game |
| `docs/TASKS.md` | Tuán | |
| `CLAUDE.md`, `AGENTS.md`, `.claude/`, `.roblox-kb/`, `.github/`, file cấu hình ở gốc | Claude | Tuán duyệt qua PR. Skill không nằm trong repo này mà ở kho `roblox-kb` |

## Ngoại lệ

### Codex tiếp quản một việc theo lời Tuán

**Từ 26/12/2026 Tuán giao toàn bộ dự án cho Codex**, nên mọi việc của Codex dùng nhánh dưới đây, cho tới khi Tuán nói đổi lại.

Tuán chốt 23/12/2026: hai bên tiếp quản được việc của nhau. Khi Tuán giao rõ một việc, Codex làm trên nhánh `codex/tiep-quan-<việc>` và được sửa mọi nơi, trừ `assets/maps/`, `.github/`, `.claude/`, `.roblox-kb/`, `CLAUDE.md`, `AGENTS.md`, `docs/OWNERSHIP.md` và file cấu hình ở gốc. Mỗi việc một bên làm. CI kiểm được vùng file, không kiểm được lời giao: PR phải dẫn lời Tuán.

### Hợp đồng đổi kiểu

Khi hợp đồng đổi kiểu có sẵn (tăng `Contracts/Version.luau`), Claude sửa luôn các file `src/Shared/Data/` bị ảnh hưởng trong cùng PR. Lúc đó không được có task Codex nào đang mở ở các file đó.

### Dữ liệu mẫu GĐ1 đến GĐ4

Theo kế hoạch triển khai (mục 9, điểm 6), Claude viết dữ liệu mẫu tới hết GĐ4; Codex nhận lại `src/Shared/Data/` từ GĐ5. CI cho nhánh `claude/gd1-*` đến `claude/gd4-*` sửa `src/Shared/Data/`. Trong GĐ1 mỗi file có một luồng giữ để hai luồng không sửa cùng file:

| File | Luồng giữ |
|---|---|
| `Data/Items.luau` (chỉ gộp nhóm), `ItemGroups/Backpacks`, `Food`, `Loot`, `Data/Kit.luau`, `Data/LootTables.luau` | Triển khai GĐ1 (điều phối) |
| `ItemGroups/Weapons`, `Ammo`, `Armor`, `Repair`, `Data/Weapons.luau`, `Data/Enemies.luau` | GĐ1 giáp, đạn và súng |
| `ItemGroups/Medical`, `Lights` | GĐ1 trạng thái xấu và phần còn lại |

Thêm món vào kit hay bảng loot thì nhắn luồng điều phối.

Trong GĐ2: `Data/RoomObjects.luau` do luồng Điều phối và triển khai GĐ2 giữ; `Data/Kit.luau` (gói khởi đầu) do luồng GĐ2 phòng riêng và rương kho giữ. Các file khác giữ như bảng trên, cần sửa thì nhắn luồng điều phối GĐ2.

### Việc GĐ4-SÚNG giao được cho Codex

Trên nhánh `codex/gd4-sung-*`, Codex được sửa thêm `src/`, `tests/`, `docs/CHANGELOG-contracts.md`, `docs/tasks/GD4-chinh-sung.md`, `docs/demos/GD4-chinh-sung.md`, `docs/demos/bang-chung/GD4-SUNG/` và `docs/design/GD4/`, theo brief `docs/tasks/GD4-chinh-sung.md`. Mỗi lúc chỉ một bên làm việc này.

### File giữ thư mục trống

File `.gitkeep` và `init.meta.json` (giữ thư mục trống) ai thêm cũng được.

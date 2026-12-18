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
| `src/Shared/Data/` | Codex | Dữ liệu item, súng, địch, loot. Claude chỉ sửa trong PR đổi hợp đồng |
| `assets/` (trừ `assets/maps/`) | Codex và Claude | Codex: script dựng hình khối, file xuất. Claude: kiểm, kích thước theo stud, gốc, điểm gắn, meta, texture, bảng màu, render, hoạt ảnh, đưa vào game. File đang nằm trong một brief mở của Codex thì Claude chờ Codex xong (Tuán chốt 2026-12-18) |
| `assets/maps/` | Tuán | Map. AI không đụng |
| `tools/` | Codex và Claude | Validator (`tools/validate.luau` được CI chạy), công cụ kiểm và tô model |
| `tests/` | Claude | Test Lune cho code |
| `docs/demos/A*.md`, `docs/demos/C*.md`, `docs/demos/S*.md` | Claude | Phiếu demo của Claude |
| `docs/playtests/` | Claude ghi, Tuán sửa được | Ghi chú các vòng chơi thử |
| `docs/demos/X*.md` | Codex | Phiếu demo của Codex |
| `docs/tasks/` | Claude | Brief giao việc cho Codex |
| `docs/design/` | Claude | Bản vẽ UI, bản phân tích model, khung phong cách của từng nhóm |
| `docs/contract-requests.md` | Codex thêm, Claude xử lý | |
| `docs/DEVLOG.md` | Cả ba thêm dòng | Không sửa dòng cũ |
| `docs/TASKS.md` | Tuán | |
| `CLAUDE.md`, `AGENTS.md`, `.claude/`, `.agents/`, `.github/`, file cấu hình ở gốc | Claude | Tuán duyệt qua PR |

## Ngoại lệ duy nhất

Khi hợp đồng đổi kiểu có sẵn (tăng `Contracts/Version.luau`), Claude sửa luôn các file `src/Shared/Data/` bị ảnh hưởng trong cùng PR. Lúc đó không được có task Codex nào đang mở ở các file đó.

File `.gitkeep` và `init.meta.json` (giữ thư mục trống) ai thêm cũng được.

# Vùng sở hữu file

**Từ 01/01/2027 (D-173):** Claude và Codex sửa được mọi nơi như nhau. Bên nào đang mở thì làm chính, mỗi lúc chỉ một bên sửa một việc. Ai đang giữ việc gì ghi ở đầu `docs/TIEN-DO.md`.

CI (job "Vùng sở hữu file", script `.github/scripts/check-ownership.sh`) kiểm PR của nhánh `claude/*` và `codex/*`.

| Đường dẫn | Ai sửa | Ghi chú |
|---|---|---|
| `assets/maps/` | Chỉ Tuán | Map. AI không đụng. CI chặn. |
| `src/`, `tests/`, `scripts/`, `tools/`, `assets/` (trừ `assets/maps/`), `style/`, `docs/` | Bên đang giữ việc (Claude hoặc Codex) | Trước khi sửa: `git fetch origin`, xem PR đang mở và bảng giữ việc ở `docs/TIEN-DO.md`. |
| `docs/design/nhat-ky-quyet-dinh.md`, `docs/design/thiet-ke-hop-nhat.md` | Bên đang giữ việc | Bản gốc của thiết kế. Chỉ thêm hay sửa luật khi có lời Tuán; nhật ký chỉ thêm dòng, không sửa dòng cũ. |
| `docs/design/quyet-dinh-moi.md` | Không ai | Sổ CX đã đóng ngày 01/01/2027. Giữ để tra lời gốc. |
| `docs/TIEN-DO.md` | Bên đang giữ việc | Cập nhật trong cùng PR khi xong một bước. Kéo `main` về trước khi sửa. |
| `docs/DEVLOG.md` | Ai cũng thêm dòng | Không sửa dòng cũ. |
| `style/` | Bên đang giữ việc | Đổi giá trị thì tăng `version`, Tuán duyệt. |
| `AGENTS.md`, `CLAUDE.md`, `docs/OWNERSHIP.md`, `.github/`, `.claude/`, `.roblox-kb/`, tệp cấu hình ở gốc | Bên đang giữ việc, khi Tuán giao hoặc việc bắt buộc phải sửa | Tệp luật và CI. Nêu rõ ở đầu mô tả PR. CI in cảnh báo để Tuán để ý khi duyệt. |
| `.gitkeep`, `init.meta.json` | Ai cũng thêm | File giữ thư mục trống. |

## Điều không đổi

- Tuán duyệt và tự merge mọi PR. AI không merge, không publish, không force push.
- Đổi kiểu trong hợp đồng: tăng `Contracts/Version.luau`, ghi `docs/CHANGELOG-contracts.md`, sửa luôn các file `src/Shared/Data/` bị ảnh hưởng trong cùng PR.
- Skill không nằm trong repo này mà ở kho `roblox-kb`.

## Lịch sử

Trước 01/01/2027 mỗi thư mục có một chủ: Claude giữ code, hợp đồng, test và tài liệu thiết kế; Codex giữ `src/Shared/Data/`, script dựng model và phiếu `docs/demos/X*.md`; CI chặn theo tên nhánh, có ngoại lệ cho nhánh `claude/gd1-*` đến `claude/gd4-*`, `codex/gd4-sung-*` và `codex/tiep-quan-*`. Từ 26/12/2026 đến 01/01/2027 Codex làm chính toàn bộ trên nhánh `codex/tiep-quan-*`. Bảng cũ xem bằng `git log -p docs/OWNERSHIP.md`.

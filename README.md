# extraction-game (tên tạm)

Game extraction (loot, bắn, rút) trên Roblox, góc nhìn thứ ba. PvE trước, PvP sau.

Mọi việc đi qua phiếu demo trong `docs/demos/` (Chờ duyệt → Đã duyệt) rồi PR có bằng chứng. UI và model phải có bản thiết kế demo Tuán đã duyệt trước khi làm. Tuán duyệt và merge.

## Cài lần đầu (một máy mới)

1. Cài [Roblox Studio](https://create.roblox.com/), Git, [Git LFS](https://git-lfs.com/), VS Code. Máy của Codex cần thêm Blender 4.x.
2. Cài [Rokit](https://github.com/rojo-rbx/rokit): tải bản mới nhất ở trang Releases, giải nén, chạy `rokit self-install`, rồi mở lại terminal. Thư mục `%USERPROFILE%\.rokit\bin` phải đứng **trước** các bản rojo/wally cài kiểu khác trong PATH, để máy dùng đúng phiên bản ghim trong `rokit.toml` (kiểm tra bằng `rojo --version`).
3. Lấy code và công cụ:
   ```
   git lfs install
   git clone https://github.com/thanhtuanfptse05/extraction-game
   cd extraction-game
   rokit install
   wally install
   ```
4. Trong Studio: cài plugin Rojo bằng `rojo plugin install` (đúng phiên bản Rojo trong `rokit.toml`).
5. Trong VS Code: cài các tiện ích được gợi ý khi mở thư mục (Rojo, Luau Language Server, selene, StyLua).

## Chạy game trong Studio

```
rojo serve
```

Mở Studio, tạo place **Baseplate**, bấm **Rojo › Connect**, rồi bấm **Play**. Output có:

```
[Game] Server started v0.0.1 (...)
[Game] Client started v0.0.1 (...)
```

và góc dưới phải màn hình có chữ "Phiên bản 0.0.1" (hoặc "Version 0.0.1" nếu Roblox của bạn để tiếng Anh).

## Kiểm tra trước khi mở PR

```
stylua --check src tests tools scripts
selene src tests tools scripts
lune run tests/run
rojo build default.project.json --output build/ExtractionGame.rbxl
```

CI trên GitHub chạy đủ các bước này cùng `luau-lsp analyze` (strict) và kiểm vùng sở hữu file cho mọi PR.

## Ai làm gì

- `CLAUDE.md`: luật cho Claude Code (toàn bộ code, hợp đồng, bản thiết kế demo, brief).
- `AGENTS.md`: luật cho Codex (model 3D, asset, dữ liệu, validator).
- `docs/OWNERSHIP.md`: thư mục nào của ai.
- `docs/demos/`: phiếu demo, duyệt trước khi làm. `docs/tasks/`: brief giao việc cho Codex. `docs/playtests/`: ghi chú các vòng chơi thử.

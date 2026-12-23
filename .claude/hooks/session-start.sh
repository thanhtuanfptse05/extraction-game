#!/bin/bash
# Phiên cloud: cài bộ skill của kho roblox-kb vào thư mục skill cá nhân, đúng bản ghim ở .roblox-kb/project.toml.
# Trên máy thật thì cài tay một lần bằng `python tools/kb.py install` trong kho, hook này không chạy.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"
kb="${ROBLOX_KB_DIR:-$(cd .. && pwd)/roblox-kb}"

if [ ! -f "$kb/tools/kb.py" ] || [ ! -f "$kb/release.lock.json" ]; then
  echo "[roblox-kb] Phiên này không có kho roblox-kb ở $kb nên chưa cài skill của kho. Gắn repo kho vào phiên, hoặc đọc thẳng INDEX.md của kho khi cần."
  exit 0
fi

want="$(sed -n 's/^release *= *"\([^"]*\)".*/\1/p' .roblox-kb/project.toml | head -n 1)"
have="$(python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1], encoding="utf-8"))["release"])' "$kb/release.lock.json")"
if [ "$want" != "$have" ]; then
  echo "[roblox-kb] Game ghim bản $want nhưng kho trong phiên là bản $have. Vẫn cài bản đang có; cập nhật kho hoặc sửa .roblox-kb/project.toml cho khớp."
fi

# Đã cài đúng bản thì kb.py không ghi gì; bản cài bị sửa tay thì nó dừng và báo, không ghi đè.
if ! out="$(python3 "$kb/tools/kb.py" install --target claude 2>&1)"; then
  echo "[roblox-kb] Cài skill của kho không thành: $out"
  exit 1
fi
if printf '%s\n' "$out" | grep -Eq ": (mới|thay|skill cũ)"; then
  echo "[roblox-kb] Đã cài skill của kho bản $have. Bảng việc nào dùng skill nào: $kb/INDEX.md"
fi

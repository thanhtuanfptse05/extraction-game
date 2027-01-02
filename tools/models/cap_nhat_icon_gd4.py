"""Đọc assets/export/tai_len.json và xuất bảng mã ảnh Roblox (rbxassetid://) cho toàn bộ icon GĐ4.0
vào src/Shared/Models/UploadedIcons.luau để game chạy ngoài Studio hiện đủ icon không cần atlas cục bộ.
"""

import json
from quan_su import kits
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TAI_LEN = ROOT / "assets/export/tai_len.json"
OUT = ROOT / "src/Shared/Models/UploadedIcons.luau"


def main():
    book = json.loads(TAI_LEN.read_text(encoding="utf-8"))
    by_rel = {}
    for rel, entry in sorted(book.items()):
        if not rel.startswith("icons/") or entry.get("state") != "xong" or not entry.get("assetId"):
            continue
        stem = Path(rel).stem.lower()
        by_rel[stem] = int(entry["assetId"])

    for item, data, _, image in kits():
        by_rel[Path(data["icon"]).stem] = image
        by_rel[item] = image

    lines = [
        "--!strict",
        "-- Mã ảnh Roblox của các icon GĐ4.0 đã tải lên qua Open Cloud (sinh bởi tools/models/cap_nhat_icon_gd4.py).",
        "-- Dùng làm nguồn ảnh ngoài Studio; trong Studio vẫn hỗ trợ atlas xem trước.",
        "",
        "local UploadedIcons: { [string]: number } = {",
    ]
    for stem, asset_id in sorted(by_rel.items()):
        lines.append(f'\t["{stem}"] = {asset_id},')
    lines.extend([
        "}",
        "",
        "return table.freeze(UploadedIcons)",
    ])
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    print(f"Wrote {len(by_rel)} uploaded icon IDs to {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()

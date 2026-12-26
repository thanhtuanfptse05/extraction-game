"""Đóng bộ ảnh sưu tầm đã duyệt thành atlas xem trước trong Studio."""

import json
from pathlib import Path
import subprocess

from PIL import Image


def main():
    root = Path(__file__).resolve().parents[2]
    source = root / "assets/export/icons/do-suu-tam"
    output = root / "src/Client/UI/DevCollectibleIconData.luau"
    catalog = json.loads((source / "danh-muc.json").read_text(encoding="utf-8"))
    tile = 40
    columns = 16
    rows = (len(catalog) + columns - 1) // columns
    atlas = Image.new("RGBA", (columns * tile, rows * tile))
    indices = []
    for index, entry in enumerate(catalog):
        with Image.open(source / entry["tep"]) as original:
            icon = original.convert("RGBA")
            icon.thumbnail((tile - 2, tile - 2), Image.Resampling.LANCZOS)
        x = index % columns * tile + (tile - icon.width) // 2
        y = index // columns * tile + (tile - icon.height) // 2
        atlas.paste(icon, (x, y))
        indices.append(f'\t\t[{json.dumps(entry["ma"], ensure_ascii=False)}] = {index},')

    indexed = atlas.quantize(colors=256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
    palette = bytes(indexed.getpalette("RGBA"))
    palette = palette.ljust(256 * 4, b"\x00")
    encoder = (
        'const fs = require("node:fs"), zlib = require("node:zlib"); '
        'process.stdout.write(zlib.zstdCompressSync(fs.readFileSync(0)).toString("base64"));'
    )
    encoded = subprocess.run(
        ["node", "-e", encoder], input=palette + indexed.tobytes(), capture_output=True, check=True
    ).stdout.decode("ascii")
    parts = [f'\t\t"{encoded[i:i + 1200]}",' for i in range(0, len(encoded), 1200)]
    lines = [
        "--!strict",
        "-- Sinh bởi tools/economy/xuat-icon-studio.py.",
        "return {",
        f"\ttile = {tile},",
        f"\tcolumns = {columns},",
        f"\trows = {rows},",
        "\tbyCode = {",
        *indices,
        "\t},",
        "\tpixels = {",
        *parts,
        "\t},",
        "}",
    ]
    output.write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

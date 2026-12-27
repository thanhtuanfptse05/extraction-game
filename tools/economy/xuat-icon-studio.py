"""Đóng ảnh Đồ vật thành các atlas xem trước trong Studio."""

import json
from pathlib import Path
import subprocess

from PIL import Image


def write_atlas(entries, columns, output, tile=40):
    rows = (len(entries) + columns - 1) // columns
    atlas = Image.new("RGBA", (columns * tile, rows * tile))
    indices = []
    for index, (code, path) in enumerate(entries):
        with Image.open(path) as original:
            icon = original.convert("RGBA")
            icon.thumbnail((tile - 2, tile - 2), Image.Resampling.LANCZOS)
        x = index % columns * tile + (tile - icon.width) // 2
        y = index // columns * tile + (tile - icon.height) // 2
        atlas.paste(icon, (x, y))
        indices.append(f'\t\t[{json.dumps(code, ensure_ascii=False)}] = {index},')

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
    output.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")


def main():
    root = Path(__file__).resolve().parents[2]
    assets = root / "assets/export/icons"
    output = root / "src/Client/UI"
    collectibles = assets / "do-suu-tam"
    catalog = json.loads((collectibles / "danh-muc.json").read_text(encoding="utf-8"))
    write_atlas(
        [(entry["ma"], collectibles / entry["tep"]) for entry in catalog],
        16,
        output / "DevCollectibleIconData.luau",
    )
    items = json.loads((root / "tools/economy/mon.json").read_text(encoding="utf-8"))
    shop_icons = [
        (entry["id"], assets / (entry["icon"] + ".png"))
        for entry in items
        if entry.get("npc") and entry.get("icon") and entry["bac"] <= 5
        and (assets / (entry["icon"] + ".png")).is_file()
    ]
    write_atlas(shop_icons, 12, output / "DevShopIconData.luau", tile=64)
    materials = [f"M{number}" for number in range(1, 26) if number not in {1, 2, 3, 4, 7, 8}]
    materials.extend(("N1", "N3"))
    write_atlas(
        [(code, assets / "vat-lieu-tien" / f"{code.lower()}.png") for code in materials],
        7,
        output / "DevMaterialIconData.luau",
    )
    write_atlas(
        [(path.stem, path) for path in sorted((assets / "hop-dan").glob("ammo_*.png"))],
        6,
        output / "DevAmmoIconData.luau",
        tile=80,
    )


if __name__ == "__main__":
    main()

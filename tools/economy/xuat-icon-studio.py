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
    source = "\n".join(lines) + "\n"
    if len(source.encode("utf-8")) >= 200000:
        raise ValueError(f"{output.name} exceeds Studio script size")
    output.write_text(source, encoding="utf-8", newline="\n")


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
    write_atlas(
        [(entry["ma"], collectibles / entry["tep"]) for entry in catalog if entry["bac"] == 7],
        4,
        output / "InspectIconData.luau",
        tile=112,
    )
    # Studio cục bộ không phải lúc nào cũng có quyền đọc các ID đã tải lên.
    existing = {
        "M1": "item_scrap_metal", "M2": "item_fabric", "M3": "item_bolts",
        "M4": "item_duct_tape", "M7": "item_copper_wire", "M8": "item_batteries",
        "N2": "item_cash_bundle",
    }
    materials = [f"M{number}" for number in range(1, 26)] + ["N1", "N2", "N3"]
    write_atlas(
        [(code, assets / f"{existing[code]}.png" if code in existing
          else assets / "vat-lieu-tien" / f"{code.lower()}.png") for code in materials],
        7,
        output / "DevMaterialIconData.luau",
    )
    write_atlas([("ui_room_bench", assets / "ui_room_bench.png")], 1, output / "DevRoomIconData.luau", tile=64)
    groups = ("do-tieu-hao", "giap-mu", "balo", "tui-nguc", "bo-sua", "do-nem")
    equipment = [(p.stem, p) for group in groups for p in sorted((assets / group).glob("*.png"))]
    assert len(equipment) == len(dict(equipment)) == 132
    write_atlas(equipment, 12, output / "DevEquipmentIconData.luau", tile=52)
    write_atlas(
        [(path.stem, path) for path in sorted((assets / "hop-dan").glob("ammo_*.png"))],
        6,
        output / "DevAmmoIconData.luau",
        tile=80,
    )


if __name__ == "__main__":
    main()

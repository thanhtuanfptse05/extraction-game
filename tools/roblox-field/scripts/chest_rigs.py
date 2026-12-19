"""Resolve and verify the independent T01–T06 chest rig catalog."""

import argparse
import json
from pathlib import Path
from gear import library, transfer

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "references" / "chest-rigs.json"
CODES = tuple(f"T{i:02d}" for i in range(1, 7))


def catalog():
    items = json.loads(CATALOG.read_text(encoding="utf8"))["items"]
    if [x["code"] for x in items] != list(CODES):
        raise ValueError("Expected the six standalone chest rigs T01 through T06")
    for item in items:
        folder = Path(item["folder"])
        if folder.parent != Path("chest rig") or not folder.name.startswith(
            item["code"] + "_"
        ):
            raise ValueError("Bad rig folder")
        if set(item["files"]) != {
            "chest_rig.fbx",
            "chest_rig.blend",
            "preview.png",
            "palette.png",
        }:
            raise ValueError(f"Incomplete rig: {folder}")
    return items


def run(flags):
    parser = argparse.ArgumentParser(
        prog="generate.py chest-rig",
        description="Standalone T01–T06 chest rigs. Copy reviewed assets to a new folder or verify a library.",
    )
    option = parser.add_mutually_exclusive_group()
    option.add_argument("--model", type=str.upper, choices=(*CODES, "ALL"))
    option.add_argument("--tier", type=int, choices=range(1, 7))
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--out", type=Path)
    parser.add_argument("--library", type=Path)
    parser.add_argument("--verify-only", action="store_true")
    args = parser.parse_args(flags)
    code = f"T{args.tier:02d}" if args.tier else args.model or "ALL"
    selected = [item for item in catalog() if code in ("ALL", item["code"])]
    if args.list:
        for item in selected:
            print(item["code"], item["name"], item["triangles"], "tris")
        return
    if not (args.out or args.verify_only):
        parser.error("Use --out for a copy, or --verify-only to check Model Game.")
    source = library(args.library)
    out = args.out.resolve() if args.out else source
    entries = []
    for item in selected:
        src = Path(item["folder"])
        dest = Path(src.name) if args.out else src
        entries.extend(
            (src / name, dest / name, h) for name, h in item["files"].items()
        )
    transfer(entries, source, out, args.verify_only)
    print("VERIFIED", len(selected), "rig(s),", len(entries), "files:", out)

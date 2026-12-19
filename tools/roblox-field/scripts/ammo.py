"""Build or inspect an independent batch of Field inventory props with Blender 5.3."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
from ammo_catalog import PACKS


def run(argv):
    parser = argparse.ArgumentParser(prog="generate.py ammo", description=__doc__)
    parser.add_argument("--model", default="all", help="all, 01..13, Ammo ID or exact Gun folder")
    parser.add_argument("--style", choices=["print", "symbols"], default="symbols")
    parser.add_argument("--out", type=Path, help="Parent directory of the selected packs")
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--verify-only", action="store_true")
    args = parser.parse_args(argv)
    key = args.model.lower()
    rows = [p for p in PACKS if key in ("all", str(p.n), p.code[:2], p.id.lower(), *p.guns.lower().split())]
    if not rows:
        parser.error("Unknown model. See --list")
    if args.list:
        for p in rows:
            print(p.id, "|", p.title, "|", p.guns)
        return
    if not args.out:
        parser.error("Supply --out. Use a separate folder for each style.")
    from PIL import Image
    from ammo_paint import atlas

    blender = os.environ.get("BLENDER_BIN") or shutil.which("blender")
    if not blender:
        parser.error("Set BLENDER_BIN to Blender 5.3")
    out = args.out.absolute()
    if out.is_symlink() or getattr(out, "is_junction", lambda: False)():
        raise ValueError(out)
    if not args.verify_only:
        out.mkdir(parents=True, exist_ok=True)
    for p in rows:
        dest = out / p.id
        if args.verify_only:
            for name in [p.id + ".blend", p.id + ".fbx", p.id + ".png", "palette.png"]:
                f = dest / name
                if not f.is_file() or f.stat().st_size <= 180:
                    raise ValueError(f"Missing or LFS pointer: {f}")
            with Image.open(dest / (p.id + ".png")) as preview:
                assert preview.size == (896, 896)
                preview.verify()
        elif os.path.lexists(dest):
            raise FileExistsError(f"Keep existing file. Choose a new --out: {dest}")
    script = Path(__file__).resolve().with_name("ammo_blender.py")
    with tempfile.TemporaryDirectory(dir=out if not args.verify_only else None, prefix=".ammo-") as stage:
        for p in rows:
            f = Path(stage) / p.id
            f.mkdir()
            atlas(p, args.style, f / "palette.png")
            if args.verify_only:
                with Image.open(f / "palette.png") as ref, Image.open(out / p.id / "palette.png") as test:
                    if ref.tobytes() != test.tobytes():
                        raise ValueError(f"Palette changed or wrong --style for {p.id}")
        subprocess.run(
            [
                str(blender),
                "-b",
                "--factory-startup",
                "--disable-autoexec",
                "--python-exit-code",
                "1",
                "-P",
                str(script),
                "--",
                str(out if args.verify_only else stage),
                ",".join(str(p.n) for p in rows),
                args.style,
                "check" if args.verify_only else "build",
            ],
            check=True,
        )
        if not args.verify_only:
            for p in rows:
                folder = Path(stage) / p.id
                assert {f.name for f in folder.iterdir()} == {
                    p.id + suffix for suffix in [".png", ".blend", ".fbx"]
                } | {"palette.png"}
            for p in rows:
                (Path(stage) / p.id).rename(out / p.id)

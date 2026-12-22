"""Command handler for the Field loot containers."""

import argparse
import os
import shutil
import subprocess
from pathlib import Path

from catalog import MODELS, folder
from paint import atlas
from PIL import Image


def run(args):
    parser = argparse.ArgumentParser(prog="generate.py containers")
    parser.add_argument("--model", default="all")
    parser.add_argument("--style", choices=["symbols", "print"], default="symbols")
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--out", type=Path)
    parser.add_argument("--verify-only", action="store_true")
    parser.add_argument("--draft", action="store_true", help="384 px test renders")
    opts = parser.parse_args(args)
    keys = {s.strip().lower() for s in opts.model.split(",")}
    ids = []
    for n, p in enumerate(MODELS, 1):
        aliases = {str(n), f"{n:02d}", f"l{n:02d}", p.name.lower(), folder(n).lower()}
        if "all" in keys or keys & aliases:
            ids.append(n)
            keys -= aliases
    if not ids or keys - {"all"}:
        parser.error("Unknown selection. See --list")
    if opts.list:
        for n in ids:
            print(folder(n))
        return
    blender = os.environ.get("BLENDER_BIN") or shutil.which("blender")
    if not blender or not opts.out:
        parser.error("Supply --out and install Blender 5.3 in PATH or set BLENDER_BIN")
    output = opts.out.absolute()
    px = 384 if opts.draft else 896
    for n in ids:
        dest = output / folder(n)
        if opts.verify_only:
            for name in ("container.blend", "container.fbx", "atlas.png", "preview.png"):
                f = dest / name
                if not f.is_file() or f.stat().st_size < 300:
                    raise ValueError(f"Missing asset or LFS pointer: {f}")
            for file, size in [("preview.png", px), ("atlas.png", 1024)]:
                with Image.open(dest / file) as im:
                    assert im.size == (size, size)
                    im.verify()
        elif os.path.lexists(dest):
            raise FileExistsError(f"Use a new output directory to preserve {dest}")
    if not opts.verify_only:
        for n in ids:
            dest = output / folder(n)
            dest.mkdir(parents=True)
            atlas(n, dest / "atlas.png", opts.style)
    subprocess.run(
        [
            blender,
            "-b",
            "--factory-startup",
            "--python-exit-code",
            "1",
            "-P",
            str(Path(__file__).with_name("build.py")),
            "--",
            str(output),
            opts.style,
            str(px),
            "check" if opts.verify_only else "build",
            *map(str, ids),
        ],
        check=True,
    )


if __name__ == "__main__":
    import sys

    run(sys.argv[1:])

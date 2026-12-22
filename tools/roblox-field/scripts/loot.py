"""Generate or verify collectibles from the two Field reference sheets."""

import argparse, sys, os, shutil, subprocess, tempfile, json
from pathlib import Path
from loot_catalog import ITEMS


def run(argv):
    parser = argparse.ArgumentParser(prog="generate.py loot", description=__doc__)
    parser.add_argument(
        "--model", default="all", help="all, valuables, crafting, V01..V15, M01..M18 or comma-separated IDs"
    )
    parser.add_argument("--style", choices=["symbols", "print"], default="symbols")
    parser.add_argument("--out", type=Path)
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--verify-only", action="store_true")
    parser.add_argument("--size", type=int, default=896, choices=[320, 512, 896])
    args = parser.parse_args(argv)
    chosen = []
    for s in args.model.lower().split(","):
        matches = [
            i
            for i in ITEMS
            if s.strip()
            in (
                "all",
                i.code.lower(),
                i.id.lower(),
                i.name.lower(),
                "valuables" if i.code[0] == "V" else "crafting",
            )
        ]
        if not matches:
            parser.error("Unknown model " + s)
        chosen.extend(m for m in matches if m not in chosen)
    if args.list:
        for it in chosen:
            print(it.id, "|", it.title, "|", it.features)
        return
    if not args.out:
        parser.error("Set --out to a new library or existing verification root")
    from PIL import Image
    from loot_paint import paint

    blender = os.getenv("BLENDER_BIN") or shutil.which("blender")
    if not blender:
        parser.error("Set BLENDER_BIN to Blender 5.3")
    root = args.out.absolute()
    if not args.verify_only:
        root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=None if args.verify_only else root, prefix=".field-") as tmp:
        stage = Path(tmp)
        for it in chosen:
            final = root / it.folder / it.id
            if any(
                p.is_symlink() or getattr(p, "is_junction", lambda: False)()
                for p in [root, final.parent, final]
            ):
                raise ValueError(final)
            if not args.verify_only and os.path.lexists(final):
                raise FileExistsError(final)
            folder = stage / it.folder / it.id
            folder.mkdir(parents=True)
            paint(it, folder / "palette.png", args.style)
            if args.verify_only:
                with Image.open(folder / "palette.png") as ref, Image.open(final / "palette.png") as actual:
                    if actual.tobytes() != ref.tobytes():
                        raise ValueError("Check atlas and --style for " + it.id)
        path = root if args.verify_only else stage
        report = stage / "stats.json"
        subprocess.run(
            [
                blender,
                "-b",
                "--factory-startup",
                "--disable-autoexec",
                "--python-exit-code",
                "1",
                "-P",
                str(Path(__file__).with_name("loot_blender.py")),
                "--",
                str(path),
                ",".join(i.code for i in chosen),
                args.style,
                str(0 if args.verify_only else args.size),
                str(report),
            ],
            check=True,
        )
        stats = {s["id"]: s for s in json.loads(report.read_text())}
        for it in chosen:
            folder = path / it.folder / it.id
            with Image.open(folder / (it.id + ".png")) as img:
                if img.size != (args.size, args.size):
                    raise ValueError(it.id)
                img.verify()
            data = stats[it.id]
            if not args.verify_only:
                (folder / "model.json").write_text(json.dumps(data, indent=2) + "\n", encoding="utf8")
            else:
                saved = json.loads((folder / "model.json").read_text())
                for k in ("id", "style", "meshes", "triangles", "studs", "camera"):
                    if data[k] != saved[k]:
                        raise ValueError((it.id, k))
        if not args.verify_only:
            for it in chosen:
                final = root / it.folder / it.id
                final.parent.mkdir(exist_ok=True)
                (stage / it.folder / it.id).rename(final)


if __name__ == "__main__":
    run(sys.argv[1:])

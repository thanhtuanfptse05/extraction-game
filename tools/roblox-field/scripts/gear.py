"""Resolve reviewed Field presets from the LFS library, without rebuilding an older skin."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "references" / "gear.json"
TIERS = tuple(f"C{i}" for i in range(1, 8))
KINDS = ("helmet", "armor", "armor-kit", "helmet-kit", "pack", "worn")
ARMOR_IDS = ("A02", "A05", "A07", "A10", "A13", "A18", "A21")


def catalog():
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    seen = set()
    for item in data["items"]:
        path = Path(item["folder"])
        if path.is_absolute() or path.drive or ".." in path.parts or path in seen:
            raise ValueError(f"Invalid or duplicate folder {path}")
        seen.add(path)
        for name in item["files"]:
            if Path(name).name != name or name in ("", ".", ".."):
                raise ValueError(f"Invalid file {name}")
        if item["tier"] not in TIERS or item["kind"] not in KINDS:
            raise ValueError(f"Unknown set or slot for {path}")
    for tier in TIERS:
        group = [i for i in data["items"] if i["tier"] == tier]
        counts = [sum(i["kind"] == k for i in group) for k in KINDS[:4]]
        if counts != [3, 1, 1, 1]:
            raise ValueError(f"Incomplete equipment set {tier}")
        armor = next(i for i in group if i["kind"] == "armor")
        if armor["code"] != ARMOR_IDS[TIERS.index(tier)]:
            raise ValueError(f"Wrong armor for {tier}")
        packs = {i["code"]: i for i in group if i["kind"] == "pack"}
        worn = {i["code"]: i for i in group if i["kind"] == "worn"}
        if not packs or set(worn) != {k for k in packs if int(k) >= 10}:
            raise ValueError(f"Invalid R15 pairs in {tier}")
        for code, item in worn.items():
            if item["files"]["palette.png"] != packs[code]["files"]["palette.png"]:
                raise ValueError(f"Mismatched color in R15 pair {code}")
    return data


def library(explicit):
    if explicit or os.getenv("FIELD_LIBRARY"):
        return Path(explicit or os.environ["FIELD_LIBRARY"]).resolve()
    project = ROOT.parents[1]
    if ROOT.parent.name == "tools" and (project / "assets").is_dir():
        return project / "assets" / "models" / "Model Game"
    return Path(r"D:\wd c sang d\Documents\Model Game")


def digest_of(path, raw):
    if raw.startswith(b"version https://git-lfs.github.com/spec/v1"):
        raise ValueError(f"LFS pointer at {path}. Run git lfs pull for the selected assets.")
    if path.suffix == ".json":
        raw = raw.replace(b"\r\n", b"\n")
    return hashlib.sha256(raw).hexdigest()


def matches(path, digest):
    return path.is_file() and digest_of(path, path.read_bytes()) == digest


def transfer(entries, source, out, verify):
    """Check the full batch before writing. Never replace edited files."""
    pending = []
    for original, relative, digest in entries:
        if not verify and not matches(source / original, digest):
            raise ValueError(f"Missing or changed preset: {source / original}")
        dst = out / relative
        if not dst.resolve().is_relative_to(out):
            raise ValueError(f"Path outside output folder: {dst}")
        if verify or dst.exists():
            if not matches(dst, digest):
                raise ValueError(f"Missing or edited file: {dst}")
        else:
            pending.append((source / original, dst, digest))
    for src, dst, digest in pending:
        raw = src.read_bytes()
        if digest_of(src, raw) != digest:
            raise ValueError(f"Source changed during copy: {src}")
        dst.parent.mkdir(parents=True, exist_ok=True)
        with dst.open("xb") as writer:
            writer.write(raw)
        if not matches(dst, digest):
            raise ValueError(f"Copy differs: {dst}")


def select(items, role, args, parser):
    tier = args.tier
    model = (args.model or "").lower()
    if tier and model:
        parser.error("Choose --model or --tier")
    if role == "sets":
        return [i for i in items if tier in (None, "ALL", i["tier"])]
    if role == "helmet":
        if args.replay:
            if tier or model or args.verify_only:
                parser.error("--replay accepts only --library and --out")
            recipe = json.loads(args.replay.read_text(encoding="utf-8"))
            design = recipe["design"]
            if design.get("pattern") != "solid-double-slash":
                parser.error("For an earlier recipe use --legacy")
            model = design.get("model", "").lower()
            tier = None if model else f'C{design["tier"]}'
        hats = [i for i in items if i["kind"] == "helmet"]
        if model:
            return [i for i in hats if i["code"].startswith("H") and model in ("vol2", i["code"].lower())]
        return [i for i in hats if i["code"].startswith("C") and (tier or "C1") in ("ALL", i["tier"])]
    if role == "armor":
        return [i for i in items if i["kind"] == role
                and tier in (None, "ALL", i["tier"])
                and model in ("", "all", i["code"].lower())]
    if role == "weapon":
        kits = [i for i in items if i["kind"].endswith("-kit")]
        return [i for i in kits if model in (i["code"], "repair-14", i["kind"].split("-")[0]+"-repair-7")]
    pool = [i for i in items if i["kind"] == ("worn" if args.worn else "pack")]
    if model in ("", "all", "vol1", "vol2"):
        return [i for i in pool if model in ("", "all", "vol1" if int(i["code"]) < 10 else "vol2")]
    aliases = {}
    for item in pool:
        num, name, _ = Path(item["folder"]).name.lower().split("_")
        for key in (num, str(int(num)), name):
            aliases[key] = item["code"]
    keys = model.replace(" ", "").split(",")
    if any(k not in aliases for k in keys):
        parser.error("Unknown pack or unavailable worn version")
    return [i for i in pool if i["code"] in {aliases[k] for k in keys}]


def handles(role, flags):
    """Preserve non-gear builders and explicit historical or random recipes."""
    if role == "sets":
        return True
    keys = {f.split("=", 1)[0] for f in flags if f.startswith("--")}
    if "--legacy" in keys or ("--flat" in keys and role != "armor"):
        return False
    if role == "armor":
        return True
    if role == "weapon":
        return bool(re.search(r"--model(?:=|\s+)(?:(?:helmet|armor)-repair-(?:c[1-7]|7)|repair-14)(?:$|\s)", " ".join(flags)))
    if role == "helmet":
        if "--replay" in keys:
            opts = argparse.ArgumentParser(add_help=False)
            opts.add_argument("--replay", type=Path)
            path = opts.parse_known_args(flags)[0].replay
            return json.loads(path.read_text(encoding="utf-8"))["design"].get("pattern") == "solid-double-slash"
        return "--tier" in keys or "--model" in keys or keys <= {"--library", "--out", "--verify-only", "--help"}
    return role == "backpack"


def run(role, flags):
    parser = argparse.ArgumentParser(prog=f"generate.py {role}", description="Approved Field gear. Use --legacy for the prior procedural builder.")
    parser.add_argument("--library", type=Path, help="Root of Model Game with LFS files available")
    parser.add_argument("--out", type=Path)
    parser.add_argument("--verify-only", action="store_true")
    if role in ("sets", "armor", "helmet"):
        parser.add_argument("--tier", type=str.upper, choices=(*TIERS, "ALL"))
    if role in ("helmet", "weapon", "backpack", "armor"):
        parser.add_argument("--model")
    if role == "helmet":
        parser.add_argument("--replay", type=Path)
    if role == "backpack":
        parser.add_argument("--worn", action="store_true")
        parser.add_argument("--mesh-only", action="store_true")
    if role == "sets":
        parser.add_argument("--list", action="store_true")
        parser.add_argument("--index", action="store_true", help="Create a linked catalog under Model Game/Theo-bo")
    parser.set_defaults(tier=None, model=None, mesh_only=False, index=False, list=False, replay=None)
    args = parser.parse_args(flags)
    data = catalog()
    rows = select(data["items"], role, args, parser)
    if not rows:
        parser.error("No matching approved preset")
    if args.replay:
        rec = args.replay.read_bytes().replace(b"\r\n", b"\n")
        if hashlib.sha256(rec).hexdigest() != rows[0]["files"]["recipe.json"]:
            parser.error("Edited helmet recipe. Work from the editable scene for a custom variant.")
    if args.list:
        for tier in TIERS:
            codes = [r["code"] for r in rows if r["tier"] == tier and r["kind"] == "pack"]
            if codes:
                print(tier, ARMOR_IDS[TIERS.index(tier)], "backpacks:", ", ".join(codes))
        return
    if args.index and (args.out or args.verify_only or args.tier not in (None, "ALL")):
        parser.error("--index builds the full library index, use only with --library")
    if not (args.out or args.index or (role == "sets" and args.verify_only)):
        parser.error("Supply --out to create a copy")
    src = library(args.library)
    out = args.out.resolve() if args.out else src
    grouped = bool(role == "sets" and args.out)
    entries = []
    for item in rows:
        folder = Path(item["folder"])
        dest = Path(item["tier"]) / folder if grouped else (folder if role == "sets" else Path(folder.name))
        for name, digest in item["files"].items():
            if args.mesh_only and name == "preview.png":
                continue
            entries.append((folder/name, dest/name, digest))
    transfer(entries, src, out, args.verify_only or args.index)
    if args.index or (grouped and not args.verify_only):
        from gear_index import publish
        publish(data, rows, src / "Theo-bo" if args.index else out, grouped)
    print("VERIFIED", len(rows), "models,", len(entries), "files:", out)

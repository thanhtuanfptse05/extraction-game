"""Render six reviewed chest rigs from imported FBX cache using the shared Field lighting."""

import argparse, json, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "armor" / "scripts"))
import master_review as render

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--cache", type=Path, required=True)
    ap.add_argument("--review", type=Path, required=True)
    ap.add_argument("--views", default="hero,front,rear,side,top")
    ap.add_argument("--save", action="store_true")
    args = ap.parse_args()
    render.root = args.out
    render.cache = args.cache
    render.review = args.review
    render.meta = {
        p.stem: json.loads(p.read_text()) for p in sorted(args.cache.glob("T*.json"))
    }
    if not render.meta:
        raise ValueError("No imported chest rigs found in cache")
    for code in render.meta:
        for view in args.views.split(","):
            save = view == "hero" and args.save
            render.shot(code, view, 1152 if save else 600, 2, save)
        print(code, flush=True)

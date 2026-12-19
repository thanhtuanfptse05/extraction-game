"""Shared color and insignia for authoring *new* gear. Coordinates run up from the UV origin."""
from pathlib import Path
import json
import numpy as np


def palette(tier):
    """Eight sRGB byte triples in gear.json palette_slots order."""
    path = Path(__file__).resolve().parents[1] / "references" / "gear.json"
    colors = json.loads(path.read_text(encoding="utf-8"))["palettes"][tier.upper()]
    return np.array([list(bytes.fromhex(c)) for c in colors], dtype=np.float32)


def double_slash(rgb, x, y, tier):
    """Paint one patch into an RGB float atlas in 0..255, width 1 around x=y=0.

    x and y are grids measured on the receiving surface, in units of patch width.
    x points right as seen from outside. y points up. This also works on curved UVs.
    """
    _, light, _, edge, deep, _, accent, glint = palette(tier)
    border = np.maximum(np.maximum(abs(x) - .50, abs(y) - .226), abs(x) + abs(y) - .641)
    rgb[border < 0] = .48 * light + .52 * edge
    rgb[border < -.012] = .76 * deep
    rgb[border < -.037] = .56 * deep + .44 * edge
    rgb[(border < -.024) & (border > -.039) & (y > .065)] = .66 * light + .34 * edge
    u = x - .49 * y
    wide = (abs(y) < .143) & (abs(u + .118) < .118)
    thin = (abs(y) < .143) & (abs(u - .165) < .072)
    rgb[wide] = accent
    rgb[thin] = .38 * accent + .62 * glint
    rgb[wide & (y > .105)] = .79 * accent + .21 * glint


def atlas(tier):
    """New hard-surface asset starter. Use the original atlas for an existing asset."""
    colors = palette(tier)
    rgb = np.empty((1024, 1024, 3), dtype=np.float32)
    for i, color in enumerate(colors):
        rgb[:512, 128*i:128*(i+1)] = color
    rgb[512:] = colors[0]
    y, x = np.indices((512, 1024), dtype=np.float32)
    double_slash(rgb[512:], (x + .5 - 512)/960, (y + .5 - 256)/960, tier)
    return np.rint(rgb).clip(0, 255).astype(np.uint8)

"""Khung map ở lưới 1 stud: chỗ dựng được (flat), nước, đường. Gốc lưới (1350, -950)."""
import json
import os

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
OX, OZ = 1350, -950


def poly_mask(shape, polys, x0=OX, z0=OZ, s=1.0):
    im = Image.new("L", (shape[1], shape[0]), 0)
    d = ImageDraw.Draw(im)
    for p in polys:
        d.polygon([((x - x0) * s, (z - z0) * s) for x, z in p], fill=1)
    return np.array(im, bool)


def load():
    g = np.load(os.path.join(HERE, "khung.npz"))
    frame = json.load(open(os.path.join(HERE, "khung.json"), encoding="utf-8"))
    flat, water = g["flat"].copy(), g["water"].copy()
    for c in frame["chinh"]:
        m = poly_mask(flat.shape, [c["poly"]])
        if c["kieu"] == "khep":
            flat &= ~m
        elif c["kieu"] == "mo":
            flat |= m & ~water
    lab, _ = nd.label(flat | water)
    keep = lab == lab[int(-755 - OZ), int(1560 - OX)]
    flat &= keep
    im = Image.new("L", (flat.shape[1], flat.shape[0]), 0)
    d = ImageDraw.Draw(im)
    for r in frame["duong"]:
        p = [(a - OX, b - OZ) for a, b in r["points"]]
        v = 1 if r["surface"] == "asphalt" else 2
        d.line(p, fill=v, width=int(r["width"]), joint="curve")
    road = np.array(im)
    for br in frame["cau"]:
        x, z = br["x"] - OX, br["z"] - OZ
        flat[int(z - 7):int(z + 7), int(x - br["dai"] / 2):int(x + br["dai"] / 2)] = True
    return dict(flat=flat, water=water, road=road, frame=frame)

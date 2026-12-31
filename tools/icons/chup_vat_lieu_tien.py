"""Chụp 21 icon GĐ4 chưa có ảnh, bằng khung icon B đã duyệt của dự án.

blender -b -t 4 --python-exit-code 1 --python tools/icons/chup_vat_lieu_tien.py -- [--phan 0/1]
"""

import argparse
import math
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(HERE), str(HERE / "do_suu_tam")]

import chay
import icon
from khoi import G, ball, box, cyl, ext, item, rr, torus, tube


MODEL_SOURCES = {
    "m9": "M15_Leather",
    "m13": "M02_SteelPlate",
    "m14": "M07_CircuitBoard",
    "m19": "M03_AluminumBar",
    "m22": "M13_Rubber",
    "m23": "M10_Gear",
    "m24": "M17_OilBottle",
    "m25": "M11_BallBearing",
}


@item("m5", rz=-8)
def wood():
    for x, y, z, angle in [(-0.17, 0.18, 0.17, 12), (0.18, -0.23, 0.45, -12)]:
        with G((x, y, z), (0, 0, angle)):
            box((1.6, 0.43, 0.26), (0, 0, 0), "AD6B40")
            for offset in (-0.11, 0.08):
                tube([(-0.73, offset, 0.13), (0.03, offset + 0.03, 0.13), (0.7, offset, 0.13)], 0.014, "E5AF68")
            for offset in (-0.08, 0.09):
                box((0.012, 0.28, 0.018), (0.799, 0, offset), "764629", b=0.002)


@item("m6", rz=-5)
def plastic():
    for x, y, angle, color in [(-0.34, -0.26, -12, "3CA2A8"), (0.36, 0.29, 17, "7BCBD1")]:
        ext(rr(0.9, 0.7, 0.09), 0.17, color, loc=(x, y, 0.13), rot=(0, 0, angle))
    for x, y in [(0.46, -0.46), (0.64, -0.24), (-0.57, 0.27)]:
        ball(0.15, (x, y, 0.12), "74C5C7", s=(1, 0.8, 0.6), seg=16)


@item("m10", rz=11)
def antiseptic():
    box((0.95, 0.57, 1.24), (0, 0, 0.65), "4B91A6", b=0.13, taper=(0.78, 0.8))
    cyl(0.23, 0.25, (0, 0, 1.31), "C7E1E0")
    cyl(0.235, 0.09, (0, 0, 1.26), "397888")
    box((0.74, 0.027, 0.49), (0, -0.284, 0.67), "CAE8E5", b=0.01)
    ext([(0, 0.14), (-0.09, 0), (-0.07, -0.08), (0, -0.12), (0.07, -0.08), (0.09, 0)], 0.02,
        "31788A", loc=(0, -0.31, 0.68), rot=(90, 0, 0), b=0.004)


@item("m11", rz=-8)
def powder_container():
    cyl(0.49, 0.99, (0, 0, 0.54), "484653", b=0.054)
    cyl(0.52, 0.14, (0, 0, 0.17), "6E6E81")
    cyl(0.51, 0.22, (0, 0, 1.07), "C47F4D", b=0.036)
    for z in (0.37, 0.73):
        torus(0.486, 0.025, (0, 0, z), "848297")
    ext([(0, 0.17), (-0.18, 0), (0, -0.17), (0.18, 0)], 0.025, "D59E66",
        loc=(0, -0.49, 0.55), rot=(90, 0, 0), b=0.007)


@item("m12", rz=12)
def springs():
    for x, radius, height, color in [(-0.32, 0.31, 1.24, "A7B6C4"), (0.38, 0.24, 0.86, "79899C")]:
        points = []
        for step in range(121):
            fraction = step / 120
            angle = fraction * math.tau * 4.6
            points.append((x + radius * math.cos(angle), radius * math.sin(angle), 0.1 + height * fraction))
        tube(points, 0.06, color, curve=False)


@item("m15", rz=-9)
def medical_compound():
    for x, y, height, color in [(-0.29, 0.06, 1.08, "8D8ACC"), (0.28, -0.13, 0.81, "ADA5DC")]:
        cyl(0.23, height, (x, y, height / 2), color, b=0.055)
        cyl(0.235, 0.24, (x, y, height + 0.05), "E4DEF4")
        cyl(0.237, 0.13, (x, y, height * 0.52), "CFC2EB")
        cyl(0.232, 0.072, (x, y, height * 0.35), "585181")


@item("m16", rz=-17)
def optic():
    for x, y, r in [(-0.37, 0.03, 0.49), (0.39, 0.16, 0.36)]:
        cyl(r, 0.19, (x, y, r + 0.04), "558DAD", ax="y", b=0.062)
        torus(r * 0.88, 0.073, (x, y - 0.1, r + 0.04), "344759", ax="y")
        ball(r * 0.77, (x, y - 0.11, r + 0.04), "78C6D9", s=(1, 0.17, 1))
        torus(r * 0.48, 0.023, (x, y - 0.237, r + 0.04), "A2E0E5", ax="y", arc=110)


@item("m17", rz=9)
def ballistic_fiber():
    for layer, color in enumerate(("BA8647", "D5A052", "E7B85F")):
        box((1.51, 0.93, 0.15), (0.05 * layer, -0.04 * layer, 0.12 + layer * 0.17), color, b=0.065)
    for index in range(5):
        x = -0.51 + 0.24 * index
        box((0.11, 0.83, 0.025), (x, -0.07, 0.542), "F1CC80", b=0.006, rot=(0, 0, 10))
    box((0.19, 0.98, 0.57), (0.27, -0.05, 0.28), "746356", b=0.024)


@item("m18", rz=-10)
def ceramic():
    outline = [(-0.68, -0.63), (0.68, -0.63), (0.75, 0.27), (0.47, 0.69), (-0.47, 0.69), (-0.75, 0.27)]
    ext(outline, 0.26, "BBB5A2", loc=(0, 0.04, 0.73), rot=(78, 0, 0), b=0.08)
    ext(outline, 0.09, "E4DFCD", loc=(0, -0.12, 0.73), rot=(78, 0, 0), b=0.034, s=0.86)
    for x in (-0.27, 0.27):
        tube([(x, -0.021, 1.25), (x, -0.18, 0.49), (x, -0.23, 0.25)], 0.017, "A6A191")


@item("m20", rz=10)
def carbon_fiber():
    cyl(0.43, 1.36, (0, 0, 0.48), "3E4C5C", ax="x", b=0.05)
    for x in (-0.71, 0.71):
        torus(0.34, 0.08, (x, 0, 0.48), "657487", ax="x")
        cyl(0.21, 0.06, (x, 0, 0.48), "232B38", ax="x")
    for index in range(6):
        x = -0.54 + 0.18 * index
        tube([(x, -0.39, 0.65), (x + 0.07, -0.25, 0.83), (x + 0.11, 0.04, 0.91)], 0.025,
             "68798D" if index % 2 == 0 else "526073")
    box((1.06, 0.92, 0.11), (0.12, -0.48, 0.1), "465769", b=0.034, rot=(0, 0, -7))


@item("m21", rz=9)
def special_alloy():
    for x, y, z, angle in [(-0.14, 0.18, 0.18, 13), (0.11, -0.1, 0.48, -7)]:
        with G((x, y, z), (0, 0, angle)):
            box((1.45, 0.65, 0.31), (0, 0, 0), "68889C", b=0.09, taper=(0.86, 0.8))
            for end in (-0.46, 0.46):
                box((0.16, 0.52, 0.04), (end, 0, 0.15), "B4C4CE", b=0.012)
            box((0.43, 0.27, 0.04), (0, 0, 0.151), "77BFC1", b=0.015)


@item("n1", rz=10)
def loose_cash():
    for x, y, z, rotation, color in [(-0.14, 0.17, 0.07, 18, "7DA77A"), (0.06, 0.03, 0.13, -12, "96BE86"),
                                      (-0.05, -0.16, 0.2, 7, "ADCC98")]:
        with G((x, y, z), (0, 0, rotation)):
            box((1.44, 0.69, 0.052), (0, 0, 0), color, b=0.015)
            box((1.27, 0.55, 0.027), (0, 0, 0.03), "709F74", b=0.012)
            cyl(0.19, 0.025, (0, 0, 0.049), color)
            for side in (-1, 1):
                box((0.14, 0.34, 0.022), (side * 0.48, 0, 0.051), color, b=0.009)
    for x, y, z in [(0.51, -0.51, 0.075), (0.68, -0.4, 0.11), (0.37, -0.65, 0.06)]:
        cyl(0.13, 0.079, (x, y, z), "CA9D57", b=0.017)
        torus(0.097, 0.015, (x, y, z + 0.04), "E0BB7C")


@item("n3", rz=-10)
def sealed_cash_bag():
    box((1.32, 0.83, 1.38), (0, 0, 0.74), "8A9670", b=0.2, taper=(0.86, 0.66))
    box((1.04, 0.13, 0.21), (0, 0, 1.4), "B1B48C", b=0.05)
    tube([(-0.5, -0.53, 0.44), (0, -0.55, 0.37), (0.5, -0.53, 0.44)], 0.028, "667453")
    with G((0.18, -0.5, 1.12), (0, -13, 0)):
        box((0.19, 0.1, 0.43), (0, 0, 0), "D3AB65", b=0.025)
        cyl(0.065, 0.025, (0, -0.062, 0.08), "856842", ax="y")
    box((0.57, 0.054, 0.32), (-0.08, -0.405, 0.67), "D1D2AB", b=0.025)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--phan", default="0/1")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    part, total = map(int, args.phan.split("/"))
    if not 0 <= part < total:
        parser.error("--phan phải có dạng i/n và 0 ≤ i < n")
    output = ROOT / "assets/export/icons/vat-lieu-tien"
    models = ROOT / "assets/models/Model Game/Crafting Materials"
    created = ("m5", "m6", "m10", "m11", "m12", "m15", "m16", "m17", "m18", "m20", "m21", "n1", "n3")
    output.mkdir(parents=True, exist_ok=True)
    if part == 0:
        cash = ROOT / "assets/models/Model Game/Valuables/V15_CashBundle/V15_CashBundle.blend"
        icon.main([str(output), f"n2={cash}"])
    for code in (*MODEL_SOURCES, *created)[part::total]:
        if code in MODEL_SOURCES:
            model = MODEL_SOURCES[code]
            args = [str(output), f"{code}={models / model / (model + '.blend')}"]
            if code in {"m13", "m14", "m23", "m25"}:
                args.extend(("--nghieng", "32"))
            icon.main(args)
        else:
            chay.chup(code, str(output))
            print("xong", code, flush=True)


if __name__ == "__main__":
    main()

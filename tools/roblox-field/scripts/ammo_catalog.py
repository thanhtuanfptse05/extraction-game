"""Field props. Pixel measurements are from the supplied inventory artwork, not engineering dimensions."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Pack:
    code: str
    title: str
    guns: str
    face: str
    sub: str
    count: int
    kind: str
    silhouette: tuple  # apparent height, body diameter, shoulder and cap fractions
    carton: tuple  # front width, depth, height, left and bottom in the reference view
    loose: tuple  # start in screen space, depth on floor, horizontal direction, count
    width: float  # illustrative Field carton width in studs

    @property
    def id(self):
        return "Ammo" + self.code

    @property
    def n(self):
        return int(self.code[:2])


PACKS = [
    Pack(
        "01_556x45",
        "5.56×45 mm",
        "M4A1 AUG SCARL Mini14 M249",
        "5.56×45mm",
        "NATO",
        30,
        "point",
        (134, 24, 0.575, 0.735),
        (94, 39, 64, 33, 39),
        (5, 67, 0.756, 1),
        0.45,
    ),
    Pack(
        "02_9x19",
        "9×19 mm",
        "Glock17 BerettaM9 MP5 Uzi",
        "9×19mm",
        "PARABELLUM",
        50,
        "dome",
        (94, 31, 0, 0.674),
        (97, 40, 62, 32, 38),
        (24, 51, 0.674, 1),
        0.38,
    ),
    Pack(
        "03_12Gauge",
        "12 Gauge",
        "SingleBarrel DoubleBarrel Remington870 SPAS12",
        "12 GAUGE",
        "SHOTSHELLS",
        25,
        "shell",
        (112, 37, 0, 0.235),
        (84, 57, 81, 37, 33),
        (37, -26, 0.591, 1),
        0.51,
    ),
    Pack(
        "04_762x39",
        "7.62×39 mm",
        "AK47 SKS RPK",
        "7.62×39mm",
        "",
        20,
        "point",
        (130, 25, 0.575, 0.69),
        (94, 39, 64, 36, 40),
        (10, 62, 0.74, 2),
        0.46,
    ),
    Pack(
        "05_45ACP",
        ".45 ACP",
        "M1911 Vector",
        ".45 ACP",
        "AUTO",
        50,
        "dome",
        (95, 32, 0, 0.685),
        (97, 40, 63, 32, 38),
        (24, 50, 0.661, 1),
        0.415,
    ),
    Pack(
        "06_762x54R",
        "7.62×54R",
        "MosinNagant SVD",
        "7.62×54R",
        "",
        20,
        "point",
        (142, 24, 0.565, 0.694),
        (94, 39, 74, 40, 36),
        (1, 57, 0.59, 3),
        0.49,
    ),
    Pack(
        "07_57x28",
        "5.7×28 mm",
        "P90",
        "5.7×28mm",
        "FN",
        50,
        "point",
        (118, 24, 0.54, 0.694),
        (100, 39, 63, 30, 38),
        (8, 58, 0.73, 1),
        0.39,
    ),
    Pack(
        "08_762x51",
        "7.62×51 mm",
        "MK14EBR",
        "7.62×51mm",
        "NATO",
        20,
        "point",
        (145, 26, 0.52, 0.684),
        (94, 39, 65, 39, 38),
        (9, 67, 0.739, 1),
        0.47,
    ),
    Pack(
        "09_792x57",
        "7.92×57 mm",
        "Kar98k",
        "7.92×57mm",
        "MAUSER",
        20,
        "point",
        (149, 26, 0.542, 0.697),
        (103, 42, 72, 40, 38),
        (9, 67, 0.753, 1),
        0.49,
    ),
    Pack(
        "10_357Magnum",
        ".357 Magnum",
        "ColtPython",
        ".357 MAGNUM",
        "",
        30,
        "flat",
        (108, 28, 0, 0.756),
        (103, 44, 62, 40, 37),
        (22, 56, 0.709, 1),
        0.395,
    ),
    Pack(
        "11_50AE",
        ".50 AE",
        "DesertEagle",
        ".50",
        "ACTION EXPRESS",
        20,
        "wide",
        (104, 32, 0, 0.718),
        (102, 42, 65, 36, 38),
        (25, 58, 0.666, 1),
        0.42,
    ),
    Pack(
        "12_338Lapua",
        ".338 Lapua Magnum",
        "AWM",
        ".338 LAPUA",
        "MAGNUM",
        20,
        "point",
        (155, 27, 0.54, 0.704),
        (100, 52, 71, 38, 40),
        (12, 76, 0.72, 1),
        0.55,
    ),
    Pack(
        "13_50BMG",
        ".50 BMG",
        "BarrettM82",
        ".50 BMG",
        "12.7×99mm",
        0,
        "point",
        (165, 30, 0.537, 0.704),
        (110, 64, 77, 34, 44),
        (10, 89, 0.74, 1),
        0.69,
    ),
]
GUNS = {gun: p for p in PACKS for gun in p.guns.split()}
assert len(GUNS) == sum(len(p.guns.split()) for p in PACKS) == 27
assert [p.n for p in PACKS] == list(range(1, 14))

# Upper-left pixel rectangles in a 1024² atlas. Colour swatches use the last 224 rows.
TILES = dict(
    front=(8, 8, 608, 412), side=(630, 8, 1016, 412), top=(8, 428, 608, 786), back=(630, 428, 1016, 786)
)
COLORS = {
    "brass": "#d5b572",
    "polish": "#f3d392",
    "shade": "#8c652d",
    "olive": "#a88a49",
    "copper": "#d48d65",
    "rim": "#f4b68b",
    "oxide": "#834733",
    "nickel": "#beb6a7",
    "lead": "#504946",
    "gap": "#493423",
    "red": "#c12c26",
    "red2": "#a42420",
    "ruby": "#e44c3c",
    "rubyshade": "#721d1a",
    "kraft": "#cfad80",
    "edge": "#e1c79e",
    "cut": "#947451",
    "fold": "#b1906c",
    "green": "#535541",
    "lid": "#63664f",
    "steel": "#383a2c",
    "chip": "#9b9974",
    "black": "#27291f",
    "cream": "#e3d6c0",
    "light": "#f2e4c9",
    "seal": "#b14b36",
    "thin": "#76322a",
    "shelltop": "#e45543",
    "case": "#ba9355",
    "pale": "#d5c4a6",
}
for i, key in enumerate(COLORS):
    x, y = 64 * (i % 15) + 16, 800 + (i // 15) * 96
    TILES[key] = (x + 6, y + 6, x + 54, y + 86)

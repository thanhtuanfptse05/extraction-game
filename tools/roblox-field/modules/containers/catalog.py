"""Sheet order. Dimensions in drafting units. Width in studs sets the final scale."""

from typing import NamedTuple


class Design(NamedTuple):
    name: str
    w: float
    d: float
    h: float
    width: float
    az: float
    el: float
    rgb: str
    trim: str
    edge: str


MODELS = [
    Design("Wooden Crate", 150, 104, 91, 3.4, 37, 20, "896346", "AD8259", "725037"),
    Design("Supply Crate", 166, 106, 88, 3.1, 37, 19, "C3A77D", "D1B98F", "9E825D"),
    Design("Military Crate", 166, 104, 92, 3.5, 36, 19, "515F46", "657256", "39432F"),
    Design("Weapon Case", 219, 83, 57, 4.6, 36, 18, "424347", "545559", "303136"),
    Design("Ammo Box", 130, 68, 87, 1.65, 35, 20, "5D6144", "6E754F", "40442D"),
    Design("Medical Container", 153, 100, 85, 2.55, 37, 20, "E3DDCF", "DED6C5", "BAAD99"),
    Design("Equipment Case", 166, 110, 93, 3.05, 37, 20, "484B50", "56585B", "2B2C30"),
    Design("Toolbox", 139, 78, 81, 2.45, 35, 20, "963E37", "AB4C43", "6E302A"),
    Design("Food Container", 124, 86, 92, 2.25, 36, 20, "597D9E", "E2DBCA", "355572"),
    Design("Travel Suitcase", 90, 45, 116, 1.8, 33, 17, "415069", "4C5D78", "263144"),
    Design("Duffel Bag", 173, 88, 85, 3.1, 36, 20, "A68F6B", "786446", "635039"),
    Design("Metal Locker", 64, 53, 141, 2.05, 31, 13, "77837B", "8C9689", "505A54"),
    Design("Safe", 110, 90, 112, 2.1, 36, 19, "53575D", "62666C", "34363C"),
    Design("Document Case", 151, 38, 107, 2.18, 35, 19, "603F2F", "74513D", "482D22"),
    Design("Dropped Cache", 154, 94, 89, 2.85, 36, 20, "555445", "756E55", "39372C"),
]


def folder(n):
    return f"L{n:02d}_" + MODELS[n - 1].name.replace(" ", "_")


# Shared subdivisions of the UV atlas, in pixels from the upper left.
TILES = {
    "base": (0, 0, 512),
    "trim": (512, 0, 256),
    "edge": (768, 0, 256),
    "dark": (512, 256, 256),
    "iron": (768, 256, 256),
    "silver": (0, 512, 256),
    "black": (256, 512, 256),
    "accent": (512, 512, 256),
    "brass": (768, 512, 256),
    "mark": (0, 768, 256),
    "inset": (256, 768, 256),
    "light": (512, 768, 256),
    "seam": (768, 768, 256),
}

"""One sRGB cloth atlas per pack. No external libraries beyond Blender's NumPy."""

import bpy
import numpy as np

# Shell, webbing, trim, clasp, panel, accent
PALETTES = {
    1: ("606346", "505539", "333925", "313429", "747451", "426383"),
    2: ("5e6048", "897450", "49442e", "514731", "747059", "a28c6a"),
    3: ("b8a482", "b79c75", "785f45", "88704f", "a38960", "dcc49e"),
    4: ("786f52", "92795a", "51442f", "665944", "716344", "b8a27e"),
    5: ("9c8f6a", "917b57", "58432d", "5a4c34", "887657", "ccb78e"),
    7: ("9e805e", "595739", "52442c", "534a32", "786542", "95764f"),
    8: ("6b7243", "514e34", "342f20", "3c3b26", "635b3f", "9d8753"),
    9: ("62683f", "46482e", "30331e", "33342b", "505537", "777951"),
}


PALETTES.update(
    {
        i: tuple(row.split())
        for i, row in enumerate(
            [
                "6e6e6c 575855 363634 2b2926 474844 908e87",
                "6d7055 65684e 41432f 333429 55583c 938d63",
                "4e4d4b 45433e 2d2925 39332d 302f2e b88b50",
                "757779 585c5f 2f3135 343639 45474a 888d91",
                "434752 393d47 1e2027 24242a 25272c 998864",
                "907756 866e4f 523b2b 443328 78593c bc9863",
                "464640 393833 232220 855032 262526 b46a41",
                "595738 555237 36301f 464332 414026 73714a",
                "817d74 70685f 474139 6a4734 645f56 b47851",
                "69563d 5b4a34 34291d 382c21 53412b 927552",
                "404040 353532 20201e 825635 555555 a5a4a0",
                "99845f 7e6949 564732 5e4d37 75613c 977c52",
                "605f48 575334 353421 383329 535139 696b68",
                "454832 363723 1e2019 2d2c21 24251d 666442",
                "403b39 373434 1e1e1d 413731 242324 753f37",
            ],
            10,
        )
    }
)
CAMO = {
    13: (17, 1.22, 7, "74777a 55585a 8c9092 484a4d a9abaa 383a3c"),
    16: (39, 1.62, 1, "40403e 282829 59564e 343434 81755d 221f1c"),
    17: (52, 1.62, 1, "686c50 39412b 706041 4d4a2e ab9264 30291e"),
    19: (29, 1.57, 1, "67583f 403b33 71604d 584a40 9a886b 302c23"),
    21: (27, 1.54, 2, "928164 79674b a7987e 837456 bfae92 624f3a"),
    23: (32, 1.66, 2, "434530 2e3122 58583c 25261d 727052 1f201b"),
}


def rgb(v):
    return np.array(list(bytes.fromhex(v)), np.float32)


def create(n, folder, seed):
    rng = np.random.default_rng(seed)
    shell, web, trim, clip, panel, accent = map(rgb, PALETTES[n])
    h, w = 768, 1024
    yy, xx = np.indices((h, w), dtype=np.float32)

    def noise(b, c=1):
        grid = rng.normal(0, 1, (int(yy.max() / b) + 3, int(w / b) + 3)).astype("f")
        x = (xx // c * c) / b
        y = (yy // c * c) / b
        i = x.astype("i")
        j = y.astype("i")
        u = x - i
        v = y - j
        return (grid[j, i] * (1 - u) + grid[j, i + 1] * u) * (1 - v) + (
            grid[j + 1, i] * (1 - u) + grid[j + 1, i + 1] * u
        ) * v

    atlas = np.empty((1024, 1024, 4), "f")
    fabric = atlas[256:, :, :3]
    fabric[:] = shell
    if n in (5, 8, 9) or n in CAMO:
        shades = {
            5: "aca17c 8c805c 705d40 726c4f cec49f 4d4636",
            8: "687447 404b31 8b704c 544637 a69160 302e24",
            9: "5d653d 747944 49512d 3d4628 898654 31351d",
        }
        if n == 5:
            yy *= 2.14
        if n == 8:
            yy *= 1.18
        if n in CAMO:
            m, sy, c, shades[n] = CAMO[n]
            yy *= sy
        else:
            m = {5: 29, 8: 73, 9: 12}[n]
            c = 3 if n == 9 else 1

        def field():
            return (
                noise(m, c)
                + 0.56 * noise(m * 0.47, c)
                + 0.25 * noise(m * 0.22, c)
                + 0.10 * noise(m * 0.09, c)
            )

        a, b, d, e = field(), field(), field(), field()
        masks = [a > -12, a > 0.24, b > 0.43, (a < -0.18) & (b < -0.31), d > 1.02, e > 1.34]
        if n == 5:
            masks[4] |= noise(12) > 1.33
        for mask, col in zip(masks, shades[n].split()):
            fabric[mask] = rgb(col)
    if n >= 10:
        # Uneven tension in woven cloth, kept off the hardware strips.
        yy, xx = np.indices((h, w), dtype=np.float32)
        phase = xx * 0.044 + yy * 0.117 + noise(62) * 1.65 + noise(17) * 0.23
        folds = np.maximum(0, np.cos(phase)) ** 4 * np.maximum(0, noise(63))
        fabric *= (1 - 0.23 * folds + 0.062 * noise(24))[:, :, None]
    scale = 1
    fabric += (
        scale
        * (
            noise(70) * 4.0
            + noise(12) * 2.7
            + noise(2) * 3.5
            + rng.normal(size=(h, w)) * 3.2
            + np.sin(xx * 2.1 + yy * 1.1) * 2.6
            + np.cos(yy * 2.8 - xx * 0.25) * 2.4
        )[:, :, None]
    )
    # Strips run horizontally. The mesh sweeps use the whole strip width in V.
    colors = [
        web,
        trim,
        clip,
        panel,
        accent,
        web * 0.72,
        rgb("24241f"),
        shell * 0.89,
        web * 1.12,
        clip * 1.38,
        trim * 0.57,
        shell * 1.11,
        rgb("99a6a0"),
        rgb("3e4750"),
        web,
        web,
    ]
    if n >= 10:
        colors[14] = trim * 1.04
        colors[15] = web * 1.15
        colors[12] = rgb("8e8c87" if n == 20 else "84817d")
        colors[13] = rgb("646365" if n == 20 else "504d4b")
    y, x = np.indices((16, 1024))
    for i, col in enumerate(colors):
        band = atlas[i * 16 : i * 16 + 16, :, :3]
        band[:] = col
        band += rng.normal(size=(16, 1024, 1)) * (2 if i in (2, 9, 12, 13) else 4)
        if i in (0, 3, 5, 7, 8, 11, 15):
            band += (np.cos(x * 2.1) * 4 + np.cos(y * 2.6) * 2)[:, :, None]
            band[(y == 2) | (y == 13)] *= 0.76
            band[((y == 3) | (y == 12)) & (x % 7 < 5)] *= 1.19
            band[(y == 1) | (y == 14)] *= 1.12
        if i == 15:
            band[x % 44 < 3] *= 0.68
            band[x % 44 == 4] *= 1.17
        if n == 17 and i == 3:
            band[:] = rgb("746d4b")
            band[((x + y) % 5 < 2) | ((x - y) % 5 < 2)] *= 0.52
        if i == 14:
            band[y == 8] = trim * 0.55
            band[(y > 4) & (y < 11) & ((x + (y > 8) * 2) % 5 < 3)] = (
                clip * 1.42 if n < 10 else trim * 1.86
            )
            band[(y == 4) | (y == 11)] = trim * 0.77
    atlas[:, :, :3] = np.clip(atlas[:, :, :3] / 255, 0, 1)
    atlas[:, :, 3] = 1
    im = bpy.data.images.new("palette.png", width=1024, height=1024, alpha=False)
    im.pixels.foreach_set(atlas.ravel())
    im.filepath_raw = str(folder / "palette.png")
    im.file_format = "PNG"
    im.save()
    im.pack()
    im.filepath = "//palette.png"
    mat = bpy.data.materials.new("Field • Ripstop")
    mat.use_nodes = True
    nt = mat.node_tree
    bs = nt.nodes.get("Principled BSDF")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = im
    tex.location = (-390, 260)
    nt.links.new(tex.outputs[0], bs.inputs["Base Color"])
    bs.inputs["Roughness"].default_value = 0.82
    bs.inputs["Specular IOR Level"].default_value = 0.22
    return mat

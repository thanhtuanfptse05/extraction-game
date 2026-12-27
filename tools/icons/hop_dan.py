"""Vẽ sáu hộp đạn với bóng chiếu của model súng trong game.
blender -b --python-exit-code 1 --python tools/icons/hop_dan.py
"""
import json
import os
import random
from pathlib import Path

import bpy
from mathutils import Matrix, Vector
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
EXPORT = ROOT / "assets/export"
SOURCE = ROOT / "tools/models/sung/roblox"
OUTPUT = EXPORT / "icons/hop-dan"
SPECS = (
    ("pistol", "desert_eagle", "Desert Eagle", "#C9B488"),
    ("smg", "mp5", "MP5", "#8DAEC7"),
    ("rifle", "ak_47", "AK-47", "#9DA77C"),
    ("shotgun", "hai_nong", "Săn hai nòng", "#CD8778"),
    ("sniper", "awm", "AWM", "#87A69E"),
    ("mg", "m134", "M134", "#DDB45F"),
)


def load_layer(name):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(EXPORT / "sung" / f"{name}.glb"))
    return {obj.name.split(".")[0]: obj for obj in bpy.data.objects if obj not in before and obj.type == "MESH"}


def silhouette(gun):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    data = json.loads((SOURCE / f"{gun}.json").read_text(encoding="utf8"))
    meshes = load_layer(gun)
    choices = {slot: item["macDinh"] for slot, item in data["cho"].items()}
    if gun == "awm":
        choices["kinh"] = "ong_dai"
    active = {key: key for key in data["than"]}
    for key, rule in data["hien"].items():
        active_now = all((choices.get(slot) or "") in values for slot, values in rule["theo"].items())
        if active_now:
            active[key] = key
    common = {}
    for slot, choice in choices.items():
        if choice is not None:
            key = f"{slot}_{choice}"
            shared = data["cho"][slot].get("chung", {}).get(choice)
            if shared:
                common[shared] = key
            else:
                active[key] = key
    if common:
        meshes.update(load_layer("chung"))
        active.update(common)
    polygons = []
    for key, placement in active.items():
        obj = meshes.get(key)
        if obj is None:
            continue
        raw = data["dat"].get(placement)
        transform = Matrix.Identity(4)
        if raw:
            transform = Matrix([raw[3:6], raw[6:9], raw[9:12]]).to_4x4()
            transform.translation = Vector(raw[:3])
        vertices = []
        for vertex in obj.data.vertices:
            x, y, z = obj.matrix_world @ vertex.co
            vertices.append(transform @ Vector((x, z, -y)))
        polygons.extend([(-vertices[i].z, -vertices[i].y) for i in face.vertices] for face in obj.data.polygons)
    points = [p for polygon in polygons for p in polygon]
    left, top = map(min, zip(*points))
    right, bottom = map(max, zip(*points))
    scale = min(238 / (right - left), 104 / (bottom - top))
    mask = Image.new("L", (264, 120))
    draw = ImageDraw.Draw(mask)
    for polygon in polygons:
        draw.polygon([(132 + (x - (left + right) / 2) * scale, 60 + (y - (top + bottom) / 2) * scale)
                      for x, y in polygon], fill=255)
    return mask.filter(ImageFilter.MaxFilter(3))


def print_face(target, face, corners):
    """Chiếu tấm in chữ nhật lên một mặt hộp nghiêng."""
    a, b, d = corners
    w, h = face.size
    affine = Matrix((((b[0] - a[0]) / w, (d[0] - a[0]) / h, a[0]),
                     ((b[1] - a[1]) / w, (d[1] - a[1]) / h, a[1]), (0, 0, 1))).inverted()
    target.alpha_composite(face.transform(target.size, Image.Transform.AFFINE,
                                        tuple(affine[0]) + tuple(affine[1]), Image.Resampling.BICUBIC))


def box_art(mask, color, family):
    from PIL.ImageColor import getrgb

    rgb = getrgb(color)
    ink = tuple(round(channel * .36) for channel in rgb)
    paper = lambda factor: tuple(round(min(255, channel * factor)) for channel in rgb)
    a, b, c, d = (155, 105), (475, 219), (370, 348), (50, 234)
    drop = 61
    down = lambda point: (point[0], point[1] + drop)
    image = Image.new("RGBA", (512, 512))
    draw = ImageDraw.Draw(image)
    draw.polygon((d, c, down(c), down(d)), fill=paper(.69), outline=ink, width=5)
    draw.polygon((b, c, down(c), down(b)), fill=paper(.48), outline=ink, width=5)
    draw.polygon((a, b, c, d), fill=paper(1.05), outline=ink, width=5)

    top = Image.new("RGBA", (360, 190))
    face = ImageDraw.Draw(top)
    face.rectangle((6, 6, 354, 184), fill=paper(1.06), outline=paper(.56), width=2)
    face.rectangle((8, 8, 84, 182), fill=paper(.63))
    face.rectangle((17, 17, 75, 173), outline=paper(1.25), width=3)
    # Dấu nhận diện riêng của game: ba nét xiên và vòng tròn, không có chữ.
    for y in (55, 72, 89):
        face.polygon(((27, y + 12), (59, y), (66, y + 6), (34, y + 18)), fill=paper(1.31))
    face.ellipse((36, 119, 57, 140), outline=paper(1.31), width=3)
    face.line((94, 119, 344, 119), fill=paper(.61), width=2)
    face.rounded_rectangle((250, 126, 345, 175), radius=3, fill=paper(.60))
    count = {"pistol": 4, "smg": 5, "rifle": 6, "shotgun": 4, "sniper": 3, "mg": 7}[family]
    step = 78 / count
    for index in range(count):
        x = 259 + index * step
        face.polygon(((x, 163), (x, 146), (x + 3, 138), (x + 6, 146), (x + 6, 163)), fill=paper(1.24))
    face.rectangle((97, 132, 235, 138), fill=paper(.59))
    face.rectangle((97, 145, 199, 149), fill=paper(.70))
    for index, width in enumerate((21, 13, 18, 9, 24)):
        x = 97 + 26 * index
        face.rectangle((x, 157, x + width, 162), fill=paper(.68))
    gun = mask.resize((248, 112), Image.Resampling.LANCZOS)
    top.paste(paper(.42), (94, 7, 342, 119), gun)
    print_face(image, top, (a, b, d))

    front = Image.new("RGBA", (360, 62))
    face = ImageDraw.Draw(front)
    face.rectangle((88, 7, 352, 55), fill=paper(.80), outline=paper(.55))
    face.rectangle((90, 9, 350, 21), fill=paper(.48))
    for index in range(15):
        x = 98 + 7 * index
        face.rectangle((x, 12, x + (index % 4 + 1), 17), fill=paper(1.09))
    for index in range(30):
        x = 202 + 4 * index
        face.rectangle((x, 28, x + (index % 3), 48), fill=paper(.48))
    face.line((98, 31, 184, 31), fill=paper(.58), width=3)
    face.line((98, 40, 161, 40), fill=paper(.58), width=2)
    print_face(image, front, (d, c, down(d)))

    side = Image.new("RGBA", (130, 62))
    face = ImageDraw.Draw(side)
    face.rectangle((13, 9, 113, 53), outline=paper(.71), width=2)
    for y in (18, 25, 35, 41):
        face.line((24, y, 99 if y != 41 else 72, y), fill=paper(.68), width=2)
    print_face(image, side, (c, b, down(c)))

    rng = random.Random(20261227)
    pixels = image.load()
    for y in range(105, 410):
        for x in range(50, 476):
            r, g, b, alpha = pixels[x, y]
            if alpha:
                grain = rng.choice((-4, -2, 0, 0, 0, 1, 3))
                pixels[x, y] = tuple(max(0, min(255, channel + grain)) for channel in (r, g, b)) + (alpha,)
    return image


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    board = Image.new("RGB", (1080, 790), "#EAEFF6")
    draw = ImageDraw.Draw(board)
    font = lambda px: ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", px)
    draw.text((48, 22), "Hộp đạn GĐ4", font=font(34), fill="#26293D")
    draw.text((48, 68), "Nền trắng · Màu hộp theo loại · Vạch đáy theo cấp", font=font(19), fill="#4A5060")
    tiers = ("#FFFFFF", "#5BBF62", "#4C9BF0", "#A66BF0", "#F5C518", "#FF3B3B")
    for index, (family, gun, name, color) in enumerate(SPECS):
        icon = box_art(silhouette(gun), color, family)
        icon.save(OUTPUT / f"ammo_{family}.png")
        x, y = 48 + index % 3 * 339, 114 + index // 3 * 246
        draw.rounded_rectangle((x, y, x + 299, y + 212), radius=17, fill="white", outline="#4A5060", width=3)
        board.paste(icon.resize((233, 233), Image.Resampling.LANCZOS), (x + 33, y - 26),
                    icon.resize((233, 233), Image.Resampling.LANCZOS))
        draw.text((x + 149, y + 180), name, font=font(20), fill="#26293D", anchor="mm")
        draw.rounded_rectangle((x + 9, y + 202, x + 290, y + 207), radius=3, fill=tiers[index])
        print(f"Đã xuất {family}", flush=True)
    for index, color in enumerate((*tiers, "#FF3B3B")):
        x, y = 53 + index * 144, 640
        draw.rounded_rectangle((x, y, x + 119, y + 98), radius=10, fill="white", outline="#4A5060", width=2)
        draw.text((x + 59, y + 44), f"Cấp {index + 1}", font=font(18), fill="#26293D", anchor="mm")
        if index < 6:
            draw.rounded_rectangle((x + 5, y + 89, x + 114, y + 94), radius=2, fill=color)
        else:
            for i, shade in enumerate(("#FF3B3B", "#FF8A2A", "#F5C518", "#5BBF62", "#4C9BF0", "#A66BF0")):
                draw.rectangle((x + 6 + i * 18, y + 89, x + 23 + i * 18, y + 94), fill=shade)
    preview = os.environ.get("GD4_AMMO_PREVIEW")
    if preview:
        board.save(preview)


if __name__ == "__main__":
    main()

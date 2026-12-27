"""Vẽ sáu hộp đạn với bóng chiếu của model súng trong game.
blender -b --python-exit-code 1 --python tools/icons/hop_dan.py
"""
import json
import os
from pathlib import Path

import bpy
from mathutils import Matrix, Vector
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
EXPORT = ROOT / "assets/export"
SOURCE = ROOT / "tools/models/sung/roblox"
OUTPUT = EXPORT / "icons/hop-dan"
SPECS = (
    ("pistol", "desert_eagle", "Desert Eagle", "#D6AB67"),
    ("rifle", "ak_47", "AK-47", "#528EA8"),
    ("smg", "mp5", "MP5", "#80A45E"),
    ("shotgun", "hai_nong", "Săn hai nòng", "#CB6755"),
    ("sniper", "awm", "AWM", "#8B78AC"),
    ("mg", "m134", "M134", "#7397A0"),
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


def box_art(mask, color):
    from PIL.ImageColor import getrgb

    rgb = getrgb(color)
    ink = "#26293D"
    a, b, c, d = (162, 105), (466, 189), (352, 329), (48, 245)
    drop = 65
    down = lambda point: (point[0], point[1] + drop)
    image = Image.new("RGBA", (512, 512))
    draw = ImageDraw.Draw(image)
    shade = lambda factor: tuple(round(channel * factor) for channel in rgb)
    draw.polygon((d, c, down(c), down(d)), fill=shade(.72), outline=ink, width=9)
    draw.polygon((b, c, down(c), down(b)), fill=shade(.50), outline=ink, width=9)
    draw.polygon((a, b, c, d), fill=rgb, outline=ink, width=9)

    label = Image.new("RGBA", (320, 165))
    print_draw = ImageDraw.Draw(label)
    print_draw.rounded_rectangle((20, 16, 300, 147), radius=11, fill=ink)
    print_draw.rounded_rectangle((25, 21, 295, 142), radius=8, outline=shade(.76), width=3)
    label.paste((247, 238, 213, 255), (28, 22, 292, 142), mask)
    affine = Matrix(((304 / 320, -114 / 165, 162), (84 / 320, 140 / 165, 105), (0, 0, 1))).inverted()
    image.alpha_composite(label.transform(image.size, Image.Transform.AFFINE, tuple(affine[0]) + tuple(affine[1]),
                                        resample=Image.Resampling.BICUBIC))
    for index in range(1, 4):
        x, y = 73 + 13 * index, 266 + round(13 * index * 84 / 304)
        draw.line((x, y, x, y + 26), fill=shade(.43), width=6)
    draw.line((57, 253, 346, 333), fill=shade(.94), width=4)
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
        icon = box_art(silhouette(gun), color)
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

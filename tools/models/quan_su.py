"""Map approved QS15 GLBs and icons to existing GT/MU inventory IDs, and the 21 approved packs (D-121, D-122) to BL IDs."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source/giap-mu/quan-su-v2"
ICONS = ROOT / "assets/export/icons/giap-mu/quan-su-v2"
BOOK = Path(__file__).parent / "giap/dong_bo/roblox.json"
PACKS = Path(__file__).parent / "balo/so_do.json"  # tools/models/balo/dong_goi.py

# QS15 block R15, in stud. Each row gives the bone centre in bind pose,
# then the local socket position. The worn piece origin is relative to the bone.
SOCKETS = {
    "BodyFrontAttachment": ("UpperTorso", (0, 3.2, 0), (0, -.199986, -.5)),
    "BodyBackAttachment": ("UpperTorso", (0, 3.2, 0), (0, -.199986, .5)),
    "WaistFrontAttachment": ("LowerTorso", (0, 2.2, 0), (0, -.199972, -.5)),
    "RightShoulderAttachment": ("RightUpperArm", (1.5, 3.36869, 0), (0, .584327, 0)),
    "LeftShoulderAttachment": ("LeftUpperArm", (-1.5, 3.36869, 0), (0, .584327, 0)),
    "HatAttachment": ("Head", (0, 4.5, 0), (0, .6, -.000272)),
}


def kits():
    book = json.loads(BOOK.read_text(encoding="utf-8"))
    index = json.loads((SOURCE / "index.json").read_text(encoding="utf-8"))
    assert len(index) == 24 and len({x["id"] for x in book.values()}) == 48
    for code, data in index.items():
        prefix, n = code[:2], int(code[2:])
        kind = {"GT": "armor", "MU": "helmet"}[prefix]
        variant = code.lower() if n > 2 and n % 2 == 0 else f"t{n if n < 3 else (n+3)//2}"
        item = f"gear_{kind}_{variant}"
        model, icon = SOURCE / data["model"], ICONS / data["icon"]
        for path in [model, icon]:
            # Same content fingerprint as tai_len.py. Never assign an old ID to a modified file.
            assert hashlib.sha1(path.read_bytes()).hexdigest() == book[path.name]["sha1"], path
        yield item, data, book[model.name]["id"], book[icon.name]["id"]


def replace_gear(models):
    result = [m for m in models if m["loai"] not in ("giap", "mu")]
    for item, data, asset, image in kits():
        points, pieces = {}, []
        for p in data["parts"]:
            anchor, offset = p["point"], p["offset"]
            bone, base, socket = SOCKETS[anchor]
            assert p["bone"] == bone
            center = [x + y for x, y in zip(base, offset)]
            pieces.append(dict(name=p["name"], size=p["size"], center=center, bodyPoint=anchor))
            # A transparent visor uses the shell's HatAttachment on the same bone.
            if anchor in points:
                assert anchor == "HatAttachment" and p["name"] == "Kinh"
                continue
            pos = [x - y for x, y in zip(socket, offset)]
            points[anchor] = dict(piece=p["name"], pos=pos, rot=[0, 0, 0])
        def edge(axis, sign):
            return max(sign * p["center"][axis] + p["size"][axis] / 2 for p in pieces)
        size = [edge(a, 1) + edge(a, -1) for a in range(3)]
        result.append(dict(id=item, kind="worn", size=size, tris=sum(data["triangles"]),
                           points=points, pieces=pieces, source=(SOURCE / data["model"]).relative_to(ROOT).as_posix(),
                           assetId=asset, iconId=image,
                           # ColorMap dependencies returned by the imported QS15 packages.
                           colorMap=129572337909571 if item.startswith("gear_armor_") else 89684640050502))
    assert len(result) == len(models) + 10
    return result


def add_packs(models, uploads):
    """Hai mảnh Tui và Quai cùng gắn vào BodyBackAttachment; điểm gắn ghi theo Tui (Models/Shape.wornPoint)."""
    bone, base, socket = SOCKETS["BodyBackAttachment"]
    at = [x + y for x, y in zip(base, socket)]
    result = [m for m in models if m.get("loai") != "balo"]  # bốn balo tạm GĐ1 thôi dùng
    for item, data in json.loads(PACKS.read_text(encoding="utf-8")).items():
        pieces = [dict(name=p["name"], size=p["size"], center=p["center"], bodyPoint="BodyBackAttachment") for p in data["pieces"]]
        bag = pieces[0]
        edge = lambda axis, sign: max(sign * p["center"][axis] + p["size"][axis] / 2 for p in pieces)
        entry = dict(id=item, kind="worn", size=[edge(a, 1) + edge(a, -1) for a in range(3)],
                     tris=sum(p["tris"] for p in data["pieces"]), pieces=pieces,
                     points={"BodyBackAttachment": dict(piece=bag["name"], pos=[x - y for x, y in zip(at, bag["center"])], rot=[0, 0, 0])},
                     source=f"assets/export/balo/{item}.glb")
        upload = uploads.get(f"balo/{item}.glb", {})
        if upload.get("state") == "xong":
            # Không gán mã cũ cho tệp đã đổi nội dung.
            assert hashlib.sha1((ROOT / entry["source"]).read_bytes()).hexdigest() == upload["sha"], item
            entry["assetId"] = int(upload["assetId"])
        result.append(entry)
    return result

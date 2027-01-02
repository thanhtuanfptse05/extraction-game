"""Đóng gói 21 balo đã duyệt (D-121, D-122) thành .glb tải lên Roblox, và ghi số đo cho danh mục.

  python tools/models/balo/dong_goi.py            đọc assets/source/balo/*.glb

Ghi:
  assets/export/balo/gear_backpack_blN.glb   hai mảnh Tui (túi) và Quai (quai vai, dây ngực, đai hông)
  tools/models/balo/so_do.json               cỡ, tâm, số tam giác (trục Roblox, chân ở y = 0)

Khác với tệp nguồn:
  * Vỏ viền (lật mặt) nhập chung vào mảnh, tô bằng một ô màu viền đặt ở chỗ trống của ảnh màu, nên mỗi balo chỉ
    có hai MeshPart và một ảnh.
  * Bỏ ảnh kim loại, nhám: Roblox chỉ nhận ảnh màu (TextureID), không sinh thêm gói vật liệu.
Hướng giữ như tệp nguồn (mặt trước nhìn +Z của glTF, như bộ giáp): bộ nhập của Roblox tự quay về -Z.
Chạy lại ra đúng tệp cũ (không ghi giờ, không số ngẫu nhiên).
"""
import io
import json
import struct
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
SOURCE = ROOT / "assets/source/balo"
OUT = ROOT / "assets/export/balo"
BOOK = Path(__file__).with_name("so_do.json")
OUTLINE = (0x1E, 0x21, 0x33)
BODY_Y = 3  # gốc của tệp nguồn là giữa thân, cao 3 stud
PATCH = 12  # cạnh ô màu viền, điểm ảnh
PIECES = (("Tui", "Than"), ("Quai", "Quai"))
DTYPE = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}


def read(path):
    data = path.read_bytes()
    assert data[:4] == b"glTF", f"{path.name} chưa kéo Git LFS"
    n = struct.unpack_from("<I", data, 12)[0]
    doc = json.loads(data[20 : 20 + n])
    return doc, data[28 + n :]


def view(doc, blob, index):
    v = doc["bufferViews"][index]
    start = v.get("byteOffset", 0)
    return blob[start : start + v["byteLength"]]


def accessor(doc, blob, index):
    a = doc["accessors"][index]
    wide = WIDTH[a["type"]]
    raw = np.frombuffer(view(doc, blob, a["bufferView"]), DTYPE[a["componentType"]], a["count"] * wide, a.get("byteOffset", 0))
    return raw.reshape(-1, wide) if wide > 1 else raw


def mesh(doc, blob, name):
    node = next(n for n in doc["nodes"] if n.get("name") == name and "mesh" in n)
    assert not {"translation", "rotation", "scale", "matrix"} & node.keys(), name
    (prim,) = doc["meshes"][node["mesh"]]["primitives"]
    at = prim["attributes"]
    return {
        "pos": accessor(doc, blob, at["POSITION"]).astype(np.float32),
        "nor": accessor(doc, blob, at["NORMAL"]).astype(np.float32),
        "uv": accessor(doc, blob, at["TEXCOORD_0"]).astype(np.float32) if "TEXCOORD_0" in at else None,
        "idx": accessor(doc, blob, prim["indices"]).astype(np.uint32),
    }


def patch(image, parts):
    """Tô một ô màu viền ở chỗ ảnh không ai dùng. Trả tọa độ UV giữa ô."""
    w, h = image.size
    used = Image.new("L", (w, h), 0)
    draw = ImageDraw.Draw(used)
    for p in parts:
        uv = p["uv"] * (w, h)
        assert uv.min() >= -1 and uv.max() <= max(w, h) + 1
        for tri in uv[p["idx"]].reshape(-1, 3, 2):
            draw.polygon([tuple(x) for x in tri.tolist()], fill=1, outline=1)
    total = np.pad(np.asarray(used, np.int64), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
    side = PATCH + 8  # chừa lề để ảnh thu nhỏ không lem màu viền sang chỗ khác
    free = total[side:, side:] - total[:-side, side:] - total[side:, :-side] + total[:-side, :-side] == 0
    ys, xs = np.nonzero(free)
    assert len(xs), "ảnh không còn chỗ trống cho ô màu viền"
    x, y = int(xs[-1]) + 4, int(ys[-1]) + 4
    image.paste(OUTLINE, (x, y, x + PATCH, y + PATCH))
    return (x + PATCH / 2) / w, (y + PATCH / 2) / h


def merge(body, shell, uv):
    n = len(body["pos"])
    return {
        "pos": np.concatenate([body["pos"], shell["pos"]]),
        "nor": np.concatenate([body["nor"], shell["nor"]]),
        "uv": np.concatenate([body["uv"], np.tile(np.float32(uv), (len(shell["pos"]), 1))]),
        "idx": np.concatenate([body["idx"], shell["idx"] + n]),
    }


def write(path, pieces, image):
    blob, views, accessors, meshes, nodes = bytearray(), [], [], [], []

    def add(raw, target=None):
        while len(blob) % 4:
            blob.append(0)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(raw), **({"target": target} if target else {})})
        blob.extend(raw)
        return len(views) - 1

    def acc(array, kind, target, limits=False):
        entry = {"bufferView": add(array.tobytes(), target), "componentType": 5126 if array.dtype == np.float32 else 5123,
                 "count": len(array), "type": kind}
        if limits:
            entry.update(min=array.min(0).tolist(), max=array.max(0).tolist())
        accessors.append(entry)
        return len(accessors) - 1

    for name, m in pieces:
        assert len(m["pos"]) < 65536
        at = {"POSITION": acc(m["pos"], "VEC3", 34962, True), "NORMAL": acc(m["nor"], "VEC3", 34962),
              "TEXCOORD_0": acc(m["uv"], "VEC2", 34962)}
        idx = acc(m["idx"].astype(np.uint16), "SCALAR", 34963)
        meshes.append({"name": name, "primitives": [{"attributes": at, "indices": idx, "material": 0}]})
        nodes.append({"name": name, "mesh": len(meshes) - 1})
    png = io.BytesIO()
    image.save(png, "PNG", optimize=True)
    picture = add(png.getvalue())
    while len(blob) % 4:
        blob.append(0)
    doc = {
        "asset": {"version": "2.0", "generator": "tools/models/balo/dong_goi.py"}, "scene": 0,
        "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": meshes,
        "materials": [{"name": "Mau", "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0, "roughnessFactor": 1}}],
        "textures": [{"source": 0, "sampler": 0}], "samplers": [{"magFilter": 9729, "minFilter": 9987}],
        "images": [{"bufferView": picture, "mimeType": "image/png", "name": path.stem}],
        "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(blob)}],
    }
    text = json.dumps(doc, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    path.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(blob)) + struct.pack("<I4s", len(text), b"JSON") + text
                     + struct.pack("<I4s", len(blob), b"BIN\0") + bytes(blob))


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    book = {}
    for path in sorted(SOURCE.glob("bl*.glb")):
        doc, blob = read(path)
        parts = {n: mesh(doc, blob, n) for _, base in PIECES for n in (base, base + "_Vien")}
        color = doc["images"][doc["textures"][doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]]
        image = Image.open(io.BytesIO(view(doc, blob, color["bufferView"]))).convert("RGB")
        uv = patch(image, [parts[base] for _, base in PIECES])
        pieces = [(name, merge(parts[base], parts[base + "_Vien"], uv)) for name, base in PIECES]
        item = f"gear_backpack_bl{int(path.name[2:4])}"
        write(OUT / f"{item}.glb", pieces, image)
        rows = []
        for name, m in pieces:
            low, high = m["pos"].min(0).astype(float), m["pos"].max(0).astype(float)
            mid = (low + high) / 2
            rows.append({"name": name, "size": [round(x, 4) for x in (high - low).tolist()],
                         "center": [round(float(x), 4) for x in (-mid[0], mid[1] + BODY_Y, -mid[2])], "tris": len(m["idx"]) // 3})
        book[item] = {"source": path.relative_to(ROOT).as_posix(), "pieces": rows}
        print(item, path.stem, [r["size"] for r in rows], sum(r["tris"] for r in rows), (OUT / f"{item}.glb").stat().st_size // 1024, "KB")
    assert len(book) == 21
    BOOK.write_text(json.dumps(book, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

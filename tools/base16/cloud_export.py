"""Đóng gói mesh 16B chưa có mã trên Roblox thành GLB để tải lên. Chỉ ghi tệp trên máy, không gửi gì.
  python -B -X utf8 tools/base16/cloud_export.py <thư mục CuaHam16B> <thư mục ra> [--thu <khóa>]
Cùng kiểu với lô 04M: đơn vị thu nhỏ min(0,28; 48/cạnh dài nhất), màu đỉnh COLOR_0 giữ nguyên từng byte,
không xoay trước (trình nhập của Roblox xoay 180 độ quanh Y, cloud.luau xoay lại). --thu đóng riêng một mesh để thử.
"""
import hashlib
import json
import struct
import sys
from pathlib import Path

import numpy as np

src, out = Path(sys.argv[1]), Path(sys.argv[2])
pilot = sys.argv[sys.argv.index("--thu") + 1] if "--thu" in sys.argv else None
have = json.loads((Path(__file__).parent / "cloud-ids.json").read_text(encoding="utf8"))
keys = sorted(p.stem for p in src.glob("*.mesh") if p.stem not in have)
out.mkdir(parents=True, exist_ok=True)
entries, batches = {}, []


def new():
    return dict(asset=dict(version="2.0", generator="CuaHam16B"), scene=0, scenes=[dict(nodes=[])], nodes=[],
                meshes=[], bufferViews=[], accessors=[],
                materials=[dict(name="Base16B", doubleSided=False, pbrMetallicRoughness=dict(
                    baseColorFactor=[1, 1, 1, 1], metallicFactor=0, roughnessFactor=1))]), bytearray()


def add(doc, data, arr, kind, dtype, **extra):
    data.extend(bytes(-len(data) % 4))
    doc["bufferViews"].append(dict(buffer=0, byteOffset=len(data), byteLength=arr.nbytes))
    doc["accessors"].append(dict(bufferView=len(doc["bufferViews"]) - 1, componentType=dtype, count=len(arr),
                                 type=kind, **extra))
    data.extend(arr.tobytes())
    return len(doc["accessors"]) - 1


def finish(doc, data, triangles):
    data.extend(bytes(-len(data) % 4))
    doc["buffers"] = [dict(byteLength=len(data))]
    head = json.dumps(doc, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    size = 28 + len(head) + len(data)
    assert size < 19_900_000
    raw = (struct.pack("<4s3I4s", b"glTF", 2, size, len(head), b"JSON") + head
           + struct.pack("<I4s", len(data), b"BIN\0") + bytes(data))
    name = f"Base16B_{len(batches):03d}"
    (out / f"{name}.glb").write_bytes(raw)
    batches.append(dict(name=name, bytes=size, triangles=triangles, sha256=hashlib.sha256(raw).hexdigest(),
                        keys=[n["name"] for n in doc["nodes"]]))


doc, data = new()
triangles = 0
for key in sorted(keys, key=lambda k: (k != pilot, k)):
    b = (src / f"{key}.mesh").read_bytes()
    nv, nf = struct.unpack_from("<II", b, 17)
    assert b[:13] == b"version 2.00\n" and 0 < nf <= 20000 and nv < 65536 and len(b) == 25 + 40 * nv + 12 * nf
    if doc["nodes"] and (len(data) + nv * 30 > 12_000_000 or len(doc["nodes"]) >= 60 or triangles + nf > 175000):
        finish(doc, data, triangles)
        doc, data = new()
        triangles = 0
    v = np.ndarray((nv, 10), "<f4", b, 25)
    rgb = np.ndarray((nv, 40), "u1", b, 25)[:, 36:40].copy()
    assert np.isfinite(v[:, :6]).all() and np.all(rgb[:, 3] == 255)
    xyz = v[:, :3].copy()
    span = np.ptp(xyz, axis=0)
    xyz *= min(.28, 48 / max(span))
    face = np.frombuffer(b, "<u4", nf * 3, 25 + 40 * nv).astype("<u2")
    attr = dict(POSITION=add(doc, data, xyz, "VEC3", 5126, min=xyz.min(0).tolist(), max=xyz.max(0).tolist()),
                NORMAL=add(doc, data, v[:, 3:6].copy(), "VEC3", 5126),
                COLOR_0=add(doc, data, rgb, "VEC4", 5121, normalized=True))
    i = len(doc["nodes"])
    doc["meshes"].append(dict(name="CC" + key, primitives=[dict(
        attributes=attr, indices=add(doc, data, face, "SCALAR", 5123), material=0)]))
    doc["nodes"].append(dict(name="CC" + key, mesh=i))
    doc["scenes"][0]["nodes"].append(i)
    triangles += nf
    entries[key] = dict(triangles=nf, size=np.ptp(xyz, axis=0).tolist())
    if key == pilot:
        finish(doc, data, triangles)
        doc, data = new()
        triangles = 0
if doc["nodes"]:
    finish(doc, data, triangles)
(out.parent / f"{out.name}.json").write_text(json.dumps(dict(batches=batches, entries=entries), indent=1), encoding="utf8")
print(len(entries), "mesh", sum(e["triangles"] for e in entries.values()), "tam giác")
for b in batches:
    print(b["name"], len(b["keys"]), "mesh", b["triangles"], "tam giác", b["bytes"], "byte")

"""Offline 16.01 audit. Read only the supplied 04W export batches and planning ZIP."""
import csv
import json
import struct
import zipfile
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT.parent / "extraction-game-sanh-can-cu"
PLANNER = ROOT.parent / "extraction-game-quy-hoach" / "build"
TEMPLATE = PLANNER / "Quy-hoach-Cua-Ham-truoc-16B.html"
if not TEMPLATE.exists():
    TEMPLATE = PLANNER / "Quy-hoach-Cua-Ham.html"
PACKAGE = PLANNER / "Cua-Ham-Phan-Tich.zip"
OUT = ROOT / "build" / "QH16"
REPORT = ROOT / "docs" / "design" / "GD4" / "quy-hoach-16"


def write_csv(file, data):
    with file.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(data[0]))
        writer.writeheader()
        writer.writerows(data)


def unpack(blob):
    magic, version, length, size, tag = struct.unpack_from("<4s4I", blob)
    assert (magic, version, length, tag) == (b"glTF", 2, len(blob), 0x4E4F534A)
    doc = json.loads(blob[20:20 + size])
    data = memoryview(blob)[28 + size:]
    assert len(data) == doc["buffers"][0]["byteLength"]
    return doc, data


def arrays(doc, data, index):
    def read(i):
        a = doc["accessors"][i]
        view = doc["bufferViews"][a["bufferView"]]
        assert "byteStride" not in view and "sparse" not in a
        dtype = {5126: "<f4", 5121: "u1", 5123: "<u2", 5125: "<u4"}[a["componentType"]]
        width = {"VEC3": 3, "VEC4": 4, "SCALAR": 1}[a["type"]]
        start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
        return np.frombuffer(data, dtype, width * a["count"], start).reshape(-1, width)

    mesh = doc["meshes"][index]
    prim, = mesh["primitives"]
    attrs = {k: read(i) for k, i in prim["attributes"].items()}
    faces = read(prim["indices"]).reshape(-1, 3)
    pos = attrs["POSITION"]
    assert faces.max() < len(pos) and all(len(v) == len(pos) for v in attrs.values())
    assert all(np.isfinite(v).all() for v in attrs.values())
    a = doc["accessors"][prim["attributes"]["POSITION"]]
    assert np.allclose(pos.min(0), a["min"]) and np.allclose(pos.max(0), a["max"])
    return attrs, faces


def ids(rows):
    # Exact attribute records only. Preserve normals, hard edges and colour seams.
    packed = np.ascontiguousarray(rows)
    key = packed.view(np.dtype((np.void, packed.strides[0]))).ravel()
    _, first, inverse = np.unique(key, return_index=True, return_inverse=True)
    return first, inverse.ravel()


def shelf_legs(key, attrs, faces):
    # prop_market.table builds two shelves from the floor up. Each short leg
    # lies entirely inside a taller post of the same colour. Check the complete
    # box pair before dropping the inner leg, including its hidden top cap.
    offsets = {"market8": 2488, "market11": 3300, "3_229_00483": 2488, "3_236_00490": 3300}
    if key not in offsets:
        return faces
    start = offsets[key]
    scale = .28 if key.startswith("3_") else 1
    for i in range(4):
        first = start + 12*i
        short = faces[first:first+12]
        tall = faces[first+1316:first+1328]
        lo, hi = [np.unique(attrs["POSITION"][box.ravel()], axis=0) for box in (short, tall)]
        assert lo.shape == hi.shape == (8, 3)
        assert np.allclose(np.ptp(lo, axis=0), np.array([.43, 3.5, .43])*scale, atol=1e-5)
        assert np.allclose(np.ptp(hi, axis=0), np.array([.43, 6.1, .43])*scale, atol=1e-5)
        assert np.allclose(lo.min(0), hi.min(0), atol=1e-5)
        colors = attrs["COLOR_0"][np.r_[short.ravel(), tall.ravel()]]
        assert (colors == colors[0]).all()
    return np.delete(faces, np.s_[start:start+48], axis=0)


def separate_braces(key, attrs, faces):
    # Each pair of diagonals occupied the same depth, making a black diamond
    # at eye level. Seat them on opposite sides of the post centre line.
    if key not in {"unit_cistern", "3_117_00368", "3_132_00383", "3_163_00416"}:
        return
    scale = 1 if key == "unit_cistern" else .28
    original = attrs["POSITION"]
    pos = original.copy()
    assert len(faces) == 756
    for start in (48, 120):
        first, second = (np.unique(faces[j:j+12]) for j in (start, start+12))
        others = np.delete(faces, np.s_[start:start+24], axis=0)
        assert not np.intersect1d(first, second).size
        assert not np.intersect1d(np.r_[first, second], others).size
        for vertices in (first, second):
            assert np.allclose(np.ptp(pos[vertices], axis=0),
                               np.array([.54, 8.06606, 7.49699])*scale, atol=1e-5)
        assert np.allclose(pos[first].min(0), pos[second].min(0), atol=1e-5)
        pos[first, 0] -= .271*scale
        pos[second, 0] += .271*scale
        assert pos[first, 0].max() < pos[second, 0].min()
    for func in (np.min, np.max):
        assert np.array_equal(func(original, 0), func(pos, 0))
    attrs["POSITION"] = pos


def cleanup(attrs, faces):
    corners = np.column_stack([a.view("u1") for a in attrs.values()])
    first, remap = ids(corners)
    indexed = remap[faces]
    # Rotation of vertices preserves winding, reflection does not.
    shift = indexed.argmin(axis=1)
    order = (shift[:, None] + np.arange(3)) % 3
    rotated = np.take_along_axis(indexed, order, axis=1)
    keep, _ = ids(rotated)
    keep.sort()
    # Only the archived mountain has collapsed triangles. Keep tiny nonzero faces.
    tri = attrs["POSITION"][faces[keep]]
    normal = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    keep = keep[np.any(normal != 0, axis=1)]
    retained = indexed[keep]
    used = np.bincount(retained.ravel(), minlength=len(first)) > 0
    # Preserve locality in the compressed planning archive.
    active = np.flatnonzero(used)
    ordered = active[np.argsort(first[active])]
    vertices = first[ordered]
    compact = np.empty_like(first)
    compact[ordered] = np.arange(len(vertices))
    return {k: a[vertices] for k, a in attrs.items()}, compact[retained], keep


def pack(doc, mesh_arrays):
    binary = bytearray()
    for i, (attrs, faces) in enumerate(mesh_arrays):
        prim, = doc["meshes"][i]["primitives"]
        for key, idx in [*prim["attributes"].items(), ("indices", prim["indices"])]:
            a = doc["accessors"][idx]
            view = doc["bufferViews"][a["bufferView"]]
            if key == "indices":
                value = faces.ravel().astype("<u2" if a["componentType"] == 5123 else "<u4")
            else:
                value = attrs[key]
            binary.extend(bytes(-len(binary) % 4))
            view.update(byteOffset=len(binary), byteLength=value.nbytes)
            a["count"] = len(value)
            binary.extend(value.tobytes())
    binary.extend(bytes(-len(binary) % 4))
    doc["buffers"][0]["byteLength"] = len(binary)
    head = json.dumps(doc, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    return (struct.pack("<4s4I", b"glTF", 2, len(head) + len(binary) + 28, len(head), 0x4E4F534A)
            + head + struct.pack("<I4s", len(binary), b"BIN\0") + binary)


def quality(attrs, faces):
    xyz = attrs["POSITION"]
    tri = xyz[faces]
    cross = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    area = np.linalg.norm(cross, axis=1)
    _, raw_inv = ids(np.sort(faces[:, [[0, 1], [1, 2], [2, 0]]].reshape(-1, 2), axis=1))
    raw_open = int(np.sum(np.bincount(raw_inv) != 2))
    _, welded = ids(xyz)
    edges = np.sort(welded[faces][:, [[0, 1], [1, 2], [2, 0]]].reshape(-1, 2), axis=1)
    _, inv = ids(edges)
    counts = np.bincount(inv)
    bad = ""
    if "NORMAL" in attrs:
        bad = int(np.sum(np.einsum("ij,ij->i", cross, attrs["NORMAL"][faces[:, 0]]) < 0))
    return dict(raw_nonmanifold=raw_open, zero=int(np.sum(area == 0)), boundary=int(np.sum(counts == 1)),
                shared_over_2=int(np.sum(counts > 2)), opposed=bad)


def linear_colors(key, attrs, faces):
    # The 04W upload stores display RGB. glTF COLOR_0 in the planner is linear.
    color = attrs["COLOR_0"]
    if key in {"shelter", "tea_court", "boot_wash", "range_kiosk"}:
        color[:, :3] = np.rint(255 * (color[:, :3] / 255.) ** 2.2)
    if key == "unit_raised_bed":
        # The first 132 triangles form the original planter, the rest use WCrop1.
        doc, block = unpack((BASE / "build/upload04m/Shelter04W_000.glb").read_bytes())
        i = next(i for i, m in enumerate(doc["meshes"]) if m["name"] == "WCrop1")
        plant, idx = arrays(doc, block, i)
        crop = faces[132:]
        assert len(idx) == len(crop) == 2512
        center = json.loads((BASE / "assets/export/environment/prop_04w/mesh.json").read_bytes())["WCrop1"]
        assert np.allclose(attrs["POSITION"][crop], plant["POSITION"][idx] / center[7] + center[:3], atol=.0001)
        color[crop, :3] = np.rint(255 * (plant["COLOR_0"][idx, :3] / 255.) ** 2.2)


def repack(blob, group, report, selected=None):
    doc, data = unpack(blob)
    result = []
    for i, mesh in enumerate(doc["meshes"]):
        key = mesh["name"].removeprefix("CC")
        attrs, faces = arrays(doc, data, i)
        if selected is not None and key not in selected:
            result.append((attrs, faces))
            continue
        if group == "04":
            attrs["COLOR_0"] = attrs["COLOR_0"].copy()
            linear_colors(key, attrs, faces)
        separate_braces(key, attrs, faces)
        original = len(faces)
        faces = shelf_legs(key, attrs, faces)
        compact, new, keep = cleanup(attrs, faces)
        for name, values in attrs.items():
            assert np.array_equal(values[faces[keep]], compact[name][new])
        stats = quality(compact, new)
        report.append(dict(group=group, key=key, vertices=len(attrs["POSITION"]),
                           compact=len(compact["POSITION"]), triangles=original,
                           removed=original-len(new), **stats))
        result.append((compact, new))
    rebuilt = pack(doc, result)
    check, block = unpack(rebuilt)
    for i, (attrs, faces) in enumerate(result):
        actual, idx = arrays(check, block, i)
        assert np.array_equal(faces, idx)
        assert all(np.array_equal(actual[k], v) for k, v in attrs.items())
    return rebuilt


def active_keys():
    folder = BASE / "assets/export/environment/prop_04w"
    with (folder / "audit.csv").open() as handle:
        records = list(csv.DictReader(handle))
    native = json.loads((BASE / "build/walk04m/cloud_manifest.json").read_bytes())["entries"]
    names = {}
    for row in records:
        source = row["Source"].replace("UCrop", "WCrop")
        names[source] = native[source]["name"].removeprefix("CC") if source in native else source
    assert len(names) == 1260
    return names


def run():
    REPORT.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    report = []
    sizes = []
    names = active_keys()
    targets = set(names.values())
    batches = OUT / "04W"
    batches.mkdir(exist_ok=True)
    for path in sorted((BASE / "build/upload04m").glob("Shelter04*.glb")):
        blob = path.read_bytes()
        doc, _ = unpack(blob)
        keys = {m["name"].removeprefix("CC") for m in doc["meshes"]}
        if not keys.intersection(targets):
            continue
        output = repack(blob, "04W", report, targets)
        (batches / path.name).write_bytes(output)
        sizes.append(dict(file=path.name, before=len(blob), after=len(output)))
    assert {a["key"] for a in report} == targets
    write_csv(OUT / "aliases.csv", [dict(source=k, exported=v) for k, v in names.items()])
    target = OUT / "models"
    target.mkdir(exist_ok=True)
    with zipfile.ZipFile(PACKAGE) as source:
        catalog = json.loads(source.read("thu-vien.json"))
        for key, item in catalog.items():
            blob = source.read(f"models/{key}.glb")
            output = repack(blob, "04", report)
            assert key == report[-1]["key"] and item["tris"] == report[-1]["triangles"]
            (target / f"{key}.glb").write_bytes(output)
    write_csv(OUT / "bytes.csv", sizes)
    write_csv(OUT / "audit.csv", report)
    assert not any(r["zero"] or r["opposed"] for r in report)
    for group in ("04W", "04"):
        subset = [r for r in report if r["group"] == group]
        print(group, len(subset))
        for field in list(subset[0])[2:]:
            values = [int(row[field] or 0) for row in subset]
            print(field, sum(values), sum(v > 0 for v in values))
    print(sum(x["before"] for x in sizes), sum(x["after"] for x in sizes))


if __name__ == "__main__":
    run()

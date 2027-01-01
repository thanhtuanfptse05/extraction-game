"""Ground-plane screening of the 04 planner, X east and Z south. All distances in studs."""
import csv
import io
import json
import math
import zipfile
from functools import lru_cache

import cv2
import numpy as np

from meshes import BASE, OUT, PACKAGE, arrays, unpack

ORIGIN = np.array([-540, -10])
SCALE = 4
SHAPE = (410 * SCALE, 1080 * SCALE)


@lru_cache
def source():
    with zipfile.ZipFile(PACKAGE) as archive:
        layout = json.loads(archive.read("bo-cuc.json"))
        library = json.loads(archive.read("thu-vien.json"))
        checks = json.loads(archive.read("kiem-tra.json"))[3]
        assert not checks["issues"]
        assert len(library) == len(read_rows(archive, "danh-muc.csv")) - 1
        assert json.loads(archive.read("duong-di.json"))[3]["routes"] == checks["roads"]
        table = read_rows(archive, "vi-tri.csv")
        assert cv2.imdecode(np.frombuffer(archive.read("04-chan-nui/mat-bang.png"), "u1"), 1) is not None
        refs = {r[3]: r for r in table if r[0] == "4"}
        for item in placed(layout["plans"][3]):
            r = refs[item["id"]]
            assert r[4] == item["k"] and np.allclose([item["x"], item["y"], item["a"] % 360],
                                                       np.array(r[6:9], float), atol=.001)
    return layout, library


def read_rows(archive, name):
    data = archive.read(name).decode("utf-8-sig")
    return list(csv.reader(io.StringIO(data.replace("\r\r\n", "\n"))))


def rotation(deg):
    a = math.radians(deg)
    return np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])


def placed(plan):
    for parent in plan["items"]:
        if "kids" not in parent:
            yield dict(parent, group=parent["id"])
            continue
        for child in parent["kids"]:
            assert "kids" not in child
            x, z = rotation(parent["a"]) @ [child["x"], child["y"]] + [parent["x"], parent["y"]]
            yield dict(child, x=float(x), y=float(z), a=(child["a"]+parent["a"]) % 360, group=parent["id"])


def px(points):
    return np.rint((np.asarray(points) - ORIGIN) * SCALE).astype(np.int32)


def world(pixel):
    return np.asarray(pixel) / SCALE + ORIGIN


@lru_cache(maxsize=20)
def triangles(key):
    doc, data = unpack((OUT / "models" / (key + ".glb")).read_bytes())
    attrs, faces = arrays(doc, data, 0)
    return attrs["POSITION"][faces]


def planting():
    # The 04 planner omits the three real tree meshes. Restore their export
    # transforms (including the three corrections at the market) from 04S.
    source = BASE / "build/review04s/trees.json"
    entries = json.loads(source.read_bytes())["entries"]
    doc, data = unpack((OUT / "04W/Shelter04ST_000.glb").read_bytes())
    for i, mesh in enumerate(doc["meshes"]):
        row = entries[mesh["name"]]
        attrs, faces = arrays(doc, data, i)
        yield attrs["POSITION"][faces] / row[7] + row[:3]


def screen(plan):
    # Conservatively project entire triangles that intersect the vertical slab.
    masks = np.zeros((2, *SHAPE), dtype=np.uint8)
    for item in placed(plan):
        faces = triangles(item["k"])
        y = faces[:, :, 1]
        lo, hi = y.min(1), y.max(1)
        for mask, low, high in zip(masks, [.65, 4.75], [5.25, 5.25]):
            xz = faces[(hi >= low) & (lo <= high)][:, :, [0, 2]]
            if not len(xz):
                continue
            coords = px(xz @ rotation(item["a"]).T + [item["x"], item["y"]])
            inside = (coords[:, :, 1].max(1) >= 0) & (coords[:, :, 1].min(1) < SHAPE[0])
            for tri in coords[inside]:
                cv2.fillConvexPoly(mask, tri, 1)
    for tree in planting():
        lo, hi = tree[:, :, 1].min(1), tree[:, :, 1].max(1)
        for mask, low in zip(masks, [.65, 4.75]):
            for tri in px(tree[(hi >= low) & (lo <= 5.25)][:, :, [0, 2]]):
                cv2.fillConvexPoly(mask, tri, 1)
    for pole in plan["power"]["poles"]:
        for mask in masks:
            cv2.circle(mask, px(pole), 2, 1, -1)
    return masks


def clearance(mask):
    return cv2.distanceTransform(1 - mask, cv2.DIST_L2, cv2.DIST_MASK_PRECISE) / SCALE

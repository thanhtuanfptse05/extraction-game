"""Check round-trips in the improved planner, then verify the actual exported pavement."""
import json

import numpy as np
from shapely import polygons, union_all

from meshes import OUT, arrays, unpack
from planner import TARGET
from proposals import planner_check

files = {label: OUT / f"bo-cuc-{label}.json" for label in ("04", "A", "B")}
checks = planner_check(files, TARGET)
assert all(not row["issues"] for row in checks.values())
(OUT / "checks-16.json").write_text(json.dumps(checks, ensure_ascii=False), encoding="utf8")

doc, data = unpack((OUT / "Can-cu-16B.glb").read_bytes())
surfaces = []
heights = set()
for node in doc["nodes"]:
    if not node.get("extras", {}).get("planningOverlay"):
        continue
    attrs, faces = arrays(doc, data, node["mesh"])
    points = attrs["POSITION"][faces].astype("f8")
    height, = np.unique(points[:, :, 1])
    heights.add(height)
    normals = np.cross(points[:, 1]-points[:, 0], points[:, 2]-points[:, 0])
    assert np.min(normals[:, 1]) > 0
    area = normals[:, 1].sum()/2
    surface = union_all(polygons(points[:, :, [0, 2]]))
    print(node["name"], len(faces), "triangles", round(area, 3), "overlap", round(area-surface.area, 6))
    assert abs(area-surface.area) < .001
    surfaces.append(surface)
total = union_all(surfaces).area
print("area", total, "expected", checks["B"]["surface"])
assert len(heights) == len(surfaces) == 4
assert abs(total-checks["B"]["surface"]) < .1

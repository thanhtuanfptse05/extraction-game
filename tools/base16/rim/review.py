"""Read the V3 exports, the 16B plan and the actual local Studio mesh buffers."""
import json
import math
import struct
from pathlib import Path

import numpy as np
import trimesh
from scipy.spatial import cKDTree

ROOT = Path(__file__).resolve().parents[3]
GAME = ROOT / "build/Base16B"
KIT = ROOT.parent / "extraction-game-vien-can-cu"
OUT = ROOT / "build/Rim16"
V3 = Path("assets/export/vien-can-cu")


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def distance(a, b):
    return max(float(cKDTree(x).query(y)[0].max()) for x, y in ((a, b), (b, a)))


def check_library():
    files = read(KIT / V3 / "manifest.json")
    assert len(files) == 9
    results, refs = {}, {}
    for key in [v["id"] for v in files] + ["prop_line", "prop_perimeter"]:
        meta = read(KIT / V3 / (key + ".meta.json"))
        source = trimesh.load_scene(KIT / V3 / (key + ".glb"), process=False).to_mesh()
        copy = trimesh.load_scene(OUT / "v3" / V3 / (key + ".glb"), process=False).to_mesh()
        assert len(source.faces) == len(copy.faces) == meta["tris"]
        assert np.allclose(source.extents, meta["size"], atol=.0001)
        delta = distance(source.triangles_center, copy.triangles_center)
        assert delta < .001
        check = read(OUT / key / "verify.json")
        assert check["uv_meshes"] == meta["meshes"] == check["meshes"]
        assert check["triangles"] == meta["tris"] and check["positive_volumes"]
        assert check["bad_winding"] == check["degenerate"] == check["nonmanifold"] == 0
        results[key] = dict(meta, rebuiltDelta=delta, verify=check)
        refs[key[5:]] = source
    return results, refs


def analyze(scene, refs):
    placed = []
    for idx, row in enumerate(scene["layout"][:93]):
        name = row["model"]
        src = refs[name]
        visual, = [r for r in scene["visual"] if r[1] == idx]
        key, _, x, y, z, *size = visual
        buf = (GAME / "CuaHam16B" / (key + ".mesh")).read_bytes()
        assert buf[:13] == b"version 2.00\n"
        nv, nf = struct.unpack_from("<II", buf, 17)
        points = np.ndarray((nv, 10), "<f4", buf, 25)[:, :3] + [x, y, z]
        tri = np.ndarray((nf, 3), "<u4", buf, 25 + nv * 40)
        assert nf == len(src.faces) and np.allclose(np.ptp(points, 0), size, atol=.002)
        yaw = math.radians(float(row["yaw"]))
        c, s = math.cos(yaw), math.sin(yaw)
        along = np.array([c, s])
        outside = np.array([-s, c])
        center = np.array([float(row["X"]), float(row["Z"])])
        origin = center - src.bounds.mean(0)[[0, 2]] @ np.array([along, outside])
        xyz = src.triangles_center.copy()
        xyz[:, [0, 2]] = origin + xyz[:, [0, 2]] @ np.array([along, outside])
        delta = distance(points[tri].mean(1), xyz)
        half = 12 if name == "gate" else 0 if name == "post" else 8
        placed.append(dict(id=idx, asset=name, key=key, faces=nf, delta=delta,
                           start=(origin - along * half).tolist(), end=(origin + along * half).tolist(),
                           center=origin.tolist(), normal=outside.tolist(), planId=row["id"]))
    for prev, cur in zip(placed, placed[1:]):
        cur["joint"] = math.dist(cur["start"], prev["end"])
    return placed


if __name__ == "__main__":
    checks, sources = check_library()
    positions = analyze(read(GAME / "scene.json"), sources)
    report = dict(library=checks, layout=positions)
    (OUT / "review.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf8")
    print("V3", len(checks), "placements", len(positions), "triangles", sum(p["faces"] for p in positions))
    print("max centroid delta", max(p["delta"] for p in positions))
    print("max joint gap", max(p.get("joint", 0) for p in positions))
    print("exceptions", [(p["id"], p["asset"]) for p in positions if p["delta"] > .002 or p.get("joint", 0) > .002])
    # Direct input for the local Play test. Keep all measurement code outside the live game.
    rows = [[p["id"], p["asset"], *p["center"], *p["normal"], p["key"], p["planId"]] for p in positions]
    payload = json.dumps(rows, separators=(",", ":"))
    (OUT / "input.luau").write_text(
        '--!strict\nlocal m = game.ReplicatedStorage:WaitForChild("Measure16B")\n'
        'assert(game.PlaceId==0 and workspace:GetAttribute("StudioTestNoSave"),"Local QA only")\n'
        f'm:SetAttribute("Rim16", [=[{payload}]=])\n', encoding="utf8")
    trips = []
    for p in positions:
        if p["asset"] != "tower":
            continue
        idx = p["id"]
        x, z = p["center"]
        nx, nz = p["normal"]
        # Approach 029 by the west passage beside house 198. Stop short of the pole at 044.
        path = [(-10, 22), (-10, 12), (0, 12)] if idx == 29 else [(0, 20 if idx == 44 else 24), (0, 12)]
        pts = ",".join("{%.4f,%.4f}" % (x + u*nz - d*nx, z - u*nx - d*nz) for u, d in path)
        trips.append("{id=%d,points={%s}}" % (idx, pts))
    trips.append("{id=46,points=data.trips[6].points}")
    walk = (ROOT / "tools/base16/qa/Walk.luau").read_text(encoding="utf8")
    begin = walk[:walk.index("local buildings")]
    step = walk[walk.index("local function vec"):]
    order = step[step.index("local order ="):step.index("local results")]
    step = step.replace(order, "local order = {" + ",".join(str(i+1) for i in range(len(trips))) + "}\n")
    step = step.replace('if buildings then "VisitResult" else "WalkResult"', '"Approaches"')
    step = step.replace("route = i", "route = trips[i].id")
    assert len(trips) == 13 and "buildings" not in step and "Approaches" in step
    (OUT / "approach.luau").write_text(begin + "local trips={" + ",".join(trips) + "}\n" + step, encoding="utf8")

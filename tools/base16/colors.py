"""Check the 04W palette and the local 16B mesh library (pass Studio's content folder)."""
import json
import struct
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/quy-hoach-16"))
from meshes import BASE, OUT, active_keys, arrays, unpack

GAME = ROOT / "build/Base16B"
TERRAIN = GAME / "terrain/build"


def palette(rgba):
    return set(np.unique(np.ascontiguousarray(rgba).view("<u4").ravel()).tolist())


def inspect(content):
    names = active_keys()
    land = json.loads((TERRAIN / "review04u/delta.json").read_bytes())
    assets = {v: k for k, v in names.items() if not k.startswith(("ULand", "UScrub"))}
    keys = set(assets) | set(land["entries"])
    assert len(keys) == len(names) == 1260
    files = [(p, BASE / "build/upload04m" / p.name) for p in (OUT / "04W").glob("*.glb")
             if not p.name.startswith("Shelter04U_")]
    for entry in land["batches"]:
        path = TERRAIN / "upload04m" / (entry["name"] + ".glb")
        files.append((path, path))
    seen = set()
    priority = {}
    vertices = faces = 0
    lost = {}
    for path, original in sorted(files):
        doc, buf = unpack(path.read_bytes())
        ref, data = unpack(original.read_bytes())
        for i, mesh in enumerate(doc["meshes"]):
            key = mesh["name"].removeprefix("CC")
            if key not in keys:
                continue
            assert key not in seen and mesh["name"] == ref["meshes"][i]["name"], key
            seen.add(key)
            attr, idx = arrays(doc, buf, i)
            raw = (GAME / "CuaHam16B" / (key + ".mesh")).read_bytes()
            assert raw == (content / "CuaHam16B" / (key + ".mesh")).read_bytes(), key
            assert raw[:13] == b"version 2.00\n"
            nv, nf = struct.unpack_from("<II", raw, 17)
            assert len(raw) == 25 + nv * 40 + nf * 12
            rgba = np.ndarray((nv, 40), "u1", raw, 25)[:, 36:]
            triangles = np.ndarray((nf, 3), "<u4", raw, 25 + nv * 40)
            assert np.array_equal(idx, triangles) and np.array_equal(attr["COLOR_0"], rgba), key
            assert np.all(rgba[:, 3] == 255)
            vertices += nv
            faces += nf
            if key in assets:
                before, old_idx = arrays(ref, data, i)
                old = palette(before["COLOR_0"][old_idx])
                now = palette(rgba[triangles])
                assert now <= old, key
                if now != old:
                    lost[key] = len(old - now)
                if key.startswith(("WCrop", "VPlaza")) or "_093_" in assets[key]:
                    group = key if "_093_" not in assets[key] else "shelter"
                    item = priority.setdefault(group, dict(meshes=0, faces=0, colors=set()))
                    item["meshes"] += 1
                    item["faces"] += nf
                    item["colors"].update(now)
                    assert old == now, key
                    if key.startswith(("WCrop", "VPlaza")):
                        assert np.array_equal(before["COLOR_0"][old_idx], rgba[triangles]), key
    assert seen == keys, sorted(keys - seen)[:10]
    for item in priority.values():
        item["colors"] = len(item["colors"])
    assert set(priority) == {"shelter", "WCrop0", "WCrop1", "VPlaza000"}
    return dict(installed=len(seen), source04W=len(assets), groundB=len(land["entries"]),
                vertices=vertices, triangles=faces, missingColors=lost, priority=priority)


if __name__ == "__main__":
    print(json.dumps(inspect(Path(sys.argv[1])), indent=2))

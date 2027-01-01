"""Compare model envelopes and triangle centroids in plan space and the local Studio assembly."""
import json
import struct
import sys

import numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation

from terrain import ROOT, OUT, QH, BASE, read

sys.path.insert(0, str(ROOT / "tools/quy-hoach-16"))
from meshes import unpack, arrays


def compare(doc, data, scene, i, source):
    node = doc["nodes"][i]
    info = scene["layout"][i]
    assert node["extras"]["id"] == info["id"]
    assert not any(slot[0] == i and slot[3] for slot in scene["slots"])
    attrs, faces = arrays(doc, data, node["mesh"])
    rotation = Rotation.from_quat(node["rotation"])
    plan = rotation.apply(attrs["POSITION"]) + node["translation"]
    reference = plan[faces].mean(1)
    parts, centers = [], []
    for key, idx, x, y, z, *size in scene["visual"]:
        if idx != i:
            continue
        buf = (OUT / f"CuaHam16B/{key}.mesh").read_bytes()
        assert buf[:13] == b"version 2.00\n"
        nv, nf = struct.unpack_from("<II", buf, 17)
        assert len(buf) == 25 + nv * 40 + nf * 12
        points = np.ndarray((nv, 10), "<f4", buf, 25)[:, :3] + [x, y, z]
        assert np.allclose(np.maximum(.01, np.ptp(points, axis=0)), size, atol=.002)
        tri = np.ndarray((nf, 3), "<u4", buf, 25 + nv * 40)
        parts.append(points)
        centers.append(points[tri].mean(1))
    mesh = np.concatenate(parts)
    studio = np.concatenate(centers)
    lo, hi = mesh.min(0), mesh.max(0)
    assert np.allclose(lo, plan.min(0), atol=.002) and np.allclose(hi, plan.max(0), atol=.002)

    def distances(source, dest):
        d = cKDTree(dest).query(source, workers=4)[0]
        return dict(over002Stud=int((d > .002).sum()), maxStud=float(d.max()))

    forward = distances(reference, studio)
    back = distances(studio, reference)
    source_check = {}
    if i in (95, 96):
        # These two buildings use the repaired 04M parts in 04W.
        src, raw = source
        obj = src["nodes"][i]
        vertices, indices = arrays(src, raw, obj["mesh"])
        ref = Rotation.from_quat(obj["rotation"]).apply(vertices["POSITION"]) + obj["translation"]
        original = ref[indices].mean(1)
        source_check = dict(sourceFaces=len(indices), originalToStudio=distances(original, studio),
                            studioToOriginal=distances(studio, original))
    else:
        source_check = dict(replaced04N=sum(k.startswith("N") and j == i for k, j, *_ in scene["visual"]),
                            glassParts=sum(item[0] == "Glass" for item in scene["extras"]))
    return dict(source04M=source_check, model=info["model"], index=i, parts=len(parts), minXYZ=lo.tolist(), maxXYZ=hi.tolist(),
                planFaces=len(reference), studioFaces=len(studio), planToStudio=forward, studioToPlan=back)


if __name__ == "__main__":
    scene = read(OUT / "scene.json")
    doc, data = unpack((QH / "Can-cu-16B.glb").read_bytes())
    source = unpack((BASE / 'assets/export/environment/prop_04m/Can-Cu-04M.glb').read_bytes())
    report = [compare(doc, data, scene, i, source) for i in (95, 96, 93)]
    print(json.dumps(report, indent=2))
    (OUT / "clusters.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf8")

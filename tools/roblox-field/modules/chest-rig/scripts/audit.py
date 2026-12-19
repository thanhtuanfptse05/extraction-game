"""Check fabric relief on both axes using triangles from the reimported FBX."""

from mathutils.bvhtree import BVHTree
from pathlib import Path
import json, sys
import bpy
import numpy as np


def tree(xyz):
    return BVHTree.FromPolygons(
        xyz.reshape((-1, 3)).tolist(),
        np.arange(xyz.size // 3).reshape(-1, 3).tolist(),
        all_triangles=True,
    )


def check(root, cache):
    for item in sorted(cache.glob("T*.json")):
        m = json.loads(item.read_text())
        xyz = np.load(item.with_suffix(".npz"))["pos"]
        bpy.ops.wm.open_mainfile(
            filepath=str(root / m["path"] / "chest_rig.blend"),
            load_ui=False,
            use_scripts=False,
        )
        start = 0
        nodes = {}
        relief = []
        for name, count in m["nodes"].items():
            obj = bpy.data.objects[name]
            blk = xyz[start : start + count]
            start += count
            mesh = obj.data
            index = np.array([list(t.vertices) for t in mesh.loop_triangles])
            assert len(blk) == len(index)
            nodes[name] = tree(blk)
            for group in obj.vertex_groups:
                if group.name not in (
                    "Closed pocket",
                    "Open magazine pocket",
                    "Tool pocket",
                    "Radio sleeve",
                    "Side bag",
                    "Main compartment",
                    "Marker sleeve",
                    "Lower bag",
                    "Utility bag",
                    "Mag sleeve",
                ):
                    continue
                ids = [
                    v.index for v in mesh.vertices if v.groups[0].group == group.index
                ]
                # Each soft body has seven rings of nine vertices. Verify the FBX face order against the BLEND first.
                assert len(ids) % 63 == 0
                for i in range(0, len(ids), 63):
                    tris = blk[np.isin(index[:, 0], ids[i : i + 63])]
                    assert len(tris) == 122
                    T = tree(tris)
                    center = (tris.max((0, 1)) + tris.min((0, 1))) * 0.5
                    width, _, height = np.ptp(tris.reshape(-1, 3), axis=0)

                    def depth(x, z):
                        hit = T.ray_cast(
                            (center[0] + x, -2.0, center[2] + z), (0, 1, 0)
                        )[0]
                        return -hit[1]

                    mid = depth(0, 0)
                    for dx, dz in [(0.345 * width, 0), (0, 0.345 * height)]:
                        offset = mid - 0.5 * (depth(dx, dz) + depth(-dx, -dz))
                        assert offset > 0.003, (m["code"], group.name, offset)
                        relief.append(offset)
        assert start == len(xyz)
        if "UtilityDrop" in nodes:
            assert nodes["ChestRig"].overlap(nodes["UtilityDrop"]), m["code"]
        print(
            m["code"],
            len(relief) // 2,
            "pockets. Smallest bulge in studs",
            round(min(relief), 5),
            flush=True,
        )


if __name__ == "__main__":
    check(Path(sys.argv[-2]), Path(sys.argv[-1]))

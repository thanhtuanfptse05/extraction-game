"""Round trip with no image search. Report mesh, pivot and scale parity per file."""

import json
import tempfile
from pathlib import Path

import bmesh
import bpy
from catalog import folder
from mathutils.bvhtree import BVHTree


def components(bm):
    left = set(bm.verts)
    while left:
        first = left.pop()
        stack = [first]
        part = []
        while stack:
            v = stack.pop()
            part.append(v)
            for edge in v.link_edges:
                q = edge.other_vert(v)
                if q in left:
                    left.remove(q)
                    stack.append(q)
        yield part


def inspect(n, style, atlas, blend):
    bpy.context.view_layer.update()
    root = bpy.context.scene.objects[folder(n)]
    assert root.parent is None and root.matrix_world.translation.length < 1e-5
    assert root["LabelStyle"] == (style if n == 5 else "standard")
    assert abs(root["MetresPerStud"] - 0.28) < 1e-5
    expected = {
        "Body",
        ("Front" if n in (10, 14) else "Door" if n in (12, 13) else "Zipper" if n in (11, 15) else "Lid"),
    }
    if n == 9:
        expected.add("Bail")
    assert {o.name for o in root.children} == expected
    stats = {}
    bounds = []
    for obj in root.children:
        geo = obj.data
        assert obj.type == "MESH" and len(geo.uv_layers) == 1 and len(geo.materials) == 1
        assert obj.matrix_world.determinant() > 0
        pts = [obj.matrix_world @ v.co for v in geo.vertices]
        bounds.extend(pts)
        tex = next(node.image for node in geo.materials[0].node_tree.nodes if node.type == "TEX_IMAGE")
        assert list(tex.size) == [1024, 1024]
        if blend:
            assert tex.packed_file and bytes(tex.packed_file.data) == atlas
        uv = [q.uv.copy() for q in geo.uv_layers.active.data]
        assert all(0 <= v <= 1 for pair in uv for v in pair)
        bad_uv = 0
        for f in geo.polygons:
            a, b, c = (uv[j] for j in f.loop_indices)
            if abs((b - a).cross(c - a)) < 1e-13:
                bad_uv += 1
        bm = bmesh.new()
        bm.from_mesh(geo)
        assert all(e.is_manifold and e.is_contiguous for e in bm.edges)
        assert bm.calc_volume(signed=True) > 0
        issues = []
        for index, part in enumerate(components(bm)):
            solids = list({face for vert in part for face in vert.link_faces})
            tree = BVHTree.FromPolygons(
                pts, [[v.index for v in f.verts] for f in solids], all_triangles=True
            )
            if any(
                i < j and not set(solids[i].verts).intersection(solids[j].verts)
                for i, j in tree.overlap(tree)
            ):
                issues.append((index, len(part)))
        if n in (11, 15) and obj.name == "Body":
            shell = max(components(bm), key=len)
            half = max(abs(pts[v.index].x) for v in shell)
            mid = [pts[v.index] for v in shell if abs(pts[v.index].x) < 0.08 * half]
            outer = [pts[v.index] for v in shell if abs(pts[v.index].x) > 0.97 * half]

            def extent(rows, k):
                return max(v[k] for v in rows) - min(v[k] for v in rows)

            assert all(extent(mid, k) > extent(outer, k) for k in (1, 2))
        bm.free()
        count = len(geo.loop_triangles)
        degenerate = sum(t.area <= 1e-13 for t in geo.loop_triangles)
        assert not (bad_uv or degenerate or issues), (n, obj.name, bad_uv, degenerate, issues)
        assert 0 < count < 10000
        stats[obj.name] = (
            count,
            tuple(map(min, zip(*pts))) + tuple(map(max, zip(*pts))) + tuple(obj.matrix_world.translation),
            sorted((v.x, v.y) for v in uv),
        )
    assert abs(min(p.z for p in bounds)) < 0.00001
    dims = [round((max(k) - min(k)) / 0.28, 4) for k in zip(*bounds)]
    return stats, {
        "id": folder(n),
        "triangles": sum(row[0] for row in stats.values()),
        "parts": {k: v[0] for k, v in stats.items()},
        "sizeStuds": dims,
        "floor": round(min(p.z for p in bounds), 6),
        "style": root["LabelStyle"],
    }


def check(n, dest, style):
    texture = (dest / "atlas.png").read_bytes()
    file = dest / "container.fbx"
    assert texture in file.read_bytes()
    bpy.ops.wm.open_mainfile(filepath=str(dest / "container.blend"), load_ui=False, use_scripts=False)
    original, _ = inspect(n, style, texture, True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with tempfile.TemporaryDirectory() as temp:
        isolated = Path(temp) / file.name
        isolated.write_bytes(file.read_bytes())
        bpy.ops.import_scene.fbx(filepath=str(isolated), use_image_search=False, use_custom_props=True)
        result, report = inspect(n, style, texture, False)
        for name, (count, coords, uv) in original.items():
            t, v, u = result[name]
            assert count == t and max(abs(a - b) for a, b in zip(coords, v)) < 0.00001
            assert len(uv) == len(u) and all(
                abs(a - x) + abs(b - y) < 0.00003 for (a, b), (x, y) in zip(uv, u)
            )
    print("VERIFIED", json.dumps(report), flush=True)

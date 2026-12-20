import bpy, bmesh, sys
from pathlib import Path
from mathutils.bvhtree import BVHTree


def inspect(ob):
    m = ob.data
    bm = bmesh.new()
    bm.from_mesh(m)
    bm.verts.ensure_lookup_table()
    px = [ob.matrix_world @ v.co for v in m.vertices]
    parts = []
    todo = set(bm.verts)
    labels = []
    msgs = []
    while todo:
        v = todo.pop()
        vs = [v]
        for x in vs:
            for edge in x.link_edges:
                y = edge.other_vert(x)
                if y in todo:
                    vs.append(y)
                    todo.remove(y)
        idx = {u.index: i for i, u in enumerate(vs)}
        labels.append(ob.vertex_groups[m.vertices[v.index].groups[0].group].name)
        tris = [[idx[b.index] for b in f.verts] for f in set(f for x in vs for f in x.link_faces)]
        tree = BVHTree.FromPolygons([px[u.index] for u in vs], tris, all_triangles=True, epsilon=0.000001)
        pairs = [(a, b) for a, b in tree.overlap(tree) if a < b and not set(tris[a]).intersection(tris[b])]
        if pairs:
            msgs.append("folded: " + labels[-1])
        parts.append(tree)
    bm.free()
    todo = set(range(len(parts)))
    components = []
    while todo:
        stack = [todo.pop()]
        for j in stack:
            for i in list(todo):
                if parts[j].overlap(parts[i]):
                    todo.remove(i)
                    stack.append(i)
        components.append(stack)
    if len(components) > 1:
        for c in sorted(components, key=len)[:-1]:
            msgs.append("loose: " + ",".join(sorted({labels[i] for i in c})))
    return sorted(set(msgs))


root = Path(sys.argv[-1])
files = sorted(root.rglob("*.blend"))
if not files:
    raise ValueError("No BLEND files found")
errors = 0
for f in files:
    bpy.ops.wm.open_mainfile(filepath=str(f), load_ui=False, use_scripts=False)
    for ob in bpy.context.scene.objects:
        if ob.type == "MESH":
            bad = inspect(ob)
            if bad:
                errors += 1
                print("PROBLEM", f.parent.name, ob.name, bad, flush=True)


if errors:
    raise ValueError(f"{errors} meshes need repair")
print(f"Checked {len(files)} BLEND files")

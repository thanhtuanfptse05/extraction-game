"""Review the FBX in isolation. Blender -b -P review.py -- <library> <report folder> [--skip-images]"""

from pathlib import Path
import sys, argparse, json, math
import bpy
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import generate, catalog, vol2


def audit(mesh):
    mesh.calc_loop_triangles()
    tris = [tuple(t.vertices) for t in mesh.loop_triangles]
    tree = BVHTree.FromPolygons([v.co for v in mesh.vertices], tris, all_triangles=True)
    for a, b in tree.overlap(tree):
        assert set(tris[a]).intersection(tris[b]), f"Self-intersection within {mesh.name}, {a}/{b}"
    assert len(set(tuple(sorted(t)) for t in tris)) == len(tris)
    assert max(len(f.vertices) for f in mesh.polygons) <= 4


def turntable(ob, path):
    # Four linked instances for one render. Each is centred on its own projected bounds.
    R = Matrix.Rotation
    models = []
    scene = bpy.context.scene
    for j, (angle, el) in enumerate([(0, 90), (0, 0), (-90, 0), (-166, 9)]):
        obj = ob.copy()
        scene.collection.objects.link(obj)
        mat = R(math.radians(-el), 4, "X") @ R(math.radians(angle), 4, "Z") @ ob.matrix_world
        # The visible side in the catalogue is -X in Blender. Rotate it to +Y.
        pts = [mat @ v.co for v in obj.data.vertices]
        mid = Vector([(max(p[i] for p in pts) + min(p[i] for p in pts)) * 0.5 for i in range(3)])
        mat.translation += Vector(((1.5 - j) * 3.22, 0, 3.1)) - mid
        obj.matrix_world = mat
        models.append(obj)
    bpy.data.objects.remove(ob, do_unlink=True)
    bpy.context.view_layer.update()
    catalog.photo(models, 0, 0, 384, 5)
    scene.camera.data.ortho_scale = 12.88
    scene.camera.location = (0, 12, 3.1)
    scene.render.resolution_x = 1536
    scene.render.resolution_y = 384
    for o in bpy.data.collections["Studio"].objects:
        if o.type == "LIGHT":
            o.data.size *= 1.75
            o.data.energy *= 1.36
        if o.type == "MESH":
            o.hide_render = True
    catalog.render(path)


def inspect(folder, output, render=True):
    output.mkdir(exist_ok=True, parents=True)
    generate.empty()
    bpy.ops.wm.open_mainfile(filepath=str(folder / "backpack.blend"))
    recipe = json.loads(bpy.context.scene["Field backpack"])
    parts = list(bpy.data.collections["LOW"].objects)
    for obj in parts:
        audit(obj.data)
    generate.empty()
    bpy.ops.import_scene.fbx(
        filepath=str(folder / "backpack.fbx"), global_scale=1 / 0.28, use_image_search=False
    )
    ob = bpy.data.objects["Backpack"]
    me = ob.data
    me.calc_loop_triangles()
    uv = me.uv_layers.active.data
    area = []
    for tri in me.loop_triangles:
        a, b, c = (uv[j].uv.copy() for j in tri.loops)
        area.append(abs((b - a).cross(c - a)))
    coords = np.asarray([tuple(ob.matrix_world @ v.co) for v in me.vertices])
    lo = coords.min(0)
    hi = coords.max(0)
    # Blender (-X, Z, Y) is the avatar's right, up, back frame.
    off = (np.array(generate.POSE) - (lo + hi) * 0.5) * [-1, 1, 1]
    result = dict(
        folder=folder.name,
        recipe=recipe,
        parts=len(parts),
        triangles=len(me.loop_triangles),
        vertices=len(me.vertices),
        zero_uv=sum(int(x < 1e-13) for x in area),
        sizeXYZ_stud=(hi - lo)[[0, 2, 1]].round(6).tolist(),
        attachmentXYZ_from_bounds=off[[0, 2, 1]].round(6).tolist(),
    )
    print("REVIEW", result, flush=True)
    if render:
        turntable(ob, output / (folder.name + ".png"))
    (output / (folder.name + ".json")).write_text(json.dumps(result, indent=2), encoding="utf8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("library", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--skip-images", action="store_true")
    parser.add_argument("--model", default="vol2")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1 :])
    for i in (vol2.registry() if args.model == "vol2" else map(int, args.model.split(","))):
        folder = next(args.library.resolve().glob(f"{i:02}_*/backpack.fbx")).parent
        inspect(folder, args.out.resolve(), not args.skip_images)

"""Blender 5.3 • tactical backpacks, deterministic construction and validation."""

import bpy, bmesh, sys, json, argparse, tempfile
from pathlib import Path
import numpy as np

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import harness, shape, light, patrol, expedition, fabric, catalog, vol2

PACKS = {
    1: ("Stingray", 8, 19, 6, light.stingray),
    2: ("Sidewinder", 12, 17, 6, light.sidewinder),
    3: ("SandFox", 20, 25, 7, light.sandfox),
    4: ("Nomad", 28, 21, 9, patrol.nomad),
    5: ("Raptor", 35, 22, 8, patrol.raptor),
    7: ("Grizzly", 65, 22, 9, expedition.grizzly),
    8: ("Mammoth", 80, 21, 8, expedition.mammoth),
    9: ("Behemoth", 100, 29, 7, expedition.behemoth),
}
PACKS.update(vol2.registry())
MARK = "BodyBackAttachment"
POSE = (0, 0.5, 3.2)


def empty():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0


def signed(parts, folder, packed=True):
    coords = []
    tris = 0
    uvs = []
    data = (folder / "palette.png").read_bytes()
    seen = set()
    for ob in parts:
        me = ob.data
        assert len(me.materials) == 1, ob.name
        material = me.materials[0]
        if material not in seen:
            bs = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
            im = bs.inputs["Base Color"].links[0].from_node.image
            assert tuple(im.size) == (1024, 1024)
            if packed:
                assert im.packed_file and im.packed_file.data == data, "Atlas bytes differ"
            seen.add(material)
        assert me.uv_layers.active, ob.name
        uv = np.empty(len(me.loops) * 2, dtype=np.float32)
        me.uv_layers.active.data.foreach_get("uv", uv)
        assert uv.min() >= -0.00001 and uv.max() <= 1.00001, (ob.name, uv.min(), uv.max())
        uvs.append(uv.reshape((-1, 2)))
        me.calc_loop_triangles()
        assert all(t.area > 1e-10 for t in me.loop_triangles), "Zero-area face in " + ob.name
        tris += len(me.loop_triangles)
        bm = bmesh.new()
        bm.from_mesh(me)
        assert all(e.is_manifold and e.is_contiguous for e in bm.edges), "Open edge in " + ob.name
        assert bm.calc_volume(signed=True) > 0, "Normals in " + ob.name
        bm.free()
        coords.extend([tuple(ob.matrix_world @ v.co) for v in me.vertices])
    pts = np.asarray(coords)
    assert np.isfinite(pts).all()
    uv = np.concatenate(uvs)
    return tris, np.sort(pts, axis=0), np.array([uv.min(0), uv.max(0)])


def contact(parts):
    """Flood-fill intersecting closed shells to catch floating closures or webbing."""
    from mathutils.bvhtree import BVHTree

    graphs = [
        BVHTree.FromPolygons(
            [ob.matrix_world @ v.co for v in ob.data.vertices],
            [p.vertices[:] for p in ob.data.polygons],
            epsilon=0.0001,
        )
        for ob in parts
    ]
    remaining = set(range(1, len(parts)))
    stack = [0]
    while stack and remaining:
        j = stack.pop()
        near = [k for k in remaining if graphs[j].overlap(graphs[k])]
        remaining.difference_update(near)
        stack.extend(near)
    if remaining:
        raise ValueError("Detached section: " + ", ".join(parts[j].name for j in sorted(remaining)))


def check(folder, recipe, render=False, size=1024, samples=10):
    empty()
    bpy.ops.wm.open_mainfile(filepath=str(folder / "backpack.blend"))
    assert json.loads(bpy.context.scene["Field backpack"]) == recipe
    parts = list(bpy.data.collections["LOW"].objects)
    assert all(x.type == "MESH" for x in parts)
    assert np.allclose(bpy.data.objects[MARK].location, POSE)
    base = signed(parts, folder)
    assert base[0] <= 4000, f"Triangle limit exceeded: {base[0]}"
    contact(parts)
    empty()
    bpy.ops.import_scene.fbx(
        filepath=str(folder / "backpack.fbx"),
        global_scale=1 / 0.28,
        use_image_search=False,
        use_custom_props=True,
    )
    items = bpy.context.scene.objects
    assert len(items) == 2 and items[MARK].type == "EMPTY" and items["Backpack"].type == "MESH"
    assert np.allclose(items[MARK].matrix_world.translation, POSE, atol=0.00005)
    ob = items["Backpack"]
    stat = signed([ob], folder)
    assert (
        base[0] == stat[0]
        and np.allclose(base[1], stat[1], atol=0.00004)
        and np.allclose(base[2], stat[2], atol=0.00004)
    )
    if render:
        catalog.photo([ob], *recipe["angle"], size, samples)
        catalog.render(folder / "preview.png")
    if size:
        preview = bpy.data.images.load(str(folder / "preview.png"), check_existing=False)
        assert tuple(preview.size) == (size, size) and preview.has_data
    print(
        "CHECK",
        recipe["name"],
        len(parts),
        "parts",
        stat[0],
        "triangles",
        len(stat[1]),
        "verts",
        np.round(np.ptp(stat[1], axis=0), 3),
        flush=True,
    )


def build(folder, recipe, func, size, samples):
    empty()
    mat = fabric.create(recipe["index"], folder, recipe["seed"])
    low = bpy.data.collections.new("LOW")
    sc = bpy.context.scene
    sc.collection.children.link(low)
    shape.start(low, mat)
    shape.VOLUME = recipe["version"]==2
    func()
    if harness.WORN:
        harness.fit_clearance()
    width = {4: 0.944, 5: 0.911, 7: 0.944}.get(recipe["index"], 1)
    if width != 1:
        for ob in low.objects:
            if harness.WORN and ob.name.split(" •")[0] in ("Sternum", "Hip", "Shoulder"):
                continue
            for v in ob.data.vertices:
                v.co.x *= width
            ob.data.update()
    if shape.VOLUME:
        from volume import inflate
        inflate(list(low.objects),recipe["index"])
    marker = bpy.data.objects.new(MARK, None)
    sc.collection.objects.link(marker)
    marker.empty_display_type = "ARROWS"
    marker.empty_display_size = 0.13
    marker.location = POSE
    marker["R15 body part"] = "UpperTorso"
    sc["Field backpack"] = json.dumps(recipe, sort_keys=True)
    sc["Units"] = "1 BU = 1 stud | FBX 0.28 m/stud | back +Y"
    parts = list(low.objects)
    bpy.context.view_layer.update()
    catalog.photo(parts, *recipe["angle"], size or 1024, samples)
    sc.render.filepath = "//preview.png"
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.origin_set(type="ORIGIN_GEOMETRY", center="BOUNDS")
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.wm.save_as_mainfile(
        filepath=str(folder / "backpack.blend"), relative_remap=False, compress=True
    )
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    obj = bpy.context.active_object
    obj.name = "Backpack"
    obj.data.name = recipe["name"]
    obj["R15 body part"] = "UpperTorso"
    obj["Pack"] = recipe["name"]
    sc.cursor.location = POSE
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    marker.select_set(True)
    from io_scene_fbx import export_fbx_bin

    old = export_fbx_bin._gen_vid_path
    try:
        export_fbx_bin._gen_vid_path = lambda *_: ("palette.png", "palette.png")
        bpy.ops.export_scene.fbx(
            filepath=str(folder / "backpack.fbx"),
            use_selection=True,
            object_types={"MESH", "EMPTY"},
            axis_forward="Z",
            axis_up="Y",
            use_triangles=True,
            global_scale=0.28,
            apply_scale_options="FBX_SCALE_UNITS",
            path_mode="COPY",
            embed_textures=True,
            use_custom_props=True,
            bake_anim=False,
            add_leaf_bones=False,
        )
    finally:
        export_fbx_bin._gen_vid_path = old
    check(folder, recipe, bool(size), size, samples)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--model", default="all")
    ap.add_argument("--verify-only", action="store_true")
    ap.add_argument("--flat", action="store_true",help="Reproduce the original version 1 profile")
    ap.add_argument("--worn", action="store_true")
    ap.add_argument("--draft", action="store_true")
    ap.add_argument(
        "--mesh-only", action="store_true", help="Skip catalog rendering for a separate fit test"
    )
    args = ap.parse_args(sys.argv[sys.argv.index("--") + 1 :])
    harness.WORN = args.worn
    root = args.out.resolve()
    size, samples = (448, 4) if args.draft else (1024, 5)
    if args.mesh_only:
        size = 0
    choices = args.model.lower().replace(" ", "").split(",")
    registry = {tag: i for i, (n, *_) in PACKS.items() for tag in (str(i), f"{i:02}", n.lower())}
    if choices == ["vol2"]:
        ids = sorted(vol2.registry())
    elif choices == ["vol1"]:
        ids = sorted(set(PACKS) - set(vol2.registry()))
    elif choices == ["all"]:
        ids = sorted(PACKS)
    else:
        if any(c not in registry for c in choices):
            ap.error("Use all, vol1, vol2, 01..05, 07..24 or an active pack name")
        ids = sorted({registry[c] for c in choices})
    for i in ids:
        name, capacity, az, el, builder = PACKS[i]
        key = f"{i:02}_{name}_{capacity}L"
        recipe = dict(
            index=i, name=name, liters=capacity, angle=[az, el], seed=2600 + i, version=1 if args.flat else 2, worn=args.worn
        )
        target = root / key
        if args.verify_only or target.exists():
            check(target, recipe, False, size, samples)
            print("VERIFIED", target)
        else:
            root.mkdir(exist_ok=True, parents=True)
            with tempfile.TemporaryDirectory(dir=root, prefix=".field-") as tmp:
                folder = Path(tmp) / key
                folder.mkdir()
                build(folder, recipe, builder, size, samples)
                expected = {"palette.png", "backpack.fbx", "backpack.blend"}
                if size:
                    expected.add("preview.png")
                assert {f.name for f in folder.iterdir()} == expected
                folder.rename(target)
                print("CREATED", target, flush=True)


if __name__ == "__main__":
    main()

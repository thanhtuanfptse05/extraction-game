"""Blender process for loot. Re-open the saved source and inspect the isolated FBX."""

from pathlib import Path
import sys, tempfile, json, math

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy, bmesh
from mathutils import Vector as V
from loot_catalog import ITEMS
from loot_mesh import parts, uvmap, ART
from ammo_blender import reset, portable, studio


def bounds(points):
    columns = list(zip(*points))
    return V(map(min, columns)), V(map(max, columns))


def position(it):
    lo, hi = bounds(v for vs, *_ in parts.values() for v in vs)
    shift = V(((hi.x + lo.x) * 0.5, (hi.y + lo.y) * 0.5, lo.z))
    unit = 0.28 * it.span / max(hi - lo)
    return shift, unit


def create(it, folder, style, size):
    import loot_valuables, loot_materials

    reset()
    parts.clear()
    getattr(loot_valuables if it.code.startswith("V") else loot_materials, it.code)(style)
    # Small proportion adjustments after overlaying the projected outlines.
    for vs, *_ in parts.values():
        for p in vs:
            p.z *= {
                "V01": 1.084,
                "V02": 1.029,
                "V12": 1.16,
                "V13": 0.923,
                "M09": 1.17,
                "M06": 1.09,
                "M11": 1.07,
                "M10": 1.12,
                "M16": 0.91,
                "M17": 0.95,
            }.get(it.code, 1)
            if it.code == "V09":
                p.x *= 1.118
    shift, unit = position(it)
    sc = bpy.context.scene
    sc.unit_settings.system = "METRIC"
    low = bpy.data.collections.new("LOW")
    sc.collection.children.link(low)

    def link(name, geo=None, parent=None):
        ob = bpy.data.objects.new(name, geo)
        low.objects.link(ob)
        ob.parent = parent
        if not geo:
            ob.empty_display_size = 0.009
        return ob

    root = link(it.id)
    root["FieldId"] = it.code
    root["LabelStyle"] = style
    root["RigType"] = "R15"
    root["Socket"] = "RightGripAttachment"
    grip = link("RightGripAttachment", parent=root)
    grip["BodyPart"] = "RightHand"
    lo, hi = bounds(v for vs, *_ in parts.values() for v in vs)
    grip.location = (0, (lo.y - shift.y) * unit, (hi.z - lo.z) * 0.48 * unit)
    atlas = bpy.data.images.load(str(folder / "palette.png"))
    atlas.pack()
    atlas.filepath = "//palette.png"
    mat = bpy.data.materials.new(it.id + "_Atlas")
    nt = mat.node_tree
    bs = nt.nodes.get("Principled BSDF")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = atlas
    tex.location = (-530, 270)
    nt.links.new(tex.outputs[0], bs.inputs["Base Color"])
    metal, rough = (
        (0.64, 0.28)
        if it.code in "V02 V03 V04 V05 M01 M02 M03 M04 M10 M11 M12 M16".split()
        else ((0.02, 0.68) if it.code in ["M13", "M14", "M15", "M18", "V15"] else (0.21, 0.4))
    )
    if it.code in ("M10", "M11"):
        metal, rough = 0.47, 0.49
    if it.code in ("V13", "V14"):
        metal, rough = 0.15, 0.22
    bs.inputs["Metallic"].default_value = metal
    bs.inputs["Roughness"].default_value = rough
    for key, (vs, fs, cs, us) in parts.items():
        geo = bpy.data.meshes.new(key)
        geo.from_pydata([(v - shift) * unit for v in vs], [], fs)
        geo.update()
        ob = link(key, geo, root)
        geo.materials.append(mat)
        uv = geo.uv_layers.new(name="FieldAtlas")
        for face, c, coords in zip(geo.polygons, cs, us):
            if coords == None:
                a, b = sorted(range(3), key=lambda x: abs(face.normal[x]))[:2]
                pts = [vs[j] for j in face.vertices]
                x0 = min(p[a] for p in pts)
                x1 = max(p[a] for p in pts)
                y0 = min(p[b] for p in pts)
                y1 = max(p[b] for p in pts)
                coords = [((p[a] - x0) / max(1e-8, x1 - x0), (p[b] - y0) / max(1e-8, y1 - y0)) for p in pts]
            for j, (u, v) in zip(face.loop_indices, coords):
                uv.data[j].uv = uvmap(c, u, v)
        bm = bmesh.new()
        bm.from_mesh(geo)
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        # A component with narrow through holes can be oriented inward by the
        # normal solver. Pick the exterior independently for each closed shell.
        todo = set(bm.faces)
        while todo:
            chunk = [todo.pop()]
            volume = 0.0
            for poly in chunk:
                vs0 = [v.co for v in poly.verts]
                volume += sum(vs0[0].dot(vs0[i].cross(vs0[i + 1])) for i in range(1, len(vs0) - 1))
                for e in poly.edges:
                    for neighbor in e.link_faces:
                        if neighbor in todo:
                            todo.remove(neighbor)
                            chunk.append(neighbor)
            if volume < 0:
                bmesh.ops.reverse_faces(bm, faces=chunk)
        bm.to_mesh(geo)
        bm.free()
        geo.update()
    bpy.context.view_layer.update()
    studio("//" + it.id + ".png", size, math.radians(it.az), math.radians(it.el), False)
    for light in bpy.data.lights:
        light.energy *= 0.54
    bpy.ops.wm.save_as_mainfile(
        filepath=str(folder / (it.id + ".blend")), relative_remap=False, compress=True
    )
    for ob in low.objects:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = root
    file = folder / (it.id + ".fbx")
    bpy.ops.export_scene.fbx(
        filepath=str(file),
        use_selection=True,
        object_types={"MESH", "EMPTY"},
        mesh_smooth_type="FACE",
        use_triangles=True,
        add_leaf_bones=False,
        axis_forward="-Z",
        axis_up="Y",
        apply_scale_options="FBX_SCALE_UNITS",
        apply_unit_scale=True,
        bake_anim=False,
        path_mode="COPY",
        embed_textures=True,
        use_custom_props=True,
    )
    portable(file)


def audit(it, style, tex, blend):
    bpy.context.view_layer.update()
    obs = bpy.context.scene.objects
    root = obs[it.id]
    grip = obs["RightGripAttachment"]
    assert root["FieldId"] == it.code and root["LabelStyle"] == style and grip.parent == root
    pts = []
    info = {"Grip": (0, list(grip.matrix_world.translation), set())}
    for o in obs:
        if o.type != "MESH" or o.parent != root:
            assert blend or o in (root, grip), o.name
            continue
        g = o.data
        bm = bmesh.new()
        bm.from_mesh(g)
        assert all(e.is_manifold and e.is_contiguous for e in bm.edges), o.name
        assert bm.calc_volume(signed=True) > 0, o.name
        bm.free()
        assert all(f.area > 1e-14 for f in g.loop_triangles), (o.name, min(f.area for f in g.loop_triangles))
        assert len(g.uv_layers) == 1 and len(g.materials) == 1
        img = next(n.image for n in g.materials[0].node_tree.nodes if n.type == "TEX_IMAGE")
        assert list(img.size) == [1024, 1024]
        if blend:
            assert img.packed_file and bytes(img.packed_file.data) == tex
        coords = [o.matrix_world @ v.co for v in g.vertices]
        pts.extend(coords)
        a, b = bounds(coords)
        uv = {(round(q.uv.x, 5), round(q.uv.y, 5)) for q in g.uv_layers.active.data}
        assert all(0 <= v <= 1 for t in uv for v in t)
        info[o.name] = (len(g.loop_triangles), list(a) + list(b), uv)
    a, b = bounds(pts)
    n = sum(t[0] for t in info.values())
    assert abs(a.z) < 0.00001 and abs(max(b - a) / 0.28 - it.span) < 0.0001
    assert 10 < n < 20000, (it.id, n)
    return info, dict(
        id=it.id,
        style=style,
        meshes=len(info) - 1,
        triangles=n,
        studs=[round(v / 0.28, 5) for v in b - a],
        camera=[it.az, it.el],
        blender=bpy.app.version_string,
    )


def verify(it, folder, style, size):
    file = folder / (it.id + ".fbx")
    tex = (folder / "palette.png").read_bytes()
    assert tex in file.read_bytes()
    bpy.ops.wm.open_mainfile(filepath=str(file.with_suffix(".blend")), load_ui=False, use_scripts=False)
    orig, _ = audit(it, style, tex, True)
    reset()
    with tempfile.TemporaryDirectory() as tmp:
        single = Path(tmp) / file.name
        single.write_bytes(file.read_bytes())
        bpy.ops.import_scene.fbx(filepath=str(single), use_image_search=False, use_custom_props=True)
        check, result = audit(it, style, tex, False)
        assert orig.keys() == check.keys()
        for key, (t, box, u) in orig.items():
            t2, box2, u2 = check[key]
            assert t == t2 and max(abs(i - j) for i, j in zip(box, box2)) < 0.00001, key
            for x, y in u - u2:
                assert any(
                    (round(x + a * 0.00001, 5), round(y + b * 0.00001, 5)) in u2
                    for a in (-1, 0, 1)
                    for b in (-1, 0, 1)
                ), key
        if size:
            studio(file.with_suffix(".png"), size, math.radians(it.az), math.radians(it.el), False)
            for light in bpy.data.lights:
                light.energy *= 0.54
            if it.code.startswith("M"):
                bpy.context.scene.cycles.samples = 5
            bpy.ops.render.render(write_still=True)
        print("VERIFIED", json.dumps(result), flush=True)
        return result


if __name__ == "__main__":
    dest, ids, style, size, report = sys.argv[sys.argv.index("--") + 1 :]
    out = []
    for it in ITEMS:
        if it.code not in ids.split(","):
            continue
        print("BUILD", it.id, flush=True)
        folder = Path(dest) / it.folder / it.id
        variant = style if it.code.startswith("V") else "symbols"
        if int(size):
            create(it, folder, variant, int(size))
        out.append(verify(it, folder, variant, int(size)))
    Path(report).write_text(json.dumps(out, indent=2), encoding="utf8")

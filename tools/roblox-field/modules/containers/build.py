"""Blender 5.3 geometry, atlas projection, portable FBX and product views."""

import sys
from math import cos, radians, sin
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from cases import ammo, cooler, field_case, toolbox, wooden
from catalog import MODELS, TILES, folder
from forms import Parts


def make_part(name, data, root, material, scale):
    pivot, solids = data
    points, faces, uvs = [], [], []
    for verts, polys, tile, marks, coords in solids:
        start = len(points)
        points.extend((Vector(p) - Vector(pivot)) * scale for p in verts)
        local = coords or verts
        lo = [min(q[k] for q in local) for k in range(3)]
        span = [max(q[k] for q in local) - lo[k] for k in range(3)]
        for face in polys:
            faces.append(tuple(start + i for i in face))
            a, b, c = [Vector(local[i]) for i in face[:3]]
            normal = (b - a).cross(c - a)
            axis = max(range(3), key=lambda k: abs(normal[k]))
            i, j = [(1, 2), (0, 2), (0, 1)][axis]
            side = (("left", "right"), ("front", "back"), ("bottom", "top"))[axis][normal[axis] > 0]
            paint = marks.get(side, tile) if abs(normal.normalized()[axis]) > 0.999 else tile
            if side == "front" and a.y > lo[1] + 0.0001:
                # Exclude the far inside wall of a hollow box from the front stencil.
                paint = tile
            x, y, s = TILES[paint]
            for idx in face:
                q = local[idx]
                u = (q[i] - lo[i]) / max(1e-7, span[i])
                v = (q[j] - lo[j]) / max(1e-7, span[j])
                uvs.append(((x + 4 + (s - 8) * u) / 1024, 1 - (y + 4 + (s - 8) * (1 - v)) / 1024))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(points, [], faces)
    uv = mesh.uv_layers.new(name="Atlas")
    for lp, coord in zip(uv.data, uvs):
        lp.uv = coord
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method="BEAUTY", ngon_method="BEAUTY")
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    mesh.materials.append(material)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    obj.parent = root
    obj.location = Vector(pivot) * scale
    return obj


def studio(p, px):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 12 if px >= 700 else 3
    sc.cycles.max_bounces = 2
    sc.cycles.use_denoising = True
    sc.render.resolution_x = sc.render.resolution_y = px
    sc.render.resolution_percentage = 100
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGB"
    sc.render.filepath = "//preview.png"
    sc.view_settings.view_transform = "Standard"
    sc.world = bpy.data.worlds.new("Sky")
    bg = sc.world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.91, 0.94, 1, 1)
    bg.inputs[1].default_value = 0.26
    coll = bpy.data.collections.new("Render only")
    sc.collection.children.link(coll)
    bpy.context.view_layer.update()
    verts = [o.matrix_world @ v.co for o in sc.objects if o.type == "MESH" for v in o.data.vertices]
    az, el = radians(p.az), radians(p.el)
    axis = Vector((-sin(az) * cos(el), -cos(az) * cos(el), sin(el)))
    rot = (-axis).to_track_quat("-Z", "Y")
    projected = [rot.inverted() @ q for q in verts]
    mi = Vector(min(q[i] for q in projected) for i in range(3))
    ma = Vector(max(q[i] for q in projected) for i in range(3))
    mid = rot @ ((mi + ma) * 0.5)
    size = max(ma.x - mi.x, ma.y - mi.y) * 1.16
    cam = bpy.data.objects.new("Product", bpy.data.cameras.new("Ortho"))
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = size
    cam.data.clip_start = 0.001
    cam.rotation_euler = rot.to_euler()
    cam.location = mid + axis * size * 3
    coll.objects.link(cam)
    sc.camera = cam
    for i, (xyz, pow, tint, r) in enumerate(
        [
            ((0.68, -1.2, 1.25), 33, (1, 0.95, 0.88), 1),
            ((-1, -0.3, 0.55), 5, (0.89, 0.93, 1), 1.25),
            ((-0.28, 0.8, 1.25), 13, (1, 0.98, 0.95), 0.75),
        ]
    ):
        light = bpy.data.lights.new("Panel" + str(i), "AREA")
        light.energy = pow * size**2
        light.size = r * size
        light.color = tint
        ob = bpy.data.objects.new(light.name, light)
        coll.objects.link(ob)
        ob.location = mid + Vector(xyz) * size
        ob.rotation_euler = (mid - ob.location).to_track_quat("-Z", "Y").to_euler()
    geo = bpy.data.meshes.new("Paper")
    geo.from_pydata([(-10, -10, 0), (10, -10, 0), (10, 10, 0), (-10, 10, 0)], [], [(0, 1, 2, 3)])
    back = bpy.data.objects.new("Backdrop", geo)
    coll.objects.link(back)
    back.location.z = -0.0002
    back.visible_glossy = back.visible_diffuse = back.visible_shadow = False
    mat = bpy.data.materials.new("Contact")
    geo.materials.append(mat)
    nt = mat.node_tree
    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.samples = 10
    ao.inputs["Distance"].default_value = size * 0.17
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.085, 0.073, 0.065, 1)
    ramp.color_ramp.elements[1].color = (1.025, 1.025, 1.025, 1)
    nt.links.new(ao.outputs["AO"], ramp.inputs[0])
    em = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(ramp.outputs[0], em.inputs[0])
    nt.links.new(em.outputs[0], nt.nodes["Material Output"].inputs[0])
    coll.hide_viewport = True
    sc.render.use_freestyle = True
    line = bpy.context.view_layer.freestyle_settings.linesets
    ls = line[0] if len(line) else line.new("Ink")
    ls.select_crease = False
    ls.select_border = True
    ls.select_silhouette = True
    ls.select_contour = True
    if not ls.linestyle:
        ls.linestyle = bpy.data.linestyles.new("Field ink")
    ls.linestyle.color = (0.022, 0.017, 0.015)
    ls.linestyle.thickness = px * 0.0040
    ls.linestyle.alpha = 0.93
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                view = area.spaces.active
                view.region_3d.view_rotation = rot
                view.region_3d.view_location = mid
                view.region_3d.view_distance = size * 1.55
                view.region_3d.view_perspective = "ORTHO"
                view.overlay.show_overlays = False
                view.shading.color_type = "TEXTURE"


def portable(path):
    from io_scene_fbx import data_types, encode_bin, parse_fbx

    top, version = parse_fbx.parse(str(path))
    writers = {v: "add_" + k.lower() for k, v in vars(data_types).items() if k.isupper() and type(v) is int}

    def clean(node):
        out = encode_bin.FBXElem(node.id)
        for code, value in zip(node.props_type, node.props):
            if code == data_types.STRING and value.lower().endswith((b".png", b".blend")):
                value = Path(value.decode("utf8")).name.encode("utf8")
            getattr(out, writers[code])(value)
        out.elems.extend(clean(child) for child in node.elems)
        return out

    encode_bin.write(str(path), clean(top), version)
    content = path.read_bytes()
    assert (path.parent / "atlas.png").read_bytes() in content and str(path.parent).encode() not in content


def build(n, dest, style, px):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    p = MODELS[n - 1]
    m = Parts(n, p)
    if n in [10, 12, 13, 14]:
        from standing import upright

        upright(m)
    elif n in [11, 15]:
        from bags import soft

        soft(m)
    else:
        {1: wooden, 5: ammo, 8: toolbox, 9: cooler}.get(n, field_case)(m)
    sc = bpy.context.scene
    sc.unit_settings.system = "METRIC"
    root = bpy.data.objects.new(folder(n), None)
    root.empty_display_size = 0.05
    sc.collection.objects.link(root)
    root["LabelStyle"] = style if n == 5 else "standard"
    root["MetresPerStud"] = 0.28
    root["FieldId"] = f"L{n:02d}"
    mat = bpy.data.materials.new(f"L{n:02d}_Paint")
    nt = mat.node_tree
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.location = (-400, 260)
    image = bpy.data.images.load(str(dest / "atlas.png"))
    image.pack()
    image.filepath = "//atlas.png"
    tex.image = image
    bs = nt.nodes.get("Principled BSDF")
    bs.inputs["Roughness"].default_value = 0.77
    bs.inputs["Specular IOR Level"].default_value = 0.23
    nt.links.new(tex.outputs[0], bs.inputs["Base Color"])
    for name, data in m.groups.items():
        make_part(name, data, root, mat, 0.28 * p.width / p.w)
    floor = min(v.co.z + obj.location.z for obj in root.children for v in obj.data.vertices)
    for obj in root.children:
        obj.location.z -= floor
    studio(p, px)
    for o in [root, *root.children]:
        o.select_set(True)
    bpy.context.view_layer.objects.active = root
    bpy.ops.wm.save_as_mainfile(filepath=str(dest / "container.blend"), compress=True, relative_remap=False)
    path = dest / "container.fbx"
    bpy.ops.export_scene.fbx(
        filepath=str(path),
        use_selection=True,
        object_types={"MESH", "EMPTY"},
        use_triangles=True,
        mesh_smooth_type="FACE",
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
    portable(path)
    bpy.ops.render.render(write_still=True)
    print("Built", folder(n), sum(len(o.data.polygons) for o in root.children), flush=True)


if __name__ == "__main__":
    output, style, px, task, *ids = sys.argv[sys.argv.index("--") + 1 :]
    for key in ids:
        n = int(key)
        dest = Path(output) / folder(n)
        if task == "check":
            from audit import check

            check(n, dest, style)
        else:
            build(n, dest, style, int(px))

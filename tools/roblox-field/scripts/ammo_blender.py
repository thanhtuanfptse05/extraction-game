"""Blender side of the Field inventory builder. Run via generate.py ammo."""

from pathlib import Path
import json
import sys
import tempfile
from math import sin, cos, sqrt, pi, radians
import bpy
from mathutils import Vector, Matrix

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from ammo_catalog import PACKS, TILES

AZ, EL = radians(30), radians(16)
U = Vector((cos(AZ), sin(AZ), 0))
V = Vector((-sin(AZ), cos(AZ), 0))
Z = Vector((0, 0, 1))


def mesh(name, verts, faces, paint, metal=False, uvs=None, smooth=None):
    geo = bpy.data.meshes.new(name)
    geo.from_pydata([Vector(v) * unit for v in verts], [], faces)
    geo.update()
    ob = bpy.data.objects.new(name, geo)
    low.objects.link(ob)
    ob.parent = root
    geo.materials.append(surfaces[int(metal)])
    uv = geo.uv_layers.new(name="UVMap")
    for j, f in enumerate(geo.polygons):
        key = paint if isinstance(paint, str) else paint[j]
        x, y, r, b = TILES[key]
        rect = uvs[j] if uvs else None
        if rect is None:
            if len(f.vertices) == 4:
                rect = ((0, 0), (1, 0), (1, 1), (0, 1))
            else:
                rect = [
                    (
                        0.5 + 0.485 * cos(i * 2 * pi / len(f.vertices)),
                        0.5 + 0.485 * sin(i * 2 * pi / len(f.vertices)),
                    )
                    for i in range(len(f.vertices))
                ]
        for k, (u, v) in zip(f.loop_indices, rect):
            uv.data[k].uv = ((x + 2 + (r - x - 4) * u) / 1024, 1 - (b - 2 - (b - y - 4) * v) / 1024)
        if smooth and smooth[j]:
            f.use_smooth = True
    return ob


def box(name, center, size, color, bevel=0, trim=None, metal=False, faces=None):
    # Chamfered cuboid with explicit UV rectangles on the six main faces.
    x, y, z = [v / 2 for v in size]
    c = Vector(center)
    a, b, d = x - bevel, y - bevel, z - bevel
    pts = []
    index = {}
    polys = []
    paints = []

    def face(vs, ink):
        ids = []
        for v in vs:
            if v not in index:
                index[v] = len(pts)
                pts.append(v)
            ids.append(index[v])
        polys.append(ids)
        paints.append(ink)

    for i, (axis, tan, up) in enumerate(
        [
            ((0, -y, 0), (a, 0, 0), (0, 0, d)),
            ((x, 0, 0), (0, b, 0), (0, 0, d)),
            ((0, y, 0), (-a, 0, 0), (0, 0, d)),
            ((-x, 0, 0), (0, -b, 0), (0, 0, d)),
            ((0, 0, z), (a, 0, 0), (0, b, 0)),
            ((0, 0, -z), (a, 0, 0), (0, -b, 0)),
        ]
    ):
        o, t, h = map(Vector, (axis, tan, up))
        face(
            [tuple(o - t - h), tuple(o + t - h), tuple(o + t + h), tuple(o - t + h)],
            (faces or {}).get(i, color),
        )
    if bevel:
        # Pair the inset rectangles across all twelve edges, then close the corners.
        def outward(vs):
            q, r, s = map(Vector, vs[:3])
            if (r - q).cross(s - q).dot(q) < 0:
                vs.reverse()
            face(vs, trim or color)

        far = [x, y, z]
        near = [a, b, d]

        def at(sign, k):
            return tuple(Vector([sign[j] * (far[j] if j == k else near[j]) for j in range(3)]))

        import itertools

        for signs in itertools.product([-1, 1], repeat=3):
            outward([at(signs, i) for i in range(3)])
            for j in range(3):
                if signs[j] < 0:
                    continue
                s = list(signs)
                s[j] = -1
                m, n = (j + 1) % 3, (j + 2) % 3
                outward([at(signs, m), at(signs, n), at(s, n), at(s, m)])
    ob = mesh(name, pts, polys, paints, metal)
    ob.location = unit * c
    return ob


def pack_box(p):
    w, d, h, *_ = p.carton
    if p.n == 13:
        box("Chest", (0, 0, h * 0.47), (w, d, h * 0.94), "green", 1.7, "lid", True, {0: "front", 2: "back"})
        box("Lid_seam", (0, 0, h * 0.925), (w + 1, d + 1, 2.4), "black", 0.5, "steel", True)
        box("Lid", (0, 0, h * 0.978), (w + 4, d + 4, 6.1), "lid", 1.35, "lid", True)
        box("Pressed_panel", (0, 1, h + 2.6), (w * 0.72, d * 0.58, 2.55), "green", 1.1, "lid", True)
        for j, side in enumerate([-1, 1]):
            xx = side * (w / 2 + 1.35)
            box("End_plate_" + str(j), (xx, 0, h * 0.6), (3.7, d * 0.72, h * 0.60), "steel", 1, "lid", True)
            box(
                "Clasp_" + str(j),
                (xx + side * 2.4, 0, h * 0.63),
                (3.7, d * 0.49, h * 0.5),
                "green",
                0.95,
                "lid",
                True,
            )
            box(
                "Catch_" + str(j),
                (xx + side * 4.2, 0, h * 0.44),
                (3.8, d * 0.34, 8),
                "steel",
                0.95,
                "green",
                True,
            )
            box(
                "Pin_" + str(j), (xx + side * 2, 0, h * 0.92), (6, d * 0.78, 5.2), "steel", 1.8, "lid", True
            )
            for k, m in enumerate([-1, 1]):
                box(
                    f"Tab_{j}_{k}",
                    (xx + side * 4, m * d * 0.26, h * 0.77),
                    (4.5, 3.5, h * 0.28),
                    "steel",
                    0.65,
                    "green",
                    True,
                )
            box("Handle_foot_" + str(j), (side * 27, 0, h + 5.3), (8, 10, 4), "steel", 1, "lid", True)
        box("Carry_handle", (0, 0, h + 7.1), (56, 6.5, 3.8), "steel", 1.1, "lid", True)
        box("Skirt", (0, 0, 2.5), (w + 1, d + 1, 4.9), "green", 0.85, "lid", True)
    else:
        cream = p.n in (6, 10)
        stock = "cream" if cream else "kraft"
        trim = "light" if cream else "edge"
        box(
            "Carton",
            (0, 0, h / 2),
            (w, d, h),
            stock,
            0.85,
            trim,
            False,
            {0: "front", 1: "side", 2: "back", 3: "side", 4: "top"},
        )
        for i, sign in enumerate([-1, 1]):
            box(
                "Fold_" + str(i),
                (sign * (w / 2 - 0.92), 0, h + 0.18),
                (1.5, d - 1.6, 0.82),
                trim,
                0.25,
                stock,
            )
        box("Flap", (0, d * 0.5 - 0.96, h + 0.1), (w - 3, 1.4, 0.78), "fold", 0.24, trim)


def round_mesh(p):
    ht, diam, shoulder, cap = p.silhouette
    r = diam * 0.5
    H = (ht - r * sin(EL)) / cos(EL)
    case = "olive" if p.n == 4 else "brass"
    n = 16 if p.n != 3 else 24
    # Each tuple paints the band up to the specified ring. Closed stylised exterior only.
    rows = [
        (0.27, 0.003, "nickel"),
        (0.33, 0.003, "shade"),
        (0.38, 0, "polish"),
        (1.015, 0, case),
        (1.06, 0.012, "polish"),
        (1.06, 0.028, case),
        (0.91, 0.041, "shade"),
        (0.91, 0.055, "shade"),
        (1, 0.068, "polish"),
    ]
    if p.kind == "point":
        neck = {1: 0.70, 4: 0.785, 6: 0.73, 7: 0.69, 8: 0.714, 9: 0.735, 12: 0.737, 13: 0.73}[p.n]
        rows.extend(
            [
                (0.972, shoulder - 0.012, case),
                (0.951, shoulder, case),
                (neck, shoulder + 0.074, case),
                (neck, cap - 0.017, case),
                (neck + 0.015, cap - 0.008, "polish"),
                (neck + 0.014, cap, "shade"),
                (neck - 0.043, cap, "oxide"),
            ]
        )
        rows.extend(
            [
                ((neck - 0.043) * rr, cap + (1 - cap) * z, "copper")
                for z, rr in (
                    (0.22, 1),
                    (0.48, 0.87),
                    (0.71, 0.64),
                    (0.88, 0.38),
                    (0.979, 0.15),
                    (1, 0.062),
                )
            ]
        )
    elif p.kind == "shell":
        rows = [
            (0.28, 0.006, "nickel"),
            (0.32, 0.006, "shade"),
            (0.38, 0, "polish"),
            (1.02, 0, case),
            (1.064, 0.015, "polish"),
            (1.064, 0.031, case),
            (0.997, 0.044, "polish"),
            (0.992, 0.237, case),
            (0.973, 0.247, "polish"),
            (0.952, 0.253, "shade"),
            (0.96, 0.263, "red2"),
            (0.96, 0.965, "red"),
            (0.962, 0.987, "ruby"),
            (0.92, 1, "red"),
            (0.794, 1, "ruby"),
            (0.754, 0.972, "rubyshade"),
            (0.625, 0.955, "red"),
            (0.27, 0.946, "red2"),
            (0.12, 0.93, "rubyshade"),
        ]
    else:
        rows.extend(
            [
                (0.992, cap - 0.027, case),
                (1, cap - 0.012, "polish"),
                (0.989, cap, "shade"),
                (0.926, cap, "oxide"),
            ]
        )
        if p.kind == "dome":
            outline = [
                (0.925, 0.12),
                (0.855, 0.46),
                (0.698, 0.73),
                (0.515, 0.888),
                (0.302, 0.964),
                (0.125, 1),
            ]
        elif p.kind == "wide":
            outline = [(0.935, 0.225), (0.882, 0.53), (0.776, 0.815), (0.71, 0.935), (0.619, 1)]
        else:
            outline = [(0.925, 0.16), (0.808, 0.54), (0.714, 0.62), (0.68, 0.65), (0.585, 0.962), (0.52, 1)]
        rows.extend(
            [
                (rr, cap + (1 - cap) * zz, "lead" if p.n == 10 and zz >= 0.65 else "copper")
                for rr, zz in outline
            ]
        )
    pts = []
    faces = []
    inks = []
    smooth = []
    for j, (rad, z, ink) in enumerate(rows):
        for i in range(n):
            ang = (i + 0.5) * 2 * pi / n
            co = Vector((cos(ang) * rad * r, sin(ang) * rad * r, H * z))
            if p.n == 3 and j >= 16 and i % 4 == 0:
                co.z -= 1.35
            pts.append(co)
        if j:
            start = (j - 1) * n
            for i in range(n):
                a = start + i
                b = start + (i + 1) % n
                faces.append((a, b, b + n, a + n))
                k = ink
                if p.n == 3 and j == 11 and i % 2 == 1:
                    k = "red2"
                if p.n == 3 and j >= 16:
                    k = ["red2", "red", "ruby", "red"][i % 4]
                inks.append(k)
                smooth.append(j >= 9 and j != 10 and p.n != 3 and (j < 12 or j >= 16))
    last = (len(rows) - 1) * n
    faces.extend([tuple(reversed(range(n))), tuple(range(last, last + n))])
    inks.extend(["nickel", {"flat": "lead", "wide": "lead", "shell": "rubyshade"}.get(p.kind, "copper")])
    smooth.extend([False, False])
    ob = mesh("Round_upright", pts, faces, inks, True, smooth=smooth)
    if p.n == 3:
        ob.data.materials.append(surfaces[0])
        for f, k in zip(ob.data.polygons, inks):
            if k.startswith(("red", "ruby")):
                f.material_index = 1
    return ob, H, r


def layout(p):
    w, d, h, left, bottom = p.carton
    center = U * (left + w * cos(AZ) / 2 + d * sin(AZ) / 2) + V * (
        bottom / sin(EL) - w * sin(AZ) / 2 + d * cos(AZ) / 2
    )
    ob, H, r = round_mesh(p)
    ob.location = -unit * center
    start, depth, dx, number = p.loose
    dy = sqrt(1 - dx * dx) * (1 if p.n == 3 else -1)
    direction = dx * U + dy * V
    perpendicular = -dy * U + dx * V
    spacing = 2.18 * r
    for j in range(number):
        dup = ob.copy()
        dup.data = ob.data.copy()
        dup.name = "Round_loose_" + str(j + 1)
        dup.data.name = dup.name
        low.objects.link(dup)
        offset = (start * U + depth * V) + (perpendicular * spacing + direction * 1.5) * j
        # The horizontal prop rests on the widest bands, with the same silhouette as the standing copy.
        rot = Matrix((perpendicular, Z, direction)).transposed()
        transform = Matrix.Rotation(radians(0.38 if p.kind == "shell" else 0.61), 3, perpendicular) @ rot
        for v in dup.data.vertices:
            v.co = transform @ v.co
        dup.data.update()
        dup.location = unit * (offset - center) - Z * min(v.co.z for v in dup.data.vertices)
    pack_box(p)
    grip = bpy.data.objects.new("RightGripAttachment", None)
    low.objects.link(grip)
    grip.parent = root
    grip.location = Vector((0, -d / 2, h * 0.47)) * unit
    grip.empty_display_size = 0.008
    grip.empty_display_type = "ARROWS"
    grip["RigType"] = "R15"
    grip["BodyPart"] = "RightHand"
    bpy.context.view_layer.update()


def studio(path, px, az=AZ, el=EL, render=True):
    sc = bpy.context.scene
    coll = bpy.data.collections.new("Studio")
    sc.collection.children.link(coll)
    pts = [o.matrix_world @ v.co for o in sc.objects if o.type == "MESH" for v in o.data.vertices]
    orient = Vector((sin(az) * cos(el), -cos(az) * cos(el), sin(el)))
    rot = (-orient).to_track_quat("-Z", "Y")
    q = [rot.inverted() @ v for v in pts]
    mi = Vector(map(min, zip(*q)))
    ma = Vector(map(max, zip(*q)))
    mid = rot @ ((mi + ma) * 0.5)
    cam = bpy.data.objects.new("Product", bpy.data.cameras.new("Product"))
    coll.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.clip_start = 0.001
    cam.rotation_euler = rot.to_euler()
    cam.location = mid + orient * 2
    cam.data.ortho_scale = max((ma.x - mi.x) / 0.905, (ma.y - mi.y) / 0.869)
    sc.camera = cam
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 10 if px >= 700 else 4
    sc.cycles.max_bounces = 3
    sc.cycles.use_denoising = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGB"
    sc.render.resolution_x = sc.render.resolution_y = px
    sc.render.resolution_percentage = 100
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.exposure = -0.25
    sc.world = bpy.data.worlds.new("Softbox")
    bg = sc.world.node_tree.nodes.get("Background")
    bg.inputs[0].default_value = (0.85, 0.9, 0.99, 1)
    bg.inputs[1].default_value = 0.315
    for i, (pos, w, h, power, tint) in enumerate(
        [
            ((-0.62, -0.78, 0.72), 0.32, 1.0, 24, (1, 0.95, 0.88)),
            ((0.88, -0.24, 0.32), 0.38, 0.94, 9, (0.9, 0.94, 1)),
            ((-0.12, 0.72, 0.92), 0.75, 0.42, 32, (1, 0.95, 0.84)),
            ((0.12, -0.95, 0.24), 0.09, 0.79, 4, (1, 1, 1)),
        ]
    ):
        light = bpy.data.lights.new("Softbox" + str(i), "AREA")
        light.energy = power * 0.68
        light.shape = "RECTANGLE"
        light.size = w
        light.size_y = h
        light.color = tint
        ob = bpy.data.objects.new(light.name, light)
        coll.objects.link(ob)
        ob.location = mid + Vector(pos)
        ob.rotation_euler = (mid - ob.location).to_track_quat("-Z", "Y").to_euler()
    # The ground is preview-only and never included in the FBX.
    geo = bpy.data.meshes.new("Sweep")
    geo.from_pydata([(-6, -6, 0), (6, -6, 0), (6, 6, 0), (-6, 6, 0)], [], [(0, 1, 2, 3)])
    back = bpy.data.objects.new("Sweep", geo)
    coll.objects.link(back)
    back.location.z = -0.0001
    back.visible_glossy = False
    back.visible_diffuse = False
    back.visible_shadow = False
    mat = bpy.data.materials.new("Paper sweep")
    geo.materials.append(mat)
    nt = mat.node_tree
    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.samples = 12
    ao.inputs["Distance"].default_value = cam.data.ortho_scale * 0.19
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.12, 0.106, 0.102, 1)
    ramp.color_ramp.elements[1].color = (1.206, 1.206, 1.206, 1)
    nt.links.new(ao.outputs["AO"], ramp.inputs[0])
    em = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(ramp.outputs[0], em.inputs[0])
    nt.links.new(em.outputs[0], nt.nodes.get("Material Output").inputs[0])
    sc.render.filepath = str(path)
    if render:
        bpy.ops.render.render(write_still=True)
    coll.hide_viewport = True
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                view = area.spaces.active
                view.region_3d.view_rotation = rot
                view.region_3d.view_location = mid
                view.region_3d.view_distance = cam.data.ortho_scale * 1.66
                view.clip_start = 0.0003
                view.shading.color_type = "TEXTURE"
                view.overlay.show_overlays = False
    return cam.data.ortho_scale


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0


def create(p, folder, style, clay=False):
    global root, unit, low, surfaces
    reset()
    unit = p.width * 0.28 / p.carton[0]
    sc = bpy.context.scene
    sc.unit_settings.system = "METRIC"
    low = bpy.data.collections.new("LOW")
    sc.collection.children.link(low)
    root = bpy.data.objects.new(p.id, None)
    low.objects.link(root)
    root.empty_display_size = 0.01
    root["AmmoId"] = p.id
    root["Caliber"] = p.title
    root["CompatibleGuns"] = p.guns
    root["LabelStyle"] = style
    root["RigType"] = "R15"
    root["Socket"] = "RightGripAttachment"
    root["BodyPart"] = "RightHand"
    surfaces = []
    if not clay:
        atlas = bpy.data.images.load(str(folder / "palette.png"))
        atlas.pack()
        atlas.filepath = "//palette.png"
    for k, name in enumerate(["Fibre", "Alloy"]):
        m = bpy.data.materials.new(name)
        nt = m.node_tree
        bs = nt.nodes.get("Principled BSDF")
        if not clay:
            tex = nt.nodes.new("ShaderNodeTexImage")
            tex.image = atlas
            tex.location = (-520, 250)
            nt.links.new(tex.outputs[0], bs.inputs["Base Color"])
            bs.inputs["Metallic"].default_value = 0.69 if k else 0.025
            bs.inputs["Roughness"].default_value = 0.32 if k else 0.69
        else:
            bs.inputs["Base Color"].default_value = (0.36, 0.37, 0.38, 1)
        surfaces.append(m)
    layout(p)
    if clay:
        studio(folder / (p.id + ".png"), 384)
        return
    studio("//" + p.id + ".png", 896, render=False)
    bpy.ops.wm.save_as_mainfile(
        filepath=str(folder / (p.id + ".blend")), relative_remap=False, compress=True
    )
    for obj in low.objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = root
    file = folder / (p.id + ".fbx")
    bpy.ops.export_scene.fbx(
        filepath=str(file),
        use_selection=True,
        object_types={"MESH", "EMPTY"},
        use_mesh_modifiers=True,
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


def portable(file):
    from io_scene_fbx import data_types, encode_bin, parse_fbx

    top, version = parse_fbx.parse(str(file))
    writers = {v: "add_" + k.lower() for k, v in vars(data_types).items() if k.isupper() and type(v) is int}

    def clean(node):
        out = encode_bin.FBXElem(node.id)
        for code, value in zip(node.props_type, node.props):
            if code == data_types.STRING and value.lower().endswith((b".png", b".blend")):
                value = Path(value.decode("utf8")).name.encode("utf8")
            getattr(out, writers[code])(value)
        out.elems.extend(clean(child) for child in node.elems)
        return out

    encode_bin.write(str(file), clean(top), version)
    raw = file.read_bytes()
    if str(file.parent).encode() in raw or (file.parent / "palette.png").read_bytes() not in raw:
        raise ValueError("FBX portability or missing embedded texture: " + file.name)


def audit(p, style, blend, texture):
    from mathutils.bvhtree import BVHTree
    import bmesh

    bpy.context.view_layer.update()
    objects = bpy.context.scene.objects
    origin = objects[p.id]
    grip = objects["RightGripAttachment"]
    assert origin["AmmoId"] == p.id and origin["CompatibleGuns"] == p.guns and origin["LabelStyle"] == style
    assert grip.parent == origin and grip["RigType"] == "R15"
    assert origin.parent is None and origin.matrix_world.translation.length < 1e-5
    assert (
        grip.matrix_world.translation
        - Vector((0, -p.carton[1] / 2, p.carton[2] * 0.47)) * (p.width * 0.28 / p.carton[0])
    ).length < 1e-5
    parts = [o for o in objects if o.type == "MESH" and o.parent == origin]
    if not blend:
        assert len(objects) == len(parts) + 2
    assert sum(o.name.startswith("Round_") for o in parts) == p.loose[-1] + 1
    assert len(parts) == p.loose[-1] + 1 + (20 if p.n == 13 else 4)
    stats = {}
    trees = {}
    mats = set()
    bounds = []
    for o in parts:
        geo = o.data
        assert len(geo.uv_layers) == 1 and o.matrix_world.determinant() > 0
        coords = [o.matrix_world @ v.co for v in geo.vertices]
        bounds += coords
        assert min(v.z for v in coords) > -1e-5
        if o.name.startswith("Round_"):
            assert min(v.z for v in coords) < 1e-5
        bm = bmesh.new()
        bm.from_mesh(geo)
        assert (
            all(e.is_manifold and e.is_contiguous for e in bm.edges) and bm.calc_volume(signed=True) > 0
        ), o.name
        bm.free()
        uv = geo.uv_layers.active.data
        assert all(-0.0001 <= n <= 1.0001 for item in uv for n in item.uv)
        assert all(t.area > 1e-13 for t in geo.loop_triangles)
        for m in geo.materials:
            mats.add(m.name)
            img = next(n.image for n in m.node_tree.nodes if n.type == "TEX_IMAGE")
            assert list(img.size) == [1024, 1024], img.filepath
            if blend:
                assert img.packed_file and bytes(img.packed_file.data) == texture
        trees[o.name] = BVHTree.FromPolygons(coords, [tuple(f.vertices) for f in geo.polygons])
        stats[o.name] = (
            len(geo.loop_triangles),
            tuple(map(min, zip(*coords))),
            tuple(map(max, zip(*coords))),
            tuple(sorted(set((round(q.uv.x, 5), round(q.uv.y, 5)) for q in uv))),
        )
    assert len(mats) <= 2
    for a in trees:
        if a.startswith("Round_"):
            for b in trees:
                if a != b:
                    assert not trees[a].overlap(trees[b]), (a, b)
    total = sum(v[0] for v in stats.values())
    assert 0 < total <= 3000, total
    dims = [round((max(k) - min(k)) / 0.28, 4) for k in zip(*bounds)]
    return stats, dict(
        id=p.id, meshes=len(parts), triangles=total, boundsStuds=dims, materials=len(mats), style=style
    )


def verify(p, folder, style, render):
    file = folder / (p.id + ".fbx")
    texture = (folder / "palette.png").read_bytes()
    assert texture in file.read_bytes()
    bpy.ops.wm.open_mainfile(filepath=str(file.with_suffix(".blend")), load_ui=False, use_scripts=False)
    orig, _ = audit(p, style, True, texture)
    reset()
    with tempfile.TemporaryDirectory() as td:
        isolated = Path(td) / file.name
        isolated.write_bytes(file.read_bytes())
        bpy.ops.import_scene.fbx(filepath=str(isolated), use_image_search=False, use_custom_props=True)
        result, report = audit(p, style, False, texture)
        assert orig.keys() == result.keys()
        for key, (tris, mi, ma, uv) in orig.items():
            t, l, h, u = result[key]
            assert t == tris and max(abs(a - b) for a, b in zip(mi + ma, l + h)) < 0.00001, key
            assert all(any(abs(x - X) + abs(y - Y) < 0.00003 for X, Y in u) for x, y in uv), key
        if render:
            studio(file.with_suffix(".png"), 896)
        print("VERIFIED", json.dumps(report), flush=True)
    return report


if __name__ == "__main__":
    parent, nums, style, mode = sys.argv[sys.argv.index("--") + 1 :]
    for i in nums.split(","):
        p = PACKS[int(i) - 1]
        folder = Path(parent) / p.id
        if mode == "build":
            create(p, folder, style)
        verify(p, folder, style, mode == "build")

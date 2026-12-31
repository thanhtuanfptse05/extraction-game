"""Build the stylized PvE death case and export the measured asset."""
import json
import math
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "assets" / "export"
ASSET = "prop_death_case"

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)


def material(name, rgb, metallic=0.0, roughness=.315):
    result = bpy.data.materials.new(name)
    result.diffuse_color = (*rgb, 1)
    result.use_nodes = True
    shader = next((node for node in result.node_tree.nodes if node.type == "BSDF_PRINCIPLED"), None)
    if shader is None:
        shader = result.node_tree.nodes.new("ShaderNodeBsdfPrincipled")
        output = result.node_tree.nodes.new("ShaderNodeOutputMaterial")
        result.node_tree.links.new(shader.outputs[0], output.inputs["Surface"])
    shader.inputs["Base Color"].default_value = (*rgb, 1)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    return result


sand = material("nhua_cat", (.658, .328, .126))
lid_sand = material("nhua_cat_sang", (.765, .403, .157))
edge = material("gan_duc", (.87, .487, .20))
recess = material("vien_chim", (.365, .161, .056))
gasket = material("gioang_nau", (.087, .035, .014))
bronze = material("khoa_dong_cat", (.63, .315, .104), .17, .32)
handle = material("tay_nam", (.143, .067, .041), roughness=.46)


def ring(width, depth, radius, height, center):
    points = []
    for quadrant, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        x = center[0] + sx * (width / 2 - radius)
        y = center[1] + sy * (depth / 2 - radius)
        for step in range(4):
            angle = math.pi / 2 * (quadrant + step / 3)
            points.append((x + radius * math.cos(angle), y + radius * math.sin(angle), height))
    return points


def shell(name, sections, paint, center=(0, 0)):
    vertices = [point for section in sections for point in ring(*section, center)]
    return loft(name, vertices, len(vertices) // len(sections), paint)


def loft(name, vertices, count, paint, smooth=True, crease_angle=43):
    """Join ordered cross sections and cap the two ends."""

    faces = [tuple(reversed(range(count)))]
    for i in range(len(vertices) // count - 1):
        offset = i * count
        for j in range(count):
            k = (j + 1) % count
            faces.append((offset + j, offset + k, offset + k + count, offset + j + count))
    faces.append(tuple(range(len(vertices) - count, len(vertices))))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    for edge in bm.edges:
        if edge.is_manifold:
            edge.smooth = edge.calc_face_angle() < math.radians(crease_angle)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(paint)
    for face in mesh.polygons[1:-1]:
        face.use_smooth = smooth
    obj.modifiers.new("Tam giác", "TRIANGULATE")
    return obj


def lock_plate(name, x):
    # Outer bevel, raised frame, then the recessed center of the flip latch.
    outline = [(-.10,-.124), (.10,-.124), (.133,-.093), (.133,.12),
               (-.133,.12), (-.133,-.093)]
    vertices = [
        (x + dx * scale, y, .309 + dz * scale)
        for y, scale in ((-.847,.97), (-.910,1), (-.927,.79), (-.905,.65))
        for dx, dz in outline
    ]
    plate = loft(name, vertices, len(outline), bronze, smooth=False)
    plate.data.materials.append(edge)
    for face in plate.data.polygons[7:13]:
        face.material_index = 1
    return plate


def latch_recess(name, x):
    outline = [(-.133,-.147), (.133,-.147), (.17,-.113), (.17,.19),
               (-.17,.19), (-.17,-.113)]
    vertices = [(x + dx * scale, y, .32 + dz * scale)
                for y, scale in ((-.802,1), (-.858,.95)) for dx,dz in outline]
    return loft(name, vertices, len(outline), gasket, smooth=False)


def band(obj, index, paint):
    obj.data.materials.append(paint)
    for face in obj.data.polygons[1 + 16 * index:1 + 16 * (index + 1)]:
        face.material_index = len(obj.data.materials) - 1


def sweep(name, path, width, thickness, paint):
    # The tangent and lateral vectors follow each bend, including the vertical ends.
    profile = [(-1,-1), (1,-1), (1,.46), (.7,1), (-.7,1), (-1,.46)]
    if name.endswith("_Sau"):
        profile = [(-1,-1), (1,-1), (.85,1), (-.85,1)]
    vertices = []
    for i, (point, lateral) in enumerate(path):
        prev = Vector(path[max(0, i - 1)][0])
        following = Vector(path[min(len(path) - 1, i + 1)][0])
        tangent = (following - prev).normalized()
        up = tangent.cross(Vector(lateral)).normalized()
        across = up.cross(tangent)
        for u, v in profile:
            vertices.append(Vector(point) + across * (u * width / 2) + up * (v * thickness / 2))
    return loft(name, vertices, len(profile), paint)


def carve(body, name, profile, back, inset):
    """Cut a tapered pocket with a sloping lip, using an XZ outline."""
    points = []
    for y, scale in ((-1.1, 1), (-.795, 1), (back, inset)):
        for x, z in profile:
            points.append((x * scale, y, .193 + (z - .193) * scale))
    tool = loft(name, points, len(profile), recess)
    body.data.materials.append(recess)
    cut = body.modifiers.new(name, "BOOLEAN")
    cut.operation = "DIFFERENCE"
    cut.object = tool
    cut.solver = "EXACT"
    cut.material_mode = "TRANSFER"
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_move_to_index(modifier=cut.name, index=0)
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(tool, do_unlink=True)
    for face in body.data.polygons:
        if face.material_index == 2:
            face.use_smooth = False


center = (0, .04)
body = shell("Than", [
    (2.84, 1.43, .22, 0), (3.015, 1.605, .27, .026),
    (3.115, 1.705, .33, .093),
    (3.18, 1.77, .32, .351),
    (3.18, 1.77, .32, .411),
], sand, center)
band(body, 3, lid_sand)
carve(body, "Hoc_tay", [
    (-.50,-.08), (.50,-.08), (.526,.218), (.508,.282),
    (.447,.339), (.391,.353), (-.391,.353), (-.447,.339),
    (-.508,.282), (-.526,.218),
], -.664, .87)
# Raised underside between each front corner and the central handle support.
for sign in (-1, 1):
    cut = [(sign*x, z) for x, z in ((.637,-.09),(.698,.088),(.962,.088),(1.028,-.09))]
    points = [(x,y,z) for y in (-1.08,-.53) for x,z in cut]
    tool = loft("Chan", points, 4, sand)
    cutout = body.modifiers.new("Chan_bo", "BOOLEAN")
    cutout.operation = "DIFFERENCE"
    cutout.object = tool
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_move_to_index(modifier=cutout.name, index=0)
    bpy.ops.object.modifier_apply(modifier=cutout.name)
    bpy.data.objects.remove(tool, do_unlink=True)
shell("Gioang", [(3.15, 1.75, .31, .409), (3.15, 1.75, .31, .453)], gasket, center)
lid = shell("Nap", [
    (3.18, 1.77, .32, .450), (3.18, 1.77, .32, .551),
    (3.12, 1.71, .31, .655), (2.91, 1.50, .26, .785),
    (2.76, 1.35, .22, .813), (2.54, 1.19, .18, .813),
    (2.34, .975, .13, .770),
    (2.23, .87, .105, .788),
], lid_sand, center)
band(lid, 3, edge)
band(lid, 5, recess)
band(lid, 6, sand)
for sx, side in ((-1, "Trai"), (1, "Phai")):
    for sy, end in ((-1, "Truoc"), (1, "Sau")):
        # The ridge crosses the shoulder diagonally between the long and short sides.
        arc = [
            (1.055, .879, .454, 1, 0), (1.055, .877, .59, 1, 0),
            (1.078, .797, .725, 1, .2), (1.133, .663, .801, 1, .66),
            (1.365, .43, .801, .66, 1), (1.505, .376, .725, .2, 1),
            (1.58, .355, .59, 0, 1), (1.58, .355, .454, 0, 1),
        ]
        if end == "Sau":
            arc = [arc[0], arc[2], (1.25, .55, .82, 1, 1), arc[5], arc[7]]
        path = [((sx*x, .04+sy*y, z), (sx*dx, sy*dy, 0)) for x,y,z,dx,dy in arc]
        if sx * sy > 0:
            path.reverse()
        sweep("Gan_" + side + "_" + end, path, .115, .098, edge)

    x = sx * .855
    latch_recess("Hoc_khoa_" + side, x)
    lock_plate("Khoa_" + side, x)
    # The barrel narrows at both ends so the two collar seams stay visible.
    vertices = []
    for axial, radius in ((-.138,.045),(-.105,.061),(.105,.061),(.138,.045)):
        for face_index in range(7):
            angle = math.tau * face_index / 7
            vertices.append((x + axial, -.905 + radius * math.cos(angle),
                             .466 + radius * math.sin(angle)))
    pin = loft("Truc_" + side, vertices, 7, edge, crease_angle=60)
    pin.data.materials.append(bronze)
    for face in pin.data.polygons[8:15]:
        face.material_index = 1

grip = [(-.426,.286), (-.419,.199), (-.367,.094), (-.288,.071),
        (.288,.071), (.367,.094), (.419,.199), (.426,.286)]
sweep("Tay_xach", [((x,-.787,z), (0,0,1) if abs(x)<.32 else
    ((1,0,.3) if x<0 else (-1,0,.3))) for x,z in grip], .174,.146,handle)

# Keep the outermost ribs and front handle inside the gameplay footprint.
meshes = list(bpy.context.scene.objects)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
bpy.context.view_layer.update()
corners = [obj.matrix_world @ Vector(v) for obj in meshes for v in obj.bound_box]
low = Vector([min(c[i] for c in corners) for i in range(3)])
high = Vector([max(c[i] for c in corners) for i in range(3)])
pivot = (low + high) / 2
pivot.z = low.z
size = (3.2, 2.04, 1.16)
for obj in meshes:
    for i in range(3):
        factor = size[i] / (high[i] - low[i])
        obj.location[i] = (obj.location[i] - pivot[i]) * factor
        obj.scale[i] = factor
    obj.data.name = obj.name
    if not obj.data.uv_layers:
        uv = obj.data.uv_layers.new()
        for loop in obj.data.loops:
            x, y, z = obj.data.vertices[loop.vertex_index].co
            uv.data[loop.index].uv = (.5 + x / 3.4, .45 + y / 2.5 + z * .1)

bpy.ops.object.select_all(action="SELECT")
OUTPUT.mkdir(parents=True, exist_ok=True)
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
depsgraph = bpy.context.evaluated_depsgraph_get()
vertices = []
triangles = 0
parts = []
for obj in meshes:
    evaluated = obj.evaluated_get(depsgraph)
    mesh = evaluated.to_mesh()
    mesh.calc_loop_triangles()
    triangles += len(mesh.loop_triangles)
    parts.append(obj.name)
    vertices.extend(evaluated.matrix_world @ v.co for v in mesh.vertices)
    evaluated.to_mesh_clear()
bounds = [round(max(v[i] for v in vertices) - min(v[i] for v in vertices), 4) for i in (0, 2, 1)]
assert triangles <= 1200, triangles
assert all(abs(a-b) < .001 for a,b in zip(bounds, (3.2,1.16,2.04))), bounds
bpy.ops.export_scene.gltf(filepath=str(OUTPUT / (ASSET + ".glb")), use_selection=True, export_apply=True)
(OUTPUT / (ASSET + ".meta.json")).write_text(json.dumps({
    "id": ASSET, "sizeStuds": bounds, "triangles": triangles,
    "parts": sorted(parts), "attachments": {},
}, indent=2) + "\n", encoding="utf-8")

scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE"
scene.render.resolution_x = 700
scene.render.resolution_y = 520
scene.render.resolution_percentage = 100
scene.world.color = (.36, .32, .3)
for name, position, power, size in (
    ("Key", (-2, -4, 6), 395, 5), ("Fill", (4, 1, 3), 95, 3),
    ("Bounce", (1, -5, .7), 130, 5),
    ("Side fill", (-4, -1, 1.35), 57, 3.5),
    ("Rim", (-4, 3, 5), 135, 3),
    ("Lid highlight", (2, 4.9, 3.3), 55, 1.5),
):
    bpy.ops.object.light_add(type="AREA", location=position)
    light = bpy.context.object
    light.name = name
    light.data.energy = power
    light.data.shape = "DISK"
    light.data.size = size
    if name == "Lid highlight":
        light.data.shape = "RECTANGLE"
        light.data.size = 3.2
        light.data.size_y = .65
    light.rotation_euler = (Vector((0, 0, .35)) - light.location).to_track_quat("-Z", "Y").to_euler()
bpy.ops.object.camera_add()
camera = bpy.context.object
camera.data.type = "ORTHO"
camera.data.ortho_scale = 3.95
scene.camera = camera
scene.view_settings.view_transform = "Standard"
scene.render.image_settings.color_mode = "RGBA"
scene.render.film_transparent = True
renders = ROOT / "build" / "death-case"
renders.mkdir(parents=True, exist_ok=True)
bpy.context.preferences.filepaths.save_version = 0
for name, location in (
    ("01-top", (0, -.001, 6)), ("02-front", (-3.65, -7.8, 5.14)),
    ("03-rear", (-4, 6, 4)), ("04-side", (6, 0, .58)),
    ("05-ortho-front", (0, -6, .58)),
):
    camera.data.type = "PERSP" if name == "02-front" else "ORTHO"
    camera.data.lens = 81
    camera.location = location
    camera.rotation_euler = (Vector((0, 0, .58)) - camera.location).to_track_quat("-Z", "Y").to_euler()
    if name == "02-front":
        bpy.ops.wm.save_as_mainfile(filepath=str(renders / (ASSET + ".blend")))
    scene.render.filepath = str(renders / (name + ".png"))
    bpy.ops.render.render(write_still=True)
print(f"{ASSET}: {triangles} triangles, {bounds} Roblox studs")

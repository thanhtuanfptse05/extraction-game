"""Utilities for scripted, stud-scale Blender assets. Coordinates are in Blender space unless noted."""

import json
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

ASSETS = Path(__file__).resolve().parents[2]
FORWARD = Vector((0, -1, 0))
UP = Vector((0, 0, 1))
EPS = 1e-6


def reset(asset_id):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.name = asset_id
    scene.unit_settings.scale_length = 1
    return scene


def gray(name, value):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (value, value, value, 1)
    mat.roughness = 0.85
    if mat.node_tree is None:
        mat.use_nodes = True
    inputs = mat.node_tree.nodes.get('Principled BSDF').inputs
    inputs['Base Color'].default_value = mat.diffuse_color
    inputs['Roughness'].default_value = mat.roughness
    return mat


def link(name, data):
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    return obj


def bevel(bm, width, side_axis=None):
    # Bevel the two rims only on sloping profiles to retain the exact outline.
    edges = list(bm.edges)
    if side_axis is not None:
        edges = [e for e in edges if abs(e.verts[0].co[side_axis] - e.verts[1].co[side_axis]) < EPS]
    bmesh.ops.bevel(bm, geom=edges, offset=width, segments=1, affect='EDGES', clamp_overlap=False)


def solid(name, verts, faces, materials, material, width=0, side_axis=None, smooth_faces=()):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    for mat in materials:
        mesh.materials.append(mat)
    for face in mesh.polygons:
        face.material_index = materials.index(material)
        face.use_smooth = face.index in smooth_faces
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    if width:
        bevel(bm, width, side_axis)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    return link(name, mesh)


def prism(name, a, b, materials, material, width=0, side_axis=None, smooth=False):
    """Connect matching closed profiles. Only the longitudinal faces of tubes are smooth."""
    n = len(a)
    assert n == len(b)
    faces = [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    faces.extend([tuple(reversed(range(n))), tuple(range(n, n * 2))])
    return solid(name, a + b, faces, materials, material, width, side_axis, range(n) if smooth else ())


def combine(base, operand, operation='UNION'):
    """Use the same material slots on both operands so cut surfaces retain their material."""
    bpy.context.view_layer.objects.active = base
    mod = base.modifiers.new(operand.name, 'BOOLEAN')
    mod.operation = operation
    mod.solver = 'EXACT'
    mod.object = operand
    result = bpy.ops.object.modifier_apply(modifier=mod.name)
    if result != {'FINISHED'}:
        raise RuntimeError(f'{operation} failed on {operand.name}')
    mesh = operand.data
    bpy.data.objects.remove(operand, do_unlink=True)
    bpy.data.meshes.remove(mesh)


def finish(obj, pivot):
    mesh = obj.data
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=EPS)
    bmesh.ops.dissolve_degenerate(bm, edges=list(bm.edges), dist=EPS)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method='BEAUTY', ngon_method='BEAUTY')
    for edge in bm.edges:
        if edge.is_manifold and edge.link_faces[0].smooth != edge.link_faces[1].smooth:
            edge.smooth = False
    bm.to_mesh(mesh)
    bm.free()
    mesh.transform(Matrix.Translation(-pivot))
    obj.location = pivot
    mesh.update()
    if mesh.validate():
        raise ValueError(f'{obj.name} invalid mesh')
    bpy.context.view_layer.update()


def attachment(name, position, direction):
    obj = link('Att_' + name, None)
    obj.empty_display_type = 'ARROWS'
    obj.empty_display_size = 0.08
    obj.location = position
    obj.rotation_euler = FORWARD.rotation_difference(direction).to_euler()
    return obj


def roblox(vec):
    return [-vec.x, vec.z, vec.y]


def rounded(values):
    return [round(v, 3) or 0 for v in values]


def points(objects):
    return [obj.matrix_world @ v.co for obj in objects for v in obj.data.vertices]


def bounds(objects):
    axes = list(zip(*(roblox(v) for v in points(objects))))
    low, high = [min(a) for a in axes], [max(a) for a in axes]
    return dict(min=rounded(low), max=rounded(high), size=rounded(b - a for a, b in zip(low, high)))


def inspect(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    boundary = sum(len(e.link_faces) < 2 for e in bm.edges)
    crowded = sum(len(e.link_faces) > 2 for e in bm.edges)
    assert not boundary and not crowded and all(e.is_contiguous for e in bm.edges), (
        f'{obj.name}: {boundary} open edges, {crowded} edges with >2 faces'
    )
    assert all(len(f.verts) == 3 and f.calc_area() > 1e-12 for f in bm.faces), obj.name
    assert bm.calc_volume(signed=True) > 0, obj.name
    assert all(v.is_manifold for v in bm.verts), obj.name
    # A connected, consistently wound shell rules out isolated interior solids.
    bm.verts.ensure_lookup_table()
    seen, stack = set(), [bm.verts[0]]
    while stack:
        vert = stack.pop()
        if vert not in seen:
            seen.add(vert)
            stack.extend(e.other_vert(vert) for e in vert.link_edges)
    assert len(seen) == len(bm.verts), f'{obj.name}: disconnected component'
    bm.faces.ensure_lookup_table()
    tree = BVHTree.FromBMesh(bm)
    for i, j in tree.overlap(tree):
        if i < j and set(bm.faces[i].verts).isdisjoint(bm.faces[j].verts):
            raise ValueError(f'{obj.name}: intersecting triangles {i}, {j}')
    bm.free()
    return dict(triangles=len(obj.data.polygons), bounds=bounds([obj]), origin=rounded(roblox(obj.location)),
                openEdges=boundary, edgesOverTwoFaces=crowded)


def measure(asset_id, objects, empties):
    bpy.context.view_layer.update()
    parts = {o.name: inspect(o) for o in objects}
    anchors = {}
    for obj in empties:
        forward = obj.matrix_world.to_3x3() @ FORWARD
        anchors[obj.name] = dict(position=rounded(roblox(obj.matrix_world.translation)),
                                 lookVector=rounded(roblox(forward)))
    return dict(id=asset_id, units='stud', coordinates='Roblox', bounds=bounds(objects),
                triangles=sum(p['triangles'] for p in parts.values()), parts=parts, attachments=anchors)


def export(meta, objects, empties):
    output = ASSETS / 'export'
    output.mkdir(exist_ok=True)
    path = output / meta['id']
    bpy.ops.object.select_all(action='DESELECT')
    for obj in [*objects, *empties]:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    # Blender's +Y maps to +Z. Thus -Y (the muzzle) maps to Roblox -Z.
    result = bpy.ops.export_scene.fbx(
        filepath=str(path.with_suffix('.fbx')), use_selection=True, object_types={'MESH', 'EMPTY'},
        axis_forward='Z', axis_up='Y', apply_scale_options='FBX_SCALE_UNITS', bake_anim=False,
        path_mode='COPY', embed_textures=True, mesh_smooth_type='FACE', use_metadata=False,
    )
    if result != {'FINISHED'}:
        raise RuntimeError('FBX export failed')
    path.with_suffix('.meta.json').write_text(json.dumps(meta, indent=2) + '\n', encoding='utf-8')


def studio(scene):
    """A white camera background with softer ambient lighting for the actual geometry."""
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = 96
    scene.cycles.max_bounces = 3
    # Adaptive sampling avoids the extra full-frame OIDN working buffers.
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.adaptive_threshold = 0.018
    scene.cycles.use_denoising = False
    scene.cycles.seed = 0
    scene.render.resolution_x = scene.render.resolution_y = 1024
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGB'
    scene.view_settings.view_transform = 'Standard'
    world = bpy.data.worlds.new('Studio')
    scene.world = world
    if world.node_tree is None:
        world.use_nodes = True
    graph = world.node_tree
    graph.nodes.get('Background').inputs['Color'].default_value = (1, 1, 1, 1)
    strength = graph.nodes.new('ShaderNodeMath')
    strength.operation = 'ADD'
    strength.inputs[0].default_value = 0.30
    graph.links.new(graph.nodes.new('ShaderNodeLightPath').outputs['Is Camera Ray'], strength.inputs[1])
    graph.links.new(strength.outputs[0], graph.nodes.get('Background').inputs['Strength'])
    for name, location, watts, size in [
        ('Key', (-3.2, 2.0, 5.5), 235, 4.2), ('Fill', (-1.5, -4.8, 1.5), 68, 4),
        ('Rim', (3.2, -1.5, 4.0), 135, 3),
    ]:
        data = bpy.data.lights.new(name, 'AREA')
        data.shape, data.size, data.energy = 'DISK', size, watts
        lamp = link(name, data)
        lamp.location = location
        lamp.rotation_euler = (-Vector(location)).to_track_quat('-Z', 'Y').to_euler()
    scene.camera = link('Camera', bpy.data.cameras.new('Camera'))


def render(scene, filename, objects, view, up=UP, perspective=False, margin=1.12):
    """Fit the projected vertices, including perspective foreshortening, to a square frame."""
    directory = ASSETS / 'renders' / scene.name
    directory.mkdir(parents=True, exist_ok=True)
    camera = scene.camera
    toward = Vector(view).normalized()
    right = up.cross(toward).normalized()
    rotation = Matrix((right, toward.cross(right), toward))
    camera.rotation_euler = rotation.transposed().to_euler()
    bpy.context.view_layer.update()
    local = [rotation @ v for v in points(objects)]
    low, high = [Vector(map(fn, zip(*local))) for fn in (min, max)]
    center = (low + high) / 2
    size = max((high - low).xy)
    distance = size * 4.8
    camera.location = rotation.transposed() @ center + toward * distance
    camera.data.shift_x = camera.data.shift_y = 0
    if perspective:
        camera.data.type = 'PERSP'
        projection = [(p - center).xy / (distance + center.z - p.z) for p in local]
        lo, hi = [Vector(map(fn, zip(*projection))) for fn in (min, max)]
        span = max(hi - lo) * margin
        camera.data.lens = camera.data.sensor_width / span
        camera.data.shift_x, camera.data.shift_y = (lo + hi) / (2 * span)
    else:
        camera.data.type = 'ORTHO'
        camera.data.ortho_scale = size * margin
    scene.render.filepath = str(directory / filename)
    bpy.ops.render.render(write_still=True)


def block_figure(height):
    """Render-only scale guide. The right hand encloses the origin, facing -Y."""
    scale = height / 5
    floor = -2.90
    matte = gray('ScaleGray', 0.62)
    figure = []

    def block(name, center, size, radius=0.055, orientation=None):
        x, y, z = Vector(size) * scale / 2
        a = [Vector((dx, dy, -z)) for dx, dy in [(-x, -y), (x, -y), (x, y), (-x, y)]]
        obj = prism(name, a, [p + Vector((0, 0, 2 * z)) for p in a], [matte], matte, radius * scale)
        obj.location = Vector(center) * scale
        if orientation:
            obj.rotation_euler = orientation.to_euler()
        figure.append(obj)

    def limb(name, start, end, width):
        start, end = Vector(start), Vector(end)
        axis = end - start
        block(name, (start + end) / 2, (width, width, axis.length), orientation=axis.to_track_quat('Z', 'Y'))

    block('Head', (1.50, 1.48, floor + 4.5), (1.18, 1.14, 1), 0.14)
    block('Torso', (1.50, 1.48, floor + 3), (2, 1, 2))
    for i, x in enumerate((1, 2)):
        block(f'Leg{i}', (x, 1.48, floor + 1), (0.985, 1, 2))
    block('LeftArm', (2.975, 1.48, floor + 3), (0.93, 0.96, 2))
    limb('RightArm', (0, 1.48, 1.06), (0, 1.48, -0.59), 0.90)
    limb('Forearm', (0, 1.48, -0.58), (0, 0.14, -0.27), 0.58)
    block('RightHand', (0, 0, -0.05), (0.56, 0.48, 0.45), 0.075)
    bpy.ops.mesh.primitive_plane_add(size=height * 16, location=(0, 0, floor * scale))
    bpy.context.object.is_shadow_catcher = True
    return figure

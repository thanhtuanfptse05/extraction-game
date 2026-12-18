"""X1. Run with blender -b -P assets/source/wpn_rifle_sample.py."""

import sys
from math import cos, pi, radians, sin, tan
from pathlib import Path

import bmesh
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
import blender_lib as lib

# X1, 2026-12-18. All measurements in studs, before shifting the origin to Grip.
# Box: L min/max, H min/max, full thickness. Side profiles: (L, H) vertices.
ID = 'wpn_rifle_sample'
OVERALL = (3.00, 1.44, 0.30)
MAX_TRIANGLES = 2500
BEVEL = 0.03
SMALL_BEVEL = 0.01
CYLINDER_SIDES = 10
METAL, WOOD, RECESS = 'kim_loai', 'go', 'khe'
GRAY = {METAL: 0.23, WOOD: 0.50, RECESS: 0.042}

# 1–6. Receiver and charging handle use the thicknesses approved by Tuán.
RECEIVER_T = 0.24
RECEIVER = (0.72, 1.55, -0.16, 0.12, RECEIVER_T)
COVER = [(0.74, 0.12), (0.80, 0.24), (1.25, 0.24), (1.35, 0.12)]
COVER_T = 0.26
STOCK = [(0.08, 0.12), (0.72, 0.10), (0.72, -0.14), (0.08, -0.45)]
STOCK_T = 0.26
BUTT = (0.00, 0.08, -0.45, 0.12, 0.26)
GRIP = [(0.84, -0.16), (1.05, -0.16), (0.96, -0.62), (0.72, -0.58)]
GRIP_T = 0.22
HANDGUARD_T = 0.30
HANDGUARD = (1.55, 2.20, -0.16, 0.06, HANDGUARD_T)
SLOT_STARTS = (1.68, 1.93)
SLOT_BOTTOM, SLOT_TOP = -0.07, -0.02
SLOT_LENGTH, SLOT_HEIGHT, SLOT_DEPTH = 0.17, 0.05, 0.02
ROUND_STEPS = 6

# 7–10. Cylinders: L min/max, axis H, diameter.
UPPER_TUBE = (1.55, 2.30, 0.20, 0.12)
REAR_CLAMP = (1.62, 1.74, 0.06, 0.30, 0.20)
FRONT_CLAMP = (2.18, 2.32, -0.10, 0.30, 0.20)
BARREL = (2.20, 2.80, 0.00, 0.14)
SIGHT_BASE = (2.42, 2.56, -0.10, 0.10, 0.18)
SIGHT_POST = [(2.42, 0.10), (2.56, 0.10), (2.63, 0.42), (2.49, 0.42)]
SIGHT_T = 0.10
SIGHT_HOLE = [(2.483, 0.20), (2.541, 0.20), (2.552, 0.31)]
MUZZLE = (2.78, 3.00, 0.00, 0.20)
BORE_DEPTH, BORE_DIAMETER = 0.03, 0.10

# 11. Quadratic profiles, with endpoints fixed at the mouth and the sloping base.
MAG_REAR = ((1.34, -0.16), (1.39, -0.63), (1.60, -1.02))
MAG_FRONT = ((1.58, -0.16), (1.62, -0.58), (1.82, -0.93))
MAG_T, MAG_STEPS = 0.18, 7

# 12–15. Right-hand features protrude from the actual receiver face.
GUARD_START, GUARD_END = 1.05, 1.33
GUARD_BOTTOM, GUARD_TOP = -0.33, -0.16
GUARD_SECTION, GUARD_T = 0.04, 0.10
GUARD_SLOPE = 0.03
TRIGGER_TOP_L, TRIGGER_END_L, TRIGGER_BOTTOM = 1.20, 1.17, -0.275
TRIGGER_WIDTH, TRIGGER_T = 0.04, 0.04
LEVER_START, LEVER_END = 1.00, 1.28
LEVER_LENGTH, LEVER_HEIGHT, LEVER_OUT = 0.28, 0.035, 0.03
LEVER_ANGLE, LEVER_H = -8, -0.03
HANDLE_START, HANDLE_END = 1.20, 1.30
HANDLE_BOTTOM, HANDLE_TOP = 0.05, 0.09
HANDLE_LENGTH, HANDLE_HEIGHT, HANDLE_OUT = 0.10, 0.04, 0.03
EJECTION_PORT = (0.95, 1.25, 0.02, 0.07)
REAR_SIGHT = (1.35, 1.55, 0.12, 0.30, 0.22)

# Empty positions are independent of the new receiver thickness. Positive R is right.
RIGHT = Vector((-1, 0, 0))
ANCHORS = {
    'Grip': (0.93, -0.36, 0, lib.FORWARD),
    'Support': (1.88, -0.18, 0, lib.FORWARD),
    'Muzzle': (3.00, 0.00, 0, lib.FORWARD),
    'Mag': (1.46, -0.16, 0, lib.FORWARD),
    'Eject': (1.10, 0.05, 0.15, RIGHT),
    'Back': (1.20, 0.00, -0.15, -RIGHT),
}
GRIP_L, GRIP_H, _, _ = ANCHORS['Grip']
MANNEQUIN_HEIGHT = 5.0
REFERENCE_VIEW = (-1, -0.425, 0.305)
SCALE_VIEW = (-1.15, -1.00, 0.44)


def xyz(length, height, right=0):
    return Vector((-right, GRIP_L - length, height - GRIP_H))


def rectangle(lo, hi, bottom, top):
    return [(lo, bottom), (hi, bottom), (hi, top), (lo, top)]


def profile(name, outline, thickness, material=METAL, width=BEVEL, center=0, rims=False):
    def layer(offset):
        return [xyz(l, h, offset) for l, h in outline]

    return lib.prism(name, layer(center - thickness / 2), layer(center + thickness / 2),
                     materials, materials_by_name[material], width, side_axis=0 if rims else None)


def box(name, spec, material=METAL):
    lo, hi, bottom, top, thickness = spec
    return profile(name, rectangle(lo, hi, bottom, top), thickness, material)


def tube(name, spec, material=METAL):
    start, end, height, diameter = spec
    angles = [2 * pi * i / CYLINDER_SIDES for i in range(CYLINDER_SIDES)]

    def ring(length):
        return [xyz(length, height + diameter * cos(a) / 2, diameter * sin(a) / 2) for a in angles]

    return lib.prism(name, ring(start), ring(end), materials, materials_by_name[material], smooth=True)


def inset_port(receiver):
    """Subdivide the flat right cheek without adding thickness or overlapping faces."""
    bm = bmesh.new()
    bm.from_mesh(receiver.data)
    face = max(bm.faces, key=lambda f: f.normal.dot(RIGHT))
    plane_x = -RECEIVER_T / 2
    assert len(face.verts) == 4 and all(abs(v.co.x - plane_x) < lib.EPS for v in face.verts)
    outer = list(face.verts)
    inner = [bm.verts.new(xyz(l, h, -plane_x)) for l, h in rectangle(*EJECTION_PORT)]
    # Match by winding and corner, even if bevel changes the starting vertex.
    def corner(v, loop):
        center = sum((p.co for p in loop), Vector()) / len(loop)
        return v.co.y > center.y, v.co.z > center.z

    by_corner = {corner(v, inner): v for v in inner}
    inner = [by_corner[corner(v, outer)] for v in outer]
    bm.faces.remove(face)
    for i in range(len(outer)):
        bm.faces.new((outer[i - 1], outer[i], inner[i], inner[i - 1]))
    bm.faces.new(inner).material_index = materials.index(materials_by_name[RECESS])
    bm.to_mesh(receiver.data)
    bm.free()
    receiver.data.update()


def slot(start, side):
    radius = SLOT_HEIGHT / 2
    center_h = (SLOT_BOTTOM + SLOT_TOP) / 2
    ends = ((start + SLOT_LENGTH - radius, -pi / 2), (start + radius, pi / 2))
    outline = []
    for center_l, angle in ends:
        for i in range(ROUND_STEPS + 1):
            a = angle + i * pi / ROUND_STEPS
            outline.append((center_l + radius * cos(a), center_h + radius * sin(a)))
    return profile('SlotCut', outline, SLOT_DEPTH * 2, RECESS, width=0, center=side * HANDGUARD_T / 2)


def controls(body):
    a, b, low, high = GUARD_START, GUARD_END, GUARD_BOTTOM, GUARD_TOP
    w, s = GUARD_SECTION, GUARD_SLOPE
    guard = [(a, high), (a, low), (b - s, low), (b, high),
             (b - w, high), (b - s - w, low + w), (a + w, low + w), (a + w, high)]
    lib.combine(body, profile('Guard', guard, GUARD_T, width=SMALL_BEVEL))
    half = TRIGGER_WIDTH / 2
    trigger = [(TRIGGER_TOP_L - half, high), (TRIGGER_TOP_L + half, high),
               (TRIGGER_END_L + half, TRIGGER_BOTTOM), (TRIGGER_END_L - half, TRIGGER_BOTTOM)]
    lib.combine(body, profile('Trigger', trigger, TRIGGER_T, width=SMALL_BEVEL))

    rise = tan(radians(LEVER_ANGLE)) * LEVER_LENGTH / 2
    half = LEVER_HEIGHT / 2
    lever = [(LEVER_START, LEVER_H - rise - half), (LEVER_END, LEVER_H + rise - half),
             (LEVER_END, LEVER_H + rise + half), (LEVER_START, LEVER_H - rise + half)]
    handle = rectangle(HANDLE_START, HANDLE_END, HANDLE_BOTTOM, HANDLE_TOP)
    assert abs(HANDLE_END - HANDLE_START - HANDLE_LENGTH) < lib.EPS
    assert abs(HANDLE_TOP - HANDLE_BOTTOM - HANDLE_HEIGHT) < lib.EPS
    for name, outline, out in [('Lever', lever, LEVER_OUT), ('Handle', handle, HANDLE_OUT)]:
        lib.combine(body, profile(name, outline, out, center=(RECEIVER_T + out) / 2, width=SMALL_BEVEL))


def build_body():
    body = box('Body', RECEIVER)
    inset_port(body)
    lib.combine(body, profile('Cover', COVER, COVER_T))
    lib.combine(body, profile('Stock', STOCK, STOCK_T, WOOD))
    lib.combine(body, box('Butt', BUTT))
    lib.combine(body, profile('Grip', GRIP, GRIP_T, WOOD, rims=True))
    guard = box('Handguard', HANDGUARD, WOOD)
    for side in (-1, 1):
        for start in SLOT_STARTS:
            lib.combine(guard, slot(start, side), 'DIFFERENCE')
    lib.combine(body, guard)
    lib.combine(body, box('RearSight', REAR_SIGHT))
    lib.combine(body, tube('UpperTube', UPPER_TUBE))
    lib.combine(body, box('RearClamp', REAR_CLAMP))
    lib.combine(body, box('FrontClamp', FRONT_CLAMP))
    lib.combine(body, tube('Barrel', BARREL))
    lib.combine(body, box('SightBase', SIGHT_BASE))
    post = profile('SightPost', SIGHT_POST, SIGHT_T, rims=True)
    lib.combine(post, profile('Window', SIGHT_HOLE, SIGHT_T * 2, width=0), 'DIFFERENCE')
    lib.combine(body, post)
    tip = tube('Muzzle', MUZZLE)
    _, end, height, _ = MUZZLE
    bore = (end - BORE_DEPTH, end + BORE_DEPTH, height, BORE_DIAMETER)
    lib.combine(tip, tube('Bore', bore, RECESS), 'DIFFERENCE')
    lib.combine(body, tip)
    controls(body)
    return body


def build_magazine():
    def curve(spec):
        a, b, c = map(Vector, spec)
        return [a.lerp(b, t).lerp(b.lerp(c, t), t) for t in (i / MAG_STEPS for i in range(MAG_STEPS + 1))]

    return profile('Magazine', curve(MAG_REAR) + curve(MAG_FRONT)[::-1], MAG_T, rims=True)


def validate(objects, anchors):
    result = lib.measure(ID, objects, anchors)
    thick, height, length = result['bounds']['size']
    assert result['triangles'] <= MAX_TRIANGLES
    assert (length, height, thick) == OVERALL
    assert result['parts']['Body']['origin'] == result['attachments']['Att_Grip']['position']
    assert result['parts']['Magazine']['origin'] == result['attachments']['Att_Mag']['position']
    for obj in anchors:
        target_l, target_h, target_r, direction = ANCHORS[obj.name.removeprefix('Att_')]
        assert (xyz(target_l, target_h, target_r) - obj.location).length < lib.EPS
        assert (obj.matrix_world.to_3x3() @ lib.FORWARD - direction).length < lib.EPS
    return result


def report(result):
    for name, part in result['parts'].items():
        print(f"{name}: {part['triangles']} triangles, {part['openEdges']} open edges, "
              f"{part['edgesOverTwoFaces']} edges with >2 faces")
    thick, height, length = result['bounds']['size']
    print(f"Total: {result['triangles']} triangles. L x H x T: {length:.3f} x {height:.3f} x {thick:.3f} stud")
    for name, anchor in result['attachments'].items():
        r, y, z = anchor['position']
        print(f'{name}: L {GRIP_L - z:.2f}, H {GRIP_H + y:.2f}, R {r:.2f}')


def build():
    body, magazine = build_body(), build_magazine()
    anchors = [lib.attachment(name, xyz(l, h, r), direction) for name, (l, h, r, direction) in ANCHORS.items()]
    pivots = {obj.name: obj.location.copy() for obj in anchors}
    lib.finish(body, pivots['Att_Grip'])
    lib.finish(magazine, pivots['Att_Mag'])
    return [body, magazine], anchors


def render_views(scene, meshes):
    lib.studio(scene)
    lib.render(scene, 'side.png', meshes, RIGHT)
    lib.render(scene, 'top.png', meshes, lib.UP, up=-RIGHT)
    lib.render(scene, 'front.png', meshes, lib.FORWARD)
    lib.render(scene, 'ref_angle.png', meshes, REFERENCE_VIEW, perspective=True)
    figure = lib.block_figure(MANNEQUIN_HEIGHT)
    lib.render(scene, 'scale.png', meshes + figure, SCALE_VIEW)
    assert lib.bounds(figure)['size'][1] == MANNEQUIN_HEIGHT


if __name__ == '__main__':
    scene = lib.reset(ID)
    materials_by_name = {name: lib.gray(name, gray) for name, gray in GRAY.items()}
    materials = list(materials_by_name.values())
    meshes, empties = build()
    meta = validate(meshes, empties)
    lib.export(meta, meshes, empties)
    render_views(scene, meshes)
    report(meta)

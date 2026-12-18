"""X1. Run with blender -b -P assets/source/wpn_rifle_sample.py."""

import sys
from math import cos, pi, radians, sin
from pathlib import Path

import bmesh
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
import blender_lib as lib

# X1 revision 1. Visible L/H profiles in studs, before shifting the origin to Grip.
# Boxes: L min/max, H min/max, full thickness. Cylinders: L min/max, axis H, diameter.
ID = 'wpn_rifle_sample'
OVERALL = (3.00, 1.26, 0.36)
MAX_TRIANGLES = 2500
BEVEL, MID_BEVEL, SMALL_BEVEL = 0.03, 0.02, 0.01
STOCK_BEVEL = 0.05
JOIN = 0.015
JOINT_TAPER = 0.25
CYLINDER_SIDES = 10
METAL, WOOD, RECESS = 'kim_loai', 'go', 'khe'
GRAY = {METAL: 0.23, WOOD: 0.50, RECESS: 0.042}

# 1–6. Preserve the kinks on the stock, grip and handguard.
RECEIVER_T = 0.30
RECEIVER = (0.52, 1.375, -0.17, 0.10, RECEIVER_T)
GRIP_MOUNT = (0.54, 0.80, -0.22, -0.17, 0.20)
COVER = [(0.54, 0.10), (0.66, 0.21), (0.93, 0.21), (1.02, 0.15), (1.02, 0.10)]
COVER_T = 0.26
COVER_STEP = (1.00, 1.17, 0.10, 0.15, COVER_T)
STOCK = [(0.08, 0.10), (0.38, 0.10), (0.46, 0.06), (0.52, 0.06),
         (0.52, -0.17), (0.36, -0.26), (0.28, -0.35), (0.08, -0.42)]
STOCK_T = 0.26
BUTT = (0.00, 0.08, -0.44, 0.12, 0.28)
GRIP = [(0.555, -0.22), (0.785, -0.22), (0.69, -0.58), (0.60, -0.61), (0.43, -0.535)]
GRIP_T = 0.22
HANDGUARD = [(1.375, -0.19), (1.63, -0.19), (1.70, -0.15),
             (2.085, -0.15), (2.085, 0.10), (1.375, 0.10)]
HANDGUARD_T = 0.30
SLOT_STARTS = (1.58, 1.81)
SLOT_BOTTOM, SLOT_TOP = -0.08, -0.02
SLOT_LENGTH, SLOT_HEIGHT, SLOT_DEPTH = 0.175, 0.06, 0.02
ROUND_STEPS = 6

# 7–10. The tube ends extend into their neighbours only inside the joints.
UPPER_TUBE = (1.375, 2.04, 0.19, 0.10)
REAR_CLAMP = (1.46, 1.57, 0.10, 0.26, 0.20)
FRONT_CLAMP = [(2.04, 0.27), (2.20, 0.27), (2.20, -0.13),
               (2.085, -0.13), (2.085, 0.10), (2.04, 0.10)]
FRONT_CLAMP_T = 0.20
BARREL = (2.20, 2.73, 0.00, 0.14)
SIGHT_BASE = (2.45, 2.63, -0.11, 0.08, 0.20)
SIGHT_POST = [(2.47, 0.08), (2.66, 0.08), (2.71, 0.31), (2.54, 0.31)]
SIGHT_T = 0.18
SIGHT_HOLE = [(2.535, 0.14), (2.625, 0.14), (2.62, 0.23)]
MUZZLE = (2.73, 3.00, 0.00, 0.20)
BORE_DEPTH, BORE_DIAMETER = 0.03, 0.10

# 11. Two quadratic Bézier curves, followed by the separate foot profile.
MAG_REAR = ((1.08, -0.17), (1.081, -0.59), (1.33, -0.91))
MAG_FRONT = ((1.37, -0.17), (1.401, -0.5285), (1.60, -0.705))
MAG_T, MAG_STEPS = 0.18, 10
MAG_FOOT = [(1.314, -0.922), (1.616, -0.693), (1.637, -0.721), (1.335, -0.950)]
MAG_FOOT_T = 0.22

# 12–15. The right-hand controls protrude from the flat cheek.
GUARD = [(0.74, -0.30), (1.03, -0.34), (1.07, -0.30), (1.07, -0.17),
         (1.03, -0.17), (1.03, -0.29), (0.74, -0.26)]
GUARD_T = 0.08
TRIGGER_START, TRIGGER_END = 0.89, 0.96
TRIGGER_BOTTOM, TRIGGER_TOP = -0.27, -0.17
TRIGGER_WIDTH, TRIGGER_T = 0.04, 0.04
LEVER = [(0.83, -0.10), (1.11, -0.04), (1.11, 0.00), (0.83, -0.06)]
LEVER_OUT = 0.04
HANDLE_START, HANDLE_END = 0.93, 0.99
HANDLE_BOTTOM, HANDLE_TOP = 0.02, 0.07
HANDLE_LENGTH, HANDLE_HEIGHT, HANDLE_OUT = 0.06, 0.05, 0.06
EJECTION_PORT = (0.74, 0.95, 0.03, 0.08)
REAR_SIGHT = (1.17, 1.375, 0.10, 0.27, 0.24)

# Claude's attachment table. R is positive to the holder's right.
RIGHT = Vector((-1, 0, 0))
ANCHORS = {
    'Grip': (0.60, -0.40, 0, lib.FORWARD),
    'Support': (1.75, -0.15, 0, lib.FORWARD),
    'Muzzle': (3.00, 0.00, 0, lib.FORWARD),
    'Mag': (1.22, -0.17, 0, lib.FORWARD),
    'Eject': (0.85, 0.06, 0.15, RIGHT),
    'Back': (1.00, 0.00, -0.15, -RIGHT),
}
GRIP_L, GRIP_H, _, _ = ANCHORS['Grip']
MANNEQUIN_HEIGHT = 5.0
REF_YAW, REF_ELEVATION = radians(14), radians(10)
REFERENCE_VIEW = (-cos(REF_YAW) * cos(REF_ELEVATION), -sin(REF_YAW) * cos(REF_ELEVATION), sin(REF_ELEVATION))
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


def box(name, spec, width=BEVEL, seat=0):
    lo, hi, bottom, top, thickness = spec
    return profile(name, rectangle(lo, hi, bottom - seat, top), thickness, width=width)


def tube(name, spec, material=METAL, join_ends=False):
    start, end, height, diameter = spec
    if join_ends:
        start -= JOIN
        end += JOIN
    angles = [2 * pi * i / CYLINDER_SIDES for i in range(CYLINDER_SIDES)]

    def ring(length):
        return [xyz(length, height + diameter * cos(a) / 2, diameter * sin(a) / 2) for a in angles]

    return lib.prism(name, ring(start), ring(end), materials, materials_by_name[material], smooth=True)


def paint_port(receiver):
    """Split the surface by the L/H rectangle, including its last strip on the upper bevel."""
    bm = bmesh.new()
    bm.from_mesh(receiver.data)
    lo, hi, bottom, top = EJECTION_PORT
    for l, h, normal in [(lo, bottom, lib.FORWARD), (hi, top, lib.FORWARD),
                         (lo, bottom, lib.UP), (hi, top, lib.UP)]:
        faces = [f for f in bm.faces if f.normal.dot(RIGHT) > lib.EPS and f.normal.z >= -lib.EPS]
        edges = dict.fromkeys(e for f in faces for e in f.edges)
        verts = dict.fromkeys(v for e in edges for v in e.verts)
        bmesh.ops.bisect_plane(bm, geom=[*faces, *edges, *verts], dist=lib.EPS,
                               plane_co=xyz(l, h), plane_no=normal)
        bm.normal_update()
    for f in bm.faces:
        _, y, z = f.calc_center_median()
        if f.normal.dot(RIGHT) > lib.EPS and lo < GRIP_L - y < hi and bottom < GRIP_H + z < top:
            f.material_index = materials.index(materials_by_name[RECESS])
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


def joint(obj, direction, offset=None):
    """Extend a contact face into its neighbour without shifting the visible profile."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    faces = [f for f in bm.faces if f.normal.dot(direction) > 1 - lib.EPS]
    if not faces:
        raise ValueError(f'{obj.name}: missing joint face {direction}')
    contact = max(faces, key=lambda f: f.calc_area())
    cap = bmesh.ops.extrude_discrete_faces(bm, faces=[contact])['faces'][0]
    center = cap.calc_center_median()
    shift = JOIN * direction
    if offset is not None:
        shift += offset
    # Taper the hidden end so it never shares a plane with the adjacent outer wall.
    for v in cap.verts:
        v.co = v.co.lerp(center, JOINT_TAPER) + shift
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    return obj


def controls(body):
    guard = profile('Guard', GUARD, GUARD_T, width=SMALL_BEVEL, rims=True)
    lib.combine(body, joint(guard, lib.UP))
    trigger = [(TRIGGER_START, TRIGGER_TOP), (TRIGGER_START + TRIGGER_WIDTH, TRIGGER_TOP),
               (TRIGGER_END, TRIGGER_BOTTOM), (TRIGGER_END - TRIGGER_WIDTH, TRIGGER_BOTTOM)]
    bar = profile('Trigger', trigger, TRIGGER_T, width=SMALL_BEVEL, rims=True)
    lib.combine(body, joint(bar, lib.UP))

    handle = rectangle(HANDLE_START, HANDLE_END, HANDLE_BOTTOM, HANDLE_TOP)
    assert abs(HANDLE_END - HANDLE_START - HANDLE_LENGTH) < lib.EPS
    assert abs(HANDLE_TOP - HANDLE_BOTTOM - HANDLE_HEIGHT) < lib.EPS
    for name, outline, out in [('Lever', LEVER, LEVER_OUT), ('Handle', handle, HANDLE_OUT)]:
        control = profile(name, outline, out + JOIN, center=(RECEIVER_T + out - JOIN) / 2,
                          width=SMALL_BEVEL, rims=True)
        lib.combine(body, control)


def build_body():
    body = joint(box('Body', RECEIVER), lib.FORWARD)
    paint_port(body)
    cover = profile('Cover', COVER, COVER_T, rims=True)
    lib.combine(body, joint(cover, -lib.UP))
    # Tuck the step joint below the sight chamfer. Seat the sight less than
    # its bevel to clear the handguard at the shared upper corner.
    step = box('Step', COVER_STEP, MID_BEVEL, seat=MID_BEVEL)
    lib.combine(body, joint(step, lib.FORWARD, -lib.UP * JOIN / 2))
    stock = profile('Stock', STOCK, STOCK_T, WOOD, STOCK_BEVEL, rims=True)
    lib.combine(body, joint(stock, lib.FORWARD))
    lib.combine(body, joint(box('Butt', BUTT), lib.FORWARD))
    mount = box('GripMount', GRIP_MOUNT, MID_BEVEL)
    lib.combine(body, joint(mount, lib.UP))
    lib.combine(body, joint(profile('Grip', GRIP, GRIP_T, WOOD, rims=True), lib.UP))

    guard = profile('Handguard', HANDGUARD, HANDGUARD_T, WOOD, rims=True)
    for side in (-1, 1):
        for start in SLOT_STARTS:
            lib.combine(guard, slot(start, side), 'DIFFERENCE')
    lib.combine(body, guard)
    lib.combine(body, box('RearSight', REAR_SIGHT, MID_BEVEL, seat=JOIN))
    lib.combine(body, joint(box('RearClamp', REAR_CLAMP, MID_BEVEL), -lib.UP))
    clamp = profile('FrontClamp', FRONT_CLAMP, FRONT_CLAMP_T, width=MID_BEVEL, rims=True)
    lib.combine(body, joint(clamp, -lib.FORWARD))
    lib.combine(body, tube('UpperTube', UPPER_TUBE, join_ends=True))
    lib.combine(body, tube('Barrel', BARREL, join_ends=True))
    base = box('SightBase', SIGHT_BASE, MID_BEVEL)
    lib.combine(body, joint(base, lib.UP))
    post = profile('SightPost', SIGHT_POST, SIGHT_T, width=MID_BEVEL, rims=True)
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

    outline = curve(MAG_REAR) + curve(MAG_FRONT)[::-1]
    mag = profile('Magazine', outline, MAG_T, rims=True)
    delta_l, delta_h = Vector(MAG_FRONT[-1]) - Vector(MAG_REAR[-1])
    normal = Vector((0, -delta_h, -delta_l)).normalized()
    joint(mag, normal)
    foot = profile('MagazineFoot', MAG_FOOT, MAG_FOOT_T, width=SMALL_BEVEL, rims=True)
    lib.combine(mag, foot)
    return mag


def validate(objects, anchors):
    result = lib.measure(ID, objects, anchors)
    thick, height, length = result['bounds']['size']
    assert result['triangles'] <= MAX_TRIANGLES
    assert (length, height, thick) == OVERALL
    assert result['parts']['Body']['origin'] == result['attachments']['Att_Grip']['position']
    assert result['parts']['Magazine']['origin'] == result['attachments']['Att_Mag']['position']
    # Each object has one closed, oriented shell. Check its Euler characteristic
    # for unintended holes at bevels: two tube gaps, trigger guard, sight window.
    openings = {'Body': 4, 'Magazine': 0}
    for obj in objects:
        mesh = obj.data
        chi = len(mesh.vertices) - len(mesh.edges) + len(mesh.polygons)
        assert chi == 2 - 2 * openings[obj.name], f'{obj.name}: unexpected opening count'
        assert len({tuple(sorted(p.vertices)) for p in mesh.polygons}) == len(mesh.polygons)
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
    lib.render(scene, 'ref_angle.png', meshes, REFERENCE_VIEW)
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

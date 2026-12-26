"""Bang anh theo nhom: moi hang mot lan render truc giao, roi ghep va ghi ten bang PIL.
Dung: python3 -I sheet.py <rows.json> <out.png> [samples]
rows.json: [{"title": ..., "items": ["ten", "kit:ten_co_san", ...], "rot": {"ten": do}}]"""
import sys, json, math, glob, time
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import duong_dan
import bpy, mathutils
from bpy_extras.object_utils import world_to_camera_view
import kitlib
kitlib.load_style(duong_dan.style())
import importlib
from PIL import Image, ImageDraw, ImageFont

rows = json.load(open(sys.argv[1])); out = sys.argv[2]; samples = int(sys.argv[3]) if len(sys.argv) > 3 else 48
mods = sys.argv[4].split(',') if len(sys.argv) > 4 else ['models_b1']
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
need = {i[4:] for r in rows for i in r['items'] if i.startswith('kit:')} | {'barrel'}
kit = {}
for f in glob.glob(duong_dan.kit_blend()):
    with bpy.data.libraries.load(f) as (a, b):
        b.objects = [n for n in a.objects if n in need]
    for o in b.objects:
        if o is not None: kit[o.name.split('.')[0]] = o
mat = kit['barrel'].data.materials[0]
new = {}
for mn in mods:
    B = importlib.import_module(mn)
    for name, group, fn, kw in B.REG:
        if not any(name in r['items'] for r in rows): continue
        m = kitlib.Model(name, group, ground=kw.get('ground', True), ao=kw.get('ao', 1.0)); fn(m); m.bake()
        new[name] = (kitlib.to_blender(m, bpy, mat), m)

lin = lambda h: tuple(((int(h[i:i + 2], 16) / 255) ** 2.2) for i in (1, 3, 5)) + (1,)
g = bpy.data.materials.new('ground'); g.use_nodes = True
bs = g.node_tree.nodes['Principled BSDF']; bs.inputs['Base Color'].default_value = lin('#CBC9C2'); bs.inputs['Roughness'].default_value = 1.0
me = bpy.data.meshes.new('gr'); S = 4000
me.from_pydata([(-S, -S, 0), (S, -S, 0), (S, S, 0), (-S, S, 0)], [], [(0, 1, 2, 3)]); me.materials.append(g)
sc.collection.objects.link(bpy.data.objects.new('gr', me))
sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = samples
try: sc.cycles.use_denoising = True
except Exception: pass
sc.cycles.max_bounces = 3; sc.cycles.diffuse_bounces = 2
sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
bg = w.node_tree.nodes['Background']; bg.inputs[0].default_value = (0.64, 0.75, 0.95, 1); bg.inputs[1].default_value = 1.0
sun = bpy.data.lights.new('s', 'SUN'); so = bpy.data.objects.new('s', sun); sc.collection.objects.link(so)
sun.energy = 3.0; sun.angle = math.radians(2.0); sun.color = (1.0, 0.95, 0.88); so.rotation_euler = (math.radians(50), 0, math.radians(-128))
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
cam.type = 'ORTHO'; cam.clip_end = 5000
ELEV, AZ = math.radians(28), math.radians(-58)
view = mathutils.Vector((math.cos(ELEV) * math.cos(AZ), math.cos(ELEV) * math.sin(AZ), math.sin(ELEV)))
RIGHT = mathutils.Vector((-math.sin(AZ), math.cos(AZ), 0)); FWD = mathutils.Vector((math.cos(AZ), math.sin(AZ), 0))
W = 1900; imgs = []
try: font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 22); fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 26); fs = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
except Exception: font = fb = fs = ImageFont.load_default()
placed = []
for ri, r in enumerate(rows):
    for o in placed: o.hide_render = True
    hidden = placed; placed = []
    gap = r.get('gap', 3.0); slot_min = 0.0
    for _pass in range(3):
        for o in placed: bpy.data.objects.remove(o)
        placed = []; x = 0.0; labels = []; zmax = 0
        for it in r['items']:
            iskit = it.startswith('kit:'); nm = it[4:] if iskit else it
            src = kit[nm] if iskit else new[nm][0]
            o = bpy.data.objects.new(nm + '_s%d' % ri, src.data); sc.collection.objects.link(o)
            rz = math.radians(r.get('rot', {}).get(nm, 0)); o.rotation_euler = (0, 0, rz)
            bb = [mathutils.Matrix.Rotation(rz, 4, 'Z') @ mathutils.Vector(c) for c in src.bound_box]
            us = [c.dot(RIGHT) for c in bb]; vs = [c.dot(FWD) for c in bb]; z0 = min(c.z for c in bb); z1 = max(c.z for c in bb)
            lift = -z0 if z0 < -0.2 and not r.get('nolift') else 0.0
            wu = max(us) - min(us); slot = max(wu + gap, slot_min)
            o.location = RIGHT * (x + (slot - wu) / 2 - min(us)) + FWD * (-(min(vs) + max(vs)) / 2) + mathutils.Vector((0, 0, lift))
            sz = [max(c[i] for c in src.bound_box) - min(c[i] for c in src.bound_box) for i in range(3)]
            labels.append((nm, iskit, RIGHT * (x + slot / 2), tuple(round(v, 1) for v in sz), None if iskit else new[nm][1].stats()['tris']))
            x += slot; zmax = max(zmax, z1 + lift)
            placed.append(o)
        slot_min = 215.0 * (x * 1.06) / W
    gap = 0.0
    width = x - gap
    # khung nhin: tam hang, ti le truc giao vua chieu rong
    ctr = RIGHT * (width / 2) + mathutils.Vector((0, 0, zmax * 0.42))
    co.location = ctr + view * 800; co.rotation_euler = (-view).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.view_layer.update()
    # do rong hinh chieu
    pts = []
    for o in placed:
        for c in o.bound_box: pts.append(o.matrix_world @ mathutils.Vector(c))
    inv = co.matrix_world.inverted(); cs = [inv @ p for p in pts]
    wx = max(c.x for c in cs) - min(c.x for c in cs); wy = max(c.y for c in cs) - min(c.y for c in cs)
    mx = (max(c.x for c in cs) + min(c.x for c in cs)) / 2; my = (max(c.y for c in cs) + min(c.y for c in cs)) / 2
    co.location = co.location + co.matrix_world.to_3x3() @ mathutils.Vector((mx, my, 0))
    margin = 1.10
    cam.ortho_scale = wx * margin
    H = int(W * wy / (wx * margin)) + 90
    H = max(H, 260)
    sc.render.resolution_x = W; sc.render.resolution_y = H; sc.render.filepath = duong_dan.tam('_row%d.png' % ri)
    bpy.context.view_layer.update()
    t = time.time(); bpy.ops.render.render(write_still=True); print('row', ri, 'render %.0fs' % (time.time() - t), W, H, flush=True)
    rim = Image.open(sc.render.filepath).convert('RGB')
    im = Image.new('RGB', (W, H + 84), rim.getpixel((W - 4, 3))); im.paste(rim, (0, 0)); d = ImageDraw.Draw(im)
    for nm, iskit, p, size, tris in labels:
        v = world_to_camera_view(sc, co, p); px = min(W - 100, max(100, v.x * W))
        txt = nm
        tw = d.textlength(txt, font=font); px = min(W - tw / 2 - 8, max(tw / 2 + 8, px))
        d.text((px - tw / 2, H + 4), txt, fill=(60, 58, 78) if not iskit else (128, 126, 138), font=font)
        t2 = '%g x %g x %g' % size
        tw = d.textlength(t2, font=fs); d.text((px - tw / 2, H + 31), t2, fill=(112, 110, 124), font=fs)
        if tris is None:
            t3 = 'đang có trong bộ kit'; tw = d.textlength(t3, font=fs); d.text((px - tw / 2, H + 53), t3, fill=(128, 126, 138), font=fs)
        if tris is not None:
            t3 = '%d tam giác' % tris; tw = d.textlength(t3, font=fs); d.text((px - tw / 2, H + 53), t3, fill=(112, 110, 124), font=fs)
    d.text((18, 12), r['title'], fill=(60, 58, 78), font=fb)
    imgs.append(im)
tot = sum(i.height for i in imgs) + 8 * (len(imgs) - 1)
sheet = Image.new('RGB', (W, tot), (217, 215, 208)); y = 0
for i in imgs:
    sheet.paste(i, (0, y)); y += i.height + 8
sheet.save(out); print('saved', out, sheet.size)

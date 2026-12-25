"""Dung file .blend tu ground.npz va ve anh xem truoc. Dung: python3 -I ground_blend.py <ground_dir> <out.blend> <top.png> <close.png> [cx cz]"""
import sys, json, math
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import duong_dan
import bpy, numpy as np
from mathutils import Vector
gd, outb, top, close = sys.argv[1:5]
cxz = (float(sys.argv[5]), float(sys.argv[6])) if len(sys.argv) > 6 else None
d = np.load(gd + '/ground.npz'); info = json.load(open(gd + '/ground_info.json'))
bpy.ops.wm.read_factory_settings(use_empty=True)
with bpy.data.libraries.load(duong_dan.kit_blend('cover_obstacles.blend')) as (a, b):
    b.materials = [n for n in a.materials if n.startswith('matte_clay')][:1]
mat = b.materials[0]; mat.name = 'matte_clay'
names = sorted({k.rsplit('|', 1)[0] for k in d.files})
cols = {}
for key in names:
    kind, name = key.split('|')
    v = d[key + '|verts']; t = d[key + '|tris']; c = d[key + '|cols']; o = d[key + '|origin']
    me = bpy.data.meshes.new(name)
    # Roblox (x, y, z) -> Blender (x, -z, y)
    bv = np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1)
    me.from_pydata(bv.tolist(), [], t.tolist()); me.update()
    ca = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    rgba = np.concatenate([np.repeat(lin, 3, axis=0), np.ones((len(c) * 3, 1))], 1).astype(np.float32)
    ca.data.foreach_set('color', rgba.ravel())
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me); ob.location = (float(o[0]), -float(o[2]), float(o[1]))
    cn = 'terrain_ground' if kind == 'g' else 'water'
    if cn not in cols:
        cols[cn] = bpy.data.collections.new(cn); bpy.context.scene.collection.children.link(cols[cn])
    cols[cn].objects.link(ob)
bpy.ops.wm.save_as_mainfile(filepath=outb)
print('saved', outb, len(names), 'objects')
sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = w.node_tree.nodes['Background']; bg.inputs[0].default_value = (0.64, 0.75, 0.95, 1); bg.inputs[1].default_value = 1.0
sun = bpy.data.objects.new('sun', bpy.data.lights.new('sun', 'SUN')); sun.data.energy = 3.0; sun.data.angle = math.radians(2); sun.rotation_euler = (math.radians(48), 0, math.radians(35)); sc.collection.objects.link(sun)
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
x0, z0, x1, z1 = info['bounds']
cam.data.type = 'ORTHO'; cam.data.ortho_scale = max(x1 - x0, z1 - z0); cam.data.clip_end = 5000
cam.location = ((x0 + x1) / 2, -(z0 + z1) / 2, 1500); cam.rotation_euler = (0, 0, 0)
sc.render.resolution_x = 1900; sc.render.resolution_y = int(1900 * (z1 - z0) / (x1 - x0)); sc.render.filepath = top
bpy.ops.render.render(write_still=True)
if cxz:
    cam.data.type = 'PERSP'; cam.data.lens = 28
    tgt = Vector((cxz[0], -cxz[1], 0)); cam.location = tgt + Vector((-150, -190, 120))
    cam.rotation_euler = (tgt - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.resolution_x = 1900; sc.render.resolution_y = 1000; sc.render.filepath = close; sc.cycles.samples = 32
    bpy.ops.render.render(write_still=True)

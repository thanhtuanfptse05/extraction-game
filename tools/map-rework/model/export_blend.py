"""Ghi cac model cua mot dot ra mot file .blend: moi nhom mot collection, moi model mot object, xep thanh hang.
Dung: python3 -I export_blend.py <ten module> <out.blend> <stats.json>"""
import sys, json, glob
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import duong_dan
import bpy, kitlib, importlib
kitlib.load_style(duong_dan.style())
B = importlib.import_module(sys.argv[1])
bpy.ops.wm.read_factory_settings(use_empty=True)
with bpy.data.libraries.load(duong_dan.kit_blend('cover_obstacles.blend')) as (a, b):
    b.materials = [n for n in a.materials if n.startswith('matte_clay')][:1]
mat = b.materials[0]; mat.name = 'matte_clay'
cols = {}; cur = {}; stats = []
for name, group, fn, kw in B.REG:
    m = kitlib.Model(name, group, ground=kw.get('ground', True), ao=kw.get('ao', 1.0), note=kw.get('note', '')); fn(m); m.bake()
    o = kitlib.to_blender(m, bpy, mat)
    if group not in cols:
        c = bpy.data.collections.new(group); bpy.context.scene.collection.children.link(c); cols[group] = c; cur[group] = 0.0
    cols[group].objects.link(o)
    s = m.stats(); xs = [v[0] for v in m.verts]
    o.location = (cur[group] - min(xs), -40.0 * list(cols).index(group), 0); cur[group] += s['size'][0] + 4
    stats.append(s)
bpy.ops.wm.save_as_mainfile(filepath=sys.argv[2])
json.dump({'style': kitlib.PACK, 'models': stats}, open(sys.argv[3], 'w'), ensure_ascii=False, indent=1)
print('saved', sys.argv[2], len(stats), 'models', sum(s['tris'] for s in stats), 'tris')

"""Read-only Blender extraction. Run from the planning worktree with --disable-autoexec."""
import bpy, json, numpy as np
from mathutils import Matrix
from pathlib import Path

root = Path.cwd().parent
out = Path('build/qh/raw').resolve()
out.mkdir(exist_ok=True, parents=True)
cache = {}
records = json.loads((out/'sources.json').read_text()) if (out/'sources.json').exists() else {}

def open_scene(folder, name):
    global src, deps
    cache.clear()
    src = root / ('extraction-game-'+folder) / 'assets/export'
    if folder == 'vien-can-cu':
        src = src/'vien-can-cu'/('prop_'+name+'.blend')
    else:
        src = src/'environment'/('prop_'+name)/('prop_'+name+'.blend')
    if name=='base_yard':
        import zipfile
        archive=root/'extraction-game-command11/Can-Cu-85-Bao-Duong.zip'
        src=out/'prop_base_yard.blend'
        with zipfile.ZipFile(archive) as z:
            src.write_bytes(z.read(src.name))
    bpy.ops.wm.open_mainfile(filepath=str(src), load_ui=False, use_scripts=False)
    deps = bpy.context.evaluated_depsgraph_get()
    return bpy.context.scene.collection

def geometry(o):
    key = o.as_pointer()
    if key in cache:
        return cache[key]
    ev = o.evaluated_get(deps)
    m = ev.to_mesh()
    m.calc_loop_triangles()
    v = np.empty(len(m.vertices)*3, 'f')
    m.vertices.foreach_get('co', v)
    tri = np.empty(len(m.loop_triangles)*3, 'i')
    m.loop_triangles.foreach_get('vertices',tri)
    mid = np.empty(len(m.loop_triangles),'i')
    m.loop_triangles.foreach_get('material_index',mid)
    colors = np.array([list(a.diffuse_color[:3]) if a else [.38]*3 for a in m.materials] or [[.38]*3])
    col = colors[np.minimum(mid,len(colors)-1)]
    attr = m.color_attributes.active_color
    if attr and attr.domain in ('CORNER','POINT') and len(attr.data):
        rgba = np.empty(4*len(attr.data),'f')
        attr.data.foreach_get('color',rgba)
        ix = tri
        if attr.domain=='CORNER':
            ix = np.empty_like(tri)
            m.loop_triangles.foreach_get('loops', ix)
        col = rgba.reshape(-1,4)[ix[::3],:3]
    cache[key] = v.reshape(-1,3),tri.reshape(-1,3),np.rint(np.clip(col,0,1)*255).astype('uint8')
    ev.to_mesh_clear()
    return cache[key]

def save(key, objects):
    verts, faces, colors = [], [], []
    count=0
    def walk(o, parent):
        nonlocal count
        mat = parent @ o.matrix_world
        if o.instance_collection:
            c = o.instance_collection
            for part in c.all_objects:
                walk(part,mat @ Matrix.Translation(-c.instance_offset))
        elif o.type=='MESH' and not o.name.startswith('scale_dummy'):
            v,t,col = geometry(o)
            if not len(t): return
            a = np.asarray(mat,dtype='f')
            coords = v @ a[:3,:3].T + a[:3,3]
            if key=='mountain' and np.ptp(coords[:,0])>557 and np.ptp(coords[:,1])>425:
                print('preview ground',o.name,flush=True)
                return
            verts.append(coords)
            faces.append((t if mat.to_3x3().determinant()>0 else t[:,::-1])+count)
            colors.append(col)
            count+=len(v)
    for ob in objects:
        walk(ob,Matrix.Identity(4))
    v,t,c = map(np.concatenate,(verts,faces,colors))
    used,inv=np.unique(t.flatten(),return_inverse=True)
    v=v[used]
    t=inv.reshape(-1,3).astype('uint32')
    print('MESH',key,len(t),np.ptp(v,axis=0),v.min(0),flush=True)
    np.savez(out/(key+'.npz'),v=v,t=t,c=c)
    records[key]=dict(source=src.name, triangles=len(t))
    (out/'sources.json').write_text(json.dumps(records,indent=2))

import sys

def southeast():
    global src, deps
    for key in ('se_recon','se_pad','se_relief','se_dock','se_burner','se_plaza'):
        cache.clear()
        src=root/'extraction-game-sanh-can-cu/assets/export/environment/prop_southeast'/(key+'.blend')
        bpy.ops.wm.open_mainfile(filepath=str(src),load_ui=False,use_scripts=False)
        deps=bpy.context.evaluated_depsgraph_get()
        save(key,bpy.data.collections[key+'_Assembly'].all_objects)

if '--southeast' in sys.argv:
    southeast()
    raise SystemExit(0)

def east():
    southeast()
    open_scene('sanh-can-cu','command')
    for key in json.loads(Path('tools/quy-hoach/east.json').read_text(encoding='utf8')):
        save('kit_'+key,bpy.data.collections['prop_command_'+key].all_objects)
    s=open_scene('sanh-can-cu','range_04')
    save('range04',[o for c in s.children if c.name in ('prop_range_04_assembly','prop_range_04_roof') for o in c.all_objects])

if '--east' in sys.argv:
    east()
    raise SystemExit(0)

def daily():
    for name, parts in json.loads(Path('tools/quy-hoach/daily.json').read_text(encoding='utf8')).items():
        open_scene('sanh-can-cu',name)
        prefix='prop_infra_' if name=='infrastructure' else 'prop_communal_'
        for part in parts:
            c=bpy.data.collections.get(prefix+part)
            if not c: raise ValueError(part)
            save('unit_'+part,c.all_objects)

if '--daily' in sys.argv:
    daily()
    raise SystemExit(0)

def foothill():
    east()
    daily()
    # The terrain is a 2D planning layer. Keep the existing interior and portal.
    scene = open_scene('sanh-can-cu','massif_09')
    core = [o for c in scene.children if c.name[:2].isdigit() and c.name[2:4]=='  ' for o in c.all_objects]
    core.extend(o for o in scene.all_objects if o.name == 'Gate casing')
    save('shelter',core)
    open_scene('sanh-can-cu','infrastructure')
    for part in json.loads(Path('tools/quy-hoach/districts.json').read_text(encoding='utf8')):
        c=bpy.data.collections.get('prop_infra_'+part)
        if not c: raise ValueError(part)
        save('unit_'+part,c.all_objects)

if '--foothill' in sys.argv:
    foothill()
    raise SystemExit(0)
yard_only="--yard" in sys.argv
edge_only="--edge" in sys.argv
if not yard_only and not edge_only:
    records.clear()
for name,prefix in [] if yard_only or edge_only else [('residential','res'),('market','market')]:
    s=open_scene('sanh-can-cu',name)
    objs=sorted([o for o in s.all_objects if o.instance_collection and o.name.startswith('prop_'+prefix+'_') and o.name.split('_')[2].isdigit()],key=lambda o:o.name)
    assert len(objs)==(20 if prefix=='res' else 18),len(objs)
    for i,o in enumerate(objs):
        save(prefix+str(i+1),o.instance_collection.all_objects)

for name,key in [('range','range'),('tavern','tavern'),('communal','farm'),('convoy','cars'),('infrastructure','infra'),('base_yard','command'),('massif_09','mountain')]:
    if edge_only or (yard_only and key!='command'): continue
    s=open_scene('command11' if key=='command' else 'sanh-can-cu',name)
    cols=[c for c in s.children if not c.hide_render and not any(f in c.name for f in ['Preview','Review','Study','Loose'])]
    print('INCLUDED',key,[c.name for c in cols],flush=True)
    save(key,[o for c in cols for o in c.all_objects])
    if key=='command':
        save('yard',[o for c in cols if c.name[:2] not in ('10','11','12','13') for o in c.all_objects])
        for c in cols:
            if c.name[:2] in ['10','11','12','13']:
                save('hq'+c.name[:2],c.all_objects)
    if key=='infra':
        for i,c in enumerate(cols[0].children):
            print('infra',c.name,flush=True)
            if len(c.all_objects): save('infra'+str(i),c.all_objects)
for name in [] if yard_only else ['line','perimeter']:
    s=open_scene('vien-can-cu',name)
    if name=='perimeter':
        save('turnwall',[part for o in s.all_objects if o.type=='EMPTY' and o.name.split('.')[0] in ('prop_corner','prop_wall') for part in o.children])
    if edge_only: continue
    save(name,s.all_objects)
    for o in s.all_objects:
        if o.type=='EMPTY':
            key=o.name.split('.')[0].removeprefix('prop_')
            if key not in records and key!='corner':
                save(key,o.children)
            elif key=='corner':
                save(key,o.children)



if not yard_only and not edge_only: foothill()

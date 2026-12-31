from pathlib import Path
src=Path('tools/icons/render79.py')
__file__=str(src.resolve())
exec(src.read_text(encoding="utf8").split("def bone")[0])
db=json.loads(Path('build/all79.json').read_text())
guns={}
for key in ['ak_47','m4a1','glock_17','colt_python','remington_870','mp5']:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    assemble(db['wpn_'+key])
    bpy.context.view_layer.update()
    rows=[]
    for o in icon.meshes():
        me=o.data
        me.calc_loop_triangles()
        m=rot(-8,'Y')@rot(-3,'Z')@o.matrix_world
        wood='_go' in o.name or (key=='ak_47' and 'tay_cam' in o.name)
        part=1 if wood else 2 if any(s in o.name for s in ('tay_cam','bang_hop','khung','op_','bang_rut')) else 3 if 'dan_' in o.name else 0
        vs=[list(m@v.co) for v in me.vertices]
        rows.append([part,vs,[list(t.vertices) for t in me.loop_triangles]])
    guns[key]=rows
Path('build/guns83.js').write_text('const guns='+json.dumps(guns))

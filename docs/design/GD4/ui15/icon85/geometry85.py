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
        vs=[list(m@v.co) for v in me.vertices]
        rows.append([o.name,vs,[list(t.vertices) for t in me.loop_triangles]])
    guns[key]=rows
Path('build/guns85.js').write_text('const guns='+json.dumps(guns))

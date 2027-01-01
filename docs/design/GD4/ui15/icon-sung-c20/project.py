"""Run from the integration root using Blender. Project copies of the game meshes."""
from pathlib import Path
import os
dest = Path(__file__).parent
src = Path("tools/icons/render79.py")
__file__ = str(src.resolve())
exec(src.read_text(encoding="utf8").split("def bone")[0])
db = json.loads(Path("build/all79.json").read_text())
result = {}
for key in sorted(k[4:] for k in db if k.startswith("wpn_") and k[4:] not in ["ak_47","m4a1","awm","glock_17"]):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    assemble(db["wpn_"+key])
    bpy.context.view_layer.update()
    rows = {}
    for obj in icon.meshes():
        mesh = obj.data
        mesh.calc_loop_triangles()
        points = [obj.matrix_world @ v.co for v in mesh.vertices]
        rows[obj.name.split(".")[0]] = [
            [[p.y, -p.z] for p in points],
            [list(t.vertices) for t in mesh.loop_triangles]
        ]
    result[key] = rows
Path(os.environ["TEMP"],"gun-slots-c20.json").write_text(json.dumps(result))

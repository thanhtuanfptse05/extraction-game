from pathlib import Path
src=Path("tools/icons/render79.py")
__file__=str(src.resolve())
exec(src.read_text(encoding="utf8").split("def bone")[0])
icon.VIEW=Vector((1,0,0))
icon.KEY=Vector((.64,-.35,1))
icon.KEY_TURN=0
icon.FILL=.92
def palette(obj,key):
    part=obj.name.split(".")[0]
    wood=part.endswith("_go") or (part=="tay_cam" and key in ("wpn_ak_47","wpn_rpk"))
    if "__vien" in part or part.startswith("dan_trong"): return
    bright=part.startswith(("nap","khoa_truot","o_quay","than_tren"))
    body=part.startswith(("than","khoa_nong","khung","mo_to","vo","nong_ngan"))
    shade="a06634" if wood else "747d8a" if bright else "565c66" if body else "383d47" if part.startswith(("dan","nong","ong")) else "2d313a"
    for slot in obj.material_slots:
        tree=slot.material.node_tree
        base=next(n for n in tree.nodes if n.type=="BSDF_PRINCIPLED").inputs[0]
        if not base.links: continue
        mix=tree.nodes.new("ShaderNodeMixRGB")
        mix.inputs[0].default_value=.21 if wood else .39
        mix.inputs[2].default_value=tuple((v/255)**2.2 for v in bytes.fromhex(shade))+(1,)
        tree.links.new(base.links[0].from_socket,mix.inputs[1])
        tree.links.new(mix.outputs[0],base)
db=json.loads(Path("build/all79.json").read_text())
for key in sorted(db):
    if not key.startswith("wpn_"):continue
    folder=Path("build/profile92",key).resolve()
    if (folder/"light.png").exists():continue
    folder.mkdir(parents=True,exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    assemble(db[key])
    bpy.context.view_layer.update()
    for obj in icon.meshes():palette(obj,key)
    radius=icon.place_camera()
    icon.place_light()
    icon.render_layers(str(folder),radius)
    print("Ready",key,flush=True)

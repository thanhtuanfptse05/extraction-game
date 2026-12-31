"""Run after lune run tools/icons/sample79 from repo root, using Blender -b -P."""
import json, sys, math
from pathlib import Path
import bpy
from mathutils import Matrix, Quaternion, Vector
sys.path.insert(0,str(Path(__file__).resolve().parent))
import icon

def rot(angle,axis):
    return Matrix.Rotation(math.radians(angle),4,axis)

def assemble(rows):
    basis=rot(90,"X")
    for name in sorted(set(row["file"] for row in rows)):
        before=set(icon.meshes())
        bpy.ops.import_scene.gltf(filepath=str(Path("assets/export/sung",name+".glb").resolve()))
        indexed={o.name:o for o in icon.meshes() if o not in before}
        for row in rows:
            if row["file"]!=name: continue
            obj=indexed[row["mesh"]].copy()
            bpy.context.collection.objects.link(obj)
            at=row.get("at")
            m=Matrix.Identity(4)
            if at:
                m=Matrix([at[i:i+3] for i in (3,6,9)]).to_4x4()
                m.translation=Vector(at[:3])
            pose=row.get("pose")
            if pose:
                r=Quaternion([pose[i] for i in ("qw","qx","qy","qz")]).to_matrix().to_4x4()
                r.translation=Vector([pose[i] for i in "xyz"])
                m=r@m
            obj.matrix_world=basis@m@Matrix.Scale(row["scale"],4)@basis.inverted()@obj.matrix_world
        for obj in indexed.values(): bpy.data.objects.remove(obj,do_unlink=True)

def bone():
    # Q2 illustration for the proof only.
    mat=bpy.data.materials.new("ivory")
    mat.use_nodes=True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(.9,.71,.44,1)
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=.23, depth=2.6, rotation=(math.pi/2,0,0))
    base=bpy.context.object
    bpy.ops.object.transform_apply(location=False,rotation=True,scale=False)
    for end in (-1,1):
        for side in (-1,1):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3,radius=.337,location=(0,1.28*end,.218*side))
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active=base
    bpy.ops.object.join()
    base.data.remesh_voxel_size=.055
    bpy.ops.object.voxel_remesh()
    base.modifiers.new("round","SMOOTH").iterations=9
    base.modifiers.new("facets","DECIMATE").ratio=.085
    base.data.materials.append(mat)

def render(name,rows):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if name=="item_bone": bone()
    elif rows: assemble(rows)
    else:
        from props79 import props
        props(name)
    bpy.context.view_layer.update()
    tilt,roll=(-68,43) if name.startswith("wpn") else (-104,55)
    if name.endswith("_wide"): tilt,roll=-68,5
    if name=="item_bone": tilt,roll=-62,44
    if "magazine" in name: tilt,roll=-86,5
    if not rows and name!="item_bone": tilt,roll=0,8
    move=rot(roll,icon.VIEW)@rot(tilt,"Z")
    for obj in icon.meshes(): obj.matrix_world=move@obj.matrix_world
    bpy.context.view_layer.update()
    if name=="item_att_magazine_drum_400_wpn_m134":
        # Display the bundled backpack and magazine together in a compact frame.
        objects=icon.meshes()
        centers=[sum((obj.matrix_world @ Vector(p) for p in obj.bound_box), Vector())/8 for obj in objects]
        mid=(centers[0]+centers[1])/2
        for obj,center in zip(objects,centers):
            obj.location += (mid-center)*.32
        bpy.context.view_layer.update()
    folder=Path("build/icons79",name).resolve()
    folder.mkdir(exist_ok=True,parents=True)
    radius=icon.place_camera()
    icon.place_light()
    icon.render_layers(str(folder),radius)
    print("Rendered",name,flush=True)

names=sys.argv[sys.argv.index("--")+1:]
full="all" in names
data=json.loads(Path("build/all79.json" if full or (names and "extras" not in names) else "build/sample79.json").read_text())
data["item_bone"]=[]
if full or "extras" in names:
    extra="item_meat item_teeth item_room_bed_basic item_room_rack_basic item_quest_beacon blueprint item_xp_book_small item_xp_book_medium item_xp_book_large".split()
    data.update({k:[] for k in extra})
    if "extras" in names: names=extra
for key in list(data):
    if key.startswith("wpn") and (full or key in ("wpn_ak_47","wpn_m134")):
        data[key+"_wide"]=data[key]
if full:
    names=[key for key in sorted(data,reverse=True) if not Path("build/icons79",key,"light.png").exists()]
for name in (names if full or names else sorted(data,reverse=True)):
    render(name,data[name])

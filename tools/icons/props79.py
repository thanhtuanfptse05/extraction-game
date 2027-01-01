"""Original still-life props for the missing item icons, never exported as game meshes."""
import bpy
import math
from mathutils import Vector

def props(key):
    def part(pos, size, color, angle=0, shape="block"):
        if shape=="block":
            bpy.ops.mesh.primitive_cube_add(size=1,location=pos)
        elif shape=="round":
            bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=.5,depth=1,location=pos)
        else:
            bpy.ops.mesh.primitive_cone_add(vertices=12,radius1=.06,radius2=.5,depth=1,location=pos)
        o=bpy.context.object
        o.scale=size
        bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
        o.rotation_euler[1]=math.radians(angle)
        m=bpy.data.materials.new(color)
        m.use_nodes=True
        rgb=[(i/255)**2.2 for i in bytes.fromhex(color)]
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value=(*rgb,1)
        o.data.materials.append(m)
        b=o.modifiers.new("chamfer","BEVEL")
        b.width=min(.085,min(size)*.25)
        b.segments=2
        return o

    ivory,wood,steel,gold,ink="F9E9C9","B47B54","62758A","FFB443","313548"
    if key=="item_meat":
        for x,y,r in ((0,0,1.75),(.79,.06,1.23),(-.45,.44,1.2)):
            part((x,y,.0),(r,r,.46),"F9B396",shape="round")
            part((x,y,.22),(r*.85,r*.85,.10),"D74149",shape="round")
        for x,y,r,c in ((-.45,.38,.55,ivory),(-.45,.38,.31,"E99076"),(.67,.06,.32,"F4776C")):
            part((x,y,.30 if r!=.31 else .35),(r,r,.08),c,shape="round")
        part((.15,-.32,.29),(.12,.83,.07),"FFB09A").rotation_euler.z=.45
    elif key=="item_teeth":
        for x,a in ((-.65,24),(0,-4),(.62,-30)):
            z=.35 if x else .58
            part((x,0,z),(.67,.65,.62),ivory,a)
            part((x-.57*math.sin(math.radians(a)),0,z-.57),(.58,.52,1.12),"E7CA97",a,"cone")
    elif key=="item_room_bed_basic":
        for x in (-1.28,1.28):
            for y in (-.65,.65):
                part((x,y,.44),(.17,.17,.88 if x>0 else 1.28),wood)
        part((0,0,.33),(2.7,1.48,.22),wood)
        part((0,0,.56),(2.47,1.35,.31),ivory)
        part((-.92,0,.8),(.52,1.14,.23),"FFFAED")
        part((.34,0,.66),(1.73,1.42,.35),"5693BA")
        part((-.48,0,.70),(.24,1.47,.36),"95DADD")
        part((-1.28,0,.83),(.13,1.44,.52),wood)
    elif key=="item_room_rack_basic":
        for x in (-1,1):
            for y in (-.4,.4):
                part((x,y,1),(.12,.12,2.15),steel)
        for z in (.16,1.02,1.98):
            part((0,0,z),(2.23,1,.13),wood)
        for x,z in ((-.46,1.38),(.42,.52)):
            part((x,0,z),(.79,.69,.55),"C98C55")
            part((x,0,z+.21),(.18,.71,.18),gold)
    elif key=="item_quest_beacon":
        part((0,0,0),(1.17,.69,1.6),ink)
        part((0,-.32,.08),(1.02,.21,1.03),gold)
        part((0,-.44,.25),(.73,.12,.36),"2A717B")
        for x in (-.23,0,.23):
            part((x,-.45,-.18),(.11,.11,.14),ink)
        part((-.36,0,1.28),(.16,.16,1.16),steel,shape="round")
        part((.22,0,.92),(.45,.45,.31),"EF5B39",shape="round")
    elif key=="blueprint":
        part((0,0,0),(1.75,.14,1.9),"377CC8")
        for z in (-.91,.91):
            part((0,0,z),( .31,.31,2.03),"75C9FA",90,"round")
        for x,z,w,h in ((-.5,0,.08,1.12),(0,.52,1,.08),(.5,0,.08,1.12),(0,-.52,1,.08),(.1,-.22,.08,.62),(-.23,.05,.55,.08)):
            part((x,-.085,z),(w,.045,h),ivory)
    else:
        color={"small":"4C966A","medium":"4581CA","large":"8550B2"}[key.split("_")[-1]]
        part((0,0,0),(1.42,.37,1.84),ivory)
        for y in (-.215,.215):
            part((0,y,0),(1.61,.12,2),color)
        part((-.72,0,0),(.22,.61,2),ink)
        part((.1,-.29,.17),(.64,.115,.64),gold,45)
        part((.1,-.35,.17),(.32,.085,.32),color,45)
        part((.13,-.29,-.56),(.89,.08,.1),gold)

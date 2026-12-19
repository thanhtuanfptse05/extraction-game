"""Rigid armor on the 15 joints of the Studio classic block rig. Z up, -Y front."""
import bpy
import bmesh
from mathutils import Vector

# Rest joint coordinates relative to the soles of characterR15.rbxm.
# +X in the design view is the avatar's left. FBX forward Z reverses X.
BONES = {
    "LowerTorso": ((0,0,2), (0,0,2.4), None),
    "UpperTorso": ((0,0,2.4), (0,0,4), "LowerTorso"),
    "Head": ((0,0,4), (0,0,5), "UpperTorso"),
}
for s, side in ((-1,"Right"), (1,"Left")):
    shoulder = (s,0,3.763)
    elbow = (s*1.5,0,3.0346)
    wrist = (s*1.5,0,2.275)
    hip = (s*.5,0,2)
    knee = (s*.5,0,1.1782)
    ankle = (s*.5,0,.25194)
    BONES.update({
        side+"UpperArm": (shoulder,elbow,"UpperTorso"),
        side+"LowerArm": (elbow,wrist,side+"UpperArm"),
        side+"Hand": (wrist,(s*1.5,0,2),side+"LowerArm"),
        side+"UpperLeg": (hip,knee,"LowerTorso"),
        side+"LowerLeg": (knee,ankle,side+"UpperLeg"),
        side+"Foot": (ankle,(s*.5,-.42,.15),side+"LowerLeg"),
    })


def rig_controls(collection, parts):
    arm = bpy.data.armatures.new("R15 Classic")
    rig = bpy.data.objects.new("R15 | pose controls",arm)
    collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (head,tail,parent) in BONES.items():
        bone = arm.edit_bones.new(name)
        bone.head, bone.tail = head,tail
        if parent:
            bone.parent = arm.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    for p in parts:
        world = p.matrix_world.copy()
        p.parent = rig
        p.parent_type = "BONE"
        p.parent_bone = p["R15 body part"]
        bpy.context.view_layer.update()
        p.matrix_world = world
        bpy.context.view_layer.update()
    rig.hide_set(True)
    return rig


def targets(d):
    mapping = {"Vest": "UpperTorso"}
    i = d.get("tier", d.get("reference"))
    if (i >= 3 if d.get("tier") else i != 2):
        mapping["LowerGuard"] = "LowerTorso"
    if not i or i >= 5:
        for suffix,side in (("L","Left"),("R","Right")):
            mapping["Pauldron_"+suffix] = side+"UpperArm"
            if i == 7 and not d.get("tier"):
                mapping["Bracer_"+suffix] = side+"LowerArm"
    return mapping


def partition(obj, indices, name):
    # Split at boundaries between solids only. Retain original UV loops and groups.
    if not indices or len(indices) == len(obj.data.vertices):
        raise ValueError("Missing R15 section: "+name)
    if any((a in indices) != (b in indices) for a,b in (e.vertices for e in obj.data.edges)):
        raise ValueError("Would tear a panel: "+name)
    result = obj.copy()
    result.data = obj.data.copy()
    obj.users_collection[0].objects.link(result)
    result.name = name
    for ob, remove in ((obj,True), (result,False)):
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        unwanted = [v for v in bm.verts if (v.index in indices) == remove]
        bmesh.ops.delete(bm,geom=unwanted,context="VERTS")
        bm.to_mesh(ob.data)
        bm.free()
        ob.data.update()
    return result


def lower_arm(obj):
    links = [set() for v in obj.data.vertices]
    for e in obj.data.edges:
        a,b = e.vertices
        links[a].add(b)
        links[b].add(a)
    pending = set(range(len(links)))
    lower = set()
    while pending:
        stack = [pending.pop()]
        group = set(stack)
        while stack:
            nxt = links[stack.pop()] & pending
            pending -= nxt
            group.update(nxt)
            stack.extend(nxt)
        z = [(obj.matrix_world @ obj.data.vertices[j].co).z for j in group]
        if (min(z)+max(z))*.5 < 3.0346:
            lower.update(group)
    return lower


def prepare(parts,d):
    mapping = targets(d)
    vest = parts[0]
    vest.name = "Vest"
    fitted = [vest]
    if "LowerGuard" in mapping:
        lower = {g.index for g in vest.vertex_groups if g.name.startswith(
            ("Suspended lower shield","Drop |","Waist | asymmetric","Lower guard |"))}
        ids = {v.index for v in vest.data.vertices if any(g.group in lower for g in v.groups)}
        fitted.append(partition(vest,ids,"LowerGuard"))
    for ob in parts[1:]:
        fitted.append(ob)
        if d.get("reference") == 7:
            bracer = partition(ob,lower_arm(ob),"Bracer_"+ob.name[-1])
            # Shorten the cuff from its elbow edge to leave the wrist joint free.
            wrist = 2.29
            elbow = 3.0346
            start = min((ob.matrix_world @ v.co).z for v in bracer.data.vertices)
            if start < wrist:
                for vertex in bracer.data.vertices:
                    point = ob.matrix_world @ vertex.co
                    point.z = elbow + (point.z - elbow) * (elbow - wrist) / (elbow - start)
                    vertex.co = ob.matrix_world.inverted() @ point
                bracer.data.update()
            fitted.append(bracer)
    if set(mapping) != {p.name for p in fitted}:
        raise ValueError("Inconsistent R15 assembly")
    for p in fitted:
        p["R15 body part"] = mapping[p.name]
        p["RigType"] = "R15"
        p.data.name = p.name + " | " + mapping[p.name]
    bpy.context.scene["RigType"] = "R15"
    bpy.context.view_layer.update()
    return fitted


def check_rig(rig):
    if set(rig.data.bones.keys()) != set(BONES):
        raise ValueError("Wrong R15 bones")
    for name,(head,tail,parent) in BONES.items():
        b = rig.data.bones[name]
        if (b.parent.name if b.parent else None) != parent or (b.head_local-Vector(head)).length > .0001 or (b.tail_local-Vector(tail)).length > .0001:
            raise ValueError("Wrong R15 rest joint: "+name)

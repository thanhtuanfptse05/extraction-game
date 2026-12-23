"""Use the approved editable model and its original camera, lighting and materials."""
import math
from pathlib import Path
import bpy
from mathutils import Vector
from geometry import Part, keys
from headgear import goggles

TEMPLATE = Path(__file__).resolve().parents[1] / 'assets' / 'comms.blend'
HEAD_SCALE = .60
CENTER = Vector((0,0,1.15))

def paint_camo(shell, shift):
    mesh=shell.data
    uv=mesh.uv_layers.active.data
    for face in mesh.polygons:
        first=uv[face.loop_start].uv
        source=int(first.x*4)+4*int(first.y*4)
        if source!=keys.index('sand'):
            continue
        x,y,z=face.center
        wave=math.cos(3*math.atan2(x,-y)+shift+2.1*z)
        if wave<.30 or z<.16 or z>1.08:
            continue
        dest=keys.index('olive' if wave>.84 else 'moss')
        delta=Vector(((dest%4-source%4)/4,(dest//4-source//4)/4))
        for i in face.loop_indices:
            uv[i].uv+=delta

def crown_bands(shell, shift):
    bands=Part('02 | Crown bands',CENTER,'Head')
    for s in (-1,1):
        path=[]
        for y in (-1.18,-1.02,-.82,-.58,-.30,0,.30,.58,.82,1.02,1.18):
            world=Vector((s*(.36+shift*.1),y,3))
            hit,point,normal,_=shell.ray_cast(shell.matrix_world.inverted()@world,Vector((0,0,-1)))
            if not hit:
                raise ValueError('Crown band extends outside the shell')
            path.append(shell.matrix_world@point+normal*.012)
        bands.ribbon(path,.14,.046,'web')
    return bands.finish()

def surface_point(objects, origin, direction):
    """Find the outer surface, including any fabric already fitted to the shell."""
    origin, direction = Vector(origin), Vector(direction)
    points = []
    for obj in objects:
        local = obj.matrix_world.inverted()
        hit, point, _, _ = obj.ray_cast(local @ origin, local.to_3x3() @ direction)
        if hit:
            points.append(obj.matrix_world @ point)
    if not points:
        raise ValueError('Helmet detail missed its attachment surface')
    return min(points, key=lambda p: (p - origin).length_squared)

def fit_details(asset, shell, details):
    bpy.context.view_layer.update()
    surfaces = [shell] + [obj for obj in asset.objects if obj.name.startswith('02 |')]
    marks = Part('08 | Crown markers', CENTER, 'Head')
    layout = details['crown_marks']
    sides = {'left': (1,), 'right': (-1,), 'both': (-1, 1)}[details['mark_sides']]
    for side in sides:
        for y in ((-.63, -.42) if layout == 'double' else (-.53,)):
            rows = []
            width = .19 if layout == 'tile' else .095
            for x in (.62, .71, .80, .89, .98):
                a, b = [surface_point(surfaces, (side*x, y+dy, 3), (0, 0, -1))
                        for dy in (-width/2, width/2)]
                inset = Vector((0, 0, .008))
                height = Vector((0, 0, .025))
                rows.append([a-inset, b-inset, b+height, a+height])
            marks.loft(rows, details['mark_color'])
    marks.finish()

    tab = details['rear_tab']
    if tab == 'plain':
        return
    loops = Part('09 | Rear webbing loops', CENTER, 'Head')
    centers = (-.23, .23) if tab == 'twin_loops' else (0,)
    for x in centers:
        path = []
        for z, lift in ((1.10, .008), (1.15, .055), (1.24, .12), (1.33, .055), (1.38, .008)):
            point = surface_point([shell], (x, 2, z), (0, -1, 0))
            path.append(point + Vector((0, lift, 0)))
        loops.ribbon(path, .13, .034, 'web')
    loops.finish()

def assemble(folder,d,material):
    bpy.ops.wm.open_mainfile(filepath=str(TEMPLATE),load_ui=False)
    asset=bpy.data.collections['Helmet | Editable parts']
    # The shared Part builder uses this name while constructing accessories.
    asset.name='Field Kit | R6 armor'
    tex=material(folder,d['colors'])
    palette=bpy.data.materials['Field kit palette']
    for obj in list(asset.objects):
        obj.data.materials[0]=palette
        if d['style']!='comms' and ('Headset' in obj.name or 'microphone' in obj.name):
            bpy.data.objects.remove(obj,do_unlink=True)
        elif 'microphone' in obj.name and d['mic_side']<0:
            # Mirror the microphone with outward winding.
            for vertex in obj.data.vertices:
                vertex.co.x*=-1
            obj.data.flip_normals()
    shell=asset.objects['01 | Shell']
    if d['finish']=='camo':
        paint_camo(shell,d['mark_shift'])
    elif d['finish']=='tape':
        bpy.data.objects.remove(asset.objects['02 | Fabric panels'],do_unlink=True)
        crown_bands(shell,d['mark_shift'])
    if d['style']=='goggles' or (d['version']==5 and d['details']['front']=='goggles'):
        gear=Part('05 | Goggles',(0,0,4.5),'Head')
        goggles(gear,d)
        obj=gear.finish()
        for v in obj.data.vertices:
            v.co=v.co/HEAD_SCALE+Vector((0,-.14,-.18))
        obj.location=CENTER
    if d['version'] == 4:
        fit_details(asset, shell, d['details'])
    if d['version'] == 5:
        from field_details import dress
        dress(asset, shell, d, surface_point)
    asset.name='Helmet | Editable parts'
    return sorted(asset.objects,key=lambda o:o.name),tex

def export_mesh(parts):
    bpy.ops.object.select_all(action='DESELECT')
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.duplicate()
    bpy.ops.object.join()
    obj=bpy.context.object
    obj.name='Helmet'
    for v in obj.data.vertices:
        v.co*=HEAD_SCALE
    obj.location=(0,0,4.5)
    bpy.context.view_layer.update()
    return obj

def render_views(folder,parts,d):
    scene=bpy.context.scene
    camera=scene.camera
    target=Vector((0,-.045,1.13))
    side=d['mic_side'] if d['style']=='comms' else 1
    if side<0:
        camera.location.x*=-1
        camera.rotation_euler=(target-camera.location).to_track_quat('-Z','Y').to_euler()
    bpy.context.view_layer.objects.active=parts[0]
    bpy.context.preferences.filepaths.save_version=0
    # Keep the palette resolvable both inside the packed file and on disk.
    scene.render.filepath='//preview.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/'helmet.blend'),relative_remap=False)
    bpy.ops.render.render(write_still=True)
    # Keep the full orthographic frame above the floor and inside its extent.
    for tag,offset in [('front',(0,-16,1.65)),('side',(side*16,0,1.65))]:
        camera.location=target+Vector(offset)
        camera.rotation_euler=(-Vector(offset)).to_track_quat('-Z','Y').to_euler()
        scene.render.filepath=str(folder/(tag+'.png'))
        bpy.ops.render.render(write_still=True)


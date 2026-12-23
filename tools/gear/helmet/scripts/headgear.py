"""Fitted R6 helmet, assembled in studs about the Head origin."""
from pathlib import Path
import math
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from geometry import Part, keys, rect, sidebox


def load_shell():
    path = Path(__file__).resolve().parents[1] / 'assets' / 'shell.blend'
    with bpy.data.libraries.load(str(path), link=False) as (library, loaded):
        loaded.objects = sorted(library.objects)
    parts = loaded.objects
    for part in parts:
        bpy.context.scene.collection.children['Field Kit | R6 armor'].objects.link(part)
        part.data.materials.append(bpy.data.materials['Field kit palette'])
    bpy.context.view_layer.update()
    shell = next(p for p in parts if p.name == 'Helmet_Shell')
    return shell, parts


def paint_cover(shell, design):
    mesh = shell.data
    uv = mesh.uv_layers.active.data
    shell_index = shell.vertex_groups['Shell'].index
    for face in mesh.polygons:
        # Dye only the outward fabric faces. Retain the bevel and dark lining.
        if not all(any(g.group == shell_index for g in mesh.vertices[i].groups) for i in face.vertices):
            continue
        first = uv[face.loop_start].uv
        if int(first.x*4) + 4*int(first.y*4) != keys.index('moss'):
            continue
        x,y,z = face.center
        angle = math.atan2(x,-y)
        shift = design['mark_shift']*9
        wave = math.sin(3*angle+shift+z*7) + .6*math.cos(5*angle-z*10)
        if design['finish']=='camo' and .24 < z < .74:
            if wave > .76:
                colour = design['tone']
            elif wave < -.93:
                colour = 'sand'
            else:
                continue
            index = keys.index(colour)
            for idx in face.loop_indices:
                uv[idx].uv += Vector(((index%4)/4, (index//4)/4))


def decorations(g, shell, d):
    surface = BVHTree.FromPolygons([shell.matrix_world@v.co for v in shell.data.vertices],
                                   [p.vertices[:] for p in shell.data.polygons])
    def sample(origin,ray,offset):
        hit,_,_,_ = surface.ray_cast(Vector(origin),Vector(ray))
        if hit is None:
            raise ValueError('Decoration lies outside the approved shell')
        return hit-Vector(ray)*offset

    if d['finish']=='tape':
        g.section='Crown retention bands'
        for side in (-1,1):
            width=.087*d['mark_size']
            x=side*(.32+d['mark_shift']*.5)
            points=[]
            for y in (-.56,-.46,-.31,-.15,.03,.20,.38,.50,.60):
                points.append(sample((x,y,6),(0,0,-1),.016))
            g.ribbon(points,width,.024,'web')
    else:
        g.section='Hook and loop tabs'
        span=.185*d['mark_size']
        for s in (-1,1):
            def tab(y,z,offset):
                return sample((s*2,y+d['mark_shift'],z),(-s,0,0),offset)
            rows=[]
            for y,h in [(-span,.034),(-span+.034,.061),(0,.061),(span-.034,.061),(span,.034)]:
                rows.append([tab(y,5.085-h,-.002),tab(y,5.085+h,-.002),
                             tab(y,5.085+h-.004,.017),tab(y,5.085-h+.004,.017)])
            g.loft(rows,'deep' if d['finish']=='patch' else 'olive')
            if d['finish']=='patch':
                for y in (-.043,.043):
                    g.panel([tab(a,b,.014) for a,b in rect(y,5.085,.047,.072,.006)],
                            (s,0,0),.012,'strap')


def headset(g,d):
    g.section='Ear protection'
    for s in (-1,1):
        cup=[(-.249,4.51),(-.191,4.674),(-.066,4.728),(.115,4.714),(.222,4.58),
             (.226,4.377),(.111,4.231),(-.099,4.22),(-.216,4.307)]
        g.panel([(s*.632,y,z) for y,z in cup],(s,0,0),.122,'black','trim',.12)
        g.panel([(s*.747,y*.97,4.47+(z-4.47)*.94) for y,z in cup],(s,0,0),.11,
                'moss','olive',.16)
        sidebox(g,s,.855,-.022,4.414,.237,.083,.017,'olive','deep')
        g.tube([(s*.802,.16,4.923),(s*.89,.195,4.76),(s*.895,.067,4.564)],.024,'trim')
        g.tube([(s*.851,.067,4.564),(s*.915,.067,4.564)],.053,'steel')
    g.section='Boom microphone'
    s=d['mic_side']
    g.tube([(s*.86,-.115,4.42),(s*.885,-.26,4.39),(s*.789,-.469,4.34),
            (s*.565,-.701,4.292),(s*.185,-.790,4.273)],.023,'black')
    g.front(rect(s*.165,4.277,.21,.093,.025),-.757,.069,'trim','black',.13)


def goggles(g,d):
    g.section='Wraparound goggle frame'
    sections=[(0,4.64,4.435),(.112,4.65,4.32),(.395,4.646,4.304),
              (.564,4.618,4.356),(.646,4.556,4.426)]
    def point(x,z,offset):
        return (x,-.786+.59*x*x-offset,z)
    rows=[]
    for x,top,bot in [(-x,t,b) for x,t,b in sections[:0:-1]]+sections:
        rows.append([point(x,top,-.014),point(x,top,.061),point(x,top-.034,.079),
                     point(x,bot+.034,.079),point(x,bot,.061),point(x,bot,-.014)])
    g.loft(rows,lambda k,i:'trim' if i==2 else 'deep')
    g.section='Smoked lens'
    rows=[]
    for x,top,bot in [(-x,t,b) for x,t,b in sections[3:0:-1]]+sections[:4]:
        rows.append([point(x,top-.054,.071),point(x,top-.061,.091*d['lens_depth']),
                     point(x,bot+.065,.091*d['lens_depth']),point(x,bot+.054,.071)])
    g.loft(rows,lambda k,i:'glass' if i==1 else 'black')
    for s in (-1,1):
        g.ribbon([(s*.595,-.584,4.52),(s*.704,-.44,4.555),
                  (s*.744,-.351,4.675),(s*.773,-.302,4.79)],.102,.031,'web',axis=(0,0,1))
        sidebox(g,s,.637,-.532,4.519,.129,.115,.044,'olive','trim')


def helmet(d):
    shell,parts=load_shell()
    paint_cover(shell,d)
    gear=Part('Finishing details',(0,0,4.5),'Head')
    decorations(gear,shell,d)
    if d['style']=='comms':
        headset(gear,d)
    elif d['style']=='goggles':
        goggles(gear,d)
    parts.append(gear.finish())
    bpy.ops.object.select_all(action='DESELECT')
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active=shell
    bpy.ops.object.join()
    shell.name='Helmet'
    return shell

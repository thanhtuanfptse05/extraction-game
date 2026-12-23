"""Editable cosmetic fittings for the approved low-poly R6 helmet."""
import math
import bpy
from mathutils import Vector
from geometry import Part, rect, sidebox

CENTER = (0, 0, 1.15)


def dress(asset, shell, design, hit):
    fields = design['details']
    bpy.context.view_layer.update()
    fabric = [shell] + [obj for obj in asset.objects if obj.name.startswith('02 |')]

    def crown(x, y, lift=0):
        return hit(fabric, (x, y, 3), (0, 0, -1)) + Vector((0, 0, lift))

    def part(group):
        return Part(group.title() + ' | ' + fields[group], CENTER, 'Head')

    # The underside is sampled from the open bottom of the shell.
    def inside(x, y):
        return hit([shell], (x, y, 0), (0, 0, 1))

    cover = part('cover')
    kind = fields['cover']
    if kind in ('cloth', 'camo'):
        # Overlapping the original fabric slightly gives the cover a sewn hem.
        for side in (-1, 1):
            for row in range(6):
                ys = [-1.05 + .35 * (row + k) for k in (0, 1)]
                strip = []
                for i in range(6):
                    corners = [crown(side * (.018 + i * .19) * (1 - .24*y*y), y, .021)
                               for y in ys]
                    a, b = corners
                    down = Vector((0, 0, .024))
                    strip.append([a-down, b-down, b, a])
                tone = ('sand', 'olive', 'moss')[(row + (side == 1)*2) % 3]
                cover.loft(strip, tone if kind == 'camo' else 'coyote')
    elif kind == 'net':
        for offset in (-.72, -.48, -.24, 0, .24, .48, .72):
            for direction in (-1, 1):
                pts = [crown((offset+t)*.72, direction*(offset-t)*.86, .026)
                       for t in (-.72, -.48, -.24, 0, .24, .48, .72)]
                cover.tube(pts, .014, 'web', 5)
    elif kind == 'strips':
        for x in (-.68, 0, .68):
            cover.ribbon([crown(x, y/10, .025) for y in range(-9, 10, 2)], .095, .035, 'strap')
    else:
        rows = []
        for x in (.61, .69, .77, .85, .93):
            a, b = [crown(x, y, .032) for y in (-.60, -.32)]
            down = Vector((0, 0, .033))
            rows.append([a-down, b-down, b, a])
        cover.loft(rows, 'flax')
        cover.ribbon([crown(x, -.46, .052) for x in (.65, .73, .81, .89)], .045, .018,
                     'deep', axis=(0, 1, 0))
    fabric.append(cover.finish())
    bpy.context.view_layer.update()

    body = part('body')
    for side in (-1, 1):
        for y in (.35, .63):
            p = crown(side*1.08, y, .015)
            normal = Vector((side*.75, .12, .65)).normalized()
            if fields['body'] == 'vent_grilles':
                # Raised slotted grille with a dark inset over the intact shell.
                for dy in (-.055, 0, .055):
                    q = p + Vector((0, dy, 0))
                    body.tube([q-normal*.015, q+normal*.018], .042, 'trim')
                    body.tube([q+normal*.016, q+normal*.023], .029, 'black')
            else:
                body.tube([p-normal*.04, p+normal*.025], .057, 'steel')
                if fields['body'] == 'screws':
                    q = p + normal*.026
                    body.tube([q+Vector((0,-.031,0)), q+Vector((0,.031,0))], .009, 'black', 5)
    body.finish()

    liner = part('liner')
    kind = fields['liner']
    if kind == 'pads':
        for y in (-.85, 0, .86):
            liner.ribbon([inside(x, y)-Vector((0,0,.045)) for x in (-.45,-.22,0,.22,.45)],
                         .34, .13, 'deep', axis=(0,1,0))
    elif kind == 'suspension':
        for side in (-1, 1):
            liner.ribbon([inside(side*.69*t, .93*t)-Vector((0,0,.15*(1-t*t)))
                          for t in (-1,-.75,-.5,-.25,0,.25,.5,.75,1)], .13, .045, 'web')
    else:
        ring = []
        for i in range(25):
            angle = math.tau*i/24
            direction = Vector((math.cos(angle), math.sin(angle), 0))
            ring.append(hit([shell], (0,0,1.49), direction)-direction*.045)
        liner.ribbon(ring, .15, .10, 'web', axis=(0,0,1))
        if kind == 'adjuster':
            p = ring[6]
            liner.tube([p, p-Vector((0,.12,0))], .105, 'trim', 12)
    liner.finish()

    chin = part('chin')
    if fields['chin'] == 'pad':
        chin.ribbon([(-.42,-.51,.012),(-.22,-.51,-.05),(0,-.51,-.06),
                     (.22,-.51,-.05),(.42,-.51,.012)], .26, .085, 'deep', axis=(0,1,0))
    else:
        for side in (-1, 1):
            if fields['chin'] == 'buckle':
                sidebox(chin, side, .90,-.76,.66,.22,.17,.085,'trim')
                sidebox(chin, side, .98,-.76,.66,.12,.075,.025,'steel')
            else:
                p = Vector((side*.97,-.85,1.23))
                chin.tube([p-Vector((side*.03,0,0)), p+Vector((side*.055,0,0))], .095,'steel')
    chin.finish()

    front = part('front')
    if fields['front'] == 'bracket':
        front.front(rect(0,1.68,.31,.24,.045),-1.56,.11,'trim')
        front.front(rect(0,1.79,.38,.075,.02),-1.64,.12,'steel')
    elif fields['front'] == 'retainers':
        for side in (-1,1):
            front.tube([(side*.15,-1.55,1.64),(side*.42,-1.45,1.52),
                        (side*.67,-1.25,1.58)], .023,'web')
    elif fields['front'] == 'visor':
        rows = []
        for x in (-1.09,-.86,-.54,0,.54,.86,1.09):
            y = -1.62+.58*x*x
            low = .52+.22*x*x
            rows.append([(x,y,1.38),(x,y-.065,1.38),(x,y-.065,low),(x,y,low)])
        front.loft(rows,'glass')
        front.ribbon([r[0] for r in rows],.10,.08,'trim',axis=(0,0,1))
        for side in (-1,1):
            front.tube([(side*1.09,-.93,1.36),(side*1.20,-.78,1.34)],.065,'trim')
    if front.v:
        front.finish()

    rail = part('rail')
    side = -design['mic_side']
    if fields['rail'] == 'lamp':
        sidebox(rail,side,1.25,-.55,1.39,.37,.15,.15,'trim')
        x = side*1.43
        rail.tube([(x,-.35,1.41),(x,-.84,1.41)],.105,'black')
        rail.tube([(x,-.83,1.41),(x,-.88,1.41)],.116,'steel')
        rail.tube([(x,-.88,1.41),(x,-.889,1.41)],.086,'flax')
    elif fields['rail'] == 'wire_clips':
        rail.tube([(side*1.28,-.66,1.40),(side*1.39,-.41,1.43),
                   (side*1.41,-.15,1.42),(side*1.38,.12,1.39)], .025,'black')
        for y in (-.41,-.15):
            sidebox(rail,side,1.30,y,1.42,.065,.13,.14,'strap')
    else:
        for side in (-1,1):
            sidebox(rail,side,1.24,-.52,1.38,.42,.115,.12,'olive','trim')
    rail.finish()

    rear = part('rear')
    kind = fields['rear']
    if kind == 'beacon':
        p = crown(0,.59,.005)
        rear.tube([p-Vector((0,0,.05)),p+Vector((0,0,.065))],.14,'trim')
        rear.tube([p+Vector((0,0,.06)),p+Vector((0,0,.105))],.11,'glass')
    elif kind == 'retaining_loops':
        for x in (-.26,.26):
            pts = [hit([shell],(x,2,z),(0,-1,0))+Vector((0,lift,0))
                   for z,lift in ((1.10,0),(1.16,.085),(1.28,.085),(1.34,0))]
            rear.ribbon(pts,.10,.032,'web')
    else:
        pouch = kind == 'counterweight'
        p = hit([shell],(0,2,1.27),(0,-1,0))
        rear.front(rect(0,1.27,.77,.36,.065),p.y-.10,.24,'coyote' if pouch else 'trim',sgn=1)
        if pouch:
            rear.front(rect(0,1.35,.71,.15,.035),p.y+.13,.035,'web',sgn=1)
        else:
            rear.tube([(0,p.y+.09,1.41),(0,p.y+.13,1.51),
                       (0,p.y-.10,1.65),crown(0,.97)],.026,'black')
    rear.finish()

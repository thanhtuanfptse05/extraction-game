import colorsys
import math
import random
from mathutils import Vector
from geometry import Part, keys, rect, loopband, sidebox

# Role anchors define a family of colours. Each seed shifts the family together.
# Order: plate fabric, webbing, pouches, helmet cover, hardware, smoked lens.
FAMILIES = {
    'woodland': ('656e46','514f37','877650','839061','34382e','455e55'),
    'desert':   ('ac936d','77664f','988161','bcaa82','4a4740','506676'),
    'urban':    ('5b6469','43494a','707674','748085','303639','415d72'),
    'ranger':   ('61715e','484e41','80836d','707960','333c33','4a6264'),
    'steppe':   ('858257','635b45','99835d','a89e77','43463b','53696c'),
    'arctic':   ('acb3ac','707b75','939e97','c0c7bd','444e50','597483'),
}
OPTIONS = {
    'carrier': ('patrol','heavy','recon'),
    'shoulder': ('segmented','cap','wing'),
    'guard': ('shield','split','taper'),
}

def recipe(seed, overrides):
    rng=random.Random(seed)
    def pick(key, choices):
        # Shuffle each design axis independently in seed blocks. Adjacent seeds
        # explore many silhouettes while each seed still works on its own.
        block,slot=divmod(seed,len(choices))
        order=list(choices)
        random.Random(f'field-kit-1/{key}/{block}').shuffle(order)
        return overrides.get(key) or order[slot]
    family=pick('palette',tuple(FAMILIES))
    shapes={k:pick(k,v) for k,v in OPTIONS.items()}
    hue,sat,value=rng.uniform(-.013,.013),rng.uniform(.88,1.06),rng.uniform(.91,1.06)
    def shade(hexcode,factor):
        rgb=[int(hexcode[i:i+2],16)/255 for i in (0,2,4)]
        h,s,v=colorsys.rgb_to_hsv(*rgb)
        c=colorsys.hsv_to_rgb((h+hue)%1,min(1,s*sat),min(.90,v*value*factor))
        return ''.join(f'{round(ch*255):02x}' for ch in c)
    plate,web,pouch,cover,metal,lens=FAMILIES[family]
    swatches=[(plate,1),(plate,.86),(plate,1.14),(plate,.69),(web,1),(pouch,1.10),
              (pouch,.99),(cover,1.10),(cover,1),(cover,1.13),(pouch,.79),(web,.83),
              (metal,1.03),(metal,.70),(metal,1.34),(lens,1)]
    return dict(version=2,kind='armor',seed=seed,palette=family,**shapes,
        colors={k:shade(c,f) for k,(c,f) in zip(keys,swatches)},
        pouch_count=rng.choice((2,3,3,4)),panel_width=round(rng.uniform(.91,1.00),3),
        drop=round(rng.uniform(.77,1.00),3),shoulder_drop=round(rng.uniform(.46,.66),3),
        radio_side=rng.choice((-1,1)),crest=rng.choice(('bars','chevron','plain')))

def torso(d):
    g=Part('Vest_and_Lower_Guard',(0,0,3),'Torso')
    w=d['panel_width']
    typ=d['carrier']
    top={'patrol':.68,'heavy':.80,'recon':.59}[typ]
    waist={'patrol':.97,'heavy':1.02,'recon':.88}[typ]
    outline=[(-waist,2.16),(-1.02,2.32),(-1.02,3.10),(-w*.84,3.37),(-top,3.79),(-top+.12,3.94),
             (top-.12,3.94),(top,3.79),(w*.84,3.37),(1.02,3.10),(1.02,2.32),(waist,2.16)]
    g.section='Carrier'
    g.front(outline,-.51,.14,'moss','deep',.06)
    g.front(outline,.51,.115,'olive','deep',.07,1)
    g.front(rect(0,3.12,1.55,.90,.17),.62,.056,'moss','deep',sgn=1)
    for z in (2.91,3.16):
        g.front(rect(0,z,1.22,.085,.018),.672,.027,'web',sgn=1)
    for z in (2.34,2.58,2.82):
        loopband(g,z,.15,1.026,.602,.062,'web' if z<2.4 else 'olive')
    g.section='Shoulder straps'
    for s in (-1,1):
        g.ribbon([(s*.635,-.681,3.54),(s*.65,-.63,3.84),(s*.64,-.46,4.055),
                  (s*.64,.42,4.055),(s*.65,.64,3.81),(s*.64,.65,3.57)],.20 if typ=='recon' else .25,.055,'strap')
        g.front(rect(s*.64,3.64,.24,.117,.018),-.675,.045,'trim')
        g.front(rect(s*.64,3.64,.147,.048,.009),-.719,.009,'strap')
    g.section='Upper bib'
    if typ=='heavy':
        for s in (-1,1):
            g.front([(s*x,z) for x,z in [(.04,3.37),(.04,3.76),(.32,3.86),(.57,3.70),(.70,3.45),(.58,3.37)]],-.643,.08,'olive','deep')
        loopband(g,3.98,.165,.57,.54,.065,'olive')
    else:
        g.front(rect(0,3.58,1.13 if typ=='patrol' else .85,.39 if typ=='patrol' else .28,.072),-.645,.053,'olive','deep')
        g.front(rect(0,3.58,.65,.106,.018),-.697,.018,'web')
    for x in (-.45,0,.45):
        g.front(rect(x,3.25,.37,.074,.01),-.649,.025,'web')
    g.section='Front pouches'
    count=d['pouch_count']
    span=1.78 if typ!='recon' else 1.62
    pitch=span/count
    for i in range(count):
        x=(i-(count-1)/2)*pitch
        w=pitch*.91
        ht=.62+(.12 if (i%2==0 and typ=='recon') or typ=='heavy' else 0)
        col='olive' if i==count//2 and count>2 else 'coyote'
        g.front(rect(x,2.70,w,ht,.053),-.646,.22,col,'umber')
        g.front(rect(x,2.70+ht*.35,w*.98,ht*.36,.045),-.844,.065,'moss' if col=='olive' else 'strap','umber')
        g.front(rect(x,2.75,.089,.15,.015),-.866,.055,'web')
        g.front(rect(x,2.47,w*.80,.075,.012),-.866,.021,'deep' if col=='olive' else 'umber')
    if typ!='heavy':
        s=d['radio_side']
        g.front(rect(s*.71,3.40,.205,.305,.039),-.66,.087,'trim','black')
        g.front(rect(s*.71,3.44,.145,.069,.014),-.745,.016,'steel')
    g.section='Lower guard | connected hangers'
    for s in (-1,1):
        g.ribbon([(s*.45,-.62,2.30),(s*.45,-.667,2.14),(s*.435,-.64,1.91)],.13,.061,'strap')
        g.front(rect(s*.45,2.136,.16,.116,.021),-.693,.031,'trim')
    g.section='Lower guard | shield'
    bottom=2.09-d['drop']
    tip={'shield':.24,'taper':.13,'split':.34}[d['guard']]
    shape=[(-.62,2.045),(.62,2.045),(.68,1.92),(.54,1.56),(tip,bottom),(-tip,bottom),(-.54,1.56),(-.68,1.92)]
    g.front(shape,-.552,.129,'olive','deep',.075)
    if d['guard']=='split':
        for s in (-1,1):
            g.front([(s*x,z) for x,z in [(.034,1.997),(.58,1.997),(.61,1.87),(.46,1.55),(.12,bottom+.10),(.034,bottom+.14)]],
                    -.68,.046,'moss','web')
    else:
        g.front([(x*.90,1.62+(z-1.62)*.91) for x,z in shape],-.68,.030,'moss','deep')
        for z in (1.76,1.89):
            g.front(rect(0,z,.81,.063,.012),-.708,.023,'olive')
    return g.finish()

def shoulder(d,s):
    g=Part('Pauldron_'+('L' if s>0 else 'R'),(s*1.5,0,3),('Left' if s>0 else 'Right')+' Arm')
    style=d['shoulder']
    zbase=4.02-d['shoulder_drop']+(.12 if style=='cap' else 0)
    g.section='Formed shoulder shell'
    rows=[]
    outer=2.17 if style=='wing' else 2.085
    for x,z,half in [(1.045,4.075,.42),(1.23,4.166,.49),(1.73,4.166,.55),(2.00,4.060,.57),(outer,3.88,.57),(outer-.024,zbase+.12,.47)]:
        rows.append([(s*x,-half+.12,z),(s*x,half-.12,z),(s*x,half,z-.115),(s*x,half,z-.195),
                     (s*x,half-.105,z-.195),(s*x,half-.105,z-.092),(s*x,-half+.105,z-.092),
                     (s*x,-half+.105,z-.195),(s*x,-half,z-.195),(s*x,-half,z-.115)])
    g.loft(rows,lambda k,i:'deep' if i in (3,4,5,6,7) else ('leaf' if i in (1,9) else 'moss'))
    for facing in (-1,1):
        g.front([(s*x,z) for x,z in [(1.17,3.99),(1.75,4.045),(2.02,3.91),(outer,3.76),
                (outer,zbase),(1.91,zbase-.07),(1.52,zbase+.01),(1.28,3.68)]],facing*.50,.075,'olive','deep',.08,facing)
    if style=='segmented':
        sidebox(g,s,outer,0,zbase+.01,.86,.37,.091,'moss','deep')
        sidebox(g,s,outer+.085,0,zbase,.60,.085,.023,'web')
    if style=='wing':
        g.front([(s*x,z) for x,z in [(1.49,3.91),(1.77,3.91),(2.12,3.71),(2.07,3.61),(1.65,3.73)]],-.573,.044,'leaf','deep')
    if d['crest']!='plain' and s==d['radio_side']:
        g.front(rect(s*1.71,3.76,.268,.194,.037),-.577,.027,'deep')
        if d['crest']=='bars':
            for j in (-1,1): g.front(rect(s*1.71+j*.055,3.76,.046,.114,.008),-.603,.012,'strap')
        else:
            g.front([(s*(1.71+x),3.76+z) for x,z in [(-.09,-.046),(0,.025),(.09,-.046),(.09,.008),(0,.074),(-.09,.008)]],-.603,.012,'strap')
    return g.finish()


import math
import random

import design as legacy
from geometry import Part, keys, rect, sidebox

# One independent draw per mounting position keeps unrelated slots reproducible.
CHOICES = {
    'chest': ('patch', 'molle', 'laser'),
    'pocket': ('flap', 'zip', 'open_top'),
    'harness': ('wide', 'padding', 'adjuster', 'keeper'),
    'belt': ('fabric', 'elastic', 'open'),
    'left': ('buckle', 'plate', 'radio', 'medical'),
    'right': ('buckle', 'plate', 'radio', 'medical'),
    'back': ('plate', 'identification', 'hydration', 'pack'),
    'handle': (False, True),
}

PALETTE = '777851 696b4a 92936c 424437 585a46 a38e68 99805e a99774 9d8965 c2ad80 7b6952 504b3d 41423c 34362f 5c5d52 515b54'

def recipe(seed, overrides):
    palette = overrides.get('palette') or 'steppe'
    # An explicit colour family is stable across seeds as well.
    colors = legacy.recipe(4130, {'palette': palette})['colors']
    if palette == 'steppe':
        colors = dict(zip(keys, PALETTE.split()))
    return dict(version=3, kind='armor', seed=seed, palette=palette, colors=colors,
                carrier=overrides.get('carrier') or 'patrol',
                guard=overrides.get('guard') or 'shield',
                shoulder=overrides.get('shoulder') or 'cap',
                panel_width=.98, shoulder_drop=.65, radio_side=1, crest='chevron',
                details={slot: random.Random(f'armor-v3/{slot}/{seed}').choice(options)
                         for slot, options in CHOICES.items()})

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
    def tile(x,z,w,h,y,d,c,edge=None,cut=.025):
        g.front(rect(x,z,w,h,min(cut,w*.24,h*.28)),y,d,c,edge)
    g.section='Neck binding'
    n=10
    rows=[[(rx*math.cos(j*math.tau/n),ry*math.sin(j*math.tau/n),z+.035*math.sin(j*math.tau/n)) for j in range(n)] for rx,ry,z in [(.56,.49,3.88),(.56,.49,4.015),(.50,.43,4.015),(.50,.43,3.88)]]
    rings=g.loft(rows,lambda k,i:'deep' if k==2 else 'web',False)
    for j in range(n):
        k=(j+1)%n
        g.face([rings[-1][j],rings[-1][k],rings[0][k],rings[0][j]],'deep')
    g.section='Tan shoulder harness'
    for s in (-1,1):
        g.ribbon([(s*.64,-.70,3.52),(s*.65,-.67,3.72),(s*.66,-.44,4.04),(s*.71,-.16,4.10),(s*.72,.31,4.09),(s*.64,.57,3.9),(s*.64,.64,3.63)],.245,.068,'strap')
        # Hinged bridge lies between the carrier and the independent arm shell.
        g.ribbon([(s*.71,-.15,4.055),(s*.87,-.15,4.09),(s*1.08,-.16,4.025),(s*1.18,-.15,4.015)],.23,.054,'web',axis=(0,1,0))
        tile(s*.65,3.63,.255,.29 if s<0 else .14,-.713,.059,'trim','black')
        tile(s*.65,3.58 if s<0 else 3.63,.15,.046,-.771,.015,'strap')
        if s<0:tile(s*.65,3.69,.16,.096,-.771,.019,'steel')
    details = d['details']
    for s in (-1, 1):
        g.section = 'Strap trim'
        if details['harness'] == 'padding':
            g.ribbon([(s*.66,-.49,4.03),(s*.71,-.16,4.14),(s*.72,.25,4.13)],.31,.085,'olive')
        elif details['harness'] == 'adjuster':
            g.ribbon([(s*.65,-.69,3.76),(s*.66,-.56,3.94)],.15,.06,'web')
        elif details['harness'] == 'keeper':
            g.ribbon([(s*.65-.085,-.614,3.88),(s*.65-.085,-.675,3.88),
                      (s*.65+.085,-.675,3.88),(s*.65+.085,-.614,3.88)],.045,.026,'trim',axis=(0,0,1))
    g.section='Chest pad'
    tile(0,3.66,1.17,.48,-.65,.067,'olive','deep',.071)
    if details['chest'] == 'patch':
        tile(0,3.67,.91,.25,-.716,.028,'web',cut=.035)
    elif details['chest'] == 'molle':
        for z in (3.57,3.75):
            for x in (-.33,0,.33):
                tile(x,z,.316,.087,-.716,.040,'moss')
    else:
        # Spaces between coplanar strips expose the dark backing.
        tile(0,3.66,1.01,.30,-.716,.012,'deep')
        for z in (3.55,3.66,3.77):
            tile(0,z,1.01,.081,-.727,.018,'moss',cut=.008)
        for z in (3.605,3.715):
            for x in (-.48,-.17,.17,.48):
                tile(x,z,.05,.03,-.727,.018,'moss',cut=.002)
    for x in (-.47,0,.47):tile(x,3.28,.412,.086,-.65,.034,'web')
    g.section='Three clasp pockets'
    for idx,x in enumerate((-.595,0,.595)):
        mid=idx==1
        shell='olive' if mid else 'coyote'
        flap='moss' if mid else 'strap'
        flat_zip = mid and details['pocket'] == 'zip'
        tile(x,2.74,.563,.755,-.647,.11 if flat_zip else .207,shell,'deep' if mid else 'umber',.065)
        if flat_zip:
            tile(x,2.99,.44,.032,-.754,.023,'trim',cut=.008)
            tile(x+.17,2.947,.052,.09,-.774,.025,'strap',cut=.01)
            continue
        if details['pocket'] == 'open_top':
            tile(x,3.086,.435,.105,-.85,.026,'deep')
            tile(x,3.037,.50,.073,-.872,.026,flap)
            tile(x,2.61,.47,.097,-.852,.027,'web')
            continue
        g.front([(x-.262,3.122),(x+.228,3.122),(x+.264,3.065),(x+.25,2.896),(x+.155,2.842),(x-.174,2.842),(x-.268,2.903)],-.841,.064,flap,shell)
        tile(x,2.838,.089,.133,-.901,.021,'web' if mid else 'umber')
        tile(x,2.794,.125,.076,-.921,.018,'trim')
        tile(x,2.52,.411,.083,-.85,.026,'web' if mid else 'umber')
    for s,slot in ((-1,'right'),(1,'left')):
        flank(g,s,details['belt'],details[slot])
    back(g,details['back'],details['handle'])
    g.section='Suspended lower shield'
    for s in (-1,1):
        g.ribbon([(s*.46,-.65,2.35),(s*.46,-.664,2.13),(s*.46,-.645,1.95)],.142,.057,'umber')
        tile(s*.46,2.114,.178,.135,-.691,.034,'trim')
        tile(s*.46,2.114,.095,.063,-.721,.016,'strap',cut=.01)
    shape=[(-.61,2.02),(.61,2.02),(.69,1.94),(.636,1.62),(.37,1.295),(.24,1.216),(-.24,1.216),(-.37,1.295),(-.636,1.62),(-.69,1.94)]
    if d['guard']=='taper':
        shape=[(x*.56 if z<1.4 else x,z) for x,z in shape]
    g.front(shape,-.553,.138,'deep','web')
    g.front([(x*.949,1.62+(z-1.62)*.95) for x,z in shape],-.684,.045,'moss','olive')
    if d['guard']=='split':
        for s in (-1,1):
            g.front([(s*x,z) for x,z in [(.028,1.96),(.58,1.96),(.56,1.65),(.25,1.30),(.028,1.33)]],-.725,.035,'olive')
    else:
        factor=.64 if d['guard']=='taper' else 1
        g.front([(x*factor,z) for x,z in [(-.524,1.614),(-.277,1.476),(.277,1.476),(.524,1.614),(.34,1.331),(.22,1.268),(-.22,1.268),(-.34,1.331)]],-.726,.019,'olive')
    for z,w in [(1.862,.445),(1.705,.386)]:
        for s in (-1,1):tile(s*(w/2+.021),z,w,.077,-.758 if d['guard']=='split' else -.727,.024,'olive',cut=.015)
    return g.finish()

def shoulder(d,s):
    if d['shoulder']!='cap':
        return legacy.shoulder(d,s)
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
    g.section='Outer shoulder panel'
    sidebox(g,s,outer-.043,0,3.755,.91,.57,.082,'olive','deep')
    sidebox(g,s,outer+.037,-.01,3.74,.356,.176,.024,'strap','umber')
    g.section='Shoulder fittings'
    g.front([(s*x,z) for x,z in [(1.42,3.60),(1.96,3.63),(2.024,3.58),(2.014,3.49),(1.49,3.49)]],-.576,.025,'web')
    g.front(rect(s*1.48,3.55,.13,.091,.014),-.598,.025,'trim')
    if s>0:
        g.front([(x,z) for x,z in [(1.55,3.855),(1.71,3.885),(1.83,3.82),(1.80,3.689),(1.69,3.637),(1.575,3.705)]],-.573,.033,'deep')
        g.front([(1.60,3.77),(1.69,3.832),(1.78,3.78),(1.77,3.737),(1.69,3.78),(1.61,3.732)],-.604,.020,'strap')
    else:
        g.front(rect(-1.65,3.806,.094,.221,.019),-.574,.026,'web')
        g.front(rect(-1.65,3.752,.129,.063,.013),-.599,.019,'strap')
    return g.finish()

def flank(g, side, belt, accessory):
    g.section = 'Waist belt'
    if belt == 'open':
        for z in (2.37, 2.62, 2.87):
            sidebox(g,side,.997,0,z,1.18,.105,.045,'web')
        for y in (-.46,.46):
            sidebox(g,side,1.037,y,2.62,.11,.60,.026,'olive')
    else:
        sidebox(g,side,.997,0,2.62,1.18,.67,.045,'deep')
        if belt == 'elastic':
            for y in (-.36,0,.36):
                sidebox(g,side,1.038,y,2.62,.32,.58,.027,'web')
        else:
            for z in (2.44,2.72):
                sidebox(g,side,1.038,0,z,1.10,.12,.027,'olive')
    g.section = 'Flank accessory | '+accessory
    def box(y,z,w,h,x,d,c):
        sidebox(g,side,x,y,z,w,h,d,c)
    if accessory == 'buckle':
        box(-.19,2.62,.30,.20,1.04,.064,'trim')
        box(-.19,2.62,.16,.083,1.099,.019,'strap')
    elif accessory == 'radio':
        box(-.08,2.87,.27,.45,1.035,.125,'trim')
        box(-.08,2.58,.35,.40,1.035,.159,'olive')
        box(-.10,3.155,.042,.14,1.057,.045,'black')
        box(-.08,2.97,.17,.061,1.153,.018,'steel')
    elif accessory == 'medical':
        box(0,2.63,.57,.49,1.039,.16,'coyote')
        box(0,2.77,.52,.041,1.194,.018,'trim')
        box(.18,2.73,.061,.081,1.207,.020,'strap')
    else:
        box(0,2.64,.78,.55,1.04,.1,'olive')
        box(0,2.86,.71,.10,1.135,.028,'web')

def back(g, accessory, handle):
    g.section = 'Rear plate pocket'
    def panel(z,w,h,y,depth,color):
        g.front(rect(0,z,w,h,min(.085,h*.2)),y,depth,color,'deep',sgn=1)
    panel(3.16,1.40,.83,.672,.058,'olive')
    if accessory == 'plate':
        panel(3.50,1.21,.13,.723,.035,'web')
    elif accessory == 'identification':
        panel(3.28,1.06,.29,.723,.036,'web')
        panel(3.28,.86,.17,.754,.017,'strap')
    elif accessory == 'hydration':
        panel(3.01,.86,1.19,.712,.175,'olive')
        panel(3.45,.68,.16,.882,.037,'web')
        g.tube([(.23,.81,3.54),(.38,.77,3.72),(.58,.56,3.83),(.66,.42,4.02)],.033,'trim')
    else:
        panel(3.02,1.23,1.02,.717,.246,'coyote')
        panel(3.34,1.16,.32,.958,.054,'strap')
        panel(2.85,.96,.33,.958,.079,'umber')
    if handle:
        g.section = 'Rescue handle'
        g.ribbon([(-.32,.613,3.69),(-.32,.71,3.82),(-.22,.76,3.865),
                  (.22,.76,3.865),(.32,.71,3.82),(.32,.613,3.69)],
                 .075,.045,'web',axis=(0,1,0))

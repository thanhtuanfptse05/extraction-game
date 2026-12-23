import colorsys
import random
from geometry import keys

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
OPTIONS = {'style': ('patrol','comms','goggles'), 'finish': ('camo','patch','tape')}

REFERENCE_COLORS = dict(zip(keys, (
    'ad9a67','8c7b53','c6b780','4d4939','756746','b3a578','a59164','c8b78c',
    'a39362','c6af7a','776746','514936','393f40','262a2b','555d5b','d4a744')))

def recipe(seed, overrides):
    rng=random.Random(seed)
    def pick(key, choices):
        # Shuffle each design axis independently in seed blocks. Adjacent seeds
        # explore many silhouettes while each seed still works on its own.
        block,slot=divmod(seed,len(choices))
        order=list(choices)
        random.Random(f'field-kit-1/{key}/{block}').shuffle(order)
        return overrides.get(key) or order[slot]
    if seed==0:
        family=overrides.get('palette') or 'desert'
        shapes={'style':overrides.get('style') or 'comms','finish':overrides.get('finish') or 'patch'}
    else:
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
    colors=dict(REFERENCE_COLORS) if family=='desert' else {k:shade(c,f) for k,(c,f) in zip(keys,swatches)}
    if shapes['style']=='goggles':
        colors['glass']=lens
    design = dict(version=3,kind='helmet',seed=seed,palette=family,**shapes,colors=colors,
                mic_side=1 if seed==0 else rng.choice((-1,1)),mark_shift=rng.uniform(-.22,.22),
                lens_depth=round(rng.uniform(.95,1.10),3))
    if seed != 0:
        details = random.Random(f'helmet-details/v4/{seed}')
        design.update(version=4, details={
            'crown_marks': details.choice(('bar', 'double', 'tile')),
            'mark_sides': details.choice(('left', 'right', 'both')),
            'mark_color': details.choice(('flax', 'web', 'olive')),
            'rear_tab': details.choice(('plain', 'loop', 'twin_loops')),
        })
    return design

def field_recipe(seed, overrides):
    design = recipe(seed, overrides)
    if seed == 0:
        return design
    rng = random.Random(f'field-helmet/v5/{seed}')
    options = {
        'body': ('rivets', 'screws', 'vent_grilles'),
        'liner': ('pads', 'sweatband', 'suspension', 'adjuster'),
        'chin': ('pad', 'buckle', 'strap_anchors'),
        'front': ('mount', 'bracket', 'retainers', 'visor', 'goggles'),
        'rail': ('lamp', 'wire_clips', 'rail_caps'),
        'rear': ('beacon', 'battery', 'counterweight', 'retaining_loops'),
        'cover': ('cloth', 'camo', 'net', 'strips', 'id_patch'),
    }
    fields = {key: rng.choice(values) for key, values in options.items()}
    if design['style'] == 'goggles':
        fields['front'] = 'goggles'
    design.update(version=5, details=fields)
    return design

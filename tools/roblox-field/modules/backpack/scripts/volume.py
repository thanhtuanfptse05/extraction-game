"""Packed fabric in stud space. The backing and harness are stationary.
A panel field applies to all layers at the same XY footprint, including webbing.
The raised center fades at the perimeter and under compression straps.
"""
from math import sin,cos,pi,exp
import bmesh
from mathutils import Vector
from vol2 import finish

CORE=("01 • Hydration","02 • Asymmetric","03 • Main","04 • Drawstring","05 • Tri-zip","07 • Field","08 • Alpine","Expedition • main","Body • shaped")
BAGS=("01 • Expansion","Admin • outer","Sack • exterior","Field pack • front","Alpine • front","Expedition • admin","Pocket • bellows","Base • rounded","Stretch • mesh","Front • storm")
TOP=("Sack • weather","Field pack • hood","Alpine • storm","Expedition • detachable","Lid • draped")
COVER=("03 • Admin","Upper face","Face • laser","Face • elastic","Face • slant")
SIDE=("Sack • side pocket","Tri-zip • side bellows","Wing • cargo","Side • utility","Side • gathered")
LOCKED=("Hip","Sternum","Back •","Shoulder","Air channel","Lift loop","Sling • shoulder","Sling • lower","Sling • leather","09 • External","Frame • upright","Frame • skid","Frame • stay","Frame • ferrule","Frame • crown","Frame • lower","Sleep mat","Shield •","Radio •")
HARD=("Clasp","Compression •","Zip • carriage","Zip • stop","Zipper • slider","Zipper • grip","Loop •","Front • keeper","Frame • tensioner","Frame • bar","Drink tube • valve")
def bounds(ob):
    xyz=list(zip(*(v.co[:] for v in ob.data.vertices)))
    return tuple((min(a)+max(a))*.5 for a in xyz),tuple(max(a)-min(a) for a in xyz)


def smooth(t):
    t=min(1,max(0,t))
    return t*t*(3-2*t)


def dome(u,v):
    if abs(u)>=1 or abs(v)>=1:
        return 0.
    return ((1-u*u)*(1-v*v))**1.26*(1+.067*u-.058*v+.029*sin(4*u+2*v))


def grid(ob,cuts,remaining):
    if not cuts or remaining<8:
        return 0
    me=ob.data
    bm=bmesh.new()
    bm.from_mesh(me)
    start=len(bm.verts)
    for axis,pos in cuts:
        # Skip planes through an existing row or very near a bevel.
        cross=[e for e in bm.edges if (e.verts[0].co[axis]-pos)*(e.verts[1].co[axis]-pos)<0]
        if not cross or 2*(len(bm.verts)-start+len(cross))>remaining:
            continue
        if min(abs(v.co[axis]-pos) for e in cross for v in e.verts)<.00085: continue
        p=Vector();p[axis]=pos
        n=Vector();n[axis]=1
        bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),dist=.00012,plane_co=p,plane_no=n)
    added=2*(len(bm.verts)-start)
    if added>remaining:
        bm.free()
        return 0
    bm.to_mesh(me)
    bm.free()
    me.update()
    return added


def inflate(parts,index):
    i=index
    before=sum(len(f.vertices)-2 for o in parts for f in o.data.polygons)
    # Same tessellation for the shell in both strap poses.
    import harness
    # Strap poses have different triangle counts. Reserve the larger one's cost.
    extra={10:-24,11:-24,12:-24,13:-24,14:-24,15:-24,16:-48,17:-24,18:-20,19:-24,20:-24,21:20,22:20,23:20,24:-20}.get(i,0)
    limit=4000-max(0, -extra if harness.WORN else extra)
    room=limit-before
    bs={o:bounds(o) for o in parts}
    core=next(o for o in parts if o.name.startswith(CORE))
    (x0,y0,z0),(w,d,h)=bs[core]
    front=y0+d*.5
    side=[]
    fields=[]
    targets=[]
    for ob in parts:
        name=ob.name
        if name.startswith(LOCKED):continue
        (x,y,z),(a,b,c)=bs[ob]
        if y+b*.5<.64:continue
        face=name.startswith(BAGS+TOP+COVER)
        flank=name.startswith(SIDE)
        if face:
            strength=.145 if name.startswith(BAGS) else .092 if name.startswith(TOP) else .07
            if i==22:strength=.128
            if i==17 and name.startswith("Stretch"):strength=.108
            fields.append((x,z,a,c,y+b*.5-min(.58*b,.162),min(.146,min(a,c)*strength)))
        if flank:
            side.append((x,y,z,a,b,c))
        if name.startswith(HARD): continue
        def span(ax,offsets):
            return [(ax,bs[ob][0][ax]+bs[ob][1][ax]*t) for t in offsets]
        cuts=[]
        mid=[0,-.237,.237]
        full=[0,-.19,.19,-.346,.346]
        priority=5
        if name.startswith(("Frame • drop strap","Cargo • vertical belt","Alpine • upright")):
            priority=0
            cuts=[(2,v) for v in [4.29,3.61,3.17,2.82] if abs(v-z)<c*.47]
        elif face:
            priority=0 if name.startswith(BAGS) else 2
            cuts=span(0,[0])+span(2,[0])+span(0,mid[1:])+span(2,mid[1:])
            if i not in (7,9,21,23,24,14,19): cuts+=span(0,full[3:])+span(2,full[3:])
        elif flank:
            priority=3
            cuts=span(1,[0])+span(2,mid)
        elif ob==core:
            priority=3 if i not in (7,9,21,23,24) else 6
            cuts=span(0,mid)+span(2,mid)+span(1,[0])
            if i in (1,2,5,12,15,20):cuts+=span(0,full[3:])+span(2,full[3:])
        elif a>.29 and a>2*b and c<.25 and y>front-.12:
            priority=1
            cuts=span(0,full if a>.69 and i not in (7,9,21,23) else mid)
        elif name.startswith(("Loop field","Loop panel","Bound edge","Sack • pocket flap","Sack • flap","Hood • rolled","Stretch •","Admin • raised","Front • storm")):
            priority=1 if name.startswith(("Loop","Sack")) else 4
            cuts=span(0,mid if a>.63 else [0])+span(2,[0] if c>.25 else [])
        elif c>.3 and y+b*.5>front-.12 and b<.29:
            cuts=span(2,mid)
        elif name.startswith(("Wing • PALS","Wing • compression","Side • compression")):
            cuts=span(1,[0])
        elif i==2 and name.startswith("Sling •"):
            cuts=span(2,full)+span(0,[0])
        elif a>.44 and y+b*.5>front-.04:
            cuts=span(0,mid)
        targets.append((priority,ob,cuts))
    def delta(pt):
        x,y,z=pt
        if y<.64:return Vector()
        u=(x-x0)/(.522*w)
        v=(z-z0)/(.516*h)
        t=smooth((y-y0+.18*d)/(.61*d))
        # Width and depth vary separately. Soft goods grow away from the back.
        bulge=0 if i in (20,24) else (.117 if i in (1,2,5,12,15) else .059)
        dy=bulge*w*dome(u,v)*t
        for xx,zz,ww,hh,back,amp in fields:
            f=smooth((y-back)/min(.096,.16*ww))
            if f>0:dy+=amp*dome((x-xx)/(.507*ww),(z-zz)/(.508*hh))*f
        if i in (5,15):dy*=1-.29*exp(-((u/.126)**2))*smooth((.43-v)*6)
        if i in (7,8,9,21,23,24):dy*=1-.13*exp(-((abs(u)-.60)/.086)**2)
        if i==22:dy*=1-.21*sum(exp(-((v-k)/.068)**2) for k in [-.41,.39])
        dx=.037*w*dome((y-y0)/(.517*d),v)*smooth((abs(u)-.39)/.54)*smooth((y-.64)/.18)
        if i==22: dx*=.32
        if i in (7,9):dx*=.12
        for xx,yy,zz,ww,dd,hh in side:
            if i not in (7,9) and x*xx>0:dx+=min(dd,hh)*.107*dome((y-yy)/(.52*dd),(z-zz)/(.52*hh))*smooth((abs(x)-abs(xx)+ww*.14)/(.59*ww))
        return Vector((dx if x>0 else -dx,dy,0))
    for _,ob,cuts in sorted(targets,key=lambda item:item[0]):
        room-=grid(ob,cuts,room)
    hubs=[Vector(bs[o][0]) for o in parts if o.name.startswith("Clasp • receiver")]
    tensioners=[Vector(bs[o][0]) for o in parts if o.name.startswith("Frame • tensioner")]
    for ob in parts:
        if ob.name.startswith(LOCKED):
            if i<10:finish(ob.data)
            continue
        rigid=ob.name.startswith(HARD)
        center=Vector(bs[ob][0])
        if ob.name.startswith("Clasp •") and hubs:
            center=min(hubs,key=lambda q:(center-q).length)
        if ob.name.startswith("Frame • bar") and tensioners:
            center=min(tensioners,key=lambda q:(center-q).length)
        move=delta(center)
        if i==9 and ob.name.startswith("Hood • strap keeper"):move.y-=.011
        for v in ob.data.vertices:
            v.co+=move if rigid else delta(v.co)
        ob.data.update()
        finish(ob.data)
    print("VOLUME",i,"base",before,"total",limit-room,"fields",len(fields),flush=True)

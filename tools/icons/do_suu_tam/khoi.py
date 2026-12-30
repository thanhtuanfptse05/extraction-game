"""Bộ khối dùng chung để dựng hình các món đồ làm icon. Đơn vị tùy ý, món cao rộng khoảng 2.
Trước mặt là -Y, bên phải +X, trên +Z. Góc tính bằng độ."""
import math, os, tempfile
import bpy, bmesh
from mathutils import Matrix, Vector, Euler
from PIL import Image, ImageDraw

ITEMS = {}
STACK = [Matrix()]
MATS = {}
PI = math.pi

def item(code, tilt=0, rz=0, rx=0, ry=0):
    def deco(f):
        ITEMS[code] = (f, dict(tilt=tilt, rz=rz, rx=rx, ry=ry)); return f
    return deco

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear(); STACK[:] = [Matrix()]

def mx(loc=(0,0,0), rot=(0,0,0), s=1):
    s = (s,s,s) if isinstance(s,(int,float)) else s
    return Matrix.Translation(loc) @ Euler([math.radians(a) for a in rot]).to_matrix().to_4x4() @ Matrix.Diagonal((*s,1))

class G:
    """Nhóm: mọi khối tạo bên trong cùng dời, xoay, phóng."""
    def __init__(self, loc=(0,0,0), rot=(0,0,0), s=1): self.m = mx(loc,rot,s)
    def __enter__(self): STACK.append(STACK[-1] @ self.m)
    def __exit__(self,*a): STACK.pop()

def lin(h):
    v = [int(h[i:i+2],16)/255 for i in (0,2,4)]
    return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in v]

def mat(c):
    """'RRGGBB' màu thường, thêm '*' là phát sáng, thêm '=' là phẳng không vân."""
    if c in MATS: return MATS[c]
    m = bpy.data.materials.new(c); m.use_nodes = True
    t = m.node_tree
    b = next((n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if b is None:
        b = t.nodes.new('ShaderNodeBsdfPrincipled')
        output = next((n for n in t.nodes if n.type == 'OUTPUT_MATERIAL'), None)
        if output is None:
            output = t.nodes.new('ShaderNodeOutputMaterial')
        t.links.new(b.outputs['BSDF'], output.inputs['Surface'])
    r = lin(c[:6]); b.inputs['Base Color'].default_value = (*r,1)
    if '*' in c:
        b.inputs['Emission Color'].default_value=(*r,1); b.inputs['Emission Strength'].default_value=1
    elif '=' not in c:   # vân cọ nhẹ cho giống model đã có
        co=t.nodes.new('ShaderNodeTexCoord'); mp=t.nodes.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(1.2,1.2,5)
        mp.inputs['Rotation'].default_value=(.5,.4,.3)
        n=t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=1.6; n.inputs['Detail'].default_value=1
        ra=t.nodes.new('ShaderNodeValToRGB'); ra.color_ramp.elements[0].position=.38; ra.color_ramp.elements[1].position=.62
        ra.color_ramp.elements[0].color=(*[x*.84 for x in r],1); ra.color_ramp.elements[1].color=(*[min(1,x*1.1) for x in r],1)
        t.links.new(co.outputs['Object'],mp.inputs[0]); t.links.new(mp.outputs[0],n.inputs[0]); t.links.new(n.outputs[0],ra.inputs[0]); t.links.new(ra.outputs[0],b.inputs['Base Color'])
    MATS[c]=m; return m

def put(me, cs, loc, rot, s=1, smooth=38):
    o = bpy.data.objects.new('k',me); bpy.context.collection.objects.link(o)
    for c in (cs if isinstance(cs,(list,tuple)) else [cs]): me.materials.append(mat(c) if isinstance(c,str) else c)
    o.matrix_world = STACK[-1] @ mx(loc,rot,s)
    if smooth:
        me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.set_sharp_from_angle(angle=math.radians(smooth))
    me.update(); return o

def frombm(bm,*a,**k):
    me=bpy.data.meshes.new('k'); bm.normal_update(); bm.to_mesh(me); bm.free(); return put(me,*a,**k)

def bev(bm,b,seg=2,ang=40):
    if b<=0: return
    es=[e for e in bm.edges if len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(ang)]
    bmesh.ops.bevel(bm,geom=es,offset=b,segments=seg,profile=.6,affect='EDGES',clamp_overlap=True)

def box(size,loc,c,b=.04,rot=(0,0,0),seg=2,top=None,taper=None):
    """top: màu mặt trên; taper: (tx,ty) co mặt trên."""
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts:
        k=(taper if taper and v.co.z>0 else (1,1)); v.co=Vector((v.co.x*size[0]*k[0],v.co.y*size[1]*k[1],v.co.z*size[2]))
    bev(bm,min(b,min(size)*.49),seg); return frombm(bm,c,loc,rot)

AX={'z':(0,0,0),'x':(0,90,0),'y':(90,0,0)}
def cyl(r,h,loc,c,ax='z',b=.02,r2=None,seg=40,rot=None):
    bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=seg,radius1=r,radius2=r if r2 is None else r2,depth=h)
    bev(bm,min(b,h*.45,r*.45),2,50); return frombm(bm,c,loc,rot or AX[ax])

def ball(r,loc,c,s=(1,1,1),rot=(0,0,0),seg=40):
    bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=seg//2,radius=r); return frombm(bm,c,loc,rot,s,smooth=60)

def lathe(prof,c,loc=(0,0,0),rot=(0,0,0),bands=None,seg=56,smooth=38,s=1):
    """prof: [(r,z)] từ dưới lên. bands: {chỉ số đoạn: màu}."""
    cs=[c]; bm=bmesh.new(); rings=[]
    for r,z in prof:
        rings.append([bm.verts.new((0,0,z))] if r<=1e-5 else [bm.verts.new((r*math.cos(2*PI*i/seg),r*math.sin(2*PI*i/seg),z)) for i in range(seg)])
    for k in range(len(rings)-1):
        a,b=rings[k],rings[k+1]; mi=0
        if bands and k in bands:
            if bands[k] not in cs: cs.append(bands[k])
            mi=cs.index(bands[k])
        for i in range(seg):
            j=(i+1)%seg
            if len(a)==1 and len(b)==1: continue
            f=bm.faces.new([a[0],b[j],b[i]] if len(a)==1 else [a[i],a[j],b[0]] if len(b)==1 else [a[i],a[j],b[j],b[i]]); f.material_index=mi
    return frombm(bm,cs,loc,rot,s,smooth=smooth)

def torus(R,r,loc,c,ax='z',rot=None,arc=360,s=1,seg=64):
    n=max(6,int(seg*arc/360)); p=[(R*math.cos(math.radians(arc)*i/n),R*math.sin(math.radians(arc)*i/n),0) for i in range(n+(arc<360))]
    return tube(p,r,c,closed=arc>=360,loc=loc,rot=rot or AX[ax],curve=False,s=s)

def tube(pts,r,c,closed=False,curve=True,loc=(0,0,0),rot=(0,0,0),s=1,res=8,radii=None,caps=True):
    cu=bpy.data.curves.new('k','CURVE'); cu.dimensions='3D'; cu.bevel_depth=r; cu.bevel_resolution=4; cu.use_fill_caps=caps; cu.resolution_u=res
    if curve:
        sp=cu.splines.new('BEZIER'); sp.bezier_points.add(len(pts)-1)
        for i,(q,p) in enumerate(zip(sp.bezier_points,pts)):
            q.co=p; q.handle_left_type=q.handle_right_type='AUTO'
            if radii: q.radius=radii[i]
    else:
        sp=cu.splines.new('POLY'); sp.points.add(len(pts)-1)
        for i,(q,p) in enumerate(zip(sp.points,pts)):
            q.co=(*p,1)
            if radii: q.radius=radii[i]
    sp.use_cyclic_u=closed
    return curve2(cu,c,loc,rot,s,60)

def curve2(cu,c,loc,rot,s,smooth):
    o=bpy.data.objects.new('t',cu); bpy.context.collection.objects.link(o); bpy.context.view_layer.update()
    me=bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o)
    return put(me,c,loc,rot,s,smooth)

def ext(pts,h,c,loc=(0,0,0),rot=(0,0,0),b=.03,curve=False,s=1):
    """Đùn hình 2D (XY) dày h. pts là một đường hay danh sách đường; đường sau là lỗ."""
    lines=pts if isinstance(pts[0][0],(list,tuple)) else [pts]
    cu=bpy.data.curves.new('k','CURVE'); cu.dimensions='2D'; cu.fill_mode='BOTH'; cu.resolution_u=8
    b=min(b,h*.45); cu.extrude=h/2-b; cu.bevel_depth=b; cu.offset=-b; cu.bevel_resolution=1
    for L in lines:
        if curve:
            sp=cu.splines.new('BEZIER'); sp.bezier_points.add(len(L)-1)
            for q,p in zip(sp.bezier_points,L): q.co=(*p,0); q.handle_left_type=q.handle_right_type='AUTO'
        else:
            sp=cu.splines.new('POLY'); sp.points.add(len(L)-1)
            for q,p in zip(sp.points,L): q.co=(*p,0,1)
        sp.use_cyclic_u=True
    return curve2(cu,c,loc,rot,s,38)

STAND=(90,0,0)   # đặt hình đùn đứng, mặt quay về trước
def circ(r,x=0,y=0,n=40,a0=0,a1=360): 
    k=n if a1-a0>=360 else n-1
    return [(x+r*math.cos(math.radians(a0+(a1-a0)*i/k)),y+r*math.sin(math.radians(a0+(a1-a0)*i/k))) for i in range(n)]
def rr(w,h,r=.1,x=0,y=0,n=6):
    r=min(r,w/2-1e-4,h/2-1e-4); o=[]
    for cx,cy,a in((w/2-r,h/2-r,0),(-w/2+r,h/2-r,90),(-w/2+r,-h/2+r,180),(w/2-r,-h/2+r,270)): o+=circ(r,x+cx,y+cy,n,a,a+90)
    return o
def ngon(n,r,x=0,y=0,a=0): return circ(r,x,y,n,a,a+360)
def gear(n,r1,r2,w=.5):
    o=[]
    for i in range(n):
        for f,r in((-.5*w-.08,r1),(-.5*w+.06,r2),(.5*w-.06,r2),(.5*w+.08,r1)): a=2*PI*(i+f)/n; o.append((r*math.cos(a),r*math.sin(a)))
    return o

TMP=tempfile.mkdtemp()
def pic(w,h,draw,loc=(0,0,0),rot=(0,0,0),r=.03,px=512,bg='FFFFFF',glow=False,bend=0,alphahole=None):
    """Tấm mỏng có hình vẽ bằng PIL. draw(d,W,H) vẽ lên ảnh; mặt hướng +Z. bend: cong theo X."""
    W=px; H=max(8,int(px*h/w)); im=Image.new('RGB',(W,H),'#'+bg); draw(ImageDraw.Draw(im),W,H)
    f=os.path.join(TMP,f'{len(os.listdir(TMP))}.png'); im.save(f)
    m=bpy.data.materials.new('pic'); m.use_nodes=True; t=m.node_tree; b=next(n for n in t.nodes if n.type=='BSDF_PRINCIPLED')
    n=t.nodes.new('ShaderNodeTexImage'); n.image=bpy.data.images.load(f); n.extension='EXTEND'; t.links.new(n.outputs[0],b.inputs['Base Color'])
    if glow: b.inputs['Emission Color'].default_value=(1,1,1,1); b.inputs['Emission Strength'].default_value=1
    bm=bmesh.new(); uv=bm.loops.layers.uv.new()
    if bend:
        N=24; vs=[[bm.verts.new((bend*math.sin(w*(i/N-.5)/bend),y,bend*math.cos(w*(i/N-.5)/bend)-bend)) for i in range(N+1)] for y in(-h/2,h/2)]
        for i in range(N):
            fc=bm.faces.new([vs[0][i],vs[0][i+1],vs[1][i+1],vs[1][i]])
            for l,q in zip(fc.loops,((i/N,0),((i+1)/N,0),((i+1)/N,1),(i/N,1))): l[uv].uv=q
    else:
        fc=bm.faces.new([bm.verts.new((x,y,0)) for x,y in rr(w,h,r)])
        for l in fc.loops: l[uv].uv=(l.vert.co.x/w+.5,l.vert.co.y/h+.5)
    return frombm(bm,m,loc,rot,smooth=60)

def lines(d,x0,y0,x1,n,gap,c='#8A8578',th=6,seed=1):
    """Dòng chữ giả."""
    import random; q=random.Random(seed)
    for i in range(n): d.rectangle((x0,y0+i*gap,x0+(x1-x0)*(q.uniform(.75,1) if i<n-1 else .5),y0+i*gap+th),fill=c)

def join(o,cutter):
    """Khoét cutter khỏi o."""
    m=o.modifiers.new('b','BOOLEAN'); m.object=cutter; m.operation='DIFFERENCE'; m.solver='EXACT'
    bpy.context.view_layer.update(); me=bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    o.modifiers.clear(); o.data=me; bpy.data.objects.remove(cutter); me.polygons.foreach_set('use_smooth',[True]*len(me.polygons)); me.set_sharp_from_angle(angle=math.radians(38)); return o
cut=join
def screw(loc,r=.05,ax='z',c='9AA1AB'): cyl(r,.03,loc,c,ax,.01,seg=16)

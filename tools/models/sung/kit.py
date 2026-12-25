"""Bộ dựng khối dùng chung cho mọi khẩu súng (khung: docs/design/model/khung-sung.md).
Chỉ có hình cơ bản và phép dựng; không có dáng, tỉ lệ hay số đo của khẩu nào.
Đơn vị: 1 = 100 mm. Nòng về +X, z = 0 là trục nòng, bên phải súng là -Y. Không có số ngẫu nhiên.
Mỗi bộ phận (bo) là một nhóm khối, sau này là một MeshPart riêng. Mã chất của từng khối tra trong vat_lieu.py."""
import bpy,bmesh,math
from mathutils import Vector,Matrix
PARTS={};CUR=[None]
def bo(ten): CUR[0]=ten;PARTS.setdefault(ten,[])
def _xong(bm,m,vat=0):
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new('k');bm.to_mesh(me);bm.free()
    o=bpy.data.objects.new('k',me);bpy.context.collection.objects.link(o);o['chat']=m;o['vat']=vat;o['bo']=CUR[0];PARTS[CUR[0]].append(o)
    return o
def mc(zt,zb,w,ft=.6,fb=.6,ht=.15,hb=.15,y=0):
    """Mặt cắt tám cạnh: nửa bề dày w, mặt trên rộng ft*w, mặt dưới fb*w, vát trên cao ht*H, vát dưới hb*H."""
    H=zt-zb
    return [(y-w*ft,zt),(y+w*ft,zt),(y+w,zt-ht*H),(y+w,zb+hb*H),(y+w*fb,zb),(y-w*fb,zb),(y-w,zb+hb*H),(y-w,zt-ht*H)]
def mc2(zt,zb,wt,p1,p2,wb,y=0):
    """Mặt cắt tám điểm ghi thẳng: mặt trên rộng wt ở cao zt; gờ trên p1=(nửa dày, cao); gờ dưới p2; mặt dưới rộng wb ở zb.
    Mặt vát trên nối mặt trên với gờ trên, mặt hông nối hai gờ, mặt vát dưới nối gờ dưới với mặt dưới: ba mảng sáng tối."""
    (w1,z1),(w2,z2)=p1,p2
    return [(y-wt,zt),(y+wt,zt),(y+w1,z1),(y+w2,z2),(y+wb,zb),(y-wb,zb),(y-w2,z2),(y-w1,z1)]
def noi_suy(tram,x):
    """Mặt cắt của một thân tại x bất kỳ (nội suy thẳng giữa hai trạm)."""
    for (x1,a),(x2,b) in zip(tram,tram[1:]):
        if x1<=x<=x2:
            t=(x-x1)/(x2-x1);return [(p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t) for p,q in zip(a,b)]
    return tram[0][1] if x<tram[0][0] else tram[-1][1]
def no(s,d,tren=None):
    """Nới mặt cắt ra ngoài một khoảng d (để dựng đai, đệm ôm sát thân). tren: nâng riêng mặt trên thêm."""
    cy=sum(p[0] for p in s)/len(s);cz=sum(p[1] for p in s)/len(s);r=[]
    for i,(y,z) in enumerate(s):
        v=Vector((y-cy,z-cz));v=v.normalized()*d if v.length>1e-6 else v;r.append((y+v.x,z+v.y+(tren or 0 if i<2 else 0)))
    return r
def ong(x1,x2,r1,r2,m,n=8,z=0,y=0,xoay=.5):
    """Ống rỗng n cạnh dọc trục X (vòng chụp đầu ruồi, vòng kẹp): r1 ngoài, r2 trong."""
    bm=bmesh.new();V=[[bm.verts.new((x,y+r*math.sin(2*math.pi*(i+xoay)/n),z+r*math.cos(2*math.pi*(i+xoay)/n))) for i in range(n)] for x in(x1,x2) for r in(r1,r2)]   # x1 ngoài, x1 trong, x2 ngoài, x2 trong
    for j in range(n):
        k=(j+1)%n
        for a,b in((0,2),(3,1),(1,0),(2,3)): bm.faces.new((V[a][j],V[a][k],V[b][k],V[b][j]))
    return _xong(bm,m)
def than(tram,m,dau=True,cuoi=True):
    """Thân thuôn: tram = [(x, mặt cắt)], các mặt cắt cùng số đỉnh. Mỗi ô nối bằng hai tam giác, chéo theo đường ngắn hơn."""
    bm=bmesh.new();R=[[bm.verts.new((x,y,z)) for y,z in s] for x,s in tram];n=len(R[0])
    if dau: bm.faces.new(R[0])
    if cuoi: bm.faces.new(R[-1][::-1])
    for a,b in zip(R,R[1:]):
        for j in range(n):
            q=(a[j],a[(j+1)%n],b[(j+1)%n],b[j])
            if (q[0].co-q[2].co).length<=(q[1].co-q[3].co).length: bm.faces.new((q[0],q[1],q[2]));bm.faces.new((q[0],q[2],q[3]))
            else: bm.faces.new((q[0],q[1],q[3]));bm.faces.new((q[1],q[2],q[3]))
    return _xong(bm,m)
def tien(bd,m,n=8,z=0,y=0,xoay=.5):
    """Khối tiện quanh trục X: bd = [(x, bán kính)], n cạnh, tô phẳng từng mặt."""
    bm=bmesh.new();R=[[bm.verts.new((x,y+r*math.sin(2*math.pi*(i+xoay)/n),z+r*math.cos(2*math.pi*(i+xoay)/n))) for i in range(n)] for x,r in bd]
    bm.faces.new(R[0]);bm.faces.new(R[-1][::-1])
    for a,b in zip(R,R[1:]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def tru(a,b,r,m,n=6,r2=None):
    """Trụ n cạnh nối hai điểm bất kỳ."""
    a,b=Vector(a),Vector(b);bm=bmesh.new();bmesh.ops.create_cone(bm,cap_ends=True,segments=n,radius1=r,radius2=r2 or r,depth=(b-a).length)
    bm.transform(Matrix.Translation((a+b)/2)@(b-a).to_track_quat('Z','Y').to_matrix().to_4x4());return _xong(bm,m)
def cau(c,r,m,n=6,v=4,dx=1.):
    bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=n,v_segments=v,radius=r);bm.transform(Matrix.Translation(c)@Matrix.Diagonal((1,1,dx,1)));return _xong(bm,m)
def tam(p,day,m,y=0,vat=.015):
    """Tấm theo biên dạng (x,z), dày `day` theo Y, cạnh vát `vat`."""
    bm=bmesh.new();a=[bm.verts.new((x,y-day/2,z)) for x,z in p];c=[bm.verts.new((x,y+day/2,z)) for x,z in p]
    bm.faces.new(a);bm.faces.new(c[::-1]);n=len(p)
    for i in range(n): bm.faces.new((a[i],c[i],c[(i+1)%n],a[(i+1)%n]))
    return _xong(bm,m,vat)
def hop(x,z,dx,dz,dy,m,y=0,vat=.012,g=0):
    c,s=math.cos(math.radians(g)),math.sin(math.radians(g))
    return tam([(x+u*dx/2*c-w*dz/2*s,z+u*dx/2*s+w*dz/2*c) for u,w in((-1,-1),(-1,1),(1,1),(1,-1))],dy,m,y,vat)
def dai(duong,day,rong,m,y=0,kin=False,vat=0):
    """Nẹp uốn theo đường (x,z): dày `day` trong mặt phẳng, rộng `rong` theo Y, góc nối liền (không chồng khối)."""
    P=[Vector(p) for p in duong];n=len(P);tr,ng=[],[]
    for i,p in enumerate(P):
        a=P[i-1] if (i>0 or kin) else None;b=P[(i+1)%n] if (i<n-1 or kin) else None
        d1=(p-a).normalized() if a is not None else (b-p).normalized();d2=(b-p).normalized() if b is not None else d1
        n1=Vector((-d1.y,d1.x));n2=Vector((-d2.y,d2.x));mi=(n1+n2).normalized();k=day/2/max(mi.dot(n1),.35)
        tr.append(p+mi*k);ng.append(p-mi*k)
    bm=bmesh.new();V=[[bm.verts.new((q.x,y+s*rong/2,q.y)) for q in L] for L in(tr,ng) for s in(-1,1)]   # tr-,tr+,ng-,ng+
    for i in range(n if kin else n-1):
        j=(i+1)%n
        for a,b in((0,1),(1,3),(3,2),(2,0)): bm.faces.new((V[a][i],V[b][i],V[b][j],V[a][j]))
    if not kin:
        bm.faces.new((V[0][0],V[1][0],V[3][0],V[2][0]));bm.faces.new((V[0][-1],V[2][-1],V[3][-1],V[1][-1]))
    return _xong(bm,m,vat)
def chot(x,z,y,r,m,dai_=.02,n=8):
    """Chốt ngang, lộ đầu hai bên thân."""
    for q in(-1,1): tru((x,q*(y-.03),z),(x,q*(y+dai_),z),r,m,n)
def them(o,m):
    """Đưa một khối dựng bằng khoi_nhe.py vào bộ phận đang mở."""
    if o.name not in bpy.context.collection.objects: bpy.context.collection.objects.link(o)
    o['chat']=m;o['vat']=0;o['bo']=CUR[0];PARTS[CUR[0]].append(o);return o
DAO=[]
def khoet(o,*dao):
    """Khoét thật vào khối o bằng các khối dao (vừa dựng bằng tam, hop, tru trong cùng bộ phận). Dao được bỏ khỏi bộ phận và xóa sau khi khoét."""
    for d in dao:
        for ds in PARTS.values():
            if d in ds: ds.remove(d)
        m=o.modifiers.new('k','BOOLEAN');m.operation='DIFFERENCE';m.solver='EXACT';m.object=d;DAO.append(d)
def moi(f,*a,**kw):
    """Gọi một phép dựng và trả về khối vừa tạo (để khoét hoặc sửa tiếp)."""
    f(*a,**kw);return PARTS[CUR[0]][-1]
def bo_nay(): return PARTS[CUR[0]]
def mc10(zt,zb,wt,p1,pm,p2,wb):
    """Mặt cắt mười điểm: như mc2 nhưng mặt hông gãy ở pm, cho thân có gờ dọc giữa hông."""
    (a,b),(c,d),(e,f)=p1,pm,p2;return [(-wt,zt),(wt,zt),(a,b),(c,d),(e,f),(wb,zb),(-wb,zb),(-e,f),(-c,d),(-a,b)]
def vong(x,z,ry,h,r,m='S'):
    """Khoen dây đeo nằm ngang thân (mặt phẳng YZ), treo từ điểm (x, z)."""
    P=[(-ry*.6,z),(ry*.6,z),(ry,z-h*.3),(ry,z-h*.7),(ry*.6,z-h),(-ry*.6,z-h),(-ry,z-h*.7),(-ry,z-h*.3)]
    for (a,b),(c,d) in zip(P,P[1:]+P[:1]): tru((x,a,b),(x,c,d),r,m,6)
def oc(x,z,y,r,m='S'):
    """Đầu ốc nổi hai bên thân."""
    chot(x,z,y,r,m,.012,8);chot(x,z,y,r*.45,'D',.014,6)
def xoa_bo(ten):
    """Bỏ hẳn một bộ phận (phụ kiện thay cho chi tiết mặc định)."""
    for o in PARTS.pop(ten,[]): bpy.data.objects.remove(o)
def lam_lai():
    """Xóa mọi thứ đã dựng, để dựng khẩu khác trong cùng một lần chạy."""
    for ds in PARTS.values():
        for o in ds:
            for m in o.modifiers:
                if m.type=='BOOLEAN' and m.object and m.object.name in bpy.data.objects: bpy.data.objects.remove(m.object)
            bpy.data.objects.remove(o)
    PARTS.clear();DAO.clear();CUR[0]=None
def hoan_thien():
    """Gắn vát thật vào tấm thép, tam giác hóa, trả về số tam giác từng bộ phận."""
    for ds in PARTS.values():
        for o in ds:
            if o['vat']:
                md=o.modifiers.new('v','BEVEL');md.width=o['vat'];md.segments=1;md.limit_method='ANGLE';md.angle_limit=math.radians(40);md.use_clamp_overlap=True
    bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get()
    for ds in PARTS.values():
        for o in ds:
            me=bpy.data.meshes.new_from_object(o.evaluated_get(dg));o.modifiers.clear();bm=bmesh.new();bm.from_mesh(me)
            bmesh.ops.triangulate(bm,faces=bm.faces);bm.to_mesh(me);bm.free();o.data=me
    for d in DAO: bpy.data.objects.remove(d)
    DAO.clear()
    return {t:sum(len(o.data.polygons) for o in ds) for t,ds in PARTS.items()}

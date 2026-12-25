"""Bộ khối nhẹ cho lưới vào game: mỗi hình ít cạnh, ghép và khoét bằng boolean thật nên không còn mặt khuất bên trong.
Cùng đơn vị và trục với khoi_net.py và kit.py. Dựng xong thì don() rồi đưa vào bộ phận bằng kit.them(khối, mã chất). Chi tiết nhỏ (khía, rãnh, lỗ lục giác, mép bo) không dựng ở đây mà in từ bản nét (in_chi_tiet.py).
Số cạnh: ống lớn 12, ống nhỏ và núm 8. Tên tru ở đây là phép TRỪ khối, khác kit.tru (trụ n cạnh): nhập bằng `import khoi_nhe as H` rồi gọi H.tru."""
import bpy,bmesh,math
from mathutils import Vector
_T={'x':(1,2,0),'y':(0,2,1),'z':(0,1,2)}
def _ob(V,Fs,ten='k'):
    me=bpy.data.meshes.new(ten);bm=bmesh.new();vs=[bm.verts.new(v) for v in V]
    for f in Fs: bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free();o=bpy.data.objects.new(ten,me);bpy.context.scene.collection.objects.link(o);return o
def _dat(truc,u,v,t): i,j,k=_T[truc];p=[0,0,0];p[i],p[j],p[k]=u,v,t;return p
def cham(P,c,idx=None):
    """Vát góc của đa giác: mỗi góc trong idx (mặc định mọi góc) thành hai đỉnh cách góc c."""
    R=[];n=len(P)
    for i,p in enumerate(P):
        k=c.get(i,0) if isinstance(c,dict) else (c if idx is None or i in idx or i-n in idx else 0)
        if not k: R.append(p);continue
        for q in (P[i-1],P[(i+1)%n]): d=math.dist(p,q);e=min(k,d*.45);R.append((p[0]+(q[0]-p[0])*e/d,p[1]+(q[1]-p[1])*e/d))
    return R
def _thu(P,d):
    """Thu đa giác vào d, giữ số đỉnh."""
    A=sum(P[i-1][0]*P[i][1]-P[i][0]*P[i-1][1] for i in range(len(P)));s=1 if A>0 else -1;R=[]
    for i,p in enumerate(P):
        a,b=P[i-1],P[(i+1)%len(P)];n=[]
        for u,v in((a,p),(p,b)): L=math.dist(u,v);n.append((-(v[1]-u[1])/L*s,(v[0]-u[0])/L*s))
        k=1+n[0][0]*n[1][0]+n[0][1]*n[1][1];R.append((p[0]+d*(n[0][0]+n[1][0])/k,p[1]+d*(n[0][1]+n[1][1])/k))
    return R
def loft(tram,truc='x',kin=False):
    """Nối các vòng cùng số đỉnh: tram=[(t,[(u,v)...])]. kin: vòng cuối nối về vòng đầu (ống rỗng)."""
    n=len(tram[0][1]);V=[_dat(truc,u,v,t) for t,P in tram for u,v in P];m=len(tram);Fs=[]
    for a in range(m if kin else m-1):
        b=(a+1)%m;Fs+=[(a*n+i,a*n+(i+1)%n,b*n+(i+1)%n,b*n+i) for i in range(n)]
    if not kin: Fs+=[tuple(range(n)),tuple((m-1)*n+i for i in range(n))]
    return _ob(V,Fs)
def dun(P,a,b,truc='y',vat=0):
    """Đa giác ép dọc truc; vat: vát mép ở hai đầu."""
    a,b=min(a,b),max(a,b);return loft([(a,_thu(P,vat)),(a+vat,P),(b-vat,P),(b,_thu(P,vat))] if vat else [(a,P),(b,P)],truc)
def hop(x1,x2,y1,y2,z1,z2,vat=0): return dun([(x1,y1),(x2,y1),(x2,y2),(x1,y2)],z1,z2,'z',vat)
def vtron(r,n,u=0,v=0,pha=.5): return [(u+r*math.cos(2*math.pi*(i+pha)/n),v+r*math.sin(2*math.pi*(i+pha)/n)) for i in range(n)]
def tia(P,n,u=0,v=0,pha=.5):
    """Lấy n điểm của đa giác P theo các tia đều quanh (u,v), để nối được với vòng tròn n cạnh."""
    from shapely.geometry import Polygon,LineString
    g=(P if hasattr(P,'geom_type') else Polygon(P)).exterior;R=[]
    for i in range(n):
        a=2*math.pi*(i+pha)/n;q=g.intersection(LineString([(u,v),(u+9*math.cos(a),v+9*math.sin(a))]));q=max(getattr(q,'geoms',[q]),key=lambda p:p.distance(LineString([(u,v),(u,v+1e-6)])));R.append((q.x,q.y))
    return R
def tien(bd,tam=(0,0,0),truc='x',n=12,kin=False,dau=1,pha=.5):
    """Tiện: bd=[(t,r)] dọc truc từ tam, dau=-1 lật chiều."""
    i,j,k=_T[truc];return loft([(tam[k]+dau*t,vtron(r,n,tam[i],tam[j],pha)) for t,r in bd],truc,kin)
def _bool(a,b,op):
    m=a.modifiers.new('b','BOOLEAN');m.operation=op;m.object=b;m.solver='MANIFOLD';bpy.context.view_layer.update()
    me=bpy.data.meshes.new_from_object(a.evaluated_get(bpy.context.evaluated_depsgraph_get()));a.modifiers.clear();a.data=me;bpy.data.objects.remove(b);assert len(me.polygons),'boolean rỗng';return a
def gop(a,*L):
    for b in L: a=_bool(a,b,'UNION')
    return a
def tru(a,*L):
    for b in L: a=_bool(a,b,'DIFFERENCE')
    return a
def giao(a,b): return _bool(a,b,'INTERSECT')
def don(o,gan=.0025,goc=1.5):
    """Dọn: gộp đỉnh sát nhau, bỏ cạnh thừa trên mặt phẳng, chia tam giác. Trả về (tam giác, cạnh hở).
    Mặt phẳng nhiều lỗ có lúc bị chia tam giác chồng lên nhau: lưới vẫn kín nhưng diện tích tăng và ảnh in ra vệt bẩn. Diện tích đổi thì thử cách chia khác, cuối cùng thì giữ nguyên cạnh thừa."""
    for bo_canh,chia in((1,'BEAUTY'),(1,'EAR_CLIP'),(0,'EAR_CLIP')):
        bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=gan)
        bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=.0005);dt=sum(f.calc_area() for f in bm.faces)
        if bo_canh: bmesh.ops.dissolve_limit(bm,angle_limit=math.radians(goc),verts=bm.verts,edges=bm.edges)
        bmesh.ops.triangulate(bm,faces=bm.faces,quad_method='BEAUTY',ngon_method=chia)
        bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=.0005);bmesh.ops.triangulate(bm,faces=bm.faces);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);h=sum(len(e.link_faces)!=2 for e in bm.edges);n=len(bm.faces);lech=abs(sum(f.calc_area() for f in bm.faces)/max(dt,1e-9)-1)
        if lech<.003 or not bo_canh: break
        bm.free()
    bm.to_mesh(o.data);bm.free();return n,h

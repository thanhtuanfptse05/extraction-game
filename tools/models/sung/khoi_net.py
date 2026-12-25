"""Bộ khối mịn của nhóm súng: dựng bằng trường khoảng cách (SDF), nên mọi mép đều bo thật, chỗ hai khối gặp nhau có góc lượn như đồ đúc và phay.
Mỗi hình là một S: hàm khoảng cách f(x,y,z) và hộp bao. Ghép bằng  a|b (nối), a-b (khoét), a&b (giao); hoa(a,b,k) và cat(a,b,k) cho góc lượn to hơn.
Trục và đơn vị như kit.py: 1 = 100 mm, nòng +X, lên +Z, bên phải súng -Y."""
import numpy as np,math
from shapely.geometry import Polygon,LineString,Point,box as _box
from shapely.ops import unary_union
F=np.float32
K_NOI,K_KHOET=.006,.006        # góc lượn mặc định khi nối và khi khoét (0,6 mm)
def _smin(a,b,k):
    if k<=0: return np.minimum(a,b)
    h=np.maximum(k-np.abs(a-b),0)/k;return np.minimum(a,b)-h*h*k*.25
class S:
    def __init__(s,f,lo,hi): s.f=f;s.lo=np.array(lo,float);s.hi=np.array(hi,float)
    def __or__(a,b): return hoa(a,b,K_NOI)
    def __sub__(a,b): return cat(a,b,K_KHOET)
    def __and__(a,b): return S(lambda x,y,z:-_smin(-a.f(x,y,z),-b.f(x,y,z),K_KHOET),np.maximum(a.lo,b.lo),np.minimum(a.hi,b.hi))
    def doi(s,dx=0,dy=0,dz=0): return S(lambda x,y,z:s.f(x-F(dx),y-F(dy),z-F(dz)),s.lo+[dx,dy,dz],s.hi+[dx,dy,dz])
    def lat(s): return S(lambda x,y,z:s.f(x,-y,z),[s.lo[0],-s.hi[1],s.lo[2]],[s.hi[0],-s.lo[1],s.hi[2]])      # đối xứng qua mặt giữa
def hoa(a,b,k): return S(lambda x,y,z:_smin(a.f(x,y,z),b.f(x,y,z),k),np.minimum(a.lo,b.lo),np.maximum(a.hi,b.hi))
def cat(a,b,k): return S(lambda x,y,z:-_smin(-a.f(x,y,z),b.f(x,y,z),k),a.lo,a.hi)
def noi(*ds,k=K_NOI):
    r=ds[0]
    for d in ds[1:]: r=hoa(r,d,k)
    return r
# ---------------- hình phẳng ----------------
def pg(P,bo=0,lom=None):
    """Đa giác, bo góc lồi bán kính bo, góc lõm bán kính lom (mặc định bằng bo)."""
    p=P if hasattr(P,'geom_type') else Polygon(P);p=p.buffer(0);lom=bo if lom is None else lom
    if bo: p=p.buffer(-bo,quad_segs=10).buffer(bo,quad_segs=10)
    assert not p.is_empty,'bo to hơn hình'
    if lom: p=p.buffer(lom,quad_segs=10).buffer(-lom,quad_segs=10)
    return p
def _canh(p):
    E=[]
    for g in (p.geoms if hasattr(p,'geoms') else [p]):
        for r in [g.exterior,*g.interiors]:
            c=np.array(r.coords);E+=list(zip(c[:-1],c[1:]))
    return np.array(E,F)
def _sdf2(E,u,v):
    """Khoảng cách có dấu tới đa giác (cạnh E) tại lưới u x v: trả về mảng (len(u),len(v))."""
    U,V=np.meshgrid(u.astype(F),v.astype(F),indexing='ij');d=np.full(U.shape,1e9,F);trong=np.zeros(U.shape,bool)
    for (ax,ay),(bx,by) in E:
        ex,ey=bx-ax,by-ay;n=ex*ex+ey*ey
        if n<1e-14: continue
        wx,wy=U-ax,V-ay;t=np.clip((wx*ex+wy*ey)/n,0,1);d=np.minimum(d,(wx-ex*t)**2+(wy-ey*t)**2)
        if ay!=by: trong^=((ay>V)!=(by>V))&(U<ex*(V-ay)/ey+ax)
    d=np.sqrt(d);return np.where(trong,-d,d)
def _ep(d2,h,r):
    """Ép đùn: d2 của hình đã thu vào r, h = |t|-nửa dày+r."""
    return np.minimum(np.maximum(d2,h),0)+np.sqrt(np.maximum(d2,0)**2+np.maximum(h,0)**2)-F(r)
_T={'x':(1,2,0),'y':(0,2,1),'z':(0,1,2)}        # hai trục của hình phẳng, rồi trục ép
def dun(P,a,b,truc='y',r=.008,bo=0,lom=None):
    """Hình phẳng P ép dọc `truc` từ a tới b, mọi mép bo r. P theo (x,z) khi ép y, (y,z) khi ép x, (x,y) khi ép z."""
    p=pg(P,bo,lom);a,b=min(a,b),max(a,b);r=min(r,(b-a)*.49);q=p.buffer(-r,join_style=2);assert not q.is_empty,'mép bo to hơn hình';E=_canh(q);i,j,k=_T[truc];m,h=(a+b)/2,(b-a)/2
    def f(*X):
        d=_sdf2(E,X[i].ravel(),X[j].ravel());sh=[1,1,1];sh[i]=d.shape[0];sh[j]=d.shape[1];return _ep(d.reshape(sh),np.abs(X[k]-F(m))-F(h-r),r)
    lo,hi=[0]*3,[0]*3;bb=p.bounds;lo[i],lo[j],hi[i],hi[j]=bb;lo[k],hi[k]=a,b;return S(f,lo,hi)
def hop(x1,x2,y1,y2,z1,z2,r=.012):
    """Hộp bo mọi mép."""
    c=np.array([(x1+x2)/2,(y1+y2)/2,(z1+z2)/2],F);h=np.array([abs(x2-x1)/2,abs(y2-y1)/2,abs(z2-z1)/2],F);r=min(r,h.min()*.98)
    def f(x,y,z):
        qx,qy,qz=np.abs(x-c[0])-h[0]+F(r),np.abs(y-c[1])-h[1]+F(r),np.abs(z-c[2])-h[2]+F(r)
        return np.sqrt(np.maximum(qx,0)**2+np.maximum(qy,0)**2+np.maximum(qz,0)**2)+np.minimum(np.maximum(qx,np.maximum(qy,qz)),0)-F(r)
    return S(f,c-h,c+h)
def tien(bd,tam=(0,0,0),truc='x',bo=.006,lom=None,khia=None,trong=None):
    """Khối tiện quanh trục qua `tam`: bd=[(t, bán kính)] dọc trục. bo: bo mọi góc của biên dạng.
    khia=(t1,t2,số khía,sâu): khía dọc trên mặt trụ. trong=[(t,bán kính)]: lòng rỗng."""
    P=Polygon(list(bd)+[(t,-r) for t,r in bd[::-1]])
    if trong: P=P.difference(Polygon(list(trong)+[(t,-r) for t,r in trong[::-1]]))
    E=_canh(pg(P,bo,lom));k='xyz'.index(truc);i,j=[(1,2),(0,2),(0,1)][k];R=max(r for _,r in bd);t0,t1=min(t for t,_ in bd),max(t for t,_ in bd)
    def f(*X):
        X=[X[n]-F(tam[n]) for n in range(3)];rho=np.sqrt(X[i]**2+X[j]**2);t=X[k].ravel();n=max(8,int((float(rho.max())+.02)/.0015));g=np.linspace(0,float(rho.max())+.01,n)
        B=_sdf2(E,t,g);sh=np.broadcast_shapes(X[0].shape,X[1].shape,X[2].shape);u=rho/F(g[1]);a=np.minimum(u.astype(np.int32),n-2);w=u-a;ra=np.moveaxis(np.broadcast_to(a,[1 if q==k else sh[q] for q in range(3)]),k,0)[0];rw=np.moveaxis(np.broadcast_to(w,[1 if q==k else sh[q] for q in range(3)]),k,0)[0]
        d=np.moveaxis(B[:,ra]*(1-rw)+B[:,ra+1]*rw,0,k)
        if khia:
            a1,a2,so,sau=khia;th=np.arctan2(X[i],X[j]);s=.5+.5*np.cos(th*so);s=s**2.2;m=np.clip((X[k]-F(a1))/F(.006),0,1)*np.clip((F(a2)-X[k])/F(.006),0,1);gan=np.clip((rho-F(R*.6))/F(R*.1),0,1);d=d+F(sau)*s*m*gan
        return d.astype(F)
    lo=np.array(tam,float);hi=lo.copy();lo[k]+=t0;hi[k]+=t1
    for q in(i,j): lo[q]-=R;hi[q]+=R
    return S(f,lo,hi)
def noi_mat(tram,bo=.02,r=.01,muot=True):
    """Thân nối các mặt cắt: tram=[(x,[(y,z)...])], cùng số đỉnh, bo góc mặt cắt bo, bo hai đầu r. muot: nội suy cong giữa các trạm."""
    from scipy.interpolate import PchipInterpolator,interp1d
    xs=np.array([t[0] for t in tram]);A=np.array([t[1] for t in tram],float);g=(PchipInterpolator if muot and len(xs)>2 else interp1d)(xs,A,axis=0);x0,x1=xs[0],xs[-1]
    def f(x,y,z):
        X=x.ravel();o=np.empty((len(X),y.size,z.size),F)
        for n,v in enumerate(X): o[n]=_sdf2(_canh(pg(g(min(max(v,x0),x1)),bo)),y.ravel(),z.ravel())
        return _ep(o+F(r),np.maximum(F(x0)-x,x-F(x1))+F(r),r)
    return S(f,[x0,A[...,0].min(),A[...,1].min()],[x1,A[...,0].max(),A[...,1].max()])
def xoay2(P,goc,c=(0,0)):
    """Xoay một hình phẳng (độ) quanh điểm c."""
    from shapely.affinity import rotate
    return rotate(P if hasattr(P,'geom_type') else Polygon(P),goc,origin=c)
def tron(u,v,r,n=48): return Polygon([(u+r*math.cos(2*math.pi*i/n),v+r*math.sin(2*math.pi*i/n)) for i in range(n)])
def luc(u,v,r,goc=0): return Polygon([(u+r*math.cos(math.radians(60*i+goc)),v+r*math.sin(math.radians(60*i+goc))) for i in range(6)])
def chu_nhat(u1,u2,v1,v2): return _box(min(u1,u2),min(v1,v2),max(u1,u2),max(v1,v2))
# ---------------- ra lưới ----------------
def luoi(s,o=.004,tg=6000,ten=''):
    """Đẳng mặt -> lưới gọn (thu bằng Decimate của Blender). Trả về đỉnh, mặt, pháp tuyến, số mặt gốc.
    Pháp tuyến đỉnh lấy trung bình theo diện tích mặt: mặt phẳng to giữ phẳng tuyệt đối, dải bo giữa hai mặt chuyển sáng tối mềm."""
    import bpy
    from skimage.measure import marching_cubes
    lo,hi=s.lo-3*o,s.hi+3*o;X=[np.arange(lo[i],hi[i]+o,o,dtype=F) for i in range(3)]
    V=np.broadcast_to(s.f(X[0][:,None,None],X[1][None,:,None],X[2][None,None,:]),[len(q) for q in X]).astype(F);assert V.min()<0,'hình rỗng: '+ten
    P,T,_,_=marching_cubes(V,0.,spacing=(o,o,o),allow_degenerate=False);n0=len(T)
    me=bpy.data.meshes.new('t');me.from_pydata(P.tolist(),[],T.tolist());ob=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(ob)
    if n0>tg: m=ob.modifiers.new('d','DECIMATE');m.ratio=tg/n0;m.use_collapse_triangulate=True
    bpy.context.view_layer.update();e=ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles()
    P=np.empty(len(e.vertices)*3,F);e.vertices.foreach_get('co',P);P=P.reshape(-1,3);T=np.empty(len(e.loop_triangles)*3,np.int32);e.loop_triangles.foreach_get('vertices',T);T=T.reshape(-1,3);bpy.data.objects.remove(ob);bpy.data.meshes.remove(me)
    c=np.clip(((P[T].mean(1))/o).round().astype(int),1,np.array(V.shape)-2);g=np.stack([V[tuple((c+np.eye(3,dtype=int)[i]).T)]-V[tuple((c-np.eye(3,dtype=int)[i]).T)] for i in range(3)],1)
    a=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]])
    if (a*g).sum()<0: T=T[:,::-1];a=-a
    N=np.zeros_like(P);dt=np.linalg.norm(a,axis=1)[:,None]
    for i in range(3):
        u,v=P[T[:,(i+1)%3]]-P[T[:,i]],P[T[:,(i+2)%3]]-P[T[:,i]];gg=np.arccos(np.clip((u*v).sum(1)/(np.linalg.norm(u,axis=1)*np.linalg.norm(v,axis=1)+1e-12),-1,1))[:,None];np.add.at(N,T[:,i],a*gg)
    N/=np.linalg.norm(N,axis=1)[:,None]+1e-12
    return P+lo.astype(F),T,N,n0
# ---------------- khai một bản nét ----------------
D=[]                                     # các khối đã khai: (tên khối, mã chất, S, cỡ ô, số tam giác)
def M(ten,chat,s,o=.004,tg=3000):
    """Thêm một khối vào bản nét đang dựng. o: cỡ ô lưới lấy mẫu (chi tiết nhỏ nhất phải lớn hơn hai ô); tg: số tam giác giữ lại."""
    D.append((ten,chat,s,o,tg))
def ben(s,y0,x,z,r,y1,y2):
    """Khối tiện dựng quanh trục y tại gốc (chiều dương là đi ra ngoài), đặt lên hông phải súng ở mặt y = -y0. Hộp bao x±r, z±r, y từ y1 tới y2."""
    return S(lambda X,Y,Z:s.f(X,-(Y+F(y0)),Z),[x-r,y1,z-r],[x+r,y2,z+r])
def oc_luc(x,y,z,r,sau=.014,cao=.012,chat='T',ten='oc'):
    """Ốc đầu trụ có lỗ lục giác, nằm trên hông phải (y âm) hoặc trái."""
    q=1 if y>0 else -1;s=tien([(-.03,r),(cao,r)],(x,0,z),'y',bo=.004)
    s=S((lambda f:lambda X,Y,Z:f(X,(Y-F(y))*q,Z))(s.f),[x-r,y-.03 if q>0 else y-cao,z-r],[x+r,y+cao if q>0 else y+.03,z+r])
    M(ten,chat,cat(s,dun(luc(x,z,r*.55,15),y-q*sau+q*cao,y+q*.1,'y',.0015),.003),.0025,700)
def lay(f,*a):
    """Chạy hàm khai bản nét f, trả về danh sách khối của nó."""
    D.clear();f(*a);return list(D)

"""M134 dạng vác (tên làm việc; tên trong game đặt sau). Luồng "Dựng súng M134 Minigun", 25/12/2026.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/20-m134.png) bằng lưới và chồng bóng dáng.
x = 0 ở mặt sau nắp đuôi thân máy; z = 0 là trục quay của cụm nòng (trùng trục trục quay của thân máy); 1 = 100 mm.
Chất: S thép, P thép sáng, N nhựa, C đồng, D đen; R_do cò và nút (nâu gỉ trầm), R_den đèn báo.
Bộ phận gốc: than_may, truc_quay. Phụ kiện pk_<chỗ>_<loại>, dựng sẵn ở vị trí lắp:
  nong (cụm sáu nòng: vua, ngan, dai), dau (đầu nòng riêng: chum, lo, khe), tay (khung, doi, long), dan (hop, trong), day (dây đạn),
  pin (hop, balo), kinh (vong: kính vòng nhện, chỉ khẩu này có). Kính chấm đỏ và thước gập là đồ dùng chung, khai chỗ gắn ở GAN.
Không theo bốn chỗ gắn thường (giao việc 25/12): không có chỗ gắn đầu nòng dùng chung vì sáu nòng.
Bề dày ngang (trục Y) mọi bộ phận là số ước theo súng thật cùng loại.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ray ngắn trên thân máy không có trong ảnh mẫu; thêm để có chỗ gắn kính dùng chung.
- Bộ tay nắm "lồng" (tay_long) chỉ vẽ trong ảnh mẫu khi đã lắp lên một thân máy vẽ nhỏ hơn, nên không chồng bóng dáng được; dáng theo ảnh, cỡ theo thân máy thật.
- Kính vòng trong ảnh mẫu quay mặt sang hông; ở đây quay về phía người bắn như kính vòng thật, nên trùng ảnh thấp.
- Dây đạn, kính vòng, tay nắm là nét mảnh nên phần trăm trùng thấp (22 đến 59%) dù dáng gần đúng.
- Lắp đủ vượt trần tam giác TẠM: 5.500 đến 6.600 (thân máy 1.836, mỗi cụm nòng 1.360 đến 1.580, đầu nòng lỗ 1.256, dây đạn 800 đến 830)."""
from kit import *
import math,bmesh,bpy
from mathutils import Vector,Matrix

def banh_rang(x1,x2,r1,r2,rang,m,y=0,z=0):
    """Bánh răng thẳng quanh trục X: rang răng, r1 đỉnh răng, r2 chân răng."""
    n=rang*4;P=[]
    for i in range(n):
        a=2*math.pi*i/n;r=r1 if i%4 in(1,2) else r2;P.append((y+r*math.sin(a),z+r*math.cos(a)))
    bm=bmesh.new();A=[bm.verts.new((x1,a,b)) for a,b in P];B=[bm.verts.new((x2,a,b)) for a,b in P]
    bm.faces.new(A[::-1]);bm.faces.new(B)
    for i in range(n): j=(i+1)%n;bm.faces.new((A[i],A[j],B[j],B[i]))
    return kit_xong(bm,m)
def kit_xong(bm,m):
    import kit as K;return K._xong(bm,m)

# ---------------- thân máy và trục quay (BASE RECEIVER & ROTOR) ----------------
def than_may():
    bo('than_may')
    tien([(-.04,.3),(-.02,.37),(.12,.37),(.14,.3),(.16,.25),(.4,.25)],'S',12)                    # nắp đuôi và cổ
    tien([(.38,.55),(.42,.6),(1.74,.6),(1.76,.63),(1.86,.63),(1.88,.6),(2.9,.6),(2.95,.57)],'S',12)   # vỏ thân máy, đai giữa
    v=moi(tien,[(2.92,.82),(2.95,.88),(3.22,.88),(3.25,.84)],'S',16)                             # mặt bích trước
    dao=[moi(tru,(3.0,.49*math.sin(a),.49*math.cos(a)),(3.4,.49*math.sin(a),.49*math.cos(a)),.07,'S',8) for a in (2*math.pi*(i+.5)/8 for i in range(8))]
    khoet(v,*dao)
    tien([(3.2,.2),(3.33,.2),(3.35,.16)],'S',12)                                                    # đĩa giữa
    for a in(.9,2.4):                                                                               # tai bắt ốc ở vành
        c=Vector((0,math.sin(a),math.cos(a)));tru(Vector((3.0,0,0))+c*.84,Vector((3.2,0,0))+c*.84,.12,'S',8);tru(Vector((2.99,0,0))+c*.86,Vector((3.21,0,0))+c*.86,.05,'D',6)
    bo('truc_quay')
    tien([(3.3,.11),(4.0,.11),(4.0,.05),(4.02,.05)],'P',8)                                          # trục quay cụm nòng
    bo('than_may')
    tru((2.45,-.22,.8),(2.95,-.22,.8),.09,'S',8);hop(2.7,.7,.4,.18,.16,'S',-.22)                     # chốt trên
    tru((1.45,-.63,.05),(2.75,-.63,.05),.1,'S',8);hop(2.62,.05,.22,.28,.2,'S',-.6);oc(2.62,.05,.71,.04)  # thanh bên phải
    # mô tơ dưới
    Y,Z=-.33,-.86
    tien([(-.12,.24),(-.08,.34),(.55,.34),(.57,.31),(1.28,.31),(1.3,.42),(1.92,.42),(1.94,.3)],'S',12,Z,Y)
    banh_rang(1.94,2.16,.45,.39,20,'S',Y,Z)
    tien([(2.16,.12),(2.75,.1)],'P',8,Z,Y);hop(2.82,Z,.16,.3,.22,'S',Y)
    dai([(.5,Z-.2),(.5,Z+.4),(.5,-.35)],.06,.14,'S',y=-.45)                                          # đai kẹp mô tơ vào thân
    hop(1.5,.6,.9,.08,.2,'S')                                                                        # ray ngắn cho kính (ảnh mẫu không vẽ; cần cho chỗ gắn kính)
    for i in range(6): hop(1.13+i*.148,.665,.07,.05,.24,'S',0,0)

# ---------------- dựng chung ----------------
def ong_cong(P,r,m,n=6,kin=False):
    """Ống tròn n cạnh chạy theo đường gấp khúc 3D P (tay nắm vòng, dây điện, khung)."""
    P=[Vector(p) for p in P];k=len(P);bm=bmesh.new();R=[]
    for i,p in enumerate(P):
        a=P[i-1] if (i>0 or kin) else None;b=P[(i+1)%k] if (i<k-1 or kin) else None
        t=((b-p).normalized() if b is not None else Vector())+((p-a).normalized() if a is not None else Vector());t.normalize()
        u=t.cross(Vector((0,0,1)));u=u if u.length>.1 else t.cross(Vector((0,1,0)));u.normalize();v=t.cross(u)
        R.append([bm.verts.new(p+r*(math.cos(2*math.pi*j/n)*u+math.sin(2*math.pi*j/n)*v)) for j in range(n)])
    for i in range(k if kin else k-1):
        A,B=R[i],R[(i+1)%k]
        for j in range(n): bm.faces.new((A[j],A[(j+1)%n],B[(j+1)%n],B[j]))
    if not kin: bm.faces.new(R[0][::-1]);bm.faces.new(R[-1])
    import kit as K;return K._xong(bm,m)
def hop3(c,d,m,vat=.01):
    """Hộp thẳng tâm c, cỡ d=(dx,dy,dz)."""
    x,y,z=c;return hop(x,z,d[0],d[2],d[1],m,y,vat)

# ---------------- cụm sáu nòng (BARREL CLUSTERS): quay quanh trục, cắm vào trục quay ----------------
X0=3.42           # mặt sau vành sau của cụm nòng
NONG=dict(vua=(4.6,(2.15,),(3.45,3.85)),ngan=(3.6,(1.6,),(2.75,)),dai=(4.9,(2.25,),(3.4,3.8,4.15)))   # dài tới miệng, vành giữa, vành trước
RN,RV,RB=.26,.43,.075   # bán kính vòng nòng, bán kính vành, bán kính nòng
def cum_nong(loai):
    L,giua,truoc=NONG[loai];bo('pk_nong_'+loai);x=X0
    for i in range(6):
        a=2*math.pi*i/6;y,z=RN*math.sin(a),RN*math.cos(a)
        tien([(x-.12,RB*.9),(x+L*.45,RB*.9),(x+L*.46,RB*.8),(x+L-.12,RB*.8)],'S',8,z,y)
        ong(x+L-.14,x+L,RB*.95,RB*.5,'S',8,z,y);tien([(x+L-.1,RB*.52),(x+L-.06,RB*.52)],'D',8,z,y)
    vanh=lambda a,b,r=RV+.03:tien([(x+a,r-.03),(x+a+.03,r),(x+b-.03,r),(x+b,r-.03)],'S',14)
    vanh(0,.32);[vanh(g,g+.32,RV+.02) for g in giua];[vanh(t,t+.12,RV-.04) for t in truoc];vanh(L-.4,L-.22,RV-.04)
    tien([(x-.02,.13),(x+L-.3,.13)],'D',6)                     # lòng trục giữa
    return x+L
def dau_x(ds):
    for p in ds:
        if p.startswith('nong_'): return X0+NONG[p[5:]][0]
    return X0+NONG['vua'][0]

# ---------------- đầu nòng riêng của khẩu (MUZZLE): lắp lên sáu miệng nòng ----------------
def _vanh_dau(x,r=RV):
    tien([(x,r-.03),(x+.03,r),(x+.15,r),(x+.18,r-.03)],'S',14)
    for i in range(6):
        a=2*math.pi*i/6;tien([(x+.1,RB*.95),(x+.9,RB*.95)],'S',8,RN*math.cos(a),RN*math.sin(a))
def dau_chum(xf):
    bo('pk_dau_chum');x=xf-.05;_vanh_dau(x);tien([(x+.55,RV-.05),(x+.65,RV-.05)],'S',14)
    for i in range(6):
        a=2*math.pi*i/6;y,z=RN*math.sin(a),RN*math.cos(a);ong(x+.85,x+1.85,RB*1.15,RB*.6,'S',8,z,y)
        c=Vector((0,math.sin(a),math.cos(a)))*(RN+RB*1.1);hop3(Vector((x+1.5,0,0))+c,(.5,.03,.03),'D',0)
def dau_lo(xf):
    bo('pk_dau_lo');x=xf-.05;_vanh_dau(x)
    o=moi(tien,[(x+.85,.38),(x+.9,.48),(x+2.75,.48),(x+2.8,.42),(x+2.8,.2),(x+2.77,.2)],'S',12)
    dao=[]
    for j in range(4):
        for i in range(6):
            a=2*math.pi*(i+.5*(j%2))/6+math.pi/12;c=Vector((0,math.sin(a),math.cos(a)))
            dao.append(moi(tru,Vector((x+1.25+j*.4,0,0))+c*.3,Vector((x+1.25+j*.4,0,0))+c*.6,.075,'S',6))
    for i in range(6):
        a=2*math.pi*i/6;dao.append(moi(tru,(x+2.65,RN*math.sin(a),RN*math.cos(a)),(x+2.95,RN*math.sin(a),RN*math.cos(a)),.055,'S',6))
    khoet(o,*dao)
def dau_khe(xf):
    bo('pk_dau_khe');x=xf-1.0
    o=moi(tien,[(x,.5),(x+.05,.56),(x+1.0,.56),(x+1.02,.6),(x+1.12,.6),(x+1.14,.56),(x+2.9,.56),(x+2.9,.47),(x+1.2,.47),(x+1.2,.2),(x+1.0,.2)],'S',12)
    dao=[moi(hop3,Vector((x+2.15,0,0))+Vector((0,math.sin(a),math.cos(a)))*.52,(1.1,.13,.13),'S',0) for a in (2*math.pi*(i+.5)/6 for i in range(6))]
    khoet(o,*dao)

# ---------------- tay nắm (GRIPS & HANDLES) ----------------
TAY_KHUNG=Vector((.25,0,.72))       # gốc khung tay nắm trên lưng
KK=1.0
def tay_khung():
    bo('pk_tay_khung');O=TAY_KHUNG;k=KK;f=lambda P:[(O.x+a*k,O.z+b*k) for a,b in P]
    dai(f([(.08,.1),(.0,.8),(.25,1.12),(1.0,1.16),(2.0,1.1),(2.34,.8),(2.25,-.12),(2.0,-.16),(.3,-.06)]),.2,.26,'S',kin=True,vat=.012)
    tam(f([(.18,1.3),(1.6,1.3),(1.74,1.12),(1.55,1.0),(1.32,1.04),(1.2,.98),(1.02,1.04),(.9,.98),(.7,1.04),(.58,.98),(.38,1.04),(.18,1.1)]),.34,'N',0,.02)
    kh=moi(tam,f([(1.95,-.2),(2.42,-.14),(2.5,1.1),(2.0,1.1)]),.4,'S',0,.02);khoet(kh,moi(hop,O.x+2.3*k,O.z+.5*k,.3,.3,.8,'S',0,0),moi(hop,O.x+2.25*k,O.z+.05*k,.16,.56,.8,'S',0,0))
    tam(f([(1.0,1.0),(1.12,1.0),(1.12,.84),(1.05,.74),(.98,.8)]),.07,'R_do',0,.008)            # cò
    tam(f([(.7,1.3),(.92,1.3),(.9,1.37),(.74,1.37)]),.1,'R_do',0,.006)                         # nút an toàn
    px,pz=O.x+1.78*k,O.z+.72*k
    for q in(-1,1): tru((px,q*.2,pz),(px,q*.3,pz),.1,'S',8)
    w=.62;ong_cong([(px,-w,pz),(px+.75,-w,pz+1.4),(px+.82,0,pz+1.45),(px+.75,w,pz+1.4),(px,w,pz)],.1,'N',8)
    for q in(-1,1): tru((px,q*.3,pz),(px,q*w,pz),.07,'S',6)
TAY_DOI=Vector((-1.45,0,-.3))     # chân tay cầm gần (bên phải), đôi tay cầm lệch y = -0,72 và +0,72
def _tay_cam(x,y,z,m='N',k=1.3):
    f=lambda P:[(x+a,z+b*k) for a,b in P]
    tam(f([(.02,-.05),(.36,-.05),(.38,.3),(.33,.45),(.37,.62),(.42,.8),(.48,.93),(.42,1.0),(.06,.98),(.0,.86),(-.04,.4)]),.3,m,y,.025)
    tam(f([(.37,.55),(.48,.6),(.5,.78),(.44,.86),(.4,.8)]),.12,'R_do',y,.01)
def tay_doi():
    bo('pk_tay_doi');O=TAY_DOI
    for q in(-1,1): _tay_cam(O.x,q*.72,O.z)
    zb=O.z-.1;ong_cong([(O.x+.18,-.72,zb),(O.x+.45,-.72,zb),(O.x+.85,-.45,zb),(O.x+.95,0,zb),(O.x+.85,.45,zb),(O.x+.45,.72,zb),(O.x+.18,.72,zb)],.09,'S',8)
    hop3((O.x+1.1,0,O.z+.12),(.5,.42,.5),'S');hop3((O.x+1.38,0,O.z+.3),(.16,.5,.2),'S')
    for q in(-1,1):
        tam([(O.x+1.1+a,O.z+.45+b) for a,b in((-.06,0),(.06,0),(.16,.28),(.12,.32),(0,.12),(-.12,.32),(-.16,.28))],.08,'S',q*.26,.01)   # tai vặn
def tay_long():
    bo('pk_tay_long')
    for x in(.45,2.55): ong(x,x+.18,.7,.6,'S',12)                                            # hai vòng kẹp thân
    for q in(-1,1):
        hop3((1.6,q*.3,.98),(2.5,.12,.14),'S');hop3((.54,q*.3,.84),(.14,.12,.32),'S');hop3((2.64,q*.3,.84),(.14,.12,.32),'S')
    ong_cong([(.6,-.3,.98),(1.6,-.3,1.35),(2.6,-.3,.98)],.05,'S',6);ong_cong([(.6,.3,.98),(1.6,.3,1.35),(2.6,.3,.98)],.05,'S',6)
    ong_cong([(2.62,-.34,1.05),(2.8,-.34,1.9),(2.82,0,1.95),(2.8,.34,1.9),(2.62,.34,1.05)],.075,'N',8)
    hop3((-.3,0,-.02),(1.6,.18,.16),'S');hop3((.5,0,-.02),(.2,.3,.3),'S')                         # thanh đuôi
    _tay_cam(-.95,0,.04)
    ong_cong([(-.7,-.12,.05),(-.5,-.35,-.6),(.0,-.38,-.86),(.1,-.33,-.86)],.03,'N',6)              # dây điện cò xuống mô tơ

# ---------------- kính vòng (riêng của khẩu) ----------------
def kinh_vong():
    bo('pk_kinh_vong');x,z=GAN['kinh'][0],GAN['kinh'][2]
    hop3((x,0,z+.07),(.9,.36,.14),'S');hop3((x,0,z+.2),(.5,.2,.14),'S');[hop3((x+q,-.2,z+.07),(.1,.06,.18),'S') for q in(-.3,.3)];zc=z+1.08
    for r in(.8,.53,.27): ong_cong([(x,r*math.sin(2*math.pi*i/12),zc+r*math.cos(2*math.pi*i/12)) for i in range(12)],.022,'S',5,kin=True)
    for i in range(8):
        a=2*math.pi*i/8;tru((x,.27*math.sin(a),zc+.27*math.cos(a)),(x,.8*math.sin(a),zc+.8*math.cos(a)),.018,'S',4)
    tru((x,0,z+.26),(x,0,zc-.8),.04,'S',6)

# ---------------- tiếp đạn (AMMO & FEEDING) ----------------
HOP=Vector((1.45,0,-2.4))
def hop_dan(c=HOP):
    bo('pk_dan_hop');L,W,H=2.4,.8,1.92
    o=moi(hop3,c,(L,W,H-.25),'S',.02);hop3((c.x,c.y,c.z+H/2-.12),(L+.06,W+.06,.24),'S',.02)         # thân hộp, nắp
    for q in(-1,1):
        ong_cong([(c.x-L*.42,c.y-W/2-.005,c.z+(H/2-.5)*1),(c.x+L*.42,c.y-W/2-.005,c.z-(H/2-.4))],.03,'S',4)
        ong_cong([(c.x-L*.42,c.y-W/2-.005,c.z-(H/2-.4)),(c.x+L*.42,c.y-W/2-.005,c.z+(H/2-.5))],.03,'S',4)
    ong_cong([(c.x-.6,c.y,c.z+H/2),(c.x-.55,c.y,c.z+H/2+.06),(c.x+.55,c.y,c.z+H/2+.06),(c.x+.6,c.y,c.z+H/2)],.03,'N',4)   # quai
    hop3((c.x+L/2+.04,c.y,c.z+.15),(.08,.42,1.1),'S');hop3((c.x+L/2+.06,c.y,c.z+H/2-.15),(.08,.3,.3),'S')                       # khóa nắp
    hop3((c.x,c.y,-1.33),(1.5,.5,.06),'S');hop3((c.x-.6,c.y,-1.25),(.12,.4,.2),'S');hop3((c.x+.6,c.y,-1.25),(.12,.4,.2),'S')   # giá treo dưới mô tơ
TRONG=Vector((1.45,0,-2.55))
def trong_dan(c=TRONG):
    bo('pk_dan_trong');R,T=1.14,1.1
    tien([(c.x-T/2,R-.06),(c.x-T/2+.05,R),(c.x+T/2-.05,R),(c.x+T/2,R-.06),(c.x+T/2,.25),(c.x+T/2+.08,.22),(c.x+T/2+.08,0)],'S',14,c.z,c.y)
    for d in(-.25,.25): tien([(c.x+d-.03,R+.03),(c.x+d+.03,R+.03)],'S',14,c.z,c.y)
    hop3((c.x,c.y,c.z+R+.06),(1.0,.55,.2),'S');hop3((c.x,c.y,-1.33),(1.0,.5,.06),'S')
def _day(P,buoc=.122):
    """Dây đạn: vỏ đạn nằm ngang theo y, móc nối thép, xếp đều theo đường P (x,z) ở y = 0."""
    P=[Vector(p) for p in P];d=[0]
    for a,b in zip(P,P[1:]): d.append(d[-1]+(b-a).length)
    k=int(d[-1]/buoc)
    for i in range(k+1):
        t=i*buoc;j=max(n for n in range(len(d)) if d[n]<=t) if t<d[-1] else len(d)-2;j=min(j,len(P)-2);u=(t-d[j])/max(d[j+1]-d[j],1e-6);p=P[j]+(P[j+1]-P[j])*u
        o=moi(tien,[(0,.058),(.62,.058),(.8,.024)],'C',6);_quay_y(o,p)
        h=moi(hop,0,0,.1,.13,.2,'S',0,0);_dat(h,p,.1)
def _quay_y(o,p):
    """Đặt vỏ đạn (dựng dọc trục x) nằm theo trục y, tâm tại p, đầu đạn về -y."""
    for v in o.data.vertices: x,y,z=v.co;v.co=(p.x+y,-(x-.4),p.y+z)
def _dat(o,p,yy):
    for v in o.data.vertices: x,y,z=v.co;v.co=(p.x+x,y+yy,p.y+z)
DAY_ANH=None    # đường dây đạn theo ảnh mẫu (x,z), tính khi bày theo ảnh mẫu
def day_dan(theo_anh=False):
    bo('pk_day_dan')
    P=DAY_ANH if theo_anh else [(2.45,-1.42),(2.75,-1.15),(2.85,-.75),(2.6,-.45),(2.15,-.32),(1.75,-.3)]
    _day(P)
    for p in(P[0],P[-1]): hop3((p[0],-.02,p[1]),(.16,.62,.12),'S')
    if not theo_anh:
        for v in [v for o in bo_nay() for v in o.data.vertices]: v.co.y-=.62

# ---------------- nguồn điện (POWER & BATTERIES) ----------------
PIN=Vector((1.0,1.15,-.15))
def pin_hop(c=PIN,cap=True):
    bo('pk_pin_hop');L,W,H=1.9,1.0,1.3
    o=moi(than,[(c.x-L/2+a,mc(c.z+H/2-b,c.z-H/2+b,W/2-b,.75,.75,.18,.18,c.y)) for a,b in((0,.06),(.06,0),(L-.06,0),(L,.06))],'N')
    for d in(-.55,.5):
        than([(c.x+d+a,mc(c.z+H/2+.03,c.z-H/2-.03,W/2+.03,.75,.75,.18,.18,c.y)) for a in(-.08,.08)],'N')
    for dy,dz in((-.25,.3),(.25,-.3),(-.25,-.3)): tru((c.x+L/2,c.y+dy,c.z+dz),(c.x+L/2+.06,c.y+dy,c.z+dz),.08,'S',8)
    tru((c.x+L/2,c.y+.3,c.z+.35),(c.x+L/2+.03,c.y+.3,c.z+.35),.04,'R_den',6)
    if cap: ong_cong([(c.x+L/2+.06,c.y-.25,c.z+.3),(c.x+L/2+.3,c.y-.4,c.z+.2),(c.x+1.4,-.4,-.75),(.05,-.33,-.86)],.04,'N',6)   # cáp vào mô tơ
    else: ong_cong([(c.x+L/2+.06,c.y-.25,c.z+.3),(c.x+L/2+.35,c.y-.25,c.z+.35),(c.x+L/2+.4,c.y-.25,c.z+.75),(c.x+L/2-.1,c.y-.25,c.z+.85),(c.x+L/2-.35,c.y-.25,c.z+.66)],.04,'N',6)
BALO=Vector((-3.7,.6,-1.5))     # ba lô đeo lưng: chụp lắp thì đặt đứng sau lưng súng, cách ra cho dễ nhìn
def pin_balo(c=BALO):
    bo('pk_pin_balo')
    for dx,dy,h in((-.5,0,2.4),(.5,-.35,2.2)):
        x,y,z=c.x+dx,c.y+dy,c.z-(2.4-h)/2;W,D=.9,.75
        than([(x-W/2+a,mc(z+h/2-b,z-h/2,D/2-b*.5,.8,.8,.1,.06,y)) for a,b in((0,.06),(.05,0),(W-.05,0),(W,.06))],'N')
        than([(x-W/2-.03+a,mc(z-h/2+.45,z-h/2-.02,D/2+.03,.8,.8,.1,.1,y)) for a in(0,W+.06)],'N')       # đế cao su
        for q in(-.2,.2): tru((x+q,y,z+h/2),(x+q,y,z+h/2+.1),.09,'S',8)                          # cọc nối
        tru((x-W/2-.0,y-.1,z+h/2-.4),(x-W/2-.03,y-.1,z+h/2-.4),.04,'R_den',6)
    hop3((c.x,c.y+.5,c.z),(2.0,.12,1.8),'S')                                                     # khung lưng
    for q in(-.6,.6): ong_cong([(c.x+q,c.y+.56,c.z+1.1),(c.x+q,c.y+.9,c.z+1.22),(c.x+q,c.y+1.25,c.z+.85),(c.x+q,c.y+1.3,c.z-.4),(c.x+q,c.y+.62,c.z-1.0)],.06,'N',4)   # quai đeo
    ong_cong([(c.x-.75,c.y-.1,c.z+1.3),(c.x-.75,c.y-.1,c.z+1.6),(c.x-.4,c.y-.1,c.z+1.6),(c.x-.4,c.y-.1,c.z+1.25)],.04,'N',6)

# ---------------- khai báo ----------------
THEO_ANH=[False]
VAT_LIEU_RIENG={'R_do':dict(ten='Muted Rust Trigger',kieu='nhua',mau='6A3322'),'R_den':dict(ten='Dim Red Lamp',kieu='nhua',mau='7A2018')}
GAN={'kinh':(1.5,0,.69)}          # giữa mặt trên ray ngắn; không có chỗ gắn đầu nòng dùng chung (sáu nòng)
PK=dict(nong=dict(vua=lambda xf:cum_nong('vua'),ngan=lambda xf:cum_nong('ngan'),dai=lambda xf:cum_nong('dai')),
        dau=dict(chum=dau_chum,lo=dau_lo,khe=dau_khe),tay=dict(khung=lambda xf:tay_khung(),doi=lambda xf:tay_doi(),long=lambda xf:tay_long()),
        dan=dict(hop=lambda xf:hop_dan(),trong=lambda xf:trong_dan()),pin=dict(hop=lambda xf:pin_hop(cap=not THEO_ANH[0]),balo=lambda xf:pin_balo()),kinh=dict(vong=lambda xf:kinh_vong()))
TEN_KHAU='M134 dạng vác (tên làm việc)'
DAI=8.0
CAU_HINH={'mac_dinh':['nong_vua','tay_khung','dan_hop','day_dan','pin_hop'],
          'vac_balo':['nong_dai','dau_khe','tay_doi','pin_balo','day_dan'],
          'trong_dan':['nong_ngan','dau_lo','tay_long','dan_trong','pin_hop','kinh_vong'],
          'chum_lua':['nong_vua','dau_chum','tay_doi','dan_hop','day_dan','pin_hop']}
def dung(ds):
    than_may();xf=dau_x(ds);theo_anh=set(ds)==set(BAY);THEO_ANH[0]=theo_anh
    for p in ds:
        if p=='day_dan': day_dan(theo_anh)
        else: n,l=p.split('_',1);PK[n][l](xf)
THAO=dict(truc_quay=(.9,0,0),nong=(2.4,0,0),dau=(4.2,0,0),tay=(0,0,1.6),dan=(0,0,-1.6),day=(0,-1.2,-.6),pin=(0,1.4,0),kinh=(0,0,2.6))
MO=dict(truc_quay=dict(lui=0,xoay=30),nong=dict(lui=0,xoay=30))     # cụm sáu nòng quay quanh trục
# Máy ảnh của ảnh mẫu (1344 x 756), góc xoay thừa -0,19 độ. Mốc a: đầu trục quay; b: tâm nắp đuôi thân máy.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(2,0,0),a=(4.0,0,0),b=(0,0,0),pa=(695.5,390.5),pb=(511.0,349.0),luoi=(-.4,4.4,-1.6,1.4),
             den=((3.0,0,0),14.0),vung_than=(480,312,708,450))
# ---------------- bày phụ kiện theo ảnh mẫu (kiểu chụp "so") ----------------
def _dien_day():
    """Đường dây đạn trong ảnh mẫu: điểm ảnh dọc đường giữa dây, đưa về mặt phẳng y = 0."""
    import sys,os;sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','do'));import may_anh
    M=may_anh.cua(sys.modules[__name__]);px=[(276.7,515),(256.7,526.7),(240,546.7),(230,573),(223,597),(206.7,613),(180,620),(150,615)]
    return [tuple(M.nguoc(p,0)[[0,2]]) for p in px],px[0]
NEO={'nong_vua':((X0,0,0),(871.7,258)),'nong_ngan':((X0,0,0),(826.7,336.7)),'nong_dai':((X0,0,0),(778.3,416.7)),
     'dau_chum':((X0+NONG['vua'][0]-.05,0,0),(1169,329)),'dau_lo':((X0+NONG['vua'][0]-.05,0,0),(1120,406)),'dau_khe':((X0+NONG['vua'][0]-1.0,0,0),(1075,488)),
     'tay_khung':((TAY_KHUNG.x,0,TAY_KHUNG.z),(250,217)),'tay_doi':((TAY_DOI.x,-.72,TAY_DOI.z),(195,330)),'kinh_vong':((1.5,0,1.77),(754,155)),
     'dan_hop':(tuple(HOP),(370,597)),'dan_trong':(tuple(TRONG),(524,646)),'pin_hop':(tuple(PIN),(800,606)),'pin_balo':(tuple(BALO),(972,622))}
try:
    DAY_ANH,_p0=_dien_day();NEO['day_dan']=((DAY_ANH[0][0],-.02,DAY_ANH[0][1]),_p0)
except Exception as e: print('[m134] chưa tính được đường dây đạn:',e)
BAY=NEO

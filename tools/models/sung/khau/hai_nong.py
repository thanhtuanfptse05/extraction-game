"""Khẩu 8: súng săn hai nòng ngang, bẻ gập quanh chốt bản lề. Nòng dài 482 mm kể từ mặt vách chắn, cả khẩu với báng gỗ dài khoảng 910 mm.
Lượt 3 (26/12/2026): dựng lại hình kiểu mặt vát theo chuẩn khớp. Mỗi bộ phận viết một lần với bộ dựng B: B=Nhe() ra bản vào game, B=Net() ra bản nét
cùng số đo để in chi tiết (in_chi_tiet.py); cách làm lấy từ kar98k.py. Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này
(thiet-ke-2/sung/20-khau/anh-mau/08-hai-nong.png). Góc máy lệch 32,7 độ, chúc 22,7 độ, chiếu song song, tìm từ chiều dài nòng và hướng bề ngang của hai miệng nòng.
Đơn vị 1 = 100 mm. z = 0 là trục hai nòng, y = 0 giữa hai nòng, mặt vách chắn (đuôi nòng) ở x = 0,28.

Chuẩn khớp của khẩu này:
- Nòng là một món thay được (Mount_Barrel): nòng dài mặc định và nòng ngắn. Điểm gắn đầu nòng và điểm gắn ốp dời theo nòng đang lắp (DIEM_THEO).
- Báng trượt vào hai đuôi thép của khung từ phía sau; đuôi trên nằm chìm trong rãnh trên cổ báng.
- Ốp tay ôm dưới hai nòng, móc vào mấu dưới nòng. Nòng ngắn ngắn hơn ốp nên không lắp ốp.
- Súng không có ray: đế ray chuẩn là bộ phận riêng 'de_ray', chỉ có khi lắp kính dùng chung. Thanh ngắm của ảnh mẫu là một món riêng của chỗ gắn kính.
- Hai viên đạn nằm sẵn trong đuôi nòng (bộ phận 'dan_phai', 'dan_trai'), thấy khi bẻ nòng. Tấm rút vỏ 'rut_vo' là bộ phận riêng: trượt ra sau đẩy hai viên khi nòng mở.
- Hai cò 'co_truoc' (bắn nòng phải), 'co_sau' (bắn nòng trái) là hai bộ phận riêng để hoạt ảnh xoay từng cò.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu không có búa ngoài: đây là súng búa trong, cần mở nằm trên khung. Giao việc ghi "hai búa": không dựng, theo ảnh.
- Ốp tay trong ảnh chỉ rộng khoảng 43 mm, hẹp hơn hai nòng (59 mm): ở đây nới ra 70 mm để ôm được hai nòng.
- Thanh ngắm thấp hơn ảnh mẫu và hai kẹp nới ra ôm lưng hai nòng.
- Hãm giật trong ảnh to hơn khoảng cách hai nòng một chút: làm nhỏ lại để hai chiếc không xuyên nhau.
- Nòng ngắn chỉ dài 200 mm theo ảnh mẫu."""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='Súng săn hai nòng bẻ gập'
DAI=9.2
LOP='truong'
VAT_LIEU_RIENG={'R_go':dict(ten='Warm Walnut',kieu='go',mau='744A32',mau2='865A3E'),'R_go2':dict(ten='Walnut Dark',kieu='go',mau='5E3A27',mau2='6C452F'),'R_go3':dict(ten='Walnut Light',kieu='go',mau='80553A',mau2='8C6044'),
                'R_ca':dict(ten='Checkered Walnut',kieu='go',mau='7A4C32',mau2='86563A'),'R_ca2':dict(ten='Checkering Groove',kieu='go',mau='452A1B',mau2='523322'),'R_can':dict(ten='Checkered Polymer',kieu='nhua',mau='242626'),
                'R_thep':dict(ten='Warm Satin Gunmetal',kieu='thep',mau='6B6B69'),'R_den':dict(ten='Blackened Steel',kieu='thep',mau='4C4E50'),
                'R_nhua':dict(ten='Charcoal Polymer',kieu='nhua',mau='393B3B'),'R_de':dict(ten='Brown Rubber Pad',kieu='nhua',mau='574840'),'R_vo':dict(ten='Shell Hull',kieu='nhua',mau='7A2A22')}
T,TD='R_thep','R_den'
XD=.28                     # mặt vách chắn = đuôi nòng
XN,XN_NGAN=5.1,2.26        # đầu nòng dài, đầu nòng ngắn
RD,RN,LONG=.148,.138,.108  # bán kính đoạn buồng đạn, đoạn thân nòng, lòng nòng
YD,YN=.16,.155             # tâm nòng lệch ngang ở đuôi, ở thân
HINGE=(.963,-.314)         # chốt bản lề (x, z), trục Y
XB,DB=-.42,.08             # mặt trước chụp báng; báng áp sát khung thêm DB so với số đọc trên ảnh
XO=1.16                    # mép sau ốp tay
ZR=.25                     # mặt trên của đế ray
KHOP=dict(bang=dict(sau=.02,rong=(.43,.21)),dau=dict(sau=.29,rong=(.16,.32)),
          op=dict(sau=.4,rong=(2.6,.37)),nong=dict(sau=.02,rong=(.45,.32)),kinh=dict(sau=.22))     # kinh sâu: hai chân thanh ngắm ôm xuống lưng nòng
CHO_THEM=dict(nong='Mount_Barrel',op='Mount_Forend')
DIEM={'Mount_Optic':(1.35,0,ZR),'Mount_Muzzle':(XN,0,0),'Mount_Stock':(XB,0,-.265),
      'Mount_Barrel':((XD,0,0),(1,0,0)),'Mount_Forend':((XO+.9,0,-.13),(0,0,-1)),
      'Grip':(-1.6,0,-.75),'SupportHand':(2.2,0,-.45),'MuzzlePoint':(XN,0,0),'EjectPoint':(XD,0,.16),'AimPoint':(-.5,0,.24)}
_OP=((XO+.9,0,-.13),(0,0,-1))
DIEM_THEO={'nong':{l:{'Mount_Muzzle':(x,0,0),'MuzzlePoint':(x,0,0),'Mount_Forend':_OP} for l,x in(('dai',XN),('ngan',XN_NGAN))}}
LAP_DUOC=dict(kinh=['thanh_ngam','phan_xa','cham_do_nho','cham_do_hop','cham_do_ong','holo'],dau=['ong_siet','ham_giat'],bang=['go','nhua','ngan'],op=['go','nhua'],nong=['dai','ngan'])
MAC_DINH=dict(bang='go',nong='dai')

# ---------------- một bộ số đo, hai bản dựng ----------------
class Nhe:
    """Bản nhẹ vào game: ít cạnh, ghép bằng boolean thật (khoi_nhe.py)."""
    net=False
    def __init__(s,goc=(0,0,0)): s.goc=Vector(goc)
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return H.tien(bd,tam,truc,n,pha=pha)
    def loft(s,T,bo=0): return H.loft(T)
    def ong(s,P,R,n=8): return _ong_cong(P,R,n)
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def ra(s,ten,ch,o,co=.004,tg=0,gan=.0025):
        n,h=H.don(o,gan);assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(-s.goc));them(o,ch)
class Net:
    """Bản nét để in chi tiết: cùng số đo, mép bo, mặt trụ tròn (khoi_net.py)."""
    net=True
    dang=(0,0,0)
    def __init__(s,goc=(0,0,0)): s.goc=Net.dang=goc
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return X.dun(P,a,b,truc,max(vat,.006),bo)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,y1,y2,z1,z2,max(vat,.006))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return X.tien(bd,tam,truc,.005)
    def loft(s,T,bo=.02): return X.noi_mat(T,bo,.008,False)
    def ong(s,P,R,n=8): return _ong_net(P,R)
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def ra(s,ten,ch,o,co=.004,tg=8000,gan=0): X.M(ten,ch,o.doi(*[-q for q in s.goc]),co,tg)
def _ong_cong(P,R,n=8):
    """Ống n cạnh đi theo các điểm P, bán kính R ở từng điểm."""
    P=[Vector(p) for p in P];V=[];m=len(P);u=None
    for i,p in enumerate(P):
        d=((P[i]-P[i-1]).normalized() if i else Vector())+((P[i+1]-P[i]).normalized() if i<m-1 else Vector());d.normalize()
        u=Vector((1,0,0)) if u is None else u;u=(u-d*u.dot(d)).normalized();w=d.cross(u)
        V+=[p+R[i]*(math.cos(2*math.pi*(k+.5)/n)*u+math.sin(2*math.pi*(k+.5)/n)*w) for k in range(n)]
    return H._ob(V,[(a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i) for a in range(m-1) for i in range(n)]+[tuple(range(n)),tuple((m-1)*n+i for i in range(n))])
def _ong_net(P,R):
    import numpy as np
    P=[np.array(p,X.F) for p in P]
    def f(x,y,z):
        d=None
        for a,b,r1,r2 in zip(P,P[1:],R,R[1:]):
            e=b-a;t=np.clip(((x-a[0])*e[0]+(y-a[1])*e[1]+(z-a[2])*e[2])/float(e@e),0,1)
            q=np.sqrt((x-a[0]-t*e[0])**2+(y-a[1]-t*e[1])**2+(z-a[2]-t*e[2])**2)-(X.F(r1)+t*X.F(r2-r1));d=q if d is None else X._smin(d,q,.01)
        return d
    A=np.array(P);r=max(R);return X.S(f,A.min(0)-r,A.max(0)+r)
def _khe(k,vung):
    """Khe mảnh dưới 1,5 mm trên mặt khối k: chỉ in thành nét tối (khoét thật thì ra nét trắng)."""
    X.M('khe','D',PN.vet(k,vung).doi(*[-q for q in Net.dang]),.0022,3000)
def _oc_xe(B,x,z,y,r=.04):
    """Vít đầu xẻ rãnh trên hông phải (y âm), chỉ có ở bản nét."""
    q=1 if y>0 else -1
    X.M('vit','T',X.cat(X.tien([(-.03,r),(.012,r)],(x,y,z),'y',.004) if q>0 else X.tien([(-.012,r),(.03,r)],(x,y,z),'y',.004),X.hop(x-r*1.2,x+r*1.2,y-.02 if q<0 else y+.002,y-.002 if q<0 else y+.02,z-.006,z+.006,.001),.002).doi(*[-q for q in Net.dang]),.0025,900)

def _dom(hat,tl,nguong):
    """Trường nhiễu mảng: âm là trong mảng. tl: độ dày mảng theo ba trục (số lớn = mảng ngắn)."""
    import numpy as np
    g=np.random.default_rng(hat);W=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
    def f(x,y,z):
        v=0
        for w,p in W: v=v+np.sin(X.F(w[0])*x+X.F(w[1])*y+X.F(w[2])*z+X.F(p))
        return X.F(nguong)-v
    return f
def _van(hat,tl,day,be):
    """Vân gỗ thật: đường đồng mức của một trường nhiễu kéo dài theo thân, nên có vân chạy dọc và vân khép vòng. day: số đường mỗi đơn vị nhiễu; be: phần bề rộng của đường."""
    import numpy as np
    g=_dom(hat,tl,0)
    return lambda x,y,z:(np.abs((g(x,y,z)*X.F(day))%X.F(1)-X.F(.5))-X.F(be/2))*X.F(2.4/day)
def _lop_mau(B,ten,k,LOP_):
    """Bản nét nhiều màu: mỗi màu là một lớp vỏ của báng, ngoài mảng của nó thì chìm dần dưới lớp trước, nên ranh giới màu sắc nét mà không có bậc."""
    import numpy as np
    n=len(LOP_)
    for i,(d,ch) in enumerate(LOP_):
        t=X.F(.004*(n-1-i));f=(_van if len(d)==4 else _dom)(*d) if d else None
        q=X.S((lambda x,y,z,t=t,f=f:k.f(x,y,z)+t+np.clip(X.F(.02)*f(x,y,z),0,X.F(.012))) if f else (lambda x,y,z,t=t:k.f(x,y,z)+t),k.lo,k.hi)
        B.ra(ten+str(i),ch,q,.0075,90000)

def doi(s): return s+[(-y,z) for y,z in s[::-1]]          # nửa mặt cắt (y > 0, từ trên xuống) thành mặt cắt kín đối xứng
def muot(P,lan=1,kin=True):
    """Cắt góc đường gấp khúc cho cong đều hơn."""
    for _ in range(lan):
        R=[] if kin else [P[0]]
        for a,b in zip(P,P[1:]+(P[:1] if kin else [])): R+=[(a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25),(a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75)]
        P=R if kin else R+[P[-1]]
    return P
def nep(P,day):
    """Đa giác của một nẹp dày `day` chạy theo đường P."""
    P=[Vector(p) for p in P];a,b=[],[]
    for i,p in enumerate(P):
        d1=(p-P[i-1]).normalized() if i else (P[1]-p).normalized();d2=(P[i+1]-p).normalized() if i<len(P)-1 else d1
        n1,n2=Vector((-d1.y,d1.x)),Vector((-d2.y,d2.x));m=(n1+n2).normalized();k=day/2/max(m.dot(n1),.4);a.append(tuple(p+m*k));b.append(tuple(p-m*k))
    return a+b[::-1]
def vong8(r,y,sy,vat=5):
    """Tám cạnh có góc vát nhỏ, lật gương theo bên nòng: mặt phẳng rộng, cạnh bắt sáng như ảnh mẫu."""
    return [(sy*(y+r*math.sin(a)),r*math.cos(a)) for a in (math.radians(10+45*i+s*vat) for i in range(8) for s in(-1,1))]
def nham(B,k,A,C,lom,ma,buoc=.085,net=.021):
    """Mảng ca rô trên hai hông của khối k: rãnh chéo tối, mỗi ô trám có nửa trên bắt sáng nên đọc ra hạt nổi; viền quanh. Vùng nằm giữa mép A và mép C, khía chữ V ở hai đầu."""
    import numpy as np
    P=list(A)+([lom[1]] if lom[1] else [])+list(C[::-1])+([lom[0]] if lom[0] else []);E=X._canh(X.pg(P,.004));x=[p[0] for p in P];z=[p[1] for p in P]
    def lop(day,trong):
        def f(x,y,z):
            d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];s=k.f(x,y,z);g=[np.abs(((x+q*X.F(1.6)*z+X.F(trong*.17*buoc*(q>0)))/X.F(buoc))%X.F(1)-X.F(.5))*X.F(buoc*.53) for q in(-1,1)]
            luoi_=np.minimum(g[0],g[1])-X.F(net/2)
            q=np.minimum(np.maximum(d,luoi_),np.abs(d)-X.F(.008)) if trong==0 else d
            return np.maximum(np.maximum(s-X.F(day),-s-X.F(.008)),np.maximum(q,X.F(.03)-np.abs(y)))
        return X.S(f,[min(x)-.02,k.lo[1]-.002,min(z)-.02],[max(x)+.02,k.hi[1]+.002,max(z)+.02])
    B.ra('ca_nen',ma[0],lop(.005,1),.005,60000);B.ra('ca_ro',ma[1],lop(.0075,0),.004,140000)

# ---------------- khung ----------------
def khung(B):
    s1=doi([(.115,.188),(.205,.166),(.302,.095),(.326,-.03),(.262,-.14),(.13,-.17)])
    k=B.loft([(-.09,doi([(.06,.05),(.09,.045),(.12,.02),(.13,-.06),(.12,-.12),(.08,-.15)])),(-.03,doi([(.075,.1),(.12,.09),(.17,.055),(.19,-.03),(.18,-.13),(.1,-.16)])),
              (.02,doi([(.09,.138),(.147,.12),(.215,.072),(.243,-.025),(.22,-.13),(.11,-.163)])),(.075,doi([(.104,.17),(.18,.15),(.265,.088),(.295,-.02),(.255,-.133),(.122,-.166)])),
              (.15,s1),(XD-.014,s1),(XD-.004,[(y*.985,z*.985) for y,z in s1])],.012)                       # vai ôm đuôi hai nòng
    m=B.dun([(-.03,-.1),(.3,-.155),(.985,-.155),(1.03,-.17),(1.07,-.197),(1.102,-.24),(1.12,-.29),(1.122,-.345),(1.108,-.39),(1.08,-.42),(1.04,-.435),(.75,-.445),(.1,-.483),(-.03,-.492)],-.27,.27,vat=.012)
    m=B.tru(m,B.hop(.29,1.02,-.075,.075,-.40,-.0))                                                        # rãnh nhận hai mấu nòng
    k=B.gop(k,m)
    ma=[(-.036,.062),(.075,.1),(.085,.02),(.1,-.02),(.125,-.065),(.16,-.108),(.2,-.142),(.25,-.172),(.31,-.195),(.38,-.208),(.5,-.206),(.664,-.187),(.7,-.205),(.727,-.245),(.744,-.295),(.746,-.335),(.732,-.375),(.71,-.408),(.68,-.43),(.158,-.47),(-.04,-.484)]
    t2=[(.6,-.17),(.985,-.165),(1.03,-.182),(1.065,-.21),(1.09,-.25),(1.103,-.3),(1.1,-.35),(1.082,-.39),(1.05,-.415),(1.01,-.42),(.6,-.438)]
    kh=[(-.53,-.24),(-.522,-.218),(-.5,-.19),(-.455,-.163),(-.373,-.135),(-.213,-.048),(-.12,-.02),(.0,-.004),(.0,-.39),(-.261,-.354),(-.44,-.3),(-.495,-.28),(-.522,-.262)]
    for q in(-1,1):
        k=B.gop(k,B.dun(t2,q*.25,q*.288,vat=.007),B.dun(kh,q*.17,q*.24,vat=.009),B.dun(ma,q*.24,q*.304,vat=.01))
    k=B.gop(k,B.dun([(-.02,-.05),(-.2,-.07),(-.36,-.12),(XB,-.2),(XB,-.33),(-.3,-.42),(-.2,-.5),(-.02,-.52)],-.2,.2,vat=.01))                                                              # lõi giữa hai tấm khóa
    B.ra('khung',T,k,.004,40000)
    for q in(-1,1):
        y=q*.286;h=B.tien([(0,.052),(q*.02,.052),(q*.03,.038)] if B.net else [(min(0,0),.052),(q*.02,.052),(q*.03,.038)],(HINGE[0],y,HINGE[1]),'y',12)
        B.ra('chot_ban_le',T,h,.003,2500)
        B.ra('chot_khoa',T,B.tien([(0,.03),(q*.012,.03),(q*.019,.02)],(-.355,q*.236,-.222),'y',10),.0025,1500);B.ra('chot_ma',T,B.tien([(0,.029),(q*.012,.029),(q*.019,.02)],(.062,q*.3,-.365),'y',10),.0025,1500)
    if B.net:
        for q in(-1,1): X.M('kim_hoa','D',X.tien([(-.01,.02),(.0015,.02)],(XD-.004,q*YD,0),bo=0),.002,300)                                           # hai lỗ kim hỏa trên vách chắn
def duoi(B):
    """Hai đuôi thép luồn vào báng, cột nối, nút an toàn, vòng cò."""
    tr=[(-0.02, 0.055), (-0.19, -0.047), (-0.4, -0.07), (-0.607, -0.105), (-0.81, -0.17), (-1.009, -0.24), (-1.331, -0.352), (-1.55, -0.435), (-1.735, -0.51), (-1.765, -0.535), (-1.76, -0.57), (-1.45, -0.465), (-1.138, -0.397), (-0.848, -0.309), (-0.527, -0.211), (-0.366, -0.159), (-0.189, -0.121), (-0.02, -0.09)]
    k=B.dun(tr,-.075,.075,vat=.012)
    if B.net: k=X.cat(k,X.dun(X.tron(-1.64,0,.028),-.7,-.2,'z',.002),.003);_khe(k,X.hop(-.98,-.6,-.034,-.026,-.3,.1,.001));_khe(k,X.hop(-.98,-.6,.026,.034,-.3,.1,.001))
    B.ra('duoi_tren',T,k,.004,9000)
    k=B.dun([(-.02,-.47),(-.19,-.53),(-.527,-.545),(-.769,-.585),(-.978,-.632),(-1.172,-.712),(-1.37,-.797),(-1.39,-.82),(-1.384,-.856),(-1.17,-.79),(-.978,-.715),(-.656,-.642),(-.415,-.6),(-.19,-.6),(-.02,-.565)],-.075,.075,vat=.012)
    B.ra('duoi_duoi',T,k,.004,8000)
    B.ra('cot',T,B.dun([(-.945,-.26),(-.86,-.24),(-.805,-.62),(-.89,-.64)],-.04,.04,vat=.008),.004,1500)
    k=B.dun([(-1.05,-.27),(-1.0,-.225),(-.93,-.19),(-.884,-.16),(-.85,-.123),(-.8,-.107),(-.735,-.115),(-.65,-.11),(-.64,-.125),(-.7,-.165)],-.048,.048,vat=.012)
    if B.net:
        for i in range(4): k=X.cat(k,X.dun(X.tron(-.862+i*.03,-.113+(i>0)*.012-i*.0015,.007),-.2,.2,'y',.001),.002)
    B.ra('an_toan',T,k,.003,4000)
    P=muot([(-1.08,-.735),(-.955,-.722),(-.87,-.745),(-.812,-.79),(-.755,-.87),(-.68,-.96),(-.545,-1.018),(-.37,-1.03),(-.25,-1.005),(-.16,-.965),(-.085,-.9),(-.035,-.82),(-.018,-.72),(-.03,-.62),(-.05,-.52)],2,False)
    B.ra('vong_co',T,B.dun(nep(P,.036),-.07,.07,vat=.01),.0035,14000)
def co_sau(B):
    """Cò sau, bắn nòng trái."""
    B.ra('co_sau',T,B.dun([(-.435,-.56),(-.6,-.56),(-.615,-.65),(-.645,-.73),(-.655,-.79),(-.645,-.85),(-.625,-.905),(-.596,-.942),(-.566,-.944),(-.585,-.9),(-.6,-.84),(-.6,-.79),(-.58,-.74),(-.54,-.7),(-.47,-.67)],-.03,.03,vat=.01),.003,4000)
def co_truoc(B):
    """Cò trước, bắn nòng phải."""
    B.ra('co_truoc',T,B.dun([(-.32,-.56),(-.4,-.56),(-.412,-.68),(-.425,-.78),(-.42,-.845),(-.4,-.9),(-.362,-.955),(-.328,-.93),(-.352,-.885),(-.37,-.83),(-.372,-.765),(-.35,-.69)],-.03,.03,vat=.01),.003,4000)
def can_mo(B):
    """Cần mở nằm trên khung, gạt sang phải để bẻ nòng: vấu ngón cái tròn, thân dẹt chạy lên vai khung."""
    k=B.dun(muot([(-.615,.03),(-.6,.09),(-.545,.125),(-.48,.133),(-.42,.1),(-.35,.06),(-.29,.05),(-.32,.004),(-.41,.0),(-.47,-.04),(-.53,-.06),(-.59,-.035)]),-.065,.065,vat=.018)
    if B.net:
        for i in range(5): _khe(k,X.dun(X.xoay2(X.chu_nhat(-.66,-.4,-.003,.003),-62+i*18,(-.52,.035)).difference(X.tron(-.52,.035,.07)),-.045,.045,'y',.001))
    B.ra('vau',T,k,.003,8000)
    v=B.tien([(-.02,.04),(.012,.04),(.018,.032)],(-.44,0,.105),'z',10)
    if B.net: _khe(v,X.hop(-.6,-.3,-.005,.005,0,.3,.001))
    B.ra('vit_can',T,v,.0025,1500)
    B.ra('than_can',T,B.loft([(-.36,doi([(.035,.062),(.06,.047),(.06,.012)])),(-.14,doi([(.05,.09),(.075,.075),(.075,.03)])),(.0,doi([(.05,.15),(.075,.135),(.075,.07)])),(.09,doi([(.045,.192),(.065,.18),(.065,.13)])),(.15,doi([(.03,.208),(.045,.196),(.045,.17)]))],.008),.003,4000)

# ---------------- nòng ----------------
def nong(B,xn=XN,xb=1.085,ngan=False):
    for q in(-1,1):
        k=B.loft([(XD-.0045,vong8(RD-.006,YD,q)),(XD+.012,vong8(RD,YD,q)),(xb-.012,vong8(RD,YD,q)),(xb,vong8(RN,YN,q)),(xn-.012,vong8(RN,YN,q)),(xn,vong8(RN-.009,YN,q))],.006)
        k=B.tru(k,B.tien([(xn-.5,LONG),(xn-.014,LONG),(xn+.05,LONG+.03)],(0,q*YN,0),n=24),B.tien([(XD-.1,LONG+.012),(XD+.66,LONG+.012)],(0,q*YD,0),n=20))      # lòng nòng ở miệng, buồng đạn ở đuôi
        B.ra('ong'+'pt'[q>0],T,k,.004,20000)
        B.ra('day',"D",B.tien([(xn-.52,LONG+.012),(xn-.4,LONG+.012)],(0,q*YN,0),n=8),.004,300)
    # gân ngắm nổi, thon dần về đầu nòng; hai bên là rãnh sâu với nòng; chân gân đầy để rãnh không thành khe hở
    g=lambda w,t:doi([(w-.008,t),(w,t-.008),(w,t-.026),(w*.76,t-.034),(w*.76,.02)]);k=B.loft([(XD,g(.088,.174)),(xn-.03,g(.05,.158))],.002)
    B.ra('gan',TD,k,.004,9000)
    B.ra('gan_duoi',T,B.loft([(XD,doi([(.05,.0),(.05,-.105)])),(xn-.05,doi([(.05,.0),(.05,-.095)]))],.002),.005,2000)
    if not ngan: B.ra('thanh_duoi',T,B.gop(B.dun([(1.135,-.09),(1.135,-.225),(2.2,-.222),(2.2,-.09)],-.11,.11,vat=.012),B.dun([(2.15,-.09),(2.15,-.205),(2.44,-.2),(2.47,-.09)],-.1,.1,vat=.012)),.004,3000)      # thanh đỡ ốp dưới nòng
    B.ra('dau_ruoi','P',B.tien([(.15,.013),(.17,.013),(.176,.02),(.19,.021),(.202,.013)],(xn-.09,0,0),'z',8),.002,1500)
    # hai mấu có móc dưới đuôi nòng, lọt vào rãnh máng; mấu sau ôm chốt bản lề
    B.ra('mau_1',T,B.dun([(.31,-.08),(.31,-.2),(.36,-.2),(.36,-.27),(.33,-.29),(.33,-.38),(.5,-.392),(.57,-.35),(.57,-.29),(.53,-.27),(.53,-.08)],-.065,.065,vat=.009),.004,3000)
    B.ra('mau_2',T,B.dun([(.66,-.08),(.68,-.19),(.73,-.25),(.71,-.38),(.86,-.396),(.99,-.375),(1.0,-.3),(.9,-.3),(.88,-.27),(.92,-.235),(.98,-.235),(1.0,-.08)],-.065,.065,vat=.009),.004,3000)
    if ngan: B.ra('mau_op',T,B.dun([(1.5,-.09),(1.5,-.27),(1.66,-.285),(1.67,-.09)],-.06,.06,vat=.01),.004,1500)
    else: B.ra('mau_op',T,B.dun([(2.12,-.08),(2.145,-.263),(2.158,-.342),(2.234,-.354),(2.298,-.31),(2.438,-.232),(2.46,-.08)],-.05,.05,vat=.01),.004,2500)
def rut_vo(B):
    """Tấm rút vỏ đạn giữa hai buồng, cần dẫn hướng nằm trong thân nòng."""
    B.ra('rut_vo',TD,B.gop(B.dun([(-.062,-.02),(.062,-.02),(.05,-.15),(-.05,-.15)],XD-.004,XD+.05,'x'),B.tien([(XD+.03,.028),(XD+.3,.028)],(0,0,-.115),n=8)),.003,2000)       # tấm rút vỏ đạn giữa hai buồng
def dan(B,q):
    """Một viên đạn ghém nằm trong đuôi nòng (q=-1 nòng phải, 1 nòng trái): đáy đồng có vành, hạt nổ, vỏ nhựa đỏ, đầu gấp vát."""
    c=(0,q*YD,0);B.ra('day_dan','C',B.tien([(XD-.003,.122),(XD+.008,.122),(XD+.012,.112),(XD+.12,.112)],c,n=12),.003,2500);B.ra('vo_dan','R_vo',B.tien([(XD+.1,.108),(XD+.62,.108),(XD+.645,.09)],c,n=12),.004,1500)
    if B.net: X.M('hat_no','P',X.tien([(XD-.006,.03),(XD+.01,.03)],c,bo=.002),.002,600);X.M('khe_no','D',X.tien([(XD-.0045,.036),(XD+.01,.036)],c,bo=0),.002,400)
def dan_phai(B): dan(B,-1)
def dan_trai(B): dan(B,1)

def than_sung(co):
    B=Nhe()
    bo('khung');khung(B)
    bo('duoi');duoi(B)
    bo('co_truoc');co_truoc(B)
    bo('co_sau');co_sau(B)
    bo('can_mo');can_mo(B)
    bo('rut_vo');rut_vo(B)
    bo('dan_phai');dan_phai(B)
    bo('dan_trai');dan_trai(B)
    if not co or co.get('kinh','thanh_ngam')!='thanh_ngam': bo('de_ray');de_ray(B);khop.ray(.85,1.85,ZR,'O')     # ở thân trần dựng để kiem_khop.py có mặt khớp mà kiểm
def chan_om(B,x1,x2,z):
    """Chân nhỏ ôm lưng hai nòng, vít kẹp hai bên."""
    s=doi([(.10,z+.008),(.2,z),(.262,z-.06),(.262,z-.1)])[:8]+[(-.235,z-.105),(-.2,z-.045),(-.095,z-.022),(.095,z-.022),(.2,z-.045),(.235,z-.105)]
    B.ra('chan',TD,B.loft([(x1,s),(x2,s)],.003),.003,4000)
    for q in(-1,1):
        v=B.tien([(0,.036),(q*.03,.036),(q*.036,.03)],((x1+x2)/2,q*.245,z-.058),'y',8)
        if B.net: v=X.cat(v,X.dun(X.luc((x1+x2)/2,z-.058,.018),q*.27,q*.4,'y',.001),.002)
        B.ra('vit_chan','T' if B.net else TD,v,.0025,1200)
def de_ray(B):
    for x in(.92,1.56): chan_om(B,x,x+.2,.178)

# ---------------- món riêng: số đo theo tọa độ súng, dời về quanh điểm gắn lúc ra khối (gốc món = điểm gắn) ----------------
TRUC_MON={'Mount_Forend':((0,0,-1),(1,0,0))}
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
VAN_GO=((None,'R_go'),((17,(.7,2.5,9),1.6),'R_go3'),((5,(.24,1.1,3.0),.8,.13),'R_go2'))                                           # nền óc chó, mảng sáng nhẹ, vân sẫm mảnh chạy dọc
HONG=.2                    # các gờ hông đọc trên ảnh với nửa dày này; mỏng hơn thì dời lại cho đúng điểm ảnh
def g(ds): return [(x-.6416*(HONG-w)+DB,w,z-.4965*(HONG-w)) for x,z,w in ds]
def g0(ds,w): return [(x+DB,w,z) for x,z in ds]
CHUP=[[(-.74+DB,.105,-.098),(XB,.105,-.076)],[(-.735+DB,.187,-.232),(XB,.187,-.19)],[(-.7+DB,.187,-.31),(XB,.187,-.3)],[(-.7+DB,.187,-.56),(XB,.187,-.5)],[(-.73+DB,.187,-.66),(XB,.187,-.6)],[(-.72+DB,.1,-.795),(XB,.1,-.7)]]      # sáu đường gờ ở đầu báng, chung cho ba báng
def cat_ngang(G_,x):
    """Mặt cắt của báng tại x từ sáu đường gờ chạy dọc."""
    r=[]
    for L in G_:
        L=sorted(L);a,b=next(((p,q) for p,q in zip(L,L[1:]) if p[0]<=x<=q[0]),(L[0],L[1]) if x<L[0][0] else (L[-2],L[-1]));t=min(max((x-a[0])/(b[0]-a[0]),0),1);r.append((a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t))
    return doi(r)
def ranh_duoi():
    """Rãnh trên cổ báng cho đuôi trên của khung nằm chìm."""
    return [(-1.785,.3),(-1.785,-.56),(-1.45,-.46),(-1.138,-.392),(-.848,-.304),(-.527,-.206),(-.3,-.15),(-.3,.3)]
def chup_thep(B):
    """Chụp thép đầu báng ôm khít gỗ, khấc bên hông; lỗ chữ thập nhận hai đuôi khung."""
    no_=lambda x,d:[(y+d*(1 if y>0 else -1),z+(d if i in(0,11) else -d if i in(5,6) else 0)) for i,(y,z) in enumerate(cat_ngang(CHUP,x))]
    k=B.loft([(-.672,no_(-.672,.007)),(XB-.02,no_(XB-.02,.007)),(XB+.004,no_(XB,-.012))],.012)
    for q in(-1,1): k=B.tru(k,B.dun([(-.8,-.27),(-.605,-.27),(-.575,-.305),(-.575,-.545),(-.605,-.58),(-.8,-.58)],q*.15,q*.4))                                 # khấc hông: gỗ ăn vào
    k=B.tru(k,B.hop(-.53,-.3,-.05,.05,-.64,-.14),B.hop(-.53,-.3,-.1,.1,-.5,-.3))
    if B.net:
        for q in(-1,1): _oc_xe(B,-.54,-.22,q*.19,.02)
    B.ra('chup',T,k,.0035,12000);B.ra('long','D',B.hop(-.55,-.525,-.11,.11,-.65,-.13),.004,200)
def de_bang(B,G_,x,ma):
    """Đế báng: miếng đệm mép vát, miếng lót đen mỏng giữa đế và thân."""
    v=cat_ngang(G_,x);c=sum(z for _,z in v)/12;co=lambda d:[(y+d*(1 if y>0 else -1),z+d*(1.2 if z>c else -1.2)) for y,z in v]
    B.ra('lot','R' if B.net else 'N',B.loft([(x-.03,co(.0)),(x+.004,co(.0))],.004),.005,2000)
    k=B.loft([(x-.165,[(y*.93,c+(z-c)*.975) for y,z in v]),(x-.135,co(.004)),(x-.028,co(.008))],.01)
    if B.net:
        for i in range(3): _khe(k,X.hop(x-.12+i*.03,x-.114+i*.03,-.4,.4,-2.3,-.3,.001))
    B.ra('de',ma,k,.005,8000)
def khoen(B,x,z):
    """Khoen dây đeo: chân cắm và vòng tam giác."""
    B.ra('chan_khoen',T,B.tien([(z-.07,.026),(z-.02,.026),(z-.01,.04),(z+.06,.04)],(x,0,0),'z',8),.003,1200)
    P=[(x-.06,z-.05),(x+.06,z-.05),(x+.09,z-.09),(x+.075,z-.13),(x-.02,z-.215),(x-.07,z-.215),(x-.1,z-.18),(x-.085,z-.08)];Q=H._thu(P,.026)
    B.ra('khoen',T,B.tru(B.dun(P,-.02,.02,vat=.006),B.dun(Q,-.1,.1)),.003,2500)
def bang_dai(B,G_,tram,ca,go):
    """Báng dài: thân nối các mặt cắt, rãnh đuôi thép, mảng ca rô, chụp thép, đế."""
    k=B.loft([(x,cat_ngang(G_,x)) for x in tram],.012);k=B.tru(k,B.dun(ranh_duoi(),-.083,.083))
    if B.net:
        nham(B,k,*ca,('R_ca','R_ca2') if go else ('R_nhua','R_can'))
        if go: _lop_mau(B,'go',k,VAN_GO)
        else: B.ra('nhua','R_nhua',k,.0065,40000)
    else: B.ra('bang','R_go' if go else 'R_nhua',k)
    chup_thep(B);de_bang(B,G_,tram[0],'R_de' if go else 'R_nhua')
_s=lambda P:[(x-.022+DB,z-.017) for x,z in P]
W_=.165;XS=-3.92
GO=[g0([(-4.0,-.517),(-2.07,-.368),(-1.86,-.475),(-1.71,-.478),(-1.62,-.449),(-1.29,-.301),(-1.0,-.178)],.07)+CHUP[0],
    g([(-3.98,-.655,.165),(-3.2,-.54,.165),(-2.6,-.455,.16),(-2.1,-.39,.15),(-1.74,-.48,.1),(-1.5,-.4,.12),(-1.15,-.27,.14)])+CHUP[1],
    g([(-4.0,-.86,.2),(-3.3,-.7,.2),(-2.35,-.655,.194),(-1.9,-.6,.145),(-1.65,-.54,.15),(-1.48,-.47,.16),(-1.12,-.37,.17)])+CHUP[2],
    g([(-4.0,-1.57,.2),(-3.27,-1.34,.2),(-2.59,-1.07,.196),(-2.33,-1.0,.18),(-2.12,-1.22,W_),(-1.76,-1.3,W_),(-1.56,-.97,W_),(-1.25,-.704,W_),(-1.0,-.68,.17)])+CHUP[3],
    g([(-3.98,-1.8,.165),(-3.2,-1.5,.16),(-2.42,-1.19,.15),(-2.25,-1.27,.13),(-2.06,-1.4,.125),(-1.78,-1.4,.12),(-1.62,-1.12,.12),(-1.42,-.87,.125),(-1.15,-.76,.14)])+CHUP[4],
    g0([(-4.0,-1.921),(-2.42,-1.275),(-2.29,-1.285),(-2.22,-1.364),(-2.08,-1.449),(-1.82,-1.47),(-1.69,-1.406),(-1.64,-1.278),(-1.52,-1.047),(-1.43,-.938),(-1.3,-.856),(-1.13,-.814)],.07)+CHUP[5]]
TR_GO=[XS,-3.2,-2.52,-2.3,-2.21,-2.09,-1.98,-1.86,-1.74,-1.67,-1.61,-1.54,-1.44,-1.35,-1.22,-1.07,-.92,-.66,-.56]
CA_GO=(_s([(-1.27,-.40),(-1.42,-.455),(-1.61,-.545),(-1.78,-.68),(-1.91,-.83),(-2.0,-1.0),(-2.05,-1.17)]),_s([(-1.24,-.691),(-1.45,-.78),(-1.6,-.915),(-1.7,-1.07),(-1.77,-1.24)]),(_s([(-1.47,-.62)])[0],None))
def bang_go(B=None):
    B=B or Nhe(_goc('Mount_Stock'));bang_dai(B,GO,TR_GO,CA_GO,True);khoen(B,-3.3,-1.655)
NHUA=[g0([(-4.0,-.546),(-2.12,-.374),(-2.06,-.424),(-1.91,-.51),(-1.75,-.49),(-1.59,-.434),(-1.26,-.272),(-1.0,-.178)],.07)+CHUP[0],
      g([(-3.98,-.67,.165),(-3.2,-.55,.165),(-2.6,-.465,.16),(-2.16,-.405,.15),(-1.77,-.5,.1),(-1.48,-.4,.12),(-1.15,-.27,.14)])+CHUP[1],
      g([(-4.0,-.88,.2),(-3.09,-.757,.2),(-2.36,-.66,.194),(-1.92,-.62,.145),(-1.66,-.55,.15),(-1.46,-.48,.16),(-1.12,-.37,.17)])+CHUP[2],
      g([(-4.0,-1.57,.2),(-3.19,-1.302,.2),(-2.4,-1.02,.192),(-2.27,-1.15,.17),(-2.16,-1.25,W_),(-1.83,-1.32,W_),(-1.62,-.97,W_),(-1.27,-.7,W_),(-1.0,-.68,.17)])+CHUP[3],
      g([(-3.98,-1.82,.165),(-3.2,-1.5,.16),(-2.4,-1.19,.15),(-2.29,-1.3,.13),(-2.1,-1.43,.125),(-1.84,-1.43,.12),(-1.68,-1.13,.12),(-1.45,-.87,.125),(-1.15,-.77,.14)])+CHUP[4],
      g0([(-4.0,-1.937),(-2.36,-1.265),(-2.28,-1.357),(-2.18,-1.429),(-1.98,-1.473),(-1.85,-1.461),(-1.72,-1.378),(-1.67,-1.219),(-1.59,-1.068),(-1.46,-.92),(-1.33,-.846),(-1.07,-.816)],.07)+CHUP[5]]
TR_NH=[XS,-3.1,-2.5,-2.31,-2.2,-2.1,-1.99,-1.88,-1.77,-1.66,-1.59,-1.51,-1.38,-1.25,-1.1,-.96,-.66,-.56]
CA_NH=(_s([(-1.25,-.39),(-1.45,-.455),(-1.62,-.535),(-1.78,-.63),(-1.91,-.745),(-2.02,-.89),(-2.09,-1.06)]),_s([(-1.26,-.677),(-1.47,-.77),(-1.62,-.905),(-1.74,-1.08),(-1.82,-1.25)]),(_s([(-1.46,-.575)])[0],None))
def bang_nhua(B=None):
    B=B or Nhe(_goc('Mount_Stock'));bang_dai(B,NHUA,TR_NH,CA_NH,False)
    B.ra('dinh',T,B.tien([(-1.72,.022),(-1.56,.022)],(-3.22,0,0),'z',8),.003,800);B.ra('dinh_dau',T,B.tru(B.tien([(-.036,.028),(-.026,.042),(.026,.042),(.036,.028)],(-3.22,0,-1.715),'y',10),B.tien([(-.1,.016),(.1,.016)],(-3.22,0,-1.72),'y',8)),.0025,1500)
def bang_ngan(B=None):
    """Báng chỉ có tay cầm súng lục, uốn xuống."""
    B=B or Nhe(_goc('Mount_Stock'))
    tr=[(-.84,-.141),(-1.2,-.263),(-1.59,-.409),(-1.98,-.567),(-2.24,-.708),(-2.37,-.82),(-2.5,-.979),(-2.61,-1.155),(-2.64,-1.267),(-2.65,-1.33)]
    du=[(-.74,-.803),(-1.1,-.81),(-1.41,-.862),(-1.67,-.963),(-1.85,-1.079),(-1.99,-1.226),(-2.06,-1.385),(-2.1,-1.453),(-2.22,-1.522),(-2.33,-1.515),(-2.48,-1.468),(-2.6,-1.4),(-2.65,-1.345)]
    def iv(L,x):
        L=sorted(L);a,b=next(((p,q) for p,q in zip(L,L[1:]) if p[0]<=x<=q[0]),(L[-2],L[-1]));return a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0])
    S_=[(x+DB,cat_ngang(CHUP,x+DB)) for x in(-.64,-.74)]
    for x,w in((-.95,.175),(-1.2,.168),(-1.45,.165),(-1.68,.165),(-1.86,.167),(-2.0,.168),(-2.08,.168),(-2.2,.166),(-2.35,.16),(-2.5,.14),(-2.6,.11),(-2.645,.075)):
        t,d=iv(tr,x),iv(du,x);h=t-d;S_.append((x+DB,doi([(w*.42,t),(w*.86,t-.13*h),(w,t-.34*h),(w,t-.68*h),(w*.84,t-.88*h),(w*.42,d)])))
    k=B.tru(B.loft(S_[::-1],.012),B.dun(ranh_duoi(),-.083,.083))
    if B.net: _lop_mau(B,'go',k,VAN_GO)
    else: B.ra('bang','R_go',k)
    chup_thep(B)

# ---------------- ốp tay ----------------
def mang(zt,wt,zg,wg,zh,wh,zb,tr=.299):
    """Mặt cắt ốp hình máng: mép trên, gờ hông trên, gờ hông dưới, bụng; lòng tròn ôm dưới hai nòng."""
    ng=[(tr,zt),(wt,zt),(wg,zg),(wh,zh),(.22,zb+.045),(.09,zb)];return ng+[(-y,z) for y,z in ng[::-1]]+[(-tr,-.1),(-.25,-.21),(-.15,zb+.09),(-.05,zb+.055),(.05,zb+.055),(.15,zb+.09),(.25,-.21),(tr,-.1)]
def khoa_op(B):
    """Khối khóa trong lòng ốp, móc vào mấu dưới nòng."""
    B.ra('khoa_op',TD,B.dun([(1.86,-.095),(2.08,-.095),(2.08,-.37),(1.86,-.37)],-.055,.055,vat=.01),.004,1500)
def op_go(B=None):
    B=B or Nhe(_goc('Mount_Forend'));M=mang
    s=[(XO+.065,M(.05,.335,-.01,.348,-.28,.335,-.43)),(XO+.42,M(.055,.333,-.075,.356,-.27,.34,-.445)),(XO+.55,M(.055,.33,-.09,.358,-.27,.338,-.447)),(XO+1.75,M(.05,.33,-.09,.356,-.26,.335,-.44)),(XO+2.05,M(.042,.33,-.06,.352,-.255,.33,-.43)),(XO+2.4,M(.02,.326,-.06,.34,-.24,.315,-.385))]
    k=B.tru(B.loft(s,.004),B.dun([(XO+2.27,.2),(XO+2.33,-.06),(XO+2.36,-.2),(XO+2.4,-.45),(XO+2.7,-.45),(XO+2.7,.2)],-.6,.6))        # đầu ốp cắt vát, mép trên lùi sau
    for q in(-1,1): k=B.tru(k,B.dun([(XO+.55,-.02),(XO+1.95,-.02),(XO+1.8,-.075),(XO+.72,-.075)],q*.342,q*.5))                         # mảng lõm dài dọc mép trên
    if B.net:
        nham(B,k,[(XO+.5,-.1),(XO+1.7,-.11)],[(XO+.62,-.30),(XO+1.45,-.30)],((XO+.75,-.2),None),('R_ca','R_ca2'));_lop_mau(B,'go',k,VAN_GO)
    else: B.ra('op','R_go',k)
    B.ra('ban_sau',TD,B.loft([(XO,M(.03,.33,-.01,.342,-.28,.33,-.41)),(XO+.07,M(.03,.33,-.01,.342,-.28,.33,-.41))],.004),.004,4000);khoa_op(B)
def op_nhua(B=None):
    B=B or Nhe(_goc('Mount_Forend'));M=mang
    s=[(XO,M(-.1,.33,-.17,.36,-.34,.345,-.43)),(XO+.07,M(.045,.332,-.17,.368,-.35,.352,-.45)),(XO+.13,M(.045,.332,-.17,.368,-.35,.352,-.45)),(XO+.2,M(.045,.332,-.17,.352,-.3,.338,-.425)),(XO+.5,M(.04,.332,-.17,.352,-.3,.335,-.42)),(XO+.6,M(.02,.324,-.17,.344,-.29,.328,-.415)),
       (XO+1.84,M(.015,.324,-.17,.342,-.29,.326,-.41)),(XO+1.91,M(.015,.328,-.17,.358,-.33,.342,-.44)),(XO+1.98,M(.005,.328,-.17,.356,-.33,.34,-.435)),(XO+2.12,M(-.1,.32,-.17,.332,-.3,.315,-.385))]
    k=B.loft(s,.004)
    for x in(.98,1.35,1.72): k=B.tru(k,B.dun(H.cham([(XO+x-.145,-.125),(XO+x+.145,-.125),(XO+x+.145,-.04),(XO+x-.145,-.04)],.014),-.6,.6))        # ba khe gắn phụ kiện xuyên hai thành
    if B.net: _khe(k,X.hop(XO+.2,XO+.208,-.5,.5,-.5,.1,.001))
    B.ra('op','R_nhua',k,.005,24000)
    r=doi([(.338,-.2),(.36,-.21),(.35,-.3),(.232,-.4),(.092,-.443)])[:5];r=r+[(-y,z) for y,z in r[::-1]]+[(-.3,-.22),(-.24,-.32),(-.1,-.38),(.1,-.38),(.24,-.32),(.3,-.22)]
    for i,x in enumerate((.56,.8,1.04,1.28,1.52)): B.ra(f'gan{i}','R_nhua',B.loft([(XO+x,[(y*.985,z*.985) for y,z in r]),(XO+x+.012,r),(XO+x+.06,r),(XO+x+.072,[(y*.985,z*.985) for y,z in r])],.003),.004,3000)
    khoa_op(B)

# ---------------- nòng ngắn, đầu nòng, thanh ngắm ----------------
def nong_dai(B=None): nong(B or Nhe(_goc('Mount_Barrel')))
def nong_ngan(B=None): nong(B or Nhe(_goc('Mount_Barrel')),XN_NGAN,1.0,True)
def ong_siet(B,x):
    """Hai ống siết chùm: ren cắm trong nòng, thân, rãnh vai, miệng có bốn khía vặn."""
    for q in(-1,1):
        c=(0,q*YN,0);b=[(x-.28,.118)]
        for i in range(4): b+=[(x-.27+i*.062,.133),(x-.235+i*.062,.133),(x-.225+i*.062,.123)]
        b=[(t,r) for t,r in b if t<x-.012]+[(x-.01,.133),(x,.142),(x+.29,.142),(x+.30,.134),(x+.38,.134),(x+.39,.147),(x+.69,.147),(x+.70,.139)]
        k=B.tru(B.tien(b,c,n=12),B.tien([(x+.3,LONG),(x+.75,LONG+.004)],c,n=12),B.hop(x+.655,x+.8,q*YN-.02,q*YN+.02,-.3,.3),B.hop(x+.655,x+.8,q*YN-.143,q*YN+.143,-.02,.02))
        if B.net: _khe(k,X.hop(x+.42,x+.426,-.4,.4,-.2,.2,.001))
        B.ra('ong_siet'+'pt'[q>0],T,k,.0035,14000);B.ra('day','D',B.tien([(x+.28,LONG+.012),(x+.36,LONG+.012)],c,n=8),.004,300)
def ham_giat(B,x):
    """Hai hãm giật: đuôi tám cạnh trùm đầu nòng, cổ thắt, hai cửa xả bên hông xuyên thật, ba lỗ trên lưng."""
    x-=.15
    for q in(-1,1):
        c=(0,q*YN,0);k=B.gop(B.loft([(x,vong8(.14,YN,q)),(x+.012,vong8(.148,YN,q)),(x+.19,vong8(.148,YN,q)),(x+.215,vong8(.139,YN,q)),(x+.24,vong8(.139,YN,q))],.004),B.tien([(x+.225,.137),(x+.25,.137),(x+.275,.152),(x+.845,.152),(x+.857,.145)],c,n=12))
        k=B.tru(k,B.tien([(x+.18,LONG),(x+.79,LONG),(x+.9,.137)],c,n=12))
        for a,b in((.43,.17),(.66,.09)): k=B.tru(k,B.dun(H.cham([(x+a-b/2,-.062),(x+a+b/2,-.062),(x+a+b/2,.05),(x+a-b/2,.05)],.016),q*YN-.4 if q<0 else q*YN-.15,q*YN+.4 if q>0 else q*YN+.15))
        for a in(.36,.51,.66): k=B.tru(k,B.dun(H.cham([(x+a-.04,q*YN-.032),(x+a+.04,q*YN-.032),(x+a+.04,q*YN+.032),(x+a-.04,q*YN+.032)],.012),.05,.3,'z'))
        B.ra('ham_giat'+'pt'[q>0],T,k,.0035,16000);B.ra('day','D',B.tien([(x+.155,LONG+.01),(x+.2,LONG+.01)],c,n=8),.004,300)
def _dau(f): return lambda B=None:f(B or Nhe(_goc('Mount_Muzzle')),XN)               # dựng theo nòng dài; khop dời theo nòng đang lắp
def thanh_ngam(B=None):
    """Thanh ngắm mỏng nằm sát gân nòng, hai chân nhỏ ôm lưng hai nòng; thước ngắm sau hai tai, đầu ruồi trước."""
    B=B or Nhe(_goc('Mount_Optic'));x=.45;z=.17
    k=B.gop(B.loft([(x,doi([(.075,z+.05),(.09,z+.04),(.118,z+.028),(.118,z+.002)])),(x+2.1,doi([(.075,z+.05),(.09,z+.04),(.118,z+.028),(.118,z+.002)]))],.004),B.loft([(x+.02,doi([(.066,z+.118),(.084,z+.1),(.084,z+.03)])),(x+2.08,doi([(.066,z+.118),(.084,z+.1),(.084,z+.03)]))],.004),
            B.loft([(x+.33,doi([(.07,z+.135),(.088,z+.117),(.088,z+.03)])),(x+2.0,doi([(.07,z+.135),(.088,z+.117),(.088,z+.03)]))],.004))
    for a,b in((.55,1.0),(1.13,1.6)): k=B.tru(k,B.dun(H.cham([(x+a,z+.058),(x+b,z+.058),(x+b,z+.1),(x+a,z+.1)],.014),-.4,.4),B.dun(H.cham([(x+a,-.03),(x+b,-.03),(x+b,.03),(x+a,.03)],.012),z+.09,.5,'z'))
    if B.net:
        for i in range(3): _khe(k,X.hop(x+.2+i*.03,x+.207+i*.03,-.06,.06,z+.1,.4,.001))
    B.ra('thanh',TD,k,.0035,16000)
    for q in(-1,1): B.ra('tai'+'pt'[q>0],TD,B.dun([(x,z+.05),(x,z+.18),(x+.025,z+.205),(x+.065,z+.205),(x+.09,z+.18),(x+.13,z+.115),(x+.13,z+.05)],q*.018,q*.082,vat=.009),.003,2500)
    B.ra('dau_ruoi',TD,B.dun([(x+1.74,z+.11),(x+1.785,z+.195),(x+1.81,z+.212),(x+1.86,z+.212),(x+1.9,z+.2),(x+1.98,z+.11)],-.024,.024,vat=.007),.003,2500)
    for a in(.24,1.5): chan_om(B,x+a,x+a+.24,z+.006)

PK=dict(bang=dict(go=bang_go,nhua=bang_nhua,ngan=bang_ngan),op=dict(go=op_go,nhua=op_nhua),nong=dict(dai=nong_dai,ngan=nong_ngan),kinh=dict(thanh_ngam=thanh_ngam),
        dau=dict(ong_siet=_dau(ong_siet),ham_giat=_dau(ham_giat)))
def _n(f,ten=None): return lambda:f(Net(_goc(ten) if ten else (0,0,0)))
NET={'khung':_n(khung),'duoi':_n(duoi),'co_truoc':_n(co_truoc),'co_sau':_n(co_sau),'can_mo':_n(can_mo),'rut_vo':_n(rut_vo),'dan_phai':_n(dan_phai),'dan_trai':_n(dan_trai)}       # đế ray: công cụ tự in từ bản nhẹ
NET.update({f'{c}_{l}':_n(f,CHO_THEM.get(c) or khop.CHO[c]) for c,ms in PK.items() for l,f in ms.items()})
CAU_HINH={'mac_dinh':['op_go'],'nong_ngan':['nong_ngan','bang_ngan','dau_ham_giat'],'chien_thuat':['bang_nhua','op_nhua','dau_ong_siet','kinh_phan_xa'],'thanh_ngam':['op_go','kinh_thanh_ngam','dau_ham_giat']}
TEN_CAU_HINH={'mac_dinh':'Mặc định: báng gỗ, ốp gỗ, nòng dài','nong_ngan':'Nòng ngắn, tay cầm, hãm giật','chien_thuat':'Báng nhựa, ốp nhựa, ống siết, chấm đỏ','thanh_ngam':'Thanh ngắm, hãm giật'}
TEN_MO='Bẻ nòng nạp đạn'
TEN_MON={'bang_go':'Báng gỗ','bang_nhua':'Báng nhựa','bang_ngan':'Tay cầm gỗ','op_go':'Ốp gỗ','op_nhua':'Ốp nhựa','nong_dai':'Nòng dài 482 mm','nong_ngan':'Nòng ngắn 200 mm','kinh_thanh_ngam':'Thanh ngắm','dau_ong_siet':'Ống siết chùm','dau_ham_giat':'Hãm giật đôi'}
KIEM_KHOP_CHO={**{(f'kinh_{k}',f'nong_{n}'):'chân đế kính ôm lưng nòng' for k in LAP_DUOC['kinh'] for n in('dai','ngan')},**{(f'op_{o}',f'dau_{d}'):'ốp dài hơn nòng ngắn; game cấm lắp ốp với nòng ngắn' for o in('go','nhua') for d in('ong_siet','ham_giat')},
               **{('kinh_thanh_ngam',f'dau_{d}'):'thanh ngắm dài hơn nòng ngắn; game cấm cặp này' for d in('ong_siet','ham_giat')}}
KIEM_LAP_CHO={f'pk_dau_{m}':'một món gồm hai chiếc cho hai nòng, công cụ đo cả cặp trên một nòng' for m in('ong_siet','ham_giat')}
THAO=dict(nong=(1.3,0,1.0),dan_phai=(.3,0,1.0),dan_trai=(.3,0,1.0),rut_vo=(.9,0,1.0),op=(.2,0,-1.2),dau=(2.6,0,1.0),kinh=(1.3,0,2.0),de_ray=(1.3,0,1.6),bang=(-1.7,0,0),can_mo=(0,0,.75),co_truoc=(0,0,-1.3),co_sau=(0,0,-1.3))
# Bẻ gập: nòng và mọi thứ gắn trên nòng xoay 50 độ quanh chốt bản lề (trục Y); cần mở gạt sang phải quanh trục đứng.
BAN_LE=dict(tam=(HINGE[0],0,HINGE[1]),truc=(0,1,0),xoay=50)
MO=dict(nong=BAN_LE,dan_phai=BAN_LE,dan_trai=BAN_LE,rut_vo=BAN_LE,op=BAN_LE,dau=BAN_LE,kinh=BAN_LE,de_ray=BAN_LE,can_mo=dict(tam=(.05,0,0),truc=(0,0,1),xoay=32))
# Máy ảnh của ảnh mẫu (1344 x 756). Mốc a: tâm giữa hai miệng nòng; b: điểm trên trục nòng cách a 5,1 đơn vị về sau.
ANH_MAU=dict(co=(1344,756),yaw=32.7,pitch=22.7,xa=400.0,nhin=(2.5,0,0),a=(XN,0,0),b=(0,0,0),pa=(979.8,448.5),pb=(580,349.3),luoi=(-2.4,5.2,-1.2,.6),den=((1.5,0,0),10),vung_than=(430,320,1000,480))
# Mốc kiểm góc máy: vị trí theo súng cỡ 12 thật (hai nòng cách tâm 31 mm, nòng 482 mm, vòng cò), điểm ảnh đo trên ảnh mẫu.
MOC=[((XN,-.155,0),(972,453.3),'tâm miệng nòng phải'),((XN,.155,0),(987.7,444),'tâm miệng nòng trái'),((.963,-.3,-.314),(640,403.9),'đầu chốt bản lề'),((.06,-.3,-.365),(569.4,390.8),'chốt má khung'),
     ((-.38,-.28,-.236),(536.3,370.6),'chốt tấm khóa'),((-.37,-.05,-1.053),(548.8,433.8),'đáy vòng cò'),((-1.75,0,-.52),(442.6,359.8),'mút đuôi trên')]
# Kiểu chụp "so": mỗi phụ kiện bày rời đúng chỗ trong ảnh mẫu: (điểm trên súng khi lắp, điểm ảnh tương ứng)
_CB=(XB,0,-.075);NONG_BAY=(1.75717, -0.34031, 0.27476)
BAY={'bang_nhua':(_CB,(355.2,457.8)),'bang_ngan':(_CB,(337.1,307.9)),'bang_go':(_CB,(367.8,158.3)),'op_nhua':((XO,0,-.02),(858.7,256)),'op_go':((XO,0,-.03),(900.6,168.8)),'nong_ngan':((XN_NGAN,0,0),(1270.2,414.6)),
     'nong_dai':(NONG_BAY,(700,370)),     # nòng dài đứng nguyên chỗ trên khung (điểm này tự trùng với chính nó); để sau nòng ngắn
     'dau_ong_siet':((XN+.7,-YN,0),(1138,507)),'dau_ham_giat':((XN+.7,-YN,0),(1090,593)),'kinh_phan_xa':((1.35,0,ZR),(540,186)),'kinh_thanh_ngam':((.45,0,.3),(620,167))}

"""Vector (khẩu số 7 trong danh sách 20 khẩu; tên làm việc, tên trong game đặt sau): tiểu liên khối vuông, giảm giật trục đứng.
Lượt 3 (26/12/2026): dựng lại theo chuẩn khớp (khop.py) và kiểu mặt vát. Mỗi bộ phận viết một lần với tham số B: B=Nhe() ra bản vào game,
B=Net() ra bản nét cùng số đo để in chi tiết (in_chi_tiet.py). Khe mảnh, lỗ nhỏ in bằng khe().
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/07-vector.png (1344 x 756), máy ảnh lệch 34, chúc 19 độ, đo ngay trên thân, không dựa vào model:
hướng các cạnh chạy ngang súng (răng ray, hai đầu ray) dốc 22 đến 29 độ, trung bình 26; elip miệng nòng ra khoảng 35 / 18. Góc cũ 38 / 15,7 cho cạnh ngang dốc 19 độ.
KHUNG ĐỌC và CỠ THẬT: các con số hình dạng dưới đây đọc trên ảnh nắn theo góc 38 / 15,7 (góc khai sai lúc đầu). Hai góc máy cho cùng một hình trên ảnh khi
bề dày nhân KY và chiều cao nhân KZ, nên Nhe và Net nhân bảng TL lúc ra(): sửa hình thì cứ đọc và viết theo khung đọc. Hình đã ở cỡ thật (ray, cổ nòng, ổ băng, ốc,
mọi mặt tròn xoay) đi qua B.that() để không bị nhân. DIEM, KHOP, ZR, NGA là cỡ thật.
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.
x = 0 gần đuôi đế báng, miệng nòng ở x = 4,0. Thân là một tấm phẳng dày 30 mm (cỡ thật). Điểm ở mép gần của món dày 2w đổi về tọa độ thật bằng gan().
Phụ kiện: hình đọc từ ảnh, thu đều cả món về cỡ súng thật (bảng CO).

Chuẩn khớp của khẩu này:
- Ổ băng đạn ngả 18,8 độ như ảnh; Mount_Mag ở miệng ổ dưới đáy hộp, hướng ra chếch về sau. Băng dựng thẳng, khop.dung() tự ngả.
- Ốp trước là món riêng ở chỗ gắn thêm Mount_Handguard, mang theo nòng dài trong lòng ốp như ảnh vẽ. Nòng ngắn và vòng che ren nằm trong lòng ốp,
  nên lắp ốp thì không lắp thêm món đầu nòng (KIEM_KHOP_CHO); game phải cấm đúng cặp đó.
- Hai thước ngắm gập là hai chỗ gắn thêm (Mount_SightRear, Mount_SightFront), mỗi chỗ có bản dựng và bản gập; lắp kính thì dùng bản gập.
- Mặt trái theo súng thật: không có cửa thoát vỏ, có rãnh và tay kéo khóa nòng gập ở phía trước; cần an toàn có ở hai bên. Nút nhả băng,
  lẫy thả khóa nòng và nút chọn chế độ bên trái là món riêng để hoạt ảnh ấn, gạt được; hình tương ứng bên phải là khối liền, theo ảnh mẫu.

CÒN KÉM ẢNH MẪU (chưa được duyệt):
- Băng 33 và trống đạn có cổ dài hơn ảnh vì ổ băng trên thân sâu hơn cổ băng vẽ trong ảnh.
- Lòng khung tay cầm phẳng, ảnh có rãnh lõm; bộ ba góc nổi giữa hộp dưới bỏ hẳn vì là nền của dấu hiệu hãng.
- Răng ray theo chuẩn chung (khop.ray), nông hơn ảnh. Ốp trước 1.270 tam giác, hơn mức 1.200 một chút.
- Lắp ốp trước thì điểm đạn bay ra phải lấy ở đầu nòng dài (x = 5,99), không phải MuzzlePoint của thân.
"""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='Vector: tiểu liên khối vuông'
DAI=4.0
LOP='lien'
VAT_LIEU_RIENG={'R_tren':dict(ten='Vector Grey Aluminium',kieu='nhua',mau='424546'),'R_nhua':dict(ten='Vector Grey Polymer',kieu='nhua',mau='4C4F50'),
 'R_cam':dict(ten='Vector Grip Polymer',kieu='nhua',mau='4B4D4F'),'R_cam2':dict(ten='Vector Grip Panel',kieu='nhua',mau='3D3F41'),
 'R_oc':dict(ten='Vector Screw Steel',kieu='nhua',mau='484B4C'),'R_dem':dict(ten='Vector Butt Pad',kieu='nhua',mau='3E4041'),'R_toi':dict(ten='Vector Inner Shadow',kieu='nhua',mau='17191B')}
# ---------------- khung đọc -> cỡ thật ----------------
def _g(d): return math.radians(d)
KY=math.tan(_g(38))/math.tan(_g(34));KZ=math.cos(_g(34))/math.cos(_g(19))*math.cos(_g(15.7))/math.cos(_g(38));KR=math.cos(_g(34))/math.cos(_g(38))   # bề dày 1,158; chiều cao 1,071; bán kính ống dọc nòng 1,052
TL=(1.,KY,KZ);THAT=(1.,1.,1.)
DZ=.02                     # hộp thân đọc ở mặt hông gần, góc máy đúng đưa cả hộp lên 2 mm so với trục nòng
def D3(x,y,z,dz=0.): return (x,y*KY,z*KZ+dz)
# ---------------- số đo (khung đọc) ----------------
W=.13                      # nửa bề dày thân
XS,XT=.63,3.615            # đuôi và mặt trước thân trên
ZDB,XDB=.232,.04           # trục đế báng, mặt sau đế báng
ZR=.474                    # mặt trên ray (cỡ thật)
_n,_c=math.sin(_g(20)),math.cos(_g(20))*KZ;KL=math.hypot(_n,_c)                 # ổ băng ngả 20 độ trong khung đọc; dọc trục băng nhân KL
SN,CN=_n/KL,_c/KL;NGA=math.degrees(math.asin(SN));TLB=(1.07,KY,KL)                # góc ngả thật 18,8 độ; bảng nhân riêng của băng đạn
XO,ZO=2.42-.98*KL*SN,-.98*KL*CN+DZ  # tâm miệng ổ băng đạn
SAU=.93                    # băng ăn sâu bấy nhiêu từ miệng ổ (khung đọc), đỉnh băng nằm ngay dưới sàn cửa thoát vỏ
KHOP=dict(dan=dict(sau=(SAU+.02)*KL,rong=(.152,.103*KY)),bang=dict(sau=.15,rong=(.115*KY,.08*KZ)))
CHO_THEM=dict(op='Mount_Handguard',thuocsau='Mount_SightRear',thuoctruoc='Mount_SightFront')
TEN_CHO=dict(op='Ốp trước',thuocsau='Thước ngắm sau',thuoctruoc='Thước ngắm trước')
XTS,XTT=.795,3.40           # giữa đế hai thước ngắm trên ray
DIEM={'Mount_Optic':(2.21,0,ZR),'Mount_Muzzle':(4.0,0,0),'Mount_Mag':((XO,0,ZO),(-SN,0,-CN),(CN,0,-SN)),'Mount_Stock':D3(XDB,0,ZDB),
      'Mount_Handguard':((XT,0,0),(1,0,0),(0,0,1)),'Mount_SightRear':((XTS,0,ZR),(0,0,1),(1,0,0)),'Mount_SightFront':((XTT,0,ZR),(0,0,1),(1,0,0)),
      'Grip':D3(.66,0,-.35,DZ),'SupportHand':D3(2.42,0,-.55,DZ),'MuzzlePoint':(4.0,0,0),'EjectPoint':D3(2.427,-W,.185,DZ),'AimPoint':D3(.81,0,.80,DZ)}
KINH_=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'];DAU_=['tron','vuong','giam_thanh','chup_lua','ham_giat']
LAP_DUOC=dict(bang=['gap','rut','co_dinh'],dan=['17','33','trong'],dau=DAU_,op=['ray'],kinh=KINH_,thuocsau=['dung','gap'],thuoctruoc=['dung','gap'])
MAC_DINH=dict(bang='gap',dan='17',dau='tron',thuocsau='dung',thuoctruoc='dung')
KIEM_KHOP_CHO={(f'dau_{d}','op_ray'):'ốp trước mang theo nòng dài, không lắp thêm món đầu nòng' for d in DAU_[1:]}
KIEM_KHOP_CHO[('kinh_ong_dai','thuoctruoc_dung')]='lắp kính thì dùng thước ngắm bản gập'
CO=dict(gap=.9,rut=.95,co_dinh=.95,thuoc=.8,op=1.1)

# ---------------- một bộ số đo, hai bản dựng ----------------
class Nhe:
    """Bản vào game: ít cạnh, ghép bằng boolean thật (khoi_nhe.py). k: thu đều cả món quanh gốc."""
    net=False
    def __init__(s,k=1.,tl=TL,dz=0.): s.k=k;s.tl=tl;s.dz=dz
    def that(s,o): o.data.transform(Matrix.Diagonal([1/v for v in s.tl]+[1])@Matrix.Translation((0,0,-s.dz)));return o      # khối đã ở cỡ thật, ra() nhân TL sẽ về đúng nó
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12): return s.that(H.tien(*_tron(s,bd,tam,truc),truc,n))
    def loft(s,T,truc='x',bo=0): return H.loft(T,truc)
    def nga(s,o,goc): o.data.transform(Matrix.Rotation(math.radians(goc),4,'Y'));return o
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def ra(s,ten,ch,o,co=.004,tg=0):
        n,h=H.don(o,.002);assert h==0,f'{ten}: {h} cạnh hở'
        o.data.transform(Matrix.Translation((0,0,s.dz))@Matrix.Diagonal([v*s.k for v in s.tl]+[1]))
        them(o,ch)
class Net:
    """Bản nét để in: cùng số đo, mép bo, mặt trụ tròn (khoi_net.py). dac: hình nhận tọa độ bất kỳ, dùng cho khối phải xoay."""
    net=True
    def __init__(s,k=1.,tl=TL,dac=False,dz=0.): s.k=k;s.tl=tl;s.dac=dac;s.dz=dz
    def that(s,o): return _ti_le(o.doi(dz=-s.dz) if s.dz else o,[1/v for v in s.tl])
    def _ve(s,o): o=_ti_le(o,[v*s.k for v in s.tl]);return o.doi(dz=s.dz) if s.dz else o
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return PN.dun_dac(P,min(a,b),max(a,b),truc,max(vat,.004),bo) if s.dac else X.dun(P,a,b,truc,max(vat,.006),bo)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,y1,y2,z1,z2,max(vat,.006))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12):
        b,t=_tron(s,bd,tam,truc);return s.that(_tien_dac(b,t,truc) if s.dac else X.tien(b,t,truc,.004))
    def vanh(s,t1,t2,r1,r2,tam=(0,0,0),truc='x'):
        """Vành tròn giữa hai bán kính, dùng làm vùng cho khe()."""
        (a,b),t=_tron(s,[(t1,r1),(t2,r1)],tam,truc);q=a[1]*r2/r1;return s.that(X.tien([a,b],t,truc,0,trong=[(min(a[0],b[0])-.1,q),(max(a[0],b[0])+.1,q)]))
    def loft(s,T,truc='x',bo=.012): return _noi_z(T,bo) if truc=='z' else X.noi_mat(T,bo,.006,False)
    def nga(s,o,goc): return _nga(o,goc)
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def ra(s,ten,ch,o,co=.004,tg=8000): X.M(ten,ch,s._ve(o),co,tg)
    def khe(s,o,vung,ch='D',ten='khe',tg=2500,co=.0022): X.M(ten,ch,s._ve(PN.vet(o,vung)),co,tg)      # khe mảnh, lỗ nhỏ: lớp tối bám mặt khối o trong vùng
def _tron(s,bd,tam,truc):
    """Mặt tròn xoay từ khung đọc về cỡ thật: tâm và chiều dài nhân TL, bán kính nhân KR (trục ngang súng thì giữ nguyên) nên vẫn tròn."""
    if s.tl==THAT: return list(bd),tam
    k=s.tl['xyz'.index(truc)];r=1. if truc=='y' else KR;h=[a*b for a,b in zip(tam,s.tl)];h[2]+=s.dz;return [(t*k,q*r) for t,q in bd],tuple(h)
def _ti_le(s,k):
    """Nhân khối nét theo từng trục."""
    if all(abs(v-1)<1e-9 for v in k): return s
    import numpy as np
    a,b,c=[X.F(v) for v in k];m=X.F(min(k));return X.S(lambda x,y,z:s.f(x/a,y/b,z/c)*m,np.array(s.lo)*k,np.array(s.hi)*k)
def _noi_z(T,bo):
    """Thân nối dọc z: tram=[(z,[(x,y)...])]."""
    import numpy as np
    T=sorted(T,key=lambda t:t[0]);s=X.noi_mat(T,bo,.006,False)
    return X.S(lambda x,y,z:np.moveaxis(s.f(z.reshape(-1,1,1),x.reshape(1,-1,1),y.reshape(1,1,-1)),0,2),[s.lo[1],s.lo[2],s.lo[0]],[s.hi[1],s.hi[2],s.hi[0]])
def _tien_dac(bd,tam,truc):
    import numpy as np
    k='xyz'.index(truc);i,j=[(1,2),(0,2),(0,1)][k];R=max(r for _,r in bd);p=PN.dun_dac(list(bd)+[(t,-r) for t,r in bd[::-1]],-9,9,'z',.003)
    def f(*Q): Q=np.broadcast_arrays(*Q);return p.f(Q[k]-X.F(tam[k]),np.sqrt((Q[i]-X.F(tam[i]))**2+(Q[j]-X.F(tam[j]))**2),np.zeros(Q[0].shape,X.F))
    lo=np.array(tam,float);hi=lo.copy();lo[k]+=min(t for t,_ in bd);hi[k]+=max(t for t,_ in bd)
    for q in(i,j): lo[q]-=R;hi[q]+=R
    return X.S(f,lo,hi)
def _nga(s,goc):
    """Xoay khối quanh trục Y qua gốc (độ), cùng chiều Matrix.Rotation(goc,'Y')."""
    import numpy as np
    a=math.radians(goc);c,n=math.cos(a),math.sin(a);G=np.array([(x*c+z*n,-x*n+z*c) for x in(s.lo[0],s.hi[0]) for z in(s.lo[2],s.hi[2])])
    return X.S(lambda x,y,z:s.f(*np.broadcast_arrays(x*X.F(c)-z*X.F(n),y,x*X.F(n)+z*X.F(c))),[G[:,0].min(),s.lo[1],G[:,1].min()],[G[:,0].max(),s.hi[1],G[:,1].max()])
def hai(P,y,d=.03,bo=0):
    """Vùng khắc theo hình P (x,z) ở hai hông, mặt hông ở |y|."""
    return [X.dun(P,q*(y-d),q*(y+d),'y',.0005,bo) for q in(-1,1)]
def duong(L,day):
    from shapely.geometry import LineString
    return LineString(L).buffer(day/2,join_style=2)
def oc(B,x,z,r,w=W,hong=(-1,1)):
    """Ốc lục giác chìm trên vành côn, như ảnh mẫu."""
    bd=[(-.02,r*1.3),(.004,r*1.3),(.026,r*.86),(.026,r*.62),(.01,r*.55)];_,w,z=[a*b for a,b in zip((x,w,z),B.tl)];z+=B.dz
    for q in hong:
        if B.net:
            k=B.that(X.tien([(q*t,s) for t,s in bd],(x,q*w,z),'y',.002))
            B.ra('oc','R_oc',k,.0028,1500);B.ra('lo','D',B.that(X.dun(X.luc(x,z,r*.36,15),q*(w-.01),q*(w+.0115),'y',.0005)),.002,200)
            B.khe(k,B.that(X.tien([(-.1,r*.59),(.1,r*.59)],(x,q*w,z),'y',0,trong=[(-.2,r*.52),(.2,r*.52)])),tg=400,co=.0018)
        else: B.ra('oc','R_oc',B.that(H.tien([(t,s) for t,s in bd],(x,q*w,z),'y',10,dau=q)))
def gan_nham(B,duong_,n,mc_,cao):
    """Dải gân nhám liền khối chạy theo đường (x, z) xuống dưới: n gân, mc_ = [(nhô, y)] là mặt cắt ngang, cao = độ sâu rãnh."""
    P=[Vector(p) for p in duong_];L=[0]
    for a,b in zip(P,P[1:]): L.append(L[-1]+(b-a).length)
    def tai(s):
        for i in range(len(P)-1):
            if s<=L[i+1]+1e-9: return P[i]+(P[i+1]-P[i])*((s-L[i])/(L[i+1]-L[i]))
        return P[-1]
    T=[];huong=1 if mc_[2][0]>0 else -1
    for i in range(n):
        for u,h in((0,cao),(.12,cao),(.3,0),(.9,0)) if B.net else ((0,cao),(.45,0)):
            p=tai(L[-1]*(i+u)/n);T.append((p.y,[(p.x+(d-huong*h if d*huong>0 else d),y) for d,y in mc_]))
    return B.loft(T,'z',.004)
def ray_rang(B,ch,x1,x2,goc,mat,nua=.09,buoc=.1,rang=.052,cao=.034):
    """Dải ray phụ (dưới thân, trên và dưới ốp): thanh liền có răng, mặt răng ở cao `mat`, chân ở `goc`."""
    s=1 if mat>goc else -1;k=B.hop(x1,x2,-nua,nua,min(goc,mat-s*cao),max(goc,mat-s*cao));n=int((x2-x1+1e-6)/buoc);d=(x2-x1-n*buoc)/2
    if not B.net: B.ra('ray',ch,k)
    for i in range(n):
        c=x1+d+buoc*(i+.5);z1,z2=sorted((mat-s*(cao+.004),mat));r=B.hop(c-rang/2,c+rang/2,-nua,nua,z1,z2)
        if B.net: k=X.hoa(k,r,.002)
        else: B.ra('rang',ch,r)
    if B.net: B.ra('ray',ch,k,.004,14000)

# ---------------- thân ----------------
NEP=[(XT,.135),(3.10,.135),(3.04,.085),(1.85,.085),(1.755,.055),(1.695,.005),(1.655,-.055),(1.605,-.185),(1.305,-.945)]        # đường ghép khung trên và hộp dưới
KHUNG=[(XS,.335),(XT,.335)]+NEP+[(1.13,-.94),(1.0,-.895),(.6,-.757),(.62,-.715),(.71,-.752),(.95,-.848),(1.02,-.848),(1.085,-.81),(1.275,-.60),(1.30,-.56),
 (1.45,-.20),(1.52,-.02),(1.525,.03),(1.505,.075),(1.46,.10),(XS,.10)]
HOP=[(3.10,.1335),(3.0405,.0835),(1.8503,.0835),(1.756,.0535),(1.6965,.004),(1.6567,-.0555),(1.6067,-.1855),(1.3085,-.94),(1.85,-.94),(1.90,-.915),(1.98,-.92),(2.05,-.895),(2.10,-.875),(2.14,-.90),(2.165,-.925),(2.255,-.93),
 (2.30,-.80),(2.46,-.43),(2.52,-.33),(2.55,-.26),(2.62,-.20),(2.70,-.165),(2.80,-.155),(2.81,-.145),(XT,-.145),(XT,.1335)]
CUA=(2.21,2.645,.037,.335)       # cửa thoát vỏ: x1, x2, z1, z2
def _long_cua(B): return B.hop(CUA[0],CUA[1],-.3,.092,CUA[2],CUA[3])
def de_bang(B):
    """Đế báng: ống cắm có khe hông, cổ côn, khối nối và bản lề đứng ba mắt."""
    k=B.tien([(XDB,.118),(.052,.132),(.155,.132),(.165,.122),(.18,.14),(.28,.17),(.37,.155)],(0,0,ZDB),n=12)
    k=B.gop(k,B.dun([(.27,.10),(.25,.33),(.31,.385),(.46,.40),(.55,.455),(.645,.455),(.645,.36),(.44,.355),(.44,.10)],-.115,.115,vat=.014))
    k=B.tru(k,B.hop(.088,.122,-.3,-.1,.182,.282),B.hop(.088,.122,.1,.3,.182,.282),B.hop(XDB-.1,XDB+.014,-.055,.055,ZDB-.075,ZDB+.075),B.dun([(.40,-.2),(.40,-.078),(.56,-.10),(.56,-.2)],.0,.345,'z'))
    if B.net:
        B.khe(k,X.hop(.168,.173,-.3,.3,-.1,.6,.0005));B.khe(k,X.hop(XDB,XDB+.03,-.06,.06,ZDB-.08,ZDB+.08,.001),'R_toi')
        B.khe(k,X.hop(.355,.36,-.3,.3,.0,.37,.0005))
    B.ra('de','R_tren',k,.004,22000)
    for i,(a,b) in enumerate(((.10,.182),(.19,.276),(.284,.382))):
        k=B.tien([(a,.094),(a+.01,.104),(b-.01,.104),(b,.094)],(.46,-.03,0),'z',10)
        if i==1: k=B.gop(k,B.hop(.47,.645,-.12,.06,a+.012,b-.012))
        if B.net and i==2: B.ra('chot','R_oc',B.tien([(b-.01,.045),(b+.006,.042)],(.46,-.03,0),'z'),.002,1200);B.khe(k,B.vanh(b-.03,b+.03,.054,.047,(.46,-.03,0),'z'))
        B.ra(f'mat{i}','R_tren',k,.0035,6000)
    if not B.net: B.ra('chot','R_oc',B.tien([(.37,.045),(.388,.042)],(.46,-.03,0),'z',8))
def than_tren(B):
    k=B.dun(KHUNG,-W,W,vat=0)
    k=B.gop(k,B.loft([(XS,[(-W,.33),(-.088,.362),(.088,.362),(W,.33)]),(XT,[(-W,.33),(-.088,.362),(.088,.362),(W,.33)])],bo=0))
    k=B.tru(k,_long_cua(B),B.hop(2.46,3.55,W-.022,.3,.205,.243))                                       # cửa thoát vỏ, rãnh tay kéo bên trái
    k=B.tru(k,B.dun([(XT-.012,.4),(XT-.012,.05),(XT+.1,.05),(XT+.1,.4)],-.075,.075))                                                       # mặt trước lõm giữa hai má
    if B.net:
        B.khe(k,X.hop(CUA[0]-.02,CUA[1]+.02,-W+.012,.12,CUA[2]-.02,CUA[3]+.02,.001),'R_toi','long',6000,.004)
        for x in(CUA[0]-.0155,CUA[1]+.0105): B.khe(k,X.hop(x,x+.005,-.2,-.09,.085,.36,.0005))
        B.khe(k,X.hop(2.45,3.56,W-.024,W-.012,.2,.25,.001),'R_toi','ranh',2000,.003)
        for v in hai([(XS,.0995),(1.46,.0995),(1.46,.104),(XS,.104)],W): B.khe(k,v)
        for v in hai(duong([(.69,-.73),(.95,-.833),(1.02,-.831),(1.105,-.79),(1.29,-.58)],.004),W): B.khe(k,v,'R_cam2')                   # gờ trong của khung tay cầm
    B.ra('khung','R_tren',k,.0045,60000)
    for x,z,r in((1.595,.225,.055),(1.16,-.86,.05)): oc(B,x,z,r)
    oc(B,2.965,.225,.055,hong=(-1,))                                                                       # bên trái chỗ này là rãnh tay kéo
def vien_cua(B):
    """Viền gờ quanh cửa thoát vỏ, nhô khỏi hông 1 mm."""
    a,b,c,d=CUA;k=B.tru(B.hop(a-.014,b+.014,-W-.011,-W+.01,c-.012,d+.004,.003),B.hop(a,b,-.3,.1,c,d+.1),B.dun([(a-.05,c-.05),(a+.03,c-.05),(a+.03,c+.004),(a-.05,c+.004)],-.3,0));B.ra('vien','R_tren',k,.003,4000)
def _nang(B,a,b,r,q,y1):
    """Rãnh nang chéo ở hông q, đáy rãnh ở |y| = y1."""
    if B.net: return X.dun(duong_tron(a,b,r),q*y1,q*.3,'y',.004)
    a,b=Vector(a),Vector(b);u=(b-a).normalized();v=Vector((-u.y,u.x));P=[]
    for c,k in((a,-1),(b,1)):
        for t in(-1,-.6,0,.6,1): q_=c+u*k*r*math.sqrt(1-t*t)+v*(t*k)*r;P.append((q_.x,q_.y))
    return H.dun(P,q*y1,q*.3)
def duong_tron(a,b,r):
    from shapely.geometry import LineString
    return LineString([a,b]).buffer(r,quad_segs=10)
DAU_HOP=[(2.72,-.165),(2.62,-.205),(2.55,-.265),(2.46,-.435),(2.295,-.81)]                              # đường chạy của dải gân trước giếng đạn
def _gieng(B):
    """Lòng ổ băng đạn, ngả NGA độ (cỡ thật)."""
    a,b=KHOP['dan']['rong'];h=KHOP['dan']['sau'];P=[(XO+CN*u-SN*v,ZO-SN*u-CN*v) for u,v in((-a,.2),(a,.2),(a,-h),(-a,-h))]
    return B.that(B.dun(P,-b,b))
def than_duoi(B):
    k=B.tru(B.dun(HOP,-W,W),_long_cua(B),_gieng(B))
    for q in(-1,1): k=B.tru(k,_nang(B,(1.555,-.545),(1.465,-.75),.042,q,W-.024),_nang(B,(2.31,-.31),(2.17,-.69),.06,q,W-.016))
    k=B.tru(k,B.dun([(2.42,-.325),(2.53,-.365),(2.51,-.42),(2.385,-.40)],-.3,-.05),B.dun([(2.42,-.325),(2.53,-.365),(2.51,-.42),(2.385,-.40)],.05,.3))   # cửa sổ chốt giữ băng
    if B.net:
        for v in hai(duong(NEP,.021),W): B.khe(k,v,tg=8000)
        for v in hai(duong([(2.375,-.44),(2.235,-.80),(2.215,-.93)],.009),W): B.khe(k,v,'R_cam2')
        for v in hai(X.pg([(2.40,-.31),(2.545,-.36),(2.52,-.435),(2.37,-.41)]),W-.05,.045): B.khe(k,v,'R_toi','so',2000,.003)
    B.ra('hop','R_nhua',k,.0045,60000)
    B.ra('gan','R_nhua',gan_nham(B,DAU_HOP,16,[(-.03,-.128),(.055,-.092),(.096,-.03),(.096,.03),(.055,.092),(-.03,.128)],.022),.0035,30000)
    B.ra('chan_gan','R_nhua',B.loft([(-.785,[(2.25,-.128),(2.352,-.092),(2.352,.092),(2.25,.128)]),(-.925,[(2.205,-.128),(2.305,-.092),(2.305,.092),(2.205,.128)])],'z',.006),.004,3000)
    k=B.dun([(1.25,-.93),(1.86,-.93),(1.84,-.985),(1.27,-.985)],-.09,.09);B.ra('tam_day','R_toi',k,.004,1500)
    B.ra('chan_ray','R_toi',B.hop(2.745,XT-.02,-.075,.075,-.175,-.13),.004,1500)
    ray_rang(B,'R_tren',2.81,XT-.005,-.165,-.235)
    B.ra('chot_bang','R_oc',B.dun([(2.425,-.337),(2.515,-.37),(2.50,-.41),(2.40,-.395)],-W+.012,-W+.05),.003,800)
    B.ra('chan_khoa','R_oc',B.dun(LAY_KHOA,-W+.01,-W-.045,vat=.008),.003,2500)
    for x,z,r in((2.95,-.045,.055),(3.425,-.045,.055),(1.755,-.855,.05),(2.745,-.09,.04),(2.095,-.35,.04),(1.925,-.74,.04)): oc(B,x,z,r)
LAY_KHOA=[(2.222,-.088),(2.30,-.088),(2.30,-.125),(2.285,-.142),(2.222,-.142)]
def nut_nha_bang(B):
    """Nút nhả băng bên trái, nằm trong cửa sổ trước ổ băng; bấm thì lún .03 vào trong (+Y về -Y)."""
    B.ra('nut','R_oc',B.dun([(2.425,-.337),(2.515,-.37),(2.50,-.41),(2.40,-.395)],W-.06,W+.016,vat=.006),.003,1200)
def lay_tha_khoa(B):
    """Lẫy thả khóa nòng bên trái; ấn thì lún .03 vào thân."""
    B.ra('lay','R_oc',B.dun(LAY_KHOA,W-.01,W+.045,vat=.008),.003,2500)
def nut_che_do(B):
    """Nút chọn chế độ bắn, riêng với lẫy an toàn. Chỉ có ở bên trái vì mặt phải trên ảnh mẫu không có; vị trí (trên cò) là chọn tạm. Trục quay: (1.26, .225)."""
    k=B.tien([(W-.02,.038),(W+.024,.038),(W+.031,.03)],(1.26,0,.225),'y',10);l=B.dun([(1.232,.243),(1.262,.262),(1.385,.238),(1.385,.214),(1.25,.19)],W-.006,W+.02,vat=.005)
    if B.net: k=B.gop(k,l);B.khe(k,X.dun(X.luc(1.26,.225,.015,30).difference(X.luc(1.26,.225,.010,30)),W+.018,W+.05,'y',.0005),co=.0018)
    else: B.ra('can','R_tren',l)
    B.ra('nut','R_tren',k,.003,3000)
def tay_cam(B):
    T=[(.10,.60,.965),(.05,.615,.95),(-.05,.60,.915),(-.14,.54,.875),(-.29,.46,.81),(-.45,.39,.757),(-.60,.34,.706),(-.80,.30,.634)]
    k=B.loft([(z,[(b,-.07),(b+.05,-.122),(f,-.122),(f+.03,-.085),(f+.03,.085),(f,.122),(b+.05,.122),(b,.07)]) for z,b,f in T],'z',.012)
    k=B.tru(k,B.dun([(.1,-.597),(.1,-1.2),(1.0,-1.2),(1.0,-.908)],-.4,.4))
    if B.net:
        P=X.pg([(.70,-.11),(.86,-.17),(.67,-.63),(.45,-.58),(.51,-.42),(.60,-.22)],.03)
        for v in hai(P,.122): B.khe(k,v,'R_cam2','mang',6000,.004)
        for v in hai(P.buffer(.004).difference(P.buffer(-.001)),.122): B.khe(k,v,tg=5000)
        for v in hai([(.455,-.655),(.60,-.705),(.592,-.735),(.447,-.685)],.122): B.khe(k,v)
        for v in hai(duong([(.44,-.65),(.61,-.709)],.005),.122): B.khe(k,v)
    B.ra('tay_cam','R_cam',k,.0045,40000)
    B.ra('gan_truoc','R_cam',gan_nham(B,[(.885,-.13),(.81,-.31),(.76,-.45),(.665,-.72)],16,[(-.03,-.118),(.03,-.09),(.055,-.02),(.055,.02),(.03,.09),(-.03,.118)],.018),.0035,26000)
    B.ra('gan_sau','R_cam',gan_nham(B,[(.562,-.10),(.46,-.28),(.39,-.44),(.345,-.575)],18,[(.04,-.08),(-.004,-.066),(-.012,-.03),(-.012,.03),(-.004,.066),(.04,.08)],.014),.0035,26000)
    B.ra('vong_co','R_cam',B.dun([(.90,-.05),(.945,-.105),(1.14,-.183),(1.515,-.188),(1.50,-.226),(1.13,-.223),(.86,-.13)],-.048,.048,vat=.008),.004,6000)
def co_(B):
    k=B.dun([(1.035,.11),(1.05,.06),(1.09,-.005),(1.115,-.065),(1.145,-.125),(1.17,-.137),(1.192,-.122),(1.172,-.07),(1.161,0),(1.175,.11)],-.03,.03,vat=.009)
    if B.net:
        for i in range(3): B.khe(k,X.hop(1.0,1.18,-.0125+i*.011,-.0095+i*.011,-.12,.07,.0005))
    B.ra('co','S',k,.003,4000)
def lay_an_toan(B):
    for q in(-1,1):
        k=B.tien([(q*(W-.02),.046),(q*(W+.026),.046),(q*(W+.034),.036)],(.93,0,.265),'y',10);l=B.dun([(.895,.297),(.95,.29),(.965,.24),(.80,.186),(.757,.168),(.745,.187)],q*(W-.006),q*(W+.021),vat=.005)
        if B.net: k=B.gop(k,l);B.khe(k,X.dun(X.luc(.93,.265,.02,45).difference(X.luc(.93,.265,.0145,45)),q*(W+.02),q*(W+.05),'y',.0005),co=.0018);B.khe(k,X.dun(X.luc(.93,.265,.007,45),q*(W+.02),q*(W+.05),'y',.0005),co=.0018,tg=300)
        else: B.ra('can','R_tren',l)
        B.ra('lay','R_tren',k,.003,4000)
def khoa_nong(B):
    k=B.gop(B.hop(2.16,2.68,-.05,.085,.04,.115,.008),B.hop(2.16,2.68,.0,.085,.11,.235,.008))
    if B.net: B.khe(k,X.hop(2.1,2.7,-.1,.02,.110,.1145,.0005));B.khe(k,X.hop(2.5,2.506,-.1,.1,0,.3,.0005))
    B.ra('khoa','S',k,.004,6000)
def can_len_dan(B):
    k=B.gop(B.hop(3.33,3.50,W-.018,W+.022,.208,.24,.004),B.dun([(3.40,.245),(3.49,.245),(3.50,.20),(3.45,.17),(3.38,.17),(3.375,.21)],W+.016,W+.052,vat=.008),B.hop(3.395,3.47,W+.04,W+.115,.176,.236,.012))
    if B.net:
        for i in range(4): B.khe(k,X.hop(3.3,3.6,W+.064+i*.012,W+.068+i*.012,.1,.3,.0005))
    B.ra('tay_keo','S',k,.003,6000)
def nong(B):
    B.ra('nong','S',B.tien([(XT-.10,.073),(3.885,.073)]),.004,5000)
    if B.net:
        r,L=khop.CO_NONG[LOP];k=X.tien([(4.0-L,r-.003),(3.89,r),(3.995,r),(4.0,r-.004)],bo=.002,trong=[(3.965,r*.5+.004),(4.1,r*.5+.004)]);k=B.that(k);B.ra('co','S',k,.003,9000)
        for i in range(5): B.khe(k,B.vanh(3.9+i*.018,3.905+i*.018,.09,.06),co=.0018)
        B.ra('long','D',B.that(X.tien([(3.9,r*.5+.004),(3.966,r*.5+.004)],bo=.001)),.003,600)
        B.ra('vanh','R_toi',B.tien([(XT-.03,.09),(XT+.003,.09)]),.003,1200)
    else: khop.co_nong(4.0,LOP);B.ra('vanh','R_toi',B.tien([(XT-.03,.09),(XT+.003,.09)],n=12))
def _dz(ten): return 0. if ten in('de_bang','nong') else DZ
def than_sung(co):
    for ten,f in THAN.items(): B=Nhe(dz=_dz(ten));bo(ten);[g(B) for g in f]
    bo('ray');khop.ray(.62,3.57,ZR,'R_tren')
THAN=dict(de_bang=[de_bang],than_tren=[than_tren,vien_cua],khoa_nong=[khoa_nong],can_len_dan=[can_len_dan],than_duoi=[than_duoi],tay_cam=[tay_cam],co=[co_],lay_an_toan=[lay_an_toan],nut_che_do=[nut_che_do],nut_nha_bang=[nut_nha_bang],lay_tha_khoa=[lay_tha_khoa],nong=[nong])

# ---------------- báng: gốc ở tâm mặt sau đế báng, báng mọc về -X, chốt cắm ở +X ----------------
def gan(w,L,dx=0.,dz=0.):
    """Đổi điểm đọc ở mép gần trên ảnh đã nắn (mặt phẳng y = 0) về tọa độ thật của mặt hông y = -w, rồi dời theo (dx, dz)."""
    return [(x+.781*w+dx,z+.357*w+dz) for x,z in L]
def _chot(B,x0,z,x1=.13):
    """Chốt cắm vuông có lỗ thuôn ở đầu, nằm trong đế báng."""
    k=B.hop(x0,x1,-.062,.062,z-.082,z+.082,.012)
    if B.net: B.khe(k,X.dun(duong_tron((0,z-.032),(0,z+.032),.026),x1-.02,x1+.02,'x',.0005),tg=600)
    B.ra('chot','R_nhua',k,.0035,2500)
def _mc(zt,zb,w,vt,vb,ft=.6,fb=.6):
    """Mặt cắt tám cạnh (y, z): vát trên vt, vát dưới vb."""
    return [(-w*ft,zt),(-w,zt-vt),(-w,zb+vb),(-w*fb,zb),(w*fb,zb),(w,zb+vb),(w,zt-vt),(w*ft,zt)]
def bang_gap(B):
    X_,Z=.15,-.04;w=.09;q=lambda L,v=w:gan(v,L,X_,Z)
    k=B.loft([(X_-.27,_mc(Z+.25,Z-.24,.13,.06,.06,.75,.75)),(X_-.15,_mc(Z+.25,Z-.19,.13,.06,.06,.75,.75))],bo=.006)
    B.ra('tam_truoc','R_nhua',k,.004,9000);_chot(B,X_-.2,Z)
    for i,(a,b) in enumerate(((-.24,-.135),(-.128,.118),(.125,.24))):
        k=B.tien([(Z+a,.068),(Z+a+.008,.076),(Z+b-.008,.076),(Z+b,.068)],(X_-.265,-.125,0),'z',10)
        if B.net and i==2: B.khe(k,B.vanh(Z+b-.03,Z+b+.03,.04,.033,(X_-.265,-.125,0),'z'),tg=600)
        B.ra(f'mat{i}','R_nhua',k,.0035,5000)
    k=B.dun(q([(-2.24,.04),(-.9,.03),(-.75,.06),(-.55,.13),(-.44,.16),(-.33,.16),(-.33,-.255),(-.6,-.245),(-.78,-.24),(-.9,-.29),(-2.0,-.66),(-2.1,-.72),(-2.24,-.72)]),-w,w,vat=.014)
    n=lambda x,zs,zt:(x+.07+X_,[(-w,zs+.02+Z),(-.05,zt+Z),(.05,zt+Z),(w,zs+.02+Z)])
    k=B.gop(k,B.loft([n(-2.24,.035,.112),n(-.9,.025,.112),n(-.75,.055,.135),n(-.55,.125,.20),n(-.40,.155,.235)],bo=0))
    k=B.tru(k,B.dun(q([(-2.19,-.05),(-2.15,-.05),(-2.13,-.12),(-1.98,-.12),(-1.93,-.05),(-1.45,-.04),(-1.42,-.09),(-1.56,-.44),(-1.93,-.57),(-2.02,-.52),(-2.14,-.52),(-2.16,-.60),(-2.19,-.60)]),-.4,.4),
            B.dun(q([(-1.35,-.04),(-.97,-.04),(-.95,-.07),(-.95,-.18),(-1.0,-.21),(-1.36,-.34),(-1.45,-.28)]),-.4,.4))
    for s in(-1,1): k=B.tru(k,B.dun(q([(-.90,-.05),(-.68,.0),(-.61,-.02),(-.61,-.17),(-.80,-.18),(-.90,-.21)]),s*(w-.028),s*.3))
    if B.net:
        for x,z,r in((-.82,-.1,.024),(-2.09,-.085,.02),(-2.09,-.56,.02)):
            for v in hai(X.tron(*q([(x,z)])[0],r),w,.06): B.khe(k,v,tg=500)
        for v in hai(duong(q([(-.50,.10),(-.50,-.20)]),.005),w): B.khe(k,v)
    B.ra('khung','R_nhua',k,.0045,60000)
    B.ra('noi','R_nhua',B.hop(X_-.40,X_-.27,-.125,-.03,Z-.12,Z+.11,.01),.004,2500)
    _dem(B,q([(-2.38,.0),(-2.33,.07),(-2.22,.07),(-2.22,-.74),(-2.35,-.74),(-2.38,-.70),(-2.36,-.3)],.12),.12)
def _dem(B,P,w):
    """Đệm vai cao su có gân ngang mặt sau."""
    k=B.dun(P,-w,w,vat=.03)
    if B.net:
        z0,z1=min(p[1] for p in P),max(p[1] for p in P);x=max(p[0] for p in P)
        for i in range(1,12): z=z0+(z1-z0)*i/12;B.khe(k,X.hop(x-.6,x-.06,-w+.035,w-.035,z-.004,z+.004,.0005),'R_toi')
    B.ra('dem','R_dem',k,.004,14000)
def bang_rut(B):
    X_,Z=.07,.06;q=lambda L,v:gan(v,L,X_,Z);t=lambda x:x+X_
    m=[(-.08,Z+.10),(-.15,Z+.03),(-.15,Z-.17),(-.09,Z-.26),(.09,Z-.26),(.15,Z-.17),(.15,Z+.03),(.08,Z+.10)]
    k=B.loft([(t(-.22),m),(t(-.07),m)],bo=.006);k=B.tru(k,B.tien([(-.3,.032),(.3,.032)],(t(-.145),0,Z-.19),'y',8));B.ra('khoi','R_nhua',k,.004,9000);_chot(B,t(-.1),Z-.06,.105)
    k=B.tien([(t(-1.35),.11),(t(-.345),.11),(t(-.335),.125),(t(-.20),.125)],(0,0,Z-.04))
    if B.net:
        for x in(-.47,-.36): B.khe(k,X.hop(t(x),t(x)+.005,-.3,.3,-.3,.4,.0005))
    B.ra('ong','R_tren',k,.004,9000)
    m=[(-.06,Z+.095),(-.13,Z+.046),(-.13,Z-.06),(-.10,Z-.16),(.10,Z-.16),(.13,Z-.06),(.13,Z+.046),(.06,Z+.095)]
    k=B.loft([(t(-1.95),m),(t(-.79),m),(t(-.72),[(y*.92,z) for y,z in m])],bo=.006)
    for x in(-1.72,-1.05):
        for s in(-1,1): k=B.tru(k,B.hop(t(x)-.095,t(x)+.095,s*.10,s*.3,Z-.055,Z-.021))
    k2=B.dun(q([(-2.0,-.15),(-.74,-.15),(-.74,-.22),(-.80,-.28),(-.98,-.27),(-1.72,-.73),(-1.78,-.82),(-1.9,-.84),(-2.0,-.84)],.055),-.055,.055,vat=.01)
    k2=B.tru(k2,B.dun(q([(-1.84,-.32),(-1.72,-.20),(-1.36,-.20),(-1.32,-.30),(-1.38,-.39),(-1.73,-.63),(-1.84,-.62)],.055),-.4,.4),B.dun(q([(-1.68,-.62),(-1.62,-.625),(-1.47,-.53),(-1.48,-.50),(-1.53,-.495)],.055),-.4,.4))
    for s in(-1,1): k2=B.tru(k2,B.dun(q([(-1.22,-.22),(-1.05,-.22),(-1.22,-.34)],.055),s*.03,s*.3))
    k=B.gop(k,k2)
    if B.net:
        for v in hai(X.pg(X.chu_nhat(t(-1.83),t(-.94),Z-.066,Z-.010)).difference(X.chu_nhat(t(-1.824),t(-.946),Z-.060,Z-.016)),.13): B.khe(k,v)
        for x,z in((-.83,-.22),(-1.82,-.26)):
            for v in hai(X.tron(*q([(x,z)],.055)[0],.022),.055): B.khe(k,v,tg=500)
    B.ra('bang','R_nhua',k,.0045,60000)
    B.ra('can','R_tren',B.dun(q([(-1.68,-.29),(-1.63,-.33),(-1.33,-.25),(-1.27,-.27),(-1.26,-.16),(-1.45,-.15)],.05),-.07,.07,vat=.008),.004,4000)
    _dem(B,q([(-2.17,-.08),(-2.12,.03),(-2.06,.06),(-1.99,.06),(-2.0,-.1),(-1.92,-.85),(-2.03,-.86),(-2.08,-.8)],.15),.15)
def bang_co_dinh(B):
    X_,Z=.08,.095;q=lambda L,v:gan(v,L,X_,Z);t=lambda x:x+X_
    m=[(-.08,Z+.06),(-.155,Z-.01),(-.155,Z-.19),(-.09,Z-.27),(.09,Z-.27),(.155,Z-.19),(.155,Z-.01),(.08,Z+.06)]
    k=B.loft([(t(-.30),m),(t(-.08),m)],bo=.006);k=B.tru(k,B.tien([(-.3,.032),(.3,.032)],(t(-.19),0,Z-.205),'y',8));B.ra('khoi','R_nhua',k,.004,9000);_chot(B,t(-.1),Z-.095,.105)
    m=[(-.06,Z+.07),(-.145,Z+.01),(-.145,Z-.09),(-.10,Z-.17),(.10,Z-.17),(.145,Z-.09),(.145,Z+.01),(.06,Z+.07)]
    k=B.loft([(t(-1.42),[(y*.8,z-.02) for y,z in m]),(t(-1.33),m),(t(-.29),m)],bo=.006)
    k2=B.dun(q([(-1.88,.0),(-1.8,.05),(-1.70,.05),(-1.55,-.04),(-1.42,-.17),(-.62,-.20),(-.5,-.21),(-.5,-.27),(-.62,-.33),(-1.15,-.43),(-1.27,-.56),(-1.27,-.63),(-1.46,-.81),(-1.85,-.83)],.11),-.11,.11,vat=.014)
    k2=B.tru(k2,B.dun(q([(-1.77,.0),(-1.73,.03),(-1.66,.01),(-1.53,-.10),(-1.55,-.15),(-1.62,-.14)],.11),-.4,.4),B.dun(q([(-1.52,-.79),(-1.47,-.78),(-1.35,-.66),(-1.39,-.65)],.11),-.4,.4))
    for s in(-1,1): k2=B.tru(k2,B.dun(q([(-1.6,-.29),(-1.34,-.29),(-1.3,-.34),(-1.33,-.42),(-1.58,-.66),(-1.66,-.68),(-1.72,-.65),(-1.73,-.42)],.11),s*.08,s*.3))
    k=B.gop(k,k2)
    if B.net:
        B.khe(k,X.hop(t(-.305),t(-.30),-.3,.3,-.5,.4,.0005))
        for v in hai(duong(q([(-1.15,-.22),(-.70,-.235),(-.66,-.27),(-1.12,-.36)],.11),.005),.11): B.khe(k,v)
    B.ra('bang','R_nhua',k,.0045,60000)
    for x,z,r in((-1.75,-.28,.055),(-.69,-.28,.04)): oc(B,*q([(x,z)],.11)[0],r,.11)
    a,b=q([(-1.48,-.50)],.11)[0];c,n=math.cos(math.radians(44)),math.sin(math.radians(44))
    B.ra('thanh','R_tren',B.dun([(a+u*c-v*n,b+u*n+v*c) for u,v in((-.2,-.018),(.2,-.018),(.2,.018),(-.2,.018))],-.098,.098),.004,2000)
    a,b=q([(-.80,-.39)],.05)[0];B.ra('lay','R_nhua',B.dun([(a-.055,b+.06),(a+.055,b+.06),(a+.045,b-.045),(a-.045,b-.045)],-.05,.05,vat=.008),.004,2000)
    _dem(B,q([(-1.98,-.1),(-1.95,.0),(-1.88,.06),(-1.81,.06),(-1.84,-.1),(-1.78,-.82),(-1.87,-.84),(-1.92,-.78)],.15),.15)
# ---------------- băng đạn: gốc ở miệng ổ, phần cắm lên +Z ----------------
def _mb(z,k=1.,ky=None):
    """Mặt cắt ngang vỏ băng ở cao z, phóng k theo chiều sâu, ky theo bề dày."""
    ky=ky or k;return (z,[(a*k,b*ky) for a,b in((-.125,-.055),(-.10,-.092),(.08,-.092),(.125,-.045),(.125,.045),(.08,.092),(-.10,.092),(-.125,.055))])
def _than_bang(B,z1):
    """Vỏ băng: miệng nghiêng, lá đẩy đạn, khuyết chốt, nếp vai."""
    k=B.loft([_mb(SAU-.01,.93),_mb(SAU-.06),_mb(z1)],'z',.006)
    k=B.tru(k,B.dun([(.0,SAU+.02),(.07,SAU-.05),(.2,SAU-.075),(.2,SAU+.02)],-.3,.3),B.hop(.03,.2,-.11,-.055,SAU-.395,SAU-.335))
    if B.net:
        for v in hai(duong([(-.13,SAU-.17),(-.02,SAU-.17),(.045,SAU-.10),(.13,SAU-.10)],.005),.092): B.khe(k,v,'R_cam2')
        B.khe(k,X.hop(.02,.13,-.095,-.05,SAU-.40,SAU-.33,.0005),'R_toi')
    B.ra('vo','R_nhua',k,.004,24000)
    B.ra('la_day','R_toi',B.hop(-.095,.055,-.045,.045,SAU-.04,SAU+.018,.006),.003,1500)
    B.ra('dan','C',B.tien([(-.06,.042),(.075,.042),(.10,.030),(.115,.014)],(0,0,SAU-.045),n=8),.003,2500)
def bang_17(B):
    _than_bang(B,-.03);k=B.loft([_mb(.004,1.05),_mb(-.012,1.18,1.2),_mb(-.17,1.24,1.25),_mb(-.2,1.12,1.1)],'z',.008);k=B.tru(k,B.dun([(-.3,-.05),(-.156,-.10),(-.01,-.2),(.02,-.4),(-.3,-.4)],-.4,.4))
    if B.net: B.khe(k,X.hop(-.3,.3,-.3,.3,-.021,-.017,.0005))
    B.ra('de','R_nhua',k,.004,9000)
def bang_33(B):
    L=-.01;_than_bang(B,L-.05);k=B.loft([_mb(L+.02,1.04),_mb(L,1.13,1.15),_mb(L-.65,1.13,1.15)],'z',.006)
    if B.net:
        for i in range(8):
            for v in hai(X.chu_nhat(-.15,-.075,L-.10-i*.05-.004,L-.10-i*.05+.004),.1): B.khe(k,v)
        P=X.pg([(-.055,L-.64),(-.055,L-.54),(.055,L-.54),(.055,L-.64)],.012)
        for v in hai(P.difference(P.buffer(-.007)),.106): B.khe(k,v)
        for v in hai(X.chu_nhat(-.03,.03,L-.60,L-.592),.106): B.khe(k,v)
    B.ra('ao','R_nhua',k,.004,24000)
    B.ra('de','R_nhua',B.loft([_mb(L-.64,1.2,1.24),_mb(L-.71,1.2,1.24),_mb(L-.735,1.05,1.05)],'z',.008),.004,5000)
    B.ra('gan','R_nhua',gan_nham(B,[(.12,L-.07),(.12,L-.48)],11,[(-.02,-.088),(.02,-.06),(.03,-.02),(.03,.02),(.02,.06),(-.02,.088)],.016),.0035,16000)
def bang_trong(B):
    """Trống đạn: cổ ngả theo ổ, trống tròn mười hai cạnh có trục song song nòng nên xoay ngược lại NGA độ."""
    L=-.07;_than_bang(B,L-.10);B.ra('co','R_nhua',B.loft([_mb(L+.02,1.06),_mb(L,1.25,1.3),_mb(L-.08,1.3,1.35)],'z',.006),.004,5000)
    C=Net(1.09,THAT,True) if B.net else Nhe(1.09,THAT);xc,zc=.07,L-.42;n=lambda ten,ch,k,co=.0045,tg=20000:C.ra(ten,ch,C.nga(k,-NGA),co,tg)
    k=C.tien([(xc-.24,.32),(xc-.205,.36),(xc+.125,.36),(xc+.19,.31)],(0,0,zc))
    k=C.gop(k,C.dun([(xc-.235,zc+.2),(xc-.235,zc+.35),(xc-.20,zc+.395),(xc+.12,zc+.395),(xc+.15,zc+.35),(xc+.15,zc+.2)],-.17,.17),C.dun([(xc-.235,zc-.2),(xc-.235,zc-.35),(xc-.20,zc-.395),(xc+.12,zc-.395),(xc+.15,zc-.35),(xc+.15,zc-.2)],-.17,.17))
    if B.net:
        r=lambda x:X.S(lambda a,b,c_,x=x:X.np.maximum(X.np.abs(a-X.F(x))-X.F(.004),X.np.abs(c_-X.F(zc))-X.F(.33)),[x-.01,-.5,zc-.5],[x+.01,.5,zc+.5])
        for x in(xc-.10,xc+.04): v=PN.vet(k,r(x));n('khe','D',v,.003,3000)
        for a,b in((.262,.25),(.17,.162)): n('vong','D',PN.vet(k,_ong_dac(xc+.1,xc+.3,a,b,zc)),.003,2500)
        for y in(-.12,.12):
            for z in(-.37,.37): n('lo','D',PN.vet(k,X.hop(xc+.08,xc+.2,y-.03,y+.03,zc+z-.018,zc+z+.018,.004)),.003,600)
    n('trong','R_nhua',k,.0045,50000)
    n('nap','R_tren',C.tien([(xc+.15,.20),(xc+.20,.20),(xc+.21,.185)],(0,0,zc)),.004,5000);n('num','S',C.tien([(xc+.19,.075),(xc+.225,.075),(xc+.235,.06)],(0,0,zc),n=8),.003,2500)
def _ong_dac(x1,x2,r1,r2,zc):
    np=X.np
    def f(x,y,z): r=np.sqrt(y*y+(z-X.F(zc))**2);return np.maximum(np.maximum(r-X.F(r1),X.F(r2)-r),np.abs(x-X.F((x1+x2)/2))-X.F((x2-x1)/2))
    return X.S(f,[x1,-r1,zc-r1],[x2,r1,zc+r1])
# ---------------- ốp trước có ray: gốc ở tâm nòng trên mặt trước thân, mọc ra +X; mang theo nòng dài ----------------
def op_ray(B):
    x1=2.2;c=ZR/KZ/CO['op']-.312;rr=khop.RAY_R/KY/CO['op']
    m=lambda k:[(-.10*k,c+.216*k),(-.16*k,c+.067*k),(-.16*k,c-.113*k),(-.10*k,c-.205*k),(.10*k,c-.205*k),(.16*k,c-.113*k),(.16*k,c+.067*k),(.10*k,c+.216*k)]
    k=B.tru(B.loft([(-.004,m(1)),(x1,m(1))],bo=.004),B.loft([(-.1,m(.84)),(x1+.1,m(.84))],bo=.004),B.tien([(-.1,.096),(.42,.096)],n=12))
    for i in range(4):
        x=.71+i*.39
        for z,dx in((.15,.03),(-.025,0)): k=B.tru(k,B.dun(H.cham([(x+dx-.15,c+z-.03),(x+dx+.15,c+z-.03),(x+dx+.15,c+z+.03),(x+dx-.15,c+z+.03)],.02 if not B.net and dx else 0),-.4,.4,bo=(.026 if dx else .01) if B.net else 0))
    k=B.tru(k,B.hop(-.06,.36,-.4,.4,c-.043,c+.087))
    if B.net:
        for v in hai(duong([(-.01,c+.105),(.42,c+.105),(.47,c+.06),(.47,c-.15),(.43,c-.19)],.005),.14,.06): B.khe(k,v)
        for i in range(4):
            for s in(-1,1): B.khe(k,X.dun(duong_tron((.71+i*.39-.12,s*.128),(.71+i*.39+.12,s*.128),.012),c-.22,c-.12,'z',.0005))
    B.ra('op','R_tren',k,.0045,60000)
    B.ra('chan_ray','R_tren',B.hop(.08,x1-.01,-.07,.07,c+.19,c+.262),.004,3000)
    ray_rang(B,'R_tren',.08,x1,c+.24,c+.312,rr,.1/1.1,.052/1.1,.03)
    ray_rang(B,'R_tren',x1-1.09,x1,c-.18,c-.28,rr,.1/1.1,.052/1.1,.03)
    k=B.tru(B.tien([(.40,.078),(1.2,.078),(1.21,.07),(x1-.04,.07),(x1-.03,.062)]),B.tien([(x1-.12,.036),(x1+.1,.036)],n=8))                         # nòng dài trong lòng ốp
    B.ra('nong','S',k,.004,9000);B.ra('long','D',B.tien([(x1-.2,.04),(x1-.115,.04)],n=8),.004,500)
    for q in(-1,1): B.ra('ma','R_tren',B.hop(-.002,.40,min(q*.106,q*.136),max(q*.106,q*.136),c-.07,c+.115),.004,2000)            # má trong lấp khe sau
# ---------------- đầu nòng: gốc ở tâm miệng nòng ----------------
def dau_tron(B):
    r=khop.CO_NONG[LOP][0];k=B.tru(B.tien([(-.112,r+.014),(-.104,r+.02),(.012,r+.02),(.024,r+.01)]),B.tien([(-.2,r-khop.LAN),(.002,r-khop.LAN),(.004,r*.6),(.1,r*.6)]))
    if B.net:
        for i in range(20):
            a=2*math.pi*i/20;c,n=math.cos(a),math.sin(a);B.khe(k,X.S(lambda x,y,z,c=c,n=n:X.np.maximum(X.np.maximum(X.np.abs(y*X.F(c)+z*X.F(n))-X.F(.003),X.np.abs(x+X.F(.045))-X.F(.045)),z*X.F(-c)+y*X.F(n)),[-.095,-.11,-.11],[.002,.11,.11]),co=.002,tg=250)
    B.ra('vong','S',k,.003,9000)
def dau_vuong(B):
    """Giảm thanh vuông: lòng nòng lệch lên trên."""
    s=lambda d:[(-.085+d,.14-d),(-.13+d,.066),(-.13+d,-.164),(-.075+d,-.24+d),(.075-d,-.24+d),(.13-d,-.164),(.13-d,.066),(.085-d,.14-d)];a=-.115
    B.ra('vong','S',B.tien([(a,.095),(a+.01,.102),(a+.09,.102)]),.003,3000)
    k=B.loft([(a+.06,s(.012)),(a+.075,s(.006)),(a+.57,s(.006)),(a+.575,s(0)),(a+1.80,s(0)),(a+1.83,s(.022))],bo=.004)
    k=B.tru(k,B.tien([(a+1.75,.052),(a+2,.052)],n=10))
    if B.net:
        for i in range(3):
            x=a+.19+i*.085
            for v in hai([(x-.045,-.165),(x-.035,-.165),(x+.055,.065),(x+.045,.065)],.124): B.khe(k,v)
        B.khe(k,X.hop(a+.572,a+.577,-.3,.3,-.3,.3,.0005));B.khe(k,X.tien([(a+1.8,.018),(a+1.9,.018)],(0,0,-.12),bo=0));B.khe(k,X.hop(a+1.7,a+1.79,-.05,.05,-.05,.05),'R_toi')
        for v in hai(X.tron(a+.115,-.13,.014),.122): B.khe(k,v,tg=400)
    B.ra('than','R_tren',k,.0045,40000)
# ---------------- thước ngắm gập: gốc ở giữa đế trên mặt ray ----------------
def _de_thuoc(B):
    x,z=-.15,-.09
    k=B.gop(B.dun([(x-.02,z+.085),(x-.02,z+.14),(x+.04,z+.205),(x+.28,z+.21),(x+.33,z+.16),(x+.33,z+.085)],-.115,.115),B.dun([(x-.0,z-.005),(x-.02,z+.03),(x-.02,z+.12),(x+.33,z+.12),(x+.33,z+.03),(x+.31,z-.005)],-.15,.15))
    k=B.tru(k,B.hop(x-.1,x+.4,-.132,.132,z-.1,z+.08))
    if B.net:
        for v in hai(X.tron(x+.27,z+.15,.013),.115): B.khe(k,v,tg=400)
    B.ra('de','R_tren',k,.0035,12000)
    k=B.tien([(-.178,.045),(-.17,.056),(.158,.056),(.166,.045)],(x+.17,0,z+.045),'y',8)
    if B.net: B.khe(k,X.dun(X.luc(x+.17,z+.045,.022),-.19,-.16,'y',.0005),tg=400,co=.0018)
    B.ra('vit','R_oc',k,.003,2500)
    B.ra('truc','R_tren',B.tien([(-.138,.05),(-.132,.057),(.132,.057),(.138,.05)],(x+.02,0,z+.145),'y',8),.003,2500)
def _la(B,ten,ch,P,day,gap,co_lo=0):
    """Lá thước theo biên dạng (y, h), h tính từ trục gập: dựng đứng hoặc gập nằm trên đế."""
    x,z=-.13,.055
    if gap: k=B.dun([(x+h,y) for y,h in P],z+.066,z+.066+day,'z',vat=.006)
    else: k=B.dun([(y,z+h) for y,h in P],x-day/2+.02,x+day/2+.02,'x',vat=.006)
    B.ra(ten,ch,k,.003,9000)
LA_SAU=[(-.13,-0),(-.13,.325),(-.102,.365),(-.062,.355),(-.056,.215),(.056,.215),(.062,.355),(.102,.375),(.13,.325),(.13,-0)]
LA_TRUOC=[(-.119,0),(-.141,.235),(-.13,.325),(-.096,.345),(-.068,.325),(-.085,.255),(-.051,.195),(.051,.195),(.085,.255),(.068,.325),(.096,.345),(.13,.325),(.141,.235),(.119,0)]
def _thuoc(B,sau,gap):
    _de_thuoc(B);_la(B,'la','R_tren',LA_SAU if sau else LA_TRUOC,.085,gap);x,z=-.13,.055;h=.28 if sau else .30
    if sau:
        r=.052;v=lambda t0,t1,tam,tr:B.tru(B.tien([(t0,r),(t1,r)],tam,tr,10),B.tien([(t0-.1,.02),(t1+.1,.02)],tam,tr,8))
        B.ra('lo_ngam','S',v(z+.085,z+.115,(x+h,0,0),'z') if gap else v(x+.005,x+.035,(0,0,z+h),'x'),.0025,4000)
        n=B.tien([(-.17,.048),(-.16,.058),(-.10,.058)],(x+.2,0,z+.108) if gap else (x+.02,0,z+.2),'y',8);B.ra('num','R_oc',n,.003,2500)
    else: B.ra('dinh','S',B.tien([(x+.18,.013),(x+h,.011)],(0,0,z+.108),'x',6) if gap else B.tien([(z+.18,.013),(z+h,.011)],(x+.02,0,0),'z',6),.0025,800)
HINH=dict(bang=dict(gap=(bang_gap,CO['gap'],TL),rut=(bang_rut,CO['rut'],TL),co_dinh=(bang_co_dinh,CO['co_dinh'],TL)),dan={'17':(bang_17,1.,TLB),'33':(bang_33,1.,TLB),'trong':(bang_trong,1.,TLB)},
          op=dict(ray=(op_ray,CO['op'],TL)),dau=dict(tron=(dau_tron,1.,THAT),vuong=(dau_vuong,1.,TL)),
          thuocsau=dict(dung=(lambda B:_thuoc(B,1,0),CO['thuoc'],THAT),gap=(lambda B:_thuoc(B,1,1),CO['thuoc'],THAT)),thuoctruoc=dict(dung=(lambda B:_thuoc(B,0,0),CO['thuoc'],THAT),gap=(lambda B:_thuoc(B,0,1),CO['thuoc'],THAT)))
def _nhe(f,k,tl): return lambda: f(Nhe(k,tl))
def _net(f,k,tl): return lambda: f(Net(k,tl))
PK={c:{l:_nhe(*v) for l,v in ms.items()} for c,ms in HINH.items()}
NET={t:(lambda t,f:lambda:[g(Net(dz=_dz(t))) for g in f])(t,f) for t,f in THAN.items()}
NET.update({f'{c}_{l}':_net(*v) for c,ms in HINH.items() for l,v in ms.items()})

CAU_HINH={'mac_dinh':[],
 'cac_bin':['bang_rut','op_ray','dan_33','kinh_phan_xa','thuocsau_gap','thuoctruoc_gap'],
 'giam_thanh':['bang_co_dinh','dan_trong','dau_vuong','kinh_holo','thuocsau_gap','thuoctruoc_gap'],
 'giam_thanh_tron':['dan_33','dau_giam_thanh','kinh_phan_xa','thuocsau_gap','thuoctruoc_gap'],
 'ham_giat':['bang_rut','dau_ham_giat'],
 'tam_xa':['bang_co_dinh','op_ray','dan_33','kinh_lang_kinh','thuocsau_gap','thuoctruoc_gap']}
TEN_CAU_HINH=dict(cac_bin='Các-bin: ốp ray, nòng dài',giam_thanh='Giảm thanh vuông, trống đạn',giam_thanh_tron='Giảm thanh tròn, băng 33',ham_giat='Hãm giật, báng rút',tam_xa='Tầm xa: kính 4x')
TEN_MON=dict(bang_gap='Báng gập',bang_rut='Báng rút',bang_co_dinh='Báng cố định',dan_17='Băng 17 viên',dan_33='Băng 33 viên',dan_trong='Trống đạn',op_ray='Ốp ray, nòng dài',dau_tron='Vòng che ren',dau_vuong='Giảm thanh vuông',
 thuocsau_dung='Thước sau, dựng',thuocsau_gap='Thước sau, gập',thuoctruoc_dung='Thước trước, dựng',thuoctruoc_gap='Thước trước, gập')
THAO=dict(de_bang=(-.35,0,0),than_duoi=(.1,0,-.7),tay_cam=(-.3,0,-.3),co=(.1,0,-.35),lay_an_toan=(0,-.35,-.1),nut_che_do=(0,.4,.05),nut_nha_bang=(.1,.4,-.7),lay_tha_khoa=(.1,.4,-.7),khoa_nong=(0,0,.62),can_len_dan=(0,.5,.3),ray=(0,0,.25),
          nong=(.4,0,0),bang=(-.7,0,0),dan=(-.35,0,-1.35),op=(1.0,0,0),dau=(.8,0,0),thuocsau=(0,0,.5),thuoctruoc=(0,0,.5),kinh=(0,0,.6))
MO=dict(khoa_nong=(-.42,0,0),can_len_dan=(-.42,0,0),dan=(-.37,0,-1.02))
# Máy ảnh của ảnh mẫu (1344 x 756), gần như chiếu song song. Mốc a: tâm miệng nòng, b: tâm đuôi đế báng.
ANH_MAU=dict(co=(1344,756),yaw=34,pitch=19,xa=100.0,nhin=(2.0,0,0),a=(4.0,0,0),b=D3(0,0,ZDB),pa=(864.2,422.6),pb=(455.0,306.0),luoi=(-.2,4.2,-1.9,.8),
             den=((2.0,0,0),5.0),vung_than=(440,280,880,510))
MOC=[((4.0,0,0),(864.2,421.7),'tâm miệng nòng'),(D3(1.595,-.15,.225,DZ),(605.2,344.4),'ốc trên sau'),(D3(2.965,-.15,.225,DZ),(745.3,374.7),'ốc trên trước'),(D3(3.425,-.15,-.045,DZ),(793.1,418.3),'ốc dưới trước'),
     (D3(1.16,-.15,-.86,DZ),(560.8,468.9),'ốc chân nhánh chéo'),(D3(1.755,-.15,-.855,DZ),(621.1,482.4),'ốc đáy hộp'),(D3(2.095,-.15,-.35,DZ),(656.1,426.5),'ốc giữa hộp')]
def _neo(mount,lx,lz,k,px): p=DIEM[mount];p=p[0] if isinstance(p[0],tuple) else p;return ((p[0]+lx*k,0,p[2]+lz*k*KZ),px)
BAY={'bang_gap':_neo('Mount_Stock',.15,-.04,.9,(373,188)),'bang_rut':_neo('Mount_Stock',.07,.06,.95,(300,308)),'bang_co_dinh':_neo('Mount_Stock',.08,.095,.95,(255,445)),
 'dan_17':((2.42-.05*SN,0,-.05*CN),(345,518)),'dan_33':((2.42-.05*SN,0,-.05*CN),(440,537)),'dan_trong':((2.42-.05*SN,0,-.05*CN),(545,512)),'op_ray':_neo('Mount_Handguard',2.2,ZR/KZ/1.1-.312,1.1,(1280,285)),
 'dau_vuong':((5.715,0,0),(1207,360)),
 'dau_giam_thanh':((3.88,0,0),(985,408)),'dau_ham_giat':((3.88,0,0),(944,481)),'kinh_holo':((2.21,0,ZR),(505,189)),'kinh_phan_xa':((2.21,0,ZR),(664,217)),      # đồ dùng chung, bày cho đủ như ảnh
 'thuocsau_dung':_neo('Mount_SightRear',-.15,-.09,.8,(770,240)),'thuoctruoc_dung':_neo('Mount_SightFront',-.15,-.09,.8,(855,257))}

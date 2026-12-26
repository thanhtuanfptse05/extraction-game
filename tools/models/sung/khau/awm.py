"""Khẩu 17: AWM (tên làm việc; tên trong game đặt sau). Súng bắn tỉa lên đạn tay, thân máy thép, khung báng nhựa, băng đạn rời.
Lượt 3 (26/12/2026): dựng lại hình kiểu mặt vát theo từng cụm phóng to của ảnh mẫu, chi tiết mảnh in từ bản nét (NET), theo chuẩn khớp
(khung mục 7, khop.py). Mỗi bộ phận viết một lần với bộ dựng B: B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/17-awm.png (1344 x 756). Góc máy và số đo dáng giữ từ lượt 1 (đọc trên lưới, chồng bóng dáng).
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y. Cỡ theo súng thật: dài thân máy và nòng 1.230 mm tính từ đuôi chụp khóa nòng.

Nguồn số:
- Thân máy, nòng, khóa nòng, đáy (vòng cò, hộp băng đạn, thanh trước): phần BASE của ảnh, đo trên lưới của máy ảnh ANH_MAU.
- Ba khung báng: dáng từ ảnh, đặt đều một tỉ lệ cho vừa thân máy. Khung đen gồm cả tay cầm và báng gập.
- Băng 5 và 10 viên: dáng từ ảnh, rộng theo thân máy. Hãm giật hai buồng: dáng từ ảnh, cỡ theo đồ thật (dài 95 mm, ngang 30 mm).
- Bề dày ngang (trục Y) là số ước theo súng thật cùng loại; một ảnh ba phần tư không cho số đó.

Chuẩn khớp của khẩu này:
- Ray chuẩn liền thân máy (súng thật có ray), Mount_Optic ở giữa ray. Không có thước ngắm cơ.
- Khung báng ôm thân máy và đáy, bắt vít từ dưới lên ở thanh trước: Mount_Stock ở mặt dưới thanh trước, hướng ra là xuống (như khẩu Kar98k).
  Báng có lòng máng thân máy, ổ cho cụm cò và hộp băng đạn; vòng cò là của thân (báng chỉ có lỗ ngón tay quanh nó).
- Mount_Mag ở miệng ổ băng đạn dưới hộp băng đạn. Món mặc định: băng 5 viên.
- Mount_Muzzle ở miệng nòng, sau cổ nòng chuẩn lớp súng trường. Món mặc định: vòng che ren.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang là số ước.
- Ảnh vẽ băng đạn dài hơn hộp băng đạn; hộp được kéo dài cho vừa băng.
- Báng gập của khung đen chỉ tháo rời được (THAO), chưa có động tác gập.
- Mặt trái thân máy theo súng thật (không cửa thoát vỏ, có nút hãm khóa nòng); ảnh không cho mặt trái.
- Bóng dáng thân trùng ảnh 93,7%, tính trong vùng thân (515,325)-(1150,505) trừ nhãn chữ BASE ACTION và đuôi giảm thanh của ảnh lọt vào vùng.
- Hãm giật hai buồng nhỏ hơn ảnh vẽ (ảnh khoảng 130 x 50 mm): dựng theo cỡ đồ thật, nên chồng bóng dáng món này thấp.
- Khung nhôm đen 1.618 tam giác, vượt mức 1.200 một phụ kiện: món này gồm cả thân khung, tay cầm và báng gập.
- Thân và nòng 2.552 tam giác, dưới mức 4.500 của lượt 3: thân máy AWM ít chi tiết nổi; chi tiết mảnh (khe ghép, ốc, rãnh cò) in từ bản nét."""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='AWM: bắn tỉa lên đạn tay, khung báng nhựa ô-liu'
DAI=12.3
LOP='truong'
VAT_LIEU_RIENG={'R_oliu':dict(ten='Olive Polymer',kieu='nhua',mau='495542'),'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='AD9A7C'),
                'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='5A5E62'),'R_den':dict(ten='Black Chassis',kieu='nhua',mau='2E3032'),
                'R_dem':dict(ten='Rubber Pad',kieu='nhua',mau='3A3C3E'),
                'R_khoa':dict(ten='Bolt Steel',kieu='thep',mau='85888C')}

Z_MB=-.69                                         # miệng ổ băng đạn (mặt dưới hộp băng đạn); phần sau hộp thòng xuống thành vành ôm băng
X1_O,X2_O=3.475,4.365                             # đầu sau, đầu trước lòng ổ
X_O=(X1_O+X2_O)/2
X_VIT,Z_VIT=5.12,-.57                             # vít trước: báng bắt vào thanh trước ở đây (dưới trụ vít)
KHOP=dict(dan=dict(sau=.34,rong=(.445,.145)),      # ổ băng đạn: lòng 89 x 29 mm, sâu 34 mm tới trần ổ
          bang=dict(sau=.9,rong=(5.3,.235)))       # lòng máng của báng: từ vít trước lên tới mép trên báng, dài cả báng
DIEM={'Mount_Optic':(4.28,0,.335),
      'Mount_Muzzle':(12.3,0,0),
      'Mount_Mag':(X_O,0,Z_MB),
      'Mount_Stock':((X_VIT,0,Z_VIT),(0,0,-1)),
      'Grip':(2.3,0,-.85),'SupportHand':(6.0,0,-.4),'MuzzlePoint':(12.3,0,0),'EjectPoint':(4.07,-.17,.07),'AimPoint':(2.6,0,.72)}
TRUC_MON={'Mount_Stock':((0,0,-1),(1,0,0))}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','ham_hai_buong','giam_thanh','chup_lua','ham_giat'],dan=['5','10'],bang=['oliu','cat','khung'])
MAC_DINH=dict(dau='tron',dan='5',bang='oliu')

# ---------------- một bộ số đo, hai bản dựng (cách viết của khẩu Kar98k) ----------------
class Nhe:
    net=False
    def __init__(s,goc=(0,0,0)): s.goc=Vector(goc)
    def dun(s,P,a,b,truc='y',vat=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12): return H.tien(bd,tam,truc,n)
    def loft(s,T,bo=0): return H.loft(T)
    def ong(s,P,R,n=8): return _ong_cong(P,R,n)
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def ra(s,ten,ch,o,co=.004,tg=0,gan=.0025):
        n,h=H.don(o,gan);assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(-s.goc));them(o,ch)
class Net:
    net=True
    dang=(0,0,0)
    def __init__(s,goc=(0,0,0)): s.goc=Net.dang=tuple(goc)
    def dun(s,P,a,b,truc='y',vat=0): return X.dun(P,a,b,truc,max(vat,.006))
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,y1,y2,z1,z2,max(vat,.006))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12): return X.tien(bd,tam,truc,.005)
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
    """Khe mảnh dưới 1,5 mm trên mặt khối k: in thành nét tối (khoét thật thì ra nét trắng)."""
    X.M('khe','D',PN.vet(k,vung).doi(*[-q for q in Net.dang]),.0022,3000)
def _oc(x,z,y,r=.03,ch='T'):
    """Ốc đầu trụ lục giác trên hông (chỉ ở bản nét), dời theo gốc của món đang dựng."""
    n=len(X.D);X.oc_luc(x,y,z,r,chat=ch)
    for i in range(n,len(X.D)):
        t,c,s,o,g=X.D[i];X.D[i]=(t,c,s.doi(*[-q for q in Net.dang]),o,g)
def _hai(B,P,y1,y2,truc='y'):
    """Khối khoét đối xứng hai hông: |y| từ y1 tới y2."""
    return B.gop(B.dun(P,y1,y2,truc),B.dun(P,-y2,-y1,truc))

# ---------------- thân súng ----------------
def _mc(w=.16,zt=.2,zb=-.27):
    """Mặt cắt thân máy (y,z): nóc tròn năm mặt vát, hông phẳng, đáy vát góc."""
    T=[(w*math.sin(a),zt-.16+.16*math.cos(a)) for a in(math.radians(q) for q in(-90,-62,-36,-12,12,36,62,90))]
    return [T[3],T[2],T[1],(-w,zt-.16),(-w,zb+.05),(-w+.05,zb),(w-.05,zb),(w,zb+.05),(w,zt-.16),T[6],T[5],T[4]]
def than_may(B):
    """Thân máy: nóc tròn, đế ray, cửa thoát vỏ khoét thật, rãnh hông, khuyết tay khóa nòng, vòng trước."""
    k=B.loft([(2.95,_mc(.152,.19,-.26)),(2.98,_mc()),(5.26,_mc()),(5.30,_mc(.15,.19,-.255))])
    k=B.gop(k,B.dun([(-.088,.12),(-.088,.25),(-.072,.272),(.072,.272),(.088,.25),(.088,.12)],3.19,5.37,'x',vat=.012))          # đế ray
    k=B.tru(k,B.tien([(2.9,.113),(4.86,.113)],n=12))                                                                     # lòng khóa nòng
    k=B.tru(k,B.dun(H.cham([(3.42,-.012),(4.72,-.012),(4.72,.142),(3.42,.142)],.035),-.4,-.02))                          # cửa thoát vỏ
    k=B.tru(k,B.dun([(3.55,-.088),(4.98,-.088),(4.98,-.058),(3.55,-.058)],-.4,-.145))                                    # rãnh hông dưới cửa thoát vỏ
    k=B.tru(k,B.dun([(3.55,-.088),(4.98,-.088),(4.98,-.058),(3.55,-.058)],.145,.4))                                      # rãnh hông trái
    k=B.tru(k,B.dun(H.cham([(2.9,-.075),(3.26,-.075),(3.26,.085),(2.9,.085)],{1:.03,2:.03}),-.4,-.06))                     # khuyết chân tay khóa nòng
    if B.net:
        _khe(k,X.hop(5.24,5.248,-.3,.3,-.3,.21,.001))
        for x in(3.7,4.9): _oc(x,-.2,.161,.022)
    B.ra('than_may','S',k,.004,24000)
    k=B.dun(H.cham([(2.98,.0),(3.16,.0),(3.16,.08),(2.98,.08)],.02),.15,.19,vat=.008)                                     # nút hãm khóa nòng, hông trái
    B.ra('nut_ham','S',k,.003,1500)
def nong(B):
    k=B.tien([(5.28,.205),(5.30,.228),(5.44,.228),(5.46,.205),(5.62,.202),(6.6,.158),(12.15,.135)],n=12)
    k=B.tru(k,_hai(B,[(5.31,-.12),(5.43,-.12),(5.43,.12),(5.31,.12)],.2,.4))                                            # hai mặt vặn khóa trên vòng hãm nòng
    B.ra('nong','S',k,.005,16000)
def khoa(B):
    """Khóa nòng: chụp đuôi, vòng sau, thân trụ lộ qua cửa thoát vỏ, tay khóa chúc xuống, núm mặt vát."""
    k=B.tien([(2.49,.07),(2.52,.14),(2.56,.165),(2.8,.165),(2.83,.15)],n=12)
    k=B.gop(k,B.tien([(2.82,.17),(2.84,.178),(2.92,.178),(2.94,.168)],n=12))
    k=B.gop(k,B.hop(2.52,2.6,-.03,.03,.12,.2,.006))                                                                    # chốt báo lên đạn
    if B.net: _khe(k,X.hop(2.6,2.608,-.3,.3,-.3,.3,.001))
    B.ra('chup','S',k,.004,9000)
    k=B.tien([(2.93,.104),(4.6,.104),(4.62,.098),(4.76,.098)],n=12)
    for z in(.045,-.045): k=B.tru(k,B.dun(H.cham([(3.45,z-.016),(4.5,z-.016),(4.5,z+.016),(3.45,z+.016)],.014),-.3,-.088))   # rãnh dọc thân khóa nòng
    k=B.gop(k,B.hop(4.64,4.76,-.03,.03,-.13,.13,.006),B.hop(4.64,4.76,-.13,.13,-.03,.03,.006))                                    # vấu khóa ở đầu khóa nòng
    if B.net:
        for z in(.03,-.03): _khe(k,X.hop(3.4,4.74,-.2,-.09,z-.004,z+.004,.001))
    B.ra('than_khoa','R_khoa',k,.004,9000)
    B.ra('chan_tay','S',B.ong([(3.13,-.075,.0),(3.13,-.135,-.02)],[.068,.064],8),.003,1500)                              # chân tay khóa nòng
    B.ra('tay_khoa','S',B.ong([(3.13,-.06,.0),(3.12,-.19,-.05),(3.04,-.31,-.28),(2.99,-.38,-.40)],[.05,.048,.043,.04],8),.003,4000)
    r=.1;B.ra('num','S',B.tien([(r*math.cos(t),max(.03,r*math.sin(t))) for t in(math.pi*q/6 for q in(0,1,2,3,4,5,6))][::-1],(2.98,-.42,-.465),'z',8),.003,5000)
def day(B):
    """Đáy: tấm đuôi, trụ sau, thanh dưới (đỡ vòng cò), hộp cò, hộp băng đạn có ổ khoét thật, thanh trước có trụ vít."""
    k=B.dun(H.cham([(2.27,-.26),(2.97,-.26),(2.97,-.16),(2.27,-.16)],{0:.03,3:.03}),-.12,.12,vat=.012)                 # tấm đuôi
    k=B.gop(k,B.hop(2.47,2.63,-.06,.06,-.52,-.24,.008))                                                              # trụ sau
    k=B.gop(k,B.dun(H.cham([(2.33,-.655),(3.5,-.655),(3.5,-.52),(2.33,-.52)],{0:.03,3:.03}),-.12,.12,vat=.012))   # thanh dưới
    k=B.gop(k,B.hop(3.17,3.33,-.09,.09,-.515,-.25,.01))                                                              # hộp cò
    MB=[(3.45,-.25),(3.45,-.86),(3.9,-.86),(3.95,Z_MB),(4.6,-.65),(4.6,-.25)]
    k=B.gop(k,B.dun(MB,-.16,.16,vat=.016))                                                                          # hộp băng đạn
    k=B.tru(k,_hai(B,H.cham([(3.6,-.34),(4.42,-.34),(4.42,-.62),(3.6,-.62)],.03),.148,.3))                            # mảng hông lõm
    k=B.gop(k,_hai(B,H.cham([(3.95,-.36),(4.0,-.36),(4.0,-.6),(3.95,-.6)],.01),.14,.152))                             # gân đứng giữa mảng lõm
    k=B.gop(k,B.dun([(4.55,-.47),(4.55,Z_VIT),(5.18,Z_VIT),(5.24,-.53),(5.24,-.47)],-.14,.14,vat=.014))                 # thanh trước
    k=B.gop(k,B.dun(H.cham([(5.04,-.49),(5.2,-.49),(5.2,-.24),(5.04,-.24)],{0:.02,1:.02}),-.11,.11,vat=.012))     # trụ vít trước
    k=B.tru(k,B.hop(X1_O,X2_O,-KHOP['dan']['rong'][1],KHOP['dan']['rong'][1],-1.2,Z_MB+KHOP['dan']['sau']-khop.LAN))   # ổ băng đạn, xuyên cả vành ôm
    k=B.tru(k,B.hop(2.74,2.91,-.035,.035,-.7,-.45))                                                                  # khe cò
    if B.net:
        _khe(k,X.hop(3.45,3.458,-.3,.3,-.86,-.25,.001))
        X.M('vit_truoc','T',X.tien([(-.012,.04),(.004,.04)],(X_VIT,0,Z_VIT),'z',.003).doi(0,0,0),.0025,600)
    B.ra('day','S',k,.004,20000)
    k=B.dun(H.cham([(2.62,-.2),(2.84,-.2),(2.84,-.13),(2.62,-.13)],{1:.025,2:.025}),-.155,-.11,vat=.008)               # cần an toàn ba nấc, hông phải đuôi
    B.ra('an_toan','S',B.gop(k,B.dun(H.cham([(2.66,-.13),(2.73,-.13),(2.74,-.07),(2.67,-.07)],.01),-.15,-.115,vat=.006)),.003,2000)
    B.ra('lay_bang','S',B.dun(H.cham([(3.3,-.655),(3.37,-.655),(3.38,-.79),(3.31,-.81)],{2:.015,3:.015}),-.045,.045,vat=.008),.003,1500)   # lẫy nhả băng đạn trong vòng cò
    B.ra('vit_duoi','S',B.tien([(-.004,.042),(.022,.042),(.03,.032)],(2.4,0,-.16),'z',12),.003,1200)                  # đầu vít tấm đuôi
def _min(P,n=1):
    """Làm tròn đường gấp khúc (Chaikin), giữ hai đầu: thêm mặt vát ở chỗ hình cong."""
    for _ in range(n):
        Q=[P[0]]
        for a,b in zip(P,P[1:]): Q+=[(a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25),(a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75)]
        P=Q+[P[-1]]
    return P
def vong_co(B):
    ngoai=[(2.51,-.6),(2.48,-.76),(2.51,-.9),(2.59,-.99),(2.7,-1.055),(2.85,-1.085),(3.05,-1.085),(3.2,-1.05),(3.3,-.97),(3.37,-.87),(3.4,-.74),(3.4,-.6)]
    trong=[(2.58,-.58),(2.55,-.76),(2.58,-.86),(2.65,-.94),(2.74,-.985),(2.86,-1.0),(3.03,-1.0),(3.14,-.97),(3.21,-.91),(3.25,-.83),(3.27,-.74),(3.27,-.58)]
    B.ra('vong','S',B.tru(B.dun(_min(ngoai),-.065,.065,vat=.016),B.dun(_min(trong),-.2,.2)),.004,6000)
def co_(B):
    k=B.dun([(2.77,-.45),(2.86,-.45),(2.88,-.6),(2.87,-.72),(2.83,-.82),(2.75,-.89),(2.78,-.80),(2.8,-.71),(2.79,-.6)],-.025,.025,vat=.008)
    if B.net:
        for i in range(4): _khe(k,X.hop(2.83,2.9,-.016+i*.011-.002,-.016+i*.011+.002,-.8,-.6,.001))
    B.ra('la_co','S',k,.003,4000)
def than_sung(co):
    B=Nhe()
    bo('than_may');than_may(B);khop.ray(3.22,5.34,DIEM['Mount_Optic'][2],'S')
    bo('nong');nong(B);khop.co_nong(12.3,LOP)
    bo('khoa_nong');khoa(B)
    bo('day');day(B)
    bo('vong_co');vong_co(B)
    bo('co');co_(B)

# ---------------- khung báng: số đo theo tọa độ súng, dời về quanh Mount_Stock lúc ra khối ----------------
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
VONG_NGOAI=[(2.48,-.6),(2.44,-.76),(2.48,-.9),(2.57,-1.0),(2.68,-1.06),(2.85,-1.085),(3.05,-1.085),(3.21,-1.055),(3.32,-.98),(3.39,-.88),(3.42,-.74),(3.42,-.6)]
def _khoet_bang(B,k,w=.21):
    """Lòng máng thân máy và nòng, ổ cụm cò, ổ hộp băng đạn, ổ thanh trước, khe vòng cò: chung cho ba khung báng."""
    k=B.tru(k,B.hop(2.9,6.8,-.166,.166,-.266,.6),B.hop(2.25,3.55,-.126,.126,-.66,.6),B.hop(3.44,4.62,-.166,.166,-1.6,.6))
    k=B.tru(k,B.hop(4.54,5.25,-.146,.146,Z_VIT+.004,.6),B.dun(VONG_NGOAI,-.072,.072))
    return k
BANG_NGOAI=[(.2,-.3),(.2,-1.27),(.55,-1.25),(.62,-1.18),(.8,-1.18),(.86,-1.3),(1.08,-1.3),(1.14,-1.1),(1.25,-1.03),(1.5,-1.01),(1.6,-1.08),(1.84,-1.26),(2.2,-1.34),(2.42,-1.42),(2.58,-1.38),(2.66,-1.12),
    (2.74,-1.0),(3.05,-1.0),(3.22,-.95),(3.34,-.88),(3.53,-.82),(4.3,-.73),(4.66,-.62),(4.83,-.585),(6.52,-.575),(6.54,-.22),(6.47,-.165),(3.22,-.185),
    (3.2,-.15),(2.92,-.15),(2.9,-.2),(2.86,-.256),(2.22,-.256),(2.1,-.34),(1.63,-.35),(.34,-.31)]
LO_NGON=[(2.1+.25*math.cos(2*math.pi*i/16),-.77+.23*math.sin(2*math.pi*i/16)) for i in range(16)]
LO_CO=[(2.72,-.66),(2.72,-.86),(2.78,-.92),(3.1,-.92),(3.2,-.86),(3.22,-.72),(3.1,-.64),(2.85,-.6)]
def _bang_kieu_awm(m,B=None):
    """Khung báng nhựa kiểu AWM: lỗ ngón cái, lỗ ngón trỏ, rãnh dọc ốp trước, đệm vai và gối má cao su, khoen dây đeo."""
    B=B or Nhe(_goc('Mount_Stock'))
    k=B.dun(BANG_NGOAI,-.21,.21,vat=.04)
    k=B.tru(k,B.dun(LO_NGON,-.5,.5),B.dun(LO_CO,-.5,.5))
    k=_khoet_bang(B,k)
    k=B.tru(k,_hai(B,H.cham([(4.85,-.335),(6.3,-.335),(6.3,-.275),(4.85,-.275)],.025),.19,.4))                          # rãnh dọc ốp trước
    k=B.tru(k,_hai(B,H.cham([(1.0,-.5),(1.55,-.5),(1.55,-.85),(1.0,-.62)],.03),.195,.4))                                  # mảng lõm sau lỗ ngón cái
    if B.net:
        for x,z in((.6,-.5),(.75,-.48),(1.05,-.45),(.55,-.85),(2.28,-1.22),(3.12,-.55),(4.4,-.42),(5.3,-.4),(6.1,-.42)): _oc(x,z,-.211,.028)
        _khe(k,X.hop(1.62,1.628,-.3,.3,-1.3,-.3,.001))
    B.ra('khung',m,k,.0065,40000)
    B.ra('dem_vai','R_dem',B.dun(H.cham([(.07,-.26),(.07,-1.22),(.12,-1.31),(.3,-1.32),(.32,-1.27),(.32,-.3),(.3,-.24)],{1:.02}),-.225,.225,vat=.03),.005,5000)
    B.ra('goi_ma','R_dem',B.dun([(.34,-.33),(.36,-.19),(.44,-.15),(1.5,-.15),(1.62,-.22),(1.62,-.36)],-.15,.15,vat=.03),.005,5000)
    k=B.gop(B.tien([(-.62,.035),(-.55,.035)],(6.2,0,0),'z',6),B.dun(H.cham([(6.14,-.69),(6.26,-.69),(6.26,-.62),(6.14,-.62)],.015),-.05,.05,vat=.008))
    B.ra('khoen','S',B.tru(k,B.tien([(-.1,.016),(.1,.016)],(6.2,0,-.655),'y',6)),.003,1500)
def bang_oliu(B=None): _bang_kieu_awm('R_oliu',B)
def bang_cat(B=None): _bang_kieu_awm('R_cat',B)
KHUNG_NGOAI=[(1.98,-.28),(1.98,-.62),(2.3,-.62),(2.62,-.9),(2.72,-.97),(3.1,-.97),(3.22,-.93),(3.33,-.83),(3.59,-.73),(3.83,-.78),(4.29,-.69),(4.63,-.56),
    (6.29,-.55),(6.36,-.5),(6.36,-.2),(6.28,-.14),(3.21,-.16),(2.94,-.24),(2.86,-.256),(2.22,-.256),(2.15,-.27)]
TAY_CAM=[(2.25,-.6),(2.1,-.95),(1.98,-1.45),(2.03,-1.55),(2.36,-1.57),(2.45,-1.42),(2.47,-1.33),(2.45,-1.26),(2.5,-1.17),(2.53,-1.08),(2.62,-.95),(2.66,-.6)]
GAP_NGOAI=[(-.12,-.34),(-.13,-.46),(-.11,-.68),(-.08,-.81),(-.09,-1.31),(-.07,-1.33),(.2,-1.34),(.31,-1.3),(.39,-1.33),(.71,-1.32),(.79,-1.28),(.81,-1.23),
    (.72,-1.05),(.77,-.94),(.85,-.86),(.94,-.81),(1.02,-.79),(1.36,-.79),(1.64,-.6),(1.85,-.59),(1.86,-.31),(1.38,-.3),(1.4,-.26),(1.51,-.19),(1.65,-.18),
    (1.65,-.12),(1.58,-.08),(.75,-.08),(.5,-.13),(.43,-.23),(.29,-.28),(.23,-.23),(-.07,-.25)]
GAP_LO=[[(.41,-1.14),(.52,-1.07),(.59,-1.07),(.66,-1.16),(.66,-1.19),(.56,-1.25),(.47,-1.26),(.41,-1.24)],
    [(.89,-.56),(.99,-.5),(1.21,-.5),(1.44,-.42),(1.49,-.45),(1.5,-.59),(1.47,-.62),(1.31,-.71),(1.22,-.73),(1.13,-.72),(.92,-.73),(.88,-.71)],
    [(.52,-.38),(.61,-.36),(.66,-.4),(.69,-.47),(.76,-.5),(.76,-.8),(.7,-.9),(.6,-.96),(.49,-.98),(.42,-.95),(.42,-.81),(.49,-.77),(.51,-.74),(.51,-.64),(.41,-.57),(.41,-.44)]]
def bang_khung(B=None):
    """Khung nhôm đen: thân khung có năm khe gắn phụ kiện, tay cầm súng lục có rãnh ngón, báng khung gập (bản lề, núm chỉnh, gối má)."""
    B=B or Nhe(_goc('Mount_Stock'))
    k=B.dun(KHUNG_NGOAI,-.2,.2,vat=.035)
    k=B.tru(k,B.dun(LO_CO,-.5,.5))
    k=_khoet_bang(B,k)
    for x in(4.6,4.95,5.3,5.65,6.0): k=B.tru(k,B.dun(H.cham([(x-.13,-.335),(x+.13,-.335),(x+.13,-.265),(x-.13,-.265)],.03),-.5,.5))   # khe gắn phụ kiện
    k=B.tru(k,_hai(B,H.cham([(3.0,-.3),(3.95,-.3),(3.95,-.6),(3.0,-.62)],.03),.185,.4))                                   # mảng lõm hông
    if B.net:
        for x,z in((2.1,-.4),(3.1,-.45),(4.4,-.42),(6.2,-.38)): _oc(x,z,-.201,.026)
    B.ra('khung','R_den',k,.0065,40000)
    k=B.tru(B.dun(TAY_CAM,-.16,.16,vat=.045),B.hop(2.25,3.55,-.126,.126,-.66,.6),B.dun(VONG_NGOAI,-.072,.072))
    B.ra('tay_cam','R_den',k,.005,12000)
    k=B.dun(GAP_NGOAI,-.1,.1,vat=.025)
    for L in GAP_LO: k=B.tru(k,B.dun(L,-.3,.3))
    k=B.gop(k,B.dun(H.cham([(1.78,-.6),(2.0,-.6),(2.0,-.29),(1.78,-.29)],.03),-.155,.155,vat=.02))                         # khối bản lề, lấn vào thân khung
    B.ra('bang_gap','R_den',k,.005,16000)
    B.ra('chot','S',B.tien([(-.165,.055),(.165,.055)],(1.88,0,-.45),'y',8),.003,1500)
    B.ra('dem_gap','R_dem',B.dun(H.cham([(-.13,-.25),(-.13,-1.33),(.02,-1.33),(.02,-.25)],.02),-.16,.16,vat=.03),.005,4000)
    B.ra('num_chinh','S',B.gop(B.tien([(-.2,.065),(-.08,.065)],(.18,0,-.42),'y',10),B.tien([(.08,.065),(.2,.065)],(.18,0,-.42),'y',10)),.003,2000)
    B.ra('goi_gap','R_den',B.dun([(.45,-.24),(.5,-.12),(.75,-.085),(1.58,-.085),(1.65,-.13),(1.6,-.25)],-.14,.14,vat=.03),.005,4000)

# ---------------- băng đạn: số đo theo tọa độ súng, dời về quanh Mount_Mag ----------------
def _bang_dan(H_,B=None):
    """Băng đạn thép: thân có hai gân dập hai hông, đế băng nhô, phần trên cắm vào ổ (lấn 0,4 mm ở trần ổ)."""
    B=B or Nhe(_goc('Mount_Mag'));x0,x1=X1_O+.008,X2_O-.008;w=KHOP['dan']['rong'][1]-.005;zt=Z_MB+KHOP['dan']['sau'];zb=-.37-H_
    k=B.dun(H.cham([(x0,zt),(x0,zb),(x1,zb),(x1,zt)],{0:.02,3:.04}),-w,w,vat=.016)
    for x in(x0+.16,x0+.58): k=B.tru(k,_hai(B,H.cham([(x-.022,zb+.08),(x+.022,zb+.08),(x+.022,-.9),(x-.022,-.9)],.018),w-.012,.3))
    if B.net: _khe(k,X.hop(x0-.1,x1+.1,-.3,.3,Z_MB-.004,Z_MB+.004,.001))
    B.ra('than_bang','R_bang',k,.004,12000)
    B.ra('de_bang','R_bang',B.dun(H.cham([(x0-.025,zb+.005),(x1+.03,zb+.005),(x1+.03,zb-.06),(x0-.025,zb-.06)],{2:.02,3:.02}),-w-.012,w+.012,vat=.012),.004,3000)
def dan_5(B=None): _bang_dan(1.02,B)
def dan_10(B=None): _bang_dan(1.42,B)

# ---------------- đầu nòng ----------------
def dau_tron():
    r=khop.CO_NONG[LOP][0];ong(-.1,0,r+.006,r-khop.LAN,'S',10)                                  # vòng che ren, trùm cổ nòng
def dau_ham_hai_buong(B=None):
    """Hãm giật hai buồng: cổ lục giác trùm cổ nòng, thân tám mặt, hai cửa xả thông ngang, buồng trước có lỗ phụ."""
    B=B or Nhe(_goc('Mount_Muzzle'));r=khop.CO_NONG[LOP][0];x=12.3
    k=B.tien([(x-.15,.13),(x+.02,.13)],n=6)
    w=.15;s=[(-w*.42,w),(-w,w*.42),(-w,-w*.42),(-w*.42,-w),(w*.42,-w),(w,-w*.42),(w,w*.42),(w*.42,w)]
    k=B.gop(k,B.loft([(x+.0,[(a*.9,b*.9) for a,b in s]),(x+.03,s),(x+.92,s),(x+.95,[(a*.85,b*.85) for a,b in s])]))
    k=B.tru(k,B.dun(H.cham([(x+.12,-.1),(x+.38,-.1),(x+.38,.1),(x+.12,.1)],.02),-.5,.5),B.dun(H.cham([(x+.48,-.09),(x+.7,-.09),(x+.7,.09),(x+.48,.09)],.02),-.5,.5))
    k=B.tru(k,B.tien([(x-.2,r-khop.LAN),(x+1.0,r-khop.LAN)],n=10),B.tien([(x-.01,.06),(x+1.1,.06)],n=8))
    k=B.tru(k,B.tien([(-.3,.025),(.3,.025)],(x+.82,0,0),'y',8))                                                          # lỗ phụ buồng trước
    B.ra('ham','S',k,.004,9000)

PK=dict(bang=dict(oliu=bang_oliu,cat=bang_cat,khung=bang_khung),dan={'5':dan_5,'10':dan_10},dau=dict(tron=dau_tron,ham_hai_buong=dau_ham_hai_buong))
def _n(f,ten=None): return lambda:f(Net(_goc(ten) if ten else (0,0,0)))
NET={'than_may':_n(than_may),'nong':_n(nong),'khoa_nong':_n(khoa),'day':_n(day),'vong_co':_n(vong_co),'co':_n(co_),
     'bang_oliu':_n(bang_oliu,'Mount_Stock'),'bang_cat':_n(bang_cat,'Mount_Stock'),'bang_khung':_n(bang_khung,'Mount_Stock'),
     'dan_5':_n(dan_5,'Mount_Mag'),'dan_10':_n(dan_10,'Mount_Mag'),'dau_ham_hai_buong':_n(dau_ham_hai_buong,'Mount_Muzzle')}
CAU_HINH={'mac_dinh':[],
          'khung_den':['bang_khung','dan_10','dau_ham_hai_buong','kinh_ong_dai'],
          'cat':['bang_cat','dan_10','dau_giam_thanh','kinh_lang_tru']}
TEN_CAU_HINH={'mac_dinh':'Mặc định (khung ô-liu)','khung_den':'Khung nhôm đen, ống dài','cat':'Khung cát, giảm thanh'}
TEN_MON={'bang_oliu':'Khung báng ô-liu','bang_cat':'Khung báng cát','bang_khung':'Khung nhôm đen, báng gập','dan_5':'Băng 5 viên','dan_10':'Băng 10 viên',
         'dau_tron':'Vòng che ren','dau_ham_hai_buong':'Hãm giật hai buồng'}
TEN={'than_may':'Thân máy và ray','nong':'Nòng','khoa_nong':'Khóa nòng','day':'Đáy, hộp băng đạn','vong_co':'Vòng cò','co':'Cò'}
THAO={'khoa_nong':(-1.7,-.6,.3),'nong':(1.5,0,0),'day':(0,0,-.9),'co':(-.9,0,-.45),'vong_co':(0,0,-1.0),'bang':(0,0,-2.3),'dan':(3.2,0,-.7),'dau':(1.2,0,0),'kinh':(0,0,.9)}
MO={'khoa_nong':dict(lui=-1.25,xoay=-62),'dan':(0,0,-1.2)}
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17,4 độ, gần như chiếu song song. Mốc a: tâm miệng nòng, b: đuôi chụp khóa nòng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17.4,xa=100.0,nhin=(6.0,0,0),a=(12.3,0,0),b=(2.49,0,0),pa=(1137.5,487.0),pb=(538.0,347.0),luoi=(0,12.4,-1.6,.6),
             vung_than=(515,325,1150,505))
# Mốc kiểm góc máy: vị trí theo súng thật cùng loại, điểm ảnh đo trên ảnh mẫu.
MOC=[((12.3,0,0),(1137.5,487.0),'tâm miệng nòng'),((2.49,0,0),(538.0,347.0),'đuôi chụp khóa nòng'),
     ((2.98,-.42,-.465),(543,393),'tâm núm tay khóa nòng'),((2.95,-.065,-1.055),(560,430),'điểm thấp nhất vòng cò'),
     ((5.34,-.106,.335),(708,360),'góc trước bên phải của ray'),((3.22,-.106,.335),(573,331),'góc sau bên phải của ray'),
     ((2.25,-.12,-.16),(520,358),'góc sau bên phải tấm đuôi')]
# kiểu "so": mỗi phụ kiện bày rời đúng chỗ trong ảnh (điểm trên súng, điểm ảnh)
BAY={'bang_oliu':((2.81,0,-.68),(257,203.7)),'bang_khung':((2.81,0,-.68),(243,321.3)),'bang_cat':((2.81,0,-.68),(227.5,437.5)),
     'dan_5':((3.48,0,-.37),(331,566.2)),'dan_10':((3.48,0,-.37),(451.5,573.6)),'dau_ham_hai_buong':((12.15,0,0),(1076,198))}

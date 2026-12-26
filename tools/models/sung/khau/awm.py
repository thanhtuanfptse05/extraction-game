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
- Ảnh vẽ băng đạn dài hơn hộp băng đạn; đuôi hộp thòng xuống thành vành ôm băng.
- Báng gập của khung đen chỉ tháo rời được (THAO), chưa có động tác gập.
- Mặt trái thân máy theo súng thật (không cửa thoát vỏ, có nút hãm khóa nòng); ảnh không cho mặt trái.
- Ảnh vẽ ba khung báng không cùng một dáng: báng cát có ốp trước dày hơn, tay cầm lùi và dài hơn báng ô-liu (tham số keo); băng 10 viên loe ra dưới hộp băng.
- Chồng bóng dáng (đo riêng từng vùng, bỏ nhãn chữ và bóng đổ của ảnh): thân 93,5%, ô-liu 90,4%, khung đen 90,7%, cát 90,7%, băng 5 91,1%, băng 10 92,2%, hãm hai buồng 91,9%.
- Phụ kiện vượt mức 1.200 tam giác: báng ô-liu, cát 1.750; khung đen 2.390 (gồm thân khung, tay cầm, bản lề, báng gập, má tì, đệm).
- Thân và nòng 2.902 tam giác, dưới mức 4.500: thân máy AWM ít chi tiết nổi; chi tiết mảnh (khe ghép, ốc, rãnh cò) in từ bản nét."""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='AWM: bắn tỉa lên đạn tay, khung báng nhựa ô-liu'
DAI=12.3
LOP='truong'
VAT_LIEU_RIENG={'R_oliu':dict(ten='Olive Polymer',kieu='nhua',mau='556148'),'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='B6A282'),
                'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='878D93'),'R_den':dict(ten='Black Chassis',kieu='nhua',mau='333537'),
                'R_dem':dict(ten='Rubber Pad',kieu='nhua',mau='3A3C3E'),
                'R_khoa':dict(ten='Bolt Steel',kieu='thep',mau='74777B'),
                'R_thep':dict(ten='Action Steel',kieu='thep',mau='626568')}

Z_MB=-.69                                         # miệng ổ băng đạn (mặt dưới hộp băng đạn); phần sau hộp thòng xuống thành vành ôm băng
X1_O,X2_O=3.475,4.365                             # đầu sau, đầu trước lòng ổ
X_O=(X1_O+X2_O)/2
X_VIT,Z_VIT=5.12,-.57                             # vít trước: báng bắt vào thanh trước ở đây (dưới trụ vít)
KHOP=dict(dan=dict(sau=.405,rong=(.445,.145)),      # ổ băng đạn: lòng 89 x 29 mm, sâu 34 mm tới trần ổ
          bang=dict(sau=.9,rong=(5.3,.235)))       # lòng máng của báng: từ vít trước lên tới mép trên báng, dài cả báng
DIEM={'Mount_Optic':(4.28,0,.335),
      'Mount_Muzzle':(12.3,0,0),
      'Mount_Mag':(X_O,0,Z_MB),
      'Mount_Stock':((X_VIT,0,Z_VIT),(0,0,-1)),
      'Grip':(2.3,0,-.85),'SupportHand':(6.0,0,-.4),'MuzzlePoint':(12.3,0,0),'EjectPoint':(4.07,-.17,.07),'AimPoint':(2.6,0,.72)}
TRUC_MON={'Mount_Stock':((0,0,-1),(1,0,0))}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['ren','ham_hai_buong','giam_thanh','chup_lua','ham_giat'],dan=['5','10'],bang=['oliu','cat','khung'])
MAC_DINH=dict(dau='ren',dan='5',bang='oliu')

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
def _mc(w=.16,zt=.2,zb=-.27,vai=.015):
    """Mặt cắt thân máy (y,z): nóc tròn năm mặt vát, hông trên phẳng, vai bậc ở z = -0,07 (nửa dưới nhô ra 1,5 mm), đáy vát góc."""
    T=[(w*math.sin(a),zt-.16+.16*math.cos(a)) for a in(math.radians(q) for q in(-90,-62,-36,-12,12,36,62,90))]
    v=w+vai
    return [T[3],T[2],T[1],(-w,zt-.16),(-w,-.06),(-v,-.075),(-v,zb+.05),(-v+.05,zb),(v-.05,zb),(v,zb+.05),(v,-.075),(w,-.06),(w,zt-.16),T[6],T[5],T[4]]
def than_may(B):
    """Thân máy: nóc tròn, vai dọc hông, đế ray có gờ sau, cửa thoát vỏ dài khoét thật, khuyết tay khóa nòng, vòng trước bậc."""
    k=B.loft([(2.95,_mc(.15,.188,-.258,.013)),(2.98,_mc()),(5.2,_mc()),(5.24,_mc(.155,.195,-.262,.013)),(5.3,_mc(.142,.185,-.25,.01))])
    k=B.gop(k,B.dun([(-.088,.12),(-.088,.25),(-.072,.272),(.072,.272),(.088,.25),(.088,.12)],3.19,5.37,'x',vat=.012))          # đế ray
    k=B.gop(k,B.dun(H.cham([(3.06,.12),(3.24,.12),(3.24,.318),(3.1,.318)],{2:.02,3:.04}),-.1,.1,vat=.012))                       # gờ sau của ray, cao hơn răng
    k=B.tru(k,B.tien([(2.9,.113),(4.86,.113)],n=12))                                                                     # lòng khóa nòng
    k=B.tru(k,B.dun(H.cham([(3.3,-.012),(4.76,-.012),(4.76,.142),(3.3,.142)],.04),-.4,-.02))                             # cửa thoát vỏ dài
    k=B.tru(k,B.dun(H.cham([(2.9,-.075),(3.26,-.075),(3.26,.085),(2.9,.085)],{1:.03,2:.03}),-.4,-.06))                     # khuyết chân tay khóa nòng
    if B.net:
        _khe(k,X.hop(5.2,5.208,-.3,.3,-.3,.21,.001))
        for x in(3.7,4.9): _oc(x,-.2,.176,.022)
    B.ra('than_may','R_thep',k,.004,24000)
    k=B.dun(H.cham([(2.98,-.02),(3.18,-.02),(3.18,.07),(2.98,.07)],.02),.15,.195,vat=.008)                                  # nút hãm khóa nòng, hông trái
    B.ra('nut_ham','R_thep',k,.003,1500)
def nong(B):
    """Nòng tám mặt: vòng hãm có mặt vặn, cổ thon, thân tám mặt thuôn, bậc tròn trước ren."""
    k=B.tien([(5.28,.205),(5.30,.228),(5.44,.228),(5.46,.205),(5.5,.205)],n=12)
    k=B.tru(k,_hai(B,[(5.31,-.12),(5.43,-.12),(5.43,.12),(5.31,.12)],.2,.4))                                            # hai mặt vặn khóa trên vòng hãm nòng
    k=B.gop(k,B.tien([(5.48,.2),(5.66,.2),(6.6,.16),(11.98,.138)],n=8))                                               # thân tám mặt
    k=B.gop(k,B.tien([(11.96,.128),(11.99,.132),(12.13,.132),(12.16,.118)],n=12))                                      # bậc tròn trước ren
    B.ra('nong','R_thep',k,.005,16000)
def khoa(B):
    """Khóa nòng: chụp đuôi tròn ba bậc có vòng, chốt báo lên đạn, thân trụ có rãnh lộ qua cửa thoát vỏ, tay khóa cong, núm to mặt vát."""
    k=B.tien([(2.49,.06),(2.5,.11),(2.53,.15),(2.57,.163),(2.76,.163),(2.78,.152),(2.8,.152),(2.82,.163),(2.84,.163)],n=12)
    k=B.gop(k,B.tien([(2.83,.172),(2.85,.18),(2.92,.18),(2.94,.17)],n=12))
    k=B.gop(k,B.dun(H.cham([(2.6,.13),(2.7,.13),(2.7,.2),(2.62,.2)],{2:.015,3:.015}),-.032,.032,vat=.006))                 # chốt báo lên đạn
    if B.net: _khe(k,X.hop(2.6,2.608,-.3,.3,-.3,.3,.001))
    B.ra('chup','R_thep',k,.004,9000)
    k=B.tien([(2.93,.104),(4.6,.104),(4.62,.098),(4.76,.098)],n=12)
    for z in(.045,-.045): k=B.tru(k,B.dun(H.cham([(3.4,z-.016),(4.5,z-.016),(4.5,z+.016),(3.4,z+.016)],.014),-.3,-.088))   # rãnh dọc thân khóa nòng
    k=B.gop(k,B.hop(4.64,4.76,-.03,.03,-.13,.13,.006),B.hop(4.64,4.76,-.13,.13,-.03,.03,.006))                                    # vấu khóa ở đầu khóa nòng
    B.ra('than_khoa','R_khoa',k,.004,9000)
    B.ra('chan_tay','R_thep',B.ong([(3.13,-.075,.0),(3.13,-.14,-.02)],[.07,.066],8),.003,1500)                              # chân tay khóa nòng
    B.ra('tay_khoa','R_thep',B.ong([(3.13,-.06,.0),(3.13,-.17,-.04),(3.1,-.26,-.14),(3.05,-.32,-.26),(3.0,-.36,-.36)],[.05,.048,.045,.042,.04],8),.003,4000)
    P=[(.12*math.cos(t),max(.035,.12*math.sin(t))) for t in(math.pi*q/8 for q in(0,1,2,3,4,5,6,7,8))][::-1]
    B.ra('num','R_thep',B.tien(P,(2.98,-.4,-.45),'z',8),.003,5000)
def day(B):
    """Đáy: tấm đuôi có vít, trụ sau, thanh dưới (đỡ vòng cò), hộp cò, hộp băng đạn vách vát chéo, thanh trước có trụ vít."""
    k=B.dun(H.cham([(2.27,-.26),(2.97,-.26),(2.97,-.16),(2.27,-.16)],{0:.03,3:.03}),-.12,.12,vat=.012)                 # tấm đuôi
    k=B.gop(k,B.hop(2.47,2.63,-.06,.06,-.52,-.24,.008))                                                              # trụ sau
    k=B.gop(k,B.dun(H.cham([(2.33,-.655),(3.5,-.655),(3.5,-.52),(2.33,-.52)],{0:.03,3:.03}),-.12,.12,vat=.012))   # thanh dưới
    k=B.gop(k,B.hop(3.17,3.33,-.09,.09,-.515,-.25,.01))                                                              # hộp cò
    mc=lambda zb,w=.16,c=.05: [(-w,-.25),(-w,zb+c),(-w+c,zb),(w-c,zb),(w,zb+c),(w,-.25)]
    k=B.gop(k,B.loft([(3.45,mc(-.86)),(3.86,mc(-.86)),(4.08,mc(Z_MB)),(4.6,mc(-.65))]))                                # hộp băng đạn: đáy vát chéo lên phía trước, mép dưới vát
    k=B.gop(k,_hai(B,H.cham([(3.45,-.25),(3.53,-.25),(3.53,-.84),(3.45,-.84)],{2:.02}),.15,.176))                      # gờ đứng sau của vách hộp
    k=B.gop(k,B.dun([(4.55,-.47),(4.55,Z_VIT),(5.18,Z_VIT),(5.24,-.53),(5.24,-.47)],-.14,.14,vat=.014))                 # thanh trước
    k=B.gop(k,B.dun(H.cham([(5.04,-.49),(5.2,-.49),(5.2,-.24),(5.04,-.24)],{0:.02,1:.02}),-.11,.11,vat=.012))     # trụ vít trước
    k=B.tru(k,B.hop(X1_O,X2_O,-KHOP['dan']['rong'][1],KHOP['dan']['rong'][1],-1.2,Z_MB+KHOP['dan']['sau']-khop.LAN))   # ổ băng đạn, xuyên cả vành ôm
    k=B.tru(k,B.hop(2.74,2.91,-.035,.035,-.7,-.45))                                                                  # khe cò
    if B.net: X.M('vit_truoc','T',X.tien([(-.012,.04),(.004,.04)],(X_VIT,0,Z_VIT),'z',.003),.0025,600)
    B.ra('day','R_thep',k,.004,20000)
    k=B.dun(H.cham([(2.62,-.2),(2.84,-.2),(2.84,-.13),(2.62,-.13)],{1:.025,2:.025}),-.155,-.11,vat=.008)               # cần an toàn ba nấc, hông phải đuôi
    B.ra('an_toan','R_thep',B.gop(k,B.dun(H.cham([(2.66,-.13),(2.73,-.13),(2.74,-.07),(2.67,-.07)],.01),-.15,-.115,vat=.006)),.003,2000)
    B.ra('lay_bang','R_thep',B.dun(H.cham([(3.3,-.655),(3.37,-.655),(3.38,-.79),(3.31,-.81)],{2:.015,3:.015}),-.045,.045,vat=.008),.003,1500)   # lẫy nhả băng đạn trong vòng cò
    B.ra('vit_duoi','R_thep',B.tien([(-.004,.042),(.022,.042),(.03,.032)],(2.4,0,-.16),'z',8),.003,1200)                  # đầu vít tấm đuôi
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
    B.ra('vong','R_thep',B.tru(B.dun(_min(ngoai),-.065,.065,vat=.016),B.dun(_min(trong),-.2,.2)),.004,6000)
def co_(B):
    k=B.dun([(2.77,-.45),(2.86,-.45),(2.88,-.6),(2.87,-.72),(2.83,-.82),(2.75,-.89),(2.78,-.80),(2.8,-.71),(2.79,-.6)],-.025,.025,vat=.008)
    if B.net:
        for i in range(4): _khe(k,X.hop(2.83,2.9,-.016+i*.011-.002,-.016+i*.011+.002,-.8,-.6,.001))
    B.ra('la_co','R_thep',k,.003,4000)
def than_sung(co):
    B=Nhe()
    bo('than_may');than_may(B);khop.ray(3.24,5.34,DIEM['Mount_Optic'][2],'R_thep')
    bo('nong');nong(B);khop.co_nong(12.3,LOP,'R_thep')
    bo('khoa_nong');khoa(B)
    bo('day');day(B)
    bo('vong_co');vong_co(B)
    bo('co');co_(B)

# ---------------- khung báng: số đo theo tọa độ súng, dời về quanh Mount_Stock lúc ra khối ----------------
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
VONG_NGOAI=[(2.48,-.6),(2.44,-.76),(2.48,-.9),(2.57,-1.0),(2.68,-1.06),(2.85,-1.085),(3.05,-1.085),(3.21,-1.055),(3.32,-.98),(3.39,-.88),(3.42,-.74),(3.42,-.6)]
def _khoet_bang(B,k,w=.21):
    """Lòng máng thân máy và nòng, ổ cụm cò, ổ hộp băng đạn, ổ thanh trước, khe vòng cò: chung cho ba khung báng."""
    k=B.tru(k,B.hop(2.9,6.8,-.181,.181,-.266,.6),B.hop(2.25,3.55,-.126,.126,-.66,.6),B.hop(3.44,4.62,-.166,.166,-1.6,.6))
    k=B.tru(k,B.hop(4.54,5.25,-.146,.146,Z_VIT+.004,.6),B.dun(VONG_NGOAI,-.072,.072))
    return k
BANG_NGOAI=[(.2,-.3),(.2,-1.27),(.55,-1.25),(.62,-1.18),(.8,-1.18),(.86,-1.3),(1.08,-1.3),(1.14,-1.07),(1.25,-1.0),(1.5,-.98),(1.6,-1.06),(1.84,-1.26),(2.2,-1.34),(2.42,-1.42),(2.58,-1.38),(2.66,-1.12),
    (2.74,-1.0),(3.05,-1.0),(3.22,-.95),(3.34,-.88),(3.53,-.82),(4.3,-.73),(4.66,-.62),(4.83,-.58),(6.55,-.565),(6.57,-.21),(6.5,-.15),(3.22,-.172),
    (3.2,-.15),(2.92,-.15),(2.9,-.2),(2.86,-.256),(2.22,-.256),(2.1,-.34),(1.63,-.35),(.34,-.31)]
LO_NGON=[(2.1+.285*math.cos(2*math.pi*i/16),-.77+.265*math.sin(2*math.pi*i/16)) for i in range(16)]
LO_CO=[(2.68,-.64),(2.68,-.87),(2.75,-.94),(3.1,-.94),(3.22,-.87),(3.25,-.72),(3.12,-.62),(2.84,-.58)]
def _lom(B,P,cx,cz,s=1.5,y0=.13,y1=.32):
    """Lỗ xuyên ngang có miệng loe hai bên (lõm dần vào lỗ): khối khoét."""
    to=[(cx+(x-cx)*s,cz+(z-cz)*s) for x,z in P]
    if B.net: return B.gop(B.dun(P,-.6,.6),B.dun(to,y1-.005,.6),B.dun(to,-.6,-y1+.005))
    a=H.loft([(-y1,to),(-y0,P),(y0,P),(y1,to)],'y');b=H.dun(P,-.6,.6)
    for o in(a,):
        import bmesh as _bm;m=_bm.new();m.from_mesh(o.data);_bm.ops.recalc_face_normals(m,faces=m.faces);m.to_mesh(o.data);m.free()
    return H.gop(b,a)
def _oc_lom(B,k,P,y):
    """Ốc lõm: lỗ khoét sâu 2 mm sáu mặt ở hai hông (đầu ốc lục giác in từ bản nét)."""
    for x,z in P:
        k=B.tru(k,B.tien([(-.4,.038),(-.165,.038)],(x,0,z),'y',6),B.tien([(.165,.038),(.4,.038)],(x,0,z),'y',6))
        if B.net: _oc(x,z,-.167,.028)
    return k
OC_BANG=[(.62,-.5),(.8,-.47),(1.06,-.46),(.55,-.86),(2.3,-1.22),(3.12,-.55),(4.4,-.44),(5.3,-.43),(6.05,-.44)]
def _bang_kieu_awm(m,B=None,keo=0.0):
    """Khung báng nhựa kiểu AWM theo ảnh: tấm lõi, mặt nổi vát chéo quanh tay cầm và lỗ ngón cái, sống dọc trên báng,
    dải nổi dưới ốp trước, rãnh dọc ốp trước, khe trước có chốt, lỗ ngón cái và lỗ ngón trỏ loe dần, ốc lõm, đệm vai và gối má."""
    B=B or Nhe(_goc('Mount_Stock'))
    def _cat(x,z):                                                                                                      # báng cát vẽ khác báng ô-liu trong ảnh: ốp trước dày hơn, tay cầm lùi và dài hơn
        if not keo: return x,z
        if x>3.4 and z>-.2: z+=.02
        if x>3.45 and z<-.5: z-=.025
        if 1.5<x<2.7 and z<-1.0: x-=.025
        return x,(z+keo*(z+1.32) if z<-1.32 else z)
    N=[_cat(x,z) for x,z in BANG_NGOAI]                                                # keo: ảnh vẽ tay cầm của báng cát dài hơn
    k=B.dun(N,-.185,.185,vat=.03)
    TC=[_cat(x,z) for x,z in[(1.52,-.42),(2.52,-.36),(2.66,-1.12),(2.58,-1.38),(2.42,-1.42),(2.2,-1.34),(1.84,-1.26),(1.6,-1.08),(1.48,-.9)]]
    k=B.gop(k,B.dun(TC,-.212,.212,vat=.034))                                                                           # mặt nổi quanh tay cầm, mép vát chéo
    k=B.gop(k,B.dun([(.3,-.31),(1.64,-.35),(1.62,-.5),(.3,-.47)],-.205,.205,vat=.026))                                # sống dọc trên báng
    k=B.gop(k,B.dun([_cat(x,z) for x,z in[(3.5,-.83),(4.3,-.735),(4.66,-.625),(4.83,-.59),(6.5,-.58),(6.5,-.43),(4.8,-.43),(3.6,-.6)]],-.205,.205,vat=.022))   # dải nổi dưới ốp trước
    k=B.tru(k,_lom(B,LO_NGON,2.1,-.77,1.45),_lom(B,LO_CO,2.97,-.76,1.25,.14,.3))
    k=_khoet_bang(B,k)
    k=B.tru(k,_hai(B,H.cham([(4.85,-.335),(6.3,-.335),(6.3,-.275),(4.85,-.275)],.025),.165,.4))                          # rãnh dọc ốp trước
    k=B.tru(k,B.dun(H.cham([(6.2,-.52),(6.42,-.52),(6.42,-.42),(6.2,-.42)],.02),-.6,.6))                                 # khe trước (có chốt)
    k=_oc_lom(B,k,OC_BANG,.205)
    B.ra('khung',m,k,.0065,40000)
    B.ra('chot_truoc','R_thep',B.tien([(-.19,.028),(.19,.028)],(6.31,0,-.47),'y',6),.003,800)
    B.ra('dem_vai','R_dem',B.dun(H.cham([(.07,-.26),(.07,-1.22),(.12,-1.31),(.3,-1.32),(.32,-1.27),(.32,-.3),(.3,-.24)],{1:.02}),-.22,.22,vat=.03),.005,5000)
    B.ra('goi_ma','R_dem',B.dun(H.cham([(.34,-.33),(.36,-.19),(.44,-.15),(1.5,-.15),(1.62,-.22),(1.62,-.36)],{2:.03,3:.03}),-.15,.15,vat=.045),.005,5000)
    k=B.gop(B.tien([(-.62,.035),(-.55,.035)],(6.2,0,0),'z',6),B.dun(H.cham([(6.14,-.69),(6.26,-.69),(6.26,-.62),(6.14,-.62)],.015),-.05,.05,vat=.008))
    B.ra('khoen','R_thep',B.tru(k,B.tien([(-.1,.016),(.1,.016)],(6.2,0,-.655),'y',6)),.003,1500)
def bang_oliu(B=None): _bang_kieu_awm('R_oliu',B)
def bang_cat(B=None): _bang_kieu_awm('R_cat',B,.4)
KHUNG_NGOAI=[(1.98,-.3),(1.98,-.62),(2.3,-.62),(2.62,-.9),(2.72,-.97),(3.1,-.97),(3.22,-.93),(3.33,-.83),(3.59,-.73),(3.83,-.78),(4.29,-.69),(4.63,-.56),
    (6.32,-.555),(6.39,-.5),(6.39,-.17),(6.31,-.11),(3.21,-.14),(2.94,-.235),(2.86,-.235),(2.45,-.245),(2.22,-.27),(2.15,-.29)]
TAY_CAM=[(2.3,-.6),(2.16,-.95),(1.985,-1.44),(2.035,-1.53),(2.315,-1.55),(2.405,-1.41),(2.45,-1.33),(2.45,-1.26),(2.5,-1.17),(2.53,-1.08),(2.62,-.95),(2.66,-.6)]
GAP_NGOAI=[(-.1,-.355),(-.11,-.46),(-.09,-.68),(-.06,-.81),(-.07,-1.31),(-.05,-1.33),(.2,-1.34),(.31,-1.3),(.39,-1.33),(.71,-1.32),(.79,-1.28),(.81,-1.23),
    (.72,-1.05),(.77,-.94),(.85,-.86),(.94,-.81),(1.02,-.79),(1.36,-.79),(1.64,-.6),(1.85,-.59),(1.86,-.31),(1.38,-.3),(1.4,-.26),(1.51,-.19),(1.65,-.18),
    (1.65,-.14),(1.58,-.1),(.75,-.1),(.5,-.145),(.43,-.23),(.29,-.285),(.23,-.245),(-.05,-.265)]
GAP_LO=[[(.41,-1.14),(.52,-1.07),(.59,-1.07),(.66,-1.16),(.66,-1.19),(.56,-1.25),(.47,-1.26),(.41,-1.24)],
    [(.89,-.56),(.99,-.5),(1.21,-.5),(1.44,-.42),(1.49,-.45),(1.5,-.59),(1.47,-.62),(1.31,-.71),(1.22,-.73),(1.13,-.72),(.92,-.73),(.88,-.71)],
    [(.52,-.38),(.61,-.36),(.66,-.4),(.69,-.47),(.76,-.5),(.76,-.8),(.7,-.9),(.6,-.96),(.49,-.98),(.42,-.95),(.42,-.81),(.49,-.77),(.51,-.74),(.51,-.64),(.41,-.57),(.41,-.44)]]
def bang_khung(B=None):
    """Khung nhôm đen theo ảnh: thân khung có mảng lõm hông, năm khe gắn phụ kiện, ba khe thủng dài ở mép trên phía trước, ốc lõm,
    tay cầm súng lục mặt vát có rãnh ngón, bản lề gập có khớp tròn và nút, báng khung gập khoét lỗ, má tì có khe chỉnh, đệm vai."""
    B=B or Nhe(_goc('Mount_Stock'))
    k=B.dun(KHUNG_NGOAI,-.2,.2,vat=.035)
    k=B.tru(k,_lom(B,LO_CO,2.97,-.76,1.2,.14,.28))
    k=_khoet_bang(B,k)
    for x in(4.6,4.95,5.3,5.65,6.0): k=B.tru(k,B.dun(H.cham([(x-.13,-.42),(x+.13,-.42),(x+.13,-.35),(x-.13,-.35)],.03),-.5,.5))   # khe gắn phụ kiện
    for x1,x2 in((4.75,5.15),(5.25,5.65),(5.75,6.15)): k=B.tru(k,B.dun(H.cham([(x1,-.31),(x2,-.31),(x2,-.26),(x1,-.26)],.02),-.5,.5))   # khe thủng dài mép trên
    k=B.tru(k,_hai(B,H.cham([(2.95,-.28),(4.35,-.28),(4.35,-.55),(3.6,-.6),(2.95,-.62)],.03),.18,.4))                    # mảng lõm hông
    k=_oc_lom(B,k,[(2.12,-.42),(3.1,-.45),(4.5,-.47),(6.2,-.46)],.2)
    k=B.gop(k,B.dun(H.cham([(3.24,-.9),(3.32,-.9),(3.3,-1.02),(3.24,-1.02)],.01),-.04,.04,vat=.008))                    # vấu nhỏ trước vòng cò
    B.ra('khung','R_den',k,.0065,40000)
    B.ra('khoen','R_thep',B.gop(B.tien([(-.6,.03),(-.53,.03)],(5.97,0,0),'z',6),B.dun(H.cham([(5.92,-.66),(6.02,-.66),(6.02,-.6),(5.92,-.6)],.012),-.04,.04,vat=.006)),.003,1200)   # khoen dây đeo
    k=B.tru(B.dun(TAY_CAM,-.16,.16,vat=.06),B.hop(2.25,3.55,-.126,.126,-.66,.6),B.dun(VONG_NGOAI,-.072,.072))
    k=B.tru(k,_hai(B,H.cham([(2.12,-1.0),(2.4,-1.0),(2.32,-1.4),(2.06,-1.4)],.03),.14,.3))                               # mặt lõm hai má tay cầm
    B.ra('tay_cam','R_den',k,.005,12000)
    B.ra('khop_tron','R_den',B.tien([(-.17,.1),(-.15,.115),(.15,.115),(.17,.1)],(1.97,0,-.45),'y',8),.004,2000)           # khớp tròn của bản lề
    B.ra('nut_gap','R_thep',B.tien([(-.2,.05),(-.16,.05)],(1.97,0,-.45),'y',8),.003,600)                                # nút nhả bản lề
    k=B.dun([(.85+(x-.85)*.985,-.72+(z+.72)*.985) for x,z in GAP_NGOAI],-.1,.1,vat=.025)                       # ảnh vẽ báng gập nhỏ hơn 1,5%
    for L in GAP_LO:
        cx=sum(x for x,_ in L)/len(L);cz=sum(z for _,z in L)/len(L)
        k=B.tru(k,B.dun([(cx+(x-cx)*1.05,cz+(z-cz)*1.05) for x,z in L],-.3,.3))                                      # ảnh vẽ lỗ khoét to hơn
    k=B.gop(k,B.dun(H.cham([(1.72,-.6),(1.9,-.6),(1.9,-.29),(1.72,-.29)],.03),-.15,.15,vat=.02))                          # khối bản lề
    B.ra('bang_gap','R_den',k,.005,16000)
    B.ra('dem_gap','R_dem',B.dun(H.cham([(-.11,-.265),(-.11,-1.33),(.04,-1.33),(.04,-.265)],.02),-.16,.16,vat=.03),.005,4000)
    B.ra('num_chinh','R_thep',B.gop(B.tien([(-.2,.065),(-.08,.065)],(.18,0,-.42),'y',8),B.tien([(.08,.065),(.2,.065)],(.18,0,-.42),'y',8)),.003,2000)
    k=B.dun(H.cham([(.45,-.25),(.5,-.14),(.75,-.105),(1.58,-.105),(1.65,-.15),(1.6,-.26)],{2:.02,3:.02}),-.14,.14,vat=.035)
    k=B.tru(k,B.dun(H.cham([(.85,-.2),(1.35,-.2),(1.35,-.15),(.85,-.15)],.02),-.3,.3))                                  # khe chỉnh má tì
    B.ra('goi_gap','R_den',k,.005,4000)

# ---------------- băng đạn: số đo theo tọa độ súng, dời về quanh Mount_Mag ----------------
def _bang_dan(H_,B=None,d=0.0):
    """Băng đạn thép theo ảnh: thân vát góc trước trên, hai gân dập nổi hai hông, môi tiếp đạn và viên đạn ló trên miệng, đế có gờ nhô trước sau.
    Phần trên cắm vào ổ: môi chạm trần ổ (lấn 0,4 mm)."""
    B=B or Nhe(_goc('Mount_Mag'));x0,x1=X1_O+.008,X2_O-.008;w=KHOP['dan']['rong'][1]-.005;zt=-.37;zb=zt-H_;tran=Z_MB+KHOP['dan']['sau']
    P=[(x0,zt),(x0,zb),(x1,zb),(x1,zt-.07)] if not d else [(x0,zt),(x0,-.9),(x0-d,-.94),(x0-d,zb),(x1+d,zb),(x1+d,-.78),(x1,-.74),(x1,zt-.07)]   # băng 10 viên loe ra dưới hộp băng như ảnh
    k=B.dun(H.cham(P,{0:.02}),-w,w,vat=.016)
    k=B.tru(k,B.dun([(x0+.04,zt+.1),(x0+.04,zt-.025),(x1-.04,zt-.085),(x1-.04,zt+.1)],-w+.022,w-.022))                    # lòng miệng băng
    for x in(x0+.17-d*.5,x0+.6+d*.5): k=B.gop(k,_hai(B,H.cham([(x-.024,zb+.09),(x+.024,zb+.09),(x+.024,-.9),(x-.024,-.9)],.016),w-.004,w+.014))   # hai gân dập nổi
    B.ra('than_bang','R_bang',k,.004,12000)
    L=H.cham([(x0+.02,zt-.03),(x0+.02,tran),(x0+.2,tran),(x0+.5,zt+.02),(x0+.62,zt-.03)],{2:.03})
    B.ra('moi','R_bang',_hai(B,L,w-.05,w-.018),.003,2000)                                                              # môi tiếp đạn
    B.ra('vien','C',B.tien([(x0+.05,.042),(x0+.52,.042),(x0+.56,.036),(x0+.66,.028),(x0+.72,.012)],(0,0,zt+.008),n=8),.003,1500)   # viên đạn trên cùng
    B.ra('de_bang','R_bang',B.dun(H.cham([(x0-.04-d,zb+.012),(x1+.05+d,zb+.012),(x1+.06+d,zb-.03),(x1+.04+d,zb-.07),(x0-.03-d,zb-.07),(x0-.05-d,zb-.03)],.012),-w-.014,w+.014,vat=.012),.004,3000)
def dan_5(B=None): _bang_dan(1.02,B)
def dan_10(B=None): _bang_dan(1.42,B,.03)

# ---------------- đầu nòng ----------------
def dau_ren(B=None):
    """Ren đầu nòng lộ như ảnh: bảy vòng ren trên cổ nòng, vành chặn sau."""
    B=B or Nhe(_goc('Mount_Muzzle'));r=khop.CO_NONG[LOP][0];x=12.3
    P=[(x-.15,r+.012)]
    for i in range(7): t=x-.135+i*.02;P+=[(t,r+.012),(t+.01,r+.022)]
    P+=[(x-.006,r+.012),(x,r+.004)]
    B.ra('ren','R_thep',B.tru(B.tien(P,n=12),B.tien([(x-.2,r-khop.LAN),(x+.1,r-khop.LAN)],n=12)),.003,4000)
def dau_ham_hai_buong(B=None):
    """Hãm giật hai buồng theo ảnh (130 x 50 mm): cổ sáu mặt trùm cổ nòng, thân vuông vát góc, hai cửa xả thông ngang, vách giữa có lỗ, mặt trước có lỗ phụ."""
    B=B or Nhe(_goc('Mount_Muzzle'));r=khop.CO_NONG[LOP][0];x=12.3
    k=B.tien([(x-.15,.165),(x+.22,.165)],n=6)
    w=.25;c=.075;s=[(-w+c,w),(-w,w-c),(-w,-w+c),(-w+c,-w),(w-c,-w),(w,-w+c),(w,w-c),(w-c,w)]
    k=B.gop(k,B.loft([(x+.2,[(a*.88,b*.88) for a,b in s]),(x+.24,s),(x+1.12,s),(x+1.16,[(a*.88,b*.88) for a,b in s])]))
    k=B.tru(k,B.dun(H.cham([(x+.34,-.17),(x+.66,-.17),(x+.66,.17),(x+.34,.17)],.03),-.6,.6),B.dun(H.cham([(x+.76,-.15),(x+1.0,-.15),(x+1.0,.15),(x+.76,.15)],.03),-.6,.6))
    k=B.tru(k,B.tien([(x-.2,r-khop.LAN),(x+.25,r-khop.LAN)],n=12),B.tien([(x+.2,.075),(x+1.3,.075)],n=8))
    k=B.tru(k,B.tien([(-.6,.03),(.6,.03)],(x+.71,0,0),'y',8))                                                           # lỗ vách giữa
    k=B.tru(k,B.tien([(-.1,.032),(.1,.032)],(x+1.16,0,.15),'x',8))                                                      # lỗ phụ mặt trước
    B.ra('ham','R_thep',k,.004,9000)

PK=dict(bang=dict(oliu=bang_oliu,cat=bang_cat,khung=bang_khung),dan={'5':dan_5,'10':dan_10},dau=dict(ren=dau_ren,ham_hai_buong=dau_ham_hai_buong))
def _n(f,ten=None): return lambda:f(Net(_goc(ten) if ten else (0,0,0)))
NET={'than_may':_n(than_may),'nong':_n(nong),'khoa_nong':_n(khoa),'day':_n(day),'vong_co':_n(vong_co),'co':_n(co_),
     'bang_oliu':_n(bang_oliu,'Mount_Stock'),'bang_cat':_n(bang_cat,'Mount_Stock'),'bang_khung':_n(bang_khung,'Mount_Stock'),
     'dan_5':_n(dan_5,'Mount_Mag'),'dan_10':_n(dan_10,'Mount_Mag'),'dau_ren':_n(dau_ren,'Mount_Muzzle'),'dau_ham_hai_buong':_n(dau_ham_hai_buong,'Mount_Muzzle')}
CAU_HINH={'mac_dinh':[],
          'khung_den':['bang_khung','dan_10','dau_ham_hai_buong','kinh_ong_dai'],
          'cat':['bang_cat','dan_10','dau_giam_thanh','kinh_lang_tru']}
TEN_CAU_HINH={'mac_dinh':'Mặc định (khung ô-liu)','khung_den':'Khung nhôm đen, ống dài','cat':'Khung cát, giảm thanh'}
TEN_MON={'bang_oliu':'Khung báng ô-liu','bang_cat':'Khung báng cát','bang_khung':'Khung nhôm đen, báng gập','dan_5':'Băng 5 viên','dan_10':'Băng 10 viên',
         'dau_ren':'Ren đầu nòng','dau_ham_hai_buong':'Hãm giật hai buồng'}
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
BAY={'bang_oliu':((2.81,0,-.68),(260,202.7)),'bang_khung':((2.81,0,-.68),(243,321.3)),'bang_cat':((2.81,0,-.68),(224.5,434.5)),
     'dan_5':((3.48,0,-.37),(332,567.2)),'dan_10':((3.48,0,-.37),(452.5,576.6)),'dau_ham_hai_buong':((12.15,0,0),(1077,200))}

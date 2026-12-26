"""Khẩu 17: AWM (tên làm việc; tên trong game đặt sau). Súng bắn tỉa lên đạn tay, thân máy thép, khung báng nhựa, băng đạn rời.
Lượt 3 (26/12/2026): dựng lại hình kiểu mặt vát theo từng cụm phóng to của ảnh mẫu, chi tiết mảnh in từ bản nét (NET), theo chuẩn khớp
(khung mục 7, khop.py). Mỗi bộ phận viết một lần với bộ dựng B: B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/17-awm.png (1344 x 756). Góc máy và số đo dáng giữ từ lượt 1 (đọc trên lưới, chồng bóng dáng).
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.
Tỉ lệ và cách xếp khối của cả khẩu lấy theo bốn ảnh tham khảo chủ dự án gửi 26/12/2026 (thiet-ke-2/sung/20-khau/17-awm/tham-khao; chỉ lấy hình, không lấy chất liệu hay màu):
thân máy nằm lọt vào báng, nòng ngắn hơn ảnh tháo rời, báng sau dài hơn, chỉ thấy một vòng cò, băng đạn và hãm giật nhỏ lại. Hình của từng món vẫn theo ảnh tháo rời.

Nguồn số:
- Thân máy, nòng, khóa nòng, đáy (vòng cò, hộp băng đạn, thanh trước): phần BASE của ảnh, đo trên lưới của máy ảnh ANH_MAU.
- Ba khung báng: dáng từ ảnh, đặt đều một tỉ lệ cho vừa thân máy. Khung đen gồm cả tay cầm và báng gập.
- Băng 5 và 10 viên: dáng từ ảnh, rộng theo thân máy. Hãm giật hai buồng: dáng từ ảnh tháo rời, cỡ theo ảnh cả khẩu.
- Bề dày ngang (trục Y) là số ước theo súng thật cùng loại; một ảnh ba phần tư không cho số đó.

Chuẩn khớp của khẩu này:
- Ray chuẩn liền thân máy (súng thật có ray), Mount_Optic ở giữa ray. Không có thước ngắm cơ.
- Khung báng ôm thân máy và đáy, bắt vít từ dưới lên ở thanh trước: Mount_Stock ở mặt dưới thanh trước, hướng ra là xuống (như khẩu Kar98k).
  Báng có lòng máng thân máy, ổ cho cụm cò và hộp băng đạn; vòng cò là của thân (báng chỉ có lỗ ngón tay quanh nó).
- Mount_Mag ở miệng ổ băng đạn dưới hộp băng đạn. Món mặc định: băng 5 viên.
- Mount_Muzzle ở miệng nòng, sau cổ nòng chuẩn lớp súng trường. Món mặc định: vòng che ren.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang là số ước theo độ sáng từng mặt trong ảnh.
- Vì theo tỉ lệ của ảnh cả khẩu nên thân, băng đạn, hãm giật không còn trùng cỡ với ảnh tháo rời (nòng ngắn hơn 17%, băng 5 viên thấp hơn 22%).
- Góc máy khai 38 / 17,4 không phải góc thật của ảnh tháo rời: hướng cạnh ngang trên năm món (hai băng đạn, hai mũi báng, ray) cho khoảng 34 / 20,5,
  miệng giảm thanh cho 33,5 / 19,2. Lệnh goc_may.py kiem vẫn đạt ở góc cũ vì vài mốc dùng số đo ước. Đã thử 34 / 20,5: thân, băng đạn, hãm giật trùng kém hơn,
  báng ngang hoặc hơn 1 đến 2%, nên giữ góc cũ và không nâng chiều cao. So với ba ảnh ngang của cả khẩu (đơn vị: đệm vai tới mũi báng), súng đang CAO hơn ảnh chứ không thấp:
  đệm vai 0,193 (ảnh 0,157 đến 0,186), mũi báng 0,074 (0,058 đến 0,066), trục nòng tới đáy tay cầm 0,206 (0,173 đến 0,194), tới đáy băng 5 viên 0,183 (0,123 đến 0,141).
- Báng gập của khung đen chỉ tháo rời được (THAO), chưa có động tác gập.
- Mặt trái thân máy theo súng thật (không cửa thoát vỏ, có nút hãm khóa nòng); ảnh tháo rời không cho mặt trái.
- Khung đen 1.600 tam giác, vượt mức 1.200 một phụ kiện: món này gồm thân khung, tay cầm, bản lề, báng gập, má tì, đệm.
- Thân và nòng 2.980 tam giác, dưới mức 4.500: thân máy AWM ít chi tiết nổi; chi tiết mảnh (khe ghép, ốc, rãnh cò) in từ bản nét."""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='AWM: bắn tỉa lên đạn tay, khung báng nhựa ô-liu'
X_M=10.6                                          # miệng nòng: tỉ lệ nòng, báng theo bốn ảnh tham khảo cả khẩu (17-awm/tham-khao); ảnh tháo rời vẽ nòng dài hơn
DAI=X_M
LOP='truong'
VAT_LIEU_RIENG={'R_oliu':dict(ten='Olive Polymer',kieu='nhua',mau='556148'),'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='B6A282'),
                'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='66686A'),'R_den':dict(ten='Black Chassis',kieu='nhua',mau='333537'),
                'R_dem':dict(ten='Rubber Pad',kieu='nhua',mau='3A3C3E'),
                'R_khoa':dict(ten='Bolt Steel',kieu='thep',mau='74777B'),
                'R_thep':dict(ten='Action Steel',kieu='thep',mau='626568')}

Z_MB=-.69                                         # miệng ổ băng đạn (mặt dưới hộp băng đạn); phần sau hộp thòng xuống thành vành ôm băng
X1_O,X2_O=3.475,4.365                             # đầu sau, đầu trước lòng ổ
X_O=(X1_O+X2_O)/2
X_VIT,Z_VIT=5.12,-.49                             # vít trước: báng bắt vào thanh trước ở đây (dưới trụ vít)
KHOP=dict(dan=dict(sau=.405,rong=(.445,.145)),      # ổ băng đạn: lòng 89 x 29 mm, sâu 34 mm tới trần ổ
          bang=dict(sau=.9,rong=(5.45,.235)))       # lòng máng của báng: từ vít trước lên tới mép trên báng, dài cả báng
DIEM={'Mount_Optic':(4.28,0,.335),
      'Mount_Muzzle':(X_M,0,0),
      'Mount_Mag':(X_O,0,Z_MB),
      'Mount_Stock':((X_VIT,0,Z_VIT),(0,0,-1)),
      'Grip':(2.3,0,-.85),'SupportHand':(6.0,0,-.4),'MuzzlePoint':(X_M,0,0),'EjectPoint':(4.07,-.17,.07),'AimPoint':(2.6,0,.72)}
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
    def mat(s,V,LO,C,D=()): return _mat_nhe(V,LO,C,D)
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
    def mat(s,V,LO,C,D=()): return _mat_net(V,LO,C,D)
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
    k=B.tien([(5.28,.17),(5.30,.182),(5.44,.182),(5.46,.17),(5.5,.17)],n=12)
    k=B.tru(k,_hai(B,[(5.31,-.12),(5.43,-.12),(5.43,.12),(5.31,.12)],.168,.4))                                            # hai mặt vặn khóa trên vòng hãm nòng
    k=B.gop(k,B.tien([(5.48,.176),(5.56,.176),(5.95,.154),(X_M-.32,.13)],n=8))                                               # thân tám mặt
    k=B.gop(k,B.tien([(X_M-.34,.124),(X_M-.31,.132),(X_M-.17,.132),(X_M-.14,.118)],n=12))                                      # bậc tròn trước ren
    B.ra('nong','R_thep',k,.005,16000)
def chup_khoa(B):
    """Chụp đuôi khóa nòng: tròn ba bậc có vòng, chốt báo lên đạn. Món riêng vì chỉ lùi, tới cùng khóa nòng, không xoay theo tay khóa."""
    k=B.tien([(2.49,.06),(2.5,.11),(2.53,.15),(2.57,.163),(2.76,.163),(2.78,.152),(2.8,.152),(2.82,.163),(2.84,.163)],n=12)
    k=B.gop(k,B.tien([(2.83,.172),(2.85,.18),(2.92,.18),(2.94,.17)],n=12))
    k=B.gop(k,B.dun(H.cham([(2.6,.13),(2.7,.13),(2.7,.2),(2.62,.2)],{2:.015,3:.015}),-.032,.032,vat=.006))                 # chốt báo lên đạn
    if B.net: _khe(k,X.hop(2.6,2.608,-.3,.3,-.3,.3,.001))
    B.ra('chup','R_thep',k,.004,9000)
def khoa(B):
    """Khóa nòng: thân trụ có rãnh lộ qua cửa thoát vỏ, tay khóa cong, núm to mặt vát. Xoay quanh trục nòng rồi lùi."""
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
    k=B.gop(k,B.dun(H.cham([(2.47,-.655),(3.5,-.655),(3.5,-.52),(2.47,-.52)],{0:.03,3:.03}),-.12,.12,vat=.012))   # thanh dưới
    k=B.gop(k,B.hop(3.17,3.33,-.09,.09,-.515,-.25,.01))                                                              # hộp cò
    mc=lambda zb,w=.16,c=.05: [(-w,-.25),(-w,zb+c),(-w+c,zb),(w-c,zb),(w,zb+c),(w,-.25)]
    k=B.gop(k,B.loft([(3.45,mc(-.74)),(3.86,mc(-.74)),(4.08,mc(Z_MB)),(4.6,mc(-.5))]))                                # hộp băng đạn: đáy vát chéo lên phía trước, mép dưới vát
    k=B.gop(k,_hai(B,H.cham([(3.45,-.25),(3.53,-.25),(3.53,-.72),(3.45,-.72)],{2:.02}),.15,.176))                      # gờ đứng sau của vách hộp
    k=B.gop(k,B.dun([(4.55,-.38),(4.55,Z_VIT),(5.18,Z_VIT),(5.24,-.45),(5.24,-.38)],-.14,.14,vat=.014))                 # thanh trước
    k=B.gop(k,B.dun(H.cham([(5.04,-.4),(5.2,-.4),(5.2,-.24),(5.04,-.24)],{0:.02,1:.02}),-.11,.11,vat=.012))     # trụ vít trước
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
def _gon(P): return [(2.96+(x-2.945)*.75,-.6+(z+.6)*.62) for x,z in P]                 # vòng cò gọn lại để nằm lọt trong vòng nhựa của báng: lắp vào chỉ thấy một vòng cò
def vong_co(B):
    ngoai=[(2.51,-.6),(2.48,-.76),(2.51,-.9),(2.59,-.99),(2.7,-1.055),(2.85,-1.085),(3.05,-1.085),(3.2,-1.05),(3.3,-.97),(3.37,-.87),(3.4,-.74),(3.4,-.6)]
    trong=[(2.58,-.58),(2.55,-.76),(2.58,-.86),(2.65,-.94),(2.74,-.985),(2.86,-1.0),(3.03,-1.0),(3.14,-.97),(3.21,-.91),(3.25,-.83),(3.27,-.74),(3.27,-.58)]
    B.ra('vong','R_thep',B.tru(B.dun(_gon(_min(ngoai)),-.065,.065,vat=.012),B.dun(_gon(_min(trong)),-.2,.2)),.004,6000)
def co_(B):
    k=B.dun([(2.77,-.45),(2.86,-.45),(2.88,-.6),(2.87,-.72),(2.84,-.77),(2.79,-.815),(2.8,-.75),(2.8,-.69),(2.79,-.6)],-.025,.025,vat=.008)
    if B.net:
        for i in range(4): _khe(k,X.hop(2.83,2.9,-.016+i*.011-.002,-.016+i*.011+.002,-.8,-.6,.001))
    B.ra('la_co','R_thep',k,.003,4000)
def than_sung(co):
    B=Nhe()
    bo('than_may');than_may(B);khop.ray(3.24,5.34,DIEM['Mount_Optic'][2],'R_thep')
    bo('nong');nong(B);khop.co_nong(X_M,LOP,'R_thep')
    bo('khoa_nong');khoa(B)
    bo('chup_khoa');chup_khoa(B)
    bo('day');day(B)
    bo('vong_co');vong_co(B)
    bo('co');co_(B)

# ---------------- khung báng: số đo theo tọa độ súng, dời về quanh Mount_Stock lúc ra khối ----------------
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
VONG_NGOAI=_gon([(2.48,-.6),(2.44,-.76),(2.48,-.9),(2.57,-1.0),(2.68,-1.06),(2.85,-1.085),(3.05,-1.085),(3.21,-1.055),(3.32,-.98),(3.39,-.88),(3.42,-.74),(3.42,-.6)])
# ---------------- hông nhiều mặt vát: mỗi điểm (x, z, nửa bề dày) là một đỉnh thật, tam giác giữa các điểm là một mặt ----------------
def _tam_giac(V,LO,C,D=()):
    """V: đường bao, LO: các lỗ xuyên, C: các đường gãy, D: điểm lẻ; mọi điểm là (x,z,nửa dày), điểm trùng (x,z) lấy số khai trước.
    Trả về điểm, tam giác, hình phẳng."""
    from mathutils.geometry import delaunay_2d_cdt
    from shapely.geometry import Polygon,Point
    P=[];so={}
    def d(p):
        k=(round(p[0],4),round(p[1],4))
        if k not in so: so[k]=len(P);P.append(tuple(p))
        return so[k]
    E=[]
    for q in [V,*LO]: i=[d(p) for p in q];E+=list(zip(i,i[1:]+i[:1]))
    for q in C: i=[d(p) for p in q];E+=list(zip(i,i[1:]))
    for p in D: d(p)
    v,_,T,goc,_,_=delaunay_2d_cdt([Vector(p[:2]) for p in P],E,[],0,1e-5)
    assert len(v)==len(P),'đường gãy cắt nhau';ten=[g[0] for g in goc];hinh=Polygon([p[:2] for p in V],[[p[:2] for p in q] for q in LO]);R=[]
    for t in T:
        t=[ten[i] for i in t];c=[sum(P[i][k] for i in t)/3 for k in(0,1)]
        if hinh.contains(Point(c)): R.append(t)
    return P,R,hinh
def _mat_nhe(V,LO,C,D):
    P,T,_=_tam_giac(V,LO,C,D);n=len(P);dem={}
    for t in T:
        for a,b in zip(t,t[1:]+t[:1]): dem[(a,b)]=1
    Fs=[tuple(t) for t in T]+[tuple(i+n for i in t[::-1]) for t in T]+[(b,a,a+n,b+n) for a,b in dem if (b,a) not in dem]
    return H._ob([(x,-h,z) for x,z,h in P]+[(x,h,z) for x,z,h in P],Fs)
def _mat_net(V,LO,C,D,r=.008):
    import numpy as np
    from scipy.ndimage import distance_transform_edt
    P,T,hinh=_tam_giac(V,LO,C,D);E=X._canh(hinh.buffer(-r,join_style=2))
    def f(x,y,z):
        u,v=x.ravel().astype(float),z.ravel().astype(float);h=np.full((len(u),len(v)),np.nan);k=np.ones_like(h)
        for t in T:
            a,b,c=(np.array(P[i]) for i in t);n=np.cross(b-a,c-a);xs,zs=[q[0] for q in(a,b,c)],[q[1] for q in(a,b,c)]
            i0,i1=np.searchsorted(u,[min(xs)-1e-6,max(xs)+1e-6]);j0,j1=np.searchsorted(v,[min(zs)-1e-6,max(zs)+1e-6])
            if i1<=i0 or j1<=j0: continue
            U,W=np.meshgrid(u[i0:i1],v[j0:j1],indexing='ij');tr=np.ones(U.shape,bool);s=np.sign(n[2])
            for p,q in((a,b),(b,c),(c,a)): tr&=((q[0]-p[0])*(W-p[1])-(q[1]-p[1])*(U-p[0]))*s>=-1e-7
            hh=a[2]-(n[0]*(U-a[0])+n[1]*(W-a[1]))/n[2];h[i0:i1,j0:j1][tr]=hh[tr];k[i0:i1,j0:j1][tr]=abs(n[2])/np.linalg.norm(n)
        g=distance_transform_edt(np.isnan(h),return_distances=False,return_indices=True);h=h[tuple(g)];k=k[tuple(g)]
        d=X._sdf2(E,u,v)-r;return -X._smin(-d.astype(X.F)[:,None,:],-((np.abs(y)-h[:,None,:].astype(X.F))*k[:,None,:].astype(X.F)),.01)
    x,z,h=zip(*P);return X.S(f,[min(x),-max(h),min(z)],[max(x),max(h),max(z)])
def _dia_oc(B,P,y,r=.05):
    """Ốc đĩa to nằm lõm trong hông, chỉ có ở bản nét (in thành hình): P=[(x,z)], y: mặt đáy hốc. Trả về khối khoét hốc."""
    for x,z in P:
        for q in(-1,1):
            s=X.tien([(-.03,r-.008),(0,r-.008),(.006,r-.014)],(0,0,0),'y',.002)
            s=X.S(lambda a,b,c,q=q,x=x,z=z,s=s:s.f(a-X.F(x),b*q-X.F(y),c-X.F(z)),[x-r,min(q*(y-.03),q*(y+.006)),z-r],[x+r,max(q*(y-.03),q*(y+.006)),z+r])
            s=s-X.dun(X.luc(x,z,r*.42,15),q*(y-.012),q*(y+.1),'y',.0015);X.M('oc','O',s.doi(*[-g for g in B.goc]),.0025,700)

def _L(P):
    """Xếp báng theo ảnh cả khẩu: số đo trên ảnh tháo rời được nâng lên (mép trên 12 mm, phần dưới 5 mm) để thân máy nằm lọt vào báng, và báng sau dài thêm 25 mm."""
    k=lambda v: max(0,min(1,v))
    return [(q[0]-.25*k(1.56-q[0]),q[1]+.05+.07*k((q[1]+.57)/.43),*q[2:]) for q in P]
def _khoet_bang(B,k,w=.21):
    """Lòng máng thân máy và nòng, ổ cụm cò, ổ hộp băng đạn, ổ thanh trước, khe vòng cò: chung cho ba khung báng. Nửa trước máng hẹp lại để vách dày thật."""
    k=B.tru(k,B.hop(2.9,5.8,-.184,.184,-.266,.6),B.hop(5.7,6.32,-.166,.166,-.22,.6),B.hop(2.25,3.55,-.126,.126,-.27,.6),B.hop(2.46,3.55,-.126,.126,-.66,.6),B.hop(3.44,4.62,-.166,.166,-1.6,.6))
    k=B.tru(k,B.loft([(6.25,U_TRUOC),(6.8,U_TRUOC)],0))                                                                # miệng máng chữ U ở mặt trước
    return B.tru(k,B.hop(4.54,5.25,-.146,.146,Z_VIT+.004,.6),B.dun(VONG_NGOAI,-.072,.072))
U_TRUOC=[(-.16,.2),(-.16,-.06),(-.125,-.15),(-.05,-.2),(.05,-.2),(.125,-.15),(.16,-.06),(.16,.2)]
LO_CO=_L([(2.68,-.68),(2.68,-.87),(2.75,-.94),(3.1,-.94),(3.22,-.87),(3.25,-.74),(3.12,-.66),(2.84,-.63)])
# Báng nhựa: số đọc trên ảnh mẫu qua máy ảnh (điểm ảnh -> x, z ở mặt hông), nửa dày ước theo độ sáng từng mặt.
BANG_NGOAI=[(.42,-1.05,.165),(1.16,-1.05,.165),(1.48,-1.07,.165),(1.8,-1.305,.14),(1.93,-1.315,.135),(2.1,-1.37,.135),(2.25,-1.415,.145),(2.42,-1.425,.15),(2.48,-1.39,.15),(2.54,-1.04,.16),
    (2.62,-1.0,.15),(2.78,-.98,.13),(3.1,-.98,.13),(3.3,-.89,.135),(3.46,-.805,.165),(3.52,-.8,.17),(3.6,-.71,.18),(3.72,-.715,.18),(3.83,-.785,.185),(4.2,-.745,.185),(4.7,-.585,.195),
    (6.42,-.572,.2),(6.46,-.54,.2),(6.46,-.2,.205),(6.42,-.14,.212),(4.3,-.185,.212),(3.2,-.185,.212),(3.0,-.185,.2),(2.94,-.25,.2),(2.6,-.3,.11),(1.7,-.325,.1),(.42,-.325,.1)]
VANH=[(1.56,-1.02,.19),(1.62,-.79,.21),(1.76,-.64,.212),(1.97,-.54,.212),(2.24,-.52,.208),(2.47,-.57,.205),(2.62,-.62,.2),(2.5,-.92,.176),(2.34,-1.13,.17),(1.9,-1.17,.165)]   # mép ngoài lòng chảo quanh lỗ ngón cái
LO_NGON=[(2.035+.265*math.cos(2*math.pi*(i+.5)/10),-.855+.235*math.sin(2*math.pi*(i+.5)/10),.05) for i in range(10)]
GAY=[[(.42,-.42,.205),(1.1,-.42,.21),(1.7,-.415,.207),(2.58,-.375,.2),(2.94,-.25,.2)],                                  # mép nóc báng rồi dốc lên máng
     [(.42,-1.0,.2),(1.16,-1.0,.2),(1.56,-1.02,.19)],VANH+VANH[:1],
     [(2.62,-.62,.2),(2.95,-.565,.208),(3.28,-.57,.214),(3.46,-.74,.198)],                                              # mép thân trên vòng cò
     [(4.24,-.24,.23),(3.93,-.69,.2)],[(4.46,-.24,.212),(4.7,-.53,.227)],                                               # hai nếp gãy chéo sau ốp trước
     [(4.7,-.53,.227),(6.42,-.52,.227),(6.42,-.185,.227),(4.6,-.235,.227)]]
DIEM_BANG=[(1.25,-.72,.216),(.8,-.8,.204),(3.6,-.5,.234),(3.3,-.26,.222),(2.66,-.93,.134),(3.0,-.36,.214)]
OC_BANG0=[(.71,-.94),(.97,-.48),(1.11,-.49),(1.49,-.47),(2.3,-.45),(2.37,-1.215),(3.3,-.5),(4.22,-.52),(5.13,-.44),(5.97,-.43)]
BANG_NGOAI,VANH,LO_NGON,DIEM_BANG,OC_BANG=map(_L,(BANG_NGOAI,VANH,LO_NGON,DIEM_BANG,OC_BANG0));GAY=[_L(q) for q in GAY]
def _bang_kieu_awm(m,B=None):
    """Khung báng nhựa kiểu AWM theo ảnh: hông nhiều mặt vát thật (lòng chảo quanh lỗ ngón cái, dốc cổ báng, nếp gãy sau ốp trước), máng có khe tay khóa và hai bậc,
    rãnh dọc và hốc trước có chốt, mấu vuông ở gót, đệm vai, gối má; ốc đĩa in từ bản nét."""
    B=B or Nhe(_goc('Mount_Stock'))
    k=B.mat(BANG_NGOAI,[LO_NGON],GAY,DIEM_BANG)
    k=B.gop(k,B.dun(H.cham(_L([(.42,-.98),(.42,-1.285),(.84,-1.365),(.84,-.98)]),{2:.045}),-.135,.135,vat=.018))             # mấu vuông ở gót
    k=B.tru(k,B.dun(LO_CO,-.5,.5));k=_khoet_bang(B,k)
    k=B.tru(k,B.dun([(3.0,-.34),(3.16,-.34),(3.16,.2),(3.0,.2)],-.4,-.12),B.dun([(3.42,-.18),(4.12,-.18),(4.2,-.1),(4.2,.2),(3.42,.2)],-.4,-.15))   # khe tay khóa, bậc thấp của vách phải
    k=B.tru(k,B.dun([(3.42,-.12),(4.05,-.12),(4.1,-.08),(4.1,.2),(3.42,.2)],.15,.4))                                   # bậc của vách trái
    k=B.tru(k,_hai(B,_L([(4.6,-.34),(6.2,-.3),(6.2,-.225),(4.6,-.27)]),.2,.4))                                               # rãnh dọc ốp trước
    k=B.tru(k,_hai(B,H.cham(_L([(6.14,-.45),(6.41,-.45),(6.41,-.24),(6.14,-.24)]),.06),.11,.4))                             # hốc trước
    k=B.tru(k,_hai(B,_L([(.4,-.61),(.75,-.61),(.75,-.41),(.4,-.41)]),.165,.4))                                             # hốc núm chỉnh gối má
    if B.net:
        for x,z in OC_BANG:
            h=_nua_day(x,z);k=B.tru(k,_hai(B,X.tron(x,z,.054),h-.02,h+.1));_dia_oc(B,[(x,z)],h-.014,.054)
    B.ra('khung',m,k,.0065,40000)
    B.ra('chot_truoc','R_thep',B.tien([(-.185,.03),(.185,.03)],(6.29,0,-.29),'y',6),.003,800)
    B.ra('num_ma','R_dem',B.tien([(-.2,.045),(.2,.045)],(.38,0,-.44),'y',8),.003,1200)
    B.ra('dem_vai','R_dem',B.dun(_L([(.09,-.24),(.05,-.62),(.06,-.95),(.09,-1.36),(.34,-1.35),(.55,-1.3),(.56,-.2),(.5,-.155),(.24,-.14)]),-.208,.208,vat=.035),.005,5000)
    mc=lambda w,zd,t: [(-w,-.23),(-w,zd),(-w*.62,t-.015),(-w*.3,t),(w*.3,t),(w*.62,t-.015),(w,zd),(w,-.23)]
    B.ra('goi_ma','R_dem',B.loft([(.32,mc(.18,-.205,-.13)),(.46,mc(.207,-.175,-.05)),(1.31,mc(.207,-.175,-.05)),(1.46,mc(.17,-.205,-.12))],.004),.005,5000)
    k=B.gop(B.tien([(-.57,.035),(-.5,.035)],(6.2,0,0),'z',6),B.dun(H.cham([(6.14,-.64),(6.26,-.64),(6.26,-.57),(6.14,-.57)],.015),-.05,.05,vat=.008))
    B.ra('khoen','R_thep',B.tru(k,B.tien([(-.1,.016),(.1,.016)],(6.2,0,-.605),'y',6)),.003,1500)
def _nua_day(x,z):
    """Nửa bề dày của báng nhựa tại (x,z), nội suy trên tam giác chứa điểm."""
    P,T,_=_tam_giac(BANG_NGOAI,[LO_NGON],GAY,DIEM_BANG)
    for t in T:
        a,b,c=(P[i] for i in t);d=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1]);u=((x-a[0])*(c[1]-a[1])-(c[0]-a[0])*(z-a[1]))/d;v=((b[0]-a[0])*(z-a[1])-(x-a[0])*(b[1]-a[1]))/d
        if u>=0 and v>=0 and u+v<=1: return a[2]+u*(b[2]-a[2])+v*(c[2]-a[2])
    raise ValueError((x,z))
def bang_oliu(B=None): _bang_kieu_awm('R_oliu',B)
def bang_cat(B=None): _bang_kieu_awm('R_cat',B)
# Khung nhôm: (x, z, nửa dày) đọc trên ảnh mẫu
KHUNG_NGOAI=[(2.12,-.3,.17),(2.12,-.62,.16),(2.3,-.62,.16),(2.62,-.9,.15),(2.72,-.97,.13),(3.1,-.97,.13),(3.22,-.93,.135),(3.33,-.83,.17),(3.52,-.76,.19),(3.65,-.69,.195),(3.78,-.72,.195),(3.86,-.765,.195),(4.24,-.69,.195),(4.62,-.555,.17),
    (6.32,-.545,.16),(6.39,-.5,.165),(6.39,-.17,.19),(6.31,-.11,.19),(4.25,-.16,.19),(3.2,-.16,.19),(2.98,-.17,.185),(2.6,-.27,.12),(2.16,-.285,.12)]
KHUNG_GAY=[[(2.12,-.56,.2),(2.62,-.6,.205),(2.95,-.565,.205),(3.3,-.57,.205),(3.4,-.7,.2),(4.21,-.62,.205),(4.28,-.36,.215),(6.35,-.365,.21)],   # sống nổi từ cổ tới mũi, dưới sống là mặt nghiêng vào
    [(2.12,-.36,.2),(2.55,-.34,.2),(2.98,-.17,.185)],[(4.28,-.36,.215),(4.28,-.2,.21),(6.35,-.165,.205)],[(6.35,-.365,.21),(6.35,-.165,.205)]]
TAY_CAM=[(2.3,-.56,.12),(2.34,-.72,.1),(2.22,-.93,.095),(2.11,-1.15,.09),(2.0,-1.4,.09),(2.05,-1.465,.1),(2.34,-1.545,.11),(2.47,-1.535,.09),(2.49,-1.47,.08),(2.465,-1.39,.075),(2.525,-1.31,.075),(2.53,-1.21,.07),(2.59,-1.14,.07),(2.585,-1.07,.07),(2.65,-.98,.07),(2.7,-.88,.08),(2.7,-.56,.11)]
TAY_GAY=[[(2.6,-.6,.15),(2.53,-.91,.16),(2.36,-1.44,.155)],[(2.42,-.7,.14),(2.34,-.93,.16),(2.16,-1.36,.15),(2.36,-1.44,.155)],[(2.34,-.93,.16),(2.53,-.91,.16)]]
GAP_NGOAI=[(.3,-.3),(.3,-1.3),(.39,-1.33),(.71,-1.32),(.79,-1.28),(.81,-1.23),
    (.72,-1.05),(.77,-.94),(.85,-.86),(.94,-.81),(1.02,-.79),(1.36,-.79),(1.64,-.6),(2.0,-.6),(2.0,-.31),(1.38,-.3),(1.3,-.26),(1.3,-.16),(.6,-.16),(.5,-.2),(.43,-.25)]
GAP_LO=[[(.41,-1.14),(.52,-1.07),(.59,-1.07),(.66,-1.16),(.66,-1.19),(.56,-1.25),(.47,-1.26),(.41,-1.24)],
    [(.89,-.56),(.99,-.5),(1.21,-.5),(1.44,-.42),(1.49,-.45),(1.5,-.59),(1.47,-.62),(1.31,-.71),(1.22,-.73),(1.13,-.72),(.92,-.73),(.88,-.71)],
    [(.52,-.38),(.61,-.36),(.66,-.4),(.69,-.47),(.76,-.5),(.76,-.8),(.7,-.9),(.6,-.96),(.49,-.98),(.42,-.95),(.42,-.81),(.49,-.77),(.51,-.74),(.51,-.64),(.41,-.57),(.41,-.44)],
    [(1.62,-.37),(1.8,-.37),(1.8,-.5),(1.68,-.5),(1.62,-.45)]]
MANG_LOM=[(3.37,-.32),(4.19,-.3),(4.19,-.6),(3.86,-.66),(3.68,-.58),(3.47,-.6)]
def bang_khung(B=None):
    """Khung nhôm đen theo ảnh: hông gãy theo một sống từ cổ tới mũi, mảng lõm có viền, bốn khe thủng ở mỗi vách trước, bậc máng và khe tay khóa,
    tay cầm xiên thon có rãnh ngón và mặt vát, bản lề gập, báng khung khoét lỗ, má tì là vỏ cong, đệm vai dày hai lớp; ốc đĩa in từ bản nét."""
    B=B or Nhe(_goc('Mount_Stock'))
    k=B.mat(_L(KHUNG_NGOAI),[],[_L(q) for q in KHUNG_GAY],_L([(3.7,-.45,.205)]))
    k=B.tru(k,B.dun(LO_CO,-.5,.5));k=_khoet_bang(B,k)
    k=B.tru(k,B.dun([(3.0,-.34),(3.16,-.34),(3.16,.2),(3.0,.2)],-.4,-.12),B.dun([(3.42,-.18),(4.14,-.18),(4.2,-.1),(4.2,.2),(3.42,.2)],-.4,-.15))   # khe tay khóa, bậc thấp của vách phải
    for x1,x2 in((4.71,5.02),(5.11,5.43),(5.53,5.83),(5.94,6.25)): k=B.tru(k,B.dun(_L([(x1,-.285),(x2,-.285),(x2,-.222),(x1,-.222)]),-.5,.5))   # khe thủng ở hai vách
    k=B.tru(k,_hai(B,_L(MANG_LOM),.186,.4))                                                                                 # mảng lõm hông, viền là mép khối
    if B.net:
        for x,z,h in((2.4,-.45,.2),(3.28,-.48,.205),(5.13,-.445,.19),(5.95,-.445,.19)):
            (x,z,h),=_L([(x,z,h)]); k=B.tru(k,_hai(B,X.tron(x,z,.05 if x<3 else .036),h-.02,h+.1));_dia_oc(B,[(x,z)],h-.014,.05 if x<3 else .036)
    k=B.gop(k,B.dun(_L([(3.36,-.8),(3.47,-.76),(3.43,-.98),(3.35,-1.0)]),-.04,.04))                                        # vấu lẫy trước vòng cò
    B.ra('khung','R_den',k,.0065,40000)
    B.ra('khoen','R_thep',B.gop(B.tien([(-.55,.03),(-.48,.03)],(5.97,0,0),'z',6),B.dun(H.cham([(5.92,-.61),(6.02,-.61),(6.02,-.55),(5.92,-.55)],.012),-.04,.04)),.003,1200)   # khoen dây đeo
    k=B.tru(B.mat(_L(TAY_CAM),[],[_L(q) for q in TAY_GAY]),B.hop(2.25,3.55,-.126,.126,-.66,.6),B.dun(VONG_NGOAI,-.072,.072))
    B.ra('tay_cam','R_den',k,.005,12000)
    k=B.dun(_L([(.85+(x-.85)*.985,-.72+(z+.72)*.985) for x,z in GAP_NGOAI]),-.1,.1,vat=.025)                       # ảnh vẽ báng gập nhỏ hơn 1,5%
    for L in GAP_LO:
        cx=sum(x for x,_ in L)/len(L);cz=sum(z for _,z in L)/len(L)
        k=B.tru(k,B.dun(_L([(cx+(x-cx)*1.05,cz+(z-cz)*1.05) for x,z in L]),-.3,.3))                                      # ảnh vẽ lỗ khoét to hơn
    if B.net:
        for x in(.98,1.09,1.2): k=B.tru(k,_hai(B,_L([(x-.018,-.42),(x+.018,-.42),(x+.018,-.33),(x-.018,-.33)]),.08,.2))       # ba khe thước của má tì
    k=B.gop(k,B.dun(H.cham(_L([(1.9,-.66),(2.2,-.66),(2.2,-.27),(1.9,-.27)]),.03),-.165,.165,vat=.025))                     # khối bản lề
    B.ra('bang_gap','R_den',k,.005,16000)
    k=B.dun(_L([(-.03,-.3),(-.07,-.6),(-.07,-.95),(-.03,-1.3),(.05,-1.33),(.33,-1.29),(.34,-.24),(.1,-.2),(.03,-.22)]),-.16,.16,vat=.035)
    if B.net: _khe(k,X.hop(-.08,-.072,-.3,.3,-1.5,0,.001))
    B.ra('dem_gap','R_dem',k,.005,4000)
    B.ra('num_chinh','R_den',B.tien([(-.18,.05),(-.17,.08),(.17,.08),(.18,.05)],(.12,0,-.65),'y',8),.003,2000)
    P=[(-.155,-.2),(-.155,-.1),(-.105,-.03),(-.04,.0)];P=P+[(-y,z) for y,z in P[::-1]];Q=[(-.128,-.2),(-.128,-.11),(-.088,-.055),(-.034,-.03)];Q=Q+[(-y,z) for y,z in Q[::-1]];V=P+Q[::-1]
    B.ra('goi_gap','R_den',B.loft([(.3,V),(1.46,V)],0),.0045,6000)                                                    # má tì: vỏ cong mỏng, đầu trước hở

# ---------------- băng đạn: số đo theo tọa độ súng, dời về quanh Mount_Mag ----------------
def _bang_dan(H_,B=None,d=0.0):
    """Băng đạn thép theo ảnh: thân vát góc trước trên, hai gân dập dài hai hông, môi tiếp đạn và viên đạn ló trên miệng, đế có gờ nhô trước sau.
    Phần trên cắm vào ổ: môi chạm trần ổ (lấn 0,4 mm)."""
    B=B or Nhe(_goc('Mount_Mag'));x0,x1=X1_O+.008,X2_O-.008;w=KHOP['dan']['rong'][1]-.005;zb=-.37-H_;tran=Z_MB+KHOP['dan']['sau']
    P=[(x0-d,zb),(x1+d,zb),(x1,-.72),(x1,-.435),(x0+.57,-.375),(x0+.51,tran),(x0,tran),(x0,-.88)]                          # nửa sau cao thành môi tiếp đạn, nửa trước thấp; băng 10 viên thuôn rộng dần xuống đế
    k=B.dun(P,-w,w,vat=.016)
    k=B.tru(k,B.hop(x0+.04,x1-.04,-w+.022,w-.022,-.5,tran-.026),B.hop(x0+.04,x1-.04,-.062,.062,-.5,.1),B.hop(x0+.5,x1-.04,-w+.022,w-.022,-.5,.1))   # lòng miệng băng, môi gập vào trong
    for x,r in((x0+.135,.034),(x0+.59,.044)): k=B.tru(k,_hai(B,[(x-r,zb+.08),(x+r,zb+.08),(x+r,-.45),(x-r,-.45)],w-.018,w+.1))                 # hai gân dập chạy gần hết chiều cao
    B.ra('than_bang','R_bang',k,.004,12000)
    B.ra('vien','C',B.tien([(x0+.05,.045),(x0+.52,.045),(x0+.56,.038),(x0+.66,.03),(x0+.76,.012)],(0,0,-.375),n=8),.003,1500)   # viên đạn trên cùng, nằm dưới môi
    B.ra('de_bang','R_bang',B.dun(H.cham([(x0-.03-d,zb+.004),(x1+.035+d,zb+.004),(x1+.035+d,zb-.05),(x0-.03-d,zb-.05)],.014),-w-.018,w+.018,vat=.012),.004,3000)
def dan_5(B=None): _bang_dan(.8,B)
def dan_10(B=None): _bang_dan(1.14,B,.03)

# ---------------- đầu nòng ----------------
def dau_ren(B=None):
    """Ren đầu nòng lộ như ảnh: bảy vòng ren trên cổ nòng, vành chặn sau."""
    B=B or Nhe(_goc('Mount_Muzzle'));r=khop.CO_NONG[LOP][0];x=X_M
    P=[(x-.15,r+.012)]
    for i in range(7): t=x-.135+i*.02;P+=[(t,r+.012),(t+.01,r+.022)]
    P+=[(x-.006,r+.012),(x,r+.004)]
    B.ra('ren','R_thep',B.tru(B.tien(P,n=12),B.tien([(x-.2,r-khop.LAN),(x+.1,r-khop.LAN)],n=12)),.003,4000)
def dau_ham_hai_buong(B=None):
    """Hãm giật hai buồng dáng theo ảnh, cỡ theo ảnh cả khẩu (100 x 37 mm): cổ sáu mặt trùm cổ nòng, thân vuông vát góc, hai cửa xả thông ngang, vách giữa có lỗ, mặt trước có lỗ phụ."""
    B=B or Nhe(_goc('Mount_Muzzle'));r=khop.CO_NONG[LOP][0];x=X_M
    k=B.tien([(x-.15,.165),(x+.18,.165)],n=6)
    w=.185;c=.055;s=[(-w+c,w),(-w,w-c),(-w,-w+c),(-w+c,-w),(w-c,-w),(w,-w+c),(w,w-c),(w-c,w)]
    k=B.gop(k,B.loft([(x+.16,[(a*.88,b*.88) for a,b in s]),(x+.19,s),(x+.85,s),(x+.88,[(a*.88,b*.88) for a,b in s])]))
    k=B.tru(k,B.dun(H.cham([(x+.27,-.125),(x+.51,-.125),(x+.51,.125),(x+.27,.125)],.022),-.6,.6),B.dun(H.cham([(x+.585,-.11),(x+.765,-.11),(x+.765,.11),(x+.585,.11)],.022),-.6,.6))
    k=B.tru(k,B.tien([(x-.2,r-khop.LAN),(x+.2,r-khop.LAN)],n=12),B.tien([(x+.15,.06),(x+1.0,.06)],n=8))
    k=B.tru(k,B.tien([(-.6,.024),(.6,.024)],(x+.548,0,0),'y',8))                                                           # lỗ vách giữa
    k=B.tru(k,B.tien([(-.08,.024),(.08,.024)],(x+.88,0,.112),'x',8))                                                      # lỗ phụ mặt trước
    B.ra('ham','R_thep',k,.004,9000)

PK=dict(bang=dict(oliu=bang_oliu,cat=bang_cat,khung=bang_khung),dan={'5':dan_5,'10':dan_10},dau=dict(ren=dau_ren,ham_hai_buong=dau_ham_hai_buong))
def _n(f,ten=None): return lambda:f(Net(_goc(ten) if ten else (0,0,0)))
NET={'than_may':_n(than_may),'nong':_n(nong),'khoa_nong':_n(khoa),'chup_khoa':_n(chup_khoa),'day':_n(day),'vong_co':_n(vong_co),'co':_n(co_),
     'bang_oliu':_n(bang_oliu,'Mount_Stock'),'bang_cat':_n(bang_cat,'Mount_Stock'),'bang_khung':_n(bang_khung,'Mount_Stock'),
     'dan_5':_n(dan_5,'Mount_Mag'),'dan_10':_n(dan_10,'Mount_Mag'),'dau_ren':_n(dau_ren,'Mount_Muzzle'),'dau_ham_hai_buong':_n(dau_ham_hai_buong,'Mount_Muzzle')}
CAU_HINH={'mac_dinh':[],
          'khung_den':['bang_khung','dan_10','dau_ham_hai_buong','kinh_ong_dai'],
          'cat':['bang_cat','dan_10','dau_giam_thanh','kinh_lang_tru']}
TEN_CAU_HINH={'mac_dinh':'Mặc định (khung ô-liu)','khung_den':'Khung nhôm đen, ống dài','cat':'Khung cát, giảm thanh'}
TEN_MON={'bang_oliu':'Khung báng ô-liu','bang_cat':'Khung báng cát','bang_khung':'Khung nhôm đen, báng gập','dan_5':'Băng 5 viên','dan_10':'Băng 10 viên',
         'dau_ren':'Ren đầu nòng','dau_ham_hai_buong':'Hãm giật hai buồng'}
TEN={'than_may':'Thân máy và ray','nong':'Nòng','khoa_nong':'Khóa nòng','chup_khoa':'Chụp đuôi khóa nòng','day':'Đáy, hộp băng đạn','vong_co':'Vòng cò','co':'Cò'}
THAO={'khoa_nong':(-1.7,-.6,.3),'chup_khoa':(-1.7,-.6,.3),'nong':(1.5,0,0),'day':(0,0,-.9),'co':(-.9,0,-.45),'vong_co':(0,0,-1.0),'bang':(0,0,-2.3),'dan':(3.2,0,-.7),'dau':(1.2,0,0),'kinh':(0,0,.9)}
MO={'khoa_nong':dict(lui=-1.0,xoay=-62),'chup_khoa':dict(lui=-1.0,xoay=0),'dan':(0,0,-1.2)}
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17,4 độ, gần như chiếu song song. Mốc a: tâm miệng nòng, b: đuôi chụp khóa nòng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17.4,xa=100.0,nhin=(6.0,0,0),a=(12.3,0,0),b=(2.49,0,0),pa=(1137.5,487.0),pb=(538.0,347.0),luoi=(0,12.4,-1.6,.6),
             vung_than=(515,325,1150,505))
# Mốc kiểm góc máy: vị trí theo súng thật cùng loại, điểm ảnh đo trên ảnh mẫu.
MOC=[((12.3,0,0),(1137.5,487.0),'tâm miệng nòng'),((2.49,0,0),(538.0,347.0),'đuôi chụp khóa nòng'),
     ((2.98,-.42,-.465),(543,393),'tâm núm tay khóa nòng'),((2.95,-.065,-1.055),(560,430),'điểm thấp nhất vòng cò'),
     ((5.34,-.106,.335),(708,360),'góc trước bên phải của ray'),((3.22,-.106,.335),(573,331),'góc sau bên phải của ray'),
     ((2.25,-.12,-.16),(520,358),'góc sau bên phải tấm đuôi')]
# kiểu "so": mỗi phụ kiện bày rời đúng chỗ trong ảnh (điểm trên súng, điểm ảnh)
BAY={'bang_oliu':((2.81,0,-.63),(262.5,205.7)),'bang_khung':((2.81,0,-.63),(249,324.3)),'bang_cat':((2.81,0,-.63),(229,437.5)),
     'dan_5':((3.48,0,-.37),(332,573.2)),'dan_10':((3.48,0,-.37),(451.5,579.6)),'dau_ham_hai_buong':((X_M-.15,0,0),(1079,200))}

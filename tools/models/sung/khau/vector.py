"""Vector (khẩu số 7 trong danh sách 20 khẩu, 25/12/2026): tiểu liên khối vuông, giảm giật trục đứng. Tên trong game đặt sau.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/07-vector.png): dò máy ảnh (lệch 38, chúc 15,7 độ),
nắn phẳng ảnh về mặt hông gần rồi đọc tọa độ trên lưới. Điểm ở mép gần của món dày 2w đổi về tọa độ thật bằng gan(): x + 0,781w, z + 0,357w.
Đặt cỡ: bước răng ray 10 mm, ra 130 điểm ảnh một đơn vị. x = 0 ở đuôi đế báng, miệng nòng ngắn ở x = 4,0, z = 0 là trục nòng, bên phải súng là -Y.
Thân là một tấm phẳng dày 26 mm: khung trên có nhánh chéo ôm hộp dưới, hai khối cách nhau một khe hẹp.
Phụ kiện dựng theo cỡ vẽ trong ảnh để so dáng (kiểu chụp so), khi lắp lên súng thu đều về cỡ thật theo bảng CO.
Kính, giảm thanh tròn, hãm giật lấy từ phu_kien_chung.py. Không dựng chữ V trên thân, không làm tay cầm dưới nòng.

TRẠNG THÁI: dừng giữa lượt sửa ngày 25/12/2026, chưa được duyệt.
LỖI ĐÃ BIẾT:
- Cấu hình cac_bin 6.040 tam giác, quá trần 6.000.
- Băng dài và trống đạn khi lắp có cổ dài hơn ảnh khoảng 50 mm, vì giếng đạn sâu hơn cổ băng vẽ trong ảnh.
- Lỗ dưới của ốp ray là miếng tối dán ngoài, không khoét thật, để giữ trần 800 tam giác. Lưng tay cầm chưa có gân nhám.
- Mặt trái thân chưa soi bằng ảnh chụp. Ảnh docs/design/model/sung/vector.png còn là bản cũ.
"""
from kit import *
from kit import _xong
import phu_kien_chung as C
VAT_LIEU_RIENG={'R_tren':dict(ten='Vector Grey Aluminium',kieu='nhua',mau='3C4042'),'R_nhua':dict(ten='Vector Grey Polymer',kieu='nhua',mau='434648'),
 'R_cam':dict(ten='Vector Grip Polymer',kieu='nhua',mau='3E4143')}
# ---------------- số đo đọc trên ảnh mẫu đã nắn về mặt hông gần (y = -0,13) ----------------
W=.13                      # nửa bề dày thân: thân là một tấm phẳng, mọi mặt hông bằng nhau
XS,XT=.63,3.615            # đuôi và mặt trước thân trên
ZDB=.232                   # trục đế báng
RAY=(.388,.452)            # chân răng, đỉnh răng ray trên
XM,ZM,NGA=2.42,0,20        # miệng băng đạn; băng ngả 20 độ, đáy lùi về sau
KHUNG=[(XS,.335),(XT,.335),(XT,.135),(3.10,.135),(3.04,.085),(1.85,.085),(1.755,.055),(1.695,.005),(1.655,-.055),(1.605,-.185),(1.305,-.945),(1.13,-.94),
 (1.0,-.895),(.6,-.757),(.62,-.70),(.71,-.735),(.95,-.83),(1.02,-.83),(1.08,-.795),(1.275,-.60),(1.30,-.56),(1.45,-.20),(1.52,-.02),(1.525,.03),(1.505,.075),(1.46,.10),(XS,.10)]
HOP=[(1.86,.077),(1.76,.047),(1.703,0),(1.663,-.057),(1.613,-.187),(1.313,-.94),(1.85,-.94),(1.90,-.915),(1.98,-.92),(2.05,-.895),(2.10,-.875),(2.14,-.90),(2.165,-.925),(2.255,-.93),
 (2.30,-.80),(2.46,-.43),(2.52,-.33),(2.55,-.26),(2.62,-.20),(2.70,-.165),(2.80,-.155),(2.81,-.145),(XT,-.145),(XT,.127),(3.10,.127),(3.045,.077)]
def chong_z(tram,m):
    """Thân nối theo chiều đứng: tram = [mặt cắt], mỗi mặt cắt là danh sách điểm (x, y, z) cùng số đỉnh."""
    bm=bmesh.new();R=[[bm.verts.new(p) for p in s] for s in tram];n=len(R[0]);bm.faces.new(R[0]);bm.faces.new(R[-1][::-1])
    for a,b in zip(R,R[1:]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def gan_nham(duong,n,mc_,cao,m):
    """Dải gân nhám liền khối chạy theo đường (x, z): n gân răng cưa, mc_ = [(nhô, y)] là mặt cắt ngang, cao = độ sâu rãnh."""
    P=[Vector(p) for p in duong];L=[0]
    for a,b in zip(P,P[1:]): L.append(L[-1]+(b-a).length)
    def tai(s):
        for i in range(len(P)-1):
            if s<=L[i+1]+1e-9: return P[i]+(P[i+1]-P[i])*((s-L[i])/(L[i+1]-L[i]))
        return P[-1]
    T=[]
    for i in range(n):
        for u,h in((0,cao),(.55,0)):
            p=tai(L[-1]*(i+u)/(n-.0));T.append([(p.x+max(d-(h if d>0 else 0),d*.2),y,p.y) for d,y in mc_])
    return chong_z(T,m)
def oc1(x,z,r,sau=True):
    """Ốc lục giác chìm trên gờ côn: mặt gần đủ chi tiết, mặt xa giản lược."""
    tru((x,-W+.004,z),(x,-W-.012,z),r*1.08,'R_tren',8,r);tru((x,-W,z),(x,-W-.03,z),r*.66,'S',8,r*.52);tru((x,-W,z),(x,-W-.032,z),r*.3,'D',5)
    if sau: tru((x,W-.004,z),(x,W+.02,z),r,'R_tren',6,r*.7)
def ray(x0,x1,goc,chan,dinh,nua,m,dau=.10,buoc=.10):
    """Ray răng bước 10 mm: thân hẹp, dải chân răng, răng; hai răng đầu cuối dài."""
    s=1 if dinh>goc else -1;z=chan+s*.018;hop((x0+x1)/2,(goc+z)/2,x1-x0,abs(z-goc),nua*2,m,0,0);n=round((x1-x0-2*dau)/buoc);b=(x1-x0-2*dau)/n
    for a,c in[(x0,x0+dau-.045)]+[(x0+dau+i*b,x0+dau+i*b+b*.55) for i in range(n)]+[(x1-dau,x1)]: hop((a+c)/2,(z+dinh)/2,c-a,abs(dinh-z),nua*2,m,0,0)
def than_sung(dai_nong=False):
    bo('de_bang')      # đế báng: ống cắm, cổ côn và bản lề đứng
    tien([(.04,.122),(.055,.132),(.155,.132),(.165,.122),(.18,.14),(.28,.17),(.30,.16)],'R_tren',10,z=ZDB);tien([(.026,.07),(.034,.07)],'D',8,z=ZDB)
    for y in(-1,1): hop(.105,ZDB,.032,.10,.03,'D',y*.125,0)
    tam([(.27,.105),(.27,.36),(.30,.38),(.38,.38),(.38,.105)],.24,'R_tren',0,.015);hop(.53,.225,.24,.23,.13,'R_tren',0,0)
    for a,b in((.095,.17),(.178,.262),(.27,.385)): tru((.44,-.02,a),(.44,-.02,b),.108,'R_tren',10)
    tru((.44,-.02,.08),(.44,-.02,.40),.045,'S',6)
    bo('than_tren')
    o=moi(tam,KHUNG,2*W,'R_tren',0,0);khoet(o,moi(hop,2.427,.185,.435,.30,.24,'D',-.03,0))        # khung trên và nhánh chéo; cửa thoát vỏ khoét thật
    than([(x,[(-W+.004,.33),(-.085,.362),(.085,.362),(W-.004,.33)]) for x in(XS+.004,XT-.004)],'R_tren')
    dai([(2.2,.045),(2.2,.33),(2.655,.33),(2.655,.045)],.014,.016,'R_tren',-W-.004,True)                # viền cửa thoát vỏ
    dai([(1.32,-.94),(1.609,-.186),(1.659,-.056),(1.699,.003),(1.757,.051),(1.855,.081),(2.2,.081)],.022,.06,'D');dai([(2.655,.081),(3.042,.081),(3.1,.131),(XT-.01,.131)],.022,.06,'D')
    ray(.59,3.575,.355,*RAY,.088,'R_tren',.14);
    for x,z,r in((1.595,.225,.055),(2.965,.225,.055),(1.16,-.86,.05)): oc1(x,z,r)
    tam([(2.42,.24),(3.55,.24),(3.55,.20),(2.42,.20)],.01,'D',W,0)                                     # rãnh tay kéo ở hông trái
    for a in((2.427,.19,.43,.29,.012,.085),(2.216,.19,.012,.29,.19,-.02),(2.427,.332,.43,.012,.19,-.02)): hop(*a[:5],'D',a[5],0,0)   # lòng cửa thoát vỏ tối
    bo('khoa_nong');hop(2.43,.085,.42,.09,.07,'S',.055,0);hop(2.43,.055,.42,.03,.17,'S',-.005,0)
    bo('can_len_dan');hop(3.42,.22,.12,.05,.05,'S',W+.02,.01);hop(3.47,.22,.05,.09,.1,'S',W+.08,.012)
    bo('than_duoi')
    o=moi(tam,HOP,2*W,'R_nhua',0,0)
    gi=moi(hop,XM-.5*.364,-.5,.29,1.10,.21,'D',0,0,-NGA)
    khoet(o,moi(hop,2.427,.185,.435,.30,.24,'D',-.03,0),gi)
    def nang(a,b,r,s):                                                                              # rãnh nang chéo ở mặt hông
        a,b=Vector(a),Vector(b);u=(b-a).normalized();v=Vector((-u.y,u.x));P=[]
        for c,k in((a,-1),(b,1)):
            for t in(-1,-.42,.42,1): q=c+u*k*r*(1-abs(t))*1.0+v*(t*k)*r*(1 if abs(t)<1 else 1);P.append((q.x,q.y))
        return moi(tam,P,.06,'D',s*(W+.008),0)
    khoet(o,*[nang((1.555,-.545),(1.465,-.75),.042,s) for s in(-1,1)],*[nang((2.31,-.31),(2.17,-.69),.06,s) for s in(-1,1)])
    khoet(o,moi(tam,[(2.42,-.325),(2.53,-.365),(2.51,-.42),(2.385,-.40)],.06,'D',-W,0))
    gan_nham([(2.72,-.165),(2.62,-.205),(2.55,-.265),(2.46,-.435),(2.295,-.81)],16,[(-.03,-.127),(.035,-.085),(.055,0),(.035,.085),(-.03,.127)],.022,'R_nhua')
    chong_z([[(x+d,y,z) for d,y in((-.05,-.12),(.035,-.09),(.035,.09),(-.05,.12))] for x,z in((2.30,-.80),(2.255,-.925))],'R_nhua')
    tam([(1.25,-.935),(1.86,-.935),(1.84,-.965),(1.27,-.965)],.17,'D',0,0)
    ray(2.80,3.61,-.14,-.19,-.235,.088,'R_nhua',.10)
    hop(2.262,-.115,.075,.05,.36,'R_tren',0,.008);hop(2.44,-.372,.07,.06,.19,'D',0,0,-20)
    for x,z,r in((2.95,-.045,.055),(3.425,-.045,.055),(1.755,-.855,.05),(2.745,-.09,.04),(2.095,-.35,.04),(1.925,-.74,.04)): oc1(x,z,r)
    bo('tay_cam')      # tay cầm: nối mặt cắt theo chiều đứng, đáy dốc theo ảnh
    T=[(.10,.60,.965),(.05,.615,.95),(-.05,.60,.915),(-.14,.54,.875),(-.29,.46,.81),(-.45,.39,.74),(-.60,.34,.675),(-.675,.325,.64)]
    chong_z([[(x,y,z-(max(0,-z-.29)/.385)*.345*(x-b)) for x,y in((b,-.075),(b+.045,-.122),(f,-.122),(f+.03,-.085),(f+.03,.085),(f,.122),(b+.045,.122),(b,.075))] for z,b,f in T],'R_cam')
    gan_nham([(.885,-.13),(.81,-.31),(.74,-.47),(.65,-.76)],16,[(-.03,-.12),(.04,-.085),(.055,0),(.04,.085),(-.03,.12)],.018,'R_cam')
    tam([(.70,-.11),(.86,-.17),(.67,-.63),(.45,-.58),(.51,-.42),(.60,-.22)],.262,'R_cam',0,.008)
    tam([(.45,-.72),(.63,-.782),(.625,-.805),(.445,-.742)],.2,'D',0,0)
    tam([(.93,-.10),(1.14,-.19),(1.51,-.19),(1.51,-.225),(1.15,-.222),(.9,-.14)],.11,'R_cam',0,0)     # vòng cò
    bo('co');tam([(1.06,.11),(1.07,.06),(1.11,-.005),(1.135,-.065),(1.165,-.125),(1.19,-.135),(1.207,-.12),(1.185,-.07),(1.175,0),(1.19,.11)],.05,'S',0,0)
    bo('lay_an_toan')
    for s in(-1,1): tru((.93,s*(W-.01),.265),(.93,s*(W+.028),.265),.045,'R_tren',8);tam([(.90,.295),(.95,.295),(.965,.25),(.80,.188),(.755,.172),(.745,.19)],.02,'R_tren',s*(W+.008),0)
    bo('nong');xn=4.0+(DAI_NONG if dai_nong else 0)
    tien([(XT-.05,.073),(xn-.17,.073)],'S',12);ong(xn-.19,xn,.085,.05,'S',12);tien([(xn-.10,.049),(xn-.095,.049)],'D',8)
DAI_NONG=2.05
def gan(w,L,dx=0.,dz=0.):
    """Đổi điểm đọc ở mép gần trên ảnh đã nắn (mặt phẳng y = 0) về tọa độ thật của mặt hông y = -w, rồi dời theo (dx, dz)."""
    return [(x+.781*w+dx,z+.357*w+dz) for x,z in L]
# ---------------- báng: mỗi báng có đế cố định và phần gập hay trượt là hai bộ phận ----------------
def bang_gap():
    X,Z=.18,ZDB-.04;w=.09;q=lambda L,v=w:gan(v,L,X,Z)
    bo('pk_bang_gap_de')      # tấm trước, chốt cắm, hai mắt bản lề
    than([(X-.27,mc(Z+.25,Z-.24,.13,.75,.75,.12,.12)),(X-.15,mc(Z+.25,Z-.19,.13,.75,.75,.12,.12))],'R_nhua');hop(X-.09,Z,.14,.23,.14,'R_nhua',0,.012);hop(X-.022,Z,.01,.12,.07,'D',0,0)
    for a,b in((-.24,-.135),(.125,.24)): tru((X-.265,-.135,Z+a),(X-.265,-.135,Z+b),.075,'R_nhua',8)
    tru((X-.265,-.135,Z-.25),(X-.265,-.135,Z+.252),.035,'S',6)
    bo('pk_bang_gap')
    k=moi(tam,q([(-2.24,.04),(-.9,.03),(-.75,.06),(-.55,.13),(-.44,.16),(-.44,-.255),(-.6,-.245),(-.78,-.24),(-.9,-.29),(-2.0,-.66),(-2.1,-.72),(-2.24,-.72)]),2*w,'R_nhua',0,0)
    khoet(k,moi(tam,q([(-2.19,-.12),(-1.98,-.12),(-1.93,-.05),(-1.45,-.04),(-1.42,-.09),(-1.56,-.44),(-1.93,-.57),(-2.02,-.52),(-2.19,-.52)]),.4,'D',0,0),
            moi(tam,q([(-1.35,-.04),(-.97,-.04),(-.95,-.07),(-.95,-.18),(-1.0,-.21),(-1.36,-.34),(-1.45,-.28)]),.4,'D',0,0),
            *[moi(tam,q([(-.90,-.05),(-.68,.0),(-.61,-.02),(-.61,-.17),(-.80,-.18),(-.90,-.21)]),.05,'D',s*w,0) for s in(-1,1)])
    n=lambda x,zs,zt:(x+.07+X,[(-w,zs+.032+Z),(-.05,zt+Z),(.05,zt+Z),(w,zs+.032+Z)])
    than([n(-2.24,.035,.112),n(-.9,.025,.112),n(-.75,.055,.135),n(-.55,.125,.20),n(-.44,.155,.235)],'R_nhua')
    tam(q([(-2.38,.0),(-2.33,.07),(-2.22,.07),(-2.22,-.74),(-2.35,-.74),(-2.38,-.70),(-2.36,-.3)],.12),.24,'N',0,.018)
    for x,z in((-.82,-.1),): tru((x+.07+X,-w-.004,z+.032+Z),(x+.07+X,w+.004,z+.032+Z),.024,'D',6)
    tru((X-.265,-.135,Z-.13),(X-.265,-.135,Z+.12),.072,'R_nhua',8);hop(X-.32,Z-.005,.10,.24,.07,'R_nhua',-.10,0)
def bang_rut():
    X,Z=.10,ZDB+.06;q=lambda L,v:gan(v,L,X,Z)
    bo('pk_bang_rut_ong')     # khối đầu, chốt cắm, ống trượt
    than([(X-.22,mc2(Z+.10,Z-.26,.08,(.15,Z+.03),(.15,Z-.17),.09)),(X-.07,mc2(Z+.10,Z-.26,.08,(.15,Z+.03),(.15,Z-.17),.09))],'R_nhua')
    hop(X-.03,Z-.06,.12,.21,.14,'R_nhua',0,.012);hop(X+.028,Z-.06,.01,.11,.07,'D',0,0);tru((X-.14,-.156,Z-.19),(X-.14,.156,Z-.19),.035,'D',8)
    tien([(X-1.35,.11),(X-.34,.11),(X-.335,.125),(X-.21,.125)],'R_tren',10,z=Z-.04)
    bo('pk_bang_rut')
    m=mc2(Z+.095,Z-.115,.06,(.13,Z+.046),(.13,Z-.05),.125);than([(X-1.95,m),(X-.79,m),(X-.72,[(y*.92,z) for y,z in m])],'R_nhua')
    for x in(-1.72,-1.05): hop(X+x,Z-.075,.19,.034,.27,'D',0,0)
    k=moi(tam,q([(-2.0,-.15),(-.74,-.15),(-.74,-.22),(-.80,-.28),(-.98,-.27),(-1.72,-.73),(-1.78,-.82),(-1.9,-.84),(-2.0,-.84)],.055),.11,'R_nhua',0,0)
    khoet(k,moi(tam,q([(-1.84,-.32),(-1.72,-.20),(-1.36,-.20),(-1.32,-.30),(-1.38,-.39),(-1.73,-.63),(-1.84,-.62)],.055),.4,'D',0,0),
            moi(tam,q([(-1.68,-.62),(-1.62,-.625),(-1.47,-.53),(-1.48,-.50),(-1.53,-.495)],.055),.4,'D',0,0),
            *[moi(tam,q([(-1.22,-.22),(-1.05,-.22),(-1.22,-.34)],.055),.05,'D',s*.055,0) for s in(-1,1)])
    tam(q([(-1.68,-.29),(-1.63,-.33),(-1.33,-.25),(-1.27,-.27),(-1.26,-.16),(-1.45,-.15)],.05),.13,'R_tren',0,.008)
    tru((X-1.79,-.07,Z-.235),(X-1.79,.07,Z-.235),.045,'R_tren',8);tru((X-1.79,-.074,Z-.235),(X-1.79,.074,Z-.235),.024,'D',6)
    tam(q([(-2.17,-.08),(-2.12,.03),(-2.06,.06),(-1.99,.06),(-2.02,-.1),(-1.94,-.85),(-2.03,-.86),(-2.08,-.8)],.15),.30,'N',0,.018)
def bang_co_dinh():
    X,Z=.11,ZDB+.095;q=lambda L,v:gan(v,L,X,Z)
    bo('pk_bang_co_dinh')
    m=mc2(Z+.06,Z-.27,.08,(.155,Z+.02),(.155,Z-.17),.09);than([(X-.30,m),(X-.08,m)],'R_nhua');tru((X-.19,-.16,Z-.21),(X-.19,.16,Z-.21),.035,'D',8)
    hop(X-.04,Z-.095,.12,.21,.14,'R_nhua',0,.012);hop(X+.018,Z-.095,.01,.11,.07,'D',0,0)
    m=mc2(Z+.07,Z-.14,.06,(.145,Z+.034),(.145,Z-.05),.09);than([(X-1.42,[(y*.8,z-.02) for y,z in m]),(X-1.33,m),(X-.29,m)],'R_nhua')
    k=moi(tam,q([(-1.88,.0),(-1.8,.05),(-1.70,.05),(-1.55,-.04),(-1.42,-.17),(-.62,-.20),(-.5,-.21),(-.5,-.27),(-.62,-.33),(-1.15,-.43),(-1.27,-.56),(-1.27,-.63),(-1.46,-.81),(-1.85,-.83)],.11),.22,'R_nhua',0,0)
    khoet(k,moi(tam,q([(-1.77,.0),(-1.73,.03),(-1.66,.01),(-1.53,-.10),(-1.55,-.15),(-1.62,-.14)],.11),.4,'D',0,0),
            moi(tam,q([(-1.52,-.79),(-1.47,-.78),(-1.35,-.66),(-1.39,-.65)],.11),.4,'D',0,0),
            *[moi(tam,q([(-1.6,-.29),(-1.34,-.29),(-1.3,-.34),(-1.33,-.42),(-1.58,-.66),(-1.66,-.68),(-1.72,-.65),(-1.73,-.42)],.11),.05,'D',s*.11,0) for s in(-1,1)])
    for x,z,r in((-1.75,-.28,.055),(-.69,-.28,.04)): a,b=q([(x,z)],.11)[0];tru((a,-.118,b),(a,.118,b),r,'R_tren',8);tru((a,-.121,b),(a,.121,b),r*.6,'D',6)
    a,b=q([(-1.48,-.50)],.11)[0];hop(a,b,.42,.03,.19,'R_tren',0,0,44)
    a,b=q([(-.80,-.39)],.05)[0];hop(a,b,.11,.09,.10,'R_nhua',0,.008,8)
    tam(q([(-1.98,-.1),(-1.95,.0),(-1.88,.06),(-1.81,.06),(-1.85,-.1),(-1.79,-.82),(-1.87,-.84),(-1.92,-.78)],.15),.30,'N',0,.018)
# ---------------- băng đạn: dựng thẳng đứng theo trục, dung() ngả NGA độ quanh miệng băng ----------------
def _mb(z,k=1.,ky=None):
    """Mặt cắt ngang vỏ băng ở cao z, phóng k theo chiều sâu, ky theo bề dày."""
    ky=ky or k;return [(XM+a*k,b*ky,z) for a,b in((-.125,-.055),(-.10,-.092),(.08,-.092),(.125,-.045),(.125,.045),(.08,.092),(-.10,.092),(-.125,.055))]
def _than_bang(z1):
    chong_z([_mb(-.02,.92),_mb(-.06),_mb(z1)],'R_nhua');hop(XM-.01,.0,.17,.05,.10,'D',0,0);tam([(XM+.02,-.02),(XM+.115,-.05),(XM+.115,-.005),(XM+.02,.012)],.12,'S',0,0)
    hop(XM+.055,-.34,.05,.055,.19,'D',0,0)
def bang17(bay=False):
    bo('pk_dan_17');_than_bang(-1.0);chong_z([_mb(-.985,1.03),_mb(-1.0,1.16,1.2),_mb(-1.13,1.22,1.25),_mb(-1.17,1.08,1.05)],'R_nhua')
def bang33(bay=False):
    bo('pk_dan_33');L=-.50 if bay else -.99;_than_bang(L)
    chong_z([_mb(L+.012,1.03),_mb(L,1.13,1.15),_mb(L-.65,1.13,1.15)],'R_nhua');chong_z([_mb(L-.64,1.2,1.24),_mb(L-.71,1.2,1.24),_mb(L-.735,1.05,1.05)],'R_nhua')
    gan_nham([(XM+.12,L-.07),(XM+.12,L-.46)],11,[(-.02,-.085),(.028,-.05),(.028,.05),(-.02,.085)],.016,'R_nhua')
    for i in range(5): hop(XM-.135,L-.10-i*.075,.03,.02,.15,'R_nhua',0,0)
    for s in(-1,1): dai([(XM-.05,L-.63),(XM-.05,L-.55),(XM+.05,L-.55),(XM+.05,L-.63)],.022,.02,'D',s*.104)
def trong(bay=False):
    bo('pk_dan_trong');L=-.45 if bay else -1.02;_than_bang(L-.05);chong_z([_mb(L+.012,1.05),_mb(L,1.25,1.3),_mb(L-.06,1.3,1.35)],'R_nhua')
    g=math.radians(NGA);ds=bo_nay();n=len(ds);xc=XM+L*math.sin(g)+.10;zc=L*math.cos(g)-.35             # trống không ngả theo băng: trục trống song song nòng
    tien([(xc-.24,.33),(xc-.21,.375),(xc+.13,.375),(xc+.19,.33)],'R_nhua',12,z=zc)
    for x in(-.10,.04): tien([(xc+x,.379),(xc+x+.018,.379)],'D',12,z=zc)
    tien([(xc+.185,.20),(xc+.205,.185)],'R_tren',12,z=zc);tien([(xc+.2,.075),(xc+.225,.06)],'S',8,z=zc)
    tam([(xc-.24,zc+.33),(xc-.20,zc+.40),(xc+.13,zc+.40),(xc+.15,zc+.33)],.30,'R_nhua',0,0);tam([(xc-.24,zc-.33),(xc-.20,zc-.405),(xc+.13,zc-.405),(xc+.15,zc-.33)],.30,'R_nhua',0,0)
    for o in ds[n:]: o.data.transform(_nga(-1))
def _nga(s=1): return Matrix.Translation((XM,0,ZM))@Matrix.Rotation(math.radians(s*NGA),4,'Y')@Matrix.Translation((-XM,0,-ZM))
# ---------------- ốp trước có ray: ống tám cạnh rỗng, lỗ khoét thật ----------------
OP=(XT,XT+2.2,.08)
def op_ray():
    bo('pk_op_ray');x0,x1,c=OP
    m=lambda k:[(-.10*k,c+.216*k),(.10*k,c+.216*k),(.16*k,c+.067*k),(.16*k,c-.113*k),(.10*k,c-.205*k),(-.10*k,c-.205*k),(-.16*k,c-.113*k),(-.16*k,c+.067*k)]
    o=moi(than,[(x0,m(1)),(x1,m(1))],'R_tren');lo=[moi(than,[(x0-.1,m(.84)),(x1+.1,m(.84))],'D')]
    for i in range(4):
        x=x0+.71+i*.39;lo.append(moi(hop,x+.03,c+.15,.30,.06,.5,'D',0,0))
        for q in(-1,1): hop(x,c-.025,.30,.06,.01,'D',q*.158,0)
    tien([(x0,.125),(x0+.46,.125)],'S',8,z=c-.01)      # ốc hãm nòng thấy qua khe sau
    khoet(o,*lo,moi(hop,x0+.15,c+.022,.42,.13,.5,'D',0,0))
    ray(x0+.10,x1,c+.20,c+.255,c+.312,.088,'R_tren',.10,.115);ray(x1-.78,x1,c-.19,c-.225,c-.28,.088,'R_tren',.10,.115)
# ---------------- giảm thanh vuông: lòng nòng lệch lên trên ----------------
def giam_thanh_vuong(x0=4.0):
    bo('pk_dau_giam_thanh_vuong');s=lambda d:[(-.085+d,.14-d),(.085-d,.14-d),(.13-d,.066),(.13-d,-.164),(.075-d,-.24+d),(-.075+d,-.24+d),(-.13+d,-.164),(-.13+d,.066)]
    a=x0-.17;tien([(a,.10),(a+.09,.10)],'S',10);than([(a+.07,s(.008)),(a+.57,s(.008))],'R_tren');than([(a+.57,s(0)),(a+1.80,s(0)),(a+1.83,s(.02))],'R_tren')
    for i in range(3):
        for q in(-1,1): hop(a+.19+i*.085,-.05,.016,.235,.01,'D',q*.12,0,-24)
    tien([(a+1.82,.052),(a+1.834,.052)],'D',10);tien([(a+1.82,.018),(a+1.834,.018)],'D',6,z=-.12)
# ---------------- thước ngắm gập: đế kẹp ray và lá thước là hai bộ phận ----------------
TS,TT,TZ=.72,3.18,RAY[1]-.09
def _de_thuoc(ten,x):
    bo(ten);z=TZ;tam([(x-.02,z+.035),(x-.02,z+.13),(x+.06,z+.2),(x+.28,z+.21),(x+.33,z+.16),(x+.33,z+.035)],.23,'R_tren',0,.008)
    tru((x+.19,-.15,z+.08),(x+.19,.125,z+.08),.058,'R_tren',8);tru((x+.19,-.154,z+.08),(x+.19,-.1,z+.08),.022,'D',6)
    tru((x+.02,-.135,z+.145),(x+.02,.135,z+.145),.06,'R_tren',8);tru((x+.02,-.139,z+.145),(x+.02,-.1,z+.145),.018,'D',6)
def _yz(L,x,day,m):
    """Tấm theo biên dạng (y, z), dày theo X."""
    than([(x-day/2,L),(x+day/2,L)],m)
def thuoc_sau():
    x,z=TS,TZ;_de_thuoc('pk_thuoc_sau',x);bo('pk_thuoc_sau_la')
    _yz([(-.115,z+.16),(-.115,z+.47),(-.09,z+.51),(-.055,z+.50),(-.05,z+.36),(.05,z+.36),(.055,z+.50),(.09,z+.52),(.115,z+.47),(.115,z+.16)],x+.04,.09,'R_tren')
    ong(x+.02,x+.05,.05,.024,'S',8,z+.425);tru((x+.04,-.17,z+.345),(x+.04,-.10,z+.345),.06,'R_tren',8);tru((x+.04,-.174,z+.345),(x+.04,-.1,z+.345),.018,'D',6)
def thuoc_truoc():
    x,z=TT,TZ;_de_thuoc('pk_thuoc_truoc',x);bo('pk_thuoc_truoc_la')
    _yz([(-.105,z+.16),(-.125,z+.38),(-.115,z+.47),(-.085,z+.49),(-.06,z+.47),(-.075,z+.40),(-.045,z+.34),(.045,z+.34),(.075,z+.40),(.06,z+.47),(.085,z+.49),(.115,z+.47),(.125,z+.38),(.105,z+.16)],x+.03,.09,'R_tren')
    tru((x+.03,0,z+.32),(x+.03,0,z+.45),.014,'S',6)
PK=dict(bang=dict(gap=bang_gap,rut=bang_rut,co_dinh=bang_co_dinh),dan={'17':bang17,'33':bang33,'trong':trong},op=dict(ray=op_ray),
        dau=dict(giam_thanh_vuong=giam_thanh_vuong),thuoc=dict(sau=thuoc_sau,truoc=thuoc_truoc))
def _quanh(ds,x,z,k):
    for o in ds: o.data.transform(Matrix.Translation((x,0,z))@Matrix.Scale(k,4)@Matrix.Translation((-x,0,-z)))
CO=dict(gap=(.9,.03,ZDB-.04),rut=(.95,.03,ZDB),co_dinh=(.95,.03,ZDB),sau=(.8,TS+.15,RAY[1]),truoc=(.8,TT+.15,RAY[1]))   # cỡ thật khi lắp lên súng: thu đều cả món quanh chỗ gắn (tỉ lệ, x, z)
def dung(ds):
    bay=sum(p.startswith('bang_') for p in ds)>1      # bay: kiểu chụp so dựng mọi phụ kiện cùng lúc để bày rời
    dai_nong='op_ray' in ds and not bay;than_sung(dai_nong);xn=4.0+(DAI_NONG if dai_nong else 0)
    for p in ds:
        n,l=p.split('_',1);f=PK.get(n,{}).get(l)
        if n=='dan':
            f(bay)
            for o in bo_nay(): o.data.transform(_nga())
        elif f and n=='dau': f(xn)
        elif f:
            f()
            if l in CO and not bay: _quanh([o for b,k in PARTS.items() if b.startswith('pk_'+p) for o in k],CO[l][1],CO[l][2],CO[l][0])
        elif n in('kinh','dau') and l in C.__dict__: bo('pk_'+p);C.lap(l,GAN['kinh'] if n=='kinh' else (xn,*GAN['dau'][1:]),**(dict(co='lien') if l=='giam_thanh' else {}))      # đồ dùng chung
TEN_KHAU='Vector: tiểu liên khối vuông'
DAI=4.0
CAU_HINH={'mac_dinh':['bang_gap','dan_17','thuoc_sau','thuoc_truoc'],
 'cac_bin':['bang_rut','op_ray','dan_33','kinh_phan_xa'],
 'giam_thanh':['bang_co_dinh','dan_trong','dau_giam_thanh_vuong','kinh_holo'],
 'tran':[]}
# Chỗ gắn đồ dùng chung: kinh = giữa mặt trên ray, giữa hai thước ngắm; dau = tâm miệng nòng ngắn, bán kính đầu ren.
# Lắp ốp ray thì nòng dài thêm DAI_NONG: điểm đầu nòng là dau_op_ray.
GAN={'kinh':(2.0,0,RAY[1]),'dau':(4.0,0,0,.075),'dau_op_ray':(4.0+DAI_NONG,0,0,.075)}
THAO=dict(de_bang=(-.35,0,0),than_duoi=(.1,0,-.7),tay_cam=(-.3,0,-.3),co=(.1,0,-.35),lay_an_toan=(0,-.35,-.1),khoa_nong=(0,0,.62),can_len_dan=(0,.5,.3),
          nong=(.4,0,0),bang=(-.6,0,0),dan=(-.35,0,-1.35),op=(1.0,0,0),dau=(1.2,0,0),thuoc=(0,0,.5),kinh=(0,0,.5))
MO=dict(khoa_nong=(-.42,0,0),can_len_dan=(-.42,0,0),dan=(-.35,0,-.96),co=dict(tam=(1.13,0,.06),truc=(0,1,0),xoay=14),pk_bang_rut=(.33,0,0),
        pk_bang_gap=dict(tam=(-.0735,-.1215,0),truc=(0,0,1),xoay=180,doi=(0,-.012,0)),
        **{'pk_thuoc_%s_la'%n:dict(tam=(x+.046,0,RAY[1]+(TZ+.145-RAY[1])*.8),truc=(0,1,0),xoay=90,doi=(0,0,.068)) for n,x in(('sau',TS),('truoc',TT))})
# Máy ảnh của ảnh mẫu (1344 x 756), gần như chiếu song song. Mốc a: tâm miệng nòng, b: tâm đuôi đế báng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=15.7,xa=100.0,nhin=(2.0,0,0),a=(4.0,0,0),b=(0,0,ZDB),pa=(864.2,421.7),pb=(455.0,306.0),luoi=(-.2,4.2,-1.9,.8),
             den=((2.0,0,0),5.0),vung_than=(440,280,880,510))
NEO={'bang_gap':((.18,ZDB-.04),(373,188)),'bang_rut':((.10,ZDB+.06),(300,308)),'bang_co_dinh':((.11,ZDB+.095),(255,445)),
 'dan_17':((XM,ZM),(345,518)),'dan_33':((XM,ZM),(440,537)),'dan_trong':((XM,ZM),(540,563)),
 'op_ray':((OP[1],OP[2]),(1280,285)),'dau_giam_thanh_vuong':((5.65,0),(1207,360)),'thuoc_sau':((TS,TZ),(770,240)),'thuoc_truoc':((TT,TZ),(855,257))}
NEO.update(bang_gap_de=NEO['bang_gap'],bang_rut_ong=NEO['bang_rut'],thuoc_sau_la=NEO['thuoc_sau'],thuoc_truoc_la=NEO['thuoc_truoc'])
BAY={p:((x,0,z),px) for p,((x,z),px) in NEO.items()}

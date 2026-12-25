"""Vector (khẩu số 7 trong danh sách 20 khẩu, 25/12/2026): tiểu liên khối vuông, giảm giật trục đứng. Tên trong game đặt sau.
Dáng và mọi số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/07-vector.png) bằng lưới (do/luoi.py)
và chồng bóng dáng (do/chong.py). Không lấy dáng hay số đo của khẩu khác.
Đặt cỡ: răng ray trên thân đếm được 28 răng (bước 10 mm) trên 293 điểm ảnh, ra 130 điểm ảnh một đơn vị; thân từ đuôi đế báng tới
miệng nòng 400 mm (súng thật cùng loại: 406 mm khi gập báng, nòng 140 mm).
x = 0 ở đuôi đế báng; miệng nòng ngắn ở x = 4,0; z = 0 là trục nòng; bên phải súng là -Y.
Chất: H nhôm thân trên và ray, N nhựa thân dưới, báng, băng đạn, S thép nòng và ốc, P thép sáng khóa nòng, D đen lòng khe.
Bộ phận gốc: de_bang, than_tren, khoa_nong, can_len_dan (tay kéo), than_duoi, co, lay_an_toan, nut_nha_bang, nong.
Phụ kiện pk_<chỗ gắn>_<loại>, dựng sẵn ở vị trí lắp. Chỗ gắn của khẩu: bang, dan, op, dau, thuoc (thước ngắm gập trên ray).
Kính ngắm, giảm thanh tròn, hãm giật trong ảnh mẫu do luồng "Thiết kế súng" dựng chung; ở đây chỉ khai GAN.
Không dựng chữ V và tam giác logo trên thân. Tay cầm dưới nòng (UNDERBARREL) không làm.

Máy ảnh: lệch 38 độ, chúc 15 độ (dò lưới lệch 26 đến 42, chúc 13 đến 24 bằng phần trùng bóng dáng; 38/15 và 34/15 ngang nhau, giữ lệch 38
của loạt ảnh; độ dốc ray trong ảnh 11,9 độ cũng ra chúc khoảng 15,5). Mép bóng dáng phía trước đọc ở mặt hông xa (y dương), mép sau
và mép dưới đọc ở mặt hông gần, nên mỗi điểm đổi về tọa độ súng trên đúng mặt phẳng của nó (do/may_anh.py, nguoc).
Băng đạn ngả 15 độ, đáy lùi về sau: đọc từ độ nghiêng của dải gân trước giếng đạn.

LỖI ĐÃ BIẾT:
- Bề dày ngang (trục Y) là số ước theo súng thật: thân trên 48 mm, hộp giảm giật 54 mm, ray 21 mm. Tay cầm 24 mm và dải gân trước
  giếng đạn 24 mm mỏng hơn súng thật (khoảng 30 mm) vì ảnh mẫu cho thấy mặt trước của chúng rất hẹp; mặt trước thân trên vát
  thu vào 72% cũng vì lý do đó.
- Báng gập và thước ngắm gập xoay quanh trục đứng hoặc trục ngang; chup.py chỉ có trượt và xoay quanh trục nòng, nên vị trí gập
  được dựng thành cấu hình riêng `gap_gon` thay vì nằm trong MO. Cò chỉ trượt lùi, chưa xoay quanh chốt.
- Ốp ray dài 220 mm theo ảnh mẫu, nòng dài thêm 205 mm khi lắp ốp: số theo ảnh, súng thật bản nòng dài còn dài hơn.
- Ốp ray đúng trần 800 tam giác của một phụ kiện (khoét 12 lỗ thật, ray 20 răng).
"""
from kit import *
import math
# ---------------- số đo đọc trên ảnh mẫu (y = -0,25 là mặt hông phải) ----------------
VAT_LIEU_RIENG={'R_nhua':dict(ten='Vector Grey Polymer',kieu='nhua',mau='4A4E52')}   # nhựa thân dưới xám hơn N: đo trên ảnh mẫu mặt hông 73,77,80
TREN=.345                 # mặt trên thân trên, dưới ray
RAY=(.385,.44)             # đế ray, đỉnh răng ray
XS,XT=.72,3.66            # đuôi và mặt trước thân trên
ZDB=.20                   # trục đế báng
XM,ZM=2.42,-.12           # miệng băng đạn; băng đạn ngả 15 độ, đáy lùi về sau (theo dải gân trước giếng đạn)
NGA=15
GIENG=(XM-.13,-.584,.33,.95,.25,'R_nhua',0,0,-NGA)   # dao khoét giếng đạn dọc trục ngả
def oc1(x,z,y,r=.032):
    """Ốc một mặt: đầu sáu cạnh và lỗ lục giác tối, nổi trên mặt hông ở y."""
    s=1 if y>0 else -1;tru((x,y-s*.01,z),(x,y+s*.012,z),r,'S',6);tru((x,y+s*.008,z),(x,y+s*.016,z),r*.45,'D',6)
def ray(x0,x1,z0,z1,zr,rong=.21,m='H',duoi=False):
    """Ray răng 10 mm: đế liền từ z0 tới z1, răng tới zr (duoi: ray quay xuống)."""
    hop((x0+x1)/2,(z0+z1)/2,x1-x0,abs(z1-z0),rong,m,0,0)
    n=int((x1-x0-.04)/.1)
    for i in range(n):
        x=x0+.05+i*.1+((x1-x0-.04)-n*.1)/2;hop(x+.026,(z1+zr)/2,.052,abs(zr-z1),rong,m,0,0)
# ---------------- thân ----------------
def than_sung(dai_nong=False):
    bo('de_bang')      # đế báng tròn tám cạnh và khối bản lề
    tien([(0,.1),(.03,.125),(.13,.125),(.15,.135),(.58,.135)],'H',8,z=ZDB);hop(.012,ZDB,.03,.11,.07,'D',0,0)
    tam([(.52,.03),(.52,.38),(.58,.41),(.74,.41),(.74,.03)],.34,'H',0,.02);tru((.6,-.18,.02),(.6,-.18,.46),.045,'H',8)
    bo('than_tren')
    hinh=lambda zb:mc2(TREN,zb,.17,(.24,TREN-.05),(.24,zb+.04),.2)
    o=moi(than,[(XS,hinh(.06)),(2.95,hinh(.05)),(2.951,hinh(-.10)),(XT-.12,hinh(-.10)),(XT,[(y*.72,z) for y,z in hinh(-.10)])],'H')
    khoet(o,moi(hop,2.51,.19,.42,.21,.2,'H',-.2,0))                                   # cửa thoát vỏ khoét thật ở hông phải
    ray(XS+.02,XT-.01,TREN-.01,RAY[0],RAY[1])                                         # ray trên dài suốt thân
    ray(2.96,XT-.02,-.09,-.15,-.21)                                                    # ray dưới phía trước
    tam([(2.42,.22),(3.55,.22),(3.55,.18),(2.42,.18)],.02,'D',.245,0)                  # rãnh tay kéo ở hông trái
    for x,z in((1.25,.26),(2.98,.25),(2.08,-.0),(3.1,-.0),(3.55,-.0)): oc1(x,z,-.24);oc1(x,z,.24)
    bo('khoa_nong')    # khóa nòng thấy qua cửa thoát vỏ
    hop(2.5,.19,.62,.2,.2,'P',-.05,.01);hop(2.5,.19,.36,.06,.04,'D',-.15,0)
    bo('can_len_dan')  # tay kéo lên đạn hông trái, chạy theo khóa nòng
    hop(3.42,.2,.12,.07,.08,'H',.28,.012);hop(3.47,.2,.06,.1,.12,'H',.34,.012)
    bo('than_duoi')
    tam([(XS,.06),(.648,.026),(.582,-.145),(.487,-.363),(.42,-.535),(.383,-.686),(.41,-.73),(.464,-.752),(1.11,-.83),(1.36,-.87),(1.32,-.72),
         (1.2,-.709),(.70,-.735),(.668,-.723),(.857,-.248),(.91,-.11),(.98,.06)],.24,'R_nhua',0,.03)                                    # tay cầm và đai dưới
    o=moi(tam,[(1.66,.06),(1.61,.03),(1.599,-.052),(1.562,-.162),(1.326,-.643),(1.26,-.69),(1.30,-.82),(1.479,-.918),(1.97,-.914),(2.115,-.848),
         (2.213,-.845),(2.25,-.88),(2.30,-.86),(2.35,-.70),(2.41,-.55),(2.48,-.38),(2.55,-.25),(2.66,-.13),(2.95,-.10),(2.95,.05)],.54,'R_nhua',0,.03)  # hộp giảm giật và giếng băng đạn
    khoet(o,moi(hop,*GIENG),                                                         # giếng băng đạn rỗng thật
          moi(hop,1.83,-.52,.07,.4,.06,'R_nhua',-.27,0,-8),moi(hop,2.43,-.5,.07,.42,.06,'R_nhua',-.27,0,-8),       # hai rãnh dọc hai bên hông
          moi(hop,1.83,-.52,.07,.4,.06,'R_nhua',.27,0,-8),moi(hop,2.43,-.5,.07,.42,.06,'R_nhua',.27,0,-8))
    b=moi(tam,[(2.15,-.96),(2.25,-.958),(2.27,-.873),(2.32,-.702),(2.38,-.531),(2.45,-.374),(2.53,-.266),(2.64,-.17),(2.80,-.11),(2.80,-.06),
         (2.56,-.12),(2.43,-.28),(2.34,-.45),(2.28,-.62),(2.22,-.80),(2.17,-.90)],.24,'R_nhua',0,.03)                          # dải trước giếng đạn, hẹp hơn hộp
    khoet(b,moi(hop,*GIENG))
    tam([(.90,-.10),(1.62,-.15),(1.62,-.235),(.87,-.185)],.14,'R_nhua',0,.015)                              # vòng cò
    for i in range(9):                                                                                   # gân nhám mặt trước giếng đạn
        t=(i+.5)/9;x=2.53+(2.27-2.53)*t;z=-.266+(-.873+.266)*t;hop(x-.004,z,.04,.035,.22,'R_nhua',0,0,25)
    for i in range(7):                                                                                   # gân nhám mặt trước tay cầm
        t=(i+.5)/7;x=.857+(.668-.857)*t;z=-.248+(-.723+.248)*t;hop(x-.004,z,.035,.03,.2,'R_nhua',0,0,22)
    for x,z in((1.0,-.78),(1.7,-.05),(2.15,-.3),(1.72,-.84),(1.98,-.82)): oc1(x,z,-.27 if x>1.5 else -.12);oc1(x,z,.27 if x>1.5 else .12)
    bo('co')
    tam([(1.12,.07),(1.18,.07),(1.21,-.02),(1.26,-.09),(1.24,-.13),(1.19,-.07),(1.14,.0)],.06,'S',0,.008)
    bo('lay_an_toan')
    tam([(.86,.31),(.93,.35),(1.07,.30),(1.07,.27),(.95,.29),(.88,.27)],.025,'R_nhua',-.255,.006);tru((.96,-.24,.31),(.96,-.272,.31),.03,'R_nhua',6)
    bo('nut_nha_bang')
    hop(2.62,-.08,.07,.06,.6,'R_nhua',0,.01)
    bo('nong')
    xn=6.05 if dai_nong else 4.0
    tien([(XT-.1,.055),(xn-.16,.055),(xn-.155,.066),(xn-.01,.066),(xn,.058)],'S',8);tien([(xn-.002,.035),(xn+.003,.035)],'D',8)
    tien([(XT-.01,.09),(XT+.03,.09),(XT+.035,.07)],'S',8)
# ---------------- báng: mặt cắt đọc trên ảnh mẫu, gốc ở đầu chốt cắm vào đế báng ----------------
def _goc(L,z0=ZDB): return [(x,z+z0) for x,z in L]
def bang_gap(gap=False):
    bo('pk_bang_gap')
    tam(_goc([(-.45,-.27),(-.47,.16),(-.40,.23),(-.05,.23),(-.05,-.27)]),.3,'R_nhua',0,.05);tru((-.42,-.17,ZDB-.29),(-.42,-.17,ZDB+.24),.05,'R_nhua',8)   # khối bản lề
    tam(_goc([(-.05,-.08),(-.05,.08),(.06,.08),(.06,-.08)]),.12,'R_nhua',0,.012)                                                         # chốt cắm
    tam(_goc([(-2.12,.06),(-.71,.09),(-.47,.22),(-.47,.07),(-.71,-.06),(-2.12,-.07)]),.2,'R_nhua',0,.02)                                 # thanh trên
    tam(_goc([(-2.12,-.64),(-.71,-.20),(-.47,-.20),(-.47,-.30),(-.71,-.30),(-2.12,-.76)]),.2,'R_nhua',0,.02)                             # thanh dưới
    tam(_goc([(-1.46,-.48),(-1.13,.0),(-1.03,.0),(-1.36,-.52)]),.18,'R_nhua',0,.015)                                                     # thanh chéo
    tam(_goc([(-2.28,.06),(-2.22,.1),(-2.08,.1),(-2.08,-.78),(-2.24,-.8),(-2.3,-.74)]),.4,'R_nhua',0,.03)                                # đế tì vai
    tam(_goc([(-2.31,.04),(-2.31,-.73),(-2.27,-.76),(-2.27,.07)]),.42,'R_nhua',0,.012)
    if gap:      # gập sang phải quanh chốt bản lề thẳng đứng
        R=Matrix.Translation((-.42,-.17,0))@Matrix.Rotation(math.radians(180),4,'Z')@Matrix.Translation((.42,.17,0))
        for o in bo_nay(): o.data.transform(R)
        for o in bo_nay(): o.data.transform(Matrix.Translation((0,-.16,0)))      # áp sát hông phải
def bang_rut():
    bo('pk_bang_rut')
    tam(_goc([(-.3,-.25),(-.3,.13),(-.02,.13),(.0,.08),(.0,-.2),(-.05,-.25)]),.32,'R_nhua',0,.03);tam(_goc([(-.02,-.08),(-.02,.08),(.06,.08),(.06,-.08)]),.12,'R_nhua',0,.012)
    tien([(-.33,.15),(-.3,.15)],'H',8,z=ZDB-.06);tien([(-1.25,.13),(-.33,.13)],'H',8,z=ZDB-.06)                                    # ống báng
    tam(_goc([(-3.05,.0),(-1.22,.0),(-1.2,-.05),(-1.2,-.34),(-3.05,-.34)]),.36,'R_nhua',0,.03)                                          # ống trượt
    tam(_goc([(-3.3,-.02),(-3.08,.02),(-3.0,-.05),(-2.92,-1.12),(-3.18,-1.18),(-3.32,-.95)]),.4,'R_nhua',0,.03)                         # đế tì vai
    tam(_goc([(-3.0,-.95),(-1.62,-.30),(-1.55,-.34),(-1.62,-.42),(-3.0,-1.1)]),.16,'R_nhua',0,.015)                                      # thanh chéo
    hop(-1.95,ZDB-.4,.5,.12,.08,'R_nhua',0,.012,-12)                                                                                      # cần nhả
def bang_co_dinh():
    bo('pk_bang_co_dinh')
    tam(_goc([(-.3,-.24),(-.3,.12),(-.02,.12),(.0,.07),(.0,-.2),(-.05,-.24)]),.34,'R_nhua',0,.03);tam(_goc([(-.02,-.08),(-.02,.08),(.06,.08),(.06,-.08)]),.12,'R_nhua',0,.012)
    than([(x,mc(ZDB+.1,ZDB-.26,.18,.7,.7,.2,.2)) for x in(-1.9,-.3)],'R_nhua')                                                         # ống bọc
    tam(_goc([(-2.25,.04),(-2.1,.08),(-1.75,-.1),(-1.75,-.4),(-1.45,-.45),(-.62,-.25),(-.62,-.33),(-1.4,-.62),(-2.0,-.86),(-2.12,-.88),(-2.25,-.75)]),.36,'R_nhua',0,.03)
    hop(-1.2,ZDB-.52,.36,.06,.08,'R_nhua',0,.01,-14)
# ---------------- băng đạn: trục thẳng đứng ở x = XM, miệng ở z = ZM ----------------
def _than_bang(z1,rong=.11):
    tam([(XM-.15,ZM),(XM+.155,ZM),(XM+.155,z1),(XM-.155,z1)],2*rong,'R_nhua',0,.016)
    tam([(XM-.13,ZM+.05),(XM+.12,ZM+.05),(XM+.12,ZM),(XM-.13,ZM)],.16,'R_nhua',0,.01)
def bang17():
    bo('pk_dan_17');_than_bang(-1.0);tam([(XM-.175,-1.0),(XM+.2,-1.0),(XM+.21,-1.06),(XM+.17,-1.14),(XM-.18,-1.14),(XM-.19,-1.02)],.26,'R_nhua',0,.016)
def bang33():
    bo('pk_dan_33');_than_bang(-.62)
    tam([(XM-.175,-.62),(XM+.175,-.62),(XM+.175,-1.25),(XM-.175,-1.25)],.25,'R_nhua',0,.016)
    for i in range(6): hop(XM+.18,-.72-i*.09,.03,.04,.2,'R_nhua',0,0)
    tam([(XM-.185,-1.25),(XM+.19,-1.25),(XM+.2,-1.3),(XM+.17,-1.37),(XM-.18,-1.37),(XM-.19,-1.28)],.27,'R_nhua',0,.016)
def trong():
    bo('pk_dan_trong');_than_bang(-.55);zc=-.92
    tien([(XM-.3,.3),(XM-.28,.36),(XM+.28,.36),(XM+.3,.3)],'R_nhua',12,z=zc);tien([(XM+.3,.14),(XM+.31,.12)],'R_nhua',12,z=zc)
    for x in(XM-.12,XM+.08): tien([(x,.36),(x+.004,.375),(x+.05,.375),(x+.054,.36)],'R_nhua',12,z=zc)
    tam([(XM-.2,-.55),(XM+.2,-.55),(XM+.2,-.62),(XM-.2,-.62)],.34,'R_nhua',0,.016)
# ---------------- ốp trước có ray: ống tám cạnh, lỗ khoét thật, ray trên và ray dưới ----------------
OP=(XT,5.93,.10,.235)
def op_ray():
    bo('pk_op_ray');x0,x1,zc,r=OP
    o=moi(ong,x0,x1,r,r-.03,'H',8,zc,0,.5)
    lo=[]
    for sy in(-1,1):
        for i in range(3):
            x=x0+.6+i*.55;lo.append(moi(hop,x,zc+.06,.36,.07,.1,'H',sy*.2,0))
            lo.append(moi(hop,x-.2,zc-.07,.36,.07,.1,'H',sy*.22,0))
    khoet(o,*lo)
    tam([(x0,zc-.12),(x0+.25,zc-.12),(x0+.25,zc+.12),(x0,zc+.12)],.5,'H',0,0)
    ray(x0+.15,x1-.02,zc+r*.92,zc+.31,zc+.37);ray(x1-.72,x1-.02,zc-r*.92,zc-.27,zc-.32)
    tien([(x1-.01,.08),(x1+.002,.08)],'D',8,z=zc)
# ---------------- giảm thanh vuông ----------------
def giam_thanh_vuong(x0=4.0):
    bo('pk_dau_giam_thanh_vuong');s=lambda h:mc(h,-h,h,.62,.62,.19,.19)
    tien([(x0-.06,.075),(x0+.04,.075)],'S',8)
    than([(x0+.02,s(.16)),(x0+.06,s(.19)),(x0+1.8,s(.19)),(x0+1.83,s(.175))],'S')
    for i in range(3): hop(x0+.16+i*.09,.0,.025,.3,.4,'D',0,0,22)
    tien([(x0+1.828,.05),(x0+1.835,.05)],'D',8)
# ---------------- thước ngắm gập ----------------
def thuoc_sau(gap=False):
    bo('pk_thuoc_sau');x=.86
    tam([(x,RAY[1]-.1),(x,RAY[1]+.07),(x+.42,RAY[1]+.07),(x+.42,RAY[1]-.1)],.27,'H',0,.02)
    q=[(x+.02,RAY[1]+.06),(x+.02,RAY[1]+.4),(x+.08,RAY[1]+.45),(x+.15,RAY[1]+.45),(x+.17,RAY[1]+.36),(x+.17,RAY[1]+.06)]
    if gap: q=[(x+.02,RAY[1]+.06),(x+.02,RAY[1]+.15),(x+.4,RAY[1]+.15),(x+.4,RAY[1]+.06)]
    o=moi(tam,q,.2,'H',0,.015)
    if not gap: khoet(o,moi(tru,(x+.095,-.2,RAY[1]+.36),(x+.095,.2,RAY[1]+.36),.025,'H',6))
    tru((x+.08,-.17,RAY[1]+.02),(x+.08,.17,RAY[1]+.02),.04,'H',6)
def thuoc_truoc(gap=False):
    bo('pk_thuoc_truoc');x=3.22
    tam([(x,RAY[1]-.1),(x,RAY[1]+.07),(x+.42,RAY[1]+.07),(x+.42,RAY[1]-.1)],.27,'H',0,.02)
    if gap: tam([(x+.02,RAY[1]+.06),(x+.02,RAY[1]+.15),(x+.4,RAY[1]+.15),(x+.4,RAY[1]+.06)],.22,'H',0,.015)
    else:
        for sy in(-1,1): tam([(x+.03,RAY[1]+.06),(x+.03,RAY[1]+.36),(x+.08,RAY[1]+.4),(x+.15,RAY[1]+.36),(x+.15,RAY[1]+.06)],.05,'H',sy*.085,.012)
        tam([(x+.07,RAY[1]+.06),(x+.07,RAY[1]+.3),(x+.11,RAY[1]+.3),(x+.11,RAY[1]+.06)],.04,'H',0,.006)
    tru((x+.34,-.17,RAY[1]+.02),(x+.34,.17,RAY[1]+.02),.04,'H',6)
PK=dict(bang=dict(gap=bang_gap,rut=bang_rut,co_dinh=bang_co_dinh),dan={'17':bang17,'33':bang33,'trong':trong},op=dict(ray=op_ray),
        dau=dict(giam_thanh_vuong=giam_thanh_vuong),thuoc=dict(sau=thuoc_sau,truoc=thuoc_truoc))
DAI_NONG=6.05-4.0
def dung(ds):
    gap='gap' in ds;bay=sum(p.startswith('bang_') for p in ds)>1      # bay: kiểu chụp so dựng mọi phụ kiện cùng lúc để bày rời
    dai='op_ray' in ds and not bay;than_sung(dai)
    for p in ds:
        if p=='gap': continue
        n,l=p.split('_',1);f=PK[n][l]
        if n=='dau': f(4.0+(DAI_NONG if dai else 0))
        elif n=='dan':
            f();R=Matrix.Translation((XM,0,ZM))@Matrix.Rotation(math.radians(NGA),4,'Y')@Matrix.Translation((-XM,0,-ZM))
            for o in bo_nay(): o.data.transform(R)
        elif n in('bang','thuoc') and l in('gap','sau','truoc'): f(gap)
        else: f()
TEN_KHAU='Vector: tiểu liên khối vuông'
DAI=4.0
CAU_HINH={'mac_dinh':['bang_gap','dan_17','thuoc_sau','thuoc_truoc'],
 'cac_bin':['bang_rut','op_ray','dan_33','thuoc_sau','thuoc_truoc'],
 'giam_thanh':['bang_co_dinh','dan_trong','dau_giam_thanh_vuong','thuoc_sau','thuoc_truoc'],
 'gap_gon':['gap','bang_gap','dan_17','thuoc_sau','thuoc_truoc'],
 'tran':[]}
# Chỗ gắn đồ dùng chung: kinh = giữa mặt trên ray (khoảng trống giữa hai thước ngắm dài 1,9); dau = tâm miệng nòng ngắn, bán kính ren.
# Lắp ốp ray thì nòng dài thêm DAI_NONG: điểm đầu nòng là dau_op_ray.
GAN={'kinh':(2.25,0,RAY[1]),'dau':(4.0,0,0,.066),'dau_op_ray':(4.0+DAI_NONG,0,0,.066)}
THAO=dict(de_bang=(-.55,0,0),than_duoi=(0,0,-.7),co=(0,0,-.7),nut_nha_bang=(0,-.35,-.7),lay_an_toan=(0,-.4,0),khoa_nong=(0,0,.55),can_len_dan=(0,.5,0),
          nong=(.7,0,0),bang=(-.8,0,0),dan=(0,0,-1.4),op=(.6,0,0),dau=(1.2,0,0),thuoc=(0,0,.45))
MO=dict(khoa_nong=(-.5,0,0),can_len_dan=(-.5,0,0),dan=(0,0,-1.0),co=(-.04,0,0),pk_bang_rut=(-.5,0,0))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song. Mốc a: tâm miệng nòng, b: tâm đuôi đế báng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=15,xa=100.0,nhin=(2.0,0,0),a=(4.0,0,0),b=(0,0,ZDB),pa=(864.2,421.7),pb=(455.0,306.0),luoi=(-.2,4.2,-1.9,.8),
             den=((2.0,0,0),5.0),vung_than=(440,280,880,510))
NEO={'bang_gap':((0,ZDB),(373,188)),'bang_rut':((0,ZDB),(447,312)),'bang_co_dinh':((0,ZDB),(306,457)),
 'dan_17':((XM-.13,-.60),(333,580)),'dan_33':((XM-.16,-.71),(420,612)),'dan_trong':((XM-.21,-.91),(535,650)),
 'op_ray':((5.93,.10),(1272,290)),'dau_giam_thanh_vuong':((5.83,0),(1209,364)),'thuoc_sau':((1.07,RAY[1]),(785,238)),'thuoc_truoc':((3.43,RAY[1]),(866,247))}
BAY={p:((x,0,z),px) for p,((x,z),px) in NEO.items()}

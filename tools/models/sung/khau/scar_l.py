"""Khẩu 14: SCAR-L (tên làm việc; tên trong game đặt sau). Súng trường dạng khối, thân trên nhôm màu cát, thân dưới nhựa cát, nòng 14 inch.
Lượt 16 khẩu (25/12/2026): dựng lại theo chuẩn khớp (khop.py) và kiểu mặt vát; chi tiết mảnh in từ bản nhẹ (in_chi_tiet.py).
Giữ góc máy và số đo của lượt 1 (ảnh thiet-ke-2/sung/20-khau/anh-mau/14-scar-l.png, góc 33/22,3 độ, bóng dáng thân trùng 90%).
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y. x = 0 ở mặt sau đế báng khi báng kéo dài; miệng chụp lửa ở x = 8,9 (889 mm).

Chia bộ phận (súng thật liền thân trên tới khối trích khí; ảnh mẫu bày ba ốp thay riêng nên ốp là chỗ gắn riêng của khẩu):
- Thân trên từ mặt sau thân (x = 2,0) tới 5,15 gồm tay kéo; ốp lót tay gắn ở Mount_Handguard (5,15) mọc ra +X, mọi ốp dừng trước bệ đầu ruồi (6,62).
- Đầu ruồi đứng trên khối trích khí, thước ngắm sau đứng trên đuôi thân trên; lắp kính thì cả hai gập xuống (bộ phận *_gap).
- Báng nối ở mặt sau thân (Mount_Stock); khối bản lề là của từng báng (ảnh vẽ mỗi báng một khối nối riêng). Báng gập đen: thế gập không là món riêng (kiem_khop coi là xuyên thân), game làm bằng hoạt ảnh xoay 180 độ quanh bản lề đứng ở x = 1,70, y = -0,245.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục y) là số ước theo súng thật cùng loại; ảnh ba phần tư không đo được.
- Ảnh vẽ ba ốp thay dài gần bằng phần trước liền thân; bản dựng cho ốp bốn ray và ốp ngắn ngắn hơn theo tỉ lệ đo trên ảnh.
- Ốp bốn ray trong ảnh có tấm che màu cát; bản dựng để đen cả (tấm cát trông như ô cửa sổ khi lắp, góp ý vòng trước).
- Trống đạn đẩy lên sát giếng đạn (ảnh vẽ cổ dài 73 mm); trống vẫn to như ảnh.
- Tay kéo ở bên phải như ảnh (súng thật mặc định bên trái, đổi bên được).
- Lược bỏ: chữ khắc, số sê ri, ốc nhỏ dưới 3 mm, lò xo trong giếng đạn, ren ở cổ nòng (món đầu nòng che)."""
from kit import *
import math
import khop
import khoi_nhe as H
from mathutils import Matrix,Vector
TEN_KHAU='SCAR-L: súng trường dạng khối thân cát';DAI=8.9
LOP='truong'
# Ổ khớp riêng. dan: miệng giếng đạn ở z = -0,93 (giữa miệng), lòng giếng 64 x 36 mm, sâu 75 mm tới trần giếng.
# bang: mặt sau thân phẳng; báng chỉ lấn 3 mm, mặt nối cao 88 mm (từ đỉnh thân trên tới đáy thân dưới), ngang 50 mm.
KHOP=dict(dan=dict(sau=.73,rong=(.32,.18)),bang=dict(sau=.03,rong=(.51,.26)))
X_SAU=2.0                                          # mặt sau thân
X_OP=5.15                                          # mặt trước thân trên, gốc của ốp
RAY_Z=.48                                          # mặt trên ray (đỉnh răng)
DIEM={'Mount_Optic':(3.7,0,RAY_Z),'Mount_Muzzle':(8.25,0,0),'Mount_Mag':(3.83,0,-.89),'Mount_Stock':(X_SAU,0,-.06),
      'Mount_Handguard':((X_OP,0,0),(1,0,0),(0,0,1)),
      'Grip':(2.35,0,-1.05),'SupportHand':(5.9,0,-.35),'MuzzlePoint':(8.25,0,0),'EjectPoint':(3.75,-.29,.01),'AimPoint':(2.29,0,.85)}
CHO_THEM={'op':'Mount_Handguard'}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['loe','chup_lua','ham_giat','giam_thanh'],dan=['30','thep','trong'],bang=['gap','ung','rut','pdw'],op=['lien','mlok','ray','ngan'])
MAC_DINH=dict(dau='loe',dan='30',bang='gap',op='lien')
KINH_CAO=False
TEN_MON={'dau_loe':'Chụp lửa của khẩu','dan_30':'Băng nhựa cát 30 viên','dan_thep':'Băng thép 30 viên','dan_trong':'Trống đạn',
         'bang_gap':'Báng gập đen','bang_ung':'Báng cát dáng ủng','bang_rut':'Báng cát rút ống','bang_pdw':'Báng cát hai thanh',
         'op_lien':'Ốp liền thân (rãnh và ray đen)','op_mlok':'Ốp cát rãnh dài','op_ray':'Ốp đen bốn ray','op_ngan':'Ốp cát ngắn'}
TEN_CHO=dict(op='Ốp lót tay')
TEN_CAU_HINH={'ung':'Báng ủng, ốp rãnh, băng thép, lăng kính','rut':'Báng rút, ốp bốn ray, trống, giảm thanh','pdw':'Báng hai thanh, ốp ngắn, hãm giật'}
# Mốc kiểm góc máy: điểm trên súng (đo theo súng thật cùng loại) và điểm ảnh đọc trên ảnh mẫu phóng to hai lần.
MOC=[((8.89,0,0),(991,457),'tâm miệng chụp lửa'),((0,-.13,0),(356.5,305),'góc gần của mặt sau đế báng, ngang trục nòng'),
     ((2.29,0,.90),(517.5,275),'đỉnh lá ngắm sau'),((6.80,0,.985),(837.5,346),'đỉnh vành che đầu ruồi'),
     ((1.80,-.15,-1.84),(479,476),'góc sau dưới tay cầm, mặt phải'),((2.30,-.15,-1.84),(515,483.5),'góc trước dưới tay cầm, mặt phải')]
VAT_LIEU_RIENG={'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='84705A'),
                'R_cat_nhom':dict(ten='Tan Anodized Aluminium',kieu='nhua',mau='7E725A'),
                'R_den':dict(ten='Black Polymer, light',kieu='nhua',mau='3D4042'),
                'R_thep':dict(ten='Grey Barrel Steel',kieu='thep',mau='6E7073')}

# ---------------- phép dựng nhỏ ----------------
def _Y(P,y1,y2,vat=0): return H.dun(P,y1,y2,'y',vat)
def _hcn(x1,x2,z1,z2,c=0): P=[(x1,z1),(x2,z1),(x2,z2),(x1,z2)];return H.cham(P,c) if c else P
def _dua(o,m,goc=1.5): H.don(o,.0015,goc);return them(o,m)
def _bien(o,M):
    o.data.transform(M);return o
def _quay_y(tam,do): x,z=tam;return Matrix.Translation((x,0,z))@Matrix.Rotation(math.radians(do),4,'Y')@Matrix.Translation((-x,0,-z))
def _oc(x,z,y,r=.028,n=8,q=-1):
    """Đầu chốt tròn nổi trên hông (q=-1 hông phải)."""
    return H.tien([(-.02,r),(.012,r),(.018,r*.7)],(x,q*y,z),'y',n,dau=q)
def _sc(zt,zb,wt=.2,w1=.275,w2=.285,wb=.25):
    """Mặt cắt thân trên (y,z): mặt trên, vát trên, hông, vát dưới, đáy."""
    return [(-wt,zt),(wt,zt),(w1,zt-.08),(w2,zb+.06),(wb,zb),(-wb,zb),(-w2,zb+.06),(-w1,zt-.08)]
def _quanh(P,f):
    """Món đo theo tọa độ súng; trừ điểm gắn P để món nằm quanh gốc như chuẩn khớp."""
    def g():
        k=len(bo_nay());f();M=Matrix.Translation(-Vector(P))
        for o in bo_nay()[k:]: o.data.transform(M)
    g.__doc__=f.__doc__;return g

# ---------------- thân ----------------
def _than_tren():
    o=H.loft([(X_SAU,_sc(.355,-.095,.18,.26,.27,.235)),(X_SAU+.06,_sc(.38,-.11)),(4.47,_sc(.38,-.11))])
    o=H.gop(o,H.loft([(4.40,_sc(.38,-.22)),(X_OP,_sc(.38,-.22))]))
    o=H.tru(o,H.tien([(2.15,.13),(4.42,.13)],n=12))                                                              # lòng khóa nòng
    o=H.tru(o,_Y(_hcn(3.35,4.15,-.065,.085,.03),-.4,0))                                                          # cửa thoát vỏ, khoét thật tới lòng khóa nòng
    o=H.tru(o,_Y(_hcn(3.41,5.05,.235,.285,.012),-.4,-.215))                                                     # rãnh tay kéo bên phải
    o=H.tru(o,*[_Y(_hcn(x-.05,x+.05,-.02,.02,.012),q*.24,q*.4) for q in(-1,1) for x in(4.62,4.86)])              # hốc chốt trước
    return H.gop(o,*[_oc(x,.20,.278,.026,8,q) for q in(-1,1) for x in(2.16,2.30)])                                 # hai chốt sau
def _ray_duoi():
    o=H.hop(4.40,X_OP+.004,-.25,.25,-.285,-.21,.012)
    return H.tru(o,*[H.hop(4.47+i*.1,4.52+i*.1,-.20,.20,-.4,-.26) for i in range(7)])                                  # khe ngang mặt dưới ray
def _khoa_nong():
    o=H.tien([(2.2,.10),(2.23,.114),(4.28,.114),(4.30,.10)],n=12)
    return H.gop(o,_Y([(3.55,-.03),(3.95,-.03),(3.95,.05),(3.55,.05)],-.125,-.08,.006),H.tien([(-.13,.025),(-.09,.025)],(4.05,0,.06),'y',8))
def _tay_keo():
    o=_Y(_hcn(4.90,5.04,.24,.28,.01),-.29,-.21)
    return H.gop(o,H.tien([(0,.045),(.20,.045),(.22,.052),(.25,.052),(.26,.04)],(4.975,-.27,.26),'y',8,dau=-1))
def _tam_che():
    o=_Y([(4.30,.03),(4.72,.03),(4.80,-.03),(4.74,-.11),(4.30,-.11)],-.315,-.265,.012)
    return H.gop(o,_oc(4.44,-.04,.315,.022),_oc(4.62,-.04,.315,.022))
def _than_duoi():
    o=_Y([(X_SAU,-.06),(X_SAU,-.5),(2.22,-.58),(2.40,-.68),(2.90,-.70),(3.42,-.70),(3.42,-1.0),(4.12,-.87),(4.18,-.77),(4.18,-.34),(4.20,-.06)],-.24,.24,.025)
    vong=_Y([(2.83,-.66),(2.84,-1.02),(2.90,-1.07),(3.46,-1.07),(3.46,-.66)],-.10,.10,.012)
    vong=H.tru(vong,_Y([(2.92,-.69),(2.93,-.92),(2.98,-.98),(3.43,-.98),(3.43,-.69)],-.3,.3))                       # khe cò
    loe=_Y([(3.40,-.94),(4.16,-.81),(4.20,-.88),(3.40,-1.03)],-.262,.262,.012)                                   # gờ loe miệng giếng
    nut=_Y([(3.18,-.33),(3.60,-.33),(3.62,-.60),(3.20,-.60)],-.255,.255,.012)                                    # ốp nút nhả băng hai bên
    o=H.gop(o,vong,loe,nut,_oc(4.16,-.27,.24,.03),_oc(2.18,-.36,.24,.025),_oc(4.16,-.27,.24,.03,q=1),_oc(2.18,-.36,.24,.025,q=1))
    c=DIEM['Mount_Mag'];r=KHOP['dan']['rong']
    return H.tru(o,H.hop(c[0]-r[0],c[0]+r[0],-r[1],r[1],-1.3,c[2]+KHOP['dan']['sau']-.004))                         # lòng giếng rỗng thật, đúng KHOP
CAM=[(2.43,-.62),(2.88,-.62),(2.82,-.84),(2.74,-.95),(2.73,-1.04),(2.65,-1.13),(2.66,-1.22),(2.57,-1.32),(2.48,-1.42),(2.34,-1.62),(2.34,-1.72),(2.29,-1.84),
     (1.82,-1.84),(1.79,-1.76),(1.80,-1.62),(1.90,-1.40),(2.05,-1.20),(2.22,-1.02),(2.35,-.86),(2.37,-.74),(2.34,-.66)]
def _tay_cam():
    o=_Y(CAM,-.15,.15,.035)
    from shapely.geometry import Polygon,Point
    vung=Polygon([(2.22,-.93),(2.56,-.98),(2.45,-1.40),(1.98,-1.40)]).buffer(-.02).intersection(Polygon(CAM).buffer(-.07));hat=[]
    for i in range(9):
        for j in range(7):
            x,z=1.95+j*.09+(i%2)*.045,-.96-i*.058
            if vung.contains(Point(x,z)):
                for q in(-1,1):
                    a,b=.016,.009;hat.append(H.loft([(q*.13,[(x-a,z-a),(x+a,z-a),(x+a,z+a),(x-a,z+a)]),(q*.161,[(x-b,z-b),(x+b,z-b),(x+b,z+b),(x-b,z+b)])],'y'))   # hạt nổi
    return o,H.gop(*hat)                                                                                       # hạt là khối riêng: gộp vào mặt hông thì mặt phẳng có lỗ, dọn lưới làm hở cạnh
def _nong():
    o=H.tien([(4.40,.10),(7.08,.10),(7.10,.088),(7.60,.088),(7.64,.078),(8.10,.078),(8.104,.06)],n=12)
    o=H.gop(o,H.tien([(6.70,.13),(6.72,.15),(6.98,.15),(7.0,.13),(7.02,.14),(7.12,.14),(7.14,.12)],n=12))
    return o
def _khoi_khi():
    o=_Y([(6.95,.10),(6.95,.26),(6.98,.30),(7.10,.30),(7.13,.26),(7.13,.10)],-.085,.085,.01)
    return H.gop(o,H.tien([(-.02,.04),(.05,.04),(.06,.032)],(7.04,-.085,.21),'y',8,dau=-1))
def _ruoi(gap):
    """Bệ đầu ruồi trên khối trích khí; lá ngắm và vành che gập về sau quanh chốt khi lắp kính."""
    o=_Y([(6.65,.08),(6.65,.48),(6.68,.56),(6.9,.56),(6.93,.50),(6.93,.08)],-.11,.11,.012)
    o=H.gop(o,H.tien([(-.12,.032),(.12,.032)],(6.81,0,.58),'y',8))
    la=H.gop(_Y([(6.77,.56),(6.785,.76),(6.835,.76),(6.85,.56)],-.035,.035,.006),H.tru(H.tien([(6.75,.125),(6.87,.125)],(0,0,.86),n=12),H.tien([(6.61,.08),(7.0,.08)],(0,0,.86),n=12)),
             H.tien([(-.012,.02),(.07,.02),(.09,.012)],(6.81,0,.74),'z',6))
    if gap: _bien(la,_quay_y((6.81,.58),-90))
    return H.gop(o,la)
def _thuoc(gap):
    """Bệ thước ngắm sau trên đuôi thân trên, núm chỉnh bên phải; lá ngắm có lỗ, gập về trước khi lắp kính."""
    o=_Y([(2.04,.36),(2.04,.48),(2.08,.52),(2.50,.54),(2.60,.50),(2.60,.36)],-.14,.14,.014)
    o=H.gop(o,H.tien([(-.02,.075),(.06,.075),(.07,.045),(.09,.045)],(2.14,-.14,.44),'y',10,dau=-1),H.tien([(-.15,.03),(.15,.03)],(2.29,0,.57),'y',8),
          _Y([(2.20,.50),(2.20,.60),(2.38,.60),(2.38,.50)],-.11,-.07,.008),_Y([(2.20,.50),(2.20,.60),(2.38,.60),(2.38,.50)],.07,.11,.008))      # hai tai che lá ngắm
    la=H.tru(_Y([(2.25,.50),(2.255,.86),(2.27,.89),(2.33,.89),(2.345,.86),(2.35,.50)],-.05,.05,.008),H.tien([(-.1,.025),(.1,.025)],(2.30,0,.80),'y',8))
    if gap: _bien(la,_quay_y((2.29,.57),90))
    return H.gop(o,la)
def _co():
    return _Y([(2.97,-.64),(3.02,-.64),(3.03,-.76),(3.08,-.86),(3.12,-.92),(3.08,-.935),(3.02,-.88),(2.995,-.77)],-.03,.03,.008)
def _an_toan():
    o=H.tien([(-.31,.065),(.31,.065)],(2.71,0,-.43),'y',8)
    can=[_Y([(2.70,-.40),(2.75,-.44),(2.61,-.57),(2.56,-.53)],q*.31,q*.34,.006) for q in(-1,1)]
    nut=H.tien([(-.275,.04),(.275,.04)],(3.40,0,-.47),'y',8)                                                     # nút nhả băng xuyên hai bên
    lay=_Y([(3.03,-.04),(3.30,.02),(3.33,-.02),(3.06,-.08)],-.31,-.26,.006)                                      # lẫy giữ khóa nòng
    lay2=_Y([(3.50,-.40),(3.66,-.37),(3.66,-.44),(3.50,-.47)],.24,.27,.006)                                       # lẫy nhả khóa nòng bên trái
    return H.gop(o,*can,nut,lay,lay2)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Có kính thì thước ngắm sau và đầu ruồi gập."""
    gap='kinh' in co
    bo('than_tren');_dua(_than_tren(),'R_cat_nhom');khop.ray(2.62,X_OP,RAY_Z,'R_cat_nhom',chim=.03)
    bo('ray_duoi');_dua(_ray_duoi(),'R_den')
    bo('khoa_nong');_dua(_khoa_nong(),'R_thep')
    bo('tay_keo');_dua(_tay_keo(),'R_den')
    bo('tam_che');_dua(_tam_che(),'R_den')
    bo('than_duoi');_dua(_than_duoi(),'R_cat')
    bo('tay_cam');k,hat=_tay_cam();_dua(k,'R_cat');_dua(hat,'R_cat')
    bo('co');_dua(_co(),'R_den')
    bo('khoa_an_toan');_dua(_an_toan(),'R_den')
    bo('nong');_dua(_nong(),'R_thep');khop.co_nong(8.25,LOP)
    bo('khoi_khi');_dua(_khoi_khi(),'R_den')
    bo('dau_ruoi_gap' if gap else 'dau_ruoi');_dua(_ruoi(gap),'R_den')
    bo('thuoc_ngam_gap' if gap else 'thuoc_ngam');_dua(_thuoc(gap),'R_den')

# ---------------- báng (dựng theo tọa độ súng, gốc ở Mount_Stock) ----------------
S0=DIEM['Mount_Stock']
def _dem(x2,zt,zb,w):
    """Đệm cao su đen ở đuôi báng."""
    return _Y([(0,zt-.02),(.02,zt),(x2,zt),(x2,zb),(.02,zb),(0,zb+.04)],-w,w,.012)
def _bang_gap(gap=False):
    k=_Y([(1.72,.02),(1.78,.30),(1.86,.44),(X_SAU+.004,.44),(X_SAU+.004,-.5),(1.95,-.48),(1.74,-.32)],-.24,.24,.02)
    k=H.gop(k,*[H.tien([(z1,.062),(z0,.062)],(1.70,-.245,0),'z',8) for z0,z1 in((.30,.14),(.02,-.14),(-.26,-.42))])     # bản lề đứng bên phải
    k=H.tru(k,*[_Y(_hcn(1.76,1.96,z-.04,z+.04,.01),q*.22,q*.3) for q in(-1,1) for z in(.18,-.06,-.30)])
    can=H.loft([(.26,[(-.084,-.02),(.084,-.02),(.12,-.062),(.12,-.328),(.084,-.37),(-.084,-.37),(-.12,-.328),(-.12,-.062)]),(1.67,[(-.084,-.02),(.084,-.02),(.12,-.062),(.12,-.328),(.084,-.37),(-.084,-.37),(-.12,-.328),(-.12,-.062)])])
    can=H.tru(can,*[_Y(_hcn(a,b,z-.025,z+.025,.02),-.3,.3) for a,b in((.38,1.06),(1.14,1.54)) for z in(-.12,-.25)])        # khe dọc cánh báng
    de=_Y([(.02,.04),(.05,.07),(.26,.07),(.31,.02),(.31,-.54),(.26,-.60),(.06,-.60),(.02,-.55)],-.13,.13,.025)
    de=H.tru(de,H.tien([(-.3,.05),(.3,.05)],(.17,0,-.44),'y',8),_Y(_hcn(.08,.24,-.30,-.08,.02),-.3,.3))
    dem=_Y([(0,.0),(.03,.03),(.03,-.57),(0,-.54)],-.12,.12,.008)
    L=[can,de,dem]
    if gap:      # gập sang phải quanh bản lề đứng
        M=Matrix.Translation((1.70,-.245,0))@Matrix.Rotation(math.pi,4,'Z')@Matrix.Translation((-1.70,.245,0))
        for o in L: _bien(o,M)
    _dua(k,'R_den');_dua(H.gop(can,de),'R_den');_dua(dem,'R_den')
def _bang_ung():
    k=_Y([(1.60,.38),(X_SAU+.004,.38),(X_SAU+.004,-.5),(1.90,-.5),(1.60,-.40)],-.20,.20,.02)
    k=H.tru(k,*[_Y(_hcn(1.70+i*.1,1.74+i*.1,-.36,.30),q*.17,q*.3) for q in(-1,1) for i in range(3)])         # rãnh đứng khối nối
    than_=_Y([(.06,.36),(1.64,.36),(1.64,-.12),(1.04,-.12),(.40,-.82),(.34,-.95),(.06,-.95)],-.16,.16,.025)
    than_=H.tru(than_,*[_Y(_hcn(.62,1.46,-.05,.24,.03),q*.14,q*.3) for q in(-1,1)],*[_Y(H.cham([(.30,-.12),(.62,-.12),(.30,-.60)],.03),q*.14,q*.3) for q in(-1,1)])  # hốc nhẹ hai bên
    gan=[_Y([(.46+i*.11,-.70+i*.12),(.50+i*.11,-.67+i*.12),(.58+i*.11,-.76+i*.12),(.54+i*.11,-.79+i*.12)],-.13,.13,.006) for i in range(5)]   # gân dưới chéo
    ma=_Y([(.70,.36),(1.50,.36),(1.50,.42),(1.42,.45),(.78,.45),(.70,.42)],-.13,.13,.02)                          # gờ tì má
    _dua(H.gop(k,than_,ma,*gan),'R_cat');_dua(_dem(.07,.37,-.97,.17),'R_den')
def _bang_rut():
    ong_=H.tien([(1.10,.15),(1.82,.15),(1.84,.17),(1.98,.17),(X_SAU+.004,.16)],(0,0,-.02),n=12)
    de=_Y([(1.84,.32),(X_SAU+.004,.32),(X_SAU+.004,-.42),(1.84,-.42)],-.20,.20,.02)                         # đế nối vào thân
    than_=_Y([(.06,.36),(1.12,.36),(1.20,.28),(1.20,-.20),(.98,-.24),(.36,-.86),(.33,-.97),(.06,-.97)],-.17,.17,.025)
    than_=H.tru(than_,_Y(H.cham([(.30,-.36),(.86,-.30),(.34,-.80)],.04),-.3,.3),H.tien([(1.0,.155),(1.3,.155)],(0,0,-.02),n=12))   # ô khung tam giác, lòng ống
    than_=H.tru(than_,*[_Y(_hcn(.40,1.02,.10,.26,.03),q*.15,q*.3) for q in(-1,1)])
    chot=H.tien([(-.03,.035),(.03,.035)],(.70,0,-.30),'z',8)
    _dua(than_,'R_cat');_dua(H.gop(ong_,de),'R_den');_dua(_dem(.07,.37,-.98,.18),'R_den');_dua(chot,'R_den')
def _bang_pdw():
    k=_Y([(1.40,.36),(X_SAU+.004,.36),(X_SAU+.004,-.44),(1.75,-.46),(1.55,-.32),(1.40,-.20)],-.20,.20,.02)
    k=H.tru(k,H.tien([(1.2,.10),(1.6,.10)],(0,0,.0),n=12),*[_Y(_hcn(1.50,1.88,.06,.26,.02),q*.18,q*.3) for q in(-1,1)])
    thanh=[H.tien([(.30,.042),(1.50,.042),(1.54,.03)],(0,y,z),n=8) for y,z in((-.10,.18),(.10,-.12))]
    de=_Y([(.06,.36),(.36,.36),(.42,.20),(.38,-.30),(.30,-.95),(.08,-.97),(.04,-.82),(.12,-.30),(.06,.20)],-.20,.20,.02)
    de=H.tru(de,_Y(H.cham([(.15,-.28),(.28,-.28),(.22,-.78),(.14,-.78)],.03),-.3,.3))
    vai=_Y([(.30,.30),(.62,.30),(.62,-.06),(.30,-.06)],-.17,.17,.02)                                          # khối kẹp hai thanh sau đế
    _dua(k,'R_cat');_dua(H.gop(de,vai),'R_cat')
    for t in thanh: _dua(t,'R_thep')
    _dua(_dem(.06,.36,-.97,.205),'R_den')
# ---------------- ốp lót tay (gốc ở Mount_Handguard, mọc ra +X) ----------------
O0=(X_OP,0,0)
def _long(x1,x2,r=.125): return H.tien([(x1,r),(x2+.1,r)],n=12)
def _op_lien():
    x2=6.60;o=H.loft([(X_OP-.004,_sc(.38,-.22)),(x2-.06,_sc(.38,-.22)),(x2,_sc(.36,-.20,.18,.255,.265,.23))])
    o=H.tru(o,_long(X_OP-.1,x2),*[_Y(_hcn(x-.135,x+.135,.19,.25,.025),q*.22,q*.4) for x in(5.42,5.78,6.14) for q in(-1,1)])     # ba rãnh M-LOK hai bên
    ray=H.hop(5.30,6.54,-.30,.30,-.215,.035,.012)
    ray=H.gop(ray,*[H.hop(5.33+i*.123-.03,5.33+i*.123+.03,-.33,.33,-.21,.03) for i in range(10)],H.hop(X_OP-.004,6.58,-.25,.25,-.30,-.21,.012))
    ray=H.tru(ray,*[H.hop(5.22+i*.1,5.27+i*.1,-.20,.20,-.4,-.26) for i in range(13)])
    _dua(o,'R_cat_nhom');khop.ray(X_OP-.004,x2-.04,RAY_Z,'R_cat_nhom',chim=.03);_dua(ray,'R_den')
def _ong_op(x2,zb=-.30):
    S=lambda d:[(-.17+d,.38-d*.3),(.17-d,.38-d*.3),(.27-d,.28),(.27-d,zb+.10),(.17-d,zb+d*.3),(-.17+d,zb+d*.3),(-.27+d,zb+.10),(-.27+d,.28)]
    return H.loft([(X_OP-.004,S(0)),(x2-.05,S(0)),(x2,S(.02))])
def _op_mlok():
    x2=6.54;o=_ong_op(x2)
    o=H.tru(o,_long(X_OP-.1,x2),*[_Y(_hcn(5.38+i*.24,5.56+i*.24,.15,.21,.025),-.4,.4) for i in range(5)],*[_Y(_hcn(5.50+i*.24,5.68+i*.24,-.10,-.04,.025),-.4,.4) for i in range(4)])
    _dua(o,'R_cat_nhom');khop.ray(X_OP-.004,x2-.04,RAY_Z,'R_cat_nhom',chim=.03)
def _op_ray():
    x2=6.45;o=_ong_op(x2,-.26)
    o=H.tru(o,_long(X_OP-.1,x2),*[_Y(_hcn(5.35+i*.2,5.47+i*.2,-.02,.12,.02),-.4,.4) for i in range(6)])
    R=khop.RAY_R;s=[(-R,0),(R,0),(R,.018),(R*.74,.045),(R*.74,.09),(-R*.74,.09),(-R*.74,.045),(-R,.018)]
    for q in(-1,1):                                                                                                    # ray hai bên và ray dưới, cùng cỡ ray chuẩn
        o=H.gop(o,H.loft([(x,[(q*(.33-z),y+.05) for y,z in s]) for x in(X_OP+.03,x2-.03)]))
        o=H.gop(o,*[H.hop(X_OP+.06+i*.1,X_OP+.112+i*.1,q*.33,q*.36,-.056,.156) for i in range(12)])
    o=H.gop(o,H.loft([(x,[(y,-.33+z) for y,z in s]) for x in(X_OP+.03,x2-.03)]),*[H.hop(X_OP+.06+i*.1,X_OP+.112+i*.1,-.106,.106,-.36,-.33) for i in range(12)])
    _dua(o,'R_den');khop.ray(X_OP-.004,x2-.04,RAY_Z,'R_den',chim=.03)
def _op_ngan():
    x2=6.02;o=_ong_op(x2)
    o=H.tru(o,_long(X_OP-.1,x2),*[H.tien([(-.4,.05),(.4,.05)],(5.36+i*.12,0,.17),'y',8) for i in range(6)])
    o=H.gop(o,*[H.hop(5.24+i*.12,5.30+i*.12,-.30,.30,-.22,.06) for i in range(7)],H.hop(5.20,x2-.06,-.285,.285,-.06,-.02))
    _dua(o,'R_cat_nhom');khop.ray(X_OP-.004,x2-.04,RAY_Z,'R_cat_nhom',chim=.03)
# ---------------- băng đạn (tọa độ súng lúc nằm trong giếng) ----------------
def _bang_dan(sau,truoc,w,m,de=True,gan=()):
    o=_Y(sau+truoc[::-1],-w,w,.02)
    o=H.tru(o,H.hop(sau[0][0]+.04,truoc[0][0]-.04,-w+.025,w-.025,-.30,-.10))                                        # lòng miệng băng
    o=H.gop(o,*[_Y([(sau[0][0]+.01,-.30),(sau[0][0]+.01,-.16),(sau[0][0]+.30,-.16),(sau[0][0]+.36,-.30)],q*(w-.035),q*w) for q in(-1,1)])   # môi kẹp
    if de:
        a,b=sau[-1],truoc[-1];o=H.gop(o,_Y([(a[0]-.03,a[1]+.05),(b[0]+.04,b[1]+.05),(b[0]+.05,b[1]-.05),(a[0]-.02,a[1]-.05)],-w-.02,w+.02,.015))
    if gan: o=H.gop(o,*gan)
    _dua(o,m);_dua(H.tien([(sau[0][0]+.06,.05),(truoc[0][0]-.12,.05),(truoc[0][0]-.06,.03)],(0,0,-.225),n=8),'C')   # viên đạn trên cùng
def _dan_30():
    sau=[(3.54,-.16),(3.54,-1.0),(3.60,-1.5),(3.72,-1.95)];tr=[(4.12,-.16),(4.12,-.9),(4.20,-1.4),(4.33,-1.85)]
    gan=[_Y([(3.555+.02*k,-1.10-k*.22),(4.13+.03*k,-1.04-k*.22),(4.135+.03*k,-1.08-k*.22),(3.56+.02*k,-1.14-k*.22)],-.137,.137,.006) for k in range(3)]
    _bang_dan(sau,tr,.13,'R_cat',gan=gan)
def _dan_thep():
    sau=[(3.54,-.16),(3.53,-.8),(3.60,-1.35),(3.76,-1.9)];tr=[(4.12,-.16),(4.12,-.75),(4.23,-1.3),(4.41,-1.8)]
    gan=[_Y([(3.54+d,-.30),(3.54+d,-.8),(3.60+d,-1.33),(3.75+d,-1.82),(3.80+d,-1.81),(3.65+d,-1.32),(3.59+d,-.8),(3.59+d,-.30)],-.128,.128,.006) for d in(.15,.36)]
    _bang_dan(sau,tr,.12,'A',gan=gan)
def _dan_trong():
    c=(3.95,-1.56);r=.56
    co_=_Y([(3.54,-.16),(4.12,-.16),(4.12,-1.10),(3.54,-1.10)],-.13,.13,.02)
    co_=H.tru(co_,H.hop(3.58,4.08,-.105,.105,-.30,-.10))
    tr=H.tien([(-.33,r-.04),(-.30,r),(.30,r),(.33,r-.04)],(c[0],0,c[1]),'y',16)
    vanh=[H.tien([(q*.33-.02,.30),(q*.33+.02,.30)],(c[0],0,c[1]),'y',12) for q in(-1,1)]
    oc_=[H.tien([(q*.35-.03,.11),(q*.35+.03,.11)],(c[0],0,c[1]),'y',8) for q in(-1,1)]
    vai=_Y([(3.50,-.98),(4.18,-.98),(4.26,-1.12),(3.42,-1.12)],-.20,.20,.02)
    _dua(H.gop(co_,tr,*vanh,*oc_,vai),'R_den');_dua(H.tien([(3.60,.05),(4.0,.05),(4.06,.03)],(0,0,-.225),n=8),'C')
def _dau_loe():
    """Chụp lửa ba chấu của khẩu: trùm cổ nòng chuẩn, mọc ra +X 65 mm."""
    r=khop.CO_NONG[LOP][0]
    o=H.tien([(-.15,.11),(.07,.11),(.08,.12),(.17,.12),(.18,.105),(.20,.105),(.21,.125),(.65,.125)],n=12)
    o=H.tru(o,H.tien([(-.3,r-khop.LAN),(.002,r-khop.LAN),(.0021,.075),(.8,.075)],n=12))
    o=H.tru(o,*[H.hop(.28,.70,-.03,.03,.06,.2) for _ in(0,)])
    for a in(90,180,270):
        b=H.hop(.28,.70,-.03,.03,.06,.2);b.data.transform(Matrix.Rotation(math.radians(a),4,'X'));o=H.tru(o,b)
    _dua(o,'R_thep')
M0=DIEM['Mount_Mag']
PK=dict(bang=dict(gap=_quanh(S0,_bang_gap),ung=_quanh(S0,_bang_ung),rut=_quanh(S0,_bang_rut),pdw=_quanh(S0,_bang_pdw)),
        op=dict(lien=_quanh(O0,_op_lien),mlok=_quanh(O0,_op_mlok),ray=_quanh(O0,_op_ray),ngan=_quanh(O0,_op_ngan)),
        dan={'30':_quanh(M0,_dan_30),'thep':_quanh(M0,_dan_thep),'trong':_quanh(M0,_dan_trong)},dau=dict(loe=_dau_loe))
CAU_HINH={'mac_dinh':[],
 'ung':['bang_ung','op_mlok','dan_thep','kinh_lang_kinh'],
 'rut':['bang_rut','op_ray','dan_trong','kinh_holo','dau_giam_thanh'],
 'pdw':['bang_pdw','op_ngan','kinh_phan_xa','dau_ham_giat']}
# kiểu chụp "so" và lớp "So với ảnh mẫu": mỗi món bày rời đúng chỗ trong ảnh mẫu (điểm trên súng, điểm ảnh). Ba món đi theo thân để cuối, neo ở điểm nhìn.
BAY={'bang_ung':((X_SAU,0,-.06),(327.5,170)),'bang_rut':((X_SAU,0,-.02),(255,292.5)),'bang_pdw':((X_SAU,0,-.04),(192.5,420)),
     'op_mlok':((X_OP,0,0),(912.5,190)),'op_ray':((X_OP,0,0),(870,242.5)),'op_ngan':((X_OP,0,0),(827.5,310)),
     'dan_30':((3.83,0,-.16),(272.5,490)),'dan_thep':((3.83,0,-.16),(392.5,520)),'dan_trong':((3.83,0,-.16),(512.5,552.5)),
     'dau_loe':((4.45,0,0),(670.14,377.68)),'bang_gap':((4.45,0,0),(670.14,377.68)),'op_lien':((4.45,0,0),(670.14,377.68))}   # điểm nhìn của máy ảnh: món đi theo thân không bị dời
THAO=dict(than_tren=(0,0,1.1),ray_duoi=(0,0,.5),khoa_nong=(-.2,0,2.0),tay_keo=(.4,-.6,1.4),tam_che=(0,-.6,.6),than_duoi=(0,0,-.2),tay_cam=(-.4,0,-1.2),co=(0,-.9,-.7),khoa_an_toan=(0,-.9,-.4),
          nong=(1.9,0,0),khoi_khi=(1.9,0,.6),dau_ruoi=(1.9,0,1.3),dau_ruoi_gap=(1.9,0,1.3),thuoc_ngam=(0,0,2.0),thuoc_ngam_gap=(0,0,2.0),
          bang=(-.9,0,0),op=(1.0,0,.6),dan=(0,0,-1.8),kinh=(0,0,1.3),dau=(2.6,0,0))
MO=dict(tay_keo=(-1.0,0,0),khoa_nong=(-1.0,0,0),dan=(0,0,-1.3))
# Máy ảnh của ảnh mẫu (1344 x 756), giữ từ lượt 1. Mốc a: tâm miệng chụp lửa; b: góc gần của mặt sau đế báng, ngang trục nòng.
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=22.3,xa=100.0,nhin=(4.45,0,0),a=(8.89,0,0),b=(0,-.13,0),pa=(991,457),pb=(356.5,305),luoi=(0,8.9,-2.2,1.2),
             vung_than=(345,270,1000,500))

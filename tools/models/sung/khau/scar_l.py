"""Khẩu 14: SCAR-L (tên làm việc; tên trong game đặt sau). Súng trường dạng khối, thân trên nhôm màu cát, thân dưới nhựa cát, nòng 14 inch.
Lượt soát bốn khẩu (26/12/2026): dựng lại phụ kiện, thân dưới, tay cầm theo ảnh phóng 4 lần; ảnh mẫu thắng số đo súng thật về hình, chi tiết, tỉ lệ.
Lưới nhẹ dựng bằng khoi_nhe, chi tiết mảnh in từ bản nét (NET, in_chi_tiet.py). Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/14-scar-l.png, góc máy 33/22,3 độ.
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y. x = 0 ở mặt sau đế báng khi báng kéo dài; miệng chụp lửa ở x = 8,9 (889 mm).

Chia bộ phận (súng thật liền thân trên tới khối trích khí; ảnh mẫu bày ba ốp thay riêng nên ốp là chỗ gắn riêng của khẩu):
- Thân trên từ mặt sau thân (x = 2,0) tới 5,15 gồm tay kéo; ốp lót tay là vỏ mỏng rỗng gắn ở Mount_Handguard (5,15), mọc ra +X, dài theo ảnh.
- Tháp đầu ruồi chỉ có khi lắp ốp liền thân; ba ốp dài trùm qua chỗ đó nên đầu ruồi gập nằm trên ray của ốp. Lắp kính thì thước ngắm sau cũng gập (bộ phận *_gap).
- Báng nối ở mặt sau thân (Mount_Stock); khối bản lề là của từng báng (ảnh vẽ mỗi báng một khối nối riêng). Báng gập đen: thế gập không là món riêng (kiem_khop coi là xuyên thân), game làm bằng hoạt ảnh xoay 180 độ quanh bản lề đứng ở x = 1,70, y = -0,245.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục y) là số ước theo súng thật cùng loại; ảnh ba phần tư không đo được.
- Băng thép và trống trong ảnh vẽ nghiêng và cổ dài hơn giếng đạn của thân, nên bóng dáng hai món này chỉ trùng khoảng 80%.
- Ba ốp thay vượt mức 1.200 tam giác một món (vỏ rỗng, lỗ thủng thật); cả khẩu vẫn dưới 14.000.
- Tay kéo ở bên phải như ảnh (súng thật mặc định bên trái, đổi bên được).
- Lược bỏ: chữ khắc, số sê ri, ốc nhỏ dưới 3 mm, lò xo trong giếng đạn, ren ở cổ nòng (món đầu nòng che)."""
from kit import *
import math
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X      # bản nhẹ (lưới vào game) và bản nét (chỉ để in chi tiết)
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
                'R_cat_nhom':dict(ten='Tan Anodized Aluminium',kieu='nhua',mau='877A5D'),
                'R_cat_sang':dict(ten='Light Tan Polymer',kieu='nhua',mau='968160'),
                'R_den':dict(ten='Black Polymer, light',kieu='nhua',mau='3D4042'),
                'R_thep':dict(ten='Grey Barrel Steel',kieu='thep',mau='6E7073'),
                'R_xam':dict(ten='Neutral Grey Steel',kieu='thep',mau='9C9D9D'),
                'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='141516')}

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
def _sc(zt,zb,wt=.2,w1=.268,w2=.285,wb=.25,zg=.09):
    """Mặt cắt thân trên (y,z): mặt trên, vát trên, hông trên thụt vào, gờ dọc ở cao zg, hông dưới, vát dưới, đáy."""
    return [(-wt,zt),(wt,zt),(w1,zt-.08),(w1,zg+.015),(w2,zg),(w2,zb+.06),(wb,zb),(-wb,zb),(-w2,zb+.06),(-w2,zg),(-w1,zg+.015),(-w1,zt-.08)]
def _quanh(P,f,co=(1,1,1)):
    """Món đo theo tọa độ súng; trừ điểm gắn P để món nằm quanh gốc như chuẩn khớp. co: chỉnh cỡ cả món quanh điểm gắn cho khớp cỡ trên ảnh mẫu."""
    def g():
        k=len(bo_nay());f();M=Matrix.Diagonal((*co,1))@Matrix.Translation(-Vector(P))
        for o in bo_nay()[k:]: o.data.transform(M)
    g.__doc__=f.__doc__;return g

# ---------------- thân ----------------
def _than_tren():
    o=H.loft([(X_SAU,_sc(.355,-.185,.18,.26,.27,.235)),(X_SAU+.06,_sc(.38,-.20)),(4.47,_sc(.38,-.20))])
    o=H.gop(o,H.loft([(4.40,_sc(.38,-.22)),(X_OP,_sc(.38,-.22))]))
    o=H.tru(o,H.tien([(2.15,.13),(4.42,.13)],n=12))                                                              # lòng khóa nòng
    o=H.tru(o,_Y(_hcn(3.44,4.28,-.13,.09,.03),-.4,0))                                                            # cửa thoát vỏ dài, khoét thật tới lòng khóa nòng
    o=H.tru(o,_Y(_hcn(3.41,5.05,.285,.345,.012),-.4,-.17))                                                      # rãnh tay kéo bên phải, trên mặt vát
    o=H.tru(o,*[_Y(_hcn(x-.05,x+.05,-.02,.02,.012),q*.24,q*.4) for q in(-1,1) for x in(4.62,4.86)])              # hốc chốt trước
    c=DIEM['Mount_Mag'];r=KHOP['dan']['rong'];return H.tru(o,H.hop(c[0]-r[0],c[0]+r[0],-r[1],r[1],-1.3,c[2]+KHOP['dan']['sau']))       # đáy thân trên hở đúng chỗ đầu băng
def _ray_day(x1,x2,zt):
    """Dải đen dưới thân trước: tấm rộng trên, ray hẹp có răng dưới (răng cắt hết bề ngang nên thấy ở đường viền)."""
    o=H.gop(H.hop(x1,x2,-.25,.25,zt-.075,zt,.012),H.hop(x1,x2,-.15,.15,zt-.19,zt-.06,.01));n=int((x2-x1-.06)/.1)
    return H.tru(o,*[H.hop(x1+.05+i*.1,x1+.098+i*.1,-.4,.4,zt-.3,zt-.15) for i in range(n)])
def _ray_duoi(): return _ray_day(4.40,X_OP+.004,-.17)
def _chot():
    """Đầu chốt thép đen trên hai hông: hai chốt sau thân trên, chốt bản lề và chốt nhỏ thân dưới."""
    return H.gop(*[_oc(x,z,y,r,8,q) for q in(-1,1) for x,z,y,r in((2.16,-.05,.285,.032),(2.29,-.05,.285,.032),(4.10,-.27,.24,.042),(2.18,-.36,.24,.02),(2.61,-.29,.24,.022),(2.98,-.56,.24,.022))])
def _khoa_nong():
    o=H.tien([(2.2,.10),(2.23,.114),(4.28,.114),(4.30,.10)],n=12)
    return H.gop(o,_Y([(3.55,-.03),(3.95,-.03),(3.95,.05),(3.55,.05)],-.125,-.08,.006),H.tien([(-.13,.025),(-.09,.025)],(4.05,0,.06),'y',8))
def _tay_keo():
    """Tay kéo: khối trượt trong rãnh và ống trụ to hở đầu chĩa ra bên phải."""
    o=H.gop(_Y(_hcn(4.88,5.04,.285,.34,.01),-.29,-.18),H.tien([(0,.056),(.21,.056),(.225,.044)],(4.96,-.25,.31),'y',10,dau=-1))
    return H.tru(o,H.tien([(.13,.03),(.4,.03)],(4.96,-.25,.31),'y',8,dau=-1))
def _tam_che():
    """Tấm chắn vỏ trước cửa thoát vỏ (ba lỗ) và lẫy đen tròn đầu sau cửa."""
    o=_Y(H.cham([(4.33,.10),(4.84,.12),(4.93,.06),(4.91,-.05),(4.36,-.08)],.035),-.345,-.27,.03)
    o=H.tru(o,*[H.tien([(-.4,.02),(-.325,.02)],(x,0,z),'y',6) for x,z in((4.45,.02),(4.70,.03))])
    lay=H.loft([(3.08,[(-.27,-.07),(-.31,-.07),(-.32,-.05),(-.32,.02),(-.31,.04),(-.27,.04)]),(3.18,[(-.27,-.10),(-.33,-.10),(-.36,-.07),(-.36,.03),(-.33,.06),(-.27,.06)]),(3.44,[(-.27,-.10),(-.33,-.10),(-.36,-.07),(-.36,.03),(-.33,.06),(-.27,.06)])])     # khối lẫy dày, đầu sau vát
    return o,H.tru(lay,H.tien([(.03,.02),(.2,.02)],(3.14,-.27,-.01),'y',8,dau=-1))
def _than_duoi():
    o=_Y([(X_SAU,-.17),(X_SAU,-.5),(2.22,-.58),(2.40,-.68),(2.90,-.70),(3.42,-.70),(3.42,-1.0),(4.12,-.87),(4.18,-.77),(4.18,-.34),(4.20,-.17)],-.24,.24,.025)
    vong=_Y([(2.70,-.66),(2.70,-1.04),(2.76,-1.075),(3.46,-1.075),(3.46,-.66)],-.055,.055,.01)                   # vòng cò thấp, mỏng
    vong=H.tru(vong,_Y([(2.86,-.69),(2.86,-.97),(2.91,-1.02),(3.43,-1.02),(3.43,-.69)],-.3,.3))                       # khe cò
    loe=H.gop(_Y([(3.40,-.90),(4.17,-.775),(4.205,-.80),(4.165,-.895),(4.12,-.905),(3.40,-1.035)],-.258,.258,.02),_Y([(4.05,-.18),(4.33,-.18),(4.29,-.35),(4.15,-.44),(4.05,-.44)],-.17,.17,.02))      # gờ vát miệng giếng, tai chốt bản lề nhô trước
    nut=H.tru(_Y(H.cham([(3.22,-.33),(3.58,-.33),(3.60,-.60),(3.24,-.60)],.04),-.268,.268,.014),*[_Y(H.cham(_hcn(3.37,3.52,-.56,-.38),.03),*sorted((q*.245,q*.4))) for q in(-1,1)])                      # ốp nút nhả băng hai bên
    o=H.gop(o,vong,loe,nut)
    c=DIEM['Mount_Mag'];r=KHOP['dan']['rong']
    return H.tru(o,H.hop(c[0]-r[0],c[0]+r[0],-r[1],r[1],-1.3,c[2]+KHOP['dan']['sau']-.004))                         # lòng giếng rỗng thật, đúng KHOP
# Tay cầm thẳng, mặt vát: đường viền mặt gần đo trên ảnh (mặt y = -0,15); mép trước có hai bậc tì ngón.
CAM=[(2.34,-.62),(2.76,-.62),(2.76,-.82),(2.70,-.88),(2.70,-1.03),(2.735,-1.07),(2.54,-1.20),(2.51,-1.30),(2.54,-1.38),(2.40,-1.475),(2.36,-1.53),
     (2.245,-1.765),(2.275,-1.815),(2.255,-1.85),(2.12,-1.825),(1.99,-1.805),(1.86,-1.765),(1.79,-1.72),(1.79,-1.65),(1.935,-1.405),(2.0,-1.31),(2.30,-.87),(2.335,-.80)]
TAM_CAM=[(2.30,-1.0),(2.58,-1.06),(2.45,-1.36),(2.30,-1.56),(2.21,-1.74),(1.94,-1.70),(1.90,-1.63),(2.03,-1.40)]          # tấm nổi trên hai hông
def _tay_cam():
    o=_Y([(x+(.02 if x>2.2 else -.005),z-.03) if z<-1.3 else (x,z) for x,z in CAM],-.15,.15,.04)
    return H.gop(o,*[_Y(H.cham(TAM_CAM,.03),*sorted((q*.13,q*.163)),.01) for q in(-1,1)])
def _nong():
    o=H.tien([(4.40,.10),(7.08,.10),(7.10,.096),(7.60,.096),(7.64,.080),(8.10,.080),(8.104,.06)],n=12)
    o=H.gop(o,H.tien([(6.70,.115),(6.72,.128),(6.98,.128),(7.0,.118),(7.12,.118),(7.14,.115)],n=12))
    return o
def _khoi_khi():
    """Ống khí thép từ thân trên ra, chân nối xuống vành trích khí trên nòng, chốt nhỏ bên phải."""
    o=H.gop(H.tien([(6.56,.068),(7.04,.068)],(0,0,.27),n=12),_Y([(6.76,.08),(6.76,.26),(7.00,.26),(7.00,.08)],-.05,.05,.01))
    return H.gop(o,H.tien([(-.03,.03),(.03,.03),(.04,.02)],(6.88,-.12,.10),'y',8,dau=-1))
def _num_khi():
    """Núm chỉnh khí đen có khấc ở đầu ống khí."""
    o=H.tien([(7.02,.072),(7.05,.074),(7.15,.074),(7.17,.06)],(0,0,.27),n=8)
    kh=[]
    for a in(0,60,120,180,240,300): t=H.hop(7.09,7.3,-.014,.014,.05,.2);t.data.transform(Matrix.Rotation(math.radians(a),4,'X'));t.data.transform(Matrix.Translation((0,0,.27)));kh.append(t)
    return H.tru(o,*kh)
def _ruoi(gap):
    """Đầu ruồi gập: đế thấp kẹp trên ống khí, hai tai mỏng đầu tròn giữ chốt, núm chỉnh bên phải; tay gập thắt eo mang vành che tròn.
    Lắp kính thì tay gập về trước nằm trên ống khí."""
    de=_Y([(6.67,.22),(6.67,.38),(6.70,.41),(6.90,.41),(6.93,.38),(6.93,.22)],-.10,.10,.015)
    tai=[_Y([(6.73,.38),(6.73,.49),(6.76,.53),(6.84,.53),(6.87,.49),(6.87,.38)],*sorted((q*.098,q*.128)),.006) for q in(-1,1)]
    chot=H.tien([(-.145,.026),(.145,.026)],(6.80,0,.47),'y',8);nut=H.gop(H.tien([(-.02,.05),(.035,.05),(.045,.038)],(6.76,-.10,.31),'y',8,dau=-1),H.tien([(-.02,.024),(.03,.024)],(6.88,-.10,.34),'y',6,dau=-1))
    tay=H.dun([(-.095,.43),(.095,.43),(.095,.54),(.08,.62),(.078,.70),(.09,.77),(.112,.83),(-.112,.83),(-.09,.77),(-.078,.70),(-.08,.62),(-.095,.54)],6.765,6.835,'x',.012)
    tay=H.gop(tay,H.tien([(6.735,.108),(6.745,.115),(6.855,.115),(6.865,.108)],(0,0,.87),n=12))
    tay=H.tru(tay,H.tien([(6.6,.078),(7.0,.078)],(0,0,.87),n=12))
    tay=H.gop(tay,_Y([(6.785,.78),(6.815,.78),(6.808,.87),(6.792,.87)],-.012,.012))
    if gap: _bien(tay,_quay_y((6.80,.47),90))
    return H.gop(de,*tai,chot,nut,tay)
def _thuoc(gap):
    """Bệ thước ngắm sau trên đuôi thân trên, núm chỉnh bên phải; lá ngắm có lỗ, gập về trước khi lắp kính."""
    o=_Y([(2.05,.36),(2.05,.43),(2.14,.50),(2.50,.54),(2.60,.50),(2.60,.36)],-.14,.14,.014)
    o=H.gop(o,H.tien([(-.02,.075),(.06,.075),(.07,.045),(.09,.045)],(2.14,-.14,.44),'y',10,dau=-1),H.tien([(-.15,.03),(.15,.03)],(2.29,0,.57),'y',8),
          _Y([(2.20,.50),(2.20,.60),(2.38,.60),(2.38,.50)],-.11,-.07,.008),_Y([(2.20,.50),(2.20,.60),(2.38,.60),(2.38,.50)],.07,.11,.008))      # hai tai che lá ngắm
    la=H.tien([(.50,.062),(.70,.062),(.71,.05),(.735,.05),(.745,.042),(.87,.042),(.89,.032)],(2.30,0,0),'z',10)            # trụ ngắm có vành và núm xoay
    la=H.tru(la,H.tien([(-.1,.02),(.1,.02)],(2.30,0,.82),'y',8),H.tien([(2.2,.02),(2.4,.02)],(0,0,.82),n=8))
    o=H.gop(o,_Y([(2.42,.50),(2.42,.585),(2.58,.555),(2.58,.48)],-.10,.10,.012),H.tien([(-.02,.03),(.01,.03)],(2.46,-.14,.43),'y',8,dau=-1))      # khối trước và ốc kẹp
    if gap: _bien(la,_quay_y((2.29,.57),90))
    return H.gop(o,la)
def _co():
    return _Y([(2.97,-.64),(3.02,-.64),(3.03,-.76),(3.08,-.86),(3.12,-.92),(3.08,-.935),(3.02,-.88),(2.995,-.77)],-.03,.03,.008)
def _an_toan():
    """Lẫy chọn chế độ hai bên: đĩa tròn và cần chỉ xuống sau. Xoay quanh trục y tại (2,74, -0,42), mỗi nấc 45 độ."""
    o=H.gop(*[H.tien([(-.012,.07),(.028,.07),(.038,.055)],(2.74,q*.24,-.42),'y',10,dau=q) for q in(-1,1)])
    can=[_Y(H.cham([(2.725,-.395),(2.775,-.44),(2.62,-.578),(2.575,-.565),(2.57,-.53)],.012),*sorted((q*.27,q*.292)),.005) for q in(-1,1)]
    return H.gop(o,*can)
def _nut_bang():
    return H.tien([(-.30,.045),(-.285,.055),(.285,.055),(.30,.045)],(3.445,0,-.47),'y',8)  # nút nhả băng xuyên hai bên, vòng dấu
def _lay_khoa():
    return _Y([(3.50,-.40),(3.66,-.37),(3.66,-.44),(3.50,-.47)],.24,.27,.006)                                       # lẫy nhả khóa nòng bên trái
def than_sung(co):
    """co: chỗ gắn nào đang có món. Có kính thì thước ngắm sau và đầu ruồi gập."""
    gap='kinh' in co;ruoi=co.get('op','lien')=='lien'                                                           # ốp dài trùm chỗ đầu ruồi
    bo('than_tren');_dua(_than_tren(),'R_cat_nhom');khop.ray(2.62,X_OP,RAY_Z,'R_cat_nhom',chim=.03)
    bo('ray_duoi');_dua(_ray_duoi(),'R_den')
    bo('khoa_nong');_dua(_khoa_nong(),'R_den')
    bo('tay_keo');_dua(_tay_keo(),'R_den')
    bo('tam_che');[_dua(o,'R_den') for o in _tam_che()]
    bo('than_duoi');_dua(_than_duoi(),'R_cat')
    bo('tay_cam');_dua(_tay_cam(),'R_cat')
    bo('chot');_dua(_chot(),'R_den')
    bo('co');_dua(_co(),'R_den')
    bo('khoa_an_toan');_dua(_an_toan(),'R_den');bo('nut_bang');_dua(_nut_bang(),'R_den');bo('lay_khoa');_dua(_lay_khoa(),'R_den')
    bo('nong');_dua(_nong(),'R_thep');khop.co_nong(8.25,LOP)
    bo('khoi_khi');_dua(_khoi_khi(),'R_thep');_dua(_num_khi(),'R_den')
    if ruoi: bo('dau_ruoi_gap' if gap else 'dau_ruoi');_dua(_ruoi(gap),'R_den')
    bo('thuoc_ngam_gap' if gap else 'thuoc_ngam');_dua(_thuoc(gap),'R_den')

# ---------------- báng (dựng theo tọa độ súng, gốc ở Mount_Stock) ----------------
# Ba báng thay dựng lại từ đường viền mặt gần đo trên ảnh mẫu (prof: chiếu ngược ảnh lên mặt hông của món), dời cho mặt nối nằm ở x = 2,0.
# Ảnh vẽ báng ủng và báng rút dài khoảng 260 mm, báng hai thanh 210 mm: giữ đúng tỉ lệ ảnh.
S0=DIEM['Mount_Stock']
def _dem(x2,zt,zb,w):
    """Đệm cao su đen ở đuôi báng."""
    return _Y([(0,zt-.02),(.02,zt),(x2,zt),(x2,zb),(.02,zb),(0,zb+.04)],-w,w,.012)
def _bang_gap(gap=False):
    k=_Y([(1.72,.02),(1.78,.30),(1.86,.44),(X_SAU+.004,.44),(X_SAU+.004,-.5),(1.95,-.48),(1.74,-.32)],-.24,.24,.02)
    k=H.gop(k,*[H.tien([(z1,.062),(z0,.062)],(1.70,-.245,0),'z',8) for z0,z1 in((.24,.10),(.01,-.13),(-.22,-.36))])     # bản lề đứng bên phải
    k=H.tru(k,*[_Y(_hcn(1.76,1.96,z-.04,z+.04,.01),q*.22,q*.3) for q in(-1,1) for z in(.18,-.06,-.30)])
    can=H.loft([(.26,[(-.084,-.02),(.084,-.02),(.12,-.062),(.12,-.328),(.084,-.37),(-.084,-.37),(-.12,-.328),(-.12,-.062)]),(1.67,[(-.084,-.02),(.084,-.02),(.12,-.062),(.12,-.328),(.084,-.37),(-.084,-.37),(-.12,-.328),(-.12,-.062)])])
    can=H.tru(can,*[_Y(_hcn(a,b,z-.025,z+.025,.02),-.3,.3) for a,b in((.38,1.06),(1.14,1.54)) for z in(-.12,-.25)])        # khe dọc cánh báng
    de=_Y([(.02,.04),(.05,.07),(.23,.07),(.28,.02),(.28,-.54),(.23,-.60),(.06,-.60),(.02,-.55)],-.13,.13,.025)
    de=H.tru(de,H.tien([(-.3,.05),(.3,.05)],(.17,0,-.44),'y',8),_Y(_hcn(.08,.24,-.30,-.08,.02),-.3,.3))
    dem=_Y([(0,.0),(.03,.03),(.03,-.57),(0,-.54)],-.12,.12,.008)
    _dua(k,'R_den');_dua(H.gop(can,de),'R_den');_dua(dem,'R_den')
def _ranh(P,y,sau=.012,w=.016):
    """Rãnh mảnh theo đường gấp khúc (x,z) trên hai hông, sâu `sau` từ mặt |y|."""
    from shapely.geometry import LineString
    g=LineString(P).buffer(w/2,cap_style=2,join_style=2);Q=list(g.exterior.coords)[:-1]
    return [_Y(Q,*sorted((q*(y-sau),q*.6))) for q in(-1,1)]
def _khoi_noi(zt=.42,zb=-.45,w=.205):
    """Khối nối: khung bát giác phía trước có ổ khớp chữ thập lõm sâu, bản lề hai khớp đứng bên phải."""
    B=lambda d,c:H.cham([(-w+d,zt-d),(w-d,zt-d),(w-d,zb+d),(-w+d,zb+d)],c)
    k=H.loft([(1.78,B(.03,.07)),(1.81,B(0,.08)),(1.975,B(0,.08)),(X_SAU+.004,B(.02,.075))])
    k=H.gop(k,H.loft([(1.60,B(.055,.05)),(1.80,B(.055,.05))]),*[H.tien([(z1,.062),(z1+.01,.07),(z0-.01,.07),(z0,.062)],(1.72,-.185,0),'z',8) for z0,z1 in((.28,.02),(-.06,-.34))])
    o_=[(.055,.27),(.055,.16),(.115,.16),(.115,-.18),(.055,-.18),(.055,-.29)]
    return H.tru(k,H.dun(o_+[(-y,z) for y,z in o_[::-1]],1.86,2.1,'x'))
def _bang_ung():
    """Báng dáng ủng: đệm đen dày cong, nửa sau mảnh có khe dây đeo và gót khía, nửa trước là vỏ dày hơn có gờ tì má, khối nối bản lề."""
    T=[(-.395,.05),(.08,.155),(.60,.19),(.60,-.425),(.28,-.435),(.055,-.585),(-.12,-.96),(-.20,-1.13),(-.27,-1.18),(-.395,-1.20)]
    o=_Y(T,-.14,.14,.045);kh=[]
    for i in range(7):                                                                                             # gót khía răng cưa
        t=.06+i*.135;a=(.055-.255*t*1.0,-.585-.545*t);u=(-.424,-.906);n=(-.906,.424)
        kh.append(_Y([(a[0]-n[0]*.03-u[0]*.03,a[1]-n[1]*.03-u[1]*.03),(a[0]-n[0]*.03+u[0]*.04,a[1]-n[1]*.03+u[1]*.04),(a[0]+n[0]*.04+u[0]*.012,a[1]+n[1]*.04+u[1]*.012),(a[0]+n[0]*.012-u[0]*.018,a[1]+n[1]*.012-u[1]*.018)],-.3,.3))
    o=H.tru(o,*kh,_Y(H.cham(_hcn(-.33,-.03,-.03,.02),.02),-.3,.3))
    vo=_Y([(.44,.20),(.52,.235),(.78,.31),(1.66,.385),(1.66,-.415),(.62,-.45),(.52,-.40),(.40,-.10)],-.18,.18,.05)                  # vỏ dày nửa trước, đầu sau vát
    vo=H.tru(vo,*_ranh([(.42,-.13),(1.50,-.13),(1.53,.10),(1.62,.12)],.18,.016,.022),_Y([(.50,.12),(.56,.12),(.68,.25),(.68,.5),(.50,.5)],-.3,.3))      # đường trượt, khấc lẫy gờ má
    vo=H.gop(vo,_Y([(.53,.10),(.60,.10),(.63,.25),(.55,.24)],-.10,.10,.015))
    o=H.gop(o,vo,_khoi_noi())
    o=H.tru(o,*[H.tien([(-.02,.028),(.2,.028)],(x,q*.14,-.10),'y',8,dau=q) for x in(.14,.29) for q in(-1,1)])
    _dua(o,'R_cat_sang')
    _dua(_Y([(-.38,.10),(-.38,.17),(-.43,.215),(-.50,.21),(-.555,.15),(-.565,-.10),(-.545,-.45),(-.55,-.80),(-.585,-1.08),(-.575,-1.18),(-.52,-1.24),(-.38,-1.235)],-.17,.17,.04),'R_den')
    _dua(H.gop(*[H.tien([(-.02,.04),(.018,.04),(.028,.028)],(-.27,q*.14,-.50),'y',8,dau=q) for q in(-1,1)],*[H.tien([(-.02,.03),(.012,.03)],(1.45,q*.18,.20),'y',8,dau=q) for q in(-1,1)]),'R_den')
def _bang_rut():
    """Báng rút: thân cát có gờ má, khung tam giác dưới với ô thủng và thanh chỉnh, ống đệm đen hở đầu."""
    T=[(-.53,.07),(-.10,.17),(.09,.31),(1.22,.325),(1.28,.28),(1.30,.19),(1.40,.17),(1.40,-.21),(1.32,-.27),(.80,-.62),(.50,-.80),(-.25,-1.20),(-.53,-1.20)]
    o=_Y(T,-.17,.17,.045)
    o=H.tru(o,*[_Y([(-.36,-.225),(1.6,-.225),(1.6,-1.3),(-.36,-1.3)],*sorted((q*.105,q*.4))) for q in(-1,1)],                      # khung dưới mảnh hơn má
          _Y(H.cham([(-.24,-.28),(.62,-.28),(.63,-.45),(-.13,-1.0),(-.24,-1.0)],.04),-.3,.3),                                     # ô khung thủng
          _Y([(.07,-.945),(.10,-.98),(.47,-.76),(.44,-.725)],-.3,.3),_Y(H.cham(_hcn(-.33,-.29,-.86,-.45),.012),-.3,.3),            # khe trên thanh chéo và cột sau
          H.tien([(.9,.155),(1.7,.155)],(0,0,-.02),n=12),*_ranh([(.05,-.14),(.95,-.14),(1.12,.06),(1.27,.10)],.17,.014,.022))
    chom=H.tru(H.tien([(-.13,.085),(.13,.085)],(-.22,0,-.33),'y',10),H.tien([(-.3,.045),(.3,.045)],(-.22,0,-.33),'y',10))        # mắt gắn dây đeo
    lay=_Y([(-.02,-.42),(.0,-.375),(.28,-.335),(.56,-.255),(.74,-.255),(.74,-.36),(.40,-.41),(.05,-.475)],-.07,.07,.012)              # lẫy chỉnh trong ô
    co_=H.loft([(1.28,[(-.13,.18),(.13,.18),(.20,.11),(.20,-.20),(.14,-.27),(-.14,-.27),(-.20,-.20),(-.20,.11)]),(1.52,[(-.12,.16),(.12,.16),(.19,.09),(.19,-.18),(.13,-.25),(-.13,-.25),(-.19,-.18),(-.19,.09)])])      # cổ trước ôm ống
    co_=H.tru(co_,H.tien([(.9,.16),(1.7,.16)],(0,0,-.02),n=12))
    nep=[_Y([(.76,-.24),(1.36,-.20),(1.36,-.27),(1.02,-.45),(.80,-.60),(.68,-.56)],*sorted((q*.08,q*.145)),.015) for q in(-1,1)]      # má nổi hai bên lẫy
    vien=[_Y([(-.45,.05),(-.39,.06),(-.39,-1.16),(-.45,-1.16)],*sorted((q*.15,q*.188)),.01) for q in(-1,1)]                       # gờ đứng sau đệm
    _dua(H.gop(o,lay,co_,*nep,*vien,chom),'R_cat_sang')
    _dua(H.gop(*[H.tien([(-.05,.03),(.012,.03)],(x,q*y,z),'y',6,dau=q) for q in(-1,1) for x,y,z in((.70,.145,-.32),(1.30,.20,-.17),(-.33,.17,-.06))]),'R_den')
    ong_=H.tien([(.90,.165),(1.93,.165),(1.94,.18),(X_SAU+.004,.18)],(0,0,-.02),n=12)                                # ống đệm, vành dày ở đầu nối
    _dua(H.tru(ong_,H.tien([(1.2,.115),(X_SAU+.1,.115)],(0,0,-.02),n=12)),'R_den')                                   # lòng ống hở
    _dua(_Y([(-.52,.10),(-.52,.16),(-.58,.17),(-.65,.10),(-.675,-.08),(-.63,-.50),(-.60,-1.0),(-.605,-1.17),(-.57,-1.22),(-.52,-1.22)],-.18,.18,.04),'R_den')
def _bang_pdw():
    """Báng hai thanh: đế rỗng lòng hở phía trước, ô thủng tam giác hai hông; hai thanh thép dài; thân ống hai tầng có lỗ, má kẹp dưới và lẫy."""
    zt=-.035
    k=H.gop(H.tien([(.82,.145),(.86,.175),(1.36,.175)],(0,0,zt),n=12),H.tien([(1.32,.20),(1.36,.215),(X_SAU-.03,.215),(X_SAU+.004,.20)],(0,0,zt),n=12))
    ma=H.loft([(x,[(-.13,-.10),(.13,-.10),(.235,-.17),(.235,-.31),(.20,-.35),(-.20,-.35),(-.235,-.31),(-.235,-.17)]) for x in(1.24,1.86)])
    k=H.gop(k,ma,H.hop(1.38,1.48,-.05,.05,-.46,-.33,.015),H.hop(1.80,X_SAU+.004,-.13,.13,-.36,-.10,.015))
    k=H.tru(k,H.tien([(1.45,.125),(2.1,.125)],(0,0,zt),n=12),*[_Y(_hcn(.90,1.30,-.075,-.045),*sorted((q*.155,q*.4))) for q in(-1,1)])
    _dua(k,'R_cat_sang')
    de=_Y([(-.10,.12),(-.05,.19),(.03,.22),(.12,.22),(.18,.17),(.36,-.10),(.36,-.28),(.27,-.34),(.13,-.92),(.07,-1.0),(-.02,-1.0),(-.07,-.95),(-.12,-.40),(-.13,-.15)],-.24,.24,.035)
    de=H.tru(de,_Y([(.06,.14),(.5,.14),(.5,-1.2),(.10,-.90),(.0,-.90),(-.03,-.30)],-.185,.185),*[_Y(H.cham([(-.03,-.42),(.16,-.42),(.06,-.84),(.01,-.84)],.025),*sorted((q*.15,q*.4))) for q in(-1,1)])   # lòng hở và ô tam giác
    _dua(de,'R_cat_sang')
    for q in(-1,1): _dua(H.tien([(.30,.045),(X_SAU-.02,.045),(X_SAU-.005,.035)],(0,q*.20,-.24),n=8),'R_thep')
# ---------------- ốp lót tay (gốc ở Mount_Handguard, mọc ra +X) ----------------
# Ba ốp thay là vỏ bát giác mỏng 3,5 mm, rỗng suốt, hai đầu hở thấy lòng; rãnh khoét thủng. Độ dài đo trên ảnh (mặt gần):
# ốp rãnh dài 290 mm, ốp bốn ray 265 mm, ốp ngắn 194 mm. Ốp dài trùm chỗ đầu ruồi nên lắp ốp dài thì thân không còn đầu ruồi.
O0=(X_OP,0,0)
X_OP2=dict(lien=6.60,mlok=8.05,ray=7.80,ngan=7.09)
def _long(x1,x2,r=.125): return H.tien([(x1,r),(x2+.1,r)],n=12)
def _op_lien():
    x2=X_OP2['lien'];o=H.loft([(X_OP-.004,_sc(.38,-.13)),(x2-.06,_sc(.38,-.13)),(x2,_sc(.36,-.11,.18,.248,.265,.23))])
    o=H.tru(o,_long(X_OP-.1,x2),*[_Y(_khe(x-.135,x+.135,.21,.285),q*.225,q*.4) for x in(5.42,5.78,6.14) for q in(-1,1)],H.tien([(x2-.1,.072),(x2+.1,.072)],(0,0,.27),n=10))     # ba rãnh M-LOK hai bên, lỗ ống khí
    o=H.tru(o,*[H.tien([(-.03,.026),(.4,.026)],(6.47,q*.26,.24),'y',8,dau=q) for q in(-1,1)])                                # lỗ chốt trước
    ray=H.hop(5.30,6.54,-.30,.30,-.105,.145,.012);S=[]                                                                      # ray hông ngay dưới hàng rãnh
    for i in range(9): S.append(H.hop(5.305+i*.112,5.305+i*.112+.07,-.335,.335,-.10,.14))
    ray=H.gop(ray,*S,H.hop(6.33,6.54,-.335,.335,-.10,.14,.012));ray=H.tru(ray,*[H.tien([(.02,.038),(.2,.038)],(6.44,q*.29,.02),'y',8,dau=q) for q in(-1,1)])      # đầu ray có hốc vít
    _dua(o,'R_cat_nhom');khop.ray(X_OP-.004,x2-.04,RAY_Z,'R_cat_nhom',chim=.03);_dua(H.gop(ray,_ray_day(X_OP-.004,6.58,-.12)),'R_den')
def _khe(x1,x2,z1,z2,c=.32):
    """Rãnh đầu tròn (x,z), mỗi góc vát một mặt."""
    return H.cham(_hcn(x1,x2,z1,z2),(z2-z1)*c)
OP_W=.225                                                     # nửa bề ngang vỏ ốp
def _vo(zb=-.17,zg=.14,w=OP_W,wt=.14,zt=.38):
    """Bát giác như ảnh: mặt vát trên cao (mang hàng rãnh trên), hông đứng thấp (hàng rãnh dưới), mặt vát dưới."""
    return [(-wt,zt),(wt,zt),(w,zg),(w,zb+.13),(wt,zb),(-wt,zb),(-w,zb+.13),(-w,zg)]
def _ong_op(x2,zb=-.17,t=.03):
    """Vỏ ốp: thành mỏng t, đoạn kẹp sau (130 mm đầu) và vành trước (60 mm cuối) dày hơn; hở cả hai đầu."""
    S=_vo(zb);o=H.loft([(X_OP-.004,S),(x2-.025,S),(x2,H._thu(S,.018))])
    I=lambda d:H._thu(S,d);a=X_OP+.33
    lo=H.loft([(X_OP-.1,I(.045)),(a,I(.045)),(a+.002,I(t)),(x2-.06,I(t)),(x2-.058,I(.04)),(x2+.1,I(.04))])
    return H.tru(o,lo)
def _xuyen(L,y=.5):
    """Rãnh khoét thủng cả hai thành hông."""
    return [_Y(_khe(*k),-y,y) for k in L]
def _hong_lom(x1,x2,z1,z2,sau=.012,w=OP_W):
    """Ô lõm khắc tên trên hai hông (mặt hông phẳng)."""
    return [_Y(H.cham(_hcn(x1,x2,z1,z2),.02),q*(w-sau),q*.5) for q in(-1,1)]
def _op_mlok():
    x2=X_OP2['mlok'];o=_ong_op(x2)
    tren=[(5.73,6.08),(6.18,6.53),(7.13,7.48),(7.60,7.94)];duoi=[(5.92,6.25),(6.37,6.70),(6.82,7.15),(7.27,7.60),(7.67,7.97)]
    o=H.tru(o,*_xuyen([(a,b,.20,.305) for a,b in tren]+[(6.63,7.03,.175,.33,.3)]+[(a,b,-.028,.068) for a,b in duoi]),*_xuyen([(a+.02,b-.02,-.128,-.082) for a,b in duoi]),
          *[H.tien([(-.06,.045),(.2,.045)],(5.70,q*OP_W,.03),'y',8,dau=q) for q in(-1,1)],*_hong_lom(5.21,5.48,-.04,.10))
    de=H.hop(X_OP-.004,X_OP+.42,-.15,.15,-.21,-.155,.015)                                                              # đế kẹp dưới đoạn sau
    de=H.gop(de,*[H.tien([(-.01,.024),(.012,.024)],(5.27,q*.15,-.183),'y',8,dau=q) for q in(-1,1)])
    _dua(H.gop(o,de),'R_cat_sang');khop.ray(X_OP-.004,x2-.03,RAY_Z,'R_cat_sang',chim=.03)
def _day_rang(x1,x2,zb):
    """Ray dưới đáy vỏ ốp, răng cắt hết bề ngang."""
    R=khop.RAY_R;s_=[(-R*.74,zb+.03),(-R*.74,zb-.012),(-R,zb-.03),(-R,zb-.056),(R,zb-.056),(R,zb-.03),(R*.74,zb-.012),(R*.74,zb+.03)]
    o=H.loft([(x1,s_),(x2,s_)]);n=int((x2-x1-.04)/.1)
    return H.tru(o,*[H.hop(x1+.05+i*.1,x1+.098+i*.1,-.3,.3,zb-.2,zb-.036) for i in range(n)])
def _ray_ben(x1,x2,zc,dac,buoc=.1,rang=.056):
    """Ray hai hông: thanh nền, răng đứng dày; các đoạn trong dac=[(xa,xb)] là khối đặc có hốc vít. Đoạn bỏ răng do nắp che: để trống."""
    L=[]
    for q in(-1,1):
        L.append(H.hop(x1,x2,*sorted((q*(OP_W-.02),q*(OP_W+.03))),zc-.092,zc+.092,.006))
        L+=[H.hop(a,b,*sorted((q*(OP_W-.02),q*(OP_W+.062))),zc-.095,zc+.095,.01) for a,b in dac]
    return L
def _rang_ben(X,zc,y=.062,rang=.056,h=.095): return [H.hop(x,x+rang,*sorted((q*(OP_W-.0),q*(OP_W+y))),zc-h,zc+h) for x in X for q in(-1,1)]
def _op_ray():
    x2=X_OP2['ray'];zc=.025;o=_ong_op(x2)
    o=H.tru(o,*_xuyen([(a,b,.20,.31) for a,b in((5.51,5.76),(5.90,6.15),(6.29,6.54),(6.68,6.93),(7.07,7.32),(7.44,7.69))]))
    o=H.gop(o,*_ray_ben(5.17,x2-.01,zc,[(5.17,5.59),(7.62,x2-.01)]),*_rang_ben((5.63,5.72,7.34,7.43,7.525),zc),_day_rang(X_OP+.03,x2-.03,-.17))
    o=H.tru(o,*[H.tien([(.02,.042),(.2,.042)],(x,q*OP_W,zc),'y',8,dau=q) for x in(5.30,7.71) for q in(-1,1)])
    nap=[]                                                                                                              # nắp gân màu cát che giữa hai ray hông: một lược ép đứng
    for q in(-1,1):
        yi,yp,yr=q*(OP_W+.022),q*(OP_W+.044),q*(OP_W+.075);P=[(5.80,yi),(7.31,yi),(7.31,yp)]
        for i in range(14,-1,-1): x=5.81+i*.1;P+=[(x+.068,yp),(x+.060,yr),(x+.008,yr),(x,yp)]
        nap.append(H.dun(P+[(5.80,yp)],zc-.10,zc+.10,'z'))
    _dua(o,'R_den');khop.ray(X_OP-.004,x2-.03,RAY_Z,'R_den',chim=.03);_dua(nap[0],'R_cat_sang');_dua(nap[1],'R_cat_sang')
def _op_ngan():
    x2=X_OP2['ngan'];zc=.025;o=_ong_op(x2)
    o=H.tru(o,*_xuyen([(a,b,.205,.31) for a,b in((5.72,5.93),(5.99,6.20),(6.26,6.47),(6.53,6.74),(6.80,7.01))]),*_hong_lom(5.21,5.56,-.045,.105))
    de=H.hop(X_OP-.004,X_OP+.36,-.15,.15,-.205,-.155,.015)
    o=H.gop(o,de,*_ray_ben(5.66,x2-.01,zc,[(5.66,5.86),(6.90,x2-.01)]),*_rang_ben([5.905+i*.11 for i in range(9)],zc,.062,.07),_day_rang(5.86,x2-.04,-.17))
    o=H.tru(o,*[H.tien([(.02,.045),(.2,.045)],(x,q*OP_W,zc),'y',8,dau=q) for x in(5.76,6.99) for q in(-1,1)])
    vit=H.gop(*[H.tien([(0,.034),(.05,.034)],(x,q*OP_W,zc),'y',6,dau=q) for x in(5.76,6.99) for q in(-1,1)])
    _dua(o,'R_cat_sang');khop.ray(5.52,x2-.03,RAY_Z,'R_cat_sang',chim=.03);_dua(vit,'R_den')
    _dua(H.gop(*[H.hop(X_OP-.004,5.56,*sorted((q*.075,q*.106)),.36,.45) for q in(-1,1)]),'R_cat_sang')                    # hai má lưỡi ray nối ra sau
# ---------------- băng đạn (tọa độ súng lúc nằm trong giếng) ----------------
# Cách dựng theo mẫu băng của khẩu M4A1 (đã được duyệt), viền đo lại theo ảnh mẫu của khẩu này.
def _dan_tren(x,z,m='C'):
    """Viên đạn trên cùng nằm giữa hai môi kẹp."""
    _dua(H.tien([(0,.044),(.008,.048),(.30,.047),(.345,.032),(.40,.031),(.445,.026),(.49,.010)],(x,0,z),n=8),m)
def _mieng(o,x1,x2,zt,w):
    """Miệng băng: khoét lòng, hai môi kẹp phía sau cao hơn, thành trước thấp."""
    o=H.tru(o,H.hop(x1+.03,x2-.028,-(w-.03),w-.03,zt-.09,zt+.2))
    return H.gop(o,*[H.dun([(q*w,zt-.03),(q*w,zt+.008),(q*(w-.033),zt+.030),(q*(w-.053),zt+.030),(q*(w-.027),zt-.03)],x1+.006,x1+.30,'x') for q in(-1,1)])
def _doc(P,Q,t,w):
    """Dải dọc nằm giữa mép sau P và mép trước Q ở tỉ lệ t, rộng w."""
    L=[(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for a,b in zip(P,Q)];return [(x-w/2,z) for x,z in L]+[(x+w/2,z) for x,z in L[::-1]]
ZM=-.19                                                       # mặt trên thân băng khi lắp; môi kẹp nhô thêm 30 mm tới đáy ổ khớp
NHUA=([(3.54,ZM),(3.54,-.80),(3.55,-1.02),(3.585,-1.36),(3.63,-1.68),(3.68,-2.02)],[(4.12,ZM),(4.12,-.74),(4.13,-.96),(4.17,-1.27),(4.225,-1.59),(4.285,-1.91)])
def _dan_30():
    """Băng nhựa cát: nửa dưới dày hơn, ba tầng ô lõm, ô ôm mép trước, cửa sổ thấy đạn, đế dày."""
    P,Q=NHUA;w=.15;o=_Y(P+Q[::-1],-w,w,.012)
    def U(s,t):
        k=min(int(s),4);f=s-k;a=[(1-f)*P[k][i]+f*P[k+1][i] for i in(0,1)];b=[(1-f)*Q[k][i]+f*Q[k+1][i] for i in(0,1)];return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
    o=H.gop(o,_Y([U(s,-.02) for s in(1.02,2,3,4,5)]+[U(s,1.02) for s in(5,4,3,2,1.25)],-(w+.016),w+.016,.012))
    O=lambda s1,s2,t1,t2:H.cham([U(s1,t1),U(s1,t2),U(s2,t2),U(s2,t1)],.02)
    D=[];tang=((1.30,2.12),(2.32,3.12),(3.32,4.05))
    for q in(-1,1):
        for a,b in tang: D+=[_Y(O(a,b,.36,.74),q*(w+.003),q*.4),_Y([U(a,.84),U(a,1.2),U(b,1.2),U(b,.84)],q*(w+.003),q*.4)]
        D.append(_Y([U(1.30,.19),U(1.30,.29),U(2,.29),U(3,.29),U(4.05,.29),U(4.05,.19),U(3,.19),U(2,.19)],q*(w-.017),q*.4))     # cửa sổ thấy đạn
        D+=[_Y([U(a,-.2),U(a,.08),U(b,.08),U(b,-.2)],q*(w+.003),q*.4) for a,b in tang]+[_Y([U(4.3,.84),U(4.3,1.2),U(4.8,1.2),U(4.8,.84)],q*(w+.003),q*.4)]
    D+=[_Y([U(a,.985),U(a,1.2),U(b,1.2),U(b,.985)],-.4,.4) for a,b in tang[1:]]
    o=H.tru(o,*D);a,b=P[-1],Q[-1];o=H.gop(o,_Y([(a[0]-.03,a[1]+.02),(b[0]+.03,b[1]+.02),(b[0]+.055,b[1]-.035),(b[0]+.03,b[1]-.085),(a[0],a[1]-.085),(a[0]-.03,a[1]-.05)],-(w+.03),w+.03,.018))
    _dua(_mieng(o,P[0][0],Q[0][0],ZM,w),'R_cat_sang');_dan_tren(P[0][0]+.04,ZM-.02)
    _dua(H.gop(*[_Y([U(1.28,.17),U(2,.17),U(3,.17),U(4.07,.17),U(4.07,.31),U(3,.31),U(2,.31),U(1.28,.31)],*sorted((q*(w-.035),q*(w-.012)))) for q in(-1,1)]),'R_den')      # tấm tối trong cửa sổ
THEP=([(3.54,ZM),(3.54,-.80),(3.55,-1.02),(3.59,-1.40),(3.65,-1.74),(3.725,-2.08)],[(4.12,ZM),(4.12,-.72),(4.13,-.92),(4.175,-1.29),(4.24,-1.62),(4.325,-1.96)])
def _dan_thep():
    """Băng thép xám: cong đều, ba gân dập dài mỗi bên, đế viền."""
    P,Q=THEP;w=.148;o=_Y(P+Q[::-1],-w,w,.012)
    o=H.tru(o,*[_Y(_doc([(P[0][0],-.30)]+P[1:-1]+[(P[-1][0]+.04,P[-1][1]-.1)],[(Q[0][0],-.30)]+Q[1:-1]+[(Q[-1][0]+.04,Q[-1][1]-.1)],t,ww),q*(w-.015),q*.4) for q in(-1,1) for t,ww in((.11,.045),(.36,.07),(.67,.07))])
    a,b=P[-1],Q[-1];o=H.gop(o,_Y([(a[0]-.02,a[1]+.014),(b[0]+.012,b[1]+.014),(b[0]+.018,b[1]-.02),(a[0]-.002,a[1]-.022)],-(w+.005),w+.005,.008))
    _dua(_mieng(o,P[0][0],Q[0][0],ZM,w),'R_xam');_dan_tren(P[0][0]+.04,ZM-.02)
def _quay(o,do):
    o.data.transform(Matrix.Rotation(math.radians(do),4,'X'));return o
def _dan_trong():
    """Trống đạn đen trục dọc nòng: thân 16 mặt, bốn vấu dày chạy dọc, nắp trước có bậc, cổ băng có rãnh."""
    xc,zc,k,kx=3.92,-1.44,.95,1.12;n=16;w=.148
    co_=H.gop(_Y([(3.54,ZM),(4.12,ZM),(4.12,-.95),(3.54,-.95)],-w,w,.012),_Y([(3.47,-.91),(4.16,-.91),(4.16,-1.06),(3.47,-1.06)],-.24,.24,.03))
    co_=H.tru(co_,*[_Y([(3.92,0),(3.97,0),(3.97,-.80),(3.92,-.80)],q*(w-.014),q*.4) for q in(-1,1)])
    g=lambda L:H.tien([(xc+(x-2.93)*kx,r*k) for x,r in L],(0,0,zc),n=n)
    o=g([(2.60,.40),(2.63,.485),(2.66,.50),(3.17,.50),(3.21,.475),(3.29,.37),(3.30,.345),(3.315,.345),(3.32,.13),(3.312,.115),(3.312,.105),(3.335,.095),(3.335,.0201)])
    nem=[]
    for a in(52,-52,128,-128):
        t=H.dun(H.cham([(-.15*k,.40*k),(.15*k,.40*k),(.125*k,.565*k),(-.125*k,.565*k)],.012,(2,3)),xc-.335*kx,xc+.27*kx,'x',.014);_quay(t,a);t.data.transform(Matrix.Translation((0,0,zc)));nem.append(t)
    o=H.gop(o,*nem,co_)
    kh=[]
    for a in(52,-52): t=H.hop(xc+.17*kx,xc+.23*kx,-.05*k,.05*k,.545*k,.7*k);_quay(t,a);t.data.transform(Matrix.Translation((0,0,zc)));kh.append(t)
    _dua(_mieng(H.tru(o,*kh),3.54,4.12,ZM,w),'R_den');_dan_tren(3.58,ZM-.02)
def _dau_loe():
    """Chụp lửa lồng chim của khẩu: hai vành sau, sáu khe dọc kín đầu, vành trước; trùm cổ nòng chuẩn, mọc ra +X 64 mm."""
    r=khop.CO_NONG[LOP][0]
    o=H.tien([(-.15,.112),(-.14,.12),(-.05,.12),(-.04,.106),(-.02,.106),(-.01,.124),(.10,.124),(.11,.108),(.14,.108),(.15,.122),(.62,.122),(.64,.108)],n=12)
    o=H.tru(o,H.tien([(-.3,r-khop.LAN),(.002,r-khop.LAN),(.0021,.082),(.8,.082)],n=12));kh=[]
    for a in range(0,360,60): b=H.hop(.22,.55,-.024,.024,.06,.2);b.data.transform(Matrix.Rotation(math.radians(a),4,'X'));kh.append(b)
    _dua(H.tru(o,*kh),'R_thep')
M0=DIEM['Mount_Mag']
PK=dict(bang=dict(gap=_quanh(S0,_bang_gap),ung=_quanh(S0,_bang_ung,(1.01,1,.92)),rut=_quanh(S0,_bang_rut,(.94,.96,.94)),pdw=_quanh(S0,_bang_pdw,(.92,.92,.90))),
        op=dict(lien=_quanh(O0,_op_lien),mlok=_quanh(O0,_op_mlok),ray=_quanh(O0,_op_ray),ngan=_quanh(O0,_op_ngan)),
        dan={'30':_quanh(M0,_dan_30),'thep':_quanh(M0,_dan_thep),'trong':_quanh(M0,_dan_trong)},dau=dict(loe=_dau_loe))
# ---------------- bản nét: lấy đúng lưới bản nhẹ, bo mép rồi thêm rãnh mảnh. Chỉ để in, không vào game. Bộ hàm chép từ khau/m4a1.py ----------------
import numpy as np
def _truong(o,bo_=.006,bang=.03):
    """Trường khoảng cách có dấu của một lưới kín, làm mềm để mọi mép bo khoảng `bo_`: một S của khoi_net, nên khoét và ghép tiếp được."""
    o.data.calc_loop_triangles();V=np.array([tuple(v.co) for v in o.data.vertices],np.float32);T=[tuple(t.vertices) for t in o.data.loop_triangles];nho={}
    def f(x,y,z):
        k=(x.size,y.size,z.size,float(x.flat[0]),float(z.flat[0]))
        if k in nho: return nho[k]
        X,Y,Z=[np.asarray(a,np.float32).ravel() for a in(x,y,z)];h=float(X[1]-X[0]);d2=np.full((len(X),len(Y),len(Z)),bang*bang,np.float32);lat=np.zeros((len(X),len(Y),len(Z)+1),np.int16)
        for t in T:
            a,b,c=V[list(t)].astype(np.float64);lo=np.minimum(np.minimum(a,b),c);hi=np.maximum(np.maximum(a,b),c);i=[slice(*np.searchsorted(A,(lo[j]-bang,hi[j]+bang))) for j,A in enumerate((X,Y,Z))]
            n=np.cross(b-a,c-a);l=np.linalg.norm(n)
            if l<1e-12: continue
            # dấu: đếm số lần tia dọc z cắt mặt (lệch lưới một chút để không trúng cạnh)
            u=X[i[0]][:,None]+1.7e-5;v=Y[i[1]][None,:]+2.3e-5
            if abs(n[2])>1e-12:
                w=[((q[0]-p[0])*(v-p[1])-(q[1]-p[1])*(u-p[0])) for p,q in((a,b),(b,c),(c,a))];tr=((w[0]>0)&(w[1]>0)&(w[2]>0))|((w[0]<0)&(w[1]<0)&(w[2]<0))
                if tr.any():
                    zc=a[2]-(n[0]*(u-a[0])+n[1]*(v-a[1]))/n[2];p,q=np.where(tr);np.add.at(lat,(p+i[0].start,q+i[1].start,np.searchsorted(Z,zc[p,q])),1)
            px,py,pz=X[i[0]][:,None,None],Y[i[1]][None,:,None],Z[i[2]][None,None,:]
            if not(px.size and py.size and pz.size): continue
            n=n/l;kc=(px-a[0])*n[0]+(py-a[1])*n[1]+(pz-a[2])*n[2];trong=np.ones(kc.shape,bool);D=np.full(kc.shape,1e9,np.float32)
            for p,q in((a,b),(b,c),(c,a)):
                e=q-p;m=np.cross(n,e);trong&=((px-p[0])*m[0]+(py-p[1])*m[1]+(pz-p[2])*m[2])>=0
                s_=np.clip(((px-p[0])*e[0]+(py-p[1])*e[1]+(pz-p[2])*e[2])/(e@e),0,1);D=np.minimum(D,(px-p[0]-s_*e[0])**2+(py-p[1]-s_*e[1])**2+(pz-p[2]-s_*e[2])**2)
            D=np.where(trong,kc*kc,D);S_=d2[i[0],i[1],i[2]];np.minimum(S_,D,out=S_)
        d=np.sqrt(d2);d[(np.cumsum(lat[:,:,:-1],2)&1)==1]*=-1
        from scipy.ndimage import gaussian_filter
        nho.clear();nho[k]=gaussian_filter(d,bo_/h*.8);return nho[k]
    return X.S(f,V.min(0),V.max(0))
def _net(ten,cat=(),them_=(),o=.0045,tg=26000,P=None):
    """Bản nét của bộ phận `ten`: mỗi khối bản nhẹ một khối nét; khối đầu mang các rãnh cat. P: món đo theo tọa độ súng, dời cat và them_ về gốc."""
    def g():
        dich=(lambda s:s.doi(*[-v for v in P])) if P else (lambda s:s)
        for i,k in enumerate(kit_.PARTS[ten]):
            s=_truong(k);n=len(k.data.polygons)
            if i==0 and cat:
                R=[dich(c) for c in cat]        # rãnh, đường ghép, vân nhám: một lớp tối mỏng nằm đúng trên mặt (cắt thật ở cỡ này thì hai mép rãnh chỉ in ra vệt mòn sáng)
                X.M(ten+'_ranh','R_ranh',X.S(lambda x,y,z,b=s:np.maximum(np.abs(b.f(x,y,z)+.001)-.0035,np.minimum.reduce([np.broadcast_to(c.f(x,y,z),(x.size,y.size,z.size)) for c in R])).astype(np.float32),s.lo,s.hi),o if max(s.hi-s.lo)>.6 else .003,40000)
            X.M(f'{ten}_{i}',k['chat'],s,o if max(s.hi-s.lo)>.6 else .003,tg if n>250 else 7000)
        for m,t in them_: X.M(ten+'_them',m,dich(t),.002,500)
    return g
def _khac(x,r,w=.011,sau=.012): return X.tien([(x-w/2,r+.05),(x+w/2,r+.05)],trong=[(x-w,r-sau),(x+w,r-sau)],bo=0)        # rãnh vòng quanh trục nòng
def _vach(P,y1,y2,w=.011):
    """Rãnh mảnh vẽ theo đường (x,z) trên mặt hông, từ y1 tới y2."""
    from shapely.geometry import LineString
    return X.dun(LineString(P).buffer(max(w,.0105)/2,quad_segs=4),y1,y2,'y',.001)
def _vien(x,z,r,y,w=.011,q=-1):
    """Rãnh tròn quanh một chốt hay ốc trên hông."""
    return X.dun(X.tron(x,z,r+max(w,.0105)/2).difference(X.tron(x,z,r-max(w,.0105)/2)),q*y,q*(y+.1),'y',.001)
def _nham(vung,y,buoc=.034):
    """Vân nhám: hạt tối nhỏ xếp chéo trong một vùng (x,z), ở hai hông chỗ |y| lớn hơn y, có đường viền."""
    E=X._canh(X.pg(vung));k=2*math.pi/buoc;b=np.array(vung)
    def f(x,yy,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];hat=(.5-np.sin((x+z)*k*.7)*np.sin((x-z)*k*.7))*.012
        return np.maximum(np.minimum(np.maximum(d+.012,hat),np.abs(d)-.005),y-np.abs(yy)).astype(np.float32)
    return X.S(f,(b[:,0].min(),-.3,b[:,1].min()),(b[:,0].max(),.3,b[:,1].max()))
_ven=lambda P:list(P)+[P[0]]
def _cb(P,kx,kz): return [(2+(x-2)*kx,-.06+(z+.06)*kz) for x,z in P]         # điểm trên báng sau khi chỉnh cỡ (PK)
def _hai(P,y,w=.011): return [_vach(P,-.6,-y,w),_vach(P,y,.6,w)]
def _dn(s_,t):
    P,Q=NHUA;k=min(int(s_),4);f=s_-k;a=[(1-f)*P[k][i]+f*P[k+1][i] for i in(0,1)];b=[(1-f)*Q[k][i]+f*Q[k+1][i] for i in(0,1)];return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
NET=dict(
 than_tren=_net('than_tren',_hai([(2.10,.17),(3.30,.17)],.255,.010)+_hai([(5.07,-.18),(5.07,.36)],.20,.010)+_hai([(2.42,-.15),(4.38,-.15)],.27,.010)+_hai([(2.12,-.16),(2.12,.30)],.24,.010),o=.006),
 than_duoi=_net('than_duoi',_hai([(2.30,-.52),(2.44,-.62),(2.80,-.64),(3.18,-.64)],.23,.010)+_hai([(3.40,-.88),(4.14,-.755)],.23,.010)+_hai([(3.98,-.20),(3.98,-.42),(4.10,-.50)],.23,.010)
   +_hai([(2.86,-.33),(2.90,-.30)],.23,.014)+_hai([(2.62,-.36),(2.58,-.33)],.23,.014)+[_vien(4.10,-.27,.055,.235,q=q) for q in(-1,1)],o=.006),
 tay_cam=_net('tay_cam',[_nham([(2.32,-1.04),(2.53,-1.09),(2.41,-1.35),(2.26,-1.56),(2.19,-1.70),(1.97,-1.67),(1.95,-1.62),(2.07,-1.40)],.155,.030)]+_hai([(2.33,-.73),(2.76,-.73)],.13,.010)),
 nong=_net('nong',[_khac(x,r) for x,r in((6.76,.126),(6.94,.126),(7.58,.096),(8.06,.080))]),
 khoi_khi=_net('khoi_khi'),tay_keo=_net('tay_keo',[_vach([(x,.2),(x,.4)],-.6,-.2,.009) for x in(4.93,4.96,4.99)],o=.003),
 tam_che=_net('tam_che',[_vien(x,z,.03,.33,.010) for x,z in((4.45,.02),(4.70,.03))]+[_vien(3.14,-.01,.034,.345,.010)],o=.003),
 khoa_nong=_net('khoa_nong',[_khac(x,.114) for x in(3.52,3.98,4.05,4.12,4.19)]),
 khoa_an_toan=_net('khoa_an_toan'),nut_bang=_net('nut_bang',o=.004),lay_khoa=_net('lay_khoa',o=.003),co=_net('co',o=.003),chot=_net('chot',[_vach([(x-.02,z-.02),(x+.02,z+.02)],-.6,.6,.009) for x,z in((2.16,-.05),(2.29,-.05),(4.10,-.27))],o=.005),
 dau_ruoi=_net('dau_ruoi',o=.0035),dau_ruoi_gap=_net('dau_ruoi_gap',o=.0035),
 thuoc_ngam=_net('thuoc_ngam',[_vach([(2.14+.066*math.cos(a),.44+.066*math.sin(a)),(2.14+.09*math.cos(a),.44+.09*math.sin(a))],-.3,-.14,.009) for a in np.arange(0,6.28,.52)],o=.004),
 thuoc_ngam_gap=_net('thuoc_ngam_gap',o=.004),
 ray_duoi=_net('ray_duoi',o=.004),
 bang_gap=_net('pk_bang_gap',o=.005,P=S0),
 bang_ung=_net('pk_bang_ung',_hai(_cb([(-.33,.03),(-.33,-1.15)],1.01,.92),.13,.010)+_hai(_cb([(.02,.12),(.05,-.05),(.12,-.36),(-.20,-1.05)],1.01,.92),.13,.012)+_hai(_cb([(.70,-.36),(1.55,-.33)],1.01,.92),.17,.010)+_hai(_cb([(1.0,.29),(1.0,.36)],1.01,.92),.12,.009),o=.006,P=S0),
 bang_rut=_net('pk_bang_rut',_hai(_cb([(-.36,.12),(-.36,-.20)],.94,.94),.16,.010)+_hai(_cb([(.15,-.19),(.70,-.19)],.94,.94),.16,.026)+[_khac(x,.157) for x in(1.64,1.79)],o=.006,P=S0),
 bang_pdw=_net('pk_bang_pdw',[_khac(1.63,.197)]+_hai(_cb([(1.28,-.20),(1.82,-.20)],.92,.90),.22,.009),o=.006,P=S0),
 op_lien=_net('pk_op_lien',_hai([(5.20,.19),(6.52,.19)],.26,.009),o=.005,P=O0),
 op_mlok=_net('pk_op_mlok',_hai(_ven(_hcn(5.235,5.455,-.02,.08)),.20,.008)+_hai([(5.17,-.03),(5.58,-.03)],.21,.008),o=.006,P=O0),
 op_ray=_net('pk_op_ray',[_vien(x,.025,.050,.27,.010,q) for x in(5.30,7.71) for q in(-1,1)],o=.006,P=O0),
 op_ngan=_net('pk_op_ngan',[_vien(x,.025,.056,.27,.010,q) for x in(5.76,6.99) for q in(-1,1)]+_hai(_ven(_hcn(5.235,5.535,-.025,.085)),.20,.008),o=.006,P=O0),
 dan_30=_net('pk_dan_30',[_nham([_dn(4.30,.12),_dn(4.30,.74),_dn(4.76,.74),_dn(4.76,.12)],.155,.032)]+[_vach([_dn(.15+i*.09,.12),_dn(.15+i*.09,.70)],-.4,-.14,.008) for i in range(4)]+_hai([_dn(.05,.80),_dn(1.0,.80)],.14,.009),o=.005,P=DIEM['Mount_Mag']),
 dan_thep=_net('pk_dan_thep',P=DIEM['Mount_Mag']),
 dan_trong=_net('pk_dan_trong',[_vach([(x,-.9),(x,-2.2)],-1,1,.008) for x in(3.72,4.02)]+[_vach([(3.60,-.45),(3.76,-.45)],-.4,-.14,.010),_vach([(3.60,-.60),(3.72,-.60)],-.4,-.14,.010)]+[X.tien([(4.2,r+.004),(4.6,r+.004)],(0,0,-1.44),trong=[(4.1,r-.004),(4.7,r-.004)],bo=0) for r in(.07,.24,.30)],o=.006,P=DIEM['Mount_Mag']),
 dau_loe=_net('pk_dau_loe',[_khac(x,.124) for x in(.03,.06)]))
CAU_HINH={'mac_dinh':[],
 'ung':['bang_ung','op_mlok','dan_thep','kinh_lang_kinh'],
 'rut':['bang_rut','op_ray','dan_trong','kinh_holo','dau_giam_thanh'],
 'pdw':['bang_pdw','op_ngan','kinh_phan_xa','dau_ham_giat']}
# kiểu chụp "so" và lớp "So với ảnh mẫu": mỗi món bày rời đúng chỗ trong ảnh mẫu (điểm trên súng, điểm ảnh). Ba món đi theo thân để cuối, neo ở điểm nhìn.
BAY={'bang_ung':((1.925,0,0),(326.5,172)),'bang_rut':((1.80,0,-.02),(255,296.5)),'bang_pdw':((1.80,0,-.09),(189.5,425)),
     'op_mlok':((X_OP,0,0),(916.5,174)),'op_ray':((X_OP,0,0),(874,242)),'op_ngan':((X_OP,0,0),(832,312)),
     'dan_30':((3.83,0,-.19),(270.5,495)),'dan_thep':((3.83,0,-.19),(387.5,526)),'dan_trong':((3.83,0,-.19),(512.5,554.5)),
     'dau_loe':((4.45,0,0),(670.14,377.68)),'bang_gap':((4.45,0,0),(670.14,377.68)),'op_lien':((4.45,0,0),(670.14,377.68))}   # điểm nhìn của máy ảnh: món đi theo thân không bị dời
THAO=dict(than_tren=(0,0,1.1),ray_duoi=(0,0,.5),khoa_nong=(-.2,0,2.0),tay_keo=(.4,-.6,1.4),tam_che=(0,-.6,.6),than_duoi=(0,0,-.2),chot=(0,-.9,0),tay_cam=(-.4,0,-1.2),co=(0,-.9,-.7),khoa_an_toan=(0,-.9,-.4),nut_bang=(0,-.9,-.4),lay_khoa=(0,.9,-.4),
          nong=(1.9,0,0),khoi_khi=(1.9,0,.6),dau_ruoi=(1.9,0,1.3),dau_ruoi_gap=(1.9,0,1.3),thuoc_ngam=(0,0,2.0),thuoc_ngam_gap=(0,0,2.0),
          bang=(-.9,0,0),op=(1.0,0,.6),dan=(0,0,-1.8),kinh=(0,0,1.3),dau=(2.6,0,0))
MO=dict(tay_keo=(-1.0,0,0),khoa_nong=(-1.0,0,0),dan=(0,0,-1.3))
# Máy ảnh của ảnh mẫu (1344 x 756), giữ từ lượt 1. Mốc a: tâm miệng chụp lửa; b: góc gần của mặt sau đế báng, ngang trục nòng.
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=22.3,xa=100.0,nhin=(4.45,0,0),a=(8.89,0,0),b=(0,-.13,0),pa=(991,457),pb=(356.5,305),luoi=(0,8.9,-2.2,1.2),
             vung_than=(345,270,1000,500))

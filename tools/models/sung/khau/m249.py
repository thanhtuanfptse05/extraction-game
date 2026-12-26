"""Khẩu 19: M249 (tên làm việc; tên trong game đặt sau). Súng máy một nòng, dây đạn trong hộp treo dưới thân, nòng 465 mm.
Lượt 3 (26/12/2026): dựng lại toàn bộ hình kiểu mặt vát bằng khối nhẹ (khoi_nhe), theo chuẩn khớp (khop.py); chi tiết mảnh in từ bản nét (NET).
Sửa sau duyệt (26/12, theo bản soát 20-khau/soat-bon-khau/SOAT-BON-KHAU.md): ảnh mẫu thắng "đúng súng thật" về dáng và chi tiết;
ba báng, băng đạn và tay cầm sau đó đổi sang dáng riêng, không theo ảnh (chủ dự án cho phép 26/12, miễn hợp súng và đủ tam giác);
bỏ chân chống khỏi thân; ba ốp là vỏ mỏng rỗng khoét thủng; ba báng, hộp, túi, băng dựng lại theo ảnh phóng to.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/19-m249.png): ảnh được nắn thẳng về mặt phẳng hông
súng (y = 0 và y = -0,35) rồi đọc bằng lưới 10 mm. Số trong tệp đọc khi còn khai góc máy 38/17 nên thấp hơn ảnh; góc đúng là 33/20
(đo từ vòng tròn trên 11 ảnh cùng loạt; đo lại sáu nhóm cạnh ngang ngay trên thân: dốc 25 đến 29 độ, trung bình ra khoảng 34/20; góc 38/17 thì phải là 20 độ). K_CAO nhân chiều cao lúc ra khối (_cao, _dua); ray, cổ nòng, ổ băng đạn, băng đạn rời giữ cỡ chuẩn.
Mặt sau thân hai bậc (XU nửa trên, XL nửa dưới, bậc ở z = -0,18); z = 0 là trục nòng; miệng nòng ở x = 7,25, chụp lửa gốc tới 7,83.
1 = 100 mm. Súng thật cùng loại: dài cả báng cố định khoảng 1.040 mm. Bề dày ngang (trục y) là số ước theo súng thật.
Bộ phận gốc: than_may, nap_nap (nắp nạp, mở lên quanh bản lề trước), thuoc_sau (thước ngắm sau), tay_keo, tay_cam, co,
nong, ong_hoi, quai_xach (đứng như ảnh; khi lắp kính thay bằng quai_gap, tay quai xoay nằm dọc hông phải), thuoc_sau_gap (thước gập khi có kính),
vong_co, khay_nap và khoa_nong (nằm dưới nắp, chỉ thấy khi mở nắp), mang_day, de_day, vien_dan (máng, dây bảy viên và viên trên cùng ở bên trái; chỉ có khi lắp hộp hay túi).
Chỗ gắn: Mount_Optic (ray trên nắp nạp), Mount_Muzzle, Mount_Mag (miệng ổ băng đạn dưới thân lệch trái, chếch 14 độ), Mount_Stock (giữa nửa trên mặt sau),
Mount_Handguard (mặt trước khối dưới thân, chỗ gắn riêng của khẩu ở CHO_THEM). Mọi phụ kiện dựng quanh gốc = điểm gắn.
Kính, đầu nòng: bộ dùng chung, chỉ ghi tên ở LAP_DUOC; chụp lửa gốc (dau_rieng) là món đầu nòng mặc định. Nhóm gắn dưới nòng (chân chống): không làm.

Phụ kiện trong ảnh mẫu, theo thứ tự ảnh: báng cố định, báng rút hai thanh, báng ống (cả ba dáng riêng);
ốp nhựa, ốp bốn ray có lỗ, ốp khe dài; hộp dây đạn, túi dây đạn, băng đạn rời. Ray dưới ngắn (ốp mặc định) là phần dưới nòng của thân trong ảnh.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bóng dáng thân trùng ảnh 91,0% ở góc máy 33/20 (mốc 93%, đã che vùng ốp và nhãn chữ; tay cầm dáng riêng nên không trùng): lệch còn lại là viền 1 đến 2 điểm ảnh rải khắp, nhiều nhất ở vòng cò và cò.
- Từng món chồng với hình của nó trong ảnh (đưa về cùng cỡ): ốp, hộp, túi 86 đến 92%; ba báng, băng đạn, tay cầm là dáng riêng nên không đo chồng.
- Báng rút 1.212 tam giác, hơn mức 1.200 một chút. Lưỡi gài của hộp và túi còn nhô thấp trên nắp, trong ảnh không có.
- Bề dày ngang (trục y) là số ước theo súng thật; ảnh ba phần tư không đo được.
- Ổ băng đạn dưới thân lệch trái, chếch 14 độ (súng thật chếch hơn; dựng đứng bớt để băng không ngả sang bên). Lớp so ảnh chỉ dời món, không xoay, nên băng đạn vẫn nằm nghiêng ở đó.
  Hộp và túi dây đạn treo dưới thân, gài lưỡi vào ổ đó: thân hộp vượt mặt phẳng ổ chếch nên kiem_khop báo CHO (KIEM_KHOP_CHO).
- Khay nạp và khóa nòng dưới nắp chỉ dựng những khối chính; dây đạn tám viên có mắt xích đi lên máng trái vào miệng khay.
- Quai xách có hai tư thế dựng sẵn (đứng, gập dọc hông phải khi có kính); thước ngắm sau gập khi có kính. Không phải chi tiết động trong MO.
- Rãnh, đường ghép, vân nhám mảnh là màu in lên mặt, không có bề sâu; soi sát thì phẳng."""
from kit import *
import math,os
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X      # bản nhẹ (lưới vào game) và bản nét (chỉ để in chi tiết)
from mathutils import Matrix,Vector
TEN_KHAU='Súng máy dây đạn (M249)';DAI=10.4
K_CAO=1.082                                     # số đọc theo góc máy cũ 38/17 đổi sang góc đúng 33/20: chiều cao nhân hệ số này lúc ra khối
LOP='truong'                                   # đạn súng trường: cổ nòng bán kính 9,5 mm, giảm thanh cỡ súng trường
# Ổ khớp riêng của khẩu. dan: lòng ổ 62 x 22 mm, sâu 30 mm tính dọc trục ổ chếch. bang: mặt sau thân nghiêng, báng ôm cả mặt (rộng 104 x 72 mm),
# phần trước gốc tới 21 mm (đáy mặt nghiêng lùi ra trước).
KHOP=dict(dan=dict(sau=.30,rong=(.31,.11)),bang=dict(sau=.21,rong=(.56*K_CAO,.37)))
GOC_DAN=14                                     # ổ băng đạn chếch 14 độ quanh trục x, miệng hướng xuống và sang trái
O_DAN=(2.3,.24,-.52*K_CAO)
_od=(0,math.sin(math.radians(GOC_DAN)),-math.cos(math.radians(GOC_DAN)))
Z_BAC=-.18                                      # mặt sau thân hai bậc (ảnh): nửa trên nghiêng ít, nửa dưới lùi vào trong rồi nghiêng nhiều
XU=lambda z:-.087-.154*z;XL=lambda z:.02-.36*(z-Z_BAC)
XS=lambda z:XU(z) if z>=Z_BAC else XL(z)
M_ST=(XU(0),0,0)                                # Mount_Stock: giữa nửa trên mặt sau
DIEM={'Mount_Optic':(1.85,0,.49*K_CAO),'Mount_Muzzle':(7.25,0,0),'Mount_Mag':(O_DAN,_od,(1,0,0)),'Mount_Stock':M_ST,
      'Mount_Handguard':((2.95,0,-.42*K_CAO),(1,0,0),(0,0,1)),
      'Grip':(.75,0,-1.0*K_CAO),'SupportHand':(4.0,0,-.45*K_CAO),'MuzzlePoint':(7.83,0,0),'EjectPoint':(2.2,-.36,-.22*K_CAO),'AimPoint':(.45,0,.62*K_CAO)}
CHO_THEM={'op':'Mount_Handguard'}                # ốp lót tay thay được: gốc ở mặt trước khối dưới thân, ốp mọc ra +X
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['rieng','chup_lua','ham_giat','giam_thanh'],dan=['hop','tui','bang'],bang=['co_dinh','rut','ong'],op=['ray_duoi','nhua','lo','khe'])
MAC_DINH=dict(dau='rieng',dan='hop',bang='co_dinh',op='ray_duoi')
KIEM_KHOP_CHO={'dan_hop':'hộp treo dưới thân, chỉ lưỡi gài cắm vào ổ chếch; thân hộp nằm ngang nên vượt mặt phẳng ổ',
               'dan_tui':'túi treo dưới thân, chỉ lưỡi gài cắm vào ổ chếch; thân túi nằm ngang nên vượt mặt phẳng ổ'}
TEN_MON=dict(dau_rieng='Chụp lửa gốc',dan_hop='Hộp dây đạn',dan_tui='Túi dây đạn',dan_bang='Băng đạn rời',bang_co_dinh='Báng cố định',
             bang_rut='Báng rút hai thanh',bang_ong='Báng ống',op_ray_duoi='Ray dưới ngắn',op_nhua='Ốp nhựa',op_lo='Ốp bốn ray có lỗ',op_khe='Ốp khe dài')
TEN_CAU_HINH=dict(ho_tro='Hỗ trợ',tam_xa='Tầm xa',kinh_4x='Kính 4x')
# Mốc kiểm góc máy: điểm trên súng (1 = 100 mm) và điểm ảnh đọc trên ảnh mẫu phóng to bốn lần.
MOC=[((7.8,0,0),(991,455),'tâm miệng chụp lửa'),((6.2,0,-.35),(883.5,457.5),'tâm đầu nút ống hơi'),((4.62,-.2,-.575),(769.5,454.5),'tâm mấu tròn, mặt phải'),
     ((2.72,-.105,.51),(652,339),'góc trước, trên, mép phải ray'),((2.72,.105,.51),(663,336),'góc trước, trên, mép trái ray'),
     ((1.44,-.15,-1.0),(569,438),'đáy vòng cò, mặt phải')]
MOC=[((x,y,z*K_CAO),q,t) for (x,y,z),q,t in MOC]
VAT_LIEU_RIENG={'R_than':dict(ten='Receiver Black Steel',kieu='thep',mau='626568'),'R_nap':dict(ten='Feed Cover Steel',kieu='thep',mau='5E6164'),
 'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='6E7173'),'R_den':dict(ten='Dark Polymer',kieu='nhua',mau='3B3D3E'),'R_op':dict(ten='Handguard Polymer',kieu='nhua',mau='383A3C'),'R_ray':dict(ten='Dark Anodized Rail',kieu='thep',mau='585B5E'),
 'R_hop':dict(ten='Olive Drab Polymer',kieu='nhua',mau='607357'),'R_vai':dict(ten='Muted Olive Canvas',kieu='nhua',mau='6D7452'),'R_nap_den':dict(ten='Black Lid Polymer',kieu='nhua',mau='34363A'),'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='76797E'),
 'R_dong':dict(ten='Pale Brass',kieu='thep',mau='B39A68'),'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='141516')}

# ---------------- phép dựng nhỏ của tệp này ----------------
def _Y(P,y1,y2,vat=0): return H.dun(P,y1,y2,'y',vat)          # hình (x,z) ép dọc y
def _X(P,x1,x2,vat=0): return H.dun(P,x1,x2,'x',vat)          # hình (y,z) ép dọc x
def _Z(P,z1,z2,vat=0): return H.dun(P,z1,z2,'z',vat)          # hình (x,y) ép dọc z
def _hcn(x1,x2,z1,z2,c=0,goc=None): P=[(x1,z1),(x2,z1),(x2,z2),(x1,z2)];return H.cham(P,c,goc) if c else P
def _cao(o,kieu='z'):
    """Đổi khối từ số đọc ở góc máy cũ sang chiều cao đúng. 'z': chỉ nhân cao; 'yz': nhân cả ngang để ống dọc nòng vẫn tròn; '': giữ nguyên (món cỡ chuẩn)."""
    if kieu: o.data.transform(Matrix.Diagonal((1,K_CAO if kieu=='yz' else 1,K_CAO,1)))
    return o
def _dua(o,m,goc=1.5,kieu='z'): _cao(o,kieu);H.don(o,.0015,goc);return them(o,m)
def _ong(x1,x2,r,y=0,z=0,n=10): return H.tien([(x1,r),(x2,r)],(0,y,z),n=n)
def _ngang0(x,z,r,y1,y2,n=8): return H.tien([(y1,r),(y2,r)],(x,0,z),'y',n)       # trụ ngang (chốt, ốc), dọc y từ y1 tới y2
def _ngang(x,z,r,y1,y2,n=8):
    """Trụ ngang ép dẹt sẵn để sau khi nhân chiều cao vẫn tròn."""
    o=_ngang0(x,0,r,y1,y2,n);o.data.transform(Matrix.Translation((0,0,z))@Matrix.Diagonal((1,1,1/K_CAO,1)));return o
def _tru(a,b,r,n=8):
    """Trụ n cạnh nối hai điểm."""
    a,b=Vector(a),Vector(b);d=b-a;o=H.tien([(0,r),(d.length,r)],n=n)
    o.data.transform(Matrix.Translation(a)@Vector((1,0,0)).rotation_difference(d.normalized()).to_matrix().to_4x4());return o
def _xoay(o,goc,truc,tam):
    o.data.transform(Matrix.Translation(tam)@Matrix.Rotation(math.radians(goc),4,truc)@Matrix.Translation(-Vector(tam)));return o
def _vong(R):
    """Nối các vòng điểm ba chiều cùng số đỉnh thành khối kín."""
    n=len(R[0]);m=len(R);return H._ob([p for r in R for p in r],[(a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i) for a in range(m-1) for i in range(n)]+[tuple(range(n)),tuple((m-1)*n+i for i in range(n))])
def _cs(zt,zb,w,kt=.72,kb=.8,ht=.05,hb=.04):
    """Mặt cắt thân (y,z): hộp vát bốn góc."""
    return [(-w*kt,zt),(w*kt,zt),(w,zt-ht),(w,zb+hb),(w*kb,zb),(-w*kb,zb),(-w,zb+hb),(-w,zt-ht)]
M_DAN=Matrix.Translation(O_DAN)@Matrix.Rotation(math.radians(GOC_DAN),4,'X')      # khung của Mount_Mag: món dựng quanh gốc, khop xoay về chỗ này
def _quanh(P,f,R=None):
    """Món đo trên ảnh theo tọa độ súng; đưa về quanh gốc (0,0,0) của điểm gắn như chuẩn khớp."""
    def g():
        k=len(bo_nay());f();M=(Matrix.Translation(P)@(R or Matrix())).inverted() if not isinstance(P,Matrix) else P.inverted()
        for o in bo_nay()[k:]: o.data.transform(M)
    g.__doc__=f.__doc__;return g
# ---------------- thân ----------------
def _than_may(co):
    o=_Y([(.34,.29),(2.95,.29),(2.95,-.41),(1.95,-.41),(1.90,-.47),(.34,-.47)],-.33,.33,.025)
    tam_=_Y([(XS(.32),.32),(XS(.32)+.05,.355),(.37,.355),(.37,-.47),(.62,-.47),(.62,-.58),(.55,-.60),(.28,-.55),(XL(-.52),-.52),(XL(Z_BAC),Z_BAC),(XU(Z_BAC),Z_BAC)],-.36,.36,.02)          # nắp đuôi, mặt sau nghiêng
    truoc=_Y([(2.9,.29),(2.98,.27),(3.03,.17),(3.24,.17),(3.24,-.36),(2.9,-.36)],-.30,.30,.018)                                   # khối nòng trước
    vai=H.tien([(3.14,.205),(3.42,.205),(3.45,.175)],n=12)                                                                        # đai ốc nòng
    go=lambda q:[_Y([(.36,.015),(1.90,.015),(1.90,.07),(.36,.07)],*sorted((q*.30,q*.362)),.01),                                   # gờ trên, tới khung trượt
                 _Y([(.36,-.135),(1.90,-.135),(1.90,-.08),(.36,-.08)],*sorted((q*.30,q*.362)),.01)]                                 # gờ dưới
    bang=go(-1)+go(1)+[_Y([(1.88,-.135),(2.92,-.135),(2.92,-.08),(1.88,-.08)],-.362,-.30,.01)]                                      # gờ dưới bên phải chạy tiếp tới khối nòng
    dai=[_Y([(XS(z1)-.012,z1),(.37,z1),(.37,z2),(XS(z2)-.012,z2)],-.372,.372,.008) for z1,z2 in((.10,.165),)]                       # gân ngang nắp đuôi
    tab=_Y([(.30,-.37),(.55,-.37),(.61,-.32),(.61,-.21),(.57,-.165),(.30,-.165)],-.375,.375,.01)                                  # tấm chốt sau dưới, góc trước vát, hai bên
    duoi=_Y([(.55,-.38),(1.95,-.38),(1.95,-.53),(.55,-.53)],-.25,.25,.015)                                                        # khối cò
    tai=_Y([(1.61,-.37),(1.97,-.37),(1.97,-.45),(1.90,-.47),(1.84,-.63),(1.69,-.65),(1.62,-.60)],-.285,.285,.012)                # tai trước vòng cò, có lỗ chốt
    rao=H.gop(_Y([(1.90,-.045),(2.97,-.045),(2.97,.095),(2.05,.085),(2.05,.20),(1.90,.19)],-.405,-.30,.012),                       # khung trượt chữ L của tay kéo
              _Y([(1.96,-.17),(2.05,-.225),(2.23,-.175),(2.41,-.225),(2.63,-.225),(2.93,-.17),(2.91,-.30),(2.07,-.30),(1.97,-.25)],-.352,-.30,.008))   # tấm dập mép lượn sóng
    truoc_=_Y([(2.77,.215),(3.10,.215),(3.16,.16),(3.16,-.02),(2.77,-.02)],-.362,-.28,.012)                                       # vai khối nòng bên phải
    # ổ băng đạn bên trái: vỏ ổ dựng quanh miệng ổ rồi xoay về chỗ, lòng ổ khoét thật đúng KHOP
    r=KHOP['dan']['rong'];vo=H.hop(-r[0]-.045,r[0]+.045,-r[1]-.04,r[1]+.04,-.004,.36,.012);vo.data.transform(M_DAN)
    long_=H.hop(-r[0],r[0],-r[1],r[1],-.3,KHOP['dan']['sau']);long_.data.transform(M_DAN)
    o=H.gop(o,tam_,truoc,vai,*bang,*dai,tab,duoi,tai,rao,truoc_)
    o=H.tru(o,_Y(_hcn(2.12,2.93,.0,.055,.015),-.6,-.345))                                                                    # rãnh tay kéo, lòng ổ băng
    o=H.tru(o,_ngang(1.74,-.56,.042,-.3,.3,10))                                                    # khe giữa hai tai
    o=H.tru(o,H.hop(.47,2.66,-.255,.255,.17,.6),H.hop(.50,2.02,-.15,.15,-.06,.4),H.hop(1.96,2.62,.2,.5,.19,.6),H.hop(2.09,2.46,-.5,-.2,.19,.6))   # khoang dưới nắp nạp, rãnh khóa nòng, khe dây đạn vào bên trái, khe mắt xích ra bên phải
    khoen=_Y([(XS(.36)-.12,.27),(XS(.30)+.02,.27),(XS(.36)+.02,.36),(XS(.36)-.10,.38),(XS(.36)-.15,.33)],-.022,.022,.006)          # khoen dây đeo ở góc trên mặt sau
    khoen=H.tru(khoen,_Y(_hcn(XS(.36)-.10,XS(.36)-.04,.30,.345,.01),-.2,.2))
    oc=[_ngang(x,z,r,-q,q,8) for x,z,r,q in((.06,.03,.036,.385),(.27,.03,.026,.38),(.24,-.47,.034,.385),(1.02,-.47,.042,.275),(1.30,-.43,.022,.265),(1.48,-.49,.018,.262),(.42,-.27,.024,.39),(.53,-.25,.03,.39))]
    return H.tru(H.gop(_cao(H.gop(o,khoen,*oc)),vo),long_)                                                                         # ổ băng giữ cỡ chuẩn nên ghép sau khi nhân cao
def _khay_nap():
    """Khay nạp dưới nắp: tấm đáy, hai gờ kẹp dây đạn, khe đẩy đạn xuống nòng, vấu chặn viên đầu."""
    o=H.gop(H.hop(1.94,2.65,-.262,.34,.155,.195),H.hop(1.95,1.975,-.24,.33,.19,.24),H.hop(2.49,2.53,-.24,.33,.19,.225),H.hop(2.08,2.47,-.165,-.115,.19,.245,.012))
    return H.tru(o,H.hop(2.0,2.47,-.10,-.02,.17,.3))
def _khoa_nong():
    """Khóa nòng ở vị trí đóng; lùi 0,8 về sau. Trục lăn trên lưng chạy trong nắp nạp."""
    return H.gop(H.hop(1.34,1.80,-.13,.13,-.05,.10,.015),H.tien([(1.78,.085),(1.98,.085)],(0,0,.03),n=8),H.tien([(.08,.055),(.21,.055)],(1.50,0,0),'z',8),H.hop(1.42,1.58,-.07,.07,.09,.13))
def _nap_nap():
    s=lambda d:[(-.24+d,.426-d*.5),(.24-d,.426-d*.5),(.33-d,.36),(.335-d,.285),(-.335+d,.285),(-.33+d,.36)]
    o=H.loft([(.40,s(.03)),(.43,s(0)),(2.70,s(0)),(2.72,s(.02))])
    o=H.gop(o,_Y([(2.62,.29),(2.98,.29),(2.98,.31),(2.88,.35),(2.62,.355)],-.31,.31,.015))                                       # khối trước nắp, thấp hơn ray
    ma=[_Y([(.40,.155),(1.84,.155),(1.84,.30),(.40,.30)],*sorted((q*.30,q*.345)),.008) for q in(-1,1)]                            # má nắp trùm xuống hông
    then=lambda q:_Y([(.41,.165),(1.80,.165),(1.96,.25),(1.76,.345),(1.68,.345),(1.60,.30),(1.40,.285),(1.20,.30),(1.10,.345),(.90,.35),(.41,.275)],*sorted((q*.32,q*.385)),.01)   # tấm then: mép trên lượn hai vai, mũi nhọn (ảnh)
    num=[_ngang(x,z,.036,*sorted((q*.36,q*.415)),8) for q in(-1,1) for x,z in((1.04,.30),(1.70,.295))]
    ngam=[_Y(_hcn(x-.018,x+.018,.215,.29),*sorted((q*.36,q*.40))) for q in(-1,1) for x in(1.04,1.70)]                           # chân ngàm dưới núm
    chot=_ngang(2.86,.30,.055,-.37,.37,10)                                                                                        # chốt bản lề nắp
    cua=_Y([(2.03,.13),(2.50,.13),(2.56,.17),(2.56,.40),(2.52,.43),(2.03,.43)],-.425,-.25,.014)                                   # khung cửa khay nạp bên phải
    mieng=_Y([(1.98,.13),(2.60,.13),(2.60,.30),(1.98,.30)],.25,.37,.012)                                                     # khung miệng khay nạp bên trái, dây đạn vào đây
    o=H.tru(H.gop(o,*ma,then(-1),then(1),*num,*ngam,chot,cua,mieng),_Y(_hcn(2.11,2.44,.17,.275,.01),-.6,-.08),_Y(_hcn(2.04,2.54,.15,.25,.012),.24,.6),H.hop(.52,2.58,-.20,.20,.2,.35))   # lòng nắp rỗng
    can=H.dun([(.62,-.035),(1.50,-.035),(2.05,.07),(2.30,.07),(2.30,.13),(2.02,.13),(1.46,.035),(.62,.035)],.30,.36,'z')                     # cần gạt cấp đạn trong lòng nắp
    o=H.gop(o,can,H.hop(2.02,2.46,.06,.145,.29,.36),H.hop(2.10,2.40,-.16,-.10,.29,.36))                                                     # vấu kéo, vấu ép dây đạn
    return o
def _thuoc_sau(gap):
    """Thước ngắm sau: đế trên nắp nạp, hai cánh che hai bên có lỗ to, lá ngắm giữa có lỗ ngắm. Có kính thì lá gập nằm, cánh thấp."""
    de=_Y([(.13,.40),(.80,.40),(.80,.46),(.74,.48),(.18,.48),(.13,.45)],-.18,.18,.012)
    if gap:
        o=H.gop(de,*[_Y([(.10,.44),(.70,.44),(.66,.52),(.14,.52)],q*.11,q*.17,.01) for q in(-1,1)],_Y([(.22,.46),(.82,.46),(.82,.52),(.22,.52)],-.045,.045,.01));o.data.transform(Matrix.Translation((-.04,0,0)));return o
    canh=[H.tru(_Y([(.10,.40),(.10,.53),(.15,.61),(.23,.66),(.37,.67),(.49,.63),(.78,.53),(.79,.40)],q*.115,q*.17,.012),_ngang(.33,.535,.095,-.3,.3,12)) for q in(-1,1)]
    oc=[_ngang(x,z,.024,-.185,.185,6) for x,z in((.17,.54),(.62,.51))]
    la=H.tru(_X([(-.07,.46),(.07,.46),(.07,.60),(.04,.635),(-.04,.635),(-.07,.60)],.30,.36,.01),H.tien([(.2,.022),(.5,.022)],(0,0,.575),n=6))
    o=H.gop(de,*canh,*oc,la);o.data.transform(Matrix.Translation((-.04,0,0)));return o                                  # ảnh: thước đứng lùi về sau 4 mm
def _tay_keo():
    """Tay kéo khóa nòng: thanh trượt trong rãnh, khối gốc, ống vuông rỗng chìa ngang ra bên phải (ảnh)."""
    o=_Y(_hcn(2.16,2.90,.006,.05,.012),-.39,-.33,.006)
    goc=_Y(H.cham([(2.76,-.075),(2.99,-.075),(2.99,.125),(2.76,.125)],.03),-.49,-.36,.014)
    ong_=_Y(H.cham([(2.79,-.065),(2.94,-.065),(2.94,.075),(2.79,.075)],.028),-.80,-.46,.012)
    return H.tru(H.gop(o,goc,ong_),_Y(H.cham([(2.825,-.032),(2.905,-.032),(2.905,.042),(2.825,.042)],.014),-.9,-.68))
CAM=[((.50,-.50),(1.10,-.50),.125),((.37,-.60),(1.10,-.61),.13),((.45,-.70),(1.05,-.73),.14),((.49,-.84),(1.00,-.88),.145),((.41,-1.04),(.97,-1.07),.158),((.33,-1.21),(.86,-1.25),.150),
     ((.25,-1.39),(.83,-1.45),.158),((.17,-1.55),(.72,-1.61),.150),((.11,-1.67),(.73,-1.75),.158)]      # gờ đỡ hổ khẩu, chỗ lõm, hai gờ ngón tay, chân loe
def _tay_cam():
    """Tay cầm dáng riêng (được phép làm khác ảnh): lưng cong có gờ đỡ hổ khẩu, mặt trước hai gờ ngón, hai má ốp nổi có rãnh chéo, đế rời loe ra."""
    R=[]
    for (a,za),(b,zb),w in CAM:
        P=lambda t,y:(a+(b-a)*t,y,za+(zb-za)*t);d=b-a;u,v,k=.09/d,.10/d,.5*w
        R.append([P(0,-k),P(u,-w),P(1-v,-w),P(1,-k*.9),P(1,k*.9),P(1-v,w),P(u,w),P(0,k)])
    o=_vong(R)
    de=_Y([(.06,-1.655),(.76,-1.745),(.78,-1.80),(.74,-1.86),(.07,-1.775),(.03,-1.72)],-.172,.172,.022)                          # đế loe
    ma=[_Y(H.cham([(.52,-.94),(.86,-.97),(.70,-1.56),(.29,-1.51)],.05),*sorted((q*.12,q*.178)),.012) for q in(-1,1)]             # hai má ốp nổi
    ma=[H.tru(m,*[_Y([(.2,-1.02-i*.092),(1.1,-.86-i*.092),(1.1,-.892-i*.092),(.2,-1.052-i*.092)],*sorted((q*.166,q*.4))) for i in range(6)]) for q,m in zip((-1,1),ma)]
    return H.tru(H.gop(o,de,*ma),_ngang(.60,-.80,.03,-.4,.4,8))
def _co():
    """Vòng cò (liền thân) và cò (xoay quanh chốt trên)."""
    N=[(1.08,-.50),(1.06,-.70),(1.09,-.88),(1.18,-1.00),(1.27,-1.07),(1.67,-1.07),(1.725,-1.03),(1.735,-.62)];T=[(1.13,-.50),(1.11,-.70),(1.14,-.87),(1.22,-.96),(1.29,-1.015),(1.65,-1.015),(1.68,-.99),(1.685,-.62)]
    vong_=_Y(N+T[::-1],-.04,.04,.006)                                                                                            # vòng cò cong mảnh
    cs=_Y([(1.25,-.55),(1.37,-.55),(1.38,-.68),(1.36,-.80),(1.30,-.90),(1.27,-.88),(1.28,-.74),(1.25,-.62)],-.04,.04,.008)
    return vong_,cs
def _nong():
    o=H.tien([(3.40,.165),(3.46,.152),(4.20,.142),(4.22,.134),(4.98,.126),(5.0,.118),(5.03,.13),(5.25,.13),(5.27,.155),(5.96,.155),(5.99,.105),(6.05,.098),(6.86,.093),(6.88,.086),(6.91,.093),(7.08,.090)],n=12)
    co_=H.tien([(7.08,.095/K_CAO),(7.25,.095/K_CAO)],n=12)                                                                                    # cổ nòng chuẩn (khop.CO_NONG['truong'])
    dau=_Y([(5.74,.12),(5.77,.40),(5.81,.47),(5.95,.47),(5.99,.40),(5.99,.12)],-.05,.05,.01)                                    # đầu ruồi
    vong_=_ngang(5.90,.51,.09,-.05,.05,10)
    o=H.gop(o,co_,dau,vong_,_ngang(5.62,.12,.025,-.17,-.14,6))
    return H.tru(o,_ngang(5.90,.51,.045,-.2,.2,8),_ngang(5.86,.30,.028,-.2,.2,6),H.tien([(7.15,.05),(7.4,.05)],n=8))
def _ong_hoi():
    tam_=_Y([(3.22,-.06),(5.25,-.06),(5.30,-.12),(5.30,-.33),(3.22,-.33)],-.17,.17,.014)                                        # tấm dưới nòng, ôm ống hơi
    tam_=H.tru(tam_,*[_ngang(x,z,.04,-.4,.4,8) for x,z in((4.26,-.16),(4.92,-.15),(4.74,-.27))])
    xl=H.tien([(5.2,.13),(5.55,.13),(5.57,.155),(5.95,.155),(5.97,.13),(6.10,.13),(6.11,.16),(6.20,.16),(6.22,.14),(6.27,.10)],(0,0,-.34),n=12)          # xi lanh hơi, vành và núm chỉnh ở đầu
    vai=H.tien([(5.57,.165),(5.62,.165)],(0,0,-.34),n=12)
    tai_=H.gop(_Y([(5.04,-.30),(5.14,-.30),(5.14,-.58),(5.10,-.62),(5.04,-.58)],-.03,.03,.008),_ngang(5.09,-.59,.038,-.075,.075,8))   # cần chỉnh hơi có núm, treo dưới xi lanh
    return H.tru(H.gop(tam_,xl,vai,tai_),H.tien([(6.17,.05),(6.3,.05)],(0,0,-.34),n=8))
TRUC_QUAI=(0,-.22,.30)                         # trục xoay của quai xách (dọc x, bên phải khối nòng)
def _quai(gap):
    """Quai xách: vòng ôm nòng, giá và ống trục bên phải; tay quai (thanh ngang, cột đứng, tay nắm ngả về sau). Có kính: tay quai xoay 150 độ, nằm dọc hông phải."""
    vong_=H.tien([(3.28,.215),(3.50,.215)],n=12)
    gia=_Y([(3.28,.05),(3.46,.05),(3.46,.30),(3.28,.30)],-.24,-.06,.01)
    truc=H.tien([(2.92,.062),(3.32,.062)],(0,TRUC_QUAI[1],TRUC_QUAI[2]),n=8)
    num=_ngang(3.0,TRUC_QUAI[2],.045,-.32,-.26,8)
    tay=[_tru((3.30,-.22,.30),(3.80,-.22,.33),.045,6),_tru((3.78,-.22,.33),(3.90,-.22,.38),.046,6),_tru((3.89,-.22,.37),(3.94,-.22,.74),.048,6),_tru((3.95,-.22,.72),(3.84,-.22,.79),.048,6)]   # thanh ngang uốn tròn lên cột
    nam=H.tien([(0,0.09),(0.03,0.112),(0.2,0.112),(0.22,0.097),(0.27,0.097),(0.29,0.112),(0.42,0.112),(0.44,0.097),(0.49,0.097),(0.51,0.112),(0.64,0.112),(0.66,0.097),(0.71,0.097),(0.73,0.112),(0.9,0.112),(0.93,0.09)],n=10);nam.data.transform(Matrix.Translation((3.89,-.22,.79))@Matrix.Rotation(math.radians(180+15.5),4,'Y'))      # tay nắm tròn có ba rãnh vòng
    tay=H.gop(*tay,nam)
    if gap: _xoay(tay,150,'X',TRUC_QUAI)
    return H.gop(vong_,gia,truc,num,tay)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Có kính: thước ngắm sau gập, quai xách gập dọc hông phải (khỏi che đường ngắm)."""
    gap='kinh' in co
    bo('than_may');_dua(_than_may(co),'R_than',kieu='')
    bo('nap_nap');_dua(_nap_nap(),'R_nap');khop.ray(.80,2.80,.49*K_CAO,'R_nap')
    bo('thuoc_sau_gap' if gap else 'thuoc_sau');_dua(_thuoc_sau(gap),'R_nap')
    bo('tay_keo');_dua(_tay_keo(),'S')
    bo('tay_cam');_dua(_tay_cam(),'R_den')
    v_,c_=_co();bo('vong_co');_dua(v_,'R_than');bo('co');_dua(c_,'R_than')
    bo('khay_nap');_dua(_khay_nap(),'S');bo('khoa_nong');_dua(_khoa_nong(),'S')
    bo('nong');_dua(_nong(),'R_nong',kieu='yz')
    bo('ong_hoi');_dua(_ong_hoi(),'R_than',kieu='yz')
    bo('quai_gap' if gap else 'quai_xach');_dua(_quai(gap),'R_nong',kieu='yz')
    if co.get('dan') in('hop','tui'):                                                                                            # máng dẫn dây đạn bên trái
        bo('mang_day');_dua(_Y([(1.95,-.42),(2.62,-.42),(2.62,.22),(2.56,.26),(2.01,.26),(1.95,.22)],.33,.37,.008),'R_than')                # máng dẫn từ hộp lên miệng khay nạp
        mx=lambda i:[H.hop(x,x+.06,.372,.428,-.40+i*.085,-.36+i*.085) for x in(2.10,2.30)]                                       # mắt xích dưới viên thứ i
        def vien(i): _dua(H.tien([(1.98,.036),(2.30,.036),(2.40,.023),(2.46,.012)],(0,.40,(-.36+i*.085)*K_CAO),n=6),'R_dong',kieu='')
        bo('de_day');_dua(H.gop(*[m for i in range(8) for m in mx(i)]),'R_bang')
        for i in range(7): vien(i)
        bo('vien_dan');_dua(H.gop(*mx(8)),'R_bang');vien(7)                                                                      # viên trên cùng kèm mắt xích: game nhân bản viên này khi dây chạy
# ---------------- phụ kiện ----------------
def dau_rieng():
    """Chụp lửa gốc: ống có bốn khe dọc, trùm cổ nòng."""
    r0=khop.CO_NONG[LOP][0];o=H.tien([(-.10,.105),(-.07,.12),(.56,.12),(.58,.11)],n=12)
    k=[_xoay(H.hop(.24,.52,-.022,.022,.06,.2),a,'X',(0,0,0)) for a in(45,135,225,315)]
    _dua(H.tru(o,H.tien([(-.2,r0-khop.LAN),(0,r0-khop.LAN)],n=12),H.tien([(.30,.072),(.7,.072)],n=10),*k),'S',kieu='')
def _thu(o,kx,kz,goc=(0,.40)):
    """Thu đều món đọc từ bóng dáng trên ảnh (bóng dáng dài hơn vật thật một khoảng bằng bề dày nhìn xiên) quanh điểm (x, z) ở mặt trước."""
    o.data.transform(Matrix.Translation((goc[0],0,goc[1]))@Matrix.Diagonal((kx,1,kz,1))@Matrix.Translation((-goc[0],0,-goc[1])));return o
def _cat_sau(o,lui=.004):
    """Cắt mặt trước của báng theo mặt sau nghiêng của thân, lấn vào thân `lui`."""
    return H.tru(o,_Y([(XU(1.2)+lui,1.2),(3,1.2),(3,-1.2),(XU(-1.2)+lui,-1.2)],-1,1))
def _dem_vai(x,zt,zb,w,n=7):
    """Đệm cao su: tấm lót mỏng và đệm lưng cong, mặt sau có khía ngang. x: mặt sau của thân báng."""
    lot=_Y([(x-.035,zt+.005),(x+.03,zt+.005),(x+.03,zb-.005),(x-.035,zb-.005)],-w-.008,w+.008,.012)
    H_=zt-zb;P=[(x-.03,zt-.01),(x-.03,zb+.01),(x-.10,zb+.02)];b=lambda z:x-.125-.035*(1-((z-(zt+zb)/2)/(H_/2))**2)*-1-.02
    for i in range(n):
        z=zb+.10+(H_-.20)*(i+.5)/n;P+=[(b(z-.034),z-.034),(b(z-.034)+.022,z-.018),(b(z+.018)+.022,z+.018),(b(z+.034),z+.034)]
    P+=[(x-.11,zt-.03)];return [lot,_Y(P,-w+.004,w-.004,.022)]
def _chot_bang(cao=(.27,-.17)):
    """Chốt chữ nhật cắm vào mặt sau thân, chung cho báng khối."""
    return H.tru(_X(H.cham([(-.10,-.06),(.10,-.06),(.10,.17),(-.10,.17)],.02),-.20,.09,.01),_X(_op_than(0,0,.13,-.02,.05,.01),-.02,.2))
def bang_co_dinh():
    """Báng cố định dáng riêng: thân nhựa liền khối vát cạnh, cổ thon, mũi đáy móc lên, tấm tì má nổi, hõm hông có gân, đệm cao su khía ngang."""
    P=[(.10,.36),(-.50,.36),(-.64,.32),(-1.00,.13),(-1.52,.07),(-1.80,.15),(-1.98,.20),(-2.72,.24),(-2.72,-.90),(-1.78,-.85),(-1.60,-.79),(-1.545,-.68),(-1.60,-.60),(-1.72,-.55),(-1.76,-.46),(-1.68,-.37),(-1.50,-.32),(-1.00,-.25),(-.56,-.35),(.10,-.36)]
    o=_Y(P,-.178,.178,.05)
    o=H.tru(o,*[_Y([(-1.60,-.02),(-1.02,.03),(-.72,.20),(-.66,-.22),(-1.02,-.16),(-1.56,-.22)],*sorted((q*.150,q*.5))) for q in(-1,1)])                    # cổ thon hai bên
    hom=[(-2.60,.06),(-2.02,.04),(-1.90,-.08),(-1.90,-.42),(-1.98,-.60),(-2.10,-.74),(-2.60,-.77)]
    o=H.tru(o,*[_Y(hom,*sorted((q*.152,q*.5)),0) for q in(-1,1)])
    gan=[_Y([(x,-.72),(x+.06,-.72),(x+.30,.0),(x+.24,.0)],*sorted((q*.14,q*.172)),.008) for q in(-1,1) for x in(-2.54,-2.40,-2.26)]                      # ba gân chéo trong hõm
    ma=_Y([(-2.60,.19),(-1.90,.16),(-1.76,.13),(-1.86,.235),(-2.00,.285),(-2.54,.305),(-2.60,.27)],-.125,.125,.035)                                        # tấm tì má
    o=H.gop(o,*gan,ma,*_dem_vai(-2.72,.25,-.91,.178,6),_Y([(-1.98,-.84),(-1.80,-.83),(-1.80,-.90),(-1.84,-.95),(-1.94,-.95),(-1.98,-.90)],-.035,.035,.008))
    o=H.tru(o,_ngang(-1.89,-.90,.028,-.3,.3,8),*[_ngang(-1.25,-.07,.052,*sorted((q*.10,q*.4)),10) for q in(-1,1)],*[_ngang(-.24,z,.034,-.4,.4,8) for z in(.24,-.20)])
    o=H.tru(_cat_sau(o),*[_ong(-.22,.2,.05,0,z,8) for z in(.27,-.17)])
    _dua(H.gop(o,_chot_bang()),'R_op',kieu='yz')
def bang_rut():
    """Báng rút hai thanh dáng riêng: khối đầu vát cạnh có hõm và nút bấm, hai thanh tròn có nấc, ốp tì má ôm thanh trên, đế vai cong có đệm khía."""
    zt,zb=.21,-.33
    dau=_Y([(.10,.35),(-.52,.35),(-.70,.27),(-.74,.10),(-.74,-.40),(-.62,-.47),(-.10,-.47),(.10,-.36)],-.165,.165,.045)
    dau=H.tru(dau,*[_Y(H.cham([(-.62,-.20),(-.20,-.20),(-.20,.08),(-.62,.08)],.05),*sorted((q*.140,q*.5))) for q in(-1,1)])
    nut=[_ngang(-.41,-.06,.075,*sorted((q*.12,q*.18)),8) for q in(-1,1)]
    vanh=[_ong(-.92,-.72,.108,0,z,8) for z in(zt,zb)]
    que=[_ong(-2.60,-.7,.066,0,zt,8),H.tien([(-2.60,.066)]+[q for i in range(2) for q in((-1.95+i*.42,.066),(-1.94+i*.42,.046),(-1.87+i*.42,.046),(-1.86+i*.42,.066))]+[(-.7,.066)],(0,0,zb),n=8)]
    ma=H.tru(_Y([(-2.34,.13),(-1.22,.13),(-1.16,.20),(-1.28,.32),(-1.44,.355),(-2.28,.375),(-2.38,.33),(-2.38,.18)],-.125,.125,.038),*[_Y(_hcn(-2.18+i*.46,-1.84+i*.46,.20,.26,.022),*sorted((q*.108,q*.4))) for i in range(2) for q in(-1,1)])
    de=_Y([(-2.62,.44),(-2.50,.42),(-2.44,.33),(-2.44,.12),(-2.52,.03),(-2.52,-.16),(-2.44,-.24),(-2.44,-.46),(-2.34,-.62),(-2.38,-.72),(-2.62,-.76)],-.165,.165,.024)
    o=H.gop(dau,*nut,*vanh,*que,ma,de,*_dem_vai(-2.62,.445,-.765,.165,5))
    o=H.tru(o,*[_ngang(-.24,z,.03,-.4,.4,8) for z in(.24,-.33)])
    o=_cat_sau(o);_dua(H.gop(o,_chot_bang()),'R_den',kieu='yz')
def bang_ong():
    """Báng ống dáng riêng: ống tròn có vành siết, thân nhựa khung tam giác hở, hai ống đựng đồ dọc má, cần chỉnh dưới bụng, đệm cao su khía ngang."""
    ong_=H.tien([(-1.60,.115),(-.36,.115),(-.355,.155),(-.24,.155),(-.235,.135),(-.19,.135),(-.185,.165),(.12,.165)],n=12)                                      # ống và vành siết
    P=[(-.78,.20),(-.90,.265),(-2.28,.295),(-2.36,.27),(-2.36,-.90),(-2.24,-.97),(-2.08,-.95),(-1.98,-.84),(-1.36,-.33),(-.98,-.27),(-.84,-.19),(-.78,-.08)]
    o=H.giao(_Y(P,-.15,.15,.03),_X([(-.075,.32),(.075,.32),(.15,.20),(.15,-1.0),(-.15,-1.0),(-.15,.20)],-3,0))                                                 # lưng vát dốc hai bên
    o=H.tru(o,_Y(H.cham([(-2.20,-.20),(-1.56,-.20),(-1.44,-.27),(-2.06,-.77),(-2.20,-.80)],.035),-.5,.5))                                                       # khung hở tam giác
    khe=_Y([(-1.93,-.74),(-1.90,-.775),(-1.53,-.47),(-1.56,-.435)],-.5,.5)
    ong2=[H.tien([(-2.33,.062),(-2.31,.078),(-1.06,.078),(-1.00,.045)],(0,q*.140,-.045),n=8) for q in(-1,1)]                                                    # hai ống đựng dọc má
    can=_Y([(-1.42,-.22),(-1.02,-.22),(-.96,-.27),(-1.00,-.36),(-1.10,-.38),(-1.36,-.35),(-1.50,-.29)],-.075,.075,.016)                                        # cần chỉnh
    o=H.tru(H.gop(ong_,o,*ong2,can,*_dem_vai(-2.36,.285,-.97,.15)),khe,_ngang(-1.18,-.30,.03,-.4,.4,8),_ngang(-2.27,-.40,.04,-.4,.4,8),*[_Y(_hcn(-1.90+i*.40,-1.66+i*.40,.10,.145,.018),*sorted((q*.135,q*.4))) for i in range(3) for q in(-1,1)])
    o=H.tru(_cat_sau(o),_ong(-.30,.3,.105,0,0,10))                                                                              # lòng ống hở miệng
    _dua(o,'R_den',kieu='yz')
def op_ray_duoi():
    """Ray dưới ngắn (ốp mặc định, như thân trong ảnh mẫu): ray răng dưới khối thân, mấu tròn và khối kẹp trước."""
    o=_Y([(2.946,-.22),(4.35,-.22),(4.35,-.51),(4.30,-.56),(2.946,-.56)],-.27,.27,.02)
    r=[_X([(-.27,-.36),(-.30,-.36),(-.30,-.40),(-.27,-.40)],2.0,2.0) for _ in()]
    rang=[H.hop(3.02+i*.13,3.09+i*.13,-.30,.30,-.598,-.24) for i in range(10)]
    moc=H.tru(H.gop(_ngang(4.62,-.565,.115,-.21,.21,10),_Y([(4.35,-.30),(4.75,-.30),(4.75,-.50),(4.35,-.50)],-.15,.15,.01)),_ngang(4.62,-.565,.05,-.3,.3,8))
    kep=_Y([(4.86,-.30),(5.28,-.30),(5.28,-.48),(5.22,-.53),(4.92,-.53),(4.86,-.50)],-.13,.13,.012)
    _dua(H.gop(o,*rang,moc,kep),'R_ray')
def _op_than(x1,x2,zt,zb,w,c=.08):
    P=[(-w+c,zt),(w-c,zt),(w,zt-c),(w,zb+c),(w-c,zb),(-w+c,zb),(-w,zb+c),(-w,zt-c)];return P
def op_nhua():
    """Ốp nhựa đúng loại của khẩu (ảnh: ốp trên cùng): hai vách mỏng hở lưng, bụng là nửa ống tròn có miệng loe, vách chạy tiếp ra trước thành hai tai có lỗ chốt."""
    n=[(-.27,-.19),(-.27,-.50),(-.285,-.56),(-.25,-.67),(-.15,-.75),(.15,-.75),(.25,-.67),(.285,-.56),(.27,-.50),(.27,-.19)]
    t=[(.23,-.19),(.23,-.51),(.24,-.56),(.21,-.65),(.13,-.71),(-.13,-.71),(-.21,-.65),(-.24,-.56),(-.23,-.51),(-.23,-.19)]
    o=_X(n+t,2.946,4.34,.008)
    vach=[_Y([(4.20,-.19),(4.64,-.19),(4.72,-.25),(4.72,-.44),(4.46,-.46),(4.38,-.52),(4.20,-.56)],q*.23,q*.27,.006) for q in(-1,1)]
    tai=[H.tru(_Y([(4.68,-.24),(4.98,-.24),(4.98,-.45),(4.94,-.48),(4.68,-.45)],q*.215,q*.25,.006),_ngang(4.87,-.34,.032,-.4,.4,8)) for q in(-1,1)]
    num=[_ngang(4.92,-.50,.035,*sorted((q*.20,q*.265)),8) for q in(-1,1)]
    loe=H.tru(H.giao(H.tien([(4.20,.255),(4.28,.285),(4.40,.285),(4.43,.26)],(0,0,-.52),n=14),H.hop(4,5,-.5,.5,-1,-.36)),_ong(4.1,4.6,.135,0,-.52,10))      # miệng loe có lỗ
    vien=H.tru(_X([(y*1.05,z-.012) for y,z in n[1:-1]]+[(.23,-.50),(-.23,-.50)],2.95,3.02,.006),_X(t[1:-1]+[(-.23,-.3),(.23,-.3)],2.9,3.1))                  # viền đuôi
    o=H.gop(o,*vach,*tai,*num,loe,vien)
    o=H.tru(o,*[_Y(_hcn(a,b,z-.015,z+.015,.01),*sorted((q*.256,q*.5))) for q in(-1,1) for a,b,z in((3.22,4.42,-.29),(3.14,4.36,-.385),(3.08,4.18,-.48))],_Y(_hcn(2.90,3.08,-.29,-.10,.015),-.5,.5))
    _dua(o,'R_op')
def _rang_ray(x1,x2,n,z,w,goc=0,dz=.035):
    """Răng ray rời thành một lưới quanh trục ốp (z0 = -.46), quay theo goc."""
    V=[];Fs=[];c,s_=math.cos(math.radians(goc)),math.sin(math.radians(goc));z0=-.46
    for i in range(n):
        x=x1+(i+.25)*(x2-x1)/n;L=(x2-x1)/n*.5;k=len(V)
        V+=[(a,y*c-(zz)*s_,y*s_+zz*c+z0) for a in(x,x+L) for y,zz in((-w,z-z0-.01),(w,z-z0-.01),(w,z-z0+dz),(-w,z-z0+dz))]
        Fs+=[tuple(k+i for i in f) for f in((0,1,2,3),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7))]
    return H._ob(V,Fs)
def op_lo():
    """Ốp ray bốn mặt (ảnh: ốp giữa): vỏ tám cạnh mỏng rỗng suốt, bốn thanh ray nổi khỏi vỏ, bảy lỗ tròn to khoét thủng ở mỗi mặt chéo trên."""
    z0=-.46;P=_op_than(0,0,.245,-.245,.245,.125);x1,x2=2.946,5.10
    o=_X([(y,z+z0) for y,z in P],x1,x2,.008)
    ray=[_xoay(_X([(-.10,z0+.20),(.10,z0+.20),(.10,z0+.275),(-.10,z0+.275)],2.98,x2-.03),g,'X',(0,0,z0)) for g in(0,90,180,270)]           # đế bốn thanh ray
    dac=[_xoay(_X([(-.10,z0+.22),(.10,z0+.22),(.10,z0+.315),(-.10,z0+.315)],4.93,x2-.03),g,'X',(0,0,z0)) for g in(90,270)]                 # đầu trước hai ray hông liền khối
    lo=[_xoay(_ngang0(3.18+i*.275,z0,.088,*y,8),q,'X',(0,0,z0)) for q,y in((-45,(-.5,-.1)),(45,(.1,.5))) for i in range(7)]
    o=H.tru(H.gop(o,*ray,*dac),_X([(y,z+z0) for y,z in H._thu(P,.035)],x1-.1,x2+.1),*lo)
    _dua(o,'R_ray');them(_cao(H.gop(*[_rang_ray(2.99,e,n,z0+.275,.10,g) for g,e,n in((0,5.06,10),(90,4.92,10),(270,4.92,10))])),'R_ray')       # mặt đáy khuất: chỉ có đế ray
def op_khe():
    """Ốp dài khe (ảnh: ốp dưới cùng): vỏ tám cạnh mỏng rỗng, đầu trước hở, ba hàng khe dài thủng mỗi bên (mặt chéo trên, mặt hông, mặt chéo dưới), lỗ tròn ở đuôi, ray trên lưng."""
    z0=-.46;P=_op_than(0,0,.255,-.255,.255,.14);x1,x2=2.946,5.36
    o=_X([(y,z+z0) for y,z in P],x1,x2,.008)
    A=[(3.42+i*.47,3.42+i*.47+.36) for i in range(4)]
    khe=[_Y(H.cham(_hcn(a,b,z0-.042,z0+.042),.022),-.5,.5) for a,b in A]
    cheo=[_xoay(_Y(H.cham(_hcn(a,b,z0-.038,z0+.038),.02) if tren else _hcn(a,b,z0-.036,z0+.036),*y),q,'X',(0,0,z0)) for q,y,tren in((-45,(-.5,-.1),1),(45,(.1,.5),1),(45,(-.5,-.1),0),(-45,(.1,.5),0)) for a,b in A]
    ray=_X([(-.105,z0+.22),(.105,z0+.22),(.105,z0+.285),(-.105,z0+.285)],2.98,x2-.02)
    o=H.tru(H.gop(o,ray),_X([(y,z+z0) for y,z in H._thu(P,.035)],x1-.1,x2+.1),*khe,*cheo,_ngang(3.11,z0,.045,-.5,.5,8))
    _dua(o,'R_ray');them(_cao(_rang_ray(2.99,5.33,17,z0+.285,.105)),'R_ray')
# ---- dây đạn: dựng theo tọa độ súng lúc lắp, rồi đưa về khung Mount_Mag ----
def _luoi_gai():
    """Lưỡi gài cắm vào miệng ổ băng (trong khung ổ), dựng theo tọa độ súng."""
    r=KHOP['dan']['rong'];o=H.hop(-r[0]+.02,r[0]-.02,-r[1]+.02,r[1]-.02,-.07,.06,.008);o.data.transform(Matrix.Diagonal((1,1,1/K_CAO,1))@M_DAN);return o
def dan_hop():
    """Hộp nhựa đựng dây đạn (ảnh: hộp xanh): mỏng theo chiều dọc súng, rộng ngang, vai phải vát lớn, đáy bo; nắp đen có gờ và khối cài ở miệng bên trái."""
    zt=-.52;zb=-1.84;a,b=-.56,.94;x1,x2=1.98,2.68
    s=[(a,zb+.09),(a,zt-.46),(a+.43,zt),(b-.05,zt),(b,zt-.05),(b,zb+.14),(b-.05,zb+.04),(b-.14,zb),(a+.09,zb),(a+.025,zb+.025)]
    co=lambda d:H._thu(s,d)
    o=H.loft([(x1,co(.04)),(x1+.012,co(.012)),(x1+.04,s),(x2-.04,s),(x2-.012,co(.012)),(x2,co(.04))])
    go=[_Y(_hcn(2.06,2.42,zt-.03,zt+.05,.012),-.06,.03,.008),_Y(H.cham([(2.50,zt-.10),(2.62,zt-.10),(2.62,zt+.045),(2.50,zt+.045)],.02),.80,.90,.01)]        # khối cài
    nap=_Z([(2.10,.06),(2.56,.06),(2.56,.76),(2.10,.76)],zt-.02,zt+.035,.008)
    vien=[_Z(_hcn(2.075,2.125,.05,.60),zt-.02,zt+.075,.006),_Y(H.cham(_hcn(2.06,2.60,zt+.02,zt+.13),.02),.68,.76,.008),_X(_op_than(0,0,zt+.02,zt-.05,.05,.015),2.58,2.67)]
    _dua(H.gop(o,*go),'R_hop');_dua(H.gop(nap,*vien[:2],_luoi_gai()),'R_nap_den')
def dan_tui():
    """Túi vải đựng dây đạn (ảnh: túi giữa): thân vải phồng gấp nếp, đai miệng có khuy, nắp đen, hai quai dựng trên nắp, dây dọc giữa mặt phải, túi con ở mặt trước."""
    yc=.05;zt=-.56;zb=-1.84;x0=2.36
    def V(kx,ky,z,g=0,k=0):                                                                                                      # một vòng ngang: mỗi mặt ba điểm giữa, lệch ra vào xen kẽ thành nếp gấp
        c=.07;X_,Y_=.52*kx,.36*ky;G=(1,-.6,.8,-1,.5,-.3,.9,-.8,.4,-1,.7,-.5);h=lambda i:g*G[(i+k*5)%12];P=[]
        for n,(ax,ay,bx,by,nx,ny) in enumerate(((-X_+c,-Y_,X_-c,-Y_,0,-1),(X_,-Y_+c,X_,Y_-c,1,0),(X_-c,Y_,-X_+c,Y_,0,1),(-X_,Y_-c,-X_,-Y_+c,-1,0))):
            P+=[(ax,ay)]+[(ax+(bx-ax)*t+nx*h(n*3+m),ay+(by-ay)*t+ny*h(n*3+m)) for m,t in enumerate((.25,.5,.75) if g else ())]+[(bx,by)]
        return [Vector((x0+x,yc+y,z)) for x,y in P]
    o=_vong([V(.92,.90,zb,1e-4),V(.98,.97,zb+.06,.012,1),V(1.01,1.02,zb+.28,.024,2),V(.985,.985,zb+.50,.024,3),V(1.01,1.01,zb+.72,.022,4),V(.99,.99,zb+.90,.012,5),V(.98,.98,zt-.14,1e-4)])
    dai=_vong([V(1.0,1.0,zt-.33),V(1.02,1.03,zt-.31),V(1.02,1.03,zt-.14),V(1.0,1.0,zt-.12)])
    nap=_vong([V(.98,.97,zt-.14),V(1.0,1.0,zt-.10),V(1.0,1.0,zt-.04),V(.92,.88,zt)])
    quai=[H.tru(_X(H.cham([(y-.035,zt-.02),(y+.035,zt-.02),(y+.035,zt+.11),(y-.035,zt+.11)],.015),x0-.33,x0+.33),_X([(y-.015,zt+.01),(y+.015,zt+.01),(y+.015,zt+.09),(y-.015,zt+.09)],1,4)) for y in(yc-.17,yc+.17)]
    day=_Y([(x0-.13,zb+.03),(x0+.12,zb+.03),(x0+.12,zt-.32),(x0-.13,zt-.32)],yc-.415,yc-.33,.008)
    tui=_X(H.cham([(yc-.20,zb+.14),(yc+.24,zb+.14),(yc+.24,zt-.50),(yc-.20,zt-.50)],.03),x0+.463,x0+.60,.012)
    nt=H.loft([(x0+.463,[(yc-.24,zt-.66),(yc+.28,zt-.66),(yc+.28,zt-.42),(yc-.24,zt-.42)]),(x0+.615,[(yc-.24,zt-.69),(yc+.28,zt-.69),(yc+.28,zt-.50),(yc-.24,zt-.50)]),(x0+.65,[(yc-.23,zt-.69),(yc+.27,zt-.69),(yc+.27,zt-.62),(yc-.23,zt-.62)])])
    khuy=[_ngang(x,zt-.22,.035,yc-.40,yc-.35,8) for x in(x0-.36,x0+.33)]+[_ong(x0+.50,x0+.555,.035,yc+y,zt-.22,8) for y in(-.22,.22)]
    _dua(H.gop(o,dai,*quai,day,tui,nt),'R_vai',.8);_dua(H.gop(nap,_luoi_gai()),'R_nap_den');_dua(H.gop(*khuy),'R_bang')
def dan_bang():
    """Băng đạn rời dáng riêng: to và dài hơn bản đọc từ ảnh, cong đều một cung tròn; phần cắm ổ giữ cỡ chuẩn, ngoài ổ loe ra có vai chặn, ô lõm giữa các gân ngang, sống trước, đế loe."""
    Rk=4.6;ts=[i*.36/8 for i in range(9)]
    def D(t,u,y): return Vector((Rk-(Rk-u)*math.cos(t),y,-.09-(Rk-u)*math.sin(t)))                                                 # u: từ trục giữa ra trước (+)
    def V(t,a,b,w,c=.035): return [D(t,a,-w+c),D(t,a+c,-w),D(t,b-c,-w),D(t,b,-w+c),D(t,b,w-c),D(t,b-c,w),D(t,a+c,w),D(t,a,w-c)]
    dung=lambda z,a,b,w,c=.02:[Vector((x,y,z)) for x,y in((a,-w+c),(a+c,-w),(b-c,-w),(b,-w+c),(b,w-c),(b-c,w),(a+c,w),(a,w-c))]
    o=_vong([V(t,-.318,.318,.135) for t in ts[::-1]]+[dung(-.055,-.305,.305,.122),dung(-.045,-.283,.283,.105),dung(.272,-.283,.283,.105)])
    lom=[]
    for q in(-1,1):
        for i in range(6):
            t1=.018+i*.052;t2=t1+.040
            for a,b in((-.235,-.03),(.03,.235)):
                X=[D(t1,a,0),D(t1,b,0),D(t2,b,0),D(t2,a,0)];lom.append(_Y([(v.x,v.z) for v in X],*sorted((q*.113,q*.3))))         # ô lõm hai hàng
    o=H.tru(o,*lom)
    te=.36;d=lambda t,u:(D(t,u,0).x,D(t,u,0).z)
    song=_Y([d(.02,.30),d(.02,.335),d(.12,.345),d(.24,.345),d(.34,.345),d(.34,.30),d(.24,.30),d(.12,.30)],-.05,.05,.01)            # sống trước
    de=_Y([d(te-.012,-.345),d(te-.012,.36),d(te+.012,.385),d(te+.028,.36),d(te+.028,-.32),d(te+.012,-.36)],-.158,.158,.02)          # đế loe
    o=H.gop(o,song,de)
    o=H.tru(o,H.hop(-.253,.255,-.076,.076,.182,.6))
    o=H.gop(o,*[H.dun([(q*.105,.23),(q*.105,.272),(q*.072,.302),(q*.052,.302),(q*.078,.23)],-.277,.017,'x') for q in(-1,1)])
    _dua(o,'R_bang',kieu='');_dua(H.tien([(0,.044),(.008,.048),(.30,.047),(.345,.032),(.40,.031),(.445,.026),(.49,.010)],(-.244,0,.252),n=8),'R_dong',kieu='')
O_OP=(2.95,0,-.42*K_CAO)
PK=dict(dau=dict(rieng=dau_rieng),
        dan=dict(hop=_quanh(M_DAN,dan_hop),tui=_quanh(M_DAN,dan_tui),bang=dan_bang),
        bang={k:_quanh(M_ST,f) for k,f in dict(co_dinh=bang_co_dinh,rut=bang_rut,ong=bang_ong).items()},
        op={k:_quanh(O_OP,f) for k,f in dict(ray_duoi=op_ray_duoi,nhua=op_nhua,lo=op_lo,khe=op_khe).items()})
# ---------------- bản nét: lấy đúng lưới bản nhẹ, bo mép 0,6 mm rồi thêm chi tiết mảnh. Chỉ để in, không vào game ----------------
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
    P=[(a,b*K_CAO) for a,b in P];return X.dun(LineString(P).buffer(max(w,.0105)/2,quad_segs=4),y1,y2,'y',.001)
def _vien(x,z,r,y,w=.011,q=-1):
    """Rãnh tròn quanh một chốt hay ốc trên hông."""
    z*=K_CAO;return X.dun(X.tron(x,z,r+max(w,.0105)/2).difference(X.tron(x,z,r-max(w,.0105)/2)),q*y,q*(y+.1),'y',.001)
def _nham(vung,y,buoc=.034):
    """Vân nhám: hạt tối nhỏ xếp chéo trong một vùng (x,z), ở hai hông chỗ |y| lớn hơn y, có đường viền."""
    vung=[(a,b*K_CAO) for a,b in vung];E=X._canh(X.pg(vung));k=2*math.pi/buoc;b=np.array(vung)
    def f(x,yy,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];hat=(.5-np.sin((x+z)*k*.7)*np.sin((x-z)*k*.7))*.012
        return np.maximum(np.minimum(np.maximum(d+.012,hat),np.abs(d)-.005),y-np.abs(yy)).astype(np.float32)
    return X.S(f,(b[:,0].min(),-.3,b[:,1].min()),(b[:,0].max(),.3,b[:,1].max()))
_ven=lambda P:list(P)+[P[0]]
NET=dict(
 than_may=_net('than_may',[_vach([(.37,.355),(.37,-.47)],-.6,-.33,.012),_vach([(.37,.355),(.37,-.47)],.33,.6,.012),]+[_vien(x,z,.036,.375) for x,z in((.04,.22),(.16,-.33),(.20,.0))]+[_vien(2.8,.21,.036,.315),_vien(.95,-.46,.036,.255)]
   +[_vach([(x,-.47),(x,-.40)],-.6,-.24,.008) for x in(.55,1.95)]),
 nap_nap=_net('nap_nap',[_vach([(.43,.31),(2.62,.31)],-.6,-.33,.009),_vach([(.86,.17),(1.62,.17),(1.97,.25),(1.92,.33),(.86,.33)],-.6,-.368,.008),_vach([(2.62,.29),(2.62,.37)],-.6,.6,.008)]),
 tay_cam=_net('tay_cam',[_nham([(.60,-.62),(1.04,-.62),(1.0,-.92),(.48,-.92)],.10,.032)]),
 nong=_net('nong',[_khac(x,r*K_CAO) for x,r in((5.62,.155),(6.40,.096))]),
 bang_co_dinh=_net('pk_bang_co_dinh',P=M_ST),
 dan_hop=_net('pk_dan_hop'),
 dau_rieng=_net('pk_dau_rieng',[_khac(x,.12) for x in(.05,.10)]))
CAU_HINH={'mac_dinh':[],'ho_tro':['bang_rut','op_lo','dan_tui','kinh_holo','dau_ham_giat'],
          'tam_xa':['bang_ong','op_khe','dan_bang','kinh_hai_nac','dau_giam_thanh'],'kinh_4x':['kinh_lang_kinh']}
THAO=dict(nap_nap=(0,0,.7),thuoc_sau=(0,0,1.1),thuoc_sau_gap=(0,0,1.1),quai_gap=(1.2,0,1.0),tay_keo=(0,-.6,0),tay_cam=(0,0,-.9),co=(0,0,-.6),nong=(1.6,0,0),quai_xach=(1.2,0,1.0),ong_hoi=(.9,0,-.9),
          de_day=(0,.8,0),vien_dan=(0,.8,0),mang_day=(0,.55,0),khay_nap=(0,0,.35),vong_co=(0,0,-.6),bang=(-1.6,0,0),op=(0,0,-1.4),dan=(0,0,-1.8),kinh=(0,0,1.0),dau=(2.6,0,0))
_NAP=dict(tam=(2.75,0,.42*K_CAO),truc=(0,1,0),xoay=82)                                                    # bản lề trước của nắp nạp; thước ngắm và kính nằm trên nắp nên đi theo
MO=dict(tay_keo=(-.80,0,0),khoa_nong=(-.80,0,0),dan=(0,0,-.9),nap_nap=_NAP,thuoc_sau=_NAP,thuoc_sau_gap=_NAP,co=dict(tam=(1.31,0,-.56*K_CAO),truc=(0,1,0),xoay=14))   # tay kéo và khóa nòng lùi hết cỡ, hộp tháo xuống, nắp mở, cò bóp
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 20 độ (đo từ vòng tròn miệng giảm thanh trên 11 ảnh cùng loạt), gần như chiếu song song; góc xoay thừa 0,25 độ.
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=20,xa=100.0,nhin=(3.9,0,0),a=(7.8,0,0),b=(0,0,0),pa=(991,455),pb=(487,337.6),luoi=(-.2,8,-2,1.2),
             den=((3.9,0,0),10.4),vung_than=(450,280,1000,500))
_c=lambda x,y,z:(x,y,z*K_CAO)
# điểm trên món khi lắp, và điểm ảnh của cùng điểm đó ở chỗ món được bày trong ảnh mẫu; ray dưới ngắn để cuối: nằm đúng chỗ trên thân như ảnh
BAY={'bang_co_dinh':(_c(-1.40,0,-.30),(256.2, 184.3)),'bang_rut':(_c(-1.40,0,-.10),(181.7, 293.3)),'bang_ong':(_c(-1.25,0,-.33),(135.2, 432.6)),
     'op_nhua':(_c(4.20,0,-.45),(984.5, 182.6)),'op_lo':(_c(4.25,0,-.46),(946.2, 251.1)),'op_khe':(_c(4.475,0,-.46),(920.0, 323.4)),
     'dan_hop':(_c(2.68,-.56,-1.84),(226.5,626)),'dan_tui':(_c(2.36,.05,-1.82),(400,662)),'dan_bang':(tuple(M_DAN@Vector((-.29,0,.30))),(467,547))}
def _bay():
    import may_anh;M=may_anh.cua(__import__(__name__));return {k:(P,tuple(round(float(v),1) for v in M.chieu(P))) for k,P in dict(dau_rieng=(7.5,0,0),op_ray_duoi=_c(3.65,0,-.42)).items()}
try: BAY.update(_bay())
except ImportError: pass

"""Khẩu 19: M249 (tên làm việc; tên trong game đặt sau). Súng máy một nòng, dây đạn trong hộp treo dưới thân, nòng 465 mm.
Lượt 3 (26/12/2026): dựng lại toàn bộ hình kiểu mặt vát bằng khối nhẹ (khoi_nhe), theo chuẩn khớp (khop.py); chi tiết mảnh in từ bản nét (NET).
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/19-m249.png): ảnh được nắn thẳng về mặt phẳng hông
súng (y = 0 và y = -0,35) rồi đọc bằng lưới 10 mm. Góc máy 38/17 độ kiểm bằng sáu mốc (goc_may.py kiem).
x = 0 gần mặt sau thân máy (mặt sau nghiêng, cắt trục nòng ở x = -0,01), z = 0 là trục nòng; miệng nòng ở x = 7,25, chụp lửa gốc tới 7,83.
1 = 100 mm. Súng thật cùng loại: dài cả báng cố định khoảng 1.040 mm. Bề dày ngang (trục y) là số ước theo súng thật.
Bộ phận gốc: than_may, nap_nap (nắp nạp, mở lên quanh bản lề trước), thuoc_sau (thước ngắm sau, gập khi lắp kính), tay_keo, tay_cam, co,
nong, ong_hoi, quai_xach (đứng như ảnh; khi lắp kính thay bằng quai_gap, tay quai xoay nằm dọc hông phải), thuoc_sau_gap (thước gập khi có kính), chan_de, chan_trai, chan_phai (chân chống gập liền thân,
loại thứ nhất trong ảnh), de_day (máng dẫn dây đạn bên trái, chỉ có khi lắp hộp hay túi dây đạn).
Chỗ gắn: Mount_Optic (ray trên nắp nạp), Mount_Muzzle, Mount_Mag (miệng ổ băng đạn bên trái, chếch 30 độ), Mount_Stock (mặt sau thân),
Mount_Handguard (mặt trước khối dưới thân, chỗ gắn riêng của khẩu ở CHO_THEM). Mọi phụ kiện dựng quanh gốc = điểm gắn.
Kính, đầu nòng: bộ dùng chung, chỉ ghi tên ở LAP_DUOC; chụp lửa gốc (dau_rieng) là món đầu nòng mặc định. Nhóm gắn dưới nòng: không làm.

Phụ kiện trong ảnh mẫu, theo thứ tự ảnh: báng cố định, báng rút hai thanh, báng ống; ốp nhựa, ốp bốn ray có lỗ, ốp khe dài;
hộp dây đạn, túi dây đạn, băng đạn rời. Ray dưới ngắn (ốp mặc định) là phần dưới nòng của thân trong ảnh mẫu.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục y) là số ước theo súng thật; ảnh ba phần tư không đo được.
- Ổ băng đạn ở hông trái dưới thân, chếch 30 độ (súng thật gần 45 độ; ở 45 độ băng trông như chọc ra ngoài).
  Hộp và túi dây đạn treo dưới thân, gài lưỡi vào ổ đó: thân hộp vượt mặt phẳng ổ chếch nên kiem_khop báo CHO (KIEM_KHOP_CHO).
- Khay nạp dưới nắp không dựng chi tiết; dây đạn chỉ có sáu viên đi lên máng trái.
- Chân chống: ảnh mẫu không lắp nó trên thân; chỗ kẹp trên ống hơi chọn theo súng thật. Ảnh mở chỉ bung chân xuống, không xòe.
- Quai xách có hai tư thế dựng sẵn (đứng, gập dọc hông phải khi có kính); thước ngắm sau gập khi có kính. Không phải chi tiết động trong MO.
- Rãnh, đường ghép, vân nhám mảnh là màu in lên mặt, không có bề sâu; soi sát thì phẳng."""
from kit import *
import math,os
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X      # bản nhẹ (lưới vào game) và bản nét (chỉ để in chi tiết)
from mathutils import Matrix,Vector
TEN_KHAU='Súng máy dây đạn (M249)';DAI=10.4
LOP='truong'                                   # đạn súng trường: cổ nòng bán kính 9,5 mm, giảm thanh cỡ súng trường
# Ổ khớp riêng của khẩu. dan: lòng ổ 62 x 22 mm, sâu 30 mm tính dọc trục ổ chếch. bang: mặt sau thân nghiêng, báng ôm cả mặt (rộng 104 x 72 mm),
# phần trước gốc tới 21 mm (đáy mặt nghiêng lùi ra trước).
KHOP=dict(dan=dict(sau=.30,rong=(.31,.11)),bang=dict(sau=.21,rong=(.56,.37)))
GOC_DAN=30                                     # ổ băng đạn chếch 30 độ quanh trục x, miệng hướng xuống và sang trái
O_DAN=(2.3,.33,-.52)
_od=(0,math.sin(math.radians(GOC_DAN)),-math.cos(math.radians(GOC_DAN)))
DIEM={'Mount_Optic':(1.85,0,.49),'Mount_Muzzle':(7.25,0,0),'Mount_Mag':(O_DAN,_od,(1,0,0)),'Mount_Stock':(-.065,0,0),
      'Mount_Handguard':((2.95,0,-.42),(1,0,0),(0,0,1)),
      'Grip':(.75,0,-1.0),'SupportHand':(4.0,0,-.45),'MuzzlePoint':(7.83,0,0),'EjectPoint':(2.3,0,-.5),'AimPoint':(.45,0,.62)}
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
VAT_LIEU_RIENG={'R_than':dict(ten='Receiver Black Steel',kieu='thep',mau='71757A'),'R_nap':dict(ten='Feed Cover Steel',kieu='thep',mau='7A7E82'),
 'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='787C80'),'R_den':dict(ten='Dark Polymer',kieu='nhua',mau='46484B'),'R_op':dict(ten='Handguard Polymer',kieu='nhua',mau='404244'),'R_ray':dict(ten='Dark Anodized Rail',kieu='thep',mau='474A4D'),
 'R_hop':dict(ten='Olive Drab Polymer',kieu='nhua',mau='526556'),'R_vai':dict(ten='Olive Canvas',kieu='nhua',mau='76804F'),'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='6E7276'),
 'R_dong':dict(ten='Pale Brass',kieu='thep',mau='B39A68'),'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='141516')}

# ---------------- phép dựng nhỏ của tệp này ----------------
def _Y(P,y1,y2,vat=0): return H.dun(P,y1,y2,'y',vat)          # hình (x,z) ép dọc y
def _X(P,x1,x2,vat=0): return H.dun(P,x1,x2,'x',vat)          # hình (y,z) ép dọc x
def _Z(P,z1,z2,vat=0): return H.dun(P,z1,z2,'z',vat)          # hình (x,y) ép dọc z
def _hcn(x1,x2,z1,z2,c=0,goc=None): P=[(x1,z1),(x2,z1),(x2,z2),(x1,z2)];return H.cham(P,c,goc) if c else P
def _dua(o,m,goc=1.5): H.don(o,.0015,goc);return them(o,m)
def _ong(x1,x2,r,y=0,z=0,n=10): return H.tien([(x1,r),(x2,r)],(0,y,z),n=n)
def _ngang(x,z,r,y1,y2,n=8): return H.tien([(y1,r),(y2,r)],(x,0,z),'y',n)       # trụ ngang (chốt, ốc), dọc y từ y1 tới y2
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
XS=lambda z:-.065-.36*z                         # mặt sau thân nghiêng: x theo z
def _than_may(co):
    o=_Y([(.34,.29),(2.95,.29),(2.95,-.41),(1.95,-.41),(1.90,-.47),(.34,-.47)],-.33,.33,.025)
    tam_=_Y([(XS(.32),.32),(XS(.32)+.05,.355),(.37,.355),(.37,-.47),(.62,-.47),(.62,-.58),(.55,-.60),(.28,-.55),(XS(-.52),-.52)],-.36,.36,.02)          # nắp đuôi, mặt sau nghiêng
    truoc=_Y([(2.9,.30),(3.0,.30),(3.03,.19),(3.24,.19),(3.24,-.36),(2.9,-.36)],-.30,.30,.018)                                   # khối nòng trước
    vai=H.tien([(3.14,.205),(3.42,.205),(3.45,.175)],n=12)                                                                        # đai ốc nòng
    bang=[_Y([(.42,.03),(2.62,.03),(2.66,.07),(2.66,.10),(2.62,.135),(.42,.135)],-.348,-.30,.008)]                                # gờ dọc hông phải
    duoi=_Y([(.55,-.40),(1.95,-.40),(1.95,-.53),(.55,-.53)],-.24,.24,.015)                                                        # khối cò
    tai=_Y([(1.56,-.40),(1.86,-.40),(1.86,-.60),(1.82,-.64),(1.60,-.64),(1.56,-.60)],-.20,.20,.012)                              # khối trước vòng cò, có lỗ chốt
    rao=_Y([(2.02,-.12),(2.95,-.12),(2.95,-.30),(2.02,-.30)],-.355,-.30,.01)                                                       # khung rãnh tay kéo
    ong_dan=H.dun(H.cham([(-.35,0),(.35,0),(.35,.36),(-.35,.36)],.03),-.15,.15,'y',.012) if 0 else None
    # ổ băng đạn bên trái: vỏ ổ dựng quanh miệng ổ rồi xoay về chỗ, lòng ổ khoét thật đúng KHOP
    r=KHOP['dan']['rong'];vo=H.hop(-r[0]-.045,r[0]+.045,-r[1]-.04,r[1]+.04,-.004,.36,.012);vo.data.transform(M_DAN)
    long_=H.hop(-r[0],r[0],-r[1],r[1],-.3,KHOP['dan']['sau']);long_.data.transform(M_DAN)
    o=H.gop(o,tam_,truoc,vai,*bang,duoi,tai,rao,vo)
    o=H.tru(o,_Y(_hcn(2.06,2.91,-.26,-.16,.02),-.6,-.325),long_,_Y(_hcn(.52,1.50,-.36,-.16,.03),-.6,-.318))                      # rãnh tay kéo, lòng ổ băng, ô lõm hông dưới
    o=H.tru(o,_ngang(1.74,-.54,.035,-.3,.3,8))                                                    # khe giữa hai tai
    vong_=H.tien([(-.12,.075),(-.06,.075)],(.0,0,0),'y',8)
    khoen=_Y([(XS(.36)-.12,.27),(XS(.30)+.02,.27),(XS(.36)+.02,.36),(XS(.36)-.10,.38),(XS(.36)-.15,.33)],-.04,.04,.01)          # khoen dây đeo ở góc trên mặt sau
    khoen=H.tru(khoen,_Y(_hcn(XS(.36)-.10,XS(.36)-.04,.30,.345,.01),-.2,.2))
    oc=[_ngang(x,z,.032,-q,q,6) for x,z,q in((.04,.22,.375),(.16,-.33,.375),(.20,.0,.375),(.95,-.46,.255),(2.8,.21,.315))]
    o=H.gop(o,khoen,*oc)
    return o
def _nap_nap():
    s=lambda d:[(-.24+d,.42-d*.5),(.24-d,.42-d*.5),(.33-d,.36),(.335-d,.285),(-.335+d,.285),(-.33+d,.36)]
    o=H.loft([(.40,s(.03)),(.43,s(0)),(2.70,s(0)),(2.72,s(.02))])
    o=H.gop(o,_Y([(2.62,.29),(2.98,.29),(2.98,.34),(2.94,.37),(2.62,.37)],-.31,.31,.015))                                       # khối trước nắp, thấp hơn ray
    can=_Y([(.86,.17),(1.62,.17),(1.97,.25),(1.92,.33),(.86,.33)],-.37,-.32,.01)                                                # tấm then nắp, mũi nhọn về trước
    num=[_ngang(x,.255,.038,-.40,-.34,8) for x in(1.06,1.62)]+[_ngang(1.06,.255,.02,-.43,-.39,6)]
    cua=_Y([(2.32,.04),(2.62,.04),(2.62,.30),(2.32,.30)],-.37,-.25,.012)                                                         # khung cửa khay nạp bên phải
    o=H.gop(o,can,*num,cua);o=H.tru(o,_Y(_hcn(2.36,2.58,.10,.22,.015),-.6,-.335))
    return o
def _thuoc_sau(gap):
    """Thước ngắm sau: đế trên nắp nạp, hai cánh che hai bên có lỗ to, lá ngắm giữa có lỗ bầu dục. Có kính thì lá gập nằm, cánh thấp."""
    de=_Y([(.05,.40),(.80,.40),(.80,.46),(.74,.48),(.10,.48),(.05,.45)],-.18,.18,.012)
    if gap:
        return H.gop(de,*[_Y([(.10,.44),(.70,.44),(.66,.52),(.14,.52)],q*.11,q*.17,.01) for q in(-1,1)],_Y([(.22,.46),(.82,.46),(.82,.52),(.22,.52)],-.045,.045,.01))
    canh=[H.tru(_Y([(.10,.40),(.09,.56),(.18,.645),(.48,.70),(.74,.47),(.74,.40)],q*.11,q*.17,.012),H.tien([(-.3,.065),(.3,.065)],(.30,0,.55),'y',8)) for q in(-1,1)]
    oc=[_ngang(x,z,.024,-.185,.185,6) for x,z in((.16,.56),(.56,.56))]
    la=H.tru(_Y([(.24,.46),(.25,.64),(.375,.71),(.80,.57),(.78,.46)],-.045,.045,.012),_Y(H.cham([(.33,.57),(.47,.60),(.47,.66),(.33,.63)],.025),-.2,.2))
    return H.gop(de,*canh,*oc,la)
def _tay_keo():
    o=_Y(_hcn(2.08,2.89,-.245,-.175,.015),-.36,-.30,.008)                                                                        # thanh trượt trong rãnh
    can=_tru((2.32,-.40,-.205),(2.82,-.47,-.205),.072,4)                                                                         # ống vuông chĩa về trước
    _xoay(can,45,'X',(0,0,0)) if 0 else None
    goc=_Y(_hcn(2.25,2.42,-.27,-.14,.02),-.43,-.33,.01)
    return H.tru(H.gop(o,can,goc),_tru((2.79,-.465,-.205),(2.86,-.475,-.205),.045,4))
CAM=[((.57,-.52),(1.11,-.52),.135),((.57,-.75),(1.07,-.75),.14),((.38,-1.05),(.93,-1.08),.145),((.22,-1.35),(.81,-1.42),.145),((.06,-1.62),(.71,-1.72),.14),((.0,-1.70),(.67,-1.79),.12)]
def _tay_cam():
    R=[]
    for (a,za),(b,zb),w in CAM:
        P=lambda t,y:(a+(b-a)*t,y,za+(zb-za)*t);d=b-a;u,v,k=.07/d,.09/d,.55*w
        R.append([P(0,-k),P(u,-w),P(1-v,-w),P(1,-k*.8),P(1,k*.8),P(1-v,w),P(u,w),P(0,k)])
    o=_vong(R)
    ranh=[_Y([(.60-i*.045,-.98-i*.085),(1.2,-1.0-i*.085),(1.2,-1.018-i*.085),(.60-i*.045,-.998-i*.085)],-.5,.5) for i in range(8)]
    ranh=[H.tru(r,_Y([(-1,-3),(2,-3),(2,3),(-1,3)],-.128,.128)) for r in ranh]                                                 # rãnh ngón chỉ ăn vào hai má
    return H.tru(o,*ranh)
def _co():
    vong_=_Y([(1.05,-.50),(1.15,-.50),(1.15,-.975),(1.60,-.975),(1.60,-.60),(1.70,-.60),(1.70,-1.03),(1.65,-1.075),(1.10,-1.075),(1.05,-1.03)],-.045,.045,.008)
    cs=_Y([(1.22,-.55),(1.34,-.55),(1.35,-.68),(1.33,-.80),(1.27,-.90),(1.24,-.88),(1.25,-.74),(1.22,-.62)],-.04,.04,.008)
    return H.gop(vong_,cs)
def _nong():
    o=H.tien([(3.40,.165),(3.46,.135),(4.98,.130),(5.0,.122),(5.03,.13),(5.25,.13),(5.27,.155),(5.96,.155),(5.99,.105),(6.05,.098),(6.86,.093),(6.88,.086),(6.91,.093),(7.08,.090)],n=12)
    co_=H.tien([(7.08,.095),(7.25,.095)],n=12)                                                                                    # cổ nòng chuẩn (khop.CO_NONG['truong'])
    dau=_Y([(5.74,.12),(5.77,.40),(5.81,.47),(5.95,.47),(5.99,.40),(5.99,.12)],-.05,.05,.01)                                    # đầu ruồi
    vong_=H.tien([(-.05,.09),(.05,.09)],(5.90,0,.51),'y',10)
    o=H.gop(o,co_,dau,vong_,_ngang(5.62,.12,.025,-.17,-.14,6))
    return H.tru(o,H.tien([(-.2,.045),(.2,.045)],(5.90,0,.51),'y',8),H.tien([(-.2,.028),(.2,.028)],(5.86,0,.30),'y',6),H.tien([(7.15,.05),(7.4,.05)],n=8))
def _ong_hoi():
    tam_=_Y([(3.22,-.06),(5.25,-.06),(5.30,-.12),(5.30,-.33),(3.22,-.33)],-.17,.17,.014)                                        # tấm dưới nòng, ôm ống hơi
    tam_=H.tru(tam_,*[_ngang(x,z,.04,-.4,.4,8) for x,z in((4.26,-.16),(4.92,-.15),(4.74,-.27))])
    xl=H.tien([(5.2,.13),(5.55,.13),(5.57,.155),(5.95,.155),(5.97,.13),(6.21,.13),(6.24,.11)],(0,0,-.34),n=12)                 # xi lanh hơi và nút
    vai=H.tien([(5.57,.165),(5.62,.165)],(0,0,-.34),n=12)
    return H.tru(H.gop(tam_,xl,vai),H.tien([(6.17,.05),(6.3,.05)],(0,0,-.34),n=8))
TRUC_QUAI=(0,-.22,.30)                         # trục xoay của quai xách (dọc x, bên phải khối nòng)
def _quai(gap):
    """Quai xách: vòng ôm nòng, giá và ống trục bên phải; tay quai (thanh ngang, cột đứng, tay nắm ngả về sau). Có kính: tay quai xoay 150 độ, nằm dọc hông phải."""
    vong_=H.tien([(3.28,.215),(3.50,.215)],n=12)
    gia=_Y([(3.28,.05),(3.46,.05),(3.46,.30),(3.28,.30)],-.24,-.06,.01)
    truc=H.tien([(2.92,.062),(3.32,.062)],(0,TRUC_QUAI[1],TRUC_QUAI[2]),n=8)
    num=_ngang(3.0,TRUC_QUAI[2],.045,-.32,-.26,8)
    tay=[_tru((3.30,-.22,.30),(3.95,-.22,.30),.045,6),_tru((3.93,-.22,.28),(3.93,-.22,.74),.048,6),_tru((3.95,-.22,.72),(3.84,-.22,.79),.048,6)]
    nam=H.tien([(0,.085),(.03,.10),(.90,.10),(.93,.085)],n=8);nam.data.transform(Matrix.Translation((3.89,-.22,.77))@Matrix.Rotation(math.radians(180+15.5),4,'Y'))
    tay=H.gop(*tay,nam)
    if gap: _xoay(tay,150,'X',TRUC_QUAI)
    return H.gop(vong_,gia,truc,num,tay)
def _chan(mo):
    """Chân chống gập liền thân: đế kẹp xi lanh hơi, hai chân rời quay quanh chốt H."""
    de=H.gop(H.tien([(5.64,.20),(5.80,.20)],(0,0,-.35),n=12),_Y(_hcn(5.64,5.80,-.70,-.40,.02),-.13,.13,.012))
    return de
H_CHAN=(5.72,0,-.66);L_CHAN=1.6
def _mot_chan(q,mo):
    a=Vector(H_CHAN)+Vector((0,q*.10,0));xe=math.radians(25 if mo else 3)
    b=a+Vector((0,q*math.sin(xe),-math.cos(xe)))*L_CHAN
    o=H.gop(_tru(a,b,.048,6),_tru(a,a+(b-a)*.5,.068,6),_tru(a-Vector((0,q*.04,0)),a+Vector((0,q*.04,0)),.06,8),H.hop(b.x-.16,b.x+.16,b.y-.06,b.y+.06,b.z-.05,b.z+.03,.01))
    if not mo: _xoay(o,-90,'Y',H_CHAN)                                                                                          # gập về trước dọc nòng
    return o
import sys
SO=len(sys.argv)>2 and sys.argv[2]=='so' and os.path.basename(sys.argv[0])=='chup.py'     # kiểu chụp so: chân chống mở, bày đúng chỗ của nó trong ảnh mẫu
def _bay_chan():
    import may_anh;M=may_anh.cua(sys.modules[__name__]);T=Matrix.Translation(Vector(M.sau(M.chieu((6.25,0,-1.12))))-Vector((5.72,0,-.35)))
    for t in('chan_de','chan_trai','chan_phai'):
        for o in PARTS[t]: o.data.transform(T)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Có kính: thước ngắm sau gập, quai xách gập dọc hông phải (khỏi che đường ngắm)."""
    gap='kinh' in co
    bo('than_may');_dua(_than_may(co),'R_than')
    bo('nap_nap');_dua(_nap_nap(),'R_nap');khop.ray(.80,2.80,.49,'R_nap')
    bo('thuoc_sau_gap' if gap else 'thuoc_sau');_dua(_thuoc_sau(gap),'R_nap')
    bo('tay_keo');_dua(_tay_keo(),'S')
    bo('tay_cam');_dua(_tay_cam(),'R_den')
    bo('co');_dua(_co(),'R_than')
    bo('nong');_dua(_nong(),'R_nong')
    bo('ong_hoi');_dua(_ong_hoi(),'R_than')
    bo('quai_gap' if gap else 'quai_xach');_dua(_quai(gap),'R_nong')
    bo('chan_de');_dua(_chan(SO),'R_than')
    for t,q in(('chan_trai',1),('chan_phai',-1)): bo(t);_dua(_mot_chan(q,SO),'R_than')
    if SO: _bay_chan()
    if co.get('dan') in('hop','tui'):                                                                                            # máng dẫn dây đạn bên trái
        bo('de_day');_dua(H.gop(_Y([(1.95,-.42),(2.62,-.42),(2.62,.10),(1.95,.10)],.33,.37,.008)),'R_than')
        for i in range(6):
            z=-.36+i*.085;_dua(H.tien([(1.98,.034),(2.30,.034),(2.40,.022),(2.46,.012)],(0,.40,z),n=6),'R_dong')
# ---------------- phụ kiện ----------------
def dau_rieng():
    """Chụp lửa gốc: ống có bốn khe dọc, trùm cổ nòng."""
    r0=khop.CO_NONG[LOP][0];o=H.tien([(-.10,.105),(-.07,.12),(.56,.12),(.58,.11)],n=12)
    k=[_xoay(H.hop(.24,.52,-.022,.022,.06,.2),a,'X',(0,0,0)) for a in(45,135,225,315)]
    _dua(H.tru(o,H.tien([(-.2,r0-khop.LAN),(0,r0-khop.LAN)],n=12),H.tien([(.30,.072),(.7,.072)],n=10),*k),'S')
def _thu(o,kx,kz,goc=(0,.40)):
    """Thu đều món đọc từ bóng dáng trên ảnh (bóng dáng dài hơn vật thật một khoảng bằng bề dày nhìn xiên) quanh điểm (x, z) ở mặt trước."""
    o.data.transform(Matrix.Translation((goc[0],0,goc[1]))@Matrix.Diagonal((kx,1,kz,1))@Matrix.Translation((-goc[0],0,-goc[1])));return o
def _cat_sau(o,lui=.004):
    """Cắt mặt trước của báng theo mặt sau nghiêng của thân, lấn vào thân `lui`."""
    return H.tru(o,_Y([(XS(1.2)+lui,1.2),(3,1.2),(3,-1.2),(XS(-1.2)+lui,-1.2)],-1,1))
def bang_co_dinh():
    """Báng cố định nhựa, đúng loại của khẩu (ảnh: báng trên cùng)."""
    T=[(-3.10,.24,-.92,.205),(-2.98,.27,-.96,.215),(-2.35,.24,-.88,.215),(-1.95,.18,-.82,.20),(-1.80,.07,-.77,.18),(-1.60,.07,-.49,.17),
       (-1.18,.11,-.38,.16),(-1.02,.15,-.34,.165),(-.88,.37,-.33,.19),(-.40,.38,-.32,.19),(.20,.38,-.33,.19)]
    o=H.loft([(x,[(-w*.55,zt),(w*.55,zt),(w,zt-.10),(w,zb+.06),(w*.8,zb),(-w*.8,zb),(-w,zb+.06),(-w,zt-.10)]) for x,zt,zb,w in T])
    de=_Y([(-3.22,.25),(-3.10,.28),(-3.08,-.95),(-3.20,-.97)],-.21,.21,.02)                                                     # đế cao su
    vong_=H.tru(_Y([(-3.06,.24),(-2.92,.27),(-2.92,.36),(-3.02,.38)],-.04,.04,.008),_Y(_hcn(-3.02,-2.95,.28,.34),-.2,.2))
    o=H.gop(o,de,vong_);o=H.tru(o,*[_Y(H.cham([(-2.62,-.20),(-2.08,-.18),(-2.08,-.62),(-2.62,-.66)],.05),q*.17,q*.4) for q in(-1,1)])     # hốc nhẹ hai má
    _dua(_cat_sau(_thu(o,.905,.87)),'R_den')
def bang_rut():
    """Báng rút hai thanh (ảnh: báng giữa)."""
    de=_Y([(-3.16,.34),(-3.04,.43),(-2.95,.38),(-2.95,-.48),(-3.04,-.56),(-3.16,-.48),(-3.10,-.25),(-3.10,.10)],-.27,.27,.03)   # đế vai, lõm giữa
    que=[_ong(-2.98,-.9,.058,0,z,8) for z in(.22,-.34)]+[_ong(-2.98,-2.70,.082,0,z,8) for z in(.22,-.34)]
    dau=_Y([(-1.12,.30),(-.70,.33),(-.35,.40),(.25,.40),(.25,-.50),(-.35,-.50),(-.70,-.44),(-1.12,-.40)],-.29,.29,.03)        # khối đầu ôm mặt sau thân
    dau=H.tru(dau,*[_Y(H.cham([(-1.0,.20),(-.48,.24),(-.48,-.10),(-1.0,-.12)],.04),q*.24,q*.5) for q in(-1,1)])
    o_=[_ong(-1.30,-.95,.115,0,z,8) for z in(.22,-.34)]+[_ngang(-.22,-.08,.05,-.33,.33,8),_ong(-1.58,-1.10,.095,0,-.06,8)]
    _dua(_cat_sau(_thu(H.gop(de,*que,dau,*o_),.9,1)),'R_den')
def bang_ong():
    """Báng ống kiểu súng trường (ảnh: báng dưới cùng)."""
    ong_=H.tien([(-1.05,.16),(-.05,.16),(-.03,.15),(.25,.15)],n=12)
    than_=_Y([(-2.18,.30),(-.78,.32),(-.44,.22),(-.44,-.20),(-1.0,-.21),(-2.12,-.13)],-.20,.20,.03)
    sau=_Y([(-2.48,.20),(-2.16,.22),(-2.08,-.12),(-1.88,-1.0),(-1.96,-1.12),(-2.34,-1.12),(-2.46,-.78)],-.22,.22,.03)
    chong=_tru((-1.95,0,-.98),(-.98,0,-.24),.07,6)
    can=_Y([(-1.85,-.42),(-1.50,-.30),(-1.47,-.36),(-1.82,-.49)],-.08,.08,.01)
    o=H.gop(ong_,than_,sau,chong,can);o=H.tru(o,*[_Y(_hcn(x-.03,x+.03,-.15,.20,.01),-.5,.5) for x in(-1.78,-1.62,-1.12,-.98)])
    _dua(_cat_sau(_thu(o,.82,.84,(0,0))),'R_den')
def op_ray_duoi():
    """Ray dưới ngắn (ốp mặc định, như thân trong ảnh mẫu): ray răng dưới khối thân, mấu tròn và khối kẹp trước."""
    o=_Y([(2.946,-.22),(4.35,-.22),(4.35,-.51),(4.30,-.56),(2.946,-.56)],-.27,.27,.02)
    r=[_X([(-.27,-.36),(-.30,-.36),(-.30,-.40),(-.27,-.40)],2.0,2.0) for _ in()]
    rang=[H.hop(3.02+i*.13,3.09+i*.13,-.30,.30,-.598,-.24) for i in range(10)]
    moc=H.tru(H.gop(H.tien([(-.21,.115),(.21,.115)],(4.62,0,-.565),'y',10),_Y([(4.35,-.30),(4.75,-.30),(4.75,-.50),(4.35,-.50)],-.15,.15,.01)),H.tien([(-.3,.05),(.3,.05)],(4.62,0,-.565),'y',8))
    kep=_Y([(4.86,-.30),(5.28,-.30),(5.28,-.52),(5.18,-.61),(4.92,-.61),(4.86,-.56)],-.13,.13,.012)
    lay=_Y([(5.02,-.55),(5.14,-.55),(5.15,-.61),(5.05,-.61)],-.03,.03,.006)
    _dua(H.gop(o,*rang,moc,kep,lay),'R_ray')
def _op_than(x1,x2,zt,zb,w,c=.08):
    P=[(-w+c,zt),(w-c,zt),(w,zt-c),(w,zb+c),(w-c,zb),(-w+c,zb),(-w,zb+c),(-w,zt-c)];return P
def op_nhua():
    """Ốp nhựa đúng loại của khẩu (ảnh: ốp trên cùng): máng chữ U ôm ống hơi dưới nòng."""
    u=[(-.27,-.19),(-.27,-.62),(-.20,-.71),(.20,-.71),(.27,-.62),(.27,-.19),(.22,-.19),(.22,-.58),(.16,-.65),(-.16,-.65),(-.22,-.58),(-.22,-.19)]
    o=H.gop(_X(u,2.946,4.80,.01),_X(_op_than(0,0,-.30,-.71,.28,.06),4.78,4.95,.012))
    tai=[_Y([(4.93,-.32),(5.15,-.32),(5.20,-.38),(5.20,-.50),(4.93,-.56)],q*.22,q*.26,.008) for q in(-1,1)]
    tai=[H.tru(t,_ngang(5.10,-.42,.035,-.4,.4,8)) for t in tai]
    gan=[_Y(_hcn(3.85,5.45,z-.012,z+.012),-.29,-.25) for z in(-.33,-.43,-.53)] if 0 else []
    vong_=H.tien([(4.90,.08),(5.02,.08)],(0,0,-.78),n=8)
    o=H.gop(o,*tai,vong_);o=H.tru(o,*[_Y(_hcn(3.20,4.60,z-.014,z+.014,.01),-.5,-.255) for z in(-.33,-.43,-.53)])            # ba rãnh dọc hông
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
    """Ốp ray bốn mặt có lỗ tròn (ảnh: ốp giữa)."""
    z0=-.46;o=_X([(y,z+z0) for y,z in _op_than(0,0,.25,-.25,.26,.09)],2.946,5.10,.01)
    lo=[_xoay(_ngang(3.32+i*.30,z0,.058,-.5,.5,6),q,'X',(0,0,z0)) for q in(-45,45) for i in range(6)]
    o=H.tru(o,*lo,_ong(5.0,5.2,.13,0,z0,8))
    _dua(o,'R_ray');them(H.gop(*[_rang_ray(3.0,5.05,10,z0+.25,.10,g) for g in(0,90,180,270)]),'R_ray')
def op_khe():
    """Ốp dài khe chữ nhật (ảnh: ốp dưới cùng)."""
    z0=-.46;o=_X([(y,z+z0) for y,z in _op_than(0,0,.25,-.25,.25,.10)],2.946,5.36,.01)
    o=H.gop(o,H.tien([(5.34,.25),(5.40,.25),(5.42,.22)],(0,0,z0),n=8))
    khe=[H.hop(3.45+i*.42,3.80+i*.42,-.5,.5,z0+dz-.035,z0+dz+.035) for i in range(4) for dz in(.085,-.085)]
    o=H.tru(o,*khe,_ong(5.25,5.5,.15,0,z0,8),_ngang(3.12,z0,.035,-.5,.5,8))
    _dua(o,'R_ray');them(_rang_ray(3.05,5.30,16,z0+.25,.10),'R_ray')
# ---- dây đạn: dựng theo tọa độ súng lúc lắp, rồi đưa về khung Mount_Mag ----
def _luoi_gai():
    """Lưỡi gài cắm vào miệng ổ băng (trong khung ổ), dựng theo tọa độ súng."""
    r=KHOP['dan']['rong'];o=H.hop(-r[0]+.02,r[0]-.02,-r[1]+.02,r[1]-.02,-.16,.06,.008);o.data.transform(M_DAN);return o
def dan_hop():
    """Hộp nhựa đựng dây đạn, treo dưới thân (ảnh: hộp xanh). Dây đạn đi lên máng trái của thân."""
    yc=.05;zt=-.465;zb=-1.92
    s=[(yc-.38,zt),(yc-.02,zt),(yc+.38,zt-.43),(yc+.38,zb+.05),(yc+.33,zb),(yc-.33,zb),(yc-.38,zb+.05)]
    nho=[(yc+(y-yc)*.86,max(min(z,zt-.04),zb+.05)) for y,z in s]
    o=H.loft([(1.72,nho),(1.80,s),(2.86,s),(2.935,nho)])
    nap=H.gop(_Z(H.cham([(1.82,yc-.36),(2.80,yc-.36),(2.80,yc-.04),(1.82,yc-.04)],.03),zt-.03,zt+.035,.01))
    kep=H.gop(_Y(_hcn(2.12,2.62,zt-.32,zt-.05,.02),yc-.43,yc-.37,.01),_Y(_hcn(2.25,2.49,zt-.40,zt-.30,.01),yc-.45,yc-.38,.008))     # kẹp nắp mặt phải
    ban=_ong(1.84,2.78,.03,yc+.36,zt-.47,8)
    o=H.gop(o,nap,kep,ban,_luoi_gai())
    _dua(o,'R_hop')
def dan_tui():
    """Túi vải đựng dây đạn, nắp cứng (ảnh: túi giữa)."""
    yc=.05;zt=-.465;zb=-1.82
    s=[(yc-.30,zt-.16),(yc+.30,zt-.16),(yc+.33,zt-.22),(yc+.32,zb+.06),(yc+.27,zb),(yc-.27,zb),(yc-.32,zb+.06),(yc-.33,zt-.22)]
    o=H.loft([(1.80,[(yc+(y-yc)*.9,max(z,zb+.04)) for y,z in s]),(1.86,s),(2.86,s),(2.92,[(yc+(y-yc)*.9,max(z,zb+.04)) for y,z in s])])
    nap=_X(H.cham([(yc-.34,zt-.22),(yc+.34,zt-.22),(yc+.34,zt+.004),(yc-.34,zt+.004)],.03),1.79,2.93,.02)
    quai=[_Y(_hcn(x-.07,x+.07,zt-.25,zt+.03,.02),yc-.37,yc+.37,.01) for x in(2.07,2.62)]
    nap_hong=_X(H.cham([(yc-.24,-1.18),(yc+.24,-1.18),(yc+.24,-.80),(yc-.24,-.80)],.03),2.84,2.935,.01)
    day=_Y(_hcn(2.12,2.26,-1.55,zt-.2,.01),yc-.36,yc-.31,.006)
    oc=[_ngang(x,zt-.30,.03,yc-.37,yc-.33,6) for x in(1.98,2.36,2.74)]
    _dua(H.gop(o,nap,*quai,nap_hong,day,*oc,_luoi_gai()),'R_vai')
def dan_bang():
    """Băng đạn rời 30 viên cắm ổ bên trái (ảnh: băng đạn đứng). Dựng thẳng trong khung ổ: phần trong ổ thẳng, cong từ miệng ổ xuống."""
    P=[(-.29,.302),(-.29,-.10),(-.28,-.55),(-.22,-1.05),(-.12,-1.50)];Q=[(.29,.302),(.29,-.15),(.31,-.55),(.37,-1.0),(.47,-1.42)]
    o=_Y(P+Q[::-1],-.105,.105,.012)
    o=H.tru(o,*[_Y([(P[i][0]+(Q[i][0]-P[i][0])*t+d,P[i][1]-(.06 if i==0 else 0)) for i in range(1,5)]+[(P[i][0]+(Q[i][0]-P[i][0])*t-d,P[i][1]) for i in range(4,0,-1)],q*.09,q*.3) for q in(-1,1) for t,d in((.30,.03),(.65,.03))])
    de=_Y([(P[-1][0]-.03,P[-1][1]+.03),(Q[-1][0]+.03,Q[-1][1]+.03),(Q[-1][0]+.04,Q[-1][1]-.04),(P[-1][0]-.01,P[-1][1]-.05)],-.12,.12,.01)
    o=H.gop(o,de);o=H.tru(o,H.hop(-.26,.26,-.075,.075,.22,.5))
    _dua(o,'R_bang');_dua(H.tien([(0,.045),(.30,.045),(.36,.03),(.44,.012)],(-.26,0,.255),n=8),'R_dong')
O_OP=(2.95,0,-.42)
PK=dict(dau=dict(rieng=dau_rieng),
        dan=dict(hop=_quanh(M_DAN,dan_hop),tui=_quanh(M_DAN,dan_tui),bang=dan_bang),
        bang={k:_quanh((-.065,0,0),f) for k,f in dict(co_dinh=bang_co_dinh,rut=bang_rut,ong=bang_ong).items()},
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
NET=dict(
 than_may=_net('than_may',[_vach(_ven(_hcn(.50,1.52,-.38,-.14)),-.6,-.31,.010),_vach([(.42,-.07),(2.95,-.07)],-.6,-.31),_vach([(.37,.355),(.37,-.47)],-.6,-.33,.012),_vach([(.37,.355),(.37,-.47)],.33,.6,.012),
   _vach([(2.02,-.29),(2.95,-.29)],-.6,-.33,.009)]+[_vien(x,z,.036,.375) for x,z in((.04,.22),(.16,-.33),(.20,.0))]+[_vien(2.8,.21,.036,.315),_vien(.95,-.46,.036,.255)]
   +[_vach([(x,-.47),(x,-.40)],-.6,-.24,.008) for x in(.55,1.95)]),
 nap_nap=_net('nap_nap',[_vach([(.43,.31),(2.62,.31)],-.6,-.33,.009),_vach([(.86,.17),(1.62,.17),(1.97,.25),(1.92,.33),(.86,.33)],-.6,-.368,.008),_vach([(2.62,.29),(2.62,.37)],-.6,.6,.008)]),
 tay_cam=_net('tay_cam',[_nham([(.60,-.62),(1.04,-.62),(1.0,-.92),(.48,-.92)],.10,.032)]),
 nong=_net('nong',[_khac(x,r) for x,r in((3.80,.135),(4.4,.132),(5.62,.155),(6.40,.096))]),
 bang_co_dinh=_net('pk_bang_co_dinh',[_vach([(-2.785,.20),(-2.785,-.75)],-.6,-.17,.010),_vach([(-2.785,.20),(-2.785,-.75)],.17,.6,.010)],P=(-.065,0,0)),
 dan_hop=_net('pk_dan_hop'),
 dau_rieng=_net('pk_dau_rieng',[_khac(x,.12) for x in(.05,.10)]))
CAU_HINH={'mac_dinh':[],'ho_tro':['bang_rut','op_lo','dan_tui','kinh_holo','dau_ham_giat'],
          'tam_xa':['bang_ong','op_khe','dan_bang','kinh_hai_nac','dau_giam_thanh'],'kinh_4x':['kinh_lang_kinh']}
THAO=dict(nap_nap=(0,0,.7),thuoc_sau=(0,0,1.1),thuoc_sau_gap=(0,0,1.1),quai_gap=(1.2,0,1.0),tay_keo=(0,-.6,0),tay_cam=(0,0,-.9),co=(0,0,-.6),nong=(1.6,0,0),quai_xach=(1.2,0,1.0),ong_hoi=(.9,0,-.9),
          chan_de=(2.0,0,-1.6),chan_trai=(2.4,.5,-1.8),chan_phai=(2.4,-.5,-1.8),de_day=(0,.8,0),bang=(-1.6,0,0),op=(0,0,-1.4),dan=(0,0,-1.8),kinh=(0,0,1.0),dau=(2.6,0,0))
MO=dict(tay_keo=(-.85,0,0),dan=(0,0,-.9),nap_nap=dict(tam=(2.75,0,.42),truc=(0,1,0),xoay=55),   # tay kéo lùi hết cỡ, hộp tháo xuống, nắp nạp mở lên quanh bản lề trước
        chan_trai=dict(tam=H_CHAN,truc=(0,1,0),xoay=90),chan_phai=dict(tam=H_CHAN,truc=(0,1,0),xoay=90))   # chân chống bung xuống
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song; góc xoay thừa 0,25 độ.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(3.9,0,0),a=(7.8,0,0),b=(0,0,0),pa=(991,455),pb=(487,337.6),luoi=(-.2,8,-2,1.2),
             den=((3.9,0,0),10.4),vung_than=(450,280,1000,500))
def _bay():
    import may_anh;M=may_anh.cua(__import__(__name__));c=lambda P:tuple(round(float(v),1) for v in M.chieu(P))
    # điểm trên món khi lắp, và điểm ảnh của cùng điểm đó ở chỗ món được bày trong ảnh mẫu
    return {'bang_co_dinh':((-1.705,0,-.275),c((-4.075,0,1.345))),'bang_rut':((-1.70,0,-.06),c((-5.17,0,-.36))),'bang_ong':((-1.30,0,-.53),c((-6.05,0,-2.60))),
            'op_nhua':((4.20,0,-.45),c((7.65,0,3.34))),'op_lo':((4.25,0,-.46),c((7.10,0,2.40))),'op_khe':((4.475,0,-.46),c((6.725,0,1.435))),
            'dan_hop':((2.38,.05,-1.92),(232,636)),'dan_tui':((2.36,.05,-1.82),(400,662)),'dan_bang':(tuple(M_DAN@Vector((-.29,0,.30))),(467,547)),
            'op_ray_duoi':((3.65,0,-.42),c((3.65,0,-.42)))}     # ray dưới ngắn để cuối: nằm đúng chỗ trên thân như ảnh, thân bày ảnh theo món cuối
try: BAY=_bay()
except ImportError: BAY={}

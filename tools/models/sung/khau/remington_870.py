"""Khẩu số 9: shotgun bơm tay, dáng dài truyền thống (tên làm việc Remington 870; tên trong game đặt sau).
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/09-remington-870.png) qua máy ảnh ANH_MAU
và công cụ do/; không lấy từ khẩu nào khác. Cỡ đặt theo súng thật cùng loại: từ đuôi thân máy tới miệng nòng 605 mm
(nòng khoảng 470 mm), nòng ngoài 24 mm, ống đạn 21 mm; đường kính nòng đọc trên ảnh khớp cỡ này.
x = 0 ở đuôi thân máy, miệng nòng ở x = 6,05; z = 0 trục nòng; trục ống đạn ở z = -0,25.
Chất: S thép, P thép sáng (khóa nòng), N nhựa (cả ốp ray: ảnh mẫu đen nhám), C đồng (đầu ruồi), D đen, R_go gỗ của ảnh mẫu.
Bộ phận gốc: than_may, nong (cả đầu ruồi và vòng kẹp ống), ong_dan, nap_ong, thanh_truot (ống trượt và hai thanh nối), khoa_nong, cum_co.
Phụ kiện: pk_bang_{go,nhua,gap,tay_cam}, pk_op_{go,mlok,ray}, pk_ong_noi_dai, pk_kinh_ray, pk_dau_rang_cua; kính và đầu nòng dùng chung lấy từ phu_kien_chung.
Chi tiết động (MO): ốp bơm, ống trượt và khóa nòng lùi cùng nhau 70 mm.

KHÁC ẢNH MẪU, CÓ CHỦ Ý:
- Ảnh mẫu đặt vòng kẹp ống (gờ nòng) ngay sau 200 mm tính từ thân máy, trong khi ba ốp bơm trong ảnh dài gần 200 mm: không còn chỗ cho hành trình bơm.
  Vòng kẹp, nắp ống và vòng kẹp nòng của ống nối dài dời ra trước 54 đến 61 mm; ốp bơm 190 mm (ảnh 195 đến 214), hành trình 70 mm.
- Ống đạn nối dài rời trong ảnh vẽ to gấp đôi đoạn nối dài lắp trên thân (dài 207 mm, nhô quá miệng nòng). Dựng theo đoạn lắp trên thân: hết ở miệng nòng.
- Báng: ảnh vẽ báng ngắn hơn súng thật khoảng 20% (dài 260 đến 275 mm). Giữ theo ảnh; mặt trước báng hạ cho khớp đuôi thân máy.

LỖI ĐÃ BIẾT:
- Bề dày ngang (trục Y) là số ước theo súng thật.
- Trùng bóng dáng (kiểu so): thân 84%; báng gỗ 90%, báng nhựa 86%, ốp bơm 87 đến 89%, đầu nòng răng cưa 85%;
  thấp: thước ngắm có ray 79%, tay cầm súng lục 76%, báng gập 59% (thanh mảnh, lệch vài điểm ảnh là mất nhiều).
- Ốp ray 902 tam giác, quá trần TẠM 800 của một phụ kiện (gờ ray); đã bỏ ray dưới bụng. Ốp ray trong ảnh mẫu kèm hai thanh nối riêng: dùng thanh nối của thân.
- Báng gập chưa khai chuyển động gập (chup.py chỉ có tịnh tiến và xoay quanh trục nòng).
- Mặt hông thép tối hơn ảnh mẫu 12 đến 16 trên thang 255 (chất S của khung, không đổi riêng); ốp ray tối hơn ảnh 14 đến 19.
- Tay cầm súng lục (của báng nhựa và loại rời) dựng bằng tấm vát cạnh, chưa đẽo khối như ảnh.
- Chữ, logo trong ảnh không dựng (khung cấm)."""
from kit import *
import math
import phu_kien_chung as C
ZO=-.25                                    # trục ống đạn
VAT_LIEU_RIENG={'R_go':dict(ten='Warm Walnut (ảnh mẫu 870)',kieu='go',mau='73452F',mau2='7F5039')}
GAN={'kinh':(1.85,0,.25),'dau':(6.05,0,0,.118)}
# ---------------- thân máy ----------------
def _mc_than(zt,zb,w=.16):
    return mc2(zt,zb,.105,(w,zt-.05),(w,zb+.03),.13)
def than_may():
    bo('than_may')
    tr=[(0,-.12,-.41),(.12,-.08,-.41),(.25,-.02,-.41),(.45,.045,-.41),(.65,.10,-.41),(.9,.135,-.405),(1.3,.145,-.395),(2.33,.15,-.375)]
    o=moi(than,[(x,_mc_than(a,b)) for x,a,b in tr],'S')
    cua=[(1.47,-.095),(2.10,-.095),(2.15,-.06),(2.15,.07),(2.10,.105),(1.47,.105),(1.42,.07),(1.42,-.06)]
    khoet(o,moi(tam,cua,.16,'S',-.16,0));tam(cua,.01,'D',-.085,0)                     # cửa thoát vỏ bên phải, khoét thật, lòng tối
    tien([(2.30,.138),(2.40,.134),(2.42,.122)],'S',8)                                 # vai nòng lộ ở mặt trước thân máy
    oc(.58,-.27,.16,.026);oc(1.05,-.27,.16,.026)                                      # hai chốt giữ cụm cò
    hop(.05,-.26,.06,.2,.2,'D',0,0)                                                    # hốc ốc báng ở đuôi
def cum_co():
    bo('cum_co')
    tam([(.40,-.36),(1.85,-.36),(1.85,-.40),(1.75,-.43),(1.34,-.452),(1.20,-.45),(.62,-.46),(.47,-.45),(.40,-.42)],.26,'S',0,.015)
    dai([(1.20,-.44),(1.15,-.53),(1.04,-.61),(.88,-.66),(.72,-.66),(.58,-.62),(.49,-.55),(.45,-.45)],.045,.11,'S')
    tam([(.76,-.45),(.82,-.45),(.81,-.53),(.77,-.60),(.73,-.605),(.75,-.53)],.045,'S',0,.008)   # cò
    tru((.58,-.15,-.405),(.58,.15,-.405),.025,'S',8)                                  # chốt an toàn ngang
    hop(1.32,-.465,.06,.035,.05,'S',-.09,.006)                                         # lẫy nhả khóa
# ---------------- nòng, ống đạn, cụm trượt ----------------
def nong():
    bo('nong')
    o=moi(tien,[(2.30,.12),(6.05,.118)],'S',8)
    khoet(o,moi(tien,[(5.9,.084),(6.2,.084)],'D',8));tien([(5.93,.085),(5.94,.085)],'D',8)
    tam([(5.52,.105),(5.72,.14),(5.88,.17),(5.97,.17),(5.98,.105)],.06,'S',0,.01)     # đế đầu ruồi
    tam([(5.79,.16),(5.80,.235),(5.85,.235),(5.87,.16)],.034,'S',0,.006);cau((5.825,0,.245),.022,'C',6,4)
    ong(4.97,5.13,.15,.105,'S',8,z=ZO);tam([(4.98,-.17),(5.12,-.17),(5.12,-.05),(4.98,-.05)],.09,'S',0,.012)   # vòng kẹp ống (gờ nòng)
def ong_dan():
    bo('ong_dan');tien([(2.25,.105),(5.13,.105)],'S',8,ZO)
def nap_ong():
    bo('nap_ong');tien([(5.13,.112),(5.24,.112),(5.27,.095),(5.28,.06)],'S',8,ZO);tien([(5.279,.03),(5.284,.03)],'D',6,ZO)
def thanh_truot():
    bo('thanh_truot')
    ong(2.25,3.03,.122,.105,'S',8,z=ZO);ong(3.03,3.23,.136,.105,'S',8,z=ZO)
    for q in(-1,1): tam([(1.5,-.205),(2.95,-.205),(2.95,-.15),(1.5,-.15)],.024,'S',q*.118,.006)
def khoa_nong():
    bo('khoa_nong');hop(1.79,.005,.58,.15,.16,'P',-.04,.02);tru((2.02,-.12,.03),(2.02,-.132,.03),.02,'S',6)
def than_sung():
    than_may();cum_co();nong();ong_dan();nap_ong();thanh_truot();khoa_nong()
# ---------------- báng (bốn loại) ----------------
def _theo(bd,x):
    """Nội suy một đường (x, giá trị)."""
    for (a,u),(b,v) in zip(bd,bd[1:]):
        if a<=x<=b: return u+(v-u)*(x-a)/(b-a)
    return bd[0][1] if x<bd[0][0] else bd[-1][1]
def _bang_than(xs,TOP,BOT,W,m,ft=.55,fb=.5):
    than([(x,mc(_theo(TOP,x),_theo(BOT,x),_theo(W,x),ft,fb,.2,.2)) for x in xs],m)
def bang_go():
    bo('pk_bang_go')
    TOP=[(-2.62,-.30),(-1.85,-.245),(-1.03,-.19),(-.95,-.245),(-.73,-.285),(-.30,-.145),(0,-.11)]
    BOT=[(-2.62,-1.28),(-1.9,-1.04),(-1.22,-.80),(-1.0,-.82),(-.86,-.885),(-.74,-.885),(-.60,-.71),(-.40,-.55),(0,-.43)]
    W=[(-2.62,.2),(-1.0,.18),(-.6,.15),(0,.145)]
    _bang_than([-2.62,-2.3,-1.9,-1.5,-1.22,-1.03,-.95,-.86,-.74,-.6,-.45,-.3,-.15,0],TOP,BOT,W,'R_go')
    _bang_than([-2.77,-2.62],[(-2.77,-.31),(-2.62,-.30)],[(-2.77,-1.32),(-2.62,-1.28)],[(-2.77,.195),(-2.62,.2)],'N',.6,.6)   # đế cao su
    dai([(-2.12,-1.13),(-2.12,-1.21),(-2.0,-1.19),(-2.0,-1.10)],.018,.05,'S')                                                 # khoen dây đeo
def bang_nhua():
    bo('pk_bang_nhua')
    TOP=[(-2.6,-.28),(-1.5,-.21),(-.6,-.15),(0,-.10)]
    BOT=[(-2.6,-1.21),(-2.33,-1.18),(-1.3,-.76),(-.63,-.51),(0,-.44)]
    W=[(-2.6,.2),(-1.2,.18),(0,.16)]
    o=moi(_bang_than,[-2.42,-2.0,-1.6,-1.3,-.9,-.63,-.3,0],TOP,BOT,W,'N')
    khoet(o,moi(hop,-1.91,-.65,.30,.17,.6,'N',0,0))                                     # khe dây đeo xuyên báng
    _bang_than([-2.62,-2.44],[(-2.62,-.29),(-2.44,-.28)],[(-2.62,-1.24),(-2.44,-1.19)],[(-2.62,.195),(-2.44,.2)],'N',.6,.6)
    tam([(.04,-.43),(.06,-.56),(.04,-.70),(.0,-.80),(.03,-.90),(-.04,-1.0),(-.06,-1.10),(-.12,-1.21),(-.2,-1.25),(-.45,-1.25),(-.62,-1.19),(-.62,-1.12),
         (-.56,-.90),(-.54,-.76),(-.58,-.62),(-.63,-.50)],.15,'N',0,.035)                                                         # tay cầm súng lục liền báng
    dai([(-1.97,-1.04),(-1.97,-1.12),(-1.86,-1.10),(-1.86,-1.02)],.018,.05,'S')
def bang_gap():
    bo('pk_bang_gap')
    tam([(-.30,-.10),(0,-.10),(0,-.42),(-.30,-.42)],.3,'S',0,.02)                      # đế bắt vào đuôi thân máy
    tru((-.40,-.17,-.24),(-.40,.17,-.24),.085,'S',8);hop(-.36,-.24,.1,.24,.26,'S',0,.012)   # khớp gập
    dai([(-.42,-.27),(-.80,-.43),(-1.26,-.43)],.12,.07,'S')                            # tay đòn gãy khúc
    hop(-1.53,-.42,.56,.17,.12,'S',0,.012);oc(-1.40,-.42,.06,.02);oc(-1.66,-.42,.06,.02)   # khối nối ống
    tien([(-2.42,.045),(-1.80,.045)],'S',8,-.33)                                       # ống trên
    tru((-2.30,0,-1.02),(-1.83,0,-.50),.04,'S',8)                                       # thanh chống dưới
    o=moi(tam,[(-2.76,-.32),(-2.62,-.28),(-2.42,-.30),(-2.38,-.40),(-2.36,-1.18),(-2.42,-1.27),(-2.70,-1.28),(-2.76,-1.20)],.17,'N',0,.03)
    khoet(o,moi(tam,[(-2.66,-.45),(-2.48,-.45),(-2.48,-1.12),(-2.66,-1.12)],.4,'N',0,0))   # lỗ khoét đế báng
def bang_tay_cam():
    bo('pk_bang_tay_cam')
    tam([(-.55,-.11),(-.02,-.11),(.03,-.16),(.03,-.30),(-.10,-.33),(-.55,-.30)],.26,'N',0,.03)      # chụp đuôi thân máy
    tam([(-.02,-.30),(-.04,-.42),(-.13,-.52),(-.14,-.62),(-.21,-.72),(-.23,-.84),(-.31,-.96),(-.34,-1.08),(-.41,-1.32),(-.74,-1.32),(-.75,-1.22),
         (-.66,-.93),(-.65,-.70),(-.66,-.45),(-.58,-.30)],.15,'N',0,.035)
# ---------------- ốp bơm (ba loại); vị trí đóng: 3,05 đến 4,95 ----------------
def _mc_u(W,I,zt,zb,zi,c=ZO):
    """Mặt cắt chữ U của ốp bơm: hai vách hai bên nòng, lòng ôm ống đạn."""
    return [(-W+.03,zt),(-I,zt),(-I,zi+.04),(-I+.04,zi),(I-.04,zi),(I,zi+.04),(I,zt),(W-.03,zt),(W,zt-.06),(W,zb+.1),(W*.55,zb),(-W*.55,zb),(-W,zb+.1),(-W,zt-.06)]
def op_go():
    bo('pk_op_go')
    s=lambda k:_mc_u(.19*k,.145,-.07-(1-k)*.4,-.47+(1-k)*.4,-.40)
    o=moi(than,[(3.05,s(.95)),(3.13,s(1)),(4.67,s(1)),(4.75,s(.95))],'R_go')
    khoet(o,*[moi(hop,3.32+i*.135,-.30,.04,.17,.07,'R_go',q*.19,0) for i in range(10) for q in(-1,1)])   # rãnh tay bơm
    ong(4.75,4.95,.125,.105,'S',8,z=ZO)                                                  # ốc chụp đầu ốp
def op_mlok():
    bo('pk_op_mlok')
    s=lambda k:_mc_u(.20*k,.15,-.08,-.50+(1-k)*.3,-.41)
    o=moi(than,[(3.05,s(1.04)),(3.13,s(1.04)),(3.16,s(1)),(4.82,s(1)),(4.86,s(1.04)),(4.95,s(1.04))],'N')
    khoet(o,*[moi(hop,3.45+i*.42,-.21,.24,.065,.08,'N',q*.2,0) for i in range(3) for q in(-1,1)])          # khe M-LOK
    ong(4.90,4.97,.12,.105,'S',8,z=ZO)
def _ray(x1,x2,y,z,doc):
    """Ray Picatinny: đế liền và gờ ngang. doc=True: ray nằm hai bên (pháp tuyến Y), False: trên hoặc dưới (pháp tuyến Z)."""
    n=int((x2-x1)/.1)
    if doc:
        hop((x1+x2)/2,z,x2-x1,.06,.03,'N',y,0)
        for i in range(n): hop(x1+.05+i*.1,z,.05,.09,.03,'N',y+math.copysign(.02,y),0)
    else:
        hop((x1+x2)/2,z,x2-x1,.03,.06,'N',y,0)
        for i in range(n): hop(x1+.05+i*.1,z+math.copysign(.02,z-ZO),.05,.03,.09,'N',y,0)
def op_ray():
    bo('pk_op_ray')
    s=_mc_u(.2,.15,-.10,-.50,-.41)
    o=moi(than,[(3.35,s),(4.95,s)],'N')
    khoet(o,*[moi(hop,3.58+i*.42,-.20,.26,.06,.08,'N',q*.2,0) for i in range(3) for q in(-1,1)])
    for q in(-1,1): _ray(3.55,4.75,q*.23,-.33,True);_ray(3.75,4.65,q*.165,-.065,False)
    oc(3.45,-.33,.2,.02,'S');oc(4.85,-.33,.2,.02,'S')                                  # ray dưới bỏ: khuất, và giữ trần tam giác
# ---------------- ống nối dài, thước ngắm có ray, đầu nòng răng cưa ----------------
def ong_noi_dai():
    bo('pk_ong_noi_dai')
    tien([(5.13,.13),(5.33,.13)],'S',12,ZO)
    for i in range(12):
        a=2*math.pi*(i+.5)/12;tru((5.15,.13*math.sin(a),ZO+.13*math.cos(a)),(5.31,.13*math.sin(a),ZO+.13*math.cos(a)),.022,'S',4)   # khía tay vặn
    tien([(5.33,.105),(5.82,.105)],'S',8,ZO)
    ong(5.48,5.66,.148,.105,'S',8,z=ZO);tam([(5.49,-.17),(5.65,-.17),(5.65,-.06),(5.49,-.06)],.08,'S',0,.01)   # vòng kẹp nòng
    oc(5.57,-.23,.15,.02,'S');dai([(5.52,-.39),(5.52,-.48),(5.62,-.48),(5.62,-.39)],.018,.04,'S')             # khoen dây đeo
    tien([(5.82,.105),(5.98,.105),(6.02,.09),(6.035,.06)],'S',8,ZO);tien([(6.034,.03),(6.04,.03)],'D',6,ZO)
def kinh_ray():
    bo('pk_kinh_ray')
    hop(1.635,.18,1.27,.07,.17,'S',0,.012)
    for q in(-1,1): tam([(1.05,.215),(2.27,.215),(2.27,.10),(2.2,.07),(1.12,.07),(1.05,.10)],.025,'S',q*.1725,.008)   # má kẹp ôm hai bên thân máy
    for i in range(8): hop(1.50+i*.1,.23,.05,.03,.17,'S',0,0)
    hop(1.24,.235,.42,.04,.17,'S',0,.01)
    for q in(-1,1): tam([(1.03,.215),(1.03,.27),(1.18,.375),(1.40,.375),(1.45,.27),(1.45,.215)],.03,'S',q*.07,.008)
    ong(1.30,1.33,.05,.024,'S',10,z=.31);oc(1.1,.18,.085,.018,'S');oc(2.1,.18,.085,.018,'S')
def dau_rang_cua():
    bo('pk_dau_rang_cua')
    tien([(6.0,.1),(6.06,.1)],'S',10)
    o=moi(tien,[(6.05,.146),(6.20,.146),(6.21,.13),(6.25,.13),(6.26,.146),(6.90,.146)],'S',10)
    khoet(o,moi(tien,[(6.1,.118),(7.0,.118)],'D',10),*[moi(hop,6.48,z,.28,.05,.4,'S',0,0) for z in(.05,-.07)])
    for i in range(8):
        a=2*math.pi*i/8;c=lambda x:(x,.132*math.sin(a),.132*math.cos(a));tru(c(6.89),c(6.99),.03,'S',4,.004)
    tien([(6.45,.1),(6.46,.1)],'D',10)
PK=dict(bang=dict(go=bang_go,nhua=bang_nhua,gap=bang_gap,tay_cam=bang_tay_cam),op=dict(go=op_go,mlok=op_mlok,ray=op_ray),
        ong=dict(noi_dai=ong_noi_dai),kinh=dict(ray=kinh_ray),dau=dict(rang_cua=dau_rang_cua))
CHUNG={'kinh_holo':('holo','kinh'),'kinh_phan_xa':('phan_xa','kinh'),'dau_giam_thanh':('giam_thanh','dau'),'dau_ham_giat':('ham_giat','dau')}
def dung(ds):
    than_sung()
    for p in ds:
        if p in CHUNG: bo('pk_'+p);C.lap(CHUNG[p][0],GAN[CHUNG[p][1]])
        else: n,l=p.split('_',1);PK[n][l]()
    if 'ong_noi_dai' in ds: xoa_bo('nap_ong')
TEN_KHAU='Khẩu 9: shotgun bơm tay'
DAI=8.8
CAU_HINH={'mac_dinh':['bang_go','op_go','ong_noi_dai'],
 'chien_thuat':['bang_nhua','op_mlok','ong_noi_dai','kinh_ray','kinh_holo','dau_rang_cua'],
 'gap':['bang_gap','op_ray','kinh_ray','kinh_phan_xa','dau_ham_giat'],
 'can_chien':['bang_tay_cam','op_go'],'tran':[]}
THAO=dict(bang=(-1.1,0,0),op=(0,0,-1.0),thanh_truot=(0,0,-.55),khoa_nong=(0,0,.8),nong=(1.3,0,.6),nap_ong=(.9,0,-.45),ong=(1.1,0,-.65),
          cum_co=(0,0,-.95),kinh=(0,0,.75),dau=(1.2,0,0))
MO=dict(op=(-.7,0,0),thanh_truot=(-.7,0,0),khoa_nong=(-.7,0,0))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song.
# Mốc a: tâm miệng nòng; b: trục nòng ở đuôi thân máy (đặt theo hướng nòng đọc từ hai mép nòng, cách a 605 mm).
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(3,0,0),a=(6.05,0,0),b=(0,0,0),pa=(984,448),pb=(464,325.3),luoi=(-.4,6.4,-1.0,.6),
             den=((3.0,0,0),8.8),vung_than=(440,315,1000,500))
# Phụ kiện bày rời trong ảnh mẫu: điểm trên phụ kiện (ở vị trí lắp) và điểm ảnh tương ứng.
BAY={'bang_go':((0,0,-.26),(358,171)),'bang_nhua':((0,0,-.26),(313,303)),'bang_gap':((-.3,0,-.26),(253,455)),'bang_tay_cam':((-.35,0,-.2),(249,522)),
     'op_go':((4.85,0,ZO),(1074,201)),'op_mlok':((4.9,0,ZO),(1036,272)),'op_ray':((4.84,0,ZO),(995,347)),
     'ong_noi_dai':((5.6,0,ZO),(943.67,465.02)),'kinh_ray':((1.6,0,.2),(495,167)),'dau_rang_cua':((6.05,0,0),(1044,518))}

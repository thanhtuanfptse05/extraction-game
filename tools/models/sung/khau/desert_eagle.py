"""Súng lục hạng nặng (tên làm việc: Desert Eagle; trong game đặt tên riêng). Lượt 3 (25/12/2026): bản nhẹ mặt vát, in chi tiết từ bản nét.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/01-desert-eagle.png (chủ dự án đưa 25/12/2026, không nằm trong repo).
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này bằng máy ảnh ANH_MAU: điểm ảnh trên các đường bao đổi về tọa độ súng bằng do/may_anh.py
trên mặt phẳng của từng mặt (mép trên và mép phải đọc ở mặt xa, mép dưới và mép trái ở mặt gần). Không lấy từ khẩu nào khác.
Cỡ đặt theo súng thật (bản nòng 6 inch): đuôi khóa trượt x = 0, mặt khối đầu nòng x = 2,44, đáy tay cầm tới đỉnh thước sau 150 mm.
x = 0 ở đuôi khóa trượt, nòng về +X, z = 0 là trục nòng, bên phải súng là -Y. 1 = 100 mm.
Bề dày ngang (trục Y) là SỐ ƯỚC theo súng thật: khóa trượt 28 mm, khung trên 26 mm, tay cầm 22 mm, vòng cò 10 mm.

Chia mảnh: khung, khoa_truot (có thước sau), an_toan (lẫy an toàn hai bên), bua, co, lay_thao (lẫy bên phải như ảnh), lay_khoa (lẫy khóa trượt bên trái như súng thật).
Nòng là một món (Mount_Barrel) như súng thật: nòng mang ray, đầu ruồi và khối đầu nòng; hai cỡ 6 inch và 10 inch, đầu nòng và kính dời theo (DIEM_THEO).
Chỗ gắn: kinh (Mount_Optic, trên ray của nòng), dau (Mount_Muzzle), dan (Mount_Mag, nghiêng theo tay cầm),
và chỗ riêng (CHO_THEM): nong (Mount_Barrel), optay (ốp tay cầm, Mount_GripPanel ở mặt phải tay cầm).
Dựng thật: vát mặt khóa trượt và nòng, khía kéo, cửa sổ tay cầm, ổ băng đạn, khe ngắm, đầu ruồi, ray, lỗ nòng, lỗ đếm đạn, gờ ngón tay của ốp cao su.
In từ bản nét: hạt nhám nổi của ốp đen, vân gỗ, khe ghép, mép mòn. Không dựng: chữ, logo.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục Y) là số ước. Ảnh mẫu không thật đúng hình học: mặt trên khóa trượt cao dần 4 mm về trước, mặt trên nòng hạ dần 3 mm; ở đây theo ảnh.
- Chuẩn khớp cần cổ nòng ở miệng nòng: 12 mm cuối của khối đầu nòng là một nắp rời (món dau_nap, mặc định) trùm lên cổ nòng, nên lắp hãm giật hay giảm thanh thì khối ngắn lại 12 mm.
  Đầu ruồi lùi 8 mm để nằm trọn trên phần khối liền nòng.
- Ray trên nòng theo chuẩn khớp rộng 21 mm, rộng hơn ray trong ảnh (khoảng 15 mm).
- Ốp cao su là một vỏ bọc quanh tay cầm, gờ ngón tay dựng thật; mặt nhám lấm tấm của ảnh mẫu chưa in.
- Băng đạn và ốp bày rời trong ảnh mẫu nhỏ hơn chỗ lắp khoảng 15%; ở đây dựng vừa súng.
- Súng lục chỉ lắp hai kính chấm đỏ nhỏ: kính ống và kính toàn ảnh trong ảnh mẫu quá cao trên súng ngắn (kiem_lap.py).
"""
from kit import *
import math,sys
from mathutils import Vector,Matrix
import khop
import khoi_nhe as H,khoi_net as X
from phu_kien_net import vet
TEN_KHAU='Súng lục hạng nặng (Desert Eagle)'
DAI=2.73
LOP='luc'
WS,WK,WT,WG=.14,.13,.05,.11      # nửa bề dày: khóa trượt, khung trên, vòng cò, tay cầm (số ước)
WB=.13;ZN=.13                    # nửa bề rộng nòng (hẹp hơn khối sau khóa trượt như ảnh), mặt trên nòng
MA=[(-.112,-.205),(.112,-.205),(WB-.001,-.05),(.09,-.035),(-.09,-.035),(-(WB-.001),-.05)]   # mặt cắt má khóa trượt: hông vát vào, mép trên nằm dưới mép nòng
TH='R_thep'
KH='R_khung'           # khung tối hơn khóa trượt và nòng một chút, đo theo ảnh mẫu
VAT_LIEU_RIENG={TH:dict(ten='Pistol Satin Gunmetal',kieu='thep',mau='74787D'),KH:dict(ten='Pistol Frame Gunmetal',kieu='thep',mau='585C61'),'R_go':dict(ten='Grip Walnut',kieu='go',mau='7E5640',mau2='573826'),
                'R_dong':dict(ten='Pistol Brass',kieu='thep',mau='C6A15E'),'R_cao_su':dict(ten='Grip Rubber',kieu='nhua',mau='35373A'),'R_do':dict(ten='Safety Dot Red',kieu='nhua',mau='B3322B'),'R_op':dict(ten='Grip Polymer',kieu='nhua',mau='383B3E')}

# ---------------- băng đạn: trục nghiêng 8 độ theo tay cầm ----------------
TRUC=math.radians(8);_T=math.tan(TRUC)
def xb(z): return .09+_T*(z+1.2)                 # mép sau ổ băng ở cao z
BANG=dict(dai=.37,w=.085,vat=.02)                # thân băng: dài trước sau, nửa bề dày, vát góc
_TR=Vector((math.sin(TRUC),0,math.cos(TRUC)))    # trục băng, hướng lên
Z_MIENG=-1.232
_O_DAN=(round(xb(Z_MIENG)+BANG['dai']/2,4),0,Z_MIENG)     # tâm miệng ổ trên trục băng
Z_O=-.245                                                 # nóc ổ băng
KHOP=dict(dan=dict(sau=1.0,rong=(.20,.09)))
CHO_THEM=dict(nong='Mount_Barrel',optay='Mount_GripPanel')
X_NONG=.88;X_MAT=2.443;REN=.117                      # điểm gắn nòng, mặt khối đầu nòng (nòng 6 inch), bề dài nắp đầu nòng trùm cổ nòng
NONG=dict(thuong=0.,dai=.40)                         # phần nòng dài thêm
def _dau(d): return X_MAT+d
DIEM={'Mount_Optic':(1.66,0,.145),'Mount_Muzzle':(_dau(0),0,0),
      'Mount_Mag':(_O_DAN,tuple(-_TR),(_TR.z,0,-_TR.x)),
      'Mount_Barrel':((X_NONG,0,0),(1,0,0),(0,0,1)),'Mount_GripPanel':((.30,-WG,-.78),(0,-1,0),(0,0,1)),
      'Grip':(.30,0,-.75),'SupportHand':(.32,.22,-.85),'MuzzlePoint':(_dau(0),0,0),'EjectPoint':(1.05,-.14,-.03),'AimPoint':(.27,0,.225)}
DIEM_THEO={'nong':{l:{'Mount_Muzzle':(_dau(d),0,0),'MuzzlePoint':(_dau(d),0,0),'Mount_Optic':(1.66,0,.145)} for l,d in NONG.items()}}
LAP_DUOC=dict(kinh=['cham_do_nho','cham_do_hop'],dau=['nap','ham_giat','giam_thanh'],dan=['7','dai'],nong=['thuong','dai'],optay=['tron','go','cao_su'])
MAC_DINH=dict(dau='nap',dan='7',nong='thuong',optay='tron')
CAU_HINH={'mac_dinh':[],'op_go':['optay_go'],
 'nong_dai':['nong_dai','optay_cao_su','dan_dai','kinh_cham_do_hop','dau_ham_giat'],
 'giam_thanh':['dan_dai','kinh_cham_do_nho','dau_giam_thanh']}
TEN_MON=dict(dau_nap='Nắp đầu nòng',dan_7='Băng 7 viên',dan_dai='Băng dài',nong_thuong='Nòng 6 inch',nong_dai='Nòng 10 inch',
             optay_tron='Ốp đen nhám',optay_go='Ốp gỗ',optay_cao_su='Ốp cao su bọc')
TEN_CAU_HINH=dict(mac_dinh='Mặc định',op_go='Ốp gỗ',nong_dai='Nòng dài, hãm giật',giam_thanh='Giảm thanh')

def _kh(p,o,u):
    y,z=Vector(o).normalized(),Vector(u).normalized();x=y.cross(z).normalized();z=x.cross(y).normalized();M=Matrix((x,y,z)).transposed().to_4x4();M.translation=Vector(p);return M
def _ve_goc(ten,f):
    """Gọi f() (dựng món ở chỗ lắp, tọa độ súng) rồi đưa các khối vừa dựng về quanh gốc = điểm gắn `ten`, theo trục chuẩn của chỗ gắn."""
    ds=PARTS[CUR[0]];n=len(ds);f()
    p,o,u=khop.diem(sys.modules[__name__])[ten];M=_kh((0,0,0),*khop.HUONG.get(ten,(o,u)))@_kh(p,o,u).inverted()
    for ob in ds[n:]: ob.data.transform(M@ob.matrix_basis);ob.matrix_basis=Matrix()
def dat(o,m):
    """Dọn lưới rồi đưa vào bộ phận đang mở; lưới phải kín."""
    for gan in(.0025,.0015,.0008):
        cu=o.data.copy();n,h=H.don(o,gan)
        if not h: return them(o,m)
        o.data=cu
    raise AssertionError(f'{CUR[0]}: {h} cạnh hở')
def hai(f): return [f(q) for q in(-1,1)]
def bat(zt,zb,w,top=.55,vt=.045,vd=.025,bot=.8):
    """Mặt cắt tám đỉnh (y,z) của khối thép: mặt trên rộng top*w, vát trên cao vt, vát dưới cao vd, đáy rộng bot*w."""
    return [(-w*bot,zb),(w*bot,zb),(w,zb+vd),(w,zt-vt),(w*top,zt),(-w*top,zt),(-w,zt-vt),(-w,zb+vd)]

# ---------------- khung ----------------
TREN=[(-.22,-.292),(-.215,-.27),(-.14,-.243),(-.04,-.19),(-.06,-.06),(.0,-.05),(.03,-.222),(.05,-.225),(.86,-.228),(.88,-.205),(2.11,-.205),
      (2.11,-.28),(1.6,-.275),(1.37,-.285),(1.25,-.31),(.60,-.33),(.10,-.36),(.028,-.302),(-.087,-.286)]
TAY=[(.03,-.30),(.07,-.346),(.094,-.385),(.118,-.423),(.126,-.47),(.127,-.53),(.117,-.594),(.091,-.683),(.06,-.773),(.023,-.864),(-.009,-.955),(-.028,-1.043),
     (-.035,-1.129),(-.041,-1.173),(-.035,-1.215),(-.011,-1.257),(.013,-1.268),(.38,-1.277),(.50,-1.283),(.52,-1.276),(.528,-1.25),(.51,-1.194),(.498,-1.153),
     (.505,-1.109),(.524,-1.021),(.543,-.933),(.561,-.844),(.574,-.80),(.60,-.72),(.62,-.62),(.62,-.31)]
CUA_SO=H.cham([(.30,-.43),(.55,-.43),(.525,-.60),(.468,-.88),(.413,-1.09),(.145,-1.09),(.152,-.89),(.21,-.62),(.26,-.47)],{0:.03,1:.04,4:.035,5:.035})   # cửa sổ tay cầm, góc bo như ảnh
VONG=[(.60,-.30),(1.25,-.32),(1.21,-.37),(1.18,-.46),(1.15,-.56),(1.155,-.62),(1.11,-.665),(1.05,-.685),(.89,-.675),(.71,-.665),(.62,-.68),(.60,-.55)]
VONG_T=H.cham(H.cham([(.71,-.37),(.98,-.34),(1.07,-.355),(1.09,-.47),(1.07,-.575),(.93,-.595),(.77,-.578),(.70,-.484)],.035),.012)   # lòng vòng cò bo tròn như ảnh
def _mc_bang(z,d=0.,w=None,c=None):
    """Mặt cắt (x,y) của thân băng ở cao z, thu vào d."""
    x1,x2=xb(z)+d,xb(z)+BANG['dai']-d;w=(w or BANG['w'])-d;c=c or BANG['vat']
    return [(x1+c,-w),(x2-c,-w),(x2,-w+c),(x2,w-c),(x2-c,w),(x1+c,w),(x1,w-c),(x1,-w+c)]
def _o_bang():
    """Lòng ổ băng: đúng mặt cắt thân băng, nhỏ hơn 0,4 mm mỗi phía để băng lấn vào vách ổ."""
    return H.loft([(z,_mc_bang(z,khop.LAN)) for z in(-1.5,Z_O)],'z')
def khung():
    bo('khung')
    o=H.gop(H.dun(TREN,-WK,WK,'y',.016),H.dun(TAY,-WG,WG,'y',.016),H.dun(VONG,-WT,WT,'y',.012))
    o=H.gop(o,*[H.tien([(0,.022),(.006,.022),(.010,.016)],(x,q*w,z),'y',8,dau=q) for x,z,w in((.436,-.368,WG),(.764,-.305,WK),(1.12,-.27,WK)) for q in(-1,1)])   # đầu chốt ngang
    o=H.gop(o,H.giao(H.dun(TAY,-WG-.008,WG+.008,'y',.012),H.hop(-.3,.8,-.3,.3,-1.4,-1.18)))                          # gờ loe đáy tay cầm
    vat=lambda P,w,c:hai(lambda q:H.loft([(q*(w+.01),H._thu(P,-c-.01)),(q*(w-c),P)],'y'))                         # mép vát của lỗ thông
    dao=[H.dun(CUA_SO,-.5,.5),H.dun(VONG_T,-.5,.5),_o_bang()]+vat(CUA_SO,WG,.014)+vat(VONG_T,WT,.01)
    vt=lambda q,dy:[(q*(y+dy),z) for y,z in [(.1125,-.199),(.4,-.199),(.4,-.5),(.0356,-.5)]]                       # mặt hông khung phía trước vát vào, liền mặt má khóa trượt
    dao+=hai(lambda q:H.loft([(1.17,vt(q,.03)),(1.30,vt(q,0)),(2.3,vt(q,0))],'x'))
    dao+=[H.tien([(-.03,.012),(.03,.012)],(x,q*WG,z),'y',8) for x,z in((.058,-1.008),(.24,-1.138),(.36,-.50)) for q in(-1,1)]          # lỗ vít ốp
    dao+=[H.dun([(.085,-.258),(.135,-.258),(.135,-.278),(.085,-.278)],-.3,.3)]          # khe chốt ngang sau
    dat(H.tru(o,*dao),KH)
# ---------------- khóa trượt ----------------
def _thu_B(): return [(y*1.06,z+(.008 if z>0 else -.008)) for y,z in _B(ZN)]       # mặt cắt nòng nới ra: khe quanh nòng ở mặt trước khối sau
KHIA=[.14+i*.07 for i in range(10)]
def _ben(x,zt):
    return hai(lambda q:H.hop(x-.017,x+.017,q*(WS-.02),q*.3,-.215,zt))          # khía rộng 3,4 mm, sâu 2 mm như ảnh
def khoa_truot():
    bo('khoa_truot')
    k=H.loft([(-.02,bat(.13,-.222,WS)),(.40,bat(.163,-.222,WS)),(.90,bat(.168,-.222,WS))],'x')
    k=H.giao(k,H.dun([(.025,-.3),(.90,-.3),(.90,.3),(.025+.06*.52/.38,.3)],-.5,.5))          # đuôi khóa trượt vát
    m=H.loft([(.86,MA),(2.11,MA)],'x')                                                          # hai má ôm dưới nòng, mặt hông vát vào trong như ảnh
    s=H.dun([(.11,.12),(.11,.17),(.16,.18),(.17,.22),(.31,.222),(.34,.15),(.33,.12)],-.08,.08,'y',.012)                         # thước ngắm sau
    k=H.gop(k,m,s)
    dao=[d for x in KHIA for d in _ben(x,.06 if x>.46 else -.075)]
    dao+=[H.hop(.245,.295,-.2,.2,.18,.3)]                                                       # khe ngắm
    dao+=[H.loft([(.80,_thu_B()),(.95,_thu_B())],'x')]                            # cửa ôm nòng, theo mặt cắt nòng
    dao+=[H.tien([(-.1,.022),(.03,.022)],(0,0,-.03),n=8),H.hop(-.1,.035,-.09,.09,-.20,-.17)]          # lỗ kim hỏa, rãnh trượt dưới đuôi
    dat(H.tru(k,*dao),TH)
    for x,m in((.33,'R_do'),(.40,'D')): dat(H.tien([(0,.012),(.006,.012),(.008,.009)],(x,-(WS-.003),-.045),'y',8,dau=-1),m)   # hai chấm báo an toàn bên phải như ảnh
def an_toan():
    """Lẫy an toàn hai bên: tấm hình giọt nước, đầu tròn có ốc xẻ rãnh, đuôi vểnh lên phía trước thành tai gạt như ảnh."""
    bo('an_toan')
    TAM=[(.19+.075*math.cos(math.radians(a)),.01+.075*math.sin(math.radians(a))) for a in range(90,271,30)]+[(.30,-.045),(.39,.02),(.41,.06),(.38,.08),(.28,.08)]
    TAI=[(.27,.035),(.38,.078),(.415,.058),(.39,.022),(.29,-.008)]
    for q in(-1,1):
        o=H.gop(H.dun(TAM,q*(WS-khop.LAN),q*(WS+.025),'y',.008),H.dun(TAI,q*(WS+.015),q*(WS+.045),'y',.008))
        o=H.gop(o,H.tien([(0,.034),(.010,.034),(.016,.027)],(.19,q*(WS+.024),.01),'y',10,dau=q))
        dat(H.tru(o,H.hop(.183,.197,q*(WS+.033),q*(WS+.1),-.03,.05)),TH)
def bua():
    bo('bua');o=H.dun([(-.03,-.14),(-.09,-.08),(-.145,.04),(-.135,.08),(-.05,.075),(.03,-.0),(.04,-.12)],-.045,.045,'y',.01)
    dat(H.tru(o,*[H.hop(-.135+i*.028,-.123+i*.028,-.1,.1,.06,.2) for i in range(4)]),TH)
def _co():
    bo('co');P=[(.70,-.32),(.79,-.32),(.785,-.374),(.825,-.446),(.85,-.522),(.86,-.60),(.835,-.618),(.79,-.534),(.735,-.464),(.705,-.39)]
    dat(H.dun(P,-.03,.03,'y',.008),TH)                                                     # cò trơn như ảnh
def lay():
    bo('nut_bang');P=[(.537,-.565),(.638,-.572),(.66,-.59),(.638,-.617),(.547,-.59)]                                # lẫy nhả băng bên phải, trên sống trước tay cầm như ảnh
    dat(H.gop(H.dun(P,-(WG-khop.LAN),-(WG+.018),'y',.005),H.tien([(0,.02),(.01,.02),(.015,.015)],(.64,-(WG+.016),-.592),'y',8,dau=-1)),TH)
    bo('lay_thao');P=[(.97,-.24),(1.14,-.235),(1.16,-.30),(1.15,-.37),(1.10,-.37),(1.08,-.28),(.97,-.27)]
    dat(H.gop(H.dun(P,-(WK-khop.LAN),-(WK+.022),'y',.006),H.tien([(0,.026),(.012,.026),(.018,.02)],(1.12,-(WK+.02),-.33),'y',10,dau=-1)),TH)
    bo('lay_khoa');P=[(.42,-.238),(1.0,-.240),(1.03,-.27),(1.01,-.33),(.96,-.335),(.92,-.275),(.42,-.268)]
    dat(H.gop(H.dun(P,WK-khop.LAN,WK+.022,'y',.006),H.tien([(0,.024),(.012,.024),(.018,.019)],(.47,WK+.02,-.253),'y',10)),TH)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Nòng là món (Mount_Barrel), nên thân không tự dựng nòng."""
    khung();khoa_truot();an_toan();bua();_co();lay()

# ---------------- nòng (Mount_Barrel): dựng ở chỗ lắp rồi đưa về quanh gốc ----------------
def _B(zt): return [(-WB,-.055),(WB,-.055),(WB,zt-.07),(.6*WB,zt),(-.6*WB,zt),(-WB,zt-.07)]    # nòng: mặt trên, vát trên lớn, hông đứng
def _F(zt=.128,k=1.,zc=-.08):
    """Khối đầu nòng: cùng dáng nòng ở trên, dưới vát vào như má khóa trượt và khung (liền một mặt như ảnh). k: thu về tâm (vát mặt trước)."""
    P=[(.07,-.29),(.092,-.27),(.112,-.205),(WB,-.05),(WB,zt-.065),(.6*WB,zt)]
    P=P+[(-y,z) for y,z in P[::-1]];return [(y*k,zc+(z-zc)*k) for y,z in P]
def _nong(d):
    o=H.loft([(.50,bat(.10,-.08,.09,.6,.03,.02)),(X_NONG+.02,bat(.10,-.08,.09,.6,.03,.02))],'x')            # buồng đạn trong khóa trượt
    o=H.gop(o,H.dun([(.58,-.07),(.58,-.16),(.64,-.19),(.70,-.16),(.70,-.07)],-.04,.04,'y',.006))             # vấu khóa
    o=H.gop(o,H.loft([(X_NONG-.02,_B(ZN)),(2.105+d,_B(ZN))],'x'))          # nòng thẳng, mép dưới song song mép má khóa trượt
    x1=X_MAT+d-REN
    o=H.gop(o,H.loft([(2.10+d,_F()),(x1,_F())],'x'))           # khối đầu nòng; 12 mm cuối là nắp rời (dau_nap)
    o=H.gop(o,H.dun([(x1-.17,.10),(x1-.17,.15),(x1,.15),(x1,.10)],-.045,.045,'y',.006),
            H.dun([(x1-.11,.14),(x1-.09,.21),(x1-.04,.255),(x1-.005,.25),(x1,.14)],-.025,.025,'y',.006))      # đầu ruồi
    dat(H.tru(o,H.tien([(1.6+d,.062),(X_MAT+d+.1,.062)],n=12),*hai(lambda q:H.hop(.95,2.06+d,q*(WB-.006),q*.3,ZN-.077,ZN-.067))),TH)     # lỗ nòng, rãnh dọc dưới vát trên
    khop.ray(1.25,2.08+d,DIEM['Mount_Optic'][2],TH)
    khop.co_nong(_dau(d),LOP,TH)
def nong_thuong(): _ve_goc('Mount_Barrel',lambda:_nong(0.))
def nong_dai(): _ve_goc('Mount_Barrel',lambda:_nong(NONG['dai']))

# ---------------- ốp tay cầm (Mount_GripPanel) ----------------
OP=[(.15,-.43),(.152,-.53),(.142,-.594),(.116,-.683),(.085,-.773),(.048,-.864),(.016,-.955),(-.003,-1.043),(-.01,-1.13),(.01,-1.165),(.46,-1.165),
    (.482,-1.109),(.499,-1.021),(.518,-.933),(.536,-.844),(.549,-.80),(.575,-.72),(.59,-.62),(.594,-.45),(.585,-.36),(.47,-.36),(.45,-.42),(.20,-.42)]   # theo mép tay cầm thu vào 2,5 mm, vấu trên phía trước
def _tam(q,day,vat): return H.dun(OP,q*(WG-khop.LAN),q*(WG+day),'y',vat)
def _op_tron():
    for q in(-1,1): dat(H.gop(_tam(q,.04,.016),H.tien([(0,.07),(.012,.07),(.016,.062)],(.30,q*(WG+.038),-.80),'y',12,dau=q)),'R_op')
def _op_go():
    for q in(-1,1):
        o=_tam(q,.045,.018);dat(o,'R_go')
        for x,z in((.36,-.55),(.24,-1.05)): dat(H.tru(H.tien([(0,.024),(.008,.024),(.012,.018)],(x,q*(WG+.043),z),'y',8,dau=q),H.hop(x-.005,x+.005,-.4,.4,z-.03,z+.03)),TH)
def _tra(B,z):
    """Tra bảng [(z, x)] từ trên xuống, nội suy thẳng."""
    if z>=B[0][0]: return B[0][1]
    for (a,p),(b,q) in zip(B,B[1:]):
        if a>=z>=b: return p+(q-p)*(a-z)/(a-b)
    return B[-1][1]
_SAU=[(z,x) for x,z in TAY[2:17]];_TRUOC=[(z,x) for x,z in TAY[::-1][:12]]
GO=[(-.70,0),(-.745,.035),(-.79,0),(-.84,.035),(-.89,0),(-.94,.03),(-.99,0)]          # gờ ngón tay trên dải trước
def _op_cao_su():
    """Ốp cao su bọc quanh tay cầm: một vỏ liền, gờ ngón tay phía trước, đế loe; lòng khoét theo thân băng để không đụng băng đạn."""
    tram=[]
    for z in(-.42,-.47,-.55,-.62,-.70,-.745,-.79,-.84,-.89,-.94,-.99,-1.05,-1.12,-1.17,-1.205):
        r=_tra(_SAU,z)-.028;f=_tra(_TRUOC,z)+.03+_tra(GO,z) if z<-.62 else .63
        w=WG+.045+(.012 if z<-1.15 else 0);c=.04
        tram.append((z,[(r+c,-w),(f-c,-w),(f,-w+c),(f,w-c),(f-c,w),(r+c,w),(r,w-c),(r,-w+c)]))
    o=H.loft(tram,'z')
    o=H.tru(o,H.loft([(z,_mc_bang(z,-.006)) for z in(-1.5,-.30)],'z'),H.dun(VONG_T,-.5,.5),H.hop(.60,1.3,-.5,.5,-.70,-.2))
    dat(o,'R_cao_su')
def optay_tron(): _ve_goc('Mount_GripPanel',_op_tron)
def optay_go(): _ve_goc('Mount_GripPanel',_op_go)
def optay_cao_su(): _ve_goc('Mount_GripPanel',_op_cao_su)

# ---------------- băng đạn (Mount_Mag) ----------------
def _bang(day,dai=False):
    o=H.loft([(z,_mc_bang(z)) for z in(day,-.40)]+[(-.335,_mc_bang(-.335,.006,.07,.016)),(-.295,_mc_bang(-.295,.012,.05,.012))],'z')
    dao=[H.loft([(z,_mc_bang(z,.05,.035,.008)) for z in(-.32,-.2)],'z')]                                   # lòng môi băng
    dao+=[H.tien([(0,.019),(.05,.019)],(xb(z)+.075,-(BANG['w']-.012),z),'y',8,dau=-1) for z in (-.46-.1*i for i in range(7+2*dai))]   # lỗ đếm đạn bên phải, to như ảnh
    zk=day+.14;dao+=[H.dun([(xb(zk)+.25,zk),(xb(zk)+.31,zk),(xb(zk-.022)+.31,zk-.022),(xb(zk-.022)+.25,zk-.022)],-(BANG['w']+.1),-(BANG['w']-.01))]   # khe chữ nhật gần đáy
    dat(H.tru(o,*dao),TH)
    if dai: dat(H.loft([(day+.21,_mc_bang(day+.21,-.008,None,.026)),(day+.005,_mc_bang(day+.005,-.016,None,.03))],'z'),TH)        # ống bọc nối dài
    e=.02+(.02 if dai else 0)
    dat(H.loft([(day-.05,_mc_bang(day-.05,-e+.01,None,.03)),(day-.035,_mc_bang(day-.035,-e)),(day-.008,_mc_bang(day-.008,-e)),(day+.004,_mc_bang(day+.004,-e+.008))],'z'),TH)   # đế băng
    x=xb(-.31)+.045;dat(H.tien([(0,.054),(.17,.054),(.215,.046),(.25,.032),(.272,.012)],(x,0,-.307),n=10),'R_dong')     # viên .50 trên cùng, nằm giữa hai môi băng
def dan_7(): _ve_goc('Mount_Mag',lambda:_bang(-1.26))
def dan_dai(): _ve_goc('Mount_Mag',lambda:_bang(-1.46,True))

# ---------------- đầu nòng riêng (Mount_Muzzle): mọc ra +X quanh gốc ----------------
def dau_nap():
    """Nắp đầu nòng: 12 mm cuối của khối đầu nòng, cùng mặt cắt, vát mặt trước như ảnh mẫu; lòng trùm cổ nòng, lỗ nòng và vòng lõm miệng."""
    r=khop.CO_NONG[LOP][0]-khop.LAN
    o=H.loft([(-REN,_F()),(-.036,_F()),(.004,_F(k=.8))],'x')                  # mặt trước nhô 0,4 mm trước mặt cổ nòng
    dat(H.tru(o,H.tien([(-.2,r),(-.004,r)],n=12),H.tien([(-.1,.062),(.1,.062)],n=12)),TH)
    dat(H.tru(H.tien([(.0005,.061),(.003,.061)],n=12),H.tien([(-.1,.03),(.1,.03)],n=12)),'D')             # vòng tối che mặt cổ nòng: lỗ nòng nhìn sâu và tối như ảnh

PK=dict(nong=dict(thuong=nong_thuong,dai=nong_dai),optay=dict(tron=optay_tron,go=optay_go,cao_su=optay_cao_su),
        dan={'7':dan_7,'dai':dan_dai},dau=dict(nap=dau_nap))

# ---------------- bản nét: hạt nhám nổi của ốp đen ----------------
def net_optay_tron():
    import numpy as np
    p=DIEM['Mount_GripPanel'][0];d=(-p[0],-p[1],-p[2])
    for q in(-1,1):
        s=X.dun(X.pg(OP),q*(WG-khop.LAN),q*(WG+.04),'y',.012)|X.tien([(0,.07),(.016,.07)],(.30,q*(WG+.038),-.80),'y',.004)
        tam=X.Polygon(OP).buffer(-.03)
        def f(x,y,z,s=s,tam=tam):
            u=x/.016;h=z/.016;c=np.abs(np.cos(np.pi*(u+h))*np.cos(np.pi*(u-h)))
            r=np.hypot(x-.30,z+.80);m=(r>.085)&(np.abs(y)>WG+.02)
            return np.where(m,(c-.3)*.005,.004).astype(np.float32)
        X.M('op','R_op',s.doi(*d),.003,60000)
        X.M('nham','R_op',vet(s,X.S(f,s.lo,s.hi)).doi(*d),.0024,60000)
        X.M('vien','D',vet(s,X.dun(X.tron(.30,-.80,.072).difference(X.tron(.30,-.80,.066)),-.3,.3,'y',.0005)).doi(*d),.002,1500)
NET=dict(optay_tron=net_optay_tron)

# kiểu chụp "so": phụ kiện bày rời đúng chỗ trong ảnh mẫu. Neo: điểm trên phụ kiện (ở vị trí lắp) và điểm ảnh tương ứng trên ảnh mẫu 1344x756
# nòng gốc neo ở điểm nằm đúng khoảng cách nhìn của máy ảnh, để nó đứng yên tại chỗ lắp
BAY={'nong_dai':((X_MAT+NONG['dai'],0,0),(1262,333)),'nong_thuong':((1.2,0,0),(645.802,321.195)),
     'optay_tron':((.30,0,-.78),(128,455)),'optay_go':((.30,0,-.78),(238,465)),'optay_cao_su':((.30,0,-.78),(345,505)),
     'dan_7':((.365,0,-.75),(680,585)),'dan_dai':((.345,0,-.85),(792,582)),
     'kinh_cham_do_nho':((1.66,0,.145),(483,176)),'dau_ham_giat':((_dau(0),0,0),(946,383)),'dau_giam_thanh':((_dau(0),0,0),(944,483)),
     'dau_nap':((1.2,0,0),(645.802,321.195))}      # nắp mặc định giữ tại chỗ lắp (neo như nòng gốc), đặt cuối để đầu nòng của thân là nắp
THAO={'khoa_truot':(-.25,0,.42),'an_toan':(-.25,0,.62),'nong':(.35,0,.85),'kinh':(.35,0,1.25),'dau':(.75,0,.85),'bua':(-.35,0,.2),'co':(.05,-.4,-.15),
      'lay_thao':(.3,-.45,-.05),'lay_khoa':(.3,.45,-.05),'optay':(-.75,0,-.1),'dan':(.35,0,-.95)}
MO={'khoa_truot':(-.3,0,0),'an_toan':(-.3,0,0),'dan':(-.12,0,-.85)}      # khóa trượt lùi 30 mm (nòng đứng yên như súng thật), băng đạn rút
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 16,5 độ, gần như chiếu song song. Mốc a: tâm miệng nòng (lỗ nòng trong ảnh),
# b: trục nòng ở đuôi khóa trượt (lấy theo hướng các cạnh dài của thân).
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=16.5,xa=100.0,nhin=(1.2,0,0),a=(2.45,0,0),b=(0,0,0),pa=(854.5,358.75),pb=(448,285.6),luoi=(-.4,2.6,-1.4,.5),
             den=((1.2,0,-.4),2.8),vung_than=(395,240,880,552))
# Mốc kiểm góc máy: x, y theo súng thật (khóa trượt rộng 28 mm, tay cầm 22 mm, nòng 6 inch); z đọc từ ảnh.
MOC=[((2.44,0,0),(852.5,358.5),'tâm miệng nòng'),((2.37,0,.24),(843,314),'đỉnh đầu ruồi'),((2.44,-.14,-.29),(835,413),'góc trước dưới khối đầu nòng, hông phải'),
     ((-.055,-.11,-1.246),(435,524),'góc sau đáy tay cầm, hông phải'),((.47,-.11,-1.273),(521,546),'góc trước đáy tay cầm, hông phải'),
     ((.03,-.14,-.22),(440,333),'góc sau dưới hông phải khóa trượt'),((1.11,-.05,-.665),(627,443),'góc trước dưới vòng cò, hông phải')]

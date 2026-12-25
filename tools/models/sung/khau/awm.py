"""Khẩu 17, AWM (tên làm việc; trong game đặt tên riêng): bắn tỉa lên đạn tay hiện đại, khung báng nhựa ô-liu.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/17-awm.png (Tuán, 25/12/2026). Mọi số đo đọc từ ảnh đó qua máy ảnh ANH_MAU bằng lưới
và bóng dáng (do/luoi.py, do/chong.py). Cỡ đặt theo súng thật: dài 1.230 mm (bản .338). Bề dày ngang (trục Y) là số ước.
x = 0 ở đế báng, nòng +X, z = 0 trục nòng, bên phải súng là -Y. Thân trần (BASE) là nòng và hộp khóa nòng; ba khung báng là phụ kiện chỗ "bang".
Không dựng: kính và đầu nòng dùng chung (phu_kien_chung.py), chân chống và tay cầm đứng (Tuán bỏ 25/12), chữ, logo.
Chất: S thép, P thép sáng, N nhựa đen, D đen lòng, K kính, R_oliu nhựa ô-liu, R_cat nhựa cát, R_bang thép băng đạn.

Cấu hình: mac_dinh (báng ô-liu, băng 5 viên), khung_den (khung nhôm đen, báng khung gập, băng 10 viên, hãm giật, kính ống dài),
cat (báng cát, băng 10 viên, hãm giật, kính lăng trụ), tran (thân trần, có vòng cò riêng). Khung báng có vòng cò riêng nên vòng cò thân trần ẩn khi lắp báng.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang là số ước theo súng thật; ảnh ba phần tư không cho số đó.
- Tam giác: khung báng ô-liu, cát 1.660; khung đen 1.544 cộng báng gập 988. Vượt trần 800 một phụ kiện (TẠM) vì khung báng gồm cả báng lẫn ốp.
- Băng đạn trong ảnh dài hơn hộp băng đạn của thân trần trong ảnh; hộp làm dài ra cho băng đạn lọt vừa.
- Báng ô-liu và cát: hông là một tấm phẳng vát mép, ít mặt đẽo hơn ảnh mẫu (hõm quanh lỗ ngón cái, gờ nổi trên hông).
- Báng khung gập là một tấm khoét lỗ; mới khai tháo rời, chưa khai xoay gập (MO chỉ có tịnh tiến và xoay quanh trục nòng).
- Cò, vòng cò, tay khóa nòng đơn giản hơn ảnh mẫu. Răng ray dựng nổi, không khoét.
"""
from kit import *
import phu_kien_chung as C
VAT_LIEU_RIENG={'R_oliu':dict(ten='Olive Polymer',kieu='nhua',mau='495542'),'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='AD9A7C'),'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='747A7E')}

# ---------------- thân trần: hộp khóa nòng, ray, nòng ----------------
TM=lambda zt=.2,zb=-.27:mc10(zt,zb,.06,(.12,zt-.025),(.16,zt-.1),(.16,zb+.06),.12)   # mặt cắt hộp khóa nòng: nóc tròn dưới ray, hông phẳng
def than_may():
    bo('than_may')
    o=moi(than,[(2.95,mc10(.17,-.24,.05,(.1,.15),(.14,.08),(.14,-.19),.1)),(3.0,TM()),(5.3,TM()),(5.36,mc10(.18,-.25,.05,(.11,.16),(.15,.09),(.15,-.2),.11))],'S')
    khoet(o,moi(hop,4.07,.065,1.36,.15,.2,'S',-.13,0),                      # cửa thoát vỏ bên phải
          moi(hop,4.1,-.12,1.05,.035,.06,'S',-.17,0))                     # rãnh dọc dưới cửa
    tien([(5.3,.2),(5.32,.23),(5.46,.23),(5.48,.21)],'S',8)            # vòng nối nòng
    # ray: đế liền nóc hộp, răng cắt ngang
    than([(3.18,mc(.275,.19,.1,.75,1,.2,0)),(5.4,mc(.275,.19,.1,.75,1,.2,0))],'S')
    x=3.22
    while x<5.36: hop(x+.03,.305,.06,.06,.2,'S',0,0);x+=.1
def nong():
    bo('nong')
    tien([(5.44,.205),(5.62,.2),(6.6,.152),(12.02,.132),(12.03,.104),(12.3,.104)],'S',8)
    for x in(12.08,12.14,12.2): tien([(x,.112),(x+.025,.112)],'S',8)      # ren đầu nòng
    tien([(12.295,.05),(12.302,.05)],'D',8)
def khoa_nong():
    bo('khoa_nong')
    tien([(2.48,.08),(2.52,.15),(2.58,.17),(2.84,.17),(2.87,.14)],'S',8)    # chụp đuôi khóa nòng
    tien([(2.86,.175),(2.88,.18),(2.96,.18),(2.98,.165)],'S',8)          # vòng sau
    tien([(2.96,.105),(4.75,.105)],'P',8)                                 # thân khóa nòng, lộ qua cửa thoát vỏ
    tru((3.13,-.1,.0),(2.98,-.36,-.4),.055,'S',6,.045)                    # tay khóa nòng: chúc xuống, lùi nhẹ, bên phải
    tru((2.98,-.3,-.42),(2.98,-.38,-.44),.07,'S',8);cau((2.98,-.42,-.45),.115,'S',8,5)        # núm
    hop(2.79,.02,.06,.08,.06,'P',-.17,0)                                  # chốt báo lên đạn
def khung_day():
    bo('khung_day')     # khung đáy: đuôi, thanh dưới, hộp băng đạn, thanh trước, trụ ốc
    hop(2.62,-.21,.74,.1,.24,'S',0,.015)
    hop(2.88,-.58,1.25,.15,.24,'S',0,.015)
    hop(3.32,-.39,.26,.24,.18,'S',0,.012)                                  # hộp cò
    hop(2.4,-.39,.07,.28,.12,'S',0,.01)
    o=moi(tam,[(3.45,-.27),(3.45,-.93),(3.75,-.9),(4.0,-.72),(4.5,-.67),(4.72,-.64),(4.72,-.27)],.32,'S',0,.02)   # hộp băng đạn liền khối trước
    khoet(o,moi(hop,3.72,-.535,.4,.37,.04,'S',-.16,0))                      # mặt hõm hông hộp
    tam([(4.6,-.44),(4.6,-.65),(5.15,-.6),(5.27,-.55),(5.27,-.44)],.28,'S',0,.015)
    hop(5.06,-.36,.16,.2,.2,'S',0,.012)
    oc(5.06,-.52,.14,.04);oc(2.45,-.58,.12,.035)
def co_sung():
    bo('co')
    tam([(2.79,-.5),(2.87,-.5),(2.9,-.64),(2.9,-.76),(2.86,-.86),(2.78,-.92),(2.82,-.83),(2.83,-.72),(2.81,-.6)],.05,'S',0,.008)
def vong_co():
    bo('vong_co')       # vòng cò của thân trần; khung báng có vòng cò riêng nên ẩn khi lắp báng
    dai([(2.6,-.62),(2.54,-.74),(2.53,-.86),(2.58,-.96),(2.68,-1.02),(2.82,-1.045),(3.05,-1.05),(3.2,-1.02),(3.3,-.95),(3.36,-.84),(3.37,-.64)],.08,.14,'S')

# ---------------- băng đạn ----------------
def _bang_dan(H,ten):
    bo('pk_dan_'+ten);x0,x1,zt=3.48,4.36,-.37;zb=zt-H
    o=moi(tam,[(x0,zt),(x0,zb),(x1,zb),(x1,zt-.05),(x1-.06,zt)],.28,'R_bang',0,.02)
    khoet(o,*[moi(hop,x,zt-H*.5,.04,H*.8,.04,'R_bang',-.14,0) for x in(x0+.16,x0+.56)])
    hop((x0+x1)/2,zb-.022,x1-x0+.05,.045,.31,'R_bang',0,.012)                    # đế băng
    tam([(x0+.04,zt),(x0+.04,zt+.07),(x0+.5,zt+.07),(x0+.62,zt+.02),(x0+.62,zt)],.17,'R_bang',0,.008)   # môi tiếp đạn, cao ở sau
def dan_5(): _bang_dan(1.02,'5')
def dan_10(): _bang_dan(1.42,'10')

# ---------------- khung báng ô-liu và cát (cùng dáng) ----------------
BANG_NGOAI=[(.2,-.3),(.2,-1.27),(.55,-1.25),(.62,-1.18),(.8,-1.18),(.86,-1.3),(1.08,-1.3),(1.14,-1.1),(1.25,-1.03),(1.5,-1.01),(1.6,-1.08),(1.84,-1.26),(2.2,-1.34),(2.42,-1.42),(2.58,-1.38),(2.66,-1.12),
    (2.74,-1.0),(3.05,-1.0),(3.22,-.95),(3.34,-.88),(3.53,-.82),(4.3,-.73),(4.66,-.62),(4.83,-.585),(6.52,-.575),(6.54,-.22),(6.47,-.165),(3.22,-.185),
    (3.2,-.15),(2.92,-.15),(2.9,-.2),(2.8,-.2),(2.76,-.26),(2.57,-.31),(2.43,-.34),(1.63,-.35),(.34,-.31)]
LO_NGON=[(2.35,-0.77),(2.331,-0.682),(2.277,-0.607),(2.196,-0.558),(2.1,-0.54),(2.004,-0.558),(1.923,-0.607),(1.869,-0.682),(1.85,-0.77),(1.869,-0.858),(1.923,-0.933),(2.004,-0.982),(2.1,-1.0),(2.196,-0.982),(2.277,-0.933),(2.331,-0.858)]     # lỗ ngón cái: elip quanh (2,1; -0,77)
LO_CO=[(2.72,-.66),(2.72,-.86),(2.78,-.92),(3.1,-.92),(3.2,-.86),(3.22,-.72),(3.1,-.64),(2.85,-.6)]
def _bang_kieu_awm(ten,m):
    bo('pk_bang_'+ten)
    o=moi(tam,BANG_NGOAI,.42,m,0,.05)
    khoet(o,moi(tam,LO_NGON,.6,m,0,0),moi(tam,LO_CO,.6,m,0,0),
          moi(hop,4.95,-.08,3.6,.4,.33,m,0,0),                                 # lòng ốp và chỗ nằm hộp khóa nòng
          moi(hop,5.55,-.3,1.5,.06,.06,m,-.21,0))                            # rãnh dọc hông ốp
    tam([(.07,-.26),(.07,-1.22),(.12,-1.31),(.3,-1.32),(.32,-1.27),(.32,-.3),(.3,-.24)],.46,'N',0,.04)      # đệm vai
    tam([(.34,-.33),(.36,-.19),(.44,-.15),(1.5,-.15),(1.62,-.22),(1.62,-.36)],.3,'N',0,.035)  # gối má
    for x,z in((.6,-.5),(.75,-.48),(1.05,-.5),(.55,-.85),(2.28,-1.22),(3.12,-.55),(4.4,-.38),(5.3,-.36),(6.1,-.4)): oc(x,z,.21,.03,'N')
    tru((6.2,0,-.56),(6.2,0,-.65),.035,'S',6);tam([(6.15,-.65),(6.25,-.65),(6.25,-.69),(6.15,-.69)],.1,'S',0,.01)   # khoen dây đeo
def bang_oliu(): _bang_kieu_awm('oliu','R_oliu')
def bang_cat(): _bang_kieu_awm('cat','R_cat')

# ---------------- khung báng đen: thân khung nhôm, tay cầm súng lục, báng khung gập ----------------
KHUNG_NGOAI=[(1.98,-.28),(1.98,-.62),(2.3,-.62),(2.62,-.9),(2.72,-.97),(3.1,-.97),(3.22,-.93),(3.33,-.83),(3.59,-.73),(3.83,-.78),(4.29,-.69),(4.63,-.56),
    (6.29,-.55),(6.36,-.5),(6.36,-.2),(6.28,-.14),(3.21,-.16),(2.94,-.24),(2.78,-.22),(2.57,-.31),(2.21,-.34),(2.15,-.27)]
TAY_CAM=[(2.25,-.6),(2.1,-.95),(1.98,-1.45),(2.03,-1.55),(2.36,-1.57),(2.45,-1.42),(2.47,-1.33),(2.45,-1.26),(2.5,-1.17),(2.53,-1.08),(2.62,-.95),(2.66,-.6)]
GAP_NGOAI=[(-.12,-.34),(-.13,-.46),(-.11,-.68),(-.08,-.81),(-.09,-1.31),(-.07,-1.33),(.2,-1.34),(.31,-1.3),(.39,-1.33),(.71,-1.32),(.79,-1.28),(.81,-1.23),
    (.72,-1.05),(.77,-.94),(.85,-.86),(.94,-.81),(1.02,-.79),(1.36,-.79),(1.64,-.6),(1.85,-.59),(1.86,-.31),(1.38,-.3),(1.4,-.26),(1.51,-.19),(1.65,-.18),
    (1.65,-.12),(1.58,-.08),(.75,-.08),(.5,-.13),(.43,-.23),(.29,-.28),(.23,-.23),(-.07,-.25)]
GAP_LO=[[(.41,-1.14),(.52,-1.07),(.59,-1.07),(.66,-1.16),(.66,-1.19),(.56,-1.25),(.47,-1.26),(.41,-1.24)],
    [(1.72,-.38),(1.75,-.4),(1.75,-.46),(1.7,-.49),(1.61,-.53),(1.57,-.51),(1.56,-.45),(1.61,-.41)],
    [(.89,-.56),(.99,-.5),(1.21,-.5),(1.44,-.42),(1.49,-.45),(1.5,-.59),(1.47,-.62),(1.31,-.71),(1.22,-.73),(1.13,-.72),(.92,-.73),(.88,-.71)],
    [(.52,-.38),(.61,-.36),(.66,-.4),(.69,-.47),(.76,-.5),(.76,-.8),(.7,-.9),(.6,-.96),(.49,-.98),(.42,-.95),(.42,-.81),(.49,-.77),(.51,-.74),(.51,-.64),(.41,-.57),(.41,-.44)]]
def bang_khung():
    bo('pk_bang_khung')
    o=moi(tam,KHUNG_NGOAI,.4,'N',0,.04)
    khoet(o,moi(tam,LO_CO,.6,'N',0,0),moi(hop,4.95,-.06,3.6,.4,.32,'N',0,0),moi(hop,3.45,-.43,1.0,.36,.06,'N',-.2,0),
          *[moi(hop,x,-.3,.26,.07,.6,'N',0,0) for x in(4.6,4.95,5.3,5.65,6.0)])
    tam(TAY_CAM,.32,'N',0,.05)
    for x,z in((2.1,-.4),(3.1,-.45),(4.5,-.36),(6.2,-.36)): oc(x,z,.2,.03,'N')
    tru((5.99,0,-.53),(5.99,0,-.62),.035,'S',6);tam([(5.94,-.62),(6.04,-.62),(6.04,-.66),(5.94,-.66)],.1,'S',0,.01)
    bo('pk_bang_khung_gap')     # báng khung gập quanh bản lề, bộ phận riêng
    o=moi(tam,GAP_NGOAI,.2,'N',0,.025);khoet(o,*[moi(tam,L,.4,'N',0,0) for L in GAP_LO])
    hop(1.92,-.45,.36,.34,.3,'N',0,.03);tru((1.88,-.17,-.45),(1.88,.17,-.45),.06,'S',8)                      # khối bản lề, chốt
    tam([(-.13,-.25),(-.13,-1.33),(.02,-1.33),(.02,-.25)],.32,'N',0,.035)                                    # đệm vai
    tru((.18,-.08,-.42),(.18,-.2,-.42),.07,'N',10);tru((.18,.08,-.42),(.18,.2,-.42),.07,'N',10)              # núm chỉnh
    tam([(.45,-.24),(.5,-.12),(.75,-.085),(1.58,-.085),(1.65,-.13),(1.6,-.25)],.28,'N',0,.035)                # gối má

# ---------------- đầu nòng riêng: hãm giật hai buồng to ----------------
def dau_ham_hai_buong():
    bo('pk_dau_ham_hai_buong');x=12.1
    tien([(x-.1,.13),(x-.08,.2),(x+.3,.2),(x+.32,.18)],'S',8)
    o=moi(than,[(x+.3,mc(.24,-.24,.25,.6,.6,.25,.25)),(x+1.2,mc(.24,-.24,.25,.6,.6,.25,.25))],'S')
    khoet(o,moi(hop,x+.53,0,.27,.42,.7,'D',0,0),moi(hop,x+.88,0,.25,.4,.7,'D',0,0),moi(tien,[(x+.2,.06),(x+1.3,.06)],'D',8))

def _kinh(ten):
    bo('pk_kinh_'+ten);C.lap(ten,GAN['kinh'])
PK=dict(kinh={t:(lambda t=t:_kinh(t)) for t in('ong_dai','lang_tru','ong_ngan')},bang=dict(oliu=bang_oliu,cat=bang_cat,khung=bang_khung,khung_gap=lambda:None),dan={'5':dan_5,'10':dan_10},dau=dict(ham_hai_buong=dau_ham_hai_buong))
GAN={'kinh':(4.27,0,.36),'dau':(12.3,0,0,.104)}
TEN_KHAU='AWM: bắn tỉa lên đạn tay, khung báng nhựa ô-liu'
DAI=12.3
CAU_HINH={'mac_dinh':['bang_oliu','dan_5'],'khung_den':['bang_khung','dan_10','dau_ham_hai_buong','kinh_ong_dai'],'cat':['bang_cat','dan_10','dau_ham_hai_buong','kinh_lang_tru'],'tran':[]}
def dung(ds):
    than_may();nong();khoa_nong();khung_day();co_sung();vong_co()
    for p in ds:
        n,l=p.split('_',1);PK[n][l]()
    if sum(p.startswith('bang_') and p!='bang_khung_gap' for p in ds)==1: xoa_bo('vong_co')     # lắp một khung báng thì dùng vòng cò của báng (kiểu so bày cả hai báng rời)
THAO=dict(pk_bang_khung_gap=(-.9,0,-2.3),khoa_nong=(-1.7,-.6,.3),nong=(1.5,0,0),khung_day=(0,0,-1.0),co=(-.9,0,-.45),vong_co=(0,0,-1.0),bang=(0,0,-2.3),dan=(3.2,0,-.7),dau=(1.2,0,0),kinh=(0,0,.9))
MO=dict(khoa_nong=dict(lui=-1.25,xoay=-62),dan=(0,0,-1.2))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17,4 độ, gần như chiếu song song. Mốc a: tâm miệng nòng, b: đuôi chụp khóa nòng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17.4,xa=100.0,nhin=(6.0,0,0),a=(12.3,0,0),b=(2.49,0,0),pa=(1137.5,487.0),pb=(538.0,347.0),luoi=(0,12.4,-1.6,.6),
             vung_than=(515,325,1150,505))
# kiểu "so": thân trần không có phụ kiện; mỗi phụ kiện bày rời đúng chỗ trong ảnh (điểm trên súng, điểm ảnh)
BAY={'bang_oliu':((2.81,0,-.68),(257,203.7)),'bang_khung':((2.81,0,-.68),(243,321.3)),'bang_khung_gap':((2.81,0,-.68),(243,321.3)),'bang_cat':((2.81,0,-.68),(227.5,437.5)),
     'dan_5':((3.48,0,-.31),(331,566.2)),'dan_10':((3.48,0,-.31),(451.5,573.6)),'dau_ham_hai_buong':((12.0,0,0),(1076,198))}

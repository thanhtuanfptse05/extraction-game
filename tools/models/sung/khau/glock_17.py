"""Glock 17 (tên làm việc; trong game đặt tên riêng): súng lục khung polymer, khóa trượt thép, băng đạn rời.
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY (thiet-ke-2/sung/20-khau/anh-mau/02-glock-17.png) bằng máy ảnh ANH_MAU
và do/luoi.py, đổi điểm ảnh về tọa độ súng trên mặt phẳng của từng mặt (hông gần y = -0,125, mép xa y = +0,125).
Cỡ đặt theo súng thật: khóa trượt dài 186 mm (x = 0 ở đuôi khóa trượt, miệng nòng x = 1,86). Bề dày ngang là số ước theo súng thật:
khóa trượt 25 mm, khung dưới khóa trượt 22 mm, tay cầm 29 mm, vòng cò 11 mm.
Bộ phận gốc: khung, khoa_truot, nong, dan_huong, co, lay_khoa, chot_thao, nut_bang, ngam_sau, ngam_truoc.
Phụ kiện riêng của khẩu (dựng sẵn ở vị trí lắp): pk_dan_17, pk_dan_33, pk_dan_trong, pk_nong_ren, pk_dau_bu, pk_bang_gap + pk_bang_de,
pk_op_lung, pk_pheu_bang, pk_ngam_cao_sau + pk_ngam_cao_truoc. Kính và giảm thanh lấy từ phu_kien_chung.py.
Không dựng: chữ, logo trên thân; mặt nhám lấm tấm của tay cầm (dưới ngưỡng chi tiết của khung, để phẳng).

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu không nhất quán 3D hoàn toàn: dải mặt trên khóa trượt trong ảnh rộng hơn mức máy ảnh tìm được cho phép.
  Bản dựng theo đường bao (trên, dưới, trước, sau), nên mặt trên nhìn hẹp hơn ảnh một chút.
- Súng trong ảnh thấp hơn Glock thật khoảng 20% khi đặt cỡ theo chiều dài; ở đây theo ảnh.
- Băng đạn bày rời trong ảnh nhỏ hơn chỗ chứa trong tay cầm khoảng 20%; băng đạn ở đây dựng vừa tay cầm nên trùng ảnh mẫu thấp hơn.
- Báng gập chưa có chuyển động gập: bảng MO của khung chỉ có tịnh tiến và xoay quanh trục nòng."""
from kit import *
import math,bmesh
import phu_kien_chung as C
TEN_KHAU='Súng lục polymer (Glock 17)'
DAI=2.08
WS=.125   # nửa bề dày khóa trượt
ZT,ZB=.10,-.10   # mặt trên, mặt dưới khóa trượt
VAT_LIEU_RIENG={'R_nhua':dict(ten='Glock Frame Polymer',kieu='nhua',mau='3E4145')}   # nhựa khung trong ảnh mẫu sáng hơn N một chút, gần màu khóa trượt
GAN={'kinh':(.40,0,ZT),'dau':(2.075,0,0,.066)}

# ---------------- khóa trượt ----------------
def _mc_truot(zt=ZT,zb=ZB,w=WS,wt=.075,zv=.047): return mc2(zt,zb,wt,(w,zv),(w,zb+.012),w-.012)
def khoa_truot():
    bo('khoa_truot')
    o=moi(than,[(0,_mc_truot(.074,ZB,.112,.062,.04)),(.035,_mc_truot()),(1.775,_mc_truot()),(1.86,_mc_truot(.062,ZB,.088,.05,.03))],'S')
    lug=moi(than,[(1.725,mc2(ZB+.01,-.236,.085,(.1,-.115),(.1,-.212),.07)),(1.80,mc2(ZB+.01,-.236,.085,(.1,-.115),(.1,-.212),.07)),
                   (1.86,mc2(ZB+.01,-.226,.065,(.078,-.12),(.078,-.2),.052))],'S')            # mũi khóa trượt ôm thanh dẫn hướng
    dao=[moi(hop,.865,.11,.41,.2,.26,'S',-.07,0)]                                               # cửa thoát vỏ: khoét mặt trên và hông phải
    for x0 in(.10,1.36):
        for i in range(7):
            for s in(-1,1): dao.append(moi(hop,x0+i*.05,-.02,.017,.15,.032,'S',s*WS,0))         # khía kéo khóa trượt, trước và sau
    dao.append(moi(tru,(1.6,0,0),(1.95,0,0),.079,'S',10))                                       # lỗ nòng ở mũi
    khoet(o,*dao)
    khoet(lug,moi(tru,(1.6,0,-.147),(1.95,0,-.147),.044,'S',10))                                 # lỗ thanh dẫn hướng
    tam([(.55,.028),(.74,.028),(.745,.05),(.56,.054)],.012,'S',-WS-.004,.004)                   # móc đẩy vỏ, hông phải
def ngam_mac_dinh():
    bo('ngam_sau')
    o=moi(tam,[(.07,ZT-.02),(.07,.153),(.125,.155),(.19,ZT-.02)],.13,'S',0,.008)
    khoet(o,moi(hop,.12,.157,.14,.05,.034,'S',0,0))                                               # khe ngắm chữ U
    bo('ngam_truoc')
    tam([(1.695,ZT-.02),(1.735,.156),(1.795,.156),(1.81,ZT-.02)],.05,'S',0,.006)
# ---------------- nòng ----------------
def _ong_nong(x_dau,mieng=True):
    hop(.865,.022,.40,.146,.124,'S',0,.01)                                                       # buồng đạn lộ qua cửa thoát vỏ
    hop(.86,-.085,.2,.06,.07,'S',0,.008)                                                        # vấu khóa dưới buồng
    tien([(1.065,.084),(1.10,.084),(1.105,.074),(x_dau,.074)],'S',10)
def nong():
    bo('nong');_ong_nong(1.70);ong(1.70,1.866,.074,.046,'S',10);tien([(1.79,.047),(1.80,.047)],'D',10)
def nong_ren():
    bo('pk_nong_ren');_ong_nong(1.88)
    bd=[(1.88,.074),(1.885,.066)]
    for i in range(6): x=1.89+i*.029;bd+=[(x,.066),(x+.01,.059),(x+.019,.059),(x+.029,.066)]
    tien(bd+[(2.066,.066)],'S',8);ong(2.066,2.076,.066,.043,'S',10);tien([(2.06,.043),(2.067,.043)],'D',10)
def dan_huong():
    bo('dan_huong');tien([(1.2,.03),(1.83,.03),(1.84,.036),(1.852,.036)],'S',8,-.147);tien([(1.851,.014),(1.854,.014)],'D',6,-.147)
# ---------------- khung polymer ----------------
LUNG=[(-.055,-.945),(-.062,-.88),(-.033,-.77),(.02,-.68),(.07,-.58),(.105,-.50),(.14,-.42),(.163,-.36),(.175,-.30)]          # lưng tay cầm, dưới lên
TRUOC=[(.60,-.47),(.555,-.52),(.535,-.57),(.53,-.63),(.48,-.68),(.45,-.72),(.44,-.77),(.40,-.83),(.38,-.87),(.375,-.93)]  # sống trước, trên xuống
def khung():
    bo('khung')
    o=moi(tam,[(-.02,ZB),(1.725,ZB),(1.725,-.225),(1.125,-.225),(1.095,-.255),(.66,-.255),(.40,-.24),(.12,-.17),(.03,-.138),(-.02,-.125)],.22,'R_nhua',0,.014)
    khoet(o,*[moi(hop,1.53,-.175,.4,.022,.04,'R_nhua',s*.11,0) for s in(-1,1)])                       # rãnh ray dưới mũi
    v=moi(tam,[(.62,-.25),(1.08,-.25),(1.095,-.29),(1.16,-.49),(1.13,-.527),(.73,-.507),(.66,-.47),(.60,-.44)],.11,'R_nhua',0,.012)
    khoet(v,moi(tam,[(.70,-.27),(1.02,-.27),(1.04,-.30),(1.045,-.462),(1.0,-.474),(.75,-.462),(.70,-.42)],.3,'R_nhua',0,0))  # lòng vòng cò
    tam([(.20,-.20),(.45,-.25),(.62,-.30)]+TRUOC+[(.36,-.965),(.32,-.98),(0,-.98)]+LUNG+[(.17,-.24),(.14,-.19)],.29,'R_nhua',0,.03)  # tay cầm
    tc=PARTS['khung'][-1]
    pn=[(.135,-.42),(.43,-.52)]+[(x-.085,z) for x,z in TRUOC if z<-.55 and z>-.90]+[(.30,-.90),(.02,-.90)]+[(x+.07,z) for x,z in LUNG if -.88<z<-.42]
    khoet(tc,*[moi(tam,pn,.018,'R_nhua',s*.145,0) for s in(-1,1)])                                  # ô nhám hai bên tay cầm (lõm nông, không dựng hạt nhám)
    for x,z in((.761,-.126),(.785,-.202)): chot(x,z,.11,.014,'S',.006)                          # chốt cò, chốt khối khóa
def chi_tiet_khung():
    bo('chot_thao');tam([(.905,-.122),(.96,-.122),(.958,-.205),(.91,-.205)],.24,'S',0,.006)
    bo('lay_khoa');tam([(.50,-.104),(.60,-.104),(.612,-.15),(.535,-.162),(.50,-.135)],.02,'S',-.12,.005)
    bo('nut_bang');hop(.53,-.42,.12,.06,.31,'R_nhua',0,.008)
    bo('co');dai([(.775,-.29),(.795,-.34),(.825,-.39),(.86,-.428),(.89,-.44)],.046,.055,'R_nhua',0,False,.006)
    tam([(.795,-.32),(.822,-.33),(.85,-.385),(.86,-.41),(.845,-.41),(.815,-.37)],.016,'R_nhua',0,.003)  # lá an toàn giữa cò
# ---------------- băng đạn ----------------
DX=-.228   # độ nghiêng băng đạn: x đổi bao nhiêu khi z giảm 1
def _bang(day,de):
    """Băng đạn hai hàng. day: đáy thân (z). de: (dày đế, chìa ra trước/sau)."""
    f=lambda x,z:(x+DX*(-.12-z),z)
    than_=[f(.255,-.12),f(.555,-.12),f(.555,day),f(.255,day)]
    o=moi(tam,[f(.255,-.115),f(.50,-.115),f(.555,-.14),f(.555,day),f(.255,day)],.205,'R_nhua',0,.012)
    khoet(o,moi(hop,*f(.5,-.40),.045,.05,.24,'R_nhua',0,0))                                          # khe ăn nút giữ băng
    dd,ch=de;a,b=f(.235-ch,day),f(.575+ch*.5,day)
    tam([(a[0],day+.01),(b[0],day+.01),(b[0]+.01,day-dd*.5),(b[0]-.01,day-dd),(a[0]+.01,day-dd),(a[0]-.005,day-dd*.5)],.235,'R_nhua',0,.012)   # đế băng
    tien([(f(.27,0)[0],.046),(f(.42,0)[0],.046),(f(.47,0)[0],.033),(f(.50,0)[0],.012)],'C',8,-.07)                     # viên trên cùng
def dan_17(): bo('pk_dan_17');_bang(-.98,(.03,.015))
def dan_33(): bo('pk_dan_33');_bang(-1.29,(.04,.025))
def dan_trong():
    bo('pk_dan_trong');_bang(-1.06,(.02,.0))
    cx,cz=.27,-1.33
    tru((cx,-.17,cz),(cx,.17,cz),.28,'R_nhua',16);tru((cx,-.18,cz),(cx,-.165,cz),.2,'R_nhua',16);tru((cx,-.19,cz),(cx,-.175,cz),.06,'R_nhua',8)   # trống, nắp, núm lên dây
    tru((cx,-.005,cz),(cx,.005,cz),.286,'R_nhua',16)                                             # gờ ghép hai nửa trống
    tam([(-.03,-1.04),(.36,-1.04),(.38,-1.10),(.36,-1.13),(-.01,-1.13)],.26,'R_nhua',0,.014)          # cổ nối băng với trống
    for s in(-1,1): hop(cx-.2,cz+.13,.05,.17,.03,'R_nhua',s*.175,.006,-25)                          # khóa kẹp hai nửa trống
# ---------------- phụ kiện khác ----------------
def dau_bu():
    bo('pk_dau_bu')
    s1=mc2(.105,-.228,.07,(.122,.05),(.118,-.2),.088);s2=mc2(.075,-.21,.055,(.10,.035),(.10,-.185),.072)
    o=moi(than,[(1.872,s1),(2.06,s1),(2.25,s2)],'S')
    khoet(o,*[moi(hop,x,.09,.03,.18,.13,'S',0,0) for x in(2.08,2.15)]+[moi(tru,(1.8,0,0),(2.4,0,0),.05,'S',10)]+[moi(tru,(1.93,-.2,-.14),(1.93,.2,-.14),.018,'S',6)])
def bang_gap():
    bo('pk_bang_de')
    o=moi(hop,-.08,-.22,.17,.20,.20,'S',0,.012);khoet(o,moi(hop,-.08,-.22,.09,.10,.3,'S',0,0))
    tru((-.13,0,-.11),(-.13,0,-.095),.03,'S',8)                                                  # chốt bản lề
    bo('pk_bang_gap')
    o=moi(tam,[(-.165,-.125),(-.98,-.105),(-.98,-.24),(-.165,-.27)],.07,'R_nhua',0,.012)
    khoet(o,*[moi(tam,p,.2,'R_nhua',0,0) for p in([(-.25,-.16),(-.42,-.155),(-.42,-.225),(-.25,-.232)],[(-.48,-.153),(-.62,-.15),(-.62,-.218),(-.48,-.222)],[(-.68,-.147),(-.83,-.143),(-.83,-.212),(-.68,-.216)])])
    b=moi(tam,[(-.94,-.09),(-1.06,-.085),(-1.12,-.12),(-1.10,-.60),(-1.04,-.635),(-.98,-.60),(-.94,-.30)],.15,'R_nhua',0,.02)
    khoet(b,moi(tam,[(-1.0,-.33),(-1.05,-.33),(-1.06,-.55),(-1.03,-.57),(-.99,-.40)],.3,'R_nhua',0,0),moi(tru,(-1.03,-.2,-.24),(-1.03,.2,-.24),.03,'R_nhua',8))
def op_lung():
    bo('pk_op_lung')
    d=[(x-.036,z) for x,z in LUNG[::-1] if -.92<z<-.33]
    dai(d,.06,.33,'R_nhua',0,False,.014)
    for s in(-1,1): tam([(x+.02,z) for x,z in d]+[(x+.19,z) for x,z in d[::-1]],.022,'R_nhua',s*.156,.006)
    for s in(-1,1): tru((.155,s*.15,-.35),(.155,s*.17,-.35),.012,'D',6)
def _vanh(lop,m):
    """Vành rỗng nối các vòng đa giác nằm ngang: lop = [(z, [(x,y)...])], vòng ngoài trên xuống rồi vòng trong dưới lên."""
    bm=bmesh.new();R=[[bm.verts.new((x,y,z)) for x,y in p] for z,p in lop];n=len(R[0])
    for a,b in zip(R,R[1:]+R[:1]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return kit_xong(bm,m)
def _hcn(x1,x2,w,v): return [(x1+v,-w),(x2-v,-w),(x2,-w+v),(x2,w-v),(x2-v,w),(x1+v,w),(x1,w-v),(x1,-w+v)]
def pheu_bang():
    bo('pk_pheu_bang')
    _vanh([(-.90,_hcn(-.075,.445,.168,.05)),(-1.03,_hcn(-.115,.50,.215,.07)),(-1.03,_hcn(-.07,.455,.172,.05)),(-.90,_hcn(-.048,.43,.149,.035))],'R_nhua')
def ngam_cao():
    bo('pk_ngam_cao_sau')
    o=moi(tam,[(.065,ZT-.03),(.065,.22),(.205,.22),(.225,.17),(.225,ZT-.03)],.15,'S',0,.01)
    khoet(o,moi(hop,.14,.22,.2,.09,.045,'S',0,0))
    tam([(.04,ZT-.03),(.25,ZT-.03),(.25,ZT+.025),(.04,ZT+.025)],.19,'S',0,.008)                  # đế mộng đuôi én
    bo('pk_ngam_cao_truoc')
    tam([(1.70,ZT+.02),(1.70,.215),(1.79,.215),(1.81,.17),(1.81,ZT+.02)],.075,'S',0,.008);tru((1.715,-.036,.198),(1.715,-.041,.198),.009,'P',6)
    tam([(1.66,ZT-.03),(1.83,ZT-.03),(1.83,ZT+.03),(1.69,ZT+.045),(1.66,ZT+.02)],.13,'S',0,.008)
from kit import _xong as kit_xong
import bpy
PK={'dan_17':dan_17,'dan_33':dan_33,'dan_trong':dan_trong,'nong_ren':nong_ren,'dau_bu':dau_bu,'bang_gap':bang_gap,'op_lung':op_lung,'pheu_bang':pheu_bang,'ngam_cao':ngam_cao}
BI_DANH={'bang_de':'bang_gap','ngam_cao_sau':'ngam_cao','ngam_cao_truoc':'ngam_cao'}
KINH_CHUNG=('cham_do_nho','cham_do_hop')
def dung(ds):
    khoa_truot();ngam_mac_dinh();nong();dan_huong();khung();chi_tiet_khung()
    bay='bang_de' in ds              # chỉ kiểu chụp so (BAY) truyền tên này: giữ nguyên nòng và thước ngắm gốc trên thân
    xong=set()
    for p in ds:
        p=BI_DANH.get(p,p)
        if p in xong: continue
        xong.add(p)
        if p.startswith('kinh_'): k=p[5:];bo('pk_'+p);C.lap(k,GAN['kinh'])
        elif p=='dau_giam_thanh': bo('pk_dau_giam_thanh');C.lap('giam_thanh',GAN['dau'])
        else: PK[p]()
    if bay: return
    if 'nong_ren' in xong: xoa_bo('nong')
    if 'ngam_cao' in xong: xoa_bo('ngam_sau');xoa_bo('ngam_truoc')
CAU_HINH={'mac_dinh':['dan_17'],
 'bu_giat':['nong_ren','dau_bu','dan_33','pheu_bang','op_lung','kinh_cham_do_nho'],
 'bang_gap':['bang_gap','dan_trong','nong_ren','dau_giam_thanh','ngam_cao'],
 'tran':[]}
# kiểu chụp "so": phụ kiện bày rời đúng chỗ trong ảnh mẫu. Neo: điểm trên phụ kiện (ở vị trí lắp) và điểm ảnh tương ứng trên ảnh mẫu 1344x756
BAY={'dan_17':((.30,0,-.54),(645,575)),'dan_33':((.22,0,-.70),(748,570)),'dan_trong':((.27,0,-1.33),(878,642)),
 'nong_ren':((2.071,0,0),(1240,331.7)),'dau_bu':((2.25,0,0),(1043.3,393.3)),
 'bang_gap':((0,0,-.22),(338,400)),'bang_de':((0,0,-.22),(338,400)),'op_lung':((.06,0,-.62),(240,495)),'pheu_bang':((.19,0,-.96),(340,565)),
 'ngam_cao_sau':((.145,0,.22),(760,183)),'ngam_cao_truoc':((1.755,0,.215),(835,197)),
 'kinh_cham_do_nho':((.40,0,ZT),(482,176)),'kinh_cham_do_hop':((.40,0,ZT),(632,203))}   # giảm thanh dùng chung dài hơn món trong ảnh, không bày
THAO={'khoa_truot':(0,0,.45),'nong':(.35,0,.8),'pk_nong_ren':(.35,0,.8),'dan_huong':(.75,0,-.02),'co':(0,-.45,-.05),'lay_khoa':(0,-.45,.1),'chot_thao':(0,-.55,0),
 'nut_bang':(0,-.5,-.1),'ngam_sau':(-.1,0,.72),'ngam_truoc':(.1,0,.72),'ngam':(0,0,.75),'dan':(-.22,0,-.95),'pheu':(0,0,-.3),'op':(-.35,0,0),
 'pk_bang_de':(-.3,0,0),'bang':(-.55,0,0),'dau':(.45,0,0),'kinh':(0,0,.9)}
_L=-.32
MO={'khoa_truot':(_L,0,0),'ngam_sau':(_L,0,0),'ngam_truoc':(_L,0,0),'ngam':(_L,0,0),'kinh':(_L,0,0),'nong':(-.035,0,-.025),'dan':(-.17,0,-.75)}   # khóa trượt mở hết, băng đạn rút
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 17 độ, gần như chiếu song song.
# Mốc a: tâm miệng nòng; b: mép sau hông phải khóa trượt ở cao trục nòng (tính từ mép đứng sau x = 443,75 trong ảnh).
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=17,xa=100.0,nhin=(.93,0,-.4),a=(1.86,0,0),b=(0,-.1275,0),pa=(848.5,363.75),pb=(443.75,297.96),
             luoi=(-.2,2.0,-1.4,.4),den=((.93,0,-.4),2.4),vung_than=(430,245,870,548))

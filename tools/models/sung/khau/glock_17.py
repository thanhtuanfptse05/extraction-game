"""Glock 17 (tên làm việc; trong game đặt tên riêng): súng lục khung polymer, khóa trượt thép, băng đạn rời. Lượt 3 (25/12/2026): bản nhẹ mặt vát, in chi tiết từ bản nét.
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY (thiet-ke-2/sung/20-khau/anh-mau/02-glock-17.png) bằng máy ảnh ANH_MAU
và do/luoi.py, đổi điểm ảnh về tọa độ súng trên mặt phẳng của từng mặt (hông gần y = -0,125, mép xa y = +0,125).
Cỡ đặt theo súng thật: khóa trượt dài 186 mm (x = 0 ở đuôi khóa trượt, mặt trước khóa trượt x = 1,86). Bề dày ngang là số ước theo súng thật:
khóa trượt 25 mm, khung dưới khóa trượt 28 mm, tay cầm 28 mm, vòng cò 11 mm.
Góc máy kiểm bằng do/goc_may.py: trục nòng dốc 10,7 độ, vành miệng nòng elip 0,50 cho lệch 32 độ, chúc 17,5 độ; mốc MOC khớp ở 33/17.

Chia mảnh: khung, khoa_truot, nong (nòng ren, cổ nòng chuẩn súng lục), dan_huong, co, lay_khoa, chot_thao, nut_bang; de_ray chỉ có khi lắp kính, lúc đó khoa_truot đổi thành khoa_truot_ray (lưng có hốc phay sâu 4 mm để kính ngồi thấp).
Chỗ gắn: kinh (Mount_Optic, mặt ray của đế trên khóa trượt), dau (Mount_Muzzle), dan (Mount_Mag, nghiêng theo tay cầm),
và chỗ riêng của khẩu (CHO_THEM): bang (báng gập gắn sau tay cầm, Mount_Brace), ngam (cặp thước ngắm, Mount_Sight), op (ốp lưng tay cầm), pheu (phễu băng đạn).
Mỗi phụ kiện dựng ở chỗ lắp theo số đo trên ảnh rồi _ve_goc() đưa về quanh gốc = điểm gắn; khop.dung() đặt lại vào điểm gắn cùng tên.
Dựng thật: vai vát, khía kéo, cửa thoát vỏ, móc đẩy vỏ, hõm ngón cái, sống trước lượn ngón, rãnh ray, nút băng, lẫy. In từ bản nét: chấm nhám nổi của tay cầm, gân trước vòng cò, viền chốt, mép mòn, bóng khe.
Không dựng: chữ, logo trên thân.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu không nhất quán 3D hoàn toàn: dải mặt trên khóa trượt trong ảnh rộng hơn mức máy ảnh tìm được cho phép. Bản dựng theo đường bao.
- Súng trong ảnh thấp hơn Glock thật khoảng 20% khi đặt cỡ theo chiều dài; ở đây theo ảnh. Vì vậy cao (z) của các mốc MOC đọc từ ảnh, x và y theo súng thật.
- Chuẩn khớp cần cổ nòng ở miệng nòng, nên nòng của thân là nòng ren thò 12 mm, mặc định đậy vòng che ren; súng gốc trong ảnh nòng bằng mặt khóa trượt.
- Băng đạn bày rời trong ảnh nhỏ hơn chỗ chứa trong tay cầm khoảng 35%; băng đạn ở đây dựng vừa tay cầm.
- Hai kính chấm đỏ riêng của khẩu ở lượt 2 đã bỏ: khẩu dùng kính của bộ chung trên đế ray.
- Hông khóa trượt trong ảnh có mảng loang tam giác lớn; bản dựng để phẳng sạch theo khung phong cách.
Số đo kiểm (26/12/2026): góc máy ĐẠT (sai số mốc 3,4 px); thân trùng ảnh mẫu 94,4% (vùng thân, bỏ băng đạn bày rời); thân 3.602 tam giác, mặc định 4.894, lắp đủ 6.120 và 6.786; kiem_khop 14 món 81 cặp ĐẠT; kiem_lap ĐẠT."""
from kit import *
import math,sys
from mathutils import Vector,Matrix
import khop
import khoi_nhe as H,khoi_net as X
from phu_kien_net import vet
TEN_KHAU='Súng lục polymer (Glock 17)'
DAI=2.08
LOP='luc'
WS=.125            # nửa bề dày khóa trượt
ZT,ZB=.10,-.10     # mặt trên, mặt dưới khóa trượt
WK=.139            # nửa bề dày khung và tay cầm
ZH=.060            # đáy hốc phay trên lưng khóa trượt, chỉ có khi lắp kính
HOC=(.150,.760)    # hốc phay từ x tới x
ZR=ZH+khop.RAY_CAO+.01  # mặt ray của đế kính: chân kẹp ngồi trong hốc
NH='R_nhua'
TH='R_truot'
VAT_LIEU_RIENG={NH:dict(ten='Glock Frame Polymer',kieu='nhua',mau='404244'),TH:dict(ten='Glock Slide Steel',kieu='thep',mau='585A5E'),'R_thuoc':dict(ten='Glock Sight Polymer',kieu='nhua',mau='252627'),'R_ho':dict(ten='Glock Grip Recess',kieu='nhua',mau='2A2D30'),'R_dong':dict(ten='Glock Brass',kieu='thep',mau='C6A15E')}   # nhựa khung trong ảnh mẫu sáng hơn N một chút, gần màu khóa trượt

# ---------------- băng đạn: trục nghiêng theo tay cầm ----------------
DX=-.228                                   # x đổi bao nhiêu khi z giảm 1 (băng đạn nghiêng 12,8 độ)
BANG=dict(truoc=.525,sau=.245,w=.102,vat=.022)  # mặt cắt thân băng (x trước, x sau ở cao z = -0,12; nửa bề dày; vát)
def _xb(x,z): return x+DX*(-.12-z)
_TRUC=Vector((-DX,0,1)).normalized()        # trục băng đạn, hướng lên
_O_DAN=(round(_xb((BANG['truoc']+BANG['sau'])/2,-.943),4),0,-.943)   # tâm miệng ổ trên trục băng
KHOP=dict(dan=dict(sau=.878,rong=(.15,.102)),bang=dict(sau=.03))
CHO_THEM=dict(bang='Mount_Brace',ngam='Mount_Sight',op='Mount_Backstrap',pheu='Mount_Magwell')
DIEM={'Mount_Optic':(.455,0,ZR),'Mount_Muzzle':(1.986,0,0),
      'Mount_Mag':(_O_DAN,tuple(-_TRUC),(_TRUC.z,0,-_TRUC.x)),
      'Mount_Brace':((-.02,0,-.15),(-1,0,0),(0,0,1)),'Mount_Sight':((.13,0,ZT),(0,0,1),(1,0,0)),
      'Mount_Backstrap':((.06,0,-.58),(-.904,0,.427),(.427,0,.904)),'Mount_Magwell':((.16,0,-.98),(0,0,-1),(1,0,0)),
      'Grip':(.22,0,-.55),'SupportHand':(.25,.2,-.62),'MuzzlePoint':(1.986,0,0),'EjectPoint':(.875,-.10,.07),'AimPoint':(.13,0,ZT+.045)}
LAP_DUOC=dict(kinh=['cham_do_nho','cham_do_hop','cham_do_ong'],dau=['che_ren','bu','giam_thanh'],dan=['17','33','trong'],
              bang=['gap'],ngam=['thuong','cao'],op=['lung'],pheu=['bang'])
MAC_DINH=dict(dau='che_ren',dan='17',ngam='thuong')
CAU_HINH={'mac_dinh':[],
 'bu_giat':['dau_bu','dan_33','pheu_bang','op_lung','kinh_cham_do_nho'],
 'bang_gap':['bang_gap','dan_trong','dau_giam_thanh','kinh_cham_do_hop']}
TEN_CAU_HINH={'bu_giat':'Bù giật, băng 33 viên','bang_gap':'Báng gập, giảm thanh, băng trống'}
TEN_CHO=dict(ngam='Thước ngắm',op='Ốp lưng tay cầm',pheu='Phễu băng đạn')
TEN_MON=dict(dan_17='Băng 17 viên',dan_33='Băng 33 viên',dan_trong='Băng trống',dau_che_ren='Vòng che ren',dau_bu='Bù giật vuông',ngam_thuong='Thước thấp',ngam_cao='Thước cao',bang_gap='Báng gập',op_lung='Ốp lưng dày',pheu_bang='Phễu nạp nhanh')

def _kh(p,o,u):
    y,z=Vector(o).normalized(),Vector(u).normalized();x=y.cross(z).normalized();z=x.cross(y).normalized();M=Matrix((x,y,z)).transposed().to_4x4();M.translation=Vector(p);return M
def _ve_goc(ten,f):
    """Gọi f() (dựng món ở chỗ lắp, tọa độ súng) rồi đưa các khối vừa dựng về quanh gốc = điểm gắn `ten`, theo trục chuẩn của chỗ gắn."""
    ds=PARTS[CUR[0]];n=len(ds);f()
    p,o,u=khop.diem(sys.modules[__name__])[ten];M=_kh((0,0,0),*khop.HUONG.get(ten,(o,u)))@_kh(p,o,u).inverted()
    for ob in ds[n:]: ob.data.transform(M@ob.matrix_basis);ob.matrix_basis=Matrix()
def dat(o,m):
    """Dọn lưới rồi đưa vào bộ phận đang mở; lưới phải kín."""
    for gan in(.0025,.0015,.0008):                                    # gộp đỉnh sát nhau quá tay thì hở, thử lại với khoảng nhỏ hơn
        cu=o.data.copy();n,h=H.don(o,gan)
        if not h: return them(o,m)
        o.data=cu
    raise AssertionError(f'{CUR[0]}: {h} cạnh hở')
def doi(P): return P+[(-u,v) for u,v in P[::-1]]          # nửa mặt cắt (u >= 0) thành mặt cắt đối xứng
def hai(f): return [f(q) for q in(-1,1)]

# ---------------- khóa trượt ----------------
KHIA=[.09+.0495*i for i in range(7)]+[1.362+.0555*i for i in range(7)]      # tâm các rãnh kéo khóa trượt
CUA=[(.735,.3),(.735,.012),(.752,-.012),(.99,-.012),(1.022,.022),(1.022,.3)]    # cửa thoát vỏ (x,z)
def _mc_truot(w=WS,wt=.105,zt=ZT,zv=.065,zb=ZB): return doi([(w-.004,zb),(w,zb+.006),(w,zv),(wt,zt)])
def _min(P,ds,k=.25):
    """Bẻ mỗi góc trong ds thành hai: đường cong tròn hơn mà vẫn là mặt vát."""
    R=[]
    for i,p in enumerate(P):
        if i in ds:
            a,b=P[i-1],P[(i+1)%len(P)];R+=[(p[0]+(q[0]-p[0])*k,p[1]+(q[1]-p[1])*k) for q in(a,b)]
        else: R.append(p)
    return R
def khoa_truot(ray=False):
    """ray: bản có hốc phay ngồi đế kính; lưng thấp xuống nên kính nằm sát súng."""
    bo('khoa_truot_ray' if ray else 'khoa_truot')
    o=H.loft([(0,_mc_truot(.119,.095,ZT-.014,.056)),(.018,_mc_truot()),(1.79,_mc_truot()),(1.86,_mc_truot(.096,.074,ZT-.011,.047))],'x')
    o=H.gop(o,H.loft([(-.008,doi([(.066,-.094),(.078,-.08),(.078,.02),(.056,.042)])),(.02,doi([(.076,-.099),(.088,-.085),(.088,.028),(.062,.054)]))],'x'))     # nắp lưng
    dao=[H.dun(CUA,-.3,.012,'y'),H.dun([(.79 if x<.76 else x,z) for x,z in CUA],.0,.088,'y')]          # mép sau cửa có bậc như ảnh mẫu
    if ray: dao+=[H.hop(*HOC,-.3,.3,ZH,.3)]
    for x in KHIA: dao+=hai(lambda q:H.hop(x-.0135,x+.0135,q*(WS-.009),q*.2,-.2,.072))
    dao+=[H.dun(H.cham([(.545,.008),(.76,.008),(.76,.066),(.545,.066)],.022,(0,3)),-.2,-.103,'y')]     # hốc móc đẩy vỏ
    ZL=.035 if ray else .06
    dao+=[H.dun([(-.072,-.2),(.072,-.2),(.072,.01),(.05,ZL),(-.05,ZL),(-.072,.01)],.45,1.68,'x'),H.tien([(1.6,.082),(1.95,.082)],n=12)]   # lòng khóa trượt, lỗ nòng
    dat(H.tru(o,*dao),TH)
    bo('moc_vo')                                                                                      # móc đẩy vỏ và đầu chỉ báo
    dat(H.gop(H.hop(.583,.722,-.119,-.10,.012,.058,.003),H.hop(.683,.731,-.1235,-.10,.014,.057,.003)),'R_thuoc')
    dat(H.tien([(0,.014),(.012,.014),(.018,.008)],(.564,-.103,.037),'y',8,dau=-1),'P')
# ---------------- nòng ----------------
def nong():
    bo('nong')
    mc=doi([(.050,-.06),(.066,-.012),(.082,.030),(.094,.072),(.094,.082),(.084,ZT-.001)]);b=H.tru(H.loft([(.756,mc),(1.028,mc)],'x'),H.hop(.7,.798,.004,.3,-.2,.3))   # buồng đạn: hông lõm vào thấy bề sâu cửa, góc sau trái có bậc
    v=H.dun([(.79,-.05),(.98,-.05),(.98,-.10),(.945,-.122),(.905,-.10),(.86,-.09),(.84,-.122),(.80,-.122),(.78,-.09)],-.035,.035)        # vấu khóa hai răng
    t=H.tien([(1.0,.082),(1.05,.082),(1.07,.074),(1.78,.074),(1.80,.0795),(1.8665,.0795),(1.8695,.0695)],n=12)
    dat(H.tru(H.gop(b,v,t),H.tien([(1.5,.05),(1.95,.05)],n=10)),TH)
    khop.co_nong(DIEM['Mount_Muzzle'][0],LOP)
def dan_huong():
    bo('dan_huong');dat(H.tru(H.tien([(1.3,.03),(1.80,.03),(1.805,.056),(1.858,.056),(1.866,.048)],(0,0,-.15),n=12),H.tien([(1.84,.016),(1.95,.016)],(0,0,-.15),n=6)),TH)
# ---------------- khung polymer ----------------
def _tra(B,z):
    """Tra bảng [(z, giá trị)] từ trên xuống, nội suy thẳng."""
    if z>=B[0][0]: return B[0][1]
    for (a,p),(b,q) in zip(B,B[1:]):
        if a>=z>=b: return p+(q-p)*(a-z)/(a-b)
    return B[-1][1]
LUNG=[(-.1215,-.027),(-.140,-.004),(-.152,.024),(-.17,.058),(-.19,.085),(-.21,.105),(-.25,.13),(-.30,.139),(-.36,.132),(-.41,.120),(-.47,.101),(-.52,.081),(-.63,.022),(-.74,-.038),(-.80,-.062),(-.85,-.078),(-.92,-.083),(-.965,-.063),(-1.,-.035)]   # lưng tay cầm (z,x)
TRUOC=[(-.1215,.75),(-.21,.75),(-.376,.671),(-.45,.636),(-.49,.567),(-.53,.530),(-.575,.514),(-.607,.519),(-.632,.506),(-.665,.483),(-.71,.456),(-.742,.459),(-.768,.445),(-.80,.419),(-.845,.394),(-.878,.399),(-.905,.390),(-.94,.373),(-1.,.36)]   # sống trước
MEP=[(-.1215,.64),(-.21,.64),(-.376,.561),(-.56,.478),(-.71,.42),(-.90,.345),(-1.,.315)]      # mép trước của mặt hông
RONG_T=[(-.45,.055),(-.50,.075),(-.56,.088),(-1.,.088)]                                         # nửa bề rộng sống trước
DAY_W=[(-.905,WK),(-.94,.149),(-.985,.150),(-1.,.141)]                                              # đáy tay cầm loe ra
def _tay_mc(z):
    w,s,t,m,r=(_tra(B,z) for B in(DAY_W,LUNG,TRUOC,MEP,RONG_T));c=_tra([(-.1215,.014),(-.25,.062)],z)
    f=.4*(t-m)/max(.03,w-r);L=lambda q:[(s+c,q*w),(m-.022,q*w),(m+.014*f*2.5,q*(w-.014)),(t,q*r)]                 # góc trước vát hai nấc, góc lưng ba nấc
    return L(-1)+L(1)[::-1]+[(s+c*.29,w-c*.29-.001),(s,w-c-.003),(s,-w+c+.003),(s+c*.29,-w+c*.29+.001)]
Z_TAY=[-.1215,-.14,-.152,-.17,-.19,-.21,-.25,-.30,-.376,-.45,-.49,-.53,-.575,-.607,-.632,-.665,-.71,-.742,-.768,-.80,-.845,-.878,-.905,-.94,-.985,-1.]
def _tren_mc(zb,zm,w=WK,wt=.112,wb=.105,zt=-.104,zv=-.129): return doi([(wb,zb),(w,zm),(w,zv),(wt,zt)])
TREN=[(-.036,_tren_mc(-.134,-.127,.114,.100,.098,-.107,-.115)),(-.021,_tren_mc(-.140,-.130,WK-.003,.115,.13,-.104,-.121)),(.262,_tren_mc(-.140,-.130,WK-.003,.115,.13,-.104,-.121)),(.274,_tren_mc(-.246,-.192)),(1.283,_tren_mc(-.246,-.192)),(1.312,_tren_mc(-.24,-.185,.117,.10,.09))]
_mui=lambda w=.118,zb=-.243,wb=.085,zv=-.211: doi([(wb,zb),(w,zv),(w,-.112),(w-.01,-.104)])
MUI=[(1.28,_mui()),(1.79,_mui()),(1.86,_mui(.092,-.228,.048,-.175))]
RANH=[(.088,-.164),(.2,-.164),(.2,-.215),(.119,-.208),(.088,-.184)]                               # rãnh ray dưới mũi khung (y,z)
VONG_N=[(.64,-.235),(1.072,-.235),(1.070,-.29),(1.090,-.40),(1.124,-.505),(1.092,-.540),(.73,-.527),(.655,-.49),(.56,-.47),(.56,-.40)]
VONG_T=[(.668,-.30),(.70,-.2465),(.985,-.2465),(1.018,-.285),(1.027,-.32),(1.028,-.462),(.998,-.494),(.765,-.484),(.715,-.468),(.676,-.430),(.658,-.370)]
HOM=[(.222,-.290),(.262,-.250),(.352,-.226),(.500,-.215),(.575,-.243),(.520,-.310),(.432,-.374),(.335,-.372),(.255,-.340)]      # hõm ngón cái: vành (x,z)
DAY_H=[(.285,-.323),(.300,-.317),(.360,-.306),(.460,-.291),(.505,-.284),(.495,-.292),(.420,-.311),(.350,-.324),(.300,-.330)];SAU_H=.021      # lòng khe của hõm, độ sâu
LAY=(.478,.598);THAO_=(.92,-.172)
NUT=[(.452,-.372),(.60,-.383),(.585,-.462),(.438,-.448)]                                         # nút giữ băng
def _o_bang(z1=-1.05,z2=-.08,d=khop.LAN):
    """Lòng ổ băng đạn: đúng mặt cắt thân băng, nhỏ hơn 0,4 mm mỗi phía để băng lấn vào vách ổ."""
    t,s,w,c=BANG['truoc']-d,BANG['sau']+d,BANG['w']-d,BANG['vat'];return H.loft([(z,_bat(_xb(s,z),_xb(t,z),w,c)) for z in(z1,z2)],'z')
def _bat(x1,x2,w,c): return [(x1+c,-w),(x2-c,-w),(x2,-w+c),(x2,w-c),(x2-c,w),(x1+c,w),(x1,w-c),(x1,-w+c)]
def _tay(): return H.loft([(z,_tay_mc(z)) for z in Z_TAY],'z')
def khung():
    bo('khung')
    o=H.gop(_tay(),H.loft(TREN,'x'),H.loft(MUI,'x'),H.dun(VONG_N,-.055,.055,'y',.012))
    dem=H.cham(H.cham([(.834,-.112),(1.004,-.112),(.996,-.240),(.838,-.240)],.024),.008)
    o=H.gop(o,*hai(lambda q:H.dun(dem,q*.12,q*.1435,'y',.0035)))                                         # đệm lẫy tháo
    o=H.gop(o,*hai(lambda q:H.dun([(.452,-.183),(.605,-.183),(.605,-.198),(.59,-.206),(.468,-.206),(.452,-.198)],q*.12,q*.161,'y',.004)))   # gờ dưới lẫy khóa
    dao=[H.dun(_min(VONG_T,range(11)),-.3,.3,'y')]
    dao+=hai(lambda q:H.hop(LAY[0],LAY[1],q*.118,q*.2,-.18,-.05))                                      # hốc lẫy khóa trượt
    dao+=hai(lambda q:H.dun([(.920,-.130),(.952,-.130),(.924,-.205),(.892,-.205)],q*.13,q*.2,'y'))        # khe lẫy tháo
    dao+=hai(lambda q:H.dun([(q*u,v) for u,v in RANH],1.34,1.79,'x'))
    dao+=[H.hop(1.485,1.535,-.3,.3,-.3,-.222),H.tien([(1.6,.066),(1.95,.066)],(0,0,-.15),n=12)]            # khe ngang của ray, lỗ thanh dẫn hướng
    vanh=[(x+(x-u)*.3,z+(z-v)*.3) for (x,z),(u,v) in zip(HOM,DAY_H)];dao+=hai(lambda q:H.loft([(q*(WK+.3*SAU_H),vanh),(q*(WK-SAU_H),DAY_H)][::-q],'y'))
    dao+=hai(lambda q:H.dun(NUT,q*.09,q*.3,'y'))                                                       # hốc nút giữ băng
    dao+=[_o_bang()]
    dat(H.tru(o,*dao),NH)
def chi_tiet_khung():
    bo('chot_thao')
    for q in(-1,1): dat(H.dun([(.921,-.134),(.947,-.134),(.934,-.170),(.908,-.170)],q*.10,q*.142,'y',.003),'S')
    bo('lay_khoa');P=[(.110,-.106),(.147,-.106),(.156,-.117),(.150,-.123),(.158,-.133),(.152,-.139),(.158,-.149),(.151,-.155),(.151,-.176),(.110,-.176)]
    for q in(-1,1): dat(H.dun([(q*u,v) for u,v in P],.487,.578,'x',.003),'N')
    bo('nut_bang')
    for q in(-1,1): dat(H.giao(_tay(),H.dun(H._thu(NUT,.005),q*.085,q*.3,'y')),NH)
    bo('co')
    o=H.dun(_min([(.70,-.225),(.808,-.225),(.795,-.29),(.788,-.345),(.798,-.395),(.852,-.440),(.845,-.464),(.818,-.474),(.785,-.446),(.762,-.405),(.750,-.35),(.735,-.30),(.72,-.26)],(3,4,8,9)),-.034,.034,'y',.009)
    dat(H.tru(o,H.hop(.76,.95,-.013,.013,-.455,-.29)),NH)
    dat(H.dun([(.765,-.30),(.798,-.30),(.798,-.345),(.810,-.389),(.858,-.432),(.848,-.446),(.80,-.434),(.765,-.40)],-.010,.010,'y',.003),NH)      # lá an toàn giữa cò
def de_ray():
    """Đế ray nằm trong hốc phay của khóa trượt, chỉ có khi lắp kính."""
    bo('de_ray');khop.ray(.200,.710,ZR,'S',chim=.012)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Thước ngắm là món của chỗ 'ngam' (mặc định 'thuong'), nên thân không tự dựng thước. Thân trần tuyệt đối (co rỗng, chỉ kiem_khop dùng) có đế ray để kiểm mặt khớp."""
    k='kinh' in co or not co
    if 'kinh' not in co: khoa_truot()
    if k: khoa_truot(True)                                               # co rỗng (in chi tiết, kiểm khớp): dựng cả hai bản khóa trượt
    nong();dan_huong();khung();chi_tiet_khung()
    if k: de_ray()

# ---------------- bản nét của khung: mặt nhám, gân vòng cò, viền chốt ----------------
P_HONG=[(.215,-.425),(.445,-.468),(.305,-.862),(.05,-.852)]                                         # ô nhám hông (x,z)
P_CHU=[(.095,-.782),(.31,-.80),(.298,-.836),(.083,-.816)]                                            # thanh trơn trong ô nhám
P_TRUOC=[(-.528,-.606),(-.664,-.742),(-.799,-.877)]                                                 # ba ô nhám sống trước (z trên, z dưới)
def _noi_z(tram,bo=.012,r=.008):
    s=X.noi_mat([(z,[(y,x) for x,y in P]) for z,P in tram[::-1]],bo,r,muot=False);import numpy as np;q=lambda v:[v[2],v[1],v[0]]
    return X.S(lambda x,y,z:np.transpose(s.f(z.reshape(-1,1,1),y.reshape(1,-1,1),x.reshape(1,1,-1)),(2,1,0)),q(s.lo),q(s.hi))
def _nham(s,mat_na,truc,b=.0205):
    """Mặt nhám: trả về (nền tối bám mặt s, các hạt chóp cụt nổi 0,5 mm) trong vùng mặt nạ (0..1)."""
    import numpy as np
    tr=lambda B,z:np.interp(-z,[-a for a,_ in B],[v for _,v in B]).astype(np.float32)
    def cung(y,z):                                                    # đo dọc mặt cắt sống trước, để hạt không bị kéo dài trên hai mặt vát
        a=np.abs(y);r=tr(RONG_T,z);k=(tr(TRUOC,z)-tr(MEP,z))/(WK-r);return np.where(a<r,a,r+(a-r)*np.sqrt(1+k*k))
    def cao(x,y,z):
        u=((x+DX*z) if truc=='x' else cung(y,z) if truc=='truoc' else y)/b;h=z/(b*1.25);c=np.abs(np.cos(np.pi*(u+h))*np.cos(np.pi*(u-h)))
        return np.where(mat_na(x,y,z)>.5,np.clip((c-.42)/.26,-1,1)*.0055,-.006)
    nen=vet(s,X.S(lambda x,y,z:np.where(mat_na(x,y,z)>.5,-.004,.004).astype(np.float32),s.lo,s.hi))
    hat=X.S(lambda x,y,z:np.maximum((s.f(x,y,z)-cao(x,y,z))*.7,-s.f(x,y,z)-.006).astype(np.float32),s.lo-.006,s.hi+.006);return nen,hat
def net_khung():
    import numpy as np
    m=lambda a,b,v,d=.004:np.clip((v-a)/d,0,1)*np.clip((b-v)/d,0,1)
    o=X.noi(_noi_z([(z,_tay_mc(z)) for z in Z_TAY]),X.noi_mat(TREN,.008,.006,False),X.noi_mat(MUI,.008,.006,False),X.dun(X.pg(VONG_N,.02),-.055,.055,'y',.012),k=.012)
    dem=X.pg([(.838,-.110),(1.0,-.110),(.992,-.240),(.842,-.240)],.04)
    for q in(-1,1):
        o=o|X.dun(dem,q*.11,q*.1435,'y',.0035);o=o|X.dun([(.452,-.183),(.605,-.183),(.605,-.206),(.452,-.206)],q*.11,q*.161,'y',.004)
        o=X.cat(o,X.hop(LAY[0],LAY[1],q*.118,q*.2,-.18,-.05,.003),.004);o=X.cat(o,X.dun([(.920,-.130),(.952,-.130),(.924,-.205),(.892,-.205)],q*.13,q*.2,'y',.002),.003)
        o=X.cat(o,X.dun([(q*u,v) for u,v in RANH],1.34,1.79,'x',.003),.004);o=X.cat(o,X.dun(NUT,q*.09,q*.3,'y',.002),.002)
    o=X.cat(o,X.dun(X.pg(VONG_T,.03),-.3,.3,'y',.001),.010)
    o=X.cat(X.cat(o,X.hop(1.485,1.535,-.3,.3,-.3,-.222,.003),.004),X.tien([(1.6,.066),(1.95,.066)],(0,0,-.15)),.004)
    h=X.dun(HOM,-1,1,'y',.0005);g0=o;o=X.S(lambda x,y,z:np.maximum(g0.f(x,y,z),np.abs(y)-WK+np.clip(-h.f(x,y*0,z)*.42,-.004,SAU_H)).astype(np.float32),g0.lo,g0.hi)      # hõm ngón cái
    g=o;khe=X.S(lambda x,y,z:g.f(x,y,z)+np.float32(.0052),g.lo,g.hi);o=X.S(lambda x,y,z:g.f(x,y,z)+(.011*m(-.485,-.335,z)*m(-.043,.043,y)*m(1.045,2,x)*np.clip(np.cos(2*np.pi*z/.0165)*1.6-.2,0,1)).astype(np.float32),g.lo,g.hi)      # gân trước vòng cò
    c=X.dun([(BANG['sau'],-.12),(BANG['truoc'],-.12),(_xb(BANG['truoc'],-1.1),-1.1),(_xb(BANG['sau'],-1.1),-1.1)],-BANG['w']+.004,BANG['w']-.004,'y',.01);o=X.cat(o,c,.004)
    for x,z,r in((.755,-.147,.0165),(.782,-.206,.0205)): X.M('vien_chot','D',vet(g,X.dun(X.tron(x,z,r).difference(X.tron(x,z,r-.005)),-.2,.2,'y',.0005)),.002,2500)
    X.M('lo_op','D',vet(g,X.dun(X.tron(.176,-.362,.011),-.2,.2,'y',.0005)),.002,700)
    X.M('vach_op','D',vet(g,X.dun([(_tra(LUNG,z)+.058,z) for z in(-.38,-.47,-.63,-.80,-.90)]+[(_tra(LUNG,z)+.062,z) for z in(-.90,-.80,-.63,-.47,-.38)],-.2,.2,'y',.0005)),.0025,2500)      # đường ghép ốp lưng
    X.M('khe_tren','R',khe&X.hop(-.2,2,-.3,.3,-.395,0,.001),.0045,16000);X.M('khe_vong','R',khe&X.hop(.8,1.3,-.3,.3,-.7,-.30,.001),.0045,8000)
    X.M('khung','R_nhua',o,.0036,110000)
    V=X.dun(X.Polygon(P_HONG).difference(X.Polygon(P_CHU)),-1,1,'y',.0005);tr=lambda B,z:np.interp(-z,[-a for a,_ in B],[b for _,b in B]).astype(np.float32);t=o&X.hop(-.2,.62,-.2,.2,-.92,-.40,.001)
    hong=lambda x,y,z:(V.f(x,y*0,z)<0)*(np.abs(y)>WK-.03);truoc=lambda x,y,z:sum(m(b,a,z) for a,b in P_TRUOC)*(x>tr(MEP,z)+.008);lung=lambda x,y,z:m(-.90,-.41,z)*(x<tr(LUNG,z)+.05)*(np.abs(y)<.066)
    for ten,f,truc in(('hong',hong,'x'),('truoc',truoc,'truoc'),('lung',lung,'y')):
        nt,ht=_nham(t,f,truc);X.M('nen_'+ten,'R_ho',nt,.0026,12000);X.M('hat_'+ten,NH,ht,.0024,150000 if ten=='hong' else 70000)
def net_khoa_truot(ray=False):
    """Khóa trượt: khía kéo đã dựng thật ở bản nhẹ nên bản nét để phẳng (mép khía không bị in thành vết mòn), chỉ kẻ bóng ở vách sau mỗi khía."""
    b=X.noi_mat([(0,_mc_truot(.119,.095,ZT-.014,.056)),(.018,_mc_truot()),(1.79,_mc_truot()),(1.86,_mc_truot(.096,.074,ZT-.011,.047))],.006,.004,False)|X.dun([(-.088,-.09),(.088,-.09),(.088,.03),(.06,.052),(-.06,.052),(-.088,.03)],-.008,.04,'x',.004)
    b=X.cat(X.cat(b,X.dun(X.pg(CUA,.004),-.3,.012,'y',.001),.002),X.dun(X.pg([(.79 if x<.76 else x,z) for x,z in CUA],.004),0,.088,'y',.001),.002)
    if ray: b=X.cat(b,X.hop(*HOC,-.3,.3,ZH,.3,.001),.002);b=X.cat(b,X.dun(X.pg([(.545,.008),(.76,.008),(.76,.066),(.545,.066)],.02),-.2,-.103,'y',.002),.003)
    b=X.cat(X.cat(b,X.hop(.45,1.68,-.072,.072,-.2,.035 if ray else .05,.01),.003),X.tien([(1.6,.082),(1.95,.082)]),.004);X.M('truot',TH,b,.0036,40000)
    for x in KHIA: X.M('bong_khia','D',vet(b,X.hop(x-.0135,x-.0085,-.2,.2,-.2,.070,.0005)),.0025,1500)
    X.M('ghep_lung','D',vet(b,X.dun(X.pg([(-.094,-.2),(.094,-.2),(.094,.033),(.062,.058),(-.062,.058),(-.094,.033)]).difference(X.pg([(-.090,-.21),(.090,-.21),(.090,.031),(.060,.054),(-.060,.054),(-.090,.031)])),-.02,.003,'x',.0005)),.002,1500)
NET=dict(khung=net_khung,khoa_truot=net_khoa_truot,khoa_truot_ray=lambda:net_khoa_truot(True))

# ---------------- băng đạn (Mount_Mag) ----------------
def _than_bang(day,lo=4):
    """Thân băng hai hàng: thẳng theo trục nghiêng, vai thu về môi băng, hốc môi khoét thật, viên đạn trên cùng."""
    t,s,w,c=BANG['truoc'],BANG['sau'],BANG['w'],BANG['vat'];f=_xb
    o=H.loft([(z,_bat(f(xs,z),f(xt,z),ww,cc)) for z,xt,xs,ww,cc in [(day-.006,t,s,w,c),(-.31,t,s,w,c),(-.225,t-.006,s,.086,.02),(-.165,t-.03,s,.066,.014)]],'z')
    dao=[H.loft([(z,_bat(f(s+.02,z),f(t+.05,z),.046,.008)) for z in(-.235,-.1)],'z')]                                       # lòng môi băng, hở phía trước
    dao+=hai(lambda q:H.dun([(f(t,-.385)-.045,-.385),(f(t,-.385)+.05,-.385),(f(t,-.45)+.05,-.45),(f(t,-.45)-.045,-.45)],q*.050,q*.3))      # khấc ăn nút giữ băng ở góc trước
    T=[(f(.31,-.232),-.222),(f(.56,-.222),-.222),(f(.56,-.52),-.52)];g=T[1]
    dao+=hai(lambda q:H.loft([(q*.300,[(g[0]+(x-g[0])*8,g[1]+(z-g[1])*8) for x,z in T]),(q*(w+.0001),T),(q*(w-.016),[(g[0]+(x-g[0])*.1,g[1]+(z-g[1])*.1) for x,z in T])][::q],'y'))      # mặt vát tam giác ở vai trước
    a,b=-.47,day+.07
    if lo:
        r=lambda x1,x2,za,zb,sau:hai(lambda q:H.dun([(f(x1,za),za),(f(x2,za),za),(f(x2,zb),zb),(f(x1,zb),zb)],q*(w-sau),q*.3))
        dao+=r(s-.03,s+.040,-.36,day-.05,.007)+r(.378,.404,a,b,.007)+r(.432,.458,a,b,.007)                                             # bậc dọc sau lưng, hai rãnh để lại một gân giữa
        n=int((-.50-b)/.095)+1;dao+=[H.tien([(w-.012,.0125),(.3,.0125)],(f(.330,z),0,z),'y',6,dau=q) for z in(-.50-.095*i for i in range(n)) for q in(-1,1)]      # lỗ đếm đạn
    dat(H.tru(o,*dao),NH)
    x=f(.275,-.17);dat(H.tien([(x-.012,.040),(x-.004,.044),(x+.006,.044),(x+.010,.039),(x+.018,.039),(x+.024,.0435),(x+.150,.0425),(x+.152,.040),(x+.18,.037),(x+.203,.029),(x+.217,.018),(x+.222,.008)],(0,0,-.158),n=12),'R_dong')      # viên trên cùng, dưới khóa trượt
def _de(day,dd,ch,zt=-1.004):
    """Đế băng: hai bậc, mép vát, gờ bấm phía trước. day: đáy thân, dd: dày đế, ch: chìa ra."""
    f=_xb;zt=min(day+.004,zt);a,b=f(BANG['sau'],day)-.035-ch*.4,f(BANG['truoc'],day)+.028+ch
    o=H.loft([(zt-dd,_bat(a+.012,b-.016,.118,.03)),(zt-dd+.014,_bat(a,b-.002,.130,.034)),(zt-.012,_bat(a+.002,b,.130,.034)),(zt,_bat(a+.012,b-.012,.122,.03))],'z')
    o=H.tru(o,*hai(lambda q:H.hop(a+.05,b-.06,q*.124,q*.2,zt-dd*.62,zt-dd*.38)));dat(o,NH)
def dan_17(): _ve_goc('Mount_Mag',lambda:(_than_bang(-1.008),_de(-1.008,.036,.006)))
def dan_33(): _ve_goc('Mount_Mag',lambda:(_than_bang(-1.29),_de(-1.29,.06,.02)))
def _trong():
    _than_bang(-1.02,0);cx,cz=.19,-1.30;V=lambda r,n=14:H.vtron(r,n,cx,cz)
    vai=H.loft([(-1.12,_bat(-.10,.44,.15,.03)),(-1.045,_bat(-.09,.43,.15,.03)),(-1.004,_bat(-.035,.375,.125,.03))],'z')
    tr=H.loft([(-.165,V(.262)),(-.150,V(.28)),(-.012,V(.28)),(-.012,V(.268)),(.012,V(.268)),(.012,V(.28)),(.150,V(.28)),(.165,V(.262))],'y')
    o=H.gop(tr,vai,*hai(lambda q:H.tien([(.15,.205),(.178,.205),(.186,.193)],(cx,0,cz),'y',14,dau=q)))
    o=H.tru(o,*hai(lambda q:H.tien([(.174,.150),(.3,.150)],(cx,0,cz),'y',14,dau=q)))
    o=H.gop(o,*hai(lambda q:H.tien([(.16,.06),(.196,.06),(.204,.048)],(cx,0,cz),'y',8,dau=q)))
    k=[]
    for g in(62,150,-118,-32):                                                                      # khóa kẹp hai nửa trống
        a=math.radians(g);x,z=cx+.268*math.cos(a),cz+.268*math.sin(a);c,s=math.cos(a),math.sin(a)
        k.append(H.dun([(x+u*c-v*s,z+u*s+v*c) for u,v in((-.03,-.04),(.022,-.034),(.022,.034),(-.03,.04))],-.10,.10,'y'))
    dat(H.gop(o,*k),NH)
def dan_trong(): _ve_goc('Mount_Mag',_trong)
# ---------------- đầu nòng (Mount_Muzzle): mọc ra +X quanh gốc ----------------
def dau_che_ren():
    """Vòng che ren: trùm cổ nòng, khía thật quanh vòng."""
    r=khop.CO_NONG[LOP][0]-khop.LAN;o=H.tien([(-.112,.078),(-.106,.083),(-.012,.083),(.004,.074)],n=12)
    o=H.tru(o,*[H.dun([(.0785*math.cos(a)-.007*math.sin(a),.0785*math.sin(a)+.007*math.cos(a)),(.0785*math.cos(a)+.007*math.sin(a),.0785*math.sin(a)-.007*math.cos(a)),(.1*math.cos(a)+.009*math.sin(a),.1*math.sin(a)-.009*math.cos(a)),(.1*math.cos(a)-.009*math.sin(a),.1*math.sin(a)+.009*math.cos(a))],-.092,.1,'x') for a in (math.radians(30*i) for i in range(12))])
    dat(H.tru(o,H.tien([(-.2,r),(-.004,r)],n=10),H.tien([(-.1,.05),(.1,.05)],n=10)),TH)
def _bu():
    r=khop.CO_NONG[LOP][0]-khop.LAN;s=lambda k,zt,zb:doi([(.075*k,zb),(.122*k,zb+.05),(.122*k,.052),(.088*k,zt)])
    o=H.loft([(1.868,s(.97,.095,-.222)),(1.88,s(1,.10,-.23)),(2.17,s(1,.10,-.23)),(2.26,s(.86,.078,-.20))],'x')
    dao=[H.dun([(x,.0),(x+.042,.0),(x+.055,.2),(x+.013,.2)],-.3,.3) for x in(2.005,2.09,2.175)]                              # ba khe xả trên lưng, thông hai bên
    dao+=[H.tien([(1.8,r),(1.99,r)],n=10),H.tien([(1.9,.052),(2.24,.052),(2.27,.066),(2.4,.066)],n=10)]
    dao+=hai(lambda q:H.tien([(.112,.022),(.2,.022)],(1.935,0,-.14),'y',8,dau=q))+hai(lambda q:H.dun([(1.99,-.105),(2.20,-.105),(2.17,-.165),(1.99,-.165)],q*.113,q*.2,'y'))
    dat(H.tru(o,*dao),TH)
def dau_bu(): _ve_goc('Mount_Muzzle',_bu)
# ---------------- thước ngắm (Mount_Sight): cặp sau và trước trên khóa trượt ----------------
def _sau(cao,x1,x2,xd):
    """Thước sau: hộp vát hai vai, khe chữ U, đế mộng đuôi én thò hai bên."""
    z=ZT;o=H.giao(H.dun([(x1,z-.012),(x1,z+cao*.55),(x1+.014,z+cao),(x2,z+cao),(xd,z-.012)],-.2,.2),H.dun(doi([(.076,z-.02),(.076,z+cao*.40),(.056,z+cao+.002)]),-1,1,'x'))
    o=H.gop(o,H.dun(doi([(.09,z-.036),(.1215,z-.030),(.1045,z+.002)]),x1+.010,x2-.004,'x'))
    dat(H.tru(o,H.hop(-.5,.5,-.020,.020,z+cao-.030,z+1)),'R_thuoc')
def _truoc(cao,a,b,c,d,w=.03):
    z=ZT;dat(H.dun([(a,z-.012),(a,z+.012),(b,z+cao),(c,z+cao),(d,z+.012),(d,z-.012)],-w,w,'y',.006),'R_thuoc')
def _ngam_thuong(): _sau(.052,.064,.106,.116);_truoc(.060,1.695,1.722,1.785,1.825,.024)
def ngam_thuong(): _ve_goc('Mount_Sight',_ngam_thuong)
def _ngam_cao(): _sau(.125,.045,.100,.128);_truoc(.115,1.69,1.70,1.78,1.835,.034);dat(H.tien([(0,.011),(.006,.011)],(1.70,0,ZT+.09),'x',8,dau=-1),'P')
def ngam_cao(): _ve_goc('Mount_Sight',_ngam_cao)
# ---------------- báng gập (Mount_Brace) ----------------
def _gap():
    k=H.gop(H.dun(H.cham([(-.155,-.12),(.005,-.12),(.005,-.315),(-.155,-.315)],.022),-.10,.10,'y',.01),H.tien([(-.095,.036),(-.107,.036),(-.112,.028)],(-.10,0,0),'z',8))
    k=H.tru(k,H.hop(-.3,-.055,-.052,.052,-.29,-.145),*hai(lambda q:H.tien([(.092,.026),(.2,.026)],(-.045,0,-.215),'y',6,dau=q)));dat(k,'S')           # khối nối có khoang bản lề
    o=H.dun([(-.075,-.150),(-.16,-.128),(-.92,-.105),(-.92,-.205),(-.16,-.25),(-.075,-.285)],-.036,.036,'y',.010)
    L=[[(-.23,-.158),(-.39,-.153),(-.415,-.208),(-.255,-.213)],[(-.46,-.151),(-.62,-.146),(-.645,-.200),(-.485,-.206)],[(-.69,-.143),(-.83,-.139),(-.855,-.192),(-.715,-.198)]]
    o=H.gop(o,H.dun(H.cham([(-1.12,-.075),(-.90,-.082),(-.86,-.12),(-.86,-.215),(-.93,-.30),(-.985,-.60),(-1.03,-.645),(-1.12,-.63)],.018,(0,1,5,6,7)),-.045,.045,'y',.012))
    dao=[H.dun(H.cham(p,.012),-.2,.2) for p in L]+[H.dun(H.cham([(-1.075,-.235),(-.975,-.235),(-1.015,-.545),(-1.04,-.575),(-1.075,-.56)],.012),-.2,.2),H.tien([(-.2,.042),(.2,.042)],(-.965,0,-.165),'y',8)]
    dao+=[H.hop(-1.2,-1.106,-.2,.2,z-.008,z+.008) for z in (-.14-.055*i for i in range(9))]                                      # khía mặt tì vai
    dat(H.tru(o,*dao),NH)
    dat(H.tru(H.tien([(-.052,.058),(.052,.058)],(-.965,0,-.165),'y',10),H.tien([(-.2,.034),(.2,.034)],(-.965,0,-.165),'y',8)),'S')     # vòng thép lỗ dây đeo
def bang_gap(): _ve_goc('Mount_Brace',_gap)
# ---------------- ốp lưng tay cầm (Mount_Backstrap) ----------------
def _lung():
    """Ốp ôm lưng tay cầm: lấy chính mặt cắt tay cầm, nới ra sau 3 mm và hai bên 1,2 mm, rỗng ruột."""
    zs=[-.335,-.36,-.41,-.52,-.63,-.74,-.83,-.865];ng=[];tr=[]
    for z in zs:
        s,w=_tra(LUNG,z),WK;p=.022+.014*math.sin(math.pi*min(1,max(0,(-z-.40)/.44)))*1.;e=.012
        ng.append((z,[(s+.115,-w-e+.004),(s+.10,-w-e),(s+.05,-w-e),(s-p,-.062),(s-p,.062),(s+.05,w+e),(s+.10,w+e),(s+.115,w+e-.004),
                      (s+.115,w-khop.LAN),(s+.062,w-khop.LAN),(s+khop.LAN,w-.065),(s+khop.LAN,-w+.065),(s+.062,-w+khop.LAN),(s+.115,-w+khop.LAN)]))
    o=H.loft(ng,'z');o=H.tru(o,*[H.hop(-.4,_tra(LUNG,z)-.022-.006,-.045,.045,z-.005,z+.005) for z in ()],*hai(lambda q:H.tien([(.143,.012),(.3,.012)],(_tra(LUNG,-.37)+.075,0,-.37),'y',8,dau=q)))
    dat(o,NH)
def op_lung(): _ve_goc('Mount_Backstrap',_lung)
# ---------------- phễu băng đạn (Mount_Magwell) ----------------
def _pheu():
    """Phễu ôm đáy tay cầm, vai trước sau nhô cao, lòng loe dẫn băng."""
    n=H.loft([(-1.0,_bat(-.10,.405,.176,.05)),(-.985,_bat(-.112,.418,.186,.055)),(-.95,_bat(-.108,.415,.182,.055)),(-.905,_bat(-.098,.402,.158,.05))],'z')
    n=H.tru(n,H.dun([(.03,-.85),(.30,-.85),(.27,-.925),(.06,-.925)],-.3,.3))
    n=H.tru(n,H.loft([(z,[(s,y*(1 if abs(y)>.1 else 1)) for s,y in [(u+(khop.LAN if u<.15 else -khop.LAN),(abs(v)-khop.LAN)*(1 if v>0 else -1)) for u,v in _tay_mc(z)]]) for z in(-.88,-.92,-.95,-.985)],'z'))
    n=H.tru(n,H.loft([(-1.01,_bat(-.07,.375,.142,.035)),(-.98,_bat(-.045,.35,.125,.03))],'z'));dat(n,NH)
def pheu_bang(): _ve_goc('Mount_Magwell',_pheu)

PK=dict(dan={'17':dan_17,'33':dan_33,'trong':dan_trong},dau=dict(che_ren=dau_che_ren,bu=dau_bu),
        ngam=dict(thuong=ngam_thuong,cao=ngam_cao),bang=dict(gap=bang_gap),op=dict(lung=op_lung),pheu=dict(bang=pheu_bang))
# kiểu chụp "so": phụ kiện bày rời đúng chỗ trong ảnh mẫu. Neo: điểm trên phụ kiện (ở vị trí lắp) và điểm ảnh tương ứng trên ảnh mẫu 1344x756
BAY={'kinh_cham_do_nho':((.49,0,ZR),(478,172)),'kinh_cham_do_hop':((.49,0,ZR),(655,190)),'dau_giam_thanh':((2.3,0,0),(1118,492)),
 'dan_17':((.30,0,-.54),(645,575)),'dan_33':((.22,0,-.70),(748,570)),'dan_trong':((.19,0,-1.30),(925,640)),
 'dau_bu':((2.25,0,0),(1112,372)),'bang_gap':((0,0,-.22),(338,400)),'op_lung':((.06,0,-.62),(240,495)),'pheu_bang':((.19,0,-.96),(340,565)),
 'ngam_thuong':((.115,0,.162),(477.5,257.5)),'ngam_cao':((.15,0,ZT+.135),(792,181))}
THAO={'khoa_truot':(0,0,.35),'khoa_truot_ray':(0,0,.35),'moc_vo':(0,0,.35),'ngam':(0,0,.44),'de_ray':(0,0,.60),'kinh':(0,0,.78),'nong':(.55,0,.80),'dau':(.95,0,.80),'dan_huong':(.75,0,-.02),'co':(0,-.2,-.1),
 'lay_khoa':(0,-.2,.1),'chot_thao':(0,-.24,0),'nut_bang':(0,-.24,-.1),'dan':(-1.0,0,-.30),'pheu':(0,0,-.3),'op':(-.25,0,0),'bang':(-.55,0,.1)}
_L=-.32
MO={'khoa_truot':(_L,0,0),'khoa_truot_ray':(_L,0,0),'moc_vo':(_L,0,0),'de_ray':(_L,0,0),'ngam':(_L,0,0),'kinh':(_L,0,0),'nong':(-.035,0,-.025),'dau':(-.035,0,-.025),'dan':(-.17,0,-.75)}   # khóa trượt mở hết, băng đạn rút
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 17 độ, gần như chiếu song song.
# Mốc a: tâm miệng nòng; b: mép sau hông phải khóa trượt ở cao trục nòng (tính từ mép đứng sau x = 443,75 trong ảnh).
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=17,xa=100.0,nhin=(.93,0,-.4),a=(1.86,0,0),b=(0,-.1275,0),pa=(848.5,363.75),pb=(443.75,297.96),
             luoi=(-.2,2.0,-1.4,.4),den=((.93,0,-.4),2.4),vung_than=(430,245,870,548))
# Mốc kiểm góc máy: x, y theo Glock 17 thật (khóa trượt 186 mm, rộng 25,5 mm, hai thước ngắm cách 165 mm); z đọc từ ảnh (ảnh thấp hơn súng thật).
MOC=[((1.86,0,0),(847.5,362.5),'tâm miệng nòng'),((1.765,0,.171),(822.5,323.5),'đỉnh thước trước'),((.115,0,.170),(477.5,257.5),'đỉnh thước sau'),
     ((0,-.1275,-.10),(444,325),'góc sau dưới hông phải khóa trượt'),((1.86,-.1275,-.10),(831,393.5),'góc trước dưới hông phải khóa trượt'),
     ((-.055,-.14,-.945),(434,519),'góc sau đáy tay cầm, hông phải'),((1.14,-.055,-.51),(692.5,459),'góc trước dưới vòng cò, hông phải')]

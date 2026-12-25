"""Khẩu 12: M4A1 (tên làm việc; tên trong game đặt sau). Súng trường thân nhôm, ray trên phẳng, nòng 368 mm.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/12-m4a1.png): tìm máy ảnh, nắn ảnh
về mặt phẳng của súng ở từng bề dày (mặt gần y = -w, mặt xa y = +w, trục y = 0), đọc số, rồi chồng bóng dáng.
x = 0 ở đuôi ống đệm (ống báng); miệng nòng ở x = 7,0 (700 mm, đặt cỡ theo nòng thật 368 mm, khớp ảnh trong 2%).
Chất: H nhôm thân máy, S thép, P thép sáng, A nhôm băng đạn, C đồng, N nhựa, D đen.
Bộ phận gốc: ong_dem, than_tren, tay_keo, khoa_nong, nap_bui, nong, than_duoi, co, tay_cam.
Phụ kiện: pk_bang_* (báng), pk_op_* (ốp lót tay), pk_dan_* (băng đạn), dựng sẵn ở vị trí lắp.
Kính, đầu nòng: bộ dùng chung, chỉ khai chỗ gắn ở GAN. Nhóm gắn dưới nòng: không làm (chủ dự án bỏ 25/12/2026).

Phụ kiện trong ảnh mẫu, theo thứ tự ảnh: báng hộp, báng khung, báng ngắn có hộp đệm; ốp gân tròn, ốp bốn ray có lỗ,
ốp khe gắn có ray trên; băng nhôm 30 viên, băng nhựa có cửa sổ, băng trống. Báng và ốp trong ảnh mẫu kèm một đoạn ống đệm:
đoạn đó là ống đệm của thân, nên báng không dựng lại nó (vùng đó trừ ra khi chồng bóng dáng).

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục y) là số ước theo súng thật cùng loại; ảnh ba phần tư không đo được.
- Ốp bốn ray 1.452 tam giác, báng ngắn 940, ốp gân 896: quá trần TẠM 800 một phụ kiện (răng ray bốn mặt, lỗ khoét thật).
  Cấu hình "trong" 7.448 tam giác (kính lăng kính và giảm thanh dùng chung chiếm 1.460): quá trần TẠM 6.000.
- Khối trích khí cao hơn lòng ốp khe và ốp bốn ray một chút: phần trên khuất trong đế ray, chân dưới lộ khoảng 3 mm.
- Băng trống dựng là trụ 12 cạnh nằm dọc nòng như ảnh mẫu, mặt cắt chưa có các gân nhỏ của ảnh.
- Lược bỏ: chữ khắc trên khóa nòng, vân nhám chi tiết trên tay cầm, ốc nhỏ trên ốp khe, nút chỉnh đèn bên trong kính.
- Thân trên, cửa thoát vỏ, nút trợ đẩy đơn giản hơn ảnh mẫu."""
from kit import *
import math
TEN_KHAU='M4A1';DAI=7.6
# Màu riêng: so màu từng vùng với ảnh mẫu (trung vị mặt hông, ảnh chụp kiểu so), chỉnh màu gốc cho lệch dưới 15 mỗi kênh.
VAT_LIEU_RIENG={'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='77797D'),'R_ray':dict(ten='Black Anodized Rail',kieu='thep',mau='434548'),
 'R_nhom':dict(ten='Magazine Aluminium',kieu='thep',mau='868B8F'),'R_nhua':dict(ten='Grey Polymer',kieu='nhua',mau='44474A'),'R_op':dict(ten='Handguard Polymer',kieu='nhua',mau='2A2B2D')}

def than_sung():
    # ---- ống đệm: báng trượt trên ống này ----
    bo('ong_dem')
    tien([(0,.105),(.015,.125),(1.40,.125)],'H',12)
    tam([(.0,-.08),(.0,-.235),(.95,-.235),(1.04,-.12),(1.04,-.08)],.07,'H',0,.01)        # gân chống xoay dưới ống
    tien([(1.38,.15),(1.39,.16),(1.47,.16),(1.48,.15)],'H',12)                          # đai ốc khóa
    tien([(1.47,.17),(1.53,.17)],'H',12)                                                # tấm đuôi
    # ---- thân trên ----
    bo('than_tren')
    s=mc2(.225,-.10,.08,(.115,.19),(.115,-.07),.1)
    o=moi(than,[(1.53,s),(3.50,s)],'H')
    khoet(o,moi(tam,[(2.56,.01),(3.33,.01),(3.33,.16),(2.56,.16)],.12,'H',-.115,0))     # cửa thoát vỏ khoét thật
    hop(2.69,.25,1.62,.05,.21,'H',0,.01)                                                # đế ray
    for i in range(15): hop(2.105+i*.1,.30,.055,.05,.21,'H',0,0)                        # răng ray
    hop(1.79,.27,.12,.12,.21,'H',0,.012)                                                # tai sau che tay kéo
    tien([(1.53,.045),(1.56,.06),(2.25,.105),(2.32,.1)],'H',8,z=.03,y=-.09)             # ống trợ đẩy
    tam([(2.31,.03),(2.36,.2),(2.55,.25),(2.6,.2),(2.55,.01)],.08,'H',-.13,.012)        # gờ hất vỏ
    tru((2.5,-.12,.04),(3.45,-.12,.04),.015,'S',6)                                      # chốt nắp che bụi
    nut=[(3.42,.2),(3.43,.255)]
    for i in range(5): x=3.45+i*.045;nut+=[(x,.255),(x+.01,.243),(x+.02,.243),(x+.03,.255)]
    nut+=[(3.68,.255),(3.69,.21),(3.71,.2)];tien(nut,'H',16)                            # đai ốc nòng có gân
    # ---- tay kéo lên đạn ----
    bo('tay_keo')
    hop(1.67,.2,.48,.08,.1,'H',0,.01);hop(1.53,.205,.09,.08,.27,'H',0,.015);hop(1.76,.255,.28,.11,.07,'H',-.13,.012)
    # ---- khóa nòng (thấy qua cửa thoát vỏ) ----
    bo('khoa_nong')
    tien([(2.5,.07),(2.52,.085),(3.30,.085),(3.32,.07)],'P',10,z=.08)
    # ---- nắp che bụi (đang mở, treo dưới cửa) ----
    bo('nap_bui')
    tam([(2.53,.03),(3.30,.03),(3.30,-.25),(2.53,-.25)],.02,'H',-.135,.006)
    # ---- nòng, ống trích khí, khối trích khí ----
    bo('nong')
    tien([(x,r*.95) for x,r in((3.68,.133),(3.875,.133),(3.93,.102),(5.917,.102),(5.95,.092),(6.133,.092),(6.15,.103),(6.55,.103),(6.555,.097),(6.57,.097),(6.575,.101),(6.742,.101),(6.77,.09),(6.995,.09),(7.0,.084))],'R_nong',10)
    ong(6.99,7.0,.08,.045,'R_nong',10);tien([(6.99,.045),(6.995,.045)],'D',10)
    for a,b in(((3.65,.253),(4.1,.253)),((4.1,.253),(4.38,.213)),((4.38,.213),(5.1,.213))): tru((a[0],0,a[1]),(b[0],0,b[1]),.018,'P',6)
    than([(5.07,mc(.265,-.11,.11,.6,.6,.2,.2)),(5.18,mc(.265,-.11,.11,.6,.6,.2,.2))],'S');hop(5.085,-.16,.07,.09,.07,'S',0,.008)
    hop(5.29,.205,.26,.1,.11,'S',0,.01)
    than([(5.41,mc(.26,-.11,.11,.6,.6,.2,.2)),(5.54,mc(.26,-.11,.11,.6,.6,.2,.2))],'S')
    o=moi(hop,5.495,-.16,.16,.11,.14,'S',0,.012);khoet(o,moi(tru,(5.51,-.2,-.19),(5.51,.2,-.19),.03,'S',8))
    # ---- thân dưới ----
    bo('than_duoi')
    tam([(1.53,-.10),(3.46,-.10),(3.46,-.22),(3.40,-.22),(3.40,-.56),(2.62,-.56),(2.62,-.49),(1.80,-.475),(1.66,-.40),(1.57,-.30)],.22,'H',0,.014)
    o=moi(tam,[(2.62,-.20),(3.40,-.20),(3.40,-.60),(3.32,-.71),(2.67,-.825),(2.62,-.825)],.28,'H',0,.016)
    khoet(o,moi(tam,[(2.70,-.15),(3.32,-.15),(3.32,-.95),(2.70,-.95)],.22,'H',0,0))       # giếng băng đạn rỗng thật
    dai([(2.10,-.48),(2.12,-.78),(2.22,-.815),(2.64,-.795)],.045,.1,'H')                  # vòng cò
    chot(1.85,-.22,.11,.04,'H',.01,8);chot(2.06,-.31,.11,.035,'H',.01,8);chot(2.32,-.36,.11,.022,'H',.01,6)
    tru((2.62,-.14,-.33),(2.62,-.17,-.33),.035,'H',8)                                    # nút nhả băng
    bo('co')
    tam([(2.25,-.49),(2.28,-.56),(2.30,-.64),(2.35,-.72),(2.33,-.62),(2.32,-.55),(2.31,-.49)],.05,'S',0,.008)
    bo('tay_cam')
    tam([(1.80,-.47),(2.08,-.48),(2.09,-.77),(2.04,-.84),(2.05,-.92),(1.95,-1.03),(1.86,-1.15),(1.81,-1.30),(1.81,-1.36),(1.79,-1.45),(1.55,-1.41),(1.36,-1.35),(1.35,-1.31),(1.50,-1.03),(1.64,-.78)],.26,'N',0,.05)
    for q in(-1,1): tam([(1.72,-.62),(1.94,-.62),(1.82,-1.25),(1.48,-1.28)],.02,'N',q*.128,.006)   # mảng nhám hai bên

# ---------------- báng (trượt trên ống đệm; mép trước ống báng ở x = 1,03) ----------------
def _ong_bang(x1,x2,zt,zb,w):
    """Ống báng ôm ống đệm: mặt cắt tám điểm, mặt trên vát rộng."""
    s=mc2(zt,zb,w*.55,(w,zt-.07),(w,zb+.05),w*.8);than([(x1,no(s,-.03)),(x1+.04,s),(x2,s)],'N')
def bang_hop():
    bo('pk_bang_hop')
    _ong_bang(-.6,1.03,.15,-.2,.145)
    tam([(-.67,.05),(-.55,.08),(-.53,-.2),(-.53,-.93),(-.6,-.955),(-.67,-.92)],.3,'N',0,.035)          # đế báng
    tam([(-.695,.02),(-.66,.03),(-.66,-.91),(-.695,-.9)],.28,'N',0,.01)                                 # đệm cao su
    o=moi(tam,[(-.53,-.19),(.75,-.19),(.72,-.33),(.70,-.45),(.30,-.45),(.10,-.56),(.05,-.62),(-.40,-.86),(-.53,-.93)],.2,'N',0,.02)
    khoet(o,moi(hop,-.08,-.32,.38,.035,.4,'N',0,0))                                                       # khe dây đeo xuyên
    tru((-.23,-.11,-.51),(-.23,.11,-.51),.04,'D',8);tru((-.23,-.12,-.51),(-.23,-.1,-.51),.065,'N',8)
    hop(.52,-.46,.1,.12,.06,'N',0,.01);hop(.8,-.24,.24,.1,.16,'N',0,.012)                               # cần chỉnh, khối khóa
def bang_khung():
    bo('pk_bang_khung')
    _ong_bang(-.55,1.03,.17,-.1,.15);hop(.25,-.135,1.4,.07,.2,'R_nhua',0,.01);hop(.83,-.22,.36,.18,.22,'R_nhua',0,.015)
    for x in(-.2,.55): hop(x,-.09,.24,.035,.31,'D',0,0)                                                  # khe ray dưới ống
    tam([(-.57,.1),(-.5,.17),(-.4,.17),(-.4,-1.0),(-.48,-1.0),(-.52,-.9),(-.54,-.5),(-.57,0)],.32,'R_nhua',0,.035)
    o=moi(tam,[(-.4,-.13),(.57,-.13),(.57,-.53),(.46,-.55),(-.12,-.93),(-.4,-1.0)],.16,'R_nhua',0,.02)
    khoet(o,moi(tam,[(-.25,-.22),(.38,-.22),(-.25,-.78)],.4,'R_nhua',0,0),moi(tam,[(-.02,-.85),(.27,-.6),(.3,-.64),(.01,-.89)],.4,'R_nhua',0,0))
    tam([(-.07,-.27),(.38,-.17),(.40,-.22),(-.05,-.31)],.08,'R_nhua',-.06,.01)                                 # cần khóa má
def bang_ngan():
    bo('pk_bang_ngan');D=lambda P:[(.04+(x-.04)*.9-.41,-.23+(z+.23)*.9-.10) for x,z in P];X=lambda x:x-.41
    o=moi(tam,D([(-.24,.05),(-.17,.22),(-.05,.235),(.05,.2),(.317,.0),(.29,-.1),(.12,-.62),(.07,-.69),(-.2,-.69),(-.24,-.62)]),.22,'R_nhua',0,.03)
    for q in(-1,1): khoet(o,moi(tam,D([(-.05,.17),(.11,.16),(.17,.05),(.11,-.06),(-.05,-.04)]),.08,'R_nhua',q*.11,0),moi(tam,D([(-.15,-.2),(-.03,-.2),(-.03,-.5),(-.11,-.6),(-.15,-.5)]),.08,'R_nhua',q*.11,0))
    bd=[(X(.33),.13),(X(.35),.15)]
    for i in range(3): x=.44+i*.14;bd+=[(X(x),.15),(X(x+.01),.138),(X(x+.04),.138),(X(x+.05),.15)]
    bd+=[(X(.9),.15),(X(.91),.17),(X(1.5),.17),(X(1.52),.15)];tien([(x,r*.87) for x,r in bd],'R_nhua',10,z=-.05)                   # hộp đệm
    ong(X(1.48),X(1.52),.135,.115,'R_nhua',10,z=-.05)
    hop(X(1.13),-.23,.56,.16,.18,'R_nhua',0,.02);hop(X(.9),-.34,.15,.08,.12,'R_nhua',0,.012)
    tru((X(.06),0,-.28),(X(1.25),0,-.28),.033,'S',8);tru((X(.2),0,-.1),(X(.4),0,-.1),.04,'S',8)
    tru((X(1.48),-.04,-.15),(X(1.58),-.04,-.15),.03,'S',6)
# ---------------- ốp lót tay (từ đai ốc nòng tới trước khối trích khí) ----------------
def op_gan():
    bo('pk_op_gan')
    bd=[(3.66,.22),(3.71,.27)];n=9;b=(5.42-3.72)/n
    for i in range(n): x=3.72+i*b;bd+=[(x+.012,.27),(x+b-.035,.27),(x+b-.02,.257)]
    bd+=[(5.42,.26),(5.47,.26),(5.5,.245)];tien(bd,'R_op',10)
    for i in range(6): tru((4.06+i*.24,0,.24),(4.06+i*.24,0,.272),.04,'D',6)                       # lỗ tản nhiệt
    ong(5.47,5.505,.245,.18,'R_op',12);tien([(5.47,.18),(5.475,.18)],'D',12)
def _rang(x1,x2,z,rong,n,xoay=0):
    """Một thanh ray: đế và n răng, quay quanh trục nòng một góc xoay (độ)."""
    k=len(bo_nay());hop((x1+x2)/2,z-.03,x2-x1,.06,rong,'R_ray',0,.006);b=(x2-x1)/n
    for i in range(n): hop(x1+(i+.5)*b,z+.022,b*.55,.044,rong,'R_ray',0,0)
    R=Matrix.Rotation(math.radians(xoay),4,'X')
    for o in bo_nay()[k:]: o.data.transform(R)
def op_ray():
    bo('pk_op_ray')
    o=moi(than,[(3.72,mc(.15,-.15,.18,.5,.5,.25,.25)),(3.76,mc(.18,-.18,.18,.5,.5,.25,.25)),(5.79,mc(.18,-.18,.18,.5,.5,.25,.25))],'R_ray')
    khoet(o,*[moi(tru,(3.93+i*.19,-.3,.09),(3.93+i*.19,.3,.09),.045,'R_ray',6) for i in range(9)])             # lỗ tản nhiệt xuyên
    for a in(0,90,180,270): _rang(3.78,5.75,.245,.15,15,a)
    ong(5.75,5.8,.18,.13,'R_ray',12);tien([(5.75,.13),(5.755,.13)],'D',12)
def op_khe():
    bo('pk_op_khe')
    s=lambda k:mc2(.27*k,-.17*k,.12*k,(.19*k,.18*k),(.19*k,-.1*k),.12*k)
    o=moi(than,[(3.73,s(1)),(5.80,s(1)),(5.88,s(.85))],'S')
    khoet(o,*[moi(hop,4.33+i*.37,z,.3,h,.6,'S',0,.012) for i in range(4) for z,h in((.13,.05),(-.03,.05))])   # khe gắn
    _rang(3.75,5.80,.31,.17,21)
    for x in(3.82,3.99): oc(x,-.15,.2,.03)
# ---------------- băng đạn (đặt sẵn trong giếng đạn) ----------------
def _bang_cong(sau,truoc,y=0,m='R_nhom'):
    tam(sau+truoc[::-1],.22,m,y,.012)
def dan_nhom():
    bo('pk_dan_nhom');T=lambda P:[(2.70+(x-2.84)*.86,z-.05-max(0,x-3.3)*.15*max(0,-z-1)) for x,z in P]
    sau=T([(2.84,-.1),(2.80,-.5),(2.76,-.9),(2.79,-1.35),(2.86,-1.76)]);tr=T([(3.5,-.14),(3.47,-.5),(3.46,-.82),(3.48,-1.2),(3.52,-1.54)])
    _bang_cong(sau,tr)
    for t in(.12,.4,.68): dai([(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for a,b in zip(sau[1:],tr[1:])],.06,.24,'R_nhom')   # gân dọc
    tam([sau[-1],tr[-1],(tr[-1][0]+.02,tr[-1][1]-.07),(sau[-1][0]+.02,sau[-1][1]-.08)],.25,'N',0,.015)             # đế băng
    tru((2.78,0,-.13),(3.18,0,-.17),.05,'C',8)
def dan_nhua():
    bo('pk_dan_nhua');T=lambda P:[(2.73+(x-2.82)*.88,z-.05) for x,z in P]
    sau=T([(2.82,-.1),(2.77,-.45),(2.73,-.75),(2.76,-1.3),(2.80,-1.75)]);tr=T([(3.45,-.14),(3.43,-.45),(3.42,-.75),(3.47,-1.2),(3.55,-1.5)])
    _bang_cong(sau,tr,m='R_nhua')
    for t in(.0,.95): dai([(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for a,b in zip(sau[2:],tr[2:])],.07,.25,'R_nhua')
    for k in(2,3): dai([sau[k],tr[k]],.05,.25,'R_nhua')                                                           # gân ngang
    tam([sau[-1],tr[-1],(tr[-1][0]+.03,tr[-1][1]-.08),(sau[-1][0]-.02,sau[-1][1]-.08)],.27,'R_nhua',0,.02)
    tam(T([(2.88,-.78),(2.94,-.78),(2.96,-1.36),(2.9,-1.36)]),.225,'C',0,0)                                   # cửa sổ thấy đạn
    tru((2.78,0,-.13),(3.18,0,-.17),.05,'C',8)
def dan_trong():
    bo('pk_dan_trong');X=lambda x:x-.38;Z=lambda z:z-.2
    tam([(X(3.08),Z(.03)),(X(3.6),Z(-.01)),(X(3.58),Z(-.62)),(X(3.06),Z(-.62))],.22,'N',0,.015)            # cổ băng
    tien([(X(2.95),.42),(X(3.0),.53),(X(3.18),.55),(X(3.2),.58),(X(3.4),.58),(X(3.42),.55),(X(3.62),.53),(X(3.67),.42)],'N',12,z=Z(-1.08))
    tien([(X(3.66),.25),(X(3.7),.22)],'N',12,z=Z(-1.08));hop(X(3.3),Z(-.62),.62,.1,.3,'N',0,.015)
    tru((2.78,0,-.13),(3.18,0,-.17),.05,'C',8)
PK=dict(bang=dict(hop=bang_hop,khung=bang_khung,ngan=bang_ngan),op=dict(gan=op_gan,ray=op_ray,khe=op_khe),dan=dict(nhom=dan_nhom,nhua=dan_nhua,trong=dan_trong))
CAU_HINH={'mac_dinh':['bang_hop','op_gan','dan_nhom'],'chien_thuat':['bang_khung','op_khe','dan_nhua','kinh_holo','dau_chup_lua'],
 'trong':['bang_ngan','op_ray','dan_trong','kinh_lang_kinh','dau_giam_thanh'],'tran':[]}
import phu_kien_chung as C
def phu_kien(p):
    n,l=p.split('_',1)
    if n in('kinh','dau'): bo('pk_'+p);C.lap(l,GAN[n])
    else: PK[n][l]()
def dung(ds):
    than_sung()
    for p in ds: phu_kien(p)
# kiểu chụp "so": mỗi phụ kiện của khẩu bày rời đúng chỗ trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_hop':((1.40,0,0),(336,172.5)),'bang_khung':((1.40,0,0),(271,296)),'bang_ngan':((1.02,0,-.03),(198,427.5)),
 'op_gan':((3.70,0,0),(912,165)),'op_ray':((3.70,0,0),(868,235)),'op_khe':((3.70,0,0),(825,312)),
 'dan_nhom':((2.957,0,-.15),(285,492)),'dan_nhua':((2.98,0,-.15),(392,520)),'dan_trong':((2.8,0,-.25),(502,550))}
THAO=dict(ong_dem=(-.7,0,0),than_tren=(0,0,.6),tay_keo=(-.6,0,.9),khoa_nong=(.2,0,1.1),nap_bui=(0,-.5,0),nong=(1.7,0,.25),co=(0,0,-.6),tay_cam=(-.3,0,-1.0),bang=(-2.2,0,0),op=(1.0,0,1.15),dan=(0,0,-1.6))
MO=dict(khoa_nong=(-.55,0,0),tay_keo=(-.45,0,0),dan=(0,0,-1.2))
GAN={'kinh':(2.69,0,.325),'dau':(7.0,0,0,.09)}
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 31 độ, chúc 22 độ, gần như chiếu song song. Tìm từ ba mốc độc lập: dốc trục nòng trên ảnh,
# hướng rãnh ray (trục y) và độ dẹt miệng nòng; góc xoay thừa 0,07 độ. Mốc a: tâm miệng nòng, b: tâm đuôi ống đệm.
ANH_MAU=dict(co=(1344,756),yaw=31,pitch=22,xa=100.0,nhin=(3.5,0,0),a=(7.0,0,0),b=(0,0,0),pa=(989,456),pb=(366,316),luoi=(-.2,7.2,-1.6,.6))

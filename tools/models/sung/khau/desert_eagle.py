"""Súng lục hạng nặng (tên làm việc: Desert Eagle). Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/01-desert-eagle.png (chủ dự án đưa 25/12/2026, không nằm trong repo).
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này: điểm ảnh trên các đường bao, đổi về tọa độ súng bằng do/may_anh.py (mặt phẳng y = ±nửa bề dày
của bộ phận chứa đường đó). Không lấy từ khẩu nào khác. Chiều dài thật đặt cỡ: 273 mm từ đuôi chắn búa tới miệng nòng (bản nòng 6 inch).
x = 0 ở đuôi khóa trượt (mép dưới), nòng về +X, z = 0 là trục nòng, bên phải súng là -Y. 1 = 100 mm.
Bề dày ngang (trục Y) là SỐ ƯỚC theo súng thật: khóa trượt 28 mm, khung trên 26 mm, khung tay cầm 22 mm, ốp tay cầm thêm 4 mm mỗi bên.
Chất: R_thep (thép súng sáng hơn S một chút, khai ở VAT_LIEU_RIENG), C đồng (đầu đạn), N nhựa và cao su, G gỗ, D đen lòng nòng.
Bộ phận gốc: khung, khoa_truot, an_toan, nong, bua, co, lay_khoa. Nòng và khóa trượt là hai mảnh như súng thật: nòng có ray, đầu ruồi và khối đầu nòng,
khóa trượt ôm dưới nòng và lùi khi bắn. Phụ kiện pk_<chỗ gắn>_<loại>: optay (ốp tay cầm), dan (băng đạn), nong (nòng thay).
Kính ngắm, hãm giật, giảm thanh: dùng chung (phu_kien_chung.py, luồng Thiết kế súng); ở đây chỉ khai chỗ gắn GAN.

Máy ảnh của ảnh mẫu: lệch 33 độ, chúc 16,5 độ, chiếu gần song song; góc xoay thừa -0,25 độ. Góc gợi ý 38/17 không khớp ảnh này
(cạnh dài của thân dốc 0,16 đến 0,20 trên ảnh, góc 38/17 cho 0,23). Thân trùng bóng dáng ảnh mẫu 89,5% khi bỏ phụ kiện bày rời
(do/chong.py với --vung 395,240,880,552 cho 85%, vì khung đó lấn vào hai băng đạn bày rời).

LỖI ĐÃ BIẾT:
- Bề dày ngang (trục Y) là số ước. Ảnh mẫu không thật đúng hình học: mặt đầu nòng trông hẹp hơn bề dày ước, mép trên khóa trượt nhô dần về trước
  và mặt trên nòng hạ dần về trước. Ở đây theo ảnh: mặt trên khóa trượt cao dần 4 mm, mặt trên nòng hạ 3,5 mm.
- Đầu ruồi thấp hơn ảnh mẫu khoảng 3 mm (ảnh mẫu vẽ đầu ruồi cao vượt hẳn khe ngắm sau).
- Giếng băng đạn sâu 38 mm, kém đạn thật 2 mm, để thành trước và sau tay cầm còn đủ dày.
- Ảnh mẫu cho thấy lòng tay cầm tối khi chưa lắp ốp; bản dựng sáng hơn vì đèn phòng chụp chiếu vào lòng giếng.
- Ốp đen trơn: mặt nhám lấm tấm của ảnh mẫu là vân bề mặt, không dựng. Ốp cao su là hai tấm và một dải bọc trước có gờ ngón tay, không liền một khối.
- Búa chỉ có một vị trí: kiểu mo không xoay được quanh trục ngang, nên khi khóa trượt lùi, búa nằm trong khóa trượt.
- Khối đầu nòng rộng 26 mm, cao 38 mm, không tròn: chân trùm của đầu nòng dùng chung lộ một chút trên mặt khối.
- Trong dung(), kiểu so được nhận ra bằng việc có cả hai băng đạn (BAY bày mọi phụ kiện): khi đó vẫn dựng nòng gốc cạnh nòng dài."""
from kit import *
import math
WS,WK,WT,WG=.14,.13,.05,.11      # nửa bề dày: khóa trượt, khung trên, vòng cò, khung tay cầm (số ước)
def S2(zt,zb,w,top=.55,vt=.045,vd=.025,bot=.8):
    """Mặt cắt tám điểm của khối thép: mặt trên rộng top*w, vát trên cao vt, vát dưới cao vd."""
    return mc2(zt,zb,w*top,(w,zt-vt),(w,zb+vd),w*bot)
# ---------------- khung ----------------
def khung():
    bo('khung')
    tren=moi(tam,[(-.22,-.292),(-.215,-.27),(-.14,-.243),(-.04,-.19),(-.06,-.06),(.0,-.05),(.03,-.222),(.05,-.225),(1.0,-.232),(1.73,-.165),(2.11,-.145),
                  (2.11,-.295),(1.6,-.29),(1.37,-.30),(1.25,-.32),(.60,-.33),(.10,-.36),(.028,-.302),(-.087,-.286)],2*WK,'R_thep',0,.016)
    cam=moi(tam,[(.03,-.30),(.10,-.36),(.15,-.42),(.16,-.50),(.12,-.60),(.035,-.79),(-.035,-.957),(-.07,-1.116),(-.075,-1.17),(-.055,-1.246),(.47,-1.273),
                 (.54,-1.22),(.58,-1.20),(.595,-1.158),(.575,-1.11),(.553,-1.064),(.584,-.963),(.634,-.758),(.635,-.70),(.62,-.62),(.62,-.31)],2*WG,'R_thep',0,.016)
    khoet(cam,moi(tam,[(.30,-.43),(.55,-.43),(.52,-.60),(.456,-.88),(.40,-1.09),(.145,-1.09),(.152,-.89),(.21,-.62),(.26,-.47)],.5,'R_thep',0,0),   # cửa sổ tay cầm khi chưa lắp ốp
          moi(tam,_gieng(.012),.18,'R_thep',0,0))                                                                                     # giếng băng đạn thông từ dưới lên
    khoet(tren,moi(tam,_gieng(.012),.18,'R_thep',0,0))
    vc=moi(tam,[(.60,-.30),(1.25,-.32),(1.21,-.37),(1.18,-.46),(1.15,-.56),(1.155,-.62),(1.11,-.665),(1.05,-.685),(.89,-.675),(.71,-.665),(.62,-.68),(.60,-.55)],2*WT,'R_thep',0,.012)
    khoet(vc,moi(tam,[(.71,-.37),(.98,-.34),(1.07,-.355),(1.09,-.47),(1.07,-.575),(.93,-.595),(.77,-.578),(.70,-.484)],.4,'R_thep',0,0))
    oc(.62,-.68,WG,.028)                                                                                                          # nút nhả băng đạn
    for x,z in((.10,-.20),(.40,-.27)): oc(x,z,WK,.018)                                                                            # chốt khung
TRUC=math.radians(8)                                 # độ nghiêng của giếng băng đạn theo tay cầm (đo trên mép cửa sổ)
def _gieng(no=0.,z0=-.27,z1=-1.40):
    """Tiết diện (x, z) của giếng băng đạn: hình bình hành nghiêng theo tay cầm, sâu 38 mm (đạn .50 dài 40 mm, lược 2 mm để thành tay cầm còn đủ dày)."""
    t=math.tan(TRUC);xb=lambda z:.09+t*(z+1.2)
    return [(xb(z0)-no,z0),(xb(z0)+.38+no,z0),(xb(z1)+.38+no,z1),(xb(z1)-no,z1)]
# ---------------- khóa trượt ----------------
def khoa_truot(ngam=True):
    bo('khoa_truot')
    k=moi(than,[(0,S2(.115,-.22,WS)),(.88,S2(.155,-.22,WS))],'R_thep')
    for v in k.data.vertices:                      # đuôi khóa trượt vát: mép trên lùi về trước 7 mm
        if v.co.x<.01: v.co.x=.025+.06*(v.co.z+.22)/.38
    dao=[]
    for i in range(12):                            # rãnh khía tay kéo, khoét thật hai bên
        x=.12+i*.062;zt=.06 if x>.46 else -.03
        for q in(-1,1): dao.append(moi(hop,x,(zt-.215)/2,.026,zt+.215,.05,'R_thep',q*(WS+.012),0,-6))
    khoet(k,*dao)
    than([(.86,S2(-.06,-.225,WS,.7,.02,.02)),(1.74,S2(-.03,-.16,WS,.7,.02,.02)),(2.11,S2(-.025,-.145,WS,.7,.02,.02))],'R_thep')   # hai má ôm dưới nòng
    if not ngam: return
    o=moi(tam,[(.09,.10),(.09,.16),(.16,.17),(.17,.22),(.33,.225),(.35,.13),(.33,.10)],.16,'R_thep',0,.012)                    # thước ngắm sau
    khoet(o,moi(hop,.27,.22,.2,.05,.04,'R_thep',0,0))
def an_toan():
    bo('an_toan')
    for q in(-1,1):
        tam([(.14,.02),(.17,.08),(.25,.11),(.40,.12),(.45,.09),(.45,-.0),(.40,-.05),(.22,-.06),(.15,-.03)],.03,'R_thep',q*(WS+.015),.01)
        tam([(.30,.02),(.40,.07),(.44,.06),(.44,.0),(.38,-.03)],.03,'R_thep',q*(WS+.04),.008)
        tru((.205,q*(WS+.025),.02),(.205,q*(WS+.045),.02),.035,'R_thep',8);hop(.205,.02,.06,.01,.02,'D',q*(WS+.045),0,35)   # ốc xẻ rãnh
# ---------------- nòng ----------------
def nong(dai=0.,ngam=True):
    """Nòng cố định có ray, đầu ruồi và khối đầu nòng. dai: phần nối dài thêm phía trước (nòng dài). ngam=False: bỏ đầu ruồi khi lắp kính."""
    B=lambda zt,zb:S2(zt,zb,.115,.42,.085,.03,.7)        # vát trên rộng: mặt vát hắt sáng như ảnh mẫu
    than([(.45,B(.15,-.095)),(1.3,B(.13,-.08)),(2.12+dai,B(.115,-.05))],'R_thep')
    xd=1.27;xc=2.13+dai;tam([(xd,.10),(xd+.03,.135),(xc,.135),(xc,.10)],.15,'R_thep',0,.008)          # ray gắn kính trên nòng: đế và răng
    n=int((xc-xd-.04)/.1)
    for i in range(n): tam([(xd+.035+i*.1,.13),(xd+.045+i*.1,.165),(xd+.105+i*.1,.165),(xd+.115+i*.1,.13)],.17,'R_thep',0,.008)   # răng rộng, rãnh hẹp như ray thật
    tam([(.58,-.08),(.58,-.16),(.64,-.19),(.70,-.16),(.70,-.08)],.08,'R_thep',0,.01)                    # vấu khóa dưới đuôi nòng
    F=lambda zt,zb,w=WS:S2(zt,zb,w,.55,.05,.06,.55)                      # cùng bề rộng hai má khóa trượt: mép hông chạy liền
    x0=2.10;x1=2.40+dai;k=moi(than,[(x0,F(.115,-.29)),(x1,F(.115,-.29)),(x1+.04,F(.07,-.18,.12))],'R_thep')
    khoet(k,moi(tru,(x1-.25,0,0),(x1+.2,0,0),.062,'R_thep',10));tien([(x1-.18,.062),(x1-.17,.062)],'D',10)
    if not ngam: return
    tam([(x1-.17,.12),(x1-.17,.15),(x1,.15),(x1,.12)],.09,'R_thep',0,.006);tam([(x1-.11,.14),(x1-.09,.21),(x1-.04,.255),(x1-.005,.25),(x1,.14)],.05,'R_thep',0,.008)   # đầu ruồi: đế và lưỡi
def bua():
    bo('bua');tam([(-.03,-.14),(-.11,-.08),(-.175,.04),(-.165,.08),(-.05,.075),(.01,-.0),(.02,-.12)],.09,'R_thep',0,.01)
    for i in range(4): hop(-.15+i*.03,.08,.014,.014,.1,'R_thep',0,0)          # khía trên cựa búa
def co():
    bo('co');dai([(.70,-.36),(.71,-.42),(.75,-.49),(.80,-.55),(.84,-.59)],.045,.05,'R_thep',0,False,.008)
def lay_khoa():
    bo('lay_khoa');tam([(.97,-.24),(1.14,-.235),(1.16,-.30),(1.15,-.37),(1.10,-.37),(1.08,-.28),(.97,-.27)],.02,'R_thep',-(WK+.012),.006);oc(1.12,-.33,WK+.02,.025)
# ---------------- phụ kiện riêng ----------------
def _op_vien():
    return [(.16,-.40),(.58,-.40),(.60,-.70),(.55,-.97),(.50,-1.13),(.03,-1.13),(.02,-1.0),(.06,-.80),(.12,-.58)]
def optay_tron():
    bo('pk_optay_tron')
    for q in(-1,1):
        tam(_op_vien(),.04,'N',q*(WG+.02),.012);tru((.30,q*(WG+.03),-.80),(.30,q*(WG+.045),-.80),.07,'N',12);oc(.30,-.80,WG+.04,.02)
def optay_go():
    bo('pk_optay_go')
    for q in(-1,1):
        tam(_op_vien(),.045,'G',q*(WG+.022),.015)
        for z in(-.58,-1.02): oc(.32 if z>-.8 else .25,z,WG+.045,.022)
def optay_cao_su():
    bo('pk_optay_cao_su')
    for q in(-1,1): tam(_op_vien(),.06,'N',q*(WG+.03),.02)
    t=math.tan(TRUC)
    p=[(.64,-.66),(.69,-.72),(.65,-.79),(.67,-.86),(.63,-.92),(.64,-.99),(.59,-1.06),(.56,-1.11),(.53,-1.11),(.56,-.70)]           # bọc trước có ba gờ ngón tay
    tam(p,2*WG+.1,'N',0,.02)
def dan(dai_them=0.,ten='7'):
    bo('pk_dan_'+ten);t=math.tan(TRUC);xb=lambda z:.09+t*(z+1.2);z1=-1.24-dai_them
    tam([(xb(-.27),-.27),(xb(-.27)+.365,-.27),(xb(z1)+.365,z1),(xb(z1),z1)],.17,'R_thep',0,.01)
    if dai_them: tam([(xb(z1+.2)-.03,z1+.2),(xb(z1+.2)+.395,z1+.2),(xb(z1)+.41,z1),(xb(z1)-.045,z1)],.215,'R_thep',0,.012)   # ống bọc nối dài
    hop(xb(z1-.02)+.18,z1-.02,.44+(.06 if dai_them else 0),.05,.20+(.04 if dai_them else 0),'R_thep',0,.012,-8)
    for i in range(6): hop(xb(-.45-i*.11)+.08,-.45-i*.11,.022,.022,.172,'D',0,0)
    tien([(xb(-.24)+.05,.058),(xb(-.24)+.22,.058),(xb(-.24)+.29,.048),(xb(-.24)+.33,.025),(xb(-.24)+.345,.006)],'C',8,z=-.22)
PK=dict(optay_tron=optay_tron,optay_go=optay_go,optay_cao_su=optay_cao_su,dan_7=dan,dan_dai=lambda:dan(.2,'dai'),nong_dai=lambda:None)
def dung(ds):
    trinh_bay='dan_7' in ds and 'dan_dai' in ds       # kiểu so bày mọi phụ kiện cùng lúc: vẫn dựng nòng gốc
    ngam=not any(p.startswith('kinh_') for p in ds)   # có kính thì tháo thước ngắm sau và đầu ruồi (luật lắp phụ kiện, mục 7 của khung)
    khung();khoa_truot(ngam);an_toan();bua();co();lay_khoa()
    if 'nong_dai' not in ds or trinh_bay: bo('nong');nong(0,ngam)
    if 'nong_dai' in ds: bo('pk_nong_dai');nong(.4,ngam)
    gan={**GAN,**(GAN_THEO_CAU_HINH['nong_dai'] if 'nong_dai' in ds and not trinh_bay else {})}
    for p in ds:
        if p.startswith(('kinh_','dau_')):          # kính, đầu nòng dùng chung: chỉ lắp vào chỗ gắn
            import phu_kien_chung as C
            n,t=p.split('_',1);bo('pk_'+p)
            if n=='kinh': C.lap(t,gan[n])
            else: C.lap(t,gan[n],mau='R_thep',**({'co':'luc'} if t=='giam_thanh' else {}))
        else: PK[p]()
BAY={'optay_tron':((.30,0,-.78),(128,455)),'optay_go':((.30,0,-.78),(238,465)),'optay_cao_su':((.30,0,-.78),(345,505)),
     'dan_7':((.365,0,-.75),(680,585)),'dan_dai':((.345,0,-.85),(792,582)),'nong_dai':((2.84,0,0),(1262,333))}
VAT_LIEU_RIENG={'R_thep':dict(ten='Pistol Satin Gunmetal',kieu='thep',mau='5F6267')}   # thép theo kiểu 'thep': đo màu mặt hông so với ảnh mẫu (70 đến 85 trên 255)
TEN_KHAU='Súng lục hạng nặng (Desert Eagle)'
DAI=2.73
CAU_HINH={'mac_dinh':['optay_tron','dan_7'],'go':['optay_go','dan_7'],'nong_dai':['nong_dai','optay_cao_su','dan_dai','kinh_cham_do_hop','dau_ham_giat'],
          'giam_thanh':['optay_tron','dan_dai','kinh_cham_do_nho','dau_giam_thanh'],'tran':[]}
# Kính ống và kính toàn ảnh trong ảnh mẫu đứng cao hơn 50 mm trên súng ngắn (kiem_lap.py báo SAI): súng lục chỉ lắp hai kính chấm đỏ của súng lục.
GAN={'kinh':(1.71,0,.17),'dau':(2.44,0,0,.062)}
GAN_THEO_CAU_HINH={'nong_dai':{'dau':(2.84,0,0,.062)}}
THAO=dict(khoa_truot=(-.25,0,.42),an_toan=(-.25,-.35,.62),nong=(.3,0,.8),bua=(-.35,0,.2),co=(.05,-.4,-.15),lay_khoa=(.3,-.45,-.05),optay=(-.75,0,-.1),dan=(.35,0,-.95))
MO=dict(khoa_truot=(-.3,0,0),an_toan=(-.3,0,0),dan=(0,0,-.9))      # khóa trượt lùi 30 mm, băng đạn rút xuống
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 16,5 độ, gần như chiếu song song. Mốc a: tâm miệng nòng (lỗ nòng trong ảnh),
# b: trục nòng ở đuôi khóa trượt (lấy theo hướng các cạnh dài của thân, dốc 0,18).
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=16.5,xa=100.0,nhin=(1.2,0,0),a=(2.45,0,0),b=(0,0,0),pa=(854.5,358.75),pb=(448,285.6),luoi=(-.4,2.6,-1.4,.5),
             vung_than=(395,240,880,552))

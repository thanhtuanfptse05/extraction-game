"""Khẩu số 13: súng trường bullpup vỏ nhựa ô-liu (tên làm việc AUG; tên trong game đặt sau).
Ảnh mẫu: /mnt/project-files/thiet-ke-2/sung/20-khau/anh-mau/13-aug.png (1344 x 756, chủ dự án đưa 25/12/2026).
Mọi số đo đọc từ ảnh mẫu này: máy ảnh tìm theo mục 9 của khung (ANH_MAU), rồi chiếu ngược ảnh lên các mặt phẳng y cố định
để có hình nhìn ngang có lưới, đọc từng mép. Mép trên lấy ở mép xa (y dương), mép dưới ở mép gần (y âm).
Cỡ: dài cả khẩu 7,9 với nòng dài 508 mm (súng thật cùng loại: 790 mm). Nòng vừa 407 mm, nòng ngắn 350 mm: chênh lệch
đo trên ảnh (đoạn nòng lộ trước cổ nòng 2,42 : 1,42 : 0,9) khớp với chênh lệch của ba nòng thật.
x = 0 ở đuôi báng, mép trên báng nằm ngang trục nòng (đọc từ ảnh: đường trục nòng kéo dài đi qua đỉnh báng).
Chất: R_oliu nhựa ô-liu, H nhôm thân máy và ray, S thép nòng, P thép sáng khóa nòng, N nhựa đen, C đồng vỏ đạn, R_trong nhựa trong của băng đạn, D đen.
Bộ phận gốc: vo (vỏ trước, tay cầm, vòng cò), than_may (thân nhôm, ray, đế ngắm), khoa_nong (khóa nòng và tay kéo), co (cò), chot_an (nút an toàn),
  nut_bang (nút nhả băng), loe_lua (chụp lửa của nòng đang lắp; thay bằng đầu nòng dùng chung khi lắp).
Phụ kiện: pk_nong_dai, pk_nong_vua, pk_nong_ngan (nòng thay nhanh); pk_bang_oliu, pk_bang_luoi, pk_bang_ma (đuôi báng);
  pk_dan_trong30, pk_dan_trong42, pk_dan_den (băng đạn); pk_kinh_lien (kính liền quai). Kính và đầu nòng khác: phu_kien_chung.py.
Không làm: tay cầm gập dưới nòng (chủ dự án bỏ 25/12/2026), chữ và ký hiệu trên thân.

LỖI ĐÃ BIẾT:
- Bề dày ngang (trục Y) là số ước theo súng thật cùng loại; ảnh ba phần tư không cho đọc.
- Phụ kiện bày rời trong ảnh mẫu được vẽ nhỏ hơn thân khoảng 0,72 lần, nên trong ảnh chụp kiểu "so" chúng to hơn ảnh mẫu; chỉ thân được chồng bóng dáng.
- Rãnh trên vỏ, lỗ ốc nhỏ và nếp gấp của mặt nhựa trong ảnh mẫu chỉ dựng một phần; vỏ khối hơn ảnh mẫu (ảnh mẫu bo mềm hơn).
- Băng đạn trong: đạn bên trong thấy mờ hơn ảnh mẫu.
- Khóa nòng nằm trong báng nên ảnh "mo" chỉ thấy băng đạn rút; khóa nòng lùi chỉ thấy ở ảnh tháo rời.
- Chỗ còn lệch bóng dáng: lòng móc dưới báng, mép trước tay cầm, đầu thân nhôm."""
from kit import *
import math
import phu_kien_chung as C

VAT_LIEU_RIENG={'R_oliu':dict(ten='Olive Drab Polymer',kieu='nhua',mau='626054'),
                'R_trong':dict(ten='Smoke Clear Polymer',kieu='trong',mau='5A5850',mo=.62),
                'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='7E8186')}
O='R_oliu'

def nghieng(ds,f):
    """Dời đỉnh theo hàm f(x, z) -> x mới (dựng mặt đế báng nghiêng)."""
    for o in ds:
        for v in o.data.vertices: v.co.x=f(v.co.x,v.co.z)

# ---------------- vỏ trước: thân dưới thân máy, giếng băng đạn, tay cầm, vòng cò ----------------
def vo():
    bo('vo');w=.29
    s=lambda zt,zb,k=1:mc2(zt,zb,.22*k,(w*k,zt-.05),(w*k,zb+.09),.19*k)
    o=moi(than,[(1.9,s(.13,-.565,1.07)),(2.15,s(.14,-.47)),(2.45,s(.15,-.37)),(2.9,s(.16,-.35)),(3.3,s(.165,-.34)),(3.45,s(-.15,-.32)),(4.3,s(-.17,-.3))],O)
    khoet(o,moi(hop,2.29,-.45,.62,.3,.27,O,0,0,-14))                                         # giếng băng đạn rỗng thật
    tam([(2.92,-.3),(2.91,-.42),(2.875,-.6),(2.775,-.75),(2.67,-.925),(2.59,-1.1),(2.54,-1.3),(2.56,-1.37),(2.9,-1.39),(3.15,-1.365),(3.12,-1.15),(3.1,-1.05),(3.28,-.6),(3.31,-.3)],.31,O,0,.05)
    tam([(3.08,-1.37),(3.4,-1.3),(3.52,-1.19),(4.1,-.52),(4.25,-.36),(4.33,-.28),(3.94,-.28),(4.0,-.46),(3.43,-1.14),(3.08,-1.14)],.2,O,0,.04)
    for q in(-1,1): tam([(2.84,-.62),(2.72,-.85),(2.66,-1.1),(2.66,-1.24),(2.86,-1.26),(2.95,-.98),(3.04,-.66)],.02,O,q*.155,.008)   # mảng nhám hai má tay cầm
    hop(2.29,-.31,.56,.012,.24,'D',0,0,-14)                                                # đáy giếng tối
    for x,z in((3.18,-.13),(4.05,-.24)): oc(x,z,.29,.022,O)

def co_va_nut():
    bo('co');tam([(3.43,-.3),(3.6,-.3),(3.6,-.4),(3.56,-.5),(3.52,-.58),(3.46,-.58),(3.47,-.47),(3.45,-.38)],.07,'N',0,.012)
    bo('chot_an');hop(3.055,-.32,.11,.11,.66,'N',0,.015)                                  # nút an toàn ngang, lộ hai bên
    bo('nut_bang');hop(2.66,-.2,.14,.1,.62,'N',0,.012)

# ---------------- thân nhôm: thân trên, ray, khối trước có khe, đế ngắm ----------------
def than_may():
    bo('than_may')
    s=mc2(.245,.08,.12,(.22,.225),(.25,.15),.25)
    than([(2.14,s),(4.62,s)],'H')
    o=moi(tam,[(3.33,.215),(4.55,.215),(4.8,.13),(4.97,.07),(4.97,-.27),(4.2,-.27),(4.2,-.2),(3.46,-.19)],.55,'H',0,.06)
    khoet(o,moi(tru,(4.9,0,-.17),(5.1,0,-.17),.075,'H',8),moi(tru,(4.9,0,0),(5.1,0,0),.105,'H',8))   # lỗ ống trích khí và lỗ cổ nòng
    for a,b in((3.92,4.3),(4.37,4.74)):
        for q in(-1,1): hop((a+b)/2,.085,b-a,.05,.02,'D',q*.272,0)                         # hai khe dọc hai má
    hop(3.4,.262,2.4,.034,.21,'H',0,.006)                                                   # đế ray
    for i in range(23): hop(2.27+i*.1,.302,.05,.046,.21,'H',0,0)                            # răng ray
    tam([(4.58,.24),(4.58,.28),(4.66,.25),(4.8,.17),(4.9,.12),(4.9,.1)],.22,'H',0,.02)    # đế cuối ray, dốc xuống
    tam([(4.74,.18),(4.77,.235),(4.82,.235),(4.85,.15)],.12,'H',0,.008)

def khoa_nong():
    bo('khoa_nong')
    tien([(1.3,.085),(1.32,.105),(2.18,.105),(2.2,.085)],'P',8,z=.06)                     # khóa nòng lộ qua cửa thoát vỏ
    tien([(2.2,.05),(4.2,.05)],'S',6,z=.13,y=.12)                                          # thanh dẫn
    tru((4.25,.25,.12),(4.25,.36,.12),.045,'N',8);tru((4.25,.355,.12),(4.25,.37,.12),.05,'N',8)   # tay kéo bên trái

# ---------------- đuôi báng (ba loại) ----------------
def _bang(m,lui=0.):
    """Thân đuôi báng: mặt cắt tám điểm nối dọc, đế báng nghiêng (đáy ra sau ít hơn đỉnh), móc dưới, cửa thoát vỏ khoét thật."""
    w=.31;s=lambda zt,zb:mc2(zt,zb,.22,(w,zt-.05),(w*.95,zb+.1),.2)
    T=[(0,.09,-1.06),(.06,.115,-1.13),(.2,.1,-1.16),(.76,.1,-1.16),(.78,.1,-1.0),(.81,.1,-.86),(.93,.105,-.78),(1.1,.11,-.74),(1.3,.115,-.69),(1.55,.12,-.63),(1.95,.13,-.565)]
    o=moi(than,[(x+(lui if x<.5 else 0),s(a,b)) for x,a,b in T],m)
    nghieng([o],lambda x,z:x+.2*max(0,(.1-z)/1.26)*max(0,1-x/.3) if x<.3 else x)
    khoet(o,moi(hop,1.72,.06,.72,.12,.12,m,-.33,0))                                          # cửa thoát vỏ: hõm nông ở mép trên má phải
    hop(1.72,.06,.7,.1,.02,'N',-.27,0)                                                    # nắp che cửa thoát vỏ
    for x,z in((.25,.03),(.28,-.48),(1.45,-.6)): oc(x,z,.31,.024,m)
    return o
def bang_oliu(): bo('pk_bang_oliu');_bang(O)
def bang_luoi():
    """Báng nhựa đen, đệm đuôi cao su có lưới chữ X."""
    bo('pk_bang_luoi');_bang('N');k=len(bo_nay())
    o=moi(tam,[(-.2,.04),(-.2,-1.02),(-.12,-1.1),(.06,-1.1),(.06,.08),(-.08,.1)],.6,'N',0,.03)
    khoet(o,*[moi(tam,[(-.16,-.08-i*.2),(-.16,-.24-i*.2),(.02,-.24-i*.2),(.02,-.08-i*.2)],.7,'N',0,0) for i in range(5)])
    for i in range(5):
        for g in(45,-45): hop(-.07,-.16-i*.2,.025,.22,.52,'N',0,0,g)
    nghieng(bo_nay()[k:],lambda x,z:x+.2*max(0,(.1-z)/1.26))                                 # đệm theo mặt đế báng nghiêng
def bang_ma():
    """Báng ô-liu có đệm má đen nâng được, núm khóa bên phải."""
    bo('pk_bang_ma');_bang(O)
    tam([(.1,.1),(.12,.27),(.2,.33),(.98,.33),(1.08,.25),(1.12,.1)],.5,'N',0,.035)
    tam([(.32,.1),(.32,-.32),(.62,-.32),(.66,.1)],.66,'N',0,.03)
    hop(.47,-.08,.05,.3,.68,'D',0,0);tru((.47,-.33,-.02),(.47,-.4,-.02),.05,'S',8)

# ---------------- nòng thay nhanh (ba độ dài) ----------------
def _nong(dai,ten_loe=None):
    """dai: chiều dài nòng (1 = 100 mm). Phần sau giống nhau ở cả ba nòng: chuôi, cổ nòng có đầu ngắm, ống trích khí, tai bản lề."""
    xm=2.82+dai
    tien([(4.5,.095),(4.75,.095)],'R_nong',8)                                                  # chuôi nằm trong thân
    tien([(4.75,.128),(5.46,.128),(5.5,.1)],'R_nong',10)                                            # cổ nòng
    hop(4.88,.15,.08,.05,.07,'R_nong',0,.008)                                                  # đầu ngắm nhỏ, khuất trong thân khi lắp
    tien([(4.62,.068),(5.36,.068),(5.38,.055)],'R_nong',8,z=-.17)                                   # ống trích khí
    tien([(5.38,.042),(5.46,.042),(5.47,.03)],'P',8,z=-.17)
    for i in range(3): tien([(5.395+i*.022,.048),(5.405+i*.022,.048)],'D',8,z=-.17)
    hop(5.25,-.09,.16,.14,.12,'R_nong',0,.01)
    hop(4.86,-.27,.18,.18,.14,'R_nong',0,.012);tru((4.86,-.08,-.31),(4.86,.08,-.31),.025,'D',6)      # tai bản lề (không có tay cầm)
    tien([(5.5,.09),(5.56,.085),(xm-.72,.085)],'R_nong',8)                                            # ống nòng
    if dai>4.5: tien([(xm-1.0,.093),(xm-.88,.093)],'R_nong',8)                                # vòng trên nòng dài
    if ten_loe: bo(ten_loe)
    tien([(xm-.73,.092),(xm-.7,.102),(xm-.62,.102),(xm-.6,.095),(xm-.57,.102),(xm,.102)],'R_nong',10)  # chụp lửa có khe
    tien([(xm-.003,.064),(xm+.002,.064)],'D',10)
    for i in range(4):
        a=math.radians(45+i*90);c=Vector((0,math.sin(a),math.cos(a)));tru(Vector((xm-.42,0,0))+c*.088,Vector((xm-.08,0,0))+c*.088,.028,'D',4)
    return xm
NONG={'dai':5.08,'vua':4.07,'ngan':3.5}
def nong(loai,bay=False):
    bo(f'pk_nong_{loai}'+('_bay' if bay else ''));_nong(NONG[loai],None if bay else 'loe_lua')

# ---------------- băng đạn ----------------
def _dan(m,L,trong=True):
    """Băng đạn: miệng ở z = -0,3 nằm trong giếng; phần dưới cong nhẹ về trước. L: dài cả băng."""
    a,b=1.99,2.58
    lech=lambda d:.17*max(0.,d-.95)/(L-.95)
    P=[(b,-.3),(b+lech(1.2),-.3-1.2),(b+lech(L),-.3-L),(a+lech(L),-.3-L),(a+lech(1.2),-.3-1.2),(a,-.3)]
    tam(P,.25,m,0,.025)
    if trong:
        for d in [.42+i*.19 for i in range(int((L-.55)/.19))]:
            k=lech(d);tam([(a-.008+k,-.3-d),(b+.008+k,-.3-d),(b+.008+k+.004,-.3-d-.03),(a-.008+k+.004,-.3-d-.03)],.262,m,0,.004)
    k=lech(L);tam([(a-.03+k,-.3-L+.02),(b+.03+k,-.3-L+.02),(b+.025+k,-.3-L-.07),(a-.025+k,-.3-L-.07)],.29,'N',0,.015)   # đế băng
    if trong:
        tru((a+.06,0,-.2),(b-.12,0,-.2),.055,'C',6);tru((b-.12,0,-.2),(b-.02,0,-.2),.055,'C',6,.02)   # viên trên cùng có đầu đạn
        n=int((L-.6)/.11)
        for i in range(n):
            d=.32+i*.11;k=lech(d);y=(-1)**i*.045;tru((a+.07+k,y,-.3-d),(b-.08+k,y,-.3-d),.05,'C',6)
    else:
        hop((a+b)/2,-.26,b-a-.06,.03,.2,'N',0,.006)                                           # bàn đẩy đạn
        for q in(-1,1):
            for d0,d1 in((.35,.85),(.95,1.4)):
                k0,k1=lech(d0),lech(d1);tam([(a+.07+k0,-.3-d0),(b-.07+k0,-.3-d0),(b-.07+k1,-.3-d1),(a+.07+k1,-.3-d1)],.02,'N',q*.13,.006)   # mảng nổi hai má
            for d in(.9,1.45):
                k=lech(d);hop((a+b)/2+k,-.3-d,b-a-.04,.025,.262,'D',0,0)                          # rãnh ngang
def dan_trong30(): bo('pk_dan_trong30');_dan('R_trong',1.95)
def dan_trong42(): bo('pk_dan_trong42');_dan('R_trong',2.45)
def dan_den(): bo('pk_dan_den');_dan('N',1.95,False)

# ---------------- kính liền quai ----------------
def kinh_lien():
    """Kính 1,5x trên quai xách: đế kẹp ray, càng sau xiên, cột trước, ống kính có thị kính loe và tháp chỉnh."""
    bo('pk_kinh_lien');Z=.86;zr=.3
    tam([(2.3,zr),(2.3,zr+.12),(4.3,zr+.12),(4.42,zr+.06),(4.42,zr)],.24,'S',0,.02)            # đế
    for x in(2.55,3.95):
        tam([(x-.12,zr),(x-.12,zr-.09),(x+.12,zr-.09),(x+.12,zr)],.3,'S',0,.012);oc(x,zr-.04,.15,.03)
    tam([(2.32,zr+.1),(2.62,zr+.1),(3.12,Z-.06),(2.88,Z-.06)],.16,'S',0,.025)                   # càng sau
    tam([(3.95,zr+.1),(4.22,zr+.1),(4.12,Z-.06),(3.88,Z-.06)],.16,'S',0,.025)                   # cột trước
    o=moi(tien,[(1.72,.12),(1.75,.19),(2.05,.19),(2.3,.14),(2.55,.125),(3.85,.125),(3.9,.15),(4.3,.15),(4.33,.135)],'S',12,z=Z)
    khoet(o,moi(tien,[(1.6,.13),(1.85,.13)],'D',12,z=Z),moi(tien,[(4.2,.11),(4.5,.11)],'D',12,z=Z))
    tien([(1.84,.13),(1.85,.13)],'K',12,z=Z);tien([(4.22,.11),(4.23,.11)],'K',12,z=Z)
    tru((3.2,0,Z+.1),(3.2,0,Z+.2),.08,'S',10);tru((3.2,-.1,Z),(3.2,-.2,Z),.08,'S',10)            # tháp chỉnh trên và phải
    tam([(4.3,zr+.12),(4.3,zr+.2),(4.38,zr+.24),(4.44,zr+.2),(4.42,zr+.06)],.14,'S',0,.012)     # tai ngắm phụ

PK=dict(nong=nong,bang=dict(oliu=bang_oliu,luoi=bang_luoi,ma=bang_ma),dan=dict(trong30=dan_trong30,trong42=dan_trong42,den=dan_den),kinh=dict(lien=kinh_lien))
GAN={'kinh':(3.29,0,.30),'dau':(7.18,0,0,.09)}          # kính dùng chung: giữa mặt trên ray; đầu nòng: tâm miệng nòng dài khi bỏ chụp lửa
DAU_THEO_NONG={l:2.82+d-.72 for l,d in NONG.items()}   # tâm miệng của từng nòng khi bỏ chụp lửa
CHUNG_KINH=('holo','cham_do_ong','phan_xa','lang_kinh','lang_tru','hai_nac','ong_ngan','ong_dai');CHUNG_DAU=('giam_thanh','chup_lua','ham_giat')

def _ban_sao(n,l):
    """Dựng thêm một bản bày rời (kiểu chụp so) mà không đụng bản đang lắp cùng tên."""
    ten=f'pk_{n}_{l}';cu=PARTS.pop(ten,None);PK[n][l]();PARTS[ten+'_bay']=PARTS.pop(ten)
    if cu is not None: PARTS[ten]=cu
def dung(ds):
    vo();co_va_nut();than_may();khoa_nong()
    nong_=[p for p in ds if p.startswith('nong_') and not p.endswith('_bay')];bang_=[p for p in ds if p.startswith('bang_') and not p.endswith('_bay')]
    nong(nong_[0][5:] if nong_ else 'dai')
    PK['bang'][bang_[0][5:] if bang_ else 'oliu']()
    loai=nong_[0][5:] if nong_ else 'dai'
    for p in ds:
        n,l=p.split('_',1)
        if p.endswith('_bay'):
            l=l[:-4]
            if n=='nong': nong(l,True)
            else: _ban_sao(n,l)
        elif n in('nong','bang'): continue
        elif n=='kinh' and l in CHUNG_KINH: bo(f'pk_kinh_{l}');C.lap(l,GAN['kinh'])
        elif n=='dau' and l in CHUNG_DAU: xoa_bo('loe_lua');bo(f'pk_dau_{l}');C.lap(l,(DAU_THEO_NONG[loai],0,0,.09))
        else: PK[n][l]()
TEN_KHAU='Khẩu 13: súng trường bullpup vỏ ô-liu (AUG)'
DAI=7.9
CAU_HINH={'mac_dinh':['nong_dai','bang_oliu','dan_trong30'],
          'kinh_lien':['nong_vua','bang_ma','dan_trong42','kinh_lien'],
          'ngan':['nong_ngan','bang_luoi','dan_den'],
          'chung':['nong_dai','bang_oliu','dan_trong30','kinh_holo','dau_giam_thanh']}
THAO=dict(nong=(2.4,0,0),loe_lua=(3.1,0,0),bang=(-1.6,0,0),dan=(0,0,-1.4),kinh=(0,0,1.0),khoa_nong=(-.4,0,.75),co=(0,0,-.55),chot_an=(0,-.6,0),nut_bang=(0,-.6,-.2),dau=(3.1,0,0))
MO=dict(khoa_nong=(-.62,0,0),dan=(0,0,-1.1))   # khóa nòng lùi hết hành trình; băng đạn rút thẳng xuống
# Máy ảnh của ảnh mẫu: lệch 38 độ, chúc 17,8 độ, gần như chiếu song song. Mốc a: tâm miệng nòng dài (có chụp lửa), b: trục nòng ở đuôi báng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17.8,xa=100.0,nhin=(3.9,0,0),a=(7.9,0,0),b=(0,0,0),pa=(990,454.3),pb=(372,306.6),luoi=(0,8,-2.6,1.2),den=((3.9,0,0),9.5),
             vung_than=(345,285,1000,500))
# Phụ kiện bày rời trong ảnh mẫu: điểm neo trên súng và điểm ảnh tương ứng.
BAY={'nong_dai_bay':((7.9,0,0),(1222,226)),'nong_vua_bay':((6.89,0,0),(1082,286)),'nong_ngan_bay':((6.32,0,0),(990,350)),
     'bang_oliu_bay':((.12,-.31,-.55),(190,177)),'bang_luoi_bay':((.12,-.31,-.55),(100,295)),'bang_ma_bay':((.12,-.31,-.55),(57,425)),
     'dan_trong30_bay':((2.28,0,-.3),(260,490)),'dan_trong42_bay':((2.28,0,-.3),(373,520)),'dan_den_bay':((2.28,0,-.3),(487,547)),
     'kinh_lien_bay':((3.0,0,.86),(440,108))}

"""Súng lục hạng nặng (tên làm việc: Desert Eagle; trong game đặt tên riêng). Lượt 4 (26/12/2026): bỏ hình khối cũ, dựng lại từ đầu theo ảnh mẫu.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/01-desert-eagle.png (chủ dự án đưa 25/12/2026, không nằm trong repo).
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này: mỗi góc gãy nhìn thấy được đổi về tọa độ súng bằng do/may_anh.py trên mặt phẳng của chính mặt đó
(cạnh gần ở -y, cạnh xa ở +y), rồi chiếu ngược khung dây lên ảnh để soát. Không lấy từ khẩu nào khác.
x = 0 ở đuôi khóa trượt, nòng về +X, z = 0 là trục nòng, bên phải súng là -Y. 1 = 100 mm. Mặt khối đầu nòng x = 2,443.
Bề dày ngang đọc từ độ lệch của cạnh gần và cạnh xa trong ảnh: khóa trượt 31 mm, tay cầm 22 mm, vòng cò 12,6 mm.

Ý chính của dáng: nòng, má khóa trượt và khối đầu nòng cùng nằm trên một mặt cắt (TREN_NONG, _y, Z_GAP). Hông trên nghiêng ra, gấp ở z = -0,095, hông dưới gần đứng.
Mọi đường dọc (gờ ray, đường ghép, nếp gấp, mép dưới) song song trục nòng, không đường nào chéo.

Chia mảnh: khung, khoa_truot, thuoc_sau, an_toan (hai bên), bua, co, nut_bang, lay_thao (bên phải như ảnh), lay_khoa (bên trái như súng thật).
Nòng là một món (Mount_Barrel): mang ray, đầu ruồi và khối đầu nòng; hai cỡ, đầu nòng và kính dời theo (DIEM_THEO).
Chỗ gắn: kinh (Mount_Optic, trên ray của nòng), dau (Mount_Muzzle), dan (Mount_Mag, nghiêng 12,5 độ theo tay cầm),
và chỗ riêng (CHO_THEM): nong (Mount_Barrel), optay (ốp tay cầm, Mount_GripPanel ở mặt phải tay cầm).
In từ bản nét: hạt da của ốp đen và ốp cao su, vân gỗ, mép mòn, bóng khe. Không dựng: chữ, logo.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Cổ nòng chuẩn nằm lọt trong khối đầu nòng, mặt miệng ngang mặt khối, nên không lắp gì thì mặt khối liền như ảnh; món đầu nòng cắm phần cổ vào trong khối
  (kiem_khop báo XEM "có hình khác sát quanh cổ nòng" là vì vậy).
- Băng đạn và ốp bày rời trong ảnh mẫu nhỏ hơn chỗ lắp khoảng 15%; ở đây dựng vừa súng.
- Súng lục chỉ lắp hai kính chấm đỏ nhỏ: kính ống và kính toàn ảnh trong ảnh mẫu quá cao trên súng ngắn (kiem_lap.py).
- Ảnh có vài mảng tam giác sáng tối trên hông nòng; ở đây để hông phẳng vì chủ dự án không muốn vệt chéo.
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
WS,WK,WT,WG=.155,.128,.063,.11   # nửa bề dày: khóa trượt, khung trên, vòng cò, tay cầm
TH='R_thep'
KH='R_khung'
VAT_LIEU_RIENG={TH:dict(ten='Pistol Satin Gunmetal',kieu='thep',mau='696A6B'),'R_nong':dict(ten='Barrel Satin Gunmetal',kieu='thep',mau='777775'),KH:dict(ten='Pistol Frame Gunmetal',kieu='thep',mau='56575A'),'R_go':dict(ten='Grip Walnut',kieu='go',mau='8C6650',mau2='6A4A39'),
                'R_dong':dict(ten='Pistol Brass',kieu='thep',mau='C6A562'),'R_cao_su':dict(ten='Grip Rubber',kieu='nhua',mau='35373A'),'R_do':dict(ten='Safety Dot Red',kieu='nhua',mau='78312E'),'R_op':dict(ten='Grip Polymer',kieu='nhua',mau='383B3E'),
                'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='75787A'),'R_toi':dict(ten='Guard Shade',kieu='nhua',mau='202326'),'R_co':dict(ten='Trigger Steel',kieu='thep',mau='484A4D'),'R_go2':dict(ten='Walnut Grain',kieu='nhua',mau='583C2E'),'R_mat':dict(ten='Lever Worn Face',kieu='thep',mau='92928F'),'R_op2':dict(ten='Grip Grain',kieu='nhua',mau='24272A'),'R_moi':dict(ten='Magazine Bright Lips',kieu='thep',mau='B4B4B0')}

# ---------------- băng đạn: trục nghiêng 12,5 độ theo tay cầm (đo trên hai mép cửa sổ tay cầm) ----------------
TRUC=math.radians(12.5);_T=math.tan(TRUC)
def xb(z): return .172+_T*(z+.73)                # mép sau ổ băng ở cao z
BANG=dict(dai=.335,w=.085)                       # thân băng: dài trước sau, nửa bề dày
_TR=Vector((math.sin(TRUC),0,math.cos(TRUC)))    # trục băng, hướng lên
Z_MIENG=-1.19
_O_DAN=(round(xb(Z_MIENG)+BANG['dai']/2,4),0,Z_MIENG)     # tâm miệng ổ trên trục băng
Z_O=-.245                                                 # nóc ổ băng
KHOP=dict(dan=dict(sau=.97,rong=(.20,.09)))
CHO_THEM=dict(nong='Mount_Barrel',optay='Mount_GripPanel')
X_NONG=.88;X_MAT=2.443                               # điểm gắn nòng, mặt khối đầu nòng (nòng 6 inch)
Z_RAY=.147                                           # mặt ray, ngang mặt trên nòng như ảnh
NONG=dict(thuong=0.,dai=.40)                         # phần nòng dài thêm
def _dau(d): return X_MAT+d
DIEM={'Mount_Optic':(1.70,0,Z_RAY),'Mount_Muzzle':(_dau(0),0,0),
      'Mount_Mag':(_O_DAN,tuple(-_TR),(_TR.z,0,-_TR.x)),
      'Mount_Barrel':((X_NONG,0,0),(1,0,0),(0,0,1)),'Mount_GripPanel':((.33,-WG,-.78),(0,-1,0),(0,0,1)),
      'Grip':(.33,0,-.75),'SupportHand':(.32,.22,-.85),'MuzzlePoint':(_dau(0),0,0),'EjectPoint':(.95,-.16,.05),'AimPoint':(.20,0,.228)}
DIEM_THEO={'nong':{l:{'Mount_Muzzle':(_dau(d),0,0),'MuzzlePoint':(_dau(d),0,0),'Mount_Optic':(1.70,0,Z_RAY)} for l,d in NONG.items()}}
LAP_DUOC=dict(kinh=['cham_do_nho','cham_do_hop'],dau=['ham_giat','giam_thanh'],dan=['7','dai'],nong=['thuong','dai'],optay=['tron','go','cao_su'])
MAC_DINH=dict(dan='7',nong='thuong',optay='tron')
CAU_HINH={'mac_dinh':[],'op_go':['optay_go'],
 'nong_dai':['nong_dai','optay_cao_su','dan_dai','kinh_cham_do_hop','dau_ham_giat'],
 'giam_thanh':['dan_dai','kinh_cham_do_nho','dau_giam_thanh']}
TEN_MON=dict(dan_7='Băng 7 viên',dan_dai='Băng dài',nong_thuong='Nòng 6 inch',nong_dai='Nòng 10 inch',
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
    for gan in(.0025,.0015,.0008,.0004,.0002):
        cu=o.data.copy();n,h=H.don(o,gan)
        if not h: return them(o,m)
        o.data=cu
    raise AssertionError(f'{CUR[0]}: {h} cạnh hở')
def hai(f): return [f(q) for q in(-1,1)]
def bat(zt,zb,w,top=.55,vt=.045,vd=.025,bot=.8):
    """Mặt cắt tám đỉnh (y,z) của khối thép: mặt trên rộng top*w, vát trên cao vt, vát dưới cao vd, đáy rộng bot*w."""
    return [(-w*bot,zb),(w*bot,zb),(w,zb+vd),(w,zt-vt),(w*top,zt),(-w*top,zt),(-w,zt-vt),(-w,zb+vd)]


def dx(P): return P+[(-y,z) for y,z in P[::-1]]          # nửa mặt cắt bên trái (y>0) -> cả mặt cắt đối xứng
def khoi3(vong):
    """Nối các vòng điểm 3 chiều cùng số đỉnh, bịt hai đầu."""
    n=len(vong[0]);V=[p for v in vong for p in v];m=len(vong)
    F=[(a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i) for a in range(m-1) for i in range(n)]
    return H._ob(V,F+[tuple(range(n)),tuple((m-1)*n+i for i in range(n))])
def cung(u,v,r,a,b,n): return [(u+r*math.cos(math.radians(a+(b-a)*i/n)),v+r*math.sin(math.radians(a+(b-a)*i/n))) for i in range(n+1)]

# ---------------- mặt cắt chung của phần trước: nòng, má khóa trượt và khối đầu nòng nằm trên cùng một mặt như ảnh ----------------
Z_GAP=-.095                                       # nếp gấp dọc hông: trên là mặt nghiêng sáng, dưới là mặt đứng tối
Z_CHIA=-.025                                      # đường ghép nòng với má khóa trượt
def _y(z): return .100+(z-.092)*(WS-.100)/(Z_GAP-.092)          # nửa bề rộng mặt nghiêng ở cao z
TREN_NONG=[(.066,.147),(.106,.122),(.106,.100),(.100,.092)]    # mặt trên, vát, gờ ray, chân rãnh
R12=[(.145*math.cos(math.radians(a)),.145*math.sin(math.radians(a))) for a in(75,45,15,-15,-45,-75)]          # nòng mười hai cạnh phía sau
def _mc_truoc(): return TREN_NONG+[(_y(Z_CHIA),Z_CHIA),(.05,Z_CHIA)]                  # nửa mặt cắt nòng phía trước, cùng số đỉnh với nòng mười hai cạnh

# ---------------- khung ----------------
SAU_TAY=[(-.555,.131),(-.62,.115),(-.692,.090),(-.76,.060),(-.826,.030),(-.90,.0),(-.968,-.022),(-1.069,-.041),(-1.181,-.044),(-1.229,-.038),(-1.268,-.010)]   # sống sau tay cầm (z, x)
GAP_TRUOC=[(-.60,.590),(-.702,.567),(-.80,.546),(-.95,.514),(-1.06,.491),(-1.124,.477),(-1.17,.476),(-1.25,.497),(-1.277,.494)]        # nếp gấp trước ở mặt hông (z, x)
def _tra(B,z):
    """Tra bảng [(z, x)] từ trên xuống, nội suy thẳng."""
    if z>=B[0][0]: return B[0][1]
    for (a,p),(b,q) in zip(B,B[1:]):
        if a>=z>=b: return p+(q-p)*(a-z)/(a-b)
    return B[-1][1]
CUA_SO=[(.239,-.462),(.250,-.436),(.276,-.418),(.503,-.418),(.533,-.427),(.551,-.450),(.555,-.482),(.549,-.512),(.516,-.533),(.503,-.552),(.500,-.590),(.516,-.645),(.443,-1.03),(.428,-1.085),(.405,-1.112),
        (.186,-1.112),(.150,-1.103),(.122,-1.078),(.111,-1.045),(.113,-1.0)]          # cửa sổ tay cầm, đo từng đỉnh trên ảnh
LOE=[(.80,-.352),(.70,-.362),(.655,-.390),(.634,-.435),(.633,-.485),(.655,-.525),(.700,-.562),(.76,-.602),(.83,-.640)]                      # miệng loe phía sau vòng cò, ở mặt hông
TRUOC_VC=[(1.055,-.640),(1.080,-.628),(1.092,-.600),(1.092,-.480),(1.080,-.445),(1.052,-.414),(1.022,-.375),(.998,-.352)]                    # nửa trước lòng vòng cò
def _mc_bang(z,d=0.):
    """Mặt cắt (x,y) của thân băng ở cao z: nửa sau rộng, rãnh dọc, nửa trước hẹp hơn rồi vát như ảnh. d: thu vào."""
    x=xb(z);w=BANG['w'];L=BANG['dai']
    P=[(0,-.062),(.018,-w),(.196,-w),(.208,-.066),(.224,-.066),(.236,-.077),(.272,-.077),(L,-.034)]
    P=[(x+a,b) for a,b in P];P=P+[(a,-b) for a,b in P[::-1]];return H._thu(P,d) if d else P
def _o_bang():
    """Lòng ổ băng: bao ngoài của thân băng, nhỏ hơn 0,4 mm mỗi phía để băng lấn vào vách ổ."""
    def mc(z):
        x=xb(z);w=BANG['w'];L=BANG['dai'];P=[(0,-.062),(.018,-w),(.20,-w),(.272,-.077),(L,-.034)];P=[(x+a,b) for a,b in P];return H._thu(P+[(a,-b) for a,b in P[::-1]],khop.LAN)
    return H.loft([(z,mc(z)) for z in(-1.5,Z_O)],'z')
def khung():
    bo('khung')
    # thân trên: hộp khung dưới khóa trượt, mép dưới vát dần vào mặt tay cầm
    o=H.dun([(-.004,-.205),(1.20,-.205),(1.20,-.240),(-.004,-.240)],-WK,WK,'y')
    o=H.gop(o,H.loft([(z,[(xa,-w),(1.0,-w),(1.0,w),(xa,w)]) for z,xa,w in((-.40,.12,WG-.002),(-.236,.12,WK-.002),(-.215,.12,WK-.002))],'z'))
    # mỏ che hổ khẩu: thuôn dần về đuôi
    tr=[(-.262,.026,-.302,-.318),(-.215,.052,-.262,-.326),(-.15,.078,-.237,-.330),(-.085,.098,-.225,-.333),(-.03,.114,-.213,-.340),(.02,WK-.005,-.213,-.362),(.066,WK-.005,-.213,-.400),(.12,WK-.005,-.213,-.400)]
    o=H.gop(o,H.loft([(x,[(-w,zb+.012),(-w+.014,zb),(w-.014,zb),(w,zb+.012),(w,zt-.02),(w*.6,zt),(-w*.6,zt),(-w,zt-.02)]) for x,w,zt,zb in tr],'x'))
    # mảng sau tay cầm nổi hơn mặt lắp ốp, mép chéo như ảnh
    o=H.gop(o,H.dun([(.050,-.27),(.222,-.27),(.137,-.556),(.126,-.550),(.118,-.505),(.100,-.455),(.070,-.408),(.050,-.388)],-WK+.005,WK-.005,'y'))
    # tay cầm: mặt hông phẳng, sống trước ba mặt vát, đáy loe
    def mc(z):
        a=_tra(SAU_TAY,z);c=_tra(GAP_TRUOC,z);e=.006 if z<-1.21 else 0;w=WG+e
        P=[(a+.016,-w),(c,-w),(c+.052,-.08-e),(c+.070,-.034)];P=[(a,-w+.022)]+P;return P+[(x,-y) for x,y in P[::-1]]
    tr=[(z,mc(z)) for z in(-.60,-.692,-.76,-.826,-.90,-.968,-1.069,-1.124,-1.17,-1.200,-1.212,-1.25,-1.27)]
    o=H.gop(o,H.loft(tr,'z'))
    # phần trên tay cầm và má quanh lẫy nhả băng
    MA_T=[(.05,-.33),(.100,-.455),(.120,-.505),(.128,-.556),(.116,-.62),(.40,-.72),(.565,-.71),(.575,-.675),(.60,-.655),(.655,-.640),(.70,-.630),(.70,-.33)]
    o=H.gop(o,H.dun(MA_T,-WG,WG,'y',.003))
    o=H.gop(o,H.loft([(x,[(-w,zb),(w,zb),(w,-.33),(-w,-.33)]) for x,w,zb in((.66,WG-.004,-.633),(.697,WG-.004,-.628),(.76,.096,-.645),(.87,WT-.003,-.668))],'x'))   # má thu dần vào vòng cò
    # vòng cò
    VC=[(.60,-.33),(.60,-.655),(.70,-.655),(.757,-.655),(.83,-.672),(1.118,-.678),(1.146,-.655),(1.140,-.566),(1.136,-.490),(1.150,-.430),(1.180,-.380),(1.235,-.332),(1.30,-.297),(1.39,-.272),(1.39,-.22),(1.0,-.22)]
    o=H.gop(o,H.dun(VC,-WT,WT,'y',.008))
    # tai đỡ lẫy tháo ở chân trước vòng cò
    o=H.gop(o,H.dun([(1.0,-.23),(1.30,-.23),(1.235,-.318),(1.185,-.372),(1.140,-.392),(1.095,-.385),(1.05,-.36),(.94,-.36),(.94,-.23)],-WK+.006,WK-.006,'y',.008))
    # máng khung chạy dưới má khóa trượt tới khối đầu nòng
    o=H.gop(o,H.loft([(x,dx([(.128,-.205),(.128,-.262),(.112,-.279)])) for x in(1.10,2.285)],'x'))
    P=LOE+TRUOC_VC;dao=[H.dun(CUA_SO,-.5,.5),H.dun(P,-.5,.5),_o_bang(),H.hop(.05,.40,-.030,.030,-.80,-.69)]
    for q in(-1,1):
        dao.append(H.loft([(q*(WG-.006),CUA_SO),(q*(WG+.004),H._thu(CUA_SO,-.010)),(q*(WG+.2),H._thu(CUA_SO,-.010))],'y'))          # vát miệng cửa sổ
        dao.append(H.dun([(.224,-.268),(.340,-.268),(.340,-.42),(.1785,-.42)],q*WG,q*.3))                                      # hõm nhận tai trên của ốp
        dao+=[H.tien([(-.021,.016),(.05,.016)],(x,q*WG,z),'y',10) for x,z in((.415,-.376),(.060,-1.005),(.250,-1.146))]       # lỗ vít
    o=H.tru(o,*dao)
    wl=lambda x:WG-.004 if x<.70 else max(WT-.006,WG-.004-(x-.70)*.40)
    LOT=LOE[1:]+[(a+.0035,b+.002) for a,b in LOE[:0:-1]];dat(khoi3([[(x,q*wl(x),z) for x,z in LOT] for q in(-1,1)]),'R_toi')          # lòng sau vòng cò sẫm như ảnh
    o=H.gop(o,*[H.tien([(-.02,.016),(.004,.016),(.007,.012)],(.751,q*(WK),-.300),'y',10,dau=q) for q in(-1,1)])             # chốt cò
    dat(o,KH)
    for q in(-1,1): [dat(H.tien([(-.024,.0165),(-.017,.0165)],(x,q*WG,z),'y',10,dau=q),'D') for x,z in((.415,-.376),(.060,-1.005),(.250,-1.146))]          # đáy lỗ vít tối

# ---------------- khóa trượt ----------------
NGH=.245                                          # độ nghiêng của khía và đuôi khóa trượt (đo trên ảnh)
def _ks(z1,z2,w=WS): return dx([(w-.010,-.232),(w-.008,-.222),(w,Z_GAP),(w,.015),(.118,z1),(.062,z2)])
def _khe(x,zt,q,r=.0065,s=.019):
    zb=-.24;xd=x-NGH*(zt-zb);return H.dun([(x-r,zt),(x+r,zt),(xd+r,zb),(xd-r,zb)],q*(WS-s),q*.3)
def khoa_truot():
    bo('khoa_truot')
    k=H.loft([(-.03,_ks(.075,.085)),(.05,_ks(.078,.088)),(.18,_ks(.112,.124)),(.255,_ks(.134,.145)),(.462,_ks(.139,.149)),(.484,_ks(.145,.166)),(.914,_ks(.150,.171))],'x')
    k=H.giao(k,H.dun([(-.008,-.30),(1.0,-.30),(1.0,.30),(.143,.30)],-.5,.5,'y'))                              # đuôi nghiêng
    k=H.tru(k,H.dun([(.853,.3),(.853,.0),(.858,-.030),(.870,-.058),(.888,-.080),(.912,-.0955),(1.1,-.0955),(1.1,.3)],-.5,.5))          # mặt trước lượn cong xuống má trước như ảnh
    # hai má ôm dưới nòng: mặt nghiêng sáng ở trên, mặt đứng tối ở dưới
    m=H.loft([(x,dx([(.128,-.232),(WS-.010,-.232),(WS-.008,-.222),(WS,Z_GAP),(_y(Z_CHIA-.010),Z_CHIA-.010)])) for x in(.70,2.112)],'x')
    k=H.gop(k,m)
    no=lambda P,e:[(y+math.copysign(e,y),z+(e if z>0 else -e)) for y,z in P]                                # lòng ôm nòng: đúng hình nòng nới ra
    dao=[H.loft([(.60,dx(no(R12,.004))),(1.188,dx(no(R12,.004))),(1.319,dx(no(_mc_truoc(),.004))),(1.35,dx(no(_mc_truoc(),.004)))],'x')]
    for q in(-1,1):
        dao+=[_khe(.114+i*.0473,-.046-i*.0067,q) for i in range(7)]+[_khe(.490+i*.0497,.040,q) for i in range(7)]
    dao+=[H.tien([(-.1,.022),(.06,.022)],(0,0,-.03),n=8),H.hop(-.1,.06,-.05,.05,-.24,-.10)]                       # lỗ kim hỏa, khe búa
    k=H.tru(k,*dao);dat(k,TH)
    # thước ngắm sau: thành sau cao có khe, hai cánh dốc về trước, lòng trũng
    bo('thuoc_sau')
    s=H.dun([(.160,.10),(.160,.188),(.186,.232),(.238,.248),(.256,.245),(.322,.176),(.333,.170),(.333,.12)],-.088,.088,'y',.010)
    s=H.tru(s,H.dun([(.232,.30),(.232,.205),(.250,.170),(.40,.156),(.40,.30)],-.066,.066),H.hop(.10,.40,-.015,.015,.200,.4))
    dat(s,TH);dat(H.hop(.180,.186,-.030,-.020,.205,.224),'R_moi')
    bo('khoa_truot')
    for q in(-1,1):
        dat(H.tru(H.tien([(-.004,.0125),(.003,.0125)],(.345,q*WS,-.046),'y',10,dau=q),H.tien([(-.01,.006),(.01,.006)],(.345,q*WS,-.046),'y',8)),'R_do')
        dat(H.tien([(-.004,.0115),(.002,.0115)],(.415,q*WS,-.041),'y',10,dau=q),'D')
def an_toan():
    """Lẫy an toàn: tấm giọt nước đầu tròn có ốc xẻ rãnh chéo, mũi trước vát thành mặt gạt."""
    bo('an_toan')
    TAM=cung(.223,.026,.070,96,278,9)+[(.330,-.022),(.402,.012),(.424,.032),(.430,.060),(.424,.084),(.404,.094)]
    MG=[(.316,.014),(.340,.056),(.368,.084),(.408,.086),(.419,.062),(.418,.040),(.398,.020),(.372,.010)]
    for q in(-1,1):
        o=H.dun(TAM,q*(WS-khop.LAN),q*(WS+.030),'y',.006)
        dat(H.loft([(q*(WS+.028),MG),(q*(WS+.033),MG),(q*(WS+.037),H._thu(MG,.006))],'y'),'R_mat')          # mặt gạt mài sáng ở mũi lẫy
        o=H.gop(o,H.tien([(-.004,.036),(.008,.036),(.016,.026)],(.228,q*(WS+.030),.026),'y',14,dau=q))
        c,s_=math.cos(math.radians(42)),math.sin(math.radians(42));R=[(.228+a*c-b*s_,.026+a*s_+b*c) for a,b in((-.05,-.0045),(.05,-.0045),(.05,.0045),(-.05,.0045))]
        dat(H.tru(o,H.dun(R,q*(WS+.037),q*(WS+.1))),TH)
        dat(H.tien([(-.004,.048),(.006,.048)],(.408,q*WS,.034),'y',14,dau=q),TH)          # đế tròn sau mũi lẫy
def bua():
    bo('bua');o=H.dun([(.05,-.20),(.0,-.20),(-.02,-.13),(-.055,-.065),(-.105,.028),(-.108,.062),(-.092,.076),(-.030,.090),(.0,.075),(.03,.02),(.06,-.10)],-.036,.036,'y',.006)
    dat(H.tru(o,*[H.dun([(x-.006,.10),(x-.006,.074+.23*(x+.092)),(x+.006,.074+.23*(x+.092)),(x+.006,.10)],-.1,.1) for x in(-.078,-.060,-.042,-.024)]),TH)
def _co():
    bo('co');S=[(.742,-.34),(.733,-.42),(.742,-.475),(.768,-.525),(.810,-.572),(.862,-.612)];T=[(.888,-.592),(.858,-.54),(.842,-.49),(.835,-.43),(.838,-.34)]
    dat(H.loft([(-.036,H._thu(S+T,.004)),(-.028,S+T),(.028,S+T),(.036,H._thu(S+T,.004))],'y'),'R_co')
def lay():
    bo('nut_bang')                                     # lẫy nhả băng bên phải: tay đòn chìm nhẹ và nút tròn có lỗ
    P=cung(.647,-.590,.030,-80,80,6)+[(.560,-.555),(.545,-.563),(.545,-.580),(.556,-.588)]
    o=H.gop(H.dun(P,-(WG-khop.LAN),-(WG+.007),'y',.004),H.tien([(0,.022),(.013,.022),(.017,.017)],(.647,-(WG+.004),-.590),'y',12,dau=-1))
    dat(H.tru(o,H.tien([(.0,.011),(.1,.011)],(.647,-(WG+.010),-.590),'y',8,dau=-1)),KH)
    bo('lay_thao')                                     # lẫy tháo bên phải: tấm gạt có ba khía ngang, tay đòn, chốt tròn
    P=[(.962,-.262),(.978,-.243),(1.005,-.232),(1.150,-.232),(1.176,-.292),(1.150,-.300),(.985,-.283)]
    o=H.gop(H.dun(P,-(WK-khop.LAN),-(WK+.040),'y',.008),H.dun([(1.09,-.255),(1.165,-.262),(1.190,-.330),(1.165,-.365),(1.125,-.350),(1.115,-.295)],-(WK-khop.LAN),-(WK+.016),'y',.005),
            H.tien([(-.02,.033),(.026,.033),(.032,.027)],(1.140,-WK,-.335),'y',14,dau=-1))
    dat(H.tru(o,*[H.hop(.99,1.16,-(WK+.1),-(WK+.036),z-.0025,z+.0025) for z in(-.247,-.258,-.269)]),TH)
    bo('lay_khoa')                                     # lẫy khóa trượt bên trái như súng thật
    P=[(.42,-.238),(1.0,-.238),(1.03,-.27),(1.01,-.33),(.96,-.335),(.92,-.275),(.42,-.268)]
    dat(H.gop(H.dun(P,WK-khop.LAN,WK+.022,'y',.006),H.tien([(0,.024),(.012,.024),(.018,.019)],(.47,WK+.02,-.253),'y',12)),TH)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Nòng là món (Mount_Barrel), nên thân không tự dựng nòng."""
    khung();khoa_truot();an_toan();bua();_co();lay()

# ---------------- nòng (Mount_Barrel): dựng ở chỗ lắp rồi đưa về quanh gốc ----------------
BUOC_RAY=.1053
def _nong(d):
    F=_mc_truoc()
    o=H.loft([(X_NONG-.06,dx(R12)),(1.185,dx(R12)),(1.315,dx(F)),(2.16+d,dx(F))],'x')
    o=H.gop(o,H.tien([(.60,.090),(.612,.100),(X_NONG,.100)],n=16),H.dun([(.98,-.10),(.98,-.20),(1.0,-.215),(1.06,-.215),(1.08,-.20),(1.08,-.10)],-.04,.04,'y',.008))   # đuôi nòng, vấu khóa
    # khối đầu nòng: cả mặt cắt, cằm vát lùi về sau
    B=TREN_NONG+[(WS,Z_GAP),(WS-.010,-.232),(.098,-.287)];v=lambda P,x:[(a+d if a>1 else x+d,y,z) for a,y,z in P]
    def vong(xs,Q): P=[(x+d,y,z) for x,(y,z) in zip(xs,Q)];return P+[(x,-y,z) for x,y,z in P[::-1]]
    T=[(.060,.137),(.092,.115),(.092,.100),(.090,.088),(.118,-.062),(.084,-.098),(.045,-.108)]
    o=H.gop(o,khoi3([vong([2.122]*7,B),vong([2.434,2.437,2.437,2.437,2.415,2.366,2.372],B),vong([X_MAT]*7,T)]))
    lk=[(.10,Z_CHIA-.020),(.120,Z_CHIA-.020),(WS-.012,Z_GAP),(WS-.022,-.222),(.10,-.222)];o=H.gop(o,H.loft([(x+d,dx(lk)) for x in(2.105,2.14)],'x'))          # gờ kín khe trước má khóa trượt: khe tối, không nhìn xuyên
    o=H.tru(o,H.hop(2.0+d,2.292+d,-.3,.3,-.4,-.236))                                                    # chỗ máng khung chui dưới khối đầu nòng
    # rãnh dọc dưới gờ ray, khe ray
    dao=[H.loft([(1.255,[(q*.13,.093),(q*.30,.093),(q*.30,.099),(q*.13,.099)]),(1.335,[(q*.088,.088),(q*.30,.088),(q*.30,.101),(q*.088,.101)]),(2.6+d,[(q*.088,.088),(q*.30,.088),(q*.30,.101),(q*.088,.101)])],'x') for q in(-1,1)]
    n=8+round(d/BUOC_RAY);x0=2.100+d
    for i in range(n): a=x0-BUOC_RAY*i;dao.append(H.dun([(a,.1185),(a+.047,.1185),(a+.052,.2),(a-.003,.2)],-.3,.3))
    r=khop.CO_NONG[LOP][0]
    dao+=[H.tien([(X_MAT+d-.125,r-khop.LAN),(X_MAT+d-.006,r-khop.LAN),(X_MAT+d+.01,r+.012)],n=16)]
    o=H.tru(o,*dao)
    # đầu ruồi: đế đuôi én và lá ngắm
    x1=2.30+d
    o=H.gop(o,H.dun([(x1-.03,.13),(x1-.03,.154),(x1+.095,.154),(x1+.095,.13)],-.050,.050,'y',.005),
            H.dun([(x1-.045,.14),(x1-.045,.160),(x1+.062,.226),(x1+.078,.229),(x1+.100,.220),(x1+.106,.160),(x1+.106,.14)],-.021,.021,'y',.006))
    dat(o,'R_nong')
    # cổ nòng đúng cỡ chuẩn (bán kính ngoài của khop.CO_NONG), lòng rộng và sâu như lỗ nòng trong ảnh
    x=X_MAT+d;L=khop.CO_NONG[LOP][1]
    dat(H.tru(H.tien([(x-L,r),(x,r)],n=16),H.tien([(x-L+.006,.061),(x+.1,.061)],n=16)),'R_nong')
    dat(H.tru(H.tien([(x-L+.004,.0625),(x-.004,.0625)],n=16),H.tien([(x-L+.012,.057),(x+.1,.057)],n=16)),'D')
def nong_thuong(): _ve_goc('Mount_Barrel',lambda:_nong(0.))
def nong_dai(): _ve_goc('Mount_Barrel',lambda:_nong(NONG['dai']))

# ---------------- ốp tay cầm (Mount_GripPanel) ----------------
OP0=[(.2155,-.350),(.232,-.272),(.326,-.272),(.330,-.365),(.614,-.368),(.606,-.512),(.556,-.545),(.553,-.605),(.576,-.650),
    (.545,-.79),(.510,-.95),(.488,-1.06),(.463,-1.176),(-.020,-1.180),(-.028,-1.08),(-.008,-.968),(.016,-.90),(.046,-.826),(.076,-.76),(.106,-.692),(.132,-.62),(.150,-.556)]          # dáng ốp (góc nhọn)
_BO={1:.010,2:.010,3:.022,4:.012,5:.016,6:.020,7:.020,8:.016,12:.012,13:.018}
def _op_mc(vat=0.,P=OP0,B=_BO): return H.cham(H._thu(P,vat) if vat else P,B)
def _tam(q,c1,c2,vat): return H.loft([(q*(WG-khop.LAN),_op_mc()),(q*(WG+c1),_op_mc()),(q*(WG+(c1+c2*2)/3),_op_mc(vat*.4)),(q*(WG+c2),_op_mc(vat))],'y')
RUOT=[(.262,-.415),(.545,-.425),(.542,-.475),(.505,-.545),(.505,-.625),(.520,-.67),(.440,-1.04),(.418,-1.128),(.030,-1.128),(.022,-1.05),(.052,-.95),(.092,-.84),(.150,-.70),(.190,-.58)]      # mảng nhám
def _op_tron():
    for q in(-1,1):
        o=H.tru(_tam(q,.024,.036,.014),H.loft([(q*(WG+.029),H._thu(RUOT,.006)),(q*(WG+.0361),RUOT),(q*.3,RUOT)],'y'))
        o=H.gop(o,H.tien([(-.004,.070),(.006,.070),(.009,.066)],(.262,q*(WG+.029),-.790),'y',24,dau=q));dat(o,'R_op')
def _op_go():
    n=len(PARTS[CUR[0]])
    for q in(-1,1):
        o=_tam(q,.018,.040,.020);V=[(.36,-.500),(.215,-1.060)]
        dat(H.tru(o,*[H.tien([(.0,.037),(.1,.037)],(x,q*(WG+.030),z),'y',16,dau=q) for x,z in V]),'R_go')
        for x,z in V: dat(H.tru(H.tien([(0,.034),(.012,.034),(.016,.028)],(x,q*(WG+.026),z),'y',16,dau=q),H.hop(x-.005,x+.005,-.4,.4,z-.04,z+.04) if q<0 and 0 else H.dun([(x-.006,z-.04),(x+.004,z-.04),(x+.006,z+.04),(x-.004,z+.04)],q*(WG+.034),q*.4)),TH)
def _doc_tho():
    """Vân gỗ chạy dọc tay cầm: đặt trục X riêng của khối theo trục băng đạn, hình không đổi."""
    R=Matrix(((_TR.x,0,-_TR.z),(0,1,0),(_TR.z,0,_TR.x))).to_4x4()
    for ob in PARTS[CUR[0]]:
        if ob['chat']=='R_go': ob.data.transform(R.inverted());ob.matrix_basis=R
GO=[(-.632,.024),(-.655,.032),(-.678,.024),(-.715,.007),(-.752,.020),(-.780,.036),(-.808,.020),(-.855,.004),(-.902,.020),(-.930,.036),(-.958,.020),(-1.000,.004),(-1.045,.018),(-1.070,.026),(-1.100,.016),(-1.170,.0)]          # gờ ngón tay trên dải trước (z, độ nhô): lõm rộng, gờ hẹp như ảnh
def _tay(z,e):
    """Nửa mặt cắt tay cầm nới ra e (bên phải), từ sau ra trước."""
    c=_tra(GAP_TRUOC,z);return [(c-.16,-WG-e),(c-.02,-WG-e),(c+.030,-WG*.86-e),(c+.056+e*.7,-.078-e*.6),(c+.070+e,-.034)]
def dy(P): return P+[(x,-y) for x,y in P[::-1]]          # nửa mặt cắt (x,y) bên phải -> cả mặt cắt
CS=OP0[:4]+[(.618,-.368),(.614,-.512),(.600,-.540),(.606,-.610),(.584,-.650)]+OP0[9:]
def _ma_cs():
    mc=lambda v:_op_mc(v,CS,{**_BO,4:.030})
    o=None
    for q in(-1,1):
        m=H.loft([(q*(WG-khop.LAN),mc(0)),(q*(WG+.020),mc(0)),(q*(WG+.040),mc(.008)),(q*(WG+.050),mc(.024))],'y');o=H.gop(o,m) if o else m
    return o
def _dai_cs():
    tr=[]
    for z,g in GO: P=_tay(z,.036+g);P[0]=(P[0][0],-WG-.030);P[1]=(P[1][0],-WG-.046-g*.25);P[2]=(P[2][0]+g*.3,P[2][1]);tr.append((z,P))
    tr.append((-1.182,_tay(-1.18,.030)));return tr
def _op_cao_su():
    """Ốp cao su: hai má dày bo mềm theo dáng ốp, nối nhau bằng dải ba gờ ngón tay ôm sống trước; lòng khoét đúng sống tay cầm."""
    o=_ma_cs();d=H.loft([(z,dy(P)) for z,P in _dai_cs()],'z')
    ruot=H.loft([(z,dy(_tay(z,-khop.LAN))) for z in(-.50,-.60,-.702,-.80,-.95,-1.06,-1.124,-1.17,-1.30)],'z')          # lòng dải trước: đúng sống tay cầm
    o=H.tru(H.gop(o,d),ruot,H.hop(-.2,.55,-WG+khop.LAN,WG-khop.LAN,-1.4,-.1),H.dun([(.60,-.50)]+LOE[4:]+[(1.2,-.67),(1.2,-.2),(.60,-.2)],-.5,.5))
    dat(o,'R_cao_su')
def optay_tron(): _ve_goc('Mount_GripPanel',_op_tron)
def optay_go(): _ve_goc('Mount_GripPanel',_op_go);_doc_tho()
def optay_cao_su(): _ve_goc('Mount_GripPanel',_op_cao_su)

# ---------------- băng đạn (Mount_Mag) ----------------
def _bang(day,dai=False):
    zt=-.300;zm=-.345;L=BANG['dai']
    o=H.loft([(z,_mc_bang(z)) for z in(day,zm)],'z')
    x=xb(zt);dao=[]
    # lòng hở phía trên, thành trước khuyết chữ V thấy viên đạn
    lo=lambda z,d:[(xb(z)+a,b) for a,b in((.018,-.055),(.20,-.055),(.300,-.045),(.300,.045),(.20,.055),(.018,.055))]
    dao.append(H.loft([(-.450,lo(-.450,0)),(-.2,lo(-.2,0))],'z'))
    xv=xb(-.36);dao.append(H.loft([(xv+.225,[(-.2,-.338),(.2,-.338),(.2,-.2),(-.2,-.2)]),(xv+.60,[(-.2,-.44),(.2,-.44),(.2,-.2),(-.2,-.2)])],'x'))
    dao.append(H.loft([(xv+.27,[(-.040,-.38),(0,-.43),(.040,-.38),(.040,-.2),(-.040,-.2)]),(xv+.5,[(-.040,-.38),(0,-.43),(.040,-.38),(.040,-.2),(-.040,-.2)])],'x'))
    zl=[-.475-.088*i for i in range(6)];dao+=[H.tien([(-.03,.0165),(.05,.0165)],(xb(z)+.070,q*BANG['w'],z),'y',10,dau=q) for z in zl for q in(-1,1)]         # sáu lỗ đếm đạn
    zk=-.66;xk=xb(zk);dao+=[H.dun([(xk+.262,zk+.017),(xk+.325,zk+.017),(xk+.320,zk-.017),(xk+.257,zk-.017)],q*.035,q*.2) for q in(-1,)]                          # khe ngang ở mặt vát trước
    dat(H.tru(o,*dao),'R_bang')
    # môi băng sáng màu, thu vào phía trên
    m=lambda z,w:[(xb(z)+a,b) for a,b in((.004,-w+.02),(.020,-w),(.196,-w),(.225,-w+.02),(.225,w-.02),(.196,w),(.020,w),(.004,w-.02))]
    o=H.loft([(zm-.004,m(zm,.0835)),(-.318,m(-.318,.078)),(zt,m(zt,.066))],'z');dat(H.tru(o,H.loft([(z,lo(z,0)) for z in(-.5,-.2)],'z')),'R_moi')
    # viên .50 trên cùng và tấm nâng tối phía sau
    xd=xb(-.31)+.030;dat(H.tien([(0,.050),(.012,.054),(.175,.054),(.178,.051),(.215,.049),(.250,.040),(.275,.026),(.288,.010)],(xd,0,-.328),n=14),'R_dong')
    xd=xb(-.40)+.05;dat(H.tien([(0,.050),(.175,.050),(.215,.045),(.245,.028),(.255,.010)],(xd,0,-.428),n=10),'R_dong')
    dat(H.hop(xb(-.26)+.012,xb(-.26)+.165,.030,.046,-.34,-.279),'D')
    def de(z,ra,truoc,sau=.012):
        x=xb(day);w=BANG['w']+ra;P=[(x-sau,-w+.03),(x-sau+.02,-w),(x+.265,-w),(x+L+truoc-.02,-w+.050),(x+L+truoc,-w+.085)];return P+[(a,-b) for a,b in P[::-1]]
    if dai:
        def bao(z,ra): 
            x=xb(z);w=BANG['w']+ra;P=[(x-ra,-w+.024),(x-ra+.018,-w),(x+.262,-w),(x+L+ra,-w+.052)];return P+[(a,-b) for a,b in P[::-1]]
        dat(H.loft([(day,bao(day,.026)),(day+.185,bao(day+.185,.020)),(day+.205,bao(day+.205,.008))],'z'),'R_op')          # ống bọc nối dài
        dat(H.loft([(day-.062,de(0,.034,.040,.034)),(day-.052,de(0,.042,.050,.042)),(day-.010,de(0,.042,.050,.042)),(day+.006,de(0,.028,.034,.028))],'z'),'R_op')
    else: dat(H.loft([(day-.040,de(0,.010,.040)),(day-.032,de(0,.018,.048,.020)),(day-.008,de(0,.018,.048,.020)),(day+.004,de(0,.008,.036))],'z'),'R_op')
def dan_7(): _ve_goc('Mount_Mag',lambda:_bang(-1.285))
def dan_dai(): _ve_goc('Mount_Mag',lambda:_bang(-1.490,True))

PK=dict(nong=dict(thuong=nong_thuong,dai=nong_dai),optay=dict(tron=optay_tron,go=optay_go,cao_su=optay_cao_su),dan={'7':dan_7,'dai':dan_dai})

# ---------------- bản nét: mặt da nhám của ốp đen và ốp cao su ----------------
def _da(x,z,c=.0185):
    """Vân da: khoảng cách tới mép ô (ô lưới xê dịch ngẫu nhiên cố định), 0 ở mép."""
    import numpy as np
    u,v=x/c,z/c;iu,iv=np.floor(u),np.floor(v);a=np.full(np.broadcast_shapes(u.shape,v.shape),9.,np.float32);b=a.copy()
    for i in(-1,0,1):
        for j in(-1,0,1):
            p,q=iu+i,iv+j;h1=np.modf(np.abs(np.sin(p*127.1+q*311.7)*4375.5))[0];h2=np.modf(np.abs(np.sin(p*269.5+q*183.3)*4375.5))[0]
            d=np.hypot(u-p-.15-.7*h1,v-q-.15-.7*h2);b=np.where(d<a,a,np.minimum(b,d));a=np.minimum(a,d)
    return (b-a)*c*.5
def _nham(s,P,y0,tru=None):
    """Mạng khe tối giữa các hạt da, bám mặt khối s trong đa giác P, phía ngoài |y| > y0."""
    import numpy as np
    g=X.dun(X.pg(P,.02),-.3,.3,'y',.001)
    if tru: g=X.cat(g,X.dun(tru,-.4,.4,'y',.001),0)
    def f(x,y,z): return np.maximum(np.maximum(_da(x,z)-.0022,g.f(x,y,z)),y0-np.abs(y)).astype(np.float32)
    return vet(s,X.S(f,np.maximum(s.lo,g.lo),np.minimum(s.hi,g.hi)))
def net_optay_tron():
    d=[-v for v in DIEM['Mount_GripPanel'][0]]
    for q in(-1,1):
        s=X.cat(X.dun(_op_mc(),q*(WG-khop.LAN),q*(WG+.036),'y',.012),X.dun(RUOT,q*(WG+.029),q*.3,'y',.001),.002)|X.dun(X.tron(.262,-.790,.070),q*(WG+.02),q*(WG+.038),'y',.004)
        X.M('op','R_op',s.doi(*d),.003,40000);X.M('nham','R_op2',_nham(s,H._thu(RUOT,.010),WG+.02,X.tron(.262,-.790,.078)).doi(*d),.0022,90000)
def net_optay_cao_su():
    d=[-v for v in DIEM['Mount_GripPanel'][0]];tr=_dai_cs()[::-1];g=X.noi_mat([(z,dy(P)) for z,P in tr],.006,.003,False)
    dai=X.S(lambda x,y,z:g.f(z.ravel()[:,None,None],x.ravel()[None,:,None],y.ravel()[None,None,:]).transpose(1,2,0),[g.lo[1],g.lo[2],g.lo[0]],[g.hi[1],g.hi[2],g.hi[0]])
    X.M('dai','R_cao_su',dai.doi(*d),.005,20000)
    V=[(.262,-.47),(.32,-.425),(.42,-.425),(.50,-.46),(.525,-.53),(.520,-.62),(.505,-.68),(.440,-.98),(.412,-1.13),(.035,-1.13),(.026,-1.05),(.056,-.95),(.096,-.84),(.154,-.70),(.200,-.58)]
    for q in(-1,1):
        s=X.dun(_op_mc(0,CS,{**_BO,4:.030}),q*(WG-khop.LAN),q*(WG+.050),'y',.022);X.M('ma','R_cao_su',s.doi(*d),.004,30000);X.M('nham','R_op2',_nham(s,V,WG+.02).doi(*d),.0022,90000)
def net_optay_go():
    """Gỗ óc chó: vân sẫm uốn chạy dọc tay cầm, hai ốc xẻ rãnh."""
    import numpy as np
    d=[-v for v in DIEM['Mount_GripPanel'][0]];sx,sz=_TR.x,_TR.z
    def van(x,z,q):
        v=x*sx+z*sz;u=x*sz-z*sx+q*.013;w=u+.016*np.sin(v*7.5+q)+.007*np.sin(v*17+u*20)+.012*np.exp(-((v+.70)/.10)**2)*np.sin(u*24)
        a=np.abs(np.mod(w,.062)-.031)-(.0022+.0028*np.sin(v*5+w*40));b=np.abs(np.mod(w+.011,.027)-.0135)-(.0006+.0016*np.sin(v*9+w*90));return np.minimum(a,b)
    for q in(-1,1):
        s=X.dun(_op_mc(),q*(WG-khop.LAN),q*(WG+.040),'y',.018);V=[(.36,-.500),(.215,-1.060)]
        for x,z in V: s=X.cat(s,X.dun(X.tron(x,z,.037),q*(WG+.030),q*.3,'y',.001),.002)
        X.M('op','R_go',s.doi(*d),.003,40000);g=X.dun(_op_mc(),-.3,.3,'y',.001)
        X.M('van','R_go2',vet(s,X.S(lambda x,y,z,q=q,g=g:np.maximum(van(x,z,q),g.f(x,y,z)).astype(np.float32),s.lo,s.hi)).doi(*d),.0024,90000)
        for x,z in V:
            c=X.dun(X.tron(x,z,.034),q*(WG+.020),q*(WG+.041),'y',.006);ra=X.dun([(x-.006,z-.04),(x+.004,z-.04),(x+.006,z+.04),(x-.004,z+.04)],-.4,.4,'y',.0005)
            X.M('oc',TH,c.doi(*d),.0025,2500);X.M('ranh','D',vet(c,ra).doi(*d),.0018,1200)
NET=dict(optay_tron=net_optay_tron,optay_go=net_optay_go,optay_cao_su=net_optay_cao_su)

# kiểu chụp "so": phụ kiện bày rời đúng chỗ trong ảnh mẫu. Neo: điểm trên phụ kiện (ở vị trí lắp) và điểm ảnh tương ứng trên ảnh mẫu 1344x756
# nòng gốc neo ở điểm nằm đúng khoảng cách nhìn của máy ảnh, để nó đứng yên tại chỗ lắp
BAY={'nong_dai':((X_MAT+NONG['dai'],0,0),(1262,333)),'nong_thuong':((1.2,0,0),(645.802,321.195)),
     'optay_tron':((.30,0,-.78),(112,452)),'optay_go':((.30,0,-.78),(230,468)),'optay_cao_su':((.30,0,-.78),(350,512)),
     'dan_7':((.365,0,-.75),(680,585)),'dan_dai':((.345,0,-.85),(792,582)),
     'kinh_cham_do_nho':((1.70,0,Z_RAY),(483,176)),'dau_ham_giat':((_dau(0),0,0),(946,383)),'dau_giam_thanh':((_dau(0),0,0),(944,483))}
THAO={'khoa_truot':(-.25,0,.42),'thuoc_sau':(-.25,0,.42),'an_toan':(-.25,0,.62),'nong':(.35,0,.85),'kinh':(.35,0,1.25),'dau':(.75,0,.85),'bua':(-.35,0,.2),'co':(.05,-.4,-.15),
      'lay_thao':(.3,-.45,-.05),'lay_khoa':(.3,.45,-.05),'optay':(-.75,0,-.1),'dan':(.35,0,-.95)}
MO={'khoa_truot':(-.3,0,0),'thuoc_sau':(-.3,0,0),'an_toan':(-.3,0,0),'dan':(-.12,0,-.85)}      # khóa trượt lùi 30 mm (nòng đứng yên như súng thật), băng đạn rút
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 16,5 độ, gần như chiếu song song. Mốc a: tâm miệng nòng (lỗ nòng trong ảnh),
# b: trục nòng ở đuôi khóa trượt (lấy theo hướng các cạnh dài của thân).
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=16.5,xa=100.0,nhin=(1.2,0,0),a=(2.45,0,0),b=(0,0,0),pa=(854.5,358.75),pb=(448,285.6),luoi=(-.4,2.6,-1.4,.5),
             den=((1.2,0,-.4),2.8),vung_than=(395,240,880,552))
# Mốc kiểm góc máy: x, y theo súng thật (khóa trượt rộng 28 mm, tay cầm 22 mm, nòng 6 inch); z đọc từ ảnh.
MOC=[((2.44,0,0),(852.5,358.5),'tâm miệng nòng'),((2.37,0,.24),(843,314),'đỉnh đầu ruồi'),((2.44,-.14,-.29),(835,413),'góc trước dưới khối đầu nòng, hông phải'),
     ((-.055,-.11,-1.246),(435,524),'góc sau đáy tay cầm, hông phải'),((.47,-.11,-1.273),(521,546),'góc trước đáy tay cầm, hông phải'),
     ((.03,-.14,-.22),(440,333),'góc sau dưới hông phải khóa trượt'),((1.11,-.05,-.665),(627,443),'góc trước dưới vòng cò, hông phải')]

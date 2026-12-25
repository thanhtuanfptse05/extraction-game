"""Khẩu 19, M249 (tên làm việc; trong game đặt tên riêng): súng máy một nòng, dây đạn trong hộp treo dưới thân.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/19-m249.png) qua máy ảnh ANH_MAU:
ảnh được nắn thẳng về mặt phẳng hông súng (y = 0 và y = -0,38) rồi đọc bằng lưới 10 mm.
x = 0 ở mặt sau thân máy, z = 0 là trục nòng, nòng tới tâm miệng chụp lửa x = 7,83. 1 = 100 mm.
Đối chiếu súng thật cùng loại: dài cả báng cố định khoảng 1.040 mm, nòng 465 mm. Bề dày ngang (trục Y) là số ước theo súng thật.
Chất: H thân máy, S thép, N nhựa, A nhôm băng đạn, C đồng, D đen; màu riêng R_... khai trong VAT_LIEU_RIENG.
Bộ phận gốc: than_may, nap_nap (nắp nạp, mở lên quanh bản lề trước), tay_keo, tay_cam, co, nong, chup_lua, ong_hoi, quai_xach,
chan_de, chan_trai, chan_phai (chân chống gập liền thân, loại thứ nhất trong ảnh).
Phụ kiện của riêng khẩu: báng (pk_bang_*), ốp (pk_op_*), hộp đạn hoặc băng đạn (pk_dan_*). Kính và đầu nòng dùng chung: phu_kien_chung.py.

Chồng bóng dáng (do/chong.py qua ANH_MAU, kiểu so): thân 87%; báng cố định 83%, báng rút 79%, báng ống 64%; ốp nhựa 78%, ốp lỗ 74%,
ốp khe 76%; hộp đạn 91%, túi đạn 86%, băng đạn 78%; chân chống 44%.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục Y) là số ước. Phụ kiện đọc từ bóng dáng nên đã trừ phần dài thêm do bề dày nhìn xiên (_co); số đó cũng là ước.
- Chân chống: ảnh mẫu không lắp nó trên thân, chỗ kẹp trên ống hơi (x = 5,47) chọn theo súng thật. Chân mảnh nên số trùng thấp (44%).
- Báng ống: chân sau và thanh chống đơn giản hơn ảnh mẫu (64%).
- Ốp trong ảnh mẫu là ống tròn kiểu súng trường; ở đây đặt dưới nòng, ôm ống hơi, vì nòng có quai xách và ống hơi chiếm chỗ.
  Mấu tròn và khối kẹp dưới ống hơi thuộc op_ray_duoi, bỏ khi lắp ốp khác.
- Khay nạp dưới nắp chưa dựng: mở nắp thấy lòng thân trơn. Dây đạn chỉ có sáu viên đi lên hông trái.
- Băng đạn rời cắm ổ hông trái chúc 45 độ theo súng thật; ảnh mẫu bày đứng.
- Ảnh mở chỉ bung chân chống xuống, không xòe chân sang hai bên như ảnh mẫu (xòe 29 độ chỉ có trong kiểu chụp so).
- Hông thân ít gờ, tấm và ốc hơn ảnh mẫu; tay cầm và tay xách không có rãnh."""
from kit import *
import math
import bpy
from mathutils import Matrix,Vector

TEN_KHAU='Súng máy dây đạn (M249)'
DAI=10.4
VAT_LIEU_RIENG={'R_hop':dict(ten='Olive Drab Polymer',kieu='nhua',mau='4F5E4C'),
                'R_vai':dict(ten='Olive Canvas',kieu='nhua',mau='5E6448')}
GAN={'kinh':(1.85,0,.49),'dau':(7.25,0,0,.09)}

def _xoay(ten,tam,truc,goc):
    """Xoay cả bộ phận quanh một trục đi qua `tam` lúc dựng (chân chống gập, đồ bày theo ảnh mẫu)."""
    M=Matrix.Translation(tam)@Matrix.Rotation(math.radians(goc),4,truc)@Matrix.Translation(-Vector(tam))
    for o in PARTS.get(ten,[]):
        o.matrix_world=M@o.matrix_world
        for m in o.modifiers:
            if m.type=='BOOLEAN': m.object.matrix_world=M@m.object.matrix_world

def _oc(x,z,y,r):
    """Đầu ốc nổi hai bên thân, sáu cạnh (nhẹ hơn oc() của kit)."""
    for q in(-1,1): tru((x,q*(y-.02),z),(x,q*(y+.012),z),r,'S',6)
# ---------------- thân ----------------
def than_may():
    bo('than_may')
    s=lambda zt,zb,w:mc2(zt,zb,w*.72,(w,zt-.05),(w,zb+.04),w*.8)
    tam([(-.13,.36),(-.08,.42),(.36,.42),(.36,-.54),(.06,-.54),(.0,-.44),(-.06,-.1)],.72,'H',0,.03)                      # tấm đuôi, mặt sau nghiêng
    than([(.34,s(.29,-.46,.35)),(1.7,s(.29,-.48,.35)),(2.4,s(.29,-.42,.35)),(2.9,s(.29,-.4,.35))],'H')                          # thân máy
    than([(2.7,s(.3,-.32,.34)),(3.2,s(.3,-.32,.34))],'H')                                              # khối nòng trước
    hop(.42,.57,.32,.32,.2,'H',0,.02)                                                                       # thước ngắm sau
    o=moi(tam,[(.3,.4),(.3,.62),(.39,.77),(.54,.77),(.6,.62),(.6,.4)],.12,'H',0,.015)
    khoet(o,moi(tru,(.47,-.2,.64),(.47,.2,.64),.07,'H',8))
    for z in(.15,-.02): hop(1.6,z,2.4,.05,.04,'H',-.36,.008)                                              # gờ rãnh tay kéo
    hop(1.3,-.36,1.6,.04,.03,'H',-.355,0)
    hop(2.29,-.2,.78,.34,.14,'H',.4,.015)                                                                  # ổ băng đạn hông trái
    for x,z in((.08,.25),(.12,-.25),(.25,.0)): _oc(x,z,.37,.03)                                            # ốc tấm đuôi
    for x,z in((.75,-.3),(1.05,-.3),(2.05,-.28),(2.6,-.25),(3.0,.1)): _oc(x,z,.355,.028)                   # ốc thân
    vong(.2,-.54,.08,.1,.015,'S')                                                                          # khoen dây đeo

def nap_nap():
    bo('nap_nap')
    s=mc2(.42,.28,.26,(.34,.39),(.35,.3),.33)
    than([(.36,s),(2.72,s)],'H')
    hop(1.85,.44,2.0,.06,.21,'H',0,.01)                                                                     # đế ray
    for i in range(14): hop(.92+i*.143,.475,.07,.035,.21,'H',0,0)                                         # răng ray
    hop(2.2,.3,.5,.26,.08,'H',-.33,.01)                                                                    # chốt nắp

def tay_keo():
    bo('tay_keo');hop(2.55,-.06,.22,.13,.16,'S',-.43,.02);hop(2.47,-.06,.08,.08,.08,'D',-.52,0)

def tay_cam():
    bo('tay_cam')
    tam([(.44,-.43),(1.22,-.43),(1.15,-.75),(.72,-1.76),(-.03,-1.68),(.48,-.8)],.3,'N',0,.035)
    for i in range(7): hop(.62-i*.09,-1.0-i*.095,.04,.02,.32,'N',0,0,-65)
    bo('co')
    dai([(1.21,-.62),(1.24,-.98),(1.64,-.99),(1.66,-.5)],.05,.12,'H')
    tam([(1.4,-.5),(1.44,-.62),(1.42,-.76),(1.36,-.82),(1.38,-.68),(1.36,-.55)],.06,'S',0,.008)

def nong():
    bo('nong')
    tien([(3.15,.17),(3.42,.17),(3.44,.14),(5.25,.13),(5.27,.155),(5.97,.155),(5.99,.1),(7.25,.09)],'S',10)
    tam([(5.75,.12),(5.77,.42),(5.83,.5),(6.02,.5),(6.02,.12)],.12,'S',0,.012)                              # đầu ruồi
    o=moi(tru,(5.925,-.06,.53),(5.925,.06,.53),.12,'S',10);khoet(o,moi(tru,(5.925,-.2,.53),(5.925,.2,.53),.055,'S',8))
    bo('chup_lua')
    o=moi(tien,[(7.25,.1),(7.28,.12),(7.83,.12)],'S',10);tien([(7.82,.07),(7.835,.07)],'D',8)
    for i in range(4):
        a=math.radians(45+i*90);tru((7.45,.12*math.sin(a),.12*math.cos(a)),(7.75,.12*math.sin(a),.12*math.cos(a)),.03,'D',4)

def ong_hoi():
    bo('ong_hoi')
    than([(3.15,mc(-.1,-.3,.2)),(5.3,mc(-.1,-.3,.2))],'H')
    tien([(5.2,.14),(5.55,.14),(5.57,.16),(5.95,.16),(5.97,.14),(6.2,.14)],'S',10,-.35)
    tien([(6.19,.075),(6.21,.075)],'D',8,-.35)

def quai_xach():
    bo('quai_xach')
    ong(3.3,3.6,.2,.16,'S',10)
    tru((3.45,-.12,.15),(3.85,-.2,.35),.05,'S',6);tru((3.85,-.2,.35),(3.85,-.2,.81),.05,'S',6)
    tru((3.85,-.2,.81),(2.95,-.2,1.13),.07,'S',8)

def op_ray_duoi():
    bo('op_ray_duoi')
    than([(2.95,mc(-.22,-.62,.28)),(4.35,mc(-.22,-.62,.28))],'H')
    for i in range(10): hop(3.05+i*.13,-.42,.07,.22,.62,'H',0,0)
    than([(4.8,mc(-.3,-.64,.15)),(5.3,mc(-.3,-.58,.15))],'H')
    o=moi(tru,(4.62,-.2,-.575),(4.62,.2,-.575),.13,'S',10);khoet(o,moi(tru,(4.62,-.3,-.575),(4.62,.3,-.575),.055,'S',8))

def chan_chong(mo_ra=False):
    """Chân chống gập liền thân (loại thứ nhất trong ảnh): đế kẹp ống hơi, hai chân rời, gập về trước dọc nòng."""
    bo('chan_de');ong(5.38,5.56,.21,.16,'S',10,-.35);hop(5.47,-.6,.2,.12,.32,'S',0,.01)
    H=(5.47,0,-.62);L=1.75
    for ten,q in(('chan_trai',1),('chan_phai',-1)):
        bo(ten);xe=math.radians(29 if mo_ra else 3)
        a=Vector(H)+Vector((0,q*.1,0));b=a+Vector((0,q*math.sin(xe),-math.cos(xe)))*L
        tru(a,b,.055,'S',6);tru(a,a+(b-a)*.55,.075,'S',6)
        hop(b.x,b.z,.32,.05,.16,'S',b.y,.01)
        if not mo_ra: _xoay(ten,H,'Y',-93)

def _co(ten,tam,kx,kz):
    """Co một bộ phận vừa dựng quanh điểm tam (x, z): bóng dáng trên ảnh dài hơn vật thật một khoảng bằng bề dày ngang nhìn xiên."""
    for o in PARTS[ten]:
        for v in o.data.vertices: v.co.x=tam[0]+(v.co.x-tam[0])*kx;v.co.z=tam[1]+(v.co.z-tam[1])*kz
def _bay_chan():
    """Kiểu chụp so: chân chống mở, dời tới chỗ nó đứng trong ảnh mẫu (đỉnh đế kẹp ở điểm ảnh của nó)."""
    import may_anh;M=may_anh.cua(__import__(__name__));T=Matrix.Translation(Vector(M.sau(M.chieu((6.0,0,-1.12))))-Vector((5.47,0,-.35)))
    for t in('chan_de','chan_trai','chan_phai'):
        for o in PARTS[t]:
            o.matrix_world=T@o.matrix_world
            for m in o.modifiers:
                if m.type=='BOOLEAN': m.object.matrix_world=T@m.object.matrix_world
# ---------------- phụ kiện của riêng khẩu ----------------
# Mỗi phụ kiện đo trên ảnh mẫu ở chỗ nó được bày, rồi dời về chỗ lắp: điểm súng = điểm đọc trên ảnh + DOI[tên].
DOI=dict(bang_co_dinh=(2.37,-1.62),bang_rut=(3.47,.3),bang_ong=(4.75,2.07),op_nhua=(-3.45,-3.79),op_lo=(-2.85,-2.86),op_mlok=(-2.25,-1.895))
def bang_co_dinh():
    """Báng cố định nhựa, đúng loại của khẩu (ảnh: báng trên cùng)."""
    bo('pk_bang_co_dinh')
    tam([(-.13,.43),(-.58,.43),(-.98,.21),(-1.33,.12),(-1.91,.07),(-2.03,.2),(-3.08,.28),(-3.2,.24),(-3.18,-.94),(-3.06,-.98),
         (-1.95,-.9),(-1.75,-.8),(-1.8,-.54),(-1.13,-.38),(-.2,-.35),(-.05,-.34)],.46,'N',0,.045)
    tam([(-3.3,.26),(-3.18,.28),(-3.16,-.96),(-3.28,-.98)],.5,'N',0,.02)                                     # đế cao su
    vong(-3.2,.38,.07,.12,.014,'S')
    hop(-.08,.06,.14,.5,.3,'N',0,.015)                                                                      # mộng cắm
    _co('pk_bang_co_dinh',(-.13,.43),.905,.87);[setattr(v.co,'z',v.co.z-.07) for o in PARTS['pk_bang_co_dinh'] for v in o.data.vertices]
def bang_rut():
    """Báng rút hai thanh (ảnh: báng giữa)."""
    bo('pk_bang_rut')
    tam([(-3.18,.36),(-3.05,.45),(-2.97,.4),(-2.97,-.5),(-3.05,-.58),(-3.18,-.5)],.56,'N',0,.04)            # đế vai
    for z in(.24,-.36):
        tru((-2.97,0,z),(-.9,0,z),.06,'S',8);tru((-2.97,0,z),(-2.65,0,z),.085,'S',8)
    than([(-1.28,mc(.37,-.48,.24)),(-.3,mc(.37,-.48,.24))],'N')
    hop(-.19,-.1,.22,.42,.32,'N',0,.02);tru((-1.6,0,-.06),(-1.28,0,-.06),.1,'S',8)
    _co('pk_bang_rut',(-.13,-.06),.9,.88)
def bang_ong():
    """Báng ống kiểu súng trường (ảnh: báng dưới cùng)."""
    bo('pk_bang_ong')
    tien([(-1.0,.17),(-.05,.17),(-.03,.15),(.02,.15)],'H',10)
    tam([(-2.2,.3),(-.75,.33),(-.42,.22),(-.42,-.2),(-1.0,-.2),(-2.15,-.12)],.42,'N',0,.04)                 # thân, tựa má
    tam([(-2.5,.2),(-2.18,.22),(-2.1,-.13),(-1.9,-1.03),(-1.98,-1.14),(-2.35,-1.14),(-2.48,-.78)],.46,'N',0,.035)   # chân sau, đế vai
    dai([(-1.98,-1.0),(-.95,-.25)],.12,.2,'N')                                                               # thanh chống chéo
def _op_than(dau,cuoi,zt,zb,w):
    return [(dau,mc(zt,zb,w,.55,.55,.2,.2)),(cuoi,mc(zt,zb,w,.55,.55,.2,.2))]
def _rang(x1,x2,z,y,day,n,dz=.035,huong='tren'):
    for i in range(n):
        x=x1+(i+.5)*(x2-x1)/n
        if huong=='tren': hop(x,z,(x2-x1)/n*.5,dz,day,'H',y,0)
        else: hop(x,z,(x2-x1)/n*.5,day,dz,'H',y,0)
def op_nhua():
    """Ốp nhựa đúng loại của khẩu (ảnh: ốp trên cùng): máng chữ U ôm ống hơi dưới nòng."""
    bo('pk_op_nhua')
    u=[(-.27,-.2),(-.27,-.62),(-.2,-.71),(.2,-.71),(.27,-.62),(.27,-.2),(.22,-.2),(.22,-.58),(.16,-.65),(-.16,-.65),(-.22,-.58),(-.22,-.2)]
    than([(2.95,u),(4.8,u)],'N')
    than([(4.8,mc(-.22,-.71,.28)),(5.0,mc(-.22,-.71,.28))],'N')
    for z in(-.33,-.43,-.53): hop(3.85,z,1.6,.025,.03,'N',-.27,0)
    tru((4.9,-.3,-.4),(4.9,-.27,-.4),.045,'D',8);ong(4.84,4.96,.08,.045,'N',8,-.78)
def op_lo():
    """Ốp ray bốn mặt có lỗ tròn (ảnh: ốp giữa)."""
    bo('pk_op_lo');z0=-.46
    than(_op_than(2.95,5.1,z0+.25,z0-.25,.26),'H');tien([(5.09,.16),(5.11,.16)],'D',8,z0)
    _rang(3.0,5.05,z0+.28,0,.18,15);_rang(3.0,5.05,z0,-.28,.18,15,huong='ben');_rang(3.0,5.05,z0-.28,0,.18,15)
    for i in range(8): tru((3.2+i*.26,-.18,z0+.18),(3.2+i*.26,-.245,z0+.115),.05,'D',6)
def op_mlok():
    """Ốp dài khe chữ nhật (ảnh: ốp dưới cùng)."""
    bo('pk_op_mlok');z0=-.46
    than(_op_than(2.95,5.5,z0+.25,z0-.25,.26),'H');ong(5.5,5.56,.26,.2,'H',8,z0)
    _rang(3.05,5.45,z0+.28,0,.18,17)
    for i in range(4):
        for z in(z0+.09,z0-.09): hop(3.5+i*.5,z,.36,.055,.05,'D',-.245,0)
    tru((3.12,-.23,z0),(3.12,-.27,z0),.04,'D',8)
def dan_hop(xoay_anh=False):
    """Hộp nhựa đựng dây đạn, treo dưới thân lệch trái; dây đạn đi lên hông trái vào khay nạp (ảnh: hộp xanh)."""
    bo('pk_dan_hop');yc=.12;zt=-.48;zb=-1.93
    s=[(yc-.38,zt),(yc+.04,zt),(yc+.38,zt-.47),(yc+.38,zb+.05),(yc+.33,zb),(yc-.33,zb),(yc-.38,zb+.05)]
    than([(1.62,[(y,z) for y,z in s]),(1.67,[(y if y<yc else yc+(y-yc)*.92,z if z<zt-.01 else z-.03) for y,z in s]),(2.89,[(y if y<yc else yc+(y-yc)*.92,z if z<zt-.01 else z-.03) for y,z in s]),(2.94,s)],'R_hop')
    hop(2.38,zt+.02,.62,.04,.42,'N',yc-.06,.01);hop(2.38,zt+.06,.3,.04,.2,'N',yc-.06,.008)                 # nắp kẹp
    if not xoay_anh:
        for i in range(6):
            z=-.42+i*.11;tru((2.05,.42,z),(2.38,.42,z),.04,'C',6)                                          # dây đạn lên hông trái
        hop(2.12,-.15,.1,.66,.08,'N',.46,0)
    else: _xoay('pk_dan_hop',(2.28,yc,zb),'Z',90)
def dan_tui(xoay_anh=False):
    """Túi vải đựng dây đạn, nắp cứng (ảnh: túi giữa)."""
    bo('pk_dan_tui');yc=.12;zt=-.48;zb=-1.83;q=lambda z,w:mc(z,zb,w,.85,.75,.04,.08,yc)
    than([(1.75,mc(zt-.18,zb,.29,.85,.75,.04,.08,yc)),(1.8,mc(zt-.16,zb-.01,.31,.85,.75,.04,.08,yc)),(2.83,mc(zt-.16,zb-.01,.31,.85,.75,.04,.08,yc)),(2.88,mc(zt-.18,zb,.29,.85,.75,.04,.08,yc))],'R_vai')
    than([(1.74,mc(zt,zt-.2,.32,.85,.85,.2,.2,yc)),(2.89,mc(zt,zt-.2,.32,.85,.85,.2,.2,yc))],'N')          # nắp cứng
    for x in(2.05,2.6): hop(x,zt+.04,.16,.08,.5,'R_vai',yc,.02)                                              # quai trên nắp
    hop(2.15,-1.2,.12,1.05,.03,'R_vai',yc-.32,.006);hop(2.88,-1.0,.04,.36,.36,'R_vai',yc,.008)             # dây dọc, nắp túi hông
    for x in(1.95,2.35,2.75): tru((x,yc-.3,zt-.27),(x,yc-.34,zt-.27),.03,'S',6)
def dan_bang(xoay_anh=False):
    """Băng đạn rời cắm ổ hông trái, chúc 45 độ (ảnh: băng đạn đứng)."""
    bo('pk_dan_bang');y=.3;z=-.15
    tam([(1.95,z),(1.97,z-.6),(2.02,z-1.2),(2.1,z-1.84),(2.82,z-1.84),(2.72,z-1.2),(2.66,z-.6),(2.62,z)],.25,'A',y,.025)
    for xx in(2.15,2.4): tam([(xx,z-.08),(xx+.02,z-1.2),(xx+.06,z-1.74),(xx+.1,z-1.74),(xx+.06,z-1.2),(xx+.04,z-.08)],.27,'A',y,0)
    hop(2.42,z-1.87,.76,.06,.29,'N',y,.01);hop(2.25,z+.04,.5,.06,.18,'C',y,.01)
    if not xoay_anh: _xoay('pk_dan_bang',(2.3,y,z),'X',45)
PK=dict(bang_co_dinh=bang_co_dinh,bang_rut=bang_rut,bang_ong=bang_ong,op_nhua=op_nhua,op_lo=op_lo,op_mlok=op_mlok,dan_hop=dan_hop,dan_tui=dan_tui,dan_bang=dan_bang)
DUNG_CHUNG={'kinh_holo':'holo','kinh_lang_kinh':'lang_kinh','kinh_hai_nac':'hai_nac','dau_chup_lua':'chup_lua','dau_giam_thanh':'giam_thanh','dau_ham_giat':'ham_giat'}
CAU_HINH={'mac_dinh':['bang_co_dinh','op_nhua','dan_hop'],
          'ho_tro':['bang_rut','op_lo','dan_tui','kinh_holo','dau_ham_giat'],
          'tam_xa':['bang_ong','op_mlok','dan_bang','kinh_hai_nac','dau_giam_thanh'],
          'kinh_4x':['bang_co_dinh','op_nhua','dan_hop','kinh_lang_kinh']}
def dung(ds):
    so=('so' in ds)
    than_may();nap_nap();tay_keo();tay_cam();nong();ong_hoi();quai_xach()
    if so or not any(p.startswith('op_') for p in ds): op_ray_duoi()
    chan_chong(so)
    if so: _bay_chan()
    if any(p.startswith('dau_') for p in ds): xoa_bo('chup_lua')
    for p in ds:
        if p in PK: PK[p](so) if p.startswith('dan_') else PK[p]()
        elif p in DUNG_CHUNG:
            import phu_kien_chung as C
            bo('pk_'+p);C.lap(DUNG_CHUNG[p],GAN['kinh' if p.startswith('kinh') else 'dau'])
THAO=dict(nap_nap=(0,0,.7),tay_keo=(0,-.5,0),tay_cam=(0,0,-.9),co=(0,0,-.5),nong=(1.6,0,0),chup_lua=(2.3,0,0),quai_xach=(.6,0,1.2),ong_hoi=(.9,0,-.9),
          op_ray_duoi=(0,0,-1.2),chan_de=(2.0,0,-1.6),chan_trai=(2.4,.5,-1.8),chan_phai=(2.4,-.5,-1.8),bang=(-1.6,0,0),op=(0,0,-1.4),dan=(0,0,-1.8),kinh=(0,0,1.0),dau=(2.9,0,0))
MO=dict(tay_keo=(-.9,0,0),dan=(0,0,-.9),nap_nap=dict(tam=(2.72,0,.42),truc=(0,1,0),xoay=55),   # tay kéo lùi hết cỡ, hộp tháo xuống, nắp nạp mở lên quanh bản lề trước
        chan_trai=dict(tam=(5.47,0,-.62),truc=(0,1,0),xoay=93),chan_phai=dict(tam=(5.47,0,-.62),truc=(0,1,0),xoay=93))   # chân chống bung xuống
# Máy ảnh của ảnh mẫu: lệch 38 độ, chúc 17 độ, gần như chiếu song song. Mốc a: tâm miệng chụp lửa; b: trục nòng ở mặt sau thân máy.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(3.9,0,0),a=(7.8,0,0),b=(0,0,0),pa=(991,455),pb=(487,337.6),luoi=(-.2,8,-2,1.2),
             den=((3.9,0,0),10.4),vung_than=(450,280,1000,500))
def _bay():
    import may_anh;M=may_anh.cua(__import__(__name__))
    # ao(tên, điểm trên súng sau khi co, cùng điểm đó đọc trên ảnh trước khi co)
    ao=lambda t,g,a:((g[0],0,g[1]),tuple(float(v) for v in M.chieu((a[0]-DOI[t][0],0,a[1]-DOI[t][1]))))
    return {'so':((0,0,0),(487,337.6)),'bang_co_dinh':ao('bang_co_dinh',(-1.555,-.253),(-1.705,-.275)),'bang_rut':ao('bang_rut',(-1.543,-.06),(-1.7,-.06)),
            'bang_ong':ao('bang_ong',(-1.14,-.445),(-1.3,-.53)),
            'op_nhua':ao('op_nhua',(3.975,-.45),(4.2,-.45)),'op_lo':ao('op_lo',(4.025,-.46),(4.25,-.46)),'op_mlok':ao('op_mlok',(4.225,-.46),(4.475,-.46)),
            'dan_hop':((2.66,-.555,-1.93),(232,636)),'dan_tui':((2.88,-.18,-1.83),(400,662)),'dan_bang':((1.95,.175,-.15),(467,547))}
try: BAY=_bay()
except ImportError: BAY={}

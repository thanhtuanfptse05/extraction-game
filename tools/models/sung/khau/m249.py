"""Khẩu 19, M249 (tên làm việc; trong game đặt tên riêng): súng máy một nòng, dây đạn trong hộp treo dưới thân.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/19-m249.png) qua máy ảnh ANH_MAU:
ảnh được nắn thẳng về mặt phẳng hông súng (y = 0 và y = -0,38) rồi đọc bằng lưới 10 mm.
x = 0 ở mặt sau thân máy, z = 0 là trục nòng, nòng tới tâm miệng chụp lửa x = 7,83. 1 = 100 mm.
Đối chiếu súng thật cùng loại: dài cả báng cố định khoảng 1.040 mm, nòng 465 mm. Bề dày ngang (trục Y) là số ước theo súng thật.
Chất: H thân máy, S thép, N nhựa, A nhôm băng đạn, C đồng, D đen; màu riêng R_... khai trong VAT_LIEU_RIENG.
Bộ phận gốc: than_may, nap_nap (nắp nạp, mở lên quanh bản lề trước), tay_keo, tay_cam, co, nong, chup_lua, ong_hoi, quai_xach,
chan_de, chan_trai, chan_phai (chân chống gập liền thân, loại thứ nhất trong ảnh).
Phụ kiện của riêng khẩu: báng (pk_bang_*), ốp (pk_op_*), hộp đạn hoặc băng đạn (pk_dan_*). Kính và đầu nòng dùng chung: phu_kien_chung.py.

Chồng bóng dáng (do/chong.py qua ANH_MAU, kiểu so): thân 87% (--vung 450,280,1000,500); báng cố định 83%, báng rút 78%, báng ống 64%;
ốp nhựa 79%, ốp lỗ 73%, ốp khe 76%; hộp đạn 88%, túi đạn 86%, băng đạn 83%; chân chống 44%. Cả ảnh (gồm kính, đầu nòng dùng chung chưa bày): 64%.
Tam giác: thân trần 3.044 (cấu hình mặc định, gồm báng, ốp, hộp đạn: 4.212). Phụ kiện riêng của khẩu đều dưới 800.
Cấu hình tam_xa 7.152 và kinh_4x 6.420 vượt 6.000 vì kính dùng chung hai_nac (2.888) và lang_kinh (2.208), không phải phần của khẩu này.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục Y) là số ước. Phụ kiện đọc từ bóng dáng nên đã trừ phần dài thêm do bề dày nhìn xiên (_co); số đó cũng là ước.
- Chân chống: ảnh mẫu không lắp nó trên thân, chỗ kẹp trên ống hơi (x = 5,47) chọn theo súng thật. Chân mảnh nên số trùng thấp (44%).
- Báng ống: chân sau và thanh chống đơn giản hơn ảnh mẫu (64%).
- Ốp trong ảnh mẫu là ống tròn kiểu súng trường; ở đây đặt dưới nòng, ôm ống hơi, vì nòng có quai xách và ống hơi chiếm chỗ.
  Mấu tròn và khối kẹp dưới ống hơi thuộc op_ray_duoi, bỏ khi lắp ốp khác.
- Khay nạp dưới nắp chưa dựng: mở nắp thấy lòng thân trơn. Dây đạn chỉ có sáu viên đi lên hông trái.
- Băng đạn rời cắm ổ dưới thân lệch trái, nghiêng 30 độ. Súng thật nghiêng gần 45 độ; ở 45 độ băng trông như chọc ra ngoài nên giảm.
- Quai xách có hai tư thế dựng sẵn: đứng như ảnh mẫu, và gập dọc hông phải khi lắp kính (chưa phải chi tiết động trong MO).
- Ảnh mở chỉ bung chân chống xuống, không xòe chân sang hai bên như ảnh mẫu (xòe 29 độ chỉ có trong kiểu chụp so).
- Hông thân ít gờ, tấm và ốc hơn ảnh mẫu; tay xách không có rãnh. Báng rút: đế vai và ổ thanh đơn giản hơn ảnh, thanh không có ren."""
from kit import *
import math
import bpy
from mathutils import Matrix,Vector

TEN_KHAU='Súng máy dây đạn (M249)'
DAI=10.4
VAT_LIEU_RIENG={'R_hop':dict(ten='Olive Drab Polymer',kieu='nhua',mau='565C46'),
                'R_op':dict(ten='Grey Polymer',kieu='nhua',mau='46484A'),
                'R_vai':dict(ten='Olive Canvas',kieu='nhua',mau='6C7354'),
                'R_bang':dict(ten='Light Grey Magazine Steel',kieu='thep',mau='959AA0')}
GAN={'kinh':(1.85,0,.49),'dau':(7.25,0,0,.09)}
O_BANG=(2.3,.25,-.36)        # tâm miệng ổ băng đạn rời (dưới thân lệch trái), trục xoay 30 độ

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
    than([(2.7,s(.3,-.32,.34)),(2.86,s(.3,-.32,.34)),(2.98,s(.18,-.32,.31)),(3.2,s(.18,-.32,.31))],'H')
    tru((3.02,-.1,.22),(3.02,-.42,.22),.05,'S',6);hop(2.32,.15,.24,.1,.04,'D',-.355,0)                       # chốt khóa nòng, cửa khay nạp                                              # khối nòng trước
    tam([(.18,.4),(.22,.5),(.68,.5),(.74,.4)],.36,'H',0,.02)                                                  # đế thước ngắm sau
    o=moi(tam,[(.26,.48),(.3,.64),(.42,.74),(.56,.74),(.66,.6),(.68,.48)],.1,'H',0,.015)                      # tai thước ngắm, lỗ ngắm to
    khoet(o,moi(tru,(.48,-.2,.61),(.48,.2,.61),.065,'H',8))
    tru((.32,-.06,.63),(.32,.06,.63),.05,'H',8)                                                              # núm chỉnh
    vong(-.08,.46,.06,.1,.014,'S')                                                                         # khoen trên góc đuôi
    hop(1.48,-.62,.42,.2,.5,'H',0,.015);_oc(1.48,-.65,.25,.035)                                             # khối cò, chốt ngang
    for z in(.15,-.02): hop(1.6,z,2.4,.05,.04,'H',-.36,.008)                                              # gờ rãnh tay kéo
    hop(1.3,-.36,1.6,.04,.03,'H',-.355,0)
    o=moi(hop,2.3,O_BANG[2]-.02,.8,.28,.34,'H',O_BANG[1],.015)                                              # ổ băng đạn dưới thân lệch trái, nghiêng 30 độ
    o.matrix_world=Matrix.Translation(O_BANG)@Matrix.Rotation(math.radians(30),4,'X')@Matrix.Translation(-Vector(O_BANG))@o.matrix_world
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
    bo('tay_keo')
    hop(2.4,-.06,.36,.12,.08,'S',-.39,.012)                                                                 # thân tay kéo trong rãnh
    tru((2.3,-.47,-.06),(2.8,-.5,-.07),.07,'S',4);tru((2.79,-.5,-.07),(2.81,-.5,-.07),.045,'D',4)          # ống vuông chĩa về trước, đầu rỗng
    hop(2.33,-.06,.08,.1,.12,'S',-.44,.008)

def tay_cam():
    bo('tay_cam')
    tam([(.44,-.43),(1.22,-.43),(1.15,-.75),(.72,-1.76),(-.03,-1.68),(.48,-.8)],.3,'N',0,.035)
    for i in range(8): hop(.64-i*.05,-.98-i*.1,.5,.02,.32,'N',0,0,-6)                                     # rãnh ngón ngang
    bo('co')
    dai([(1.2,-.62),(1.23,-.99),(1.64,-1.0),(1.66,-.6)],.07,.15,'H')
    tam([(1.4,-.5),(1.44,-.62),(1.42,-.76),(1.36,-.82),(1.38,-.68),(1.36,-.55)],.06,'S',0,.008)

def nong():
    bo('nong')
    tien([(3.15,.17),(3.42,.17),(3.44,.14),(5.25,.13),(5.27,.155),(5.97,.155),(5.99,.1),(7.25,.09)],'S',10)
    tam([(5.78,.12),(5.8,.34),(5.85,.4),(6.0,.4),(6.0,.12)],.1,'S',0,.01)                              # đầu ruồi
    o=moi(tru,(5.92,-.05,.43),(5.92,.05,.43),.085,'S',10);khoet(o,moi(tru,(5.92,-.2,.43),(5.92,.2,.43),.04,'S',8))
    bo('chup_lua')
    o=moi(tien,[(7.25,.1),(7.28,.12),(7.83,.12)],'S',10);tien([(7.82,.07),(7.835,.07)],'D',8)
    for i in range(4):
        a=math.radians(45+i*90);tru((7.45,.12*math.sin(a),.12*math.cos(a)),(7.75,.12*math.sin(a),.12*math.cos(a)),.03,'D',4)

def ong_hoi():
    bo('ong_hoi')
    than([(3.15,mc(-.1,-.3,.2)),(5.3,mc(-.1,-.3,.2))],'H')
    for x in(4.3,4.9): tru((x,-.19,-.2),(x,-.21,-.2),.045,'D',6)
    tien([(5.2,.14),(5.55,.14),(5.57,.16),(5.95,.16),(5.97,.14),(6.2,.14)],'S',10,-.35)
    tien([(6.19,.075),(6.21,.075)],'D',8,-.35)

def quai_xach(gap=False):
    """Quai xách trên nòng. Dựng đứng như ảnh mẫu; gap=True (khi lắp kính) gập nằm dọc hông phải, khỏi che đường ngắm."""
    bo('quai_xach')
    ong(3.3,3.6,.2,.16,'S',10)
    if gap:
        tru((3.45,-.17,-.02),(3.62,-.31,-.02),.05,'S',6);tru((3.62,-.31,-.02),(3.75,-.33,-.02),.05,'S',6)
        tru((3.75,-.33,-.02),(4.55,-.33,-.02),.1,'N',8)                                                     # tay nắm nằm dọc nòng
        return
    tru((3.45,-.12,.15),(3.85,-.2,.35),.05,'S',6);tru((3.85,-.2,.35),(3.85,-.2,.81),.05,'S',6)
    tru((3.85,-.2,.81),(3.72,-.2,.86),.05,'S',6);tru((3.72,-.2,.86),(2.95,-.2,1.13),.1,'N',8)                # tay nắm dày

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
    T=[(-.05,.43,-.34,.2),(-.2,.43,-.35,.21),(-.58,.43,-.36,.21),(-.98,.21,-.37,.18),(-1.13,.17,-.38,.17),(-1.33,.12,-.43,.17),(-1.77,.08,-.53,.18),
       (-1.79,.08,-.8,.2),(-1.91,.07,-.88,.21),(-2.03,.2,-.9,.22),(-2.4,.25,-.93,.23),(-3.08,.28,-.98,.23),(-3.2,.24,-.94,.22)]
    than([(x,mc(zt,zb,w,.45,.7,.3,.1)) for x,zt,zb,w in reversed(T)],'N')                                 # mặt vát trên chạy dọc như ảnh mẫu
    for z in(.3,-.18): tru((-.08,-.16,z),(-.08,-.19,z),.035,'D',6)
    tam([(-3.3,.26),(-3.18,.28),(-3.16,-.96),(-3.28,-.98)],.5,'N',0,.02)                                     # đế cao su
    vong(-3.2,.38,.07,.12,.014,'S')
    hop(-.08,.06,.14,.5,.3,'N',0,.015)                                                                      # mộng cắm
    _co('pk_bang_co_dinh',(-.13,.43),.905,.87);[setattr(v.co,'z',v.co.z-.01) for o in PARTS['pk_bang_co_dinh'] for v in o.data.vertices]
def bang_rut():
    """Báng rút hai thanh (ảnh: báng giữa)."""
    bo('pk_bang_rut')
    tam([(-3.18,.36),(-3.05,.45),(-2.97,.4),(-2.97,-.5),(-3.05,-.58),(-3.18,-.5),(-3.11,-.25),(-3.11,.1)],.56,'N',0,.04)   # đế vai, lõm giữa
    for z in(.24,-.36):
        tru((-2.97,0,z),(-.9,0,z),.06,'S',8);tru((-2.97,0,z),(-2.65,0,z),.085,'S',8)
    than([(-1.15,mc(.3,-.42,.22)),(-.7,mc(.33,-.45,.26)),(-.35,mc(.42,-.52,.33)),(-.04,mc(.42,-.52,.34))],'N')   # khối đầu, mép trên dưới chạy liền đuôi thân
    for z in(.24,-.36): tru((-1.28,0,z),(-.75,0,z),.12,'N',8)                                              # ổ ôm thanh
    tru((-.25,-.33,-.09),(-.25,-.36,-.09),.05,'D',6);tru((-1.6,0,-.06),(-1.15,0,-.06),.1,'S',8)
    for z in(.24,-.36): tru((-.95,-.12,z),(-.95,-.14,z),.025,'D',6)
    _co('pk_bang_rut',(-.04,-.06),.9,1)
def bang_ong():
    """Báng ống kiểu súng trường (ảnh: báng dưới cùng)."""
    bo('pk_bang_ong')
    tien([(-1.0,.17),(-.05,.17),(-.03,.15),(.02,.15)],'H',10)
    tam([(-2.2,.3),(-.75,.33),(-.42,.22),(-.42,-.2),(-1.0,-.2),(-2.15,-.12)],.42,'N',0,.04)                 # thân, tựa má
    tam([(-2.5,.2),(-2.18,.22),(-2.1,-.13),(-1.9,-1.03),(-1.98,-1.14),(-2.35,-1.14),(-2.48,-.78)],.46,'N',0,.035)   # chân sau, đế vai
    dai([(-1.98,-1.0),(-.95,-.25)],.12,.2,'N')                                                               # thanh chống chéo
    for x in(-1.75,-1.05): hop(x,.02,.42,.035,.43,'D',0,0)                                                 # khe hông thân
    tam([(-1.85,-.42),(-1.5,-.3),(-1.47,-.36),(-1.82,-.49)],.16,'N',0,.01)                                 # cần mở báng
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
    than([(2.95,u),(4.8,u)],'R_op')
    than([(4.8,mc(-.3,-.71,.28)),(4.95,mc(-.3,-.71,.28))],'R_op')
    for q in(-1,1):
        tam([(4.95,-.32),(5.15,-.32),(5.2,-.38),(5.2,-.5),(4.95,-.56)],.05,'R_op',q*.24,.01)               # tai bắt trước
        tru((5.1,q*.26,-.42),(5.1,q*.275,-.42),.035,'D',6)
    for z in(-.33,-.43,-.53): hop(3.85,z,1.6,.025,.03,'N',-.27,0)
    ong(4.9,5.02,.08,.045,'R_op',8,-.78)
def op_lo():
    """Ốp ray bốn mặt có lỗ tròn (ảnh: ốp giữa)."""
    bo('pk_op_lo');z0=-.46
    than(_op_than(2.95,5.1,z0+.25,z0-.25,.26),'H');tien([(5.09,.16),(5.11,.16)],'D',8,z0)
    _rang(3.0,5.05,z0+.28,0,.18,15);_rang(3.0,5.05,z0,-.28,.18,15,huong='ben');_rang(3.0,5.05,z0-.28,0,.18,15)
    for i in range(8): x=3.2+i*.26;tru((x,-.19,z0+.185),(x,-.215,z0+.215),.065,'D',6)                     # lỗ tròn trên mặt vát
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
    nho=[(yc+(y-yc)*.8,zt-.06 if z>zt-.01 else (zb+.05 if z<zb+.01 else z)) for y,z in s]
    than([(1.62,nho),(1.72,s),(2.84,s),(2.94,nho)],'R_hop')                                                # vát lớn bốn cạnh đứng
    hop(2.4,zt+.03,.66,.06,.44,'N',yc-.05,.012);hop(2.4,zt+.08,.42,.05,.3,'N',yc-.05,.008)                 # nắp kẹp
    hop(2.78,zt+.06,.1,.1,.46,'N',yc-.05,.01);hop(2.0,zt+.05,.08,.08,.3,'N',yc-.05,.008)                    # bản lề, móc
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
    """Băng đạn rời cắm ổ dưới thân lệch trái, nghiêng 30 độ (ảnh: băng đạn đứng)."""
    bo('pk_dan_bang');_,y,z=O_BANG
    tam([(1.95,z),(1.93,z-.6),(1.97,z-1.2),(2.07,z-1.8),(2.8,z-1.78),(2.7,z-1.2),(2.64,z-.6),(2.62,z)],.25,'R_bang',y,.025)   # cong như quả chuối
    for k in(.3,.6): tam([(1.95+.67*k,z-.08),(1.93+.71*k,z-.6),(1.97+.73*k,z-1.2),(2.07+.73*k,z-1.7),(2.11+.73*k,z-1.7),(2.01+.73*k,z-1.2),(1.97+.71*k,z-.6),(1.99+.67*k,z-.08)],.27,'R_bang',y,0)
    tam([(2.04,z-1.8),(2.82,z-1.78),(2.82,z-1.86),(2.04,z-1.89)],.29,'N',y,.01);hop(2.25,z+.04,.5,.06,.18,'C',y,.01)
    if not xoay_anh: _xoay('pk_dan_bang',O_BANG,'X',30)
PK=dict(bang_co_dinh=bang_co_dinh,bang_rut=bang_rut,bang_ong=bang_ong,op_nhua=op_nhua,op_lo=op_lo,op_mlok=op_mlok,dan_hop=dan_hop,dan_tui=dan_tui,dan_bang=dan_bang)
DUNG_CHUNG={'kinh_holo':'holo','kinh_lang_kinh':'lang_kinh','kinh_hai_nac':'hai_nac','dau_chup_lua':'chup_lua','dau_giam_thanh':'giam_thanh','dau_ham_giat':'ham_giat'}
CAU_HINH={'mac_dinh':['bang_co_dinh','op_nhua','dan_hop'],
          'ho_tro':['bang_rut','op_lo','dan_tui','kinh_holo','dau_ham_giat'],
          'tam_xa':['bang_ong','op_mlok','dan_bang','kinh_hai_nac','dau_giam_thanh'],
          'kinh_4x':['bang_co_dinh','op_nhua','dan_hop','kinh_lang_kinh']}
def dung(ds):
    so=('so' in ds)
    than_may();nap_nap();tay_keo();tay_cam();nong();ong_hoi();quai_xach(any(p.startswith('kinh_') for p in ds))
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
            'dan_hop':((2.66,-.555,-1.93),(232,636)),'dan_tui':((2.88,-.18,-1.83),(400,662)),'dan_bang':((1.95,.125,-.36),(467,547))}
try: BAY=_bay()
except ImportError: BAY={}

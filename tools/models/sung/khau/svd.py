"""SVD (Dragunov, tên làm việc): súng bắn tỉa bán tự động thân dài, báng gỗ khoét rỗng có đệm má.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/16-svd.png (1344 x 756), Tuán đưa 25/12/2026.
Dáng và mọi số đo đọc từ ảnh mẫu của riêng khẩu này qua do/luoi.py và đường bao tự dò (xói bóng dáng theo bề dày ước, rồi đổi
điểm ảnh sang (x, z) bằng máy ảnh ANH_MAU). Cỡ: tổng dài khi lắp báng gỗ và hãm giật lấy theo SVD thật (1.225 mm).
Đối chiếu: nòng ngoài phía trước 18 mm, băng đạn 10 viên cao khoảng 130 mm.
x = 0 ở mặt sau thân máy; nòng trần dài tới x = 8,6 (chỗ gắn đầu nòng). Chuôi báng (thanh có lỗ) chìa ra sau tới x = -1,78.
Chất: S thép, P thép sáng, G gỗ, G2 gỗ tối, N nhựa, A nhôm băng đạn, D đen.
Bộ phận gốc: than (thân máy, khối thước ngắm, chuôi báng), nap (nắp che bụi), khoa_nong (khóa nòng và tay kéo bên phải),
chot_an_toan, co, lay_bang, thuoc_ngam (lá thước ngắm), nong (nòng, ống hơi, khối trích khí).
Phụ kiện pk_<chỗ gắn>_<loại>, dựng sẵn ở vị trí lắp. Kính và đầu nòng lấy từ phu_kien_chung.py (luồng "Thiết kế súng");
kính PSO kẹp hông do luồng AK-47 dựng, ở đây chỉ khai chỗ gắn hông GAN['kinh'] trên ray hông trái.
Nhóm gắn dưới nòng (chân chống, tay cầm đứng) không làm: chủ dự án bỏ ngày 25/12/2026.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ba ốp tay trong ảnh mẫu dài khoảng 300 mm, dài hơn chỗ trống giữa khối thước ngắm và khối trích khí của thân (khoảng 210 mm).
  Ở đây ốp được co theo chiều dài cho vừa thân, nên phần ốp trùng ảnh mẫu thấp.
- Báng nhựa trong ảnh mẫu có thêm một vòng cò ở đầu báng, trùng với vòng cò của thân: không dựng vòng cò thứ hai.
- Báng gấp khung trong ảnh mẫu không có tay cầm; thêm một tay cầm nhựa rời đi kèm báng gấp để súng cầm bắn được.
- Ba băng đạn trong ảnh mẫu bày gần như nhìn thẳng (góc khác thân), nên bóng dáng băng đạn chỉ so được tương đối.
- Bề dày ngang (trục Y) là số ước theo súng thật.
- Màu theo bộ vật liệu chung: gỗ trong ảnh mẫu cam hơn gỗ G một chút; nắp che bụi sáng hơn ảnh mẫu, mặt hông thân tối hơn.
- Trùng bóng dáng thân 89% đo trong vùng đa giác bám thân (bỏ nhãn chữ nằm ngay dưới nòng và ốp ray bày sát thân);
  --vung chữ nhật của do/chong.py không tách được nhãn chữ nên cho số thấp hơn (khoảng 70%).
Tam giác: thân trần 2.036; lắp đủ khoảng 3.900 đến 4.300; ốp ray là phụ kiện nặng nhất."""
from kit import *
import math
import phu_kien_chung as C

TEN_KHAU='SVD: bắn tỉa bán tự động báng gỗ khoét rỗng'
DAI=12.2
GAN={'kinh':(1.62,.19,-.06),'dau':(8.56,0,-.012,.09)}     # kinh: giữa mặt ngoài ray hông trái (kính kẹp hông); dau: tâm miệng nòng
def dich(P,dx=0,dz=0,kx=1,x0=0): return [(x0+(x-x0)*kx+dx,z+dz) for x,z in P]

# ---------------- thân máy ----------------
def than_sung():
    bo('than')
    # thân dưới và khối thước ngắm: mặt hông đọc từ đường bao (bề dày ước 30 mm)
    o=moi(tam,[(.18,.12),(.12,.04),(.03,-.02),(.03,-.18),(.13,-.21),(.16,-.36),(.33,-.41),(.34,-.49),(.64,-.5),(.9,-.37),(1.82,-.31),(2.3,-.3),(2.42,-.26),
               (3.02,-.26),(3.12,-.16),(3.2,-.09),(3.36,-.09),(3.36,.4),(3.3,.47),(2.95,.46),(2.72,.43),(2.64,.38),(2.42,.33),(2.22,.33),(2.22,.12)],.3,'S',0,.02)
    khoet(o,moi(tam,[(2.98,-.27),(3.2,-.27),(3.2,.08),(2.98,.08)],.2,'S',-.17,0))                          # hõm hông trước khối dưới
    tam([(2.95,.08),(3.34,.08),(3.34,.3),(2.95,.3)],.34,'S',0,.02)                                           # má khối thước ngắm
    for x in(.22,.62): oc(x,-.06,.15,.028)
    oc(1.0,-.24,.15,.026);oc(1.38,-.24,.15,.022)
    hop(1.62,-.06,1.25,.11,.04,'S',.17,.012)                                                                 # ray hông trái (đế kính kẹp hông)
    hop(1.62,-.06,1.2,.05,.02,'D',.195,0)
    # chuôi báng: thanh dẹt có lỗ ở đuôi
    o=moi(tam,[(-1.78,-.08),(-1.72,-.06),(.06,-.06),(.06,-.24),(-1.72,-.24),(-1.78,-.22)],.1,'S',0,.012)
    khoet(o,moi(tru,(-1.71,-.2,-.15),(-1.71,.2,-.15),.035,'D',8))
    # vòng cò liền thân dưới
    dai([(.55,-.47),(.56,-.73),(.65,-.81),(1.03,-.77),(1.15,-.68),(1.23,-.38)],.045,.08,'S')
    # vành trước khối thước ngắm ôm ống hơi
    tien([(3.3,.21),(3.32,.23),(3.42,.23),(3.44,.21)],'S',12,.25)
    bo('nap')
    s=lambda zt:mc2(zt,.1,.075,(.14,zt-.04),(.155,.13),.15)
    than([(.17,s(.17)),(.22,s(.21)),(.33,s(.27)),(.42,s(.33)),(2.24,s(.33))],'S')
    for x in(.76,1.52): than([(x,no(s(.33),.008)),(x+.05,no(s(.33),.008))],'S')
    hop(.14,.135,.05,.06,.08,'S',0,.01)                                                                     # chốt giữ nắp
    bo('khoa_nong')
    tru((2.58,-.13,.06),(2.58,-.25,.06),.03,'S',6);cau((2.58,-.27,.06),.05,'S',8,4)                          # tay kéo bên phải
    hop(2.2,.06,.8,.06,.03,'S',-.155,.008)
    bo('chot_an_toan')
    tam([(.95,-.17),(.98,-.09),(1.25,-.02),(1.95,.11),(1.97,.06),(1.25,-.1),(1.02,-.21)],.025,'S',-.165,.006)
    tru((.99,-.15,-.15),(.99,-.19,-.15),.05,'S',8)
    bo('co')
    dai([(.88,-.4),(.9,-.52),(.94,-.62),(1.01,-.68)],.04,.05,'S')
    bo('lay_bang')
    tam([(1.5,-.36),(1.66,-.36),(1.66,-.52),(1.72,-.72),(1.66,-.8),(1.58,-.64),(1.52,-.5)],.09,'S',0,.012)
    bo('thuoc_ngam')
    tam([(2.7,.43),(2.74,.52),(2.8,.55),(2.86,.5),(2.94,.48),(2.96,.43)],.2,'S',0,.01)
    hop(2.86,.47,.22,.035,.12,'S',0,.006)
    bo('nong')
    tien([(2.98,.11),(3.6,.11),(3.62,.12),(3.78,.12),(3.8,.09),(5.55,.09),(5.56,.12),(5.86,.12),(5.88,.09),(8.56,.09)],'S',8,-.012)
    tien([(3.44,.085),(5.0,.085),(5.01,.11),(5.2,.11),(5.22,.1),(5.55,.1)],'S',8,.258)                        # ống hơi
    tam([(5.42,.36),(5.62,.36),(5.72,.3),(5.8,.12),(5.86,-.05),(5.6,-.05),(5.5,.17)],.2,'S',0,.04)             # khối trích khí uốn xuống nòng
    tien([(5.0,.115),(5.02,.12),(5.12,.12),(5.14,.115)],'S',8,.258)

# ---------------- báng ----------------
BANG_GO=[(-2.63,-.01),(-2.66,-.18),(-2.6,-.9),(-2.53,-.99),(-2.28,-.98),(-.91,-.755),(-.81,-.8),(-.76,-.89),(-.44,-.95),(-.36,-.53),(-.22,-.46),
         (-.15,-.34),(0,-.27),(0,-.06),(-.19,-.07),(-.2,0),(-.345,.02),(-.37,.084),(-.44,.106),(-1.03,.02),(-1.95,.02),(-2.2,.01)]
LO_GO=[[(-1.67,-.335),(-1.64,-.29),(-1.41,-.18),(-1.3,-.18),(-1.13,-.12),(-.71,-.11),(-.615,-.15),(-.57,-.21),(-.59,-.32),(-.71,-.53),(-.94,-.64),(-1.55,-.735),(-1.65,-.67)],
       [(-1.965,-.145),(-1.894,-.249),(-1.908,-.427),(-2.192,-.586),(-2.306,-.607),(-2.334,-.589),(-2.334,-.297),(-2.064,-.152)]]
def _bang_lo(vien,lo,m,day=.34):
    o=moi(tam,vien,day,m,0,.03);khoet(o,*[moi(tam,l,day+.2,m,0,0) for l in lo])
    return o
def bang_go():
    bo('pk_bang_go');_bang_lo(BANG_GO,LO_GO,'G')
    tam([(-2.7,-.02),(-2.62,-.02),(-2.6,-.92),(-2.53,-1.0),(-2.7,-1.0)],.36,'N',0,.02)                       # đế báng
    hop(-.1,-.165,.2,.22,.24,'S',0,.012)                                                                    # khối thép ôm chuôi
    bo('pk_bang_go_dem')
    d=lambda zt,w:mc2(zt,.0,w*.55,(w,zt-.05),(w,.03),w)
    than([(-2.15,d(.18,.12)),(-2.07,d(.29,.16)),(-1.1,d(.3,.16)),(-1.0,d(.2,.13))],'G2')
    hop(-1.55,.0,.08,.06,.34,'S',0,.006)
BANG_NHUA=dich([(-3.03,.07),(-2.99,-.722),(-2.956,-.814),(-1.421,-.712),(-1.322,-.729),(-1.236,-.783),(-1.194,-.857),(-.895,-.93),(-.909,-.862),(-.824,-.565),
    (-.824,-.284),(-.682,-.21),(-.682,-.046),(-.554,.024),(-.583,.113),(-.81,.105),(-.824,.196),(-1.052,.2),(-1.236,.119),(-1.478,.097),(-1.49,.1),(-2.36,.1),(-2.657,.07),(-2.743,.05),(-2.92,.07)],.554,-.195)
LO_NHUA=[dich(l,.554,-.195) for l in([(-2.132,-.202),(-1.89,-.075),(-1.805,-.059),(-1.648,-.064),(-1.279,-.018),(-1.08,-.039),(-.995,-.129),(-.981,-.208),(-1.108,-.501),
    (-1.35,-.629),(-1.449,-.648),(-2.004,-.658),(-2.117,-.562)],[(-2.444,-.027),(-2.359,-.093),(-2.331,-.345),(-2.359,-.385),(-2.501,-.459),(-2.672,-.515),(-2.743,-.481),(-2.771,-.17),(-2.53,-.043)])]
def bang_nhua():
    bo('pk_bang_nhua');_bang_lo(BANG_NHUA,LO_NHUA,'N',.32)
    tam([(-2.47,-.13),(-2.44,-1.0),(-2.37,-1.0),(-2.4,-.13)],.34,'N',0,.012)                                      # gờ đế báng
    hop(-.08,-.165,.18,.22,.24,'S',0,.012)
    bo('pk_bang_nhua_dem')
    d=lambda zt,w:mc2(zt,-.1,w*.55,(w,zt-.05),(w,-.07),w)
    than([(-1.82,d(.03,.12)),(-1.75,d(.11,.16)),(-1.05,d(.11,.16)),(-.97,d(.05,.13))],'N')
def bang_gap():
    bo('pk_bang_gap');dz=-.19;dx=.114
    tam(dich([(-2.57,.23),(-2.49,-.37),(-2.47,-.79),(-2.37,-.86),(-2.25,-.86),(-2.16,-.76),(-2.2,-.5),(-2.26,.0),(-2.32,.2),(-2.44,.26)],dx,dz),.32,'N',0,.03)
    tien([(-2.3+dx,.07),(-.4+dx,.07)],'S',8,.13+dz)                                                         # ống trên
    tru((-2.2+dx,0,-.6+dz),(-1.0+dx,0,-.09+dz),.05,'S',8);tru((-1.0+dx,0,-.09+dz),(-.45+dx,0,-.11+dz),.05,'S',8)   # thanh chéo
    than([(-1.78+dx,mc2(.3+dz,.13+dz,.07,(.12,.36+dz),(.12,.18+dz),.1)),(-1.7+dx,mc2(.39+dz,.12+dz,.08,(.13,.35+dz),(.13,.17+dz),.1)),
          (-.95+dx,mc2(.39+dz,.12+dz,.08,(.13,.35+dz),(.13,.17+dz),.1)),(-.88+dx,mc2(.3+dz,.13+dz,.07,(.12,.26+dz),(.12,.18+dz),.1))],'N')   # gối má
    o=moi(tam,dich([(-.48,-.2),(-.12,-.1),(-.12,.14),(-.48,.2)],dx,dz),.24,'S',0,.02)                         # khối bản lề
    khoet(o,moi(tru,(-.05,0,-.165),(-.25,0,-.165),.04,'D',8))
    tru((-.42+dx,-.15,-.11+dz),(-.42+dx,.15,-.11+dz),.04,'S',8)
    bo('pk_bang_gap_tay')                                                                                   # tay cầm đi kèm báng gấp (ảnh mẫu không có)
    tam([(.2,-.42),(.62,-.44),(.5,-.72),(.4,-1.02),(.32,-1.08),(.14,-1.06),(.06,-1.0),(.18,-.7)],.26,'N',0,.03)

# ---------------- ốp tay: co theo chiều dài cho vừa chỗ trống trên thân ----------------
OP_SAU,OP_TRUOC=2.95,5.42
def _op(m,khe=True,ray=False):
    zc=.135;L=OP_TRUOC-OP_SAU
    s=lambda h,w:[(y,zc+z) for y,z in mc2(h,-h,w*.55,(w,h*.55),(w,-h*.6),w*.6)]
    than([(OP_SAU,s(.2,.19)),(OP_SAU+.06,s(.27,.25)),(OP_SAU+.45,s(.3,.27)),(OP_TRUOC-.12,s(.3,.27)),(OP_TRUOC-.1,s(.29,.26))],m)
    o=PARTS[CUR[0]][-1]
    if khe:
        k=[]
        for i in range(3):
            for y in(-1,1):
                x=OP_SAU+.45+i*L*.26;k+=[moi(hop,x,zc+.1,.26,.06,.1,m,y*.27,0),moi(hop,x+L*.13,zc-.08,.26,.06,.1,m,y*.27,0)]
        khoet(o,*k)
    if ray:
        for a,(dy,dz,rx) in enumerate(((0,.31,0),(-.29,0,90),(.29,0,90),(0,-.31,0))):
            for i in range(9):
                x=OP_SAU+.3+i*(L-.45)/8
                if rx: hop(x,zc,.08,.16,.07,'N',dy*1.04,0)
                else: hop(x,zc+dz*1.04,.08,.07,.17,'N',0,0)
    tien([(OP_TRUOC-.12,.31),(OP_TRUOC,.31),(OP_TRUOC+.02,.28)],'S',12,zc)                                    # vành trước
def op_go(): bo('pk_op_go');_op('G')
def op_nhua(): bo('pk_op_nhua');_op('N')
def op_ray(): bo('pk_op_ray');_op('N',True,True)

# ---------------- băng đạn ----------------
def _bang_dan(cao,cong,m='N',de=False,go=True,ngang=False,doc=False):
    """Băng đạn: mặt hông đọc từ ảnh mẫu, cong về trước theo cong (độ dời của đáy), gân nổi chữ Ш, gờ ngang hoặc rãnh dọc."""
    x0,x1=1.8,2.64;z0=-.2;zb=z0-cao;n=6
    f=lambda t:cong*t*t                                   # dời về trước theo độ sâu (t = 0 ở miệng, 1 ở đáy)
    sau=[(x0+f(i/n)*.8,z0-cao*i/n) for i in range(n+1)];truoc=[(x1+f(i/n),z0-cao*i/n) for i in range(n+1)]
    tam(truoc[:-1]+[(truoc[-1][0],zb+.05),(truoc[-1][0]-.05,zb),(sau[-1][0]+.05,zb),(sau[-1][0],zb+.05)]+sau[-2::-1],.3,m,0,.03)
    if de: tam([(sau[-1][0]-.03,zb+.08),(truoc[-1][0]+.03,zb+.08),(truoc[-1][0]+.02,zb-.02),(sau[-1][0]-.02,zb-.02)],.33,m,0,.02)
    if go:
        for u in(.2,.43,.83): tam([(x0+u*(x1-x0),z0-.25),(x0+u*(x1-x0)+.035,z0-.25),(x0+u*(x1-x0)+.035+f(.8),zb+.3),(x0+u*(x1-x0)+f(.8),zb+.3)],.32,m,0,.006)
        tam([(x0+.1,z0-.55),(x1-.06,z0-.55),(x1-.06+f(.3),z0-.59),(x0+.1+f(.3),z0-.59)],.32,m,0,.006)
    if doc:
        for u in(.3,.55,.8): tam([(x0+u*(x1-x0),z0-.15)]+[(x0+u*(x1-x0)+f(i/n)*.9,z0-cao*i/n) for i in range(2,n)][::1]+[(x0+u*(x1-x0)+f((n-1)/n)*.9+.035,z0-cao*(n-1)/n)]+[(x0+u*(x1-x0)+f(i/n)*.9+.035,z0-cao*i/n) for i in range(n-2,1,-1)]+[(x0+u*(x1-x0)+.035,z0-.15)],.32,m,0,.004)
    if ngang:
        for i in range(3): tam([(sau[-1][0],zb+.08+i*.06),(truoc[-1][0]-.02,zb+.08+i*.06),(truoc[-1][0]-.02,zb+.11+i*.06),(sau[-1][0],zb+.11+i*.06)],.32,m,0,.006)
    tam([(x0+.05,z0+.02),(x1-.05,z0+.02),(x1-.05,z0-.03),(x0+.05,z0-.03)],.22,'C',0,.01)
def dan_gan(): bo('pk_dan_gan');_bang_dan(1.25,.08,ngang=True)
def dan_de(): bo('pk_dan_de');_bang_dan(1.25,.06,de=True)
def dan_dai(): bo('pk_dan_dai');_bang_dan(1.75,.3,go=False,de=True,doc=True)

def kinh_pso():
    """Kính PSO kẹp hông: hàm kinh_pso của khẩu AK-47 (luồng AK-47 dựng; SVD dùng chung loại kính), gắn lên ray hông trái của khẩu này.
    Chất thép của hàm là màu riêng của AK nên đổi về S. Chưa có tệp ak_47.py trên nhánh này thì bỏ qua."""
    try: import ak_47
    except ImportError: return
    x,y,z=GAN['kinh'];ak_47.kinh_pso(x,y,z)
    for o in bo_nay():
        if o['chat']=='R_thep': o['chat']='S'
PK=dict(bang_go=bang_go,bang_nhua=bang_nhua,bang_gap=bang_gap,op_go=op_go,op_nhua=op_nhua,op_ray=op_ray,dan_gan=dan_gan,dan_de=dan_de,dan_dai=dan_dai)
def phu_kien(p):
    n,l=p.split('_',1)
    if p=='kinh_pso': bo('pk_kinh_pso');kinh_pso()
    elif n in('kinh','dau'): bo('pk_'+p);C.lap(l,GAN[n])
    elif p in PK: PK[p]()                      # phần đi kèm (đệm má, tay cầm báng gấp) do phụ kiện mẹ dựng
def dung(ds):
    than_sung()
    for p in ds: phu_kien(p)
CAU_HINH={'mac_dinh':['bang_go','op_go','dan_gan','dau_ham_giat'],
          'nhua':['bang_nhua','op_nhua','dan_de','dau_chup_lua'],
          'gap':['bang_gap','op_ray','dan_dai','dau_giam_thanh'],
          'pso':['bang_go','op_go','dan_gan','dau_ham_giat','kinh_pso'],
          'tran':[]}
THAO=dict(nap=(0,0,.75),khoa_nong=(-.2,-.55,.15),chot_an_toan=(0,-.45,0),co=(0,0,-.55),lay_bang=(0,0,-.7),thuoc_ngam=(0,0,.45),nong=(1.6,0,0),
          bang=(-1.5,0,0),pk_bang_go_dem=(-1.5,0,.55),pk_bang_nhua_dem=(-1.5,0,.55),pk_bang_gap_tay=(-.4,0,-.7),op=(.2,0,1.0),dan=(0,0,-1.6),dau=(1.0,0,0))
MO=dict(khoa_nong=(-.7,0,0),dan=(0,0,-1.0),nap=(-.45,0,.25))
# neo phụ kiện bày rời: điểm trên súng ở y = 0 và điểm ảnh tương ứng trên ảnh mẫu 1344 x 756
NEO={'bang_go':((0,-.15),(331,183)),'bang_go_dem':((0,-.15),(331,183)),'bang_nhua':((.554,-.195),(300,310)),'bang_nhua_dem':((.554,-.195),(300,310)),
     'bang_gap':((.114,-.19),(244,443)),'bang_gap_tay':((.114,-.19),(244,443)),
     'op_go':((OP_TRUOC,.135),(1105,203)),'op_nhua':((OP_TRUOC,.135),(1063,273)),'op_ray':((OP_TRUOC,.135),(1018,327)),
     'dan_gan':((2.22,-.2),(245,522)),'dan_de':((2.22,-.2),(345,550)),'dan_dai':((2.22,-.2),(468,548)),'dau_ham_giat':((8.56,-.012),(1089.3,478.2))}
BAY={p:((x,0,z),px) for p,((x,z),px) in NEO.items()}
# Máy ảnh của ảnh mẫu: lệch 38 độ, chúc 17 độ, gần như chiếu song song (góc xoay thừa 0,01 độ). Mốc a: tâm đầu hãm giật, b: trục nòng ở mặt sau thân máy.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(4.5,0,0),a=(9.36,0,0),b=(0,0,0),pa=(1148.5,491),pb=(488,340),luoi=(-2,9.6,-1.4,.9),den=((4.5,0,0),12),
             vung_than=(350,300,1160,512))

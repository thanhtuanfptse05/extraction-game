"""MP5 (tên làm việc; trong game khẩu có tên riêng): tiểu liên thân thép dập, cụm cò nhựa, ống lên đạn trên nòng.
Ảnh mẫu: /mnt/project-files/thiet-ke-2/sung/20-khau/anh-mau/05-mp5.png (chủ dự án đưa ngày 25/12/2026, không nằm trong repo).
Dáng và số đo thân đọc từ ảnh mẫu bằng máy ảnh ANH_MAU (do/luoi.py, do/may_anh.py): cạnh trái và cạnh dưới đọc ở mặt hông gần (y = -nửa dày),
cạnh phải và cạnh trên ở mặt xa (y = +nửa dày), vì máy ảnh nhìn từ trước bên phải và chúc xuống.
Cỡ: x = 0 ở mặt sau nắp đuôi, tâm miệng nòng x = 4,9 (đuôi tới miệng nòng 490 mm, theo súng thật cùng loại; nòng 225 mm).
Bộ phận gốc: than_tren (thân thép, giếng đạn, ống lên đạn, đầu ruồi, thước ngắm), nap_sau (nắp đuôi, bỏ khi lắp báng), cum_co (cụm cò nhựa
có tay cầm và vòng cò), co, khoa_nong, tay_lay_dan, nong. Phụ kiện pk_<chỗ gắn>_<loại>, dựng sẵn ở vị trí lắp.
Chất: S thép, P thép sáng, N nhựa, A nhôm băng đạn, C đồng, D đen.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu vẽ phụ kiện không cùng tỉ lệ với thân: ba ốp trước dài gần 1,7 lần chỗ trống giữa thân và đầu ruồi, bốn băng đạn nhỏ hơn giếng đạn.
  Ở đây ốp làm vừa chỗ trống (126 mm), băng đạn phóng 1,35 lần cho vừa giếng; dáng giữ theo ảnh, nên ảnh chồng của phụ kiện lệch cỡ.
- Ảnh mẫu tự mâu thuẫn ở vài chỗ (mặt trên thân hơi dốc về sau, ống lên đạn nhỏ dần về trước): thân ở đây giữ mặt trên phẳng, ống hai bậc.
- Ốp ray: bỏ hàng ray trên cùng vì đụng ống lên đạn (ảnh mẫu vẽ ray trên ở chỗ ống lên đạn nằm).
- Dấu đỏ và chữ trên cụm cò không dựng (giao việc). Tay lên đạn đặt chếch lên trên như ảnh, không gập ở hông trái như súng thật.
- Đơn giản hơn ảnh mẫu: đế báng rút là tấm vát (ảnh mẫu cong và có khối ôm phức tạp hơn), ô lõm trên giếng đạn, rãnh dọc ống lên đạn,
  mặt đẽo trên tay cầm. Màu: mặt trên ống lên đạn sáng hơn ảnh mẫu khoảng 40 trên thang 255 (vệt sáng của đèn), các mặt hông lệch dưới 18.
- Bề dày ngang (trục Y) mọi bộ phận là số ước theo súng thật cùng loại.
Tự kiểm 25/12/2026: thân trùng ảnh mẫu 89,9% (che nhãn chữ và ốp ray nằm sát); tam giác thân trần 2.324, lắp đủ tối đa 5.316; cạnh hở 0."""
from kit import *
import math
import phu_kien_chung as C
from mathutils import Matrix

def xoay_x(ds,goc,tam=(0,0,0)):
    """Xoay các khối quanh trục song song X đi qua tam (y, z)."""
    M=Matrix.Translation((0,tam[1],tam[2]))@Matrix.Rotation(math.radians(goc),4,'X')@Matrix.Translation((0,-tam[1],-tam[2]))
    for o in ds: o.data.transform(M)
def cat_u(zt,zb,w,wi,zi,c=.35,k=0.):
    """Mặt cắt chữ U hở trên (ốp trước): ngoài nửa dày w, đáy zb; lòng nửa dày wi, đáy lòng zi; c: vát góc dưới; k: nới thêm."""
    w+=k;wi=wi;zb-=k;h=zt-zb;hi=zt-zi
    ngoai=[(-w,zt),(-w,zb+h*c),(-w*.62,zb),(w*.62,zb),(w,zb+h*c),(w,zt)]
    trong=[(wi,zt),(wi,zi+hi*c*.8),(wi*.6,zi),(-wi*.6,zi),(-wi,zi+hi*c*.8),(-wi,zt)]
    return ngoai+trong

# ---------------- thân ----------------
TOP=.33          # mặt trên thân thép
DAY=-.12         # đáy thân thép, cũng là mặt trên cụm cò
def cat_than(w=.25,day=DAY):
    """Thân thép dập: mặt trên hẹp, vai vát rộng, hông có rãnh dọc, đáy vát nhẹ."""
    return [(-.15,TOP),(.15,TOP),(w,.24),(w,.13),(w-.03,.11),(w-.03,.075),(w,.055),(w,day+.03),(w-.03,day),(-w+.03,day),(-w,day+.03),(-w,.055),(-w+.03,.075),(-w+.03,.11),(-w,.13),(-w,.24)]
def than_sung():
    bo('than_tren')
    o=moi(than,[(.38,cat_than()),(2.2,cat_than()),(2.4,cat_than(day=-.075)),(2.64,cat_than(day=-.075))],'S')
    khoet(o,moi(hop,1.865,.215,.45,.19,.16,'S',-.25,0))                                                   # cửa thoát vỏ khoét thật ở hông phải
    for x1,x2 in((1.18,1.25),(1.44,1.5)): tam([(x1,TOP-.01),(x1+.02,TOP+.045),(x2,TOP+.045),(x2,TOP-.01)],.24,'S',0,.01)   # hai vấu kẹp chân kính
    o=moi(tam,[(1.78,DAY+.02),(2.13,DAY+.02),(2.14,-.46),(2.09,-.49),(1.85,-.51),(1.79,-.48)],.42,'S',0,.02)  # giếng đạn
    khoet(o,moi(tam,[(1.84,DAY+.08),(2.075,DAY+.08),(2.075,-.6),(1.84,-.6)],.26,'S',0,0))
    tam([(1.92,-.2),(2.06,-.2),(2.06,-.36),(1.92,-.36)],.03,'S',-.215,.008)                                  # nút nhả băng
    tien([(2.62,.13),(2.64,.135),(2.95,.135),(2.97,.12)],'S',8,z=.255)                                       # mũi thân ôm ống lên đạn
    tam([(2.62,-.06),(2.62,.25),(2.7,.25),(2.7,.0)],.3,'S',0,.015)                         # tấm trước thân
    tien([(2.62,.15),(2.64,.165),(2.77,.165),(2.79,.15)],'S',10)                                             # vòng giữ ốp trước
    for x in(2.72,2.86): tru((x,-.1,.255),(x,-.14,.255),.025,'D',6)
    tien([(2.95,.105),(3.86,.1),(3.87,.088),(4.3,.085)],'S',8,z=.255)                                        # ống lên đạn hai bậc
    # thước ngắm sau: đế trên thân, trống xoay có lỗ ngắm
    tam([(.3,TOP-.01),(.34,.4),(.42,.4),(.44,.47),(.7,.47),(.72,.4),(.76,TOP-.01)],.36,'S',0,.02)
    tien([(.44,.075),(.45,.085),(.69,.085),(.7,.075)],'S',8,z=.55,xoay=0)
    tru((.7,0,.55),(.71,0,.55),.03,'D',6)
    # đầu ruồi: vòng kẹp nòng, khối ôm đầu ống lên đạn, vòng che đầu ruồi
    tien([(4.29,.12),(4.31,.135),(4.46,.135),(4.47,.12)],'S',8,z=.255);tien([(4.47,.07),(4.475,.07)],'D',8,z=.255)
    tam([(4.12,.0),(4.12,.2),(4.3,.25),(4.44,.25),(4.44,-.06),(4.2,-.06)],.16,'S',0,.015)
    ong(4.38,4.45,.125,.085,'S',10,z=.52);tam([(4.39,.37),(4.39,.43),(4.44,.43),(4.44,.37)],.12,'S',0,.006);tru((4.41,0,.42),(4.41,0,.5),.016,'S',6)
    bo('nong')
    tien([(2.6,.095),(3.8,.095),(3.81,.105),(4.1,.105),(4.11,.125),(4.42,.125),(4.43,.085),(4.72,.08),(4.73,.075),(4.88,.075),(4.9,.065)],'S',8)
    tien([(4.9,.035),(4.905,.035)],'D',8)
    for i in range(3):
        a=math.radians(90+i*120);tru((4.74,.07*math.sin(a),.07*math.cos(a)),(4.74,.1*math.sin(a),.1*math.cos(a)),.03,'S',6)   # ba vấu khóa đầu nòng
    bo('khoa_nong')
    hop(1.865,.215,.5,.17,.36,'P',0,.01);tru((1.66,-.17,.215),(1.66,-.19,.215),.03,'D',6)
    bo('tay_lay_dan')
    tru((3.62,-.06,.3),(3.62,-.11,.44),.025,'S',6);hop(3.62,.49,.24,.1,.1,'N',-.11,.02,-4)
    bo('nap_sau')
    s=lambda w,zt,zb:[(-w*.6,zt),(w*.6,zt),(w,zt-.08),(w,zb+.04),(w*.85,zb),(-w*.85,zb),(-w,zb+.04),(-w,zt-.08)]
    than([(-.06,s(.22,.33,-.08)),(-.01,s(.26,.4,DAY)),(.38,s(.26,.4,DAY))],'S')
    dai([(-.07,.26),(-.16,.22),(-.18,.02),(-.1,-.02)],.03,.03,'S',-.2)                                       # khoen dây đeo sau
    bo('cum_co')
    tam([(0,DAY),(1.7,DAY),(1.7,-.48),(1.62,-.53),(.98,-.53),(.9,-.58),(.55,-.48),(.06,-.31),(0,-.26)],.4,'N',0,.025)
    tam([(.88,-.56),(.75,-.82),(.54,-1.26),(.41,-1.39),(.05,-1.23),(.04,-1.15),(.55,-.47)],.34,'N',0,.07)      # tay cầm
    for q in(-1,1): tam([(.58,-.62),(.72,-.66),(.5,-1.1),(.38,-1.2),(.22,-1.12)],.02,'N',q*.165,.006)         # mảng nhám hai bên tay cầm
    dai([(.86,-.55),(.88,-.83),(.99,-.93),(1.26,-.94),(1.36,-.82),(1.41,-.65),(1.47,-.52)],.055,.12,'N')        # vòng cò
    tam([(.72,-.17),(.76,-.15),(1.05,-.31),(1.03,-.35)],.03,'S',-.215,.006);tru((.73,-.2,-.17),(.73,-.235,-.17),.04,'S',8)   # cần chọn chế độ
    dai([(1.62,-.5),(1.66,-.58),(1.72,-.67)],.035,.12,'S')                                                    # lẫy nhả băng sau giếng
    for x,z in((.1,-.2),(1.6,-.3),(1.6,-.44)): oc(x,z,.2,.028)
    bo('co')
    dai([(1.02,-.5),(.99,-.6),(.97,-.7),(1.04,-.8)],.045,.07,'S')

# ---------------- báng (thay nắp đuôi) ----------------
def bang_rut():
    """Báng rút hai thanh: khối ôm đuôi thân, hai thanh thép, đế báng có gân."""
    bo('pk_bang_rut')
    s=lambda w,zt,zb:[(-w*.6,zt),(w*.6,zt),(w,zt-.07),(w,zb+.05),(w*.8,zb),(-w*.8,zb),(-w,zb+.05),(-w,zt-.07)]
    o=moi(than,[(-.12,s(.24,.33,-.09)),(-.08,s(.27,.37,DAY)),(.38,s(.27,.37,DAY))],'N')
    khoet(o,moi(hop,.12,.12,.24,.16,.6,'N',0,0))                                                           # khoang hai bên khối
    oc(.2,.0,.27,.03)
    for y in(-.15,.15): tien([(-1.76,.045),(-.1,.045)],'S',6,z=.16,y=y)
    tien([(-.3,.065),(-.1,.065)],'N',8,z=.16,y=-.15);tien([(-.3,.065),(-.1,.065)],'N',8,z=.16,y=.15)
    tam([(-2.08,.36),(-2.0,.4),(-1.74,.34),(-1.7,.22),(-1.78,.05),(-1.9,-.6),(-1.96,-.7),(-2.04,-.72),(-2.1,-.62),(-2.11,.25)],.36,'N',0,.06)   # đế báng
    for i in range(9): hop(-2.115,.22-i*.1,.025,.045,.3,'D',0,0)                                            # gân đế báng
def bang_co_dinh():
    """Báng cố định nhựa: khối ôm đuôi, cổ thắt, thân báng sâu."""
    bo('pk_bang_co_dinh')
    s=lambda w,zt,zb,k=.6:[(-w*k,zt),(w*k,zt),(w,zt-.06),(w,zb+.06),(w*k,zb),(-w*k,zb),(-w,zb+.06),(-w,zt-.06)]
    o=moi(than,[(-2.06,s(.17,.03,-.86)),(-2.0,s(.19,.06,-.9)),(-1.6,s(.19,.06,-.84)),(-1.0,s(.17,.06,-.5)),(-.6,s(.15,.06,-.42)),
                (-.35,s(.2,.24,-.38)),(-.1,s(.27,.37,-.36)),(.38,s(.27,.37,-.36))],'N')
    khoet(o,moi(tam,[(-.02,DAY+.005),(-.02,-.31),(.04,-.35),(.5,-.53),(.5,DAY+.005)],.41,'N',0,0))   # lòng ôm đuôi thân và cụm cò
    for x,z in((-1.62,-.32),(-1.15,-.28)): tru((x,-.15,z),(x,-.2,z),.035,'D',8)
    oc(.2,-.22,.27,.03)
def bang_gap():
    """Báng khung gập sang hông: bản lề, khung hai cửa sổ, đế sau."""
    bo('pk_bang_gap')
    o=moi(tam,[(.02,.3),(-.4,.04),(-1.92,.04),(-2.0,-.02),(-2.0,-.86),(-1.92,-.94),(-1.75,-.94),(0,-.29),(0,DAY)],.24,'N',0,.025)
    khoet(o,moi(tam,[(-1.86,-.08),(-1.44,-.08),(-1.44,-.64),(-1.5,-.7),(-1.86,-.8)],.4,'N',0,0),moi(tam,[(-1.26,-.1),(-.98,-.17),(-.94,-.24),(-.94,-.4),(-1.0,-.46),(-1.26,-.55)],.4,'N',0,0))
    for x,z in((-.55,-.14),(-.55,-.3)): tru((x,-.15,z),(x,.15,z),.022,'D',6)
    tam([(-1.97,.06),(-2.07,.02),(-2.07,-.9),(-1.97,-.95)],.3,'N',0,.02)                                   # đế báng
    tam([(.02,.33),(.38,.33),(.38,DAY),(.02,DAY)],.5,'S',0,.02)                                          # khối bản lề
    tru((.08,-.26,.25),(.08,.26,.25),.04,'S',8);tru((.08,-.27,.0),(.08,.27,.0),.04,'S',8)
    hop(.28,.1,.1,.14,.04,'D',-.25,0)

# ---------------- ốp trước (vừa chỗ trống từ vòng giữ ốp tới đầu ruồi) ----------------
X1,X2=2.79,4.07
def op_rong():
    """Ốp chữ U to bản, đầu trước loe có gờ."""
    bo('pk_op_rong')
    c=lambda k=0,z=.13:cat_u(z,-.2,.22,.13,-.12,.35,k)
    than([(X1,c(-.02,.11)),(X1+.05,c()),(X2-.2,c()),(X2-.12,c(.025)),(X2,c(.025))],'N')
    oc(X2-.18,.0,.25,.03)
def op_gan():
    """Ốp tròn có gân vòng."""
    bo('pk_op_gan')
    c=lambda k=0:cat_u(.12,-.19,.2,.13,-.12,.42,k);n=10;b=(X2-X1-.1)/n;tr=[(X1,c(-.02)),(X1+.05,c())]
    for i in range(n): x=X1+.05+i*b;tr+=[(x+.015,c(.02)),(x+b-.035,c(.02)),(x+b-.015,c())]
    tr+=[(X2,c())];than(tr,'N')
def op_ray():
    """Ốp ray: ray hai hông và dưới, khe thoát nhiệt hình bầu dục ở hông trên."""
    bo('pk_op_ray')
    c=cat_u(.11,-.24,.23,.14,-.13,.18)
    o=moi(than,[(X1,c),(X2,c)],'S')
    khoet(o,*[moi(tru,(X1+.16+i*.24,-.4,.03),(X1+.16+i*.24,.4,.03),.045,'S',6) for i in range(5)])
    for i in range(12):
        x=X1+.07+i*.105
        hop(x,-.265,.06,.05,.2,'S',0,0)
        for q in(-1,1): hop(x,-.12,.06,.1,.05,'S',q*.25,0)

# ---------------- băng đạn ----------------
def _cong(x0,uon,dai_,sau=.23):
    """Đường bao băng đạn cong (nhìn ngang): miệng ở trên giếng, cong về trước."""
    tr,ph=[],[];n=6
    for i in range(n+1):
        t=i/n;z=-.02-dai_*t;x=x0+uon*t*t;tr.append((x,z));ph.append((x+sau,z))
    return tr,ph
def bang_dan(bo_ten,uon,dai_,y=0,dz=0):
    bo(bo_ten) if bo_ten else None
    tr,ph=_cong(1.845,uon,dai_);P=[(x,z+dz) for x,z in ph]+[(x,z+dz) for x,z in tr[::-1]]
    tam(P,.22,'A',y,.015)
    tam([(x-.075,z+dz) for x,z in ph[1:-1]]+[(x-.155,z+dz) for x,z in ph[-2:0:-1]],.24,'A',y,.008)        # gân dọc giữa hai bên
    bx,bz=tr[-1];tam([(bx-.03,bz+dz+.05),(bx-.03,bz+dz-.04),(bx+.33,bz+dz-.04),(bx+.33,bz+dz+.05)],.26,'A',y,.015)   # đế băng
    tam([(1.83,-.02+dz),(1.85,.05+dz),(2.05,.05+dz),(2.07,-.02+dz)],.14,'C',y,.01)                          # viên đạn trên miệng
def dan_cong(): bang_dan('pk_dan_cong',.4,2.1)
def dan_thang(): bang_dan('pk_dan_thang',.0,1.95)
def dan_doi():
    bang_dan('pk_dan_doi',.4,2.1);bang_dan(None,.4,2.1,.32,-.1)
    for z in(-.75,-1.15): u=.4*((z+.02)/-2.1)**2;tam([(1.845+u-.03,z+.06),(2.075+u+.03,z+.06),(2.075+u+.03,z-.12),(1.845+u-.03,z-.12)],.62,'N',.16,.015)
def dan_trong():
    """Băng trống đôi: tháp tiếp đạn ngắn giữa, hai trống hai bên."""
    bo('pk_dan_trong')
    tam([(1.845,-.02),(2.075,-.02),(2.075,-.62),(1.845,-.62)],.22,'A',0,.015);tam([(1.83,-.02),(1.85,.05),(2.05,.05),(2.07,-.02)],.14,'C',0,.01)
    for y in(-.27,.27):
        tien([(-.15,.38),(-.13,.43),(.13,.43),(.15,.38)],'A',12)
        PARTS['pk_dan_trong'][-1].data.transform(Matrix.Translation((1.96,y,-.95))@Matrix.Rotation(math.radians(90),4,'Z'))
        tru((1.96,y*1.6,-.95),(1.96,y*1.68,-.95),.07,'A',8)
    tam([(1.78,-.55),(2.14,-.55),(2.14,-1.4),(1.78,-1.4)],.24,'N',0,.02)

# ---------------- đầu nòng riêng: chụp lửa ba chấu ----------------
def ba_chau():
    bo('pk_dau_ba_chau');x=4.73
    tien([(x,.11),(x+.02,.125),(x+.2,.125),(x+.22,.11),(x+.26,.11),(x+.28,.12),(x+.62,.12),(x+.64,.105)],'S',9)
    o=PARTS['pk_dau_ba_chau'][-1]
    khoet(o,moi(tien,[(x+.1,.08),(x+.8,.085)],'D',9),*[moi(hop,x+.55,.1,.4,.1,.055,'D',0,0) for _ in range(3)])
    for i,d in enumerate(o.modifiers): xoay_x([d.object],i*120-120) if i>0 else None
    tien([(x+.3,.08),(x+.31,.08)],'D',9)

PK=dict(bang=dict(rut=bang_rut,co_dinh=bang_co_dinh,gap=bang_gap),op=dict(rong=op_rong,gan=op_gan,ray=op_ray),
        dan=dict(cong=dan_cong,thang=dan_thang,doi=dan_doi,trong=dan_trong),dau=dict(ba_chau=ba_chau))
GAN={'kinh':(1.34,0,TOP+.045),'dau':(4.9,0,0,.075)}
CHUNG=dict(kinh=('holo','cham_do_ong','ong_ngan'),dau=('giam_thanh','ham_giat'))
def phu_kien(p):
    n,l=p.split('_',1)
    if l in CHUNG.get(n,()): bo('pk_'+p);C.lap(l,GAN[n])
    else: PK[n][l]()
def dung(ds):
    than_sung()
    for p in ds: phu_kien(p)
    if sum(p.startswith('bang_') for p in ds)==1: xoa_bo('nap_sau')      # báng thay nắp đuôi; kiểu "so" bày cả ba báng rời nên giữ nắp
TEN_KHAU='MP5 (tên làm việc)'
DAI=7.0
CAU_HINH={'mac_dinh':['bang_rut','op_rong','dan_cong'],
          'gon':['bang_gap','op_gan','dan_thang','dau_ba_chau'],
          'dac_nhiem':['bang_co_dinh','op_ray','dan_doi','dau_giam_thanh','kinh_holo'],
          'ho_tro':['bang_rut','op_ray','dan_trong','dau_ham_giat','kinh_cham_do_ong'],
          'tran':[]}
THAO=dict(nap_sau=(-.7,0,0),cum_co=(0,0,-1.0),co=(0,0,-1.6),khoa_nong=(-.4,0,.9),tay_lay_dan=(0,0,.8),nong=(1.6,0,0),
          bang=(-1.2,0,0),op=(0,0,-1.4),dan=(.0,0,-2.1),dau=(1.5,0,0),kinh=(0,0,1.1))
MO=dict(khoa_nong=(-.42,0,0),tay_lay_dan=(-.62,0,0),dan=(0,0,-1.1))   # kéo tay lên đạn về sau kéo khóa nòng mở cửa thoát vỏ; băng rút thẳng xuống
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song; góc xoay thừa -0,18 độ.
# Mốc a: tâm miệng nòng; b: điểm trên trục nòng ở mặt sau nắp đuôi (cạnh sau gần ở điểm ảnh 472, cộng nửa dày thân).
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(2.45,0,0),a=(4.9,0,0),b=(0,0,0),pa=(900,434),pb=(489,341.5),luoi=(-.2,5,-1.6,.9),
             den=((2.45,0,0),7.0),vung_than=(455,285,905,500))
# Chỗ của từng phụ kiện trong ảnh mẫu (kiểu "so"): điểm neo trên súng và điểm ảnh tương ứng. Phụ kiện đã chỉnh cỡ nên chỉ khớp chỗ, không khớp cỡ.
BAY={'bang_rut':((.38,0,.37),(345,152)),'bang_co_dinh':((.38,0,.37),(285,255)),'bang_gap':((.38,0,.33),(250,378)),
     'op_rong':((X2,0,0),(1075,205)),'op_gan':((X2,0,0),(1035,270)),'op_ray':((X2,0,0),(1020,345)),
     'dan_cong':((1.845,0,-.02),(218,488)),'dan_thang':((1.845,0,-.02),(316,513)),'dan_doi':((1.845,0,-.02),(388,543)),'dan_trong':((1.845,0,-.02),(555,573)),
     'dau_ba_chau':((5.37,0,0),(1168,420)),'dau_giam_thanh':((6.85,0,0),(1290,385)),'dau_ham_giat':((5.7,0,0),(1125,483)),
     'kinh_cham_do_ong':((1.34,0,.375),(475,178)),'kinh_holo':((1.34,0,.375),(590,200)),'kinh_ong_ngan':((1.34,0,.375),(740,228))}

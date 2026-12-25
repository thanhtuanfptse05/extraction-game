"""MP5 (tên làm việc; trong game khẩu có tên riêng): tiểu liên thân thép dập, cụm cò nhựa, ống lên đạn trên nòng.
Ảnh mẫu: /mnt/project-files/thiet-ke-2/sung/20-khau/anh-mau/05-mp5.png (chủ dự án đưa ngày 25/12/2026, không nằm trong repo).
Dáng và số đo thân đọc từ ảnh mẫu bằng máy ảnh ANH_MAU (do/luoi.py, do/may_anh.py): cạnh trái và cạnh dưới đọc ở mặt hông gần (y = -nửa dày),
cạnh phải và cạnh trên ở mặt xa (y = +nửa dày), vì máy ảnh nhìn từ trước bên phải và chúc xuống.
Cỡ: x = 0 ở mặt sau nắp đuôi, tâm miệng nòng x = 4,9 (đuôi tới miệng nòng 490 mm, theo súng thật cùng loại; nòng 225 mm).
Bộ phận gốc: than_tren (thân thép, giếng đạn, ống lên đạn, đầu ruồi, thước ngắm), nap_sau (nắp đuôi, bỏ khi lắp báng), cum_co (cụm cò nhựa
có tay cầm và vòng cò), co, khoa_nong, tay_lay_dan, nong. Phụ kiện pk_<chỗ gắn>_<loại>, dựng sẵn ở vị trí lắp.
Chất: S thép (cả băng đạn thép đen như ảnh mẫu), P thép sáng, N nhựa, C đồng, D đen.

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
def doc_truc(ds,goc,truc,phap):
    """Đặt khối dựng dọc X sang trục nghiêng trong mặt phẳng XZ: x cục bộ theo truc, z cục bộ theo phap (cả hai là (x, z))."""
    M=Matrix(((truc[0],0,phap[0],goc[0]),(0,1,0,0),(truc[1],0,phap[1],goc[1]),(0,0,0,1)))
    for o in ds: o.data.transform(M)
def cat_c(zt,zb,w,wl,wi,zi,k=0.,tron=.0):
    """Mặt cắt chữ C (ốp trước): lưng hở một khe hẹp trên đỉnh cho ống lên đạn; mép trên gập vào (nửa khe wl), lòng nửa dày wi, đáy lòng zi."""
    w+=k;zb-=k;h=zt-zb;t=.62-tron
    ng=[(-wl,zt),(-w*.9,zt),(-w,zt-.05),(-w,zb+h*(.35+tron*.3)),(-w*t,zb),(w*t,zb),(w,zb+h*(.35+tron*.3)),(w,zt-.05),(w*.9,zt),(wl,zt)]
    tr=[(wl,zt-.03),(wi,zt-.08),(wi,zi+.08),(wi*.65,zi),(-wi*.65,zi),(-wi,zi+.08),(-wi,zt-.08),(-wl,zt-.03)]
    return ng+tr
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
    return [(-.15,TOP),(.15,TOP),(w,.24),(w,.11),(w-.035,.085),(w-.035,-.035),(w,-.06),(w,day+.03),(w-.03,day),(-w+.03,day),(-w,day+.03),(-w,-.06),(-w+.035,-.035),(-w+.035,.085),(-w,.11),(-w,.24)]
def than_sung():
    bo('than_tren')
    o=moi(than,[(.38,cat_than()),(2.2,cat_than()),(2.4,cat_than(day=-.075)),(2.64,cat_than(day=-.075))],'S')
    khoet(o,moi(hop,1.865,.215,.45,.19,.16,'S',-.25,0))                                                   # cửa thoát vỏ khoét thật ở hông phải
    for x1,x2 in((1.18,1.25),(1.44,1.5)): tam([(x1,TOP-.01),(x1+.02,TOP+.045),(x2,TOP+.045),(x2,TOP-.01)],.24,'S',0,.01)   # hai vấu kẹp chân kính
    o=moi(tam,[(1.78,DAY+.02),(2.13,DAY+.02),(2.14,-.46),(2.09,-.49),(1.85,-.51),(1.79,-.48)],.42,'S',0,.02)  # giếng đạn
    khoet(o,moi(tam,[(1.81,DAY+.08),(2.11,DAY+.08),(2.11,-.6),(1.81,-.6)],.26,'S',0,0),moi(tam,[(1.87,-.19),(2.07,-.18),(2.08,-.36),(1.88,-.4)],.06,'S',-.21,0))   # lòng giếng, ô lõm hông giếng
    tien([(2.62,.13),(2.64,.135),(2.95,.135),(2.97,.12)],'S',8,z=.255)                                       # mũi thân ôm ống lên đạn
    tam([(2.62,-.06),(2.62,.25),(2.7,.25),(2.7,.0)],.3,'S',0,.015)                         # tấm trước thân
    tien([(2.62,.15),(2.64,.165),(2.77,.165),(2.79,.15)],'S',10)                                             # vòng giữ ốp trước
    for x in(2.72,2.86): tru((x,-.1,.255),(x,-.14,.255),.025,'D',6)
    tien([(2.95,.105),(3.86,.1),(3.87,.088),(4.3,.085)],'S',8,z=.255)                                        # ống lên đạn hai bậc
    # thước ngắm sau: đế trên thân, trống xoay có lỗ ngắm
    tam([(.3,TOP-.01),(.34,.4),(.42,.4),(.44,.47),(.7,.47),(.72,.4),(.76,TOP-.01)],.36,'S',0,.02)
    o=moi(tru,(.57,0,.46),(.57,0,.62),.11,'S',8);khoet(o,moi(tru,(.57,0,.52),(.57,0,.7),.07,'S',8))       # trống ngắm đứng, miệng lõm
    tru((.57,0,.52),(.57,0,.53),.07,'D',8);tru((.68,-.0,.57),(.7,0,.57),.025,'D',6)
    # đầu ruồi: vòng kẹp nòng, khối ôm đầu ống lên đạn, vòng che đầu ruồi
    tien([(4.29,.12),(4.31,.135),(4.46,.135),(4.47,.12),(4.48,.1)],'S',10,z=.255);tien([(4.48,.1),(4.49,.08)],'S',10,z=.255)   # khối ôm đầu ống, nắp kín
    for a,b in((4.11,4.26),(4.28,4.43)): tien([(a,.13),(a+.01,.145),(b-.01,.145),(b,.13)],'S',10)                      # hai vòng kẹp nòng
    for x in(4.185,4.355): oc(x,.0,.145,.025)
    tam([(4.15,.1),(4.15,.2),(4.24,.2),(4.24,.1)],.1,'S',0,.01);tam([(4.31,.1),(4.31,.2),(4.42,.2),(4.42,.1)],.1,'S',0,.01)
    ong(4.37,4.47,.125,.075,'S',10,z=.47);tam([(4.35,.36),(4.37,.4),(4.47,.4),(4.49,.36)],.2,'S',0,.01)        # vòng che đầu ruồi ngồi liền trên khối, thấp
    tru((4.42,0,.395),(4.42,0,.45),.018,'S',6)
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
    a=(-.5208,-.8537);ph=(.8537,-.5208);n0=len(bo_nay())                                                 # tay cầm: mặt cắt tám cạnh dọc trục nghiêng, phình ở dưới
    than([(t,mc(f_,b_,w,.5,.5,.25,.25)) for t,f_,b_,w in((-.12,.16,-.15,.15),(.3,.2,-.19,.16),(.5,.205,-.21,.165),(.75,.235,-.235,.17),(.88,.22,-.24,.17),(.94,.17,-.2,.15))],'N')
    doc_truc(bo_nay()[n0:],(.715,-.515),a,ph)
    dai([(.86,-.55),(.88,-.83),(.99,-.93),(1.26,-.94),(1.36,-.82),(1.41,-.65),(1.47,-.52)],.055,.12,'N')        # vòng cò
    tam([(.7,-.15),(.76,-.13),(.98,-.25),(1.06,-.27),(1.07,-.34),(1.0,-.36),(.94,-.31),(.72,-.21)],.03,'S',-.215,.008);tru((.73,-.2,-.17),(.73,-.235,-.17),.045,'S',8)   # cần chọn chế độ
    dai([(1.62,-.5),(1.66,-.58),(1.72,-.67)],.035,.12,'S')                                                    # lẫy nhả băng sau giếng
    for x,z,r in((.1,-.2,.045),(1.6,-.3,.028),(1.6,-.44,.028)): oc(x,z,.2,r)
    bo('co')
    dai([(1.02,-.5),(.99,-.6),(.97,-.7),(1.04,-.8)],.045,.07,'S')

# ---------------- báng (thay nắp đuôi) ----------------
def bang_rut():
    """Báng rút hai thanh: khối ôm đuôi thân, hai thanh thép, đế báng có gân."""
    bo('pk_bang_rut')
    s=lambda w,zt,zb:[(-w*.6,zt),(w*.6,zt),(w,zt-.07),(w,zb+.05),(w*.8,zb),(-w*.8,zb),(-w,zb+.05),(-w,zt-.07)]
    o=moi(than,[(-.16,s(.2,.3,.02)),(-.1,s(.22,.32,.0)),(-.02,s(.27,.37,DAY)),(.38,s(.27,.37,DAY))],'N')
    khoet(o,moi(tam,[(.06,.3),(.18,.3),(.2,.0),(.08,-.05)],.6,'N',0,0),moi(hop,.38,.1,.06,.2,.46,'N',0,0))        # khoang đứng hai bên, bậc trước
    tam([(-.12,DAY+.005),(-.12,-.3),(-.06,-.34),(0,-.3),(0,DAY+.005)],.36,'N',0,.02);oc(-.06,-.24,.18,.03)   # vấu dưới ôm sau cụm cò
    for y in(-.15,.15): tien([(-1.76,.045),(-.1,.045)],'S',6,z=.16,y=y)
    tien([(-.3,.065),(-.1,.065)],'N',8,z=.16,y=-.15);tien([(-.3,.065),(-.1,.065)],'N',8,z=.16,y=.15)
    tam([(-2.08,.36),(-2.0,.4),(-1.74,.34),(-1.7,.22),(-1.78,.05),(-1.9,-.6),(-1.96,-.7),(-2.04,-.72),(-2.1,-.62),(-2.11,.25)],.36,'N',0,.06)   # đế báng
    for i in range(9): hop(-2.112,.2-i*.095,.012,.035,.3,'N',0,0)                                            # gân nhám đế báng
def bang_co_dinh():
    """Báng cố định nhựa: khối ôm đuôi, cổ thắt, thân báng sâu."""
    bo('pk_bang_co_dinh')
    s=lambda w,zt,zb,k=.55:[(-w*k,zt),(w*k,zt),(w,zt-.1),(w,zb+.1),(w*k,zb),(-w*k,zb),(-w,zb+.1),(-w,zt-.1)]
    o=moi(than,[(-2.06,s(.17,.03,-.86)),(-2.0,s(.19,.06,-.9)),(-1.6,s(.19,.06,-.84)),(-1.0,s(.17,.06,-.5)),(-.6,s(.15,.06,-.42)),
                (-.35,s(.2,.24,-.38)),(-.1,s(.27,.37,-.36)),(.38,s(.27,.37,-.36))],'N')
    khoet(o,moi(tam,[(-.02,DAY+.005),(-.02,-.31),(.04,-.35),(.5,-.53),(.5,DAY+.005)],.41,'N',0,0))   # lòng ôm đuôi thân và cụm cò
    for x,z in((-1.62,-.32),(-1.15,-.28)): tru((x,-.15,z),(x,-.2,z),.035,'D',8)
    oc(.2,-.22,.27,.03)
def bang_gap():
    """Báng khung gập sang hông: bản lề, khung hai cửa sổ, đế sau."""
    bo('pk_bang_gap')
    o=moi(tam,[(.02,.3),(-.4,.04),(-1.92,.04),(-2.0,-.02),(-2.0,-.86),(-1.92,-.94),(-1.75,-.94),(0,-.29),(0,DAY)],.22,'N',0,.025)
    khoet(o,moi(tam,[(-1.9,-.05),(-1.42,-.05),(-1.38,-.1),(-1.38,-.62),(-1.44,-.69),(-1.9,-.84)],.4,'N',0,0),moi(tam,[(-1.27,-.06),(-.78,-.06),(-.74,-.1),(-.74,-.3),(-.8,-.38),(-1.22,-.53),(-1.27,-.5)],.4,'N',0,0))
    for x,z in((-.55,-.14),(-.55,-.3)): tru((x,-.15,z),(x,.15,z),.022,'D',6)
    tam([(-1.97,.06),(-2.07,.02),(-2.07,-.9),(-1.97,-.95)],.3,'N',0,.02)                                   # đế báng
    tam([(.12,.33),(.38,.33),(.38,DAY),(.12,DAY)],.5,'S',0,.02)                                          # khối bản lề
    tru((.08,-.21,DAY+.01),(.08,-.21,.33),.06,'S',8);tam([(.0,.3),(.12,.3),(.12,DAY+.01),(.0,DAY+.01)],.3,'N',0,.015)   # trục bản lề đứng ở hông phải
    tru((.25,-.25,.22),(.25,-.29,.22),.035,'S',8)
    hop(.28,.1,.1,.14,.04,'D',-.25,0)

# ---------------- ốp trước (vừa chỗ trống từ vòng giữ ốp tới đầu ruồi) ----------------
X1,X2=2.79,4.07
def op_rong():
    """Ốp chữ U to bản, đầu trước loe có gờ."""
    bo('pk_op_rong')
    c=lambda zb,k=0:cat_c(.15,zb,.22,.07,.13,-.12,k)
    than([(X1,c(-.15,-.02)),(X1+.05,c(-.16)),(X1+.5,c(-.19)),(X2-.22,c(-.22)),(X2-.14,c(-.22,.025)),(X2-.02,c(-.22,.025)),(X2,c(-.2,.01))],'N')
    oc(X2-.08,.03,.245,.03)
def op_gan():
    """Ốp tròn có gân vòng."""
    bo('pk_op_gan')
    c=lambda k=0:cat_c(.15,-.2,.2,.07,.13,-.12,k,.2);n=10;b=(X2-X1-.1)/n;tr=[(X1,c(-.02)),(X1+.05,c())]
    for i in range(n): x=X1+.05+i*b;tr+=[(x+.015,c(.02)),(x+b-.035,c(.02)),(x+b-.015,c())]
    tr+=[(X2,c())];than(tr,'N')
def op_ray():
    """Ốp ray: ray hai hông và dưới, khe thoát nhiệt hình bầu dục ở hông trên."""
    bo('pk_op_ray')
    c=[(-.2,.42),(.2,.42),(.23,.39),(.23,-.21),(.2,-.24),(-.2,-.24),(-.23,-.21),(-.23,.39)]
    o=moi(than,[(X1,c),(X2,c)],'S')
    lo=[(-.13,.38),(.13,.38),(.15,.33),(.15,-.13),(.1,-.16),(-.1,-.16),(-.15,-.13),(-.15,.33)]               # lòng ôm cả nòng và ống lên đạn
    khoet(o,moi(than,[(X1-.05,lo),(X2+.05,lo)],'S'),moi(hop,3.4,.42,.98,.12,.1,'S',-.085,0),*[moi(tam,[(X1+.12+i*.215+u*.065,.03+v*.035) for u,v in((-1,0),(-.6,-1),(.6,-1),(1,0),(.6,1),(-.6,1))],.6,'S',0,0) for i in range(5)])   # khe bầu dục hai hông
    for i in range(9):
        x=X1+.08+i*.139
        hop(x,-.27,.06,.03,.2,'S',0,0)
        for q in(-1,1): hop(x,-.12,.06,.13,.035,'S',q*.25,0)                                             # răng ray dưới và hai hông
        if not 2.85<x<3.95: hop(x,.44,.06,.03,.2,'S',0,0)                                                  # răng ray trên, chừa khe tay lên đạn

# ---------------- băng đạn ----------------
def _cong(x0,uon,dai_,sau=.29):
    """Đường bao băng đạn cong (nhìn ngang): miệng ở trên giếng, cong về trước."""
    tr,ph=[],[];n=6
    for i in range(n+1):
        t=i/n;z=-.02-dai_*t;x=x0+uon*t*t;tr.append((x,z));ph.append((x+sau,z))
    return tr,ph
def bang_dan(bo_ten,uon,dai_,y=0,dz=0):
    bo(bo_ten) if bo_ten else None
    tr,ph=_cong(1.815,uon,dai_);P=[(x,z+dz) for x,z in ph]+[(x,z+dz) for x,z in tr[::-1]]
    tam(P,.22,'S',y,.02)
    tam([(x-.1,z+dz) for x,z in ph[1:-1]]+[(x-.19,z+dz) for x,z in ph[-2:0:-1]],.24,'S',y,.008)          # gân dọc giữa hai bên
    bx,bz=tr[-1];tam([(bx-.015,bz+dz+.04),(bx-.015,bz+dz-.035),(bx+.305,bz+dz-.035),(bx+.305,bz+dz+.04)],.24,'S',y,.012)   # đế băng
    tam([(1.84,-.02+dz),(1.85,.035+dz),(2.06,.035+dz),(2.07,-.02+dz)],.14,'S',y,.008)                       # môi tiếp đạn
    tam([(1.87,.035+dz),(1.88,.06+dz),(2.04,.06+dz),(2.05,.035+dz)],.1,'C',y,.008)                           # viên đạn trên miệng
def dan_cong(): bang_dan('pk_dan_cong',.4,2.1)
def dan_thang(): bang_dan('pk_dan_thang',.0,1.95)
def dan_doi():
    bang_dan('pk_dan_doi',.4,2.1);bang_dan(None,.4,2.1,.225,-.1)
    for z in(-.75,-1.15): u=.4*((z+.02)/-2.1)**2;tam([(1.815+u-.025,z+.05),(2.105+u+.025,z+.05),(2.105+u+.025,z-.07),(1.815+u-.025,z-.07)],.5,'N',.1125,.012)
def dan_trong():
    """Băng trống đôi: tháp tiếp đạn ngắn giữa, hai trống hai bên."""
    bo('pk_dan_trong')
    tam([(1.815,-.02),(2.105,-.02),(2.105,-.56),(1.815,-.56)],.22,'S',0,.02);tam([(1.87,-.02),(1.88,.04),(2.04,.04),(2.05,-.02)],.1,'C',0,.008)
    for y in(-.24,.24):                                                                                    # hai trống 66 mm, dày 24 mm, sát dưới giếng
        tien([(-.12,.29),(-.1,.33),(.1,.33),(.12,.29)],'S',12)
        PARTS['pk_dan_trong'][-1].data.transform(Matrix.Translation((1.96,y,-.85))@Matrix.Rotation(math.radians(90),4,'Z'))
        tru((1.96,y*1.45,-.85),(1.96,y*1.55,-.85),.06,'S',8)
    tam([(1.8,-.52),(2.12,-.52),(2.12,-1.12),(1.8,-1.12)],.24,'N',0,.02)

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
    if l in CHUNG.get(n,()): bo('pk_'+p);C.lap(l,GAN[n],**({'co':'lien'} if l=='giam_thanh' else {}))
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
     'dan_cong':((1.815,0,-.02),(218,488)),'dan_thang':((1.815,0,-.02),(316,513)),'dan_doi':((1.815,0,-.02),(388,543)),'dan_trong':((1.815,0,-.02),(555,573)),
     'dau_ba_chau':((5.37,0,0),(1168,420)),'dau_giam_thanh':((6.85,0,0),(1290,385)),'dau_ham_giat':((5.7,0,0),(1125,483)),
     'kinh_cham_do_ong':((1.34,0,.375),(475,178)),'kinh_holo':((1.34,0,.375),(590,200)),'kinh_ong_ngan':((1.34,0,.375),(740,228))}

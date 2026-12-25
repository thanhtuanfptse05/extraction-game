"""MP5 (tên làm việc), khẩu số 5 trong danh sách 20 khẩu. Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/05-mp5.png. Dựng lại lượt 2 theo chuẩn khớp (khop.py).
Góc máy ảnh: trục nòng dốc 12,7 độ, miệng nòng elip 0,56, nắp ống lên đạn elip 0,61 -> do/goc_may.py giải 36,1/18,0 và 39,4/15,9, trung bình 37,7/17,0;
khai 38/17 (ANH_MAU), kiểm bằng sáu mốc MOC (goc_may.py kiem mp5).
Dáng và số đo thân đọc từ ảnh mẫu qua ANH_MAU: cạnh trái và cạnh dưới đọc ở mặt hông gần (y = -nửa dày), cạnh phải và cạnh trên ở mặt xa.
Cỡ: x = 0 ở mặt sau nắp đuôi, tâm miệng nòng x = 4,9 (đuôi tới miệng nòng 490 mm, theo súng thật cùng loại). Bề dày ngang (Y) là số ước theo súng thật.
Bộ phận thân: than_tren (thân thép, giếng đạn, ống lên đạn, thước ngắm, đầu ruồi), de_ray (đế kẹp vấu mang ray chuẩn), nong, khoa_nong, tay_lay_dan,
cum_co (cụm cò nhựa có tay cầm, vòng cò), co. Thân dừng ở mặt sau x = 0,38: nắp đuôi là một món ở chỗ gắn báng (bang_nap), như súng thật thay nắp bằng báng.
Phụ kiện dựng quanh gốc = điểm gắn: 3 báng + nắp đuôi (một mặt nối chung KHOP['bang']), 3 ốp trước (chỗ gắn riêng Mount_Handguard),
4 băng đạn (một ổ chung KHOP['dan']), vòng che ren và chụp lửa ba chấu (trùm cổ nòng chuẩn lớp tiểu liên). Kính, giảm thanh, hãm giật: bộ dùng chung.
Chất: S thép, P thép sáng, N nhựa, C đồng, D đen.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu vẽ phụ kiện không cùng tỉ lệ với thân (ốp trước dài gần 1,7 lần chỗ trống, băng đạn nhỏ hơn giếng). Ở đây cỡ theo súng thật và chỗ trống
  trên thân, dáng theo ảnh, thu phóng đều cả món; ảnh chồng của phụ kiện rời lệch cỡ.
- Đế ray không có trong ảnh mẫu (ảnh chỉ có hai vấu trên lưng thân); thêm theo giao việc để kính dùng chung lắp được. Luôn có trên thân.
- Thước ngắm sau là trống xoay liền đế, súng thật không gập: có kính vẫn giữ (luật lắp 3, ngoại lệ thước liền thân).
- Ảnh mẫu tự mâu thuẫn ở vài chỗ (mặt trên thân hơi dốc về sau, ống lên đạn nhỏ dần về trước): thân giữ mặt trên phẳng, ống hai bậc.
- Ốp ray bỏ hàng răng trên ở khe tay lên đạn (ảnh mẫu vẽ ray trên ở chỗ ống lên đạn nằm).
- Dấu đỏ và chữ trên cụm cò không dựng (giao việc). Tay lên đạn chếch lên như ảnh, không gập ở hông trái như súng thật.
- Đơn giản hơn ảnh mẫu: đế báng rút là tấm vát, rãnh dọc ống lên đạn, mặt đẽo trên tay cầm."""
from kit import *
import math
import khop
from mathutils import Matrix

TEN_KHAU='MP5 (tên làm việc)'
DAI=7.0
LOP='lien'
# ---- số khớp, khai một lần ----
TOP=.322         # mặt trên thân thép
DAY=-.12         # đáy thân thép, cũng là mặt trên cụm cò
XS=.38           # mặt sau thân (chỗ nối báng)
X1,X2=2.79,4.07  # chỗ trống cho ốp trước: từ vòng giữ ốp tới vòng kẹp đầu ruồi
ZW=-.49          # miệng dưới giếng đạn (giữa đáy dốc)
XW=1.96          # tâm giếng đạn
ZR=.475          # mặt trên ray của đế kẹp
KHOP=dict(dan=dict(sau=.44,rong=(.15,.13)),       # ổ băng đạn: lòng giếng sâu 44 mm, dài 30, rộng 26
          bang=dict(sau=.06,rong=(.12,.1)))        # mặt nối báng: chốt cắm 24 x 20 mm, sâu 6 mm vào mặt sau thân (ẩn trong thân)
DIEM={'Mount_Optic':(1.36,0,ZR),'Mount_Muzzle':(4.9,0,0),'Mount_Mag':(XW,0,ZW),'Mount_Stock':(XS,0,.105),
      'Mount_Handguard':((X1,0,0),(1,0,0),(0,0,1)),
      'Grip':(.5,0,-.86),'SupportHand':(3.45,0,-.2),'MuzzlePoint':(4.9,0,0),'EjectPoint':(1.87,-.26,.215),'AimPoint':(.45,0,.56)}
CHO_THEM={'op':'Mount_Handguard'}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan'],dau=['che_ren','ba_chau','giam_thanh','ham_giat'],
              dan=['cong','thang','doi','trong'],bang=['rut','co_dinh','gap','nap'],op=['rong','gan','ray'])
MAC_DINH=dict(dau='che_ren',dan='cong',bang='rut',op='rong')
# Mốc kiểm góc máy (goc_may.py kiem): số đo ước theo súng thật, điểm ảnh đọc trên ảnh mẫu
MOC=[((4.9,0,0),(900,434),'tâm miệng nòng'),((4.37,0,.62),(858,359),'đỉnh vòng che đầu ruồi'),((.57,0,.59),(535,292),'đỉnh trống thước ngắm'),
     ((.14,-.27,-.18),(482.9,369),'chốt sau, mặt phải'),((1.72,-.21,-.46),(616.9,425.6),'chốt dưới trước cụm cò, mặt phải'),
     ((1.73,-.21,-.31),(617.9,410.6),'chốt trên trước cụm cò, mặt phải')]

def ve_goc(P):
    """Đưa mọi khối của món đang dựng (kể cả dao khoét) về quanh gốc = điểm gắn P. Số trong hàm món viết theo tọa độ súng để đối chiếu ảnh mẫu."""
    T=Matrix.Translation((-P[0],-P[1],-P[2]))
    for o in bo_nay():
        o.data.transform(T)
        for m in o.modifiers:
            if m.type=='BOOLEAN' and m.object: m.object.data.transform(T)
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

# ---------------- thân ----------------
def cat_than(w=.25,day=DAY):
    """Thân thép dập: mặt trên hẹp, vai vát rộng, hông có rãnh dọc, đáy vát nhẹ."""
    return [(-.15,TOP),(.15,TOP),(w,.24),(w,.11),(w-.035,.085),(w-.035,-.035),(w,-.06),(w,day+.03),(w-.03,day),(-w+.03,day),(-w,day+.03),(-w,-.06),(-w+.035,-.035),(-w+.035,.085),(-w,.11),(-w,.24)]
def than_sung(co):
    """co: chỗ gắn nào đang có món. Thân MP5 không đổi theo món: thước ngắm trống liền đế, không gập."""
    bo('than_tren')
    d,(rx,ry)=KHOP['dan']['sau'],KHOP['dan']['rong']
    o=moi(than,[(XS,cat_than()),(2.38,cat_than()),(2.46,cat_than(day=-.07)),(2.64,cat_than(day=-.07))],'S')
    khoet(o,moi(hop,1.865,.215,.45,.19,.16,'S',-.25,0),                                                     # cửa thoát vỏ khoét thật ở hông phải
          moi(hop,XW,ZW+d/2-.05,2*rx,d+.1,2*ry,'S',0,0))                                                  # đỉnh lòng giếng ăn lên đáy thân, đúng KHOP
    for x1,x2 in((1.18,1.25),(1.44,1.5)): tam([(x1,TOP-.01),(x1+.02,TOP+.045),(x2,TOP+.045),(x2,TOP-.01)],.24,'S',0,.01)   # hai vấu kẹp đế
    o=moi(tam,[(1.78,DAY+.02),(2.14,DAY+.02),(2.145,-.42),(2.12,-.44),(1.86,-.528),(1.8,-.52),(1.78,-.5)],.42,'S',0,.02)   # giếng đạn, đáy dốc lên về trước
    khoet(o,moi(hop,XW,ZW+d/2-.05,2*rx,d+.1,2*ry,'S',0,0),moi(tam,[(1.87,-.2),(2.08,-.19),(2.09,-.38),(1.89,-.42)],.06,'S',-.21,0))   # lòng giếng đúng KHOP, ô lõm hông
    tien([(2.62,.12),(2.64,.125),(2.95,.125),(2.97,.11)],'S',8,z=.255)                                       # mũi thân ôm ống lên đạn
    tam([(2.62,-.06),(2.62,.25),(2.7,.25),(2.7,.0)],.3,'S',0,.015)                                          # tấm trước thân
    tien([(2.62,.14),(2.64,.152),(2.77,.152),(2.79,.14)],'S',10)                                             # vòng giữ ốp trước
    for x in(2.72,2.86): tru((x,-.1,.255),(x,-.14,.255),.025,'D',6)
    tien([(2.95,.095),(3.86,.09),(3.87,.082),(4.3,.08)],'S',8,z=.25)                                        # ống lên đạn hai bậc
    tam([(.36,TOP-.01),(.36,.5),(.38,.525),(.5,.5),(.61,.44),(.64,.4),(.65,TOP-.01)],.3,'S',0,.02)                     # đế thước ngắm sau, cao ở sau
    o=moi(tru,(.57,0,.44),(.57,0,.59),.088,'S',8);khoet(o,moi(tru,(.57,0,.5),(.57,0,.7),.058,'S',8))         # trống ngắm đứng, miệng lõm
    tru((.57,0,.5),(.57,0,.51),.058,'D',8);tru((.67,0,.545),(.69,0,.545),.022,'D',6)
    tien([(4.29,.12),(4.31,.135),(4.46,.135),(4.47,.12),(4.48,.1)],'S',10,z=.255);tien([(4.48,.1),(4.49,.08)],'S',10,z=.255)   # khối ôm đầu ống, nắp kín
    for a,b in((4.11,4.26),(4.28,4.43)): tien([(a,.11),(a+.01,.12),(b-.01,.12),(b,.11)],'S',10)                      # hai vòng kẹp nòng
    for x in(4.185,4.355): oc(x,.0,.12,.025)
    tam([(4.15,.1),(4.15,.2),(4.24,.2),(4.24,.1)],.1,'S',0,.01);tam([(4.31,.1),(4.31,.2),(4.42,.2),(4.42,.1)],.1,'S',0,.01)
    ong(4.325,4.425,.13,.08,'S',10,z=.48);tam([(4.3,.36),(4.32,.4),(4.42,.4),(4.44,.36)],.2,'S',0,.01)        # vòng che đầu ruồi ngồi liền trên khối
    tru((4.37,0,.395),(4.37,0,.45),.018,'S',6)
    bo('de_ray')                                                                                             # đế kẹp hai vấu, mang ray chuẩn
    zb=ZR-khop.RAY_CAO
    tam([(1.0,zb-.035),(1.02,zb+.005),(1.7,zb+.005),(1.72,zb-.035)],.26,'S',0,.01)
    for x1,x2 in((1.14,1.29),(1.4,1.54)):
        for q in(-1,1): tam([(x1,zb-.03),(x2,zb-.03),(x2,TOP-.04),(x1,TOP-.04)],.035,'S',q*.135,.008)       # chân kẹp ôm hai bên vấu
    khop.ray(1.03,1.69,ZR,'S')
    bo('nong')
    tien([(2.6,.095),(3.8,.095),(3.81,.1),(4.1,.1),(4.11,.105),(4.42,.105),(4.43,.08),(4.6,.078),(4.78,.078)],'S',8)
    khop.co_nong(4.9,LOP)
    for i in range(3):
        a=math.radians(90+i*120);tru((4.7,.07*math.sin(a),.07*math.cos(a)),(4.7,.1*math.sin(a),.1*math.cos(a)),.028,'S',6)   # ba vấu khóa đầu nòng
    bo('khoa_nong')
    hop(1.865,.215,.5,.17,.36,'P',0,.01);tru((1.66,-.17,.215),(1.66,-.19,.215),.03,'D',6)
    bo('tay_lay_dan')
    tru((3.64,-.06,.3),(3.64,-.11,.43),.025,'S',6);hop(3.65,.47,.2,.09,.1,'N',-.11,.02,-4)
    bo('cum_co')
    tam([(XS,DAY),(1.785,DAY),(1.785,-.48),(1.7,-.53),(.98,-.53),(.9,-.58),(.6,-.52),(.5,-.45),(XS,-.4)],.4,'N',0,.025)
    a=(-.485,-.8745);ph=(.8745,-.485);n0=len(bo_nay())                                                 # tay cầm: mặt cắt tám cạnh dọc trục nghiêng
    than([(t,mc(f_,b_,w,.5,.5,.25,.25)) for t,f_,b_,w in((-.12,.16,-.15,.15),(.3,.19,-.19,.16),(.5,.19,-.21,.165),(.75,.215,-.235,.17),(.88,.2,-.24,.17),(.94,.15,-.2,.15))],'N')
    doc_truc(bo_nay()[n0:],(.675,-.515),a,ph)
    dai([(.775,-.55),(.795,-.79),(.93,-.885),(1.26,-.895),(1.36,-.79),(1.41,-.65),(1.47,-.52)],.055,.12,'N')        # vòng cò
    tam([(.7,-.15),(.76,-.13),(.98,-.25),(1.06,-.27),(1.07,-.34),(1.0,-.36),(.94,-.31),(.72,-.21)],.03,'S',-.215,.008);tru((.73,-.2,-.17),(.73,-.235,-.17),.045,'S',8)   # cần chọn chế độ
    dai([(1.58,-.48),(1.6,-.6),(1.64,-.7)],.035,.12,'S')                                                     # lẫy nhả băng sau giếng
    for x,z,r in((1.72,-.31,.028),(1.72,-.46,.028)): oc(x,z,.2,r)
    bo('co')
    dai([(1.03,-.5),(1.0,-.6),(.99,-.7),(1.06,-.82)],.045,.07,'S')

# ---------------- chỗ gắn báng: một mặt nối chung ----------------
def dau_bang(m,dai_tren=XS,cao=.4,rong=.26):
    """Đầu báng chung của ba báng và nắp đuôi: ôm đuôi thân thép (mép trên, mép dưới gặp đúng đuôi thân), khối dưới ôm sau cụm cò, chốt cắm vào mặt sau thân."""
    s=lambda w,zt,zb:[(-w*.6,zt),(w*.6,zt),(w,zt-.07),(w,zb+.04),(w*.85,zb),(-w*.85,zb),(-w,zb+.04),(-w,zt-.07)]
    than([(0.,s(rong,cao,DAY)),(XS+.0015,s(rong,cao,DAY))],m)        # mặt trước lấn 0,15 mm vào thân (dưới ngưỡng phần cắm)
    tam([(-.09,DAY+.005),(XS+.0015,DAY+.005),(XS+.0015,-.4),(.15,-.335),(-.04,-.32),(-.09,-.2)],.36,m,0,.02)                    # khối dưới ôm sau cụm cò, mặt trước gặp mặt sau cụm cò
    oc(.14,-.18,.18,.03)                                                                                    # chốt sau (mốc của ảnh mẫu)
    (ks,kr),kz=(KHOP['bang']['sau'],KHOP['bang']['rong']),DIEM['Mount_Stock'][2]
    hop(XS+(ks-.01)/2,kz,ks+.01-khop.LAN,2*kr[0],2*kr[1],m,0,.005)                                     # chốt cắm vào thân, đúng cỡ KHOP, không ăn quá sâu
def bang_nap():
    """Nắp đuôi (không báng), như ảnh mẫu: đầu báng chung, mặt sau vát, khoen dây đeo."""
    s=lambda w,zt,zb:[(-w*.6,zt),(w*.6,zt),(w,zt-.08),(w,zb+.04),(w*.85,zb),(-w*.85,zb),(-w,zb+.04),(-w,zt-.08)]
    dau_bang('S',cao=.39);than([(-.09,s(.21,.3,-.11)),(.004,s(.25,.38,DAY+.01))],'S');tru((-.08,0,.03),(-.15,0,.03),.035,'S',8)   # mặt sau, chốt khóa báng
    dai([(-.08,.17),(-.15,.14),(-.16,-.08),(-.08,-.11)],.03,.03,'S',-.2)
    ve_goc(DIEM['Mount_Stock'])
def bang_rut():
    """Báng rút hai thanh: đầu báng nhựa, hai thanh thép, đế báng có gân."""
    dau_bang('N',cao=.37,rong=.27)
    s=lambda w,zt,zb:[(-w*.6,zt),(w*.6,zt),(w,zt-.07),(w,zb+.05),(w*.8,zb),(-w*.8,zb),(-w,zb+.05),(-w,zt-.07)]
    than([(-.16,s(.2,.3,.02)),(-.1,s(.22,.32,.0)),(.004,s(.27,.37,DAY))],'N')
    for y in(-.15,.15): tien([(-1.76,.045),(-.1,.045)],'S',6,z=.16,y=y);tien([(-.3,.065),(-.1,.065)],'N',8,z=.16,y=y)
    tam([(-2.08,.36),(-2.0,.4),(-1.74,.34),(-1.7,.22),(-1.78,.05),(-1.9,-.6),(-1.96,-.7),(-2.04,-.72),(-2.1,-.62),(-2.11,.25)],.36,'N',0,.06)   # đế báng
    for i in range(9): hop(-2.112,.2-i*.095,.012,.035,.3,'N',0,0)                                            # gân nhám đế báng
    ve_goc(DIEM['Mount_Stock'])
def bang_co_dinh():
    """Báng cố định nhựa: cổ thắt, thân báng sâu, mép trên và dưới gặp đầu báng."""
    dau_bang('N',cao=.37,rong=.27)
    s=lambda w,zt,zb,k=.55:[(-w*k,zt),(w*k,zt),(w,zt-.1),(w,zb+.1),(w*k,zb),(-w*k,zb),(-w,zb+.1),(-w,zt-.1)]
    than([(-2.06,s(.17,.03,-.86)),(-2.0,s(.19,.06,-.9)),(-1.6,s(.19,.06,-.84)),(-1.0,s(.17,.06,-.5)),(-.6,s(.15,.06,-.42)),
          (-.3,s(.21,.26,-.36)),(.004,s(.27,.37,-.3))],'N')
    for x,z in((-1.62,-.32),(-1.15,-.28)): tru((x,-.15,z),(x,-.2,z),.035,'D',8)
    ve_goc(DIEM['Mount_Stock'])
def bang_gap():
    """Báng khung gập sang hông: khối bản lề trên đầu báng, khung hai cửa sổ, đế sau."""
    dau_bang('S')
    o=moi(tam,[(.02,.3),(-.4,.04),(-1.92,.04),(-2.0,-.02),(-2.0,-.86),(-1.92,-.94),(-1.75,-.94),(.004,-.27),(.004,DAY)],.22,'N',0,.025)
    khoet(o,moi(tam,[(-1.9,-.05),(-1.42,-.05),(-1.38,-.1),(-1.38,-.62),(-1.44,-.69),(-1.9,-.84)],.4,'N',0,0),moi(tam,[(-1.27,-.06),(-.78,-.06),(-.74,-.1),(-.74,-.3),(-.8,-.38),(-1.22,-.53),(-1.27,-.5)],.4,'N',0,0))
    for x,z in((-.55,-.14),(-.55,-.3)): tru((x,-.15,z),(x,.15,z),.022,'D',6)
    tam([(-1.97,.06),(-2.07,.02),(-2.07,-.9),(-1.97,-.95)],.3,'N',0,.02)                                   # đế báng
    tru((.0,-.21,DAY+.01),(.0,-.21,.36),.06,'S',8)                                                         # trục bản lề đứng ở hông phải
    tru((.25,-.27,.22),(.25,-.3,.22),.035,'S',8)
    ve_goc(DIEM['Mount_Stock'])

# ---------------- ốp trước: chỗ gắn riêng Mount_Handguard, mặt sau áp vòng giữ ốp ----------------
def op_rong():
    """Ốp chữ C to bản, đầu trước loe có gờ."""
    c=lambda zb,k=0:cat_c(.15,zb,.22,.07,.13,-.12,k)
    x0=X1-khop.LAN
    than([(x0,c(-.15,-.02)),(X1+.05,c(-.16)),(X1+.5,c(-.19)),(X2-.22,c(-.22)),(X2-.14,c(-.22,.025)),(X2-.02,c(-.22,.025)),(X2,c(-.2,.01))],'N')
    oc(X2-.08,.03,.245,.03)
    ve_goc(DIEM['Mount_Handguard'][0])
def op_gan():
    """Ốp tròn có gân vòng."""
    c=lambda k=0:cat_c(.15,-.2,.2,.07,.13,-.12,k,.2);n=6;b=(X2-X1-.1)/n;tr=[(X1-khop.LAN,c(-.02)),(X1+.05,c())]
    for i in range(n): x=X1+.05+i*b;tr+=[(x+.015,c(.02)),(x+b-.035,c(.02)),(x+b-.015,c())]
    tr+=[(X2,c())];than(tr,'N')
    ve_goc(DIEM['Mount_Handguard'][0])
def op_ray():
    """Ốp ray: hộp kín ôm cả nòng và ống lên đạn, răng ray hai hông và dưới, khe bầu dục ở hông."""
    c=[(-.2,.42),(.2,.42),(.23,.39),(.23,-.21),(.2,-.24),(-.2,-.24),(-.23,-.21),(-.23,.39)]
    o=moi(than,[(X1-khop.LAN,c),(X2,c)],'S')
    lo=[(-.13,.38),(.13,.38),(.15,.33),(.15,-.13),(.1,-.16),(-.1,-.16),(-.15,-.13),(-.15,.33)]
    khoet(o,moi(than,[(X1-.05,lo),(X2+.05,lo)],'S'),moi(hop,3.4,.42,.98,.12,.1,'S',-.085,0),*[moi(tam,[(X1+.12+i*.215+u*.065,.03+v*.035) for u,v in((-1,0),(-.6,-1),(.6,-1),(1,0),(.6,1),(-.6,1))],.6,'S',0,0) for i in range(5)])
    for i in range(9):
        x=X1+.08+i*.139
        hop(x,-.27,.06,.03,.2,'S',0,0)
        for q in(-1,1): hop(x,-.12,.06,.13,.035,'S',q*.25,0)
        if not 2.85<x<3.95: hop(x,.44,.06,.03,.2,'S',0,0)
    ve_goc(DIEM['Mount_Handguard'][0])

# ---------------- băng đạn: một ổ chung, gốc ở tâm miệng giếng, băng mọc xuống ----------------
BD_TREN=.40      # đỉnh thân băng cao hơn miệng giếng bấy nhiêu; môi tiếp đạn và viên đạn tới .435, dưới đáy lòng giếng (.44)
BD_DAI=KHOP['dan']['rong'][0]+.002   # nửa chiều dài thân băng (dọc nòng): ép vào hai vách trước sau của giếng 0,2 mm
BD_DAY=.22       # dày băng
def bang_dan(uon,dai_,y=0.,dz=0.):
    """Thân băng cong (nhìn ngang), dựng quanh gốc: phần trong giếng thẳng, chỉ cong từ miệng giếng trở xuống."""
    n=5;tr,ph=[],[]
    for i in range(n+1):
        z=BD_TREN-dai_*i/n;t=max(0.,-z)/(dai_-BD_TREN);x=uon*t*t;tr.append((x-BD_DAI,z+dz));ph.append((x+BD_DAI,z+dz))
    tam(ph+tr[::-1],BD_DAY,'S',y,.02)
    tam([(x-.1,z) for x,z in ph[2:-1]]+[(x-.19,z) for x,z in ph[-2:1:-1]],BD_DAY+.02,'S',y,.008)        # gân dọc hai bên
    bx,bz=tr[-1];tam([(bx-.015,bz+.04),(bx-.015,bz-.035),(bx+2*BD_DAI+.015,bz-.035),(bx+2*BD_DAI+.015,bz+.04)],BD_DAY+.02,'S',y,.012)   # đế băng
    tam([(-.12,BD_TREN+dz),(-.11,BD_TREN+.025+dz),(.1,BD_TREN+.025+dz),(.11,BD_TREN+dz)],.14,'S',y,.006)         # môi tiếp đạn
    tam([(-.08,BD_TREN+.025+dz),(-.075,BD_TREN+.035+dz),(.08,BD_TREN+.035+dz),(.085,BD_TREN+.025+dz)],.1,'C',y,.004)   # viên đạn trên miệng
def dan_cong(): bang_dan(.4,2.04)
def dan_thang(): bang_dan(.0,1.9)
def dan_doi():
    """Hai băng cong kẹp sát nhau; băng thứ hai lệch hông trái, đỉnh dưới miệng giếng."""
    dz=-(BD_TREN+.06);y2=BD_DAY-.006
    bang_dan(.4,2.04);bang_dan(.4,2.04,y2,dz)
    for z in(-.8,-1.25):
        u=.4*((-z)/(2.04-BD_TREN))**2;tam([(u-BD_DAI-.025,z+.05),(u+BD_DAI+.025,z+.05),(u+BD_DAI+.025,z-.07),(u-BD_DAI-.025,z-.07)],2*BD_DAY+.03,'N',y2/2,.012)
def dan_trong():
    """Băng trống đôi: tháp tiếp đạn cắm vào giếng, cổ ngắn, hai trống 56 mm áp sát dưới giếng."""
    tam([(-BD_DAI,BD_TREN),(BD_DAI,BD_TREN),(BD_DAI,-.1),(-BD_DAI,-.1)],BD_DAY,'S',0,.02)
    tam([(-.08,BD_TREN),(-.075,BD_TREN+.035),(.08,BD_TREN+.035),(.085,BD_TREN)],.1,'C',0,.004)
    r=.28;zc=-.08-r
    for y in(-.235,.235):
        tien([(-.115,r-.04),(-.095,r),(.095,r),(.115,r-.04)],'S',12)
        bo_nay()[-1].data.transform(Matrix.Translation((0,y,zc))@Matrix.Rotation(math.radians(90),4,'Z'))
        tru((0,y*1.47,zc),(0,y*1.55,zc),.055,'S',8)
    tam([(-.17,-.06),(.17,-.06),(.17,zc-r+.06),(-.17,zc-r+.06)],.24,'N',0,.02)                         # lõi nối hai trống
# ---------------- đầu nòng riêng: trùm cổ nòng chuẩn ----------------
def dau_che_ren():
    """Vòng che ren: trùm hết cổ nòng, mặt trước có miệng."""
    r=khop.CO_NONG[LOP][0];ong(-.11,.025,r+.022,r-khop.LAN,'S',10);ong(.024,.03,r+.012,r*.55,'D',10)
def dau_ba_chau():
    """Chụp lửa ba chấu: ống trùm cổ nòng, thân có ba khe xẻ dọc mở ra trước."""
    r,L=khop.CO_NONG[LOP]
    o=moi(tien,[(-L+.005,r+.03),(-L+.025,r+.045),(.1,r+.045),(.12,r+.03),(.15,r+.03),(.17,r+.04),(.42,r+.04),(.44,r+.025)],'S',9)
    khoet(o,moi(tien,[(-L,r-khop.LAN),(.003,r-khop.LAN),(.003,r*.6),(.6,r*.6+.005)],'D',9),*[moi(hop,.33,r+.02,.26,.1,.055,'D',0,0) for _ in range(3)])
    for i,d in enumerate(o.modifiers[1:]): xoay_x([d.object],i*120)
    tien([(.15,r*.6),(.16,r*.6)],'D',9)

PK=dict(bang=dict(nap=bang_nap,rut=bang_rut,co_dinh=bang_co_dinh,gap=bang_gap),op=dict(rong=op_rong,gan=op_gan,ray=op_ray),
        dan=dict(cong=dan_cong,thang=dan_thang,doi=dan_doi,trong=dan_trong),dau=dict(che_ren=dau_che_ren,ba_chau=dau_ba_chau))
CAU_HINH={'mac_dinh':[],
          'goc':['bang_nap','kinh_ong_ngan'],
          'gon':['bang_gap','op_gan','dan_thang','dau_ba_chau'],
          'dac_nhiem':['bang_co_dinh','op_ray','dan_doi','dau_giam_thanh','kinh_holo'],
          'ho_tro':['op_ray','dan_trong','dau_ham_giat','kinh_cham_do_ong']}
THAO=dict(cum_co=(0,0,-1.0),co=(0,0,-1.6),khoa_nong=(-.4,0,.9),tay_lay_dan=(0,0,.8),nong=(1.6,0,0),de_ray=(0,0,.75),
          bang=(-1.2,0,0),op=(0,0,-1.4),dan=(.0,0,-2.1),dau=(1.5,0,0),kinh=(0,0,1.5))
MO=dict(khoa_nong=(-.42,0,0),tay_lay_dan=(-.62,0,0),dan=(0,0,-1.1))   # kéo tay lên đạn về sau kéo khóa nòng mở cửa thoát vỏ; băng rút thẳng xuống
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song; góc xoay thừa -0,18 độ.
# Mốc a: tâm miệng nòng; b: điểm trên trục nòng ở mặt sau nắp đuôi.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(2.45,0,0),a=(4.9,0,0),b=(0,0,0),pa=(900,434),pb=(489,341.5),luoi=(-.2,5,-1.6,.9),
             den=((2.45,0,0),7.0),vung_than=(455,285,905,500))
# Chỗ của từng món trong ảnh mẫu (kiểu "so"): điểm neo trên món đã lắp và điểm ảnh tương ứng. Món đã chỉnh cỡ nên chỉ khớp chỗ, không khớp cỡ.
# Nắp đuôi nằm đúng chỗ trên thân như ảnh mẫu: neo là điểm trên tia nhìn qua điểm gắn báng, cách máy ảnh đúng xa, nên món không bị dời.
BAY={'bang_nap':((1.0952,-.8850,.4472),(519.9,337.9)),
     'bang_rut':((.38,0,.37),(345,152)),'bang_co_dinh':((.38,0,.37),(285,255)),'bang_gap':((.38,0,.33),(250,378)),
     'op_rong':((X2,0,0),(1075,205)),'op_gan':((X2,0,0),(1035,270)),'op_ray':((X2,0,0),(1020,345)),
     'dan_cong':((1.815,0,-.08),(218,488)),'dan_thang':((1.815,0,-.08),(316,513)),'dan_doi':((1.815,0,-.08),(388,543)),'dan_trong':((1.815,0,-.08),(555,573)),
     'dau_ba_chau':((5.3,0,0),(1168,420)),'dau_giam_thanh':((6.85,0,0),(1290,385)),'dau_ham_giat':((5.7,0,0),(1125,483)),
     'kinh_cham_do_ong':((1.36,0,ZR),(475,178)),'kinh_holo':((1.36,0,ZR),(590,200)),'kinh_ong_ngan':((1.36,0,ZR),(740,228))}

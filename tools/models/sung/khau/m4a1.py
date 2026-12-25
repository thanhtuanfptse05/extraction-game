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
- Ốp bốn ray 1.296 tam giác, báng ngắn 980: quá trần TẠM 800 một phụ kiện (răng ray bốn mặt, 18 lỗ tản nhiệt, hộp đệm có gân).
  Thân trần 3.892; cấu hình "chien_thuat" 6.754 và "trong" 7.810 (kính, đầu nòng dùng chung chiếm 1.200 đến 1.230): quá trần TẠM 6.000.
- Khối trích khí cao hơn lòng ốp khe và ốp bốn ray một chút: phần trên khuất trong đế ray, chân dưới lộ khoảng 3 mm.
- Băng trống dựng là trụ 12 cạnh nằm dọc nòng như ảnh mẫu, mặt cắt chưa có các gân nhỏ của ảnh.
- Luật lắp phụ kiện: ảnh vẽ trống đạn to và báng ngắn nhỏ so với thân. Trống thu đều còn 0,83 (đường kính 96 mm, trống 50 viên),
  báng ngắn phóng đều 1,2 và ống của nó ôm trục ống đệm. Bóng dáng hai món này so ở cỡ ảnh, trước khi thu phóng.
- Cấu hình "trong" dùng hãm giật thay giảm thanh: ốp bốn ray dài như ảnh (khoảng 18 cm) để lộ 13 cm nòng, lắp giảm thanh vào thì
  thành một khúc nòng trơ giữa ốp và ống giảm thanh. Giảm thanh vẫn lắp được (GAN['dau']).
- Phần lưới dưới báng hộp và khung báng khung phẳng hơn ảnh (ảnh có hốc lõm, gờ viền).
- Lược bỏ: chữ khắc trên khóa nòng, vân nhám chi tiết trên tay cầm và băng nhựa, ốc nhỏ trên ốp khe, nút chỉnh đèn bên trong kính.

ĐÃ SỬA SAU LẦN SOÁT THỨ HAI (soi từng bộ phận cạnh ảnh mẫu ở cỡ lớn):
- Báng hộp và báng khung thiếu cổ tròn phía trước (ảnh có cổ tròn ôm ống đệm, lỗ tối): lần đo trước trừ vùng đó ra nên không thấy.
- Ba ốp dài và mảnh hơn ảnh khoảng 0,1 đến 0,15; ốp gân đổi từ đoạn tám cạnh xếp chồng sang thân tròn có gân nổi hẹp; miệng ốp hở.
- Lỗ tản nhiệt của ốp bốn ray bị ray che: dời lên hai mặt vát trên như ảnh.
- Băng đạn: viên đạn nằm nổi trên miệng băng; nay nằm giữa hai môi kẹp. Gân băng nhôm rộng, chạy hết chiều dài.
- Thân: cửa thoát vỏ, nắp bụi, nút trợ đẩy, tay kéo, răng ray, khối trích khí, gờ giếng đạn, vòng cò, tay cầm dựng lại cho giống ảnh."""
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
    khoet(o,moi(tam,[(2.56,.01),(3.33,.01),(3.33,.16),(2.56,.16)],.17,'H',-.115,0))     # cửa thoát vỏ khoét thật
    tam([(2.57,.015),(3.32,.015),(3.32,.155),(2.57,.155)],.01,'D',-.025,0)                # lòng tối sau cửa
    hop(2.69,.25,1.62,.05,.21,'H',0,.01)                                                # đế ray
    for i in range(15): hop(2.105+i*.1,.30,.068,.05,.21,'H',0,.006)                        # răng ray
    hop(1.79,.27,.12,.12,.21,'H',0,.012)                                                # tai sau che tay kéo
    tien([(1.55,.05),(1.58,.065),(2.0,.1),(2.3,.12),(2.36,.11)],'H',8,z=.03,y=-.06)        # ống trợ đẩy, thuôn về sau
    tien([(1.5,.035),(1.555,.045)],'H',8,z=.03,y=-.06)                                     # nút trợ đẩy
    tam([(2.31,.03),(2.36,.2),(2.55,.25),(2.6,.2),(2.55,.01)],.08,'H',-.13,.012)        # gờ hất vỏ
    tru((2.5,-.12,.04),(3.45,-.12,.04),.015,'S',6)                                      # chốt nắp che bụi
    nut=[(3.42,.2),(3.43,.255)]
    for i in range(4): x=3.46+i*.055;nut+=[(x,.255),(x+.012,.243),(x+.025,.243),(x+.037,.255)]
    nut+=[(3.68,.255),(3.69,.21),(3.71,.2)];tien(nut,'H',12)                            # đai ốc nòng có gân
    # ---- tay kéo lên đạn ----
    bo('tay_keo')
    hop(1.72,.2,.46,.07,.1,'H',0,.01);hop(1.53,.205,.1,.08,.28,'H',0,.02)
    tam([(1.6,.17),(1.6,.27),(1.7,.31),(1.86,.31),(1.9,.27),(1.9,.17)],.06,'H',-.12,.012)      # chốt tay kéo bên phải
    # ---- khóa nòng (thấy qua cửa thoát vỏ) ----
    bo('khoa_nong')
    tien([(2.5,.07),(2.52,.085),(3.30,.085),(3.32,.07)],'P',10,z=.08)
    # ---- nắp che bụi (đang mở, treo dưới cửa) ----
    bo('nap_bui')
    tam([(2.54,-.05),(3.30,-.05),(3.30,-.235),(2.54,-.235)],.02,'H',-.135,.006)
    dai([(2.55,-.06),(3.29,-.06),(3.29,-.225),(2.55,-.225)],.02,.02,'H',-.15,True)
    hop(2.91,-.14,.035,.17,.03,'H',-.15,.006)
    for x in(2.6,3.0,3.25): tam([(x,.03),(x+.04,.03),(x+.04,-.06),(x,-.06)],.012,'H',-.13,0)   # bản lề
    # ---- nòng, ống trích khí, khối trích khí ----
    bo('nong')
    tien([(x,r*.95) for x,r in((3.68,.133),(3.875,.133),(3.93,.102),(5.917,.102),(5.95,.092),(6.133,.092),(6.15,.103),(6.55,.103),(6.555,.097),(6.57,.097),(6.575,.101),(6.742,.101),(6.77,.09),(6.995,.09),(7.0,.084))],'R_nong',10)
    ong(6.99,7.0,.08,.045,'R_nong',10);tien([(6.99,.045),(6.995,.045)],'D',10)
    for a,b in(((3.65,.253),(4.1,.253)),((4.1,.253),(4.38,.213)),((4.38,.213),(5.1,.213))): tru((a[0],0,a[1]),(b[0],0,b[1]),.018,'P',6)
    than([(5.07,mc(.265,-.11,.11,.45,.45,.32,.32)),(5.18,mc(.265,-.11,.11,.45,.45,.32,.32))],'S');hop(5.085,-.16,.07,.09,.07,'S',0,.008)
    hop(5.29,.205,.26,.1,.11,'S',0,.01)
    than([(5.41,mc(.26,-.11,.11,.45,.45,.32,.32)),(5.54,mc(.26,-.11,.11,.45,.45,.32,.32))],'S')
    o=moi(hop,5.495,-.16,.16,.11,.14,'S',0,.012);khoet(o,moi(tru,(5.51,-.2,-.19),(5.51,.2,-.19),.03,'S',8))
    # ---- thân dưới ----
    bo('than_duoi')
    tam([(1.53,-.10),(3.46,-.10),(3.46,-.22),(3.40,-.22),(3.40,-.56),(2.62,-.56),(2.62,-.49),(1.80,-.475),(1.66,-.40),(1.57,-.30)],.22,'H',0,.014)
    o=moi(tam,[(2.62,-.20),(3.40,-.20),(3.40,-.60),(3.32,-.71),(2.67,-.825),(2.62,-.825)],.28,'H',0,.016)
    khoet(o,moi(tam,[(2.70,-.15),(3.32,-.15),(3.32,-.95),(2.70,-.95)],.22,'H',0,0))       # giếng băng đạn rỗng thật
    dai([(2.63,-.80),(2.67,-.83),(3.32,-.715),(3.41,-.60)],.04,.31,'H',0,False,.012)       # gờ loe miệng giếng
    hop(3.405,-.4,.03,.36,.2,'H',0,.008)                                                    # gờ trước giếng
    dai([(2.10,-.48),(2.12,-.78),(2.22,-.815),(2.64,-.795)],.05,.11,'H',0,False,.01)        # vòng cò
    chot(1.85,-.22,.11,.04,'H',.01,8);chot(2.06,-.31,.11,.035,'H',.01,8);chot(2.32,-.36,.11,.022,'H',.01,6)
    tru((2.62,-.14,-.33),(2.62,-.17,-.33),.035,'H',8)                                    # nút nhả băng
    bo('co')
    tam([(2.25,-.49),(2.28,-.56),(2.30,-.64),(2.35,-.72),(2.33,-.62),(2.32,-.55),(2.31,-.49)],.05,'S',0,.008)
    bo('tay_cam')
    G=[(1.72,-.45),(2.08,-.48),(2.09,-.77),(2.04,-.84),(2.05,-.92),(1.95,-1.03),(1.86,-1.15),(1.81,-1.30),(1.81,-1.36),(1.79,-1.45),(1.55,-1.41),(1.36,-1.35),(1.35,-1.31),(1.50,-1.03),(1.64,-.78),(1.72,-.62)]
    tam(G,.26,'N',0,.075)                                                                  # vát rộng cho thân tay cầm tròn
    tam([(1.66,-.47),(1.80,-.47),(1.80,-.56),(1.72,-.6),(1.66,-.55)],.22,'N',0,.03)       # đuôi chặn tay
    for q in(-1,1): tam([(1.74,-.66),(1.95,-.66),(1.82,-1.22),(1.54,-1.24),(1.62,-.9)],.012,'N',q*.13,.004)   # mảng nhám hai bên

# ---------------- báng (trượt trên ống đệm; mép trước ống báng ở x = 1,03) ----------------
def _ong_bang(x1,x2,zt,zb,w,m='N',c=.33,r=.155):
    """Ống báng ôm ống đệm: thân tám điểm tới x2, mặt trên vát rộng; trước đó là cổ tròn dài c, bán kính r, lỗ ống đệm tối."""
    s=mc2(zt,zb,w*.55,(w,zt-.07),(w,zb+.05),w*.8)
    than([(x1,no(s,-.03)),(x1+.04,s),(x2-.04,s),(x2,no(s,-.02))],m)
    tien([(x2-.05,r),(x2+c-.02,r),(x2+c,r-.02)],m,12);tien([(x2+c-.002,.11),(x2+c+.003,.11)],'D',12)
def _thu_phong(k,P,tu=0,dz=0):
    """Thu phóng đều ba chiều các khối của bộ phận đang dựng (từ khối thứ tu) quanh điểm P, rồi dời dz; dao khoét và độ vát theo cùng."""
    M=Matrix.Translation(Vector(P)+Vector((0,0,dz)))@Matrix.Scale(k,4)@Matrix.Translation(-Vector(P))
    for o in bo_nay()[tu:]:
        o.data.transform(M);o['vat']*=k
        for md in o.modifiers:
            if md.type=='BOOLEAN' and md.object: md.object.data.transform(M)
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
    bo('pk_bang_ngan');k0=len(bo_nay());D=lambda P:[(.04+(x-.04)*.9-.41,-.23+(z+.23)*.9-.10) for x,z in P];X=lambda x:x-.41
    o=moi(tam,D([(-.24,.05),(-.17,.22),(-.05,.235),(.05,.2),(.317,.0),(.27,-.1),(.07,-.6),(.03,-.67),(-.2,-.68),(-.24,-.62)]),.22,'R_nhua',0,.03)
    for q in(-1,1): khoet(o,moi(tam,D([(-.05,.17),(.11,.16),(.17,.05),(.11,-.06),(-.05,-.04)]),.08,'R_nhua',q*.11,0),moi(tam,D([(-.15,-.2),(-.03,-.2),(-.03,-.5),(-.11,-.6),(-.15,-.5)]),.08,'R_nhua',q*.11,0))
    bd=[(X(.33),.13),(X(.35),.15)]
    for i in range(3): x=.44+i*.14;bd+=[(X(x),.15),(X(x+.01),.138),(X(x+.04),.138),(X(x+.05),.15)]
    bd+=[(X(.9),.15),(X(.91),.17),(X(1.42),.17),(X(1.44),.15)];tien([(x,r*.87) for x,r in bd],'R_nhua',10,z=-.05)                   # hộp đệm
    ong(X(1.43),X(1.47),.135,.1,'R_nhua',10,z=-.05);tien([(X(1.445),.1),(X(1.45),.1)],'D',10,z=-.05)
    hop(X(1.13),-.23,.56,.16,.18,'R_nhua',0,.02);hop(X(.9),-.34,.15,.08,.12,'R_nhua',0,.012)
    tru((X(.06),0,-.28),(X(1.25),0,-.28),.033,'S',8);tru((X(.2),0,-.1),(X(.4),0,-.1),.04,'S',8)
    tru((X(1.40),-.04,-.15),(X(1.50),-.04,-.15),.03,'S',6)
    _thu_phong(1.2,(X(1.47),0,-.05),k0,.05)                                                         # ảnh vẽ nhỏ: về cỡ báng ngắn thật, ống ôm trục ống đệm
# ---------------- ốp lót tay (từ đai ốc nòng tới trước khối trích khí) ----------------
def op_gan():
    bo('pk_op_gan')
    bd=[(3.71,.225),(3.75,.265)];n=8;b=(5.33-3.77)/n
    for i in range(n): x=3.77+(i+.5)*b;bd+=[(x-.016,.265),(x,.284),(x+.016,.265)]       # gân nổi hẹp
    bd+=[(5.36,.265)];tien(bd,'R_op',10)
    for i in range(6): tru((4.03+i*.23,0,.25),(4.03+i*.23,0,.272),.05,'D',6)                       # lỗ tản nhiệt
    ong(5.36,5.395,.255,.19,'R_op',10);tien([(5.365,.19),(5.37,.19)],'D',10)                      # miệng ốp hở
def _rang(x1,x2,z,rong,n,xoay=0):
    """Một thanh ray: đế và n răng, quay quanh trục nòng một góc xoay (độ)."""
    k=len(bo_nay());hop((x1+x2)/2,z-.03,x2-x1,.06,rong,'R_ray',0,.006);b=(x2-x1)/n
    for i in range(n): hop(x1+(i+.5)*b,z+.022,b*.55,.044,rong,'R_ray',0,0)
    R=Matrix.Rotation(math.radians(xoay),4,'X')
    for o in bo_nay()[k:]: o.data.transform(R)
def op_ray():
    bo('pk_op_ray');M=lambda k:mc(k,-k,.175,.5,.5,.25,.25)
    than([(3.79,M(.145)),(3.83,M(.175)),(5.66,M(.175))],'R_ray')
    for i in range(9):                                                                                       # lỗ tản nhiệt trên hai mặt vát trên
        x=3.97+i*.18
        for q in(-1,1): tru((x,q*.124,.124),(x,q*.133,.133),.048,'D',6)
    for a in(0,90,180,270): _rang(3.85,5.62,.237,.145,12,a)
    ong(5.62,5.67,.175,.125,'R_ray',12);tien([(5.665,.125),(5.67,.125)],'D',12)
def op_khe():
    bo('pk_op_khe')
    s=lambda k:mc2(.27*k,-.17*k,.12*k,(.19*k,.18*k),(.19*k,-.1*k),.12*k)
    o=moi(than,[(3.79,s(.97)),(5.67,s(.97)),(5.75,s(.83))],'S')
    khoet(o,*[moi(hop,4.36+i*.35,z,.3,h,.6,'S',0,.012) for i in range(4) for z,h in((.13,.05),(-.03,.05))])   # khe gắn
    _rang(3.81,5.67,.30,.165,19)
    for x in(3.88,4.04): oc(x,-.145,.2,.03)
    tien([(5.751,.1),(5.755,.1)],'D',8,z=.04)                                                       # miệng ốp hở
# ---------------- băng đạn (đặt sẵn trong giếng đạn) ----------------
def _bang_cong(sau,truoc,y=0,m='R_nhom'):
    tam(sau+truoc[::-1],.22,m,y,.012)
def _mieng(r,f,m):
    """Miệng băng: hai môi kẹp đạn dọc mép trên (r sau, f trước) và viên đạn trên cùng nằm giữa hai môi."""
    (xr,zr),(xf,zf)=r,f;Z=lambda x:zr+(zf-zr)*(x-xr)/(xf-xr)
    for q in(-1,1): tam([(xr+.02,Z(xr+.02)),(xf-.07,Z(xf-.07)),(xf-.09,Z(xf-.09)+.03),(xr+.02,Z(xr+.02)+.03)],.028,m,q*.094,.006)
    tru((xr+.04,0,Z(xr+.04)-.018),(xf-.12,0,Z(xf-.12)-.018),.05,'C',8)
def dan_nhom():
    bo('pk_dan_nhom');T=lambda P:[(2.70+(x-2.84)*.86,z-.05-max(0,x-3.3)*.15*max(0,-z-1)) for x,z in P]
    sau=T([(2.84,-.1),(2.80,-.5),(2.76,-.9),(2.79,-1.35),(2.86,-1.76)]);tr=T([(3.5,-.14),(3.47,-.5),(3.46,-.82),(3.48,-1.2),(3.52,-1.54)])
    _bang_cong(sau,tr)
    for t in(.17,.46,.75):                                                                                     # gân dọc rộng theo dáng cong
        P=[(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for a,b in zip(sau,tr)];P[0]=(P[0][0],P[0][1]-.06);P[-1]=(P[-1][0],P[-1][1]+.03)
        dai(P,.1,.236,'R_nhom')
    tam([sau[-1],tr[-1],(tr[-1][0]+.02,tr[-1][1]-.07),(sau[-1][0]+.02,sau[-1][1]-.08)],.25,'N',0,.015)             # đế băng
    _mieng(sau[0],tr[0],'R_nhom')
def dan_nhua():
    bo('pk_dan_nhua');T=lambda P:[(2.73+(x-2.82)*.88,z-.05) for x,z in P]
    sau=T([(2.82,-.1),(2.77,-.45),(2.73,-.75),(2.76,-1.3),(2.80,-1.75)]);tr=T([(3.45,-.14),(3.43,-.45),(3.42,-.75),(3.47,-1.2),(3.55,-1.5)])
    _bang_cong(sau,tr,m='R_nhua')
    tam(sau[2:]+tr[2:][::-1],.236,'R_nhua',0,.012)                                                           # nửa dưới dày hơn, chỗ bóp
    for k in(2,):dai([sau[k],tr[k]],.05,.25,'R_nhua')                                                        # gờ ngang
    m=[((a[0]+b[0])/2,(a[1]+b[1])/2) for a,b in((sau[3],sau[4]),(tr[3],tr[4]))];dai(m,.04,.246,'R_nhua')
    tam([sau[-1],tr[-1],(tr[-1][0]+.03,tr[-1][1]-.08),(sau[-1][0]-.02,sau[-1][1]-.08)],.27,'R_nhua',0,.02)    # đế băng
    tam(T([(2.9,-.8),(2.96,-.8),(2.98,-1.32),(2.92,-1.32)]),.244,'C',0,0)                                   # cửa sổ thấy đạn
    _mieng(sau[0],tr[0],'R_nhua')
def dan_trong():
    bo('pk_dan_trong');X=lambda x:x-.38;Z=lambda z:z-.2
    k=.83;xc=X(3.31);S=lambda bd:[(xc+(x-xc)*k,r*k) for x,r in bd]                                       # ảnh vẽ to: trống thật 50 viên, đường kính 96 mm
    tam([(X(3.08),Z(.03)),(X(3.6),Z(-.01)),(X(3.58),Z(-.62)),(X(3.06),Z(-.62))],.22,'N',0,.015)            # cổ băng
    tien(S([(X(2.95),.42),(X(3.0),.53),(X(3.18),.55),(X(3.2),.58),(X(3.4),.58),(X(3.42),.55),(X(3.62),.53),(X(3.67),.42)]),'N',12,z=Z(-1.08))
    tien(S([(X(3.66),.25),(X(3.7),.22)]),'N',12,z=Z(-1.08));hop(X(3.3),Z(-.62),.62,.1,.3,'N',0,.015)
    _mieng((X(3.08),Z(.03)),(X(3.6),Z(-.01)),'N')
PK=dict(bang=dict(hop=bang_hop,khung=bang_khung,ngan=bang_ngan),op=dict(gan=op_gan,ray=op_ray,khe=op_khe),dan=dict(nhom=dan_nhom,nhua=dan_nhua,trong=dan_trong))
CAU_HINH={'mac_dinh':['bang_hop','op_gan','dan_nhom'],'chien_thuat':['bang_khung','op_khe','dan_nhua','kinh_holo','dau_chup_lua'],
 'trong':['bang_ngan','op_ray','dan_trong','kinh_lang_kinh','dau_ham_giat'],'tran':[]}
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

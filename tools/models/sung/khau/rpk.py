"""Khẩu số 18, RPK: súng máy hạng nhẹ khung AK (ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/18-rpk.png, Tuán đưa 25/12/2026).
Dáng và số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY: điểm ảnh đổi sang tọa độ súng bằng do/may_anh.py (máy ảnh ở ANH_MAU),
mặt hông thân máy đọc trên mặt phẳng y = -0,13, phụ kiện bày rời đọc trên y = 0 rồi dời về chỗ lắp. Không lấy từ khẩu nào khác.
Cỡ đặt theo thân máy AK thật: đuôi thân máy tới miệng nòng 6,3 đơn vị (súng AK gập báng dài khoảng 640 mm).
x = 0,12 ở đuôi thân máy; miệng nòng ở x = 6,42 (nòng như ảnh) hoặc 8,17 (cấu hình nòng dài).
Chất: R_thep thép dập (màu riêng, sáng hơn S để mặt hông khớp ảnh mẫu, cùng cách làm với khẩu AK-47), P thép sáng, N nhựa, D đen, C đồng;
màu riêng: R_go (gỗ cam nâu của ảnh), R_bakelit (băng đạn nhựa cam). Kính và đầu nòng dùng chung đổi thép sang R_thep.
Bộ phận gốc: than_may, nap, khoa_nong, can_chon, co, lay_bang, tay_cam, nong, dau_nong, ong_hoi, chan_chong, chan_trai, chan_phai.
Chân chống gập LIỀN THÂN (loại thứ nhất trong ảnh), theo giao việc: không phải phụ kiện. Mặc định gập dọc dưới nòng; cấu hình chan_mo dựng chân.
Phụ kiện: pk_bang_* (3 báng), pk_op_* (3 ốp), pk_dan_* (3 băng đạn); kính và đầu nòng lấy ở phu_kien_chung.py.
Kính dùng chung gắn trên một thanh ray đặt lên nắp thân máy (ray đi cùng kính, không có kính thì không có ray).
Kính PSO kẹp vào ray hông bên trái thân máy, hàm kinh_pso của khau/ak_47.py (luồng AK-47): cấu hình pso chỉ có khi tệp đó đã có.

LỖI ĐÃ BIẾT:
- Ảnh mẫu vẽ nòng ngắn như AK (phần nòng trước thân máy dài gấp 1,4 lần thân máy; RPK thật khoảng 1,8). Mặc định theo ảnh;
  cấu hình nong_dai kéo nòng thêm 175 mm như RPK thật (đầu ruồi, chân chống, miệng nòng dời lên trước). Chờ Tuán chọn.
- Kính PSO lấy từ khau/ak_47.py ở nhánh của luồng AK-47, chưa vào main: PR của khẩu này phải vào sau PR AK-47 thì mới có cấu hình pso.
- Lắp đủ phụ kiện vượt trần 6.000 tam giác ở cấu hình hien_dai (khoảng 6.800) vì kính holo dùng chung nặng 1.134 tam giác.
- Ba băng đạn trong ảnh vẽ ở góc nhìn khác thân súng; dáng lấy theo tỉ lệ của ảnh, đặt vào giếng đạn theo thân.
- Băng đạn trong ảnh ngắn hơn băng 40 viên thật; giữ theo ảnh.
- Bề dày ngang (trục Y) là số ước theo súng AK thật.
- Chân chống gập làm bóng dáng dưới nòng dày thêm so với ảnh mẫu (ảnh vẽ thân không có chân chống)."""
from kit import *
import kit,math
from mathutils import Vector,Matrix
import phu_kien_chung as C
try: import ak_47 as AK          # kính PSO kẹp hông dựng ở khẩu AK-47 (luồng AK-47), dùng lại theo giao việc
except ImportError: AK=None
VAT_LIEU_RIENG={'R_thep':dict(ten='Stamped Steel',kieu='thep',mau='676A6F'),'R_go':dict(ten='RPK Orange Walnut',kieu='go',mau='6C3E2C',mau2='7C482F'),
                'R_bakelit':dict(ten='Orange Bakelite',kieu='nhua',mau='925030')}
DN=[0.]                                   # độ kéo dài nòng của cấu hình đang dựng (0 hoặc 1,75)
# ---------------- tiện ích riêng của khẩu ----------------
def ip(L,x):
    """Nội suy thẳng một đường (x, z) đã xếp theo x."""
    if x<=L[0][0]: return L[0][1]
    for (a,b),(c,d) in zip(L,L[1:]):
        if a<=x<=c: return b+(d-b)*(x-a)/(c-a)
    return L[-1][1]
def sec(zt,zb,w,c=.03,y=0): return mc2(zt,zb,w-c,(w,zt-c),(w,zb+c),w-c,y)
def loft(T,B,W,xs,m,c=.035): than([(x,sec(ip(T,x),ip(B,x),W(x),c)) for x in xs],m)
def thanh(a,b,w,h,m):
    """Thanh tiết diện chữ nhật nối hai điểm: rộng w theo hướng ngang, dày h."""
    a,b=Vector(a),Vector(b);d=(b-a).normalized();s=d.cross(Vector((0,0,1)))
    s=Vector((0,1,0)) if s.length<1e-3 else s.normalized();u=s.cross(d);bm=kit.bmesh.new()
    V=[bm.verts.new(p+s*i*w/2+u*j*h/2) for p in(a,b) for i,j in((-1,-1),(1,-1),(1,1),(-1,1))]
    bm.faces.new(V[0:4][::-1]);bm.faces.new(V[4:8])
    for i in range(4): k=(i+1)%4;bm.faces.new((V[i],V[k],V[4+k],V[4+i]))
    return kit._xong(bm,m)
def quay(ds,M):
    for o in ds: o.data.transform(M)
# ---------------- thân súng ----------------
def than_may():
    bo('than_may')
    o=moi(tam,[(.12,.12),(.12,-.28),(.3,-.285),(1.57,-.285),(2.22,-.27),(2.4,-.28),(2.64,-.21),(2.68,-.15),(2.68,.12)],.26,'R_thep',0,.016)
    khoet(o,moi(hop,1.9,-.3,.6,.3,.2,'R_thep',0,0),                                                      # giếng đạn rỗng thật
            moi(hop,1.92,.075,.64,.09,.06,'R_thep',-.14,0))                                               # cửa thoát vỏ, lộ khóa nòng
    tam([(.12,.105),(.12,-.28),(.16,-.28),(.16,.105)],.28,'R_thep',0,.012)                                 # đế đuôi thân máy
    tam([(.55,-.06),(.55,.06),(1.45,.06),(1.45,-.06)],.025,'R_thep',.1425,.006)                            # ray hông bên trái (gắn kính PSO)
    hop(2.55,-.12,.26,.28,.28,'R_thep',0,.016)                                                             # bệ khóa nòng trước
    tam([(2.12,-.1),(2.13,-.14),(2.36,-.15),(2.37,-.11)],.012,'R_thep',-.136,.003)                         # gờ dập dẫn băng đạn
    for x,z in((.22,.02),(.42,-.18),(1.22,-.17),(1.45,-.2),(1.98,-.22),(2.47,-.06),(2.58,-.2)): oc(x,z,.13,.024,'R_thep')
    dai([(.8,-.28),(.81,-.6),(.89,-.67),(1.25,-.635),(1.41,-.55),(1.45,-.28)],.05,.11,'R_thep',0,False,.008)   # vòng cò
def nap():
    bo('nap')
    def s(zt,w=.145,zc=.13,zb=.09):           # mặt cắt vòm: nửa elip trên hai vách thẳng
        h=zt-zc;return [(w*math.cos(math.radians(a)),zc+h*math.sin(math.radians(a))) for a in(155,115,65,25)]+[(w,zc),(w,zb),(-w,zb),(-w,zc)]
    than([(.17,s(.3,.13)),(.3,s(.38)),(.45,s(.425)),(.6,s(.44)),(.92,s(.44)),(.95,s(.452)),(.98,s(.44)),(1.82,s(.43)),(1.85,s(.442)),(1.88,s(.43)),(2.31,s(.42))],'R_thep')
    tru((.11,0,.2),(.19,0,.2),.04,'R_thep',8)                                                              # nút giữ nắp ở đuôi
def khoa_nong():
    bo('khoa_nong')
    hop(1.75,.075,1.3,.1,.08,'R_thep',-.085,.01)                                                          # bệ khóa nòng lộ qua cửa thoát vỏ
    thanh((2.06,-.12,.13),(2.06,-.2,.14),.07,.05,'R_thep')                                                # tay kéo: chân ra ngoài rồi bẻ ngược lên
    thanh((2.08,-.2,.13),(1.96,-.225,.22),.05,.055,'R_thep');cau((1.95,-.226,.225),.038,'R_thep',6,4)
def can_chon():
    bo('can_chon')
    tam([(.6,.0),(.62,-.12),(.72,-.16),(1.0,-.12),(1.45,-.04),(1.64,.02),(1.68,.09),(1.6,.1),(1.42,.07),(1.0,.05),(.72,.07)],.02,'R_thep',-.142,.006)
    tru((.69,-.13,-.05),(.69,-.16,-.05),.065,'R_thep',10);tru((.69,-.16,-.05),(.69,-.168,-.05),.03,'R_thep',8)
    thanh((1.65,-.15,.06),(1.66,-.2,.07),.05,.025,'R_thep')                                               # mấu gạt
def co():
    bo('co');tam([(.95,-.28),(.98,-.44),(1.03,-.53),(1.11,-.585),(1.07,-.5),(1.03,-.4),(1.01,-.28)],.045,'R_thep',0,.006)
def lay_bang():
    bo('lay_bang');tam([(1.32,-.28),(1.3,-.62),(1.38,-.72),(1.5,-.66),(1.52,-.28)],.06,'R_thep',0,.008)
def tay_cam():
    bo('tay_cam')
    tam([(.29,-.28),(.11,-1.03),(.05,-1.21),(.11,-1.335),(.3,-1.34),(.4,-1.3),(.45,-1.2),(.52,-1.04),(.66,-.66),(.72,-.45),(.78,-.28)],.24,'N',0,.04)
    tam([(.28,-.42),(.16,-.98),(.12,-1.15),(.17,-1.25),(.34,-1.25),(.44,-1.05),(.58,-.66),(.64,-.42)],.252,'N',0,.006)   # mảng nhám hai bên
def nong():
    bo('nong');D=DN[0]
    tien([(2.8,.095),(3.2,.09),(4.9,.085),(5.95+D,.075),(6.25+D,.072),(6.26+D,.065),(6.42+D,.065)],'R_thep',8)   # đoạn cuối là ren đầu nòng
    tam([(2.43,.06),(2.43,.4),(2.5,.45),(2.85,.475),(3.0,.46),(3.13,.33),(3.13,.06)],.26,'R_thep',0,.02)     # bệ thước ngắm
    tam([(2.6,.2),(2.6,.34),(2.8,.36),(2.82,.22)],.272,'R_thep',0,.006)                                    # gờ hai bên bệ
    tam([(2.37,.45),(2.37,.525),(2.42,.555),(2.78,.55),(2.8,.45)],.1,'R_thep',0,.01)                        # lá thước ngắm
    hop(2.52,.565,.1,.04,.13,'R_thep',0,.006);oc(2.98,.25,.13,.03,'R_thep')
    tien([(3.11,.125),(3.13,.13),(3.29,.13),(3.31,.12)],'R_thep',10,z=.255)                                 # khâu nối ống hơi
    than([(4.17,mc(.37,-.12,.115,.55,.55,.3,.3)),(4.27,mc(.37,-.12,.115,.55,.55,.3,.3))],'R_thep')                  # vòng giữ ốp
    tam([(4.17,.0),(4.17,.12),(4.28,.12),(4.28,.0)],.02,'R_thep',-.13,.004)
    tien([(4.95,.115),(5.26,.115)],'R_thep',8)                                                             # khối trích khí
    tam([(4.95,.0),(4.95,.35),(5.03,.36),(5.22,.12),(5.26,.0)],.17,'R_thep',0,.02)
    tam([(5.1,-.1),(5.12,-.22),(5.26,-.22),(5.26,-.1)],.06,'R_thep',0,.008)                                 # mấu lưỡi lê
    tien([(6.0+D,.14),(6.25+D,.14)],'R_thep',8)                                                           # bệ đầu ruồi
    tam([(6.0+D,-.1),(6.02+D,-.16),(6.18+D,-.16),(6.2+D,-.1)],.08,'R_thep',0,.008)
    o=moi(tam,[(5.98+D,.1),(6.04+D,.3),(6.1+D,.5),(6.16+D,.545),(6.22+D,.52),(6.24+D,.1)],.1,'R_thep',0,.012)
    khoet(o,moi(hop,6.14+D,.27,.06,.09,.2,'R_thep',0,0))
def dau_nong():
    bo('dau_nong');D=DN[0];tien([(6.25+D,.088),(6.42+D,.088),(6.425+D,.08)],'R_thep',10);tien([(6.42+D,.04),(6.43+D,.04)],'D',10)
def ong_hoi():
    bo('ong_hoi');tien([(3.31,.095),(4.3,.095),(4.32,.105),(4.55,.105),(4.57,.118),(4.95,.118)],'R_thep',10,z=.255)
# ---------------- chân chống liền thân ----------------
def chan_chong(mo_ra=False):
    D=DN[0];X=5.72+D
    bo('chan_chong');tien([(X-.1,.105),(X+.1,.105)],'R_thep',8);tam([(X-.1,-.06),(X-.08,-.17),(X+.08,-.17),(X+.1,-.06)],.18,'R_thep',0,.012)
    chot(X,-.14,.09,.025,'R_thep')
    for t,q in(('chan_trai',1),('chan_phai',-1)):
        bo(t);a=Vector((X,q*.06,-.15))
        if mo_ra: d=Vector((.23,q*.5,-1.8)).normalized();L1,L2=1.05,.82
        else: d=Vector((-1,0,-.02)).normalized();L1,L2=.9,.62
        b=a+d*L1;c=b+d*L2
        thanh(a,b,.08,.06,'R_thep');thanh(b-d*.08,c,.06,.045,'R_thep');hop_chan(b-d*.03,q)
        cuoi=c+d*.02
        if mo_ra: thanh(cuoi+Vector((-.1,0,0)),cuoi+Vector((.1,0,0)),.12,.035,'R_thep')     # đế chân nằm trên sàn
        else: thanh(cuoi+Vector((0,0,.03)),cuoi+Vector((0,0,-.04)),.09,.03,'R_thep')        # đế gập dựng đứng
def hop_chan(p,q): cau(p,.05,'R_thep',6,4)
# ---------------- báng ----------------
def bang_go():
    bo('pk_bang_go')
    T=[(-2.07,-.05),(-2.0,.03),(-1.94,.06),(-.554,.123),(-.42,.05),(-.215,.054),(.12,.12)]
    B=[(-2.07,-.89),(-2.02,-.94),(-1.92,-.965),(-.974,-.828),(-.851,-.767),(-.794,-.635),(-.753,-.492),(-.612,-.415),(-.095,-.334),(.12,-.3)]
    W=lambda x:.19-.045*min(1,max(0,(x+1.9)/1.3))
    loft(T,B,W,[-2.07,-2.0,-1.94,-1.5,-.974,-.851,-.794,-.753,-.612,-.554,-.42,-.215,-.095,.12],'R_go')
    tam([(-2.1,.0),(-2.1,-.87),(-2.06,-.93),(-2.06,.04)],.37,'R_thep',0,.012)                               # đế báng thép
    for x,z,dx,dz in((.24,-.09,.24,.36),(.47,-.08,.22,.27)): hop(x,z,dx,dz,.22 if x<.3 else .16,'R_go',0,.01)   # chuôi bậc, chui vào thân máy
    lo_chuoi()
    vong(-1.62,-.9,.07,.12,.016,'R_thep')
def bang_gap():
    bo('pk_bang_gap')
    o=moi(tam,[(-2.46,.1),(-2.36,.15),(-2.13,.15),(-2.1,.06),(-2.11,-.86),(-2.17,-.94),(-2.4,-.94),(-2.47,-.84)],.24,'R_thep',0,.06)   # đế vai
    khoet(o,moi(tam,[(-2.36,.02),(-2.22,.02),(-2.22,-.8),(-2.36,-.8)],.12,'R_thep',-.12,0))                  # lõm mặt ngoài đế vai
    tien([(-2.14,.07),(-.31,.07)],'R_thep',8,z=.06)
    thanh((-2.15,0,-.72),(-1.24,0,-.3),.11,.11,'R_thep');thanh((-1.27,0,-.3),(-.31,0,-.24),.11,.11,'R_thep')
    hop(-.97,-.1,.16,.26,.1,'R_thep',0,.012)                                                             # thanh giằng
    hop(-.1,-.12,.44,.52,.28,'R_thep',0,.025);hop(.24,-.09,.24,.36,.22,'R_thep',0,.012);hop(.47,-.08,.22,.27,.16,'R_thep',0,.01);lo_chuoi()
    chot(-.2,-.3,.14,.04,'R_thep')
def bang_nhua():
    bo('pk_bang_nhua')
    T=[(-2.12,.01),(-2.03,.056),(-.338,.086),(-.103,.126),(.12,.148)]
    B=[(-2.12,-.99),(-1.945,-1.03),(-1.279,-.99),(-1.182,-.934),(-1.12,-.625),(-.973,-.506),(-.08,-.388),(.12,-.336)]
    W=lambda x:.17 if x<-.2 else .155
    loft(T,B,W,[-2.12,-2.03,-1.945,-1.6,-1.279,-1.182,-1.12,-.973,-.338,-.2,-.103,-.08,.12],'N')
    o=moi(tam,[(-2.23,-.07),(-2.18,.01),(-2.1,.03),(-2.1,-1.0),(-2.18,-1.0),(-2.23,-.97)],.36,'N',0,.03)   # đệm vai có lỗ
    khoet(o,*[moi(hop,-2.165,-.16-i*.15,.03,.07,.5,'N',0,0) for i in range(5)])
    tru((-1.95,-.165,-.22),(-1.95,-.185,-.22),.065,'R_thep',8);tru((-1.95,-.18,-.22),(-1.95,-.19,-.22),.035,'D',6)   # cốc dây đeo
    oc(-.1,-.3,.155,.03,'R_thep');hop(.24,-.09,.24,.36,.22,'N',0,.012);hop(.47,-.08,.22,.27,.16,'N',0,.01);lo_chuoi()
def lo_chuoi(): tien([(.58,.035),(.587,.035)],'D',8,z=-.08)                                          # lỗ chốt ở mặt bậc cuối
# ---------------- ốp lót tay ----------------
def _op_duoi(m,ranh):
    def s(w,zt,zb,wi=.1,zc=0.,c=.05):        # mặt cắt chữ U ôm nòng: hai vách, rãnh giữa, đáy vát
        return [(-w,zt),(-wi,zt),(-wi,zc),(wi,zc),(wi,zt),(w,zt),(w,zb+c),(w-c,zb),(-w+c,zb),(-w,zb+c)]
    than([(2.7,s(.13,.03,-.16,.08,-.04)),(3.12,s(.13,.03,-.16,.08,-.04))],m)                              # chuôi sau, nằm dưới bệ thước ngắm
    than([(3.13,s(.17,.15,-.2)),(3.3,s(.17,.15,-.225)),(3.5,s(.17,.15,-.18)),(3.7,s(.17,.15,-.225)),(4.08,s(.17,.15,-.225))],m)   # rãnh tì ngón
    than([(4.08,s(.175,.155,-.23)),(4.15,s(.175,.155,-.23))],'R_thep')
    if ranh:
            for x1,x2 in((3.25,3.58),(3.68,4.01)): tam([(x1,.05),(x1+.03,.075),(x2-.03,.075),(x2,.05),(x2-.03,.025),(x1+.03,.025)],.346,'D',0,.004)
def _op_tren(m):
    tien([(3.31,.145),(3.36,.145)],'R_thep',10,z=.255);tien([(3.36,.14),(4.1,.14)],m,10,z=.255);tien([(4.1,.145),(4.15,.145)],'R_thep',10,z=.255)
def op_go(): bo('pk_op_go');_op_duoi('R_go',True);_op_tren('R_go')
def op_nhua():
    bo('pk_op_nhua');_op_duoi('N',False);_op_tren('N')
    for i in range(5): hop(3.45,.1-i*.055,.62,.016,.346,'D',0,0)                                        # rãnh dọc nửa sau
    for i in range(4): hop(3.85+i*.055,-.04,.025,.14,.346,'D',0,0)                                      # khe thoát nhiệt nửa trước
def op_ray():
    bo('pk_op_ray');X1,X2=3.13,4.9
    o=moi(than,[(X1,mc(.4,-.16,.17,.75,.75,.12,.12)),(X2,mc(.4,-.16,.17,.75,.75,.12,.12))],'R_thep')
    khoet(o,moi(tien,[(X1-.1,.14),(X2+.1,.14)],'R_thep',8,z=.12))
    for i in range(16): hop(X1+.12+i*.105,.425,.055,.05,.18,'R_thep',0,0)                                   # ray trên
    for i in range(5): tam([(3.3+i*.31,.2),(3.33+i*.31,.25),(3.5+i*.31,.25),(3.53+i*.31,.2),(3.5+i*.31,.15),(3.33+i*.31,.15)],.352,'D',0,.004)   # cửa sổ
    for i in range(10): hop(X1+.18+i*.17,-.04,.05,.14,.365,'R_thep',0,0)                                    # gân dọc nửa dưới
# ---------------- băng đạn ----------------
def _bang(F,R,m,day=.21,gan=True):
    tam(F+R[::-1],day,m,0,.025)
    if not gan: dai([(r[0]+.035,r[1]) for r in R][1:],.07,day+.02,m)              # gờ sống lưng của băng nhựa
    for t in((.25,.5,.75) if gan else ()): dai([(r[0]+(f[0]-r[0])*t,r[1]+(f[1]-r[1])*t-.0) for f,r in zip(F,R)][1:],.05,day+.016,m)   # gân dọc
    b1,b2=R[-1],F[-1];d=Vector((b2[0]-b1[0],b2[1]-b1[1]));n=Vector((d.y,-d.x)).normalized()*.045
    tam([(b1[0]-.015,b1[1]+.02),(b1[0]-.015+n.x,b1[1]+n.y),(b2[0]+.02+n.x,b2[1]+n.y),(b2[0]+.02,b2[1]+.02)],day+.02,m,0,.01)   # đế băng
    tam([(2.2,-.19),(2.32,-.2),(2.31,-.32),(2.22,-.33)],.12,m,0,.01)                                     # mấu trước
    tam([(1.6,-.27),(1.54,-.29),(1.54,-.36),(1.61,-.37)],.16,m,0,.008)                                   # gờ móc sau
    for q in(-1,1): hop(1.9,-.18,.5,.05,.03,'R_thep',q*.08,.004)                                         # hai môi tiếp đạn
    tru((1.72,0,-.17),(2.06,0,-.155),.036,'C',8)
def dan_dai():
    bo('pk_dan_dai');_bang([(2.22,-.2),(2.245,-.6),(2.35,-1.0),(2.52,-1.38),(2.74,-1.72)],[(1.6,-.2),(1.625,-.6),(1.73,-1.0),(1.91,-1.4),(2.14,-1.76)],'R_thep')
def dan_cam():
    bo('pk_dan_cam');_bang([(2.22,-.2),(2.25,-.6),(2.37,-1.0),(2.57,-1.45),(2.82,-1.85)],[(1.6,-.2),(1.62,-.6),(1.73,-1.0),(1.93,-1.45),(2.2,-1.9)],'R_bakelit',gan=False)
def dan_trong():
    bo('pk_dan_trong');X,Z,R=1.98,-1.0,.62
    tam([(1.6,-.2),(1.6,-.5),(2.22,-.5),(2.22,-.2)],.21,'N',0,.02);tam([(2.2,-.19),(2.32,-.2),(2.31,-.32),(2.22,-.33)],.12,'N',0,.01)
    tam([(1.6,-.27),(1.54,-.29),(1.54,-.36),(1.61,-.37)],.16,'N',0,.008);tru((1.72,0,-.17),(2.06,0,-.155),.036,'C',8)
    k=len(bo_nay())                                                                                   # trống dựng quanh trục X rồi xoay sang trục Y; mặt có vòng ở bên phải (-Y)
    tien([(-.26,R-.05),(-.25,R),(-.12,R),(-.11,R-.02),(-.09,R-.02),(-.08,R),(.08,R),(.09,R-.02),(.11,R-.02),(.12,R),(.25,R),(.26,R-.05)],'N',14)   # vành có hai rãnh
    tien([(.26,R*.9),(.275,R*.9),(.28,R*.84)],'N',14);tien([(.28,R*.62),(.295,R*.62),(.3,R*.56)],'N',14);tien([(.3,R*.36),(.315,R*.36)],'N',12)
    tien([(.315,R*.16),(.36,R*.16),(.37,R*.12)],'N',10);tien([(-.27,R*.8),(-.26,R*.8)],'N',12)                # núm giữa
    quay(bo_nay()[k:],Matrix.Translation((X,0,Z))@Matrix.Rotation(math.radians(-90),4,'Z'))
    thanh((X-R-.02,-.1,Z+.15),(X-R-.02,-.3,Z+.15),.08,.06,'N')                                         # chốt mở nắp
# ---------------- kính, đầu nòng dùng chung ----------------
def ray_nap():
    """Thanh ray đặt lên nắp thân máy để gắn kính dùng chung (đi cùng kính)."""
    tam([(.55,.42),(.55,.485),(1.95,.485),(1.95,.42)],.12,'R_thep',0,.01)
    for i in range(13): hop(.63+i*.105,.5,.055,.03,.15,'R_thep',0,0)
def gan():
    D=DN[0];return {'kinh':(1.25,0,.515),'dau':(6.43+D,0,0,.065)}
GAN=gan()
# ---------------- lắp ráp ----------------
PK=dict(bang=dict(go=bang_go,gap=bang_gap,nhua=bang_nhua),op=dict(go=op_go,nhua=op_nhua,ray=op_ray),dan=dict(dai=dan_dai,trong=dan_trong,cam=dan_cam))
def phu_kien(p,G):
    n,l=p.split('_',1)
    if n in PK: PK[n][l]();return
    bo('pk_'+p)
    if p=='kinh_pso': AK.kinh_pso(1.0,.155,0.)                                                         # ray hông bên trái thân máy
    elif n=='kinh': ray_nap();C.lap(l,G['kinh'],mau='R_thep')
    else: C.lap(l,G['dau'],mau='R_thep')
def dung(ds):
    DN[0]=1.75 if 'nong_dai' in ds else 0.;G=gan();bay=sum(p.startswith('bang_') for p in ds)>1
    than_may();nap();khoa_nong();can_chon();co();lay_bang();tay_cam();nong();ong_hoi();chan_chong('chan_mo' in ds)
    if bay or not any(p.startswith('dau_') for p in ds): dau_nong()                                    # đầu nòng dùng chung thay ốc đầu nòng
    for p in ds:
        if p not in('nong_dai','chan_mo'): phu_kien(p,G)
TEN_KHAU='RPK: súng máy hạng nhẹ khung AK, chân chống gập liền thân'
DAI=8.6
CAU_HINH={'mac_dinh':['bang_go','op_go','dan_dai'],
 'hien_dai':['bang_nhua','op_ray','dan_trong','kinh_holo','dau_ham_giat','chan_mo'],
 'gap':['bang_gap','op_nhua','dan_dai','kinh_cham_do_ong','dau_chup_lua'],
 'giam_thanh':['bang_go','op_go','dan_cam','dau_giam_thanh'],
 'nong_dai':['bang_go','op_go','dan_dai','nong_dai'],
 'tran':[]}
KIEM_LAP_CHO={'pk_kinh_pso':'kính kẹp hông: chân kính xuống tới ray hông nên tia đo xuất phát trong thân máy; ống kính thật nằm sát nắp, đỉnh núm chỉnh cao khoảng 45 mm trên nắp'}
if AK: CAU_HINH['pso']=['bang_go','op_go','dan_dai','kinh_pso','chan_mo']
THAO=dict(nap=(0,0,.8),khoa_nong=(-.2,0,.55),can_chon=(0,-.5,0),co=(0,0,-.45),lay_bang=(0,0,-.5),tay_cam=(-.3,0,-1.0),nong=(1.2,0,0),dau_nong=(2.2,0,0),
          ong_hoi=(.6,0,.7),chan_chong=(2.0,0,-.8),chan_trai=(2.0,.3,-1.1),chan_phai=(2.0,-.3,-1.1),bang=(-1.6,0,0),op=(.5,0,-.9),dan=(.3,0,-1.4),dau=(2.4,0,0),kinh=(0,0,1.0))
MO=dict(khoa_nong=(-.55,0,0),nap=(-.35,0,.55),dan=(.15,0,-1.0))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 35,5 độ, chúc 16,5 độ (góc xoay thừa 0,3 độ; dò quanh 38/17 theo phần trăm trùng), gần như chiếu song song. Mốc a: tâm miệng nòng, b: đuôi thân máy trên trục nòng.
ANH_MAU=dict(co=(1344,756),yaw=35.5,pitch=16.5,xa=100.0,nhin=(3.2,0,0),a=(6.4,0,0),b=(0,0,0),pa=(988,454),pb=(488,350),luoi=(0,6.6,-1.6,.8),den=((3.2,0,0),9.5),
             vung_than=(478,300,1000,486))
# kiểu chụp "so": mỗi phụ kiện bày rời đúng chỗ của nó trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_go':((.12,0,-.09),(300,165.6)),'bang_gap':((.12,0,-.09),(262,297)),'bang_nhua':((.12,0,-.09),(221.7,418)),
     'op_go':((4.15,0,.255),(1038.8,172.5)),'op_nhua':((4.15,0,.255),(1006.3,252.5)),'op_ray':((4.9,0,.12),(1022.5,333.8)),
     'dan_dai':((1.91,0,-.2),(256,480)),'dan_trong':((1.91,0,-.2),(372,522)),'dan_cam':((1.91,0,-.2),(500,546)),
     'kinh_cham_do_ong':((1.25,0,.515),(455,183)),'kinh_pso':((1.0,.155,0.),(600,218)),'kinh_holo':((1.25,0,.515),(745,232)),
     'dau_chup_lua':((6.43,0,0),(1139,345)),'dau_giam_thanh':((6.43,0,0),(1102,407)),'dau_ham_giat':((6.43,0,0),(1065,473))}
if not AK: BAY.pop('kinh_pso')

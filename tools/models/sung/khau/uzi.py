"""Khẩu số 4 trong 20 khẩu: tiểu liên báng gập, băng đạn cắm trong tay cầm (Uzi là tên làm việc; tên trong game đặt sau).
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY (thiet-ke-2/sung/20-khau/anh-mau/04-uzi.png) bằng do/luoi.py và máy ảnh ANH_MAU.
Không dựng từ khẩu nào khác. Số thật đối chiếu: dài thân tới miệng nòng khoảng 440 mm, nòng 260 mm.
x = 0 ở mặt sau thân máy; miệng nòng ngắn x = 4,4; z = 0 là trục nòng. Bề dày ngang (trục Y) là số ước theo súng thật và
theo độ lệch của hai thanh trượt báng rút trong ảnh (thân rộng khoảng 48 mm).
Chất: S thép, P thép sáng, N nhựa, G gỗ, D đen.
Bộ phận gốc: than (thân máy, khoang nòng, đầu ruồi, thước ngắm sau, khớp báng), nap (nắp trên), khoa_nong (khóa nòng cùng núm lên đạn),
khung_co (khung cò, tay cầm, vòng cò), co (cò), an_toan (an toàn bóp ở lưng tay cầm), oc_nong (ốc giữ nòng), nong (nòng ngắn).
Phụ kiện pk_<chỗ gắn>_<loại>: bang_gap, bang_go, bang_rut; dan_ngan, dan_vua, dan_dai; op_gan, op_ray; nong_dai.
Kính, giảm thanh, chụp lửa: luồng "Thiết kế súng" dựng bộ dùng chung, khẩu này chỉ khai chỗ gắn trong GAN.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- (điền khi tự kiểm xong)"""
from kit import *
from mathutils import Matrix
import math

# ---------------- thân ----------------
W=.24                                  # nửa bề dày thân máy (ước)
def than_may():
    bo('than')
    s=lambda: mc2(.30,-.10,.19,(W,.255),(W,-.07),.205)
    o=moi(than,[(0,s()),(2.8,s())],'S')
    khoet(o,moi(hop,1.525,.15,.54,.25,.2,'S',-W,0))                         # cửa thoát vỏ bên phải
    hop(1.525,.15,.5,.21,.02,'D',-W+.11,0)                                  # lòng khoang tối
    # gân dập nổi hai bên
    for q in(-1,1):
        y=q*(W+.008)
        for z in(.17,.045): hop(.6,z,.53,.045,.022,'S',y,.006)
        for z in(.155,.03): hop(1.08,z,.17,.04,.022,'S',y,.006)
        if q>0: hop(1.525,.15,.54,.045,.022,'S',y,.006);hop(1.525,.03,.54,.045,.022,'S',y,.006)
        for z in(.12,0.): hop(2.04,z,.32,.04,.022,'S',y,.006)
        hop(2.61,.035,.24,.23,.03,'S',q*(W+.012),.008);tru((2.61,q*(W+.01),.035),(2.61,q*(W+.03),.035),.035,'D',6)   # khối chốt trước
    # đuôi: tấm hậu, khớp báng đứng, khoen dây đeo
    than([(-.035,mc2(.29,-.09,.18,(W-.01,.245),(W-.01,-.06),.19)),(0.,mc2(.29,-.09,.18,(W-.01,.245),(W-.01,-.06),.19))],'S')
    tru((-.12,-.15,-.11),(-.12,-.15,.27),.085,'S',8);tru((-.12,-.15,.27),(-.12,-.15,.29),.06,'S',8)
    hop(-.06,.08,.14,.3,.16,'S',-.15,.01)
    dai([(-.21,-.06),(-.24,-.11),(-.22,-.18),(-.17,-.18),(-.15,-.11),(-.16,-.06)],.025,.03,'S',-.15)
    # thước ngắm sau: đế và hai tai
    hop(.21,.335,.42,.09,.42,'S',0,.012)
    for y in(-.17,.17): tam([(.02,.33),(.02,.5),(.1,.6),(.27,.615),(.37,.54),(.39,.33)],.045,'S',y,.008)
    tru((.2,-.2,.5),(.2,-.24,.5),.05,'S',8);tru((.2,-.24,.5),(.2,-.25,.5),.035,'S',8)
    hop(.24,.47,.1,.12,.29,'S',0,.006);tru((.24,-.03,.47),(.24,.03,.47),.012,'D',6)
    # khoang nòng phía trước, đầu ruồi
    hs=lambda: mc2(.2,-.15,.12,(.21,.15),(.21,-.08),.14)
    than([(2.78,hs()),(3.47,hs())],'S')
    hop(3.36,.23,.3,.07,.3,'S',0,.01)
    for y in(-.12,.12): tam([(3.22,.2),(3.22,.45),(3.29,.515),(3.43,.515),(3.5,.44),(3.5,.2)],.04,'S',y,.008)
    hop(3.36,.37,.04,.2,.04,'S',0,.004)
    hop(3.57,.285,.18,.14,.14,'S',0,.01)
def nap_tren():
    bo('nap')
    s=lambda: mc2(.335,.28,.17,(.225,.32),(.225,.285),.225)
    o=moi(than,[(.44,s()),(2.8,s())],'S')
    khoet(o,moi(hop,1.75,.34,1.7,.06,.07,'S',0,0))                           # rãnh núm lên đạn
    tam([(2.79,.335),(3.05,.325),(3.3,.29),(3.3,.2),(2.79,.2)],.3,'S',0,.012)
    hop(3.24,.27,.06,.06,.32,'D',0,0)
def khoa():
    bo('khoa_nong')
    hop(1.525,.15,.5,.2,.3,'P',0,.01);tru((1.36,-.16,.12),(1.36,-.13,.12),.035,'D',8)
    tru((2.49,0,.3),(2.49,0,.37),.06,'S',8)
    tru((2.49,0,.36),(2.49,0,.51),.11,'S',10)
def khung():
    bo('khung_co')
    tam([(.98,-.04),(2.49,-.04),(2.49,-.2),(2.4,-.27),(.98,-.28)],.51,'S',0,.014)
    hop(1.5,-.155,.7,.09,.53,'S',0,.01)
    for x,z in((1.04,-.17),(1.92,-.12)): oc(x,z,.255,.03)
    g=[(1.075,-.27),(1.085,-.63),(1.04,-.77),(1.04,-1.2),(1.1,-1.33),(1.25,-1.37),(1.56,-1.37),(1.56,-.27)]
    o=moi(tam,g,.33,'S',0,.025)
    khoet(o,moi(hop,1.34,-1.37,.36,.06,.2,'S',0,0))                        # miệng giếng băng đạn
    for i in range(9):
        z=-.78-i*.055;hop(1.31,z,.36-.02*(i%2),.022,.342,'S',0,0)
    for z in(-.62,-1.12): oc(1.21,z,.167,.025)
    dai([(1.58,-.43),(1.83,-.68),(2.24,-.655),(2.29,-.27)],.06,.1,'S',0,False,.01)
def co_sung():
    bo('co');dai([(1.83,-.3),(1.87,-.4),(1.93,-.5),(2.01,-.56)],.04,.07,'S',0,False,.006)
def an_toan():
    bo('an_toan');tam([(1.045,-.29),(1.09,-.29),(1.1,-.62),(1.055,-.7),(1.015,-.64)],.2,'S',0,.01)
def oc_nong():
    bo('oc_nong')
    tien([(3.44,.15),(3.45,.165),(3.53,.165),(3.54,.15),(3.555,.15),(3.56,.178),(3.79,.178),(3.81,.16),(3.87,.135),(3.88,.12)],'S',12)
def nong_ngan():
    bo('nong');tien([(3.6,.105),(4.38,.105),(4.4,.095)],'P',10);tien([(4.395,.055),(4.402,.055)],'D',8)
def than_sung():
    than_may();nap_tren();khoa();khung();co_sung();an_toan();oc_nong();nong_ngan()

# ---------------- báng (gắn vào khớp đứng ở đuôi, đầu nối ở x = -0,2) ----------------
def bang_gap():
    """Báng gập khung thép: hai thanh gãy khúc, đai giữa, tấm đế báng, khối bản lề."""
    tam([(-.39,-.06),(-.2,-.05),(-.2,.17),(-.39,.18)],.08,'S',0,.01)
    tam([(-.63,-.19),(-.42,-.17),(-.37,-.1),(-.37,.24),(-.42,.29),(-.63,.27)],.2,'S',0,.02)
    tru((-.53,-.11,-.2),(-.53,-.11,.3),.075,'S',8);tru((-.53,-.11,.3),(-.53,-.11,.33),.05,'S',8)
    hop(-.43,.06,.07,.14,.09,'S',-.12,.006);tru((-.43,-.16,.06),(-.43,-.17,.06),.02,'D',6)
    for d in([(-.62,.2),(-1.29,.215),(-1.6,.095)],[(-.62,-.08),(-1.3,-.08),(-1.58,-.2)]): dai(d,.085,.09,'S',0,False,.012)
    dai([(-1.8,.06),(-2.62,.1)],.085,.09,'S',0,False,.012);dai([(-1.8,-.31),(-2.6,-.6)],.085,.09,'S',0,False,.012)
    tam([(-1.83,.14),(-1.56,.11),(-1.56,-.34),(-1.83,-.41)],.13,'S',0,.015)
    tru((-1.69,-.07,-.1),(-1.69,-.09,-.1),.03,'S',6)
    tam([(-2.76,.1),(-2.7,.16),(-2.58,.15),(-2.54,.07),(-2.52,-.62),(-2.57,-.7),(-2.69,-.71),(-2.74,-.64)],.2,'S',0,.025)
def bang_go():
    """Báng gỗ: thân gỗ đẽo mặt, khâu thép, khối nối hai lỗ chốt, tấm đế."""
    hop(-.43,.07,.16,.44,.24,'S',0,.015)
    o=moi(hop,-.275,.01,.15,.26,.2,'S',0,.012)
    for y,x in((-.1,-.3),(-.1,-.245)): tru((x,y+.005,.01),(x,y-.02,.01),.035,'D',8)
    tru((-.205,-.04,.01),(-.19,-.04,.01),.035,'D',8);tru((-.205,.04,.01),(-.19,.04,.01),.035,'D',8)
    s=lambda zt,zb,w: mc2(zt,zb,w*.62,(w,zt-.06),(w,zb+.07),w*.7)
    than([(-.67,s(.29,-.2,.135)),(-.52,s(.29,-.2,.135))],'S')
    T=[(-.69,.3,-.19,.13),(-.85,.27,-.2,.125),(-1.11,.16,-.22,.115),(-1.34,.19,-.32,.13),(-1.8,.17,-.48,.15),(-2.3,.15,-.67,.165)]
    than([(x,s(zt,zb,w)) for x,zt,zb,w in T],'G')
    than([(-2.295,s(.15,-.67,.165)),(-2.37,s(.12,-.69,.165))],'N')
def _tam_yz(p,day,m,x,vat=.015):
    """Tấm nằm trong mặt phẳng YZ (p = [(y, z)]), dày `day` theo X, tâm bề dày ở x."""
    o=moi(tam,p,day,m,0,vat);o.data.transform(Matrix.Translation((x,0,0))@Matrix.Rotation(math.radians(-90),4,'Z'));return o
def bang_rut():
    """Báng rút: hai thanh trượt dẹt hai bên thân, khối đầu, đế báng tròn có viền."""
    s=mc2(.24,-.2,.12,(.19,.18),(.19,-.15),.13)
    than([(-.8,s),(-.21,s)],'S');hop(-.62,-.22,.2,.1,.2,'S',0,.01)
    for q in(-1,1):
        hop(-1.05,-.04,1.95,.1,.04,'S',q*.255,.008)
        hop(-1.82,-.04,.5,.13,.05,'S',q*.235,.01)
        for x in(-2.0,-1.9): tru((x,q*.26,-.04),(x,q*.275,-.04),.022,'S',6)
    tam([(-2.03,-.11),(-1.95,-.11),(-1.95,.03),(-2.03,.03)],.52,'S',0,.01)
    P=[(-.22,.22),(-.17,.27),(.17,.27),(.22,.22),(.22,-.58),(.16,-.65),(-.16,-.65),(-.22,-.58)]
    _tam_yz(P,.05,'S',-2.1,.02)
    for (y1,z1),(y2,z2) in zip(P,P[1:]+P[:1]): tru((-2.06,y1*.93,z1*.93-.015),(-2.06,y2*.93,z2*.93-.015),.035,'S',6)
# ---------------- băng đạn (trong giếng tay cầm; đáy băng ngắn gần sát đáy tay cầm) ----------------
def _bang_dan(h):
    x0,d,w,zb=1.155,.34,.19,-1.42;zt=zb+h
    tam([(x0,zb+.03),(x0+d,zb+.03),(x0+d,zt-.02),(x0+d-.03,zt),(x0,zt)],w,'S',0,.012)
    tam([(x0-.015,zb),(x0+d+.02,zb),(x0+d+.025,zb+.035),(x0-.02,zb+.035)],w+.03,'S',0,.01)
    tam([(x0+.02,zt),(x0+.24,zt),(x0+.26,zt+.04),(x0+.04,zt+.06)],w*.7,'S',0,.006)
    hop(x0+.24,zt+.005,.12,.02,w*.55,'D',0,0)
    tam([(x0+.05,zt-.06),(x0+.11,zt-.06),(x0+.085,zt-.32)],.008,'S',-w/2-.002,0)
    hop(x0+d-.06,zt-.5,.025,.5,w+.006,'S',0,.004)
    if h>1.4: hop(x0+.2,zb+.75,.05,.04,w+.012,'S',0,.004)
def dan_ngan(): _bang_dan(.87)
def dan_vua(): _bang_dan(1.25)
def dan_dai(): _bang_dan(1.62)
# ---------------- ốp trước (cần nòng dài): ôm nòng từ mặt ốc nòng tới gần miệng ----------------
def op_gan():
    """Ốp nhựa hình máng, gân dọc hai bên, hai lỗ vít."""
    x1,x2=3.93,5.5
    sect=lambda zw:[(-.15,zw),(-.15,-.12),(-.1,-.15),(.1,-.15),(.15,-.12),(.15,zw),(.22,zw),(.22,-.15),(.16,-.23),(-.16,-.23),(-.22,-.15),(-.22,zw)]
    than([(x1,sect(.15)),(4.7,sect(.15)),(4.76,sect(.07)),(x2,sect(.07))],'N')
    for q in(-1,1):
        for i in range(14):
            x=4.03+i*.098;hop(x,-.07,.045,.17,.012,'N',q*.226,0)
        tru((4.12,q*.215,-.12),(4.12,q*.23,-.12),.03,'D',6);tru((5.3,q*.215,-.16),(5.3,q*.23,-.16),.03,'D',6)
def op_ray():
    """Ốp ray bốn mặt: ống tám cạnh, bốn ray răng, ba lỗ thoát nhiệt mỗi bên."""
    x1,x2=3.93,5.43
    ong(x1,x2,.215,.16,'N',8,0,0,.5)
    for g in(0,90,180,270):
        R=Matrix.Rotation(math.radians(g),4,'X');ds=[]
        ds.append(moi(hop,(x1+x2)/2,.235,x2-x1,.05,.13,'N',0,.008))
        for i in range(10): ds.append(moi(hop,x1+.12+i*.142,.275,.075,.04,.15,'N',0,0))
        for o in ds: o.data.transform(R)
    for q in(-1,1):
        for x in(4.3,4.7,5.1):
            o=moi(hop,x,.0,.3,.06,.02,'D',0,0);o.data.transform(Matrix.Rotation(math.radians(q*45),4,'X')@Matrix.Translation((0,q*-.205,0)))
# ---------------- nòng dài (thay nòng ngắn) ----------------
def nong_dai():
    tien([(3.7,.09),(3.92,.09),(3.925,.13),(4.3,.13),(4.32,.1),(5.42,.095),(5.43,.088),(5.72,.088)],'S',10)
    for i in range(5): tien([(5.45+i*.055,.093),(5.47+i*.055,.093)],'S',10)
    tien([(5.715,.05),(5.722,.05)],'D',8)
# ---------------- ray đế kính (chỉ có khi lắp kính) ----------------
def ray_kinh():
    bo('ray_kinh');hop(1.35,.36,1.7,.05,.2,'S',0,.008)
    for i in range(11): hop(.58+i*.155,.4,.075,.03,.2,'S',0,0)
    for x in(.7,2.0): oc(x,.355,.1,.02)
import phu_kien_chung as C
PK=dict(bang=dict(gap=bang_gap,go=bang_go,rut=bang_rut),dan=dict(ngan=dan_ngan,vua=dan_vua,dai=dan_dai),op=dict(gan=op_gan,ray=op_ray),nong=dict(dai=nong_dai))
GAN={'kinh':(1.35,0,.415),'dau':(4.4,0,0,.105),'dau_nong_dai':(5.72,0,0,.088)}   # dau_nong_dai: tâm miệng khi lắp nòng dài
def phu_kien(p,ds):
    n,l=p.split('_',1);bo('pk_'+p)
    if n=='kinh': C.lap(l,GAN['kinh'])
    elif n=='dau': g=GAN['dau_nong_dai' if 'nong_dai' in ds else 'dau'];C.lap(l,g)
    else: PK[n][l]()
def dung(ds):
    than_sung()
    if 'nong_dai' in ds and not set(BAY)<=set(ds): xoa_bo('nong')     # kiểu chụp so dựng mọi phụ kiện bày rời: giữ nòng ngắn trên thân như ảnh mẫu
    if any(p.startswith('kinh_') for p in ds): ray_kinh()
    for p in ds: phu_kien(p,ds)

TEN_KHAU='Tiểu liên báng gập, băng đạn trong tay cầm (Uzi, tên làm việc)'
DAI=4.4
CAU_HINH={'mac_dinh':['bang_gap','dan_ngan'],'bang_go':['bang_go','dan_vua','nong_dai','op_gan'],
 'ray':['bang_rut','dan_dai','nong_dai','op_ray','kinh_holo','dau_giam_thanh'],'tran':[]}
THAO=dict(nap=(0,0,.75),khoa_nong=(-.2,0,1.5),khung_co=(0,0,-.75),co=(.25,0,-1.1),an_toan=(-.35,0,-.95),oc_nong=(.75,0,0),nong=(1.5,0,0),
          bang=(-.9,0,0),dan=(0,0,-1.6),op=(1.0,0,-.75),kinh=(0,0,1.0),dau=(2.6,0,0),ray=(0,0,.5))
MO=dict(khoa_nong=(-1.4,0,0),dan=(0,0,-.6),an_toan=(.03,0,0))     # khóa nòng kéo lùi hết rãnh, băng đạn rút xuống; báng gập quanh trục đứng chưa khai (chup.py chỉ có tịnh tiến và xoay quanh nòng)
# Phụ kiện bày rời trong ảnh mẫu: điểm trên súng (ở vị trí lắp) và điểm ảnh tương ứng
BAY={'bang_gap':((-.2,0,.08),(372,180)),'bang_go':((-.2,0,.08),(310,298)),'bang_rut':((-.2,0,.08),(245,428)),
     'dan_ngan':((1.155,-.095,-1.42),(290,648)),'dan_vua':((1.155,-.095,-1.42),(377,673)),'dan_dai':((1.155,-.095,-1.42),(464,696)),
     'op_gan':((3.93,-.22,.12),(904,168)),'op_ray':((3.93,0,.295),(862,243)),'nong_dai':((5.72,0,0),(1287.4,383))}
# Máy ảnh của ảnh mẫu (1344 x 756), tìm từ độ dốc trục thân (12 độ trên ảnh) và elip mặt trên núm lên đạn (chúc khoảng 18 đến 21 độ).
# Mốc a: tâm miệng nòng; b: trục nòng ở mặt sau thân máy (suy từ tâm ốc nòng và tâm mặt hông).
ANH_MAU=dict(co=(1344,756),yaw=34.6,pitch=18,xa=100.0,nhin=(2.2,0,0),a=(4.4,0,0),b=(0,0,0),pa=(913,435),pb=(466.9,339),luoi=(-.2,4.6,-1.9,.8),
             den=((2.0,0,-.3),11.0),vung_than=(420,260,930,545))

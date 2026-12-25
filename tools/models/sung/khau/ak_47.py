"""Khẩu số 11, tên làm việc AK-47: súng trường thân thép dập, báng và ốp gỗ, băng đạn cong. Chiều dài thân (không báng) 630 mm.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/11-ak-47.png) bằng lưới (do/luoi.py); không thuộc khung.
x = 0 ở mặt sau thân máy (chỗ báng gắn vào), z = 0 là trục nòng, nòng hướng +X, bên phải súng là -Y. 1 = 100 mm.
Chiều dài đặt cỡ: thân máy tới đầu nòng 630 mm, theo súng thật cùng loại. Bề dày ngang (trục Y) là số ước theo súng thật, một ảnh không cho số đó.
Chất: R_thep thép dập thân, nòng, khóa (màu riêng, sáng hơn S để mặt hông khớp ảnh mẫu); P thép sáng bệ khóa nòng; G gỗ báng, ốp; N nhựa; D đen lòng lỗ; K3 kính; R_bakelit nhựa bakelit nâu đỏ (băng đạn thứ hai, tay cầm).
Bộ phận gốc: than_may, nap (nắp che bụi), khoa_nong (bệ khóa nòng và tay kéo), can_an_toan, co, lay_bang (lẫy giữ băng), tay_cam,
  nong (nòng, khối trích khí, đai giữ ốp), ong_trich_khi, que_thong, dau_ruoi (khối đầu ruồi), oc_nong (ốc đầu nòng).
Phụ kiện riêng: báng gỗ, báng gấp khung thép, báng ống trượt; ốp gỗ, ốp nhựa, ốp bốn ray; băng thép 30, băng bakelit 30, trống;
  kính gắn hông kiểu PSO (kinh_pso, SVD và RPK dùng lại); đầu nòng liền đầu ruồi kèm bù giật xiên.
Kính và đầu nòng dùng chung lấy từ phu_kien_chung.py qua GAN. Kính dùng chung ngồi trên đế ray gắn hông (de_ray), vì thân AK không có ray trên.
Nhóm gắn dưới nòng (tay cầm đứng, tay cầm chéo) có trong ảnh mẫu nhưng không làm: chủ dự án bỏ ngày 25/12/2026.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu không nhất quán: thân máy bị vẽ xoay khoảng 4 độ so với nòng (mép trên, mép dưới thân máy dốc ít hơn trục nòng).
  Súng thật thân máy song song với nòng, nên máy ảnh chọn ở giữa (chúc 15,2 độ thay vì 17) và cao thân máy lấy trung bình hai đầu.
- Ảnh mẫu đặt đai giữ ốp ở x = 4,0, xa khối trích khí, nên chỗ trống chỉ đủ cho ốp dài 100 mm, trong khi ba ốp trong ảnh dài
  190 đến 260 mm. Ở đây đai dời lên sát khối trích khí như súng thật (x = 4,8) để ốp gỗ và ốp nhựa lắp đúng cỡ ảnh.
  Ốp bốn ray trong ảnh dài hơn nữa (khoảng 260 mm): làm ngắn lại cho vừa chỗ.
- Tay cầm súng không có trong ảnh mẫu (cả thân lẫn phụ kiện). Súng phải cầm bắn được nên thêm tay cầm theo súng thật, nhựa bakelit.
- Đầu nòng liền đầu ruồi trong ảnh có ống sau dài khoảng 1,1 đơn vị, dài hơn chỗ từ khối trích khí tới đầu ruồi: làm ngắn còn 0,45.
- Trống đạn vẽ trục quay dọc thân súng (mặt tròn hướng về trước), khác trống thật; làm theo ảnh.
- Kính PSO trong ảnh ngắn và mập hơn kính thật (dài 210 mm thay vì 375 mm): làm theo ảnh.
- Thước ngắm sau, cần an toàn, cò: dáng đơn giản hơn ảnh. Báng gấp chưa khai trục gấp (MO chỉ có tịnh tiến và xoay quanh trục nòng).
- Tam giác: thân trần 3.316. Lắp đủ: mặc định 4.848, pso 5.832, gap 6.252, hien_dai 6.626; hai cấu hình sau vượt trần 6.000 TẠM
  chủ yếu vì kính dùng chung (1.000 đến 1.200 kể cả đế ray). Kính PSO 1.008 và ốp bốn ray 876 vượt trần 800 một món.
- Trùng bóng dáng (do/chong.py): thân máy 84%, đoạn nòng trước 78%. Tính cả khung thì 72%, vì tay cầm thêm vào không có trong ảnh
  và ốp bốn ray bày sát phía trên nòng.
- Màu (mặt hông, lệch so với ảnh mẫu): gỗ báng 1 đến 2, thép thân 8 đến 9, mặt trên thép sáng hơn 18 đến 29, nhựa đen tối hơn 13 đến 15,
  ốp gỗ tối hơn ảnh vì nằm trong bóng của nòng."""
from kit import *
import math
import phu_kien_chung as C

VAT_LIEU_RIENG={'R_bakelit':dict(ten='Red Bakelite',kieu='nhua',mau='7C3F28'),'R_thep':dict(ten='Stamped Steel',kieu='thep',mau='5E6064')}

def S(zt,zb,w,v=.14,ft=.62,fb=.6):
    """Mặt cắt tám điểm có vai vát: nửa dày w, mặt trên rộng ft*w, mặt dưới fb*w, vát v phần chiều cao."""
    H=zt-zb;return mc2(zt,zb,w*ft,(w,zt-v*H),(w,zb+v*H),w*fb)
def stadium(r,z0,z1,n=5):
    """Mặt cắt bao hai ống chồng nhau (nòng ở z0, ống trích khí ở z1)."""
    tren=[(r*math.cos(math.pi*i/n),z1+r*math.sin(math.pi*i/n)) for i in range(n+1)]
    duoi=[(-r*math.cos(math.pi*i/n),z0-r*math.sin(math.pi*i/n)) for i in range(n+1)]
    return tren+duoi
def u_cat(zt,zb,w,wi,zi):
    """Mặt cắt chữ U (ốp dưới ôm nòng, hở trên)."""
    return [(-w*.8,zt),(-wi,zt),(-wi,zi),(wi,zi),(wi,zt),(w*.8,zt),(w,zt-.04),(w,zb+.08),(w*.6,zb),(-w*.6,zb),(-w,zb+.08),(-w,zt-.04)]

ZK=.30            # trục ống trích khí
X_DAI=4.78        # đai giữ ốp trước (mặt sau)
X_OP=3.06         # mặt trước đai giữ ốp sau
X_NONG=6.29       # miệng nòng
# ================= thân =================
def than_may():
    bo('than_may')
    T=[(0,S(.2,-.25,.16,.1)),(2.5,S(.2,-.25,.16,.1)),(2.66,S(.2,-.03,.16,.1)),(2.97,S(.2,-.03,.155,.1))]
    o=moi(than,T,'R_thep')
    khoet(o,moi(hop,1.87,-.22,.64,.36,.27,'R_thep',0,0),                       # giếng băng đạn rỗng thật
            moi(hop,1.82,.13,.66,.16,.1,'R_thep',-.17,0),                      # cửa thoát vỏ bên phải
            moi(hop,1.73,-.13,.2,.05,.04,'R_thep',-.165,0),                    # rãnh dập trên giếng băng
            moi(hop,2.85,.2,.24,.12,.36,'R_thep',0,0))                         # chỗ khối thước ngắm ngồi xuống
    hop(.35,-.21,.6,.08,.34,'R_thep',0,.012)                                   # gờ đuôi ôm báng
    tam([(0,.2),(0,.17),(.1,.17),(.1,.2)],.34,'R_thep',0,.01)
    hop(1.15,.08,1.0,.11,.03,'R_thep',.17,.008)                                # ray gắn hông bên trái
    for x in(.25,.95,1.4): oc(x,.0,.16,.022)
    for x,z in((2.58,.06),(2.58,-.06),(2.75,.0),(.6,-.18),(2.25,-.18)): oc(x,z,.16,.018)
    # khối thước ngắm: ngồi trên đầu thân, giữ đuôi ống trích khí
    tam([(2.2,.2),(2.2,.36),(2.4,.47),(2.86,.5),(2.97,.47),(2.97,.2)],.25,'R_thep',0,.02)
    tam([(2.22,.36),(2.22,.5),(2.32,.55),(2.62,.53),(2.66,.47),(2.62,.44)],.13,'R_thep',0,.012)        # lá thước ngắm
    hop(2.47,.5,.1,.1,.2,'R_thep',0,.012);hop(2.47,.55,.06,.04,.1,'R_thep',0,.008)               # con trượt
    tam([(2.78,.2),(2.83,.38),(2.95,.36),(2.92,.2)],.035,'R_thep',-.14,.008)                # cần khóa ống trích khí
    # vòng cò
    dai([(.69,-.24),(.69,-.5),(.76,-.58),(1.33,-.56),(1.4,-.47),(1.4,-.24)],.035,.11,'R_thep',0,False,.008)
    tien([(2.97,.15),(3.06,.15)],'R_thep',12)                                  # đai giữ ốp sau
    bo('nap')
    s=lambda zt,w:mc2(zt,.18,w*.42,(w*.86,zt-.06),(w,.24),w)
    o=moi(than,[(.06,s(.27,.15)),(.24,s(.41,.165)),(2.15,s(.43,.165)),(2.22,s(.42,.165))],'R_thep')
    for x in(.75,1.55): than([(x,no(s(.43,.165),.008)),(x+.06,no(s(.43,.165),.008))],'R_thep')
    hop(.02,.25,.08,.07,.1,'R_thep',0,.01)                                      # nút lò xo đẩy về
    bo('khoa_nong')
    hop(1.85,.16,.7,.18,.2,'P',0,.01)
    tru((2.16,-.08,.12),(2.16,-.24,.12),.03,'R_thep',6);cau((2.16,-.26,.12),.05,'R_thep',8,4)  # tay kéo
    bo('can_an_toan')
    tam([(.52,.08),(.66,.09),(1.45,.04),(1.52,-.02),(1.5,-.08),(1.42,-.06),(.68,-.03),(.52,-.04)],.025,'R_thep',-.175,.008)
    tru((.59,-.16,.02),(.59,-.2,.02),.07,'R_thep',10)
    bo('co')
    tam([(.78,-.24),(.84,-.24),(.87,-.32),(.85,-.44),(.9,-.5),(.84,-.5),(.79,-.42),(.8,-.32)],.06,'R_thep',0,.006)
    bo('lay_bang')
    tam([(1.33,-.22),(1.42,-.22),(1.42,-.32),(1.36,-.6),(1.3,-.63),(1.27,-.6),(1.32,-.32)],.12,'R_thep',0,.01)
    bo('tay_cam')     # không có trong ảnh mẫu: dáng theo súng thật
    tam([(.66,-.24),(.63,-.4),(.5,-.75),(.38,-1.06),(.3,-1.13),(.02,-1.13),(-.04,-1.07),(.04,-.82),(.16,-.5),(.27,-.24)],.27,'R_bakelit',0,.05)
    for q in(-1,1): tam([(.55,-.42),(.43,-.8),(.2,-.8),(.3,-.42)],.02,'R_bakelit',q*.135,.006)
    tru((.33,0,-.24),(.33,0,-.3),.06,'R_thep',8)
def nong():
    bo('nong')
    tien([(2.95,.12),(3.12,.12),(3.14,.082),(4.9,.082),(4.95,.075),(6.12,.072),(6.13,.068),(X_NONG,.068)],'R_thep',10)
    tien([(X_NONG-.004,.04),(X_NONG+.002,.04)],'D',8)
    s=stadium(.13,0,ZK)
    than([(X_DAI,no(s,-.004)),(X_DAI+.015,s),(X_DAI+.095,s),(X_DAI+.11,no(s,-.004))],'R_thep')   # đai giữ ốp trước
    tien([(4.88,.1),(4.9,.112),(5.1,.112),(5.12,.1)],'R_thep',10)                            # vòng khối trích khí trên nòng
    tien([(4.86,.105),(5.0,.105),(5.02,.09)],'R_thep',10,z=ZK)                                     # buồng khí
    tam([(4.9,.06),(4.9,ZK),(4.98,ZK+.03),(5.03,ZK),(5.24,.09),(5.22,.05)],.12,'R_thep',0,.02)   # cầu dốc xuống nòng
    tam([(4.92,-.06),(4.92,-.17),(5.06,-.17),(5.08,-.06)],.08,'R_thep',0,.01)                   # tai giữ que thông
    hop(3.52,-.02,.12,.22,.2,'R_thep',0,.012)
    bo('ong_trich_khi')
    tien([(2.94,.09),(X_DAI+.02,.09)],'R_thep',10,z=ZK)
    for i in range(3): tru((4.4+i*.11,-.06,ZK),(4.4+i*.11,-.105,ZK),.025,'D',6)
    bo('que_thong')
    tru((3.1,0,-.14),(5.98,0,-.14),.022,'R_thep',6);tien([(5.98,.03),(6.04,.03)],'R_thep',6,z=-.14)
def dau_ruoi(x0=5.88,x1=6.11,ong_sau=None):
    """Khối đầu ruồi: ống ôm nòng, tháp có hai tai che, lỗ ngang, tai lưỡi lê."""
    tien([(x0,.1),(x0+.01,.115),(x1-.01,.115),(x1,.1)],'R_thep',8)
    o=moi(tam,[(x0+.05,.08),(x0+.08,.3),(x0+.12,.53),(x1-.02,.54),(x1,.45),(x1,.08)],.15,'R_thep',0,.02)
    khoet(o,moi(hop,x0+.15,.31,.07,.08,.4,'R_thep',0,0),moi(hop,x0+.16,.5,.07,.12,.08,'R_thep',0,0))
    tam([(x0+.12,.33),(x0+.13,.5),(x0+.17,.5),(x0+.17,.33)],.03,'R_thep',0,.006)               # cọc ngắm giữa hai tai
    tam([(x0+.05,-.08),(x0+.07,-.19),(x1-.02,-.18),(x1,-.08)],.08,'R_thep',0,.012)               # tai lưỡi lê, giữ đầu que thông
def dau_nong_goc():
    bo('dau_ruoi');dau_ruoi()
    bo('oc_nong');tien([(6.12,.075),(6.14,.088),(X_NONG,.088)],'R_thep',10);tien([(X_NONG-.003,.05),(X_NONG+.003,.05)],'D',8)

# ================= báng =================
def bang_go():
    bo('pk_bang_go')
    tr=[(-1.93,S(.1,-.69,.21)),(-1.8,S(.13,-.69,.21)),(-1.5,S(.14,-.64,.2)),(-1.0,S(.14,-.52,.19)),(-.56,S(.14,-.4,.17)),(-.4,S(.12,-.34,.16)),(-.16,S(.08,-.28,.15)),(0,S(.12,-.25,.15))]
    than(tr,'G')
    s=tr[0][1];than([(-1.99,no(s,-.01)),(-1.97,no(s,.006)),(-1.93,no(s,.006))],'R_thep')        # đế báng thép
    tam([(0,.12),(0,-.2),(.23,-.2),(.23,.12)],.24,'G',0,.012);tam([(.23,.04),(.23,-.21),(.31,-.21),(.31,.04)],.2,'G',0,.012)
    o=moi(tam,[(.31,.0),(.31,-.22),(.55,-.22),(.55,.0)],.2,'G',0,.012);khoet(o,moi(tru,(.5,0,-.12),(.6,0,-.12),.045,'D',8))
    vong(-1.29,-.62,.06,.14,.014)
def bang_gap():
    bo('pk_bang_gap')
    o=moi(tam,[(-.38,.24),(0,.24),(0,-.12),(-.3,-.12),(-.38,-.05)],.24,'R_thep',0,.025);khoet(o,moi(hop,-.08,.06,.1,.22,.3,'R_thep',0,0))
    tru((-.25,-.13,.04),(-.25,-.17,.04),.09,'R_thep',10);tru((-.25,-.16,.04),(-.25,-.19,.04),.06,'R_thep',10)   # chốt gấp
    for q in(-1,1):
        dai([(-.32,.2),(-1.75,.17)],.07,.045,'R_thep',q*.07,False,.006);dai([(-.32,-.02),(-1.75,-.06)],.07,.045,'R_thep',q*.07,False,.006)
    for x in(-.75,-1.25): tru((x,-.11,-.04),(x,.11,-.04),.02,'R_thep',6)
    dai([(-1.79,.29),(-1.82,.1),(-1.85,-.4),(-1.98,-.69),(-2.12,-.66),(-2.16,-.3),(-2.12,.13),(-2.1,.27)],.07,.16,'R_thep',0,False,.015)
    dai([(-1.75,.17),(-1.82,.1)],.07,.16,'R_thep',0,False,.01);dai([(-1.75,-.06),(-1.84,-.1)],.07,.16,'R_thep',0,False,.01)
def bang_ong():
    bo('pk_bang_ong');z=.02
    tam([(0,.18),(0,-.2),(-.1,-.2),(-.1,.18)],.3,'R_thep',0,.02)                                 # đế chuyển
    tien([(-.1,.13),(-1.72,.13),(-1.74,.12)],'H',12,z=z);ong(-.1,-.04,.15,.12,'R_thep',12,z=z)
    tr=[(-2.32,S(.24,-.12,.19)),(-1.6,S(.21,-.1,.19)),(-.95,S(.2,-.04,.17)),(-.8,S(.19,-.02,.15))]
    than(tr,'N')
    tam([(-2.38,.27),(-2.25,.27),(-2.2,-.78),(-2.3,-.8),(-2.4,-.7)],.3,'N',0,.03)             # đệm vai
    o=moi(tam,[(-2.25,-.1),(-1.5,-.08),(-2.2,-.7)],.2,'N',0,.02);khoet(o,moi(tam,[(-2.13,-.18),(-1.75,-.16),(-2.12,-.5)],.4,'N',0,0))
    hop(-1.2,-.13,.4,.06,.08,'N',0,.008);hop(-1.9,.08,.3,.04,.4,'D',0,0)

# ================= ốp lót tay =================
def op_go():
    bo('pk_op_go');x0,x1=X_OP,X_DAI
    T=[(x0,u_cat(.2,-.21,.2,.11,-.11)),(x0+.4,u_cat(.2,-.21,.2,.11,-.11)),(x0+.48,u_cat(.13,-.2,.19,.11,-.11)),(x1-.5,u_cat(.13,-.19,.19,.11,-.11)),(x1-.42,u_cat(.13,-.16,.17,.11,-.11)),(x1,u_cat(.13,-.16,.17,.11,-.11))]
    than(T,'G')
    for q in(-1,1): hop(x1-.73,-.04,.55,.035,.03,'G2',q*.185,.006)                          # rãnh cầm hai bên
    tien([(x0+.42,.15),(x0+.47,.165),(x1-.04,.165),(x1,.15)],'G',10,z=ZK)                   # ốp trên ôm ống trích khí
    for x in(x0+.42,x1-.07): tien([(x,.168),(x+.07,.168)],'R_thep',10,z=ZK)
    for x in(x0+.85,x1-.45): hop(x,ZK-.02,.2,.035,.36,'G2',0,0)
    ong(x1-.06,x1,.2,.12,'R_thep',8,z=-.02)
def op_nhua():
    bo('pk_op_nhua');x0,x1=X_OP,X_DAI
    T=[(x0,u_cat(.2,-.22,.21,.11,-.11)),(x0+.35,u_cat(.2,-.22,.21,.11,-.11)),(x0+.42,u_cat(.13,-.22,.21,.11,-.11)),(x1,u_cat(.13,-.18,.2,.11,-.11))]
    than(T,'N')
    for q in(-1,1):
        for i in range(5): hop(x0+.55,.1-i*.06,1.0,.018,.02,'N',q*.208,0)                   # gân dọc
        for i in range(4): hop(x1-.42+i*.06,-.08,.025,.14,.02,'D',q*.205,0)
    tien([(x0+.38,.15),(x0+.43,.17),(x1-.04,.17),(x1,.15)],'N',12,z=ZK)
def op_ray():
    bo('pk_op_ray');x0,x1=X_OP,X_DAI;zc=.155;w=.215
    o=moi(than,[(x0,S(zc+w,zc-w-.02,w,.18,.55,.55)),(x1,S(zc+w,zc-w-.02,w,.18,.55,.55))],'R_thep')
    khoet(o,*[moi(tru,(x0+.25+i*.2,-.4,zc),(x0+.25+i*.2,.4,zc),.05,'D',6) for i in range(7)])
    for a in(0,90,180,270):
        k0=len(bo_nay());hop((x0+x1)/2,w+.015,x1-x0,.03,.15,'R_thep',0,0)
        for i in range(12): hop(x0+.12+i*.13,w+.045,.07,.035,.2,'R_thep',0,0)
        R=Matrix.Translation((0,0,zc))@Matrix.Rotation(math.radians(a),4,'X')@Matrix.Translation((0,0,-zc))
        for q in bo_nay()[k0:]: q.data.transform(R)

# ================= băng đạn =================
SAU=[(1.57,-.08),(1.58,-.45),(1.66,-.8),(1.82,-1.15),(2.04,-1.47),(2.18,-1.62)]
TRUOC=[(2.17,-.08),(2.2,-.45),(2.33,-.8),(2.54,-1.12),(2.8,-1.4),(2.94,-1.53)]
def _bang(m,gan):
    tam(TRUOC+SAU[::-1],.25,m,0,.015)
    tam([(2.1,-.08),(2.24,-.08),(2.24,-.13),(2.17,-.15)],.12,m,0,.008)                    # vấu trước
    hop(1.6,-.16,.1,.08,.27,m,0,.01)                                                       # gờ sau cho lẫy giữ
    dai([(SAU[-1][0]-.02,SAU[-1][1]+.02),(TRUOC[-1][0]+.02,TRUOC[-1][1]+.02)],.06,.29,m,0,False,.01)   # đế băng
    if gan:
        for t in(.25,.5,.75):
            dai([(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for a,b in zip(SAU[1:5],TRUOC[1:5])],.035,.264,m,0,False,.004)
    else: dai([(a[0]+(b[0]-a[0])*.82,a[1]+(b[1]-a[1])*.82) for a,b in zip(SAU[:4],TRUOC[:4])],.035,.264,m,0,False,.004)
    hop(1.86,-.07,.5,.02,.18,'C',0,.004)                                                  # đầu đạn trên cùng
def bang_thep(): bo('pk_dan_thep');_bang('R_thep',True)
def bang_bakelit(): bo('pk_dan_bakelit');_bang('R_bakelit',False)
def bang_trong():
    bo('pk_dan_trong');zc,r=-1.13,.55
    tam([(1.57,-.08),(2.17,-.08),(2.19,-.62),(1.57,-.62)],.25,'N',0,.015);tam([(2.1,-.08),(2.24,-.08),(2.24,-.13),(2.17,-.15)],.12,'N',0,.008)
    tien([(1.56,r-.04),(1.6,r),(2.18,r),(2.22,r-.05),(2.24,.2),(2.26,.18)],'N',12,z=zc)
    for x in(1.72,1.84,1.98): tien([(x,r+.005),(x+.02,r+.005)],'D',12,z=zc)
    tien([(2.24,.16),(2.3,.12),(2.32,.08)],'N',12,z=zc);ong(2.2,2.24,.4,.33,'N',12,z=zc)
    hop(1.75,-.55,.35,.12,.4,'N',0,.012)

# ================= kính =================
def kinh_pso(xr,yr,zr):
    """Kính gắn hông kiểu PSO. xr: giữa ray hông theo trục X, yr: mặt ngoài ray (bên trái là +), zr: tâm ray.
    Ống kính đặt trên trục súng, cao hơn tâm ray 0,58. Dài 2,1, đo từ ảnh mẫu AK-47. SVD và RPK gọi lại với ray của chúng."""
    z=zr+.58;X=lambda a:xr+a
    tien([(X(-1.08),.16),(X(-1.06),.18),(X(-.86),.18),(X(-.84),.16),(X(-.8),.165),(X(-.66),.165),(X(-.6),.125)],'R_thep',10,z=z)   # thị kính
    tien([(X(-1.09),.13),(X(-1.08),.13)],'K',10,z=z)
    tien([(X(-.6),.125),(X(-.3),.125),(X(-.28),.15),(X(.3),.15),(X(.32),.125),(X(.62),.125)],'R_thep',10,z=z)
    tru((X(0),0,z+.1),(X(0),0,z+.27),.085,'R_thep',8);tru((X(0),0,z+.26),(X(0),0,z+.28),.06,'R_thep',8)   # núm chỉnh cao
    tru((X(-.08),-.1,z),(X(-.08),-.24,z),.085,'R_thep',8);tru((X(-.08),-.23,z),(X(-.08),-.25,z),.06,'R_thep',8)  # núm chỉnh ngang
    tien([(X(.62),.125),(X(.72),.155),(X(1.02),.155),(X(1.04),.14)],'R_thep',10,z=z);ong(X(1.0),X(1.06),.16,.12,'R_thep',10,z=z)
    tien([(X(1.02),.125),(X(1.035),.125)],'K3',10,z=z)
    for a in(-.3,.38):                                                                     # hai vòng kẹp và chân xuống ray
        ong(X(a-.06),X(a+.06),.155,.12,'R_thep',10,z=z)
        tam([(X(a-.07),z-.1),(X(a+.07),z-.1),(X(a+.06),zr+.06),(X(a-.06),zr+.06)],.08,'R_thep',.12,.012)
    o=moi(tam,[(X(-.45),zr+.08),(X(.48),zr+.08),(X(.48),zr-.08),(X(-.45),zr-.08)],.06,'R_thep',yr+.03,.012)
    khoet(o,moi(hop,X(-.33),zr,.16,.08,.2,'R_thep',yr+.03,0))
    hop(X(.15),zr-.02,.3,.08,.05,'R_thep',yr+.07,.01);tru((X(.3),yr+.07,zr),(X(.3),yr+.13,zr),.035,'R_thep',8)   # cần khóa ngàm
def de_ray(x=1.1):
    """Đế ray gắn hông cho kính dùng chung: kẹp ray hông bên trái, vắt qua nắp, mặt ray trên ở z = 0,6."""
    tam([(x-.45,.02),(x+.45,.02),(x+.45,.15),(x-.45,.15)],.05,'R_thep',.2,.01)
    tam([(x-.4,.12),(x+.4,.12),(x+.4,.55),(x-.4,.55)],.05,'R_thep',.22,.012)
    hop(x,.56,.9,.06,.48,'R_thep',.0,.012)
    for i in range(8): hop(x-.38+i*.108,.6,.055,.04,.2,'R_thep',0,0)
def kinh_rieng(ten):
    def f():
        bo('pk_kinh_'+ten)
        if ten=='pso': kinh_pso(1.0,.185,.08)
        else: de_ray();C.lap(ten,GAN['kinh'],mau='R_thep')
    return f
# ================= đầu nòng =================
def dau_dau_ruoi():
    """Đầu nòng liền đầu ruồi kèm bù giật xiên: thay khối đầu ruồi và ốc đầu nòng."""
    bo('pk_dau_dau_ruoi')
    if not BAY_MODE[0]: xoa_bo('dau_ruoi');xoa_bo('oc_nong')
    tien([(5.42,.12),(5.44,.145),(5.62,.145),(5.64,.13),(5.66,.145),(5.86,.145),(5.88,.12)],'R_thep',8)
    dau_ruoi(5.88,6.11)
    o=moi(tien,[(6.11,.09),(6.55,.09)],'R_thep',10);khoet(o,moi(hop,6.56,.09,.22,.14,.3,'R_thep',0,0,-35),moi(tien,[(6.3,.045),(6.7,.045)],'D',8))
    tien([(6.28,.046),(6.29,.046)],'D',8)
def dau_chung(ten):
    def f():
        bo('pk_dau_'+ten)
        if not BAY_MODE[0]: xoa_bo('oc_nong')
        C.lap(ten,GAN['dau'],mau='R_thep')
    return f

GAN={'kinh':(1.1,0,.6),'dau':(X_NONG,0,0,.068)}     # kinh: giữa mặt ray trên của đế de_ray; dau: tâm miệng nòng (đã tháo ốc)
PK=dict(bang=dict(go=bang_go,gap=bang_gap,ong=bang_ong),op=dict(go=op_go,nhua=op_nhua,ray=op_ray),dan=dict(thep=bang_thep,bakelit=bang_bakelit,trong=bang_trong),
        kinh={t:kinh_rieng(t) for t in('pso','cham_do_ong','holo')},dau=dict(dau_ruoi=dau_dau_ruoi,giam_thanh=dau_chung('giam_thanh'),ham_giat=dau_chung('ham_giat')))
BAY_MODE=[False]
def dung(ds):
    BAY_MODE[0]=sum(p.startswith('bang_') for p in ds)>1      # kiểu chụp so: mọi phụ kiện bày rời, thân giữ nguyên chi tiết gốc
    than_may();nong();dau_nong_goc()
    for p in ds:
        n,l=p.split('_',1);PK[n][l]()
TEN_KHAU='Khẩu 11: súng trường thân thép dập (AK-47)'
DAI=8.3
CAU_HINH={'mac_dinh':['bang_go','op_go','dan_thep'],
 'pso':['bang_go','op_go','dan_bakelit','kinh_pso','dau_dau_ruoi'],
 'gap':['bang_gap','op_nhua','dan_bakelit','kinh_cham_do_ong','dau_ham_giat'],
 'hien_dai':['bang_ong','op_ray','dan_trong','kinh_holo','dau_giam_thanh'],
 'tran':[]}
THAO=dict(nap=(0,0,.9),khoa_nong=(-.2,0,1.55),can_an_toan=(0,-.7,.3),co=(0,0,-.75),lay_bang=(.3,0,-.9),tay_cam=(-.25,0,-1.0),
          ong_trich_khi=(0,0,1.0),que_thong=(.4,0,-.75),dau_ruoi=(1.0,0,.3),oc_nong=(1.5,0,0),bang=(-1.6,0,0),op=(0,0,-.95),dan=(.3,0,-1.4),kinh=(0,0,1.4),dau=(1.5,0,0))
MO=dict(khoa_nong=(-1.0,0,0),nap=(-.3,0,.45),dan=(.25,0,-.9))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 15,2 độ, gần như chiếu song song. Mốc a: tâm miệng nòng; b: điểm trục nòng ở mặt sau thân máy.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=15.2,xa=100.0,nhin=(3.15,0,0),a=(X_NONG,0,0),b=(0,0,0),pa=(988.5,454.5),pb=(498,354),luoi=(-.2,6.4,-1.0,.6),
             den=((2.5,0,-.5),9.5),vung_than=(480,312,1000,480))
# Phụ kiện bày rời trong ảnh mẫu: một điểm trên phụ kiện (tọa độ lắp) và điểm ảnh tương ứng.
NEO={'bang_go':((0,-.16,.12),(297,147)),'bang_gap':((0,-.12,.24),(285,285)),'bang_ong':((0,0,.02),(234,425)),
     'op_go':((X_DAI,0,0),(1040,197)),'op_nhua':((X_DAI,0,0),(1003,262)),'op_ray':((X_DAI,0,.155),(1020,330)),
     'dan_thep':((1.57,-.12,-.08),(286,515)),'dan_bakelit':((1.57,-.12,-.08),(377,540)),'dan_trong':((1.57,-.12,-.08),(504,565)),
     'kinh_pso':((2.06,0,.66),(688,160)),'kinh_cham_do_ong':((1.1,0,.6),(465,180)),'kinh_holo':((1.1,0,.6),(745,228)),
     'dau_dau_ruoi':((6.55,0,0),(1239,373)),'dau_giam_thanh':((X_NONG,0,0),(1095,404)),'dau_ham_giat':((X_NONG,0,0),(1055,466))}
BAY=NEO

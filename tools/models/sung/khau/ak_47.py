"""Khẩu số 11, tên làm việc AK-47: súng trường thân thép dập, báng và ốp gỗ, băng đạn cong. Chiều dài thân (không báng) 630 mm.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/11-ak-47.png) bằng lưới (do/luoi.py); không thuộc khung.
x = 0 ở mặt sau thân máy (chỗ báng gắn vào), z = 0 là trục nòng, nòng hướng +X, bên phải súng là -Y. 1 = 100 mm.
Chiều dài đặt cỡ: thân máy tới đầu nòng 630 mm, theo súng thật cùng loại. Bề dày ngang (trục Y) là số ước theo súng thật, một ảnh không cho số đó.
Chất: R_thep thép dập thân, nòng, khóa (màu riêng, mặt hông khớp ảnh mẫu hơn S); P thép sáng bệ khóa nòng; G gỗ báng, ốp; N nhựa; D đen lòng lỗ; K3 kính; R_bakelit nhựa bakelit nâu đỏ (băng đạn thứ hai, tay cầm).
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

VAT_LIEU_RIENG={'R_bakelit':dict(ten='Red Bakelite',kieu='nhua',mau='955034'),'R_thep':dict(ten='Stamped Steel',kieu='thep',mau='66686E')}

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
X_DAI=4.3         # đai giữ ốp trước (mặt sau)
X_OP=3.12         # mặt trước đai giữ ốp sau
X_NONG=6.29       # miệng nòng
def nap_cat(zt,w,zb=.17,n=6):
    """Mặt cắt nắp che bụi: hai vách đứng, đỉnh tròn bán kính w (như ảnh mẫu)."""
    zs=zt-w;cung=[(w*math.cos(math.pi*i/n),zs+w*math.sin(math.pi*i/n)) for i in range(n+1)]
    return [(-w,zb)]+[(-y,z) for y,z in cung]+[(w,zb)]
def dinh(x,z,y,r):
    """Đinh tán dập: mũ sáu cạnh thấp hai bên thân (nhẹ hơn oc của kit)."""
    for q in(-1,1): tru((x,q*(y-.02),z),(x,q*(y+.012),z),r,'R_thep',6)
# ================= thân =================
def than_may():
    bo('than_may')
    T=[(0,S(.2,-.25,.16,.1)),(2.6,S(.2,-.25,.16,.1)),(2.74,S(.2,-.12,.16,.1)),(2.97,S(.2,-.12,.155,.1))]
    o=moi(than,T,'R_thep')
    khoet(o,moi(hop,1.87,-.22,.64,.36,.27,'R_thep',0,0),                       # giếng băng đạn rỗng thật
            moi(hop,1.83,.13,.7,.16,.1,'R_thep',-.17,0),                       # cửa thoát vỏ bên phải
            moi(hop,1.73,-.12,.2,.05,.04,'R_thep',-.165,0),                    # rãnh dập trên giếng băng
            moi(hop,.42,.14,.52,.03,.03,'R_thep',-.165,0),                     # rãnh dập dọc đuôi thân
            moi(hop,2.85,.2,.24,.12,.36,'R_thep',0,0))                         # chỗ khối thước ngắm ngồi xuống
    tam([(0,.2),(0,.33),(.05,.36),(.2,.36),(.2,.2)],.32,'R_thep',0,.015)       # khối đuôi cao hơn vách, ôm đuôi nắp
    hop(1.15,.08,1.0,.11,.03,'R_thep',.17,.008)                                # ray gắn hông bên trái
    hop(1.7,.0,2.0,.018,.012,'R_thep',-.163,0)                                 # gờ dập dọc hông
    for x in(.25,.95,1.42): dinh(x,.05,.16,.022)
    for x,z in((2.58,.06),(2.58,-.07),(2.8,.0),(.62,-.17),(1.12,-.17),(2.25,-.17)): dinh(x,z,.16,.018)
    # khối thước ngắm: thân thấp phía sau, gò cao phía trước giữ đuôi ống trích khí
    tam([(2.24,.2),(2.24,.36),(2.4,.42),(2.62,.44),(2.7,.45),(2.92,.44),(2.97,.41),(2.97,.2)],.26,'R_thep',0,.02)
    tam([(2.26,.38),(2.27,.47),(2.36,.53),(2.66,.5),(2.68,.45)],.12,'R_thep',0,.012)                # lá thước ngắm
    hop(2.46,.52,.1,.08,.22,'R_thep',0,.012);hop(2.46,.565,.05,.03,.1,'R_thep',0,.006)                   # con trượt
    tam([(2.78,.2),(2.82,.4),(2.96,.37),(2.93,.2)],.035,'R_thep',-.145,.008)                       # cần khóa ống trích khí
    tru((2.86,-.13,ZK),(2.86,-.17,ZK),.045,'R_thep',8)
    # vòng cò
    dai([(.69,-.24),(.69,-.53),(.77,-.61),(1.3,-.56),(1.38,-.47),(1.38,-.24)],.05,.12,'R_thep',0,False,.01)
    tien([(3.04,.11),(3.06,.135),(3.12,.135),(3.13,.11)],'R_thep',12)                                # đai giữ ốp sau
    tien([(2.96,.1),(2.97,.118),(3.06,.118),(3.08,.095)],'R_thep',12,z=ZK)                           # khâu đuôi ống trích khí
    bo('nap')
    tr=[(.05,nap_cat(.3,.13)),(.22,nap_cat(.41,.16)),(2.18,nap_cat(.43,.16)),(2.26,nap_cat(.42,.155))]
    than(tr,'R_thep')
    for x in(.78,1.56): than([(x,no(nap_cat(.43,.16),.009)),(x+.05,no(nap_cat(.43,.16),.009))],'R_thep')   # gân dập ngang
    tru((.06,0,.25),(-.03,0,.25),.04,'R_thep',8)                                                 # nút lò xo đẩy về
    bo('khoa_nong')
    hop(1.85,.16,.7,.18,.2,'P',0,.01)
    tam([(2.1,.08),(2.22,.08),(2.24,.16),(2.12,.17)],.16,'R_thep',-.17,.01)                    # tay kéo khóa nòng
    bo('can_an_toan')
    tam([(.55,.11),(.66,.14),(1.38,.17),(1.47,.15),(1.5,-.02),(1.43,-.03),(1.38,.06),(.7,.0),(.55,.0)],.025,'R_thep',-.175,.008)
    tru((.6,-.16,.06),(.6,-.2,.06),.075,'R_thep',10);tru((.6,-.19,.06),(.6,-.21,.06),.035,'R_thep',8)
    bo('co')
    tam([(.82,-.24),(.9,-.24),(.92,-.33),(.9,-.43),(.96,-.51),(.92,-.53),(.84,-.45),(.83,-.33)],.06,'R_thep',0,.008)
    bo('lay_bang')
    tam([(1.33,-.22),(1.44,-.22),(1.44,-.32),(1.4,-.58),(1.34,-.64),(1.29,-.6),(1.33,-.32)],.12,'R_thep',0,.012)
    bo('tay_cam')     # không có trong ảnh mẫu: dáng theo súng thật
    tam([(.66,-.24),(.63,-.4),(.5,-.75),(.38,-1.06),(.3,-1.13),(.02,-1.13),(-.04,-1.07),(.04,-.82),(.16,-.5),(.27,-.24)],.27,'R_bakelit',0,.05)
    for q in(-1,1): tam([(.55,-.42),(.43,-.8),(.2,-.8),(.3,-.42)],.02,'R_bakelit',q*.135,.006)
    tru((.33,0,-.24),(.33,0,-.3),.06,'R_thep',8)
def nong():
    bo('nong')
    tien([(2.95,.12),(3.14,.12),(3.16,.082),(4.75,.082),(4.76,.075),(6.12,.072),(6.13,.068),(X_NONG,.068)],'R_thep',12)
    tien([(X_NONG-.004,.04),(X_NONG+.002,.04)],'D',8)
    for z in(0,ZK): tien([(X_DAI,.115),(X_DAI+.015,.135),(X_DAI+.1,.135),(X_DAI+.115,.115)],'R_thep',10,z=z)   # đai giữ ốp trước: hai vòng
    tam([(X_DAI+.01,0),(X_DAI+.01,ZK),(X_DAI+.105,ZK),(X_DAI+.105,0)],.14,'R_thep',0,.01)
    tien([(4.6,.1),(4.62,.118),(4.98,.118),(5.0,.105)],'R_thep',12,z=ZK)                              # buồng khí
    tam([(4.75,0),(4.75,ZK-.02),(4.9,ZK+.04),(5.0,ZK+.02),(5.27,.07),(5.27,0)],.17,'R_thep',0,.025)    # cầu dốc xuống nòng
    tien([(4.74,.1),(4.76,.115),(5.22,.115),(5.24,.125),(5.31,.125),(5.32,.1)],'R_thep',12)  # ống ôm nòng của khối trích khí
    tam([(4.88,-.06),(4.88,-.17),(5.03,-.17),(5.05,-.06)],.08,'R_thep',0,.01)                         # tai giữ que thông
    bo('ong_trich_khi')
    tien([(2.94,.09),(3.6,.09),(3.62,.085),(X_DAI+.11,.085),(X_DAI+.12,.072),(4.62,.072)],'R_thep',12,z=ZK)
    hop(4.5,ZK,.16,.05,.16,'D',0,0)
    bo('que_thong')
    tru((X_OP,0,-.14),(5.98,0,-.14),.022,'R_thep',6);tien([(5.98,.03),(6.04,.03)],'R_thep',6,z=-.14)
def dau_ruoi(x0=5.88,x1=6.11):
    """Khối đầu ruồi: ống ôm nòng, tháp thang có hai tai che và lỗ ngang, tai lưỡi lê nhỏ."""
    tien([(x0-.04,.1),(x0-.03,.118),(x1-.01,.118),(x1,.1)],'R_thep',12)
    o=moi(tam,[(x0+.02,.08),(x0+.08,.3),(x0+.12,.5),(x0+.14,.54),(x1-.01,.54),(x1,.5),(x1,.08)],.17,'R_thep',0,.02)
    khoet(o,moi(hop,x0+.165,.29,.08,.1,.4,'R_thep',0,0),moi(hop,x0+.17,.52,.06,.08,.07,'R_thep',0,0))
    tam([(x0+.15,.36),(x0+.155,.5),(x0+.19,.5),(x0+.19,.36)],.03,'R_thep',0,.006)                  # cọc ngắm giữa hai tai
    tam([(x0+.0,-.08),(x0+.03,-.17),(x1-.02,-.16),(x1,-.08)],.07,'R_thep',0,.012)                  # tai lưỡi lê, giữ đầu que thông
def dau_nong_goc():
    bo('dau_ruoi');dau_ruoi()
    bo('oc_nong');tien([(6.12,.075),(6.14,.088),(X_NONG,.088)],'R_thep',12);tien([(X_NONG-.003,.05),(X_NONG+.003,.05)],'D',8)

# ================= báng =================
def bang_go():
    bo('pk_bang_go')
    tr=[(-1.93,S(.1,-.69,.21)),(-1.8,S(.13,-.69,.21)),(-1.5,S(.14,-.63,.2)),(-1.0,S(.14,-.52,.19)),(-.64,S(.14,-.43,.175)),
        (-.46,S(.07,-.37,.15)),(-.2,S(.07,-.29,.14)),(0,S(.1,-.25,.145))]
    than(tr,'G')
    s=tr[0][1];than([(-1.99,no(s,-.01)),(-1.97,no(s,.006)),(-1.93,no(s,.006))],'R_thep')        # đế báng thép
    tam([(0,.1),(0,-.2),(.22,-.2),(.22,.1)],.24,'G',0,.012);tam([(.22,.02),(.22,-.21),(.3,-.21),(.3,.02)],.2,'G',0,.012)
    o=moi(tam,[(.3,-.02),(.3,-.22),(.54,-.22),(.54,-.02)],.2,'G',0,.012);khoet(o,moi(tru,(.49,0,-.12),(.6,0,-.12),.045,'D',8))
    vong(-1.29,-.6,.06,.14,.014)
def bang_gap():
    bo('pk_bang_gap')
    o=moi(tam,[(-.4,.26),(0,.26),(0,-.14),(-.32,-.14),(-.4,-.06)],.26,'R_thep',0,.025);khoet(o,moi(hop,-.07,.06,.09,.24,.32,'R_thep',0,0))
    tru((-.25,-.13,.04),(-.25,-.18,.04),.1,'R_thep',12);tru((-.25,-.17,.04),(-.25,-.2,.04),.065,'R_thep',12)   # chốt gấp
    for q in(-1,1):
        dai([(-.34,.2),(-1.55,.18),(-1.72,.27)],.075,.035,'R_thep',q*.075,False,.006)                # thanh trên, gập lên ở đuôi
        dai([(-.34,-.03),(-1.72,-.05)],.075,.035,'R_thep',q*.075,False,.006)
        for x in(-.8,-1.3): hop(x,.19,.3,.02,.02,'D',q*.093,0)                                  # khe trên thanh
    for x in(-.75,-1.25): tru((x,-.1,-.04),(x,.1,-.04),.02,'R_thep',6)
    dai([(-1.72,.29),(-1.76,-.05),(-1.84,-.45),(-1.95,-.68),(-2.08,-.68),(-2.12,-.35),(-2.1,.0),(-2.06,.14)],.08,.16,'R_thep',0,False,.015)   # đế vai cong
def bang_ong():
    bo('pk_bang_ong');z=.02
    tien([(-.02,.15),(0,.15),(.02,.13)],'R_thep',16,z=z);ong(-.12,-.02,.15,.11,'R_thep',16,z=z)       # vòng đầu ống
    tien([(-.12,.12),(-1.78,.12)],'R_thep',16,z=z)
    tr=[(-2.3,S(.26,-.16,.19,.12)),(-1.7,S(.24,-.14,.19,.12)),(-1.1,S(.2,-.08,.17,.12)),(-.98,S(.18,-.06,.15,.12))]
    o=moi(than,tr,'N');khoet(o,*[moi(hop,x,.13,.25,.035,.45,'D',0,0) for x in(-2.05,-1.4)])
    tam([(-2.4,.3),(-2.26,.3),(-2.2,-.8),(-2.3,-.84),(-2.42,-.72)],.32,'N',0,.03)            # đệm vai
    o=moi(tam,[(-2.24,-.1),(-1.35,-.1),(-1.45,-.2),(-2.18,-.76)],.22,'N',0,.02);khoet(o,moi(tam,[(-2.1,-.2),(-1.62,-.2),(-2.08,-.56)],.4,'N',0,0))
    hop(-1.75,-.2,.25,.04,.25,'N',0,.008,-12)

# ================= ốp lót tay =================
def _op_tren(x0,x1,m):
    """Ốp trên: ống rỗng ôm ống trích khí, hở một khe dưới."""
    o=moi(tien,[(x0,.15),(x0+.05,.165),(x1-.04,.165),(x1,.15)],m,12,z=ZK);khoet(o,moi(tien,[(x0-.1,.105),(x1+.1,.105)],m,12,z=ZK),moi(hop,(x0+x1)/2,ZK-.15,x1-x0+.3,.12,.03,m,0,0))
def _mui(x1,zb=-.17,w=.18):
    """Vành thép chữ U ở đầu ốp dưới (như ảnh mẫu), để hở lòng ốp."""
    than([(x1-.06,u_cat(.12,zb-.012,w+.012,.11,-.1)),(x1,u_cat(.12,zb-.012,w+.012,.11,-.1))],'R_thep')
def op_go():
    bo('pk_op_go');x0,x1=X_OP,X_DAI;L=x1-x0
    T=[(x0,u_cat(.21,-.2,.2,.11,-.1)),(x0+.32*L,u_cat(.21,-.2,.2,.11,-.1)),(x0+.38*L,u_cat(.12,-.2,.19,.11,-.1)),(x1-.06,u_cat(.12,-.17,.18,.11,-.1))]
    than(T,'G')
    for q in(-1,1): tam([(x0+.32*L,-.03),(x0+.42*L,-.12),(x1-.2,-.12),(x1-.2,-.03)],.02,'G2',q*.19,.006)   # hõm cầm hai bên
    _op_tren(x0+.3*L,x1-.06,'G')
    for x in(x0+.3*L,): tien([(x,.168),(x+.05,.168)],'R_thep',12,z=ZK)
    for t in(.5,.78): hop(x0+t*L,ZK-.01,.18,.04,.36,'D',0,0)                                    # khe thoát nhiệt
    _mui(x1)
def op_nhua():
    bo('pk_op_nhua');x0,x1=X_OP,X_DAI;L=x1-x0
    T=[(x0,u_cat(.21,-.21,.21,.11,-.1)),(x0+.3*L,u_cat(.21,-.21,.21,.11,-.1)),(x0+.36*L,u_cat(.12,-.21,.21,.11,-.1)),(x1-.06,u_cat(.12,-.18,.2,.11,-.1))]
    than(T,'N')
    for q in(-1,1):
        for i in range(5): hop(x0+.33*L,.12-i*.055,.62*L,.02,.02,'D',q*.208,0)                 # khe dọc
        for i in range(4): hop(x1-.32+i*.06,-.07,.025,.13,.02,'D',q*.198,0)
    _op_tren(x0+.28*L,x1-.06,'N');_mui(x1,-.18,.2)
def op_ray():
    bo('pk_op_ray');x0,x1=X_OP,X_DAI;zc=.155;w=.215
    o=moi(than,[(x0,S(zc+w,zc-w-.02,w,.18,.55,.55)),(x1,S(zc+w,zc-w-.02,w,.18,.55,.55))],'R_thep')
    khoet(o,*[moi(tru,(x0+.17+i*.168,-.4,zc+.07),(x0+.17+i*.168,.4,zc+.07),.062,'D',6) for i in range(6)],moi(tien,[(x0-.1,.15),(x1+.1,.15)],'R_thep',8,z=zc))
    for a in(0,90,180,270):
        k0=len(bo_nay());hop((x0+x1)/2,w+.015,x1-x0,.03,.15,'R_thep',0,0)
        for i in range(8): hop(x0+.1+i*.14,w+.045,.075,.045,.2,'R_thep',0,0)
        R=Matrix.Translation((0,0,zc))@Matrix.Rotation(math.radians(a),4,'X')@Matrix.Translation((0,0,-zc))
        for q in bo_nay()[k0:]: q.data.transform(R)

# ================= băng đạn =================
SAU=[(1.57,-.08),(1.59,-.42),(1.68,-.75),(1.85,-1.07),(2.08,-1.37),(2.22,-1.5)]
TRUOC=[(2.17,-.08),(2.21,-.42),(2.35,-.73),(2.57,-1.02),(2.82,-1.27),(2.95,-1.38)]
def _bang(m,thep):
    tam(TRUOC+SAU[::-1],.25,m,0,.015)
    tam([(2.1,-.08),(2.24,-.08),(2.24,-.13),(2.17,-.15)],.12,m,0,.008)                    # vấu trước
    hop(1.6,-.16,.1,.08,.27,m,0,.01)                                                       # gờ sau cho lẫy giữ
    tam([(1.62,-.02),(2.12,-.02),(2.1,-.08),(1.64,-.08)],.2,m,0,.008)                     # môi tiếp đạn
    q=lambda t,i:(SAU[i][0]+(TRUOC[i][0]-SAU[i][0])*t,SAU[i][1]+(TRUOC[i][1]-SAU[i][1])*t)
    if thep:
        for t in(.22,.42,.62): dai([q(t,i) for i in range(1,6)][:-1],.035,.262,m,0,False,.004)   # ba gân dập dọc
        dai([q(.08,4),q(.92,4)],.035,.262,m,0,False,.004)                                   # gân ngang gần đáy
    else:
        dai([q(.86,i) for i in range(0,5)],.035,.262,m,0,False,.004)                         # gờ dọc sau lưng băng
        for i in range(3): tru((2.1+i*.05,-.14,-.3-i*.25),(2.1+i*.05,.14,-.3-i*.25),.012,'D',6)
def bang_thep(): bo('pk_dan_thep');_bang('R_thep',True)
def bang_bakelit(): bo('pk_dan_bakelit');_bang('R_bakelit',False)
def bang_trong():
    bo('pk_dan_trong');zc,r=-.86,.55       # đỉnh trống ngay dưới đáy thân, cổ ngắn
    tam([(1.6,-.08),(2.14,-.08),(2.18,-.28),(2.22,-.4),(1.54,-.4),(1.57,-.28)],.25,'N',0,.015);tam([(2.1,-.08),(2.24,-.08),(2.24,-.13),(2.17,-.15)],.12,'N',0,.008)
    tien([(1.56,r-.04),(1.6,r),(2.18,r),(2.22,r-.05),(2.24,.2)],'N',14,z=zc)
    tien([(1.82,r+.004),(1.84,r+.004)],'D',14,z=zc)
    tien([(2.24,.16),(2.3,.11)],'N',10,z=zc);ong(2.2,2.24,.4,.34,'N',14,z=zc)
    hop(2.235,zc+.36,.03,.14,.3,'N',0,.008)                                             # chốt khóa trên mặt trống, góc trên
    for i in range(3): hop(2.252,zc+.32+i*.04,.006,.015,.24,'D',0,0)

# ================= kính =================
def kinh_pso(xr,yr,zr,m='S'):
    """Kính gắn hông kiểu PSO. xr: giữa ray hông theo trục X, yr: mặt ngoài ray (bên trái là +), zr: tâm ray.
    Ống kính đặt trên trục súng, cao hơn tâm ray 0,52 (trên AK đáy ống vừa qua nắp che bụi). Dài 2,1, đo từ ảnh mẫu AK-47. SVD và RPK gọi lại với ray của chúng."""
    z=zr+.52;X=lambda a:xr+a
    tien([(X(-1.08),.17),(X(-1.06),.19),(X(-.84),.19),(X(-.8),.175),(X(-.7),.175),(X(-.6),.125)],m,10,z=z)   # thị kính, mắt cao su
    tien([(X(-1.09),.14),(X(-1.08),.14)],'K',10,z=z)
    tien([(X(-.6),.125),(X(-.32),.125),(X(-.3),.16),(X(.32),.16),(X(.34),.125),(X(.62),.125)],m,10,z=z)
    tam([(X(-.14),z+.12),(X(.14),z+.12),(X(.14),z+.17),(X(-.14),z+.17)],.24,m,0,0)                 # đế núm trên
    tru((X(0),0,z+.16),(X(0),0,z+.24),.09,m,10);tru((X(0),0,z+.23),(X(0),0,z+.255),.065,m,8)         # núm chỉnh cao
    tru((X(-.08),-.12,z),(X(-.08),-.25,z),.09,m,10);tru((X(-.08),-.24,z),(X(-.08),-.26,z),.06,m,8)  # núm chỉnh ngang
    tien([(X(.62),.125),(X(.72),.155),(X(1.0),.155),(X(1.02),.145)],m,10,z=z);ong(X(.99),X(1.06),.165,.125,m,10,z=z)
    tien([(X(1.02),.13),(X(1.035),.13)],'K3',10,z=z)
    for a in(-.3,.38):                                                                     # hai vòng kẹp và chân to xuống ray
        ong(X(a-.07),X(a+.07),.16,.12,m,10,z=z)
        tam([(X(a-.08),z-.12),(X(a+.08),z-.12),(X(a+.07),zr+.07),(X(a-.07),zr+.07)],.14,m,.1,0)
        tru((X(a),.17,z-.2),(X(a),.2,z-.2),.06,m,6)
    o=moi(tam,[(X(-.48),zr+.09),(X(.5),zr+.09),(X(.5),zr-.09),(X(-.48),zr-.09)],.08,m,yr+.04,.015)
    khoet(o,moi(hop,X(-.33),zr,.18,.09,.2,m,yr+.04,0))
    hop(X(.18),zr-.02,.34,.1,.06,m,yr+.1,0);tru((X(.33),yr+.1,zr),(X(.33),yr+.16,zr),.04,m,6)   # cần khóa ngàm
def de_ray(x=1.1):
    """Đế ray gắn hông cho kính dùng chung: một tấm kẹp ray hông bên trái, vắt lên thành ray nằm sát trên nắp, giữa răng ở z = 0,5."""
    tam([(x-.4,.0),(x+.4,.0),(x+.4,.2),(x+.3,.47),(x-.3,.47),(x-.4,.2)],.05,'R_thep',.205,.01)
    hop(x,.465,.8,.05,.4,'R_thep',.04,.01)
    for i in range(6): hop(x-.32+i*.128,.5,.06,.03,.2,'R_thep',0,0)
def kinh_rieng(ten):
    def f():
        bo('pk_kinh_'+ten)
        if ten=='pso': kinh_pso(1.0,.185,.08,'R_thep')
        else:
            if not BAY_MODE[0]: de_ray()
            C.lap(ten,GAN['kinh'],mau='R_thep')
    return f
# ================= đầu nòng =================
def dau_dau_ruoi():
    """Đầu nòng liền đầu ruồi kèm bù giật xiên: thay khối đầu ruồi và ốc đầu nòng."""
    bo('pk_dau_dau_ruoi')
    if not BAY_MODE[0]: xoa_bo('dau_ruoi');xoa_bo('oc_nong')
    tien([(5.42,.13),(5.44,.15),(5.56,.15),(5.58,.135),(5.6,.155),(5.7,.155),(5.72,.1),(5.84,.1)],'R_thep',10)   # ống sau có bậc, cổ thắt
    dau_ruoi(5.9,6.12)
    o=moi(tien,[(6.12,.095),(6.55,.095)],'R_thep',10);khoet(o,moi(hop,6.56,.1,.24,.14,.3,'R_thep',0,0,-35),moi(tien,[(6.3,.05),(6.7,.05)],'D',8))
    tien([(6.28,.05),(6.29,.05)],'D',8)
def dau_chung(ten):
    def f():
        bo('pk_dau_'+ten)
        if not BAY_MODE[0]: xoa_bo('oc_nong')
        C.lap(ten,GAN['dau'],mau='R_thep')
    return f

GAN={'kinh':(1.1,0,.5),'dau':(X_NONG,0,0,.068)}     # kinh: giữa mặt ray trên của đế de_ray; dau: tâm miệng nòng (đã tháo ốc)
PK=dict(bang=dict(go=bang_go,gap=bang_gap,ong=bang_ong),op=dict(go=op_go,nhua=op_nhua,ray=op_ray),dan=dict(thep=bang_thep,bakelit=bang_bakelit,trong=bang_trong),
        kinh={t:kinh_rieng(t) for t in('pso','cham_do_ong','holo')},dau=dict(dau_ruoi=dau_dau_ruoi,giam_thanh=dau_chung('giam_thanh'),ham_giat=dau_chung('ham_giat')))
BAY_MODE=[False]
def dung(ds):
    BAY_MODE[0]=sum(p.startswith('bang_') for p in ds)>1      # kiểu chụp so: mọi phụ kiện bày rời, thân giữ nguyên chi tiết gốc
    than_may();nong();dau_nong_goc()
    for p in ds:
        n,l=p.split('_',1);PK[n][l]()
    if not BAY_MODE[0] and any(p in ds for p in('op_nhua','op_ray')):          # ốp nhựa, ốp ray đi với tay cầm nhựa đen
        for o in PARTS['tay_cam']: o['chat']='N'
TEN_KHAU='Khẩu 11: súng trường thân thép dập (AK-47)'
DAI=8.3
CAU_HINH={'mac_dinh':['bang_go','op_go','dan_thep'],
 'pso':['bang_go','op_go','dan_bakelit','kinh_pso','dau_dau_ruoi'],
 'gap':['bang_gap','op_nhua','dan_thep','kinh_cham_do_ong','dau_ham_giat'],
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
     'kinh_pso':((2.06,0,.60),(688,160)),'kinh_cham_do_ong':((1.1,0,.5),(465,180)),'kinh_holo':((1.1,0,.5),(745,228)),
     'dau_dau_ruoi':((6.55,0,0),(1239,373)),'dau_giam_thanh':((X_NONG,0,0),(1095,404)),'dau_ham_giat':((X_NONG,0,0),(1055,466))}
BAY=NEO

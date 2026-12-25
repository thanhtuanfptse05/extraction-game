"""Khẩu 14, súng trường hiện đại dạng khối (tên làm việc SCAR-L; tên trong game đặt sau).
Dáng và số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY (thiet-ke-2/sung/20-khau/anh-mau/14-scar-l.png) bằng lưới và quét bóng dáng
qua máy ảnh ANH_MAU (lệch 33 độ, chúc 22,3 độ, gần như chiếu song song). Không lấy từ khẩu nào khác.
Cỡ: từ đuôi báng gập (kéo dài) tới miệng chụp lửa 889 mm, như súng thật cùng loại (nòng 14 inch).
x = 0 ở mặt sau đế báng; miệng chụp lửa ở x = 8,89; z = 0 là trục nòng; bên phải súng là -Y.
Chất: R_cat nhựa màu cát (thân dưới, tay cầm, báng, ốp, băng đạn), R_cat_nhom nhôm màu cát (thân trên), N nhựa đen (báng gập,
ray, thước ngắm), S thép (nòng, chụp lửa), P thép sáng (khóa nòng), D đen lòng khe.
Bộ phận gốc: than_tren, than_duoi, tay_cam, khoa_nong, tay_keo, co, khoa_an_toan, nong, chup_lua, thuoc_ngam, dau_ruoi.
Phụ kiện pk_<chỗ gắn>_<loại>: báng (gap = báng đen đi kèm thân trong ảnh, ung, rut, pdw), ốp (lien = phần trước thân trên
đi kèm thân trong ảnh, mlok, ray, ngan), băng đạn (30 nhựa cát, thep, trong = băng trống).
Kính, giảm thanh, đầu nòng khác: luồng "Thiết kế súng" dựng bộ dùng chung; ở đây chỉ khai GAN.
Tay cầm đứng, tay cầm chéo (UNDERBARREL): không làm, chủ dự án bỏ ngày 25/12/2026.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục Y) là số ước theo súng thật, không đọc được từ một ảnh ba phần tư.
- Báng gập sang phải được dựng thành cấu hình riêng (gap_bang) vì kiểu chụp "mo" chỉ có tịnh tiến và xoay quanh trục nòng.
- Thước ngắm và đầu ruồi gập: chưa có trục gập, chỉ dựng ở thế dựng đứng.
- Đã soi từng bộ phận cạnh ảnh mẫu ở cỡ lớn và sửa (thước ngắm, đầu ruồi, khối trích khí, tay kéo, tấm che, ray đen, rãnh M-LOK,
  tay cầm, bản lề báng). Còn kém ảnh mẫu: băng nhựa cát chưa có vân ô (chỉ ba gân và khe nhìn đạn); vân nhám tay cầm, nút nhả băng,
  ký hiệu chọn chế độ bắn không dựng; ốc trên ray đen không dựng; tay cầm hơi dày hơn ảnh mẫu theo chiều trước sau.
- Ba ốp thay dài 2,25 / 2,93 / 3,13 (đo từ ảnh, phụ kiện bày rời): ốp dài trùm qua khối trích khí; đầu ruồi giữ nguyên chỗ, ngồi trên ray của ốp.
- Kiểu "so" chỉ chụp thân (cấu hình than); phụ kiện chưa khai BAY nên chưa chồng bóng dáng từng phụ kiện.
- Tam giác: thân 3.322; lắp mặc định 4.796 (thân + báng + ốp + băng); lắp đủ tới 5.590 (kính lăng kính dùng chung 1.036 tam giác, không thuộc tệp này).
"""
from kit import *
import math
import phu_kien_chung as C
TEN_KHAU='Súng trường dạng khối, thân cát (SCAR-L)'
DAI=8.9
VAT_LIEU_RIENG={'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='84705A'),
                'R_cat_nhom':dict(ten='Tan Anodized Aluminium',kieu='nhua',mau='7E725A'),
                'R_den':dict(ten='Black Polymer, light',kieu='nhua',mau='3D4042'),
                'R_thep':dict(ten='Grey Barrel Steel',kieu='thep',mau='6E7073')}
# ---------------- thân ----------------
RAY_Z=(.38,.44,.5)          # đáy ray, đáy răng, đỉnh răng
def ray(x0,x1,z=RAY_Z,w=.105,m='R_cat_nhom',buoc=.1):
    """Ray trên: đế và răng ngang, dựng vào bộ phận đang mở."""
    hop((x0+x1)/2,(z[0]+z[1])/2,x1-x0,z[1]-z[0],2*w,m,0,.008)
    for k in range(-40,80):           # răng theo một bước chung cho mọi đoạn ray, để hai đoạn nối liền
        x=2.76+k*buoc
        if x0<=x<x1 and x>2.68 and x<6.69: hop(x,(z[1]+z[2])/2,.055,z[2]-z[1],2*w,m,0,0)
def mc_tren(zt,zb):
    return mc2(zt,zb,.2,(.275,zt-.08),(.285,zb+.06),.25)
def than_sung():
    bo('than_tren')
    o=moi(than,[(2.06,mc_tren(.36,-.1)),(2.12,mc_tren(.38,-.11)),(4.47,mc_tren(.38,-.11))],'R_cat_nhom')
    khoet(o,moi(hop,3.75,.01,.8,.15,.12,'R_cat_nhom',-.29,0),                        # cửa thoát vỏ, bên phải
            moi(hop,3.96,.3,1.1,.035,.06,'R_cat_nhom',-.29,0))                       # rãnh tay kéo
    hop(3.96,.3,1.08,.03,.02,'D',-.262,0);hop(3.75,.01,.78,.14,.02,'R_den',-.235,0)
    ray(2.7,4.47)
    hop(2.36,.41,.56,.06,.3,'R_cat_nhom',0,.01)                                         # bệ thước ngắm sau
    for x in(2.16,2.3): oc(x,.03,.285,.035,'R_den')
    tam([(4.3,.03),(4.72,.03),(4.8,-.03),(4.74,-.11),(4.3,-.11)],.05,'R_den',-.29,.015);oc(4.44,-.04,.315,.02,'R_den');oc(4.62,-.04,.315,.02,'R_den')        # tấm che bên phải trước cửa thoát vỏ
    hop(3.18,-.02,.3,.07,.04,'N',-.29,.01,-14);oc(3.07,.0,.3,.022,'N')              # lẫy giữ khóa nòng
    bo('khoa_nong')
    tien([(2.2,.1),(2.22,.115),(4.3,.115),(4.32,.1)],'P',8,z=-.02)
    hop(3.8,-.02,.28,.07,.05,'S',-.12,.006)
    bo('tay_keo')
    hop(4.98,.26,.14,.06,.03,'R_den',-.285,.006);tru((4.98,-.29,.26),(4.92,-.47,.27),.045,'R_den',8);tru((4.925,-.46,.27),(4.915,-.49,.27),.052,'R_den',8)
    bo('than_duoi')
    o=moi(tam,[(2.08,-.08),(2.08,-.5),(2.17,-.6),(2.4,-.68),(2.9,-.7),(2.92,-.8),(2.97,-.8),(3.42,-.7),(3.42,-1.01),(4.26,-.85),(4.32,-.76),(4.32,-.34),(4.34,-.08)],.48,'R_cat',0,.03)
    khoet(o,moi(hop,3.82,-.9,.64,1.2,.36,'R_cat',0,0))                                    # giếng đạn rỗng thật
    dai([(3.42,-.9),(4.26,-.75),(4.32,-.68)],.06,.52,'R_cat',0,False,.012)               # loe miệng giếng đạn
    dai([(2.95,-.7),(2.97,-.95),(3.04,-1.0),(3.43,-1.0)],.065,.2,'R_cat',0,False,.01)  # vòng cò
    tam([(3.18,-.33),(3.6,-.33),(3.62,-.6),(3.2,-.6)],.5,'R_cat',0,.02)                  # ốp nút nhả băng
    tam([(1.98,-.08),(2.1,-.08),(2.1,-.5),(1.98,-.5)],.44,'R_cat',0,.02)
    oc(4.16,-.27,.24,.03,'R_cat');oc(2.18,-.36,.24,.025,'R_cat')
    bo('co')
    dai([(3.05,-.64),(3.07,-.76),(3.12,-.86),(3.18,-.9)],.065,.07,'R_den');hop(3.4,-.47,.08,.08,.53,'N',0,.01)
    bo('khoa_an_toan')
    tru((2.71,-.24,-.43),(2.71,-.3,-.43),.065,'R_den',8);tam([(2.7,-.41),(2.74,-.45),(2.6,-.56),(2.57,-.53)],.03,'R_den',-.305,.006)
    bo('tay_cam')
    tam([(2.43,-.62),(2.88,-.62),(2.82,-.84),(2.74,-.95),(2.73,-1.04),(2.65,-1.13),(2.66,-1.22),(2.57,-1.32),(2.5,-1.42),(2.36,-1.62),(2.37,-1.72),(2.3,-1.84),
         (1.8,-1.84),(1.74,-1.77),(1.76,-1.63),(1.95,-1.38),(2.2,-.98),(2.24,-.8),(2.2,-.7),(2.22,-.64)],.3,'R_cat',0,.035)
    for q in(-1,1): tam([(2.22,-.93),(2.56,-.98),(2.45,-1.4),(1.98,-1.4)],.02,'R_cat',q*.152,.006)          # mảng nhám
    bo('nong')
    tien([(6.5,.1),(7.08,.1),(7.08,.088),(7.6,.088),(7.64,.078),(8.22,.078)],'R_thep',8)
    tien([(6.72,.13),(6.74,.15),(6.98,.15),(7.0,.13),(7.02,.14),(7.12,.14),(7.14,.12)],'R_thep',8)          # ống trích khí
    tien([(6.75,.08),(7.1,.08)],'R_thep',8,z=-.1)
    tam([(6.8,.1),(6.8,.24),(6.85,.28),(7.02,.28),(7.06,.24),(7.06,.1)],.16,'R_den',0,.012);tru((6.95,-.07,.2),(6.95,-.13,.2),.045,'R_den',8)   # khối chỉnh khí, núm
    bo('chup_lua')
    tien([(8.2,.105),(8.32,.105),(8.33,.12),(8.42,.12),(8.43,.105),(8.45,.105),(8.46,.125),(8.84,.125)],'S',8)
    ong(8.84,8.9,.125,.09,'S',8);tien([(8.84,.09),(8.85,.09)],'D',8)
    for i in range(4):
        a=math.radians(i*90+45);c=Vector((0,math.sin(a),math.cos(a)));tru(Vector((8.52,0,0))+c*.11,Vector((8.82,0,0))+c*.11,.036,'D',4)
    bo('thuoc_ngam')
    tam([(2.1,.44),(2.1,.62),(2.16,.68),(2.46,.68),(2.5,.62),(2.5,.44)],.28,'R_den',0,.018)
    tru((2.2,-.13,.58),(2.2,-.2,.58),.085,'R_den',10);tru((2.2,-.19,.58),(2.2,-.21,.58),.05,'R_den',8)        # núm chỉnh
    o=moi(tam,[(2.33,.66),(2.34,.9),(2.36,.93),(2.42,.93),(2.44,.9),(2.45,.66)],.1,'R_den',0,.012);khoet(o,moi(tru,(2.39,-.1,.85),(2.39,.1,.85),.028,'R_den',8))
    bo('dau_ruoi')
    tam([(6.62,.44),(6.62,.53),(6.66,.56),(6.86,.56),(6.89,.52),(6.89,.44)],.22,'R_den',0,.012)
    tru((6.8,-.13,.56),(6.8,.13,.56),.045,'R_den',8)                                                          # trục gập
    tam([(6.75,.56),(6.77,.76),(6.84,.76),(6.86,.56)],.08,'R_den',0,.01);ong(6.74,6.86,.125,.075,'R_den',10,z=.86)
    tien([(6.8,.025),(6.81,.025)],'R_den',6,z=.81)
# ---------------- báng ----------------
def bang_gap(gap=False):
    """Báng đen đi kèm thân trong ảnh: khớp gập cố định ở đuôi thân, cánh báng và đế báng rút được."""
    bo('pk_bang_gap')
    tam([(1.62,.04),(1.72,.2),(1.9,.38),(2.07,.38),(2.07,-.5),(1.93,-.5),(1.64,-.4)],.5,'R_den',0,.03)
    for z0,z1 in((.3,.12),(.02,-.16),(-.26,-.44)): tru((1.7,-.25,z0),(1.7,-.25,z1),.065,'R_den',8)             # bản lề đứng bên phải
    hop(1.95,-.06,.04,.7,.52,'R_den',0,0)
    bo('pk_bang_gap_rut')
    o=moi(than,[(.26,mc(-.02,-.37,.12,.7,.7,.12,.12)),(1.66,mc(-.02,-.37,.12,.7,.7,.12,.12))],'R_den')
    khoet(o,moi(hop,.72,-.12,.72,.05,.3,'R_den',0,0),moi(hop,.72,-.25,.72,.05,.3,'R_den',0,0),moi(hop,1.33,-.14,.42,.05,.3,'R_den',0,0),moi(hop,1.33,-.25,.42,.04,.3,'R_den',0,0))
    p=moi(tam,[(0,.02),(.03,.06),(.25,.06),(.3,.01),(.3,-.52),(.25,-.58),(.04,-.58),(0,-.53)],.26,'R_den',0,.035)
    khoet(p,moi(tru,(.17,-.2,-.45),(.17,.2,-.45),.055,'R_den',8))
    if gap:   # gập sang phải quanh khớp đứng ở đuôi thân
        R=Matrix.Translation((1.64,-.215,0))@Matrix.Rotation(math.radians(180),4,'Z')@Matrix.Translation((-1.64,.215,0))
        for o in PARTS['pk_bang_gap_rut']:
            for q in [o]+[m.object for m in o.modifiers if m.type=='BOOLEAN']: q.data.transform(R)
# ---------------- ốp (phần trước thân trên) ----------------
def op_lien():
    """Phần trước thân trên đi kèm thân trong ảnh: thân cát có rãnh M-LOK, ray trên, khối ray đen bên dưới."""
    bo('pk_op_lien')
    o=moi(than,[(4.47,mc_tren(.38,-.26)),(6.62,mc_tren(.38,-.26)),(6.72,mc_tren(.35,-.24))],'R_cat_nhom')
    khoet(o,*[moi(hop,x,.22,.27,.06,.06,'R_cat_nhom',q*.29,0) for x in(5.42,5.78,6.14) for q in(-1,1)],moi(hop,4.71,.3,.48,.035,.06,'R_cat_nhom',-.29,0))
    for q in(-1,1): hop(5.78,.22,1.0,.05,.02,'D',q*.262,0)
    hop(4.71,.3,.46,.03,.02,'D',-.262,0)                 # lòng tối sau rãnh
    ray(4.47,6.72)
    hop(5.97,-.12,1.42,.27,.6,'R_den',0,.012)                                                # ray đen hai bên
    for i in range(10): hop(5.33+i*.143,-.12,.07,.27,.66,'R_den',0,0)
    hop(5.59,-.29,2.24,.07,.5,'R_den',0,.012)                                               # ray đen dưới
    oc(4.6,.06,.285,.03,'R_cat_nhom')

def bang_ung():
    """Báng cát dáng chiếc ủng (báng thứ nhất trong ảnh): khớp gập ở đầu trước, nửa sau có đế báng rút được."""
    bo('pk_bang_ung')
    tam([(1.06,.1),(1.62,.1),(1.66,.14),(2.07,.14),(2.07,-.48),(1.9,-.5),(1.62,-.4),(1.06,-.4)],.3,'R_cat',0,.03)
    for i in range(3): hop(1.75+i*.1,-.17,.05,.5,.32,'R_cat',0,0)
    hop(1.35,.15,.36,.08,.22,'R_cat',0,.015)                                                   # gờ tì má
    bo('pk_bang_ung_rut')
    o=moi(tam,[(.12,.1),(1.1,.1),(1.1,-.36),(.66,-.38),(.3,-.78),(.12,-.8)],.26,'R_cat',0,.03)
    khoet(o,moi(tam,[(.5,-.45),(.85,-.33),(.95,-.33),(.95,-.25),(.55,-.25),(.4,-.4)],.4,'R_cat',0,0))
    tam([(0,.09),(.03,.12),(.13,.12),(.13,-.82),(.03,-.82),(0,-.78)],.3,'R_den',0,.03)        # đệm báng
    for i in range(5): hop(.42+i*.08,-.6+i*.07,.03,.12,.27,'R_cat',0,0,-40)
def bang_rut():
    """Báng cát rút kiểu ống (báng thứ hai trong ảnh): ống đệm đen cố định, thân báng trượt trên ống."""
    bo('pk_bang_rut')
    tien([(.9,.15),(2.0,.15),(2.02,.17),(2.07,.17)],'R_den',10,z=-.05);tien([(2.0,.19),(2.07,.19)],'R_den',10,z=-.05)
    bo('pk_bang_rut_than')
    than([(.1,mc(.12,-.2,.16,.7,.6,.15,.2)),(1.0,mc(.12,-.2,.16,.7,.6,.15,.2)),(1.15,mc(.08,-.17,.15,.7,.6,.15,.2))],'R_cat')
    tam([(.1,-.18),(.1,-.72),(.22,-.74),(.85,-.25),(1.0,-.2),(.6,-.2),(.24,-.5),(.24,-.18)],.2,'R_cat',0,.02)
    tam([(0,.12),(.03,.15),(.12,.15),(.12,-.76),(.03,-.76),(0,-.72)],.3,'R_den',0,.03)
    tru((.7,0,-.3),(.7,0,-.38),.05,'R_den',8)
def bang_pdw():
    """Báng cát hai thanh (báng thứ ba trong ảnh): khối trước, hai thanh thép và đế báng rút sâu vào thân."""
    bo('pk_bang_pdw')
    tam([(1.4,.12),(2.07,.12),(2.07,-.4),(1.75,-.42),(1.55,-.3),(1.4,-.2)],.32,'R_cat',0,.03)
    tien([(1.38,.13),(1.42,.13)],'D',8,z=-.08)
    bo('pk_bang_pdw_rut')
    for y,z in((-.1,.02),(.1,-.16)): tien([(.3,.04),(1.42,.04),(1.48,.03)],'S',6,z=z,y=y)
    o=moi(tam,[(.14,.1),(.36,.12),(.4,.0),(.36,-.3),(.26,-.72),(.08,-.74),(.04,-.6),(.12,-.3)],.24,'R_cat',0,.025)
    khoet(o,moi(tam,[(.14,-.3),(.26,-.3),(.2,-.6),(.12,-.6)],.4,'R_cat',0,0))
    hop(.33,-.07,.1,.3,.3,'R_cat',0,.015)
# ---------------- ốp thay ----------------
def _op_ong(x1,m,zb=-.3):
    """Ống ốp tám cạnh quanh nòng, mặt trên ngang đáy ray của thân."""
    return moi(than,[(4.47,mc2(.38,zb,.17,(.27,.28),(.27,zb+.1),.17)),(x1-.06,mc2(.38,zb,.17,(.27,.28),(.27,zb+.1),.17)),(x1,mc2(.35,zb+.03,.15,(.25,.26),(.25,zb+.12),.15))],m)
def op_mlok():
    """Ốp dài cát có hai hàng rãnh M-LOK (ốp thứ nhất trong ảnh)."""
    bo('pk_op_mlok');x1=7.6
    o=_op_ong(x1,'R_cat_nhom')
    khoet(o,*[moi(hop,4.95+i*.5,.17,.3,.055,.7,'R_cat_nhom',0,0) for i in range(5)],*[moi(hop,5.2+i*.5,-.08,.3,.055,.7,'R_cat_nhom',0,0) for i in range(4)],
          moi(hop,x1,0,.12,.12,.7,'R_cat_nhom',0,0))
    ray(4.47,x1);tien([(4.47,.12),(x1,.12)],'D',8)
def op_ray():
    """Ốp đen bốn ray có tấm che cát hai bên (ốp thứ hai trong ảnh)."""
    bo('pk_op_ray');x1=7.4
    _op_ong(x1,'R_den');ray(4.47,x1,m='R_den')
    for i in range(5): hop(5.0+i*.5,-.05,.36,.24,.6,'R_cat',0,0)
    for i in range(6): hop(4.75+i*.5,-.05,.08,.3,.6,'R_den',0,0)
    hop((4.47+x1)/2,-.33,x1-4.5,.05,.2,'R_den',0,.01)
def op_ngan():
    """Ốp ngắn cát có ray hai bên và lỗ tròn (ốp thứ ba trong ảnh)."""
    bo('pk_op_ngan');x1=6.72
    o=_op_ong(x1,'R_cat_nhom')
    khoet(o,*[moi(tru,(4.85+i*.28,-.4,.2),(4.85+i*.28,.4,.2),.05,'R_cat_nhom',6) for i in range(6)],moi(hop,x1,0,.12,.12,.7,'R_cat_nhom',0,0))
    ray(4.47,x1)
    for i in range(16): hop(4.62+i*.13,-.07,.06,.17,.6,'R_cat_nhom',0,0)
    hop(5.59,-.07,2.1,.08,.56,'R_cat_nhom',0,0);tien([(4.47,.12),(x1,.12)],'D',8)
# ---------------- băng đạn ----------------
def _bang(m,sau,truoc,day,day_de=.06,de=True):
    """Thân băng đạn theo hai mép sau, trước (từ trên xuống), dày `day` theo Y, có đế loe."""
    tam(sau+truoc[::-1],day,m,0,.025)
    a,b=sau[-1],truoc[-1]
    if de: tam([(a[0]-.03,a[1]+.04),(b[0]+.04,b[1]+.04),(b[0]+.05,b[1]-day_de),(a[0]-.02,a[1]-day_de)],day+.04,m,0,.02)
    tru((sau[0][0]+.06,0,-.17),(truoc[0][0]-.05,0,-.15),.05,'C',8)                          # viên đạn trên cùng
def bang30():
    """Băng nhựa cát 30 viên (băng thứ nhất trong ảnh)."""
    bo('pk_dan_30');sau=[(3.54,-.18),(3.54,-1.0),(3.6,-1.5),(3.72,-1.95)];tr=[(4.12,-.18),(4.12,-.9),(4.2,-1.4),(4.33,-1.85)]
    _bang('R_cat',sau,tr,.26)
    for k in range(3): dai([(3.56+.02*k,-1.12-k*.22),(4.13+.03*k,-1.06-k*.22)],.03,.275,'R_cat')                  # gân ngang nhẹ
    hop(3.66,-1.15,.05,.5,.27,'D',0,0,-5)                                                      # khe nhìn đạn
def bang_thep():
    """Băng kim loại xám 30 viên (băng thứ hai trong ảnh), cong hơn."""
    bo('pk_dan_thep');sau=[(3.54,-.18),(3.53,-.8),(3.6,-1.35),(3.76,-1.9)];tr=[(4.12,-.18),(4.12,-.75),(4.23,-1.3),(4.41,-1.8)]
    _bang('A',sau,tr,.24,.05)
    for d in(.17,.38): dai([(sau[i][0]+d,sau[i][1]+d*.12) for i in range(1,4)],.04,.26,'A')
def trong():
    """Băng trống đen (băng thứ ba trong ảnh)."""
    bo('pk_dan_trong')
    _bang('R_den',[(3.54,-.18),(3.54,-1.25)],[(4.12,-.18),(4.12,-1.25)],.26,de=False)
    o=moi(tru,(3.95,-.33,-1.72),(3.95,.33,-1.72),.56,'R_den',12);tru((3.95,-.36,-1.72),(3.95,-.32,-1.72),.32,'R_den',12);tru((3.95,-.38,-1.72),(3.95,-.35,-1.72),.12,'R_den',8)
    for z in(-1.3,-2.14): hop(3.95,z+.0,.5,.08,.7,'R_den',0,.015)
PK=dict(bang=dict(gap=bang_gap,gap_bang=lambda:bang_gap(True),ung=bang_ung,rut=bang_rut,pdw=bang_pdw),op=dict(lien=op_lien,mlok=op_mlok,ray=op_ray,ngan=op_ngan),
        dan={'30':bang30,'thep':bang_thep,'trong':trong})
def dung(ds):
    than_sung()
    for p in ds:
        n,l=p.split('_',1)
        if n in('kinh','dau'):      # món dùng chung (tools/models/sung/phu_kien_chung.py)
            bo('pk_'+p);C.lap(l,GAN[n],mau='R_cat' if l=='giam_thanh' else None)
            if n=='dau': xoa_bo('chup_lua')
        else: PK[n][l]()
CAU_HINH={'mac_dinh':['bang_gap','op_lien','dan_30'],
 'ung':['bang_ung','op_mlok','dan_thep','kinh_lang_kinh'],
 'rut':['bang_rut','op_ray','dan_trong','kinh_holo','dau_giam_thanh'],
 'pdw':['bang_pdw','op_ngan','dan_30','kinh_phan_xa','dau_ham_giat'],
 'gap_bang':['bang_gap_bang','op_lien','dan_30'],
 'than':['bang_gap','op_lien']}
THAO=dict(than_tren=(0,0,1.1),khoa_nong=(-.2,0,2.0),tay_keo=(.4,-.6,1.4),than_duoi=(0,0,-.2),tay_cam=(-.4,0,-1.2),co=(0,-.9,-.7),khoa_an_toan=(0,-.9,-.4),
          nong=(1.9,0,0),chup_lua=(2.6,0,0),thuoc_ngam=(0,0,2.0),dau_ruoi=(1.0,0,1.9),pk_bang_gap=(-.6,0,0),pk_bang_gap_rut=(-1.4,0,0),pk_bang_ung=(-.5,0,0),pk_bang_ung_rut=(-1.1,0,0),
          pk_bang_rut=(-.5,0,0),pk_bang_rut_than=(-1.2,0,0),pk_bang_pdw=(-.5,0,0),pk_bang_pdw_rut=(-1.1,0,0),op=(1.0,0,.5),dan=(0,0,-1.8),kinh=(0,0,1.3),dau=(2.6,0,0))
MO={'tay_keo':(-1.0,0,0),'khoa_nong':(-1.0,0,0),'pk_bang_gap_rut':(.32,0,0),'pk_bang_ung_rut':(.3,0,0),'pk_bang_rut_than':(.4,0,0),'pk_bang_pdw_rut':(.95,0,0),'dan':(0,0,-1.3)}
GAN={'kinh':(3.9,0,.5),'dau':(8.22,0,0,.078)}
# Máy ảnh của ảnh mẫu (1344 x 756). Mốc a: tâm miệng chụp lửa; b: góc gần máy ảnh của mặt sau đế báng, ngang trục nòng.
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=22.3,xa=100.0,nhin=(4.45,0,0),a=(8.89,0,0),b=(0,-.13,0),pa=(991,457),pb=(356.5,305),luoi=(0,8.9,-2.2,1.2),
             vung_than=(345,270,1000,500))

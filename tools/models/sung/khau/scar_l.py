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
"""
from kit import *
import math
TEN_KHAU='Súng trường dạng khối, thân cát (SCAR-L)'
DAI=8.9
VAT_LIEU_RIENG={'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='9C8664'),
                'R_cat_nhom':dict(ten='Tan Anodized Aluminium',kieu='nhua',mau='A28D6A')}
# ---------------- thân ----------------
RAY_Z=(.38,.44,.5)          # đáy ray, đáy răng, đỉnh răng
def ray(x0,x1,z=RAY_Z,w=.105,m='R_cat_nhom',buoc=.1):
    """Ray trên: đế và răng ngang, dựng vào bộ phận đang mở."""
    hop((x0+x1)/2,(z[0]+z[1])/2,x1-x0,z[1]-z[0],2*w,m,0,.008)
    n=int(round((x1-x0-.02)/buoc))
    for i in range(n): hop(x0+.06+i*buoc,(z[1]+z[2])/2,.055,z[2]-z[1],2*w,m,0,0)
def mc_tren(zt,zb):
    return mc2(zt,zb,.2,(.275,zt-.08),(.285,zb+.06),.25)
def than_sung():
    bo('than_tren')
    o=moi(than,[(2.06,mc_tren(.36,-.2)),(2.12,mc_tren(.38,-.21)),(4.47,mc_tren(.38,-.21))],'R_cat_nhom')
    khoet(o,moi(hop,3.78,-.015,.92,.15,.12,'R_cat_nhom',-.29,0),                      # cửa thoát vỏ, bên phải
            moi(hop,4.0,.3,1.4,.035,.06,'R_cat_nhom',-.29,0))                        # rãnh tay kéo
    ray(2.7,4.47)
    hop(2.36,.41,.56,.06,.3,'R_cat_nhom',0,.01)                                         # bệ thước ngắm sau
    for x in(2.12,2.25): oc(x,-.08,.285,.025,'N')
    hop(4.45,-.02,.3,.1,.04,'N',-.29,.01);oc(4.36,-.02,.31,.018,'N');oc(4.54,-.02,.31,.018,'N')        # tấm che bên phải trước cửa thoát vỏ
    hop(3.18,-.075,.3,.07,.04,'N',-.29,.01,-14);oc(3.07,-.05,.3,.022,'N')              # lẫy giữ khóa nòng
    bo('khoa_nong')
    tien([(2.2,.1),(2.22,.115),(4.3,.115),(4.32,.1)],'P',8,z=-.02)
    hop(3.8,-.02,.28,.07,.05,'S',-.12,.006)
    bo('tay_keo')
    hop(4.75,.3,.32,.04,.04,'N',-.29,.006);tru((4.78,-.29,.3),(4.78,-.43,.28),.042,'N',8);tru((4.78,-.42,.28),(4.78,-.45,.28),.05,'N',8)
    bo('than_duoi')
    o=moi(tam,[(2.08,-.19),(2.08,-.5),(2.17,-.6),(2.4,-.68),(2.97,-.7),(3.42,-.7),(3.42,-1.01),(4.08,-.87),(4.2,-.78),(4.24,-.34),(4.3,-.19)],.48,'R_cat',0,.03)
    khoet(o,moi(hop,3.77,-.9,.58,1.2,.36,'R_cat',0,0))                                    # giếng đạn rỗng thật
    dai([(3.42,-.9),(4.08,-.78),(4.2,-.7)],.06,.52,'R_cat',0,False,.012)               # loe miệng giếng đạn
    dai([(2.95,-.7),(2.97,-.95),(3.04,-1.0),(3.43,-1.0)],.065,.2,'R_cat',0,False,.01)  # vòng cò
    tam([(3.18,-.33),(3.6,-.33),(3.62,-.6),(3.2,-.6)],.5,'R_cat',0,.02)                  # ốp nút nhả băng
    tam([(1.98,-.18),(2.1,-.18),(2.1,-.5),(1.98,-.5)],.44,'R_cat',0,.02)
    oc(4.16,-.27,.24,.03,'R_cat');oc(2.18,-.36,.24,.025,'R_cat')
    bo('co')
    dai([(3.06,-.66),(3.09,-.78),(3.13,-.9)],.05,.05,'N');hop(3.4,-.47,.08,.08,.53,'N',0,.01)
    bo('khoa_an_toan')
    tru((2.71,-.24,-.43),(2.71,-.29,-.43),.05,'N',8);tam([(2.7,-.41),(2.74,-.45),(2.6,-.56),(2.57,-.53)],.03,'N',-.29,.006)
    bo('tay_cam')
    tam([(2.43,-.62),(2.88,-.62),(2.8,-.89),(2.67,-1.05),(2.61,-1.21),(2.6,-1.3),(2.51,-1.36),(2.37,-1.61),(2.35,-1.76),(2.3,-1.84),
         (1.72,-1.84),(1.66,-1.78),(1.68,-1.66),(1.9,-1.38),(2.2,-.98),(2.3,-.78)],.3,'R_cat',0,.035)
    for q in(-1,1): tam([(2.22,-.93),(2.56,-.98),(2.45,-1.4),(1.98,-1.4)],.02,'R_cat',q*.152,.006)          # mảng nhám
    bo('nong')
    tien([(6.5,.1),(7.08,.1),(7.08,.088),(7.6,.088),(7.64,.078),(8.22,.078)],'S',8)
    tien([(6.78,.14),(6.8,.15),(7.1,.15),(7.12,.14)],'S',8);hop(7.0,.22,.2,.14,.14,'S',0,.012)            # khối trích khí, núm chỉnh
    bo('chup_lua')
    tien([(8.2,.1),(8.22,.11),(8.3,.11),(8.31,.1),(8.33,.1),(8.34,.12),(8.42,.12),(8.43,.11),(8.45,.11),(8.46,.125),(8.84,.125)],'S',8)
    ong(8.84,8.9,.125,.09,'S',8);tien([(8.84,.09),(8.85,.09)],'D',8)
    for i in range(4):
        a=math.radians(i*90+45);c=Vector((0,math.sin(a),math.cos(a)));tru(Vector((8.52,0,0))+c*.11,Vector((8.82,0,0))+c*.11,.036,'D',4)
    bo('thuoc_ngam')
    tam([(2.06,.5),(2.06,.58),(2.16,.62),(2.5,.62),(2.56,.54),(2.56,.5)],.3,'N',0,.015)
    o=moi(tam,[(2.2,.6),(2.22,.84),(2.26,.87),(2.34,.87),(2.38,.84),(2.38,.6)],.1,'N',0,.012);khoet(o,moi(tru,(2.29,-.1,.78),(2.29,.1,.78),.035,'N',8))
    bo('dau_ruoi')
    tam([(6.5,.5),(6.5,.55),(6.56,.58),(6.86,.58),(6.9,.54),(6.9,.5)],.24,'N',0,.012)
    tam([(6.73,.56),(6.75,.79),(6.83,.79),(6.85,.56)],.07,'N',0,.008);ong(6.72,6.86,.1,.062,'N',8,z=.86)
    hop(6.62,.62,.14,.08,.14,'N',0,.01);tru((6.79,-.1,.6),(6.79,.1,.6),.03,'N',6)
# ---------------- báng ----------------
def bang_gap(gap=False):
    """Báng đen đi kèm thân trong ảnh: khớp gập cố định ở đuôi thân, cánh báng và đế báng rút được."""
    bo('pk_bang_gap')
    tam([(1.62,.04),(1.72,.2),(1.9,.38),(2.07,.38),(2.07,-.5),(1.93,-.5),(1.64,-.4)],.5,'N',0,.03)
    for i in range(3): hop(1.76+i*.09,-.07,.04,.6,.52,'N',0,0)
    bo('pk_bang_gap_rut')
    o=moi(than,[(.26,mc(-.02,-.37,.12,.7,.7,.12,.12)),(1.66,mc(-.02,-.37,.12,.7,.7,.12,.12))],'N')
    khoet(o,moi(hop,.98,-.12,1.15,.05,.3,'N',0,0),moi(hop,.98,-.25,1.15,.05,.3,'N',0,0))
    p=moi(tam,[(0,.02),(.03,.06),(.25,.06),(.3,.01),(.3,-.52),(.25,-.58),(.04,-.58),(0,-.53)],.26,'N',0,.035)
    khoet(p,moi(tru,(.25,-.2,-.42),(.25,.2,-.42),.06,'N',8))
    if gap:   # gập sang phải quanh khớp đứng ở đuôi thân
        R=Matrix.Translation((1.64,-.3,0))@Matrix.Rotation(math.radians(-172),4,'Z')@Matrix.Translation((-1.64,.3,0))
        for o in PARTS['pk_bang_gap_rut']:
            for q in [o]+[m.object for m in o.modifiers if m.type=='BOOLEAN']: q.data.transform(R)
# ---------------- ốp (phần trước thân trên) ----------------
def op_lien():
    """Phần trước thân trên đi kèm thân trong ảnh: thân cát có rãnh M-LOK, ray trên, khối ray đen bên dưới."""
    bo('pk_op_lien')
    o=moi(than,[(4.47,mc_tren(.5,-.02)),(6.62,mc_tren(.38,-.02)),(6.72,mc_tren(.35,.0))],'R_cat_nhom')
    khoet(o,*[moi(hop,x,.22,.27,.055,.7,'R_cat_nhom',0,0) for x in(5.42,5.78,6.14)])
    ray(4.47,6.72)
    than([(4.47,mc2(.0,-.3,.22,(.26,-.03),(.26,-.26),.19)),(6.66,mc2(.0,-.3,.22,(.26,-.03),(.26,-.26),.19)),(6.72,mc2(-.02,-.26,.2,(.24,-.04),(.24,-.24),.17))],'N')
    for i in range(14): hop(4.6+i*.15,-.145,.07,.22,.58,'N',0,0)
    oc(4.6,.06,.285,.03,'R_cat_nhom')
PK=dict(bang=dict(gap=bang_gap,gap_bang=lambda:bang_gap(True)),op=dict(lien=op_lien))
def dung(ds):
    than_sung()
    for p in ds:
        n,l=p.split('_',1);PK[n][l]()
CAU_HINH={'mac_dinh':['bang_gap','op_lien'],'than':['bang_gap','op_lien'],'gap_bang':['bang_gap_bang','op_lien']}
THAO=dict(than_tren=(0,0,.9),khoa_nong=(-1.3,0,.9),tay_keo=(.2,-.5,.9),than_duoi=(0,0,-.3),tay_cam=(-.25,0,-1.1),co=(0,-.6,-.6),khoa_an_toan=(0,-.6,-.3),
          nong=(1.4,0,0),chup_lua=(2.0,0,0),thuoc_ngam=(0,0,1.6),dau_ruoi=(1.2,0,1.4),pk_bang_gap=(-.5,0,0),pk_bang_gap_rut=(-1.1,0,0))
MO={'tay_keo':(-1.0,0,0),'khoa_nong':(-1.0,0,0),'pk_bang_gap_rut':(.32,0,0)}
GAN={'kinh':(3.9,0,.62),'dau':(8.22,0,0,.078)}
# Máy ảnh của ảnh mẫu (1344 x 756). Mốc a: tâm miệng chụp lửa; b: góc gần máy ảnh của mặt sau đế báng, ngang trục nòng.
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=22.3,xa=100.0,nhin=(4.45,0,0),a=(8.89,0,0),b=(0,-.13,0),pa=(991,457),pb=(356.5,305),luoi=(0,8.9,-2.2,1.2),
             vung_than=(345,270,1000,500))

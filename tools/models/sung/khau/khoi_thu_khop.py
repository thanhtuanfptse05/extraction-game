"""Khối thử khớp: KHÔNG phải một khẩu súng và không mang dáng của khẩu nào. Một khối hộp có đủ bốn mối khớp chuẩn,
dùng để thử khop.py, kiem_khop.py, in_chi_tiet.py và bộ kính, đầu nòng dùng chung; cũng là mẫu cách khai một tệp khẩu: chuẩn khớp, bản nhẹ, bản nét.
Không lấy hình hay số đo ở đây cho khẩu thật: mỗi khẩu đo từ ảnh mẫu của chính nó."""
from kit import *
import khop
import khoi_nhe as H,khoi_net as X      # bản nhẹ và bản nét; gọi H.dun, X.dun... vì tên hàm trùng với kit
TEN_KHAU='Khối thử khớp';DAI=6.2
LOP='truong'                                   # lớp súng: cỡ cổ nòng và cỡ giảm thanh
# Ổ khớp riêng của khẩu, khai một lần; thân và mọi món cùng dùng. sau: món cắm sâu tối đa; rong: nửa cỡ lòng ổ (theo hướng lên của điểm gắn, ngang)
KHOP=dict(dan=dict(sau=.45,rong=(.29,.10)),bang=dict(sau=.06,rong=(.2,.12)))
DIEM={'Mount_Optic':(2.0,0,.375),'Mount_Muzzle':(6.2,0,0),'Mount_Mag':(2.5,0,-.4),'Mount_Stock':(0,0,0),
      'Grip':(1.2,0,-.6),'SupportHand':(3.6,0,-.3),'MuzzlePoint':(6.2,0,0),'EjectPoint':(2.6,-.16,.1),'AimPoint':(.3,0,.6)}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','giam_thanh','chup_lua','ham_giat'],dan=['hop'],bang=['thu'])
MAC_DINH=dict(dau='tron',dan='hop',bang='thu')  # món mặc định của từng chỗ gắn, để súng không cụt khi chỗ đó trống
HONG=[(0,-.4),(4,-.4),(4,.3),(0,.3)]          # biên dạng hông: bản nhẹ và bản nét dùng chung một bộ số
def net_than():
    """Bản nét của thân: cùng số đo, thêm mép bo, hốc phay, rãnh dọc, ốc. Chỉ để in sang bản nhẹ."""
    b=X.dun(X.pg(HONG,.03),-.15,.15,'y',.02);r=KHOP['dan']['rong'];b=X.cat(b,X.hop(2.5-r[0],2.5+r[0],-r[1],r[1],-.6,-.4+KHOP['dan']['sau'],.004),.008)
    for q in(-1,1):
        b=X.cat(b,X.dun(X.pg([(.4,-.2),(1.6,-.2),(1.45,.12),(.4,.12)],.05),q*.13,q*.4,'y',.004),.012)       # hốc phay hông
        for x in(3.2,3.35,3.5): b=X.cat(b,X.hop(x-.02,x+.02,q*.135,q*.4,-.25,.15,.005),.006)                 # rãnh thoáng
    X.M('than','H',b,.012,9000)
    for x,z in((.2,-.28),(1.85,-.28),(3.8,.18)): X.oc_luc(x,-.15,z,.05,.02,.004);X.oc_luc(x,.15,z,.05,.02,.004)
def than_sung(co):
    """co: chỗ gắn nào đang có món gì ({'kinh': 'holo', ...}); thân đổi theo đó (gập thước ngắm khi có kính...)."""
    bo('than')
    d,r=KHOP['dan']['sau'],KHOP['dan']['rong']
    o=H.dun(H.cham(HONG,.03),-.15,.15,'y',.03)                                          # bản nhẹ: ít mặt, mép vát thật
    o=H.tru(o,H.hop(2.5-r[0],2.5+r[0],-r[1],r[1],-.6,-.4+d))                           # ổ băng đạn khoét thật, lòng ổ đúng KHOP
    H.don(o);them(o,'H')
    bo('ray');khop.ray(.8,3.2,.375,'H')
    bo('nong');tien([(3.98,.12),(4.3,.12),(4.4,.085),(6.06,.08)],'S',10);khop.co_nong(6.2,LOP)
    if 'kinh' not in co:                         # thước ngắm cơ: dựng lên khi không có kính
        bo('thuoc_ngam');hop(1.0,.43,.08,.14,.1,'S',0,.01);hop(3.0,.43,.08,.14,.06,'S',0,.01)
# ---- món riêng của khẩu: dựng quanh gốc (0,0,0) = điểm gắn ----
def dan_hop():
    r=KHOP['dan']['rong'];hop(0,-.284,2*(r[0]-.004),1.472,2*(r[1]-.004),'A',0,.012)       # cắm chạm trần ổ (z = .452), thòi xuống 1.02
    hop(0,-1.0,2*r[0]+.03,.06,2*r[1]+.03,'N',0,.01)
def bang_thu():
    than([(-2.0,mc(.2,-.75,.1)),(-.6,mc(.18,-.3,.1)),(.05,mc(.19,-.19,.11))],'G')       # mặt trước lấn vào thân .05
def dau_tron():
    r=khop.CO_NONG[LOP][0];ong(-.1,.03,r+.02,r-khop.LAN,'S',10)                          # vòng che ren, trùm cổ nòng
NET=dict(than=net_than)                        # bộ phận không có ở đây tự lấy bản nhẹ làm bản nét
PK=dict(dan=dict(hop=dan_hop),bang=dict(thu=bang_thu),dau=dict(tron=dau_tron))
CAU_HINH={'mac_dinh':[],'kinh_ngan':['kinh_holo','dau_chup_lua'],'kinh_dai':['kinh_ong_dai','dau_giam_thanh'],'lang_kinh':['kinh_lang_kinh','dau_ham_giat']}
THAO=dict(nong=(1.2,0,0),thuoc_ngam=(0,0,.5),bang=(-1.2,0,0),dan=(0,0,-1.2),kinh=(0,0,.9),dau=(2.0,0,0))
MO=dict(dan=(0,0,-1.0))

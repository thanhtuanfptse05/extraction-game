"""Khối thử khớp: KHÔNG phải một khẩu súng và không mang dáng của khẩu nào. Một khối hộp có đủ bốn mối khớp chuẩn,
dùng để thử khop.py, kiem_khop.py và bộ kính, đầu nòng dùng chung; cũng là mẫu cách khai một tệp khẩu theo chuẩn khớp.
Không lấy hình hay số đo ở đây cho khẩu thật: mỗi khẩu đo từ ảnh mẫu của chính nó."""
from kit import *
import khop
TEN_KHAU='Khối thử khớp';DAI=6.2
LOP='truong'                                   # lớp súng: cỡ cổ nòng và cỡ giảm thanh
# Ổ khớp riêng của khẩu, khai một lần; thân và mọi món cùng dùng. sau: món cắm sâu tối đa; rong: nửa cỡ lòng ổ (theo hướng lên của điểm gắn, ngang)
KHOP=dict(dan=dict(sau=.45,rong=(.29,.10)),bang=dict(sau=.06,rong=(.2,.12)))
DIEM={'Mount_Optic':(2.0,0,.375),'Mount_Muzzle':(6.2,0,0),'Mount_Mag':(2.5,0,-.4),'Mount_Stock':(0,0,0),
      'Grip':(1.2,0,-.6),'SupportHand':(3.6,0,-.3),'MuzzlePoint':(6.2,0,0),'EjectPoint':(2.6,-.16,.1),'AimPoint':(.3,0,.6)}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','giam_thanh','chup_lua','ham_giat'],dan=['hop'],bang=['thu'])
MAC_DINH=dict(dau='tron',dan='hop',bang='thu')  # món mặc định của từng chỗ gắn, để súng không cụt khi chỗ đó trống
def than_sung(co):
    """co: chỗ gắn nào đang có món gì ({'kinh': 'holo', ...}); thân đổi theo đó (gập thước ngắm khi có kính...)."""
    bo('than')
    o=moi(hop,2.0,-.05,4.0,.7,.3,'H',0,.02)
    d,r=KHOP['dan']['sau'],KHOP['dan']['rong'];khoet(o,moi(hop,2.5,-.4+d/2-.05,2*r[0],d+.1,2*r[1],'H',0,0))        # ổ băng đạn khoét thật, lòng ổ đúng KHOP
    khop.ray(.8,3.2,.375,'H')
    bo('nong');tien([(3.98,.12),(4.3,.12),(4.4,.085),(6.06,.08)],'S',10);khop.co_nong(6.2,LOP)
    if 'kinh' not in co:                         # thước ngắm cơ: dựng lên khi không có kính
        bo('thuoc_ngam');hop(1.0,.43,.08,.14,.1,'S',0,.01);hop(3.0,.43,.08,.14,.06,'S',0,.01)
# ---- món riêng của khẩu: dựng quanh gốc (0,0,0) = điểm gắn ----
def dan_hop():
    r=KHOP['dan']['rong'];hop(0,-.3,2*(r[0]-.004),1.44,2*(r[1]-.004),'A',0,.012)       # cắm vào ổ .42 (z > 0), thòi xuống 1.02
    hop(0,-1.0,2*r[0]+.03,.06,2*r[1]+.03,'N',0,.01)
def bang_thu():
    than([(-2.0,mc(.2,-.75,.1)),(-.6,mc(.18,-.3,.1)),(.05,mc(.19,-.19,.11))],'N')       # mặt trước lấn vào thân .05
def dau_tron():
    r=khop.CO_NONG[LOP][0];ong(-.1,.03,r+.02,r-khop.LAN,'S',10)                          # vòng che ren, trùm cổ nòng
PK=dict(dan=dict(hop=dan_hop),bang=dict(thu=bang_thu),dau=dict(tron=dau_tron))
CAU_HINH={'mac_dinh':[],'kinh_ngan':['kinh_holo','dau_chup_lua'],'kinh_dai':['kinh_ong_dai','dau_giam_thanh'],'lang_kinh':['kinh_lang_kinh','dau_ham_giat']}
THAO=dict(nong=(1.2,0,0),thuoc_ngam=(0,0,.5),bang=(-1.2,0,0),dan=(0,0,-1.2),kinh=(0,0,.9),dau=(2.0,0,0))
MO=dict(dan=(0,0,-1.0))

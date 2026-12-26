"""Khối thử nòng thay được: KHÔNG phải một khẩu súng. Khối hộp của khoi_thu_khop.py nhưng nòng là một món có hai cỡ dài,
nên điểm gắn đầu nòng dời theo nòng đang lắp. Dùng để thử DIEM_THEO và làm mẫu cách khai."""
from khoi_thu_khop import *
import khoi_thu_khop as K0
TEN_KHAU='Khối thử nòng thay được'
NONG=dict(dai=2.2,ngan=1.2)                    # chiều dài nòng tính từ điểm gắn nòng
DIEM=dict(K0.DIEM,Mount_Barrel=((4.0,0,0),(1,0,0)))      # Mount_Muzzle, MuzzlePoint ở đây là của nòng mặc định
CHO_THEM=dict(nong='Mount_Barrel')
LAP_DUOC=dict(K0.LAP_DUOC,nong=['dai','ngan'])
MAC_DINH=dict(K0.MAC_DINH,nong='dai')
# chỗ gắn -> món đang lắp -> các điểm dời theo món đó
DIEM_THEO={'nong':{l:{'Mount_Muzzle':(4.0+d,0,0),'MuzzlePoint':(4.0+d,0,0)} for l,d in NONG.items()}}
def than_sung(co):
    K0.than_sung(co);del PARTS['nong']         # nòng không còn thuộc thân
def nong(d):
    """Nòng dựng quanh gốc = điểm gắn nòng, mọc ra +X, kết thúc bằng cổ nòng chuẩn."""
    tien([(-.02,.12),(.3,.12),(.4,.085),(d-.14,.08)],'S',10);khop.co_nong(d,LOP)
PK=dict(K0.PK,nong={l:(lambda d=d:nong(d)) for l,d in NONG.items()})
CAU_HINH={'mac_dinh':[],'nong_ngan':['nong_ngan','kinh_holo','dau_giam_thanh']}
THAO=dict(K0.THAO)

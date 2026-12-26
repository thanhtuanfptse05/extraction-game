"""Kính ngắm và đầu nòng dùng chung cho mọi khẩu: chọn món, đặt vào chỗ gắn. Khẩu theo chuẩn khớp (khop.py) khỏi gọi tệp này, chỉ cần ghi tên món trong LAP_DUOC.
Hình của từng món: bản nhẹ (lưới vào game) ở phu_kien_nhe.py, bản nét (để in chi tiết) ở phu_kien_net.py; in bằng `in_chi_tiet.py chung`.
Gốc của kính: giữa mặt trên của ray. Gốc của đầu nòng: tâm miệng nòng (món trùm lùi về sau 0,1 đến 0,15). Đơn vị: 1 = 100 mm.
LỖI ĐÃ BIẾT: bề dày ngang là số ước từ mặt trước lộ trong ảnh; chữ và hiệu trong ảnh mẫu không dựng."""
from kit import *
from kit import CUR
import khop as K
import phu_kien_nhe as H,in_chi_tiet as I
RAY=K.RAY_KEP                              # chân kẹp ăn xuống dưới mặt ray bấy nhiêu (chuẩn khớp)
KINH=dict(holo=.35,cham_do_ong=.275,ong_ngan=.42,ong_dai=.48,lang_kinh=.5,phan_xa=.285,cham_do_nho=.275,cham_do_hop=.29,lang_tru=.295,hai_nac=.37)   # x giữa chân kẹp
DAU=('giam_thanh','chup_lua','ham_giat')
# Khoảng nén chân nâng (z dưới, z trên, hạ bao nhiêu), tính từ đáy chân kẹp. Mặc định kính nằm sát ray; cao=True giữ chân nâng.
HA=dict(holo=(.16,.745,.09),cham_do_ong=(.13,.34,.17),phan_xa=(.145,.25,.085),ong_dai=(.23,.38,.12),lang_kinh=(.165,.285,.06))
CO_DAU=dict(ham_giat=(.74,.125),chup_lua=(.8,.115))                     # cỡ nhỏ nhất, bán kính cổ của món gốc
def lap(ten,goc,cao=False,co='truong'):
    """Đưa món `ten` vào bộ phận đang mở, dời về chỗ gắn `goc`: khối đã in chi tiết trong assets/models/sung/chung, chưa có thì dựng lưới trơn.
    goc của đầu nòng có số thứ tư là bán kính nòng: cỡ chụp lửa và hãm giật tự theo nòng. co: lớp súng của giảm thanh ('truong', 'lien', 'luc').
    cao: kính có chân nâng; chỉ dùng cho súng báng thẳng hàng nòng, ray thấp (kiểu M4). Súng khác để mặc định."""
    mon='giam_thanh_'+co if ten=='giam_thanh' else ten;ds=I.nap('chung',mon)
    if not ds: o,k,_=H.dung(mon);ds=[o]+([k] if k else [])
    dich=Vector(goc[:3]);tl=1.
    if ten in KINH: dich-=Vector((KINH[ten],0,RAY))+Vector((0,0,K.LAN))         # trần lòng kẹp lấn xuống mặt ray
    elif ten in CO_DAU: k,c=CO_DAU[ten];tl=max(k,(goc[3] if len(goc)>3 else .09)*1.08/c)
    ha=None if cao else HA.get(ten)
    for o in ds:
        them(o,'K' if o.name.split('.')[0]==mon+'_kinh' else 'O' if ten in KINH else 'S')
        if ha:
            for v in o.data.vertices: v.co.z-=ha[2]*min(1,max(0,(v.co.z-ha[0])/(ha[1]-ha[0])))
        if tl!=1: o.data.transform(Matrix.Scale(tl,4))
        o.location=dich

"""Không phải khẩu súng: bày mọi món của phu_kien_chung.py để kiem.py soát và chup.py chụp chung một bảng."""
from kit import *
import phu_kien_chung as C
TEN_KHAU='Bộ kính và đầu nòng dùng chung'
DAI=8
O=dict(cham_do_nho=(-3.4,0,1.5),cham_do_hop=(-1.9,0,1.5),cham_do_ong=(-.35,0,1.5),phan_xa=(1.2,0,1.5),holo=(2.8,0,1.5),
       lang_tru=(-3.5,0,0),lang_kinh=(-1.25,0,0),hai_nac=(.85,0,0),ong_ngan=(2.8,0,0),
       ong_dai=(-2.9,0,-1.7),giam_thanh=(-1.0,0,-1.1,.09),chup_lua=(1.75,0,-1.1,.09),ham_giat=(2.95,0,-1.1,.09))
CAU_HINH=dict(tat_ca=list(O),**{t:[t] for t in O})
def dung(ds):
    for t in ds: bo('pk_'+('dau_' if t in C.DAU else 'kinh_')+t);C.lap(t,O[t] if len(ds)>1 else (0,0,0,.09))
THAO={};MO={}

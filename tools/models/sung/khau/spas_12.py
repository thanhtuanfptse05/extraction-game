"""Khẩu 10: shotgun chiến thuật kiểu SPAS-12 (tên làm việc; tên trong game đặt sau). Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/10-spas-12.png.
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY qua máy ảnh ANH_MAU (do/luoi.py, đổi điểm ảnh sang tọa độ súng bằng may_anh.nguoc).
Đặt cỡ: thân máy và nòng dài 780 mm (súng thật cùng loại: 1.041 mm khi giương báng, khoảng 810 mm khi gập). Nòng 28 mm, ống đạn 27 mm đọc từ ảnh.
x = 0 ở mặt sau thân máy; z = 0 là trục nòng; miệng nòng ở x = 7,8. Bề dày ngang (trục Y) là số ước theo súng thật.
Bộ phận gốc: than_may, tay_cam, vong_co, co, khoa_nong, nong, ong_dan, op_tren (ốp che nòng có lỗ), op_bom (ốp bơm).
Phụ kiện riêng của khẩu (dựng sẵn ở vị trí lắp): pk_bang_gap (báng gập có móc, mặc định), pk_bang_co_dinh, pk_cam_ar (tay cầm thay),
pk_op_gan (ốp bơm gân), pk_op_ray (ốp ray bốn mặt), pk_dau_mo_vit, pk_dau_rang_cua, pk_kinh_thuoc (thước ngắm sau gắn ray).
Kính và giảm thanh, ống nối đầu nòng: dùng chung (phu_kien_chung.py), khẩu này chỉ khai GAN.
Ốp: ốp mặc định là cặp op_tren + op_bom đang lắp trên thân trong ảnh mẫu; lắp pk_op_gan hay pk_op_ray thì bỏ cả cặp.

LỖI ĐÃ BIẾT:
- Báng gập chưa có vị trí gập: chup.py chỉ mở theo tịnh tiến hoặc xoay quanh trục nòng, chưa có bản lề đứng. Báng là mảnh rời, chốt xoay ở núm sau thân.
- Ốp bơm trong ảnh mẫu nằm sát thân máy; ảnh "mở" đẩy ốp ra trước để thấy nó trượt trên ống đạn, còn khóa nòng lùi về sau.
- Báng gập 846 tam giác, ốp ray 1.194: quá trần TẠM 800 của một phụ kiện. Ốp ray thay cho cặp ốp mặc định (1.592) nên súng lắp nó vẫn nhẹ hơn.
- Thân trùng ảnh mẫu 90,6% (đo bỏ vùng ốp ray bày sát thân và nhãn chữ). Phụ kiện bày rời khớp kém hơn: thước ngắm sau ngắn hơn ảnh mẫu, lá mỏ vịt hơi dài.
- Cửa thoát vỏ chỉ là hốc có khóa nòng bên trong, chưa có gờ hất vỏ. Tay cầm thay chưa có mặt nhám như ảnh mẫu.
- Bề dày ngang là số ước."""
from kit import *
import math
from mathutils import Matrix
import phu_kien_chung as C

W=.22          # nửa bề dày thân máy (ước, súng thật khoảng 45 mm)
ZO=-.325       # trục ống đạn
RN=.135        # bán kính nòng
RO=.14 
VAT_LIEU_RIENG={'R_nhua':dict(ten='Tactical Grey Polymer',kieu='nhua',mau='3E4144'),     # nhựa sáng hơn N một chút, đo từ ảnh mẫu
                'R_thep':dict(ten='Light Phosphate Steel',kieu='thep',mau='74787C')}     # thép ốp trên, nòng, báng gập: sáng hơn S, đo từ ảnh mẫu        # bán kính ống đạn

def S(zt,zb,w,vt=.07,vd=.06):
    """Mặt cắt thân: mặt trên phẳng, vai vát trên, hông thẳng, vát dưới."""
    return mc2(zt,zb,w*.55,(w,zt-vt),(w,zb+vd),w*.78)

def xoay_x(o,goc):
    o.data.transform(Matrix.Rotation(math.radians(goc),4,'X'))

def ranh(x1,x2,z,h,y,sau=.045,m='S',g=0):
    """Dao khoét lỗ dài bo hai đầu (lỗ ốp), cắt vào mặt hông ở y."""
    r=h/2;n=3;P=[]
    for i in range(n+1):
        a=math.pi/2+math.pi*i/n;P.append((x1+r+r*math.cos(a),z+r*math.sin(a)))
    for i in range(n+1):
        a=-math.pi/2+math.pi*i/n;P.append((x2-r+r*math.cos(a),z+r*math.sin(a)))
    if g:
        c,s=math.cos(math.radians(g)),math.sin(math.radians(g));xm=(x1+x2)/2
        P=[(xm+(px-xm)*c-(pz-z)*s,z+(px-xm)*s+(pz-z)*c) for px,pz in P]
    return moi(tam,P,sau*2,m,y,0)

# ---------------- thân ----------------
def than_sung():
    bo('than_may')
    tr=[(-.13,S(-.08,-.30,W*.92,.04,.05)),(-.08,S(-.0,-.40,W,.06,.06)),(.16,S(.05,-.47,W)),(.68,S(.19,-.47,W)),(.92,S(.30,-.475,W)),(3.0,S(.30,-.475,W))]
    o=moi(than,tr,'H')
    khoet(o,moi(tam,[(1.9,-.2),(1.9,.14),(2.74,.14),(2.74,-.08),(2.6,-.2)],.12,'H',-W,0),          # cửa thoát vỏ khoét thật (mặt phải)
            ranh(1.28,1.9,.09,.07,-W,.03,'H'))                                                          # khe dài sau cửa thoát vỏ
    hop(1.81,.315,2.18,.04,.2,'H',0,.008)                                                               # ray trên thân
    for i in range(14): hop(.79+i*.157,.343,.085,.03,.21,'H',0,0)
    for q in(-1,1):                                                                                     # núm chốt báng hai bên
        tru((.42,q*(W-.02),-.04),(.42,q*(W+.03),-.04),.085,'H',10);tru((.42,q*(W+.025),-.04),(.42,q*(W+.04),-.04),.06,'H',10);tru((.42,q*(W+.035),-.04),(.42,q*(W+.045),-.04),.025,'D',6)
    dai([(.0,.0),(.03,.11),(.09,.14),(.24,.14),(.3,.1),(.3,.05)],.03,.07,'H')                        # khoen dây đeo trên đuôi
    hop(2.62,-.34,.09,.07,.04,'H',-W-.01,.008)                                                          # nút nhả khóa nòng
    oc(1.0,-.12,W,.03,'H');oc(1.6,-.28,W,.03,'H');oc(.33,-.36,W,.03,'H')
    bo('khoa_nong')
    tien([(1.92,.095),(1.94,.11),(2.72,.11)],'P',10,z=-.03);tien([(2.7,.07),(2.73,.07)],'D',8,z=-.03)
    tam([(2.36,-.06),(2.36,-.17),(2.43,-.2),(2.5,-.17),(2.5,-.06)],.035,'P',-W-.07,.008);hop(2.43,-.12,.1,.08,.12,'P',-W+.0,0)   # tay kéo khóa nòng
    bo('tay_cam')
    tam([(0.12,-0.4),(0.129,-0.52),(0.081,-0.72),(-0.061,-1.03),(-0.194,-1.34),(-0.24,-1.57),(-0.17,-1.67),(0.015,-1.7),(0.3,-1.69),(0.51,-1.58),(0.487,-1.44),(0.479,-1.27),(0.533,-1.04),(0.688,-0.79),(0.812,-0.7),(0.83,-0.4)],.30,'R_nhua',0,.045)
    for i in range(6):                                                                                  # gân ngang sau tay cầm
        z=-.86-.14*i;xb=.12+(z+.72)*.33-.03-.04*min(1,(-z-.5));hop(xb+.15,z,.26,.03,.31,'R_nhua',0,0,-8)
    oc(.0,-1.5,.15,.025,'R_nhua')
    bo('vong_co')
    o=moi(tam,[(.82,-.45),(.82,-.62),(.95,-.8),(1.3,-.84),(1.6,-.71),(1.78,-.52),(1.8,-.45)],.13,'H',0,.012)
    khoet(o,moi(tam,[(.9,-.5),(.92,-.66),(1.04,-.75),(1.3,-.76),(1.43,-.63),(1.4,-.5)],.3,'H',0,0))
    bo('co')
    tam([(1.0,-.44),(1.0,-.52),(.99,-.6),(1.05,-.66),(1.09,-.62),(1.1,-.52),(1.13,-.44)],.05,'S',0,.008)
    bo('nong')
    tien([(2.95,RN),(7.5,RN),(7.52,.152),(7.78,.152)],'R_thep',10);ong(7.78,7.8,.152,.088,'R_thep',10);tien([(7.7,.088),(7.705,.088)],'D',10)
    tam([(7.08,.11),(7.12,.16),(7.58,.16),(7.6,.11)],.1,'R_thep',0,.012)                                       # đế đầu ruồi
    tam([(7.36,.16),(7.41,.34),(7.47,.345),(7.57,.18),(7.57,.16)],.07,'R_thep',0,.01)                          # đầu ruồi
    bo('ong_dan')
    tien([(2.95,RO),(7.7,RO),(7.74,.125),(7.76,.125)],'H',10,z=ZO);tien([(7.755,.05),(7.77,.05)],'S',8,z=ZO)
    tien([(5.94,.15),(5.96,.165),(6.2,.165),(6.22,.15)],'H',10,z=ZO);tien([(6.26,.15),(6.28,.16),(6.36,.16),(6.38,.15)],'H',10,z=ZO)
    tam([(5.98,-.22),(5.98,-.02),(6.18,-.02),(6.18,-.22)],.08,'S',0,.01)                                    # đai nối nòng với ống đạn
    dai([(6.22,-.47),(6.2,-.6),(6.25,-.65),(6.37,-.63),(6.39,-.52),(6.36,-.47)],.025,.03,'S',0,True)       # khoen dây đeo dưới

def op_mac_dinh():
    bo('op_tren')                                                                                       # ốp che nòng có lỗ
    st=lambda zt,w:mc2(zt,-.04,w*.55,(w,zt-.07),(w,.0),w*.85)
    o=moi(than,[(3.0,st(.315,.205)),(3.95,st(.315,.205)),(4.42,st(.24,.195)),(6.12,st(.215,.185)),(6.26,st(.185,.16))],'R_thep')
    d=[]
    for q in(-1,1):
        for i in range(6):
            x=3.2+i*.47;zt=.315 if x<3.9 else .24
            d.append(ranh(x,x+.3,zt-.075,.055,q*.17,.05,'R_thep'))
            d.append(ranh(x+.2,x+.5,.085,.065,q*.205,.04,'R_thep'))
    khoet(o,*d)
    hop(3.26,.335,.32,.05,.16,'R_thep',0,.01)                                                                 # thước ngắm sau trên ốp
    tam([(3.12,.35),(3.15,.47),(3.2,.5),(3.26,.5),(3.28,.42),(3.4,.38),(3.42,.35)],.1,'R_thep',0,.012)
    bo('op_bom')                                                                                        # ốp bơm trượt trên ống đạn
    sb=lambda zt,zb,w:mc2(zt,zb,w*.75,(w,zt-.05),(w,zb+.07),w*.8)
    o=moi(than,[(3.03,sb(-.06,-.47,.21)),(3.08,sb(-.05,-.49,.24)),(4.13,sb(-.05,-.49,.24)),(4.18,sb(-.07,-.47,.21))],'R_nhua')
    d=[]
    for q in(-1,1):
        for r,(z,x0) in enumerate(((-.14,3.16),(-.26,3.3),(-.38,3.16))):
            for x in(x0,x0+.44): d.append(ranh(x,x+.32,z,.055,q*.24,.04,'R_nhua'))
    khoet(o,*d)
    hop(3.6,-.06,1.0,.025,.5,'D',0,0)                                                                   # khe nối ốp bơm với ốp trên

# ---------------- báng ----------------
def bang_gap():
    bo('pk_bang_gap')
    for q in(-1,1):                                                                                     # má kẹp hai bên đuôi thân, chốt xoay ở núm
        tam([(-.14,.06),(.2,.1),(.52,.08),(.6,.0),(.55,-.28),(.3,-.38),(-.02,-.4),(-.14,-.3)],.05,'R_thep',q*(W+.075),.012)
    hop(-.14,-.16,.12,.44,2*W+.2,'R_thep',0,.015)
    for q in(-1,1): tru((.42,q*(W+.1),-.04),(.42,q*(W+.14),-.04),.095,'R_thep',8);tru((.42,q*(W+.135),-.04),(.42,q*(W+.155),-.04),.06,'R_thep',6)
    tay=lambda zt,zb:mc2(zt,zb,.06,(.095,zt-.03),(.095,zb+.03),.07)
    o=moi(than,[(-2.78,tay(-.315,-.70)),(-1.0,tay(-.315,-.69)),(-.2,tay(.04,-.36)),(-.08,tay(.06,-.30))],'R_thep')
    khoet(o,*[moi(tru,(x,-.3,-.5),(x,.3,-.5),.085,'R_thep',6) for x in(-2.33,-2.01,-1.68,-1.36)])
    for q in(-1,1): dai([(-.9,-.53),(-.3,-.25)],.1,.02,'R_thep',q*.1)                                         # gờ dài trên tay trước
    tam([(-2.95,-.32),(-2.77,-.30),(-2.77,-1.3),(-2.83,-1.4),(-2.95,-1.42)],.42,'R_thep',0,.03)                # đế báng
    oc(-2.86,-.5,.21,.03)
    tam([(-2.72,-.68),(-2.72,-.95),(-2.5,-.95),(-2.44,-.68)],.1,'R_thep',0,.012)                                  # chân móc
    dai([(-2.6,-.9),(-2.58,-1.38),(-2.44,-1.6),(-2.17,-1.69),(-1.83,-1.59),(-1.62,-1.36),(-1.56,-1.26)],.1,.1,'R_thep',0,False,.012)
def bang_co_dinh():
    bo('pk_bang_co_dinh')
    s=lambda zt,zb,w:mc2(zt,zb,w*.6,(w,zt-.08),(w,zb+.09),w*.7)
    tr=[(-.07,s(.12,-.47,.19)),(-.45,s(.07,-.48,.18)),(-.8,s(-.02,-.55,.18)),(-1.3,s(-.05,-.74,.2)),(-2.0,s(-.07,-1.02,.21)),(-2.4,s(-.10,-1.2,.22)),(-2.88,s(-.12,-1.31,.22))]
    o=moi(than,tr,'R_nhua')
    khoet(o,*[moi(tam,[(-2.25,-.45),(-2.25,-.82),(-1.8,-.76),(-1.8,-.45)],.08,'R_nhua',q*.215,0) for q in(-1,1)])
    s0=tr[-1][1];than([(-2.89,no(s0,-.005)),(-3.12,no(s0,-.015))],'R_nhua')                                    # đế cao su
    for i in range(8):
        for q in(-1,1): hop(-3.0,-.3-.13*i,.14,.05,.03,'D',q*.215,0)
    for z in(.0,-.3): tien([(-.075,.08),(-.066,.08)],'D',6,z=z)
    dai([(-2.42,-1.18),(-2.42,-1.32),(-2.3,-1.32),(-2.28,-1.15)],.025,.04,'S')
def cam_ar():
    bo('pk_cam_ar')
    tam([(.05,-.43),(.83,-.40),(.87,-.51),(.77,-.76),(.59,-.98),(.4,-1.2),(.2,-1.66),(.2,-1.71),(-.23,-1.85),(-.3,-1.6),(-.19,-1.27),(-.05,-.9),(.05,-.54)],.28,'R_nhua',0,.04)
    for q in(-1,1): tam([(.12,-.8),(-.1,-1.5),(.15,-1.6),(.42,-1.05)],.02,'R_nhua',q*.14,.006)

# ---------------- ốp thay ----------------
def op_gan():
    bo('pk_op_gan')
    s=lambda zt,zb,w:mc2(zt,zb,w*.7,(w,zt-.06),(w,zb+.1),w*.65)
    than([(3.03,s(.02,-.4,.2)),(3.08,s(.08,-.61,.25)),(4.4,s(.08,-.65,.25)),(5.0,s(.04,-.65,.24)),(5.28,s(-.08,-.56,.2)),(5.38,s(-.16,-.48,.16))],'N')
    for i in range(9): hop(3.2+i*.15,-.29,.05,.64,.53,'N',0,.008)                                      # gân dọc
    tien([(5.36,.15),(5.38,.16),(5.52,.16),(5.54,.14)],'N',10,z=ZO);tien([(5.535,.1),(5.542,.1)],'D',10,z=ZO)
    tru((5.12,-.26,-.4),(5.12,-.24,-.4),.025,'D',6)
def op_ray():
    bo('pk_op_ray');zc=-.165
    o=moi(than,[(3.03,mc(.2,-.53,.23,.55,.55,.25,.25)),(5.3,mc(.2,-.53,.23,.55,.55,.25,.25))],'S')
    d=[]
    for q in(-1,1):
        for i in range(4): d.append(ranh(3.75+i*.36,4.03+i*.36,.07,.055,q*.2,.06,'S'))
        d.append(ranh(3.15,3.6,zc,.055,q*.23,.03,'S'))
    khoet(o,*d)
    for a in(0,90,180,270):                                                                             # ray bốn mặt
        k=len(bo_nay());hop(4.45,.0,1.6,.03,.15,'S',0,0);[hop(3.7+i*.136,.03,.07,.035,.2,'S',0,0) for i in range(12)]
        for b in bo_nay()[k:]:
            b.data.transform(Matrix.Translation((0,0,zc))@Matrix.Rotation(math.radians(a),4,'X')@Matrix.Translation((0,0,.365 if a in(0,180) else .23)))
    hop(5.302,zc,.004,.58,.36,'D',0,0)                                                                  # lòng ốp tối ở mặt trước
    oc(3.75,zc,.23,.03,'S');oc(5.18,zc,.23,.03,'S')

# ---------------- đầu nòng riêng của khẩu ----------------
def mo_vit():
    bo('pk_dau_mo_vit');x=7.72
    tien([(x,.165),(x+.02,.19),(x+.12,.19),(x+.13,.175),(x+.16,.175),(x+.17,.19),(x+.24,.19),(x+.25,.175),(x+.28,.175),(x+.29,.19),(x+.5,.19)],'S',10)
    e=lambda hw,hh:[(-hw*.55,hh),(hw*.55,hh),(hw,hh*.4),(hw,-hh*.4),(hw*.55,-hh),(-hw*.55,-hh),(-hw,-hh*.4),(-hw,hh*.4)]
    sec=lambda hw,hh:[(z,y) for y,z in e(hw,hh)]
    o=moi(than,[(x+.48,[(y,z) for y,z in e(.18,.18)]),(x+.7,[(y,z) for y,z in e(.2,.12)]),(x+1.65,[(y,z) for y,z in e(.42,.055)])],'S')
    khoet(o,moi(hop,x+1.3,0,.85,.03,1.0,'S',0,0))                                                      # miệng loe tách hai lá
    for i in range(3): hop(x+1.15,.05,.75,.012,.04,'D',(i-1)*.13,0)
def rang_cua():
    bo('pk_dau_rang_cua');x=7.72
    o=moi(tien,[(x,.17),(x+.02,.19),(x+.86,.19)],'S',8)
    d=[ranh(x+.2+i*.2,x+.32+i*.2,0,.11,q*.19,.04,'S') for q in(-1,1) for i in range(3)]
    d+=[moi(tru,(x+.25+i*.2,0,.15),(x+.25+i*.2,0,.25),.04,'S',8) for i in range(3)]
    khoet(o,*d)
    for i in range(6):
        k=len(bo_nay());tam([(x+.86,.12),(x+.86,.19),(x+.99,.185),(x+.95,.12)],.09,'S',0,.006)
        for b in bo_nay()[k:]: xoay_x(b,i*60)
    ong(x+.84,x+.86,.13,.09,'S',8);tien([(x+.6,.09),(x+.61,.09)],'D',8)

# ---------------- thước ngắm sau gắn ray ----------------
def kinh_thuoc():
    bo('pk_kinh_thuoc');z=.355
    hop(1.22,z+.035,1.05,.07,.28,'S',0,.014)
    for q in(-1,1): hop(1.22,z-.02,1.05,.07,.05,'S',q*.15,.008)                                         # hàm kẹp ray
    tam([(.7,z+.07),(.7,z+.26),(.77,z+.34),(.9,z+.34),(1.02,z+.2),(1.35,z+.15),(1.5,z+.07)],.24,'S',0,.018)
    for q in(-1,1): tam([(.7,z+.26),(.75,z+.46),(.86,z+.46),(.93,z+.31)],.05,'S',q*.095,.01)            # tai che hai bên
    tru((.79,0,z+.37),(.74,0,z+.37),.055,'S',8);tru((.745,0,z+.37),(.735,0,z+.37),.024,'D',6)             # lỗ ngắm
    tru((.86,-.11,z+.22),(.86,-.2,z+.22),.08,'S',10);tru((.86,-.195,z+.22),(.86,-.215,z+.22),.05,'S',10)  # núm chỉnh
    oc(1.6,z-.01,.15,.03)

# ---------------- khai báo ----------------
PK={'bang_gap':bang_gap,'bang_co_dinh':bang_co_dinh,'cam_ar':cam_ar,'op_gan':op_gan,'op_ray':op_ray,'dau_mo_vit':mo_vit,'dau_rang_cua':rang_cua,'kinh_thuoc':kinh_thuoc}
GAN={'kinh':(1.81,0,.36),'dau':(7.8,0,0,.152)}
DUNG_CHUNG={'kinh_holo':'holo','kinh_cham_do':'phan_xa','dau_giam_thanh':'giam_thanh'}
def dung(ds):
    than_sung();op_mac_dinh()
    so=set(ds)==set(BAY)
    for p in ds:
        if p in PK: PK[p]()
        elif p in DUNG_CHUNG:
            bo('pk_'+p);C.lap(DUNG_CHUNG[p],GAN[p.split('_')[0]])
    if not so:
        if any(p.startswith('op_') for p in ds): xoa_bo('op_tren');xoa_bo('op_bom')
        if 'cam_ar' in ds: xoa_bo('tay_cam')
TEN_KHAU='Khẩu 10: shotgun chiến thuật (kiểu SPAS-12)'
DAI=7.8
CAU_HINH={'mac_dinh':['bang_gap'],
          'bom_gan':['bang_co_dinh','op_gan','cam_ar','kinh_thuoc','dau_rang_cua'],
          'ray':['bang_gap','op_ray','kinh_holo','dau_mo_vit'],
          'tran':[]}
# chỗ của từng phụ kiện trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_gap':((.42,-.24,-.04),(322,207)),'bang_co_dinh':((-.07,0,-.17),(296,386)),'cam_ar':((.4,0,-.45),(250,474)),
     'op_gan':((5.45,0,ZO),(1097,222)),'op_ray':((5.3,0,-.165),(1030,320)),
     'dau_mo_vit':((7.8,0,0),(1105,512)),'dau_rang_cua':((7.8,0,0),(1087,592)),'kinh_thuoc':((1.22,0,.355),(480,180))}
THAO=dict(tay_cam=(-.25,0,-1.2),vong_co=(0,0,-.9),co=(0,0,-1.5),khoa_nong=(0,0,1.2),nong=(1.6,0,.75),ong_dan=(1.0,0,-1.4),
          op_tren=(.4,0,1.5),op_bom=(.5,0,-1.0),bang=(-1.5,0,0),cam=(-.25,0,-1.2),op=(.5,0,-1.0),dau=(1.6,0,0),kinh=(0,0,1.1))
MO=dict(khoa_nong=(-.55,0,0),op_bom=(.55,0,0),op=(.55,0,0))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 15,6 độ, gần như chiếu song song.
# Mốc a: tâm miệng nòng. b: trục nòng tại mặt sau thân máy, ngoại suy theo trục nòng (đo ở mép trên, mép dưới nòng và ống đạn).
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=15.6,xa=100.0,nhin=(3.9,0,0),a=(7.8,0,0),b=(0,0,0),pa=(1022,450),pb=(447.2,326.6),luoi=(-.4,8.0,-1.8,.8),den=((3.9,0,0),9.0))

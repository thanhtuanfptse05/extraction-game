"""P90 (tên làm việc): tiểu liên bullpup, băng đạn nằm ngang trên lưng súng, khung ngắm có ray liền thân.
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY (thiet-ke-2/sung/20-khau/anh-mau/06-p90.png) bằng do/luoi.py và
ảnh có thước điểm ảnh; không lấy từ khẩu khác. x = 0 ở đuôi đế báng mỏng, tâm miệng nòng (đầu chụp lửa) ở x = 5,0.
Số thật đối chiếu: dài 500 mm, băng 50 viên nằm ngang. Ảnh mẫu thấp hơn súng thật (cao 155 mm thay vì 210 mm): làm theo ảnh.
Bề dày ngang (Y) là số ước theo súng thật: báng 52 mm, thân dưới 42 mm, khung ngắm 48 mm, băng đạn 48 mm.
Chất: N nhựa thân, S thép, D đen, C đồng (đạn), R_trong nhựa trong của băng đạn thấy đạn.
Bộ phận gốc: de_bang, than, lay_bang, khung_ngam, nong, dau_loe, can_len_dan, co.
Phụ kiện riêng của khẩu (dựng sẵn ở vị trí lắp): pk_bang_dem (đế báng dày), pk_dan_trong, pk_dan_den, pk_khung_ray (khung ray trên),
pk_nong_dai (nòng dài có chụp lửa riêng). Kính, giảm thanh, chụp lửa, hãm giật dùng chung: không dựng ở đây, chỉ khai GAN.

Tự kiểm 25/12/2026: thân trùng ảnh mẫu 88,3% (do/chong.py, vùng 380,290,870,525); tam giác trần 2.692, mặc định 3.512, đủ kính và giảm thanh
4.610; phụ kiện lớn nhất pk_khung_ray 780; cạnh hở 0.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu thấp hơn súng thật (cao 171 mm thay vì 210 mm); dựng theo ảnh.
- Cửa sổ khung ngắm, lỗ ngón cái và lỗ cò khoét xuyên thẳng như súng thật; ảnh mẫu thấy xuyên qua rộng hơn (vẽ không đúng phối cảnh), nên phần
  trùng hụt chủ yếu nằm ở ba lỗ này và ở mép đuôi khung ngắm.
- Phụ kiện bày rời trong ảnh mẫu nhỏ hơn tỉ lệ thân (băng đạn trong ảnh dài khoảng 220 mm). Băng đạn dựng dài 293 mm cho vừa rãnh;
  khung ray trên dựng theo chiều dài khung ngắm. Ảnh không cho thấy khung ray bắt vào thân thế nào: tạm cho tai bắt xuống mặt thân.
- Đạn trong băng là lăng trụ 6 cạnh, 2 hàng so le, 33 viên thấy được (súng thật 50): giữ dưới trần 800 tam giác của một phụ kiện.
- Màu: mặt hông khối báng tối hơn ảnh mẫu 14 đến 17 trên 255 (ngưỡng 15); lưng báng và ray sáng hơn khoảng 32 do đèn phòng chụp chung.
- Lược so với ảnh: chữ, các ốc nhỏ dày đặc (giữ 7 ốc), đĩa chọn chế độ bắn dưới cò, rãnh trượt và thanh dẫn chi tiết trong rãnh băng đạn.
- Vị trí mở của băng đạn vẽ ở chỗ đã rút lùi; đường nhấc đuôi rồi rút chưa khai (MO chỉ có tịnh tiến hoặc xoay quanh trục nòng)."""
from kit import *
import math
import phu_kien_chung as C
VAT_LIEU_RIENG={'R_trong':dict(ten='Smoked Clear Polymer',kieu='trong',mau='4A4036',mo=.5)}
W_BANG,W_THAN,W_KHUNG,W_DAN=.25,.2,.24,.22     # nửa bề dày (số ước)
Z_RANH=.12                                       # mặt trên thân dưới = đáy rãnh nằm của băng đạn

# ---------------- thân ----------------
def bao_bang(zt,zb,w=W_BANG):
    """Mặt cắt báng: lưng tròn vát rộng, hông phẳng, đáy vát nhỏ."""
    return mc2(zt,zb,w*.38,(w*.9,zt-.12),(w,zb+.07),w*.78)
def than_sung():
    bo('than')
    # khối báng phía sau: lưng hơi dâng về trước, mặt trước bậc xuống rãnh băng đạn
    than([(.07,bao_bang(.33,-.69)),(.14,bao_bang(.335,-.71)),(1.0,bao_bang(.35,-.715)),(1.46,bao_bang(.36,-.715))],'N')
    # thân dưới: tay cầm, lỗ ngón cái, lỗ cò, chặn tay trước (một tấm nhựa, khoét thật)
    P=[(1.36,Z_RANH),(4.52,Z_RANH),(4.52,-.12),(4.56,-.17),(4.56,-.47),(4.52,-.53),(4.47,-.52),(4.43,-.42),(4.4,-.33),(4.2,-.33),(4.15,-.42),
       (4.06,-.64),(3.95,-.79),(3.85,-.89),(3.75,-.93),(3.38,-.93),(3.3,-.88),(3.27,-.59),(3.2,-.59),(3.1,-.66),(2.94,-.77),(2.8,-.85),
       (2.62,-.91),(2.4,-.93),(2.1,-.925),(1.95,-.88),(1.8,-.82),(1.62,-.76),(1.45,-.73),(1.36,-.715)]
    o=moi(tam,P,2*W_THAN,'N',0,.05)
    khoet(o,moi(tam,[(1.88,-.3),(1.92,-.2),(2.05,-.16),(2.4,-.15),(2.62,-.16),(2.73,-.22),(2.75,-.36),(2.68,-.47),(2.5,-.53),(2.3,-.57),(2.1,-.53),(1.95,-.45)],1,'N',0,0),   # lỗ ngón cái
            moi(tam,[(3.42,-.3),(3.47,-.17),(3.6,-.14),(3.75,-.17),(3.85,-.26),(3.86,-.41),(3.78,-.52),(3.6,-.54),(3.47,-.46)],1,'N',0,0))                    # lỗ ngón trỏ, trước cò
    # gờ dọc thân trên dưới rãnh băng đạn (rãnh trượt tay kéo)
    for q in(-1,1): tam([(1.40,Z_RANH),(4.5,Z_RANH),(4.5,.02),(1.40,.02)],.03,'N',q*(W_THAN+.01),.008)
    for q in(-1,1): hop(2.95,.075,3.0,.025,.012,'D',q*(W_THAN+.026),0)
    for x,z in((.12,.1),(.65,.06),(.4,-.56),(1.2,-.6)): oc(x,z,W_BANG,.022,'S')
    for x,z in((2.95,-.25),(2.9,-.75),(3.95,-.65)): oc(x,z,W_THAN,.022,'S')
    for q in(-1,1): hop(.75,-.13,1.36,.018,.012,'D',q*(W_BANG+.002),0)             # đường ráp dọc khối báng
    for q in(-1,1): hop(.36,-.6,.2,.035,.012,'D',q*(W_BANG+.002),0)               # khe dây đeo sau
    bo('de_bang')      # đế báng mỏng liền thân trong ảnh mẫu (thay bằng pk_bang_dem)
    tam([(0,.29),(.025,.33),(.08,.34),(.08,-.7),(.02,-.69),(0,-.65)],2*W_BANG-.01,'N',0,.02)
    bo('lay_bang')     # lẫy giữ băng đạn ở mặt trước khối báng
    for q in(-1,1): tam([(1.40,.17),(1.40,.33),(1.5,.33),(1.55,.26),(1.55,.17)],.05,'N',q*(W_BANG-.035),.01)
    bo('co')
    tam([(3.56,-.12),(3.62,-.12),(3.6,-.3),(3.57,-.36),(3.54,-.34),(3.56,-.24)],.05,'S',0,.008)
    bo('can_len_dan')  # tay kéo lên đạn hai bên, trượt lùi theo rãnh
    for q in(-1,1):
        tru((4.2,q*(W_THAN+.03),-.04),(4.2,q*(W_THAN+.09),-.04),.06,'N',8);tru((4.2,q*(W_THAN+.085),-.04),(4.2,q*(W_THAN+.095),-.04),.03,'D',6)
        hop(4.2,.03,.08,.1,.04,'N',q*(W_THAN+.03),0)

def khung_ngam():
    """Khung ngắm liền ray: hai vách hông có cửa sổ, cầu trên, ray trên cùng. Lòng rỗng cho băng đạn chạy qua."""
    bo('khung_ngam')
    # vách: đuôi cong dựng gần đứng, mép trên thấp ở đoạn sau (khe dưới ray), trụ trước cao bằng ray
    P=[(2.8,.02),(2.84,.25),(2.9,.42),(2.98,.55),(3.04,.56),(3.45,.56),(3.5,.6),(4.2,.6),(4.23,.7),(4.38,.7),(4.52,.58),(4.52,.02)]
    o=moi(tam,P,2*W_KHUNG,'N',0,.025)
    khoet(o,moi(hop,3.7,.32,1.9,.4,2*W_KHUNG-.08,'N',0,0),                                    # lòng khung, băng đạn nằm trong
            moi(tam,[(3.44,.17),(3.37,.25),(3.37,.38),(3.43,.47),(3.56,.52),(4.25,.52),(4.25,.17)],1,'N',0,0),   # cửa sổ lớn hai bên, mép sau cong
            moi(tam,[(4.3,.22),(4.44,.22),(4.44,.37),(4.3,.37)],1,'N',0,0))                     # cửa sổ nhỏ ở trụ trước
    tam([(2.9,.55),(3.02,.55),(3.02,.66),(2.9,.66)],.22,'N',0,.01)                           # chân sau của ray
    tam([(2.9,.62),(4.23,.62),(4.23,.7),(2.9,.7)],.2,'N',0,.008)                             # đế ray
    for i in range(11): hop(2.98+i*.115,.72,.066,.04,.22,'N',0,0)                               # răng ray
    tru((4.32,-W_KHUNG+.01,.52),(4.32,-W_KHUNG-.04,.52),.05,'N',8);tru((4.32,-W_KHUNG-.035,.52),(4.32,-W_KHUNG-.045,.52),.02,'D',6)  # núm chỉnh
def nong_ngan():
    bo('nong');tien([(4.3,.06),(4.74,.06)],'S',8);tien([(4.48,.1),(4.54,.1),(4.57,.085)],'S',8)
    bo('dau_loe')     # chụp lửa của nòng trong ảnh mẫu (đầu nòng dùng chung lắp thay chỗ này)
    o=moi(tien,[(4.72,.08),(4.76,.1),(4.79,.1),(4.8,.085),(4.82,.085),(4.83,.1),(5.0,.1)],'S',8)
    khoet(o,*[moi(hop,4.92,0,.11,.035,.4,'S',0,0,0) for _ in range(1)],moi(tam,[(4.86,-.017),(4.97,-.017),(4.97,.017),(4.86,.017)],.4,'S',0,0))
    tien([(4.995,.065),(5.0,.065)],'D',8)
# ---------------- phụ kiện riêng ----------------
def bang_dem():
    """Đế báng dày, lưng cong, thay đế mỏng."""
    bo('pk_bang_dem');w=W_BANG+.01
    s=lambda zt,zb,k:mc2(zt,zb,w*.55*k,(w*.95*k,zt-.06),(w*k,zb+.06),w*.7*k)
    than([(-.30,s(.16,-.55,.86)),(-.25,s(.25,-.63,.97)),(-.04,s(.28,-.66,1)),(.08,s(.275,-.645,1))],'N')
    hop(-.05,-.19,.01,.82,2*w+.012,'D',0,0)                      # đường ráp giữa đệm và đế
    for z in(.12,-.45): tru((-.15,-w-.01,z),(-.15,-w+.02,z),.03,'D',6)
def _dan(trong):
    x0,x1,zb,zt=1.47,4.4,Z_RANH+.005,.47
    s=lambda d:mc2(zt+d,zb-d,W_DAN*.86,(W_DAN,zt-.035),(W_DAN,zb+.03),W_DAN*.86)
    if trong:
        than([(x0+.08,s(0)),(x1-.12,s(0)),(x1-.05,mc2(zt-.02,zb+.02,W_DAN*.8,(W_DAN-.01,zt-.06),(W_DAN-.01,zb+.06),W_DAN*.8)),(x1,mc2(zt-.07,zb+.07,W_DAN*.7,(W_DAN-.03,zt-.12),(W_DAN-.03,zb+.12),W_DAN*.7))],'R_trong')
        for i in range(17):           # đạn nằm ngang hai hàng so le, thấy qua vỏ trong
            for h,zz in((0,.215),(1,.33)):
                x=x0+.2+i*.148+h*.074
                if x<x1-.15: tru((x,-W_DAN+.025,zz),(x,W_DAN-.025,zz),.058,'C',6)
    else:
        than([(x0+.08,s(0)),(x1-.18,s(0)),(x1-.08,mc2(zt-.03,zb,W_DAN*.8,(W_DAN-.01,zt-.07),(W_DAN,zb+.03),W_DAN*.86)),(x1,mc2(zt-.1,zb+.04,W_DAN*.6,(W_DAN-.04,zt-.14),(W_DAN-.02,zb+.07),W_DAN*.7))],'N')
        for q in(-1,1): hop(2.9,zt-.005,2.2,.012,.01,'D',q*.08,0)
        for zz in(.24,.34): tru((x1-.06,-.1,zz),(x1-.06,.1,zz),.05,'C',6)
    than([(x0,s(.012)),(x0+.1,s(.012))],'N')                     # nắp đáy băng đạn phía sau
def dan_trong(): bo('pk_dan_trong');_dan(True)
def dan_den(): bo('pk_dan_den');_dan(False)
def khung_ray():
    """Khung ray trên: ray dài, hai tấm hông khoét rãnh dài, tai bắt vít hai đầu. Thay khung ngắm liền thân."""
    bo('pk_khung_ray')
    tam([(2.62,.585),(4.5,.585),(4.5,.635),(2.62,.635)],.22,'N',0,.008)
    for i in range(12): hop(2.73+i*.148,.655,.08,.04,.24,'N',0,0)
    for q in(-1,1):
        o=moi(tam,[(2.6,.6),(4.5,.6),(4.55,.5),(4.55,.32),(2.6,.32)],.04,'N',q*(W_KHUNG-.02),.01)
        khoet(o,*[moi(tam,[(a,.42),(b,.42),(b,.5),(a,.5)],.2,'N',q*(W_KHUNG-.02),0) for a,b in((2.78,3.15),(3.3,3.75),(3.9,4.35))])
        tam([(2.62,.34),(2.75,.34),(2.75,Z_RANH-.02),(2.62,Z_RANH-.02)],.04,'N',q*(W_KHUNG-.02),.01)          # tai sau
        tam([(4.38,.34),(4.52,.34),(4.52,Z_RANH-.02),(4.38,Z_RANH-.02)],.04,'N',q*(W_KHUNG-.02),.01)          # tai trước
def nong_dai():
    """Nòng dài: đoạn sau to, vai thắt, đoạn trước thon, chụp lửa riêng."""
    bo('pk_nong_dai');tien([(4.3,.07),(4.95,.07),(4.98,.085),(5.06,.085),(5.09,.06),(6.15,.06)],'S',8);tien([(4.5,.1),(4.56,.1),(4.58,.085)],'S',8)
    o=moi(tien,[(6.12,.075),(6.15,.09),(6.4,.09)],'S',8)
    khoet(o,moi(tam,[(6.24,-.016),(6.37,-.016),(6.37,.016),(6.24,.016)],.4,'S',0,0))
    tien([(6.395,.06),(6.4,.06)],'D',8)
PK=dict(bang_dem=bang_dem,dan_trong=dan_trong,dan_den=dan_den,khung_ray=khung_ray,nong_dai=nong_dai)
THAY={'bang_dem':['de_bang'],'khung_ray':['khung_ngam'],'nong_dai':['nong','dau_loe']}   # phụ kiện lắp thay bộ phận gốc
def dung(ds):
    than_sung();khung_ngam();nong_ngan()
    bay=set(ds)==set(BAY)           # kiểu "so": ảnh mẫu bày thân trần và mọi phụ kiện rời, không bỏ bộ phận gốc
    for p in ds:
        n,l=p.split('_',1)
        if p in PK: PK[p]()
        elif n in('kinh','dau'): bo('pk_'+p);C.lap(l,GAN[n])          # kính, đầu nòng dùng chung (phu_kien_chung.py)
        if n=='dau': xoa_bo('dau_loe')
        if not bay:
            for t in THAY.get(p,[]): xoa_bo(t)

TEN_KHAU='P90 (tên làm việc): tiểu liên bullpup băng đạn trên lưng'
DAI=5.0
CAU_HINH={'mac_dinh':['bang_dem','dan_trong'],'nong_dai':['bang_dem','dan_den','khung_ray','nong_dai'],
          'giam_thanh':['bang_dem','dan_trong','kinh_holo','dau_giam_thanh'],'tran':[]}
# Chỗ gắn đồ dùng chung: kinh = giữa mặt trên ray; dau = tâm miệng nòng ở đầu ren (đầu nòng dùng chung lắp thay dau_loe), bán kính nòng.
GAN={'kinh':(3.6,0,.74),'dau':(4.74,0,0,.06)}
# neo từng phụ kiện: điểm trên súng và điểm ảnh tương ứng trên ảnh mẫu 1344x756 (ảnh mẫu bày rời)
BAY={'bang_dem':((-.3,0,-.2),(92,250)),'khung_ray':((3.55,0,.6),(235,232)),'dan_trong':((1.47,0,.47),(140,560)),'dan_den':((1.47,0,.47),(445,640)),
     'nong_dai':((5.35,0,0),(1160,357))}
THAO=dict(de_bang=(-.5,0,0),bang=(-.7,0,0),lay_bang=(0,0,.9),khung_ngam=(0,0,1.0),khung=(0,0,1.0),dan=(0,0,.55),nong=(1.2,0,0),dau_loe=(1.9,0,0),
          can_len_dan=(0,0,-1.2),co=(0,0,-1.3))
MO=dict(dan=(-1.7,0,.3),can_len_dan=(-.75,0,0))  # băng đạn nhấc đuôi lên rồi rút lùi ra khỏi rãnh (vẽ ở vị trí đã rút); tay kéo lùi hết hành trình
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song.
# Mốc a: tâm mặt chụp lửa (855, 439); mốc b: trục nòng ở đuôi súng, suy từ mép đuôi bên phải và hướng trục nòng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(2.5,0,0),a=(5.0,0,0),b=(0,0,0),pa=(855,439),pb=(407.5,336.5),luoi=(-.2,5.4,-1.6,1.4),
             den=((2.8,0,-.5),9.0),vung_than=(380,290,870,525))

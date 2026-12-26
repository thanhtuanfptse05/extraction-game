"""Khẩu 6: P90 (tên làm việc; tên trong game đặt sau). Tiểu liên bullpup, băng đạn nằm ngang trên lưng, khung ngắm có ray liền thân.
Lượt 3 (26/12/2026): dựng lại kiểu mặt vát theo chuẩn khớp (khung mục 7, khop.py), chi tiết mảnh in từ bản nét (NET).
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/06-p90.png), góc máy 32/22 độ kiểm bằng bảy mốc (MOC, goc_may.py kiem).
1 = 100 mm; x = 0 ở đuôi đế báng, mặt chụp lửa ở x = 5,0 (500 mm như súng thật), z = 0 trục nòng, bên phải súng là -Y.

Bộ phận gốc: than (vỏ báng và tay cầm), mang (máng nằm của băng đạn, chạy từ nắp sau tới đầu nòng), lay_bang, co, chot_an_toan, can_len_dan. Vỏ đạn văng xuống dưới qua cửa sau tay cầm, đúng súng thật; hai hông đối xứng vì súng thật dùng được cả hai tay.
Chỗ gắn: Mount_Optic, Mount_Muzzle, Mount_Mag (đáy máng, hướng ra là LÊN), Mount_Stock (mặt sau vỏ báng: đế báng), và hai chỗ riêng của khẩu:
Mount_Top (khung trên: khung ngắm có ray, hoặc khung ray) và Mount_Barrel (nòng ngắn, nòng dài). Ray nằm trên khung, cổ nòng nằm trên nòng,
nên kính và đầu nòng dời theo hai món đó (DIEM_THEO). Mọi món dựng quanh gốc = điểm gắn.

Bài học của bản 1: góc máy phải kiểm bằng thứ không dùng để suy ra nó; phần trăm trùng bóng dáng cao vẫn che được một thân phẳng như tấm bìa.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang của tay cầm và báng là số ước; ray, băng đạn, mặt trước đo được từ cạnh ngang trong ảnh.
- Băng đạn dài 256 mm cho vừa máng giữa nắp sau và trụ trước (súng thật khoảng 276); băng trong thấy 29 viên, súng thật 50.
- Nòng dài: ảnh vẽ cổ sau dài 23 mm, phần đó khuất trong thân nên không dựng; phần còn lại thu đều 0,8 theo cỡ nòng thật, chụp lửa sáu khe tách thành món đầu nòng.
- Tai của khung ray dài hơn ảnh khoảng 25 mm để với tới thân: ảnh không cho thấy khung bắt vào đâu.
- Băng đạn trong là ba lưới: nắp và gân, 29 viên đạn (pk_dan_trong_vien, ẩn khi băng cạn), vỏ khói (pk_dan_trong_kinh). In bằng `python tools/models/sung/khau/p90.py`, không bằng in_chi_tiet.py.
  chup.py báo "CŨ" cho món này vì đếm cả lớp vỏ; bỏ qua. Mặt trên băng đạn sáng hơn ảnh mẫu khoảng 40 tới 70 trên 255 vì vỏ bóng bắt đèn phòng chụp.
- Đường ghép dọc giữa nắp sau và máng (x = 1,555) không có trong ảnh mẫu: hai bộ phận rời gặp nhau ở đó."""
import os,sys;sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]
from kit import *
import math
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X
from mathutils import Matrix,Vector
TEN_KHAU='P90';DAI=5.0
LOP='lien'
X_MAG,Z_MAG=2.84,.172                             # Mount_Mag: giữa đáy băng đạn, trên mặt máng
KHOP=dict(dan=dict(sau=.045,rong=(1.29,.24)),     # máng: băng nằm trên máng, chỉ vành nhả đạn tròn chìm xuống hốc 4 mm
          bang=dict(sau=.01,rong=(.60,.27)),nong=dict(sau=.10,rong=(.11,.11)))      # đế báng: áp phẳng vào mặt sau vỏ, bắt bằng hai vít
X_BANG,X_NONG=.14,4.64                            # mặt sau vỏ báng, miệng ổ nòng
MUI=dict(ngan=4.80,dai=6.28)                      # miệng nòng (mặt cổ nòng) của từng nòng
DIEM={'Mount_Optic':(3.78,0,.81),'Mount_Muzzle':(4.80,0,0),'Mount_Mag':((X_MAG,0,Z_MAG),(0,0,1),(1,0,0)),'Mount_Stock':(X_BANG,0,-.25),
      'Mount_Top':((3.25,0,.62),(0,0,1),(1,0,0)),'Mount_Barrel':((X_NONG,0,0),(1,0,0),(0,0,1)),
      'Grip':(2.40,0,-.85),'SupportHand':(3.55,0,-.80),'MuzzlePoint':(4.80,0,0),'EjectPoint':((1.64,0,-.86),(0,0,-1),(1,0,0)),'AimPoint':(2.6,0,1.05)}
TRUC_MON={'Mount_Mag':((0,0,1),(1,0,0)),'Mount_Top':((0,0,1),(1,0,0))}     # món dựng theo trục súng, chỉ dời
CHO_THEM={'khung':'Mount_Top','nong':'Mount_Barrel'}
DIEM_THEO={'nong':{l:{'Mount_Muzzle':(x,0,0),'MuzzlePoint':(x,0,0)} for l,x in MUI.items()},'khung':{l:{'Mount_Optic':(3.78,0,.81)} for l in('ngam','ray')}}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['loe','khe','giam_thanh','chup_lua','ham_giat'],dan=['trong','den'],bang=['mong','day'],khung=['ngam','ray'],nong=['ngan','dai'])
MAC_DINH=dict(khung='ngam',nong='ngan',dau='loe',dan='trong',bang='mong')
KINH_CAO=False
TEN_CHO={'khung':'Khung trên','bang':'Đế báng','nong':'Nòng'}
TEN_MON={'dau_loe':'Chụp lửa gốc','dau_khe':'Chụp lửa sáu khe','nong_ngan':'Nòng ngắn','nong_dai':'Nòng dài','khung_ngam':'Khung ngắm liền ray','dan_trong':'Băng nhựa trong','dan_den':'Băng nhựa đen','bang_mong':'Đế mỏng','bang_day':'Đế cao su dày','khung_ray':'Khung ray'}
TEN_CAU_HINH={'mac_dinh':'Mặc định','nong_dai':'Nòng dài, khung ray','giam_thanh':'Giảm thanh, chấm đỏ','can_chien':'Kính toàn ảnh, chụp lửa'}
MOC=[((5,0,0),(854.4,438.8),'tâm mặt chụp lửa'),((4.52,-.106,.81),(799.6,344.4),'góc trước phải ray'),((4.52,.106,.81),(811,338.4),'góc trước trái ray'),
     ((3.05,-.106,.81),(666.6,320),'góc sau phải ray'),((3.05,.106,.81),(678,311),'góc sau trái ray'),((4.59,-.12,-.60),(808,494),'mũi chặn tay phía trước'),((1.37,-.19,-.81),(507,443),'góc dưới trước mảng báng')]
VAT_LIEU_RIENG={'R_than':dict(ten='P90 Body Polymer',kieu='nhua',mau='484A4C'),'R_mang':dict(ten='Receiver Polymer',kieu='nhua',mau='4A4B4C'),'R_thep':dict(ten='Barrel Steel',kieu='thep',mau='55575A'),
                'R_ray':dict(ten='Rail Frame Aluminium',kieu='thep',mau='55575A'),'R_den':dict(ten='Black Magazine Polymer',kieu='nhua',mau='2C2E31'),'R_su':dict(ten='Butt Rubber',kieu='nhua',mau='3E3F40'),
                'R_dan':dict(ten='Brass Behind Smoke',kieu='thep',mau='EBCF9C'),'R_gan':dict(ten='Clear Polymer Edge',kieu='nhua',mau='A48F78'),
                'R_trong':dict(ten='Smoked Clear Polymer',kieu='trong',mau='37332F',mo=.5),'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='131415')}
# ---------------- phép dựng nhỏ của tệp này ----------------
def _Y(P,y1,y2,vat=0): return H.dun(P,y1,y2,'y',vat)
def _hcn(x1,x2,z1,z2,c=0,goc=None): P=[(x1,z1),(x2,z1),(x2,z2),(x1,z2)];return H.cham(P,c,goc) if c else P
def _dx(nua):
    """Mặt cắt đối xứng từ nửa bên trái [(y,z)...] kể từ giữa lưng xuống bụng."""
    return list(nua)+[(-y,z) for y,z in nua[::-1]]
def _vong(R):
    n=len(R[0]);m=len(R);return H._ob([p for r in R for p in r],[(a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i) for a in range(m-1) for i in range(n)]+[tuple(range(n)),tuple((m-1)*n+i for i in range(n))])
def _dua(o,m,goc=1.5):
    n,h=H.don(o,.0015,goc);assert h==0,f'{CUR[0]}: {h} cạnh hở';return them(o,m)
def _vom(tram,day):
    """Dải uốn thành vòm qua lưng súng: tram=[(y,z,x_sau,x_trước)] đi từ chân này sang chân kia; dày `day` vào trong."""
    P=[Vector((y,z)) for y,z,_,_ in tram];n=len(P);tr=[]
    for i,p in enumerate(P):
        d1=(p-P[i-1]).normalized() if i else (P[1]-p).normalized();d2=(P[i+1]-p).normalized() if i<n-1 else d1
        a=Vector((d1.y,-d1.x));b=Vector((d2.y,-d2.x));mi=(a+b).normalized();tr.append(p+mi*day/max(mi.dot(a),.5))
    return _vong([[(a,p.x,p.y),(b,p.x,p.y),(b,q.x,q.y),(a,q.x,q.y)] for (_,_,a,b),p,q in zip(tram,P,tr)])
def _lo_vit(x,z,y,r=.036): return [H.tien([(-.012,r),(.1,r)],(x,q*y,z),'y',8,dau=q) for q in(-1,1)]       # lỗ chìm của đầu vít, đầu vít thì in
def _ray(x1,x2,n,z=.81):
    """Ray chuẩn (cỡ khop.ray): hai đầu là răng dài như ảnh mẫu, giữa n răng đều."""
    R=khop.RAY_R;zt=z-khop.RAY_CAO;o=H.dun([(-R+.008,z),(R-.008,z),(R,z-.008),(R,z-.037),(.078,z-.063),(.078,zt-.03),(-.078,zt-.03),(-.078,z-.063),(-R,z-.037),(-R,z-.008)],x1,x2,'x')
    a,b=x1+.15,x2-.14;k=(b-a)/n;return H.tru(o,*[H.hop(a+k*i,a+k*i+.052,-.2,.2,z-.031,z+.1) for i in range(n)]+[H.hop(b,b+.05,-.2,.2,z-.031,z+.1)])
def _ranh(x1,x2,rong,goc,r0,r1):
    """Dao khoét rãnh hai đầu tròn trên ống, hướng ra theo góc `goc` (0 = lên trên)."""
    a=math.radians(goc);h=rong/2;P=[(x1,0),(x1+h*.6,h),(x2-h*.6,h),(x2,0),(x2-h*.6,-h),(x1+h*.6,-h)]
    return _vong([[(x,r*math.sin(a)+t*math.cos(a),r*math.cos(a)-t*math.sin(a)) for x,t in P] for r in(r0,r1)])
# ---------------- thân ----------------
Y_TREN,Y_DUOI,Y_CAM=.265,.235,.18                 # nửa bề dày: nắp sau và máng, mảng báng dưới, thân tay cầm
VIT=[(.20,.08,Y_TREN),(.79,.13,Y_TREN),(.54,-.62,Y_DUOI),(1.24,-.58,Y_DUOI),(2.11,-.83,Y_CAM),(2.70,-.75,Y_CAM),(2.92,-.29,Y_CAM),(3.63,-.84,Y_CAM),(4.07,-.25,Y_CAM),(4.50,-.25,Y_CAM)]
NGOAI=[(1.30,-.1),(1.30,-.79),(1.38,-.80),(1.86,-.985),(2.03,-1.045),(2.50,-1.055),(2.86,-.935),(3.16,-.69),(3.33,-.665),(3.39,-.72),(3.32,-.94),(3.33,-1.03),
       (3.72,-1.03),(3.94,-.93),(4.08,-.75),(4.14,-.55),(4.15,-.43),(4.18,-.385),(4.38,-.36),(4.43,-.41),(4.45,-.59),(4.59,-.60),(4.65,-.22),(4.65,-.1)]
TRONG=[(1.30,-.1),(1.30,-.72),(1.42,-.735),(1.93,-.89),(2.11,-.95),(2.55,-.935),(2.84,-.80),(3.13,-.58),(3.35,-.59),(3.42,-.655),(3.35,-.90),(3.375,-.955),
       (3.74,-.925),(3.92,-.82),(4.00,-.64),(4.02,-.48),(4.06,-.375),(4.17,-.315),(4.42,-.30),(4.48,-.36),(4.50,-.55),(4.56,-.555),(4.60,-.22),(4.60,-.1)]
LO_CAI=([(1.92,-.36),(1.97,-.25),(2.09,-.205),(2.62,-.205),(2.77,-.29),(2.81,-.42),(2.72,-.58),(2.42,-.75),(2.29,-.765),(2.12,-.74),(1.98,-.59)],
        [(1.97,-.36),(2.00,-.27),(2.09,-.215),(2.56,-.22),(2.67,-.30),(2.70,-.42),(2.64,-.53),(2.40,-.69),(2.28,-.70),(2.13,-.67),(2.02,-.56)])
LO_CO=([(3.10,-.32),(3.19,-.21),(3.48,-.19),(3.70,-.225),(3.85,-.32),(3.93,-.44),(3.89,-.60),(3.73,-.725),(3.40,-.66),(3.19,-.52)],
       [(3.15,-.32),(3.20,-.225),(3.45,-.205),(3.62,-.24),(3.76,-.33),(3.83,-.45),(3.81,-.57),(3.70,-.625),(3.39,-.62),(3.22,-.50)])
def _bang(x,yt,zt,y2,z2,zc): return (x,_dx([(yt,zt),(y2,z2),(Y_TREN,zc),(Y_TREN,-.125),(Y_DUOI-.012,-.17)]))
def _bang_duoi(x,d=0,zb=-.81): return (x,_dx([(Y_DUOI-d,-.14),(Y_DUOI-d,-.68),(.19-d,zb+d)]))
def _lo(rong,hep,c=.045):
    """Lỗ xuyên thân miệng loe: vành vát rộng ở hai hông, lòng hẹp ở giữa."""
    rong,hep=H.cham(rong,.05),H.cham(hep,.045);k=lambda t:[(b+(a-b)*t,q+(p-q)*t) for (a,p),(b,q) in zip(rong,hep)];t=(.30-c)/(Y_CAM-c);return H.loft([(-.30,k(t)),(-c,hep),(c,hep),(.30,k(t))],'y')
def _than():
    o=H.loft([_bang(X_BANG,.10,.335,.205,.285,.20),_bang(.45,.12,.338,.215,.29,.215),_bang(.95,.16,.342,.235,.325,.295),_bang(1.25,.18,.340,.238,.326,.30),_bang(1.555,.20,.335,.24,.325,.305)])
    o=H.gop(o,H.loft([_bang_duoi(X_BANG),_bang_duoi(1.37),_bang_duoi(1.42,.045)]))
    cam=H.loft([(-Y_CAM,TRONG),(-.12,NGOAI),(.12,NGOAI),(Y_CAM,TRONG)],'y');cam=H.tru(cam,_lo(*LO_CAI),_lo(*LO_CO));o=H.gop(o,cam)
    cat=[H.dun(H.cham([(-.225,.10),(.225,.10),(.225,.285),(-.225,.285)],.035,(2,3)),1.36,1.7,'x'),H.hop(1.32,1.7,-.18,.18,-.05,.16),                       # hốc nắp sau: đuôi băng đạn và lẫy
         H.hop(1.50,1.78,-.095,.095,-1.2,-.45)]                                                     # cửa văng vỏ đạn ở bụng, hốc chốt đế báng
    for q in(-1,1): cat+=[_Y(_hcn(1.25,1.60,.10,.268,.012),q*.235,q*.4),_Y([(.24,-.742),(.48,-.742),(.48,-.716),(.24,-.716)],q*.17,q*.4)]             # hõm lẫy giữ băng, khe dây đeo
    cat.append(H.dun([(-.10,-.02),(.10,-.02),(.10,-.24),(.05,-.30),(-.05,-.30),(-.10,-.24)],4.585,4.8,'x'))                                      # khuyết dưới nòng
    for v in VIT: cat+=_lo_vit(*v)
    return H.tru(o,*cat)
VAU=[(1.60,.143),(1.93,.143),(1.93,.05),(1.915,.005),(1.88,-.03),(1.83,-.048),(1.70,-.048),(1.65,-.03),(1.615,.005),(1.60,.05)]
def _mang():
    s=lambda x,d=0:(x,_dx([(.20-d,.145),(Y_TREN-d,.10),(Y_TREN-d,-.125),(.225-d,-.17),(.17-d,-.2)]))
    t=lambda x,k=1.:(x,_dx([(.12,.17),(.15*k,.03),(.205*k,.0),(.205*k,-.10),(.17*k,-.14)]))
    o=H.gop(H.loft([s(1.55),s(3.155),s(3.17,.012)]),H.loft([t(3.1),t(4.0),t(4.35,.90),t(4.64,.80)]))
    for q in(-1,1):
        o=H.gop(o,H.loft([(q*.22,VAU),(q*.285,VAU),(q*.305,H._thu(VAU,.02))],'y'))      # vấu hông
        o=H.gop(o,_Y([(3.12,.10),(3.12,.135),(4.02,.135),(4.10,.09),(4.10,.05),(3.12,.05)],q*.10,q*.163,.008))                                   # gờ dẫn băng đạn hai bên máng
        o=H.tru(o,_Y(_hcn(3.20,3.99,-.078,-.034),q*.196,q*.3))                                                                                 # rãnh trượt của tay lên đạn
    o=H.tru(o,H.hop(1.5,3.50,-.07,.07,.03,.3),H.tien([(0,.112),(.2,.112)],(3.86,0,.127),'z',12),H.tien([(0,.07),(.2,.07)],(3.86,0,.06),'z',8),                # rãnh giữa, hốc vành nhả đạn
            H.tien([(X_NONG-.09,.108),(4.8,.108)],n=12))                                                                                            # miệng ổ nòng
    return o
def khung_ngam():
    """Khung ngắm của ảnh mẫu: đai sau ôm lưng, vách giữa đỡ ray, trụ trước vuốt nhỏ lên trên, hai khối thước ngắm phụ."""
    D=[(.274,-.015,3.01,3.17),(.277,.02,2.94,3.185),(.281,.07,2.90,3.20),(.286,.14,2.89,3.21),(.290,.27,2.90,3.22),(.290,.41,2.96,3.29),(.285,.54,3.01,3.36),(.268,.578,3.022,3.376),(.225,.603,3.03,3.39),(.08,.625,3.05,3.42)]
    o=_vom([(-y,z,a,b_) for y,z,a,b_ in D]+D[::-1],-.035)
    w=_Y([(3.07,.76),(4.46,.76),(4.46,.36),(4.22,.355),(4.13,.41),(4.03,.445),(3.93,.452),(3.78,.458),(3.50,.485),(3.31,.545),(3.10,.60)],-.11,.11,.008)
    w=H.tru(w,_Y(_hcn(3.16,3.35,.668,.732),-1,1),*[_Y(p,q*.055,q*.3) for q in(-1,1) for p in([(3.13,.64),(3.37,.60),(3.37,.735),(3.15,.735)],[(3.46,.555),(3.78,.52),(4.12,.50),(4.12,.735),(3.46,.735)])])
    b=lambda x1,x2,y,c:[(x1,-y),(x2-c,-y),(x2,-y+c),(x2,y-c),(x2-c,y),(x1,y)]
    t=H.loft([(.07,b(4.29,4.62,.165,.03)),(.44,b(4.29,4.62,.165,.03)),(.60,b(4.30,4.585,.15,.028)),(.765,b(4.34,4.50,.106,.02))],'z')
    t=H.tru(t,*[H.hop(4.325,4.560,q*.095,q*.3,.185,.390) for q in(-1,1)],H.dun([(4.50,-.075),(4.8,-.075),(4.8,.075),(4.50,.075)],.52,.728,'z'),H.tien([(4.2,.115),(4.8,.115)],n=12))
    o=H.gop(o,w,t)
    for q in(-1,1):
        o=H.gop(o,H.loft([(.585,[(3.02,q*.24),(3.08,q*.24),(3.08,q*.19),(3.02,q*.19)]),(.75,[(3.06,q*.115),(3.12,q*.115),(3.12,q*.06),(3.06,q*.06)])],'z'))        # hai chân chéo sau
        P=[(4.09,.50),(4.09,.71),(4.36,.71),(4.36,.50)];k=H.loft([(q*.05,P),(q*.158,P),(q*.176,[(4.106,.516),(4.106,.694),(4.344,.694),(4.344,.516)])],'y')                    # khối thước ngắm phụ có lỗ
        o=H.gop(o,k);o=H.tru(o,H.tien([(-.02,.070),(.1,.076)],(4.20,q*.176,.605),'y',12,dau=q),_Y(_hcn(4.186,4.214,.50,.535),q*.166,q*.3));o=H.gop(o,H.tien([(-.04,.050),(-.008,.050),(-.002,.043)],(4.20,q*.176,.605),'y',10,dau=q));o=H.tru(o,H.tien([(-.03,.025),(.1,.025)],(4.20,q*.176,.605),'y',8,dau=q))
    _dua(H.gop(o,_ray(3.05,4.52,9)),'R_mang')
def than_sung(co):
    """co: chỗ gắn nào đang có món; thân khẩu này không đổi theo món. Thước ngắm phụ đúc liền khung ngắm nên không gập khi có kính."""
    bo('than');_dua(_than(),'R_than')
    bo('mang');_dua(_mang(),'R_mang')
    bo('lay_bang')
    for q in(-1,1):
        P=_hcn(1.405,1.585,.108,.262);o=H.loft([(q*.228,P),(q*.272,P),(q*.287,_hcn(1.422,1.568,.125,.245))],'y');o=H.tru(o,*[_Y(_hcn(x,x+.018,.05,.3),q*.274,q*.4) for x in(1.515,1.548)]);_dua(o,'R_mang')
    bo('co')
    A=[(3.13,-.16),(3.36,-.16),(3.325,-.28),(3.33,-.38),(3.37,-.47),(3.14,-.47),(3.11,-.34)];B=[(3.10,-.16),(3.40,-.16),(3.36,-.28),(3.365,-.38),(3.41,-.47),(3.12,-.47),(3.08,-.34)]
    _dua(H.loft([(-.10,A),(-.065,B),(.065,B),(.10,A)],'y'),'R_den')
    bo('chot_an_toan');_dua(H.gop(H.tien([(-.565,.15),(-.553,.166),(-.487,.166),(-.475,.15)],(3.28,0,0),'z',16),H.hop(3.36,3.475,-.05,.05,-.553,-.487,.008)),'R_den')
    bo('can_len_dan')                                 # tay lên đạn hai bên: tấm trượt, khoen ngón tay
    for q in(-1,1):
        o=_Y(_hcn(4.00,4.27,-.118,-.002,.012),q*.17,q*.224,.01)
        o=H.gop(o,H.tien([(.0,.092),(.056,.092),(.066,.082)],(4.23,q*.20,-.055),'y',14,dau=q));o=H.tru(o,H.tien([(.038,.064),(.1,.068)],(4.23,q*.20,-.055),'y',12,dau=q),H.tien([(.010,.022),(.1,.022)],(4.06,q*.20,-.055),'y',8,dau=q))
        _dua(H.gop(o,_Y([(4.172,-.062),(4.288,-.062),(4.280,-.092),(4.25,-.115),(4.21,-.115),(4.180,-.092)],q*.23,q*.256,.006)),'R_mang')      # khoen tròn, nửa dưới gồ lên làm chỗ móc ngón tay
def _quanh(P,f):
    """Món đo theo tọa độ súng; trừ điểm gắn P để món nằm quanh gốc (0,0,0)."""
    def g():
        k=len(bo_nay());f()
        for o in bo_nay()[k:]: o.data.transform(Matrix.Translation(-Vector(P)))
    g.__doc__=f.__doc__;return g
# ---------------- đế báng ----------------
def bang_mong():
    """Đế báng mỏng của ảnh mẫu, tách thân bằng một khe tối."""
    f=lambda x,d:(x,_dx([(.10-d*.5,.335-d),(.205-d,.285-d*.8),(Y_TREN-d,.20-d*.3),(Y_TREN-d,-.125),(Y_DUOI-d,-.17),(Y_DUOI-d,-.68),(.19-d,-.81+d)]))
    o=H.loft([f(-.01,.04),f(.02,.008),f(.07,0),f(.122,0),f(.128,.014),f(X_BANG+khop.LAN,.014)]);_dua(o,'R_su')
def bang_day():
    """Đế báng cao su dày: đệm sau eo thắt, tấm trước tám cạnh."""
    def f(x,d=0,e=0): return (x,_dx([(.12-d,.345-d),(.25-d,.14),(.24-d-e,-.2),(.25-d,-.58),(.11-d,-.785+d)]))
    a=H.loft([f(-.25,.045),f(-.215,.01,.012),f(-.05,.0),f(-.044,.014),f(-.012,.014),f(-.006,0),f(.10),f(X_BANG+khop.LAN,.012)]);a=H.tru(a,*[_Y([(-.40,z-.03),(-.235,z),(-.40,z+.03)],-.4,.4) for z in(-.60,-.42,-.24,-.06,.12)])
    _dua(H.tru(a,H.hop(.105,.2,-.105,.105,-.40,-.06),*[H.tien([(.10,.045),(.2,.045)],(0,0,z),n=8) for z in(.13,-.57)]),'R_su')
# ---------------- băng đạn (dựng theo tọa độ súng lúc nằm trên máng) ----------------
M1,M2=1.56,4.12                                     # đuôi nắp, mũi băng
def _nap(m):
    b=lambda d:[(M1+d,-.232+d),(M1+.10,-.232+d),(M1+.10,.232-d),(M1+d,.232-d)];_dua(H.loft([(Z_MAG-khop.LAN-.002,b(.02)),(.185,b(0)),(.425,b(0)),(.442,b(.02))],'z'),m)
def _vanh(m): _dua(H.tien([(-.043,.095),(-.035,.104),(.02,.104)],(3.86,0,Z_MAG),'z',12),m)                        # vành nhả đạn tròn dưới mũi băng
def _vo(d=0):
    b=lambda e,k=0:[(M1+.08,-.212+e),(3.88-e*.5,-.212+e),(4.03-e*.7-k*.6,-.16+e),(M2-e-k,-.06),(M2-e-k,.06),(4.03-e*.7-k*.6,.16-e),(3.88-e*.5,.212-e),(M1+.08,.212-e)]
    return H.loft([(Z_MAG-.006+d,b(.02+d)),(.195,b(d)),(.385,b(d)),(.425-d,b(.028+d,.05))],'z')
def dan_trong(vo=True):
    """Băng nhựa trong: hai hàng đạn so le nằm ngang; vỏ khói là lớp riêng."""
    _nap('R_den');_vanh('R_den')
    for q in(-1,1): _dua(H.hop(1.80,3.80,q*.075-.007,q*.075+.007,.421,.431),'R_gan');_dua(H.hop(M1+.09,3.87,q*.2125-.003,q*.2125+.003,.379,.390),'R_gan')
    k=.62;V=[];F_=[]
    for z,x0,n in((.338,1.85,15),(.236,1.915,14)):
        for i in range(n):
            c=x0+i*.13;s=len(V)
            for y,r in((-.185,.055),(-.105,.055),(-.075,.040),(.18,.040)) if False else ((-.186,.056),(.186,.056)): V+=[(c+r*math.cos(math.pi*(j+.5)/4),y,z+r*math.sin(math.pi*(j+.5)/4)) for j in range(8)]
            F_+=[tuple(s+j for j in range(8)),tuple(s+8+j for j in range(8))]+[(s+j,s+(j+1)%8,s+8+(j+1)%8,s+8+j) for j in range(8)]
    _dua(H._ob(V,F_),'R_dan')
    if vo: _dua(_vo(),'R_trong')
def dan_den():
    """Băng nhựa đen: mũi vát, miệng nhả hở thấy hai viên đạn."""
    b=lambda d,k=0:[(M1+.08,-.212+d),(3.93-k*.3,-.212+d),(M2-k,-.09),(M2-k,.09),(3.93-k*.3,.212-d),(M1+.08,.212-d)]
    o=H.loft([(Z_MAG-.006,b(.02)),(.195,b(0)),(.375,b(0)),(.425,b(.03,.10))],'z')
    o=H.tru(o,_Y([(3.96,.205),(4.3,.205),(4.3,.37),(4.04,.37),(3.96,.33)],-.3,.3),*[H.hop(3.60,3.65,q*.196,q*.3,.36,.5) for q in(-1,1)])
    o=H.gop(o,*[H.hop(1.80,3.55,q*.085-.010,q*.085+.010,.41,.432,.004) for q in(-1,1)]);_dua(o,'R_den');_nap('R_den');_vanh('R_den')
    for x,z,a,b_ in((4.045,.258,-.15,.17),(4.0,.335,-.16,.15)): _dua(H.tien([(a,.044),(a+.22,.044),(a+.25,.03),(b_,.012)],(x,0,z),'y',8),'R_dan')
# ---------------- khung ray, nòng và đầu nòng ----------------
def khung_ray():
    """Khung ray trên: mái dốc khoét ba khe dài mỗi bên, ray hông phải, bốn tai bắt chốt. Thay khung ngắm liền thân."""
    nua=[(.10,.745),(.25,.565),(.25,.37)];tr=[(.22,.37),(.22,.555),(.085,.715)];s=nua+tr+[(-y,z) for y,z in tr[::-1]]+[(-y,z) for y,z in nua[::-1]]
    o=H.dun(s,3.06,4.52,'x')
    for q in(-1,1):
        for x in(3.10,4.34): o=H.gop(o,_Y([(x,.42),(x+.17,.42),(x+.17,.03),(x+.13,-.02),(x+.05,-.02),(x+.01,.03)],q*.222,q*.252))
        for a in(3.16,3.62,4.08): o=H.tru(o,_Y([(a,.655),(a+.03,.685),(a+.31,.685),(a+.34,.655),(a+.31,.625),(a+.03,.625)],q*.10,q*.4))
    o=H.gop(o,_ray(3.05,4.53,9),*[H.tien([(-.262,.030),(-.2,.030)],(x,0,.045),'y',8) if q<0 else H.tien([(.2,.030),(.262,.030)],(x,0,.045),'y',8) for q in(-1,1) for x in(3.19,4.43)])      # chốt giữ tai vào thân
    h=H.dun([(-.24,.335),(-.24,.515),(-.283,.53),(-.283,.32)],3.02,3.86,'x');h=H.gop(h,*[H.dun([(-.27,.32),(-.27,.53),(-.30,.53),(-.318,.51),(-.318,.34),(-.30,.32)],a,b,'x') for a,b in((3.02,3.17),(3.215,3.265),(3.31,3.36),(3.405,3.455),(3.50,3.55),(3.595,3.86))])      # ray hông (chỉ bên phải, đúng ảnh)
    o=H.gop(o,h);_dua(H.tru(o,*[H.tien([(-.4,.034),(-.304,.034)],(x,0,.425),'y',8) for x in(3.095,3.73)]),'R_ray')
def _loe_ong(x0,x1,r,cat,rong,goc,n=14):
    o=H.tien([(x0,r-.008),(x0+.012,r),(x1-.014,r),(x1,r-.014)],n=n);o=H.tru(o,H.tien([(x1-.34 if cat is None else cat[0]-.03,r*.76),(x1+.1,r*.76)],n=10),*[_ranh(*cat,rong,g,r*.45,r*1.6) for g in goc]);return o
def dau_loe():
    """Chụp lửa gốc của nòng ngắn trong ảnh mẫu: hai vành, thân trụ có bốn lỗ dài."""
    rn=khop.CO_NONG[LOP][0]-khop.LAN;o=_loe_ong(-.118,.20,.112,(.0,.11),.05,(-35,55,145,235));o=H.tru(o,H.tien([(-.3,rn),(-.03,rn)],n=12),*[_vanh_cat(x,x+.018,.103) for x in(-.085,-.045)]);_dua(o,'R_thep')
    _dua(H.tien([(-.035,.079),(-.02,.079)],n=8),'D')
def _vanh_cat(x1,x2,r,n=12):
    """Dao cắt rãnh vòng quanh ống tới bán kính r."""
    return H.loft([(x1,H.vtron(.3,n)),(x2,H.vtron(.3,n)),(x2,H.vtron(r,n)),(x1,H.vtron(r,n))],'x',True)
def _nong(bd,xm):
    """Nòng: gốc cắm vào ổ, thân theo biên dạng bd, cuối là cổ nòng chuẩn ở xm."""
    r=khop.CO_NONG[LOP][0];o=H.tien([(X_NONG-.094,.092),(X_NONG-.012,.092)]+bd+[(xm-.122,r),(xm-.010,r),(xm,r-.010)],n=12);_dua(H.tru(o,H.tien([(xm-.18,.045),(xm+.1,.045)],n=8)),'R_thep');them(H.tien([(xm-.175,.044),(xm-.165,.044)],n=8),'D')
def nong_ngan(): _nong([(4.630,.092),(4.632,.103),(4.676,.103)],MUI['ngan'])
def nong_dai():
    """Nòng dài: vai to sát thân, thân thon (ảnh mẫu, thu đều 0,8)."""
    _nong([(4.650,.092),(4.674,.0976),(4.946,.0976),(4.970,.084),(4.974,.072),(MUI['dai']-.14,.072)],MUI['dai'])
def dau_khe():
    """Chụp lửa sáu khe dài của nòng dài."""
    rn=khop.CO_NONG[LOP][0]-khop.LAN;o=_loe_ong(-.10,.37,.094,(-.0,.29),.030,(-30,-90,30,90,150,210));o=H.gop(o,H.tien([(-.12,.088),(-.105,.100),(-.03,.100),(-.022,.094)],n=12));o=H.tru(o,H.tien([(-.3,rn),(-.03,rn)],n=12));_dua(o,'R_thep')
    _dua(H.tien([(-.035,.079),(-.02,.079)],n=8),'D')
PK=dict(bang={k:_quanh(DIEM['Mount_Stock'],f) for k,f in dict(mong=bang_mong,day=bang_day).items()},dan={k:_quanh(DIEM['Mount_Mag'][0],f) for k,f in dict(trong=dan_trong,den=dan_den).items()},
        khung={k:_quanh(DIEM['Mount_Top'][0],f) for k,f in dict(ngam=khung_ngam,ray=khung_ray).items()},nong={k:_quanh(DIEM['Mount_Barrel'][0],f) for k,f in dict(ngan=nong_ngan,dai=nong_dai).items()},dau=dict(loe=dau_loe,khe=dau_khe))
import numpy as np
def _truong(o,bo_=.006,bang=.03):
    """Trường khoảng cách có dấu của một lưới kín, làm mềm để mọi mép bo khoảng `bo_`: một S của khoi_net, nên khoét và ghép tiếp được."""
    o.data.calc_loop_triangles();V=np.array([tuple(v.co) for v in o.data.vertices],np.float32);T=[tuple(t.vertices) for t in o.data.loop_triangles];nho={}
    def f(x,y,z):
        k=(x.size,y.size,z.size,float(x.flat[0]),float(z.flat[0]))
        if k in nho: return nho[k]
        X,Y,Z=[np.asarray(a,np.float32).ravel() for a in(x,y,z)];h=float(X[1]-X[0]);d2=np.full((len(X),len(Y),len(Z)),bang*bang,np.float32);lat=np.zeros((len(X),len(Y),len(Z)+1),np.int16)
        for t in T:
            a,b,c=V[list(t)].astype(np.float64);lo=np.minimum(np.minimum(a,b),c);hi=np.maximum(np.maximum(a,b),c);i=[slice(*np.searchsorted(A,(lo[j]-bang,hi[j]+bang))) for j,A in enumerate((X,Y,Z))]
            n=np.cross(b-a,c-a);l=np.linalg.norm(n)
            if l<1e-12: continue
            # dấu: đếm số lần tia dọc z cắt mặt (lệch lưới một chút để không trúng cạnh)
            u=X[i[0]][:,None]+1.7e-5;v=Y[i[1]][None,:]+2.3e-5
            if abs(n[2])>1e-12:
                w=[((q[0]-p[0])*(v-p[1])-(q[1]-p[1])*(u-p[0])) for p,q in((a,b),(b,c),(c,a))];tr=((w[0]>0)&(w[1]>0)&(w[2]>0))|((w[0]<0)&(w[1]<0)&(w[2]<0))
                if tr.any():
                    zc=a[2]-(n[0]*(u-a[0])+n[1]*(v-a[1]))/n[2];p,q=np.where(tr);np.add.at(lat,(p+i[0].start,q+i[1].start,np.searchsorted(Z,zc[p,q])),1)
            px,py,pz=X[i[0]][:,None,None],Y[i[1]][None,:,None],Z[i[2]][None,None,:]
            if not(px.size and py.size and pz.size): continue
            n=n/l;kc=(px-a[0])*n[0]+(py-a[1])*n[1]+(pz-a[2])*n[2];trong=np.ones(kc.shape,bool);D=np.full(kc.shape,1e9,np.float32)
            for p,q in((a,b),(b,c),(c,a)):
                e=q-p;m=np.cross(n,e);trong&=((px-p[0])*m[0]+(py-p[1])*m[1]+(pz-p[2])*m[2])>=0
                s_=np.clip(((px-p[0])*e[0]+(py-p[1])*e[1]+(pz-p[2])*e[2])/(e@e),0,1);D=np.minimum(D,(px-p[0]-s_*e[0])**2+(py-p[1]-s_*e[1])**2+(pz-p[2]-s_*e[2])**2)
            D=np.where(trong,kc*kc,D);S_=d2[i[0],i[1],i[2]];np.minimum(S_,D,out=S_)
        d=np.sqrt(d2);d[(np.cumsum(lat[:,:,:-1],2)&1)==1]*=-1
        from scipy.ndimage import gaussian_filter
        nho.clear();nho[k]=gaussian_filter(d,bo_/h*.8);return nho[k]
    return X.S(f,V.min(0),V.max(0))
def _net(ten,cat=(),them_=(),o=.0045,tg=26000,P=None):
    """Bản nét của bộ phận `ten`: mỗi khối bản nhẹ một khối nét; khối đầu mang các rãnh cat. P: món đo theo tọa độ súng, dời cat và them_ về gốc."""
    def g():
        dich=(lambda s:s.doi(*[-v for v in P])) if P else (lambda s:s)
        for i,k in enumerate(kit_.PARTS[ten]):
            s=_truong(k);n=len(k.data.polygons)
            if i==0 and cat:
                R=[dich(c) for c in cat]        # rãnh, đường ghép, vân nhám: một lớp tối mỏng nằm đúng trên mặt (cắt thật ở cỡ này thì hai mép rãnh chỉ in ra vệt mòn sáng)
                X.M(ten+'_ranh','R_ranh',X.S(lambda x,y,z,b=s:np.maximum(np.abs(b.f(x,y,z)+.001)-.0035,np.minimum.reduce([np.broadcast_to(c.f(x,y,z),(x.size,y.size,z.size)) for c in R])).astype(np.float32),s.lo,s.hi),o if max(s.hi-s.lo)>.6 else .003,40000)
            X.M(f'{ten}_{i}',k['chat'],s,o if max(s.hi-s.lo)>.6 else .003,tg if n>250 else 7000)
        for m,t in them_: X.M(ten+'_them',m,dich(t),.002,500)
    return g
def _khac(x,r,w=.011,sau=.012): return X.tien([(x-w/2,r+.05),(x+w/2,r+.05)],trong=[(x-w,r-sau),(x+w,r-sau)],bo=0)        # rãnh vòng quanh trục nòng
def _vach(P,y1,y2,w=.011):
    """Rãnh mảnh vẽ theo đường (x,z) trên mặt hông, từ y1 tới y2."""
    from shapely.geometry import LineString
    return X.dun(LineString(P).buffer(max(w,.0105)/2,quad_segs=4),y1,y2,'y',.001)
def _vien(x,z,r,y,w=.011,q=-1):
    """Rãnh tròn quanh một chốt hay ốc trên hông."""
    return X.dun(X.tron(x,z,r+max(w,.0105)/2).difference(X.tron(x,z,r-max(w,.0105)/2)),q*y,q*(y+.1),'y',.001)
def _dau_vit(x,z,y,q,r=.029):
    """Đầu vít nằm trong lỗ chìm: mũ tròn, lòng lục giác. Chỉ in."""
    s=X.tien([(-.03,r),(.006,r)],(x,0,z),'y',bo=.003);m=(y-.012)*q
    s=X.S((lambda f:lambda a,b,c:f(a,(b-X.F(m))*q,c))(s.f),[x-r,min(m-.03*q,m+.006*q),z-r],[x+r,max(m-.03*q,m+.006*q),z+r]);return X.cat(s,X.dun(X.luc(x,z,r*.56,15),m-.006*q,m+.1*q,'y',.0015),.003)
_2=lambda f:[f(-1),f(1)]                          # hai hông như nhau
def _vach2(P,y,w=.011): return _2(lambda q:_vach(P,q*y,q*(y+.2),w) if q>0 else _vach(P,-y-.2,-y,w))
_ven=lambda P:list(P)+[P[0]]
def _vit(ds): return [('T',_dau_vit(x,z,y,q)) for x,z,y in ds for q in(-1,1)]
C=lambda c:DIEM[c][0] if isinstance(DIEM[c][0],tuple) else DIEM[c]
NET=dict(
 than=_net('than',_2(lambda q:X.dun(X.tron(1.90,-.235,.010),*sorted((q*.17,q*.3)),'y',.001)),_vit(VIT),o=.0055),
 mang=_net('mang',_vach2([(4.32,-.03),(4.63,-.03)],.12,.010),o=.005),
 lay_bang=_net('lay_bang',o=.003),co=_net('co',_2(lambda q:_vach([(3.15,-.20),(3.13,-.34),(3.155,-.44)],*sorted((q*.07,q*.2)),.010)),o=.003),
 chot_an_toan=_net('chot_an_toan',[X.S(lambda x,y,z:np.maximum(np.abs(((np.arctan2(y,x-X.F(3.28))/(2*math.pi)*30)%1)-.5)*.034-.0052,X.F(.14)-np.sqrt((x-X.F(3.28))**2+y**2)),(3.05,-.2,-.547),(3.5,.2,-.493))],o=.003),
 can_len_dan=_net('can_len_dan',o=.003),
 khung_ngam=_net('pk_khung_ngam',P=C('Mount_Top'),o=.0045),
 khung_ray=_net('pk_khung_ray',_vach2([(3.08,.575),(4.50,.575)],.235,.008)+[_vien(x,.425,.045,.30,.010) for x in(3.095,3.73)]+_2(lambda q:_vien(3.19,.045,.034,.24,.010,q))+_2(lambda q:_vien(4.43,.045,.034,.24,.010,q)),
   [('S',_dau_vit(x,.425,.316,-1,.026)) for x in(3.095,3.73)],P=C('Mount_Top'),o=.0045),
 nong_ngan=_net('pk_nong_ngan',P=C('Mount_Barrel'),o=.003),nong_dai=_net('pk_nong_dai',[_khac(x,.0976) for x in(4.70,4.92)]+[_khac(5.9,.072)],P=C('Mount_Barrel'),o=.003),
 dau_loe=_net('pk_dau_loe',o=.003),dau_khe=_net('pk_dau_khe',[_khac(-.066,.100)],o=.003),
 bang_mong=_net('pk_bang_mong',_vach2([(.0,-.128),(.12,-.128)],.255,.010),P=C('Mount_Stock')),
 bang_day=_net('pk_bang_day',_vach2([(-.21,.18),(.09,.18)],.22,.008),[('S',X.tien([(.10,.032),(.108,.032)],(0,0,z),bo=.002)) for z in(.13,-.57)],P=C('Mount_Stock')),
 dan_den=_net('pk_dan_den',_vach2([(1.72,.21),(3.55,.21)],.205,.008)+_vach2([(3.72,.20),(3.72,.375)],.2,.008)+[X.hop(3.62,3.63,-.2,.2,.42,.44,.001)],P=C('Mount_Mag'),o=.004))
def in_bang_trong():
    """In băng nhựa trong: đạn, nắp, gân là một khối in thường; vỏ khói là lưới riêng có ảnh nửa trong suốt (cùng cách với thấu kính)."""
    import bpy,numpy as np,in_chi_tiet,vat_lieu
    bpy.ops.wm.read_factory_settings(use_empty=True);G=sys.modules['p90'];assert not vat_lieu.nap_rieng(G)
    kit_.lam_lai();kit_.bo('pk_dan_trong');G.PK['dan']['trong']();kit_.hoan_thien();ds=kit_.PARTS['pk_dan_trong'];vo=[o for o in ds if o['chat']=='R_trong'][0];vo.data.uv_layers.new(name='UV')
    anh=np.zeros((8,8,4),np.uint8);anh[:]=(70,60,50,VO_DUC);in_chi_tiet.in_bo('p90','pk_dan_trong',[o for o in ds if o is not vo],None,(vo,anh),luong=1,thu='--thu' in sys.argv);tach_vien()
def tach_vien():
    """Tách 29 viên đạn ra lưới riêng trong tệp đã in (chat='V', cùng ảnh, cùng UV): hoạt ảnh và game ẩn đạn khi băng cạn, vỏ trong nên nhìn thấy."""
    import bpy,bmesh,in_chi_tiet
    bpy.ops.wm.read_factory_settings(use_empty=True);ds=in_chi_tiet.nap('p90','pk_dan_trong')
    if any(o['chat']=='V' for o in ds): return
    o=next(o for o in ds if o['chat']!='K');v=o.copy();v.data=o.data.copy();v.name='pk_dan_trong_vien';v['chat']='V';bpy.context.collection.objects.link(v)
    for ob,giu in((o,False),(v,True)):
        bm=bmesh.new();bm.from_mesh(ob.data);con=set(bm.verts);bo_=[];n=0
        while con:
            k={con.pop()};q=list(k)
            while q:
                for e in q.pop().link_edges:
                    for w in e.verts:
                        if w not in k: k.add(w);con.discard(w);q.append(w)
            z=[w.co.z for w in k];x=[w.co.x for w in k];la=len(k)==16 and max(z)-min(z)<.12 and max(x)-min(x)<.12;n+=la       # viên đạn: trụ tám cạnh bán kính 0,056
            if la!=giu: bo_+=k
        assert n==29,n
        bmesh.ops.delete(bm,geom=bo_,context='VERTS');bm.to_mesh(ob.data);bm.free()
    bpy.data.libraries.write(in_chi_tiet.duong('p90','pk_dan_trong'),{*ds,v},compress=True)
def dat_ten(tep):
    """xuat_blend.py đặt lưới đạn trùng tên với băng; đổi thành dan_trong_vien để ẩn hiện riêng được."""
    import bpy
    bpy.ops.wm.open_mainfile(filepath=tep)
    for i,o in enumerate([o for o in bpy.data.objects if o.get('chat')=='V']): o.name='dan_trong_vien'+(f'.{i:03d}' if i else '')
    bpy.ops.wm.save_mainfile(compress=True)
VO_DUC=172                                        # độ đục của vỏ khói, 0..255
CAU_HINH={'mac_dinh':[],'nong_dai':['bang_day','dan_den','khung_ray','nong_dai','dau_khe'],'giam_thanh':['kinh_cham_do_ong','dau_giam_thanh'],'can_chien':['bang_day','dan_den','kinh_holo','dau_chup_lua']}
# neo từng phụ kiện: điểm trên súng và điểm ảnh tương ứng trên ảnh mẫu (ảnh mẫu bày rời)
BAY={'bang_day':((.135,-.25,.14),(98,216)),'khung_ray':((3.05,-.11,.785),(162,210.5)),'dan_trong':((M1,-.232,.445),(138,563)),'dan_den':((M1,-.232,.445),(405,632)),'nong_dai':((6.65,0,0),(1285,388)),'dau_khe':((6.65,0,0),(1285,388)),
     **{k:((2.5,0,0),(619.25, 383.21)) for k in('bang_mong','khung_ngam','nong_ngan','dau_loe')}}   # bốn món nằm sẵn trên thân: giữ nguyên chỗ
THAO=dict(bang=(-.7,0,0),lay_bang=(0,-.6,.0),mang=(0,0,.55),khung=(0,0,1.75),dan=(0,0,1.15),nong=(.75,0,.3),dau=(1.2,0,.3),kinh=(0,0,2.2),can_len_dan=(0,-.9,.55),co=(0,0,-1.0),chot_an_toan=(0,0,-1.25))
MO=dict(dan=(-1.7,0,.3),can_len_dan=(-.75,0,0))      # băng đạn vẽ lúc đã nhấc đuôi và rút lùi khỏi máng; tay lên đạn lùi hết hành trình
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 32 độ, chúc 22 độ. Suy từ độ dốc của cạnh dọc và cạnh ngang, rồi kiểm bằng ê-líp miệng nòng (tỉ lệ 0,49) và ray lưng (rộng 22 mm).
ANH_MAU=dict(co=(1344,756),yaw=32,pitch=22,xa=34.0,nhin=(2.5,0,0),a=(5.0,0,0),b=(0,0,0),pa=(854.4,438.8),pb=(400.5,331.5),luoi=(-.2,5.4,-1.6,1.4),vung_than=(380,290,870,525))
if __name__=='__main__':                         # không tham số: in băng trong; tach: chỉ tách viên đạn; ten <tệp>: đổi tên lưới đạn sau xuat_blend.py
    import p90
    if 'tach' in sys.argv: p90.tach_vien()
    elif 'ten' in sys.argv: p90.dat_ten(sys.argv[-1])
    else: p90.in_bang_trong()

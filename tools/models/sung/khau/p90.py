"""P90 (tên làm việc): tiểu liên bullpup, băng đạn nằm ngang trên lưng súng, khung ngắm có ray liền thân.
Dáng và mọi số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/06-p90.png). x = 0 ở đuôi báng, miệng chụp lửa ở x = 5,0.
Số thật đối chiếu: dài 500 mm; ray lưng rộng 22 mm; chụp lửa 22 mm. Bề dày ngang đọc được từ cạnh ngang của ray, băng đạn, mặt trước súng; phần còn lại là số ước.
Bộ phận gốc: than, de_bang, lay_bang, khung_ngam, nong, dau_loe, can_len_dan, co, chot_an_toan. Phụ kiện riêng: pk_bang_dem (đế báng dày), pk_dan_trong,
pk_dan_den, pk_khung_ray (thay khung ngắm), pk_nong_dai. Kính, giảm thanh, chụp lửa, hãm giật dùng chung: chỉ khai GAN.

BẢN 1 HỎNG, BÀI HỌC: máy ảnh 38/17 lấy từ điểm gợi ý mà không kiểm; mốc b đặt dọc theo trục nên "góc xoay thừa" luôn bằng 0, không chứng minh gì. Phải kiểm
bằng thứ không dùng để suy. Phần trăm trùng bóng dáng (88%) cao vẫn che được một thân phẳng như tấm bìa: phải đặt cạnh ảnh mẫu ở cỡ lớn.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Băng đạn trong ảnh mẫu bày rời ngắn hơn rãnh trên lưng súng; ở đây dựng dài 276 mm cho vừa rãnh. Băng trong thấy 29 viên (súng thật 50).
- pk_dan_trong 948 tam giác, vượt trần 800 của một phụ kiện vì đạn dựng tám cạnh cho ra hình tròn; cả khẩu vẫn dưới trần.
- Tai của khung ray dài hơn ảnh mẫu khoảng 25 mm để với tới thân: ảnh không cho thấy khung bắt vào đâu.
- Mặt trên (lưng báng, ray) sáng hơn ảnh mẫu khoảng 45 trên 255 vì đèn phòng chụp chung; mặt hông lệch 2 đến 9.
- Không dựng thanh dẫn và gờ nhỏ trong rãnh băng đạn, các nếp gãy nhỏ trên lưng báng.
- MO chỉ tịnh tiến: băng đạn vẽ ở vị trí đã rút lùi, chưa có đường nhấc đuôi."""
from kit import *
from kit import _xong
import math
import phu_kien_chung as C
VAT_LIEU_RIENG={'R_than':dict(ten='P90 Body Polymer',kieu='nhua',mau='3A3D40'),'R_trong':dict(ten='Smoked Clear Polymer',kieu='trong',mau='3E3B38',mo=.5),
                'R_gan':dict(ten='Clear Polymer Edge',kieu='trong',mau='A89880',mo=.7),'R_dan':dict(ten='Brass Behind Smoke',kieu='nhua',mau='B4925C')}
# ---------------- phép dựng riêng của tệp này ----------------
def khoi_y(tram,m):
    """Khối nối các biên dạng (x,z) cùng số đỉnh theo chiều ngang: tram=[(y,[(x,z)...])]. Dùng để vát mép rộng bằng hình học."""
    bm=bmesh.new();R=[[bm.verts.new((x,y,z)) for x,z in p] for y,p in tram];return _noi(bm,R,m)
def khoi_z(tram,m):
    """Khối nối các mặt bằng (x,y) theo chiều cao: tram=[(z,[(x,y)...])]."""
    bm=bmesh.new();R=[[bm.verts.new((x,y,z)) for x,y in p] for z,p in tram];return _noi(bm,R,m)
def _noi(bm,R,m,kin=True):
    bm.faces.new(R[0]);bm.faces.new(R[-1][::-1]);n=len(R[0])
    for a,b in zip(R,R[1:]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def vom(tram,day,m):
    """Dải uốn thành vòm qua lưng súng: tram=[(y,z,x_sau,x_trước)] đi từ chân này sang chân kia; dày `day` vào trong."""
    P=[Vector((y,z)) for y,z,_,_ in tram];n=len(P);tr=[]
    for i,p in enumerate(P):
        d1=(p-P[i-1]).normalized() if i else (P[1]-p).normalized();d2=(P[i+1]-p).normalized() if i<n-1 else d1
        a=Vector((d1.y,-d1.x));b=Vector((d2.y,-d2.x));mi=(a+b).normalized();tr.append(p+mi*day/max(mi.dot(a),.5))
    bm=bmesh.new();R=[[bm.verts.new(v) for v in((a,p.x,p.y),(b,p.x,p.y),(b,q.x,q.y),(a,q.x,q.y))] for (_,_,a,b),p,q in zip(tram,P,tr)]
    return _noi(bm,R,m)
def doi_xung(nua):
    """Mặt cắt đối xứng từ nửa bên trái [(y,z)...] kể từ giữa lưng xuống bụng."""
    return list(nua)+[(-y,z) for y,z in nua[::-1]]
def guong(tram): return list(tram)+[(-t[0],*t[1:]) for t in tram[::-1]]
def vit(x,z,y,r=.04):
    """Đầu vít chìm có lỗ lục giác, hai bên thân."""
    for q in(-1,1): tru((x,q*(y-.02),z),(x,q*(y+.006),z),r,'S',6);tru((x,q*(y-.01),z),(x,q*(y+.009),z),r*.5,'D',4)
# ---------------- thân ----------------
Y_TREN,Y_DUOI,Y_CAM=.265,.235,.18               # nửa bề dày: mảng trên, mảng báng dưới, thân tay cầm
def _bang(x,yt,zt,y2,z2,zc): return (x,doi_xung([(yt,zt),(y2,z2),(Y_TREN,zc),(Y_TREN,-.13),(Y_DUOI-.01,-.17)]))
def _bang_duoi(x,d=0,zb=-.81): return (x,doi_xung([(Y_DUOI-d,-.14),(Y_DUOI-d,-.68),(.19-d,zb+d)]))
def than_sung():
    bo('than')
    o=moi(than,[_bang(.13,.10,.335,.205,.285,.20),_bang(.45,.12,.338,.215,.29,.215),_bang(.95,.16,.342,.235,.325,.295),_bang(1.55,.20,.335,.24,.325,.305)],'R_than')
    khoet(o,moi(hop,1.52,.225,.36,.16,.47,'R_than',0,0),moi(hop,1.42,.05,.20,.3,.36,'R_than',0,0),                                              # miệng hốc nhận đuôi băng đạn
            *[moi(hop,1.41,.185,.32,.17,.1,'R_than',q*.295,0) for q in(-1,1)])                          # hõm lẫy giữ băng
    than([_bang_duoi(.13),_bang_duoi(1.37),_bang_duoi(1.42,.045)],'R_than')
    for q in(-1,1): hop(.36,-.735,.24,.03,.03,'D',q*.203,0)                                       # khe dây đeo ở gờ đáy
    # mảng trên chạy liền từ báng ra trước, có rãnh giữa cho băng đạn nằm
    sau=lambda x:(x,doi_xung([(.07,.09),(.07,.145),(.20,.145),(Y_TREN,.10),(Y_TREN,-.13),(.225,-.17),(.17,-.2)]))
    tr=lambda x,k=1.:(x,doi_xung([(.07,.13),(.07,.17),(.12,.17),(.15*k,.03),(.205*k,.0),(.205*k,-.10),(.17*k,-.14)]))
    than([sau(1.55),sau(3.17)],'R_than');than([tr(3.1),tr(4.0),tr(4.5,.84)],'R_than')
    for q in(-1,1): khoi_y([(q*.24,[(1.60,.143),(1.93,.143),(1.93,.03),(1.86,-.05),(1.69,-.05),(1.60,.02)]),(q*.305,[(1.63,.12),(1.90,.12),(1.90,.04),(1.84,-.03),(1.71,-.03),(1.63,.03)])],'R_than')   # vấu hông
    # thân tay cầm: mặt hông phẳng (TRONG) và đường bao ngoài (NGOAI); khoảng giữa là mặt vát rộng
    NG=[(1.30,-.1),(1.30,-.79),(1.38,-.80),(1.86,-.985),(2.03,-1.045),(2.50,-1.055),(2.86,-.935),(3.16,-.69),(3.33,-.665),(3.39,-.72),(3.32,-.94),(3.33,-1.03),
        (3.72,-1.03),(3.94,-.93),(4.08,-.75),(4.14,-.55),(4.15,-.43),(4.18,-.385),(4.38,-.36),(4.43,-.41),(4.45,-.59),(4.59,-.60),(4.65,-.22),(4.65,-.1)]
    TR=[(1.30,-.1),(1.30,-.72),(1.42,-.735),(1.93,-.89),(2.11,-.95),(2.55,-.935),(2.84,-.80),(3.13,-.58),(3.35,-.59),(3.42,-.655),(3.35,-.90),(3.375,-.955),
        (3.74,-.925),(3.92,-.82),(4.00,-.64),(4.02,-.48),(4.06,-.375),(4.17,-.315),(4.42,-.30),(4.48,-.36),(4.50,-.55),(4.56,-.555),(4.60,-.22),(4.60,-.1)]
    o=moi(khoi_y,[(-Y_CAM,TR),(-.12,NG),(.12,NG),(Y_CAM,TR)],'R_than')
    # lỗ ngón cái và lỗ cò: miệng loe rộng, lòng hẹp hơn
    def lo(rong,hep,c=.045): return moi(khoi_y,[(-.30,[(a+(a-b)*1.2,p+(p-q)*1.2) for (a,p),(b,q) in zip(rong,hep)]),(-c,hep),(c,hep),(.30,[(a+(a-b)*1.2,p+(p-q)*1.2) for (a,p),(b,q) in zip(rong,hep)])],'R_than')
    khoet(o,lo([(1.97,-.36),(2.02,-.25),(2.13,-.205),(2.62,-.205),(2.77,-.29),(2.81,-.42),(2.72,-.58),(2.42,-.75),(2.30,-.765),(2.16,-.74),(2.03,-.59)],
               [(2.03,-.36),(2.06,-.27),(2.14,-.215),(2.56,-.22),(2.67,-.30),(2.70,-.42),(2.64,-.53),(2.40,-.69),(2.30,-.70),(2.18,-.67),(2.08,-.56)]),
            lo([(3.13,-.32),(3.19,-.21),(3.48,-.19),(3.70,-.225),(3.85,-.32),(3.93,-.44),(3.89,-.60),(3.73,-.725),(3.42,-.64),(3.22,-.50)],
               [(3.18,-.32),(3.23,-.225),(3.45,-.205),(3.62,-.24),(3.76,-.33),(3.83,-.45),(3.81,-.57),(3.70,-.625),(3.42,-.60),(3.26,-.48)]))
    tam([(4.60,-.08),(4.70,-.08),(4.645,-.20)],.1,'R_than',0,0)
    for x,z,y in((.20,.08,Y_TREN),(.79,.13,Y_TREN),(.54,-.62,Y_DUOI),(1.24,-.58,Y_DUOI),(2.11,-.83,Y_CAM),(2.70,-.75,Y_CAM),(2.92,-.29,Y_CAM),(3.63,-.84,Y_CAM),(4.07,-.25,Y_CAM),(4.52,-.25,Y_CAM)): vit(x,z,y)
    bo('de_bang')      # đế báng mỏng của ảnh mẫu, tách thân bằng một khe tối
    f=lambda x,d:(x,doi_xung([(.10-d*.5,.335-d),(.205-d,.285-d*.8),(Y_TREN-d,.20-d*.3),(Y_TREN-d,-.13),(Y_DUOI-d,-.17),(Y_DUOI-d,-.68),(.19-d,-.81+d)]))
    than([f(-.01,.035),f(.02,.006),f(.105,0)],'R_than');than([f(.10,.014),f(.14,.014)],'D')
    bo('lay_bang')     # lẫy giữ băng đạn hai bên
    for q in(-1,1): khoi_y([(q*.235,[(1.41,.10),(1.41,.268),(1.585,.268),(1.585,.09)]),(q*.27,[(1.41,.10),(1.41,.268),(1.585,.268),(1.585,.09)]),(q*.285,[(1.43,.115),(1.43,.25),(1.57,.25),(1.57,.105)])],'R_than')
    bo('co')
    A=[(3.13,-.16),(3.36,-.16),(3.325,-.28),(3.33,-.38),(3.37,-.47),(3.14,-.47),(3.11,-.34)];B=[(3.10,-.16),(3.40,-.16),(3.36,-.28),(3.365,-.38),(3.41,-.47),(3.12,-.47),(3.08,-.34)]
    khoi_y([(-.10,A),(-.065,B),(.065,B),(.10,A)],'R_than')
    bo('chot_an_toan');tru((3.28,0,-.56),(3.28,0,-.475),.165,'R_than',10)
    bo('can_len_dan')  # tay kéo lên đạn hai bên: tấm trượt và khoen ngón tay
    for q in(-1,1):
        khoi_y([(q*.19,[(4.00,-.12),(4.00,.0),(4.28,.0),(4.28,-.12)]),(q*.222,[(4.01,-.11),(4.01,-.01),(4.27,-.01),(4.27,-.11)])],'R_than')
        tru((4.23,q*.20,-.055),(4.23,q*.265,-.055),.088,'R_than',10,.078);tru((4.225,q*.25,-.055),(4.225,q*.267,-.055),.055,'D',8);tru((4.225,q*.25,-.072),(4.225,q*.270,-.072),.046,'R_than',8)
        tru((4.07,q*.21,-.055),(4.07,q*.226,-.055),.024,'D',6)
def ray(x1,x2,n,r=.105,z=.81):
    """Ray lưng: hai đầu dài, giữa là các răng đều."""
    tam([(x1,z-.09),(x2,z-.09),(x2,z-.065),(x1,z-.065)],.16,'R_than',0,0);tam([(x1,z-.065),(x2,z-.065),(x2,z-.045),(x1,z-.045)],2*r+.01,'R_than',0,0)
    than([(a,[(-r,z-.046),(-r,z-.012),(-r+.02,z),(r-.02,z),(r,z-.012),(r,z-.046)]) for a in(x1,x1+.14)],'R_than');than([(a,[(-r,z-.046),(-r,z-.012),(-r+.02,z),(r-.02,z),(r,z-.012),(r,z-.046)]) for a in(x2-.13,x2)],'R_than')
    b=(x2-.13-x1-.14)/n
    for i in range(n): hop(x1+.14+b*(i+.5)+.025,z-.024,b*.52,.048,2*r,'R_than',0,0)
def khung_ngam():
    """Khung ngắm: đai sau ôm lưng, vách giữa đỡ ray (rỗng hai bên), trụ trước vuốt nhỏ lên trên."""
    bo('khung_ngam')
    vom([(-.288,.0,2.97,3.22),(-.29,.09,2.89,3.22),(-.29,.27,2.90,3.22),(-.29,.41,2.96,3.29),(-.285,.54,3.01,3.36),(-.235,.60,3.03,3.39),(-.08,.625,3.05,3.42),(.08,.625,3.05,3.42),(.235,.60,3.03,3.39),(.285,.54,3.01,3.36),(.29,.41,2.96,3.29),(.29,.27,2.90,3.22),(.29,.09,2.89,3.22),(.288,.0,2.97,3.22)],-.035,'R_than')
    for q in(-1,1): khoi_z([(.595,[(3.02,q*.24),(3.08,q*.24),(3.08,q*.19),(3.02,q*.19)]),(.75,[(3.06,q*.115),(3.12,q*.115),(3.12,q*.06),(3.06,q*.06)])],'R_than')   # hai chân chéo sau
    w=moi(tam,[(3.07,.76),(4.46,.76),(4.46,.36),(4.22,.35),(4.13,.39),(4.03,.435),(3.93,.445),(3.78,.455),(3.50,.485),(3.31,.545),(3.10,.60)],.22,'R_than',0,0)
    khoet(w,moi(tam,[(3.16,.645),(3.35,.645),(3.35,.705),(3.16,.705)],1,'R_than',0,0),
            *[moi(tam,p,.1,'R_than',q*.10,0) for q in(-1,1) for p in([(3.12,.64),(3.37,.60),(3.37,.735),(3.14,.735)],[(3.46,.555),(3.78,.52),(4.12,.495),(4.12,.735),(3.46,.735)])])
    b=lambda x1,x2,y,c:[(x1,-y),(x2-c,-y),(x2,-y+c),(x2,y-c),(x2-c,y),(x1,y)]
    t=moi(khoi_z,[(.07,b(4.29,4.62,.165,.02)),(.44,b(4.29,4.62,.165,.02)),(.60,b(4.30,4.585,.15,.02)),(.75,b(4.34,4.50,.112,.02))],'R_than')
    khoet(t,*[moi(hop,4.445,.285,.24,.20,.12,'R_than',q*.15,0) for q in(-1,1)],moi(khoi_y,[(y,[(4.52,.735),(4.70,.735),(4.70,.52),(4.60,.52)]) for y in(-.075,.075)],'R_than'))
    for q in(-1,1):                                                                           # khối thước ngắm phụ có lỗ
        khoi_y([(q*.09,P:=[(4.09,.50),(4.09,.71),(4.36,.71),(4.36,.50)]),(q*.155,P),(q*.17,[(4.105,.515),(4.105,.69),(4.345,.69),(4.345,.515)])],'R_than')
        tru((4.20,q*.16,.605),(4.20,q*.178,.605),.062,'R_than',10);tru((4.20,q*.165,.605),(4.20,q*.181,.605),.034,'D',8)
    ray(3.05,4.52,10)
def ranh(x1,x2,rong,goc,r0,r1):
    """Dao khoét rãnh hai đầu tròn trên ống, hướng ra theo góc `goc` (0 = lên trên, dương = sang trái súng)."""
    a=math.radians(goc);h=rong/2;P=[(x1,0),(x1+h*.6,h),(x2-h*.6,h),(x2,0),(x2-h*.6,-h),(x1+h*.6,-h)]
    bm=bmesh.new();R=[[bm.verts.new((x,r*math.sin(a)+t*math.cos(a),r*math.cos(a)-t*math.sin(a))) for x,t in P] for r in(r0,r1)];return _noi(bm,R,'D')
def _loe(x0,x1,r,x_ranh,rong,goc,n=12):
    """Chụp lửa trụ tròn: lòng khoét sâu, rãnh thoát lửa quanh thân, ruột tối."""
    o=moi(tien,[(x0,r),(x1-.012,r),(x1,r-.012)],'S',n);khoet(o,moi(tru,(x_ranh[0]-.03,0,0),(x1+.05,0,0),r*.68,'D',n));khoet(o,*[moi(ranh,*x_ranh,rong,g,r*.5,r*1.5) for g in goc])
    tien([(x_ranh[0]-.02,r*.62),(x1-.05,r*.62)],'D',8)
def nong_ngan():
    bo('nong');tien([(4.4,.092),(4.60,.092)],'S',12);tien([(4.61,.103),(4.665,.103)],'S',12);tien([(4.59,.085),(4.80,.085)],'S',12)
    bo('dau_loe');_loe(4.69,5.0,.112,(4.80,4.91),.045,(-35,55,145,235))     # chụp lửa của nòng trong ảnh mẫu; đầu nòng dùng chung lắp thay chỗ này
# ---------------- phụ kiện riêng ----------------
def bang_dem():
    """Đế báng cao su dày: tấm đế và đệm, mặt cắt tám cạnh, eo hơi thắt."""
    bo('pk_bang_dem')
    def f(x,d=0,e=0): return (x,doi_xung([(.12-d,.345-d),(.25-d,.14),(.24-d-e,-.2),(.25-d,-.58),(.11-d,-.785+d)]))
    o=moi(than,[f(-.005),f(.10),f(.135,.012)],'R_than');khoet(o,moi(hop,.135,-.22,.06,.38,.22,'R_than',0,0),*[moi(tru,(.10,0,z),(.2,0,z),.045,'D',8) for z in(.13,-.57)]);than([f(-.045,.022),f(.0,.022)],'D');than([f(-.25,.045),f(-.215,.01,.012),f(-.04,.0)],'R_than')
def _nap(m='R_than'):
    b=lambda d:[(1.36+d,-.232+d),(1.46,-.232+d),(1.46,.232-d),(1.36+d,.232-d)]
    khoi_z([(.17,b(.02)),(.185,b(0)),(.435,b(0)),(.452,b(.02))],m)
def dan_trong():
    """Băng đạn nhựa trong: đạn nằm ngang hai hàng so le, mũi băng bo tròn."""
    bo('pk_dan_trong')
    b=lambda d:[(1.44,-.212+d),(3.88-d*.5,-.212+d),(4.03-d*.7,-.16+d),(4.12-d,-.06),(4.12-d,.06),(4.03-d*.7,.16-d),(3.88-d*.5,.212-d),(1.44,.212-d)]
    khoi_z([(.172,b(.02)),(.195,b(0)),(.415,b(0)),(.44,b(.025))],'R_trong');_nap()
    for q in(-1,1): hop(2.72,.443,2.2,.01,.014,'R_gan',q*.075,0)
    for q in(-1,1): hop(2.72,.408,2.35,.012,.008,'R_gan',q*.213,0)
    for i in range(15): tru((1.80+i*.13,-.18,.355),(1.80+i*.13,.18,.355),.06,'R_dan',8)
    for i in range(14): tru((1.865+i*.13,-.18,.248),(1.865+i*.13,.18,.248),.06,'R_dan',8)
def dan_den():
    """Băng đạn nhựa đen: mũi vát, miệng nhả hở thấy hai viên đạn."""
    bo('pk_dan_den')
    b=lambda d,k=0:[(1.44,-.212+d),(3.93,-.212+d),(4.12+k,-.09),(4.12+k,.09),(3.93,.212-d),(1.44,.212-d)]
    o=moi(khoi_z,[(.172,b(.02)),(.195,b(0)),(.42,b(0)),(.44,b(.015,-.04))],'N')
    khoet(o,moi(tam,[(3.95,.215),(4.3,.215),(4.3,.385),(4.03,.385),(3.95,.34)],.6,'N',0,0),*[moi(hop,3.62,.44,.05,.05,.08,'N',q*.22,0) for q in(-1,1)]);_nap('N')
    for q in(-1,1): hop(2.55,.443,1.95,.01,.012,'S',q*.07,0)
    tru((4.03,-.15,.262),(4.03,.10,.262),.044,'C',8);tru((4.03,.10,.262),(4.03,.17,.262),.044,'C',8,.015);tru((3.99,-.14,.345),(3.99,.16,.345),.042,'C',8)
def khung_ray():
    """Khung ray trên: mái dốc khoét ba khe dài, ray hông, bốn tai bắt chốt. Thay khung ngắm liền thân."""
    bo('pk_khung_ray');nua=[(.10,.745),(.25,.565),(.25,.37)];trong=[(.22,.37),(.22,.555),(.085,.715)]
    s=doi_xung(nua+trong);s=nua+trong+[(-y,z) for y,z in trong[::-1]]+[(-y,z) for y,z in nua[::-1]]
    o=moi(than,[(3.06,s),(4.52,s)],'R_than')
    khoet(o,*[moi(tam,[(a,.655),(a+.03,.685),(a+.31,.685),(a+.34,.655),(a+.31,.625),(a+.03,.625)],1,'R_than',0,0) for a in(3.16,3.62,4.08)])
    ray(3.05,4.53,10)
    for q in(-1,1):
        for x,h in((3.10,.05),(4.34,.0)):
            o=moi(tam,[(x,.40),(x+.17,.40),(x+.17,.03),(x+.13,-.02),(x+.05,-.02),(x+.01,.03)],.03,'R_than',q*.235,0);khoet(o,moi(hop,x+.09,.09,.045,.08,.2,'R_than',q*.235,0))
    for x in(3.19,4.43): [tru((x,q*.21,.045),(x,q*.262,.045),.026,'S',4) for q in(-1,1)]          # chốt xuyên giữ tai vào thân
    khoi_y([(-.24,P:=[(3.02,.32),(3.02,.53),(3.86,.53),(3.86,.32)]),(-.275,P)],'R_than')                   # ray hông (chỉ bên phải, đúng ảnh)
    for a,b in((3.02,3.17),(3.215,3.265),(3.31,3.36),(3.405,3.455),(3.50,3.55),(3.595,3.86)): khoi_y([(-.27,[(a,.32),(a,.53),(b,.53),(b,.32)]),(-.315,[(a+.008,.34),(a+.008,.51),(b-.008,.51),(b-.008,.34)])],'R_than')
    for x in(3.095,3.73): tru((x,-.30,.425),(x,-.321,.425),.034,'S',6);tru((x,-.30,.425),(x,-.324,.425),.017,'D',4)
def nong_dai():
    """Nòng dài: cổ lắp, vai to, thân thon, chụp lửa khe dài."""
    bo('pk_nong_dai');a=3.98
    tien([(a,.095),(a+.23,.095)],'S',10);tien([(a+.22,.105),(a+.24,.122),(a+.59,.122),(a+.62,.105)],'S',10);tien([(a+.56,.088),(a+1.94,.088)],'S',10);tien([(a+1.90,.095),(a+1.95,.112),(a+2.08,.112)],'S',10)
    _loe(a+2.07,a+2.68,.108,(a+2.20,a+2.57),.035,(-30,-90,30,90,150,210),10)
PK=dict(bang_dem=bang_dem,dan_trong=dan_trong,dan_den=dan_den,khung_ray=khung_ray,nong_dai=nong_dai)
THAY={'bang_dem':['de_bang'],'khung_ray':['khung_ngam'],'nong_dai':['nong','dau_loe']}   # phụ kiện lắp thay bộ phận gốc
def dung(ds):
    than_sung();khung_ngam();nong_ngan()
    bay=set(ds)==set(BAY)           # kiểu "so": ảnh mẫu bày thân trần và mọi phụ kiện rời, không bỏ bộ phận gốc
    for p in ds:
        n,l=p.split('_',1)
        if p in PK: PK[p]()
        else: bo('pk_'+p);C.lap(l,GAN[n],**({'co':'lien'} if l=='giam_thanh' else {}))          # kính, đầu nòng dùng chung (phu_kien_chung.py)
        if n=='dau': xoa_bo('dau_loe')
        if not bay:
            for t in THAY.get(p,[]): xoa_bo(t)
TEN_KHAU='P90 (tên làm việc): tiểu liên bullpup băng đạn trên lưng'
DAI=5.0
CAU_HINH={'mac_dinh':['bang_dem','dan_trong'],'nong_dai':['bang_dem','dan_den','khung_ray','nong_dai'],
          'giam_thanh':['bang_dem','dan_trong','kinh_cham_do_ong','dau_giam_thanh'],
          'kinh_holo':['bang_dem','dan_den','kinh_holo'],'tran':[]}
# Chỗ gắn đồ dùng chung: kinh = giữa mặt trên ray; dau = trên cổ nòng, lùi sát mặt trước thân để giảm thanh không hở cổ (lắp thay dau_loe), bán kính nòng.
GAN={'kinh':(3.78,0,.81),'dau':(4.71,0,0,.085)}
# neo từng phụ kiện: điểm trên súng và điểm ảnh tương ứng trên ảnh mẫu (ảnh mẫu bày rời)
BAY={'bang_dem':((.135,-.25,.14),(98,216)),'khung_ray':((3.05,-.11,.785),(162,210.5)),'dan_trong':((1.36,-.232,.445),(138,563)),'dan_den':((1.36,-.232,.445),(405,632)),
     'nong_dai':((6.66,0,0),(1285,388))}
THAO=dict(de_bang=(-.5,0,0),bang=(-.7,0,0),lay_bang=(0,-.9,0),khung_ngam=(0,0,1.15),khung=(0,0,1.15),dan=(0,0,.55),nong=(.6,0,0),dau_loe=(1.0,0,0),dau=(1.0,0,0),kinh=(0,0,1.7),
          can_len_dan=(0,-1.1,0),co=(0,0,-1.0),chot_an_toan=(0,0,-1.25))
MO=dict(dan=(-1.7,0,.3),can_len_dan=(-.75,0,0))  # băng đạn vẽ ở vị trí đã nhấc đuôi và rút lùi khỏi rãnh; tay kéo lùi hết hành trình
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 32 độ, chúc 22 độ, cách 34 đơn vị. Suy từ độ dốc của cạnh dọc và cạnh ngang (nắp băng đạn, răng ray), rồi kiểm bằng
# hai thứ không dùng để suy: ê-líp miệng nòng (tỉ lệ 0,49) và ray lưng (bốn góc cùng ra cao 0,80, rộng 22 mm). Góc xoay thừa 0,13 độ.
# Mốc a: tâm mặt chụp lửa; mốc b: trục nòng ở đuôi súng.
ANH_MAU=dict(co=(1344,756),yaw=32,pitch=22,xa=34.0,nhin=(2.5,0,0),a=(5.0,0,0),b=(0,0,0),pa=(854.4,438.8),pb=(400.5,331.5),luoi=(-.2,5.4,-1.6,1.4),
             den=((2.8,0,-.5),9.0),vung_than=(380,290,870,525))

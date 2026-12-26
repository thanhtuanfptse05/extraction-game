"""Kar98k (tên làm việc; tên trong game đặt sau): súng trường khóa nòng Thế chiến 2, báng gỗ nguyên khối, nạp kẹp 5 viên từ trên xuống.
Lượt 3 (25/12/2026): dựng lại hình kiểu mặt vát, giữ góc máy và chuẩn khớp của lượt 2. Mỗi bộ phận viết một lần với tham số B: B=Nhe() ra bản vào game,
B=Net() ra bản nét cùng số đo để in chi tiết (in_chi_tiet.py). Khe mảnh in bằng _khe(), màu rằn ri và vân gỗ in bằng _lop_mau().
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/15-kar98k.png (1344 x 756). Số đo đọc từ ảnh bằng máy ảnh ANH_MAU (kiểm bằng do/goc_may.py)
và so bóng dáng từng cột ảnh; không lấy từ mẫu gốc 1 (mau_khoa_nong.py). Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.

Nguồn số:
- Thân máy và nòng: phần BASE của ảnh. Cỡ theo nòng thật 600 mm (mặt trước vòng thân máy tới miệng nòng).
- Báng: ảnh vẽ cả ba báng nhỏ hơn thân khoảng 0,74 lần. Mỗi báng phóng ĐỀU một hệ số (1/0,74) cho vừa thân máy, không kéo riêng ốp trước.
  Kết quả: ốp trước ngắn như ảnh vẽ (kiểu báng săn), mũi báng ở x = 7,5, không tới chỗ đai trước của ảnh.
- Đai thép và que thông nòng đi theo báng gỗ và báng rằn ri (dựng ở mũi báng), không có ở báng nhựa.
- Ốp trên trùm từ sau vòng thân máy tới đai, chừa ô cho thước ngắm như ảnh.
- Súng thật không có ray: đế ray chuẩn (khop.ray) là bộ phận riêng 'de_ray', chỉ dựng khi lắp kính, bắt trên vòng thân máy, đoạn trước vươn trên ốp gỗ.
  Z_RAY thấp nhất vì má kẹp của kính ăn xuống dưới mặt ray 8 mm, tới sát ốp trên; muốn thấp nữa phải khoét ốp.
- Bề dày ngang (trục Y) là số ước theo súng thật cùng loại; một ảnh ba phần tư không cho số đó.

Chuẩn khớp của khẩu này:
- Báng ôm cả thân máy và nòng, không nối ở mặt sau thân. Mount_Stock đặt ở đầu vít chân trước (mặt dưới tấm đáy trước, chỗ vít bắt
  báng vào thân máy từ dưới lên), hướng ra là xuống: thân máy hạ vào lòng máng của báng từ trên xuống. KHOP['bang'] là lòng máng đó.
- Mount_Mag ở miệng ổ hộp đạn trên tấm đáy. Món mặc định là nắp đáy (hộp đạn liền 5 viên nằm trong thân); hộp rời 10 viên cắm vào cùng ổ.
- Kẹp đạn 5 viên là món riêng ở rãnh dẫn kẹp của cầu sau (chỗ gắn thêm 'kep'). Chỗ này không có món mặc định: kẹp chỉ cắm vào lúc nạp.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang là số ước.
- Báng nhựa: ảnh có vòng cò nhựa liền báng; bản dựng dùng vòng cò thép của thân máy nên báng nhựa không có vòng cò riêng.
- Bóng dáng thân trùng ảnh 88,3%, bỏ vùng đai trước và que thông thì 91,5% (mốc cần 93%): ảnh vẽ đai trước và que thông trên nòng, bản dựng để chúng đi theo báng; còn lại lệch 1 tới 2 điểm ảnh dọc mép.
- Thép dùng chất chung 'S' cho đồng bộ với các khẩu khác: ở phòng chụp tối hơn ảnh mẫu (độ sáng giữa 54 so với 80).
- Thân máy khi trống (co rỗng) vẫn dựng đế ray để kiem_khop.py có mặt khớp mà kiểm.
- Khớp ôm: KHOP['bang'] khai cả lòng máng, nên kiem_khop không bắt được chỗ báng xuyên thân máy; phải soi ảnh ngang và ảnh trên
  ở lòng máng, cổ báng và mũi báng."""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='Kar98k: súng trường khóa nòng báng gỗ'
DAI=10.85
LOP='truong'
VAT_LIEU_RIENG={'R_go':dict(ten='Kar Walnut',kieu='go',mau='754E33',mau2='875D3E'),'R_go2':dict(ten='Walnut Dark',kieu='go',mau='62402A',mau2='6F4B32'),'R_go3':dict(ten='Walnut Light',kieu='go',mau='855A3A',mau2='906542'),
                'R_nham':dict(ten='Grip Dots',kieu='nhua',mau='46494C'),'R_nham0':dict(ten='Grip Base',kieu='nhua',mau='1C1D1F'),
                'R_ran':dict(ten='Field Camo',kieu='nhua',mau='9C9178',mau2='5F5848'),
                'R_ran1':dict(ten='Camo Sand',kieu='nhua',mau='978B6C'),'R_ran2':dict(ten='Camo Olive',kieu='nhua',mau='5F5E40'),
                'R_ran3':dict(ten='Camo Brown',kieu='nhua',mau='725440'),'R_ran4':dict(ten='Camo Pale',kieu='nhua',mau='A69D80'),      # bốn màu mảng, chỉ dùng ở bản nét
                'R_dau':dict(ten='Copper Jacket',kieu='thep',mau='A0603C')}

def a_day(x): return -.545+.041*(x-2.5)          # mặt trên tấm đáy (vòng cò, nắp đáy), dốc lên phía trước như ảnh
Z_RAY=.262                                        # mặt trên đế ray: thấp nhất mà má kẹp của mọi kính còn hở vòng thân máy và ốp gỗ
def b_day(x): return a_day(x)-.078                  # mặt dưới tấm đáy
X_O,X1_O,X2_O=4.09,3.62,4.56                       # giữa, đầu sau, đầu trước của miệng ổ hộp đạn trên tấm đáy
X_VIT=4.89                                        # vít chân trước: báng bắt vào thân máy ở đây
X_KEP,Z_KEP=3.66,.178                             # rãnh dẫn kẹp đạn ở mép trước cầu sau
# Ổ khớp riêng của khẩu. sau: món ăn sâu tối đa sau điểm gắn; rong: nửa cỡ lòng ổ (theo hướng lên của điểm gắn, theo chiều ngang)
KHOP=dict(dan=dict(sau=.285,rong=(.47,.115)),          # ổ hộp đạn: miệng ổ trên tấm đáy 0,94 x 0,23, sâu tới đáy thân máy
          bang=dict(sau=.84,rong=(4.9,.262)),         # lòng máng của báng: từ vít chân trước lên tới đỉnh ốp trên, dài từ cổ báng tới mũi báng
          kep=dict(sau=.055,rong=(.028,.08)))         # rãnh dẫn kẹp: khoét sâu 5 mm, rộng 5 x 16 mm; ổ khai rộng hơn 0,5 mm cho phần lấn
CHO_THEM=dict(kep='Mount_Clip')
DIEM={'Mount_Optic':(5.11,0,Z_RAY),
      'Mount_Muzzle':(10.85,0,0),
      'Mount_Mag':((X_O,0,b_day(X_O)),(.041,0,-1),(1,0,.041)),   # vuông góc tấm đáy (tấm dốc 2,3 độ); hướng lên vuông góc hướng ra
      'Mount_Stock':((X_VIT,0,b_day(X_VIT)),(0,0,-1)),       # đầu vít chân trước, hướng ra là xuống
      'Mount_Clip':(X_KEP,0,Z_KEP),
      'Grip':(2.35,0,-.45),'SupportHand':(6.3,0,-.3),'MuzzlePoint':(10.85,0,0),'EjectPoint':(4.2,-.13,.08),'AimPoint':(3.0,0,.31)}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','giam_thanh','chup_lua','ham_giat'],dan=['lien','hop10'],bang=['go','nhua','ran_ri'],kep=['nam_vien'])
MAC_DINH=dict(dau='tron',dan='lien',bang='go')     # kẹp đạn không có món mặc định (xem đầu tệp)

# ---------------- một bộ số đo, hai bản dựng ----------------
class Nhe:
    """Bản nhẹ vào game: ít cạnh, ghép bằng boolean thật (khoi_nhe.py)."""
    net=False
    def __init__(s,goc=(0,0,0)): s.goc=Vector(goc)
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return H.tien(bd,tam,truc,n,pha=pha)
    def loft(s,T,bo=0): return H.loft(T)
    def ong(s,P,R,n=8): return _ong_cong(P,R,n)
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def ra(s,ten,ch,o,co=.004,tg=0,gan=.0025):
        n,h=H.don(o,gan);assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(-s.goc));them(o,ch)
class Net:
    """Bản nét để in chi tiết: cùng số đo, mép bo, mặt trụ tròn (khoi_net.py)."""
    net=True
    dang=(0,0,0)
    def __init__(s,goc=(0,0,0)): s.goc=Net.dang=goc
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return X.dun(P,a,b,truc,max(vat,.006),bo)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,y1,y2,z1,z2,max(vat,.006))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return X.tien(bd,tam,truc,.005)
    def loft(s,T,bo=.02): return X.noi_mat(T,bo,.008,False)
    def ong(s,P,R,n=8): return _ong_net(P,R)
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def ra(s,ten,ch,o,co=.004,tg=8000,gan=0): X.M(ten,ch,o.doi(*[-q for q in s.goc]),co,tg)
def _ong_cong(P,R,n=8):
    """Ống n cạnh đi theo các điểm P, bán kính R ở từng điểm."""
    P=[Vector(p) for p in P];V=[];m=len(P);u=None
    for i,p in enumerate(P):
        d=((P[i]-P[i-1]).normalized() if i else Vector())+((P[i+1]-P[i]).normalized() if i<m-1 else Vector());d.normalize()
        u=Vector((1,0,0)) if u is None else u;u=(u-d*u.dot(d)).normalized();w=d.cross(u)
        V+=[p+R[i]*(math.cos(2*math.pi*(k+.5)/n)*u+math.sin(2*math.pi*(k+.5)/n)*w) for k in range(n)]
    return H._ob(V,[(a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i) for a in range(m-1) for i in range(n)]+[tuple(range(n)),tuple((m-1)*n+i for i in range(n))])
def _ong_net(P,R):
    import numpy as np
    P=[np.array(p,X.F) for p in P]
    def f(x,y,z):
        d=None
        for a,b,r1,r2 in zip(P,P[1:],R,R[1:]):
            e=b-a;t=np.clip(((x-a[0])*e[0]+(y-a[1])*e[1]+(z-a[2])*e[2])/float(e@e),0,1)
            q=np.sqrt((x-a[0]-t*e[0])**2+(y-a[1]-t*e[1])**2+(z-a[2]-t*e[2])**2)-(X.F(r1)+t*X.F(r2-r1));d=q if d is None else X._smin(d,q,.01)
        return d
    A=np.array(P);r=max(R);return X.S(f,A.min(0)-r,A.max(0)+r)
def _khe(k,vung):
    """Khe mảnh dưới 1,5 mm trên mặt khối k: chỉ in thành nét tối (khoét thật thì ra nét trắng)."""
    X.M('khe','D',PN.vet(k,vung).doi(*[-q for q in Net.dang]),.0022,3000)
def _muot(P,i,j):
    """Cắt góc một lượt cho đoạn cong P[i:j]: đường gãy thành cong mềm hơn, giữ nguyên hai đầu."""
    Q=[P[i]]
    for a,b in zip(P[i:j-1],P[i+1:j]): Q+=[(.75*a[0]+.25*b[0],.75*a[1]+.25*b[1]),(.25*a[0]+.75*b[0],.25*a[1]+.75*b[1])]
    return P[:i]+Q[:1]+Q[2:-1]+[P[j-1]]+P[j:]
def _oc_xe(B,x,z,y,r=.04):
    """Vít đầu xẻ rãnh trên hông phải (y âm), chỉ có ở bản nét."""
    q=1 if y>0 else -1
    X.M('vit','T',X.cat(X.tien([(-.03,r),(.012,r)],(x,y,z),'y',.004) if q>0 else X.tien([(-.012,r),(.03,r)],(x,y,z),'y',.004),X.hop(x-r*1.2,x+r*1.2,y-.02 if q<0 else y+.002,y-.002 if q<0 else y+.02,z-.006,z+.006,.001),.002).doi(*[-q for q in Net.dang]),.0025,900)

# ---------------- thân súng ----------------
# Mặt cắt thân máy (y,z): vòng tám cạnh phía trên, vát xuống đáy phẳng.
def _mc(w,zt,zb,vai,yb=.14): return [(-w*.42,zt),(-w,vai),(-w,-.1),(-yb,-.165),(-yb,zb),(yb,zb),(yb,-.165),(w,-.1),(w,vai),(w*.42,zt)]
def than_may(B):
    """Thân máy: vòng trước, cầu sau có rãnh kẹp đạn, cửa thoát vỏ khoét thật, đuôi, vấu chịu giật."""
    k=B.loft([(4.575,_mc(.2,.187,-.195,.07)),(5.035,_mc(.2,.187,-.195,.07)),(5.06,_mc(.187,.173,-.18,.062,.12))])
    k=B.gop(k,B.loft([(3.42,_mc(.18,.166,-.185,.035)),(3.44,_mc(.192,.178,-.193,.04)),(4.6,_mc(.192,.178,-.193,.04))]))
    k=B.tru(k,B.dun(H.cham([(3.755,.4),(3.755,-.074),(4.60,-.074),(4.60,.4)],{1:.055,2:.055}),-.4,.118))                                   # cửa thoát vỏ, mép dưới bo góc
    k=B.tru(k,B.dun([(3.9,.4),(3.9,.085),(4.60,.105),(4.60,.4)],.1,.4),B.dun(H.cham([(3.755,.4),(3.755,.045),(3.92,.045),(3.92,.4)],{1:.04,2:.04}),.09,.4))   # thành trái thấp, khuyết ngón cái
    k=B.gop(k,B.dun(H.cham([(3.52,.08),(3.52,.2),(3.735,.2),(3.735,.08)],{1:.05,2:.04}),.092,.165,vat=.01))                                     # tai trái của rãnh dẫn kẹp
    k=B.tru(k,B.hop(X_KEP-.025,X_KEP+.025,-.08,.08,Z_KEP-.05,.4),B.hop(X_KEP,3.85,-.05,.05,Z_KEP-.05,.4))                                 # rãnh dẫn kẹp, mở về trước
    k=B.gop(k,B.dun([(2.58,-.16),(2.72,-.148),(3.5,-.148),(3.5,-.245),(2.9,-.25),(2.72,-.215),(2.58,-.215)],-.105,.105,vat=.012))           # đuôi
    k=B.gop(k,B.dun(H.cham([(4.70,-.15),(4.95,-.15),(4.95,-.305),(4.70,-.305)],{2:.03,3:.03}),-.1,.1,vat=.012))                             # vấu chịu giật
    k=B.tru(k,B.tien([(2.4,.172),(3.43,.172)],(0,0,.025),n=12),B.tien([(3.3,.122),(4.8,.122)],n=12),B.hop(3.80,4.54,-.075,.075,-.4,.05))                                       # lòng máng đuôi, lòng khóa nòng, cửa nạp đạn xuống hộp
    if B.net:
        _khe(k,X.hop(3.5,3.508,-.3,-.187,-.2,.3,.001))
        _khe(k,X.hop(3.8,4.56,-.3,-.187,-.112,-.104,.001))
    k=B.tru(k,B.tien([(.172,.02),(.3,.02)],(4.82,0,-.02),'y',8))                          # lỗ thoát khí bên trái
    B.ra('than_may','S',k,.004,24000)
    # bên trái: hãm khóa nòng (hộp có lò xo lá, chốt xoay, vấu kéo) như súng thật
    k=B.dun(H.cham([(3.45,.03),(3.45,.118),(3.70,.118),(3.735,.09),(3.735,.03)],{0:.014,1:.02}),.17,.226,vat=.01)
    k=B.tru(k,B.dun([(3.50,.055),(3.50,.092),(3.64,.092),(3.64,.055)],.212,.3))
    k=B.gop(k,B.dun([(3.425,.045),(3.425,.105),(3.475,.105),(3.475,.045)],.19,.262,vat=.01))
    B.ra('ham_khoa','S',k,.003,6000)
    B.ra('la_lo_xo','S',B.dun([(3.49,.062),(3.49,.085),(3.66,.085),(3.66,.062)],.20,.221,vat=.004),.003,1200)
    B.ra('chot_ham','S',B.tien([(.2,.022),(.232,.022),(.238,.015)],(3.692,0,.073),'y',8),.003,900)
def nong(B):
    n=14
    B.ra('co_nong','S',B.tien([(5.04,.182),(5.09,.182),(5.102,.163),(5.122,.163),(5.134,.178),(5.17,.178),(5.185,.155),(5.63,.155)],n=14),.004,5000)
    if B.net: k=X.tien([(5.61,.15),(6.52,.15),(6.53,.13),(6.545,.13),(6.555,.16),(6.67,.16),(6.68,.119),(8.5,.113),(9.1,.1),(10.42,.095),(10.43,.108),(10.695,.108)],bo=.004);B.ra('ong','S',k,.005,16000)
    else: B.ra('ong','S',B.tien([(5.61,.15),(6.52,.15),(6.53,.132),(6.55,.132),(6.56,.16),(6.67,.16),(6.68,.119),(8.5,.113),(9.1,.1),(10.42,.095),(10.43,.108),(10.695,.108)],n=n))
    # đầu ruồi: chân dốc, lá đứng, đỉnh bo tròn phía trước
    k=B.dun([(10.43,.08),(10.45,.13),(10.60,.195),(10.693,.195),(10.693,.08)],-.045,.045,vat=.01)
    for x,z in((10.475,.137),(10.51,.153),(10.545,.169),(10.58,.185)): k=B.tru(k,B.dun([(x-.008,z+.05),(x+.008,z+.05),(x+.008,z-.006),(x-.008,z-.006)],-.1,.1))      # khía chống lóa trên dốc
    B.ra('dau_ruoi','S',B.gop(k,B.dun([(10.59,.17),(10.60,.278),(10.62,.287),(10.665,.275),(10.688,.24),(10.693,.17)],-.021,.021,vat=.005)),.003,5000)
def thuoc(B):
    """Thước ngắm: chân ôm nòng, khối trượt, lá thước dốc về trước, tai bản lề có chốt."""
    k=B.dun([(5.70,.10),(5.70,.185),(5.74,.2),(6.40,.19),(6.62,.178),(6.62,.10)],-.1,.1,vat=.012)
    k=B.gop(k,B.dun(H.cham([(6.43,.15),(6.43,.245),(6.50,.282),(6.585,.282),(6.625,.24),(6.625,.15)],{2:.025,3:.02}),-.098,.098,vat=.012))      # khối bản lề
    k=B.tru(k,B.hop(6.40,6.59,-.062,.062,.2,.4))                                                                                      # khe lá thước
    k=B.tru(k,B.dun([(5.98,.155),(5.98,.196),(6.36,.17),(6.36,.155)],-.2,-.088),B.dun([(5.98,.155),(5.98,.196),(6.36,.17),(6.36,.155)],.088,.2))   # rãnh lò xo lá hai bên
    if B.net:
        _khe(k,X.hop(5.70,5.76,-.11,.11,.14,.146,.001))
    for q in(-1,1): B.ra(f'chot_la{q}','S',B.tien([(-.112,.02),(-.106,.027),(-.08,.027)] if q<0 else [(.08,.027),(.106,.027),(.112,.02)],(6.545,0,.222),'y',8),.003,900)
    B.ra('chan_thuoc','S',k,.003,14000)
    la=B.dun([(5.76,.215),(5.76,.265),(5.97,.278),(6.56,.25),(6.56,.205),(5.97,.225)],-.058,.058,vat=.01)
    if B.net:
        for i in range(9): X.M(f'vach{i}','V',X.hop(6.05+i*.045,6.054+i*.045,-.045,.045 if i%2==0 else 0,.2715-i*.00214,.2755-i*.00214,.001),.002,60)
    B.ra('la_thuoc','S',la,.003,5000)
    kh=B.dun(H.cham([(5.76,.19),(5.76,.298),(5.95,.298),(5.95,.19)],{1:.022,2:.022}),-.118,.118,vat=.014)
    kh=B.tru(kh,B.dun([(5.75,.32),(5.76,.32),(5.83,.275),(5.76,.265),(5.75,.265)],-.02,.02))                                             # khe ngắm chữ V
    for q in(-1,1):
        for i in range(4): kh=B.tru(kh,B.hop(5.792+i*.036,5.808+i*.036,q*.108,q*.2,.205,.28))                                         # khía ngón tay hai bên
    B.ra('khoi_truot','S',kh,.003,9000)
    B.ra('nut','S',B.tien([(.11,.036),(.125,.044),(.155,.044),(.165,.034)],(5.75,0,.245),'y',8),.003,1200)                                      # nút khóa thước bên trái
def hop_dan(B):
    a=a_day;w=.136
    k=B.dun([(X1_O,-.17),(X2_O,-.17),(X2_O,a(X2_O)+.005),(X1_O,a(X1_O)+.005)],-w,w,vat=.014)
    for q in(-1,1):
        for x1,x2 in((3.70,4.02),(4.11,4.50)): k=B.tru(k,B.dun([(x1,-.225),(x2,-.225),(x2,a(x2)+.035),(x1,a(x1)+.035)],q*(w-.016),q*.3))      # bốn mảng hông lõm
    k=B.tru(k,B.hop(3.80,4.54,-.075,.075,-.242,-.1))
    rg=KHOP['dan']['rong'];b=b_day;k=B.tru(k,B.dun([(X_O-rg[0]+.03,-.8),(X_O+rg[0]-.03,-.8),(X_O+rg[0]-.03,-.27),(X_O-rg[0]+.03,-.27)],-rg[1],rg[1]))
    if B.net: _khe(k,X.hop(3.655,3.663,-.3,-.13,-.6,-.2,.001));_khe(k,X.hop(3.655,3.663,.13,.3,-.6,-.2,.001))
    B.ra('vo_hop_dan','S',k,.004,14000)
    B.ra('ban_nang','S',B.gop(B.dun([(3.82,-.25),(3.82,-.205),(3.86,-.19),(4.48,-.19),(4.52,-.205),(4.52,-.25)],-.068,.068,vat=.008),B.dun([(3.90,-.2),(3.93,-.17),(4.40,-.17),(4.46,-.2)],.004,.05,vat=.006)),.003,3000)      # bàn nâng đạn, thấy khi mở khóa nòng
def _lat(x1,x2,d1,d2): return [(x1,a_day(x1)+d1),(x2,a_day(x2)+d1),(x2,a_day(x2)+d2),(x1,a_day(x1)+d2)]
def vong_co(B):
    a,b=a_day,b_day
    MB=H.cham([(2.56,-.085),(3.50,-.085),(3.56,-.152),(4.58,-.152),(4.64,-.1),(4.955,-.1),(4.955,.1),(4.64,.1),(4.58,.152),(3.56,.152),(3.50,.085),(2.56,.085)],{0:.03,11:.03,5:.06,6:.06})
    k=B.giao(B.dun(_lat(2.5,5.0,0,-.078),-.3,.3),B.dun(MB,-1.2,0,'z'))
    ngoai=[(2.67,-.57),(2.70,-.66),(2.76,-.785),(2.84,-.90),(2.95,-.965),(3.09,-.985),(3.23,-.97),(3.34,-.905),(3.42,-.815),(3.47,-.675),(3.57,-.585),(3.57,-.53),(2.67,-.57)]
    k=B.gop(k,B.dun(_muot(ngoai[:-1],1,10),-.07,.07,vat=.016))
    trong=[(2.855,-.6),(2.855,-.69),(2.895,-.80),(2.98,-.885),(3.10,-.922),(3.22,-.908),(3.30,-.845),(3.345,-.745),(3.35,-.655),(3.30,-.59)]
    k=B.tru(k,B.dun(_muot(trong,1,9),-.2,.2))
    rg=KHOP['dan']['rong'];k=B.tru(k,B.hop(X_O-rg[0]+.03,X_O+rg[0]-.03,-rg[1],rg[1],-1.1,-.2),B.hop(3.0,3.14,-.035,.035,-.615,-.4))      # miệng ổ hộp đạn, khe cò
    if B.net:
        _oc_xe(B,3.505,-.57,-.088,.026)
        for q in(-1,1): _khe(k,X.dun([(2.5,-.582),(5.0,-.48),(5.0,-.486),(2.5,-.588)],q*.08,q*.3,'y',.001))
    B.ra('vong','S',k,.004,20000)
    for i,(x,r_) in enumerate(((2.70,.052),(X_VIT,.058))):                                                                  # đầu vít xẻ rãnh bắt báng, nhìn từ dưới
        z=b_day(x);B.ra(f'dau_vit{i}','S',B.tru(B.tien([(z-.012,r_*.8),(z-.006,r_),(z+.02,r_)],(x,0,0),'z',10),B.hop(x-.1,x+.1,-.009,.009,z-.05,z-.003)),.003,1500)
    B.ra('tru_sau','S',B.tien([(-.575,.044),(-.29,.044),(-.28,.06),(-.2,.06)],(2.69,0,0),'z',8),.004,1500)
    B.ra('tru_truoc','S',B.gop(B.dun(H.cham([(X_VIT-.075,-.062),(X_VIT+.045,-.062),(X_VIT+.045,.062),(X_VIT-.075,.062)],.02),-.5,-.29,'z')),.004,1500)
    k=B.dun(H.cham([(3.33,-.17),(3.33,-.32),(3.39,-.34),(3.54,-.34),(3.54,-.17)],{1:.02}),-.055,.055,vat=.01)
    B.ra('co_cau','S',B.gop(k,B.dun([(3.34,-.32),(3.375,-.43),(3.355,-.53),(3.42,-.53),(3.445,-.43),(3.445,-.32)],-.032,.032,vat=.006)),.004,3000)
def co_(B):
    k=B.dun([(2.985,-.53),(2.972,-.585),(2.964,-.64),(2.960,-.70),(2.963,-.755),(2.972,-.80),(2.989,-.842),(3.012,-.872),(3.04,-.893),(3.075,-.907),(3.087,-.890),(3.062,-.862),(3.043,-.83),(3.031,-.79),(3.027,-.75),(3.031,-.695),(3.043,-.64),(3.085,-.53)],-.03,.03,vat=.01)
    if B.net:
        for i in range(4): _khe(k,X.hop(2.94,2.99,-.018+i*.012-.002,-.018+i*.012+.002,-.82,-.62,.001))
    B.ra('la_co','S',k,.003,4000)
def khoa(B):
    """Phần khóa nòng xoay theo tay: thân trụ, tay khóa cong, núm mặt vát."""
    k=B.tien([(3.16,.115),(4.6,.115)],n=16)
    for x in(3.98,4.12): k=B.tru(k,B.tien([(-.2,.016),(-.095,.016)],(x,0,-.005),'y',6))
    if B.net:
        _khe(k,X.hop(3.3,4.62,-.2,-.09,.046,.053,.001));_khe(k,X.hop(4.46,4.466,-.2,-.05,.05,.2,.001))
    B.ra('than_khoa','S',k,.004,9000)
    k=B.ong([(3.30,-.02,.01),(3.30,-.15,.0),(3.285,-.215,-.035),(3.262,-.262,-.115),(3.24,-.297,-.23),(3.222,-.322,-.34)],[.06,.058,.055,.052,.047,.045],10)
    B.ra('tay_khoa','S',k,.003,6000)
    r=.106;B.ra('num','S',B.tien([(r*math.cos(t),max(.02,r*math.sin(t))) for t in(math.pi*q/8 for q in range(9))][::-1],(3.22,-.325,-.405),'z',14),.003,5000)
def duoi_khoa(B):
    """Phần khóa nòng chỉ trượt, không xoay (như súng thật): móc kéo vỏ, vỏ chốt hai tầng, đuôi kim hỏa. Cờ an toàn là món riêng."""
    B.ra('moc_keo','S',B.dun([(-.108,.044),(-.128,.036),(-.133,-.03),(-.12,-.072),(-.1,-.072)],3.88,4.44,'x',vat=.006),.003,2000)                 # móc kéo vỏ nổi trên hông
    k=B.gop(B.tien([(3.08,.12),(3.095,.17),(3.2,.17),(3.22,.155)],(0,0,.022),n=16),B.tien([(2.88,.094),(2.895,.108),(3.1,.116)],(0,0,.005),n=8))       # vành và vỏ dưới
    k=B.gop(k,B.tien([(2.94,.066),(2.955,.08),(3.1,.084)],(0,0,.115),n=10))                                                              # ống trên giữ cần an toàn
    if B.net:
        _khe(k,X.hop(3.005,3.013,-.2,.2,-.1,.06,.001))
        _khe(k,X.hop(2.93,3.05,-.2,-.099,.012,.019,.001))
    B.ra('vo_chot','S',k,.0035,12000)
    k=B.tien([(2.73,.064),(2.745,.08),(2.79,.08),(2.797,.07),(2.815,.07),(2.822,.086),(2.9,.086)],(0,0,0),n=14)
    k=B.tru(k,B.tien([(2.7,.026),(2.75,.026)],(0,0,0),n=8))
    B.ra('kim_hoa','S',k,.003,5000)

def co_an_toan(B):
    """Cờ an toàn trên đuôi khóa nòng: trượt cùng đuôi khóa nòng, lật quanh trục dọc (y 0, z 0,135) từ trái (bắn) sang phải (khóa)."""
    k=B.gop(B.tien([(2.865,.055),(2.875,.067),(2.945,.067),(2.955,.055)],(0,0,.135),n=10),B.dun(H.cham([(2.885,.13),(2.885,.217),(2.94,.217),(2.94,.13)],{1:.02,2:.02}),-.02,.075,vat=.006))
    if B.net:
        for i in range(5): _khe(k,X.hop(2.8,2.99,.004+i*.014,.009+i*.014,.21,.24,.001))
    B.ra('an_toan','S',k,.003,5000)

def than_sung(co):
    B=Nhe()
    bo('nong_hop');than_may(B);nong(B);khop.co_nong(10.85,LOP,'S')
    if 'kinh' in co or not co:                      # súng thật không có ray: đế ray chỉ có khi lắp kính (và ở thân trần, để kiem_khop.py kiểm mặt khớp), bắt trên vòng thân máy, đoạn trước vươn trên ốp gỗ
        bo('de_ray');de_ray(B);khop.ray(4.62,5.6,DIEM['Mount_Optic'][2],'S')
    bo('thuoc_ngam');thuoc(B)
    bo('hop_dan');hop_dan(B)
    bo('vong_co');vong_co(B)
    bo('co');co_(B)
    bo('khoa_nong');khoa(B)
    bo('duoi_khoa');duoi_khoa(B)
    bo('co_an_toan');co_an_toan(B)
def de_ray(B):
    k=B.dun([(4.605,.12),(4.605,Z_RAY-.045),(5.045,Z_RAY-.045),(5.045,.12)],-.088,.088,vat=.006)
    B.ra('chan_ray','S',k)

# ---------------- món riêng: số đo theo tọa độ súng, dời về quanh điểm gắn lúc ra khối (gốc món = điểm gắn) ----------------
TRUC_MON={'Mount_Stock':((0,0,-1),(1,0,0))}       # báng dựng theo trục súng, cùng hướng với điểm gắn: khop.dung() chỉ dời, không xoay
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
def _sc(zt,zb,w,ct,cb,ft,fb): return [(-w*ft,zt),(-w,zt-ct),(-w,zb+cb),(-w*fb,zb),(w*fb,zb),(w,zb+cb),(w,zt-ct),(w*ft,zt)]
# Trạm báng: x, đỉnh, đáy, nửa dày, vát trên, vát dưới, tỉ lệ mặt đỉnh, tỉ lệ mặt đáy. Đọc từ ảnh rồi phóng đều 1/0,74.
GO=[(.10,-.29,-1.54,.22,.19,.16,.34,.45),(.82,-.215,-1.31,.225,.19,.15,.34,.45),(1.68,-.145,-.985,.19,.21,.15,.35,.45),
    (1.89,-.218,-1.003,.173,.2,.17,.47,.45),(2.02,-.247,-1.045,.17,.19,.17,.52,.45),(2.13,-.25,-1.062,.169,.175,.17,.56,.45),(2.24,-.23,-1.035,.17,.165,.17,.59,.45),(2.34,-.19,-.955,.174,.155,.17,.62,.45),(2.45,-.14,-.83,.184,.13,.15,.67,.48),
    (2.60,-.082,-.695,.2,.09,.115,.76,.53),(2.90,-.03,-.607,.235,.045,.09,.88,.6),(4.55,.0,-.54,.24,.04,.09,.9,.6),(5.08,.05,-.515,.232,.03,.1,.93,.55),
    (7.18,.045,-.335,.18,.03,.1,.95,.5),(7.515,.03,-.315,.165,.03,.1,.95,.5)]
NHUA=[(.10,-.21,-1.40,.22,.2,.16,.4,.45),(.51,-.17,-1.38,.225,.2,.16,.4,.45),(1.33,-.14,-1.11,.2,.2,.15,.4,.45),(1.62,-.14,-1.0,.185,.2,.15,.42,.45),
      (1.90,-.225,-.96,.17,.19,.15,.5,.45),(2.02,-.235,-1.04,.168,.18,.15,.5,.45),(2.14,-.225,-1.12,.168,.17,.14,.55,.45),(2.27,-.2,-1.15,.17,.16,.14,.57,.45),(2.40,-.165,-1.135,.174,.14,.14,.62,.45),(2.51,-.12,-1.065,.184,.12,.16,.7,.45),(2.60,-.09,-.945,.194,.095,.15,.75,.48),
      (2.68,-.065,-.8,.205,.07,.14,.8,.5),(2.88,-.04,-.63,.235,.05,.1,.85,.6),(4.55,-.01,-.545,.24,.05,.1,.85,.6),(5.08,.02,-.525,.232,.05,.11,.85,.55),(6.95,.01,-.42,.2,.05,.12,.8,.5),(7.17,-.0,-.385,.185,.05,.12,.75,.45)]
def tram(T): return [(x,_sc(*q)) for x,*q in T]
def _bang(B,T,x2,thang=False):
    """Thân báng đã khoét: lòng máng thân máy, ổ hộp đạn, khe cò, rãnh nòng, chỗ tay khóa nòng, mép thấp ở cửa thoát vỏ."""
    k=B.loft(T,.015)
    k=B.tru(k,B.hop(3.38,5.075,-.2005,.2005,-.2,.5),B.hop(2.565,3.4,-.109,.109,-.256,.5),B.hop(3.57,4.98,-.147,.147,-.31,-.19),B.hop(3.57,4.60,-.147,.147,-1,-.3),B.hop(2.98,3.6,-.06,.06,-1,-.2))
    k=B.tru(k,B.dun([(-.18,.3),(-.18,-.04),(-.1,-.17),(.1,-.17),(.18,-.04),(.18,.3)],2.70,3.40,'x'))                                          # chỗ vỏ chốt
    k=B.tru(k,B.hop(5.0,5.19,-.187,.187,-.187,.3),B.tien([(5.1,.168),(x2+.1,.168)],n=8))        # rãnh nòng
    k=B.tru(k,B.dun(H.cham([(3.19,.4),(3.19,-.1),(3.375,-.1),(3.375,.4)],0),-.5,-.05))                                              # khe tay khóa nòng
    k=B.tru(k,B.dun(H.cham([(3.05,-.09),(3.40,-.09),(3.40,-.50),(3.05,-.50)],{1:.05,2:.06,3:.06}),-.5,-.205))                                # hõm quanh núm
    k=B.tru(k,B.dun([(3.79,.4),(3.79,-.05),(3.84,-.078),(4.50,-.078),(4.57,-.03),(4.57,.4)],-.5,-.1))                                              # mép thấp ở cửa thoát vỏ
    return k
def _khoen(B,x,z,rong=.13,cao=.1):
    """Khoen dây đeo dưới báng."""
    P=H.cham([(x-rong/2-.02,z),(x+rong/2,z),(x+rong/2+.02,z-cao),(x-rong/2,z-cao)],.025);Q=H.cham([(x-rong/2+.012,z-.026),(x+rong/2-.022,z-.026),(x+rong/2-.008,z-cao+.026),(x-rong/2+.026,z-cao+.026)],0)
    B.ra('khoen','S',B.tru(B.dun(P,-.017,.017),B.dun(Q,-.1,.1)),.003,1500)
OP=[(5.235,.196,.172),(6.66,.179,.178),(7.24,.166,.18)]       # ốp trên: x, nửa rộng, đỉnh
def _op_tren(B,m):
    """Ốp trên trùm nòng từ vòng thân máy tới đai, chừa ô cho thước ngắm; vành thép ở đầu sau."""
    mc=lambda w,zt,d=0: [(-(w+d),.046-d),(-(w+d),.085),(-w*.52,zt+d),(w*.52,zt+d),(w+d,.085),(w+d,.046-d)]
    long_=lambda: B.tien([(4.9,.168),(7.7,.168)],n=8)
    k=B.tru(B.loft([(x,mc(w,zt)) for x,w,zt in OP],.012),long_(),B.hop(5.66,6.66,-.104,.104,.0,.5))
    if B.net: _lop_mau(B,'op',k,RAN_RI if m=='R_ran' else VAN_GO)
    else: B.ra('op_tren',m,k)
    B.ra('vanh_sau','S',B.tru(B.loft([(5.18,mc(.196,.172,.003)),(5.24,mc(.196,.172,.003))],.01),B.tien([(5.1,.167),(5.3,.167)],n=8)),.004,2500)
def _dai_truoc(B):
    """Đai thép hai vòng nối nhau ở hông, vít ngang, ống que thông có gân, que thông, khoen dây đeo."""
    co=lambda x,d: [(q*y,z) for q,y,z in (lambda t:[(-1,.095,.182+d),(-1,.186+d-t,.085),(-1,.186+d-t,-.232+t),(-1,.09,-.342-d+t),(1,.09,-.342-d+t),(1,.186+d-t,-.232+t),(1,.186+d-t,.085),(1,.095,.182+d)])((x-7.2)*.045)]
    k=B.loft([(x,co(x,d)) for x,d in((7.2,.008),(7.33,.008),(7.334,-.003),(7.374,-.003),(7.378,.006),(7.525,.004))],.01)
    k=B.gop(k,B.dun([(7.3,-.02),(7.4,-.02),(7.4,-.14),(7.3,-.14)],-.1895,.1895))
    k=B.tru(k,B.tien([(7.0,.13),(7.8,.13)],n=8))
    B.ra('dai','S',k,.004,12000)
    if B.net: _oc_xe(B,7.265,-.07,-.192,.03)
    else: B.ra('vit_dai','S',B.tien([(-.206,.03),(-.17,.03)],(7.265,0,-.07),'y',6))
    k=B.dun(H.cham([(-.05,-.115),(.05,-.115),(.062,-.2),(.045,-.262),(-.045,-.262),(-.062,-.2)],.0),7.5,7.80,'x')
    for z in(-.155,-.215): k=B.tru(k,B.hop(7.53,7.9,-.1,-.05,z-.009,z+.009))
    B.ra('ong_que','S',k,.003,4000)
    k=B.tien([(7.78,.024),(8.3,.024),(8.305,.036),(8.485,.034)],(0,0,-.215),n=5)
    B.ra('que_thong','S',B.tru(k,B.hop(8.33,8.38,-.1,.1,-.223,-.207)) if B.net else k,.003,2500)
    _khoen(B,7.43,-.33)
def _phan_bang_go(B,m,go):
    """Khe dây đeo, đĩa thép, chốt ngang, đế báng: chung cho báng gỗ và báng rằn ri."""
    k=B.tru(go,B.dun([(1.24,-.45),(1.42,-.45),(1.50,-.52),(1.70,-.52),(1.70,-.76),(1.24,-.76)],-.4,-.175),B.hop(1.31,1.37,-.5,.5,-.73,-.48))
    k=B.tru(k,B.tien([(-.4,.118),(-.2,.118)],(.93,0,-.71),'y',12))
    return k
def _kim_khi_bang(B):
    B.ra('dia','S',B.tien([(-.18,.116),(-.232,.112),(-.231,.09),(-.203,.034)],(.93,0,-.71),'y',8),.003,4000)
    if B.net: B.ra('lo','D',B.tien([(-.207,.036),(-.15,.036)],(.93,0,-.71),'y',6),.003,300)
    B.ra('chot_ngang','S',B.tien([(-.246,.038),(.246,.038)],(4.72,0,-.33),'y',6),.004,1500)
    P=_sc(*GO[0][1:]);co=lambda d: [(y*(1+d/.22),-.915+(z+.915)*(1+d/.62)) for y,z in P]
    k=B.loft([(0,co(-.012)),(.018,co(.008)),(.105,co(.008))],.012)
    B.ra('de_bang','S',k,.005,5000)
def bang_go(m,B=None):
    B=B or Nhe(_goc('Mount_Stock'));go=_phan_bang_go(B,m,_bang(B,tram(GO),7.5))
    if B.net: _lop_mau(B,'go',go,RAN_RI if m=='R_ran' else VAN_GO)
    else: B.ra('go',m,go)
    _op_tren(B,m)
    _kim_khi_bang(B);_dai_truoc(B)
def _dom(hat,tl,nguong):
    """Trường nhiễu mảng: âm là trong mảng. tl: độ dày mảng theo ba trục (số lớn = mảng ngắn)."""
    import numpy as np
    g=np.random.default_rng(hat);W=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
    def f(x,y,z):
        v=0
        for w,p in W: v=v+np.sin(X.F(w[0])*x+X.F(w[1])*y+X.F(w[2])*z+X.F(p))
        return X.F(nguong)-v
    return f
RAN_RI=((None,'R_ran1'),((11,(6.5,6.5,8),.7),'R_ran2'),((29,(6.5,6.5,8),1.2),'R_ran3'),((47,(8,8,10),2.6),'R_ran4'))     # nền cát, đốm ô liu, đốm nâu, đốm nhạt như ảnh mẫu
VAN_GO=((None,'R_go'),((5,(.7,3,14),1.4),'R_go2'),((17,(.6,3,15),2.0),'R_go3'))                                          # nền óc chó, vân sẫm và vân sáng chạy dọc báng
def _lop_mau(B,ten,k,LOP_):
    """Bản nét nhiều màu: mỗi màu là một lớp vỏ của báng, ngoài mảng của nó thì chìm dần dưới lớp trước, dốc rất thoải nên ranh giới màu không có bậc hay gờ (dốc gắt thì in ra nét đứt)."""
    import numpy as np
    n=len(LOP_)
    for i,(d,ch) in enumerate(LOP_):
        t=X.F(.0015*(n-1-i));f=_dom(d[0]+(2 if ten=='op' else 0),*d[1:]) if d else None
        q=X.S((lambda x,y,z,t=t,f=f:k.f(x,y,z)+t+np.clip(X.F(.005)*(f(x,y,z)+X.F(.2)),0,X.F(.009))) if f else (lambda x,y,z,t=t:k.f(x,y,z)+t),k.lo,k.hi)
        B.ra(ten+str(i),ch,q,.0075,90000)
def _nham(B,s,P,buoc=.09,cao=.009):
    """Mảng nhám trên hai hông trong vùng P (x,z): chấm nổi xếp so le, sáng hơn nền nhám một chút, có rãnh viền quanh."""
    import numpy as np
    E=X._canh(X.pg(P,.02));k=math.pi/buoc
    def f(x,y,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];v=s.f(x,y,z);hat=(X.F(.55)-np.abs(np.sin(X.F(k)*(x+z))*np.sin(X.F(k)*(x-z))))*X.F(buoc*.45)
        return np.maximum(np.maximum(v-X.F(cao),-v-X.F(.006)),np.maximum(d+X.F(.03),hat))
    x=[p[0] for p in P];z=[p[1] for p in P];lo,hi=[min(x)-.02,s.lo[1]-.01,min(z)-.02],[max(x)+.02,s.hi[1]+.01,max(z)+.02]
    B.ra('nham','R_nham',X.S(f,lo,hi),.005,160000)
    B.ra('nen_nham','R_nham0',X.S(lambda x,y,z:np.maximum(np.maximum(s.f(x,y,z)-X.F(.0015),-s.f(x,y,z)-X.F(.012)),X._sdf2(E,x.ravel(),z.ravel())[:,None,:]+X.F(.006)),lo,hi),.006,40000)
    _khe(s,X.S(lambda x,y,z:np.abs(X._sdf2(E,x.ravel(),z.ravel()))[:,None,:]-X.F(.005)+0*y,lo,hi))
def bang_nhua(B=None):
    B=B or Nhe(_goc('Mount_Stock'));k=_bang(B,tram(NHUA),7.17)
    for q in(-1,1): k=B.tru(k,B.dun([(5.15,-.10),(5.35,-.05),(6.95,-.06),(6.8,-.105)],q*.196,q*.4))                                       # rãnh lõm dọc ốp trước
    if B.net:
        _nham(B,k,[(2.06,-.98),(2.32,-1.0),(2.56,-.66),(2.60,-.42),(2.32,-.50),(2.10,-.74)]);_nham(B,k,[(5.05,-.42),(5.3,-.19),(6.55,-.17),(6.72,-.31)])
        B.ra('nhua','N',k,.0065,40000)
    else: B.ra('nhua','N',k)
    P=_sc(*NHUA[0][1:]);co=lambda d: [(y*(1+d/.22),-.805+(z+.805)*(1+d/.6)) for y,z in P]
    B.ra('dem_vai','R' if B.net else 'N',B.loft([(0,co(-.03)),(.03,co(.0)),(.085,co(.004)),(.1,co(-.01)),(.11,co(-.01))],.02),.005,5000)
    B.ra('dinh_sau','S',B.tien([(-1.30,.03),(-1.18,.03)],(.95,0,0),'z',8),.004,600);_khoen(B,.95,-1.285,.14,.11)
    B.ra('dinh_truoc','S',B.tru(B.dun(H.cham([(6.77,-.40),(6.89,-.40),(6.89,-.50),(6.77,-.50)],{2:.03,3:.03}),-.03,.03,vat=.006),B.tien([(-.1,.018),(.1,.018)],(6.83,0,-.465),'y',6)),.003,1500)
def vien(B,i,x,z,y=0,n=8):
    B.ra(f'vo{i}','C',B.tien([(x,.052),(x+.008,.059),(x+.03,.059),(x+.034,.05),(x+.05,.05),(x+.054,.059),(x+.5,.057),(x+.55,.044),(x+.63,.043)],(0,y,z),n=n),.003,2500)
    B.ra(f'dau{i}','R_dau',B.tien([(x+.62,.041),(x+.68,.038),(x+.755,.026),(x+.82,.006)],(0,y,z),n=n),.003,1500)
def dan_lien(B=None):
    """Nắp đáy của hộp đạn liền 5 viên: tấm lấp miệng ổ, lồi dưới tấm đáy 1,4 mm như ảnh, lỗ bấm chốt ở đầu sau."""
    B=B or Nhe(_goc('Mount_Mag'));a,b=a_day,b_day;x1,x2=X1_O+.005,X2_O-.005
    k=B.dun([(x1,a(x1)+.004),(x2,a(x2)+.004),(x2,b(x2)-.014),(x1,b(x1)-.014)],-.108,.108,vat=.014)
    k=B.tru(k,B.tien([(-.65,.03),(-.562,.03)],(3.74,0,0),'z',8))
    if B.net: _khe(k,X.dun(X.pg([(3.9,-.07),(4.45,-.07),(4.45,.07),(3.9,.07)],.03).difference(X.pg([(3.912,-.058),(4.438,-.058),(4.438,.058),(3.912,.058)],.025)),-.70,-.545,'z',.001))
    B.ra('nap','S',k,.004,6000)
def dan_hop10(B=None):
    """Hộp đạn rời 10 viên: phần trên cắm vào ổ hộp đạn liền, thòi dưới tấm đáy 45 mm; gân dập nổi, môi hộp, viên đạn ló ở miệng."""
    B=B or Nhe(_goc('Mount_Mag'));rg=KHOP['dan']['rong'];x1,x2=X_O-rg[0]+.035,X_O+rg[0]-.035;b=b_day;w=rg[1]-.005;c=.45
    k=B.dun(H.cham([(x1,-.30),(x2,-.36),(x2,b(x2)-c),(x1,b(x1)-c)],{0:.02}),-w,w,vat=.014)
    k=B.tru(k,B.dun([(x1+.05,-.2),(x2-.04,-.2),(x2-.04,-.44),(x1+.05,-.40)],-.072,.072))
    k=B.tru(k,B.dun([(4.16,-.2),(4.6,-.2),(4.6,-.385),(4.2,-.385)],-.3,.3))
    for x in(X_O-.27,X_O-.02,X_O+.22):
        for q in(-1,1): k=B.tru(k,B.dun(H.cham([(x-.026,b(x)-.03),(x+.026,b(x)-.03),(x+.026,b(x)-c+.05),(x-.026,b(x)-c+.05)],.02),q*(w-.015),q*.3))   # rãnh dập
    if B.net:
        for x in(x1+.055,x2-.055):
            for q in(-1,1): _khe(k,X.hop(x-.004,x+.004,q*(w-.007),q*.3,-1.2,-.5,.001))
    B.ra('vo_hop','S',k,.004,16000)
    P=[(x1-.022,b(x1)-c+.004),(x2+.022,b(x2)-c+.004),(x2+.03,b(x2)-c-.03),(x2+.02,b(x2)-c-.062),(4.35,b(4.35)-c-.062),(4.33,b(4.33)-c-.075),(x1-.02,b(x1)-c-.075),(x1-.03,b(x1)-c-.035)]
    B.ra('de_hop','S',B.dun(P,-w-.014,w+.014,vat=.014),.004,5000)
    vien(B,0,x1+.06,-.375,.012,8)
def kep_nam_vien(B=None):
    """Kẹp đạn 5 viên cắm vào rãnh dẫn kẹp; đạn nằm trên ổ hộp đạn, đầu đạn về trước."""
    B=B or Nhe(_goc('Mount_Clip'))
    for i in range(5): vien(B,i,X_KEP+.016,.27+i*.125)
    z1,z2=Z_KEP-.054,.835
    k=B.dun([(-.07,z1),(.07,z1),(.07,z2),(-.07,z2)],X_KEP-.015,X_KEP+.015,'x',vat=.004)
    for q in(-1,1): k=B.gop(k,B.hop(X_KEP-.01,X_KEP+.05,q*.058,q*.07,.205,z2-.01))
    if B.net: _khe(k,X.hop(X_KEP-.03,X_KEP-.01,-.03,.03,.3,.75,.002))
    B.ra('song_kep','S',k,.003,5000)
def dau_tron():
    r=khop.CO_NONG[LOP][0];ong(-.1,0,r+.004,r-khop.LAN,'S',10)                                  # vòng che ren, trùm cổ nòng
PK=dict(bang=dict(go=lambda:bang_go('R_go'),ran_ri=lambda:bang_go('R_ran'),nhua=bang_nhua),
        dan=dict(lien=dan_lien,hop10=dan_hop10),kep=dict(nam_vien=kep_nam_vien),dau=dict(tron=dau_tron))
def _n(f,ten=None): return lambda:f(Net(_goc(ten) if ten else (0,0,0)))
def _net_nong(): B=Net();than_may(B);nong(B);X.M('co','S',X.tien([(10.70,.095),(10.85,.095)],bo=.004,trong=[(10.815,.0475),(10.86,.0475)]),.003,3000);X.M('long','D',X.tien([(10.7,.045),(10.816,.045)],bo=.001),.004,200)
NET={'nong_hop':_net_nong,'thuoc_ngam':_n(thuoc),'hop_dan':_n(hop_dan),'vong_co':_n(vong_co),'co':_n(co_),'khoa_nong':_n(khoa),'duoi_khoa':_n(duoi_khoa),'co_an_toan':_n(co_an_toan),
     'bang_nhua':_n(bang_nhua,'Mount_Stock'),'bang_go':lambda:bang_go('R_go',Net(_goc('Mount_Stock'))),'bang_ran_ri':lambda:bang_go('R_ran',Net(_goc('Mount_Stock'))),
     'dan_lien':_n(dan_lien,'Mount_Mag'),'dan_hop10':_n(dan_hop10,'Mount_Mag'),'kep_nam_vien':_n(kep_nam_vien,'Mount_Clip')}     # đế ray, vòng che ren: công cụ tự in từ bản nhẹ
CAU_HINH={'mac_dinh':[],
          'tam_xa':['kinh_ong_dai'],
          'nhua':['bang_nhua','dan_hop10','kinh_lang_kinh'],
          'ran_ri':['bang_ran_ri','kinh_cham_do_ong'],
          'nap_dan':['kep_nam_vien']}
BAY={'bang_go':((3.75,0,-.45),(290,186)),'bang_nhua':((3.6,0,-.6),(245,318)),'bang_ran_ri':((3.75,0,-.45),(285,470)),
     'kep_nam_vien':((X_KEP+.3,0,Z_KEP+.36),(210,600)),'dan_hop10':((X_O,0,b_day(X_O)-.2),(330,615))}      # chỗ của từng món trong ảnh mẫu (báng to hơn ảnh 1/0,74 nên dời một chút cho khỏi đè thân)
TEN_MON={'bang_go':'Báng gỗ','bang_nhua':'Báng nhựa','bang_ran_ri':'Báng rằn ri','dan_lien':'Nắp đáy, đạn liền 5 viên','dan_hop10':'Hộp đạn rời 10 viên','kep_nam_vien':'Kẹp đạn 5 viên','dau_tron':'Vòng che ren'}
TEN_CAU_HINH={'mac_dinh':'Mặc định','tam_xa':'Tầm xa, kính ống dài','nhua':'Báng nhựa, hộp 10 viên, lăng kính 4x','ran_ri':'Báng rằn ri, chấm đỏ ống ngắn','nap_dan':'Đang nạp kẹp đạn 5 viên'}
TEN_CHO=dict(kep='Kẹp đạn')
KIEM_KHOP_CHO={(f'kinh_{k}','kep_nam_vien'):'kính dài che rãnh dẫn kẹp, ngoài đời cũng không nạp kẹp được dưới kính thấp; game cấm cặp này (nạp từng viên)'
               for k in('ong_ngan','ong_dai','lang_kinh','lang_tru','hai_nac')}
THAO={'bang':(0,0,-1.4),'khoa_nong':(-1.3,0,.6),'duoi_khoa':(-1.3,0,.6),'co_an_toan':(-1.3,0,.85),'vong_co':(0,0,-.5),'co':(0,0,-.5),'hop_dan':(0,0,-.35),
      'dan':(0,0,-1.0),'kep':(0,0,.9),'kinh':(0,0,.8),'dau':(1.0,0,0)}       # khóa theo tên bộ phận, hoặc theo chỗ gắn của món
MO={'khoa_nong':dict(lui=-.95,xoay=-85),'duoi_khoa':(-.95,0,0),'co_an_toan':(-.95,0,0),'dan':(0,0,-.2)}      # tay khóa nòng xoay lên 85 độ rồi lùi 95 mm; nắp đáy hạ xuống
# Máy ảnh của ảnh mẫu (do/goc_may.py kiem kar98k: ĐẠT). Mốc a: tâm miệng nòng; b: tâm mặt sau núm kim hỏa (trên trục nòng).
ANH_MAU=dict(co=(1344,756),yaw=36,pitch=20.5,xa=100.0,nhin=(6.8,0,0),a=(10.85,0,0),b=(2.73,0,0),pa=(1138.4,486.6),pb=(532.4,343.0),luoi=(0,11.0,-2.0,.6),
             den=((5.4,0,-.5),11.0))
# Mốc kiểm góc máy: vị trí theo súng thật cùng loại, điểm ảnh đo trên ảnh mẫu.
MOC=[((10.85,0,0),(1138.4,486.6),'tâm miệng nòng'),((2.73,0,0),(532.4,343.0),'tâm mặt sau núm kim hỏa'),
     ((3.22,-.325,-.40),(550,393.75),'tâm núm tay khóa nòng'),((9.26,-.16,-.06),(1009,469),'đầu vít ngang đai trước'),
     ((3.17,0,-.99),(567.5,432.5),'điểm thấp nhất vòng cò'),((10.64,0,.262),(1124,459.5),'đỉnh lá đầu ruồi')]
TEN={'nong_hop':'Nòng và thân máy','thuoc_ngam':'Thước ngắm','hop_dan':'Vỏ ổ hộp đạn','vong_co':'Vòng cò và tấm đáy','co':'Cò','khoa_nong':'Thân khóa nòng và tay kéo','duoi_khoa':'Đuôi khóa nòng','co_an_toan':'Cờ an toàn',
     'pk_bang_go':'Báng gỗ (kèm ốp trên, đai, que thông)','pk_bang_nhua':'Báng nhựa','pk_bang_ran_ri':'Báng rằn ri (kèm ốp trên, đai, que thông)',
     'pk_dan_lien':'Nắp đáy hộp đạn liền 5 viên','pk_dan_hop10':'Hộp đạn rời 10 viên','pk_kep_nam_vien':'Kẹp đạn 5 viên','pk_dau_tron':'Vòng che ren'}

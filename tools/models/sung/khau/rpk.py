"""Khẩu số 18, RPK (tên làm việc; tên trong game đặt sau): súng máy hạng nhẹ khung AK, chân chống gập liền thân.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/18-rpk.png (1344 x 756). Lượt 3 (26/12/2026): kiểu mặt vát, chi tiết mảnh in từ bản nét (NET),
theo chuẩn khớp (khop.py). Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này qua máy ảnh ANH_MAU (do/may_anh.py), mặt hông thân máy
đọc trên mặt phẳng y = -0,13, phụ kiện bày rời đọc trên y = 0 rồi dời về chỗ lắp; giữ số đo của lượt 1, dựng lại hình.
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y. x = 0,12 ở đuôi thân máy; miệng nòng ở x = 6,42.

Bộ phận gốc: than_may (vỏ thép dập, vòng cò, ray hông trái), nap, khoa_nong, can_chon, co, lay_bang, tay_cam, nong (nòng, bệ thước ngắm,
khối trích khí, đầu ruồi, cổ nòng chuẩn), ong_hoi, chan_chong + chan_trai, chan_phai (chân chống gập liền thân, loại thứ nhất trong ảnh;
mở chân ở chế độ MO), de_ray (chỉ khi lắp kính: súng thật không có ray trên nắp).
Chỗ gắn: Mount_Optic (giữa ray trên nắp), Mount_Muzzle (miệng nòng), Mount_Mag (miệng giếng đạn), Mount_Stock (mặt sau thân máy,
chuôi báng cắm vào lòng đuôi thân máy), Mount_Handguard (CHO_THEM 'op': mặt trước bệ thước ngắm, ốp mọc ra +X).
Món riêng: báng gỗ, báng gập, báng nhựa; ốp gỗ, ốp nhựa, ốp ray; băng thép 40 viên, băng nhựa cam, trống đạn; vòng che ren.
Kính và đầu nòng: bộ dùng chung (chỉ ghi tên). Kính PSO kẹp hông do luồng AK-47 dựng; chưa có nên chưa ghi vào LAP_DUOC.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu vẽ nòng dài như AK (nòng thật của RPK dài hơn khoảng 175 mm). Dựng theo ảnh để đặt cạnh ảnh thấy cùng một khẩu.
- Bề dày ngang (trục Y) là số ước theo súng AK thật; ảnh ba phần tư không đo được.
- Ba băng đạn trong ảnh vẽ ở góc nhìn khác thân súng và ngắn hơn băng 40 viên thật; dáng theo ảnh, cắm vào giếng đạn theo thân.
- Chân chống gập làm bóng dáng dưới nòng dày thêm so với ảnh mẫu (ảnh vẽ thân không có chân chống).
- Rãnh, đường ghép, vân nhám tay cầm và vân gỗ là màu in lên mặt, không có bề sâu."""
from kit import *
import math
import numpy as np
from mathutils import Vector,Matrix
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X,phu_kien_net as PN

W_TM=.13                                         # nửa bề ngang thân máy
TEN_KHAU='RPK: súng máy hạng nhẹ khung AK, chân chống gập liền thân'
DAI=8.6
LOP='truong'
VAT_LIEU_RIENG={'R_thep':dict(ten='Stamped Steel',kieu='thep',mau='676A6F'),'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='5A5D61'),
                'R_go':dict(ten='RPK Orange Walnut',kieu='go',mau='6C3E2C',mau2='7C482F'),'R_go2':dict(ten='Walnut Dark Grain',kieu='go',mau='5A3222',mau2='623826'),
                'R_go3':dict(ten='Walnut Light Grain',kieu='go',mau='84502F',mau2='8E5833'),
                'R_bakelit':dict(ten='Orange Bakelite',kieu='nhua',mau='925030'),'R_den':dict(ten='Grip Polymer',kieu='nhua',mau='2E2F31'),
                'R_nham':dict(ten='Grip Texture',kieu='nhua',mau='1E1F20'),'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='141516'),
                'R_khoa':dict(ten='Bolt Carrier',kieu='thep',mau='77797D'),'R_cao_su':dict(ten='Eyecup Rubber',kieu='nhua',mau='1E1F20'),
                'R_kinh':dict(ten='Scope Glass',kieu='trong',mau='0C2430',mo=.95)}   # mặt kính PSO in cùng vỏ (công cụ in bỏ qua chất K của món riêng)
# Ổ khớp riêng. dan: miệng giếng đạn ở đáy thân máy (z = -0,28), lòng giếng 62 x 21 mm, sâu 20 mm tới chỗ môi băng.
# bang: chuôi báng hai bậc cắm vào lòng đuôi thân máy, sâu 47 mm, lòng 32 x 21 mm quanh gốc.
KHOP=dict(dan=dict(sau=.2,rong=(.31,.105)),bang=dict(sau=.47,rong=(.16,.105)),hong=dict(sau=.03,rong=(.12,.5)))
DIEM={'Mount_Optic':(1.25,0,.515),'Mount_Muzzle':(6.42,0,0),'Mount_Mag':(1.91,0,-.28),'Mount_Stock':(.12,0,-.09),
      'Mount_Handguard':((3.13,0,0),(1,0,0),(0,0,1)),'Mount_SideRail':((1.0,W_TM+.025,0),(0,1,0),(0,0,1)),
      'Grip':(.45,0,-.75),'SupportHand':(3.6,0,-.15),'MuzzlePoint':(6.42,0,0),'EjectPoint':(1.95,-.14,.08),'AimPoint':(.4,0,.55)}
CHO_THEM={'op':'Mount_Handguard','hong':'Mount_SideRail'}
TRUC_MON={'Mount_SideRail':((0,1,0),(0,0,1))}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','chup_lua','ham_giat','giam_thanh'],dan=['dai','cam','trong'],bang=['go','gap','nhua'],op=['go','nhua','ray'],hong=['pso'])
MAC_DINH=dict(dau='tron',dan='dai',bang='go',op='go')
# ---------------- tiện ích riêng ----------------
def _Y(P,y1,y2,vat=0): return H.dun(P,y1,y2,'y',vat)
def _dua(o,m,goc=1.5,gan=.0015): H.don(o,gan,goc);return them(o,m)
def _doi(o,v): o.data.transform(Matrix.Translation(Vector(v)));return o
def _thanh(a,b,w,h,lech=None):
    """Thanh tiết diện chữ nhật nối a, b: rộng w theo hướng ngang (vuông góc trục và trục z), dày h."""
    a,b=Vector(a),Vector(b);d=(b-a).normalized();s=lech or d.cross(Vector((0,0,1)))
    s=Vector((0,1,0)) if s.length<1e-3 else Vector(s).normalized();u=s.cross(d).normalized()
    V=[tuple(p+s*i*w/2+u*j*h/2) for p in(a,b) for i,j in((-1,-1),(1,-1),(1,1),(-1,1))]
    return H._ob(V,[(3,2,1,0),(4,5,6,7)]+[(i,(i+1)%4,4+(i+1)%4,4+i) for i in range(4)])
def ip(L,x):
    if x<=L[0][0]: return L[0][1]
    for (a,b),(c,d) in zip(L,L[1:]):
        if a<=x<=c: return b+(d-b)*(x-a)/(c-a)
    return L[-1][1]
def sec(zt,zb,w,c=.03,ft=.72,fb=.8):
    return [(-w*ft,zt),(w*ft,zt),(w*.95,zt-c*.4),(w,zt-c*1.2),(w,zb+c*1.2),(w*.95,zb+c*.4),(w*fb,zb),(-w*fb,zb),(-w*.95,zb+c*.4),(-w,zb+c*1.2),(-w,zt-c*1.2),(-w*.95,zt-c*.4)]
def muot(L,n):
    """Đường cong mượt qua các điểm L (nội suy PCHIP theo thứ tự điểm), n điểm."""
    from scipy.interpolate import PchipInterpolator
    A=np.array(L,float);t=np.r_[0,np.cumsum(np.linalg.norm(np.diff(A,axis=0),axis=1))];f=PchipInterpolator(t,A,axis=0);return [tuple(p) for p in f(np.linspace(0,t[-1],n))]
def _xs(xs,buoc=.12):
    """Thêm trạm đều giữa các trạm đã có, để mặt cong của báng mượt."""
    R=[]
    for a,b in zip(xs,xs[1:]): m=max(1,int((b-a)/buoc));R+=[a+(b-a)*i/m for i in range(m)]
    return R+[xs[-1]]
def loft(T,B,W,xs,c=.035,ft=.72,fb=.8): return H.loft([(x,sec(ip(T,x),ip(B,x),W(x),c,ft,fb)) for x in _xs(xs)])
# ---------------- thân súng ----------------
TM=[(.12,.12),(.12,-.28),(.3,-.285),(1.57,-.285),(2.22,-.27),(2.4,-.28),(2.64,-.21),(2.68,-.15),(2.68,.12)]   # hông thân máy (x,z)
def _than_may():
    k=_Y(H.cham(TM,{1:.02,8:.015}),-W_TM,W_TM,.01)
    k=H.tru(k,H.hop(.14,2.42,-W_TM+.02,W_TM-.02,-.255,.2))                                             # lòng thân máy (thép dập dày 2 mm)
    r=KHOP['dan']['rong'];k=H.tru(k,H.hop(1.91-r[0],1.91+r[0],-r[1],r[1],-.32,-.2))                # giếng đạn khoét thật
    k=H.tru(k,H.hop(1.62,2.3,-.2,-W_TM+.01,.035,.2))                                                 # cửa thoát vỏ bên phải: thấy khóa nòng
    k=H.gop(k,_Y([(2.4,-.27),(2.4,.11),(2.68,.11),(2.68,-.15),(2.64,-.21)],-W_TM+.005,W_TM-.005))    # khối đầu thân máy (đặc)
    k=H.gop(k,_Y(H.cham([(.48,.085),(.52,.105),(1.06,.105),(1.1,.085),(1.06,.07),(.52,.07)],0),-W_TM-.012,-W_TM+.004))   # gờ dập dọc mép trên hông phải
    k=H.gop(k,_Y([(2.12,-.1),(2.13,-.14),(2.36,-.15),(2.37,-.11)],-W_TM-.012,-W_TM+.004))           # gờ dẫn băng đạn
    k=H.gop(k,_Y([(.55,-.06),(.55,.06),(1.45,.06),(1.45,-.06)],W_TM-.004,W_TM+.025,.006))          # ray hông bên trái (kẹp kính PSO)
    k=H.tru(k,_Y([(.6,-.012),(1.4,-.012),(1.4,.012),(.6,.012)],W_TM+.012,W_TM+.04))                  # rãnh giữa ray hông
    ngoai=[(.8,-.27),(.8,-.6),(.88,-.675),(1.26,-.64),(1.42,-.555),(1.45,-.27)];trong=[(.86,-.27),(.86,-.57),(.92,-.615),(1.23,-.585),(1.36,-.52),(1.39,-.27)]
    k=H.gop(k,H.tru(_Y(ngoai,-.055,.055,.012),_Y(trong,-.2,.2)))                                    # vòng cò
    k=H.tru(k,H.hop(.95,1.03,-.03,.03,-.3,-.2))                                                      # khe cò
    k=H.tru(k,_Y(H.cham([(1.75,-.112),(1.96,-.112),(1.96,-.145),(1.75,-.145)],.016),-.3,-W_TM+.007))  # hõm dập dẫn băng đạn trên giếng
    for q in(-1,1):
        for x,z in((.22,.02),(.42,-.18),(2.47,-.06),(2.58,-.2),(2.5,.04)): k=H.gop(k,H.tien([(-.004,.024),(.006,.02),(.011,.01)],(x,q*W_TM,z),'y',6,dau=q))   # đinh tán hai má
        for x,z,r in((1.02,-.19,.03),(1.22,-.16,.03)): k=H.gop(k,H.tien([(-.004,r),(.012,r),(.016,r*.6)],(x,q*W_TM,z),'y',8,dau=q))   # đầu chốt cò, chốt búa
    return k
def _nap():
    def s(zt,w=.145,zc=.13,zb=.09):           # vòm nắp: nửa elip trên hai vách thẳng
        h=zt-zc;return [(w*math.cos(math.radians(a)),zc+h*math.sin(math.radians(a))) for a in(165,145,125,105,90,75,55,35,15)]+[(w,zb),(-w,zb)]
    T=[(.17,s(.3,.13)),(.3,s(.38)),(.45,s(.425)),(.6,s(.44)),(.92,s(.44)),(.94,s(.455)),(.98,s(.455)),(1.0,s(.44)),(1.82,s(.43)),(1.84,s(.445)),(1.88,s(.445)),(1.9,s(.43)),(2.31,s(.42))]
    k=H.loft(T);k=H.tru(k,H.loft([(x,[(q*.12,z) for q,z in((-1,.06),(1,.06),(1,v-.02),(-1,v-.02))]) for x,v in((.2,.28),(2.33,.4))]))   # lòng nắp
    return H.gop(k,H.tien([(.09,.035),(.11,.042),(.19,.042)],(0,0,.2),n=8))                         # nút giữ nắp ở đuôi
def _khoa_nong():
    k=H.hop(1.1,2.4,-.125,-.045,.03,.11,.008)                                                       # bệ khóa nòng lộ qua cửa thoát vỏ
    k=H.gop(k,H.hop(1.3,1.62,-.1,-.06,-.02,.03,.004))                                               # đầu khóa xoay
    k=H.gop(k,_thanh((2.3,-.11,.075),(2.3,-.19,.08),.07,.05),_thanh((2.32,-.19,.075),(2.12,-.215,.11),.05,.05))     # tay kéo: chân ra ngoài, bẻ về sau
    return H.gop(k,H.tien([(-.03,.0),(-.02,.035),(.04,.035),(.05,.0)],(2.1,-.218,.112),'x',8))    # núm tay kéo
def _can_chon():
    k=_Y([(.6,.0),(.62,-.12),(.72,-.16),(1.0,-.12),(1.45,-.04),(1.64,.02),(1.68,.09),(1.6,.1),(1.42,.07),(1.0,.05),(.72,.07)],-W_TM-.022,-W_TM+.002,.005)
    k=H.gop(k,H.tien([(-W_TM-.05,.0),(-W_TM-.045,.055),(-W_TM+.004,.062)],(.69,0,-.05),'y',10,dau=1))
    return H.gop(k,_thanh((1.65,-.15,.06),(1.66,-.2,.07),.05,.025))                                # mấu gạt
def _tay_cam():
    P=[(.29,-.27),(.11,-1.03),(.04,-1.23),(.1,-1.37),(.3,-1.38),(.41,-1.33),(.46,-1.21),(.52,-1.04),(.66,-.66),(.72,-.45),(.78,-.27)]
    from shapely.geometry import Polygon,LineString
    g=Polygon(muot(P[:6],14)+P[6:]);T=[]
    for z in np.linspace(-.271,-1.35,16):
        q=g.intersection(LineString([(-1,z),(2,z)]));a,b=q.bounds[0],q.bounds[2];w=.12*(1-.12*max(0,(-.6-z)/.7));c=min(.05,(b-a)*.3)
        T.append((z,[(a,-w*.55),(a+c*.35,-w*.92),(a+c,-w),(b-c,-w),(b-c*.35,-w*.92),(b,-w*.55),(b,w*.55),(b-c*.35,w*.92),(b-c,w),(a+c,w),(a+c*.35,w*.92),(a,w*.55)]))
    k=H.loft(T[::-1],'z');k['gan']=1                                                                           # tay cầm tròn cạnh, dày dần lên phía trên
    for q in(-1,1):                                                                                 # mảng nhám lõm nhẹ hai bên, có viền
        k=H.tru(k,_Y([(.3,-.42),(.17,-.98),(.14,-1.13),(.18,-1.2),(.33,-1.2),(.41,-1.03),(.52,-.66),(.58,-.42)],q*.106,q*.3))
    return k
def _nong():
    k=H.tien([(2.6,.098),(2.66,.098),(2.68,.092),(3.2,.09),(4.9,.085),(5.95,.075),(6.29,.072)],n=12)
    k=H.gop(k,_Y([(2.43,.06),(2.43,.37),(2.52,.435),(2.85,.475),(3.0,.46),(3.13,.33),(3.13,.06)],-.13,.13,.02))        # bệ thước ngắm
    k=H.gop(k,_Y([(2.62,.2),(2.62,.34),(2.8,.36),(2.82,.22)],-.142,.142,.006),H.tien([(-.15,.045),(.15,.045)],(2.98,0,.25),'y',8))   # gờ hai bên, chốt bản lề
    k=H.gop(k,_Y([(2.6,.0),(2.6,.06),(3.1,.06),(3.1,.0)],-.1,.1))                                    # chân bệ ôm nòng
    k=H.gop(k,H.tien([(3.11,.125),(3.13,.13),(3.29,.13),(3.31,.12)],(0,0,.255),n=10))               # khâu nối ống hơi
    vong=[(-.115,.37),(.115,.37),(.115,-.12),(-.115,-.12)];k=H.gop(k,H.dun(H.cham(vong,.05),4.17,4.27,'x'))    # vòng giữ ốp
    k=H.gop(k,_Y([(4.17,.0),(4.17,.12),(4.28,.12),(4.28,.0)],-.135,-.11))                            # lẫy vòng giữ ốp
    k=H.gop(k,H.tien([(4.95,.115),(5.26,.115)],n=10),_Y(H.cham([(4.95,.0),(4.95,.35),(5.0,.37),(5.17,.11),(5.24,.0)],{2:.03}),-.085,.085,.012))   # khối trích khí
    k=H.gop(k,_Y([(5.1,-.08),(5.12,-.22),(5.26,-.22),(5.26,-.08)],-.03,.03,.006))                   # mấu lưỡi lê
    k=H.gop(k,H.tien([(6.0,.14),(6.25,.14)],n=10),_Y([(6.0,-.1),(6.02,-.17),(6.18,-.17),(6.2,-.1)],-.04,.04,.008))   # bệ đầu ruồi
    tai=H.tru(_Y(H.cham([(5.98,.1),(6.04,.3),(6.1,.5),(6.16,.545),(6.22,.52),(6.24,.1)],{3:.02}),-.05,.05,.01),H.hop(6.11,6.17,-.2,.2,.21,.38))
    k=H.gop(k,tai,H.tien([(-.04,.012),(.04,.012)],(6.14,0,.4),'z',6))                                 # tháp đầu ruồi có cửa sổ, cọc ngắm
    la=_Y([(2.37,.45),(2.37,.525),(2.42,.555),(2.78,.55),(2.8,.45)],-.05,.05,.01)                     # lá thước ngắm có khe chữ U
    la=H.tru(la,H.hop(2.35,2.4,-.012,.012,.52,.6));k=H.gop(k,la,H.hop(2.47,2.57,-.065,.065,.52,.6,.008))
    return k
def _ong_hoi():
    k=H.tien([(3.31,.095),(4.3,.095),(4.32,.105),(4.55,.105),(4.57,.118),(4.95,.118)],(0,0,.255),n=12)
    sao=[((.118 if i%2 else .104)*math.cos(math.pi*i/8),.255+(.118 if i%2 else .104)*math.sin(math.pi*i/8)) for i in range(16)]
    return H.gop(k,H.loft([(4.6,[(y*.95,.255+(z-.255)*.95) for y,z in sao]),(4.62,sao),(4.9,sao),(4.92,[(y*.95,.255+(z-.255)*.95) for y,z in sao])]))   # rãnh dọc đầu ống hơi
XC=5.72                                       # chân chống: kẹp ngay sau đầu ruồi như RPK thật
CHAN=(XC,.06,-.13)                            # bản lề chân (y lấy dấu theo bên)
def _chan_chong():
    k=H.tien([(XC-.1,.098),(XC+.1,.098)],n=12)
    k=H.gop(k,_Y([(XC-.1,-.04),(XC-.08,-.17),(XC+.08,-.17),(XC+.1,-.04)],-.1,.1,.012))
    return H.gop(k,H.tien([(-.12,.022),(.12,.022)],(XC,0,-.13),'y',8))
def _chan(q):
    a=Vector((XC,q*.06,-.13));d=Vector((-1,0,-.05)).normalized();b=a+d*.9;c=b+d*.6
    k=H.gop(_thanh(a,b,.075,.055,Vector((0,1,0))),_thanh(b-d*.08,c,.055,.042,Vector((0,1,0))),H.hop(b.x-.07,b.x+.03,q*.06-.04,q*.06+.04,b.z-.04,b.z+.04,.01))
    e=c+d*.01;return H.gop(k,_thanh(e+Vector((0,0,.035)),e+Vector((0,0,-.045)),.085,.03,Vector((0,1,0))))   # đế chân gập dựng đứng
def than_sung(co):
    bo('than_may');_dua(_than_may(),'R_thep')
    bo('nap');_dua(_nap(),'R_thep')
    bo('khoa_nong');_dua(_khoa_nong(),'R_khoa')
    bo('can_chon');_dua(_can_chon(),'R_thep')
    bo('co');_dua(_Y([(.95,-.27),(.98,-.44),(1.03,-.53),(1.11,-.585),(1.07,-.5),(1.03,-.4),(1.01,-.27)],-.022,.022,.006),'R_thep')
    bo('lay_bang');_dua(_Y([(1.32,-.27),(1.3,-.62),(1.38,-.72),(1.5,-.66),(1.52,-.27)],-.03,.03,.008),'R_thep')
    bo('tay_cam');_dua(_tay_cam(),'R_den',gan=.0004)
    bo('nong');_dua(_nong(),'R_nong');khop.co_nong(6.42,LOP,'R_nong')
    bo('ong_hoi');_dua(_ong_hoi(),'R_thep')
    bo('chan_chong');_dua(_chan_chong(),'R_thep')
    for t,q in(('chan_trai',1),('chan_phai',-1)): bo(t);_dua(_chan(q),'R_thep')
    if 'kinh' in co or not co:                 # súng thật không có ray trên nắp: đế ray chỉ có khi lắp kính (và ở thân trần để kiem_khop kiểm)
        bo('de_ray');_dua(_Y([(.58,.415),(.58,.455),(1.92,.445),(1.92,.405)],-.085,.085,.008),'R_thep');khop.ray(.62,1.88,DIEM['Mount_Optic'][2],'R_thep',chim=.035)
# ---------------- món riêng: số đo theo tọa độ súng, dời về quanh điểm gắn ----------------
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
def _quanh(ten,f):
    def g():
        k=len(bo_nay());f();M=Matrix.Translation(-Vector(_goc(ten)))
        for o in bo_nay()[k:]: o.data.transform(M)
    return g
def _chuoi():
    """Chuôi báng hai bậc cắm vào lòng đuôi thân máy, có lỗ chốt."""
    k=H.gop(H.hop(.1,.36,-.1,.1,-.24,.06,.012),H.hop(.34,.58,-.075,.075,-.2,.035,.01))
    return H.tru(k,H.tien([(-.2,.035),(.2,.035)],(.5,0,-.08),'y',8))
def bang_go():
    T=[(-2.07,-.05),(-2.0,.03),(-1.94,.06),(-.554,.123),(-.42,.05),(-.215,.054),(.12,.12)]
    B=[(-2.07,-.89),(-2.02,-.94),(-1.92,-.965),(-.974,-.828),(-.851,-.767),(-.794,-.635),(-.753,-.492),(-.612,-.415),(-.095,-.334),(.12,-.3)]
    W=lambda x:.19-.045*min(1,max(0,(x+1.9)/1.3))
    _dua(loft(T,B,W,[-2.06,-2.0,-1.94,-1.5,-.974,-.851,-.794,-.753,-.612,-.554,-.42,-.215,-.095,.11]),'R_go')
    _dua(_Y(H.cham([(-2.1,.0),(-2.1,-.87),(-2.05,-.93),(-2.05,.04)],{1:.02}),-.185,.185,.01),'R_thep')   # đế báng thép
    _dua(_chuoi(),'R_go')
    _dua(H.tru(_Y(H.cham([(-1.71,-.88),(-1.53,-.9),(-1.55,-1.0),(-1.69,-.99)],.03),-.016,.016),_Y([(-1.68,-.92),(-1.56,-.93),(-1.57,-.97),(-1.67,-.965)],-.1,.1)),'R_thep')   # khoen dây đeo
def bang_gap():
    k=_Y(H.cham([(-2.46,.1),(-2.36,.15),(-2.13,.15),(-2.1,.06),(-2.11,-.86),(-2.17,-.94),(-2.4,-.94),(-2.47,-.84)],.04),-.12,.12,.03)   # đế vai
    k=H.tru(k,_Y([(-2.36,.02),(-2.22,.02),(-2.22,-.8),(-2.36,-.8)],-.2,-.09));_dua(k,'R_thep')
    _dua(H.tien([(-2.14,.07),(-.31,.07)],(0,0,.06),n=8),'R_thep')
    _dua(H.gop(_thanh((-2.15,0,-.72),(-1.24,0,-.3),.11,.11),_thanh((-1.27,0,-.3),(-.31,0,-.24),.11,.11)),'R_thep')
    _dua(H.hop(-1.02,-.92,-.08,.08,-.27,.08,.01),'R_thep')                                          # thanh giằng
    k=H.hop(-.36,.12,-.13,.13,-.38,.14,.025);_dua(H.tru(k,H.tien([(-.2,.04),(.2,.04)],(-.2,0,-.3),'y',8)),'R_thep');_dua(_chuoi(),'R_thep')   # bản lề gập
def bang_nhua():
    T=[(-2.12,.01),(-2.03,.056),(-.338,.086),(-.103,.126),(.12,.148)]
    B=[(-2.12,-.99),(-1.945,-1.03),(-1.279,-.99),(-1.182,-.934),(-1.12,-.625),(-.973,-.506),(-.08,-.388),(.12,-.336)]
    W=lambda x:.17 if x<-.2 else .155
    k=loft(T,B,W,[-2.12,-2.03,-1.945,-1.6,-1.279,-1.182,-1.12,-.973,-.338,-.2,-.103,-.08,.11])
    for q in(-1,1): k=H.tru(k,_Y([(-1.85,-.15),(-.5,-.08),(-.5,-.3),(-1.0,-.55),(-1.85,-.7)],q*.155,q*.3))   # mảng lõm hai hông
    _dua(k,'N')
    o=_Y(H.cham([(-2.23,-.07),(-2.18,.01),(-2.1,.03),(-2.1,-1.0),(-2.18,-1.0),(-2.23,-.97)],.02),-.18,.18,.03)   # đệm vai có khe
    for i in range(5): o=H.tru(o,H.hop(-2.2,-2.14,-.3,.3,-.2-i*.15,-.13-i*.15))
    _dua(o,'N');_dua(H.tien([(-.18,.065),(-.16,.065),(-.15,.04)],(-1.95,0,-.22),'y',8,dau=1),'R_thep')
    _dua(_chuoi(),'N')
def _op_duoi(m,ranh):
    def s(w,zt,zb,wi=.1,zc=-.11,c=.05): return [(-w,zt),(-wi,zt),(-wi,zc),(wi,zc),(wi,zt),(w,zt),(w,zb+c*1.3),(w-c*.3,zb+c*.45),(w-c*1.1,zb),(-w+c*1.1,zb),(-w+c*.3,zb+c*.45),(-w,zb+c*1.3)]
    _dua(H.loft([(3.13,s(.165,.15,-.2)),(3.2,s(.17,.15,-.215)),(3.3,s(.17,.15,-.225)),(3.4,s(.17,.15,-.205)),(3.5,s(.17,.15,-.18)),(3.6,s(.17,.15,-.205)),(3.7,s(.17,.15,-.225)),(3.9,s(.172,.15,-.228)),(4.08,s(.175,.152,-.228))]),m)   # rãnh tì ngón
    _dua(H.loft([(4.08,s(.178,.155,-.23)),(4.15,s(.178,.155,-.23))]),'R_thep')                          # khâu thép đầu ốp
    if ranh:
        for x1,x2 in((3.25,3.58),(3.68,4.01)): _dua(_Y(H.cham([(x1,.025),(x2,.025),(x2,.075),(x1,.075)],.025),-.18,.18),'D')   # lỗ thoát nhiệt
def _op_tren(m):
    k=H.tien([(3.36,.132),(3.4,.14),(4.06,.14),(4.1,.134)],(0,0,.255),n=14);k=H.tru(k,H.tien([(3.3,.122),(4.2,.122)],(0,0,.255),n=14));_dua(k,m)
    for a,b in((3.31,3.36),(4.1,4.15)): _dua(H.tru(H.tien([(a,.146),(b,.146)],(0,0,.255),n=10),H.tien([(a-.01,.122),(b+.01,.122)],(0,0,.255),n=10)),'R_thep')
def op_go(): _op_duoi('R_go',True);_op_tren('R_go')
def op_nhua():
    _op_duoi('N',False);_op_tren('N')
    for i in range(4): _dua(H.hop(3.85+i*.055,3.875+i*.055,-.18,.18,-.1,.04),'D')                   # khe thoát nhiệt
def op_ray():
    X1,X2=3.13,4.6;P=[(-.17,.36),(-.12,.41),(.12,.41),(.17,.36),(.17,-.12),(.12,-.17),(-.12,-.17),(-.17,-.12)]
    k=H.loft([(X1,P),(X2,P)]);k=H.tru(k,H.loft([(X1-.01,H._thu(P,.025)),(X2+.01,H._thu(P,.025))]))
    for i in range(5): k=H.tru(k,_Y(H.cham([(3.27+i*.27,.17),(3.47+i*.27,.17),(3.47+i*.27,.27),(3.27+i*.27,.27)],.045),-.3,.3))   # cửa sổ hai hông
    for i in range(4): k=H.tru(k,_Y(H.cham([(3.32+i*.33,-.05),(3.55+i*.33,-.05),(3.55+i*.33,.02),(3.32+i*.33,.02)],.03),-.3,.3))
    _dua(k,'R_thep',gan=.0004);khop.ray(3.2,4.55,.48,'R_thep',chim=.03)
def _bang(F,R,m,day=.2,gan=True):
    """Băng đạn cong: thân, gân dọc (băng thép) hoặc gờ sống lưng (băng nhựa), đế, mấu trước, gờ móc sau, môi tiếp đạn, viên đạn trên cùng."""
    F,R=muot(F,11),muot(R,11);k=_Y(H.cham(F+R[::-1],{0:.015,len(F)-1:.03,len(F):.03}),-day/2,day/2,.012)
    for t in((.3,.65) if gan else ()):
        L=[(r[0]+(f[0]-r[0])*t,r[1]+(f[1]-r[1])*t) for f,r in zip(F,R)][1:];W=[(x-.025,z) for x,z in L]+[(x+.025,z) for x,z in L[::-1]]
        k=H.gop(k,_Y(W,-day/2-.008,day/2+.008,.004))
    if not gan: k=H.gop(k,_Y([(r[0]+.005,r[1]) for r in R[1:]]+[(r[0]+.06,r[1]) for r in R[:0:-1]],-.035,.035,.01))
    b1,b2=R[-1],F[-1];d=Vector((b2[0]-b1[0],b2[1]-b1[1]));n=Vector((d.y,-d.x)).normalized()*.04
    k=H.gop(k,_Y(H.cham([(b1[0]-.015,b1[1]+.02),(b1[0]-.015+n.x,b1[1]+n.y),(b2[0]+.02+n.x,b2[1]+n.y),(b2[0]+.02,b2[1]+.02)],.012),-day/2-.012,day/2+.012,.008))   # đế
    k=H.gop(k,_Y([(2.21,-.29),(2.32,-.29),(2.31,-.36),(2.21,-.37)],-.055,.055,.008),_Y([(1.61,-.29),(1.54,-.3),(1.54,-.37),(1.61,-.38)],-.075,.075,.008))   # mấu trước, gờ móc sau
    _dua(k,m)
    for q in(-1,1): _dua(H.hop(1.66,2.16,q*.06,q*.095,-.205,-.18),'R_thep')                        # hai môi tiếp đạn
    _dua(H.tien([(1.72,.034),(2.0,.034),(2.06,.02)],(0,0,-.165),n=8),'C')
def dan_dai(): _bang([(2.22,-.2),(2.245,-.6),(2.35,-1.0),(2.52,-1.38),(2.74,-1.72)],[(1.6,-.2),(1.625,-.6),(1.73,-1.0),(1.91,-1.4),(2.14,-1.76)],'R_thep')
def dan_cam(): _bang([(2.22,-.2),(2.25,-.6),(2.37,-1.0),(2.57,-1.45),(2.82,-1.85)],[(1.6,-.2),(1.62,-.6),(1.73,-1.0),(1.93,-1.45),(2.2,-1.9)],'R_bakelit',gan=False)
def dan_trong():
    Xc,Zc,R=1.98,-1.0,.62
    k=_Y([(1.6,-.2),(1.6,-.5),(2.22,-.5),(2.22,-.2)],-.1,.1,.012)                                  # cổ trống cắm vào giếng
    k=H.gop(k,_Y([(2.21,-.29),(2.32,-.29),(2.31,-.36),(2.21,-.37)],-.055,.055,.008),_Y([(1.61,-.29),(1.54,-.3),(1.54,-.37),(1.61,-.38)],-.075,.075,.008))
    bd=[(-.26,R-.05),(-.25,R),(-.12,R),(-.11,R-.02),(-.09,R-.02),(-.08,R),(.08,R),(.09,R-.02),(.11,R-.02),(.12,R),(.25,R),(.26,R-.05),(.27,R*.9),(.28,R*.84),(.285,R*.62),(.30,R*.56),(.30,R*.36),(.315,R*.16),(.36,R*.16),(.37,0.)]
    tr=H.tien(bd,(Xc,0,Zc),'y',14,dau=-1)                                                            # vành hai rãnh, mặt bậc phía phải, núm giữa
    k=H.gop(k,tr,H.tien([(-.27,R*.8),(-.25,R*.8)],(Xc,0,Zc),'y',12,dau=-1),_thanh((Xc-R-.02,-.1,Zc+.15),(Xc-R-.02,-.3,Zc+.15),.08,.06))
    _dua(k,'N')
    for q in(-1,1): _dua(H.hop(1.66,2.16,q*.06,q*.095,-.205,-.18),'R_thep')
    _dua(H.tien([(1.72,.034),(2.0,.034),(2.06,.02)],(0,0,-.165),n=8),'C')
def dau_tron():
    r=khop.CO_NONG[LOP][0];_dua(H.tru(H.tien([(-.1,r+.006),(.02,r+.006),(.03,r-.004)],n=10),H.tien([(-.12,r-khop.LAN),(.05,r-khop.LAN)],n=10)),'R_nong')   # vòng che ren
# ---------------- kính PSO kẹp hông: chép từ ak_47.py (luồng AK-47 dựng), cùng hai lớp bản nhẹ, bản nét của nó ----------------
class Nhe:
    """Bản nhẹ vào game: ít cạnh, ghép bằng boolean thật (khoi_nhe.py)."""
    net=False
    def __init__(s,goc=(0,0,0)): s.goc=Vector(goc)
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return H.tien(bd,tam,truc,n,pha=pha)
    def loft(s,T,bo=0): return H.loft(T)
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def ra(s,ten,ch,o,co=.004,tg=0,gan=.0025):
        n,h=H.don(o,gan);assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(-s.goc));them(o,ch)
class Net:
    """Bản nét để in chi tiết: cùng số đo, mép bo, mặt trụ tròn (khoi_net.py)."""
    net=True
    dang=(0,0,0)
    def __init__(s,goc=(0,0,0)): s.goc=Net.dang=tuple(goc)
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return X.dun(P,a,b,truc,max(vat,.006),bo)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,y1,y2,z1,z2,max(vat,.006))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return X.tien(bd,tam,truc,.005)
    def loft(s,T,bo=.02): return X.noi_mat(T,bo,.008,False)
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def ra(s,ten,ch,o,co=.004,tg=8000,gan=0): X.M(ten,ch,o.doi(*[-q for q in s.goc]),co,tg)
def _khe(k,vung):
    """Khe mảnh dưới 1,5 mm trên mặt khối k: chỉ in thành nét tối (khoét thật thì ra nét trắng)."""
    X.M('khe','D',PN.vet(k,vung).doi(*[-q for q in Net.dang]),.0022,3000)
def kinh_pso(B,truc=(0,-.17,.67)):
    """Kính PSO dựng quanh gốc = giữa mặt ngoài ray hông, +Y hướng ra ngoài súng, +X về đầu nòng, +Z lên.
    truc: tâm trục kính so với gốc. Cỡ theo kính thật: dài 375 mm, ống 30 mm, vật kính 40 mm; dáng theo ảnh mẫu AK-47."""
    dx,dy,dz=truc;c=(0,dy,dz)
    k=B.tien([(dx-1.9,.19),(dx-1.88,.215),(dx-1.62,.215),(dx-1.58,.2),(dx-1.5,.2),(dx-1.3,.17),(dx-1.1,.17),(dx-1.05,.15),(dx+.9,.15),
              (dx+1.0,.165),(dx+1.2,.21),(dx+1.55,.21),(dx+1.56,.22),(dx+1.85,.22)],c,n=12)
    k=B.tru(k,B.tien([(dx+1.5,.19),(dx+1.9,.19)],c,n=12),B.tien([(dx-1.95,.16),(dx-1.86,.16)],c,n=12))             # loa che nắng, mắt cao su
    k=B.gop(k,B.dun(H.cham([(dx-.32,dz),(dx+.32,dz),(dx+.32,dz+.17),(dx-.32,dz+.17)],{2:.05,3:.05}),dy-.16,dy+.16,vat=.015))   # hộp núm chỉnh
    k=B.gop(k,B.tien([(dz+.15,.1),(dz+.26,.1),(dz+.27,.085)],(dx,dy,0),'z',10))                                       # núm chỉnh cao
    k=B.gop(k,B.tien([(dy-.27,.075),(dy-.26,.09),(dy-.15,.09)],(dx+.05,0,dz),'y',10))                                  # núm chỉnh ngang bên phải
    k=B.gop(k,B.tien([(dy+.15,.07),(dy+.23,.07),(dy+.24,.06)],(dx-.12,0,dz),'y',10))                                   # nắp pin đèn lưới bên trái
    if B.net:
        for z in(dz+.2,dz+.23): _khe(k,X.tien([(z,.104),(z+.004,.104)],(dx,dy,0),'z',.001))
        k=X.cat(k,X.tien([(dx+1.83,.18),(dx+1.9,.18)],c,'x',.003),.004)
    B.ra('vo_kinh','O',k,.004,16000)
    B.ra('mat_kinh','R_kinh',B.tien([(dx+1.45,.185),(dx+1.47,.185)],c,n=12),.003,600)
    B.ra('thi_kinh','R_kinh',B.tien([(dx-1.84,.13),(dx-1.82,.13)],c,n=12),.003,600)
    B.ra('cao_su','R_cao_su',B.tru(B.tien([(dx-2.0,.2),(dx-1.97,.225),(dx-1.86,.225),(dx-1.84,.21)],c,n=12),B.tien([(dx-2.05,.16),(dx-1.8,.16)],c,n=12)),.003,1500)
    # chân kẹp: tấm ngàm đuôi én ôm ray, vách đứng, thanh ngang dưới ống kính, hai vòng ôm ống, cần khóa và núm siết
    m=B.dun([(-.5,-.13),(.5,-.13),(.5,.13),(-.5,.13)],-.004,.07,vat=.012)
    m=B.gop(m,B.tru(B.dun([(-.45,.13),(.45,.13),(.3,dz-.22),(-.3,dz-.22)],0,.07,vat=.012),B.dun(H.cham([(-.2,.2),(.2,.2),(.14,dz-.3),(-.14,dz-.3)],.03),-.1,.2)))   # vách đứng có ô khoét nhẹ
    m=B.gop(m,B.hop(-.42,.42,dy-.1,.07,dz-.26,dz-.16,.012))                                                           # thanh ngang
    for a in(-.3,.3):
        m=B.gop(m,B.tru(B.tien([(dx+a-.07,.19),(dx+a+.07,.19)],c,n=12),B.tien([(dx+a-.1,.149),(dx+a+.1,.149)],c,n=12)))
        m=B.gop(m,B.hop(a-.07,a+.07,dy-.12,dy+.12,dz-.2,dz-.12,.008))
    m=B.tru(m,B.hop(-.3,.3,-.1,.0,-.065,.065))                                                                        # rãnh ngàm ôm ray
    if B.net:
        _khe(m,X.hop(-.5,.5,.03,.034,-.13,.13,.001))
    B.ra('chan_kep','S',m,.004,12000)
    l=B.gop(B.dun(H.cham([(-.38,-.07),(.25,-.03),(.27,.03),(-.38,.0)],.02),.07,.11,vat=.008),B.tien([(.07,.055),(.14,.055)],(.2,0,0),'y',10))
    B.ra('can_khoa','S',l,.003,3000)
    B.ra('num_siet','S',B.tien([(.07,.04),(.16,.05),(.18,.045)],(-.3,0,.0),'y',8),.003,1500)
TRUC_PSO=(-.5,-W_TM-.025,.69)     # tâm trục kính so với giữa ray hông: lùi 50 mm để vật kính qua trước bệ thước ngắm, đáy ống cách nắp từ 30 mm
PK=dict(bang={k:_quanh('Mount_Stock',f) for k,f in dict(go=bang_go,gap=bang_gap,nhua=bang_nhua).items()},
        op={k:_quanh('Mount_Handguard',f) for k,f in dict(go=op_go,nhua=op_nhua,ray=op_ray).items()},
        dan={k:_quanh('Mount_Mag',f) for k,f in dict(dai=dan_dai,cam=dan_cam,trong=dan_trong).items()},dau=dict(tron=dau_tron),hong=dict(pso=lambda:kinh_pso(Nhe(),TRUC_PSO)))
# ---------------- bản nét: lấy từ bản nhẹ, thêm rãnh, ốc, vân ----------------
def _truong(o,bo_=.006,bang=.03):
    """Trường khoảng cách có dấu của một lưới kín, làm mềm để mọi mép bo khoảng bo_ (một S của khoi_net)."""
    o.data.calc_loop_triangles();V=np.array([tuple(v.co) for v in o.data.vertices],np.float32);T=[tuple(t.vertices) for t in o.data.loop_triangles];nho={}
    def f(x,y,z):
        k=(x.size,y.size,z.size,float(x.flat[0]),float(z.flat[0]))
        if k in nho: return nho[k]
        Xa,Ya,Za=[np.asarray(a,np.float32).ravel() for a in(x,y,z)];h=float(Xa[1]-Xa[0]);d2=np.full((len(Xa),len(Ya),len(Za)),bang*bang,np.float32);lat=np.zeros((len(Xa),len(Ya),len(Za)+1),np.int16)
        for t in T:
            a,b,c=V[list(t)].astype(np.float64);lo=np.minimum(np.minimum(a,b),c);hi=np.maximum(np.maximum(a,b),c);i=[slice(*np.searchsorted(A,(lo[j]-bang,hi[j]+bang))) for j,A in enumerate((Xa,Ya,Za))]
            n=np.cross(b-a,c-a);l=np.linalg.norm(n)
            if l<1e-12: continue
            u=Xa[i[0]][:,None]+1.7e-5;v=Ya[i[1]][None,:]+2.3e-5
            if abs(n[2])>1e-12:
                w=[((q[0]-p[0])*(v-p[1])-(q[1]-p[1])*(u-p[0])) for p,q in((a,b),(b,c),(c,a))];tr=((w[0]>0)&(w[1]>0)&(w[2]>0))|((w[0]<0)&(w[1]<0)&(w[2]<0))
                if tr.any():
                    zc=a[2]-(n[0]*(u-a[0])+n[1]*(v-a[1]))/n[2];p,q=np.where(tr);np.add.at(lat,(p+i[0].start,q+i[1].start,np.searchsorted(Za,zc[p,q])),1)
            px,py,pz=Xa[i[0]][:,None,None],Ya[i[1]][None,:,None],Za[i[2]][None,None,:]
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
def _dom(hat,tl,nguong):
    g=np.random.default_rng(hat);W=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
    def f(x,y,z):
        v=0
        for w,p in W: v=v+np.sin(X.F(w[0])*x+X.F(w[1])*y+X.F(w[2])*z+X.F(p))
        return X.F(nguong)-v
    return f
VAN_GO=((None,'R_go'),((5,(.7,3,14),1.4),'R_go2'),((17,(.6,3,15),2.0),'R_go3'))      # nền gỗ, vân sẫm, vân sáng chạy dọc thớ
def _lop_mau(ten,k,o=.0075,tg=60000,hat=0):
    """Vân gỗ: mỗi màu là một lớp vỏ, ngoài mảng của nó thì chìm dần dưới lớp trước, nên ranh giới màu sắc nét mà không có bậc."""
    n=len(VAN_GO)
    for i,(d,ch) in enumerate(VAN_GO):
        t=X.F(.002*(n-1-i));f=_dom(d[0]+hat,*d[1:]) if d else None
        q=X.S((lambda x,y,z,t=t,f=f:k.f(x,y,z)+t+np.clip(X.F(.02)*f(x,y,z),0,X.F(.012))) if f else (lambda x,y,z,t=t:k.f(x,y,z)+t),k.lo,k.hi)
        X.M(f'{ten}{i}',ch,q,o,tg)
def _vach(P,y1,y2,w=.011):
    from shapely.geometry import LineString
    return X.dun(LineString(P).buffer(max(w,.0105)/2,quad_segs=4),y1,y2,'y',.001)
def _vien(x,z,r,y,w=.011,q=-1): return X.dun(X.tron(x,z,r+max(w,.0105)/2).difference(X.tron(x,z,r-max(w,.0105)/2)),q*y,q*(y+.1),'y',.001)
def _nham(vung,y,buoc=.03):
    """Vân nhám: hạt nổi nhỏ xếp chéo trong vùng (x,z) ở hai hông, có viền."""
    E=X._canh(X.pg(vung));kk=2*math.pi/buoc;b=np.array(vung)
    def f(x,yy,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];hat=(.5-np.sin((x+z)*kk*.7)*np.sin((x-z)*kk*.7))*.012
        return np.maximum(np.minimum(np.maximum(d+.012,hat),np.abs(d)-.005),y-np.abs(yy)).astype(np.float32)
    return X.S(f,(b[:,0].min(),-.3,b[:,1].min()),(b[:,0].max(),.3,b[:,1].max()))
def _tan(x,z,y,r=.022,q=-1): return X.tien([(-.004,r),(.008,r*.8),(.012,r*.3)],(x,y,z),'y',bo=.003) if q>0 else X.S((lambda s:lambda a,b,c:s.f(a,-b+2*y,c))(X.tien([(-.004,r),(.008,r*.8),(.012,r*.3)],(x,y,z),'y',bo=.003)),[x-r,y-.012,z-r],[x+r,y+.004,z+r])   # đầu đinh tán
def _net(ten,cat=(),them_=(),o=.0045,tg=26000,go=False,P=None):
    """Bản nét của bộ phận `ten`: mỗi khối bản nhẹ một khối nét; khối đầu mang các rãnh `cat`. go: khối R_go in vân gỗ. P: điểm gắn của món."""
    def g():
        dich=(lambda s:s.doi(*[-v for v in P])) if P else (lambda s:s)
        for i,k in enumerate(kit_.PARTS[ten]):
            s=_truong(k);n=len(k.data.polygons);oo=o if max(s.hi-s.lo)>.6 else .003
            if i==0 and cat:
                R=[dich(c) for c in cat]
                X.M(ten+'_ranh','R_ranh',X.S(lambda x,y,z,b=s:np.maximum(np.abs(b.f(x,y,z)+.001)-.0035,np.minimum.reduce([np.broadcast_to(c.f(x,y,z),(x.size,y.size,z.size)) for c in R])).astype(np.float32),s.lo,s.hi),oo,40000)
            if go and i==0 and k['chat']=='R_go': _lop_mau(f'{ten}_{i}_',s,max(oo,.006),tg,i*7)
            else: X.M(f'{ten}_{i}',k['chat'],s,oo,tg if n>250 else 7000)
        for m,t in them_: X.M(ten+'_them',m,dich(t),.002,500)
    return g
Y_P=-W_TM-.001                                   # mặt hông phải thân máy
NET=dict(
 than_may=_net('than_may',[_vach([(.14,-.27),(.14,.1)],-.3,-.12),_vach([(2.4,-.27),(2.4,.1)],-.3,-.12),_vach([(2.4,-.27),(2.4,.1)],.12,.3),_vien(1.14,-.2,.03,-Y_P),
     _vach([(1.66,.0),(2.2,.0)],-.3,-.12,.008)],
   [('R_thep',_tan(x,z,Y_P)) for x,z in((.22,.02),(.42,-.18),(1.22,-.17),(1.45,-.2),(1.98,-.22),(2.47,-.06),(2.58,-.2),(2.5,.04))]
   +[('R_thep',_tan(x,z,-Y_P,q=1)) for x,z in((.22,.02),(.42,-.18),(2.47,-.06),(2.58,-.2))],o=.004,tg=30000),
 tay_cam=_net('tay_cam',[_nham([(.3,-.42),(.17,-.98),(.14,-1.13),(.18,-1.2),(.33,-1.2),(.41,-1.03),(.52,-.66),(.58,-.42)],.1)],o=.0035),
 nong=_net('nong',[_vach([(2.5,.452),(2.84,.474)],-.3,.3,.008)]+[_vach([(x,.555),(x,.6)],-.3,.3,.006) for x in(2.5,2.54)],
   [('R_thep',_tan(2.98,.25,-.142,.03))],o=.004),
 bang_go=_net('pk_bang_go',go=True,P=_goc('Mount_Stock')),
 op_go=_net('pk_op_go',go=True,P=_goc('Mount_Handguard')),
 dan_dai=_net('pk_dan_dai',[_vach([(1.62,-.32),(2.23,-.32)],-.3,-.095,.008),_vach([(1.62,-.32),(2.23,-.32)],.095,.3,.008)],P=_goc('Mount_Mag')),
 hong_pso=lambda:kinh_pso(Net(),TRUC_PSO),
 bang_nhua=_net('pk_bang_nhua',[_vach([(-1.85,-.15),(-.5,-.08)],-.3,-.15,.008)],P=_goc('Mount_Stock')))
CAU_HINH={'mac_dinh':[],
 'hien_dai':['bang_nhua','op_ray','dan_trong','kinh_holo','dau_ham_giat'],
 'gap':['bang_gap','op_nhua','kinh_cham_do_ong','dau_chup_lua'],
 'giam_thanh':['dan_cam','dau_giam_thanh','kinh_ong_ngan'],
 'pso':['hong_pso']}
KIEM_KHOP_CHO={'hong_pso':'kính kẹp hông: chân kẹp ôm ray hông, ống kính vắt qua trên nắp; phần nằm sau mặt ray không cắm vào thân (đáy ống cách nắp từ 30 mm)',
               **{(f'kinh_{k}','hong_pso'):'kính ray trên và kính PSO kẹp hông không lắp chung; game cấm cặp này' for k in LAP_DUOC['kinh']}}
TEN_MON={'than_may':'Thân máy','nap':'Nắp thân máy','khoa_nong':'Khóa nòng','can_chon':'Cần chọn chế độ','co':'Cò','lay_bang':'Lẫy băng đạn','tay_cam':'Tay cầm',
 'nong':'Nòng, thước ngắm, đầu ruồi','ong_hoi':'Ống hơi','chan_chong':'Kẹp chân chống','chan_trai':'Chân chống trái','chan_phai':'Chân chống phải','de_ray':'Đế ray (khi lắp kính)',
 'bang_go':'Báng gỗ','bang_gap':'Báng gập','bang_nhua':'Báng nhựa','op_go':'Ốp gỗ','op_nhua':'Ốp nhựa','op_ray':'Ốp ray',
 'dan_dai':'Băng thép 40 viên','dan_cam':'Băng nhựa cam','dan_trong':'Trống đạn','dau_tron':'Vòng che ren','hong_pso':'Kính PSO kẹp hông'}
TEN_CAU_HINH={'mac_dinh':'Mặc định','pso':'Kính PSO','hien_dai':'Hiện đại','gap':'Báng gập','giam_thanh':'Giảm thanh'}
THAO=dict(nap=(0,0,.8),khoa_nong=(-.2,0,.55),can_chon=(0,-.5,0),co=(0,0,-.45),lay_bang=(0,0,-.5),tay_cam=(-.3,0,-1.0),nong=(1.2,0,0),ong_hoi=(.6,0,.7),
          chan_chong=(2.0,0,-.8),chan_trai=(2.0,.3,-1.1),chan_phai=(2.0,-.3,-1.1),de_ray=(0,0,.7),bang=(-1.6,0,0),op=(.5,0,-.9),dan=(.3,0,-1.4),dau=(1.2,0,0),kinh=(0,0,1.2),hong=(0,.9,.6))
MO={'khoa_nong':(-.55,0,0),'nap':(-.35,0,.55),'dan':(.15,0,-1.0),
    'chan_trai':dict(tam=(XC,.06,-.13),truc=(.22,1,0),xoay=-100),'chan_phai':dict(tam=(XC,-.06,-.13),truc=(-.22,1,0),xoay=-100)}   # chân chống mở: xoay xuống, chếch ra hai bên
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 35,5 độ, chúc 16,5 độ, gần như chiếu song song. Mốc a: tâm miệng nòng, b: trục nòng ở x = 0.
ANH_MAU=dict(co=(1344,756),yaw=35.5,pitch=16.5,xa=100.0,nhin=(3.2,0,0),a=(6.4,0,0),b=(0,0,0),pa=(988,454),pb=(488,350),luoi=(0,6.6,-1.6,.8),den=((3.2,0,0),9.5),
             vung_than=(478,300,1000,486))
# Mốc kiểm góc máy: điểm ảnh đo trên ảnh mẫu phóng to 5 lần.
MOC=[((6.42,0,0),(987,454),'tâm miệng nòng'),((.12,-.13,.12),(489,345),'góc trên, sau, hông phải thân máy'),((.12,-.13,-.28),(489,381),'góc dưới, sau, hông phải thân máy'),
     ((.43,-.12,-1.3),(516,479),'góc dưới, trước, mặt phải tay cầm'),((6.16,.05,.545),(973,399),'đỉnh tai đầu ruồi')]
# kiểu chụp "so": mỗi phụ kiện bày rời đúng chỗ của nó trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_go':((.12,0,-.09),(300,165.6)),'bang_gap':((.12,0,-.09),(262,297)),'bang_nhua':((.12,0,-.09),(221.7,418)),
     'op_go':((4.15,0,.255),(1038.8,172.5)),'op_nhua':((4.15,0,.255),(1006.3,252.5)),'op_ray':((3.13,0,.12),(822,318)),
     'dan_dai':((1.91,0,-.2),(256,480)),'dan_trong':((1.91,0,-.2),(372,522)),'dan_cam':((1.91,0,-.2),(500,546)),'hong_pso':((1.0,W_TM+.025,0),(600,218))}

"""Khẩu số 18, RPK (tên làm việc; tên trong game đặt sau): súng máy hạng nhẹ khung AK.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/18-rpk.png (1344 x 756). Lượt 3 (26/12/2026): kiểu mặt vát, chi tiết mảnh in từ bản nét (NET),
theo chuẩn khớp (khop.py). Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này qua máy ảnh ANH_MAU (do/may_anh.py), mặt hông thân máy
đọc trên mặt phẳng y = -0,13, phụ kiện bày rời đọc trên y = 0 rồi dời về chỗ lắp; giữ số đo của lượt 1, dựng lại hình.
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y. x = 0,12 ở đuôi thân máy; miệng nòng ở x = 6,42.

Bộ phận gốc: than_may (vỏ thép dập, vòng cò, ray hông trái), nap, khoa_nong, can_chon, co, lay_bang, tay_cam, nong (nòng, bệ thước ngắm,
khối trích khí, đầu ruồi, cổ nòng chuẩn), ong_hoi, vong_op (vòng giữ ốp, khuất trong lòng ốp khi lắp), de_ray (chỉ khi lắp kính: súng thật không có ray trên nắp).
Chỗ gắn: Mount_Optic (giữa ray trên nắp), Mount_Muzzle (miệng nòng), Mount_Mag (miệng giếng đạn), Mount_Stock (mặt sau thân máy,
chuôi báng cắm vào lòng đuôi thân máy), Mount_Handguard (CHO_THEM 'op': mặt trước bệ thước ngắm; ốp dưới lùi tới mặt trước thân máy).
Món riêng: báng gỗ, báng gập, báng nhựa; ốp gỗ, ốp nhựa, ốp ray; băng thép 40 viên, băng nhựa cam, trống đạn; vòng che ren.
Kính và đầu nòng: bộ dùng chung (chỉ ghi tên). Kính PSO kẹp hông do luồng AK-47 dựng; chưa có nên chưa ghi vào LAP_DUOC.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu vẽ nòng dài như AK (nòng thật của RPK dài hơn khoảng 175 mm). Dựng theo ảnh để đặt cạnh ảnh thấy cùng một khẩu.
- Bề dày ngang (trục Y) là số ước theo súng AK thật; ảnh ba phần tư không đo được.
- Ba băng đạn trong ảnh vẽ ở góc nhìn khác thân súng và ngắn hơn băng 40 viên thật; dáng theo ảnh, cắm vào giếng đạn theo thân.
- Rãnh, đường ghép, vân nhám tay cầm và vân gỗ là màu in lên mặt, không có bề sâu."""
from kit import *
import math,os
import numpy as np
from mathutils import Vector,Matrix
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X,phu_kien_net as PN

W_TM=.16                                         # nửa bề ngang thân máy
TEN_KHAU='RPK: súng máy hạng nhẹ khung AK'
DAI=8.6
LOP='truong'
VAT_LIEU_RIENG={'R_thep':dict(ten='Stamped Steel',kieu='thep',mau='5A5D62'),'R_toi':dict(ten='Dark Phosphate Steel',kieu='thep',mau='5A5D62'),'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='55575C'),
                'R_go':dict(ten='RPK Orange Walnut',kieu='go',mau='72432A',mau2='84502F'),'R_go2':dict(ten='Walnut Dark Grain',kieu='go',mau='5A3222',mau2='623826'),
                'R_go3':dict(ten='Walnut Light Grain',kieu='go',mau='84502F',mau2='8E5833'),
                'R_bakelit':dict(ten='Orange Bakelite',kieu='nhua',mau='8C4E32'),'R_den':dict(ten='Grip Polymer',kieu='nhua',mau='36383A'),
                'R_nham':dict(ten='Grip Texture',kieu='nhua',mau='1E1F20'),'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='141516'),
                'R_khoa':dict(ten='Bolt Carrier',kieu='thep',mau='6E7075'),'R_cao_su':dict(ten='Eyecup Rubber',kieu='nhua',mau='1E1F20'),
                'R_vo_kinh':dict(ten='Scope Body',kieu='thep',mau='595C5E'),'R_kinh':dict(ten='Scope Glass',kieu='trong',mau='0C2430',mo=.95)}   # mặt kính PSO in cùng vỏ (công cụ in bỏ qua chất K của món riêng)
# Ổ khớp riêng. dan: miệng giếng đạn ở đáy thân máy (z = -0,28), lòng giếng 62 x 25 mm, sâu 20 mm tới chỗ môi băng.
# bang: chuôi báng hai bậc cắm vào lòng đuôi thân máy, sâu 47 mm, lòng 32 x 21 mm quanh gốc.
KHOP=dict(dan=dict(sau=.2,rong=(.31,.125)),bang=dict(sau=.47,rong=(.16,.105)),hong=dict(sau=.03,rong=(.12,.5)))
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
def _ngang(o,k): o.data.transform(Matrix.Diagonal((1,k,1,1)));return o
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
def _xs(xs,buoc=.07):
    """Thêm trạm đều giữa các trạm đã có, để mặt cong của báng mượt."""
    R=[]
    for a,b in zip(xs,xs[1:]): m=max(1,int((b-a)/buoc));R+=[a+(b-a)*i/m for i in range(m)]
    return R+[xs[-1]]
def loft(T,B,W,xs,c=.035,ft=.72,fb=.8): return H.loft([(x,sec(ip(T,x),ip(B,x),W(x),c,ft,fb)) for x in _xs(xs)])
# ---------------- thân súng ----------------
TM=[(.12,.09),(.12,-.285),(.3,-.288),(1.57,-.285),(2.22,-.27),(2.4,-.268),(2.6,-.258),(2.66,-.205),(2.66,.09)]   # hông thân máy (x,z)
DINH=[(.23,.045,.027),(.495,-.08,.024),(.93,-.225,.02),(1.295,-.165,.022),(1.62,-.15,.019),(2.065,-.147,.025),(2.375,.03,.024),(2.53,.02,.028)]   # đinh tán đọc trên ảnh: x, z, bán kính
def _dinh(x,z,r,q): return H.tien([(-.004,r),(.007,r*.85),(.014,r*.4)],(x,q*W_TM,z),'y',8,dau=q)
def _than_may():
    k=_Y(H.cham(TM,{0:.02,1:.02}),-W_TM,W_TM,.01)
    k=H.tru(k,H.hop(.14,2.42,-W_TM+.02,W_TM-.02,-.255,.2))                                             # lòng thân máy (thép dập dày 2 mm)
    r=KHOP['dan']['rong'];k=H.tru(k,H.hop(1.91-r[0],1.91+r[0],-r[1],r[1],-.32,-.2))                # giếng đạn khoét thật
    k=H.gop(k,_Y([(2.38,-.25),(2.38,.075),(2.64,.075),(2.64,-.2),(2.59,-.25)],-W_TM+.012,W_TM-.012))   # khối đầu thân máy (đặc)
    k=H.tru(k,_Y([(2.51,.02),(2.7,.02),(2.7,.2),(2.51,.2)],-.055,.055))                              # rãnh đầu thân nhận bệ thước ngắm
    k=H.gop(k,_Y([(.55,-.06),(.55,.06),(1.45,.06),(1.45,-.06)],W_TM-.004,W_TM+.025,.006))          # ray hông bên trái (kẹp kính PSO)
    k=H.tru(k,_Y([(.6,-.012),(1.4,-.012),(1.4,.012),(.6,.012)],W_TM+.012,W_TM+.04))                  # rãnh giữa ray hông
    ngoai=[(.76,-.27),(.77,-.48),(.81,-.58),(.89,-.65),(1.0,-.68),(1.28,-.665),(1.45,-.64),(1.45,-.27)];trong=[(.82,-.27),(.83,-.47),(.86,-.55),(.92,-.603),(1.01,-.627),(1.27,-.61),(1.39,-.59),(1.39,-.27)]
    k=H.gop(k,H.tru(_Y(ngoai,-.055,.055,.012),_Y(trong,-.2,.2)))                                    # vòng cò
    k=H.tru(k,H.hop(.85,.96,-.03,.03,-.3,-.2))                                                      # khe cò
    for q in(-1,1):
        o=H.cham([(1.72,-.105),(1.95,-.112),(1.95,-.165),(1.72,-.158)],.022)
        k=H.tru(k,_Y(o,q*(W_TM-.013),q*.3))                                                          # hõm dập dẫn băng đạn trên giếng
        for x,z,r in DINH: k=H.gop(k,_dinh(x,z,r,q))
        k=H.gop(k,_Y([(1.52,.05),(1.6,.06),(1.585,-.25),(1.515,-.25)],q*(W_TM+.007),q*(W_TM-.004)))    # gân dập đứng trước cửa cò
        k=H.gop(k,_Y([(.3,-.288),(1.57,-.285),(1.57,-.26),(.3,-.262)],q*(W_TM+.007),q*(W_TM-.004)))    # mép gấp dưới của tấm dập
    k=H.gop(k,_Y(H.cham([(.12,.08),(.12,.15),(.2,.15),(.24,.08)],{1:.02}),-.09,.09,.008))             # lưỡi đuôi giữ nắp
    k=H.gop(k,_Y(H.cham([(.6,-.28),(.6,-.315),(.84,-.315),(.88,-.28)],{1:.02}),-.05,.05,.006))          # đuôi vòng cò bắt vào thân
    k=H.gop(k,_Y(H.cham([(1.3,-.28),(1.3,-.32),(1.5,-.32),(1.5,-.28)],.012),-.065,.065,.006),H.tien([(-.085,.03),(.085,.03)],(1.4,0,-.315),'y',8))   # tai và trục lẫy băng đạn
    return k
def _nap():
    """Nắp thân máy: vòm kín úp sát thân; hông đứng, một mặt vát sáng rồi vòm; đuôi dốc; bên phải khoét cửa thoát vỏ như ảnh."""
    def s(zt,w=.137,zb=.092,e=0):
        h=zt-.235 if zt>.3 else zt-.17;c=zt-h
        N=[(w,zb),(w,c),(w*.93,c+h*.27),(w*.8,c+h*.52),(w*.58,c+h*.8),(w*.3,c+h*.97)]
        return N+[(-y,z) for y,z in N[::-1]]
    T=[(.125,s(.2,.127)),(.2,s(.262,.135)),(.26,s(.32)),(.36,s(.395)),(.45,s(.437)),(2.47,s(.424))]
    k=H.loft(T);T2=[(x+(.02 if i<5 else .05),[(y,z) if z>.1 else (y,.0) for y,z in H._thu(P,.018)]) for i,(x,P) in enumerate(T)]
    k=H.tru(k,H.loft(T2))                                                                            # lòng nắp: vỏ dày 1,8 mm theo đúng vòm
    for x in(.87,1.51,2.2):                                                                          # ba gân dập vòng qua vòm
        P=s(.437-.0065*(x-.45)/1.0);k=H.gop(k,H.tru(H.loft([(x-.032,P),(x-.018,H._thu(P,-.012)),(x+.018,H._thu(P,-.012)),(x+.032,P)]),H.loft([(x-.1,H._thu(P,.008)),(x+.1,H._thu(P,.008))]),H.hop(x-.2,x+.2,-.3,.3,0,.27)))
    k=H.tru(k,_Y([(.86,.0),(.86,.075),(.95,.172),(1.6,.166),(1.67,.21),(1.72,.29),(1.79,.334),(2.6,.326),(2.6,.0)],-.3,-.02))   # cửa thoát vỏ bên phải
    for q in(-1,1): k=H.gop(k,_Y(H.cham([(.33,.168),(.33,.186),(.82,.168),(.82,.15)],.006),q*.15,q*.13,.005))   # gân dọc hông
    return H.gop(k,H.tien([(.1,.03),(.112,.042),(.16,.042)],(0,0,.215),n=8))                       # nút giữ nắp ở đuôi
def _khoa_nong():
    N=[(.113,.06),(.113,.19),(.098,.25),(.07,.3),(.03,.318)];P=N+[(-y,z) for y,z in N[::-1]]
    k=H.dun(P,1.0,2.47,'x',.01)                                                                     # bệ khóa nòng: lưng tròn lộ sau cửa thoát vỏ
    k=H.tru(k,_Y([(1.0,.0),(2.02,.0),(2.02,.155),(1.98,.175),(1.0,.175)],-.3,-.1),_Y(H.cham([(1.2,.225),(2.4,.222),(2.4,.236),(1.2,.24)],.004),-.3,-.094))   # bậc hông sau, rãnh dọc lưng
    k=H.gop(k,H.tien([(1.3,.05),(1.62,.05)],(0,0,.0),n=8),H.hop(1.35,1.55,-.03,.03,.0,.1))        # đầu khóa xoay
    t=H.dun(H.cham([(2.26,-.1),(2.27,-.15),(2.215,-.2),(2.2,-.245),(2.25,-.262),(2.34,-.245),(2.42,-.19),(2.44,-.1)],{3:.012,4:.012}),.095,.155,'z',.014)
    return H.gop(k,t)                                                                                # tay kéo cong ra sau
def _can_chon():
    """Cần an toàn: đĩa trục to có vít, bản dài thon dần, vai trên che cửa thoát vỏ, gờ tì ngón ở mũi (đọc trên ảnh)."""
    y=W_TM
    k=_Y([(.61,-.0),(.66,.045),(.87,.04),(1.4,.075),(1.66,.095),(1.68,.05),(1.4,.0),(1.3,-.04),(.76,-.145),(.68,-.145),(.62,-.1)],-y-.026,-y+.0,.007)
    k=H.gop(k,_Y([(.87,.02),(.985,.138),(1.37,.146),(1.62,.158),(1.66,.05),(1.3,.0)],-y-.014,-y+.0,.003))     # vai trên
    k=H.tru(k,_Y([(.86,-.028),(1.3,.022),(1.42,.032),(1.42,.05),(1.28,.044),(.86,-.004)],-.3,-y-.02))            # rãnh dập dọc bản
    k=H.gop(k,H.tien([(-y-.05,.036),(-y-.044,.046),(-y-.034,.05),(-y-.032,.074),(-y-.022,.08),(-y+.0,.08)],(.69,0,-.045),'y',12))      # đĩa trục và vít
    k=H.gop(k,_Y([(1.4,.012),(1.69,.07),(1.69,.092),(1.4,.036)],-y-.075,-y-.02,.008))                           # gờ tì ngón
    return H.gop(k,_Y([(1.36,.13),(1.64,.146),(1.64,.168),(1.36,.154)],-y-.035,-y-.005,.006))                   # mép gập trên
def _tay_cam():
    P=[(.29,-.27),(.12,-1.03),(.05,-1.26),(.11,-1.42),(.32,-1.47),(.43,-1.42),(.475,-1.25),(.525,-1.04),(.665,-.66),(.735,-.45),(.79,-.27)]
    from shapely.geometry import Polygon,LineString
    g=Polygon(muot(P[:6],14)+P[6:]);T=[]
    for z in np.linspace(-.271,-1.42,22):
        q=g.intersection(LineString([(-1,z),(2,z)]));a,b=q.bounds[0],q.bounds[2];w=.12*(1-.12*max(0,(-.6-z)/.7));c=min(.05,(b-a)*.3)
        T.append((z,[(a,-w*.55),(a+c*.35,-w*.92),(a+c,-w),(b-c,-w),(b-c*.35,-w*.92),(b,-w*.55),(b,w*.55),(b-c*.35,w*.92),(b-c,w),(a+c,w),(a+c*.35,w*.92),(a,w*.55)]))
    k=H.loft(T[::-1],'z')
    k=H.tru(k,H.tien([(-1.6,.035),(-1.37,.035)],(.26,0,0),'z',8))                                     # lỗ ốc đáy tay cầm                                                                           # tay cầm tròn cạnh, dày dần lên phía trên
    for q in(-1,1):                                                                                 # mảng nhám lõm nhẹ hai bên, có viền
        k=H.tru(k,_Y([(.3,-.42),(.17,-.98),(.14,-1.13),(.18,-1.2),(.33,-1.2),(.41,-1.03),(.52,-.66),(.58,-.42)],q*.106,q*.3))
    return k
ZK=.28                                           # trục ống hơi
XV1,XV2=4.12,4.23                                # vòng giữ ốp
def _nong():
    k=H.tien([(2.6,.098),(2.66,.098),(2.68,.086),(3.2,.084),(4.9,.08),(5.95,.075),(6.29,.072)],n=12)
    be=[(2.49,.1),(2.49,.44),(2.9,.45),(2.96,.51),(3.0,.545),(3.06,.548),(3.12,.5),(3.15,.42),(3.17,.115),(3.0,.115),(2.99,.155),(2.67,.105)]
    k=H.gop(k,_Y(H.cham(be,{6:.02}),-W_TM,W_TM,.012))                                               # bệ thước ngắm: hông theo ảnh, hai tai trước cao
    k=H.tru(k,_Y([(2.6,.455),(2.93,.455),(2.93,.7),(2.6,.7)],-.07,.07),H.hop(2.9,3.3,-.075,.075,.45,.7))              # khe giữa hai tai
    k=H.gop(k,H.tien([(2.98,.108),(3.17,.108)],n=12),H.hop(2.98,3.16,-.085,.085,.03,.13))           # chân bệ ôm nòng
    k=H.gop(k,H.tien([(3.16,.143),(3.2,.143),(3.215,.13),(3.22,.116),(3.39,.116),(3.405,.104)],(0,0,ZK),n=12))   # khâu nối ống hơi hai bậc
    for q in(-1,1): k=H.gop(k,H.tru(_Y(H.cham([(2.5,.24),(2.655,.2),(2.655,.115),(2.5,.115)],.006),q*(W_TM+.006),q*(W_TM-.01)),_Y([(2.518,.215),(2.637,.184),(2.637,.13),(2.518,.13)],q*(W_TM-.004),q*.3)))   # ô khung góc sau
    k=H.gop(k,_Y(H.cham([(3.03,.52),(3.13,.47),(3.12,.4),(2.94,.275),(2.85,.33),(2.93,.43)],.012),-W_TM-.022,-W_TM+.01,.006))   # cần khóa ống hơi bên phải
    for i in range(3): k=H.tru(k,_Y([(2.855+i*.028,.36-i*.022),(2.868+i*.028,.375-i*.022),(2.905+i*.028,.34-i*.022),(2.892+i*.028,.325-i*.022)],-.3,-W_TM-.013))   # khía nhám đầu cần
    k=H.gop(k,H.tien([(-W_TM-.036,.026),(-W_TM-.026,.034),(W_TM+.012,.034)],(3.06,0,.465),'y',8))   # chốt sáng xuyên hai tai
    la=_Y([(2.38,.462),(2.38,.5),(2.45,.53),(2.95,.515),(2.95,.47)],-.05,.05,.008)                  # lá thước ngắm
    la=H.gop(la,_Y(H.cham([(2.37,.49),(2.37,.565),(2.42,.585),(2.44,.49)],.01),-.075,.075,.006))    # tai ngắm sau, khe chữ U
    la=H.tru(la,H.hop(2.3,2.5,-.014,.014,.545,.7));la=H.gop(la,H.hop(2.5,2.6,-.085,.085,.488,.548,.012))
    k=H.gop(k,la,H.tien([(-.115,.022),(-.108,.03),(-.08,.03)],(2.55,0,.516),'y',8),H.tien([(.08,.03),(.108,.03),(.115,.022)],(2.55,0,.516),'y',8))   # khối trượt, hai núm bấm
    # khối trích khí: đuôi ống trên, cổ cong lõm xuống khâu ôm nòng
    t=H.tien([(4.79,.104),(5.12,.104)],(0,0,.268),n=12);t=H.tru(t,_Y([(5.015,.5),(5.07,.22),(5.13,.1),(5.4,.1),(5.4,.5)],-.3,.3))
    k=H.gop(k,t,H.tien([(4.96,.112),(4.975,.12),(5.27,.12),(5.3,.108)],n=12))
    k=H.gop(k,_Y([(4.98,.0),(4.98,.12),(4.955,.155),(4.9,.185),(4.84,.2),(4.84,.27),(5.0,.35),(5.025,.35),(5.05,.28),(5.09,.21),(5.16,.15),(5.27,.112),(5.29,.0)],-.072,.072,.01))
    for x in(4.88,4.98): k=H.tru(k,H.tien([(-.2,.014),(-.08,.014)],(x,0,.268),'y',6))                # lỗ thoát khí
    k=H.gop(k,_Y(H.cham([(4.98,-.09),(4.99,-.145),(5.1,-.145),(5.11,-.09)],{1:.015,2:.015}),-.045,.045,.008),_Y(H.cham([(5.11,-.09),(5.12,-.195),(5.24,-.195),(5.25,-.09)],{1:.02,2:.02}),-.05,.05,.008))   # mấu dưới
    k=H.tru(k,H.hop(5.0,5.3,-.6,-.03,-.175,-.15))
    # đầu ruồi: khâu ôm nòng, bướu dưới, tháp hai tai có ô cửa
    k=H.gop(k,H.tien([(5.94,.1),(5.955,.118),(6.225,.118),(6.24,.1)],n=12),_Y([(5.98,-.06),(6.0,-.115),(6.05,-.155),(6.11,-.172),(6.18,-.17),(6.22,-.13),(6.23,-.06)],-.048,.048,.01))
    tai=_Y(H.cham([(5.975,.08),(6.08,.44),(6.075,.53),(6.1,.562),(6.18,.567),(6.215,.53),(6.225,.08)],{2:.012,5:.015}),-.062,.062,.01)
    tai=H.tru(tai,_Y([(6.012,.142),(6.075,.245),(6.18,.24),(6.18,.142)],-.3,.3),H.hop(5.9,6.3,-.034,.034,.42,.7))          # ô cửa, khe giữa hai tai
    k=H.gop(k,tai,H.tien([(.4,.026),(.45,.026),(.46,.011),(.535,.009)],(6.14,0,0),'z',8))           # cọc ngắm giữa hai tai
    for q in(-1,1): k=H.gop(k,H.tien([(-.004,.02),(.006,.018),(.009,.01)],(6.14,q*.062,.335),'y',8,dau=q))   # chốt hông
    k=H.gop(k,H.tru(_Y(H.cham([(6.04,.05),(6.18,.05),(6.18,-.07),(6.04,-.07)],.03),.11,.14),_Y([(6.08,.02),(6.14,.02),(6.14,-.04),(6.08,-.04)],0,.3)))   # khoen dây đeo bên trái
    return H.gop(k,H.tien([(2.68,.1),(2.76,.1),(2.77,.086)],n=12))                                    # khâu nòng sát thân máy
def _ong_hoi():
    k=H.tien([(3.39,.102),(4.33,.102),(4.335,.108),(4.79,.108)],(0,0,ZK),n=12)
    for i in range(12): k=H.tru(k,H.tien([(4.36,.012),(4.72,.012)],(0,.112*math.cos(math.pi*i/6),ZK+.112*math.sin(math.pi*i/6)),n=4)) if i%2==0 else k   # rãnh dọc đầu ống hơi
    return H.gop(k,H.tien([(4.74,.114),(4.79,.114)],(0,0,ZK),n=12))
def than_sung(co):
    bo('than_may');_dua(_than_may(),'R_thep',gan=.0004)
    bo('nap');_dua(_ngang(_nap(),1.21),'R_thep')
    bo('khoa_nong');_dua(_ngang(_khoa_nong(),1.21),'R_khoa')
    bo('can_chon');_dua(_can_chon(),'R_thep')
    bo('co');_dua(_Y([(.86,-.27),(.89,-.42),(.94,-.52),(1.04,-.59),(1.06,-.575),(.99,-.5),(.96,-.4),(.945,-.27)],-.022,.022,.006),'R_thep')
    bo('lay_bang');_dua(H.gop(_Y([(1.34,-.27),(1.34,-.6),(1.39,-.65),(1.39,-.715),(1.43,-.745),(1.48,-.72),(1.51,-.6),(1.505,-.5),(1.535,-.42),(1.53,-.29),(1.5,-.27)],-.04,.04,.01),_Y(H.cham([(1.33,-.3),(1.47,-.3),(1.47,-.58),(1.42,-.63),(1.33,-.59)],.02),-.065,.065,.01)),'R_thep')
    bo('tay_cam');_dua(_tay_cam(),'R_den',gan=.0004)
    bo('nong');_dua(_nong(),'R_nong',gan=.0004);khop.co_nong(6.42,LOP,'R_nong')
    bo('ong_hoi');_dua(_ong_hoi(),'R_thep')
    # vòng giữ ốp: luôn có trên nòng như ảnh mẫu, nằm gọn trong lòng ốp khi lắp ốp
    bo('vong_op');vo=[(.105*math.cos(math.pi*i/8),(ZK if i<=8 else 0)+.13*math.sin(math.pi*i/8)) for i in range(16)]
    k=H.tru(H.dun(vo,XV1,XV2,'x',.012),H.tien([(XV1-.1,.08),(XV2+.1,.08)],n=12),H.tien([(XV1-.1,.1),(XV2+.1,.1)],(0,0,ZK),n=12))
    _dua(H.gop(k,_Y(H.cham([(XV1+.015,-.04),(XV1+.015,.1),(XV2+.02,.12),(XV2+.02,-.03)],.012),-.125,-.09,.006)),'R_thep')   # vòng giữ ốp ôm nòng và ống hơi, lẫy xoay bên phải
    if 'kinh' in co or not co:                 # súng thật không có ray trên nắp: đế ray chỉ có khi lắp kính (và ở thân trần để kiem_khop kiểm)
        bo('de_ray');_dua(_Y([(.58,.415),(.58,.455),(1.92,.445),(1.92,.405)],-.085,.085,.008),'R_thep');khop.ray(.62,1.88,DIEM['Mount_Optic'][2],'R_thep',chim=.035)
# ---------------- món riêng: số đo theo tọa độ súng, dời về quanh điểm gắn ----------------
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
def _quanh(ten,f,rong=1,cao=1):
    """rong, cao: kéo bề ngang, bề cao của món cho bằng ảnh (số đọc trên ảnh ở góc máy cũ hẹp hơn thật)."""
    def g():
        k=len(bo_nay());f();M=Matrix.Diagonal((1,rong,cao,1))@Matrix.Translation(-Vector(_goc(ten)))
        for o in bo_nay()[k:]: o.data.transform(M)
    return g
def _chuoi():
    """Chuôi báng hai bậc cắm vào lòng đuôi thân máy, mặt trước có lỗ như ảnh."""
    k=H.gop(H.hop(.1,.36,-.09,.09,-.238,.04,.012),H.hop(.33,.54,-.088,.088,-.234,-.05,.012))
    return H.tru(k,H.tien([(.44,.045),(.6,.045)],(0,0,-.147),n=10))
def _mcb(zt,zb,w,ct,cb,wt=.045,wb=.07):
    """Mặt cắt báng 12 cạnh: lưng phẳng hẹp, hai tầng mặt vát xuống hông, đáy vát. ct, cb: cao của phần vát trên, dưới."""
    N=[(wt,zt),(wt+(w-wt)*.62,zt-ct*.36),(w,zt-ct),(w,zb+cb),(wb+(w-wb)*.55,zb+cb*.3),(wb,zb)];return N+[(-y,z) for y,z in N[::-1]]
def _than_bang(T,B,W,CT,CB,xs,WT=None):
    """Thân báng nối theo x; T, B, W, CT, CB: bảng (x, giá trị) của mép trên, mép dưới, nửa bề ngang, cao vát trên, cao vát dưới."""
    return H.loft([(x,_mcb(ip(T,x),ip(B,x),ip(W,x),ip(CT,x),ip(CB,x),ip(WT,x) if WT else .045)) for x in xs])
def bang_go():
    T=[(-1.97,-.09),(-1.945,-.02),(-1.9,.025),(-1.83,.046),(-.65,.1),(-.6,.082),(-.535,.04),(-.44,.017),(-.34,.025),(-.2,.055),(0,.09),(.12,.095)]
    B=[(-1.97,-.79),(-1.945,-.855),(-1.88,-.895),(-1.75,-.91),(-.9,-.785),(-.83,-.75),(-.77,-.685),(-.73,-.6),(-.68,-.505),(-.61,-.435),(-.52,-.39),(-.355,-.345),(-.1,-.305),(.12,-.287)]
    W=[(-1.97,.15),(-1.9,.158),(-.7,.152),(-.4,.128),(-.1,.13),(.12,.137)];CT=[(-1.97,.09),(-.66,.095),(-.5,.11),(-.2,.07),(.12,.02)];CB=[(-1.97,.07),(-.9,.09),(-.75,.15),(-.5,.13),(-.2,.05),(.12,.02)];WT=[(-.5,.045),(.0,.1),(.12,.12)]
    xs=[-1.915,-1.88,-1.83,-1.75,-1.45,-1.15,-.9,-.83,-.77,-.73,-.68,-.65,-.61,-.57,-.52,-.44,-.355,-.25,-.12,.0,.12]
    _dua(_than_bang(T,B,W,CT,CB,xs,WT),'R_go')
    d=H.loft([(x,H._thu(_mcb(ip(T,x),ip(B,x),ip(W,x),.09,.075),v)) for x,v in((-1.975,.006),(-1.965,-.004),(-1.945,-.005),(-1.914,-.005))])
    d=H.tru(d,H.dun(H.cham([(-.08,-.62),(.08,-.62),(.08,-.28),(-.08,-.28)],.03),-2.1,-1.967,'x'))    # nắp hộp đồ phụ tùng lõm nhẹ
    for z in(-.12,-.76): d=H.gop(d,H.tien([(-1.985,.012),(-1.98,.026),(-1.965,.03)],(0,0,z),n=8))      # vít đế báng
    _dua(H.gop(d,H.tien([(-1.985,.012),(-1.978,.03),(-1.965,.032)],(0,0,-.45),n=8)),'R_den')           # đế báng thép sẫm, nút mở nắp
    _dua(_chuoi(),'R_go')
    v=H.tru(_Y(H.cham([(-1.45,-.83),(-1.18,-.8),(-1.14,-.92),(-1.2,-1.0),(-1.42,-1.035),(-1.48,-.97)],.035),-.018,.018,.006),_Y(H.cham([(-1.41,-.86),(-1.21,-.84),(-1.18,-.92),(-1.225,-.965),(-1.4,-.995),(-1.44,-.955)],.03),-.1,.1))
    _dua(H.gop(v,H.hop(-1.42,-1.2,-.04,.04,-.89,-.845,.008)),'R_thep')                                # khoen dây đeo to
    for q in(-1,1): _dua(H.tien([(.133,.022),(.141,.02),(.146,.01)],(-.02,0,-.02),'y',8,dau=q),'R_thep')    # vít hông giữ chuôi
def _ong(D,r,n=10):
    """Ống uốn trong mặt phẳng xz đi qua các điểm D."""
    T=[]
    for i,p in enumerate(D):
        a,b=Vector(D[max(0,i-1)]),Vector(D[min(len(D)-1,i+1)]);d1=(Vector(p)-a);d2=(b-Vector(p));t=((d1.normalized() if d1.length else d2.normalized())+(d2.normalized() if d2.length else d1.normalized())).normalized();T.append((p,Vector((-t.y,t.x))))
    V=[(p[0]+m.x*r*math.sin(2*math.pi*(j+.5)/n),r*math.cos(2*math.pi*(j+.5)/n),p[1]+m.y*r*math.sin(2*math.pi*(j+.5)/n)) for p,m in T for j in range(n)];k=len(T)
    return H._ob(V,[(a*n+j,a*n+(j+1)%n,(a+1)*n+(j+1)%n,(a+1)*n+j) for a in range(k-1) for j in range(n)]+[tuple(range(n)),tuple((k-1)*n+j for j in range(n))])
def bang_gap():
    P=[(-2.18,.02),(-2.15,.09),(-2.1,.145),(-2.03,.168),(-1.975,.15),(-1.955,.09),(-1.975,-.2),(-1.97,-.45),(-1.95,-.68),(-1.96,-.77),(-2.0,-.815),(-2.06,-.82),(-2.11,-.795),(-2.135,-.72),(-2.13,-.45),(-2.155,-.2)]
    k=_Y(P,-.142,.142,.03)                                                                          # đế vai cong lõm sau
    k=H.tru(k,H.dun(H.cham([(-.095,-.52),(.095,-.52),(.095,-.1),(-.095,-.1)],.03),-2.05,-1.8,'x'))   # lòng máng mặt trước
    k=H.gop(k,H.tien([(-2.02,.1),(-1.9,.1),(-1.885,.09)],(0,0,.01),n=12))                            # hai ổ ống
    k=H.gop(k,_ong([(-2.03,-.71),(-1.86,-.615),(-1.845,-.606)],.092,12));_dua(k,'R_toi',gan=.0004)
    t=H.tien([(-1.95,.072),(-1.78,.072),(-1.76,.084),(-.46,.084),(-.44,.062),(-.25,.062)],(0,0,.01),n=12)      # ống trên
    d=_ong([(-1.95,-.665),(-1.42,-.368),(-1.3,-.306),(-1.2,-.266),(-1.1,-.246),(-1.0,-.24),(-.25,-.236)],.066,12)     # ống dưới uốn gần nằm ngang
    _dua(H.gop(t,d,H.hop(-1.0,-.8,-.045,.045,-.22,-.03,.008)),'R_toi',gan=.0004)                     # tấm nối hai ống
    y=_Y([(-.32,.03),(-.29,.075),(-.17,.085),(-.08,.085),(-.08,-.3),(-.22,-.3),(-.31,-.265),(-.32,-.19),(-.27,-.15),(-.27,-.08),(-.32,-.05)],-.112,.112,.014)     # càng ôm hai ống
    b=_Y(H.cham([(-.13,.095),(-.09,.13),(.12,.13),(.12,-.3),(-.13,-.3)],{0:.01}),-.14,.14,.014)        # khối bản lề
    b=H.tru(b,_Y(H.cham([(-.2,.02),(-.05,.02),(-.05,-.075),(-.2,-.075)],.018),-.3,-.115),_Y(H.cham([(-.2,.02),(-.05,.02),(-.05,-.075),(-.2,-.075)],.018),.115,.3))   # hốc chốt gập
    b=H.gop(b,H.tien([(-.135,.03),(.135,.03)],(-.115,0,-.03),'y',10),H.tien([(-.35,.055),(-.335,.07),(-.29,.07)],(-.03,-.05,0),'z',10),H.tien([(.12,.05),(.143,.05),(.15,.04)],(-.03,-.05,0),'z',10))   # chốt ngang, trục bản lề đứng
    _dua(H.gop(y,b),'R_toi',gan=.0004);_dua(_chuoi(),'R_toi')
def bang_nhua():
    T=[(-1.92,-.1),(-1.9,-.03),(-1.86,.025),(-1.79,.052),(-1.62,.05),(-1.56,.036),(-.33,.04),(-.24,.055),(-.12,.1),(-.06,.115),(.12,.115)]
    B=[(-1.92,-.4),(-1.88,-.86),(-1.86,-.9),(-1.8,-.935),(-1.6,-.93),(-.93,-.872),(-.84,-.862),(-.76,-.825),(-.71,-.75),(-.685,-.65),(-.645,-.53),(-.6,-.46),(-.545,-.41),(-.4,-.375),(-.12,-.32),(-.04,-.318),(.12,-.3)]
    W=[(-1.92,.14),(-1.86,.158),(-.8,.152),(-.35,.128),(-.12,.137),(.12,.14)];CT=[(-1.92,.1),(-1.6,.115),(-.38,.095),(-.12,.03),(.12,.025)];CB=[(-1.92,.07),(-1.0,.07),(-.85,.12),(-.7,.2),(-.55,.12),(-.25,.06),(-.12,.03),(.12,.025)];WT=[(-.4,.045),(-.12,.105),(.12,.11)]
    m=lambda xs,v=0:H.loft([(x,H._thu(_mcb(ip(T,x),ip(B,x),ip(W,x),ip(CT,x),ip(CB,x)),v+dv)) for x,dv in xs])
    o=m([(-1.92,.03),(-1.9,0),(-1.86,0),(-1.8,0),(-1.725,0),(-1.71,.006)])
    o=H.tru(o,H.tien([(-.3,.5),(.3,.5)],(-2.375,0,-.5),'y',24))                                      # đệm vai lưng cong lõm; hai hàng lỗ giảm chấn in từ bản nét
    _dua(o,'R_den',gan=.0004)
    k=_than_bang(T,B,W,CT,CB,[-1.6,-1.2,-.93,-.84,-.76,-.71,-.685,-.645,-.6,-.545,-.4,-.33,-.24,-.12,-.06,.12],WT)
    for q in(-1,1):
        k=H.gop(k,_Y(H.cham([(-1.66,-.43),(-1.56,-.43),(-1.46,-.4),(-1.44,-.34),(-1.46,-.28),(-1.56,-.25),(-1.66,-.25)],{2:.02,4:.02}),q*.172,q*.14,.006))     # tai lỗ khoen
        k=H.tru(k,H.tien([(.1,.036),(.3,.036)],(-1.53,0,-.34),'y',10,dau=q))
        k=H.gop(k,H.tru(H.tien([(.12,.05),(.146,.05),(.152,.042)],(-.02,0,-.2),'y',10,dau=q),H.tien([(.136,.024),(.3,.024)],(-.02,0,-.2),'y',6,dau=q)))     # ốc hông
    _dua(k,'N',gan=.0004)
    _dua(m([(-1.705,.004),(-1.695,-.006),(-1.605,-.006),(-1.595,.004)]),'N')                          # vành nối đệm vai
    _dua(_chuoi(),'N')
XO1,XO2=2.72,4.27                                # ốp dài 155 mm như ảnh so với thân; khâu thép đầu ốp thay vòng giữ ốp (vòng chỉ có ở thân trần)
ZT,ZM=.274,.2                                  # tâm vòm ốp trên; đường ghép giữa ốp trên và máng dưới
DAY_OP=[(XO1,-.17),(2.77,-.205),(2.85,-.226),(2.95,-.222),(3.07,-.19),(3.2,-.155),(3.35,-.138),(4.27,-.132)]      # mép đáy máng: bụng phình sát thân máy rồi thẳng ra trước
def _U(w,zt,zb,wi,day=.034,c=.075):
    """Mặt cắt máng dưới: hai thành đứng, đáy bo ba mặt, lòng rỗng."""
    ng=[(w,zt),(w,zb+c),(w-c*.3,zb+c*.35),(w-c*1.05,zb)];tr=[(wi,zt),(wi,zb+day+.05),(wi-.05,zb+day)]
    return ng+[(-y,z) for y,z in ng[::-1]]+[(-y,z) for y,z in tr]+tr[::-1]
def _vom(r,ri,zm=ZM,n=10):
    """Mặt cắt vòm ốp trên: nửa vòng tròn và hai chân đứng xuống đường ghép."""
    f=lambda r,m:[(r,zm)]+[(r*math.cos(math.pi*i/m),ZT+r*math.sin(math.pi*i/m)) for i in range(m+1)]+[(-r,zm)]
    return f(r,n)+f(ri,n)[::-1]
def _long(P,y1,y2,d):
    """Khối khoét lòng chảo: miệng P ở y2, đáy thu vào d ở y1 (mặt vát rộng bốn phía)."""
    e=(y2-y1)*.2;L=[(y1,H._thu(P,d)),(y2+e,H._thu(P,-d*.2))];return H.loft(sorted(L,key=lambda t:t[0]),'y')
def _op_duoi(m,ranh=True):
    k=H.loft([(x,_U(w,ZM-.006,ip(DAY_OP,x),wi)) for x,w,wi in((XO1,.158,.136),(2.735,.167,.136),(2.77,.167,.136),(2.85,.168,.136),(2.95,.168,.136),(2.97,.168,.124),(3.2,.166,.124),(3.35,.164,.124),(4.19,.163,.124))])
    if ranh:
        for q in(-1,1): k=H.tru(k,_long([(3.08,.125),(3.98,.125),(3.95,-.05),(3.9,-.085),(3.2,-.085),(3.1,-.03)],q*.142,q*.169,.055))   # lòng tì ngón vát bốn phía
    _dua(k,m,gan=.0004)
    t=H.gop(_Y(H.cham([(2.668,-.05),(XO1+.02,-.05),(XO1+.02,-.165),(2.668,-.15)],.01),-.1,.1,.006),_Y([(XO1-.012,.14),(XO1+.004,.14),(XO1+.004,-.16),(XO1-.012,-.14)],-.165,.165))
    _dua(H.tru(t,H.hop(2.6,2.8,-.125,.125,-.115,.3)),'R_toi',gan=.0004)                                # nẹp thép đuôi ốp có lẫy
def _op_tren(m,khe=True,n=10):
    k=H.loft([(3.24,_vom(.158,.13,n=n)),(3.262,_vom(.162,.13,n=n)),(4.19,_vom(.162,.13,n=n))])
    if khe:
        for x1,x2 in((3.38,3.63),(3.76,4.01)): k=H.tru(k,_Y(H.cham([(x1,ZM-.05),(x2,ZM-.05),(x2,ZM+.036),(x1,ZM+.036)],{2:.02,3:.02}),-.3,.3))   # hai khe thoát nhiệt ngay đường ghép
    _dua(k,m,gan=.0004)
def _khau(x1,x2,r,m,ri=.12):
    """Khâu đầu ốp: vành cao ôm cả vòm trên và máng dưới, xẻ đôi ở đường ghép."""
    f=lambda r,zb,c,v:[(r-v,zb+c),(r-v,ZT)]+[((r-v)*math.cos(math.pi*i/10),ZT+(r-v)*math.sin(math.pi*i/10)) for i in range(1,10)]+[(-r+v,ZT),(-r+v,zb+c),(-r+c*.35,zb+c*.35),(-r+c*1.05,zb+v),(r-c*1.05,zb+v),(r-c*.35,zb+c*.35)]
    k=H.loft([(x1,f(r,-.148,.085,0)),(x2-.02,f(r,-.148,.085,0)),(x2,f(r,-.148,.085,.016))])
    k=H.tru(k,H.loft([(x1-.1,f(ri,-.108,.06,0)),(x2+.1,f(ri,-.108,.06,0))]),H.hop(x1-.1,x2+.1,-.3,.3,ZM-.006,ZM+.004));_dua(k,m,gan=.0004)
def op_go():
    _op_duoi('R_go');_op_tren('R_go');_khau(4.19,XO2,.172,'R_toi')
    _dua(H.loft([(3.215,_vom(.162,.13)),(3.225,_vom(.169,.13)),(3.252,_vom(.169,.13)),(3.262,_vom(.164,.13))]),'R_toi',gan=.0004)      # vòng thép đuôi vòm
def op_nhua():
    a=len(bo_nay());_op_duoi('N',False);k=bo_nay()[a]
    for q in(-1,1):
        y=(q*.152,q*.3)
        for i in range(6):
            z=.125-i*.045;k=H.tru(k,_Y([(2.75,z),(3.83 if i<3 else 3.3+.0*i,z),(3.81 if i<3 else 3.27,z+.022),(2.75,z+.022)],*y))      # gân dọc: ba rãnh trên chạy dài, ba rãnh dưới ngắn
        for i in range(5): k=H.tru(k,_Y([(3.88+i*.055,.13-i*.006),(3.912+i*.055,.13-i*.006),(3.912+i*.055,.0),(3.88+i*.055,.02)],*y))    # khe đứng gần đầu ốp
    h=H.don(k,.0004)[1];assert h==0,h
    _op_tren('N',False,6);v=bo_nay()[-1]
    H.don(H.tru(v,_Y([(3.36,ZM-.05),(3.98,ZM-.05),(3.96,ZM+.012),(3.72,ZM+.02),(3.66,ZM+.012),(3.42,ZM+.024)],-.3,.3)),.0004)              # khe tối dài dưới vòm
    _khau(4.19,XO2,.172,'N');_dua(H.loft([(3.215,_vom(.16,.13)),(3.228,_vom(.169,.13)),(3.262,_vom(.169,.13))]),'N',gan=.0004)
XR2=4.95                                          # ốp ray dài tới sát khâu ôm nòng của khối trích khí
def op_ray():
    """Ốp ray tám cạnh như ảnh: năm cửa sổ trên mặt vát, ray trên, ray đáy, ray hai hông; đuôi là máng thấp luồn dưới bệ thước ngắm."""
    P=[(-.2,.305),(-.1,.425),(.1,.425),(.2,.305),(.2,.02),(.105,-.13),(-.105,-.13),(-.2,.02)]
    k=H.tru(H.loft([(3.19,P),(XR2,P)]),H.loft([(3.1,H._thu(P,.028)),(XR2+.05,H._thu(P,.028))]))
    k=H.tru(k,_Y([(3.1,.297),(3.195,.297),(3.25,.6),(3.1,.6)],-.3,.3))
    U=lambda zb,c=.095:[(.2,.297),(.2,zb+c*1.5),(.2-c,zb),(-.2+c,zb),(-.2,zb+c*1.5),(-.2,.297),(-.168,.297),(-.168,zb+c+.03),(-.09,zb+.03),(.09,zb+.03),(.168,zb+c+.03),(.168,.297)]
    k=H.gop(k,H.loft([(XO1,U(-.13)),(3.21,U(-.13))]))
    for q in(-1,1):
        k=H.gop(k,_Y([(2.68,.075),(2.99,.06),(3.1,-.05),(3.05,-.125),(2.68,-.12)],q*.207,q*.13))              # guốc dày hai bên đuôi
        for i in range(5): k=H.tru(k,H.dun(H.cham([(3.45+i*.3,q*.128),(3.685+i*.3,q*.128),(3.685+i*.3,q*.176),(3.45+i*.3,q*.176)],{0:.02,1:.02,2:.02,3:.02}),.25,.5,'z'))   # cửa sổ bầu dục trên mặt vát
        k=H.gop(k,_Y([(3.44,.03),(4.92,.03),(4.92,.28),(3.44,.28)],q*.212,q*.19))
    k=H.gop(k,H.hop(3.23,4.94,-.07,.07,.415,.44),H.hop(3.24,4.93,-.08,.08,-.152,-.12));_dua(k,'R_toi',gan=.0004)
    than([(3.215,[(-.105,.438),(.105,.438),(.105,.456),(-.105,.456)]),(4.95,[(-.105,.438),(.105,.438),(.105,.456),(-.105,.456)])],'R_toi')
    for i in range(12): _dua(H.hop(3.215+i*.1515,3.293+i*.1515,-.105,.105,.454,.484),'R_toi')              # răng ray trên
    for i in range(7): _dua(H.hop(3.27+i*.24,3.4+i*.24,-.1,.1,-.182,-.15),'R_toi')                 # răng ray đáy
    for q in(-1,1):
        for i in range(8): _dua(H.hop(3.46+i*.19,3.56+i*.19,*sorted((q*.21,q*.24)),.035,.272),'R_toi')   # răng ray hai hông
XB1,XB2,ZB0=1.6,2.22,-.2                         # miệng băng: mặt sau, mặt trước, mép trên (giếng đạn của thân)
def _cong(hd,L,dich,n=9,kr=1.02):
    """Mép trước F, mép sau R của băng cong: đoạn đầu thẳng cao hd, rồi cung tròn đồng tâm; mép trước dài L, mũi đáy dời ra trước `dich`."""
    sL=L-hd;th=2*dich/sL
    for _ in range(30): Rf=sL/th;th=math.acos(max(-1,1-dich/Rf)) if dich<Rf else th
    Rf=sL/th;C=(XB2+Rf,ZB0-hd);W=XB2-XB1
    F=[(XB2,ZB0)]+[(C[0]-Rf*math.cos(th*i/n),C[1]-Rf*math.sin(th*i/n)) for i in range(n+1)]
    R=[(XB1,ZB0)]+[(C[0]-(Rf+W)*math.cos(kr*th*i/n),C[1]-(Rf+W)*math.sin(kr*th*i/n)) for i in range(n+1)]   # mép sau quay nhỉnh hơn: góc sau của đáy thấp như ảnh
    return F,R,C,Rf,th
def _dai(C,r1,r2,a1,a2,n=8):
    """Dải cung giữa bán kính r1, r2 từ góc a1 tới a2 (quanh tâm C, góc đo như _cong)."""
    A=[a1+(a2-a1)*i/n for i in range(n+1)];return [(C[0]-r1*math.cos(t),C[1]-r1*math.sin(t)) for t in A]+[(C[0]-r2*math.cos(t),C[1]-r2*math.sin(t)) for t in A[::-1]]
def _dau_bang(m,hd,day=.262):
    """Đầu băng: cổ lọt giếng đạn, khối đầu phẳng với thân (chỉ còn đường ghép mảnh), mặt trước hẹp lại, mấu trước, móc sau, hai môi thép ôm viên đạn."""
    k=H.gop(_Y([(XB1-.004,ZB0-.0785),(XB2-.085,ZB0-.0785),(XB2-.085,ZB0-hd),(XB1-.004,ZB0-hd+.05)],-day/2,day/2,.006),_Y([(XB2-.1,ZB0-.0785),(XB2+.005,ZB0-.0785),(XB2+.005,ZB0-hd),(XB2-.1,ZB0-hd)],-day/2+.014,day/2-.014,.008),H.hop(XB1+.002,XB2-.002,-.12,.12,ZB0-.12,ZB0,.006))   # cổ băng lọt giếng đạn
    k=H.gop(k,_Y([(2.21,-.3),(2.275,-.3),(2.265,-.37),(2.21,-.4)],-.055,.055,.006),_Y([(1.61,-.29),(1.55,-.305),(1.545,-.345),(1.61,-.39)],-.05,.05,.006))   # mấu trước, móc sau
    _dua(k,m)
    for q in(-1,1): _dua(H.dun([(q*.092,-.21),(q*.092,-.168),(q*.046,-.138),(q*.02,-.148),(q*.066,-.18),(q*.07,-.21)],1.63,2.06,'x'),'R_toi')      # hai môi thép cong ôm viên đạn
    _dua(H.tien([(1.7,.034),(2.04,.034),(2.06,.026),(2.16,.008)],(0,0,-.194),n=8),'C')
def _bang(m,gan=True,hd=.36,L=1.78,dich=.5,day=.256):
    """Băng đạn cong như ảnh: cong đều về đáy, dải trước hẹp lõm vào thành gờ dọc, gân dập và hai gân ngang (băng thép) hoặc sống trước có khấc (băng nhựa)."""
    F,R,C,Rf,th=_cong(hd,L,dich);W=XB2-XB1;F[0],R[0]=(XB2,ZB0-.1),(XB1,ZB0-.1)      # thân băng dày hơn miệng giếng, bắt đầu dưới giếng đạn
    k=_Y(H.cham(F+R[::-1],{len(F)-1:.02,len(F):.02}),-day/2,day/2,.012)
    dai=[(XB2+.05,ZB0),(XB2-.085,ZB0)]+[(C[0]-(Rf+.085)*math.cos(th*i/6),C[1]-(Rf+.085)*math.sin(th*i/6)) for i in range(7)];n2=(C[0]-(Rf-.06)*math.cos(th*1.1),C[1]-(Rf-.06)*math.sin(th*1.1));dai+=[(C[0]-(Rf+.085)*math.cos(th*1.1),C[1]-(Rf+.085)*math.sin(th*1.1)),n2]+[(C[0]-(Rf-.06)*math.cos(th*i/6),C[1]-(Rf-.06)*math.sin(th*i/6)) for i in range(6,-1,-1)]
    for q in(-1,1): k=H.tru(k,_Y(dai,q*(day/2-.018),q*.3))                                             # dải trước lõm: gờ dọc suốt băng
    if gan:
        for t in(.32,.52,.72): k=H.gop(k,_Y(_dai(C,Rf+W*t-.018,Rf+W*t+.018,.05*th,.74*th,6),-day/2-.01,day/2+.01,.008))   # ba gân dọc
        for a in(.8,.88): k=H.gop(k,_Y(_dai(C,Rf+.1,Rf+W*.84,a*th,a*th+.022,1),-day/2-.009,day/2+.009,.005))            # hai gân ngang gần đáy
    else:
        k=H.gop(k,_Y(_dai(C,Rf-.03,Rf+.05,.1*th,.6*th,5),-.075,.075,.008))                            # sống trước dày
        for a in(.2,.46): k=H.tru(k,_Y(_dai(C,Rf-.05,Rf-.004,a*th,a*th+.009,1),-.3,.3))                  # khấc trên sống
        for q in(-1,1): k=H.tru(k,_Y([(XB1-.1,-.53),(XB2+.1,-.53),(XB2+.1,-.542),(XB1-.1,-.542)],q*(day/2-.005),q*.3))   # đường ghép dưới đầu băng
    b1,b2=R[-1],F[-1];d=Vector((b2[0]-b1[0],b2[1]-b1[1])).normalized();nn=Vector((d.y,-d.x));e=lambda p,u,v:(p[0]+d.x*u+nn.x*v,p[1]+d.y*u+nn.y*v)
    de=_Y([e(b1,-.014,-.012),e(b1,-.014,.028),e(b2,.02,.028),e(b2,.02,-.012)],-day/2-.01,day/2+.01,.006)     # đế băng mỏng
    if gan: k=H.gop(k,de)
    _dua(k,m,gan=.0004);_dau_bang(m,hd)
    if not gan: _dua(de,'R_toi')
def dan_dai(): _bang('R_toi')
def dan_cam(): _bang('R_bakelit',gan=False,L=1.82,dich=.52)
def dan_trong():
    """Trống đạn như ảnh: mặt tròn quay ra trước (trục dọc súng), vành mặt vát có gờ, vòng đồng tâm, núm giữa, khóa kẹp vành."""
    R=.68;Xc,Zc=1.93,ZB0-.42-R;x1,x2=Xc-.31,Xc+.31;T=(0,0,Zc);n=22
    bd=[(x1-.015,0),(x1-.015,R*.84),(x1,R-.03),(x1+.03,R)]
    for g in(x1+.13,x1+.4): bd+=[(g-.014,R),(g,R+.018),(g+.014,R)]                                   # hai gờ vòng quanh vành
    bd+=[(x2-.03,R),(x2,R-.035),(x2-.008,R*.3),(x2+.03,R*.27),(x2+.035,R*.15),(x2+.055,R*.13),(x2+.058,0)]   # mặt trống phẳng, vòng đồng tâm in từ bản nét
    bd=[(t,max(r,.004)) for t,r in bd];k=H.tien(bd,T,'x',n)
    zd=Zc+R*.8;co=H.loft([(ZB0-.1,[(XB1,-.128),(XB2,-.128),(XB2,.128),(XB1,.128)]),(ZB0-.34,[(XB1-.01,-.136),(XB2+.01,-.136),(XB2+.01,.136),(XB1-.01,.136)]),(zd,[(XB1,-.16),(XB2+.02,-.16),(XB2+.02,.16),(XB1,.16)])],'z')
    truoc=H.loft([(ZB0-.13,[(2.18,-.07),(2.27,-.07),(2.27,.07),(2.18,.07)]),(ZB0-.38,[(2.18,-.085),(2.3,-.085),(2.3,.085),(2.18,.085)]),(Zc+R*.66,[(2.18,-.13),(2.31,-.13),(2.31,.13),(2.18,.13)])],'z')   # nêm trước cổ tỏa xuống mặt trống
    k=H.gop(k,co,truoc)
    kh=H.gop(H.hop(x1-.015,x1+.4,-.085,.085,R-.03,R+.04,.012),H.hop(x1+.24,x1+.28,-.1,.1,R,R+.06),H.hop(x1+.33,x1+.37,-.1,.1,R,R+.06),H.hop(x1-.03,x1+.02,-.085,.085,R-.16,R+.04,.012))
    kh.data.transform(Matrix.Translation(T)@Matrix.Rotation(math.radians(52),4,'X'));_dua(H.gop(k,kh),'R_den',gan=.0004)            # khóa kẹp vành phía trên bên phải
    _dau_bang('R_den',.3)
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
    def loft(s,T,bo=.012): return X.noi_mat(T,bo,.008,False)
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def ra(s,ten,ch,o,co=.004,tg=8000,gan=0): X.M(ten,ch,o.doi(*[-q for q in s.goc]),co,tg)
def _khe(k,vung):
    """Khe mảnh dưới 1,5 mm trên mặt khối k: chỉ in thành nét tối (khoét thật thì ra nét trắng)."""
    X.M('khe','D',PN.vet(k,vung).doi(*[-q for q in Net.dang]),.0022,3000)
def kinh_pso(B,truc=(.2,-.17,.8)):
    """Kính PSO dựng quanh gốc = giữa mặt ngoài ray hông, +Y ra ngoài súng, +X về đầu nòng, +Z lên. truc: tâm kính so với gốc. Dài 230 mm, đúng cỡ trong ảnh so với súng.
    Thị kính to có hai vành, cổ loe thuôn về ống sau mảnh, thân núm tám mặt, núm cao có đế, núm ngang to bên phải có vành, ống trước có vành, loa vật kính.
    Chân: hai trụ kẹp nằm dưới ống, hai chân đứng nghiêng ra trái, khung đế khoét rỗng có khối kẹp và đầu ốc."""
    dx,dy,dz=truc;c=(0,dy,dz);x=lambda v:dx+1.06+v
    k=B.tien([(x(-2.1),.175),(x(-2.08),.19),(x(-1.9),.19),(x(-1.885),.177),(x(-1.87),.177),(x(-1.855),.187),(x(-1.81),.187),(x(-1.8),.173),(x(-1.76),.17),(x(-1.62),.127),(x(-1.52),.12),(x(-1.4),.12),
              (x(-1.39),.12),(x(-.9),.12),(x(-.89),.155),(x(-.57),.158),(x(-.55),.15),(x(-.17),.15),(x(-.13),.169),(x(0),.169)],c,n=12)
    s=[(-.12,-.195),(.12,-.195),(.185,-.11),(.185,.09),(.12,.172),(-.12,.172),(-.185,.09),(-.185,-.11)]
    k=B.gop(k,B.loft([(x(v),[(dy+y*m,dz+z*m) for y,z in s]) for v,m in((-1.45,.8),(-1.41,1),(-.88,1),(-.85,.86))]))                 # thân núm tám mặt
    k=B.gop(k,B.dun(H.cham([(x(-.9),dy-.13),(x(-.66),dy-.1),(x(-.66),dy+.1),(x(-.9),dy+.13)],.02),dz+.05,dz+.17,'z',vat=.015))      # vấu trước thân núm
    k=B.gop(k,B.tien([(dz+.15,.15),(dz+.205,.15),(dz+.215,.112),(dz+.325,.112),(dz+.335,.104)],(x(-.99),dy,0),'z',12))               # núm chỉnh cao, đế to
    k=B.gop(k,B.tien([(dy-.335,.1),(dy-.32,.112),(dy-.225,.112),(dy-.215,.138),(dy-.15,.138)],(x(-1.04),0,dz-.01),'y',12))              # núm ngang bên phải
    k=B.gop(k,B.tien([(dy+.15,.09),(dy+.27,.09),(dy+.28,.08)],(x(-1.2),0,dz),'y',10))                                               # nắp pin bên trái
    k=B.tru(k,B.tien([(x(-.05),.142),(x(.1),.142)],c,n=12),B.tien([(x(-2.2),.15),(x(-2.07),.15)],c,n=12))
    k=B.gop(k,B.dun(H.cham([(x(-1.02),dz-.33),(x(-.91),dz-.33),(x(-.91),dz-.18),(x(-1.02),dz-.18)],.015),dy-.05,dy+.05,vat=.01))      # nút nhỏ dưới bụng
    if B.net:
        for i in range(16):
            a=math.pi*2*i/16;_khe(k,X.hop(x(-.99)+.112*math.cos(a)-.006,x(-.99)+.112*math.cos(a)+.006,dy+.112*math.sin(a)-.006,dy+.112*math.sin(a)+.006,dz+.23,dz+.27,.001))
        _khe(k,X.tien([(dz+.285,.118),(dz+.292,.118)],(x(-.99),dy,0),'z',.001))
        for i in range(6):
            a=math.pi*2*i/6;_khe(k,X.tien([(dy-.35,.011),(dy-.32,.011)],(x(-1.04)+.085*math.cos(a),0,dz-.01+.085*math.sin(a)),'y',.001))
    B.ra('vo_kinh','R_vo_kinh',k,.004,18000)
    B.ra('mat_kinh','R_kinh',B.tien([(x(-.06),.138),(x(-.04),.138)],c,n=12),.003,600)
    B.ra('thi_kinh','R_kinh',B.tien([(x(-2.08),.145),(x(-2.06),.145)],c,n=12),.003,600)
    # chân: trụ kẹp dưới ống, chân đứng nghiêng ra trái, khung đế
    m=None;kz=dz-.265
    def them_(o):
        nonlocal m;m=o if m is None else B.gop(m,o)
    for a,b,h in((-1.46,-1.12,.03),(-.88,-.56,.03)):
        them_(B.tien([(x(a),.082),(x(a)+.01,.09),(x(b)-.01,.09),(x(b),.082)],(0,dy,kz-h),n=12))
        u,v=(x(a)-.01,x(b)-.13) if a<-1 else (x(a)-.03,x(b)-.05)
        them_(B.dun([(dy-.09,kz+.02),(dy-.06,dz-.13),(dy+.06,dz-.13),(dy+.09,kz+.02)],u,v,'x',vat=.01))
        them_(B.dun([(dy-.02,kz-.05),(dy+.05,kz+.06),(.1,kz-.06),(.12,.2),(.12,-.03),(.02,-.03),(.02,.2),(.0,kz-.12)],u+.01,v-.01,'x',vat=.012))    # chân đứng, vai cong ra trái
    f=B.dun(H.cham([(-.44,-.1),(.5,-.1),(.5,.1),(-.44,.1)],.012),-.028,.11,vat=.01)
    f=B.tru(f,B.dun(H.cham([(-.36,-.055),(-.13,-.055),(-.13,.055),(-.36,.055)],.015),-.2,.3),B.dun(H.cham([(.13,-.055),(.4,-.055),(.4,.055),(.13,.055)],.015),.04,.3))   # hai ô khoét
    f=B.tru(f,B.hop(-.6,.6,-.1,-.004,-.0565,.0565))
    them_(f);them_(B.dun(H.cham([(-.17,-.12),(.13,-.13),(.13,.06),(.09,.085),(-.12,.085),(-.17,.05)],.01),.09,.15,vat=.012))                # khối kẹp trên khung
    them_(B.tien([(.09,.045),(.125,.045),(.135,.03)],(.27,0,0),'y',8));them_(B.hop(-.07,.05,.0,.06,.09,.122,.006));them_(B.tien([(.09,.03),(.17,.034)],(.34,.05,0),'z',8))
    B.ra('chan_kep','S',m,.004,14000)
TRUC_PSO=(.2,-W_TM-.025,.72)                      # tâm trục kính so với giữa mặt ngoài ray hông: ống nằm giữa súng, trên nắp
RONG_BANG=dict(go=1.13,gap=1.03,nhua=1.13)            # kéo bề ngang báng theo góc máy đúng
PK=dict(bang={k:_quanh('Mount_Stock',f,RONG_BANG[k],1.05) for k,f in dict(go=bang_go,gap=bang_gap,nhua=bang_nhua).items()},
        op={k:_quanh('Mount_Handguard',f,1.1) for k,f in dict(go=op_go,nhua=op_nhua,ray=op_ray).items()},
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
def _lo(x,z,r): return X.dun(X.tron(x,z,r),-.4,.4,'y',.001)
def _nham(vung,y,buoc=.03):
    """Vân nhám: hạt nổi nhỏ xếp chéo trong vùng (x,z) ở hai hông, có viền."""
    E=X._canh(X.pg(vung));kk=2*math.pi/buoc;b=np.array(vung)
    def f(x,yy,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];hat=(.5-np.sin((x+z)*kk*.7)*np.sin((x-z)*kk*.7))*.012
        return np.maximum(np.minimum(np.maximum(d+.012,hat),np.abs(d)-.005),y-np.abs(yy)).astype(np.float32)
    return X.S(f,(b[:,0].min(),-.3,b[:,1].min()),(b[:,0].max(),.3,b[:,1].max()))
def _tan(x,z,y,r=.022,q=-1): return X.tien([(-.004,r),(.008,r*.8),(.012,r*.3)],(x,y,z),'y',bo=.003) if q>0 else X.S((lambda s:lambda a,b,c:s.f(a,-b+2*y,c))(X.tien([(-.004,r),(.008,r*.8),(.012,r*.3)],(x,y,z),'y',bo=.003)),[x-r,y-.012,z-r],[x+r,y+.004,z+r])   # đầu đinh tán
def _vong(r,w=.011):
    """Rãnh vòng đồng tâm trên mặt trước trống đạn."""
    zc=ZB0-.42-.68;return X.S(lambda x,y,z:np.maximum(np.abs(np.sqrt(y*y+(z-zc)**2)-r)-w,2.18-x),(2.18,-r-.03,zc-r-.03),(2.32,r+.03,zc+r+.03))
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
 than_may=_net('than_may',[_vach([(2.38,-.25),(2.38,.08)],-.3,-.12),_vach([(2.38,-.25),(2.38,.08)],.12,.3)],o=.004,tg=30000),
 tay_cam=_net('tay_cam',[_nham([(.3,-.42),(.17,-.98),(.14,-1.13),(.18,-1.2),(.33,-1.2),(.41,-1.03),(.52,-.66),(.58,-.42)],.1)],o=.0035),
 nong=_net('nong',o=.004),
 bang_go=_net('pk_bang_go',go=True,P=_goc('Mount_Stock')),
 op_go=_net('pk_op_go',go=True,P=_goc('Mount_Handguard')),
 dan_dai=_net('pk_dan_dai',[_vach([(1.6,-.36),(1.78,-.29)],-.3,-.095,.008)],P=_goc('Mount_Mag')),
 dan_trong=_net('pk_dan_trong',[_vong(.68*k) for k in(.42,.54,.66,.78,.9)],P=_goc('Mount_Mag')),
 hong_pso=lambda:kinh_pso(Net(),TRUC_PSO),
 bang_nhua=_net('pk_bang_nhua',[_lo(x,-.17-i*.083,r) for x,r,n in((-1.815,.024,8),) for i in range(n)]+[_lo(-1.77,-.21-i*.083,.014) for i in range(7)],P=_goc('Mount_Stock')))
CAU_HINH={'mac_dinh':[],
 'hien_dai':['bang_nhua','op_ray','dan_trong','kinh_holo','dau_ham_giat'],
 'gap':['bang_gap','op_nhua','kinh_cham_do_ong','dau_chup_lua'],
 'giam_thanh':['dan_cam','dau_giam_thanh','kinh_ong_ngan'],
 'pso':['hong_pso']}
KIEM_KHOP_CHO={'hong_pso':'kính kẹp hông: chân kẹp ôm ray hông, ống kính vắt qua trên nắp; phần nằm sau mặt ray không cắm vào thân (đáy ống cách nắp từ 30 mm)',
               **{(f'kinh_{k}','hong_pso'):'kính ray trên và kính PSO kẹp hông không lắp chung; game cấm cặp này' for k in LAP_DUOC['kinh']}}
TEN_MON={'than_may':'Thân máy','nap':'Nắp thân máy','khoa_nong':'Khóa nòng','can_chon':'Cần chọn chế độ','co':'Cò','lay_bang':'Lẫy băng đạn','tay_cam':'Tay cầm',
 'nong':'Nòng, thước ngắm, đầu ruồi','ong_hoi':'Ống hơi','vong_op':'Vòng giữ ốp','de_ray':'Đế ray (khi lắp kính)',
 'bang_go':'Báng gỗ','bang_gap':'Báng gập','bang_nhua':'Báng nhựa','op_go':'Ốp gỗ','op_nhua':'Ốp nhựa','op_ray':'Ốp ray',
 'dan_dai':'Băng thép 40 viên','dan_cam':'Băng nhựa cam','dan_trong':'Trống đạn','dau_tron':'Vòng che ren','hong_pso':'Kính PSO kẹp hông'}
TEN_CAU_HINH={'mac_dinh':'Mặc định','pso':'Kính PSO','hien_dai':'Hiện đại','gap':'Báng gập','giam_thanh':'Giảm thanh'}
THAO=dict(nap=(0,0,.8),khoa_nong=(-.2,0,.55),can_chon=(0,-.5,0),co=(0,0,-.45),lay_bang=(0,0,-.5),tay_cam=(-.3,0,-1.0),nong=(1.2,0,0),ong_hoi=(.6,0,.7),
          vong_op=(1.2,0,0),de_ray=(0,0,.7),bang=(-1.6,0,0),op=(.5,0,-.9),dan=(.3,0,-1.4),dau=(1.2,0,0),kinh=(0,0,1.2),hong=(0,.9,.6))
MO={'khoa_nong':(-.55,0,0),'nap':(-.35,0,.55),'dan':(.15,0,-1.0)}
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 35,5 độ, chúc 16,5 độ, gần như chiếu song song. Mốc a: tâm miệng nòng, b: trục nòng ở x = 0.
ANH_MAU=dict(co=(1344,756),yaw=32.5,pitch=19.3,xa=100.0,nhin=(3.2,0,0),a=(6.4,0,0),b=(0,0,0),pa=(986.8,453.4),pb=(486.8,349.4),luoi=(0,6.6,-1.6,.8),den=((3.2,0,0),9.5),
             vung_than=(478,300,1000,486))
# Mốc kiểm góc máy: điểm ảnh đo trên ảnh mẫu phóng to 5 lần.
MOC=[((6.42,0,0),(987,454),'tâm miệng nòng'),((.12,-.16,.12),(489,345),'góc trên, sau, hông phải thân máy'),((.12,-.16,-.28),(489,381),'góc dưới, sau, hông phải thân máy'),
     ((.43,-.1,-1.4),(516,479),'góc dưới, trước, mặt phải tay cầm'),((6.16,.05,.567),(973,399),'đỉnh tai đầu ruồi'),
     ((2.66,-.16,-.255),(683.3,416.3),'góc dưới, trước, hông phải thân máy'),((2.66,.16,-.255),(699.3,408.3),'góc dưới, trước, hông trái thân máy')]
# kiểu chụp "so": mỗi phụ kiện bày rời đúng chỗ của nó trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_go':((.12,0,-.09),(300,165.6)),'bang_gap':((.12,0,-.09),(262,297)),'bang_nhua':((.12,0,-.09),(221.7,418)),
     'op_go':((4.27,0,.3),(1038.8,172.5)),'op_nhua':((4.27,0,.3),(1006.3,252.5)),'op_ray':((XO1,0,.1),(824,320)),
     'dan_dai':((1.91,0,-.2),(244,478)),'dan_trong':((1.91,0,-.2),(384,518)),'dan_cam':((1.91,0,-.2),(512,528)),'hong_pso':((1.0,W_TM+.025,0),(600,218))}

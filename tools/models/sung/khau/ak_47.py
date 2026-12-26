"""AK-47 (tên làm việc; tên trong game đặt sau): súng trường thân thép dập, báng gỗ, băng đạn cong.
Lượt 3 (26/12/2026): dựng lại theo chuẩn khớp, kiểu mặt vát có in chi tiết. Mỗi bộ phận viết một lần với tham số B:
B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo để in chi tiết (in_chi_tiet.py). Hai lớp này chép từ kar98k.py.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/11-ak-47.png (1344 x 756). Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.

Nguồn số:
- Lượt 4 (26/12): dựng lại theo bản soát của luồng thiết kế súng: ảnh mẫu thắng "đúng súng thật" về dáng, chi tiết, tỉ lệ.
- Góc máy và dáng thân giữ từ lượt 1; ảnh vẽ thân máy hơi xoay so với nòng, thân giữ song song nòng (chỉ lệch chỗ này).
- Bề dày ngang (trục Y) ước theo súng thật; một ảnh ba phần tư không cho số đó.
- Ảnh mẫu không có tay cầm: tay cầm gỗ có vân như báng; nhựa đen khi lắp ốp nhựa hay ốp ray.
- Kính PSO dài 250 mm như ảnh so với súng (không theo kính thật 375 mm).
- Ốp gỗ, ốp nhựa dài tới khối trích khí (vành thép đầu ốp thay đai giữ ốp trước); ốp ray dài 245 mm, trùm qua khối trích khí.
- Mặt trái theo súng thật: ray kẹp hông, không cửa thoát vỏ, không tay kéo.

Chuẩn khớp của khẩu này:
- Mount_Stock ở tâm mặt sau thân máy; báng nào cũng có chuôi bậc cắm 19 mm vào khối đuôi đặc. Mount_Mag ở miệng giếng băng đạn dưới thân.
- Ốp lót tay thay được (chỗ gắn thêm 'op', Mount_Handguard ở mặt trước đai giữ ốp sau, ốp mọc ra +X). Không lắp ốp thì thân có đai giữ ốp trước.
- Kính có ray trên: AK thật không có ray trên, nên đế ray 'de_ray' kẹp ray hông bên trái, vắt qua nắp che bụi; chỉ dựng khi lắp kính
  (và ở thân trần, để kiem_khop.py có mặt khớp mà kiểm).
- Kính PSO kẹp thẳng ray hông (chỗ gắn thêm 'hong', Mount_SideRail ở giữa mặt ngoài ray hông, hướng ra +Y). SVD và RPK dùng lại:
  `import ak_47; PK['hong']={'pso':lambda:ak_47.pso((dx,dy,dz))}`, NET['hong_pso']=lambda:ak_47.pso((dx,dy,dz),net=True, goc=...).
  (dx,dy,dz) là tâm kính (giữa chiều dài, trên trục) so với gốc chỗ gắn; gốc là giữa mặt ngoài ray hông, +Y hướng ra ngoài.
  Kệ ngang của chân nằm ở z +0,27 tới +0,33 so với gốc, nên dz từ 0,52 trở lên; dz đặt sao cho kệ cao hơn nắp thân của khẩu.
- Đầu nòng liền đầu ruồi ('dau_ruoi_bu'): khi lắp thì thân bỏ khối đầu ruồi gốc.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh vẽ thân máy xoay chừng 4 độ so với nòng nên bóng dáng thân không trùng hết; tay cầm không có trong ảnh.
- Ốp ray trong ảnh thấp hơn so với chiều dài; ở đây phải cao đủ trùm ống khí và khối trích khí.
- Trống đạn quay trục dọc súng như ảnh vẽ (trống thật quay trục ngang).
- Báng gỗ 506 tam giác, dưới mức 1.000 của phụ kiện: dáng báng ít chỗ gãy, chi tiết vân in từ bản nét.
- Ảnh so bày đủ món nên thân có cả đế ray (có kính ray trên trong bộ bày).
"""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='AK-47: súng trường thân thép dập'
DAI=8.3
LOP='truong'
VAT_LIEU_RIENG={'R_thep':dict(ten='Stamped Steel',kieu='thep',mau='66686E'),
                'R_bakelit':dict(ten='Red Bakelite',kieu='nhua',mau='A8603E'),
                'R_go':dict(ten='AK Birch',kieu='go',mau='774528',mau2='84502F'),'R_go2':dict(ten='AK Birch Dark',kieu='go',mau='5E321C',mau2='683820'),
                'R_go3':dict(ten='AK Birch Light',kieu='go',mau='8A5634',mau2='94603A'),
                'R_nhua':dict(ten='AK Polymer',kieu='nhua',mau='3E4246'),
                'R_kinh':dict(ten='PSO Lens',kieu='trong',mau='0C2430',mo=.95),   # mặt kính in cùng vỏ (công cụ in bỏ qua chất K của món riêng)
                'R_cao_su':dict(ten='Scope Rubber',kieu='nhua',mau='1E1F20'),
                'R_dong':dict(ten='Cartridge Brass',kieu='thep',mau='B89A62')}
ZK=.30            # trục ống trích khí
X_OP=3.12         # mặt trước đai giữ ốp sau = gốc ốp
X_DAI=4.30        # mặt sau đai giữ ốp trước
X_NONG=6.29       # miệng nòng
W=.16             # nửa bề ngang thân máy
X_BANG=1.90       # giữa giếng băng đạn
KHOP=dict(dan=dict(sau=.175,rong=(.345,.125)),            # giếng băng: miệng dưới thân 0,69 x 0,25, trần ở z = -0,08 (băng chạm trần, lấn 0,4 mm)
          bang=dict(sau=.195,rong=(.36,.2)),              # báng tì vào mặt sau thân; chuôi bậc của báng cắm vào khối đuôi đặc, sâu 19 mm
          op=dict(sau=.0,rong=(.22,.22)),
          hong=dict(sau=.03,rong=(.12,.5)))
CHO_THEM={'op':'Mount_Handguard','hong':'Mount_SideRail'}
RAY_HONG=(1.15,W+.03,.08)                                  # giữa mặt ngoài ray hông
DIEM={'Mount_Optic':(1.1,0,.445),
      'Mount_Muzzle':(X_NONG,0,0),
      'Mount_Mag':(X_BANG,0,-.25),
      'Mount_Stock':(0,0,.08),
      'Mount_Handguard':((X_OP,0,0),(1,0,0),(0,0,1)),
      'Mount_SideRail':(RAY_HONG,(0,1,0),(0,0,1)),
      'Grip':(.35,0,-.6),'SupportHand':(3.8,0,-.15),'MuzzlePoint':(X_NONG,0,0),'EjectPoint':(1.85,-.17,.1),'AimPoint':(.3,0,.5)}
TRUC_MON={'Mount_Handguard':((1,0,0),(0,0,1)),'Mount_SideRail':((0,1,0),(0,0,1))}   # hai món này dựng theo trục súng: chỉ dời, không xoay
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','lang_tru','hai_nac'],
              dau=['tron','ruoi_bu','giam_thanh','chup_lua','ham_giat'],dan=['thep','bakelit','trong'],bang=['go','gap','ong'],
              op=['nhua','go','ray'],hong=['pso'])          # ốp nhựa đứng đầu để công cụ in thấy cả tay cầm nhựa đen
MAC_DINH=dict(dau='tron',dan='thep',bang='go',op='go')
KINH_CAO=False
KIEM_KHOP_CHO={'hong_pso':'kính kẹp hông: chân kẹp ôm ray hông, ống kính vắt qua trên nắp che bụi; phần nằm sau mặt ray không cắm vào thân (đo khe hở riêng: đáy ống cách nắp từ 9 mm)',
               **{(f'kinh_{k}','hong_pso'):'kính ray trên và kính PSO cùng kẹp ray hông, không lắp chung; game cấm cặp này' for k in LAP_DUOC['kinh']}}

# ---------------- một bộ số đo, hai bản dựng (chép từ kar98k.py) ----------------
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
def _dinh(B,x,z,y,r=.022):
    """Đinh tán dập trên hông: mũ tròn thấp, mọc ra từ mặt hông y."""
    q=1 if y>0 else -1;bd=[(0,r),(.008,r*.8),(.013,r*.35)] if B.net else [(0,r),(.012,r*.5)]
    return B.tien(sorted([(y+q*(t-.004),rr) for t,rr in bd]),(x,0,z),'y',8)
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
def _quanh(f,ten): return lambda: f(Nhe(_goc(ten)))
def _n(f,ten=None): return lambda: f(Net(_goc(ten) if ten else (0,0,0)))

def dai_truoc(B):
    """Đai giữ ốp trước (chỉ có khi không lắp ốp: ốp nào cũng có vành thép đầu thay đai): hai vòng ôm nòng và ống khí, nối bằng vách."""
    k=B.gop(B.tien([(X_DAI,.115),(X_DAI+.015,.135),(X_DAI+.1,.135),(X_DAI+.115,.115)],n=10),B.tien([(X_DAI,.105),(X_DAI+.015,.125),(X_DAI+.1,.125),(X_DAI+.115,.105)],(0,0,ZK),n=10))
    k=B.gop(k,B.hop(X_DAI+.01,X_DAI+.105,-.07,.07,0,ZK))
    if B.net:
        for y1,y2 in((-.082,-.07),(.07,.082)): k=B.gop(k,B.tien([(y1,.016),(y2,.016)],(X_DAI+.06,0,-.03),'y',6))
    B.ra('dai_truoc','R_thep',k,.004,4000)
def _dai(P,d):
    """Dải dày 2d chạy theo đường P (x,z): trả đa giác kín (mép một bên rồi mép kia ngược lại)."""
    A=[];C=[]
    for i,(x,z) in enumerate(P):
        a=P[max(i-1,0)];b=P[min(i+1,len(P)-1)];tx,tz=b[0]-a[0],b[1]-a[1];l=math.hypot(tx,tz);nx,nz=-tz/l,tx/l
        A.append((x+nx*d,z+nz*d));C.append((x-nx*d,z-nz*d))
    return A+C[::-1]
def _chuoi(B,x2=.19,w=.1,zt=.07,zb=-.21):
    """Chuôi bậc cắm vào khối đuôi thân máy: ba bậc trên thấp dần về trước, lỗ bu lông ở mặt trước (thấy khi tháo)."""
    k=B.hop(-.02,.06,-w,w,zb,zt,.006)
    k=B.gop(k,B.hop(-.02,.12,-w,w,zb,zt-.06,.006),B.hop(-.02,x2,-w,w,zb,zt-.12,.006))
    return B.tru(k,B.tien([(x2-.06,.028),(x2+.05,.028)],(0,0,(zb+zt-.12)/2),n=8))
def _vo_op(B,x0,x1):
    """Ốp ôm liền thành ống bầu (một vỏ, khe ngang giữa nửa trên và nửa dưới): nửa dưới có đuôi hẹp, bụng phình và mặt vát chéo; nửa trên ôm ống khí. Rỗng suốt."""
    L=x1-x0
    def s(zt,zb,w,zm): return [(-w*.62,zb),(w*.62,zb),(w,zb+.07),(w,zm),(w*.8,zm+.012),(w*.78,zt-.08),(w*.45,zt),(-w*.45,zt),(-w*.78,zt-.08),(-w*.8,zm+.012),(-w,zm),(-w,zb+.07)]
    T=[(x0,s(.28,-.12,.16,.12)),(x0+.16,s(.3,-.12,.165,.12)),(x0+.26,s(.43,-.18,.185,.15)),(x1-.12,s(.43,-.19,.19,.15)),(x1-.03,s(.42,-.17,.185,.15)),(x1,s(.41,-.15,.18,.15))]
    k=B.loft(T)
    lg=[(-.12,-.12),(.12,-.12),(.14,-.06),(.14,.15),(.118,.2),(.112,.3),(.11,.36),(.07,.405),(-.07,.405),(-.11,.36),(-.112,.3),(-.118,.2),(-.14,.15),(-.14,-.06)]
    k=B.tru(k,B.dun(lg,x0-.1,x1+.1,'x'))                                                                            # lòng ôm nòng và ống khí
    if B.net:
        for q in(-1,1): _khe(k,X.hop(x0+.27,x1+.01,q*.15,q*.3,.146,.152,.001))                                     # đường nối nửa trên, nửa dưới
    k=B.tru(k,B.hop(x1-.1,x1+.1,-.3,.3,.143,.163))                                                                  # khe hở ở đầu ốp
    return k
def _vanh(B,x0,x1,x,dx):
    def s(zt,zb,w,zm): return [(-w*.62,zb),(w*.62,zb),(w,zb+.07),(w,zm),(w*.8,zm+.012),(w*.78,zt-.08),(w*.45,zt),(-w*.45,zt),(-w*.78,zt-.08),(-w*.8,zm+.012),(-w,zm),(-w,zb+.07)]
    v=B.loft([(x,s(.427,-.177,.194,.15)),(x+dx,s(.427,-.177,.194,.15))])
    return B.tru(v,B.dun([(-.13,-.13),(.13,-.13),(.15,.15),(.13,.39),(-.13,.39),(-.15,.15)],x0-.1,x1+.1,'x'))
def _ray_op(x1,x2,z,b=.1,buoc=.2):
    """Ray trang trí trên ốp (không phải chỗ gắn kính): thanh đế, răng thưa hơn ray chuẩn cho nhẹ lưới."""
    r=.05;s=[(-r,z),(r,z),(r,z-.012),(r*.7,z-.03),(r*.7,z-.05),(-r*.7,z-.05),(-r*.7,z-.03),(-r,z-.012)]
    than([(x1,s),(x2,s)],'A');n=int((x2-x1)/buoc)
    for i in range(n): hop(x1+(x2-x1-n*buoc)/2+buoc*(i+.5),z+.012,b,.024,2*r,'A',0,0)
VO_DAN=dict(R0=1.9,th0=0,s1=1.45)
def _cung(s,t,W_=.678,R=1.9,th0=0):
    """Điểm trên băng cong đều: s dọc đường giữa từ miệng giếng (z = -0,25) xuống, t từ 0 (mép sau) tới 1 (mép trước)."""
    if s<=0: return (X_BANG-W_/2+t*W_,-.25-s)
    th=th0+s/R;x=X_BANG+R*(math.cos(th0)-math.cos(th));z=-.25-R*(math.sin(th)-math.sin(th0))
    w=W_*(1+.04*s);return (x+(t-.5)*w*math.cos(th),z+(t-.5)*w*math.sin(th))
# ---------------- thân súng ----------------
def _mc(zt,zb,w=W,c=.035,ct=.0):
    """Mặt cắt thân máy dập (y,z): hông đứng, góc dưới vát c, góc trên vát ct."""
    return [(-w+c,zb),(w-c,zb),(w,zb+c),(w,zt-ct),(w-ct,zt),(-w+ct,zt),(-w,zt-ct),(-w,zb+c)]
def than_may(B,co):
    """Thân máy thép dập: vỏ rỗng, giếng băng và cửa thoát vỏ khoét thật, khối đuôi đặc nhận chuôi báng, ray hông trái, vòng cò mảnh."""
    s=_mc(.2,-.25,c=.03,ct=.012);k=B.loft([(0,s),(2.97,s)])
    k=B.tru(k,B.hop(.2,2.58,-W+.014,W-.014,-.205,.3))                                                              # lòng thân (vỏ dập dày 1,4 mm)
    k=B.gop(k,B.hop(.2,.62,-W+.01,W-.01,-.25,-.15))                                                                 # chân bộ cò
    rg=KHOP['dan']['rong'];k=B.gop(k,B.hop(X_BANG-rg[0]-.03,X_BANG+rg[0]+.03,-W+.01,W-.01,-.08,-.04))                 # trần giếng băng (gờ dẫn đạn)
    k=B.tru(k,B.hop(X_BANG-rg[0],X_BANG+rg[0],-rg[1],rg[1],-.4,-.08))                                               # giếng băng đạn
    k=B.tru(k,B.hop(1.46,2.18,-.3,-W+.006,.0,.25))                                                                  # cửa thoát vỏ bên phải
    k=B.tru(k,B.dun(H.cham([(1.47,.25),(1.47,.12),(1.53,.08),(2.12,.08),(2.18,.12),(2.18,.25)],0),-.3,-W+.006))
    k=B.tru(k,B.hop(2.2,2.62,-.3,-W+.006,.115,.15))                                                                 # rãnh tay kéo về trước
    for q in(-1,1): k=B.tru(k,B.dun(H.cham([(1.76,-.155),(2.04,-.155),(2.04,-.1),(1.76,-.1)],.026),q*(W-.012),q*.3))   # vết lõm dập trên hốc băng
    k=B.gop(k,B.dun([(.08,.145),(.82,.145),(.86,.165),(.86,.18),(.08,.18)],-W-.012,-W+.01,vat=.004))               # gờ dọc trên hông phải, nửa sau
    k=B.gop(k,B.dun([(.62,.02),(1.68,.02),(1.68,.14),(.62,.14)],W-.01,W+.03,vat=.008))                             # ray hông trái (đuôi én)
    k=B.gop(k,B.dun([(.62,.135),(1.68,.135),(1.68,.16),(.62,.16)],W-.01,W+.014))                              # mép trên đuôi én
    kh=B.tru(B.dun(H.cham([(.04,-.13),(.3,-.13),(.3,-.03),(.04,-.03)],.03),W-.01,W+.05,vat=.006),B.dun([(.1,-.11),(.24,-.11),(.24,-.065),(.1,-.065)],0,.3))
    k=B.gop(k,kh)                                                                                                   # khoen dây đeo sau, hông trái
    # vòng cò: dải thép uốn mảnh, bắt dưới thân, cong về sau
    ngoai=[(.7,-.24),(.7,-.5),(.73,-.575),(.8,-.615),(1.28,-.585),(1.36,-.52),(1.38,-.44),(1.38,-.24)];trong=[(.735,-.24),(.735,-.5),(.76,-.555),(.81,-.58),(1.27,-.553),(1.33,-.505),(1.345,-.44),(1.345,-.24)]
    k=B.gop(k,B.tru(B.dun(ngoai,-.035,.035,vat=.008),B.dun(trong,-.1,.1)))
    k=B.tru(k,B.hop(.86,.96,-.04,.04,-.3,-.2))                                                                      # khe cò
    for x,z in((.95,-.1),(.6,-.1),(1.28,-.03)): k=B.gop(k,B.tien([(-W-.012,.024),(W+.012,.024)],(x,0,z),'y',8))      # chốt búa, chốt cò, chốt lẫy
    k=B.gop(k,B.tru(B.hop(X_BANG-rg[0]-.03,X_BANG+rg[0]+.02,-W-.006,W+.006,-.27,-.2,.01),B.hop(X_BANG-rg[0],X_BANG+rg[0],-rg[1],rg[1],-.4,-.08)))   # gờ dập quanh miệng giếng
    if B.net:
        for q in(-1,1):
            _khe(k,X.hop(.2,.208,q*(W-.006),q*.3,-.24,.19,.001))                                                    # mép khối đuôi
            _khe(k,X.hop(2.6,2.608,q*(W-.006),q*.3,-.24,.19,.001))                                                  # mép khối trước
            _khe(k,X.hop(.9,1.45,q*(W-.006),q*.3,.135,.141,.001))                                                   # gân dập dọc trên
    B.ra('than_may','R_thep',k,.004,26000)
    d=None                                                                                                         # đinh tán: đuôi, quanh khối trước, hàng dưới
    for x,z in((.1,-.05),(.1,.1),(.42,-.06),(2.66,.06),(2.66,-.07),(2.84,.02),(2.84,-.1),(.95,-.18),(1.42,.05),(1.62,-.06),(2.2,-.06),(2.4,-.18),(.74,-.22),(1.34,-.22)):
        for q in(-1,1):
            o=_dinh(B,x,z,q*W);d=o if d is None else B.gop(d,o)
    B.ra('dinh','R_thep',d,.003,6000)
def nap(B):
    """Nắp che bụi: vòm tròn thấp, đuôi bo tròn ôm vào khối đuôi, ba gân dập ngang, nút lò xo thò sau đuôi."""
    def mc(zt,w,zb=.17,h=.1,n=8): zs=zt-h;return [(-w,zb)]+[(-w*math.cos(math.pi*i/n),zs+h*math.sin(math.pi*i/n)) for i in range(n+1)]+[(w,zb)]
    k=B.loft([(.015,mc(.245,.09,.18,.05)),(.05,mc(.28,.13,.17,.075)),(.12,mc(.308,.158,.17,.095)),(.2,mc(.315,.161)),(2.18,mc(.315,.161)),(2.26,mc(.305,.155))])
    k=B.tru(k,B.loft([(.2,mc(.3,.147,.16,.09)),(2.25,mc(.292,.143,.16,.088))]))
    for x in(.78,1.56,2.1): k=B.gop(k,B.loft([(x,mc(.322,.167,.2,.1)),(x+.045,mc(.322,.167,.2,.1))]))              # gân dập ngang
    B.ra('nap','R_thep',k,.004,12000)
    B.ra('nut_nap','R_thep',B.tien([(-.05,.03),(-.035,.034),(.05,.034)],(0,0,.245),'x',8),.003,800)
def khoa(B):
    """Bệ khóa nòng (thấy qua cửa thoát vỏ) và tay kéo bên phải."""
    k=B.hop(.62,2.56,-.1,.1,-.0,.19,.01)
    k=B.gop(k,B.tien([(2.56,.06),(2.95,.06)],(0,0,.2),'x',8))                                                       # cán piston vào ống trích khí
    k=B.gop(k,B.dun(H.cham([(2.12,.06),(2.3,.06),(2.3,.17),(2.14,.17)],{2:.03}),-.22,-.09,vat=.008))               # cổ tay kéo
    k=B.gop(k,B.dun(H.cham([(2.14,.07),(2.29,.07),(2.31,.13),(2.27,.18),(2.16,.18)],.015),-.27,-.2,vat=.01))       # núm tay kéo
    if B.net: _khe(k,X.hop(1.2,2.5,-.104,-.09,.09,.096,.001))
    B.ra('khoa_nong','P',k,.004,9000)
def an_toan(B):
    """Cần an toàn: tấm thép mỏng thuôn dài, trục tròn to ở đuôi, tai bấm gập ra ở mũi."""
    y1,y2=-W-.022,-W-.008
    k=B.dun(H.cham([(.44,.105),(.9,.096),(1.38,.088),(1.45,.078),(1.47,.045),(1.42,.035),(.9,.03),(.44,.012)],{0:.045,7:.045}),y1,y2,vat=.004)
    k=B.gop(k,B.tien([(-W-.036,.052),(-W-.03,.064),(-W-.004,.064)],(.47,0,.058),'y',12))                             # trục tròn to ở đuôi
    k=B.gop(k,B.dun(H.cham([(1.38,.03),(1.47,.04),(1.47,.095),(1.4,.088)],.01),-W-.055,y1+.003,vat=.004))           # tai bấm
    B.ra('can_an_toan','R_thep',k,.003,5000)
def co_(B):
    k=B.dun([(.86,-.22),(.95,-.22),(.95,-.3),(.935,-.38),(.965,-.47),(.94,-.505),(.885,-.44),(.875,-.3)],-.024,.024,vat=.006)
    B.ra('co','R_thep',k,.003,3000)
def lay_bang(B):
    k=B.dun([(1.395,-.22),(1.46,-.22),(1.47,-.32),(1.43,-.57),(1.37,-.63),(1.33,-.6),(1.395,-.32)],-.06,.06,vat=.01)
    if B.net:
        for i in range(4): _khe(k,X.hop(1.36,1.48,-.07,.07,-.56+i*.03,-.556+i*.03,.001))
    B.ra('lay_bang','R_thep',k,.003,3000)
def tay_cam(B,m):
    """Tay cầm (ảnh mẫu không vẽ; dáng theo súng thật): khối nghiêng, vít đáy; bản gỗ má trơn có ốc ngang, bản nhựa có gân dọc hai má."""
    P=[(.66,-.24),(.63,-.4),(.5,-.75),(.39,-1.05),(.32,-1.12),(.04,-1.12),(-.03,-1.06),(.05,-.82),(.17,-.5),(.27,-.24)]
    k=B.dun(H.cham(P,.03),-.135,.135,vat=.03)
    for q in((-1,1) if m!='R_go' else ()):
        for i in range(4): k=B.tru(k,B.dun([(.5+i*.035-.012,-.43),(.5+i*.035+.012,-.43),(.33+i*.035+.012,-.9),(.33+i*.035-.012,-.9)],*((.127,.3) if q>0 else (-.3,-.127))))
    k=B.tru(k,B.tien([(-1.2,.045),(-1.08,.045)],(.18,0,0),'z',8))
    if m=='R_go':                                                                                                  # tay cầm gỗ: ốc xuyên ngang hai má, có vân gỗ
        k=B.gop(k,B.tien([(-.15,.03),(.15,.03)],(.3,0,-.62),'y',8))
        _go(B,'tay_cam',k,hat=7);return
    B.ra('tay_cam',m,k,.004,9000)
def thuoc(B):
    """Khối thước ngắm trên khối trước: đế dốc, hốc lá thước, lá thước có tai khe ngắm, con trượt có hai nút hông, cần khóa ống khí đầu tròn."""
    k=B.dun([(2.24,.2),(2.24,.36),(2.4,.42),(2.62,.44),(2.7,.45),(2.92,.44),(2.97,.41),(2.97,.2)],-.13,.13,vat=.02)
    k=B.tru(k,B.hop(2.27,2.66,-.07,.07,.38,.6))                                                                     # hốc lá thước
    for q in(-1,1): k=B.gop(k,B.dun(H.cham([(2.68,.38),(2.86,.4),(2.86,.5),(2.74,.5)],{2:.03,3:.03}),q*.045,q*.11,vat=.008))   # hai tai che chốt lá
    B.ra('khoi_thuoc','R_thep',k,.004,8000)
    la=B.dun([(2.27,.38),(2.28,.46),(2.36,.505),(2.66,.475),(2.665,.43)],-.055,.055,vat=.008)
    for q in(-1,1): la=B.gop(la,B.hop(2.29,2.33,q*.02,q*.05,.48,.54,.004))                                         # tai khe ngắm
    la=B.gop(la,B.hop(2.42,2.52,-.08,.08,.47,.53,.01),B.tien([(-.12,.026),(.12,.026)],(2.47,0,.5),'y',8))              # con trượt, nút hai hông
    if B.net:
        for i in range(6): _khe(la,X.hop(2.55+i*.016,2.554+i*.016,-.07,-.04,.4,.52,.001))
    B.ra('la_thuoc','R_thep',la,.003,5000)
    c=B.gop(B.dun([(2.78,.2),(2.82,.36),(2.92,.34),(2.9,.2)],-.15,-.13,vat=.006),B.tien([(-.19,.055),(-.175,.06),(-.13,.06)],(2.86,0,ZK),'y',10))
    B.ra('can_khoa','R_thep',c,.003,3000)
def nong(B,co):
    k=B.tien([(2.95,.12),(3.14,.12),(3.16,.082),(4.75,.082),(4.76,.075),(6.12,.072),(6.13,.068),(X_NONG-.14,.068)],n=12)
    B.ra('nong','R_thep',k,.004,8000)
    k=B.gop(B.tien([(3.03,.11),(3.05,.135),(3.12,.135),(3.13,.11)],n=12),B.dun([(3.04,-.02),(3.1,-.02),(3.12,-.22),(3.06,-.24)],-.15,-.12,vat=.006))
    B.ra('dai_sau','R_thep',k,.003,2500)                                                                           # đai giữ ốp sau, cần khóa ốp bên phải
    # ống trích khí: vòng đuôi, nửa sau dày hơn có bậc, hai rãnh vòng và lỗ thoát khí trước đai
    k=B.tien([(2.95,.1),(2.97,.118),(3.06,.118),(3.08,.098),(3.8,.098),(3.84,.088),(4.62,.088)],(0,0,ZK),n=12)
    for x in(4.47,4.55): k=B.tru(k,B.tru(B.tien([(x,.12),(x+.02,.12)],(0,0,ZK),n=12),B.tien([(x-.1,.08),(x+.1,.08)],(0,0,ZK),n=12)))
    for x in(4.5,): k=B.tru(k,B.tien([(-.2,.018),(.2,.018)],(x+.012,0,ZK),'y',6))
    B.ra('ong_trich_khi','R_thep',k,.004,4000)
    # khối trích khí thon: buồng khí có vành, vai cong lõm xuống ống ôm nòng, tai giữ que thông
    k=B.tien([(4.6,.094),(4.62,.106),(4.66,.106),(4.67,.1),(4.92,.1),(4.94,.092)],(0,0,ZK),n=12)
    k=B.gop(k,B.dun([(4.74,0),(4.74,ZK-.02),(4.84,ZK+.05),(4.93,ZK+.06),(4.99,ZK+.02),(5.05,.215),(5.1,.16),(5.15,.122),(5.2,.1),(5.2,0)],-.058,.058,vat=.015))
    k=B.gop(k,B.tien([(4.74,.1),(4.76,.112),(5.2,.112),(5.22,.122),(5.29,.122),(5.3,.1)],n=12))
    k=B.gop(k,B.dun([(4.92,-.06),(4.92,-.17),(5.04,-.17),(5.06,-.06)],-.035,.035,vat=.01))
    k=B.tru(k,B.tien([(4.5,.075),(5.4,.075)],n=12))
    B.ra('khoi_khi','R_thep',k,.004,8000)
    B.ra('que_thong','R_thep',B.gop(B.tien([(4.64,.022),(5.98,.022)],(0,0,-.14),n=6),B.tien([(5.98,.03),(6.04,.03)],(0,0,-.14),n=6)),.003,1500)
    khop.co_nong(X_NONG,LOP,'R_thep')
def dau_ruoi(B,x0=5.88,x1=6.11):
    """Khối đầu ruồi: ống ôm nòng, tháp dốc sau đứng trước, hai tai che mỏng, lỗ tam giác xuyên ngang, cọc ngắm giữa hai tai, tai dưới."""
    k=B.tien([(x0-.04,.1),(x0-.03,.118),(x1-.01,.118),(x1,.1)],n=12)
    t=B.dun([(x0+.02,.08),(x0+.07,.3),(x0+.1,.42),(x0+.1,.52),(x0+.125,.545),(x1-.025,.545),(x1,.52),(x1,.08)],-.075,.075,vat=.012)
    t=B.tru(t,B.hop(x0,x1+.1,-.047,.047,.34,.7),B.dun([(x0+.1,.18),(x1-.03,.18),(x1-.03,.31)],-.2,.2))             # khe giữa hai tai, lỗ tam giác
    k=B.gop(k,t,B.dun([(x0+.13,.33),(x0+.135,.5),(x0+.165,.5),(x0+.17,.33)],-.013,.013,vat=.004))
    k=B.gop(k,B.dun([(x0,-.08),(x0+.03,-.17),(x1-.02,-.16),(x1,-.08)],-.035,.035,vat=.01))
    k=B.tru(k,B.tien([(x0-.1,.069),(x1+.1,.069)],n=12),B.tien([(x0-.1,.023),(x1+.1,.023)],(0,0,-.14),n=6))
    return k
def de_ray(B):
    """Đế ray: tấm kẹp ray hông trái, vắt lên thành thanh ray nằm sát trên nắp che bụi."""
    k=B.dun([(.7,-.02),(1.5,-.02),(1.5,.2),(1.42,.37),(.78,.37),(.7,.2)],W+.03,W+.08,vat=.01)
    k=B.tru(k,B.dun(H.cham([(.85,.06),(1.35,.06),(1.35,.25),(.85,.25)],.04),W,W+.2))                                 # ô khoét nhẹ
    k=B.gop(k,B.hop(.7,1.5,-.11,W+.08,.345,.375,.006))
    k=B.gop(k,B.tien([(W+.08,.05),(W+.11,.05)],(1.1,0,.03),'y',10))                                               # núm siết kẹp
    B.ra('chan_ray','R_thep',k,.004,6000)
def than_sung(co):
    B=Nhe()
    bo('than_may');than_may(B,co)
    bo('nap');nap(B)
    bo('khoa_nong');khoa(B)
    bo('can_an_toan');an_toan(B)
    bo('co');co_(B)
    bo('lay_bang');lay_bang(B)
    if co.get('op') in('nhua','ray'): bo('tay_cam_nhua');tay_cam(B,'R_nhua')                                   # ốp nhựa, ốp ray đi với tay cầm nhựa đen
    else: bo('tay_cam');tay_cam(B,'R_go')
    bo('thuoc_ngam');thuoc(B)
    bo('nong');nong(B,co)
    if 'op' not in co: bo('dai_truoc');dai_truoc(B)
    if co.get('dau')!='ruoi_bu': bo('dau_ruoi');B.ra('dau_ruoi','R_thep',dau_ruoi(B),.004,6000)
    if 'kinh' in co or not co: bo('de_ray');de_ray(B);khop.ray(.72,1.48,DIEM['Mount_Optic'][2],'R_thep')
# ---------------- kính PSO chân kẹp hông (dùng chung với SVD, RPK) ----------------
def kinh_pso(B,truc=(-.25,-.17,.52)):
    """Kính PSO dựng quanh gốc = giữa mặt ngoài ray hông, +Y hướng ra ngoài súng, +X về đầu nòng, +Z lên.
    truc: tâm trục kính so với gốc (tâm kính ở giữa chiều dài). Dài 250 mm như ảnh mẫu so với súng; dáng theo ảnh:
    loa thị kính to có vòng cao su, ống sau mảnh, hộp núm giữa (núm cao trên, núm ngang bên phải, nắp pin bên trái), ống trước, loa vật kính.
    Chân: tấm kẹp đứng ôm ray hông có ô khoét và cần khóa, kệ ngang vươn vào giữa súng, hai chân đứng ôm ống."""
    dx,dy,dz=truc;c=(0,dy,dz)
    k=B.tien([(dx-1.13,.2),(dx-1.11,.235),(dx-.9,.235),(dx-.86,.2),(dx-.8,.165),(dx-.32,.165),(dx-.3,.175),(dx+.3,.175),(dx+.32,.19),
              (dx+.9,.19),(dx+.95,.205),(dx+1.25,.235)],c,n=12)
    k=B.tru(k,B.tien([(dx+1.18,.205),(dx+1.3,.205)],c,n=12),B.tien([(dx-1.2,.15),(dx-1.08,.15)],c,n=12))                 # loa che nắng, lòng thị kính
    k=B.gop(k,B.dun(H.cham([(dx-.3,dz-.06),(dx+.3,dz-.06),(dx+.3,dz+.2),(dx-.3,dz+.2)],{2:.06,3:.06}),dy-.18,dy+.18,vat=.02))   # hộp núm
    k=B.gop(k,B.tien([(dz+.19,.13),(dz+.31,.13),(dz+.33,.11)],(dx,dy,0),'z',12))                                       # núm chỉnh cao
    k=B.gop(k,B.tien([(dy-.27,.13),(dy-.25,.15),(dy-.17,.15)],(dx+.04,0,dz+.03),'y',12))                                 # núm chỉnh ngang bên phải
    k=B.gop(k,B.tien([(dy+.17,.08),(dy+.24,.08),(dy+.25,.07)],(dx-.14,0,dz+.02),'y',10))                                 # nắp pin đèn lưới bên trái
    if B.net:
        for z in(dz+.25,dz+.28): _khe(k,X.tien([(z,.134),(z+.004,.134)],(dx,dy,0),'z',.001))
        for yy in(dy-.24,dy-.21): _khe(k,X.tien([(yy,.154),(yy+.004,.154)],(dx+.04,0,dz+.03),'y',.001))
    B.ra('vo_kinh','O',k,.004,16000)
    B.ra('mat_kinh','R_kinh',B.tien([(dx+1.17,.2),(dx+1.19,.2)],c,n=12),.003,600)
    B.ra('thi_kinh','R_kinh',B.tien([(dx-1.1,.15),(dx-1.08,.15)],c,n=12),.003,600)
    B.ra('cao_su','R_cao_su',B.tru(B.tien([(dx-1.25,.215),(dx-1.22,.245),(dx-1.12,.245),(dx-1.1,.23)],c,n=12),B.tien([(dx-1.3,.17),(dx-1.05,.17)],c,n=12)),.003,1500)
    # chân kẹp: tấm đứng ôm ray hông (ô khoét, cần khóa), kệ ngang vào giữa súng, hai chân đứng có vòng ôm ống
    m=B.dun(H.cham([(-.4,-.13),(.4,-.13),(.42,.33),(-.42,.33)],.03),-.004,.06,vat=.012)
    m=B.tru(m,B.dun(H.cham([(-.28,.08),(.2,.08),(.2,.22),(-.28,.22)],.03),-.2,.2))                                    # ô khoét ngoài
    m=B.tru(m,B.hop(-.3,.3,-.1,.0,-.065,.065))                                                                        # rãnh ngàm ôm ray
    m=B.gop(m,B.hop(-.405,.405,dy-.12,.055,.27,.325,.015))                                                                  # kệ ngang
    for a in(-.3,.3):
        m=B.gop(m,B.dun(H.cham([(dx+a-.075,.3),(dx+a+.075,.3),(dx+a+.06,dz-.185),(dx+a-.06,dz-.185)],.02),dy-.1,dy+.1,vat=.015))                                              # chân đứng
        m=B.gop(m,B.tru(B.tien([(dx+a-.07,.21),(dx+a+.07,.21)],c,n=12),B.tien([(dx+a-.1,.17),(dx+a+.1,.17)],c,n=12)))   # vòng ôm ống
    if B.net: _khe(m,X.hop(-.5,.5,.03,.034,-.14,.18,.001))
    B.ra('chan_kep','S',m,.004,12000)
    l=B.gop(B.dun(H.cham([(-.1,-.03),(.4,-.06),(.42,.0),(-.1,.03)],.02),.07,.11,vat=.008),B.tien([(.07,.05),(.14,.05)],(.3,0,-.02),'y',10))
    B.ra('can_khoa','S',l,.003,3000)
    B.ra('num_siet','S',B.tien([(.07,.04),(.16,.05),(.18,.045)],(-.42,0,.05),'y',8),.003,1500)
def pso(truc=(-.25,-.17,.52),net=False,goc=(0,0,0)):
    """Điểm gọi cho luồng khác: PK['hong']={'pso':lambda:ak_47.pso(truc)}; NET['hong_pso']=lambda:ak_47.pso(truc,True)."""
    kinh_pso(Net(goc) if net else Nhe(goc),truc)
# ---------------- món riêng: số đo theo tọa độ súng, gốc món = điểm gắn ----------------
def _sc(zt,zb,w,ct=.03,cb=.03,ft=.8,fb=.8): return [(-w*fb,zb),(w*fb,zb),(w,zb+cb),(w,zt-ct),(w*ft,zt),(-w*ft,zt),(-w,zt-ct),(-w,zb+cb)]
VAN_GO=((None,'R_go'),((5,(.7,3,14),1.4),'R_go2'),((17,(.6,3,15),2.0),'R_go3'))
def _dom(hat,tl,nguong):
    import numpy as np
    g=np.random.default_rng(hat);Wv=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
    def f(x,y,z):
        v=0
        for w,p in Wv: v=v+np.sin(X.F(w[0])*x+X.F(w[1])*y+X.F(w[2])*z+X.F(p))
        return X.F(nguong)-v
    return f
def _lop_mau(B,ten,k,LOP_,hat=0):
    """Vân gỗ: mỗi màu một lớp vỏ, ngoài mảng của nó thì chìm dần dưới lớp trước (cách của kar98k.py)."""
    import numpy as np
    n=len(LOP_)
    for i,(d,ch) in enumerate(LOP_):
        t=X.F(.002*(n-1-i));f=_dom(d[0]+hat,*d[1:]) if d else None
        q=X.S((lambda x,y,z,t=t,f=f:k.f(x,y,z)+t+np.clip(X.F(.02)*f(x,y,z),0,X.F(.012))) if f else (lambda x,y,z,t=t:k.f(x,y,z)+t),k.lo,k.hi)
        B.ra(ten+str(i),ch,q,.0075,90000)
def _go(B,ten,k,hat=0):
    if B.net: _lop_mau(B,ten,k,VAN_GO,hat)
    else: B.ra(ten,'R_go',k)
def _ho_chuoi(B):
    """Hốc ôm chuôi thép của thân (rộng hơn chuôi 1 mm mỗi phía)."""
    return B.hop(-.31,.1,-.07,.07,-.21,-.03)
def bang_go(B):
    """Báng gỗ: gáy cao thẳng, sống báng phẳng rồi vát chéo xuống cổ, má dưới cong lõm, hông phồng giữa thành hai mặt vát, đế thép hai vít, khoen dây đeo, chuôi bậc."""
    def g(zt,zb,w,ct,ft,lech=0):
        zm=zb+(zt-zb)*(.55+lech);cb=.04
        return [(-w*.85,zb),(w*.85,zb),(w*.95,zb+cb),(w,zm),(w*.94,zt-ct),(w*ft,zt),(-w*ft,zt),(-w*.94,zt-ct),(-w,zm),(-w*.95,zb+cb)]
    T=[(-1.93,g(.1,-.69,.2,.04,.82)),(-1.82,g(.13,-.69,.21,.05,.8)),(-1.55,g(.14,-.645,.205,.06,.76)),(-1.3,g(.14,-.6,.2,.065,.72)),(-1.05,g(.14,-.55,.192,.07,.66,.05)),
       (-.82,g(.14,-.5,.185,.075,.6,.08)),(-.71,g(.11,-.46,.172,.07,.58,.08)),(-.6,g(.07,-.42,.16,.06,.6,.05)),(-.42,g(.05,-.33,.145,.04,.75)),
       (-.2,g(.06,-.27,.14,.035,.8)),(.004,g(.09,-.25,.145,.03,.8))]
    k=B.gop(B.loft(T),_chuoi(B))
    k=B.tru(k,B.tien([(-.7,.06),(.0,.06)],(-1.0,0,-.15),'x',8))                                                      # lòng chứa bộ vệ sinh (thấy ở đế)
    _go(B,'go',k)
    s=_sc(.1,-.69,.21,.04,.04,.82,.85);s2=[(y*1.04,z+(.01 if z>0 else -.01)) for y,z in s]
    d=B.loft([(-1.99,s2),(-1.93,s2)]);d=B.tru(d,B.tien([(-2.1,.05),(-1.9,.05)],(0,0,-.15),'x',8))
    for z in(-.0,-.55): d=B.gop(d,B.tien([(-2.0,.022),(-1.98,.026),(-1.97,.026)],(0,0,z),'x',8))                      # hai vít đế
    if B.net: _khe(d,X.tien([(-2.0,.07),(-1.98,.07)],(0,0,-.15),'x',.001))
    B.ra('de_bang','R_thep',d,.004,4000)
    kh=B.gop(B.tru(B.dun(_dai([(-1.62,-.61),(-1.6,-.72),(-1.5,-.74),(-1.44,-.72),(-1.43,-.61)],.012),-.02,.02),B.hop(-2,0,-.1,.1,-.6,0)),
             B.hop(-1.65,-1.4,-.03,.03,-.62,-.58,.004))                                                            # khoen dây đeo dưới gáy
    B.ra('khoen','R_thep',kh,.003,1500)
def bang_gap(B):
    """Báng gập: khối bản lề có chốt tròn to, hai thanh dập song song có rãnh và đinh, đế vai chữ U cong có tai trên."""
    k=B.dun(H.cham([(-.34,.27),(.004,.27),(.004,-.2),(-.3,-.2),(-.34,-.14)],.03),-.12,.12,vat=.02)
    k=B.gop(k,_chuoi(B,w=.09))
    k=B.gop(k,B.tien([(-.17,.085),(-.15,.1),(-.112,.1)],(-.17,0,.03),'y',12),B.tien([(-.2,.04),(-.17,.05)],(-.17,0,.03),'y',8))   # chốt gập bên phải
    k=B.tru(k,B.hop(-.1,-.02,-.2,.2,-.04,.18))
    for z1,z2,ex in((.14,.24,0),(-.13,-.04,0)):                                                                       # thanh trên, thanh dưới
        t=B.dun([(-.33,z1),(-2.0,z1-.05),(-2.0,z2-.05),(-.33,z2)],-.05,.05,vat=.01)
        for q in(-1,1): t=B.tru(t,B.dun(H.cham([(-1.7,z1+.02-.04),(-.65,z1+.02-.01),(-.65,z2-.02-.01),(-1.7,z2-.02-.04)],.02),q*.038,q*.2))   # rãnh dập dọc
        k=B.gop(k,t)
    for x in(-.5,-1.86):
        for z in(.19,-.085): k=B.gop(k,B.tien([(-.065,.018),(.065,.018)],(x,0,z-(-x-.33)*.03),'y',6))               # đinh tán qua thanh
    vai=_dai([(-1.98,.16),(-2.0,-.06),(-2.04,-.33),(-2.1,-.51),(-2.18,-.58),(-2.26,-.55),(-2.3,-.41),(-2.3,-.11),(-2.28,.13),(-2.25,.29)],.03)
    k=B.gop(k,B.dun(vai,-.065,.065,vat=.012),B.dun(_dai([(-1.97,.18),(-2.24,.26)],.033),-.047,.047,vat=.01))             # đế vai chữ U, thanh nối tai trên
    if B.net: _khe(k,X.hop(-.26,-.24,-.13,.13,-.14,.26,.001))
    B.ra('bang_gap','R_thep',k,.004,14000)
def bang_ong(B):
    """Báng rút: ống đệm tròn có vành đầu, thân báng má tròn có hai rãnh dài, khung tam giác khoét dưới, cần gạt, đệm vai cao su."""
    z=.02
    k=B.tien([(-1.9,.128),(-.14,.128),(-.13,.158),(-.02,.158),(-.01,.14),(.1,.12)],(0,0,z),n=12)                       # ống đệm, vành đầu, phần cắm
    k=B.tru(k,B.tien([(-.25,.09),(.2,.09)],(0,0,z),n=12))                                                             # lòng ống (thấy ở đầu khi tháo)
    if B.net:
        for x in(-.09,-.05): _khe(k,X.hop(x,x+.006,-.2,.2,-.2,.2,.001))                                          # khía vành
    B.ra('ong_dem','R_thep',k,.004,8000)
    T=[(-2.3,_sc(.27,-.15,.18,.08,.04,.62,.8)),(-1.7,_sc(.25,-.13,.18,.08,.04,.62,.8)),(-1.15,_sc(.21,-.08,.165,.07,.04,.62,.8)),(-1.0,_sc(.19,-.06,.15,.06,.04,.62,.8))]
    n=B.loft(T);n=B.tru(n,B.tien([(-2.0,.133),(-.9,.133)],(0,0,z),n=12))
    for x1,x2 in((-2.15,-1.85),(-1.6,-1.25)):
        for q in(-1,1): n=B.tru(n,B.dun(H.cham([(x1,.1),(x2,.1),(x2,.16),(x1,.16)],.025),q*.16,q*.3))                   # hai rãnh dài hai má
    tg=B.dun([(-2.24,-.1),(-1.3,-.1),(-1.38,-.2),(-2.14,-.78),(-2.24,-.76)],-.09,.09,vat=.015)
    tg=B.tru(tg,B.dun(H.cham([(-2.12,-.2),(-1.55,-.2),(-2.1,-.6)],.03),-.2,.2),B.dun(H.cham([(-2.18,-.2),(-2.15,-.2),(-2.16,-.5)],.01),-.2,.2))
    n=B.gop(n,tg,B.dun(H.cham([(-1.3,-.07),(-1.12,-.07),(-1.14,-.13),(-1.32,-.15)],.02),-.06,.06,vat=.008))           # khung tam giác, cần gạt
    B.ra('than_bang','R_nhua',n,.004,12000)
    d=B.dun(H.cham([(-2.4,.3),(-2.28,.3),(-2.22,-.8),(-2.3,-.84),(-2.42,-.72)],{0:.06,1:.03,3:.03}),-.16,.16,vat=.02)
    if B.net:
        for i in range(10): _khe(d,X.hop(-2.45,-2.38,-.17,.17,-.7+i*.1,-.69+i*.1,.001))
    B.ra('dem_vai','R_cao_su',d,.004,4000)
def _u(zt,zb,w,wi,zi): return [(-w,zt),(-wi,zt),(-wi,zi),(wi,zi),(wi,zt),(w,zt),(w,zb+.04),(w-.04,zb),(-w+.04,zb),(-w,zb+.04)]
def _op(B,m,x0,x1,khe):
    """Ốp dưới chữ U ôm nòng, hõm cầm hai bên, ốp trên rỗng ôm ống khí, vành thép đầu ốp. x0..x1 theo tọa độ súng."""
    L=x1-x0
    k=B.loft([(x0,_u(.21,-.2,.2,.11,-.1)),(x0+.32*L,_u(.21,-.2,.2,.11,-.1)),(x0+.38*L,_u(.12,-.2,.19,.11,-.1)),(x1-.06,_u(.12,-.17,.18,.11,-.1))])
    for q in(-1,1): k=B.tru(k,B.dun(H.cham([(x0+.4*L,-.04),(x1-.2,-.04),(x1-.2,-.12),(x0+.46*L,-.12)],.03),*((.168,.3) if q>0 else (-.3,-.168))))
    for e in khe(L): k=B.tru(k,e)
    t=B.tien([(x0+.3*L,.15),(x0+.3*L+.05,.168),(x1-.1,.168),(x1-.06,.15)],(0,0,ZK),n=12)
    t=B.tru(t,B.tien([(x0,.1),(x1+.1,.1)],(0,0,ZK),n=12))
    return k,t
def op_go(B):
    """Ốp gỗ: vỏ ống bầu, hai khe thông hơi dài trên đường nối, vành thép đầu và đuôi nửa trên."""
    x0,x1=X_OP+.004,4.6;L=x1-x0
    k=_vo_op(B,x0,x1)
    for t in(.42,.72):
        for q in(-1,1): k=B.tru(k,B.dun(H.cham([(x0+t*L-.12,.125),(x0+t*L+.12,.125),(x0+t*L+.12,.178),(x0+t*L-.12,.178)],.025),q*.12,q*.3))
    _go(B,'op',k,3)
    B.ra('vanh','R_thep',B.gop(_vanh(B,x0,x1,x1-.06,.062),_vanh(B,x0,x1,x0+.26,.05)),.003,3000)
def op_nhua(B):
    """Ốp nhựa: cùng vỏ ống bầu, rãnh dọc nửa sau dưới, bốn rãnh đứng gần đầu, vành đầu."""
    x0,x1=X_OP+.004,4.6;L=x1-x0
    k=_vo_op(B,x0,x1)
    for q in(-1,1):
        for i in range(5): k=B.tru(k,B.dun([(x0+.02,.1-i*.05),(x0+.62*L,.1-i*.05),(x0+.62*L,.118-i*.05),(x0+.02,.118-i*.05)],*((.15,.3) if q>0 else (-.3,-.15))))
        for i in range(4): k=B.tru(k,B.dun(H.cham([(x1-.36+i*.06,-.1),(x1-.33+i*.06,-.1),(x1-.33+i*.06,.06),(x1-.36+i*.06,.06)],.01),*((.17,.3) if q>0 else (-.3,-.17))))
    B.ra('op','R_nhua',k,.004,10000)
    B.ra('vanh','R_thep',_vanh(B,x0,x1,x1-.06,.062),.003,2000)
def op_ray(B):
    """Ốp ray dài: ống hộp vát góc, rỗng suốt, trùm qua khối trích khí; tám lỗ tròn thủng mỗi hông; ray trên, dưới, hai hông thấp. Lắp ốp này thì thân bỏ đai trước."""
    x0,x1=X_OP+.004,X_OP+2.45;zc=.13;w=.21;h=.345
    k=B.dun(H.cham([(-w,zc-h),(w,zc-h),(w,zc+h),(-w,zc+h)],.08),x0,x1,'x',.012)
    k=B.tru(k,B.dun(H.cham([(-w+.035,zc-h+.035),(w-.035,zc-h+.035),(w-.035,zc+h-.035),(-w+.035,zc+h-.035)],.05),x0-.1,x1+.1,'x'))
    k=B.gop(k,B.tru(B.hop(x0,x0+.05,-w+.02,w-.02,zc-h+.02,.19),B.tien([(x0-.1,.078),(x0+.2,.078)],n=12)))          # vách sau ôm nòng
    for i in range(8): k=B.tru(k,B.tien([(-.3,.045),(.3,.045)],(x0+.3+i*.27,0,zc+.16),'y',8))                          # tám lỗ tròn mỗi hông
    B.ra('vo_ray','A',k,.004,12000)
    for a,d in((0,h),(180,h),(90,w),(-90,w)):
        zq=zc if a in(0,180) else zc-.1
        n0=len(PARTS[CUR[0]]);_ray_op(x0+.05,x1-.05,zq+d+.018)
        M=Matrix.Translation(-B.goc)@Matrix.Translation((0,0,zq))@Matrix.Rotation(math.radians(a),4,'X')@Matrix.Translation((0,0,-zq))
        for q in PARTS[CUR[0]][n0:]: q.data.transform(M)
def _bang_dan(B,m,thep):
    """Băng đạn cong đều 30 viên: phần cắm thẳng trong giếng, môi kẹp và viên đạn trên cùng, vấu trước, gờ lẫy sau, gân nổi dài (thép) hay đai trên và sống lưng (bakelit), đế loe."""
    rg=KHOP['dan']['rong'];w=rg[1]-.006;Wd=2*rg[0]-.012;ss=[-.15,0]+[VO_DAN['s1']*i/7 for i in range(1,8)]
    P=lambda t:[_cung(s,t,Wd) for s in ss]
    pts=[(X_BANG-Wd/2,-.11)]+P(0)[1:]+P(1)[::-1][:-1]+[(X_BANG+Wd/2,-.11)]
    k=B.dun(pts,-w,w,vat=.012)
    k=B.tru(k,B.hop(X_BANG-Wd/2+.05,X_BANG+Wd/2-.04,-w+.025,w-.025,-.17,0))                                     # lòng miệng băng
    for q in(-1,1): k=B.gop(k,B.dun([(X_BANG-Wd/2+.02,-.15),(X_BANG-Wd/2+.02,-.105),(X_BANG-Wd/2+.08,-.085),(X_BANG+.05,-.09),(X_BANG+.12,-.12),(X_BANG+.12,-.15)],*((w-.03,w) if q>0 else (-w,-w+.03)),vat=.004))   # môi kẹp
    k=B.gop(k,B.dun([(X_BANG+Wd/2-.04,-.11),(X_BANG+Wd/2+.0,-.11),(X_BANG+Wd/2+.0,-.2),(X_BANG+Wd/2-.04,-.2)],-.06,.06,vat=.006))   # vấu trước
    k=B.gop(k,B.dun([(X_BANG-Wd/2-.06,-.27),(X_BANG-Wd/2+.01,-.27),(X_BANG-Wd/2+.01,-.34),(X_BANG-Wd/2-.06,-.34)],-.1,.1,vat=.008))   # gờ cho lẫy giữ băng
    if thep:
        for t in(.24,.47,.7):
            g=[_cung(s,t-.025,Wd) for s in ss[2:-1]]+[_cung(s,t+.025,Wd) for s in ss[2:-1]][::-1]
            for q in(-1,1): k=B.gop(k,B.dun(g,*((w-.004,w+.012) if q>0 else (-w-.012,-w+.004)),vat=.004))           # gân nổi dài
    else:
        g=[_cung(s,0,Wd) for s in ss[1:-1]]+[_cung(s,.08,Wd) for s in ss[1:-1]][::-1]
        k=B.gop(k,B.dun(g,-w-.01,w+.01,vat=.006))                                                                  # sống lưng
        k=B.gop(k,B.dun([_cung(.02,-.02,Wd),_cung(.02,1.02,Wd),_cung(.16,1.02,Wd),_cung(.16,-.02,Wd)],-w-.012,w+.012,vat=.006))   # đai dày trên
    a,b=_cung(VO_DAN['s1'],-.05,Wd),_cung(VO_DAN['s1'],1.05,Wd);th=VO_DAN['th0']+VO_DAN['s1']/VO_DAN['R0']
    dx,dz=.08*math.sin(th),-.08*math.cos(th)
    d=B.dun([(a[0]+dx*.1,a[1]+dz*.1),(b[0]+dx*.1,b[1]+dz*.1),(b[0]+dx,b[1]+dz),(a[0]+dx,a[1]+dz)],-w-.015,w+.015,vat=.012)
    B.ra('than_bang',m,k,.004,10000);B.ra('de_bang','R_thep' if thep else m,d,.004,2000)
    B.ra('vien_dan','R_dong',B.tien([(X_BANG-.24,.04),(X_BANG+.02,.04),(X_BANG+.07,.03),(X_BANG+.16,.012)],(0,0,-.1155),n=8),.003,800)
def dan_thep(B): _bang_dan(B,'R_thep',True)
def dan_bakelit(B): _bang_dan(B,'R_bakelit',False)
def dan_trong(B):
    """Trống 75 viên: cổ hộp cao có môi kẹp và viên đạn, trống tròn có hai gờ vòng, mặt trước có vành tròn nổi và trục giữa, chốt khóa có khía."""
    rg=KHOP['dan']['rong'];w=rg[1]-.006;Wd=2*rg[0]-.012;zc,r=-.98,.5;xa,xb=1.6,2.24
    k=B.dun([(X_BANG-Wd/2,-.11),(X_BANG+Wd/2,-.11),(X_BANG+Wd/2,-.4),(xb-.02,-.56),(xa+.02,-.56),(X_BANG-Wd/2,-.4)],-w,w,vat=.012)
    k=B.tru(k,B.hop(X_BANG-Wd/2+.05,X_BANG+Wd/2-.04,-w+.025,w-.025,-.17,0))
    for q in(-1,1): k=B.gop(k,B.dun([(X_BANG-Wd/2+.02,-.15),(X_BANG-Wd/2+.02,-.105),(X_BANG-Wd/2+.08,-.085),(X_BANG+.05,-.09),(X_BANG+.12,-.12),(X_BANG+.12,-.15)],*((w-.03,w) if q>0 else (-w,-w+.03)),vat=.004))
    k=B.gop(k,B.dun([(X_BANG-Wd/2-.06,-.27),(X_BANG-Wd/2+.01,-.27),(X_BANG-Wd/2+.01,-.34),(X_BANG-Wd/2-.06,-.34)],-.1,.1,vat=.008))   # gờ cho lẫy giữ băng
    k=B.gop(k,B.tien([(xa,r-.04),(xa+.03,r),(xb-.03,r),(xb,r-.05),(xb+.01,.34),(xb+.03,.3),(xb+.03,.12)],(0,0,zc),n=16))
    for x in(1.8,2.02): k=B.gop(k,B.tien([(x,r+.012),(x+.04,r+.012)],(0,0,zc),n=16))                                 # hai gờ vòng
    k=B.gop(k,B.tien([(xb+.03,.08),(xb+.06,.06),(xb+.08,.03)],(0,0,zc),n=10))                                       # trục giữa
    k=B.gop(k,B.dun(H.cham([(xb-.12,zc+.42),(xb+.02,zc+.42),(xb+.02,zc+.58),(xb-.12,zc+.58)],.02),-w-.03,w+.03,vat=.008))   # chốt khóa
    if B.net:
        for i in range(3): _khe(k,X.hop(xb-.1+i*.035,xb-.096+i*.035,-w-.04,-w+.0,zc+.44,zc+.56,.001))
        _khe(k,X.tien([(xb+.03,.2),(xb+.035,.2)],(0,0,zc),'x',.001))
    B.ra('trong','R_nhua',k,.004,14000)
    B.ra('vien_dan','R_dong',B.tien([(X_BANG-.24,.04),(X_BANG+.02,.04),(X_BANG+.07,.03),(X_BANG+.16,.012)],(0,0,-.1155),n=8),.003,800)
def dau_tron():
    r=khop.CO_NONG[LOP][0];ong(-.1,0,r+.004,r-khop.LAN,'R_thep',10)                                  # ốc che ren, trùm cổ nòng
def dau_ruoi_bu(B):
    """Đầu nòng liền đầu ruồi: tháp đầu ruồi ngay trên cổ nòng, cổ thắt, bù giật xiên ở đầu."""
    r=khop.CO_NONG[LOP][0];x0=X_NONG-.105
    k=dau_ruoi(B,x0,x0+.23)
    k=B.gop(k,B.tien([(x0+.2,.115),(x0+.24,.1),(x0+.3,.1),(x0+.32,.12),(X_NONG+.42,.12)],n=12))
    k=B.tru(k,B.tien([(x0-.05,r-khop.LAN),(X_NONG+.01,r-khop.LAN)],n=12),B.tien([(X_NONG,.05),(X_NONG+.6,.05)],n=10))
    k=B.tru(k,B.hop(X_NONG+.2,X_NONG+.34,-.2,.2,.05,.2))                                                          # cửa bù giật mở lên
    B.ra('dau_ruoi_bu','R_thep',k,.004,8000)
PK=dict(bang=dict(go=_quanh(bang_go,'Mount_Stock'),gap=_quanh(bang_gap,'Mount_Stock'),ong=_quanh(bang_ong,'Mount_Stock')),
        op=dict(go=_quanh(op_go,'Mount_Handguard'),nhua=_quanh(op_nhua,'Mount_Handguard'),ray=_quanh(op_ray,'Mount_Handguard')),
        dan=dict(thep=_quanh(dan_thep,'Mount_Mag'),bakelit=_quanh(dan_bakelit,'Mount_Mag'),trong=_quanh(dan_trong,'Mount_Mag')),
        dau=dict(tron=dau_tron,ruoi_bu=_quanh(dau_ruoi_bu,'Mount_Muzzle')),
        hong=dict(pso=lambda:pso()))
def _net_than():
    B=Net();than_may(B,{})
NET={'than_may':_net_than,'nap':_n(nap),'khoa_nong':_n(khoa),'can_an_toan':_n(an_toan),'co':_n(co_),'lay_bang':_n(lay_bang),
     'tay_cam':lambda:tay_cam(Net(),'R_go'),'tay_cam_nhua':lambda:tay_cam(Net(),'R_nhua'),'thuoc_ngam':_n(thuoc),'nong':lambda:nong(Net(),{}),'dai_truoc':_n(dai_truoc),
     'dau_ruoi':lambda:Net().ra('dau_ruoi','R_thep',dau_ruoi(Net()),.004,6000),
     'bang_go':_n(bang_go,'Mount_Stock'),'bang_gap':_n(bang_gap,'Mount_Stock'),'bang_ong':_n(bang_ong,'Mount_Stock'),
     'op_go':_n(op_go,'Mount_Handguard'),'op_nhua':_n(op_nhua,'Mount_Handguard'),
     'dan_thep':_n(dan_thep,'Mount_Mag'),'dan_bakelit':_n(dan_bakelit,'Mount_Mag'),'dan_trong':_n(dan_trong,'Mount_Mag'),
     'dau_ruoi_bu':_n(dau_ruoi_bu,'Mount_Muzzle'),'hong_pso':lambda:pso(net=True)}
CAU_HINH={'mac_dinh':[],
          'pso':['hong_pso','dan_bakelit','dau_ruoi_bu'],
          'gap':['bang_gap','op_nhua','dan_thep','kinh_cham_do_ong','dau_ham_giat'],
          'hien_dai':['bang_ong','op_ray','dan_trong','kinh_holo','dau_giam_thanh']}
TEN_CAU_HINH={'mac_dinh':'Mặc định','pso':'Kính PSO','gap':'Báng gập, ốp nhựa','hien_dai':'Hiện đại'}
TEN_MON={'than_may':'Thân máy','nap':'Nắp che bụi','khoa_nong':'Bệ khóa nòng','can_an_toan':'Cần an toàn','co':'Cò','lay_bang':'Lẫy giữ băng',
         'tay_cam':'Tay cầm gỗ','tay_cam_nhua':'Tay cầm nhựa đen','thuoc_ngam':'Thước ngắm','nong':'Nòng và khối trích khí','dai_truoc':'Đai giữ ốp trước','dau_ruoi':'Đầu ruồi','de_ray':'Đế ray kẹp hông',
         'bang_go':'Báng gỗ','bang_gap':'Báng gập','bang_ong':'Báng ống','op_go':'Ốp gỗ','op_nhua':'Ốp nhựa','op_ray':'Ốp ray bốn mặt',
         'dan_thep':'Băng đạn thép','dan_bakelit':'Băng đạn bakelit','dan_trong':'Trống đạn','dau_tron':'Ốc che ren','dau_ruoi_bu':'Đầu nòng liền đầu ruồi',
         'hong_pso':'Kính PSO kẹp hông'}
BAY={'dau_ruoi_bu':((X_NONG+.42,0,0),(1239,373)),'bang_go':((0,-.16,.12),(297,147)),'bang_gap':((0,-.12,.24),(285,285)),'bang_ong':((0,0,.02),(234,425)),
     'op_go':((4.6,0,.12),(1043,205)),'op_nhua':((4.6,0,.12),(1011,250)),'op_ray':((X_OP+2.45,0,.13),(1020,335)),
     'dan_thep':((1.57,-.12,-.08),(286,515)),'dan_bakelit':((1.57,-.12,-.08),(377,540)),'dan_trong':((1.57,-.12,-.08),(504,565)),
     'hong_pso':((.9,.02,.6),(605,146)),'kinh_cham_do_ong':((1.1,0,.535),(465,180)),'kinh_holo':((1.1,0,.535),(745,228)),
     'dau_giam_thanh':((X_NONG,0,0),(1095,404)),'dau_ham_giat':((X_NONG,0,0),(1055,466))}
THAO={'nap':(0,0,.9),'khoa_nong':(-.2,0,1.55),'can_an_toan':(0,-.7,.3),'co':(0,0,-.75),'lay_bang':(.3,0,-.9),'tay_cam':(-.25,0,-1.0),'tay_cam_nhua':(-.25,0,-1.0),
      'thuoc_ngam':(0,0,.8),'dau_ruoi':(1.0,0,.3),'de_ray':(0,.6,.6),'bang':(-1.6,0,0),'op':(0,0,-.95),'dan':(.3,0,-1.4),'kinh':(0,0,1.4),'dau':(1.5,0,0),'hong':(0,.9,.6)}
MO={'khoa_nong':(-1.0,0,0),'nap':(-.3,0,.45),'dan':(.25,0,-.9)}
# Máy ảnh của ảnh mẫu: lệch 38 độ, chúc 15,2 độ. Mốc a: tâm miệng nòng; b: điểm trục nòng ở mặt sau thân máy.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=15.2,xa=100.0,nhin=(3.15,0,0),a=(X_NONG,0,0),b=(0,0,0),pa=(988.5,454.5),pb=(498,354),luoi=(-.2,6.4,-1.0,.6),
             den=((2.5,0,-.5),9.5),vung_than=(480,312,1000,480))
MOC=[((X_NONG,0,0),(988.5,454.5),'tâm miệng nòng'),((0,0,0),(498,354),'trục nòng ở mặt sau thân máy'),
     ((6.04,0,.54),(968.6,397.9),'đỉnh tai đầu ruồi'),((1.0,0,-.61),(573.8,426.9),'đáy vòng cò'),
     ((2.18,-.26,.13),(647.9,380.9),'núm tay kéo khóa nòng'),((1.47,-.2,.12),(597.1,369.5),'mũi cần an toàn'),((2.62,0,.5),(697.8,347.3),'đỉnh lá thước ngắm')]

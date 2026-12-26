"""AK-47 (tên làm việc; tên trong game đặt sau): súng trường thân thép dập, báng gỗ, băng đạn cong.
Lượt 3 (26/12/2026): dựng lại theo chuẩn khớp, kiểu mặt vát có in chi tiết. Mỗi bộ phận viết một lần với tham số B:
B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo để in chi tiết (in_chi_tiet.py). Hai lớp này chép từ kar98k.py.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/11-ak-47.png (1344 x 756). Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.

Nguồn số:
- Góc máy và dáng thân giữ từ lượt 1 (đã so bóng dáng); thân máy, nòng, khối trích khí, đầu ruồi dựng lại hình.
- Ảnh vẽ thân máy hơi xoay so với nòng (ảnh tạo bằng máy, không nhất quán): góc máy chọn ở giữa, thân giữ song song nòng như súng thật.
- Bề dày ngang (trục Y) ước theo súng thật; một ảnh ba phần tư không cho số đó.
- Ảnh mẫu không có tay cầm: tay cầm dựng theo súng thật (gỗ có vân như báng; nhựa đen khi lắp ốp nhựa hay ốp ray, để cả bộ cùng màu).
- Kính PSO: ảnh vẽ ngắn mập; cỡ theo kính thật (dài 375 mm, ống 30 mm), dáng theo ảnh.
- Mặt trái theo súng thật: ray kẹp hông, không cửa thoát vỏ, không tay kéo.

Chuẩn khớp của khẩu này:
- Mount_Stock ở tâm mặt sau thân máy, ổ báng khoét qua khối đuôi. Mount_Mag ở miệng giếng băng đạn dưới thân.
- Ốp lót tay thay được (chỗ gắn thêm 'op', Mount_Handguard ở mặt trước đai giữ ốp sau, ốp mọc ra +X tới đai giữ ốp trước).
- Kính có ray trên: AK thật không có ray trên, nên đế ray 'de_ray' kẹp ray hông bên trái, vắt qua nắp che bụi; chỉ dựng khi lắp kính
  (và ở thân trần, để kiem_khop.py có mặt khớp mà kiểm).
- Kính PSO kẹp thẳng ray hông (chỗ gắn thêm 'hong', Mount_SideRail ở giữa mặt ngoài ray hông, hướng ra +Y). SVD và RPK dùng lại:
  `import ak_47; PK['hong']={'pso':lambda:ak_47.pso((dx,dy,dz))}`, NET['hong_pso']=lambda:ak_47.pso((dx,dy,dz),net=True, goc=...).
  (dx,dy,dz) là tâm trục kính so với gốc chỗ gắn; gốc là giữa mặt ngoài ray hông, +Y hướng ra ngoài. Ray hông: cao 12 mm, nhô 4 mm; ngàm kính ôm 13 mm.
- Đầu nòng liền đầu ruồi ('dau_ruoi_bu'): khi lắp thì thân bỏ khối đầu ruồi gốc.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bóng dáng: thân máy trùng ảnh 78,8% (mốc 93%), cả khung thân và nòng 68,5%. Ảnh vẽ thân máy xoay chừng 4 độ so với nòng nên không trùng hết
  được khi giữ thân song song nòng; tay cầm không có trong ảnh; ốp ray ảnh vẽ dài hơn chỗ giữa hai đai.
- Ốp ray ngắn hơn ảnh: ốp nằm giữa hai đai giữ ốp như súng thật (ảnh vẽ phóng to món rời).
- Kính PSO dài theo kính thật nên to hơn ảnh nhiều; trong ảnh so, nó đè lên hai kính bên cạnh.
- Trống đạn quay trục dọc súng như ảnh vẽ (trống thật quay trục ngang).
- Thân súng (thân và nòng) 4.186 (cấu hình PSO, bỏ đầu ruồi) đến 4.774 tam giác; mặc định 4.542; chi tiết mảnh in từ bản nét.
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
                'R_cao_su':dict(ten='Scope Rubber',kieu='nhua',mau='1E1F20')}
ZK=.30            # trục ống trích khí
X_OP=3.12         # mặt trước đai giữ ốp sau = gốc ốp
X_DAI=4.30        # mặt sau đai giữ ốp trước
X_NONG=6.29       # miệng nòng
W=.16             # nửa bề ngang thân máy
X_BANG=1.90       # giữa giếng băng đạn
KHOP=dict(dan=dict(sau=.175,rong=(.345,.125)),            # giếng băng: miệng dưới thân 0,69 x 0,25, trần ở z = -0,08 (băng chạm trần, lấn 0,4 mm)
          bang=dict(sau=.01,rong=(.36,.2)),               # báng tì vào mặt sau thân, ôm chuôi thép thân thò ra sau (AK thật bắt vít qua chuôi)
          op=dict(sau=.0,rong=(.22,.22)),
          hong=dict(sau=.03,rong=(.12,.5)))
CHO_THEM={'op':'Mount_Handguard','hong':'Mount_SideRail'}
RAY_HONG=(1.15,W+.03,.08)                                  # giữa mặt ngoài ray hông
DIEM={'Mount_Optic':(1.1,0,.535),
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

# ---------------- thân súng ----------------
def _mc(zt,zb,w=W,c=.035,ct=.0):
    """Mặt cắt thân máy dập (y,z): hông đứng, góc dưới vát c, góc trên vát ct."""
    return [(-w+c,zb),(w-c,zb),(w,zb+c),(w,zt-ct),(w-ct,zt),(-w+ct,zt),(-w,zt-ct),(-w,zb+c)]
def than_may(B,co):
    """Thân máy thép dập: vỏ rỗng, giếng băng và cửa thoát vỏ khoét thật, khối đuôi có ổ báng, khối trước, ray hông trái, vòng cò."""
    k=B.loft([(0,_mc(.2,-.25,c=.03,ct=.012)),(2.6,_mc(.2,-.25,c=.03,ct=.012)),(2.74,_mc(.2,-.12,c=.03,ct=.012)),(2.97,_mc(.2,-.12,c=.03,ct=.012))])
    k=B.tru(k,B.hop(.2,2.58,-W+.014,W-.014,-.205,.3))                                                              # lòng thân (vỏ dập dày 1,4 mm)
    k=B.gop(k,B.hop(.2,.62,-W+.01,W-.01,-.25,-.15))                                                                 # chân bộ cò
    rg=KHOP['dan']['rong'];k=B.gop(k,B.hop(X_BANG-rg[0]-.03,X_BANG+rg[0]+.03,-W+.01,W-.01,-.08,-.04))                 # trần giếng băng (gờ dẫn đạn)
    k=B.tru(k,B.hop(X_BANG-rg[0],X_BANG+rg[0],-rg[1],rg[1],-.4,-.08))                                               # giếng băng đạn
    k=B.gop(k,B.dun(H.cham([(-.3,-.2),(.02,-.2),(.02,-.04),(-.3,-.06)],{0:.03,3:.03}),-.06,.06,vat=.008))             # chuôi thép thò ra sau, báng ôm lấy
    k=B.tru(k,B.hop(1.46,2.18,-.3,-W+.006,.0,.25))                                                                  # cửa thoát vỏ bên phải
    k=B.tru(k,B.dun(H.cham([(1.47,.25),(1.47,.12),(1.53,.08),(2.12,.08),(2.18,.12),(2.18,.25)],0),-.3,-W+.006))
    k=B.tru(k,B.hop(2.2,2.62,-.3,-W+.006,.115,.15))                                                                 # rãnh tay kéo về trước
    for q in(-1,1): k=B.tru(k,B.dun(H.cham([(1.62,-.1),(2.12,-.1),(2.12,-.16),(1.62,-.16)],.03),q*(W-.006),q*.3))  # hõm dập trên giếng băng
    k=B.gop(k,B.dun(H.cham([(0,.2),(0,.33),(.05,.36),(.2,.36),(.2,.2)],0),-W,W,vat=.012))                           # khối đuôi cao, giữ nắp
    k=B.gop(k,B.dun([(.62,.02),(1.68,.02),(1.68,.14),(.62,.14)],W-.01,W+.03,vat=.008))                             # ray hông trái (đuôi én)
    k=B.gop(k,B.dun([(.62,.135),(1.68,.135),(1.68,.16),(.62,.16)],W-.01,W+.014))                              # mép trên đuôi én
    # vòng cò: dải thép uốn, bắt dưới thân
    ngoai=[(.69,-.24),(.69,-.535),(.77,-.62),(1.31,-.57),(1.395,-.48),(1.395,-.24)];trong=[(.735,-.24),(.735,-.515),(.79,-.575),(1.29,-.53),(1.35,-.47),(1.35,-.24)]
    k=B.gop(k,B.tru(B.dun(ngoai,-.06,.06,vat=.01),B.dun(trong,-.1,.1)))
    k=B.tru(k,B.hop(.86,.96,-.04,.04,-.3,-.2))                                                                      # khe cò
    for x,z in((.95,-.1),(.6,-.1),(1.28,-.03)): k=B.gop(k,B.tien([(-W-.012,.024),(W+.012,.024)],(x,0,z),'y',8))      # chốt búa, chốt cò, chốt lẫy
    k=B.gop(k,B.tru(B.hop(X_BANG-rg[0]-.03,X_BANG+rg[0]+.02,-W-.006,W+.006,-.27,-.2,.01),B.hop(X_BANG-rg[0],X_BANG+rg[0],-rg[1],rg[1],-.4,-.08)))   # gờ dập quanh miệng giếng
    if B.net:
        for q in(-1,1):
            _khe(k,X.hop(.2,.208,q*(W-.006),q*.3,-.24,.19,.001))                                                    # mép khối đuôi
            _khe(k,X.hop(2.6,2.608,q*(W-.006),q*.3,-.24,.19,.001))                                                  # mép khối trước
            _khe(k,X.hop(.3,1.45,q*(W-.006),q*.3,.135,.141,.001))                                                   # gân dập dọc trên
    kh=B.tru(B.dun(H.cham([(.04,-.13),(.3,-.13),(.3,-.03),(.04,-.03)],.03),W-.01,W+.05,vat=.006),B.dun([(.1,-.11),(.24,-.11),(.24,-.065),(.1,-.065)],0,.3))
    k=B.gop(k,kh)                                                                                                   # khoen dây đeo sau, hông trái
    for x,z in((1.42,.13),(1.47,-.01)): k=B.tru(k,B.dun(H.cham([(x-.03,z-.025),(x+.03,z-.025),(x+.03,z+.025),(x-.03,z+.025)],.01),-W-.03,-W+.006))   # nấc chặn cần an toàn
    B.ra('than_may','R_thep',k,.004,26000)
    d=None                                                                                                         # đinh tán: ba trên đuôi, bốn quanh khối trước, ba dưới
    for x,z in((.1,-.05),(.1,.12),(.42,.05),(2.66,.06),(2.66,-.07),(2.84,.02),(2.84,-.06),(.95,-.18),(1.42,.05),(2.3,-.18),(.74,-.22),(1.36,-.22)):
        for q in(-1,1):
            o=_dinh(B,x,z,q*W);d=o if d is None else B.gop(d,o)
    B.ra('dinh','R_thep',d,.003,6000)
def nap(B):
    """Nắp che bụi: hai vách đứng, đỉnh tròn, gân dập ngang, mép sau tì vào nút lò xo."""
    def mc(zt,w,zb=.17,n=8): zs=zt-w;return [(-w,zb)]+[(-w*math.cos(math.pi*i/n),zs+w*math.sin(math.pi*i/n)) for i in range(1,n)]+[(w,zb)]
    k=B.loft([(.21,mc(.36,.12)),(.24,mc(.41,.158)),(2.18,mc(.43,.161)),(2.26,mc(.42,.156))])
    k=B.tru(k,B.loft([(.24,mc(.39,.146,.16)),(2.25,mc(.412,.149,.16))]))
    for x in(.78,1.56): k=B.gop(k,B.loft([(x,mc(.438,.167,.2)),(x+.05,mc(.438,.167,.2))]))                        # gân dập ngang
    B.ra('nap','R_thep',k,.004,12000)
    B.ra('nut_nap','R_thep',B.tien([(.0,.035),(.21,.035)],(0,0,.25),'x',8),.003,800)
def khoa(B):
    """Bệ khóa nòng (thấy qua cửa thoát vỏ) và tay kéo bên phải."""
    k=B.hop(.62,2.56,-.1,.1,-.0,.19,.01)
    k=B.gop(k,B.tien([(2.56,.06),(2.95,.06)],(0,0,.2),'x',8))                                                       # cán piston vào ống trích khí
    k=B.gop(k,B.dun(H.cham([(2.12,.06),(2.3,.06),(2.3,.17),(2.14,.17)],{2:.03}),-.22,-.09,vat=.008))               # cổ tay kéo
    k=B.gop(k,B.dun(H.cham([(2.14,.07),(2.29,.07),(2.31,.13),(2.27,.18),(2.16,.18)],.015),-.27,-.2,vat=.01))       # núm tay kéo
    if B.net: _khe(k,X.hop(1.2,2.5,-.104,-.09,.09,.096,.001))
    B.ra('khoa_nong','P',k,.004,9000)
def an_toan(B):
    k=B.dun([(.55,.11),(.66,.145),(1.38,.172),(1.47,.152),(1.5,-.02),(1.43,-.03),(1.39,.06),(.7,.0),(.55,.0)],-W-.028,-W-.008,vat=.006)
    k=B.gop(k,B.tien([(-W-.04,.068),(-W-.004,.068)],(.6,0,.06),'y',10))                                        # trục cần
    B.ra('can_an_toan','R_thep',k,.003,5000)
def co_(B):
    k=B.dun([(.86,-.22),(.95,-.22),(.95,-.3),(.93,-.4),(.97,-.49),(.93,-.515),(.86,-.44),(.87,-.3)],-.03,.03,vat=.008)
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
    """Khối thước ngắm trên khối trước: thân thấp phía sau, gò giữ đuôi ống trích khí, lá thước nằm, con trượt, cần khóa ống."""
    k=B.dun([(2.24,.2),(2.24,.36),(2.4,.42),(2.62,.44),(2.7,.45),(2.92,.44),(2.97,.41),(2.97,.2)],-.13,.13,vat=.02)
    k=B.tru(k,B.hop(2.27,2.66,-.07,.07,.38,.6))                                                                     # hốc lá thước
    B.ra('khoi_thuoc','R_thep',k,.004,8000)
    la=B.dun([(2.27,.38),(2.28,.46),(2.36,.505),(2.66,.475),(2.665,.43)],-.06,.06,vat=.008)
    la=B.gop(la,B.hop(2.42,2.52,-.085,.085,.47,.53,.01))                                                            # con trượt
    if B.net:
        for i in range(6): _khe(la,X.hop(2.55+i*.016,2.554+i*.016,-.07,-.04,.4,.52,.001))
    B.ra('la_thuoc','R_thep',la,.003,5000)
    B.ra('can_khoa','R_thep',B.gop(B.dun([(2.78,.2),(2.82,.4),(2.96,.37),(2.93,.2)],-.165,-.13,vat=.006),B.tien([(-.18,.045),(-.13,.045)],(2.86,0,ZK),'y',8)),.003,3000)
def nong(B,co):
    k=B.tien([(2.95,.12),(3.14,.12),(3.16,.082),(4.75,.082),(4.76,.075),(6.12,.072),(6.13,.068),(X_NONG-.14,.068)],n=12)
    B.ra('nong','R_thep',k,.004,8000)
    k=B.gop(B.tien([(3.03,.11),(3.05,.135),(3.12,.135),(3.13,.11)],n=12),B.dun([(3.04,-.02),(3.1,-.02),(3.12,-.22),(3.06,-.24)],-.15,-.12,vat=.006))
    B.ra('dai_sau','R_thep',k,.003,2500)                                                                           # đai giữ ốp sau, cần khóa ốp bên phải
    k=B.gop(B.tien([(2.95,.1),(2.97,.118),(3.06,.118),(3.08,.095)],(0,0,ZK),n=12),B.tien([(3.06,.085),(4.62,.085)],(0,0,ZK),n=12))
    for x in(4.46,4.52): k=B.tru(k,B.tien([(-.2,.018),(.2,.018)],(x,0,ZK),'y',6))                                    # lỗ thoát khí
    B.ra('ong_trich_khi','R_thep',k,.004,4000)
    # đai giữ ốp trước: hai vòng ôm nòng và ống khí, nối bằng vách
    k=B.gop(B.tien([(X_DAI,.115),(X_DAI+.015,.135),(X_DAI+.1,.135),(X_DAI+.115,.115)],n=10),B.tien([(X_DAI,.105),(X_DAI+.015,.125),(X_DAI+.1,.125),(X_DAI+.115,.105)],(0,0,ZK),n=10))
    k=B.gop(k,B.hop(X_DAI+.01,X_DAI+.105,-.07,.07,0,ZK))
    if B.net:
        for y1,y2 in((-.082,-.07),(.07,.082)): k=B.gop(k,B.tien([(y1,.016),(y2,.016)],(X_DAI+.06,0,-.03),'y',6))
    B.ra('dai_truoc','R_thep',k,.004,4000)
    # khối trích khí: buồng khí, cầu dốc xuống nòng, ống ôm nòng, tai giữ que thông
    k=B.tien([(4.6,.1),(4.62,.118),(4.98,.118),(5.0,.105)],(0,0,ZK),n=12)
    k=B.gop(k,B.dun([(4.75,0),(4.75,ZK-.02),(4.9,ZK+.05),(5.0,ZK+.03),(5.27,.07),(5.27,0)],-.085,.085,vat=.02))
    k=B.gop(k,B.tien([(4.74,.1),(4.76,.115),(5.22,.115),(5.24,.125),(5.31,.125),(5.32,.1)],n=12))
    k=B.gop(k,B.dun([(4.88,-.06),(4.88,-.17),(5.03,-.17),(5.05,-.06)],-.04,.04,vat=.01))
    k=B.gop(k,B.tru(B.dun(H.cham([(4.97,.02),(5.17,.02),(5.17,.16),(4.97,.16)],.03),.06,.15,vat=.006),B.dun([(5.01,.05),(5.13,.05),(5.13,.12),(5.01,.12)],.1,.2)))   # khoen dây đeo trước, bên trái
    k=B.tru(k,B.tien([(4.5,.075),(5.4,.075)],n=12))
    B.ra('khoi_khi','R_thep',k,.004,8000)
    B.ra('que_thong','R_thep',B.gop(B.tien([(X_DAI+.12,.022),(5.98,.022)],(0,0,-.14),n=6),B.tien([(5.98,.03),(6.04,.03)],(0,0,-.14),n=6)),.003,1500)
    khop.co_nong(X_NONG,LOP,'R_thep')
def dau_ruoi(B,x0=5.88,x1=6.11):
    """Khối đầu ruồi: ống ôm nòng, tháp thang có lỗ ngang và hai tai che, cọc ngắm giữa, tai lưỡi lê."""
    k=B.tien([(x0-.04,.1),(x0-.03,.118),(x1-.01,.118),(x1,.1)],n=12)
    t=B.dun([(x0+.02,.08),(x0+.08,.3),(x0+.12,.5),(x0+.14,.54),(x1-.01,.54),(x1,.5),(x1,.08)],-.085,.085,vat=.02)
    t=B.tru(t,B.hop(x0+.125,x0+.205,-.2,.2,.24,.34),B.hop(x0+.14,x0+.2,-.04,.04,.48,.6))
    k=B.gop(k,t,B.dun([(x0+.15,.36),(x0+.155,.5),(x0+.19,.5),(x0+.19,.36)],-.015,.015,vat=.004))
    k=B.gop(k,B.dun([(x0,-.08),(x0+.03,-.17),(x1-.02,-.16),(x1,-.08)],-.035,.035,vat=.01))
    k=B.tru(k,B.tien([(x0-.1,.069),(x1+.1,.069)],n=12),B.tien([(x0-.1,.023),(x1+.1,.023)],(0,0,-.14),n=6))
    return k
def de_ray(B):
    """Đế ray: một tấm kẹp ray hông trái, vắt lên thành thanh ray nằm ngay trên nắp che bụi."""
    k=B.dun([(.7,-.02),(1.5,-.02),(1.5,.2),(1.4,.46),(.8,.46),(.7,.2)],W+.03,W+.08,vat=.01)
    k=B.gop(k,B.hop(.7,1.5,-.11,W+.08,.44,.47,.006))
    k=B.gop(k,B.tien([(W+.08,.05),(W+.11,.05)],(1.1,0,.08),'y',10))                                              # núm siết kẹp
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
    if co.get('dau')!='ruoi_bu': bo('dau_ruoi');B.ra('dau_ruoi','R_thep',dau_ruoi(B),.004,6000)
    if 'kinh' in co or not co: bo('de_ray');de_ray(B);khop.ray(.72,1.48,DIEM['Mount_Optic'][2],'R_thep')

# ---------------- kính PSO chân kẹp hông (dùng chung với SVD, RPK) ----------------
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
def pso(truc=(0,-.17,.67),net=False,goc=(0,0,0)):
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
    """Báng gỗ: gáy thẳng, bậc má, cổ báng thấp hẹp, đế thép, khoen dây đeo, chuôi bậc cắm vào ổ."""
    T=[(-1.93,_sc(.1,-.69,.21)),(-1.8,_sc(.13,-.69,.21)),(-1.5,_sc(.14,-.63,.2)),(-1.0,_sc(.14,-.52,.19)),(-.64,_sc(.14,-.43,.175)),
       (-.46,_sc(.07,-.37,.15)),(-.2,_sc(.07,-.29,.14)),(.004,_sc(.1,-.25,.145))]
    k=B.tru(B.loft(T),_ho_chuoi(B))
    k=B.tru(k,B.tien([(-.7,.06),(.0,.06)],(-1.0,0,-.15),'x',8))                                                      # lòng chứa bộ vệ sinh (thấy ở đế)
    _go(B,'go',k)
    s=_sc(.1,-.69,.21);s2=[(y*1.04,z*1.0+(.01 if z>0 else -.01)) for y,z in s]
    d=B.loft([(-1.99,s2),(-1.93,s2)]);d=B.tru(d,B.tien([(-2.1,.05),(-1.9,.05)],(0,0,-.15),'x',8))
    if B.net: _khe(d,X.tien([(-2.0,.07),(-1.98,.07)],(0,0,-.15),'x',.001))
    B.ra('de_bang','R_thep',d,.004,4000)
    kh=B.tru(B.dun(H.cham([(-1.36,-.6),(-1.2,-.6),(-1.2,-.72),(-1.36,-.72)],.03),-.017,.017),B.dun([(-1.34,-.63),(-1.22,-.63),(-1.22,-.7),(-1.34,-.7)],-.1,.1))
    B.ra('khoen','R_thep',kh,.003,1500)
def bang_gap(B):
    """Báng gập hông: khối bản lề có chốt, hai thanh dập rãnh, đế vai uốn cong, chuôi cắm vào ổ."""
    k=B.dun(H.cham([(-.4,.26),(.004,.26),(.004,-.22),(-.32,-.22),(-.4,-.14)],.03),-.13,.13,vat=.02)
    k=B.tru(k,_ho_chuoi(B))
    k=B.gop(k,B.tien([(-.19,.1),(-.13,.1)],(-.25,0,.04),'y',12))                                                    # chốt gập bên phải
    k=B.tru(k,B.hop(-.12,-.02,-.2,.2,-.05,.19))
    for y1,y2 in((-.11,-.04),(.04,.11)):
        t=B.dun([(-.36,.17),(-1.55,.15),(-1.72,.24),(-1.72,.31),(-1.55,.22),(-.36,.24)],y1,y2,vat=.008)
        t=B.tru(t,B.hop(-1.4,-.6,y1-.01,y2+.01,.18,.205))                                                            # rãnh dập trên thanh trên
        k=B.gop(k,t,B.dun([(-.36,-.07),(-1.72,-.09),(-1.72,-.02),(-.36,.0)],y1,y2,vat=.008))
    for x in(-.75,-1.25): k=B.gop(k,B.tien([(-.12,.02),(.12,.02)],(x,0,-.045),'y',6))
    vai=[(-1.72,.31),(-1.76,-.05),(-1.84,-.45),(-1.95,-.68),(-2.08,-.68),(-2.12,-.35),(-2.1,.0),(-2.06,.16)];trong=[(-1.8,.18),(-1.83,-.1),(-1.9,-.42),(-1.98,-.58),(-2.03,-.56),(-2.05,-.3),(-2.03,.05),(-2.0,.15)]
    k=B.gop(k,B.tru(B.dun(H.cham(vai,.03),-.08,.08,vat=.015),B.dun(trong,-.2,.2)))
    if B.net: _khe(k,X.hop(-.26,-.24,-.14,.14,-.14,.26,.001))
    B.ra('bang_gap','R_thep',k,.004,14000)
def bang_ong(B):
    """Báng ống kiểu mới: đế chuyển, ống đệm tròn có vòng khóa, thân báng nhựa khung tam giác, đệm vai cao su."""
    z=.02
    k=B.tru(B.dun(H.cham([(-.34,.17),(.004,.17),(.004,-.22),(-.34,-.22)],.03),-.13,.13,vat=.01),_ho_chuoi(B))       # đế chuyển ôm chuôi
    k=B.gop(k,B.tien([(-.36,.15),(-.46,.15),(-.47,.12),(-1.78,.12)][::-1],(0,0,z),n=16))
    if B.net:
        for x in(-.16,-.12): _khe(k,X.hop(x,x+.006,-.2,.2,-.2,.2,.001))                                          # khía vòng khóa
    B.ra('ong_dem','R_thep',k,.004,8000)
    T=[(-2.3,_sc(.26,-.16,.19,.05,.05,.7,.7)),(-1.7,_sc(.24,-.14,.19,.05,.05,.7,.7)),(-1.1,_sc(.2,-.08,.17,.05,.05,.7,.7)),(-.98,_sc(.18,-.06,.15,.05,.05,.7,.7))]
    n=B.loft(T);n=B.tru(n,B.tien([(-2.0,.125),(-.9,.125)],(0,0,z),n=16))
    for x1,x2 in((-2.15,-1.9),(-1.55,-1.3)):
        for q in(-1,1): n=B.tru(n,B.dun(H.cham([(x1,.05),(x2,.05),(x2,.2),(x1,.2)],.04),q*.17,q*.3))
    n=B.gop(n,B.tru(B.dun([(-2.24,-.1),(-1.35,-.1),(-1.45,-.2),(-2.18,-.76)],-.1,.1,vat=.015),B.dun([(-2.1,-.2),(-1.62,-.2),(-2.08,-.56)],-.2,.2)))
    B.ra('than_bang','R_nhua',n,.004,12000)
    d=B.dun(H.cham([(-2.4,.3),(-2.28,.3),(-2.22,-.8),(-2.3,-.84),(-2.42,-.72)],.03),-.16,.16,vat=.02)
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
    x0,x1=X_OP+.004,X_DAI-.004;L=x1-x0
    k,t=_op(B,'R_go',x0,x1,lambda L:[])
    for tt in(.5,.78): t=B.tru(t,B.hop(x0+tt*L-.09,x0+tt*L+.09,-.3,.3,ZK-.03,ZK+.01))
    _go(B,'op_duoi',k,3);_go(B,'op_tren',t,7)
    v=B.loft([(x1-.06,_u(.125,-.18,.193,.12,-.1)),(x1,_u(.125,-.18,.193,.12,-.1))])
    B.ra('vanh','R_thep',v,.003,2000)
def op_nhua(B):
    x0,x1=X_OP+.004,X_DAI-.004
    def khe(L): return [B.hop(x0+.36*L,x0+.94*L,q*.19 if q>0 else -.3,.3 if q>0 else -.19,.11-i*.06-.012,.11-i*.06+.012) for q in(-1,1) for i in range(3)]
    k,t=_op(B,'N',x0,x1,khe)
    B.ra('op_duoi','R_nhua',k,.004,10000);B.ra('op_tren','R_nhua',t,.004,6000)
    v=B.loft([(x1-.06,_u(.125,-.18,.193,.12,-.1)),(x1,_u(.125,-.18,.193,.12,-.1))])
    B.ra('vanh','R_thep',v,.003,2000)
def op_ray(B):
    """Ốp ray bốn mặt: ống hộp nhôm vát góc, lỗ thoát nhiệt hai hông, bốn thanh ray chuẩn."""
    x0,x1=X_OP+.004,X_DAI-.004;zc=.14;w=.2;h=.25
    k=B.dun(H.cham([(-w,zc-h),(w,zc-h),(w,zc+h),(-w,zc+h)],.07),x0,x1,'x',.01)
    k=B.tru(k,B.tien([(x0-.1,.13),(x1+.1,.13)],n=12),B.tien([(x0-.1,.1),(x1+.1,.1)],(0,0,ZK),n=12),B.hop(x0-.1,x1+.1,-.13,.13,0,ZK))
    for i in range(6): k=B.tru(k,B.tien([(-.3,.05),(.3,.05)],(x0+.15+i*.17,0,zc+.1),'y',8))                             # lỗ thoát nhiệt trên ray hông
    B.ra('vo_ray','A',k,.004,12000)
    for a,zq,d in((0,zc,h),(180,zc,h),(90,zc-.07,w),(-90,zc-.07,w)):                                                # ray trên, dưới, hai hông thấp dưới hàng lỗ
        n0=len(PARTS[CUR[0]]);khop.ray(x0+.03,x1-.03,zq+d+.075,'A')
        M=Matrix.Translation(-B.goc)@Matrix.Translation((0,0,zq))@Matrix.Rotation(math.radians(a),4,'X')@Matrix.Translation((0,0,-zq))
        for q in PARTS[CUR[0]][n0:]: q.data.transform(M)
def _bang_dan(B,m,thep):
    """Băng đạn cong 30 viên: thân ép theo hai đường cong, vấu trước, gờ sau, gân dập (thép) hay gờ lưng (bakelit), đế loe."""
    g=_goc('Mount_Mag');rg=KHOP['dan']['rong']
    SAU=[(X_BANG-rg[0]+.006,-.076),(1.59,-.42),(1.68,-.75),(1.85,-1.07),(2.08,-1.37),(2.22,-1.5)]
    TRUOC=[(X_BANG+rg[0]-.006,-.076),(2.21,-.42),(2.35,-.73),(2.57,-1.02),(2.82,-1.27),(2.95,-1.38)]
    w=rg[1]-.006
    k=B.dun(TRUOC+SAU[::-1],-w,w,vat=.012)
    k=B.gop(k,B.dun([(1.5,-.26),(1.58,-.26),(1.6,-.33),(1.5,-.33)],-.11,.11,vat=.008))                              # gờ sau cho lẫy giữ băng
    q=lambda t,i:(SAU[i][0]+(TRUOC[i][0]-SAU[i][0])*t,SAU[i][1]+(TRUOC[i][1]-SAU[i][1])*t)
    if thep:
        for t in(.25,.45,.65):
            for y1,y2 in((-.3,-(w-.01)),(w-.01,.3)): k=B.tru(k,B.dun([q(t-.035,i) for i in range(1,5)]+[q(t+.035,i) for i in range(4,0,-1)],y1,y2))   # gân dập lõm
    else:
        k=B.gop(k,B.dun([q(.86,i) for i in range(1,6)]+[q(.95,i) for i in range(5,0,-1)],-w-.012,w+.012,vat=.006))
    d=B.dun([q(-.06,5),q(1.06,5),(q(1.06,5)[0]+.02,q(1.06,5)[1]-.07),(q(-.06,5)[0]+.02,q(-.06,5)[1]-.07)],-w-.015,w+.015,vat=.012)
    B.ra('than_bang',m,k,.004,10000);B.ra('de_bang','R_thep' if thep else m,d,.004,2000)
def dan_thep(B): _bang_dan(B,'R_thep',True)
def dan_bakelit(B): _bang_dan(B,'R_bakelit',False)
def dan_trong(B):
    """Trống 75 viên: cổ ngắn cắm vào giếng, trống tròn ngay dưới thân, rãnh vòng, nắp trước, chốt khóa."""
    rg=KHOP['dan']['rong'];w=rg[1]-.006;zc,r=-.86,.55
    k=B.dun([(X_BANG-rg[0]+.006,-.076),(X_BANG+rg[0]-.006,-.076),(X_BANG+rg[0]-.006,-.3),(2.26,-.42),(1.54,-.42),(X_BANG-rg[0]+.006,-.3)],-w,w,vat=.012)
    k=B.gop(k,B.tien([(1.56,r-.04),(1.6,r),(2.18,r),(2.22,r-.05),(2.24,.2)],(0,0,zc),n=16))
    for x in(1.78,1.98): k=B.tru(k,B.tru(B.tien([(x,r+.1),(x+.02,r+.1)],(0,0,zc),n=16),B.tien([(x-.1,r-.012),(x+.1,r-.012)],(0,0,zc),n=16)))   # rãnh vòng
    k=B.gop(k,B.tien([(2.24,.16),(2.3,.11)],(0,0,zc),n=10))
    k=B.gop(k,B.dun([(2.2,zc+.3),(2.26,zc+.3),(2.26,zc+.45),(2.2,zc+.45)],-.12,.12,vat=.008))                 # chốt khóa
    if B.net:
        for i in range(3): _khe(k,X.hop(2.25,2.27,-.1,.1,zc+.33+i*.04,zc+.335+i*.04,.001))
    B.ra('trong','R_nhua',k,.004,14000)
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
     'tay_cam':lambda:tay_cam(Net(),'R_go'),'tay_cam_nhua':lambda:tay_cam(Net(),'R_nhua'),'thuoc_ngam':_n(thuoc),'nong':lambda:nong(Net(),{}),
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
         'tay_cam':'Tay cầm bakelit','tay_cam_nhua':'Tay cầm nhựa đen','thuoc_ngam':'Thước ngắm','nong':'Nòng và khối trích khí','dau_ruoi':'Đầu ruồi','de_ray':'Đế ray kẹp hông',
         'bang_go':'Báng gỗ','bang_gap':'Báng gập','bang_ong':'Báng ống','op_go':'Ốp gỗ','op_nhua':'Ốp nhựa','op_ray':'Ốp ray bốn mặt',
         'dan_thep':'Băng đạn thép','dan_bakelit':'Băng đạn bakelit','dan_trong':'Trống đạn','dau_tron':'Ốc che ren','dau_ruoi_bu':'Đầu nòng liền đầu ruồi',
         'hong_pso':'Kính PSO kẹp hông'}
BAY={'dau_ruoi_bu':((X_NONG+.42,0,0),(1239,373)),'bang_go':((0,-.16,.12),(297,147)),'bang_gap':((0,-.12,.24),(285,285)),'bang_ong':((0,0,.02),(234,425)),
     'op_go':((X_DAI,0,0),(1040,197)),'op_nhua':((X_DAI,0,0),(1003,262)),'op_ray':((X_DAI,0,.14),(1020,330)),
     'dan_thep':((1.57,-.12,-.08),(286,515)),'dan_bakelit':((1.57,-.12,-.08),(377,540)),'dan_trong':((1.57,-.12,-.08),(504,565)),
     'hong_pso':((1.15,0,.75),(612,182)),'kinh_cham_do_ong':((1.1,0,.535),(465,180)),'kinh_holo':((1.1,0,.535),(745,228)),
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

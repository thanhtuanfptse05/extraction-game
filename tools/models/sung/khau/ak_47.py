"""AK-47 (tên làm việc; tên trong game đặt sau): súng trường thân thép dập, báng gỗ, băng đạn cong.
Lượt 5 (26/12/2026): dựng lại từ đầu, mọi số đọc từ ảnh mẫu qua máy ảnh đã đo lại. Mỗi bộ phận viết một lần với tham số B:
B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo để in chi tiết (in_chi_tiet.py).
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/11-ak-47.png (1344 x 756). Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.

Nguồn số:
- Góc máy lệch 32,5 độ, chúc 19,3 độ: suy từ mặt trước hộp thân (dốc của cạnh ngang) và từ vòng miệng nòng. Bốn lượt trước dùng 38/15,2 nên đọc sai
  mọi số và tưởng ảnh vẽ thân xoay lệch nòng; với góc đúng thì mép trên thân nằm ngang suốt chiều dài.
- Phụ kiện đo bằng cùng tỉ lệ với thân. Ba món phải đổi cỡ để lắp được: băng đạn và trống to gấp 1,15; ốp ray cao và rộng thêm để trùm ống khí.
- Ốp gỗ, ốp nhựa dài đúng như ảnh (157 mm) thì trùm qua đai giữ ốp trước, nên lắp ốp nào cũng bỏ đai đó.
- Ảnh không có tay cầm và không thấy hông trái: tay cầm, ray kẹp hông làm theo súng thật.

Chuẩn khớp của khẩu này:
- Mount_Stock ở mặt sau thân; báng nào cũng có chuôi bậc cắm 30 mm vào khối đuôi đặc. Mount_Mag ở miệng giếng băng đạn dưới thân.
- Ốp lót tay thay được (chỗ gắn thêm 'op', Mount_Handguard ở sau vòng đuôi ống khí, ốp mọc ra +X).
- Kính có ray trên: AK không có ray trên, nên đế ray 'de_ray' kẹp ray hông bên trái, vắt qua nắp; chỉ dựng khi lắp kính (và ở thân trần, để kiem_khop.py kiểm).
- Kính PSO kẹp thẳng ray hông (chỗ gắn thêm 'hong', Mount_SideRail ở giữa mặt ngoài ray hông, hướng ra +Y). SVD và RPK dùng lại:
  `import ak_47; PK['hong']={'pso':lambda:ak_47.pso((dx,dy,dz))}`, NET['hong_pso']=lambda:ak_47.pso((dx,dy,dz),net=True, goc=...).
  (dx,dy,dz) là tâm kính (giữa chiều dài, trên trục) so với gốc chỗ gắn.
- Đầu nòng liền đầu ruồi ('dau_ruoi_bu'): khi lắp thì thân bỏ khối đầu ruồi gốc.
"""
from kit import *
import math
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Matrix,Vector

TEN_KHAU='AK-47: súng trường thân thép dập'
DAI=8.2
LOP='truong'
VAT_LIEU_RIENG={'R_thep':dict(ten='Stamped Steel',kieu='thep',mau='636566'),'R_sang':dict(ten='Bolt Steel',kieu='thep',mau='747579'),
                'R_bakelit':dict(ten='Red Bakelite',kieu='nhua',mau='995738'),
                'R_go':dict(ten='AK Birch',kieu='go',mau='7E4D33',mau2='885639'),'R_go2':dict(ten='AK Birch Dark',kieu='go',mau='693D27',mau2='72452D'),
                'R_go3':dict(ten='AK Birch Light',kieu='go',mau='8D5C3C',mau2='956544'),
                'R_vo_kinh':dict(ten='Scope Body',kieu='thep',mau='595C5E'),
                'R_nhua':dict(ten='AK Polymer',kieu='nhua',mau='3E4246'),
                'R_kinh':dict(ten='PSO Lens',kieu='trong',mau='1B4A6E',mo=.95),   # mặt kính in cùng vỏ (công cụ in bỏ qua chất K của món riêng)
                'R_cao_su':dict(ten='Scope Rubber',kieu='nhua',mau='1E1F20'),
                'R_dong':dict(ten='Cartridge Brass',kieu='thep',mau='B89A62')}
W=.158            # nửa bề ngang thân máy
ZK=.295           # trục ống trích khí
X_OP=3.085        # sau vòng đuôi ống khí = gốc ốp
X_DAI=4.045        # mặt sau đai giữ ốp trước
X_NONG=6.29       # miệng nòng
X_BANG=1.90       # giữa giếng băng đạn
Z_DAY=-.265       # đáy thân ở giếng băng
KHOP=dict(dan=dict(sau=.19,rong=(.345,.125)),             # giếng băng: miệng dưới thân 69 x 25 mm
          bang=dict(sau=.335,rong=(.22,.165)),              # báng tì vào mặt sau thân, chuôi bậc cắm 30 mm vào khối đuôi đặc
          op=dict(sau=.095,rong=(.25,.2)),
          hong=dict(sau=.03,rong=(.12,.5)))
CHO_THEM={'op':'Mount_Handguard','hong':'Mount_SideRail'}
RAY_HONG=(1.15,W+.03,.0)                                   # giữa mặt ngoài ray hông
DIEM={'Mount_Optic':(1.15,0,.595),
      'Mount_Muzzle':(X_NONG,0,0),
      'Mount_Mag':(X_BANG,0,Z_DAY),
      'Mount_Stock':(0,0,-.1),
      'Mount_Handguard':((X_OP,0,0),(1,0,0),(0,0,1)),
      'Mount_SideRail':(RAY_HONG,(0,1,0),(0,0,1)),
      'Grip':(.3,0,-.65),'SupportHand':(3.9,0,-.17),'MuzzlePoint':(X_NONG,0,0),'EjectPoint':(1.95,-.17,.25),'AimPoint':(2.3,0,.6)}
TRUC_MON={'Mount_Handguard':((1,0,0),(0,0,1)),'Mount_SideRail':((0,1,0),(0,0,1))}   # hai món này dựng theo trục súng: chỉ dời, không xoay
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','lang_tru','hai_nac'],
              dau=['tron','ruoi_bu','giam_thanh','chup_lua','ham_giat'],dan=['thep','bakelit','trong'],bang=['go','gap','ong'],
              op=['nhua','go','ray'],hong=['pso'])          # ốp nhựa đứng đầu để công cụ in thấy cả tay cầm nhựa đen
MAC_DINH=dict(dau='tron',dan='thep',bang='go',op='go')
KINH_CAO=False
KIEM_KHOP_CHO={'hong_pso':'kính kẹp hông: chân kẹp ôm ray hông, ống kính vắt qua trên nắp; phần nằm sau mặt ray không cắm vào thân',
               **{(f'kinh_{k}','hong_pso'):'kính ray trên và kính PSO cùng kẹp ray hông, không lắp chung; game cấm cặp này' for k in LAP_DUOC['kinh']}}

# ---------------- một bộ số đo, hai bản dựng ----------------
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
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
def _quanh(f,ten): return lambda: f(Nhe(_goc(ten)))
def _n(f,ten=None): return lambda: f(Net(_goc(ten) if ten else (0,0,0)))
def _cung(x,z,r,a1,a2,n):
    """n+1 điểm trên cung tròn quanh (x,z), từ góc a1 tới a2 (độ)."""
    return [(x+r*math.cos(math.radians(a1+(a2-a1)*i/n)),z+r*math.sin(math.radians(a1+(a2-a1)*i/n))) for i in range(n+1)]
def _dai(P,d):
    """Dải dày 2d chạy theo đường P: đa giác kín."""
    A=[];C=[]
    for i,(x,z) in enumerate(P):
        a=P[max(i-1,0)];b=P[min(i+1,len(P)-1)];tx,tz=b[0]-a[0],b[1]-a[1];l=math.hypot(tx,tz);nx,nz=-tz/l,tx/l
        A.append((x+nx*d,z+nz*d));C.append((x-nx*d,z-nz*d))
    return A+C[::-1]
def _soi(P): return [(-y,z) for y,z in P[::-1]]
def _dinh(B,x,z,y,r=.026):
    """Đinh tán mũ tròn thấp trên hông (y là mặt hông)."""
    q=1 if y>0 else -1;bd=[(y-q*.01,r),(y+q*.008,r*.85),(y+q*.017,r*.4)];return B.tien(sorted(bd),(x,0,z),'y',8)

# ---------------- thân súng ----------------
def than_may(B,co):
    """Hộp thân thép dập: hông phẳng, đáy dốc nhẹ về sau, khối đuôi đặc, hốc trên cho bệ khóa nòng, giếng băng xuyên đáy, vết lõm, tai khối trước, vòng cò."""
    P=[(0,-.314),(1.5,Z_DAY),(2.53,Z_DAY+.012),(2.53,.1),(2.36,.1),(1.56,.1),(1.52,.138),(.86,.138),(.82,.1),(0,.1)]
    k=B.dun(P,-W,W,vat=.012)
    k=B.tru(k,B.hop(.42,2.34,-.128,.128,.03,.4))                                                                    # hốc bệ khóa nòng
    rg=KHOP['dan']['rong'];k=B.tru(k,B.hop(X_BANG-rg[0],X_BANG+rg[0],-rg[1],rg[1],-.5,Z_DAY+KHOP['dan']['sau']))     # giếng băng đạn
    for q in(-1,1):
        k=B.tru(k,B.dun(H.cham([(1.655,-.175),(1.895,-.182),(1.895,-.112),(1.655,-.105)],.026),q*(W-.032),q*.3))      # vết lõm dập trên hốc băng
        k=B.gop(k,B.dun([(2.36,.07),(2.525,.07),(2.525,.205),(2.36,.262)],q*.12,q*(W-.004),vat=.006))                  # tai khối trước, mép trên dốc
    k=B.gop(k,B.hop(2.3,2.52,-.13,.13,.05,.15))
    k=B.gop(k,B.tien([(2.5,.1),(2.55,.1),(2.56,.092)],n=12))                                             # gờ tròn quanh lỗ nòng
    k=B.gop(k,B.dun([(.62,-.055),(1.68,-.055),(1.68,.055),(.62,.055)],W-.01,W+.03,vat=.008))                        # ray kẹp hông trái
    # miếng ôm lẫy băng và vòng cò: tấm đứng trước, dải uốn cong mảnh
    v=B.dun(_dai([(.665,-.27),(.665,-.54),(.69,-.62),(.745,-.67),(.84,-.687),(1.12,-.668),(1.22,-.61)],.019),-.06,.06,vat=.006)
    k=B.gop(k,v,B.dun(H.cham([(1.17,-.25),(1.37,-.25),(1.37,-.56),(1.32,-.635),(1.21,-.66),(1.17,-.62)],.02),-.075,.075,vat=.012))
    k=B.gop(k,B.dun([(1.04,-.25),(1.5,-.25),(1.5,-.3),(1.1,-.315),(1.04,-.295)],-.135,.135,vat=.008))                # gờ dập trước vòng cò
    k=B.tru(k,B.hop(.72,.9,-.032,.032,-.33,-.2))                        # khe cò
    if B.net:
        _khe(k,X.hop(1.497,1.503,-.3,-W+.01,-.27,.1,.001))
        for q in(-1,1): _khe(k,X.hop(.03,.036,q*(W-.006),q*.3,-.3,.09,.001))
        _khe(k,X.tien([(-.09,.014),(-.07,.014)],(1.24,0,-.53),'y',.001))
    B.ra('than_may','R_thep',k,.004,26000)
    d=None                                                                                                         # đinh tán, đúng chỗ trong ảnh
    for x,z,r in((.12,.045,.028),(.38,-.088,.027),(.81,-.226,.018),(1.18,-.18,.024),(1.36,-.1,.022),(1.31,-.2,.018),(1.94,-.156,.028),(2.25,.035,.028),(2.42,.032,.032)):
        for q in(-1,1):
            o=_dinh(B,x,z,q*W,r);d=o if d is None else B.gop(d,o)
    B.ra('dinh','R_thep',d,.003,8000)
def _mat_nap(d=0,zb=.0):
    """Mặt cắt nắp thân (y,z): váy đứng, vai chéo, vòm tròn thấp. d: thu vào (lòng nắp) hay nới ra (gân)."""
    R=[(.166,zb),(.166,.247),(.118,.303),(.114,.374),(.093,.413),(.05,.441)]
    R=[(y-d,z-(d if z>zb+.01 else 0)) for y,z in R];return R+[(-y,z) for y,z in R[::-1]]
def nap(B):
    """Nắp thân: vòm tròn thấp trên vai chéo và váy đứng; đuôi cắt dốc ôm về thân, váy phải có bậc ở cần an toàn và cắt cong ở cửa thoát vỏ, gân ngang, gờ dập dài, nút lò xo."""
    k=B.dun(_mat_nap(),.02,2.36,'x')
    k=B.giao(k,B.dun([(.02,.104),(.055,.15),(.13,.246),(.19,.32),(.255,.4),(.3,.43),(.36,.46),(2.5,.46),(2.5,-.1),(.02,-.1)],-.3,.3))      # đuôi dốc, bo dần
    k=B.tru(k,B.dun([(-.5,-.2),(3,-.2),(3,.186),(.862,.186),(.775,.104),(-.5,.104)],-.4,.4))                           # mép dưới váy: thấp ở đuôi, bậc chéo lên ở cần an toàn
    k=B.tru(k,B.dun([(-.135,-.05),(.135,-.05),(.135,.235),(.1,.29),(.096,.36),(.06,.41),(-.06,.41),(-.096,.36),(-.1,.29),(-.135,.235)],.4,2.5,'x'))                                              # lòng nắp
    k=B.tru(k,B.dun([(1.5,.1),(1.535,.2),(1.565,.27),(1.62,.32),(1.7,.342),(2.6,.342),(2.6,.1)],-.4,-.09))            # cửa thoát vỏ, mép trước cong
    g=[(.08,.35),(.121,.35),(.121,.377),(.098,.419),(.053,.449)];g=g+_soi(g)
    for x in(.755,1.385,2.06): k=B.gop(k,B.dun(g,x,x+.045,'x'))                                                       # ba gân ngang trên vòm
    k=B.gop(k,B.dun(H.cham([(.2,.158),(.73,.138),(.73,.174),(.2,.198)],.015),-.178,-.16,vat=.006))                     # gờ dập dài ở đuôi váy
    B.ra('nap','R_thep',k,.004,16000)
    B.ra('nut_nap','R_thep',B.tien([(.06,.045),(.08,.07),(.26,.07)],(0,0,.262),'x',10),.003,1500)
def khoa(B):
    """Bệ khóa nòng thấy qua cửa thoát vỏ: má trên chéo sáng, hông đứng có bậc, tay kéo dài móc xuống."""
    s=[(-.146,.05),(.12,.05),(.12,.33),(-.104,.33),(-.106,.28),(-.146,.2)]
    k=B.gop(B.dun(s,1.54,2.33,'x'),B.hop(.9,1.6,-.1,.1,.052,.3))
    k=B.tru(k,B.hop(1.915,2.6,-.3,-.137,0,.215))                                                                    # bậc hông: nửa trước lõm vào
    k=B.gop(k,B.tien([(2.32,.075),(2.6,.075)],(0,0,ZK),'x',8))                                                       # cán piston
    k=B.gop(k,B.dun([(2.2,-.1),(2.19,-.27),(2.24,-.29),(2.335,-.19),(2.335,-.1)],.06,.135,'z',vat=.01))              # gốc tay kéo, thuôn ra ngoài
    k=B.gop(k,B.dun(H.cham([(2.165,.05),(2.225,.03),(2.25,.1),(2.225,.17),(2.17,.165)],.012),-.31,-.17,vat=.014))      # đầu tay kéo
    B.ra('khoa_nong','R_sang',k,.004,9000)
def an_toan(B):
    """Cần an toàn: tấm thép mỏng thuôn, trục tròn to ở đuôi, mũi dày lên che rãnh, tai bấm bẻ ngang ra."""
    y1,y2=-W-.026,-W-.006
    k=B.dun([(.5,-.095),(.62,-.108),(1.12,.004),(1.3,-.0),(1.545,.045),(1.555,.13),(1.5,.15),(1.3,.082),(.7,.03),(.6,.025),(.52,.0)],y1,y2,vat=.005)
    k=B.gop(k,B.tien([(-W-.052,.026),(-W-.044,.036),(-W-.036,.036),(-W-.035,.052),(-W-.028,.058),(-W-.004,.058)],(.585,0,-.04),'y',12))   # trục, ba bậc
    k=B.gop(k,B.dun(H.cham([(1.4,.035),(1.55,.055),(1.55,.135),(1.4,.1)],.01),-W-.036,y2,vat=.005))                  # mũi dày
    t=B.dun([(1.285,.018),(1.575,.1),(1.575,.123),(1.285,.041)],-W-.115,-W-.012)                                      # tai bấm bẻ ngang, dốc lên về trước, thon dần
    k=B.gop(k,B.tru(t,B.dun([(1.3,-W-.13),(1.33,-W-.112),(1.6,-W-.012),(1.6,-W-.13)],-.1,.3,'z')))
    B.ra('can_an_toan','R_thep',k,.003,6000)
def co_(B):
    P=[(.76,-.24),(.86,-.24),(.855,-.38),(.85,-.46),(.875,-.53),(.95,-.6),(.94,-.625),(.89,-.622),(.82,-.56),(.785,-.47),(.77,-.38)]
    B.ra('co','R_thep',B.dun(P,-.03,.03,vat=.008),.003,3000)
def lay_bang(B):
    """Lẫy giữ băng: tấm đứng trước vòng cò, đuôi thò xuống có mép lượn."""
    P=[(1.33,-.25),(1.43,-.25),(1.435,-.35),(1.41,-.41),(1.41,-.5),(1.36,-.56),(1.34,-.67),(1.3,-.735),(1.235,-.735),(1.24,-.67),(1.27,-.62),(1.33,-.55)]
    k=B.dun(P,-.055,.055,vat=.01)
    B.ra('lay_bang','R_thep',k,.003,3000)
def tay_cam(B,m):
    """Tay cầm (ảnh mẫu không vẽ; dáng theo súng thật): khối nghiêng nhiều mặt vát, eo sau, đáy phẳng có ốc."""
    def s(x1,x2,w,c): return [(x1,-w*.45),(x1+c,-w),(x2-c,-w),(x2,-w*.45),(x2,w*.45),(x2-c,w),(x1+c,w),(x1,w*.45)]
    T=[(-1.2,s(-.02,.3,.115,.06)),(-1.14,s(-.05,.33,.135,.07)),(-.95,s(.02,.38,.14,.08)),(-.7,s(.12,.46,.135,.08)),(-.5,s(.2,.53,.13,.07)),(-.36,s(.22,.56,.135,.06)),(-.285,s(.18,.58,.135,.05))]
    k=H.loft(T,'z') if not B.net else _loft_z(T)
    k=B.tru(k,B.tien([(-1.3,.045),(-1.15,.045)],(.14,0,0),'z',8))
    if m!='R_go':
        for q in(-1,1):
            for i in range(5): k=B.tru(k,B.dun([(.12+i*.045+.018,-.62),(.12+i*.045+.04,-.62),(-.0+i*.045+.04,-.98),(.0+i*.045+.018,-.98)],*((.124,.3) if q>0 else (-.3,-.124))))
        B.ra('tay_cam',m,k,.004,9000);return
    k=B.gop(k,B.tien([(-.15,.03),(.15,.03)],(.33,0,-.6),'y',8))
    _go(B,'tay_cam',k,hat=7)
def _loft_z(T):
    """Bản nét của khối nối mặt cắt theo z: dựng theo x rồi đổi trục."""
    s=X.noi_mat([(z,[(y,x) for x,y in P]) for z,P in T],.012,.008,False)
    return X.S(lambda x,y,z:s.f(z.transpose(2,1,0),y.transpose(2,1,0),x.transpose(2,1,0)).transpose(2,1,0),[s.lo[2],s.lo[1],s.lo[0]],[s.hi[2],s.hi[1],s.hi[0]])
def thuoc(B):
    """Bệ thước ngắm: hộp ôm nòng, mép dưới có bậc, tai vít tròn ở góc trước, lòng cho lá thước; cần khóa hình chữ L bên phải; lá thước, con trượt hai núm, khối khe ngắm."""
    P=[(2.355,.3),(2.355,.49),(2.52,.465),(2.76,.448),(2.82,.452),(2.865,.49)]+_cung(2.93,.488,.05,170,20,4)+[(3.0,.43),(3.0,.139),(2.9,.139),(2.88,.18),(2.55,.215),(2.44,.3)]
    k=B.dun(P,-.122,.122,vat=.01)
    k=B.tru(k,B.dun([(2.3,.43),(2.6,.41),(2.84,.36),(2.96,.36),(2.96,.7),(2.3,.7)],-.075,.075))                       # lòng cho lá thước
    k=B.gop(k,B.hop(2.5,2.995,-.08,.08,-.02,.25))                       # chân ôm nòng
    B.ra('khoi_thuoc','R_thep',k,.004,9000)
    c=B.dun([(2.7,.33),(2.78,.275),(2.98,.42),(2.99,.5),(2.93,.545),(2.86,.5),(2.86,.43),(2.79,.385),(2.77,.42),(2.79,.465),(2.74,.47),(2.72,.42),(2.75,.36)],-.142,-.12,vat=.004)
    c=B.gop(c,B.tien([(-.168,.022),(-.158,.04),(-.13,.046)],(2.93,0,.495),'y',10),B.tien([(.12,.046),(.145,.04),(.155,.022)],(2.93,0,.495),'y',10))
    B.ra('can_khoa','R_thep',c,.003,3000)
    la=B.dun([(2.34,.47),(2.34,.535),(2.76,.52),(2.8,.55),(2.86,.55),(2.92,.48),(2.92,.42),(2.8,.42)],-.055,.055,vat=.008)
    la=B.gop(la,B.dun([(2.27,.49),(2.36,.475),(2.385,.585),(2.29,.6)],-.062,.062,vat=.012))                             # khối khe ngắm
    la=B.tru(la,B.hop(2.2,2.45,-.012,.012,.575,.7))
    la=B.gop(la,B.hop(2.41,2.52,-.09,.09,.47,.56,.01),B.tien([(-.165,.036),(-.155,.046),(-.085,.046)],(2.465,0,.518),'y',10),B.tien([(.085,.046),(.155,.046),(.165,.036)],(2.465,0,.518),'y',10))
    B.ra('la_thuoc','R_thep',la,.003,6000)
def nong(B,co):
    """Nòng, ống trích khí có vòng đuôi và bậc, khối trích khí thon vai cong, que thông."""
    k=B.tien([(2.5,.09),(2.9,.09),(2.905,.108),(3.04,.108),(3.045,.088),(4.13,.088),(4.14,.104),(4.235,.104),(4.245,.088),(4.9,.088),(5.2,.081),(X_NONG-.14,.081)],n=12)
    k=B.gop(k,B.hop(4.17,4.265,-.04,.05,.07,.13,.01))                                                              # lẫy nhỏ trên vòng sau đai
    B.ra('nong','R_thep',k,.004,8000)
    c=(0,0,ZK)
    k=B.tien([(2.98,.15),(2.99,.157),(3.05,.157),(3.075,.135),(3.08,.106),(3.62,.106),(3.63,.1),(4.24,.1),(4.245,.104),(4.28,.104),(4.285,.095),(4.56,.095),(4.57,.102),(4.67,.102)],c,n=12)
    for a in(0,180): 
        q=1 if a else -1;k=B.tru(k,B.dun(H.cham([(4.14,ZK-.04),(4.53,ZK-.04),(4.53,ZK+.03),(4.14,ZK+.03)],.012),q*.072,q*.2))   # rãnh phẳng hai hông, sau đai
    B.ra('ong_trich_khi','R_thep',k,.004,5000)
    # khối trích khí: ống trụ, vai lõm cong xuống ống ôm nòng, tai giữ que thông
    k=B.tien([(4.672,.086),(4.68,.096),(5.08,.096)],c,n=12)
    k=B.gop(k,B.dun([(4.78,ZK),(4.78,.215),(4.825,.18),(4.845,.1),(4.85,0),(5.21,0),(5.21,ZK)],-.082,.082,vat=.01))
    k=B.tru(k,B.dun([(4.91,.6),(4.935,.378),(4.96,.325),(4.99,.265),(5.03,.205),(5.08,.16),(5.14,.13),(5.3,.122),(5.3,.6)],-.3,.3))     # vai cắt cong lõm
    k=B.gop(k,B.tien([(4.84,.1),(4.855,.112),(5.19,.112),(5.2,.119),(5.235,.119),(5.245,.105)],n=12))
    k=B.gop(k,B.dun(H.cham([(5.05,-.06),(5.05,-.2),(5.19,-.2),(5.19,-.06)],.016),-.045,.045,vat=.01))
    B.ra('khoi_khi','R_thep',k,.004,9000)
    B.ra('que_thong','R_thep',B.tien([(4.07,.02),(6.0,.02)],(0,0,-.146),n=6),.003,1500)
    khop.co_nong(X_NONG,LOP,'R_thep')
def dai_truoc(B):
    """Đai giữ ốp trước, chỉ có khi không lắp ốp: tấm hình số 8 cao mảnh, nửa trên hẹp hơn, đường nối ở giữa."""
    P=[(.135,.12),(.135,.34),(.11,.395),(.06,.428)];P=P+_soi(P);Q=[(.06,-.185),(.115,-.162),(.15,-.1),(.15,.1)];P=Q+P+_soi(Q)
    B.ra('dai_truoc','R_thep',B.dun(P,X_DAI,X_DAI+.085,'x',vat=.012),.004,4000)
def dau_ruoi(B,x0=5.83,x1=6.1,tai=True):
    """Khối đầu ruồi: ống ôm nòng, tháp hai má dốc sau đứng trước, lỗ cửa sổ, hai tai tròn đỉnh che cọc ngắm, tai dưới giữ que thông."""
    k=B.tien([(x0,.1),(x0+.012,.114),(x1,.114),(x1+.003,.1),(x1+.06,.1),(x1+.065,.094)],n=12)
    h=0 if tai else -.04;w=0 if tai else -.02
    P=[(x0+.02,.06),(x0+.045,.15),(x0+.1,.36+h),(x0+.12,.45+h),(x0+.12,.525+h),(x0+.142,.557+h),(x0+.25+w,.557+h),(x0+.278+w,.53+h),(x0+.272+w,.06)]
    t=B.dun(P,-.07,.07,vat=.01)
    t=B.tru(t,B.hop(x0-.1,x1+.1,-.036,.036,.4+h,.9),B.dun([(x0+.085+w,.155+h*.6),(x0+.225+w,.155+h*.6),(x0+.225+w,.27+h),(x0+.11+w,.27+h)],-.2,.2))
    k=B.gop(k,t,B.tien([(.33,.017),(.53+h,.011)],(x0+.19,0,0),'z',6))
    if not tai: return B.gop(k,B.dun([(x0-.02,-.05),(x0+.06,-.12),(x1,-.125),(x1,-.05)],-.05,.05,vat=.01))
    k=B.gop(k,B.dun([(x0+.08,-.06),(x0+.1,-.15),(x0+.14,-.17),(x1+.0,-.17),(x1+.02,-.145),(x1+.02,-.06)],-.05,.05,vat=.012))
    k=B.tru(k,B.tien([(-.08,.012),(-.06,.012)],(x0+.17,0,.37),'y',6))
    return k
def de_ray(B):
    """Đế ray: tấm kẹp ray hông trái, vắt lên thành thanh ray nằm sát trên nắp thân."""
    k=B.dun(H.cham([(.75,-.09),(1.55,-.09),(1.55,.3),(1.47,.51),(.83,.51),(.75,.3)],.03),W+.03,W+.08,vat=.01)
    k=B.tru(k,B.dun(H.cham([(.9,.1),(1.4,.1),(1.4,.36),(.9,.36)],.05),W,W+.2))
    k=B.gop(k,B.hop(.75,1.55,-.1,W+.075,.485,.53,.008),B.tien([(W+.07,.06),(W+.12,.06),(W+.13,.05)],(1.15,0,-.02),'y',10))
    B.ra('chan_ray','R_thep',k,.004,6000)
def than_sung(co):
    B=Nhe()
    bo('than_may');than_may(B,co)
    bo('nap');nap(B)
    bo('khoa_nong');khoa(B)
    bo('can_an_toan');an_toan(B)
    bo('co');co_(B)
    bo('lay_bang');lay_bang(B)
    if 'bo_tay_cam' in co: pass
    elif co.get('op') in('nhua','ray'): bo('tay_cam_nhua');tay_cam(B,'R_nhua')                                   # ốp nhựa, ốp ray đi với tay cầm nhựa đen
    else: bo('tay_cam');tay_cam(B,'R_go')
    bo('thuoc_ngam');thuoc(B)
    bo('nong');nong(B,co)
    if 'op' not in co: bo('dai_truoc');dai_truoc(B)
    if co.get('dau')!='ruoi_bu': bo('dau_ruoi');B.ra('dau_ruoi','R_thep',dau_ruoi(B),.004,6000)
    if 'kinh' in co or not co: bo('de_ray');de_ray(B);khop.ray(.77,1.53,DIEM['Mount_Optic'][2],'R_thep')
# ---------------- phụ kiện dùng chung hai bản ----------------
def _xoay_y(B,o,goc,c):
    """Xoay khối quanh trục y đi qua điểm c=(x,z), góc độ, chiều đưa +X lên +Z."""
    a=math.radians(goc);C,Sn=math.cos(a),math.sin(a);cx,cz=c
    if not B.net: o.data.transform(Matrix.Translation((cx,0,cz))@Matrix.Rotation(-a,4,'Y')@Matrix.Translation((-cx,0,-cz)));return o
    f=X.F;P=[(cx+(x-cx)*C-(z-cz)*Sn,cz+(x-cx)*Sn+(z-cz)*C) for x in(o.lo[0],o.hi[0]) for z in(o.lo[2],o.hi[2])]
    def g(x,y,z):
        import numpy as np
        x,y,z=np.broadcast_arrays(x-f(cx),y,z-f(cz));return _diem(o,x*f(C)+z*f(Sn)+f(cx),y,-x*f(Sn)+z*f(C)+f(cz))
    return X.S(g,[min(p[0] for p in P),o.lo[1],min(p[1] for p in P)],[max(p[0] for p in P),o.hi[1],max(p[1] for p in P)])
def _diem(o,x,y,z,buoc=.004):
    """Giá trị của trường o tại các điểm bất kỳ: lấy mẫu trên lưới của o rồi nội suy (trường của khoi_net chỉ nhận lưới thẳng trục)."""
    import numpy as np
    from scipy.ndimage import map_coordinates
    if not hasattr(o,'_l'):
        lo=o.lo-.03;L=[np.arange(lo[i],o.hi[i]+.03,buoc,dtype=X.F) for i in range(3)]
        o._l=(lo,np.broadcast_to(o.f(L[0][:,None,None],L[1][None,:,None],L[2][None,None,:]),[len(q) for q in L]).astype(X.F))
    lo,V=o._l;return map_coordinates(V,[(q-X.F(lo[i]))/X.F(buoc) for i,q in enumerate((x,y,z))],order=1,mode='nearest').astype(X.F)
def _hai_ben(k,B,P,y1,y2,phep,vat=0):
    """Nối (gop) hay khoét (tru) cùng một hình (x,z) ở hai hông, từ |y|=y1 tới |y|=y2."""
    for q in(-1,1): k=phep(k,B.dun(P,min(q*y1,q*y2),max(q*y1,q*y2),vat=vat))
    return k

# ---------------- kính PSO chân kẹp hông (dùng chung với SVD, RPK) ----------------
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
def pso(truc=(.2,-.17,.8),net=False,goc=(0,0,0)):
    """Điểm gọi cho luồng khác: PK['hong']={'pso':lambda:ak_47.pso(truc)}; NET['hong_pso']=lambda:ak_47.pso(truc,True)."""
    kinh_pso(Net(goc) if net else Nhe(goc),truc)

# ---------------- báng ----------------
VAN_GO=((None,'R_go'),((5,(.7,3,14),1.4),'R_go2'),((17,(.6,3,15),2.0),'R_go3'))
def _dom(hat,tl,nguong):
    import numpy as np
    g=np.random.default_rng(hat);Wv=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
    def f(x,y,z):
        v=0
        for w,p in Wv: v=v+np.sin(X.F(w[0])*x+X.F(w[1])*y+X.F(w[2])*z+X.F(p))
        return X.F(nguong)-v
    return f
def _go(B,ten,k,hat=0):
    """Gỗ: bản nhẹ một màu; bản nét chồng ba lớp vỏ ba màu thành mảng loang (cách của kar98k.py)."""
    if not B.net: B.ra(ten,'R_go',k);return
    import numpy as np
    for i,(d,ch) in enumerate(VAN_GO):
        t=X.F(.002*(len(VAN_GO)-1-i));f=_dom(d[0]+hat,*d[1:]) if d else None
        q=X.S((lambda x,y,z,t=t,f=f:k.f(x,y,z)+t+np.clip(X.F(.02)*f(x,y,z),0,X.F(.012))) if f else (lambda x,y,z,t=t:k.f(x,y,z)+t),k.lo,k.hi)
        B.ra(ten+str(i),ch,q,.0075,90000)
def bang_go(B):
    """Báng gỗ đẽo nhiều mặt: gáy thẳng có mặt vát sáng, sống báng dốc xuống cổ thắt rồi loe ra ôm mặt sau thân; má dưới cong; đế thép mỏng tối; chuôi hai bậc có lỗ bu lông; khoen chữ D."""
    # nửa phải từ trên xuống: (mép mặt trên), (chân mặt vát), (bụng), (mép dưới hông), (đáy)
    def g(a,b,c,d,e): R=[a,b,c,d,e];return [(-y,z) for y,z in R]+[(y,z) for y,z in R[::-1]]
    T=[(-1.9,g((.1,.1),(.17,.02),(.182,-.38),(.166,-.68),(.085,-.845))),
       (-1.5,g((.1,.103),(.17,.028),(.198,-.2),(.168,-.575),(.08,-.75))),
       (-1.1,g((.1,.095),(.17,.032),(.178,-.33),(.168,-.452),(.078,-.62))),
       (-.78,g((.098,.092),(.165,.036),(.182,-.13),(.16,-.352),(.076,-.512))),
       (-.6,g((.098,.0),(.158,-.055),(.16,-.2),(.152,-.305),(.078,-.455))),
       (-.44,g((.1,-.012),(.146,-.06),(.157,-.13),(.146,-.27),(.09,-.402))),
       (-.2,g((.112,.05),(.148,.0),(.152,-.17),(.15,-.285),(.105,-.335))),
       (.004,g((.13,.1),(.158,.085),(.158,-.12),(.158,-.29),(.135,-.314)))]
    k=B.loft(T)
    k=B.gop(k,B.hop(-.03,.18,-.12,.12,-.285,.0,.008),B.hop(-.03,.33,-.12,.12,-.285,-.085,.008))                     # chuôi hai bậc
    k=B.tru(k,B.tien([(.2,.034),(.4,.034)],(0,0,-.18),n=8))
    _go(B,'go',k)
    P=[(.1,.103),(.17,.024),(.184,-.38),(.168,-.68),(.088,-.848)];P=[(-y*1.02,z*1.006) for y,z in P]+[(y*1.02,z*1.006) for y,z in P[::-1]]
    t=[(y*.93,-.37+(z+.37)*.965) for y,z in P]
    d=B.loft([(-1.955,t),(-1.94,P),(-1.892,P)])
    for z in(-.02,-.7): d=B.gop(d,B.tien([(-1.963,.018),(-1.957,.026),(-1.95,.026)],(0,0,z),'x',8))
    if B.net: _khe(d,X.tien([(-1.97,.07),(-1.94,.07)],(0,0,-.36),'x',.001));_khe(d,X.hop(-1.97,-1.94,-.004,.004,-.045,.005,.001))
    B.ra('de_bang','R_cao_su',d,.004,4000)
    v=[(-1.49,-.7),(-1.56,-.735),(-1.6,-.81),(-1.59,-.865),(-1.555,-.872),(-1.4,-.785),(-1.385,-.735),(-1.395,-.66)]
    kh=B.gop(B.dun(_dai(v,.0125),-.0125,.0125),B.hop(-1.52,-1.38,-.035,.035,-.715,-.65,.006))
    B.ra('khoen','R_thep',kh,.003,1500)
def bang_gap(B):
    """Báng gập: khối bản lề hai má có khe, trục tròn to hai bậc bên phải; hai thanh dập song song hai bên có rãnh, đinh tán; đế vai chữ U bằng dải thép uốn, hai tai nhô lên trên thanh."""
    k=B.dun(H.cham([(-.355,.05),(.06,.05),(.06,-.262),(-.06,-.302),(-.27,-.302),(-.355,-.22)],.012),-.16,.16,vat=.014)
    k=B.tru(k,B.hop(-.2,.1,-.092,.092,-.5,.3))                                                                      # khe giữa hai má
    k=B.tru(k,B.tien([(-.13,.036),(.3,.036)],(-.05,0,-.1),'y',8))                                                    # lỗ chốt trên hai má
    k=B.gop(k,B.tien([(-.232,.075),(-.22,.088),(-.196,.088),(-.195,.128),(-.185,.138),(-.15,.138)],(-.262,0,-.16),'y',12),B.tien([(.15,.1),(.185,.1),(.195,.09)],(-.262,0,-.16),'y',10))
    for q in(-1,1):                                                                                                 # hai thanh dập, xòe nhẹ về sau
        P=[(-.24,-.09),(-.52,-.1),(-.6,-.072),(-1.84,-.03),(-1.9,-.032),(-2.0,-.06),(-2.09,-.045),(-2.17,-.015),(-2.2,-.22),(-2.13,-.2),(-2.03,-.185),(-1.8,-.193),(-.6,-.22),(-.5,-.237),(-.24,-.235)]
        if q>0: P=[(-.24,-.075),(-.52,-.085),(-.6,-.055),(-1.84,-.035),(-1.9,-.04),(-2.0,-.065),(-2.09,-.05),(-2.17,-.015),(-2.2,-.2),(-2.13,-.18),(-2.03,-.18),(-1.8,-.18),(-.6,-.195),(-.5,-.21),(-.24,-.21)]
        t=B.dun(P,-.028,.028,vat=.008)
        for a,b in((-1.62,-1.36),(-.93,-.68)): t=B.tru(t,B.dun(H.cham([(a,-.105-(a+2)*.02),(b,-.105-(b+2)*.02),(b,-.15-(b+2)*.02),(a,-.15-(a+2)*.02)],.015),-.1,-.008))    # rãnh dập mặt ngoài
        t=B.tru(t,B.dun([(-1.75,-.06),(-.62,-.095 if q<0 else -.085),(-.62,-.185 if q<0 else -.145),(-1.75,-.155 if q<0 else -.135)],.0,.1))                              # lòng máng mặt trong
        for x,z,r in((-2.13,-.105,.036),(-1.914,-.115,.026),(-1.744,-.118,.02),(-.575,-.165,.024)): t=B.gop(t,B.tien([(-.045,r*.5),(-.038,r),(-.02,r)],(x,0,z),'y',8))
        k=B.gop(k,_xoe(B,t,q))
    # đế vai: dải uốn chữ U nhìn từ sau, cắt theo dáng nhìn ngang
    U=[(-.232,.2),(-.235,-.35),(-.228,-.6),(-.2,-.76),(-.13,-.86),(-.02,-.885),(.08,-.84),(.155,-.72),(.2,-.55),(.232,-.3),(.235,.2)]
    u=B.dun(_dai(U,.02),-2.5,-1.95,'x')
    u=B.giao(u,B.dun([(-2.235,.105),(-2.225,.135),(-2.185,.13),(-2.16,.0),(-2.12,-.06),(-2.11,-.19),(-2.15,-.24),(-2.165,-.34),(-2.17,-.62),(-2.175,-.8),(-2.18,-1.0),(-2.31,-1.0),(-2.29,-.8),(-2.255,-.6),(-2.235,-.3),(-2.24,.04)],-.4,.4))
    k=B.gop(k,u)
    B.ra('bang_gap','R_thep',k,.004,16000)
def _xoe(B,t,q):
    """Đặt một thanh báng gập vào bên q (-1 phải, 1 trái), mặt ngoài quay ra: y = q*(0,15 + 0,042*(-x))."""
    if not B.net:
        t.data.transform(Matrix(((1,0,0,0),(-q*.042,-q,0,q*.146),(0,0,1,0),(0,0,0,1))))
        if q>0: t.data.flip_normals()
        return t
    F=X.F;return X.S(lambda x,y,z:_diem(t,*__import__('numpy').broadcast_arrays(x,-F(q)*(y-F(q*.146)+F(q*.042)*x),z)),[t.lo[0],-.3,t.lo[2]],[t.hi[0],.3,t.hi[2]])
def bang_ong(B):
    """Báng rút: ống đệm to đầu hở có cổ thắt và vành, bụng ống có gờ bậc; thân báng má tròn nhiều mặt có hai khe dài; khung tam giác có thanh chéo khoét, cần gạt, ô lõm; đệm vai cong."""
    c=(0,0,-.06)
    k=B.tien([(-1.2,.142),(-.255,.142),(-.245,.128),(-.2,.128),(-.185,.158),(.025,.158),(.035,.15)],c,n=12)
    k=B.tru(k,B.tien([(-.1,.12),(.1,.12)],c,n=12))                                                                # lòng ống ở đầu hở
    k=B.gop(k,B.dun([(-1.0,-.12),(-1.0,-.225),(-.76,-.225),(-.72,-.262),(-.5,-.262),(-.41,-.222),(-.262,-.222),(-.262,-.12)],-.065,.065,vat=.012))
    B.ra('ong_dem','R_thep',k,.004,8000)
    def s(zt,zb,m=1): R=[(.055,zt),(.125,zt-.055),(.168,zt-.16),(.168,zt-.27),(.12,zb)];return [(-y*m,z) for y,z in R]+[(y*m,z) for y,z in R[::-1]]
    n=B.loft([(-2.12,s(.165,-.24)),(-.76,s(.118,-.25)),(-.705,s(.112,-.225,.985))])
    n=B.tru(n,B.dun([(-.9,-.4),(-.715,-.205),(-.69,-.1),(-.67,.0),(-.66,.3),(-.5,.3),(-.5,-.4)],-.3,.3))               # đầu má cắt cong
    n=B.tru(n,B.dun([(-2.3,-.2),(-1.05,-.225),(-.85,-.232),(-.8,-.4),(-2.3,-.4)],-.3,.3))
    for a,b,z in((-1.97,-1.735,-.075),(-1.225,-.99,-.105)): n=_hai_ben(n,B,H.cham([(a,z+.028),(b,z+.02),(b,z-.03),(a,z-.022)],.01),.115,.3,B.tru)
    kh=B.dun([(-.83,-.2),(-.845,-.235),(-1.76,-.885),(-1.87,-.985),(-2.04,-.99),(-2.13,-.86),(-2.12,-.15)],-.082,.082,vat=.012)
    kh=B.tru(kh,B.dun([(-1.905,-.35),(-1.83,-.235),(-1.33,-.235),(-1.33,-.33),(-1.79,-.7),(-1.86,-.725)],-.2,.2))         # cửa sổ to
    kh=B.tru(kh,B.dun([(-1.71,-.72),(-1.69,-.665),(-1.545,-.55),(-1.52,-.59)],-.2,.2))                                 # khe thủng thanh chéo
    for P in([(-1.215,-.235),(-1.06,-.243),(-1.21,-.38)],[(-2.03,-.38),(-1.95,-.38),(-1.92,-.8),(-1.99,-.8)],[(-1.47,-.5),(-1.32,-.385),(-1.32,-.46),(-1.45,-.555)]): kh=_hai_ben(kh,B,P,.045,.3,B.tru)
    kh=B.tru(kh,B.tien([(-.2,.026),(-.06,.026)],(-1.98,0,-.295),'y',8),B.tien([(.06,.026),(.2,.026)],(-1.98,0,-.295),'y',8))
    n=B.gop(n,kh)
    n=B.gop(n,B.dun([(-1.8,-.352),(-1.66,-.245),(-1.4,-.2),(-1.3,-.22),(-1.33,-.29),(-1.5,-.3),(-1.745,-.39)],-.055,.055,vat=.012))    # cần gạt
    B.ra('than_bang','R_nhua',n,.004,14000)
    P=[(-2.09,.15),(-2.16,.145),(-2.225,.09),(-2.262,-.0),(-2.272,-.08),(-2.235,-.3),(-2.17,-.6),(-2.148,-.84),(-2.12,-.945),(-2.05,-.995),(-1.96,-.995),(-2.02,-.8),(-2.07,-.45),(-2.09,-.1)]
    d=B.dun(P,-.172,.172,vat=.03)
    if B.net: _khe(d,X.dun(_dai([(-2.13,.2),(-2.19,-.05),(-2.14,-.5),(-2.08,-1.0)],.004),-.3,.3,'y',.001))
    B.ra('dem_vai','R_cao_su',d,.004,5000)

# ---------------- ốp lót tay ----------------
X_OP2=4.66        # đầu trước ốp gỗ, ốp nhựa (sát buồng khí)
def _op_duoi(B,cam,sau=0):
    """Nửa dưới: máng rỗng ôm nòng, hai vách đứng ở đoạn sau hở trên, bụng phình ở đuôi rồi thắt lại, mặt cầm chéo nổi hai bên."""
    def s(zt,zb,w,b=.13): R=[(w-.012,zt),(w,zt-.012),(w,min(zb+b,zt-.03)),(w*.74,zb+.035),(w*.36,zb)];return [(-y,z) for y,z in R]+[(y,z) for y,z in R[::-1]]
    T=[(X_OP-sau,s(.184,-.215,.178,.1)),(3.14-sau,s(.19,-.285,.186,.14)),(3.2-sau*.6,s(.19,-.305,.19,.15)),(3.3,s(.19,-.283,.19,.14)),(3.42,s(.19,-.24,.19,.13)),(3.62,s(.192,-.215,.19)),(4.2,s(.192,-.21,.19)),(X_OP2-.06,s(.192,-.19,.188))]
    k=B.loft(T)
    if cam:
        def m(d): return [(-.17,.125),(-.186-d,.05),(-.186-d,-.06),(-.17,-.125),(-.12,-.125),(-.12,.125)]
        for q in(-1,1):
            L=[(3.53,m(0)),(3.66,m(.027)),(4.25,m(.027)),(4.36,m(0))];k=B.gop(k,B.loft(L if q<0 else [(x,_soi(P)) for x,P in L]))
    lg=[(-.147,.4),(-.147,.0),(-.125,-.08),(-.08,-.13),(.08,-.13),(.125,-.08),(.147,.0),(.147,.4)]
    return B.tru(k,B.dun(lg,2.9,5,'x'))
def _op_tren(B,x1,x2,d=0):
    """Nửa trên: nửa ống nhiều mặt ôm ống khí, rỗng suốt. d: nới ra (vành thép)."""
    R=[(.19+d,.206),(.19+d,.29),(.166+d,.346),(.115+d*.7,.4+d*.7),(.05,.427+d)];r=[(.05,.394),(.105,.365),(.137,.31),(.147,.27),(.147,.206)]
    P=R+[(-y,z) for y,z in R[::-1]]+[(-y,z) for y,z in r[::-1]]+r
    return B.dun(P,x1,x2,'x')
def _vanh_dau(B,m='R_thep',sau=2.99):
    """Vành đầu ốp: vòng bầu dục kín ôm cả hai nửa, có khe hở ngang đúng đường nối."""
    R=[(.196,.0),(.196,.29),(.171,.35),(.118,.406),(.052,.434)];D=[(.075,-.192),(.146,-.155),(.196,-.062)]
    P=D+R;P=P+[(-y,z) for y,z in P[::-1]]
    tr=[(.075,-.135),(.12,-.09),(.147,-.0),(.147,.275),(.13,.325),(.1,.365),(.05,.393)];tr=tr+[(-y,z) for y,z in tr[::-1]]
    v=B.tru(B.dun(P,X_OP2-.064,X_OP2,'x',vat=.008),B.dun(tr,X_OP2-.2,X_OP2+.2,'x'))
    v=B.tru(v,B.hop(X_OP2-.2,X_OP2+.2,-.3,.3,.19,.207))
    B.ra('vanh',m,v,.003,4000)
    B.ra('tai_sau',m,B.hop(sau,X_OP+.03,-.15,.15,-.145,-.005,.006),.003,800)                                        # tai thép đuôi ốp, gài vào chân bệ thước ngắm
def op_go(B):
    """Ốp gỗ: hai nửa ôm thành ống bầu, hai khe thông hơi dài trên đường nối, mặt cầm chéo, vành thép hai đầu nửa trên."""
    k=_op_duoi(B,True);t=_op_tren(B,3.63,X_OP2-.06)
    for a,b in((3.745,4.01),(4.23,4.505)):
        P=H.cham([(a,.168),(b,.168),(b,.236),(a,.236)],.022);k=B.tru(k,B.dun(P,-.3,.3));t=B.tru(t,B.dun(P,-.3,.3))
    k=B.gop(k,B.tien([(-.2,.012),(-.19,.02),(-.1,.02)],(4.51,0,-.07),'y',6)) if B.net else k
    _go(B,'op_duoi',k,3);_go(B,'op_tren',t,9)
    B.ra('vanh_sau','R_thep',_op_tren(B,3.585,3.632,.008),.003,2500)
    _vanh_dau(B)
def op_nhua(B):
    """Ốp nhựa: cùng dáng, gân dọc ở nửa sau (hai gân trên chạy dài), khe thông hơi đứng gần đầu, khuyết thông hơi trên đường nối."""
    k=_op_duoi(B,False,.045);t=_op_tren(B,3.63,X_OP2-.06)
    for a,b in((3.74,3.98),(4.24,4.49)): t=B.tru(t,B.dun([(a,.15),(b,.15),(b,.2),(b-.05,.236),(a+.05,.236),(a,.2)],-.3,.3))
    for i in range(6): k=_hai_ben(k,B,[(3.13,.164-i*.05),(3.57 if i>1 else 4.22,.164-i*.05),(3.57 if i>1 else 4.22,.138-i*.05),(3.13,.138-i*.05)],.166,.3,B.tru)
    for i in range(4): k=_hai_ben(k,B,[(4.262+i*.062,.15),(4.292+i*.062,.15),(4.292+i*.062,.05),(4.262+i*.062,.02)],.12,.3,B.tru)
    k=_hai_ben(k,B,H.cham([(4.525,.14),(4.565,.14),(4.565,-.03),(4.525,-.03)],.008),.165,.3,B.tru)
    B.ra('op_duoi','R_nhua',k,.004,12000);B.ra('op_tren','R_nhua',t,.004,6000)
    B.ra('vanh_sau','R_nhua',_op_tren(B,3.57,3.632,.008),.003,2500)
    _vanh_dau(B,'R_nhua')
RAY_OP=dict(x1=X_OP+.01,x2=5.44,z=.145)
def op_ray(B):
    """Ốp ray: ống tám cạnh thành mỏng, rỗng suốt, mười lỗ tròn to trên mặt vát trên mỗi bên; bốn thanh ray răng dày, hai đầu ray hông là khối liền. Cao và rộng hơn ảnh 10% để trùm ống khí."""
    x1,x2=RAY_OP['x1'],RAY_OP['x2']
    def s(d): return [(.212-d,.225-d*.4),(.118-d*.35,.366-d),(-.118+d*.35,.366-d),(-.212+d,.225-d*.4),(-.212+d,.01+d*.4),(-.118+d*.35,-.128+d),(.118-d*.35,-.128+d),(.212-d,.01+d*.4)]
    k=B.dun(s(0),x1,x2,'x')
    k=B.tru(k,B.dun(s(.03),x1-.2,x2+.2,'x'))
    a=math.degrees(math.atan2(.141,.094))
    for i in range(10):
        for q in(-1,1):                                                                                             # lỗ tròn thẳng góc mặt vát
            o=B.tien([(-.06,.07),(.06,.07)],(x1+.225+i*.2215,0,0),'z',8)
            k=B.tru(k,_nghieng(B,o,q*(90-a),q*.165,.2955))
    k=B.gop(k,B.dun([(-.062,.35),(.062,.35),(.062,.408),(-.062,.408)],x1,x2,'x'),B.dun([(-.062,-.115),(-.062,-.152),(.062,-.152),(.062,-.115)],x1,x2,'x'))   # cổ ray trên, dưới
    for q in(-1,1): k=B.gop(k,B.hop(*((x1,x2)),*sorted((q*.2,q*.216)),.013,.222))
    B.ra('vo_ray','R_nhua',k,.004,16000)
    r=None
    def rang(P):
        nonlocal r
        for p in P: B.ra('rang','R_nhua',p,.004,300)
    n=17;b=(x2-x1-.34)/n
    rang([B.hop(x1+.17+b*(i+.22),x1+.17+b*(i+.78),-.1,.1,.398,.45) for i in range(n)]+[B.hop(x1,x1+.15,-.1,.1,.398,.452),B.hop(x2-.15,x2,-.1,.1,.398,.452)])
    for q in(-1,1): rang([B.hop(x1+.2+(x2-x1-.4)/16*(i+.22),x1+.2+(x2-x1-.4)/16*(i+.74),*sorted((q*.208,q*.243)),.0,.23) for i in range(16)]+[B.hop(u,v,*sorted((q*.208,q*.245)),-.004,.232) for u,v in((x1,x1+.18),(x2-.18,x2))])
    rang([B.hop(x1+.1+(x2-x1-.2)/20*(i+.22),x1+.1+(x2-x1-.2)/20*(i+.72),-.095,.095,-.183,-.145) for i in range(20)])
def _nghieng(B,o,goc,y,z):
    """Xoay khối dựng quanh gốc theo trục X rồi dời tới (y,z)."""
    a=math.radians(goc)
    o.data.transform(Matrix.Translation((0,y,z))@Matrix.Rotation(-a,4,"X"));return o                                # ốp ray in từ chính nó nên chỉ có bản nhẹ

# ---------------- băng đạn: số đo trong ảnh nhân 1,15 cho vừa hốc băng của thân ----------------
BX,BZ,BW=X_BANG-.29,Z_DAY+.165,.097       # góc trên sau của băng, nửa bề dày
SAU=[(0,0),(-.045,-.24),(-.062,-.4),(-.072,-.6),(-.055,-.85),(.0,-1.1),(.1,-1.38),(.23,-1.66),(.345,-1.87),(.46,-2.05)]
TRUOC=[(.545,-.158),(.55,-.28),(.552,-.43),(.562,-.6),(.62,-.84),(.7,-1.05),(.79,-1.25),(.885,-1.45),(.935,-1.55),(.985,-1.64)]
def _bp(P): return [(BX+x,BZ+z) for x,z in P]
def _tb(i,t): a,b=SAU[i],TRUOC[i];return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
def _doc(i1,i2,t,d,ds=0):
    """Dải dọc thân băng ở phần t (0 mép sau, 1 mép trước) từ trạm i1 tới i2, nửa rộng d."""
    return _bp([_tb(i,t-d) for i in range(i1,i2+1)]+[_tb(i,t+d) for i in range(i2,i1-1,-1)])
def _mieng(B,k,y=BW):
    """Miệng băng: lòng máng dốc theo mặt trên, hai môi kẹp nửa sau cao hơn, thấy viên đạn."""
    k=B.tru(k,B.dun(_bp([(.03,.1),(.03,-.11),(.51,-.235),(.51,.1)]),-.047,.047))
    k=B.tru(k,B.dun(_bp([(.33,.1),(.345,-.128),(.8,-.225),(.8,.1)]),-y-.05,y+.05))                                    # nửa trước hạ thấp một bậc
    return k
def _vien(B):
    d=_xoay_y(B,B.tien([(0,.034),(.02,.04),(.3,.04),(.33,.028),(.36,.028),(.4,.024),(.44,.008)],(BX+.06,0,BZ-.045),'x',8),-14.5,(BX+.06,BZ-.045))
    B.ra('vien_dan','R_dong',d,.003,1500)
def _vau(B,k):
    """Vấu sau cho lẫy giữ băng (hai bậc) và gờ trước."""
    k=B.gop(k,B.dun(_bp([(.02,-.24),(-.13,-.262),(-.206,-.31),(-.186,-.335),(-.1,-.35),(-.115,-.45),(.02,-.46)]),-.05,.05,vat=.008))
    return B.gop(k,B.dun(_bp([(.5,-.2),(.572,-.21),(.572,-.31),(.555,-.33),(.555,-.4),(.5,-.4)]),-.085,.085,vat=.006))
def _bang_dan(B,m,thep):
    k=B.dun(_bp(SAU+TRUOC[::-1]),-BW,BW,vat=.014)
    k=_mieng(B,k);k=_vau(B,k)
    if thep:
        k=B.gop(k,B.dun(_bp([(-.02,-.05),(-.075,-.3),(.37,-.402),(.37,-.13)]),-BW-.009,BW+.009,vat=.005))              # mảng dày ôm miệng, trước nó là rãnh đứng
        k=B.gop(k,B.dun(_bp([(.43,-.16),(.43,-.415),(.56,-.44),(.555,-.17)]),-BW-.007,BW+.007,vat=.005))
        for t in(.22,.38,.54): k=_hai_ben(k,B,_doc(3,7,t,.028),BW-.01,BW+.013,B.gop)                               # ba gân nổi dài
        k=_hai_ben(k,B,_doc(2,7,.7,.022),BW-.012,BW+.05,B.tru)                                                        # rãnh dài trước ba gân
        k=_hai_ben(k,B,_bp([(.34,-1.8),(.84,-1.44),(.865,-1.475),(.365,-1.84)]),BW-.01,BW+.013,B.gop)                # hai gân ngang gần đế
        k=_hai_ben(k,B,_bp([(.4,-1.92),(.72,-1.685),(.74,-1.715),(.42,-1.955)]),BW-.01,BW+.013,B.gop)
    else:
        k=B.gop(k,B.dun(_bp([(-.02,-.05),(-.075,-.3),(.56,-.44),(.555,-.17)]),-BW-.006,BW+.006,vat=.004))
        k=_hai_ben(k,B,_doc(1,8,.68,.03),BW-.012,BW+.05,B.tru)                                                        # rãnh dài
        g=[_tb(i,.8) for i in range(2,6)]+[(.58,-1.12),(.735,-1.05)]+[_tb(i,1.035) for i in range(4,1,-1)]
        k=B.gop(k,B.dun(_bp(g),-BW-.008,BW+.008,vat=.006))                                                            # sống trước dày, dừng thành bậc
        if B.net:
            for x,z in((.55,-.56),(.62,-.95)): _khe(k,X.tien([(-BW-.05,.016),(-BW+.0,.016)],(BX+x,0,BZ+z),'y',.001))
    a,b=SAU[-1],TRUOC[-1];ux,uz=(b[0]-a[0]),(b[1]-a[1]);l=math.hypot(ux,uz);ux/=l;uz/=l;nx,nz=uz,-ux                   # đế băng
    P=lambda s,h:(a[0]+ux*s+nx*h,a[1]+uz*s+nz*h)
    d=B.dun(_bp([P(-.015,-.03),P(l+.02,-.03),P(l+.035,-.005),P(l+.035,.05),P(-.02,.05),P(-.03,0)]),-BW-.012,BW+.012,vat=.01)
    B.ra('than_bang',m,k,.004,12000);B.ra('de_bang','R_thep',d,.004,2000);_vien(B)
def dan_thep(B): _bang_dan(B,'R_thep',True)
def dan_bakelit(B): _bang_dan(B,'R_bakelit',False)
def dan_trong(B):
    """Trống đạn: cổ hộp dốc trên có môi và rãnh đứng, vai trước vát xuống mặt trống; trống nhiều mặt quay theo trục dọc súng như ảnh, ba rãnh vòng, chốt có ba khía, mặt trước hai vòng nổi và trục tròn."""
    zc=BZ-1.137;xb=BX+.5;xa=BX-.085;R=.7
    k=B.dun(_bp([(0,0),(-.055,-.2),(-.09,-.33),(-.1,-.62),(.44,-.75),(.52,-.68),(.52,-.45),(.535,-.158)]),-BW,BW,vat=.012)
    k=_mieng(B,k)
    k=B.gop(k,B.dun(_bp([(.02,-.2),(-.13,-.215),(-.187,-.255),(-.165,-.36),(-.115,-.385),(-.12,-.43),(-.175,-.46),(-.165,-.53),(.02,-.56)]),-.05,.05,vat=.008))
    k=_hai_ben(k,B,_bp([(.345,-.1),(.385,-.1),(.36,-.52),(.32,-.52)]),BW-.02,BW+.05,B.tru)                              # rãnh đứng trên cổ
    t=B.tien([(xa,R-.05),(xa+.04,R),(xa+.13,R),(xa+.142,R-.018),(xa+.154,R),(xa+.255,R),(xa+.267,R-.018),(xa+.279,R),(xa+.44,R),(xa+.452,R-.018),(xa+.464,R),(xb-.02,R),(xb,R-.025),
              (xb+.002,.42),(xb+.014,.405),(xb+.016,.28),(xb+.028,.265),(xb+.03,.135),(xb+.072,.135),(xb+.08,.125),(xb+.081,.075),(xb+.105,.068)],(0,0,zc),n=18)
    k=B.gop(k,t)
    k=B.gop(k,B.dun([(-.09,BZ-.4),(-.09,zc+R-.12),(.09,zc+R-.12),(.09,BZ-.4)],BX+.4,BX+.535,'x',vat=.01))                 # vai cổ trước mặt trống
    o=B.gop(B.dun(H.cham([(-.17,-.13),(.17,-.13),(.17,.13),(-.17,.13)],.03),R-.05,R+.035,'z',vat=.01),*[B.hop(.045+i*.045,.065+i*.045,-.1,.1,R+.02,R+.05) for i in range(3)])
    k=B.gop(k,_nghieng2(B,o,47,BX+.13,zc))
    if B.net:
        for q_,x_ in((.42,xb+.001),(.28,xb+.015),(.135,xb+.029),(.2,xb+.029)): _khe(k,B.tru(X.tien([(x_-.008,q_+.012),(x_+.008,q_+.012)],(0,0,zc),'x',.001),X.tien([(x_-.03,q_),(x_+.03,q_)],(0,0,zc),'x',.001)))
    B.ra('trong','R_nhua',k,.004,16000);_vien(B)
def _nghieng2(B,o,goc,x,z):
    a=math.radians(goc)
    if not B.net: o.data.transform(Matrix.Translation((x,0,z))@Matrix.Rotation(a,4,'X'));return o
    f=X.F;C,Sn=math.cos(a),math.sin(a);P=[(v*C-w*Sn,v*Sn+w*C) for v in(o.lo[1],o.hi[1]) for w in(o.lo[2],o.hi[2])]
    def g(u,v,w):
        import numpy as np
        u,v,w=np.broadcast_arrays(u-f(x),v,w-f(z));return _diem(o,u,v*f(C)+w*f(Sn),-v*f(Sn)+w*f(C))
    return X.S(g,[x+o.lo[0],min(p[0] for p in P),z+min(p[1] for p in P)],[x+o.hi[0],max(p[0] for p in P),z+max(p[1] for p in P)])
def dau_tron():
    r=khop.CO_NONG[LOP][0];ong(-.1,0,r+.004,r-khop.LAN,'R_thep',10)                                  # ốc che ren, trùm cổ nòng
def dau_ruoi_bu(B):
    """Đầu nòng liền đầu ruồi: ống nối to có đoạn vát cạnh và vành, cổ thắt, tháp đầu ruồi, đầu bù giật cắt xiên."""
    r=khop.CO_NONG[LOP][0];x0=X_NONG-.145;f=x0+.8
    k=dau_ruoi(B,f,f+.265,False)
    k=B.gop(k,B.tien([(x0,.112),(x0+.012,.121),(x0+.17,.121),(x0+.18,.133),(x0+.285,.133),(x0+.292,.125),(x0+.3,.133),(x0+.61,.133),(x0+.66,.085),(x0+.95,.085)],n=12))
    k=B.gop(k,B.tien([(f+.2,.09),(x0+1.36,.092)],n=12))
    k=B.tru(k,B.tien([(x0-.05,r-khop.LAN),(X_NONG+.004,r-khop.LAN)],n=12),B.tien([(X_NONG-.02,.035),(x0+1.1,.035),(x0+1.12,.068),(x0+1.6,.068)],n=10))
    k=B.tru(k,B.dun([(x0+1.21,.1),(x0+1.355,-.03),(x0+1.5,-.03),(x0+1.5,.3),(x0+1.21,.3)],-.3,.3))                 # cắt xiên miệng
    B.ra('dau_ruoi_bu','R_thep',k,.004,9000)
PK=dict(bang=dict(go=_quanh(bang_go,'Mount_Stock'),gap=_quanh(bang_gap,'Mount_Stock'),ong=_quanh(bang_ong,'Mount_Stock')),
        op=dict(go=_quanh(op_go,'Mount_Handguard'),nhua=_quanh(op_nhua,'Mount_Handguard'),ray=_quanh(op_ray,'Mount_Handguard')),
        dan=dict(thep=_quanh(dan_thep,'Mount_Mag'),bakelit=_quanh(dan_bakelit,'Mount_Mag'),trong=_quanh(dan_trong,'Mount_Mag')),
        dau=dict(tron=dau_tron,ruoi_bu=_quanh(dau_ruoi_bu,'Mount_Muzzle')),
        hong=dict(pso=lambda:pso()))
NET={'than_may':lambda:than_may(Net(),{}),'nap':_n(nap),'khoa_nong':_n(khoa),'can_an_toan':_n(an_toan),'co':_n(co_),'lay_bang':_n(lay_bang),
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
TEN_MON={'than_may':'Thân máy','nap':'Nắp thân','khoa_nong':'Bệ khóa nòng','can_an_toan':'Cần an toàn','co':'Cò','lay_bang':'Lẫy giữ băng',
         'tay_cam':'Tay cầm gỗ','tay_cam_nhua':'Tay cầm nhựa đen','thuoc_ngam':'Thước ngắm','nong':'Nòng và khối trích khí','dai_truoc':'Đai giữ ốp trước','dau_ruoi':'Đầu ruồi','de_ray':'Đế ray kẹp hông',
         'bang_go':'Báng gỗ','bang_gap':'Báng gập','bang_ong':'Báng rút','op_go':'Ốp gỗ','op_nhua':'Ốp nhựa','op_ray':'Ốp ray bốn mặt',
         'dan_thep':'Băng đạn thép','dan_bakelit':'Băng đạn bakelit','dan_trong':'Trống đạn','dau_tron':'Ốc che ren','dau_ruoi_bu':'Đầu nòng liền đầu ruồi',
         'hong_pso':'Kính PSO kẹp hông'}
# điểm trên món -> điểm ảnh của nó trong ảnh mẫu
BAY={'dau_ruoi_bu':((X_NONG-.145,0,0),(1126,348)),'bang_go':((0,-.158,.1),(298.5,149.5)),'bang_gap':((0,-.16,-.105),(268,307)),'bang_ong':((0,0,-.06),(231,434.5)),
     'op_go':((4.655,-.195,.205),(1026,189)),'op_nhua':((4.655,-.195,.205),(993,260)),'op_ray':((5.5,-.23,.115),(1002,351)),
     'dan_thep':((BX,-BW,BZ),(287,501)),'dan_bakelit':((BX,-BW,BZ),(379,519)),'dan_trong':((BX,-BW,BZ),(509,561)),
     'hong_pso':((RAY_HONG[0]+.2+1.06,RAY_HONG[1]-.17,RAY_HONG[2]+.8),(687.5,159)),'kinh_cham_do_ong':((1.15,0,.6),(465,180)),'kinh_holo':((1.15,0,.6),(745,228)),
     'dau_giam_thanh':((X_NONG,0,0),(1095,404)),'dau_ham_giat':((X_NONG,0,0),(1055,466))}
VUNG_ANH={'bang_go':(148,108,348,212),'bang_gap':(82,238,292,342),'bang_ong':(48,374,245,490),'op_go':(895,138,1055,222),'op_nhua':(855,208,1020,293),'op_ray':(812,272,1032,378),
          'dan_thep':(274,490,366,666),'dan_bakelit':(366,508,466,692),'dan_trong':(470,553,582,712),'hong_pso':(512,106,700,226),'dau_ruoi_bu':(1115,312,1245,384)}   # khung của từng món trong ảnh mẫu
THAO={'nap':(0,0,.9),'khoa_nong':(-.2,0,1.55),'can_an_toan':(0,-.7,.3),'co':(0,0,-.75),'lay_bang':(.3,0,-.9),'tay_cam':(-.25,0,-1.0),'tay_cam_nhua':(-.25,0,-1.0),
      'thuoc_ngam':(0,0,.8),'dau_ruoi':(1.0,0,.3),'de_ray':(0,.6,.6),'bang':(-1.6,0,0),'op':(0,0,-.95),'dan':(.3,0,-1.4),'kinh':(0,0,1.4),'dau':(1.5,0,0),'hong':(0,.9,.6)}
MO={'khoa_nong':(-1.0,0,0),'nap':(-.3,0,.45),'dan':(.25,0,-.9)}
# Máy ảnh của ảnh mẫu. Mốc a: tâm miệng nòng; b: điểm trục nòng ở mặt sau thân máy.
ANH_MAU=dict(co=(1344,756),yaw=32.5,pitch=19.3,xa=100.0,nhin=(3.15,0,0),a=(X_NONG,0,0),b=(0,0,0),pa=(989,455),pb=(495,350.2),luoi=(-.2,6.4,-1.0,.6),
             den=((2.5,0,-.5),9.5),vung_than=(478,310,1000,480))
MOC=[((X_NONG,0,0),(989,455),'tâm miệng nòng'),((0,0,0),(495,350.2),'trục nòng ở mặt sau thân máy'),
     ((2.53,-W,-.253),(682.5,417),'góc dưới trước bên phải hộp thân'),((2.53,W,-.253),(698.5,409.5),'góc dưới trước bên trái hộp thân'),
     ((0,-W,-.314),(488,381.5),'góc dưới sau hộp thân'),((2.465,-.16,.53),(677,347),'núm phải con trượt'),((2.465,.16,.53),(691,341),'núm trái con trượt'),
     ((X_DAI+.04,0,-.2),(808,434),'đáy đai giữ ốp trước')]

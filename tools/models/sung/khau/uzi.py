"""Khẩu số 4: tiểu liên báng gập, băng đạn cắm trong tay cầm (Uzi là tên làm việc; tên trong game đặt sau).
Lượt 3: kiểu mặt vát, chi tiết in từ bản nét, theo chuẩn khớp của khop.py. Số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY
(thiet-ke-2/sung/20-khau/anh-mau/04-uzi.png) qua máy ảnh ANH_MAU. x = 0 ở mặt sau thân máy, miệng nòng ngắn x = 4,4
(1 = 100 mm, súng thật cùng loại dài khoảng 440 mm không kể báng), z = 0 là trục nòng, bên phải súng là -Y.
Mỗi bộ phận viết một lần với bộ dựng B: Nhe() ra lưới vào game, Net() ra bản nét cùng số đo để in.
Bề dày ngang suy từ độ lệch giữa mép gần và mép xa của cùng một chi tiết trong ảnh.

Bộ phận gốc: than, thuoc_sau, thuoc_truoc, nap, khoa_nong, num_len_dan, khung_co, nut_chon, op_tay_cam, co, an_toan, oc_nong;
de_ray và num_ben chỉ có khi lắp kính.
Chỗ gắn: kính trên đế ray bắt lên nắp; nòng trong ốc nòng (ngắn, dài); đầu nòng dời theo nòng; băng đạn trong tay cầm;
báng ở mặt sau thân; ốp trước tựa vào ốc nòng.
- Hai ốp trước chỉ đi cùng nòng dài; ốp trùm ốc nòng, vách trong tựa vào mặt ốc.
- Ảnh mẫu không có ray: đế ray là phần thêm. Đế ray che rãnh của núm lên đạn, nên khi có kính núm chuyển sang hông trái như bản nắp phẳng ngoài đời.
- Báng gập có hai món cùng hình: 'gap' mở ra, 'gap_lai' gập sát hông phải.
- Mặt trái theo súng thật (gân dài, nút chọn chế độ bắn, không cửa thoát vỏ); ảnh mẫu không cho thấy mặt này.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề ngang (y) và cả mặt trái suy từ súng thật cùng loại, ảnh mẫu chỉ cho một góc nhìn.
- Hình tròn lớn (ốc nòng 16 cạnh, nòng 12 cạnh) thấy rõ mặt vát; ảnh mẫu mịn hơn ở ốc nòng và miệng nòng.
- Khía nhám của ốc nòng và núm lên đạn chỉ là nét in, thưa hơn ảnh mẫu (28 rãnh thay cho chừng 40) để còn đọc được ở cỡ ảnh in.
- Đầu ren của nòng dài thu ngắn, vì phần ngoài cùng phải là cổ nòng chuẩn và vòng che ren.
- Báng gập lại chắn trước cửa thoát vỏ: chỉ dùng lúc cất súng.
- Ốp khía dọc và báng gỗ phóng to 1,15 và 1,12 so với tỉ lệ vẽ trong ảnh, để khớp cỡ thân; hai lớp vỏ của ảnh so vì thế lệch chừng đó."""
from kit import *
import math
import numpy as np
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from shapely.geometry import LineString,Polygon
TEN_KHAU='Tiểu liên báng gập, băng đạn trong tay cầm (Uzi, tên làm việc)';DAI=4.4
LOP='lien'
VAT_LIEU_RIENG={'R_thep':dict(ten='Blued Steel',kieu='thep',mau='6B6B6A'),'R_nap':dict(ten='Cover Steel',kieu='thep',mau='6E6F6E'),'R_nong':dict(ten='Bare Barrel Steel',kieu='thep',mau='92918C'),
 'R_nong2':dict(ten='Dark Barrel Steel',kieu='thep',mau='666663'),'R_nhua':dict(ten='Black Polymer',kieu='nhua',mau='434343'),'R_op':dict(ten='Handguard Polymer',kieu='nhua',mau='424240'),'R_nhom':dict(ten='Rail Aluminium',kieu='thep',mau='686964'),
 'R_bang':dict(ten='Magazine Steel',kieu='thep',mau='666A6E'),
 'R_go':dict(ten='Warm Walnut',kieu='go',mau='80502F',mau2='8E5C3B'),'R_go2':dict(ten='Walnut Dark',kieu='go',mau='71442A',mau2='7C4D32'),'R_go3':dict(ten='Walnut Light',kieu='go',mau='8A5A38',mau2='98663F')}
S,SN,B_,N,NO,A_,D_='R_thep','R_nap','R_nong','R_nhua','R_op','R_nhom','R_bang'
W=.195                                             # nửa bề dày thân máy
# ---------------- chuẩn khớp ----------------
Z_O=-1.284;X_O=1.4735                              # miệng ổ băng đạn ở đáy tay cầm, tâm ổ theo trục x
X_NONG=dict(ngan=4.4,dai=5.72)                     # miệng của từng nòng
KHOP=dict(dan=dict(sau=.875,rong=(.150,.104)),     # lòng ổ 30 x 20,8 mm, sâu 87,5 mm
          bang=dict(sau=.235,rong=(.36,.275)),     # báng áp mặt sau thân; hai thanh của báng rút ôm hông thân tới 23 mm
          nong=dict(sau=.27,rong=(.12,.12)),       # nòng cắm vào ốc nòng
          op=dict(sau=.16,rong=(.35,.32)))         # ốp trùm ốc nòng
CHO_THEM={'op':'Mount_Handguard','nong':'Mount_Barrel'}
Z_RAY=.402
DIEM={'Mount_Optic':(1.42,0,Z_RAY),'Mount_Muzzle':(4.4,0,0),'Mount_Mag':(X_O,0,Z_O),'Mount_Stock':(0,0,.1),'Mount_Handguard':((3.865,0,0),(1,0,0),(0,0,1)),'Mount_Barrel':((3.866,0,0),(1,0,0),(0,0,1)),
      'Grip':(1.35,0,-.75),'SupportHand':(3.1,0,-.2),'MuzzlePoint':(4.4,0,0),'EjectPoint':(1.52,-.2,.17),'AimPoint':(.2,0,.47)}
DIEM_THEO={'nong':{l:{'Mount_Muzzle':(x,0,0),'MuzzlePoint':(x,0,0)} for l,x in X_NONG.items()}}
LAP_DUOC=dict(nong=['ngan','dai'],kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','giam_thanh','chup_lua','ham_giat'],dan=['ngan','vua','dai'],bang=['gap','gap_lai','go','rut','khop'],op=['gan','ray'])
MAC_DINH=dict(nong='ngan',dau='tron',dan='ngan',bang='gap')
TEN_CHO=dict(nong='Nòng',op='Ốp trước')
TEN_MON=dict(nong_ngan='Nòng ngắn',nong_dai='Nòng dài',dau_tron='Vòng che ren',dan_ngan='Băng ngắn',dan_vua='Băng vừa',dan_dai='Băng dài',bang_gap='Báng gập, mở ra',bang_gap_lai='Báng gập, gập lại',bang_go='Báng gỗ',bang_rut='Báng rút',
             bang_khop='Không báng, khoen dây đeo',op_gan='Ốp khía dọc',op_ray='Ốp ray')

# ---------------- một bộ số đo, hai bản dựng ----------------
class Nhe:
    """Bản nhẹ vào game: ít cạnh, ghép bằng boolean thật (khoi_nhe.py)."""
    net=False
    def __init__(s,goc=(0,0,0)): s.goc=Vector(goc)
    def dun(s,P,a,b,truc='y',vat=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,min(y1,y2),max(y1,y2),min(z1,z2),max(z1,z2),vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,dau=1): return H.tien(bd,tam,truc,n,dau=dau)
    def loft(s,T,bo=0,truc='x'): return H.loft(T,truc)
    gop=staticmethod(H.gop);tru=staticmethod(H.tru)
    def ra(s,ten,ch,o,co=.004,tg=0):
        goc=o.data.copy()
        for gan in(.0025,.001,.0003):                                    # gộp đỉnh gần nhau; mảnh nào quá mỏng thì gộp nhẹ tay hơn
            n,h=H.don(o,gan)
            if h==0: break
            o.data=goc.copy()
        assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(-s.goc));them(o,ch)
class Net:
    """Bản nét để in chi tiết: cùng số đo, mép bo, mặt trụ tròn (khoi_net.py)."""
    net=True
    def __init__(s,goc=(0,0,0)): s.goc=Vector(goc)
    def dun(s,P,a,b,truc='y',vat=0): return X.dun(X.pg(P),min(a,b),max(a,b),truc,max(vat,.005))
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,min(y1,y2),max(y1,y2),min(z1,z2),max(z1,z2),max(vat,.005))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,dau=1): return X.tien([(dau*t,r) for t,r in bd],tam,truc,.004)
    def loft(s,T,bo=.012,truc='x'):
        q=X.noi_mat(T,bo,.006,False)
        if truc=='x': return q
        return X.S(lambda x,y,z:np.transpose(q.f(np.transpose(z,(2,0,1)),np.transpose(x,(1,0,2)),np.transpose(y,(0,2,1))),(1,2,0)),[q.lo[1],q.lo[2],q.lo[0]],[q.hi[1],q.hi[2],q.hi[0]])
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def ra(s,ten,ch,o,co=.004,tg=8000): X.M(ten,ch,o.doi(*[-q for q in s.goc]),co,tg)
    def khe(s,k,vung,o=.0025): X.M('khe','D',PN.vet(k,vung).doi(*[-q for q in s.goc]),o,3000)      # khe mảnh: chỉ in thành nét tối
F=np.float32
def vien(L,h,x=0,z=0,n=3):
    """Hình viên thuốc dài L, cao h quanh (x, z)."""
    r=h/2;a=L/2-r;return [(x+a+r*math.sin(math.pi*i/n),z+r*math.cos(math.pi*i/n)) for i in range(n+1)]+[(x-a-r*math.sin(math.pi*i/n),z-r*math.cos(math.pi*i/n)) for i in range(n+1)]
def dai_tron(P,h,n=2):
    """Dải rộng h chạy theo đường P, hai đầu tròn."""
    return list(LineString(P).buffer(h/2,quad_segs=n,join_style=2).exterior.coords)[:-1]
def quay(P,g,c):
    r=math.radians(g);a,b=math.cos(r),math.sin(r);return [(c[0]+(x-c[0])*a-(z-c[1])*b,c[1]+(x-c[0])*b+(z-c[1])*a) for x,z in P]
def ran(s,P,buoc,sau,truc=2,pha=0.,nhon=3):
    """Rãnh song song đều nhau khắc trên khối s trong vùng P (x, z), cách nhau `buoc` theo trục (0: x, 2: z), sâu `sau`."""
    E=X._canh(X.pg(P,.004))
    def f(x,y,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];t=(x,y,z)[truc];g=(.5+.5*np.cos((t-F(pha))*F(2*math.pi/buoc)))**nhon
        return (s.f(x,y,z)+F(sau)*np.clip(-d/F(.006),0,1)*g).astype(F)
    return X.S(f,s.lo,s.hi)
def tram(s,tam,truc,a1,a2,n,buoc,sau):
    """Khía nhám hạt trám trên mặt trụ quanh `truc` (0: x, 1: y, 2: z), n rãnh một vòng mỗi chiều."""
    i,j=[(1,2),(0,2),(0,1)][truc]
    def f(*Q):
        q=[Q[k]-F(tam[k]) for k in range(3)];th=np.arctan2(q[i],q[j])*F(n);t=q[truc]*F(2*math.pi/buoc);g=np.maximum((.5+.5*np.cos(th+t))**3,(.5+.5*np.cos(th-t))**3)
        m=np.clip((q[truc]-F(a1))/F(.006),0,1)*np.clip((F(a2)-q[truc])/F(.006),0,1);return (s.f(*Q)+F(sau)*g*m).astype(F)
    return X.S(f,s.lo,s.hi)

def net_toi(B,k,vung,g,o=.0025):
    """Nét tối ở đáy rãnh khía: phần mặt khối k nằm trong hộp `vung` có g(x, y, z) dương (g tính cỡ 1/100 mm trở lên để mép nét gọn)."""
    B.khe(k,X.S(lambda x,y,z:np.maximum(vung.f(x,y,z),-g(x,y,z)).astype(F),vung.lo,vung.hi),o)
def tram_toi(tam,truc,n,buoc,ngang):
    i,j=[(1,2),(0,2),(0,1)][truc];w=math.cos(math.pi*.30)
    def g(*Q):
        q=[Q[k]-F(tam[k]) for k in range(3)];th=np.arctan2(q[i],q[j])*F(n);t=q[truc]*F(2*math.pi/buoc);return F(ngang)*(np.maximum(np.cos(th+t),np.cos(th-t))-F(w))
    return g

# ---------------- thân ----------------
CUA=(1.262,1.782,.045)                             # cửa thoát vỏ: x1, x2, mép dưới
MC=[(-.155,.332),(.155,.332),(W,.300),(W,-.075),(.17,-.1),(-.17,-.1),(-W,-.075),(-W,.300)]      # mặt cắt đuôi thân (y, z)
def dau_vit(B,x,z,y,r,loi=.013):
    for q in(-1,1): B.ra('vit','T' if B.net else S,B.tien([(-.03,r),(loi*.5,r),(loi,r*.7)],(x,q*y,z),'y',8,dau=q),.0025,900)
def than(B):
    giua=[(-.17,.296),(.17,.296),(W,.285),(W,-.075),(.17,-.1),(-.17,-.1),(-W,-.075),(-W,.285)]
    k=B.gop(B.loft([(0,no(MC,-.018)),(.02,MC),(.445,MC)]),B.loft([(.43,giua),(2.74,giua),(2.8,no(giua,-.03))]))
    d=lambda w:[(-w,-.06),(w,-.06),(w,-.125),(w-.03,-.152),(-w+.03,-.152),(-w,-.125)]
    k=B.gop(k,B.loft([(2.42,d(W-.002)),(2.74,d(W-.002)),(2.8,d(W-.03))]),B.hop(.835,1.02,-.1,.1,-.155,-.08,.008))
    k=B.tru(k,B.hop(.47,2.70,-.168,.168,-.066,.6),B.dun(H.cham([(CUA[0],.6),(CUA[0],CUA[2]),(CUA[1],CUA[2]),(CUA[1],.6)],{1:.022,2:.022}),-.4,-.1))      # lòng thân rỗng, cửa thoát vỏ khoét thật
    P=[(-.095,.175),(.095,.175),(.165,.076),(.165,-.03),(.1,-.152),(-.1,-.152),(-.165,-.03),(-.165,.076)]
    k=B.gop(k,B.loft([(2.71,no(P,-.004)),(2.79,P),(3.53,P),(3.555,no(P,-.02))]))                       # khoang nòng tám cạnh
    g=[]
    for q in(-1,1):                                                                                 # gân dập nổi
        a,b=q*(W-.012),q*(W+.026)
        L=[vien(.54,.066,.62,.132),vien(.54,.066,.62,.014)]
        if q<0: L+=[dai_tron([(1.03,.134),(1.19,.134),(1.262,.012),(1.80,.012),(1.868,.13),(2.185,.13)],.062),vien(.2,.058,1.095,.026),vien(.33,.06,2.055,.012)]
        else: L+=[vien(1.22,.066,1.61,.132),vien(1.22,.066,1.61,.014)]
        g+=[B.dun(p,a,b,vat=.016) for p in L]
        g+=[B.dun(H.cham([(2.408,-.104),(2.628,-.104),(2.628,.082),(2.408,.082)],.008),a,q*(W+.022),vat=.005)]      # khối chốt trước
    k=B.gop(k,*g)
    for q in(-1,1):
        k=B.tru(k,B.tien([(0,.060),(.1,.060)],(2.518,q*(W-.012),-.012),'y',12,dau=q))
        if B.net:
            k=X.cat(k,X.dun(X.pg([(2.415,-.097),(2.621,-.097),(2.621,.075),(2.415,.075)],.006).difference(X.pg([(2.427,-.085),(2.609,-.085),(2.609,.063),(2.427,.063)],.006)),min(q*(W+.019),q*.3),max(q*(W+.019),q*.3),'y',.001),.002)
    if B.net:
        B.khe(k,X.hop(2.735,2.742,-.3,.3,-.2,.2,.001))
        for x in(1.45,2.02): k=X.cat(k,X.tien([(-.3,.014),(.3,.014)],(x,0,-.075),'y',.001),.003)
    B.ra('than',S,k,.0042,30000)
    for q in(-1,1): B.ra('chot',S,B.tien([(-.03,.047),(.010,.047),(.014,.042)],(2.518,q*(W-.012),-.022),'y',10,dau=q),.003,900)
def thuoc_sau(B):
    tai=[(.02,.29),(.02,.462),(.13,.573),(.27,.577),(.39,.463),(.39,.29)]
    k=B.gop(B.hop(.022,.388,-.142,.142,.29,.345),*[B.dun(tai,q*.146,q*.112,vat=.008) for q in(-1,1)])
    k=B.gop(k,B.dun([(.285,.33),(.325,.405),(.388,.405),(.388,.33)],-.12,.12,vat=.006),B.dun([(.075,.33),(.075,.385),(.13,.42),(.14,.33)],-.12,.12))
    B.ra('tai',S,k,.0035,12000)
    la=B.gop(B.dun(H.cham([(-.045,.34),(.045,.34),(.045,.5),(-.045,.5)],{2:.024,3:.024}),.182,.216,'x',.005),B.hop(.13,.27,-.05,.05,.335,.37,.006),B.tien([(-.12,.02),(.12,.02)],(.2,0,.43),'y',8))
    la=B.tru(la,B.tien([(.1,.016),(.3,.016)],(0,0,.468),'x',6));B.ra('la_ngam',S,la,.003,5000)
    k=B.tien([(-.03,.072),(.02,.072),(.04,.054)],(.232,-.146,.442),'y',12,dau=-1)
    B.ra('num_chinh','T' if B.net else S,B.tru(k,B.dun(quay([(.13,.433),(.334,.433),(.334,.451),(.13,.451)],35,(.232,.442)),-.25,-.168)),.0025,3000)
    B.ra('num_trai','T' if B.net else S,B.tien([(-.03,.03),(.01,.03),(.016,.02)],(.232,.146,.442),'y',8),.0025,900)
    B.ra('chot_nho','T' if B.net else S,B.tien([(-.03,.022),(.012,.022),(.018,.014)],(.05,-.146,.345),'y',6,dau=-1),.0025,600)
def thuoc_truoc(B):
    k=B.hop(3.25,3.54,-.119,.119,.13,.322,.008)
    k=B.gop(k,*[B.dun([(3.25,.2),(3.25,.432),(3.32,.506),(3.45,.506),(3.515,.435),(3.515,.2)],q*.12,q*.086,vat=.007) for q in(-1,1)],B.hop(3.50,3.665,-.0375,.0375,.177,.287,.008))
    if B.net: B.khe(k,X.hop(3.612,3.619,-.1,.1,.1,.4,.001))
    B.ra('de',S,k,.0035,12000)
    B.ra('cot_ngam',S,B.tien([(.3,.03),(.345,.03),(.35,.018),(.452,.014)],(3.385,0,0),'z',8),.003,1200)
    for q in(-1,1): B.ra('tru',S,B.tien([(3.18,.024),(3.29,.024),(3.302,.016)],(0,q*.108,.198),n=8),.003,900)
def nap(B):
    s=lambda zt,wt,w,zv,zb:[(-wt,zt),(wt,zt),(w,zv),(w,zb+.01),(w-.01,zb),(-w+.01,zb),(-w,zb+.01),(-w,zv)]
    k=B.loft([(.43,s(.328,.15,.214,.298,.2)),(.452,s(.337,.155,.221,.303,.198)),(2.48,s(.337,.155,.221,.303,.198)),(2.79,s(.337,.115,.219,.283,.198)),(2.98,s(.302,.105,.142,.288,.11)),(3.1,s(.3,.105,.14,.286,.104)),(3.235,s(.3,.105,.14,.286,.104))])
    k=B.tru(k,B.hop(.47,2.72,-.172,.172,.0,.300),B.hop(3.0,3.3,-.112,.112,.0,.268),B.hop(CUA[0]-.012,CUA[1]+.012,-.4,-.150,.0,.6))      # lòng nắp, khuyết của cửa thoát vỏ
    k=B.tru(k,B.dun(dai_tron([(.79,0),(1.9,0)],.056,3),.327,.5,'z'),B.dun(dai_tron([(1.74,0),(2.50,0)],.056,3),.314,.5,'z'))                                 # rãnh trượt của núm lên đạn
    k=B.gop(k,B.hop(2.74,3.02,-.135,.135,.12,.285))                                                    # vách kín dưới chỗ nắp thu hẹp
    if B.net:
        B.khe(k,X.hop(1.72,2.52,-.022,.022,.30,.322,.001))
        for y in(-.067,.067): B.khe(k,X.hop(2.64,2.80,y-.003,y+.003,.3,.4,.001))
        B.khe(k,X.hop(.74,.748,-.16,.16,.3,.4,.001))
    B.ra('nap',SN,k,.004,18000)
def khoa(B):
    s=[(-.07,.288),(.12,.288),(.155,.25),(.155,-.055),(-.155,-.055),(-.155,.175),(-.118,.262)]
    k=B.tru(B.dun(s,1.225,2.60,'x',.006),B.tien([(-.3,.045),(-.10,.045)],(1.312,0,.105),'y',10))
    k=B.tru(k,B.hop(2.03,2.70,-.3,.085,.0,.4))                                                      # hốc văng vỏ ở nửa trước: khóa nòng lùi hết thì cửa thoát vỏ mới hở
    if B.net: B.khe(k,X.hop(1.74,1.746,-.2,-.1,.0,.3,.001))
    B.ra('khoa','S',k,.004,9000);B.ra('lo','D',B.tien([(-.125,.046),(-.08,.046)],(1.312,0,.105),'y',10),.004,300)
def num(B):
    k=B.tien([(.27,.03),(.33,.03),(.331,.08),(.352,.08),(.36,.066),(.372,.066),(.386,.112),(.478,.112),(.487,.102)],(2.52,0,0),'z',16)
    if B.net: k=tram(k,(2.52,0,0),2,.39,.476,20,.043,.008);net_toi(B,k,X.hop(2.4,2.64,-.12,.12,.392,.474,.001),tram_toi((2.52,0,0),2,20,.043,.005))
    k=B.tru(k,B.tien([(.435,.072),(.6,.072)],(2.52,0,0),'z',12),B.hop(2.38,2.52,-.03,.03,.435,.6),B.hop(2.52,2.7,-.03,.03,.455,.6))      # lòng núm, khe ngắm
    B.ra('num',S,k,.0028,16000)
def num_ben(B):
    """Núm lên đạn bên trái, dùng khi đế ray che rãnh trên nắp."""
    k=B.gop(B.hop(1.35,2.60,.205,.232,.215,.285,.006),B.tien([(0,.034),(.1,.034),(.105,.06),(.21,.06),(.22,.05)],(2.44,.21,.25),'y',12))
    if B.net: k=tram(k,(2.44,.21,.25),1,.115,.2,16,.04,.005);B.khe(k,X.hop(1.42,2.36,.225,.3,.243,.257,.001))
    B.ra('num',S,k,.003,8000)
def khung(B):
    k=B.dun(H.cham([(.98,-.052),(2.255,-.052),(2.255,-.302),(.98,-.297)],{0:.035,1:.04,2:.035,3:.028}),-.21,.21,vat=.012)
    k=B.gop(k,B.dun([(2.2,-.08),(2.42,-.08),(2.40,-.16),(2.31,-.27),(2.2,-.29)],-.135,.135,vat=.012))
    for q in(-1,1):
        k=B.tru(k,B.dun(vien(.72,.115,1.615,-.19,3),q*.19,q*.4))                                        # hốc dập dài trên hông
        k=B.gop(k,B.tien([(-.03,.048),(.018,.048)],(1.07,q*.21,-.185),'y',10,dau=q))
        k=B.tru(k,B.tien([(-.03,.03),(.1,.03)],(1.07,q*.21,-.185),'y',8,dau=q))
    ngoai=[(1.60,-.25),(1.60,-.575),(1.855,-.685),(2.14,-.688),(2.233,-.60),(2.233,-.25)];trong=[(1.668,-.2),(1.668,-.555),(1.873,-.65),(2.122,-.652),(2.197,-.58),(2.197,-.2)]
    k=B.gop(k,B.tru(B.dun(ngoai,-.09,.09,vat=.01),B.dun(trong,-.3,.3)))                                 # vòng cò: dải thép rộng
    g=lambda xt,w:[(1.29,-w),(xt-.035,-w),(xt,-w+.035),(xt,w-.035),(xt-.035,w),(1.29,w)]
    k=B.gop(k,B.loft([(-1.284,g(1.672,.128)),(-1.258,g(1.678,.132)),(-1.17,g(1.641,.121)),(-.25,g(1.641,.121))],.008,'z'))
    a,b=KHOP['dan']['rong'];k=B.tru(k,B.hop(X_O-a,X_O+a,-b,b,-1.5,Z_O+KHOP['dan']['sau']),B.hop(1.72,1.95,-.05,.05,-.4,-.15))      # ổ băng đạn, khe cò
    if B.net: B.khe(k,X.hop(2.2,2.206,-.3,.3,-.2,-.05,.001))
    B.ra('khung',S,k,.0042,24000)
    dau_vit(B,1.83,-.18,.19,.026);dau_vit(B,2.15,-.182,.21,.028)
    for q in(-1,1): B.ra('lo','D',B.tien([(-.028,.031),(-.012,.031)],(1.07,q*.21,-.185),'y',8,dau=q),.003,300)
def nut_chon(B):
    """Nút chọn chế độ bắn bên trái, trượt dọc trong hốc dập: sau là an toàn, giữa là từng phát (chỗ dựng), trước là liên thanh."""
    k=B.hop(1.36,1.50,.186,.236,-.225,-.155,.008)
    if B.net: k=ran(k,[(1.37,-.22),(1.49,-.22),(1.49,-.16),(1.37,-.16)],.02,.008,0)
    B.ra('nut_chon',S,k,.003,2500)
TAY=[(1.03,-.27),(1.115,-.39),(1.155,-.5),(1.152,-.65),(1.1,-.79),(1.068,-.95),(1.085,-1.12),(1.14,-1.225),(1.225,-1.268),(1.585,-1.278),(1.595,-.27)]
def op_tay(B):
    m=lambda q,z:[(q*.140,z-.016),(q*.166,z-.008),(q*.166,z+.008),(q*.140,z+.016)]
    k=B.tru(B.dun(TAY,-.152,.152,vat=.026),B.hop(1.296,1.8,-.117,.117,-1.5,-.1))                      # lòng ốp ôm ống ổ băng đạn
    if B.net:
        B.khe(k,X.hop(1.515,1.520,-.3,.3,-1.27,-.33,.001))
    B.ra('op',N,k,.0035,30000)
    P=Polygon([(1.475,-.585),(1.49,-.60),(1.49,-1.18),(1.17,-1.18),(1.125,-1.10),(1.112,-.96),(1.135,-.86),(1.215,-.79)]);G=[]      # gân ngang nổi, dựng thật
    for i in range(16):
        z=-.622-.0365*i;d=P.intersection(LineString([(0,z),(3,z)]))
        x1,x2=d.bounds[0],d.bounds[2]
        if abs(z+1.017)<.058: x1=1.25
        if abs(z+.717)<.058: x1=max(x1,1.275)
        G+=[B.loft([(x1,[(q*.140,z-.016),(q*.153,z-.014),(q*.153,z+.014),(q*.140,z+.016)]),(x1+.012,m(q,z)),(x2-.012,m(q,z)),(x2,[(q*.140,z-.016),(q*.153,z-.014),(q*.153,z+.014),(q*.140,z+.016)])],.001) for q in(-1,1)] if x2-x1>.03 else []
    for g in G: B.ra('gan',N,g,.003,500)
    for x,z in((1.215,-.717),(1.195,-1.017)):
        for q in(-1,1): B.ra('vit_op',N,B.tien([(-.03,.034),(.006,.034),(.010,.028)],(x,q*.152,z),'y',10,dau=q),.0025,600)
def co_(B):
    B.ra('co',S,B.dun([(1.775,-.25),(1.775,-.40),(1.795,-.485),(1.838,-.56),(1.898,-.62),(1.94,-.592),(1.893,-.525),(1.862,-.45),(1.852,-.36),(1.852,-.25)],-.038,.038,vat=.01),.003,4000)
def an_toan(B):
    k=B.dun([(1.05,-.40),(1.05,-.69),(1.075,-.71),(1.2,-.71),(1.2,-.40)],-.075,.075,vat=.012)
    if B.net: k=ran(k,[(1.04,-.7),(1.08,-.7),(1.08,-.45),(1.04,-.45)],.03,.006,2)
    B.ra('an_toan',S,k,.0035,4000)
def oc(B):
    k=B.tien([(3.535,.128),(3.543,.152),(3.570,.152),(3.575,.141),(3.584,.141),(3.589,.157),(3.614,.157),(3.619,.143),(3.632,.143),(3.64,.166),(3.832,.166),(3.856,.158),(3.866,.140)],n=16)
    if B.net: k=tram(k,(0,0,0),0,3.65,3.826,28,.05,.010);net_toi(B,k,X.hop(3.652,3.824,-.2,.2,-.2,.2,.001),tram_toi((0,0,0),0,28,.05,.006))
    B.ra('oc',S,k,.0028,30000)
GOC=dict(than=than,thuoc_sau=thuoc_sau,thuoc_truoc=thuoc_truoc,nap=nap,khoa_nong=khoa,khung_co=khung,nut_chon=nut_chon,op_tay_cam=op_tay,co=co_,an_toan=an_toan,oc_nong=oc)
def than_sung(co):
    B=Nhe()
    for t,f in GOC.items(): bo(t);f(B)
    if 'kinh' in co or not co:                     # đế ray chỉ có khi lắp kính (và ở thân trần để kiem_khop.py đo mặt khớp)
        bo('de_ray');khop.ray(.62,2.36,Z_RAY,S)
        B.ra('dem',S,B.hop(.64,2.34,-.09,.09,.325,.352,.005))
    if 'kinh' in co: bo('num_ben');num_ben(B)
    else: bo('num_len_dan');num(B)

# ---------------- phụ kiện: viết theo tọa độ súng, bộ dựng B dời gốc về điểm gắn ----------------
CHOT=(-.25,-.165)                                  # trục bản lề của báng gập (x, y)
def bang_gap(B,gap=False):
    k=B.gop(B.hop(-.225,-.045,-.12,.105,-.09,.29,.018),B.tru(B.hop(-.07,.008,-.09,.075,-.035,.235,.008),B.hop(-.03,-.012,-.2,-.07,.04,.16)))
    for z1,z2 in((.205,.292),(-.105,-.028)):
        k=B.gop(k,B.dun(H.cham([(-.345,-.262),(-.13,-.262),(-.06,-.11),(-.06,.02),(-.23,.02),(-.23,-.085),(-.345,-.085)],{0:.05,1:.05,6:.05}),z1,z2,'z',.01))     # hai tai ôm chốt
    if B.net: B.khe(k,X.hop(-.10,-.094,-.3,.3,-.2,.4,.001))
    B.ra('ban_le',S,k,.004,16000)
    B.ra('chot','T' if B.net else S,B.tien([(-.112,.036),(-.09,.05),(.285,.05),(.305,.036)],(CHOT[0],CHOT[1],0),'z',8),.003,2500)
    # phần gập
    h=.047;c=.02;v=[(-h+c,h),(h-c,h),(h,h-c),(h,-h+c),(h-c,-h),(-h+c,-h),(-h,-h+c),(-h,h-c)]
    thanh=lambda P:B.loft([(x,[(y,z+w) for y,w in v]) for x,z in P],.014)
    k=B.gop(thanh([(-2.33,.09),(-1.41,.095),(-1.12,.19),(-1.0,.213),(-.33,.213)]),thanh([(-2.26,-.575),(-1.41,-.235),(-1.12,-.082),(-1.0,-.045),(-.33,-.045)]))
    k=B.gop(k,B.dun([(-.47,-.085),(-.30,-.085),(-.30,.255),(-.47,.255)],-.05,.05,vat=.012),B.hop(-.365,-.285,-.2,.045,-.02,.198,.012),B.tien([(-.02,.078),(.198,.078)],(CHOT[0],CHOT[1],0),'z',8))
    k=B.gop(k,B.dun(H.cham([(-1.55,.165),(-1.385,.175),(-1.295,-.28),(-1.455,-.325)],.03),-.066,.066,vat=.014))
    k=B.gop(k,B.dun(H.cham([(-2.425,.15),(-2.345,.185),(-2.295,.185),(-2.205,-.62),(-2.245,-.625),(-2.33,-.60)],{0:.04,5:.05}),-.105,.105,vat=.022),
            *[B.dun(H.cham([(-2.35,.18),(-2.245,.185),(-2.16,-.62),(-2.25,-.62)],{1:.03,2:.03}),q*.105,q*.06,vat=.01) for q in(-1,1)])
    if B.net:
        for x in(-1.95,-.475): B.khe(k,X.hop(x,x+.006,-.2,.2,-.45,.3,.001))
    v=B.tien([(-.08,.026),(.08,.026)],(-1.425,0,-.065),'y',8)
    for o,t,ch,co,tg in((k,'khung',S,.0045,24000),(v,'dinh','T' if B.net else S,.003,900)):
        if gap:                                                                                      # xoay nửa vòng quanh chốt: (x, y) -> (2cx - x, 2cy - y)
            cx,cy=CHOT
            if B.net: o=X.S((lambda f:lambda x,y,z:f(F(2*cx)-x,F(2*cy)-y,z))(o.f),[2*cx-o.hi[0],2*cy-o.hi[1],o.lo[2]],[2*cx-o.lo[0],2*cy-o.lo[1],o.hi[2]])
            else: o.data.transform(Matrix.Translation((2*cx,2*cy,0))@Matrix.Rotation(math.pi,4,'Z'))
        B.ra(t,ch,o,co,tg)
# vân gỗ: mỗi màu là một lớp vỏ, ngoài mảng của nó thì chìm dưới lớp trước
VAN=((None,'R_go'),((5,(.9,3,13),1.2),'R_go2'),((17,(.8,3,14),1.9),'R_go3'))
def _dom(hat,tl,nguong):
    g=np.random.default_rng(hat);L=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
    def f(x,y,z):
        v=0
        for w,p in L: v=v+np.sin(F(w[0])*x+F(w[1])*y+F(w[2])*z+F(p))
        return F(nguong)-v
    return f
def _go(B,k):
    if not B.net: B.ra('go','R_go',k);return
    for i,(d,ch) in enumerate(VAN):
        t=F(.002*(len(VAN)-1-i));f=_dom(*d) if d else None
        B.ra('go%d'%i,ch,X.S((lambda x,y,z,t=t,f=f:k.f(x,y,z)+t+np.clip(F(.02)*f(x,y,z),0,F(.012))) if f else (lambda x,y,z,t=t:k.f(x,y,z)+t),k.lo,k.hi),.006,60000)
def bang_go(B):
    t=1.12;Z=lambda z:(z-.04)*t+.075;L=lambda x:-.16+(x+.21)*t                                      # ảnh vẽ nhỏ hơn thân: phóng đều 1,12
    s=lambda zt,zb,wt,p1,p2,wb:[(y*t,Z(z)) for y,z in mc10(zt,zb,wt,p1,(max(p1[0],p2[0])+.012,(p1[1]+p2[1])/2),p2,wb)]
    T=[(-2.05,.15,-.665,.045,(.112,.055),(.12,-.57),.05),(-1.13,.186,-.38,.045,(.110,.128),(.118,-.28),.05),(-1.0,.150,-.335,.05,(.104,.075),(.111,-.24),.05),(-.90,.122,-.297,.05,(.098,.045),(.107,-.21),.05),
       (-.70,.150,-.235,.05,(.095,.092),(.104,-.158),.05),(-.47,.236,-.205,.05,(.110,.168),(.114,-.15),.058),(-.32,.262,-.195,.055,(.115,.195),(.118,-.15),.065)]
    G=[(L(x),s(*r)) for x,*r in T];_go(B,B.loft(G,.012))
    d=G[0][1];B.ra('de_bang',N,B.loft([(L(-2.155),no(d,-.035)),(L(-2.125),no(d,.002)),(L(-2.045),no(d,.005))],.012),.004,8000)
    m=G[-1][1];k=B.gop(B.loft([(L(-.335),no(m,.007)),(L(-.235),no(m,.007)),(L(-.21),no(m,-.004))],.012),B.hop(L(-.23),.008,-.125,.125,-.07,.225,.008),B.hop(L(-.23),L(-.21)+.03,-.09,.09,.2,.29,.02))
    k=B.tru(k,B.tien([(-.4,.042),(-.105,.042)],(-.078,0,.08),'y',10),B.tien([(-.05,.05),(.1,.05)],(0,0,.08),'x',10))
    B.ra('khop_noi',S,k,.004,10000);B.ra('lo','D',B.tien([(-.109,.043),(-.09,.043)],(-.078,0,.08),'y',10),.004,300)
def bang_rut(B):
    kh=lambda r,h,n=6:[(-r*math.cos(math.pi*i/n),-.15+h-r+r*math.sin(math.pi*i/n)) for i in range(n+1)]+[(r*math.cos(math.pi*i/n),-.15-h+r-r*math.sin(math.pi*i/n)) for i in range(n+1)]
    x0=-1.72
    k=B.tru(B.dun(kh(.182,.52),x0,x0+.20,'x',.018),B.dun(kh(.140,.478),x0+.075,x0+.4,'x'))              # đế báng lòng máng
    k=B.gop(k,*[B.hop(x0-.012,x0+.225,q*.15,q*.262,-.045,.115,.012) for q in(-1,1)])
    if B.net: B.khe(k,X.hop(x0+.193,x0+.199,-.3,.3,-1,.6,.001))
    B.ra('de_bang',S,k,.0045,20000)
    for q in(-1,1):
        t=B.dun([(x0+.18,-.022),(.205,-.022),(.23,.003),(.23,.063),(.205,.088),(-1.02,.088),(-1.032,.056),(-1.13,.056),(-1.142,.088),(x0+.18,.088)],q*.199,q*.252,vat=.007)
        B.ra('thanh',S,B.tru(t,B.tien([(.04,.014),(.3,.014)],(.1,q*.2,.033),'y',6,dau=q)),.004,6000)
        for x in(x0+.06,x0+.15): B.ra('dinh','T' if B.net else S,B.tien([(-.02,.02),(.008,.02),(.014,.013)],(x,q*.262,.035),'y',6,dau=q),.003,500)
    s=[(-.105,.322),(.105,.322),(.165,.262),(.19,.145),(.272,.125),(.272,-.06),(.245,-.095),(-.245,-.095),(-.272,-.06),(-.272,.125),(-.19,.145),(-.165,.262)]
    k=B.loft([(-.52,no(s,-.014)),(-.505,s),(-.012,s),(.006,no(s,-.014))],.012);k=B.gop(k,B.hop(-.45,-.28,-.17,.17,-.18,-.08,.01))      # hộp trượt, chốt nhả dưới bụng
    k=B.tru(k,B.tien([(-.03,.055),(.1,.055)],(0,0,.13),'x',10))
    B.ra('hop_truot',S,k,.0042,16000)
def bang_khop(B):
    """Khớp đuôi có khoen dây đeo, dùng khi không lắp báng (đúng như thân súng trong ảnh mẫu)."""
    y=-.1;B.ra('khop',S,B.gop(B.tien([(-.05,.076),(-.04,.085),(.112,.085),(.118,.066),(.19,.066),(.2,.056)],(-.128,y,0),'z',10),B.hop(-.13,.012,y-.028,y+.045,-.035,.09,.008)),.0035,8000)
    g=LineString([(-.16,-.03),(-.185,-.075),(-.185,-.135),(-.155,-.175),(-.1,-.18),(-.045,-.15),(-.018,-.1),(.012,-.06)]).buffer(.017,cap_style=2,join_style=2)
    B.ra('khoen',S,B.dun(list(g.exterior.coords)[:-1],y-.017,y+.017,vat=.005),.003,2500)
# ---------------- băng đạn: gốc ở miệng ổ; phần trong ổ giống nhau, chỉ khác độ thò ra ----------------
def _dan(B,h,kieu):
    x0,x1=X_O-.146,X_O+.146;zt=Z_O+.845;zb=zt-h;w=KHOP['dan']['rong'][1]-.006
    a=lambda v,lx=0:[(x0+lx,-v+.012),(x0+lx+.012,-v),(x1-.032,-v),(x1,-v+.032),(x1,v-.032),(x1-.032,v),(x0+lx+.012,v),(x0+lx,v-.012)]
    k=B.loft([(zb+.02,a(w)),(zt-.23,a(w)),(zt-.03,a(w-.022,.005)),(zt,a(w-.036,.008))],.008,'z')
    k=B.tru(k,B.hop(x0+.02,x1-.016,-.046,.046,zt-.1,zt+.1),B.dun([(x0+.17,zt+.1),(x0+.185,zt-.025),(x1-.03,zt-.05),(x1+.1,zt-.05),(x1+.1,zt+.1)],-.3,.3))      # miệng băng, má băng thấp dần phía trước
    k=B.tru(k,*[B.dun([(x0+.095,zt-.16),(x0+.125,zt-.055),(x0+.205,zt-.055),(x0+.215,zt-.16),(x0+.165,zt-.43)],q*(w-.009),q*.3) for q in(-1,1)])                                  # nếp dập nhọn ở vai băng
    if B.net:
        lo=zb+.06
        if kieu==0: B.khe(k,X.hop(x1-.045,x1-.040,-.2,.2,lo,zt-.30,.001))
        if kieu==1: B.khe(k,X.hop(x1-.05,x1-.045,-.2,.2,lo,zt-.12,.001))
        if kieu:
            for i in range(5 if kieu==1 else 7):
                z=Z_O-.06-i*.1
                if z>zb+.08: k=X.cat(k,X.tien([(-.3,.013),(.3,.013)],(x0+.06,0,z),'y',.001),.002)      # lỗ đếm đạn trên phần thò ra
    B.ra('vo',D_,k,.0035,20000)
    B.ra('de',D_,B.loft([(zb-.012,no(a(w),.004)),(zb-.004,no(a(w),.02)),(zb+.03,no(a(w),.02)),(zb+.038,no(a(w),.006))],.006,'z'),.0035,5000)
    B.ra('ban_nang',D_,B.dun([(x0+.02,zt-.11),(x0+.02,zt-.02),(x0+.15,zt-.02),(x1-.02,zt-.065),(x1-.02,zt-.11)],-.05,.05,vat=.01),.003,2500)
    B.ra('mep',D_,B.dun([(x0+.02,zt-.05),(x0+.02,zt+.018),(x0+.155,zt+.018),(x0+.19,zt-.05)],w-.046,w-.030,vat=.003),.003,600)      # mép xa của miệng băng nhô cao
    B.ra('gan_ti',D_,B.hop(x1-.01,X_O+KHOP['dan']['rong'][0]+.0025,-.03,.03,Z_O+.1,Z_O+.3),.003,400)      # gân tì vào thành trước của ổ, khuất trong tay cầm
    if kieu==0: B.ra('gan',D_,B.hop(x1-.006,x1+.003,-.05,.05,zb+.045,zt-.32,.002),.003,1500)
    if kieu==1: B.ra('gan',D_,B.hop(x1-.006,x1+.003,-.028,.028,zt-.205,zt-.14,.002),.003,900)
    if kieu==2: B.ra('gan',D_,B.hop(x0+.04,x0+.105,-w+.01,-w-.012,Z_O-.11,Z_O-.045,.004),.003,900)
# ---------------- ốp trước: gốc ở mặt trước ốc nòng, đi cùng nòng dài ----------------
X_OP=3.735;TRONG=((3.6,.1675),(3.862,.1675))       # mép sau của ốp; hốc ôm ốc nòng
def op_gan(B):
    t=1.15;L=lambda x:X_OP+(x-3.88)*t                                                               # ảnh vẽ nhỏ hơn thân: phóng đều 1,15 để ôm được ốc nòng
    s=lambda c:[(y*t,z*t) for y,z in [(-.128,c),(-.148,c-.018),(-.166,.05),(-.166,-.06),(-.105,-.182),(.105,-.182),(.166,-.06),(.166,.05),(.148,c-.018),(.128,c)]]
    k=B.loft([(L(3.88),no(s(.19),-.01)),(L(3.89),s(.19)),(L(4.48),s(.19)),(L(4.56),s(.25)),(L(5.32),s(.25)),(L(5.335),no(s(.25),-.012))],.02)
    k=B.tru(k,B.tien([(3.93,.13),(6,.13)]),B.hop(3.93,6,-.118,.118,0,.6),B.tien(TRONG),B.tien([(3.8,.125),(4,.125)]),B.hop(3.6,3.94,-.118,.118,.12,.6))
    lo=[(L(4.121),-.062*t),(L(5.034),-.062*t)]
    if B.net:
        k=ran(k,[(L(3.925),-.3),(L(5.215),-.3),(L(5.215),.205*t),(L(4.60),.205*t),(L(4.52),.148*t),(L(3.925),.148*t)],.0465,.017,0,L(3.95),1.5)
        net_toi(B,k,X.hop(L(3.935),L(5.205),-.3,.3,-.3,.14*t,.001),lambda x,y,z:F(.008)*(np.cos((x-F(L(3.95)))*F(2*math.pi/.0465))-F(.35))+0*y+0*z)
        net_toi(B,k,X.hop(L(4.60),L(5.205),-.3,.3,.14*t,.197*t,.001),lambda x,y,z:F(.008)*(np.cos((x-F(L(3.95)))*F(2*math.pi/.0465))-F(.35))+0*y+0*z)
        for x,z in lo: k=X.hoa(k,X.tien([(-.172*t,.062),(-.12,.062)],(x,0,z),'y',.004),.004);k=X.hoa(k,X.tien([(.12,.062),(.172*t,.062)],(x,0,z),'y',.004),.004)
    k=B.tru(k,*[B.tien([(.14*t,.036),(.4,.036)],(x,0,z),'y',10,dau=q) for x,z in lo for q in(-1,1)])
    B.ra('op',NO,k,.004,60000)
    for x,z in lo:
        for q in(-1,1): B.ra('lo','D',B.tien([(.138*t,.037),(.148*t,.037)],(x,0,z),'y',10,dau=q),.004,300)
def _khe_cheo(B,x,q,t):
    """Lỗ thoát nhiệt hình viên thuốc trên mặt chéo của ốp ray, đi theo pháp tuyến của mặt."""
    P=vien(.30,.088,x,0,3);cy,cz=q*.134*t,.164*t;n,d=.843,.538                                         # pháp tuyến (n, d), phương dọc mặt (d, -n)
    if B.net:
        o=PN.dun_dac(P,-.08,.08,'y',.004)
        return X.S(lambda x_,y,z:o.f(x_,(y-F(cy))*F(q*n)+(z-F(cz))*F(d),(y-F(cy))*F(q*d)-(z-F(cz))*F(n)),[x-.16,cy-.1,cz-.1],[x+.16,cy+.1,cz+.1])
    o=H.dun(P,-.08,.08);o.data.transform(Matrix(((1,0,0,0),(0,q*n,q*d,cy),(0,d,-n,cz),(0,0,0,1))))
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(o.data);bm.free();return o
def op_ray(B):
    t=1.12;x1,x2=X_OP,X_OP+1.32*t
    P=[(y*t,z*t) for y,z in [(-.088,.236),(.088,.236),(.18,.092),(.18,-.092),(.088,-.236),(-.088,-.236),(-.18,-.092),(-.18,.092)]]
    P=[P[7],P[0],(-.075,.2643),(-.075,.29),(.075,.29),(.075,.2643),P[1],P[2],(P[2][0],.07),(.24,.07),(.24,-.07),(P[2][0],-.07),P[3],P[4],(.075,-.2643),(.075,-.29),(-.075,-.29),(-.075,-.2643),P[5],P[6],(P[6][0],-.07),(-.24,-.07),(-.24,.07),(P[6][0],.07)]
    trong=[(y*t,z*t) for y,z in [(-.072,.205),(.072,.205),(.15,.078),(.15,-.078),(.072,-.205),(-.072,-.205),(-.15,-.078),(-.15,.078)]]
    k=B.tru(B.dun(P,x1,x2,'x'),B.dun(trong,x1+.17,x2+.2,'x'),B.tien(TRONG,n=10),B.tien([(3.8,.13),(4.2,.13)],n=8))
    def rang(n,a,b,cuoi):                                                                            # đường răng: (x, độ cao trên đáy thanh), cuoi: số răng cuối liền thành một tấm
        d=(x2-x1-.008)/n;R=[(x1+.004,a)]
        for i in range(n-cuoi):
            u=x1+.004+d*i;R+=[(u,b),(u+d*.56,b),(u+d*.56,a+.012),(u+d,a+.012)]
        return R+([(x2-.004-d*cuoi,b),(x2-.004,b)] if cuoi else [])+[(x2-.004,a)]
    d=(x2-x1)/11
    for q in(-1,1):
        B.ra('ray',A_,B.dun([(x,q*z) for x,z in rang(10,.270,.318,0)],-.106,.106),.0035,9000)
        c=B.dun([(x,q*z) for x,z in rang(11,.222,.262,2)],-.106,.106,'z');B.ra('ray',A_,B.tru(c,B.tien([(.245,.036),(.4,.036)],(x2-d,0,0),'y',8,dau=q)),.0035,9000)
    k=B.tru(k,*[_khe_cheo(B,x1+(.33+.34*i)*t,q,t) for i in range(3) for q in(-1,1)])
    B.ra('op',A_,k,.0045,60000)
    for q in(-1,1): B.ra('lo','D',B.tien([(.235,.037),(.252,.037)],(x2-d,0,0),'y',8,dau=q),.004,300)
def nong(B,l):
    """Nòng cắm trong ốc nòng, kết thúc bằng cổ nòng chuẩn của lớp súng (khop.co_nong)."""
    x=X_NONG[l];r0,Lc=khop.CO_NONG[LOP];ch=B_ if l=='ngan' else 'R_nong2'
    if l=='ngan': bd=[(3.6,.1),(x-Lc-.004,.1)]
    else:
        bd=([(3.6,.1)]+[(3.61+.022*i+e,g) for i in range(11) for e,g in((0,.1),(.010,.1),(.013,.092),(.019,.092))] if B.net else [(3.6,.1)])+[(3.872,.1),(3.90,.118),(4.42,.118),(4.46,.1),(4.462,.09),(5.40,.09)]
        m=8 if B.net else 3;b=.18/m
        for i in range(m): bd+=[(5.405+b*(i+.05),.081),(5.405+b*(i+.4),.081),(5.405+b*(i+.5),.09),(5.405+b*(i+.95),.09)]      # vòng tản nhiệt sát đầu nòng
        bd+=[(x-Lc-.004,.09)]
    B.ra('nong',ch,B.tien(bd),.003,20000)
    if B.net: B.ra('co',ch,X.tien([(x-Lc-.02,r0),(x,r0)],(0,0,0),'x',.003,trong=[(x-.3,r0*.5),(x+.1,r0*.5)]),.003,4000);B.ra('long','D',X.tien([(x-Lc,r0*.5+.004),(x-.035,r0*.5+.004)]),.003,600)
    else: khop.co_nong(x-B.goc.x,LOP,ch)
def dau_tron(B):
    """Vòng che ren, trùm kín cổ nòng cho nòng ngắn trông liền một ống như ảnh mẫu."""
    r=khop.CO_NONG[LOP][0];B.ra('vong',B_,B.tru(B.tien([(4.279,.1),(4.392,.1),(4.404,.09)]),B.tien([(4.2,r-khop.LAN),(4.5,r-khop.LAN)],n=10)),.003,5000)

def _m(f,goc,*a): return (lambda:f(Nhe(goc),*a)),(lambda:f(Net(goc),*a))
_BA,_DA,_OP,_NO=DIEM['Mount_Stock'],DIEM['Mount_Mag'],DIEM['Mount_Handguard'][0],DIEM['Mount_Barrel'][0]
_MON={'bang_gap':_m(bang_gap,_BA),'bang_gap_lai':_m(bang_gap,_BA,True),'bang_go':_m(bang_go,_BA),'bang_rut':_m(bang_rut,_BA),'bang_khop':_m(bang_khop,_BA),
      'dan_ngan':_m(_dan,_DA,.885,0),'dan_vua':_m(_dan,_DA,1.25,1),'dan_dai':_m(_dan,_DA,1.62,2),'op_gan':_m(op_gan,_OP),'op_ray':_m(op_ray,_OP),
      'nong_ngan':_m(nong,_NO,'ngan'),'nong_dai':_m(nong,_NO,'dai'),'dau_tron':_m(dau_tron,DIEM['Mount_Muzzle'])}
PK={};NET={t:b for t,(a,b) in _MON.items()}
for t,(a,b) in _MON.items(): PK.setdefault(t.split('_',1)[0],{})[t.split('_',1)[1]]=a
NET.update({t:(lambda f=f:f(Net())) for t,f in dict(GOC,num_len_dan=num,num_ben=num_ben).items()})
CAU_HINH={'mac_dinh':[],'bang_go':['bang_go','dan_vua'],'giam_thanh':['bang_rut','dan_vua','kinh_cham_do_nho','dau_giam_thanh'],'nong_dai':['nong_dai','dan_dai','op_ray','kinh_holo'],
          'op_gan':['nong_dai','bang_go','op_gan'],'gap_lai':['bang_gap_lai']}
TEN_CAU_HINH=dict(mac_dinh='Mặc định',bang_go='Báng gỗ',giam_thanh='Giảm thanh, báng rút',nong_dai='Nòng dài, ốp ray',op_gan='Nòng dài, ốp khía, báng gỗ',gap_lai='Báng gập lại')
_op='ốp trước dài hơn nòng ngắn: chỉ lắp cùng nòng dài, game cấm cặp này với nòng ngắn'
KIEM_KHOP_CHO={(f'dau_{d}',f'op_{o}'):_op for d in('giam_thanh','chup_lua','ham_giat') for o in('gan','ray')}
KIEM_KHOP_CHO['bang_gap_lai']='báng gập lại nằm ngoài hông phải nên đi qua mặt sau thân; chỉ dùng lúc cất súng vì chắn trước cửa thoát vỏ'
THAO=dict(nap=(0,0,.45),khoa_nong=(0,0,1.0),num_len_dan=(0,0,1.0),num_ben=(0,.5,.6),de_ray=(0,0,.75),khung_co=(0,0,-.5),nut_chon=(0,.35,-.5),op_tay_cam=(-.7,0,-.5),co=(.4,0,-.7),an_toan=(-1.1,0,-.35),oc_nong=(.35,0,0),
          nong=(.75,0,0),bang=(-.6,0,0),dan=(0,0,-1.7),op=(.9,0,0),kinh=(0,0,1.3),dau=(1.1,0,0))
MO=dict(khoa_nong=(-.75,0,0),num_len_dan=(-.75,0,0),num_ben=(-.75,0,0),dan=(0,0,-.6),an_toan=(.05,0,0),nut_chon=(.09,0,0),co=dict(tam=(1.81,0,-.25),truc=(0,1,0),xoay=12))
# Máy ảnh của ảnh mẫu (1344 x 756). Mốc a: tâm miệng nòng; b: trục nòng ở mặt sau thân máy (suy từ tâm ốc nòng và mép sau mặt hông).
ANH_MAU=dict(co=(1344,756),yaw=34.6,pitch=18,xa=100.0,nhin=(2.2,0,0),a=(4.4,0,0),b=(0,0,0),pa=(913,435),pb=(460.6,337.6),luoi=(-.2,4.6,-1.9,.8),
             den=((2.0,0,-.3),11.0),vung_than=(420,260,930,545))
# Mốc kiểm góc máy: điểm ảnh đo trên ảnh mẫu; bề ngang lấy theo cỡ súng thật cùng loại (thân rộng chừng 40 mm), chiều dài theo nòng và thân.
MOC=[((4.4,0,0),(913.8,434.6),'tâm miệng nòng'),((2.518,-.217,-.012),(702.8,397.7),'tâm khối chốt trước'),((1.07,-.228,-.185),(553.8,391.1),'chốt sau khung cò'),((1.678,-.10,-1.258),(634.5,523.5),'mép trước đáy tay cầm'),
     ((.2,-.146,.575),(470.7,278),'đỉnh tai thước sau, bên phải'),((3.385,-.12,.506),(801,354.9),'đỉnh tai thước trước, bên phải'),((2.14,-.09,-.688),(675.2,465.9),'đáy vòng cò')]
# Phụ kiện bày rời trong ảnh mẫu: điểm trên món (tọa độ súng, lúc đã lắp) và điểm ảnh tương ứng. nong_ngan đứng sau nong_dai để đầu nòng theo nòng ngắn.
BAY={'bang_gap':((0,-.04,.08),(366.1,181.8)),'bang_go':((0,0,.05),(304.5,299)),'bang_rut':((0,0,.03),(236.3,433.8)),
     'dan_ngan':((1.335,-.095,-1.315),(292,648)),'dan_vua':((1.335,-.095,-1.695),(378,673)),'dan_dai':((1.335,-.095,-2.065),(466,695)),
     'op_gan':((5.4,0,-.06),(1057.6,223.3)),'op_ray':((5.21,0,-.045),(1004.7,311)),'nong_dai':((5.72,0,0),(1287.4,381)),
     'nong_ngan':((4.4,0,0),(913,435)),'dau_tron':((4.4,0,0),(913,435)),'bang_khop':((0,0,0),(460.6,337.6))}

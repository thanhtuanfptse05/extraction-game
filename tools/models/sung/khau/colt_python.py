"""Khẩu 3: súng lục ổ quay 6 viên (tên làm việc: Colt Python; tên trong game đặt sau). Ổ quay lật sang trái, nòng dày có vè thông hơi.
Lượt 3 (26/12/2026): dựng lại theo chuẩn khớp, kiểu mặt vát, chi tiết mảnh in từ bản nét. Mỗi bộ phận viết một lần với bộ dựng B:
B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo (cách làm của kar98k.py).
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/03-colt-python.png (1344 x 756).

Góc máy: 31,5/21,9 độ, tìm từ độ dốc trục nòng (12,9 độ) và vành elip của lỗ nòng. Hai lượt đầu dùng 38/17: cùng độ dốc nhưng sai bề ngang và chiều cao.
Cách đọc: mép trái và mép dưới trong ảnh là của MẶT GẦN (y = -nửa dày), mép phải và mép trên là của mặt xa; mỗi bộ phận đọc ở đúng mặt của nó.
Cỡ (1 = 100 mm): đường kính ổ quay 38 mm và lỗ nòng ra gần đúng súng thật cùng loại. z = 0 là trục nòng; x = 0,105 là mặt sau cửa sổ ổ quay.

Chuẩn khớp:
- Mount_Barrel (chỗ gắn riêng 'nong'): mặt sau khối đầu nòng, món mọc ra +X. Nòng gồm khối đầu khung, vè, đầu ruồi, gờ dưới nòng.
- Mount_Grip (chỗ gắn riêng 'op'): đáy khung tay cầm, ốp lồng từ dưới lên (TRUC_MON: dựng theo trục súng). Ốp có khe thật cho khung lọt vào.
- Mount_Optic: súng thật không có ray, đế ray 'de_ray' chỉ dựng khi lắp kính, đặt thấp nhất: đế chìm vào sống, khi đó tháo thước ngắm sau.
- Mount_Brake (chỗ gắn riêng 'ham'): miệng nòng, dời theo nòng đang lắp (DIEM_THEO). Hãm giật trong ảnh ôm vành miệng nòng; nòng trong ảnh không có cổ ren
  nên khẩu này không khai Mount_Muzzle và không nhận giảm thanh dùng chung (súng ổ quay hở khí giữa ổ và nòng, giảm thanh không có tác dụng).

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ốp rời trong ảnh hẹp hơn khung tay cầm khoảng 6 đến 8 mm ở mép trước; bản dựng kéo mép trước ra cho trùm khung, mép sau và chiều cao theo ảnh.
- Đầu ren sau khối nòng ngắn hơn ảnh: dài như ảnh thì đâm vào ổ quay.
- Nòng lắp trên thân ở ảnh không có vè và đầu ruồi; bản dựng dùng đúng nòng ngắn bày rời.
- Mặt trái theo súng thật cùng loại (chốt mở ổ, đường ghép nắp hông), ảnh không cho thấy.
- Đĩa trên ốp gỗ để trơn, không dấu hiệu; không chữ khắc."""
from kit import *
import math
import numpy as np
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN

TEN_KHAU='Súng lục ổ quay 6 viên (Colt Python)'
DAI=2.0
LOP='luc'
VAT_LIEU_RIENG={'R_khung':dict(ten='Blued Frame',kieu='thep',mau='66686D'),'R_nong':dict(ten='Blued Barrel',kieu='thep',mau='66686D'),
                'R_o':dict(ten='Cylinder Steel',kieu='thep',mau='707276'),'R_toi':dict(ten='Dark Steel',kieu='thep',mau='4A4C50'),
                'R_go':dict(ten='Walnut',kieu='go',mau='694431',mau2='754E3B'),'R_go2':dict(ten='Walnut Dark',kieu='go',mau='503121',mau2='5A3928'),
                'R_cao_su':dict(ten='Grip Rubber',kieu='nhua',mau='434648'),'R_go3':dict(ten='Walnut Groove',kieu='go',mau='2E1B12',mau2='342016'),'R_cao_su3':dict(ten='Rubber Groove',kieu='nhua',mau='2F3234'),'R_cao_su2':dict(ten='Grip Rubber Faceted',kieu='nhua',mau='484B4D'),'R_kinh':dict(ten='Scope Lens',kieu='trong',mau='2F4A5C',mo=1.0),'R_cam':dict(ten='Orange Sight Insert',kieu='nhua',mau='C4693A')}
W,WC=.085,.053                  # nửa dày thân khung, nửa dày khung tay cầm
ZC,RO=-.118,.188                # trục và bán kính ổ quay
X0,X1=.118,.502                 # mặt sau, mặt trước ổ quay
KHE=.527                        # mặt sau khối đầu nòng
NHO=.03                         # khối đầu nòng chờm ra sau trên cửa sổ, nối với sống
SONG=.131                       # đỉnh sống
RAY=.166                        # mặt trên đế ray
TRUC_O=(.055,-.365)             # trục mở ổ (y, z)
TRUC_BUA=(-.10,-.16)
TRUC_CO=(.13,-.44)
DAY=-1.10                       # đáy khung tay cầm
KHOP=dict(nong=dict(sau=NHO+.006),op=dict(sau=.93),ham=dict(sau=.026))
CHO_THEM=dict(nong='Mount_Barrel',op='Mount_Grip',ham='Mount_Brake')
DIEM={'Mount_Optic':(.27,0,RAY),'Mount_Barrel':((KHE,0,0),(1,0,0)),'Mount_Grip':((-.55,0,DAY),(0,0,-1)),'Mount_Brake':((1.09,0,0),(1,0,0)),
      'Grip':(-.52,0,-.68),'SupportHand':(-.45,0,-.85),'MuzzlePoint':(1.09,0,0),'EjectPoint':(.31,.25,ZC),'AimPoint':(-.05,0,.19)}
TRUC_MON={'Mount_Grip':((0,0,-1),(1,0,0))}
LAP_DUOC=dict(kinh=['cham_do_nho','cham_do_hop','ong_luc'],nong=['ngan','vua','dai'],ham=['ham_giat'],op=['go','cao_su','vat'])
MAC_DINH=dict(nong='ngan',op='go')
DAI_NONG=dict(ngan=1.09,vua=1.66,dai=2.19)                                   # x miệng nòng của từng nòng
KHE_VE=dict(ngan=[.89],vua=[.905,1.193,1.480],dai=[.93,1.27,1.61,1.95])      # tâm các khe trên vè
DIEM_THEO={'nong':{l:{'Mount_Brake':((x,0,0),(1,0,0)),'MuzzlePoint':(x,0,0)} for l,x in DAI_NONG.items()}}

# ---------------- một bộ số đo, hai bản dựng ----------------
def _truc_z(s):
    """Khối nối mặt cắt dựng dọc x, đổi thành dọc z: (t,u,v) -> (z,x,y)."""
    return X.S(lambda x,y,z:s.f(np.reshape(z,(-1,1,1)),np.reshape(x,(1,-1,1)),np.reshape(y,(1,1,-1))).transpose(1,2,0),[s.lo[1],s.lo[2],s.lo[0]],[s.hi[1],s.hi[2],s.hi[0]])
class Nhe:
    """Bản nhẹ vào game: ít cạnh, ghép bằng boolean thật (khoi_nhe.py)."""
    net=False
    def __init__(s,goc=(0,0,0)): s.goc=Vector(goc)
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return H.tien(bd,tam,truc,n,pha=pha)
    def loft(s,T,truc='x',bo=0): return H.loft(T,truc)
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def thuon(s,o,f,moc):
        """Đổi bề dày theo f(x,z); moc: các mặt phẳng (điểm, pháp tuyến) nơi f gãy."""
        bm=bmesh.new();bm.from_mesh(o.data)
        for p,n in moc: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=p,plane_no=n)
        for v in bm.verts: v.co.y*=float(f(v.co.x,v.co.z))
        bm.to_mesh(o.data);bm.free();return o
    def ra(s,ten,ch,o,co=.004,tg=0,gan=.0025,goc=1.5):
        n,h=H.don(o,gan,goc);assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(-s.goc));them(o,ch)
class Net:
    """Bản nét để in chi tiết: cùng số đo, mép bo, mặt trụ tròn (khoi_net.py)."""
    net=True
    dang=(0,0,0)
    def __init__(s,goc=(0,0,0)): s.goc=Net.dang=goc
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return X.dun(P,a,b,truc,max(vat*.8,.004),bo)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(min(x1,x2),max(x1,x2),min(y1,y2),max(y1,y2),z1,z2,max(vat,.004))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12,pha=.5): return X.tien(bd,tam,truc,min(.004,.22*(max(t for t,_ in bd)-min(t for t,_ in bd))))
    def loft(s,T,truc='x',bo=.01):
        k=X.noi_mat(sorted(T,key=lambda t:t[0]),bo,.006,False);return k if truc=='x' else _truc_z(k)
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def thuon(s,o,f,moc): return X.S(lambda x,y,z:o.f(x,y/f(x,z).astype(X.F),z),o.lo,o.hi)
    def ra(s,ten,ch,o,co=.004,tg=8000,gan=0,goc=0): X.M(ten,ch,o.doi(*[-q for q in s.goc]),co,tg)
def _khe(k,vung,ch='D'):
    """Khe mảnh trên mặt khối k: in thành nét tối, không khoét."""
    X.M('khe',ch,PN.vet(k,vung).doi(*[-q for q in Net.dang]),.0022,4000)
def _vit(B,x,z,y,r,rn='xe',cao=.010,n=8):
    """Đầu vít trên hông tại (x,z), mặt y (âm: hông phải). rn: 'xe' rãnh thẳng, 'vom' chốt trơn, 'luc' lỗ lục giác."""
    q=1 if y>0 else -1
    if not B.net: B.ra('vit','S',B.tien([(-.02,r),(cao*.4,r),(cao,r*.72)],(x,y,z),'y',n) if q>0 else H.tien([(-.02,r),(cao*.4,r),(cao,r*.72)],(x,y,z),'y',n,dau=-1));return
    s=X.tien([(-.02,r),(cao*.5,r),(cao,r*.75)] if q>0 else [(-cao,r*.75),(-cao*.5,r),(.02,r)],(x,y,z),'y',.002)
    if rn=='xe': s=X.cat(s,X.dun(X.xoay2([(x-r*1.2,z-.005),(x+r*1.2,z-.005),(x+r*1.2,z+.005),(x-r*1.2,z+.005)],35,(x,z)),y+q*.002,y+q*.05,'y',.001),.002)
    if rn=='luc': s=X.cat(s,X.dun(X.luc(x,z,r*.55,15),y-q*.004,y+q*.05,'y',.001),.002)
    X.M('vit','R_nong',s.doi(*[-v for v in Net.dang]),.0024,900)
def _nham(k,P,buoc=.044,sau=.014,vien=.010,do_=(1.,1.25)):
    """Nhám hạt trám NỔI trên hai hông trong vùng P (x,z): rãnh chữ V chéo hai chiều, viền rãnh quanh. Chỉ ở bản nét."""
    E=X._canh(X.pg(P,.02));F=X.F;a,b=do_;L=math.hypot(a,b)
    def f(x,y,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];r=0
        for q in(-1,1): t=np.abs((((x*F(a)+q*z*F(b))/F(L))/F(buoc))%F(1)-F(.5))*F(2);r=np.maximum(r,1-t/F(.62))
        g=np.where(d<-F(vien),np.clip(r,0,1),0);g=np.maximum(g,np.clip(1-np.abs(d+F(vien*.4))/F(vien*.7),0,1));return k.f(x,y,z)+F(sau)*g*np.clip((np.abs(y)-F(.03))/F(.01),0,1)
    return X.S(f,k.lo,k.hi)
def _day_ranh(B,k,ch):
    """Lớp sẫm chìm 0,7 mm dưới mặt: chỉ lộ ở đáy rãnh nhám, để hạt trám đọc ra là hạt nổi."""
    B.ra('ranh',ch,X.S(lambda x,y,z:k.f(x,y,z)+X.F(.007),k.lo,k.hi),.0045,40000)
def _hai(nua): return list(nua)+[(-y,z) for y,z in reversed(nua)]
def _vanh(ngoai,trong): return list(ngoai)+list(trong)[::-1]

# ---------------- thân ----------------
_D=lambda x,z:-.6*x-.8*z                        # hướng chéo xuống phía sau: thân dày 17 mm vuốt xuống khung tay cầm 10,6 mm
D1,D2=.27,.50
def _day(x,z): return 1+(WC/W-1)*np.clip((_D(x,z)-D1)/(D2-D1),0,1)
VIEN=[(.12,SONG),(.02,.129),(.004,.098),(-.028,-.001),(-.084,-.076),(-.149,-.124),(-.248,-.169),(-.359,-.197),(-.392,-.219),(-.409,-.277),(-.432,-.322),
      (-.454,-.337),(-.494,-.395),(-.561,-.485),(-.607,-.561),(-.648,-.64),(-.684,-.725),(-.719,-.834),(-.743,-.942),(-.762,-1.033),(-.763,-1.08),(-.729,DAY),(-.365,DAY),
      (-.37,-.958),(-.375,-.858),(-.368,-.78),(-.345,-.674),(-.317,-.592),(-.283,-.534),(-.234,-.493),(-.195,-.475),(-.14,-.466),(-.095,-.487),(-.05,-.54),(-.019,-.526),
      (.003,-.482),(.041,-.448),(.096,-.431),(.279,-.424),(.328,-.432),(.371,-.459),(.399,-.497),(.43,-.471),(.457,-.445),(.494,-.432),(.636,-.437),(.678,-.420),(.703,-.300),(.50,-.312),(.100,-.322),(.105,.074),(.12,.074)]
LO_TREN=[(-.359,-.332),(-.437,-.358),(-.506,-.458),(-.569,-.572),(-.58,-.626),(-.552,-.649),(-.468,-.661),(-.413,-.699),(-.384,-.672),(-.344,-.548),(-.266,-.481),(-.259,-.43),(-.276,-.384),(-.309,-.346)]
LO_DUOI=[(-.587,-.703),(-.639,-.791),(-.674,-.875),(-.686,-.939),(-.664,-.974),(-.613,-1.009),(-.511,-1.011),(-.46,-.99),(-.426,-.955),(-.419,-.816),(-.441,-.756),(-.474,-.728)]
VC=[(-.052,-.47),(-.045,-.565),(-.016,-.635),(.033,-.689),(.115,-.726),(.196,-.732),(.278,-.720),(.332,-.691),(.375,-.636),(.398,-.573),(.402,-.518),(.425,-.440)]
def khung(B):
    k=B.thuon(B.dun(VIEN,-W,W,vat=.010),_day,[((-.6*v,0,-.8*v),(-.6,0,-.8)) for v in(D1,D2)])
    # sống trên cửa sổ: vai vát mở rộng dần từ x = 0,32 như ảnh
    s=lambda zt,w1,z1:[(-w1,zt),(-W,z1),(-W,.076),(-W+.01,.070),(W-.01,.070),(W,.076),(W,z1),(w1,zt)]
    k=B.gop(k,B.loft([(.10,s(SONG,.076,.122)),(.31,s(SONG+.002,.076,.124)),(.41,s(SONG,.050,.104)),(KHE-NHO,s(SONG,.050,.104))],bo=.004))
    # vành chắn sau ổ quay
    k=B.gop(k,B.tien([(.02,.120),(.068,.172),(.080,.182),(.107,.182)],(0,0,ZC),n=20))
    # gù tròn sau búa
    g=lambda zt,zb,w:[(-w*.45,zt),(-w,zt-.035),(-w,zb),(w,zb),(w,zt-.035),(w*.45,zt)]
    k=B.gop(k,B.loft([(-.418,g(-.235,-.30,.044)),(-.392,g(-.186,-.28,.056)),(-.332,g(-.152,-.26,.064)),(-.250,g(-.134,-.24,.070)),(-.170,g(-.100,-.22,.074))],bo=.008))
    # vòng cò
    k=B.gop(k,B.dun(_vanh(VC,H._thu(VC+[(.2,-.3)],.023)[:-1]),-.055,.055,vat=.008))
    # thanh lò xo búa nằm chéo trong lỗ trên
    k=B.tru(k,B.dun(LO_TREN,-.2,.2),B.dun(LO_DUOI,-.2,.2),B.dun([(-.27,.2),(.02,.2),(.02,-.03),(-.02,-.24),(-.16,-.26),(-.235,-.205)],-.041,.041),B.hop(.050,.225,-.028,.028,-.5,-.33))      # rãnh búa, khe cò
    k=B.gop(k,B.dun([(-.325,-.33),(-.292,-.35),(-.462,-.672),(-.478,-.722),(-.512,-.708),(-.500,-.655)],-.018,.018,vat=.004))
    k=B.gop(k,B.tru(B.hop(-.560,-.505,-.030,.030,-.745,-.690,.006),B.tien([(-.1,.011),(.1,.011)],(-.532,0,-.722),'y',6)))        # đai ốc giữ thanh lò xo
    if B.net:
        for x,z in((-.683,-1.022),(-.448,-1.045)): X.M('lo','D',X.tien([(-WC-.0025,.013),(WC+.0025,.013)],(x,0,z),'y',.0005),.0026,600)      # lỗ chốt ốp
        k=X.cat(k,X.tien([(-.2,.007),(-.07,.007)],(.262,0,.098),'y',.001),.002)
        k=X.cat(k,X.hop(-.40,-.33,-.05,.05,-.875,-.862,.001),.002)                                         # khấc trên mép trước tay cầm
        _khe(k,X.hop(.560,.566,-.2,.2,-.45,-.25,.001));_khe(k,X.dun(X.pg([(.10,-.330),(.55,-.322),(.55,-.327),(.10,-.335)]),.05,.3,'y',.001))
        # nắp hông bên trái
        N=[(-.02,.02),(.075,-.10),(.075,-.36),(-.10,-.40),(-.27,-.42),(-.36,-.30),(-.27,-.20),(-.12,-.13)];_khe(k,X.dun(X.pg(N,.04).difference(X.pg(N,.04).buffer(-.005)),.02,.3,'y',.001))
    B.ra('khung','R_khung',k,.0036,46000)
    _vit(B,-.337,-.252,-W*_day(-.337,-.252),.017,'vom',n=6);_vit(B,-.112,-.298,-W*_day(-.112,-.298),.020,'vom',n=6);_vit(B,.171,-.362,-W,.016,'vom',n=6);_vit(B,.323,-.374,-W,.025,'xe')
    _vit(B,-.300,-.300,W*_day(-.3,-.3),.018,'xe',n=6);_vit(B,.045,-.345,W,.018,'xe',n=6)
    B.ra('mat_toi','R_toi',B.tien([(.104,.150),(.1085,.150)],(0,0,ZC),n=16),.003,1500)                                  # mặt tựa sau ổ quay
def ngam_sau(B):
    k=B.loft([(.045,[(-.046,.110),(-.046,SONG+.012),(.046,SONG+.012),(.046,.110)]),(.21,[(-.046,.110),(-.046,SONG+.012),(.046,SONG+.012),(.046,.110)]),(.34,[(-.032,.110),(-.032,SONG+.006),(.032,SONG+.006),(.032,.110)])],bo=.004)
    if B.net: k=X.cat(k,X.tien([(.13,.014),(.2,.014)],(.175,0,0),'z',.001),.002)
    B.ra('la_thuoc','R_toi',k,.003,4000)
    k=B.dun([(-.004,.104),(-.004,.166),(.012,.190),(.044,.190),(.066,.170),(.066,.104)],-.082,.082,vat=.008)
    k=B.tru(k,B.hop(-.1,.2,-.022,.022,.150,.3),B.dun([(-.1,.3),(-.1,.176),(-.004,.176),(.020,.3)],-.2,.2))
    if B.net:
        for i in range(4): _khe(k,X.hop(-.01,.0,-.075,-.025,.115+i*.012,.119+i*.012,.001))
    B.ra('thuoc','R_toi',k,.003,6000)
    _vit(B,.032,.128,-.082,.015,'xe',.008,6)
def bua(B):
    k=B.dun([(-.300,.026),(-.292,.042),(-.247,.060),(-.187,.062),(-.146,.030),(-.106,.026),(-.056,.056),(-.012,.058),(-.008,-.08),(-.05,-.20),(-.13,-.215),(-.142,-.13),(-.127,-.067),(-.154,-.018),(-.203,.015),(-.275,.020)],-.036,.036,vat=.007)
    if B.net:
        for i,(x,z) in enumerate([(-.272,.053),(-.256,.060),(-.240,.064),(-.224,.065),(-.208,.065),(-.192,.062),(-.178,.053),(-.166,.043)]): k=X.cat(k,X.tien([(-.1,.0048),(.1,.0048)],(x,0,z),'y',.001),.002)      # khía trên móng búa
    B.ra('than_bua','R_khung',k,.0026,9000)
    B.ra('chot_bua','S',B.tien([(-.045,.022),(.045,.022)],(TRUC_BUA[0],0,TRUC_BUA[1]),'y',8),.004,500)
def co_(B):
    k=B.dun([(.055,-.40),(.055,-.472),(.083,-.50),(.118,-.520),(.116,-.572),(.144,-.622),(.196,-.658),(.238,-.667),(.262,-.653),(.248,-.638),(.206,-.618),(.176,-.586),(.163,-.550),(.174,-.526),(.212,-.472),(.216,-.40)],-.024,.024,vat=.007)
    if B.net:
        for q in(-1,1): _khe(k,X.dun([(.150,-.62),(.170,-.50),(.30,-.50),(.30,-.62)],q*.007,q*.0105,'y',.001))
    B.ra('la_co','R_khung',k,.0028,5000)
def _goc_o(do,r): a=math.radians(do);return math.sin(a)*r,ZC+math.cos(a)*r
KHAC=[(X0+.026,.040),(X0+.082,.040),(X0+.044,-.048),(X0+.026,-.048)]      # khấc chặn ổ: tam giác vuông thuôn xuống như ảnh (x, bề vòng)
def o_quay(B):
    k=B.tien([(X0,RO-.020),(X0+.014,RO-.003),(X0+.02,RO),(X1-.010,RO),(X1,RO-.010)],(0,0,ZC),n=30)
    D=[]
    for i in range(6):
        y,z=_goc_o(30+60*i,RO+.030);D.append(B.tien([(X0+.086,.004),(X0+.110,.034),(X0+.148,.056),(X0+.175,.062),(X1+.05,.062)],(0,y,z),n=14))        # rãnh lõm, đầu sau thon
        y,z=_goc_o(60*i,.125);D.append(B.tien([(X0-.05,.0445),(X1+.05,.0445)],(0,y,z),n=12))                                                     # buồng đạn khoét suốt
    for i in range(6):                                                                                                                       # khấc chặn ổ khoét thật
        a=math.radians(60*i);c,s=math.cos(a),math.sin(a);r=RO
        if B.net:
            n_=X.dun(KHAC,r-.014,r+.05,'z',.001)
            D.append(X.S(lambda x,y,z,c=c,s=s,n_=n_:_xoay_goi(n_,x,y,z,c,s),[X0,-.25,ZC-.25],[X0+.1,.25,ZC+.25]))
        else:
            o=H.dun(KHAC,r-.014,r+.05,'z');o.data.transform(Matrix.Translation((0,0,ZC))@Matrix.Rotation(-a,4,'X'));D.append(o)
    k=B.tru(k,*D);B.ra('than_o','R_o',k,.0036,36000)
def dan_6(B):
    """Sáu viên đạn trong ổ, một món: ẩn khi ổ rỗng, đi cùng ổ quay khi xoay và khi mở."""
    for i in range(6):
        y,z=_goc_o(60*i,.125);B.ra('vo','C',B.tien([(X0+.002,.050),(X0+.006,.050),(X0+.008,.0435),(X0+.255,.0435)],(0,y,z),n=10),.003,1200);B.ra('hat','S',B.tien([(X0,.014),(X0+.004,.014)],(0,y,z),n=6),.003,200)
        B.ra('dau_dan','R_toi',B.tien([(X0+.250,.0415),(X0+.305,.034),(X0+.325,.016)],(0,y,z),n=8),.003,600)
def can_day(B):
    """Cần đẩy vỏ: sao sau ổ quay, thanh xuyên tâm ổ, núm nằm trong gờ dưới nòng khi ổ đóng. Lùi ra sau tối đa 27 mm."""
    B.ra('sao','S',B.tien([(X0-.010,.052),(X0+.004,.060)],(0,0,ZC),n=6),.003,900)
    B.ra('thanh','P',B.tien([(X0,.020),(X1+.215,.020),(X1+.220,.031),(X1+.300,.031),(X1+.310,.024)],(0,0,ZC),n=8),.003,1500)
def _xoay_goi(n_,x,y,z,c,s):
    """Gọi trường của khối đặt ở đỉnh ổ (trục z) sau khi xoay quanh trục ổ quay; tính theo từng lát x."""
    Y,Z=np.broadcast_arrays(y,z-X.F(ZC));u=Y*X.F(c)-Z*X.F(s);v=Y*X.F(s)+Z*X.F(c);P=np.array(KHAC)
    return np.maximum(-_min_canh(P,x,u),X.F(RO-.014)-v)
def _min_canh(P,x,u):
    """Khoảng cách tới cạnh gần nhất của đa giác lồi, dương khi ở trong."""
    c=P.mean(0);r=None
    for a,b in zip(P,np.roll(P,-1,0)):
        e=b-a;L=math.hypot(*e);n=np.array([-e[1],e[0]])/L;n=n if (c-a)@n>0 else -n;h=(x-X.F(a[0]))*X.F(n[0])+(u-X.F(a[1]))*X.F(n[1]);r=h if r is None else np.minimum(r,h)
    return r
def canh_tay(B):
    y,z=TRUC_O
    k=B.dun([(-.040,ZC+.035),(.040,ZC+.035),(.052,ZC-.03),(y+.026,z),(y+.018,z-.026),(y-.018,z-.026),(-.045,ZC-.05)],X1+.003,KHE-.004,'x',vat=.004)
    B.ra('tay','R_khung',k,.003,3000)
def chot_o(B):
    """Chốt mở ổ bên trái: miếng trượt có khía."""
    k=B.dun([(-.075,-.105),(.030,-.105),(.045,-.075),(.030,-.040),(-.050,-.040),(-.075,-.065)],W-.006,W+.026,vat=.008)
    if B.net:
        for i in range(5): k=X.cat(k,X.hop(-.066+i*.016,-.060+i*.016,W+.018,W+.05,-.2,.0,.001),.002)
    B.ra('chot','R_khung',k,.003,4000)
def than_sung(co):
    B=Nhe()
    bo('khung');khung(B)
    if 'kinh' in co or not co:
        bo('de_ray');khop.ray(-.10,.69,RAY,'R_toi',chim=0)
    if 'kinh' not in co:                       # co rỗng (kiểm thân trần, in chi tiết): dựng cả hai
        bo('ngam_sau');ngam_sau(B)
    bo('bua');bua(B)
    bo('co');co_(B)
    bo('o_quay');o_quay(B)
    bo('dan_6');dan_6(B)
    bo('can_day');can_day(B)
    bo('canh_tay');canh_tay(B)
    bo('chot_o');chot_o(B)

# ---------------- nòng: số đo theo tọa độ súng, dời về quanh điểm gắn lúc ra khối ----------------
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
ONG=[(.032,.082),(.066,.053),(.0855,-.002),(.074,-.052),(.054,-.084),(.066,-.110),(.063,-.150),(.036,-.190)]           # ống nòng trên, gờ dưới liền một khối
KHOI=[(.050,SONG),(.0745,.108),(.0745,.074),(W,.060),(.100,-.003),(.092,-.058),(.078,-.088),(.089,-.120),(.088,-.160),(W,-.215),(W,-.268),(W,-.316)]
KHOI2=[(.047,.121),(.069,.096),(.071,.072),(.077,.054),(.095,-.005),(.086,-.056),(.066,-.087),(.080,-.118),(.080,-.158),(.078,-.205),(.080,-.240),(.080,-.306)]
def nong(B,L,khe):
    # đầu ren
    bd=[(X1+.006,.050),(X1+.010,.060),(X1+.016,.060),(X1+.020,.053),(X1+.026,.060),(KHE+.02,.060)]
    B.ra('ren','S',B.tien(bd,n=12),.003,2500)
    k=B.loft([(KHE,_hai(KHOI)),(.640,_hai(KHOI)),(.700,_hai(KHOI2))],bo=.006)
    k=B.gop(k,B.loft([(KHE-NHO-.004,[(-.05,SONG),(-.0745,.108),(-.0745,.084),(.0745,.084),(.0745,.108),(.05,SONG)]),(KHE+.02,[(-.05,SONG),(-.0745,.108),(-.0745,.084),(.0745,.084),(.0745,.108),(.05,SONG)])],bo=.004))      # phần chờm nối với sống
    B.ra('khoi','R_nong',k,.0036,14000)
    k=B.loft([(.690,_hai(ONG)),(L-.030,_hai(ONG))],bo=.006)
    k=B.gop(k,B.dun([(.690,.05),(L-.036,.05),(L-.024,.112),(.690,.112)],-.022,.022))
    re=lambda d:[(-.026,.130),(-.033,.122),(-.033,.108),(.033,.108),(.033,.122),(.026,.130)]
    k=B.gop(k,B.loft([(.690,re(0)),(L-.026,re(0))],bo=.003))
    k=B.tru(k,*[B.dun([(x-.090,.080),(x+.090,.080),(x+.090,.103),(x-.090,.103)],-.2,.2) for x in khe])
    k=B.gop(k,B.tien([(L-.06,.074),(L-.006,.074),(L,.067)],n=16))
    k=B.tru(k,B.tien([(L-.13,.047),(L-.010,.047),(L+.01,.058)],n=12))
    if B.net:
        _khe(k,X.hop(L-.036,L-.0275,-.2,.2,-.09,.079,.001))
        _khe(k,X.hop(.700,.7065,-.2,.2,-.3,.2,.001))
        for x in(.90+(L-1.09),):
            pass
    B.ra('ong','R_nong',k,.004 if L<1.5 else .005,30000)
    B.ra('day_nong','D',B.tien([(L-.131,.046),(L-.125,.046)],n=8),.004,200)
    # đầu ruồi: chân dốc có miếng cam
    k=B.dun([(L-.185,.124),(L-.112,.161),(L-.050,.183),(L-.028,.176),(L-.020,.124)],-.0205,.0205,vat=.005)
    if B.net: k=X.cat(k,X.tien([(-.1,.007),(.1,.007)],(L-.085,0,.142),'y',.001),.002)
    B.ra('dau_ruoi','R_toi',k,.0028,4000)
    B.ra('mieng_cam','R_cam',B.dun([(L-.120,.150),(L-.120,.1615),(L-.070,.1795),(L-.070,.160)],-.0185,.0185,vat=.002),.0028,900)
def ham_giat(B):
    """Hãm giật trong ảnh: đai siết ôm vành miệng nòng, thân trụ sáu khe dài hai hàng, vành trước."""
    r=.112;L=DAI_NONG['ngan']
    k=B.tien([(L-.022,.086),(L-.014,.100),(L+.045,.100),(L+.055,.092),(L+.075,.092),(L+.090,r),(L+.400,r),(L+.415,r-.012)],n=16)
    k=B.tru(k,B.tien([(L-.1,.074-khop.LAN),(L+.004,.074-khop.LAN),(L+.004,.052),(L+.11,.052)],n=16),B.tien([(L+.10,.066),(L+.375,.066),(L+.38,.052),(L+.5,.052)],n=12))
    D=[]
    for i in range(6):
        a=math.radians(30+60*i);c,s=math.cos(a),math.sin(a)
        for x1,x2 in((L+.125,L+.235),(L+.265,L+.370)):
            if B.net: D.append(_khe_tron(x1,x2,.024,.05,.2,c,s))
            else:
                o=H.dun(H.cham([(x1,-.024),(x2,-.024),(x2,.024),(x1,.024)],.012),.05,.2,'z');o.data.transform(Matrix.Rotation(-a,4,'X'));D.append(o)
    k=B.tru(k,*D)
    for q in(-1,1): k=B.tru(k,B.hop(L-.03,L+.040,q*.090,q*.2,-.05,.05))
    B.ra('ham','R_nong',k,.0036,24000)
def _khe_tron(x1,x2,w,v1,v2,c,s):
    F=X.F
    def f(x,y,z):
        Y,Z=np.broadcast_arrays(y,z);u=Y*F(c)-Z*F(s);v=Y*F(s)+Z*F(c);d=np.sqrt(np.maximum(np.abs(x-F((x1+x2)/2))-F((x2-x1)/2-w),0)**2+u**2)-F(w);return np.maximum(d,F(v1)-v)
    return X.S(f,[x1,-v2,-v2],[x2,v2,v2])

# ---------------- ống ngắm súng lục: dựng quanh điểm gắn kính (mặt ray) ----------------
def ong_luc(B):
    """Ống ngắm hai loe như ảnh, cỡ kính súng lục thật (dài 160 mm, ống 21 mm), đặt sát ray: vành loe cách mặt ray 2,5 mm."""
    zc=.180
    k=B.tien([(-.80,.132),(-.785,.145),(-.58,.148),(-.52,.124),(-.505,.124),(-.505,.134),(-.40,.134),(-.40,.105),(.28,.105),(.36,.112),(.60,.150),(.79,.155),(.80,.148)],(0,0,zc),n=16)
    k=B.gop(k,B.tien([(-.125,.100),(-.085,.124),(.085,.124),(.125,.100)],(0,0,zc),n=16))                               # bầu núm chỉnh
    k=B.tru(k,B.tien([(-.9,.112),(-.74,.112)],(0,0,zc),n=12),B.tien([(.70,.122),(.9,.128)],(0,0,zc),n=14))
    if B.net:
        for i in range(24):                                                                                             # khía vòng phóng đại
            a=2*math.pi*i/24;k=X.cat(k,X.tien([(-.492,.007),(-.413,.007)],(0,math.cos(a)*.136,zc+math.sin(a)*.136),'x',.001),.002)
        _khe(k,X.hop(-.742,-.736,-.3,.3,-.1,.5,.001));_khe(k,X.hop(-.5105,-.5045,-.3,.3,-.1,.5,.001));_khe(k,X.hop(.585,.590,-.3,.3,-.1,.5,.001))
    B.ra('ong','O',k,.0036,24000)
    for q,ten in((1,'num_tren'),(-1,'num_ben')):
        ax,tm=('z',(0,0,zc)) if q>0 else ('y',(0,0,zc));bd=[(.09,.066),(.128,.066),(.132,.075),(.190,.075),(.203,.060)]
        if B.net:
            o=X.tien(bd if q>0 else [(-a,b) for a,b in bd[::-1]],tm,ax,.003)
            for i in range(20):
                a=2*math.pi*i/20;c,d=math.cos(a)*.0765,math.sin(a)*.0765;o=X.cat(o,X.tien([(.140,.0055),(.183,.0055)],(c,d,zc),'z',.001) if q>0 else X.tien([(-.183,.0055),(-.140,.0055)],(c,0,zc+d),'y',.001),.002)
        else: o=B.tien(bd,tm,ax,12) if q>0 else H.tien(bd,tm,'y',12,dau=-1)
        B.ra(ten,'O',o,.003,5000)
    kep=[(-.132,.030),(-.095,.062),(.095,.062),(.132,.030),(.135,-.050),(.100,-khop.RAY_KEP),(.0795,-khop.RAY_KEP),(.0795,-.058),(.110,-.027),(.110,-khop.LAN),(-.110,-khop.LAN),(-.110,-.027),(-.0795,-.058),(-.0795,-khop.RAY_KEP),(-.100,-khop.RAY_KEP),(-.135,-.050)]
    for x in(-.27,.21):
        k=B.gop(B.dun(kep,x-.055,x+.055,'x'),B.hop(x-.050,x+.050,-.075,.075,.05,zc-.06),B.tien([(x-.055,.124),(x+.055,.124)],(0,0,zc),n=16),B.hop(x-.055,x+.055,-.142,.142,zc-.016,zc+.016))
        k=B.tru(k,B.tien([(x-.2,.099),(x+.2,.099)],(0,0,zc),n=16))
        if B.net:
            _khe(k,X.hop(x-.2,x+.2,-.3,-.09,zc-.003,zc+.003,.001));_khe(k,X.hop(x-.2,x+.2,.09,.3,zc-.003,zc+.003,.001))
            for y in(-.105,.105):
                for u in(-.026,.026): k=X.cat(k,X.tien([(.02,.011),(.3,.011)],(x+u,y,zc),'z',.001),.002)
        B.ra('kep','O',k,.0036,12000);_vit(B,x,-.030,-.133,.026,'luc',.022,8)
    # thấu kính là mảng đục phủ màu, in chung một khối: khi ngắm, game dùng lớp phủ riêng cho ống phóng đại
    for x,r_ in((-.755,.113),(.715,.123)):
        B.ra('kinh','R_kinh',B.tien([(x-.004,r_),(x+.004,r_)],(0,0,zc),n=14))

# ---------------- ốp tay cầm: nối các lát ngang theo chiều đứng ----------------
def _cat(p,z):
    """Mép sau, mép trước của đường bao p tại độ cao z."""
    xs=[]
    for (a,b),(c,d) in zip(p,p[1:]+p[:1]):
        if (b-z)*(d-z)<0 or b==z: xs.append(a+(c-a)*(z-b)/(d-b) if d!=b else a)
    return min(xs),max(xs)
def _op(B,P,tram,phang=(.14,.62)):
    """tram: (z, nửa dày, phần dày còn lại ở mép sau, ở mép trước). phang: đoạn hông phẳng theo bề rộng. Khe cho khung lọt vào khoét sau."""
    T=[];f1,f2=phang
    for z,w,s,t in tram:
        a,b=_cat(P,z);x=lambda k:a+(b-a)*k
        nua=[(x(0),w*s*.62),(x(f1*.4),w*(s+1)/2),(x(f1),w),(x(f2),w),(x((f2+1.12)/2),min(w,w*(t+1.15)/2)),(x(1),w*t)]
        T.append((z,nua+[(u,-v) for u,v in reversed(nua)]))
    return B.loft(T[::-1],'z',bo=.006)
def _khe_khung(B,k):
    return B.tru(k,B.dun([(-.62,-.08),(-.525,-.285),(-.462,-.337),(-.500,-.396),(-.567,-.486),(-.635,-.60),(-.54,-.74),(-.355,-.69),(-.337,-.665),(-.309,-.584),(-.277,-.528),(-.232,-.486),(-.195,-.468),(-.14,-.459),(-.10,-.46),(-.10,-.08)],-WC+khop.LAN,WC-khop.LAN))
P_GO=[(-.457,-.200),(-.39,-.212),(-.33,-.240),(-.275,-.295),(-.231,-.365),(-.204,-.438),(-.184,-.495),(-.205,-.524),(-.262,-.540),(-.292,-.595),(-.318,-.680),(-.343,-.785),(-.347,-.90),(-.340,-1.0),(-.333,-1.065),(-.352,-1.108),(-.48,-1.130),(-.64,-1.132),(-.765,-1.118),(-.796,-1.09),
      (-.790,-1.03),(-.768,-.92),(-.735,-.79),(-.704,-.686),(-.672,-.60),(-.634,-.512),(-.599,-.434),(-.559,-.366),(-.525,-.318),(-.500,-.268),(-.488,-.225)]
def op_go(B):
    k=_op(B,P_GO,[(-.203,.078,1,1),(-.232,.090,1,1),(-.265,.093,1,1),(-.31,.095,.95,1),(-.375,.097,.9,1),(-.44,.099,.85,1),(-.492,.101,.8,1),(-.522,.102,.75,.85),(-.565,.103,.72,.50),(-.65,.105,.7,.42),(-.78,.108,.7,.40),(-.92,.111,.7,.40),(-1.05,.114,.7,.42),(-1.105,.110,.7,.45),(-1.129,.092,.7,.5)],(.12,.60))
    k=_khe_khung(B,k)
    Q=[(-.602,-.488),(-.567,-.560),(-.505,-.612),(-.446,-.640),(-.452,-.76),(-.468,-.88),(-.462,-1.055),(-.60,-1.075),(-.745,-1.055),(-.725,-.93),(-.690,-.79),(-.655,-.66)]          # mảng nhám
    if B.net:
        m=X.S(lambda x,y,z:np.broadcast_to(X._sdf2(X._canh(X.pg(Q,.02)),x.ravel(),z.ravel())[:,None,:],(x.size,y.size,z.size)),k.lo,k.hi)
        n=_nham(k,Q);_van_go(B,n,m);_day_ranh(B,k,'R_go3')
    else: B.ra('go','R_go',k)
    for q in(-1,1):
        _vit(B,-.590,-.80,q*.1075,.023,'xe',.007,8)
        if B.net: B.ra('dia','P',X.tien([(-.03,.037),(.0045,.037)] if q>0 else [(-.0045,.037),(.03,.037)],(-.452,q*.0965,-.400),'y',.002),.0026,900)
        else: B.ra('dia','P',H.tien([(-.03,.037),(.0045,.037)],(-.452,q*.0965,-.400),'y',12,dau=q))
def _van_go(B,k,m):
    """Vân gỗ chạy dọc tay cầm: vài lớp màu chìm dần dưới nhau; mảng nhám (m âm) sẫm hơn."""
    F=X.F
    def dom(hat,tl,ng):
        g=np.random.default_rng(hat);L=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
        return lambda x,y,z:F(ng)-sum(np.sin(F(w[0])*x+F(w[1])*y+F(w[2])*z+F(p)) for w,p in L)
    v1=dom(5,(150,45,6),1.0)
    B.ra('go1','R_go',X.S(lambda x,y,z:k.f(x,y,z)+F(.0016),k.lo,k.hi),.0045,60000)
    B.ra('go2','R_go2',X.S(lambda x,y,z:k.f(x,y,z)+np.minimum(np.clip(F(.02)*v1(x,y,z),0,F(.01)),np.clip(m.f(x,y,z)*F(.6),0,F(.01))),k.lo,k.hi),.0045,60000)
P_CS=[(-.526,-.212),(-.487,-.212),(-.398,-.226),(-.352,-.309),(-.305,-.365),(-.258,-.398),(-.214,-.420),(-.196,-.470),(-.192,-.530),(-.212,-.580),(-.250,-.618),(-.300,-.640),(-.322,-.672),(-.308,-.739),(-.338,-.802),(-.340,-.858),(-.318,-.911),(-.345,-.976),(-.342,-1.030),(-.335,-1.070),(-.360,-1.112),(-.50,-1.136),(-.66,-1.138),(-.78,-1.122),(-.806,-1.085),
      (-.795,-1.006),(-.770,-.869),(-.737,-.741),(-.694,-.606),(-.630,-.468),(-.580,-.368),(-.545,-.271)]
def op_cao_su(B):
    k=_op(B,P_CS,[(-.215,.080,1,1),(-.262,.094,.95,1),(-.36,.099,.85,1),(-.415,.102,.8,1),(-.47,.104,.75,.95),(-.53,.105,.7,.85),(-.58,.105,.7,.72),(-.625,.105,.7,.55),(-.672,.106,.7,.44),(-.739,.107,.7,.54),(-.802,.108,.7,.44),(-.858,.109,.7,.44),(-.911,.110,.7,.54),(-.976,.111,.7,.44),(-1.055,.112,.7,.48),(-1.108,.108,.7,.5),(-1.135,.088,.7,.5)],(.14,.60))
    k=_khe_khung(B,k)
    if B.net: _day_ranh(B,k,'R_cao_su3');k=_nham(k,[(-.600,-.47),(-.545,-.53),(-.475,-.60),(-.445,-.66),(-.455,-.80),(-.450,-.95),(-.475,-1.085),(-.62,-1.095),(-.752,-1.07),(-.735,-.95),(-.70,-.78),(-.655,-.62)],.044,.013,.004)
    B.ra('cao_su','R_cao_su',k,.0045,90000)
    for q in(-1,1): _vit(B,-.565,-.80,q*.108,.023,'luc',.006,8)
P_VAT=[(-.501,-.236),(-.440,-.244),(-.356,-.246),(-.318,-.309),(-.268,-.364),(-.220,-.397),(-.172,-.430),(-.152,-.480),(-.152,-.550),(-.176,-.612),(-.220,-.655),(-.262,-.676),(-.300,-.690),(-.312,-.715),(-.296,-.776),(-.330,-.834),(-.338,-.888),(-.314,-.950),(-.342,-1.006),(-.338,-1.065),(-.365,-1.115),(-.50,-1.142),(-.66,-1.146),(-.78,-1.128),(-.812,-1.085),
       (-.795,-1.0),(-.768,-.90),(-.732,-.78),(-.700,-.665),(-.648,-.555),(-.574,-.434),(-.528,-.360),(-.509,-.291)]
def op_vat(B):
    """Ốp cao su mặt đẽo to: ít lát hơn, nửa dày đổi luân phiên cho mảng sáng tối to như ảnh."""
    k=_op(B,P_VAT,[(-.240,.080,1,1),(-.30,.094,.9,1),(-.40,.102,.75,1),(-.48,.104,.65,.95),(-.56,.106,.6,.85),(-.64,.102,.65,.66),(-.705,.106,.5,.42),(-.776,.102,.62,.52),(-.86,.110,.5,.40),(-.95,.105,.62,.52),(-1.035,.114,.5,.42),(-1.105,.108,.55,.45),(-1.142,.086,.6,.5)],(.26,.54))
    k=_khe_khung(B,k)
    B.ra('cao_su','R_cao_su2',k,.0045,40000)
    for q in(-1,1): _vit(B,-.565,-.84,q*.1085,.024,'xe',.006,8)

_NONG=lambda t:lambda B=None:nong(B or Nhe(_goc('Mount_Barrel')),DAI_NONG[t],KHE_VE[t])
_OP=lambda f:lambda B=None:f(B or Nhe(_goc('Mount_Grip')))
PK=dict(kinh=dict(ong_luc=lambda B=None:ong_luc(B or Nhe())),nong=dict(ngan=_NONG('ngan'),vua=_NONG('vua'),dai=_NONG('dai')),ham=dict(ham_giat=lambda B=None:ham_giat(B or Nhe(_goc('Mount_Brake')))),op=dict(go=_OP(op_go),cao_su=_OP(op_cao_su),vat=_OP(op_vat)))
NET={t:(lambda f:lambda:f(Net()))(f) for t,f in dict(khung=khung,ngam_sau=ngam_sau,bua=bua,co=co_,o_quay=o_quay,dan_6=dan_6,can_day=can_day,canh_tay=canh_tay,chot_o=chot_o).items()}
for _c,_d in(('kinh','Mount_Optic'),('nong','Mount_Barrel'),('op','Mount_Grip'),('ham','Mount_Brake')):
    for _l,_f in PK[_c].items(): NET[f'{_c}_{_l}']=(lambda f,d:lambda:f(Net((0,0,0) if d=='Mount_Optic' else _goc(d))))(_f,_d)
CAU_HINH={'mac_dinh':[],'nong_vua':['nong_vua','op_cao_su','kinh_cham_do_nho'],'nong_dai':['nong_dai','ham_ham_giat','op_vat','kinh_ong_luc'],'san_ban':['nong_dai','op_go']}
TEN_CAU_HINH={'mac_dinh':'Mặc định: nòng ngắn, ốp gỗ','nong_vua':'Nòng vừa, chấm đỏ nhỏ','nong_dai':'Nòng dài có hãm giật, kính ống','san_ban':'Nòng dài, ốp gỗ'}
TEN_MON={'kinh_ong_luc':'Ống ngắm súng lục','nong_ngan':'Nòng ngắn','nong_vua':'Nòng vừa','nong_dai':'Nòng dài','ham_ham_giat':'Hãm giật','op_go':'Ốp gỗ','op_cao_su':'Ốp cao su','op_vat':'Ốp cao su mặt đẽo'}
THAO={'nong':(.55,0,0),'ham':(1.0,0,0),'op':(-.80,0,-.20),'kinh':(0,0,.6),'de_ray':(0,0,.3),'ngam_sau':(0,0,.25),'bua':(-.3,0,.25),'co':(.05,0,-.42),'o_quay':(.10,-.55,-.35),'dan_6':(-.42,-.55,-.35),'can_day':(.62,-.55,-.35),'canh_tay':(.35,-.35,-.55),'chot_o':(0,.35,.0)}
_MO_O=dict(tam=(0,)+TRUC_O,truc=(1,0,0),xoay=-88)
MO={'bua':dict(tam=(TRUC_BUA[0],0,TRUC_BUA[1]),truc=(0,1,0),xoay=-38),'co':dict(tam=(TRUC_CO[0],0,TRUC_CO[1]),truc=(0,1,0),xoay=12),'o_quay':_MO_O,'dan_6':_MO_O,'can_day':_MO_O,'canh_tay':_MO_O}      # búa lên, cò bóp, ổ quay mở sang trái
BAY={'nong_ngan':((.5,0,-.3),(668.2814,404.3256)),'nong_vua':((1.66,0,0),(1116.5,427.5)),'nong_dai':((2.19,0,0),(1157,547.5)),'ham_ham_giat':((2.19+.415,0,0),(1266,581)),
     'op_go':((-.80,0,-1.09),(79,507)),'op_cao_su':((-.80,0,-1.09),(181,534)),'op_vat':((-.80,0,-1.09),(284,560))}      # điểm trên món (tọa độ súng), điểm ảnh
# Nòng ngắn để nguyên chỗ lắp (điểm nhìn của máy ảnh): ảnh mẫu vẽ thân đã lắp nòng. Kính không bày: có kính thì thân đổi thước ngắm lấy đế ray, khác ảnh.
MOC=[((1.09,0,0),(781.5,367.5),'tâm miệng nòng'),((0,0,0),(574.8,322.0),'trục nòng kéo về sau'),((.502,-.109,-.055),(656,362),'tâm buồng đạn trên, vòng buồng 25 mm'),((.502,-.109,-.181),(655,388),'tâm buồng đạn dưới'),
     ((.040,-.082,.190),(572,286),'tai thước ngắm gần'),((.012,.082,.190),(587,280),'tai thước ngắm xa'),((.118,-.197,-.12),(572,360),'vành sau ổ quay, đường kính thật 39,4 mm'),
     ((-.763,-.053,-1.08),(434,506),'góc sau đáy tay cầm'),((-.365,-.053,-1.10),(504,528),'góc trước đáy tay cầm'),((.196,-.055,-.732),(605,481),'đáy vòng cò')]
ANH_MAU=dict(co=(1344,756),yaw=31.5,pitch=21.9,xa=20.0,nhin=(.5,0,-.3),a=(1.09,0,0),b=(0,0,0),pa=(781.5,367.5),pb=(574.8,322.0),luoi=(-1.0,1.3,-1.3,.4),den=((.2,0,-.4),4.5))

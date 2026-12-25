"""Khẩu 10: shotgun chiến thuật kiểu SPAS-12 (tên làm việc; tên trong game đặt sau). Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/10-spas-12.png.
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY qua máy ảnh ANH_MAU (đổi điểm ảnh sang tọa độ súng bằng may_anh.nguoc).
x = 0 gần mặt sau thân máy; z = 0 là trục nòng; miệng nòng ở x = 7,8 (đặt cỡ 780 mm). Bề dày ngang (trục Y) đọc từ mặt trên và mặt trước lộ ra trong ảnh.
Bộ phận gốc: than_may, hop_co (hộp cò và đuôi thân), chot_bang (lẫy và khoen của báng gập), tay_cam, vong_co, co, khoa_nong, nong, ong_dan, op_tren (ốp che nòng có lỗ), op_bom (ốp bơm).
Phụ kiện riêng của khẩu (dựng sẵn ở vị trí lắp): pk_bang_gap (báng gập có móc, mặc định), pk_bang_co_dinh, pk_cam_ar (tay cầm thay),
pk_op_gan (ốp bơm gân), pk_op_ray (ốp ray bốn mặt), pk_dau_mo_vit, pk_dau_rang_cua, pk_kinh_thuoc (thước ngắm sau gắn ray).
Kính, giảm thanh, ống nối đầu nòng: dùng chung (phu_kien_chung.py), khẩu này chỉ khai GAN.
Ốp: ốp mặc định là cặp op_tren + op_bom đang lắp trên thân trong ảnh mẫu; lắp pk_op_gan hay pk_op_ray thì bỏ cả cặp.

LỖI ĐÃ BIẾT:
- Báng gập xoay quanh núm chốt được 152 độ rồi chạm ray trên thân, nên chưa nằm sát lưng súng. Muốn nằm sát phải bỏ ray hoặc đổi chỗ chốt so với ảnh mẫu.
- Hai má kẹp của báng gập đặt rộng hơn ảnh mẫu (nửa bề ngang 0,25 so với 0,16) để ôm ngoài đuôi thân; kẹp hẹp như ảnh thì đâm vào thân.
- Ốp gân dời ra trước 12 mm và ốp ray cao hơn ảnh khoảng một phần mười để không đâm vào thân máy và nòng.
- Thân trần, báng gập, ốp gân, ốp ray xem số tam giác ở kiem.py: ba phụ kiện này quá trần TẠM 800.
- Lỗ trên ốp là hốc có lòng tối, không thông sang bên kia như vài lỗ trên cùng của ảnh mẫu."""
from kit import *
from kit import _xong
import bpy,math,bmesh
from mathutils import Matrix,Vector
import phu_kien_chung as C

W=.22                       # nửa bề dày thân máy
ZO,RN,RO=-.368,.128,.1475   # trục ống đạn, bán kính nòng, bán kính ống đạn
VAT_LIEU_RIENG={'R_nhua':dict(ten='Tactical Grey Polymer',kieu='nhua',mau='3E4144'),     # nhựa sáng hơn N một chút, đo từ ảnh mẫu
                'R_thep':dict(ten='Phosphate Steel',kieu='thep',mau='595B5C')}       # thép ốp trên, nòng, ốp bơm: đo từ ảnh mẫu, tính cả mặt sáng

# ---------------- phép dựng riêng ----------------
def vong_khoi(L,m):
    """Khối nối các vòng điểm (x,y,z) cùng số đỉnh, bịt hai đầu. Dùng khi mặt cắt không vuông góc trục nòng (tay cầm, đế báng xiên)."""
    bm=bmesh.new();R=[[bm.verts.new(p) for p in s] for s in L];n=len(R[0]);bm.faces.new(R[0]);bm.faces.new(R[-1][::-1])
    for a,b in zip(R,R[1:]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def lat(xs,zs,xt,zt,w,vs=.10,vt=.05,ws=.45,wt=.72):
    """Một lát ngang của tay cầm: mép sau (xs,zs), mép trước (xt,zt), nửa dày w; vát sau vs, vát trước vt."""
    z=lambda x:zs+(zt-zs)*(x-xs)/(xt-xs)
    P=[(xs,-w*ws),(xs+vs,-w),(xt-vt,-w),(xt,-w*wt),(xt,w*wt),(xt-vt,w),(xs+vs,w),(xs,w*ws)]
    return [(x,y,z(x)) for x,y in P]
def xien(s,xt,xd):
    """Đặt mặt cắt s=[(y,z)] lên mặt phẳng xiên: x = xt ở điểm cao nhất, xd ở điểm thấp nhất."""
    zt=max(z for y,z in s);zd=min(z for y,z in s);return [(xt+(xd-xt)*(zt-z)/(zt-zd),y,z) for y,z in s]
def ranh(x1,x2,z,h,y,sau=.05,n=3):
    """Dao khoét lỗ dài bo hai đầu trên mặt hông ở y, ăn sâu `sau`."""
    r=h/2;P=[(x1+r-r*math.sin(math.pi*i/n),z+r*math.cos(math.pi*i/n)) for i in range(n+1)]+[(x2-r+r*math.sin(math.pi*i/n),z-r*math.cos(math.pi*i/n)) for i in range(n+1)]
    return moi(tam,P,sau*2,'D',y,0)
def ranh_xoay(x1,x2,h,goc,tam_,sau=.05,n=3):
    """Như ranh nhưng mặt khoét xoay quanh trục nòng: goc=90 là khoét từ trên xuống. tam_=(y,z) điểm giữa trên mặt."""
    o=ranh(x1,x2,0,h,0,sau,n);o.data.transform(Matrix.Translation((0,*tam_))@Matrix.Rotation(math.radians(goc),4,'X'));return o
def khoen(P,r,m='S',n=5):
    for a,b in zip(P,P[1:]): tru(a,b,r,m,n)
def dinh(x,z,y,r,m='S',n=6):
    """Đầu đinh tán nổi hai bên (nhẹ hơn oc của kit bốn lần)."""
    for q in(-1,1): tru((x,q*(y-.015),z),(x,q*(y+.014),z),r,m,n)
def vo(x1,x2,ngoai,trong,m):
    """Vỏ rỗng dọc nòng: mặt cắt ngoài và trong cùng số đỉnh."""
    bm=bmesh.new();V=[[bm.verts.new((x,y,z)) for y,z in s] for x in(x1,x2) for s in(ngoai,trong)];n=len(ngoai)
    for j in range(n):
        k=(j+1)%n
        for a,b in((0,2),(3,1),(1,0),(2,3)): bm.faces.new((V[a][j],V[a][k],V[b][k],V[b][j]))
    return _xong(bm,m)

# ---------------- thân ----------------
def than_sung():
    bo('than_may')
    s=lambda zt,vb,zb,vd=.087:mc2(zt,zb,.13,(W,vb),(W,zb+vd),.15)
    o=moi(than,[(.64,s(.02,-.06,-.50)),(.90,s(.125,.03,-.557)),(2.52,s(.125,.03,-.557)),(2.60,s(.125,.03,-.60)),(2.875,s(.125,.03,-.60))],'H')
    khoet(o,moi(tam,[(1.84,-.10),(1.84,.04),(1.89,.092),(2.68,.092),(2.68,-.155),(1.89,-.155)],.36,'H',-.22,0),   # cửa thoát vỏ khoét thật, ăn cả mặt vát
            ranh(1.25,1.90,-.12,.084,-W,.05))                                                                   # khe chạy của tay kéo
    hop(1.58,-.12,.7,.12,.02,'D',-.185,0);hop(2.26,0,.86,.24,.02,'D',-.05,0)                                    # lòng khe và lòng cửa
    hop(1.985,.155,1.68,.06,.18,'O',0,0);than([(1.144,mc(.24,.175,.13,.9,.6,.2,.4)),(2.83,mc(.24,.175,.13,.9,.6,.2,.4))],'O')   # chân và thân ray
    for i in range(13): hop(1.19+i*.1333,.264,.085,.056,.25,'O',0,0)
    hop(2.68,-.407,.085,.093,.05,'H',-W,0)                                                                    # nút nhả đạn
    dinh(.926,-.389,W,.032,'A');dinh(1.481,-.388,W,.032,'A')
    bo('hop_co')
    tam([(.78,.04),(.66,.03),(.426,-.004),(.037,-.177),(-.019,-.335),(.014,-.468),(.057,-.547),(.159,-.595),(.28,-.68),(.66,-.68),(.70,-.56),(.78,-.5)],.375,'R_nhua',0,.03)
    for q in(-1,1):
        chot_=lambda r1,r2,y1,y2,m,n=10:tru((.456,q*(y1-.01),-.124),(.456,q*y2,-.124),r1,m,n)
        chot_(.125,0,.185,.235,'H');chot_(.085,0,.23,.25,'A',8);chot_(.038,0,.245,.254,'D',6)                       # núm chốt báng
    bo('chot_bang')                                                                                     # lẫy khóa, chốt và khoen của báng gập
    for q in(-1,1):
        hop(.25,-.222,.36,.045,.03,'A',q*.196,0,27)                       # lẫy khóa báng
        tru((.096,q*.17,-.305),(.096,q*.25,-.305),.036,'S',6)
    khoen([(.21,-.19,-.12),(.21,-.17,-.02),(.21,-.09,.035),(.21,.09,.035),(.21,.17,-.02),(.21,.19,-.12)],.03,'S',4)     # khoen dây đeo sau
    bo('tay_cam')
    L=[(.165,-.60,.665,-.60,.192),(.25,-.705,.69,-.715,.19),(.262,-.833,.703,-.86,.186),(.225,-.93,.69,-.90,.182),(.125,-1.09,.545,-1.15,.178),(.022,-1.265,.43,-1.40,.178),
       (-.055,-1.42,.388,-1.57,.18),(-.092,-1.57,.40,-1.71,.185),(-.08,-1.70,.456,-1.80,.185),(-.01,-1.80,.44,-1.845,.17)]
    o=moi(vong_khoi,[lat(*a,.10,.025,.5,.9) for a in L],'R_nhua')
    G=[((.292,-.988),(.60,-.998)),((.226,-1.111),(.53,-1.12)),((.137,-1.24),(.47,-1.251)),((.07,-1.368),(.42,-1.388)),((.017,-1.48),(.37,-1.511)),((-.0,-1.617),(.345,-1.649))]
    khoet(o,*[moi(hop,(a[0]+b[0])/2,(a[1]+b[1])/2,b[0]-a[0],.036,.05,'R_nhua',q*.19,0,math.degrees(math.atan2(b[1]-a[1],b[0]-a[0]))) for a,b in G for q in(-1,1)])
    dinh(.52,-.79,.183,.034,'R_nhua');dinh(.2,-1.565,.182,.032,'R_nhua')
    bo('vong_co')
    o=moi(tam,[(.70,-.53),(.70,-.62),(.853,-.92),(.96,-.979),(1.173,-.995),(1.386,-.902),(1.506,-.80),(1.6,-.756),(1.8,-.68),(1.85,-.59),(1.85,-.53)],.15,'H',0,0)
    khoet(o,moi(tam,[(.849,-.68),(.866,-.833),(1.026,-.905),(1.253,-.908),(1.342,-.841),(1.369,-.695),(1.286,-.604),(.87,-.604)],.4,'H',0,0))
    hop(1.67,-.67,.16,.10,.26,'H',0,0,12)                                                                    # lẫy nhả dưới thân
    bo('co')
    tam([(.875,-.58),(.955,-.58),(.96,-.80),(1.04,-.88),(.985,-.91),(.905,-.85)],.05,'S',0,0)
    bo('khoa_nong')
    tien([(1.86,.13),(1.89,.15),(2.675,.15)],'A',10,z=-.03,y=-.05)
    hop(2.43,-.117,.08,.08,.24,'A',-.30,.012)                                                                   # tay kéo khóa nòng
    bo('nong')
    tien([(2.86,RN),(7.50,RN),(7.505,.117),(7.525,.117),(7.53,RN),(7.64,RN)],'R_thep',10);ong(7.64,7.8,RN,.088,'R_thep',10);tien([(7.63,.1),(7.66,.1)],'D',10)
    tam([(7.04,.10),(7.06,.16),(7.58,.16),(7.6,.10)],.1,'R_thep',0,0)                                          # đế đầu ruồi
    tam([(7.283,.15),(7.283,.19),(7.336,.266),(7.34,.355),(7.51,.361),(7.59,.15)],.055,'R_thep',0,0)         # đầu ruồi
    bo('ong_dan')
    tien([(2.86,RO),(5.845,RO),(5.846,.195),(6.07,.195),(6.071,.165),(6.16,.165),(6.161,.18),(6.29,.18),(6.291,.192),(6.36,.192),(6.361,RO),(7.71,RO)],'H',10,z=ZO)
    hop(6.05,-.16,.12,.14,.10,'S',0,.01)                                                                        # đai nối nòng với ống đạn
    z=ZO-.17;khoen([(6.325,-.09,z),(6.325,-.13,z-.06),(6.325,-.11,z-.16),(6.325,.11,z-.16),(6.325,.13,z-.06),(6.325,.09,z)],.02,'S',4)   # khoen dây đeo trước

def op_mac_dinh():
    bo('op_tren')                                                                                       # ốp che nòng: khối sau cao, dốc xuống khối trước thấp
    st=lambda zt,vb,w:mc2(zt,-.01,w*.62,(w,vb),(w,.0),w*.95)
    o=moi(than,[(2.875,st(.245,.195,W)),(3.77,st(.245,.195,W)),(4.19,st(.193,.145,.19)),(5.90,st(.193,.145,.19)),(5.93,st(.18,.13,.175))],'R_thep')
    d=[]
    for x in(3.03,3.42,3.83,4.21,4.62,5.03,5.446):                                                      # bảy lỗ hông
        w=W if x<3.77 else .205 if x<4.19 else .19
        d+=[ranh(x,x+.32,.075,.072,q*w) for q in(-1,1)]
    for x1,x2 in((3.41,3.69),(3.85,4.13),(4.22,4.54),(4.63,4.95),(5.03,5.34),(5.44,5.77)):              # hai hàng lỗ mặt trên
        d+=[ranh_xoay(x1,x2,.075,90,(q*.064,.245 if x1<3.77 else .22 if x1<4.19 else .193),.055) for q in(-1,1)]
    khoet(o,*d)
    hop(3.33,.12,.86,.17,.37,'D',0,0);hop(4.86,.085,1.94,.15,.315,'D',0,0);hop(3.99,.09,.36,.17,.325,'D',0,0,-7)     # lòng tối sau các lỗ
    than([(3.80,mc2(-.0,-.165,.1,(.12,-.02),(.12,-.12),.09)),(5.88,mc2(-.0,-.165,.1,(.12,-.02),(.12,-.12),.09))],'S')          # máng dưới nòng, che khe giữa ốp và ống đạn
    o=moi(tam,[(3.08,.22),(3.08,.41),(3.12,.44),(3.17,.44),(3.18,.33),(3.30,.285),(3.32,.22)],.15,'R_thep',0,0)  # thước ngắm sau
    khoet(o,moi(hop,3.12,.42,.3,.1,.05,'R_thep',0,0))
    bo('op_bom')                                                                                        # ốp bơm trượt trên ống đạn, ôm sát mép dưới ốp trên
    sb=lambda g:mc10(-.012,-.62+g,.2-g,(W-g,-.03),(W-g,-.30),(.18-g,-.50),.12-g)
    o=moi(than,[(2.88,sb(0)),(3.83,sb(0)),(3.86,sb(.02))],'H');d=[]
    for q in(-1,1):
        d.append(moi(hop,3.45,-.09,.96,.165,.03,'D',q*W,0))                                             # mảng lõm trên
        for z,y,X in((-.255,.22,((3.19,3.485),(3.59,3.81))),(-.38,.205,((2.97,3.29),(3.38,3.70))),(-.52,.17,((3.16,3.47),(3.57,3.80)))):
            d+=[ranh(a,b,z,.072,q*y) for a,b in X]
    khoet(o,*d)
    hop(3.38,-.255,.92,.09,.38,'D',0,0);hop(3.36,-.38,.88,.09,.34,'D',0,0);hop(3.48,-.52,.72,.08,.27,'D',0,0);tien([(3.8,.172),(3.863,.172)],'D',10,z=ZO)   # khe tối quanh ống đạn

# ---------------- báng ----------------
def bang_gap():
    bo('pk_bang_gap');TH='H'
    for q in(-1,1):                                                                                     # hai má kẹp ngoài đuôi thân, xoay quanh núm chốt
        tam([(.10,.0),(.34,.06),(.56,.07),(.67,-.0),(.71,-.18),(.63,-.36),(.50,-.46),(.28,-.50),(.10,-.46)],.045,TH,q*.23,0)
        tru((.456,q*.25,-.124),(.456,q*.275,-.124),.17,TH,10);tru((.456,q*.27,-.124),(.456,q*.33,-.124),.105,TH,6)
        L=[(-.95,-.465,-.815,.10),(-.05,-.13,-.525,.215),(.16,-.03,-.46,.23)]                          # tay trước: hai tấm bên, hở ở giữa, loe ra ôm đuôi thân
        o=moi(than,[(x,[(q*y-.025,zt),(q*y+.025,zt),(q*y+.025,zb),(q*y-.025,zb)]) for x,zt,zb,y in L],TH)
        y=lambda x:.10+.115*(x+.95)/.9
        khoet(o,moi(vong_khoi,[[(x,q*(y(x)+e),z) for x,z in((-.90,-.60),(-.82,-.71),(-.12,-.45),(-.08,-.36),(-.16,-.25),(-.88,-.54))] for e in(.013,.08)],TH))
    hop(-.93,-.62,.10,.36,.24,TH,0,.012)
    t=mc2(-.41,-.82,.09,(.13,-.47),(.13,-.76),.09)
    o=moi(than,[(-2.32,t),(-.90,t)],TH);khoet(o,*[moi(tru,(x,-.3,-.635),(x,.3,-.635),.1,TH,10) for x in(-2.068,-1.775,-1.469,-1.176)])
    tam([(-2.637,-.498),(-2.61,-.433),(-2.41,-.44),(-2.31,-.48),(-2.297,-1.09),(-2.41,-1.497),(-2.424,-1.56),(-2.583,-1.55),(-2.61,-1.478)],.40,TH,0,.03)       # đế báng
    hop(-1.42,-.40,1.10,.05,.30,TH,0,0);dinh(-2.47,-.62,.2,.045,TH);dinh(-2.47,-.80,.2,.04,TH)
    tam([(-2.35,-.78),(-2.12,-.78),(-2.234,-.951),(-2.23,-1.178),(-2.27,-1.5),(-2.38,-1.5)],.17,TH,0,.012)                                                       # chân móc
    dai([(-2.32,-1.40),(-2.31,-1.60),(-2.067,-1.85),(-1.775,-1.892),(-1.475,-1.748),(-1.345,-1.55),(-1.31,-1.44)],.105,.16,TH,0,False,.014)                      # móc
def bang_co_dinh():
    bo('pk_bang_co_dinh');M='R_nhua'
    s=lambda zt,vb,zb,w:mc2(zt,zb,w*.55,(w,vb),(w,zb+.12),w*.6)
    A=[(.05,.07,-.0,-.61,.19),(-.34,-.025,-.12,-.63,.185),(-.73,-.164,-.215,-.73,.18),(-1.14,-.15,-.20,-.90,.185),(-2.1,-.218,-.30,-1.30,.20)]
    L=[[(x,y,z) for y,z in s(*a)] for x,*a in A];ra=s(-.255,-.345,-1.485,.205);L.append(xien(ra,-2.70,-2.49))
    o=moi(vong_khoi,L,M)
    khoet(o,*[moi(tam,[(-2.184,-.547),(-1.731,-.449),(-1.677,-.822),(-2.09,-.924)],.07,M,q*.205,0) for q in(-1,1)],
        moi(tru,(-.05,0,-.15),(.2,0,-.15),.145,M,6),moi(tru,(-.05,0,-.42),(.2,0,-.42),.085,M,8))
    for q in(-1,1): tam([(-1.99,-.50),(-1.92,-.49),(-1.86,-.86),(-1.93,-.88)],.03,M,q*.18,.004)                  # gân đứng trong hốc
    tru((-.045,0,-.15),(-.035,0,-.15),.14,'D',6);tru((-.045,0,-.42),(-.035,0,-.42),.08,'D',8)
    p=s(-.25,-.34,-1.51,.21);vong_khoi([xien(p,-2.72,-2.505),xien(p,-2.93,-2.78),xien(no(p,-.025),-2.97,-2.82)],M)   # đế cao su
    for i in range(8): z=-.50-.098*i;hop(-2.80+.018*i,z,.10,.042,.424,'D',0,0,-3)
    dai([(-2.10,-1.27),(-2.17,-1.42),(-2.13,-1.52),(-1.97,-1.45),(-1.92,-1.33),(-1.97,-1.22)],.035,.05,'S')
def cam_ar():
    bo('pk_cam_ar');M='R_nhua'
    o=moi(vong_khoi,[lat(.13,-.62,.70,-.62,.215,.08,.05),lat(.20,-.78,.73,-.78,.215,.08,.05),lat(.225,-.87,.76,-.92,.20),lat(.19,-1.0,.80,-1.04,.18),lat(.125,-1.13,.65,-1.17,.165),
        lat(.055,-1.28,.59,-1.285,.16),lat(.02,-1.35,.636,-1.375,.16),lat(-.06,-1.50,.51,-1.49,.16),lat(-.12,-1.65,.42,-1.70,.16),lat(-.16,-1.79,.40,-1.80,.17),lat(-.13,-1.86,.43,-1.95,.165)],M)
    khoet(o,moi(tam,[(.30,-.5),(.30,-.80),(.42,-.88),(1.0,-.92),(1.0,-.5)],.29,M,0,0))                           # hốc chữ U ôm hộp cò
    for q in(-1,1): tam([(.20,-1.10),(.54,-1.16),(.47,-1.40),(.33,-1.74),(-.04,-1.70),(.04,-1.38)],.03,M,q*.162,.012)   # mảng nhám hai má
    for q in(-1,1):
        for i in range(8): hop(.32-.024*i,-1.19-.062*i,.30,.016,.018,M,q*.176,0,-6)

# ---------------- ốp thay ----------------
def op_gan():
    bo('pk_op_gan');M='N';d=.12
    s=lambda zt,zb,w=.24:mc2(zt,zb,w*.9,(w,zt-.03),(w,zb+.12),w*.62)
    o=moi(than,[(2.88,s(-.29,-.64,.21)),(2.99,s(-.27,-.70,.22)),(2.995,s(-.05,-.78)),(3.12,s(-.03,-.74)),(3.24,s(-.02,-.69)),(4.09,s(-.01,-.675)),(4.48,s(-.0,-.76)),(5.13,s(.0,-.74)),(5.30,s(-.19,-.66,.225))],M)
    khoet(o,moi(hop,4.2,.1,3.4,.62,.32,M,0,0),*[moi(hop,3.19+.147*i,-.35,.05,.54,.05,M,q*.24,0) for i in range(10) for q in(-1,1)])     # lòng máng và mười rãnh đứng
    tien([(5.24,.155),(5.36,.155),(5.365,.17),(5.42,.17)],M,10,z=ZO);ong(5.42,5.50,.17,.148,M,10,z=ZO);tien([(5.40,.146),(5.43,.146)],'D',10,z=ZO)
    for q in(-1,1): tru((5.07,q*.215,-.538),(5.07,q*.243,-.538),.032,'D',8)
def op_ray():
    bo('pk_op_ray');M='O';zt,zb,x1,x2=.17,-.55,3.55,5.16
    ng=[(-.12,zt),(.12,zt),(.25,.03),(.25,-.41),(.12,zb),(-.12,zb),(-.25,-.41),(-.25,.03)];tr=[(y*.82,-.19+(z+.19)*.9) for y,z in ng]
    o=moi(vo,x1,x2,ng,tr,M)
    khoet(o,*[ranh_xoay(x1+.07+i*.38,x1+.35+i*.38,.075,q*47,(q*.185,.10),.06,2) for i in range(4) for q in(-1,1)])                        # bốn lỗ trên mỗi mặt vát trên
    for q in(-1,1):                                                                                     # hai càng sau hẹp hơn thân ốp
        t=[(q*y,z) for y,z in((.235,.03),(.235,-.34),(.15,-.47),(.11,-.44),(.185,-.32),(.185,.03))];o=moi(than,[(2.89,t),(3.6,t)],M)
        khoet(o,ranh(3.10,3.46,-.20,.075,q*.235,.03,2));hop(3.28,-.20,.30,.03,.012,'D',q*.208,0)
    cy=(zt+zb)/2
    for a,cao,n in((0,(zt-zb)/2,12),(90,.25,9),(180,(zt-zb)/2,10),(270,.25,9)):                          # ray bốn mặt
        L=x2-x1-.02 if a in(0,180) else 1.50;b=.24 if a in(0,180) else .28;k=len(bo_nay());hop(x1+.0+L/2,cao+.012,L,.03,b*.72,M,0,0)
        for i in range(n): hop(x1+.05+i*(L-.1)/(n-1),cao+.045,(L/n)*.62,.05,b,M,0,0)
        for u in bo_nay()[k:]: u.data.transform(Matrix.Translation((0,0,cy))@Matrix.Rotation(math.radians(a),4,'X'))

# ---------------- đầu nòng riêng của khẩu ----------------
def mo_vit():
    bo('pk_dau_mo_vit');x=7.62;r,k=.184,.165
    tien([(x,r)]+[(x+a,b) for i in range(3) for a,b in((.09+i*.09,r),(.092+i*.09,k),(.118+i*.09,k),(.12+i*.09,r))]+[(x+.54,r),(x+.62,.14)],'O',10)
    for q in(1,-1):                                                                                     # hai lá loe ngang, hở ở giữa
        R=lambda x_,w,z1,z2,b=0:[(x_,-w,q*z1),(x_+b,0,q*z1),(x_,w,q*z1),(x_,w*.94,q*z2),(x_+b,0,q*z2),(x_,-w*.94,q*z2)]
        o=moi(vong_khoi,[R(8.05,.12,.045,.15),R(8.22,.17,.04,.155),R(8.90,.43,.045,.105,.09)],'O')
        if q>0:
            hop(8.21,0,.10,.11,.29,'D',0,0)                                                                      # đáy khe tối giữa hai lá
            d=[]
            for i in range(4):
                a=(i-1.5)*.105;e=moi(hop,0,0,.52,.2,.042,'O',0,0);e.data.transform(Matrix.Translation((8.58,(i-1.5)*.145,.1))@Matrix.Rotation(a*1.8,4,'Z'));d.append(e)
            khoet(o,*d)
def rang_cua():
    bo('pk_dau_rang_cua');x=7.62;R,r,n=.214,.135,8
    tien([(x,.165),(x+.02,.178),(x+.17,.178),(x+.19,.203),(x+.255,.203),(x+.26,.19),(x+.275,.19),(x+.28,R),(x+.30,R)],'O',n)
    dung_=lambda cx,q:moi(tam,[(cx+a*.042,b) for a,b in((-1,-.08),(-.5,-.12),(.5,-.12),(1,-.08),(1,.08),(.5,.12),(-.5,.12),(-1,.08))],.12,'O',q*.2,0)
    o=moi(ong,x+.30,x+.96,R,r,'O',n)
    khoet(o,*[dung_(8.166+i*.16,q) for i in range(3) for q in(-1,1)],*[moi(tru,(8.166+i*.16,0,.1),(8.166+i*.16,0,.3),.055,'O',8) for i in range(3)])
    tien([(x+.29,.14),(x+.32,.14)],'D',n)
    for i in range(n):                                                                                  # tám răng nhọn quanh miệng
        bm=bmesh.new();P=lambda x_,rr,a:bm.verts.new((x_,rr*math.sin(a),rr*math.cos(a)));w=math.pi/n;a=2*w*(i+1);c=math.cos(w)
        A=[P(x+.95,R,a-w),P(x+.95,R,a+w),P(x+1.10,R*c,a)];B=[P(x+.95,r,a-w),P(x+.95,r,a+w),P(x+1.10,r*c+.03,a)]
        bm.faces.new(A);bm.faces.new(B[::-1])
        for j in range(3): bm.faces.new((A[j],B[j],B[(j+1)%3],A[(j+1)%3]))
        _xong(bm,'O')

# ---------------- thước ngắm sau gắn ray ----------------
def kinh_thuoc():
    bo('pk_kinh_thuoc');e=.40;P=lambda L:[(x+e,z) for x,z in L]                                          # e: dời theo ray
    t=[(-.12,.365),(.12,.365),(.17,.315),(.17,.17),(.133,.17),(.133,.292),(-.133,.292),(-.133,.17),(-.17,.17),(-.17,.315)];than([(.854+e,t),(1.88+e,t)],'O')   # đế có rãnh ôm ray
    for q in(-1,1):
        tam(P([(.869,.33),(.869,.482),(1.016,.674),(1.189,.685),(1.30,.60),(1.389,.528),(1.748,.505),(1.762,.33)]),.045,'O',q*.105,.01)   # hai má che
    tam(P([(1.02,.35),(1.02,.44),(1.30,.51),(1.42,.49),(1.42,.46),(1.60,.475),(1.60,.44),(1.74,.45),(1.74,.35)]),.17,'O',0,0)
    o=moi(tam,P([(1.05,.44),(1.05,.60),(1.10,.64),(1.15,.60),(1.15,.44)]),.12,'O',0,0);khoet(o,moi(tru,(1.0+e,0,.565),(1.3+e,0,.565),.035,'O',6))   # lỗ ngắm
    tru((1.10+e,-.12,.49),(1.10+e,-.175,.49),.095,'O',10);tru((1.10+e,-.17,.49),(1.10+e,-.19,.49),.05,'O',8)      # núm chỉnh

# ---------------- khai báo ----------------
PK={'bang_gap':bang_gap,'bang_co_dinh':bang_co_dinh,'cam_ar':cam_ar,'op_gan':op_gan,'op_ray':op_ray,'dau_mo_vit':mo_vit,'dau_rang_cua':rang_cua,'kinh_thuoc':kinh_thuoc}
GAN={'kinh':(1.99,0,.287),'dau':(7.8,0,0,.128)}
DUNG_CHUNG={'kinh_holo':'holo','kinh_cham_do':'phan_xa','dau_giam_thanh':'giam_thanh'}
# Phụ kiện rời trong ảnh mẫu vẽ to hơn tỉ lệ thân: dáng đo theo ảnh, khi lắp thu cả món đều ba chiều về cỡ đồ thật (luật lắp, mục 7 của khung).
# (tỉ lệ, điểm giữ nguyên, dời). Kiểu chụp so giữ cỡ trong ảnh để chồng bóng dáng.
CO_THAT={'cam_ar':(.82,(.47,0,-.62),(0,0,0)),'dau_mo_vit':(.80,(7.62,0,0),(0,0,0)),'dau_rang_cua':(.80,(7.62,0,0),(0,0,0)),
         'kinh_thuoc':(.80,(1.75,0,.292),(0,0,0)),'bang_co_dinh':(1,(0,0,0),(.28,0,0))}
def lap_co_that(p):
    """Dựng một phụ kiện rồi thu về cỡ thật; dao khoét chưa áp dụng cũng thu theo."""
    cu=set(bpy.data.objects);PK[p]();k,g,d=CO_THAT[p];g=Vector(g)
    M=Matrix.Translation(g+Vector(d))@Matrix.Scale(k,4)@Matrix.Translation(-g)
    for o in set(bpy.data.objects)-cu: o.data.transform(M);o['vat']=o.get('vat',0)*k
def dung(ds):
    than_sung();op_mac_dinh()
    so=set(ds)==set(BAY)
    for p in ds:
        if p in CO_THAT and not so: lap_co_that(p)
        elif p in PK: PK[p]()
        elif p in DUNG_CHUNG:
            bo('pk_'+p);C.lap(DUNG_CHUNG[p],GAN[p.split('_')[0]])
    if not so:
        if any(p.startswith('op_') for p in ds): xoa_bo('op_tren');xoa_bo('op_bom')
        if 'cam_ar' in ds: xoa_bo('tay_cam')
        if 'bang_co_dinh' in ds: xoa_bo('chot_bang')
TEN_KHAU='Khẩu 10: shotgun chiến thuật (kiểu SPAS-12)'
DAI=7.8
CAU_HINH={'mac_dinh':['bang_gap'],
          'bom_gan':['bang_co_dinh','op_gan','cam_ar','kinh_thuoc','dau_rang_cua'],
          'ray':['bang_gap','op_ray','kinh_holo','dau_mo_vit'],
          'tran':[]}
# chỗ của từng phụ kiện trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_gap':((.45,-.34,-.115),(318,209)),'bang_co_dinh':((.02,0,-.28),(294.5,386)),'cam_ar':((.2,-.19,-.62),(220,475.5)),
     'op_gan':((5.50,0,ZO),(1104,222)),'op_ray':((5.16,0,-.19),(1031,316)),
     'dau_mo_vit':((7.62,0,0),(1106.8,508.5)),'dau_rang_cua':((7.62,0,0),(1091.6,588.5)),'kinh_thuoc':((2.2,-.16,.30),(503,181.5))}
THAO=dict(hop_co=(-.25,0,-.55),chot_bang=(-.25,0,.75),tay_cam=(-.35,0,-1.5),vong_co=(.1,0,-1.0),co=(.15,0,-1.75),khoa_nong=(0,0,1.2),nong=(1.6,0,.75),ong_dan=(1.0,0,-1.4),
          op_tren=(.4,0,1.5),op_bom=(.5,0,-1.0),bang=(-1.5,0,0),cam=(-.25,0,-1.2),op=(.5,0,-1.0),dau=(1.6,0,0),kinh=(0,0,1.1))
MO=dict(khoa_nong=(-.55,0,0),op_bom=(.55,0,0),op=(.55,0,0),bang=dict(tam=(.456,0,-.124),truc=(0,1,0),xoay=152))
# Máy ảnh của ảnh mẫu (1344 x 756), chiếu song song. Góc giải từ độ dốc của 12 cạnh dọc nòng (0,225), cạnh ngang (0,55) và độ dẹt của miệng nòng (0,5): lệch 32,5, chúc 20,7.
# Mốc a: tâm miệng nòng. b: trục nòng tại x = 0.
ANH_MAU=dict(co=(1344,756),yaw=32.5,pitch=20.7,xa=1500.0,nhin=(3.9,0,0),a=(7.8,0,0),b=(0,0,0),pa=(1024.8,449.0),pb=(439.32,317.16),luoi=(-.4,8.0,-2.0,.8),den=((3.9,0,0),9.0))

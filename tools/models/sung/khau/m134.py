"""M134 dạng vác (tên làm việc; tên trong game đặt sau). Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/20-m134.png.
Bản 2 (25/12/2026): đo lại từ đầu từng món trên ảnh phóng to; bản 1 chỉ khớp bóng dáng, thiếu chi tiết và sai chỗ mô tơ, viên đạn, tay nắm.
x = 0 ở nắp đuôi thân máy, z = 0 là trục quay cụm nòng, bên phải súng là -Y, 1 = 100 mm. Bề dày ngang đọc được trên ảnh ở các món
bày nghiêng (mặt đầu nhìn thấy), còn lại là số ước. Dáng theo ảnh; món nào vẽ to hơn đồ thật thì thu đều ba chiều khi lắp (bảng CO).
Bộ phận gốc: than_may, mo_to, truc_quay; ray_kinh chỉ có khi lắp kính.
Phụ kiện: nong (cụm sáu nòng), dau (đầu nòng riêng, chụp lên đoạn đầu cụm nòng), tay (tay nắm), dan (hộp, trống), day (dây đạn), pin, kinh.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Khung tay nắm "long" trong ảnh mẫu vẽ kèm một thân máy nhỏ hơn hẳn tay nắm; ở đây giữ cỡ tay nắm, dựng lại khung cho vừa thân máy
  thật nên không chồng bóng dáng được.
- Ray kính không có trong ảnh mẫu, thêm vào để có chỗ kẹp kính. Tay nắm "khung" và "long" chiếm lưng súng nên chỉ tay nắm "doi" lắp được kính.
- Trống đạn và hộp pin treo cùng một chỗ dưới thân máy nên không lắp cùng lúc; trống đi với ba lô pin."""
from kit import *
import kit,math,bmesh,bpy
from mathutils import Vector,Matrix
S,T,N,B='R_thep','R_khung','R_nhua','R_hop'        # thép thân, thép sơn của khung tay nắm, nhựa tay cầm, thép sơn hộp đạn
VAT_LIEU_RIENG={'R_thep':dict(ten='Warm Gunmetal',kieu='thep',mau='77766F'),'R_khung':dict(ten='Painted Frame Steel',kieu='nhua',mau='4A4C4A'),
 'R_nhua':dict(ten='Warm Grip Polymer',kieu='nhua',mau='3B3B36'),'R_hop':dict(ten='Ammo Can Paint',kieu='nhua',mau='454A45'),
 'R_moc':dict(ten='Belt Link Steel',kieu='thep',mau='8E9296'),'R_dai':dict(ten='Webbing',kieu='nhua',mau='45433A'),
 'R_do':dict(ten='Muted Rust Trigger',kieu='nhua',mau='6E3A2C'),'R_den':dict(ten='Dim Red Lamp',kieu='nhua',mau='6A2A22')}
CO=dict(kinh_vong=.35,dau_khe=.9,dan_trong=.9)     # cỡ khi lắp so với cỡ vẽ trong ảnh mẫu

# ---------------- phép dựng riêng của tệp ----------------
def lang(P,truc,a,b,m,vat=0):
    """Lăng trụ: đa giác P kéo dài theo trục 'x' (P là y,z) hoặc 'z' (P là x,y) từ a tới b."""
    q=(lambda t,p:(t,p[0],p[1])) if truc=='x' else (lambda t,p:(p[0],p[1],t))
    bm=bmesh.new();A=[bm.verts.new(q(a,p)) for p in P];C=[bm.verts.new(q(b,p)) for p in P];n=len(P)
    bm.faces.new(A);bm.faces.new(C[::-1])
    for i in range(n): bm.faces.new((A[i],C[i],C[(i+1)%n],A[(i+1)%n]))
    return kit._xong(bm,m,vat)
def khoi(c,d,m,vat=0): return hop(c[0],c[2],d[0],d[2],d[1],m,c[1],vat)
def quet(P,w,h,m,len_=(0,0,1),kin=False,n=0):
    """Quét mặt cắt chữ nhật (w ngang, h theo hướng len_) hoặc đa giác n cạnh bán kính w dọc đường P; góc cắt theo mặt phân giác nên khít."""
    P=[Vector(p) for p in P];k=len(P);L=Vector(len_).normalized();bm=bmesh.new();R=[]
    mc_=[(w*math.cos(2*math.pi*(j+.5)/n),w*math.sin(2*math.pi*(j+.5)/n)) for j in range(n)] if n else [(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)]
    for i,p in enumerate(P):
        d1=(p-P[i-1]).normalized() if (i or kin) else None;d2=(P[(i+1)%k]-p).normalized() if (i<k-1 or kin) else None
        d1=d1 or d2;d2=d2 or d1;t=(d1+d2).normalized();a=d1.cross(L).normalized();b=a.cross(d1);vs=[]
        for u,v in mc_: q=a*u+b*v;vs.append(bm.verts.new(p+q-d1*(q.dot(t)/max(t.dot(d1),.5))))
        R.append(vs)
    s=len(mc_)
    for i in range(k if kin else k-1):
        for j in range(s): bm.faces.new((R[i][j],R[i][(j+1)%s],R[(i+1)%k][(j+1)%s],R[(i+1)%k][j]))
    if not kin: bm.faces.new(R[0][::-1]);bm.faces.new(R[-1])
    return kit._xong(bm,m)
def cuc(g,r): return (r*math.sin(math.radians(g)),r*math.cos(math.radians(g)))        # góc tính từ +z, dương về +y
def bien(ds,M):
    """Biến đổi các khối vừa dựng, kể cả dao khoét của chúng."""
    for o in ds:
        for q in [o]+[m.object for m in o.modifiers if m.type=='BOOLEAN']: q.data.transform(M)
def dich(ds,v): bien(ds,Matrix.Translation(Vector(v)))
def cung(c,r,g1,g2,k): return [(c[0]+cuc(g1+(g2-g1)*i/k,r)[0],c[1]+cuc(g1+(g2-g1)*i/k,r)[1]) for i in range(k+1)]

# ---------------- thân máy, mô tơ, trục quay ----------------
RT=.60;TAI=((51,.865),(-65.6,.94));MY,MZ=-.774,-.615          # bán kính vỏ; hai tai có chốt trên mặt bích; trục mô tơ
def _tai(g,rc,r,x1,x2):
    """Tai bắt chốt mọc ra từ vành mặt bích: đầu tròn bán kính r quanh điểm cách trục rc, chân nở vào vành."""
    lang([cuc(g-17,.76)]+cung(cuc(g,rc),r,g-80,g+80,4)+[cuc(g+17,.76)],'x',x1,x2,S)
def than_may():
    bo('than_may')
    tien([(-.02,.32),(.0,.358),(.1,.358),(.12,.33),(.13,.19),(.2,.16),(.57,.16)],S,16)                                          # nắp đuôi, cổ
    for g in(-100,-20,60,140): y,z=cuc(g,.24);tru((.11,y,z),(.3,y,z),.045,S,6)
    tien([(.54,.55),(.56,.60),(.65,.60),(.67,.565),(.70,.565),(.72,RT),(1.83,RT),(1.86,.64),(2.05,.64),(2.09,.585),(2.98,.585)],S,16)   # vỏ, đai đuôi, đai giữa
    f=moi(tien,[(2.95,.77),(2.98,.83),(3.15,.83),(3.23,.80),(3.26,.73),(3.245,.71),(3.29,.69)],S,24)                              # mặt bích
    khoet(f,*[moi(tru,(3.1,*cuc(i*45,.47)),(3.4,*cuc(i*45,.47)),.082,S,10) for i in range(8)])
    for i in range(8): y,z=cuc(i*45,.47);tru((3.12,y,z),(3.17,y,z),.08,'D',8)
    tien([(3.28,.29),(3.33,.27),(3.33,.20),(3.38,.16)],S,14)
    for g,rc in TAI:                                                                                                              # chốt dọc hai bên và tai của nó
        y,z=cuc(g,rc);tien([(2.17,.11),(2.2,.145),(2.38,.145),(2.41,.12),(2.84,.12),(2.86,.165),(3.0,.165)],S,10,z,y);_tai(g,rc,.165,2.97,3.15)
        tru((3.14,y,z),(3.185,y,z),.075,S,8);tru((3.18,y,z),(3.19,y,z),.035,'D',6)
        tru((2.3,*cuc(g,.55)),(2.3,*cuc(g,rc-.05)),.08,S,6)
    g=math.degrees(math.atan2(MY,MZ));_tai(g,math.hypot(MY,MZ),.14,2.99,3.13);tien([(2.88,.12),(2.9,.14),(3.16,.14),(3.18,.12)],S,10,MZ,MY);tru((3.17,MY,MZ),(3.185,MY,MZ),.06,'D',6)
    khoi((1.45,-.595,-.08),(.36,.07,.2),S);[tru((1.45+q,-.62,-.08),(1.45+q,-.66,-.08),.035,S,6) for q in(-.1,.1)]                 # tấm bắt hai ốc
    bo('truc_quay');tien([(3.34,.15),(3.96,.15),(4.0,.13),(4.0,.075),(3.9,.075)],S,12)
def mo_to():
    bo('mo_to');Y,Z=MY,MZ
    tien([(.42,.09),(.49,.09),(.49,.26),(.54,.345),(1.0,.345),(1.02,.40),(1.12,.40),(1.14,.32),(1.88,.32),(1.90,.42),(1.93,.455),(2.5,.455),(2.5,.36)],S,14,Z,Y)
    lang([(Y+(.43 if i%2 else .36)*math.sin(math.pi*i/20),Z+(.43 if i%2 else .36)*math.cos(math.pi*i/20)) for i in range(40)],'x',2.49,2.555,S)   # vành răng
    tien([(2.54,.33),(2.56,.33)],'D',14,Z,Y);tien([(2.55,.27),(2.65,.25),(2.66,.14),(2.76,.13),(2.76,.065),(2.92,.065)],S,10,Z,Y)
    lang([(-.58,.02),(-.645,.02),(-.66,-.2),(-.82,-.27),(-.74,-.3),(-.58,-.2)],'x',.82,1.02,S);tru((.92,-.63,-.07),(.92,-.685,-.07),.05,S,8)       # quai đeo mô tơ vào vỏ
    a=cuc(-42,.33);khoi((1.42,Y+a[0],Z+a[1]),(.12,.1,.08),S);khoi((1.62,Y+a[0],Z+a[1]),(.12,.1,.08),S);khoi((1.52,Y+a[0]-.03,Z+a[1]+.03),(.3,.04,.05),S)     # khóa trên thân mô tơ
    for g,x in((-118,1.12),(-150,1.3)): a=cuc(g,.37);khoi((x,Y+a[0],Z+a[1]),(.16,.12,.12),S,.015);tru((x+.06,Y+a[0],Z+a[1]),(x+.14,Y+a[0],Z+a[1]),.035,S,6)

# ---------------- cụm sáu nòng ----------------
X0=3.5;RN,RV=.32,.47                                    # mặt sau vành sau; bán kính vòng nòng; bán kính vành
NONG=dict(vua=(4.2,2.09,(1.13,.68,.26),1.07),ngan=(3.15,1.79,(.68,.26),1.03),dai=(4.45,2.05,(1.40,.83,.28),1.10))     # dài tới miệng, vành giữa, các vành mảnh (tính từ miệng), chỗ nối
def _vanh(a,b,r=RV,v=.025,n=16): tien([(a,r-v),(a+v,r),(b-v,r),(b,r-v)],S,n)
def cum_nong(loai):
    L,g,tr,noi=NONG[loai];bo('pk_nong_'+loai);r=.082;a,b=X0+noi,X0+L
    for i in range(6): y,z=cuc(i*60,RN);tien([(X0-.09,r),(a,r),(a,r*.9),(b,r*.93),(b,r*.5),(b-.07,r*.5)],S,8,z,y)   # nòng: đoạn sau dày, rãnh nối, miệng khoét lõm
    _vanh(X0,X0+.28);_vanh(X0+g,X0+g+.28)
    for t in tr: tien([(b-t,.445),(b-t+.1,.445)],S,16)
    tien([(X0+.2,.12),(b-.22,.12)],'D',6);tien([(b-.2,.17),(b-.12,.13)],S,8)
def mieng(ds): return X0+next((NONG[p[5:]][0] for p in ds if p.startswith('nong_')),NONG['vua'][0])

# ---------------- đầu nòng riêng: vành và sáu ống chụp lên đoạn đầu cụm nòng ----------------
CHUP=1.0                                                # vành của đầu nòng nằm sau miệng nòng bấy nhiêu
def dau_chum(xm):
    bo('pk_dau_chum');x=xm-CHUP;_vanh(x-.05,x+.23);tien([(x+.82,.45),(x+.92,.45)],S,16)
    for i in range(6):
        y,z=cuc(i*60,RN);tien([(x-.15,.09),(x+.98,.09)],S,8,z,y)
        o=moi(khoi,(x+1.24,y,z),(.58,.15,.2),S,.025);khoet(o,moi(khoi,(x+1.27,y,z),(.34,.4,.105),S))
def dau_lo(xm):
    bo('pk_dau_lo');x=xm-CHUP;_vanh(x+.14,x+.40)
    for i in range(6): y,z=cuc(i*60,RN);tien([(x+.03,.09),(x+1.17,.09),(x+1.17,.08),(x+1.96,.084)],S,8,z,y)
    o=moi(ong,x+1.93,x+2.87,.45,.38,S,16);khoet(o,*[moi(tru,(x+2.13+j*.305,*cuc(14+45*i,.3)),(x+2.13+j*.305,*cuc(14+45*i,.6)),.072,S,8) for j in range(3) for i in range(8)])
    tien([(x+1.95,.383),(x+2.8,.383)],'D',12);d=moi(tien,[(x+2.8,.39),(x+2.89,.39)],S,16)
    khoet(d,*[moi(tru,(x+2.7,*cuc(22+45*i,.275)),(x+3,*cuc(22+45*i,.275)),.055,S,6) for i in range(8)],moi(tru,(x+2.7,0,0),(x+3,0,0),.13,S,8))
def dau_khe(xm,anh=False):
    bo('pk_dau_khe');x=0;tien([(x+.1,.51),(x+.13,.54),(x+.41,.54),(x+.45,.505),(x+1.6,.505)],S,16);o=moi(ong,x+1.58,x+2.86,.54,.46,S,18);dao=[]
    for i in range(9):
        d=moi(lang,[(-.36,-.09),(.36,-.09),(.43,0),(.36,.09),(-.36,.09),(-.43,0)],'z',.3,.7,S);d.data.transform(Matrix.Translation((x+2.3,0,0))@Matrix.Rotation(math.radians(-3-40*i),4,'X'));dao.append(d)
    khoet(o,*dao);tien([(x+1.6,.47),(x+1.64,.47)],'D',12) if anh else None
    bien(bo_nay(),Matrix.Translation((xm-1.35,0,0)) if anh else Matrix.Translation((xm+.5-2.86*CO['dau_khe'],0,0))@Matrix.Scale(CO['dau_khe'],4))      # ôm cả đoạn đầu cụm nòng

# ---------------- tay nắm ----------------
KH=Vector((.25,0,.93))                                  # tay nắm khung: gốc ở lỗ chốt sau
def tay_khung(anh=False):
    bo('pk_tay_khung')
    o=moi(tam,[(-.11,-.12),(-.11,.60),(.04,.66),(.31,.80),(.69,.95),(1.15,1.13),(2.23,1.14),(2.26,.64),(1.84,-.30),(1.66,-.36),(1.48,-.27),(1.34,-.16),(.23,-.13),(.05,-.22),(-.06,-.2)],.38,T,0,.025)
    khoet(o,moi(tam,[(.17,.12),(.17,.44),(.35,.56),(.7,.66),(1.0,.80),(1.42,.82),(1.92,.58),(1.73,.12),(1.62,.05),(.26,.04)],.8,T,0,0),
      moi(khoi,(2.3,0,.82),(.3,.2,.22),T),moi(tam,[(2.12,.54),(2.4,.54),(2.0,-.2),(1.78,-.2)],.2,T,0,0))
    tam([(-.02,.58),(.03,.70),(.31,.85),(.69,1.01),(1.14,1.17),(1.24,.88),(1.04,.75),(.93,.70),(.86,.73),(.75,.61),(.67,.64),(.56,.55),(.48,.57),(.38,.49),(.17,.40)],.42,N,0,.04)     # ốp cầm có khía ngón
    tam([(.95,.76),(1.38,.82),(1.32,.72),(1.2,.66),(1.12,.50),(1.04,.58)],.14,'R_do',0,.01);tam([(1.14,1.11),(1.48,1.12),(1.44,1.2),(1.36,1.23),(1.18,1.2)],.16,'R_do',0,.012)
    chot(0,0,.19,.10,T,.02,10);chot(0,0,.19,.05,'D',.025,6);chot(1.77,-.2,.19,.035,'D',.004,6)
    px,pz,w=2.07,.86,.56;tru((px,-w-.07,pz),(px,w+.07,pz),.075,S,8)                                                              # trục quai xách
    for q in(-1,1): tru((px,q*.19,pz),(px,q*.33,pz),.12,S,10);tru((px,q*(w-.1),pz),(px,q*(w+.11),pz),.135,T,10);tru((px,q*(w+.1),pz),(px,q*(w+.125),pz),.06,S,6)
    quet([(px,-w,pz),(px+.2,-w,pz+.80),(px+.25,-w+.11,pz+.92),(px+.25,w-.11,pz+.92),(px+.2,w,pz+.80),(px,w,pz)],.115,0,N,(1,.01,-.25),n=8)
    dich(bo_nay(),KH)
    if not anh: khoi((1.96,0,.64),(.36,.5,.12),T,.02);khoi((.70,0,.72),(.3,.4,.26),T,.02)                                         # đế đỡ trên lưng thân máy
DO=Vector((-1.24,0,-.27))                               # tay cầm đôi: gốc ở chân sau tay cầm
def _tay_cam(o,do=True):
    """Tay cầm đứng, lưng cong, khía ngón phía trước, mũ chụp trên đầu."""
    dau=len(bo_nay())
    tam([(0,0),(.0,.3),(.02,.55),(.08,.82),(.13,1.02),(.50,.95),(.44,.72),(.38,.66),(.43,.57),(.37,.49),(.42,.39),(.37,.31),(.42,.2),(.41,0)],.28,N,0,.045)
    tam([(.05,1.0),(.08,1.11),(.16,1.16),(.54,1.08),(.59,1.0),(.56,.93),(.46,.93)],.32,T,0,.035)
    tam([(.43,.94),(.60,.94),(.58,.82),(.62,.66),(.52,.66),(.42,.74)],.15,'R_do' if do else T,0,.012);chot(.2,.76,.14,.04,T,.015,8)
    khoi((.21,0,-.05),(.5,.36,.14),T,.02);dich(bo_nay()[dau:],o)
def tay_doi():
    bo('pk_tay_doi');O=DO
    for q in(-1,1): _tay_cam((O.x,O.y+q*.71,O.z))
    dau=len(bo_nay())
    P=[(.3,-.71),(.55,-.69),(.74,-.6),(.82,-.35)];quet([(x,y,-.05) for x,y in P+[(x,-y) for x,y in P[::-1]]],.2,.14,T)              # thanh chữ U nối hai tay cầm
    khoi((.95,0,.08),(.3,.5,.32),T,.02);khoi((1.12,0,.25),(.24,.98,.2),T,.015)
    for q in(-1,1):                                                                                                               # hai ngàm kẹp nắp đuôi, hai cần gạt bản dẹt xòe ra hai bên
        tam([(-.15,.2),(.19,.2),(.19,.08),(.13,0),(.22,-.19),(.16,-.28),(.04,-.28),(-.09,-.13),(-.15,.04)],.16,T,q*.45,.015);dich(bo_nay()[-1:],(1.17,0,.22))
        khoi((1.12,q*.45,.43),(.14,.12,.14),T);tru((1.06,q*.3,.46),(1.2,q*.3,.46),.05,S,6)
        lang([(q*y,z) for y,z in((.14,.36),(.14,.50),(.30,.60),(.55,.62),(.78,.70),(.90,.69),(.95,.61),(.89,.51),(.70,.44),(.5,.38),(.3,.35))][::q],'x',1.06,1.13,T,.012)
    dich(bo_nay()[dau:],O)
def tay_long():
    bo('pk_tay_long');xr,xc,zc=.80,3.40,.80
    ong(xr-.12,xr+.12,.72,.59,T,12)                                                                                               # vòng kẹp quanh đuôi thân máy
    lang([(-.2,.66),(-.17,1.02),(.17,1.02),(.2,.66)],'x',xr-.12,xr+.12,T);quet([(xr,0,1.0),(2.05,0,1.0)],.3,.18,T)                 # trụ và thanh lưng
    for q in(-1,1): quet([(1.95,q*.05,1.0),(2.45,q*.38,.98),(xc-.05,q*1.0,zc+.05)],.18,.18,T)                                     # hai nhánh tỏa ra hai đầu xà
    khoi((xc,0,zc),(.26,2.2,.24),T,.02)                                                                                           # xà ngang trước mặt bích
    for q in(-1,1): khoi((xc-.04,q*1.05,zc-.12),(.38,.3,.5),T,.02);tru((xc-.02,q*1.2,zc-.16),(xc-.02,q*1.26,zc-.16),.1,S,8)
    quet([(xc+.02,-.78,zc),(xc+.02,-.80,-.30),(xc+.02,-.45,-.82),(xc+.02,.45,-.82),(xc+.02,.80,-.30),(xc+.02,.78,zc)],.16,.18,T,(1,0,0))    # khung chữ U ôm dưới cụm nòng
    quet([(xc,-.55,zc),(xc,-.55,zc+.62),(xc,-.45,zc+.72),(xc,.45,zc+.72),(xc,.55,zc+.62),(xc,.55,zc)],.10,0,N,(1,0,0),n=8)       # quai xách
    quet([(xr-.1,0,-.02),(-1.15,0,-.02)],.36,.16,T);_tay_cam((-1.12,0,.12),do=False)
    quet([(-.85,-.1,-.08),(-.8,-.25,-.35),(-.5,-.5,-.58),(.1,MY,MZ),(.45,MY,MZ)],.035,0,N,(0,0,1),n=6)                            # dây cò xuống mô tơ

# ---------------- kính vòng ----------------
GAN={'kinh':(1.3,0,.76)}                               # giữa mặt trên ray; không khai 'dau' vì sáu nòng không lắp được đầu nòng dùng chung
def ray_kinh():
    bo('ray_kinh');khoi((1.3,0,.64),(1.0,.14,.14),S);[khoi((.86+i*.176,0,.725),(.1,.2,.07),S) for i in range(6)]
def kinh_vong(anh=False):
    bo('pk_kinh_vong');xc=.42;zc=1.27
    v=lambda r,n,w,t:quet([(xc,r*math.sin(2*math.pi*i/n),zc+r*math.cos(2*math.pi*i/n)) for i in range(n)],t,w,N,(1,0,0),kin=True)
    v(.76,16,.12,.07);v(.49,12,.05,.045);v(.2,10,.06,.05)
    for i in range(8): a,b=cuc(i*45,.2),cuc(i*45,.75);tru((xc,a[0],zc+a[1]),(xc,b[0],zc+b[1]),.024,N,4)
    khoi((xc,0,.37),(.2,.2,.3),N);khoi((xc,0,.2),(.42,.4,.12),N,.015);khoi((-.05,0,.06),(1.48,.5,.18),N,.02);khoi((-.3,.05,.18),(.36,.26,.07),N,.015)
    for q in(-1,1): tam([(-.79,.0),(.69,.0),(.69,-.10),(-.79,-.10)],.1,N,q*.2,.015)
    for d in(-.55,.32): tru((d,-.24,0),(d,-.38,0),.115,N,10);tru((d,-.375,0),(d,-.39,0),.055,'D',6)
    bien(bo_nay(),Matrix.Translation(GAN['kinh'])@Matrix.Scale(1 if anh else CO['kinh_vong'],4))

# ---------------- tiếp đạn ----------------
HO=Vector((1.02,.66,-1.42))                            # góc sau, gần thân, dưới của hộp đạn (hộp treo bên trái thân máy)
def dan_hop(anh=False):
    bo('pk_dan_hop');L,W,H=2.04,1.03,1.56;dau=len(bo_nay())
    khoi((L/2,W/2,H/2),(L,W,H),B,.03);khoi((L/2,W/2,H+.085),(L+.08,W+.08,.25),B,.03);khoi((-.0,W/2,H+.2),(.16,W+.1,.05),B)       # thân, nắp, bản lề
    for a,b in(((.23,1.31),(1.73,.19)),((.26,.21),(1.73,1.31))):                                                                  # gân chữ X dập nổi
        a,b=Vector(a),Vector(b);d=(b-a).normalized();n=Vector((-d.y,d.x))*.095;tam([tuple(p) for p in (a-n,a-d*.06,a+n,b+n,b+d*.06,b-n)],.06,B,.0,.02)
    khoi((L+.05,W/2,.95),(.1,.5,.75),B,.02);khoi((L+.1,W/2,1.0),(.05,.36,.5),B,.012);tru((L+.12,W/2,1.02),(L+.13,W/2,1.02),.05,'D',8)     # khóa nắp
    quet([(L+.07,W/2-.2,.62),(L+.09,W/2-.2,.42),(L+.09,W/2+.2,.42),(L+.07,W/2+.2,.62)],.03,0,B,(1,0,0),n=4);khoi((L+.06,W/2,1.42),(.08,.7,.08),B)
    quet([(.5,W/2,H+.24),(.62,W/2,H+.27),(1.02,W/2,H+.32),(1.42,W/2,H+.27),(1.54,W/2,H+.24)],.16,.035,N)                          # quai da trên nắp
    for q in(.5,1.54): khoi((q,W/2,H+.225),(.2,.28,.05),B)
    if not anh: khoi((.55,-.05,1.35),(.16,.24,.3),T);khoi((1.55,-.05,1.35),(.16,.24,.3),T)                                        # hai móc treo vào thân máy
    dich(bo_nay()[dau:],HO)
TR=Vector((2.45,.30,-1.62))                            # tâm mặt trước của trống
def dan_trong(anh=False):
    bo('pk_dan_trong');g=18
    tien([(-1.22,.93),(-1.19,.98),(-1.02,.98),(-1.0,.93),(-.22,.93),(-.2,.98),(-.03,.98),(0,.95),(0,.90),(-.03,.89)],B,g)
    for i in range(9): y,z=cuc(20+40*i,.94);quet([(-1.02,y,z),(-.2,y,z)],.05,.05,B,(0,y,z))
    ong(-.05,.012,.70,.65,B,18)
    for i in range(9): a,b=cuc(20+40*i,.69),cuc(20+40*i,.91);quet([(-.01,*a),(-.01,*b)],.045,.045,B,(1,0,0))
    tien([(-.05,.26),(.02,.24),(.02,.13),(.1,.12),(.11,.09)],B,12)
    khoi((-.58,.04,.95),(1.34,.52,.26),B,.02);lang([(-.22,.98),(.30,.98),(.30,.72),(.18,.58),(-.1,.58),(-.22,.72)],'x',-.04,.09,B,.015)   # cửa cấp đạn trên trống
    khoi((-.58,.04,1.09),(.9,.3,.04),B)
    for x in(-1.08,-.14): khoi((x,.04,1.11),(.22,.46,.06),B);khoi((x,-.12,1.15),(.12,.1,.05),B);khoi((x,.2,1.15),(.12,.1,.05),B)
    bien(bo_nay(),Matrix.Translation(TR)@Matrix.Scale(1 if anh else CO['dan_trong'],4))
def _khung(a,u):
    """Hệ trục của một mắt dây: a dọc viên đạn, u hướng dây, cột ba là mặt ngoài dây."""
    a=Vector(a).normalized();u=(Vector(u)-a*Vector(u).dot(a)).normalized();return Matrix((a,u,u.cross(a))).transposed().to_4x4()
def _vien(p,a,u):
    """Một mắt dây đạn: thân viên đạn bọc hai móc thép hai đầu, dải lót tối nối sang mắt kế."""
    d=len(bo_nay());khoi((0,0,0),(.66,.092,.15),'R_moc');khoi((0,0,.005),(.30,.098,.16),'C');khoi((0,.06,0),(.6,.09,.06),'D')
    bien(bo_nay()[d:],Matrix.Translation(p)@_khung(a,u))
def _kep(p,a,u):
    """Đầu kẹp của dây đạn: thanh ngang và hai tai."""
    d=len(bo_nay());khoi((0,.05,0),(.76,.22,.21),'R_moc',.012);[khoi((q*.31,.22,0),(.16,.2,.14),'R_moc',.012) for q in(-1,1)]
    bien(bo_nay()[d:],Matrix.Translation(p)@_khung(a,u))
# (x, y, z, góc xoay trục viên đạn quanh z) đọc trên ảnh mẫu, từ kẹp trên xuống kẹp dưới; gốc ở giữa dây
DAY_ANH=[(0,.864,.76,0),(0,.43,.66,0),(0,.153,.42,0),(0,0,.115,2),(0,-.02,-.13,8),(-.03,-.1,-.32,20),(-.1,-.27,-.535,35),(-.28,-.45,-.70,50),(-.5,-.6,-.82,62),(-.78,-.65,-.82,70),(-1.1,-.66,-.81,75)]
DAY_LAP=[(0,1.14,.36,0),(0,1.16,.62,0),(0,1.08,.88,0),(0,.86,1.02,0),(0,.62,.98,0),(0,.46,.82,0),(0,.40,.62,0)]       # từ nắp hộp vòng qua lưng xuống thân máy
def day_dan(anh=False):
    bo('pk_day_dan');P=[Vector(p) for p in (DAY_ANH if anh else DAY_LAP)];ds=[0]
    for _ in range(2): P=[P[0]]+[q for a,b in zip(P,P[1:]) for q in(a*.75+b*.25,a*.25+b*.75)]+[P[-1]]                     # làm mềm đường gãy khúc, rồi rải mắt dây cách đều
    G4=[p[3] for p in P];P=[p.to_3d() for p in P]
    for a,b in zip(P,P[1:]): ds.append(ds[-1]+(b-a).length)
    k=round(ds[-1]/.13)
    for i in range(k+1):
        t=ds[-1]*i/k;j=max(0,min(len(P)-2,sum(1 for d in ds if d<=t)-1));f=(t-ds[j])/(ds[j+1]-ds[j]);p=P[j]+(P[j+1]-P[j])*f;g=math.radians(G4[j]+(G4[j+1]-G4[j])*f)
        a=Vector((math.cos(g),-math.sin(g),-.3*math.sin(2*g)));u=P[j+1]-P[j]
        if anh and i in(0,k): _kep(p,a if i else -a,u if i else -u)
        else: _vien(p,a,u)
    if anh: return
    khoi((0,.40,.60),(.86,.36,.22),T,.02);dich(bo_nay(),(1.55,0,0))                                                       # cửa nạp trên thân máy

# ---------------- nguồn điện ----------------
PI=Vector((.85,-.28,-1.76))                            # góc dưới hộp pin (treo dưới thân máy, cạnh mô tơ)
def pin_hop(anh=False):
    bo('pk_pin_hop');L,W,H=1.86,.90,1.14;y0,z0=W/2,H/2
    khoi((L/2,y0,z0),(L-.04,W-.14,H-.14),B)
    for a in(-1,1):
        for b in(-1,1):                                                                                                   # bốn cột góc vát
            y,z=y0+a*(W/2-.15),z0+b*(H/2-.15);lang([(y+a*u,z+b*v) for u,v in((-.15,-.15),(.15,-.15),(.15,.06),(.06,.15),(-.15,.15))],'x',0,L,B,.02)
            tru((L-.005,y,z),(L+.03,y,z),.08,N,8);tru((L+.028,y,z),(L+.035,y,z),.035,'D',6)
    c=.13;V=[(c,0),(W-c,0),(W,c),(W,H-c),(W-c,H),(c,H),(0,H-c),(0,c)]
    for x in(.42,1.42): quet([(x,y0+(y-y0)*1.05,z0+(z-z0)*1.045) for y,z in V],.05,.26,N,(1,0,0),kin=True)                # hai đai
    tien([(L-.03,.15),(L+.05,.15),(L+.06,.11),(L+.14,.11),(L+.15,.075),(L+.22,.075)],N,8,z0+.02,y0-.02);tru((L-.01,y0-.02,z0+.33),(L+.008,y0-.02,z0+.33),.05,'R_den',5)
    if anh: quet([(L+.15,y0-.02,z0+.02),(L+.32,y0-.02,z0+.08),(L+.46,y0-.02,z0+.26),(L+.48,y0-.02,z0+.54),(L+.34,y0-.02,z0+.78),(L+.08,y0-.02,z0+.88),(L-.2,y0-.02,z0+.80),(L-.36,y0-.02,z0+.62)],.05,0,N,(0,1,0),n=6);khoi((L-.36,y0,H+.05),(.2,.24,.1),N)
    else:                                                                                                                 # quay đầu cắm về sau, cáp chạy sang đuôi mô tơ
        bien(bo_nay(),Matrix.Translation((L,W,0))@Matrix.Rotation(math.pi,4,'Z'));y,z=MY-PI.y,MZ-PI.z
        quet([(-.15,y0+.02,z0+.02),(-.42,y0,z0+.08),(-.62,y0-.25,z0+.25),(-.66,y+.2,z-.05),(-.58,y,z),(-.40,y,z)],.05,0,N,(0,.01,1),n=6)
        for x in(.5,1.4): khoi((x,y0,H+.05),(.2,.5,.16),T)
    dich(bo_nay(),PI)
BL=Vector((-3.1,.5,-2.0))                              # ba lô pin: ảnh lắp đặt đứng sau súng, nối cáp vào mô tơ
def _quai(x,D,H):
    """Quai vải bản rộng: vòng qua vai rồi xuống đáy khung."""
    A=[Vector(p) for p in((D+.02,H-.02),(D+.08,H+.15),(D+.22,H+.24),(D+.40,H+.18),(D+.52,H-.06),(D+.57,H-.55),(D+.54,H-1.0),(D+.40,.5),(D+.12,.28))];ng,tr=[],[]
    for i,p in enumerate(A): t=(A[min(i+1,len(A)-1)]-A[max(i-1,0)]).normalized();n=Vector((-t.y,t.x))*.03;ng.append(tuple(p+n));tr.append(tuple(p-n))
    lang(ng+tr[::-1],'x',x-.14,x+.14,'R_dai')
def pin_balo(anh=False):
    bo('pk_pin_balo');W,D,H,c=.80,.80,1.74,.13;V=[(c,0),(W-c,0),(W,c),(W,D-c),(W-c,D),(c,D),(0,D-c),(0,c)];K=[(-.11,-.05),(-.05,-.11),(.05,-.11),(.11,-.05),(.11,.05),(.05,.11),(-.05,.11),(-.11,.05)]
    for i,(x,y) in enumerate(((0,0),(1.2,-.17))):
        d=len(bo_nay());khoi((W/2,D/2,H/2),(W-.12,D-.12,H-.2),B);lang(V,'z',0,.36,B,.025);lang(V,'z',H-.48,H,B,.03)       # ruột, đế, nắp
        for u,v in((.13,.13),(W-.13,.13),(W-.13,D-.13),(.13,D-.13)): lang([(u+a,v+b) for a,b in K],'z',.3,H-.4,B)         # bốn trụ góc
        for u in(.2,.56): tru((u,D*.45,H-.01),(u,D*.45,H+.06),.12,B,8);tru((u,D*.45,H+.05),(u,D*.45,H+.13),.085,B,8)
        if i: tru((W-.01,D/2,H-.24),(W+.015,D/2,H-.24),.07,'R_den',6);khoi((W,D/2,.18),(.05,.2,.2),N)
        else: [khoi((W/2,-.01,H-.2-.07*k),(.26,.03,.03),B) for k in range(3)]
        dich(bo_nay()[d:],(x,y,0))
    khoi((.98,D+.08,H-.18),(1.9,.14,.2),B,.02);khoi((.98,D+.06,.95),(1.5,.08,1.3),B);khoi((.98,D+.08,.3),(1.8,.14,.22),B,.02)     # khung lưng
    for x in(.35,1.62): _quai(x,D,H)
    khoi((1.80,D+.2,.33),(.3,.26,.4),N,.03);khoi((1.80,D+.38,.42),(.16,.14,.2),'R_dai')                                         # đệm hông và khóa quai
    y,z=MY-BL.y,MZ-BL.z
    if anh: quet([(.2,D*.45,H+.1),(.2,D*.45,H+.26),(.1,D*.45,H+.38),(-.06,D*.45,H+.36),(-.12,D*.45,H+.2),(-.12,D*.6,H-.1)],.045,0,N,(0,1,0),n=6)
    else: quet([(1.4,D*.33,H+.1),(1.42,D*.33,H+.3),(1.62,D*.3,H+.42),(2.1,.0,H+.1),(2.6,-.75,H-.25),(3.1,y,z-.05),(3.55,y,z)],.045,0,N,(0,1,.01),n=6)     # cáp sang đuôi mô tơ
    dich(bo_nay(),BL)

# ---------------- khai báo ----------------
TEN_KHAU='M134 dạng vác (tên làm việc)'
DAI=8.0
CAU_HINH={'mac_dinh':['nong_vua','tay_khung','dan_hop','day_dan','pin_hop'],
          'tay_doi':['nong_dai','dau_khe','tay_doi','dan_hop','day_dan','pin_hop','kinh_vong'],
          'ba_lo':['nong_ngan','dau_lo','tay_long','dan_trong','pin_balo'],
          'nong_ngan':['nong_ngan','dau_chum','tay_khung','dan_hop','day_dan','pin_hop']}
KIEU=dict(dau_chum=dau_chum,dau_lo=dau_lo,tay_khung=tay_khung,tay_doi=tay_doi,tay_long=tay_long,kinh_vong=kinh_vong,dan_hop=dan_hop,dan_trong=dan_trong,day_dan=day_dan,pin_hop=pin_hop,pin_balo=pin_balo)
def dung(ds):
    anh=set(ds)==set(BAY);xm=X0+NONG['vua'][0] if anh else mieng(ds);than_may();mo_to()          # anh: bày rời như ảnh mẫu, mọi món ở cỡ vẽ trong ảnh
    if not anh and any(p.startswith('kinh_') for p in ds): ray_kinh()
    for p in ds:
        if p.startswith('nong_'): cum_nong(p[5:])
        elif p=='dau_khe': dau_khe(xm,anh)
        elif p.startswith('dau_'): KIEU[p](xm)
        elif p=='tay_khung': tay_khung(anh)
        elif p.startswith('tay_'): KIEU[p]()
        else: KIEU[p](anh)
THAO=dict(truc_quay=(.8,0,0),mo_to=(-.2,-1.6,-.9),nong=(2.2,0,0),dau=(3.6,0,0),tay=(0,0,1.3),dan=(0,2.2,-.5),day=(-.2,1.2,1.0),pin=(0,-.4,-1.7),kinh=(0,0,1.2),ray_kinh=(0,0,.5))
MO={'truc_quay':dict(lui=0,xoay=30),'nong':dict(lui=0,xoay=30),'dau':dict(lui=0,xoay=30)}     # cả cụm nòng quay quanh trục
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(2,0,0),a=(4.0,0,0),b=(0,0,0),pa=(696.4,390.7),pb=(511.8,349.2),luoi=(-.4,4.4,-1.6,1.4),den=((3.0,0,0),14.0))
_M=X0+NONG['vua'][0]
BAY={'nong_vua':((_M,0,0),(1078.3,301)),'nong_ngan':((X0+NONG['ngan'][0],0,0),(981,368.7)),'nong_dai':((X0+NONG['dai'][0],0,0),(992,462.3)),
     'dau_chum':((_M-CHUP,0,0),(1179.2,328.9)),'dau_lo':((_M-CHUP+2.89,0,0),(1266.1,435.2)),'dau_khe':((_M-1.35+2.86,0,0),(1212.9,517)),
     'tay_khung':((KH.x,-.19,KH.z),(243.3,209.3)),'tay_doi':((DO.x,-.91,DO.z),(185.9,328.7)),'kinh_vong':((GAN['kinh'][0]+.42,0,GAN['kinh'][2]+1.27),(757.6,159.7)),
     'dan_hop':(tuple(HO),(308.5,646.8)),'dan_trong':(tuple(TR),(548.2,648.7)),'day_dan':((0,0,0),(234.5,568.5)),'pin_hop':(tuple(PI),(736,625.4)),'pin_balo':(tuple(BL),(901.2,671.5))}

"""M134 dạng vác (tên làm việc; tên trong game đặt sau): súng máy sáu nòng xoay, bắn từ hông bằng tay nắm trên lưng.
Lượt 3 (26/12/2026): kiểu mặt vát có in chi tiết, theo chuẩn khớp. Mỗi bộ phận viết một lần với bộ dựng B: B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo để in.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/20-m134.png (1344 x 756). Số đo đọc từng món trên ảnh phóng to bằng máy ảnh ANH_MAU.
Đơn vị 1 = 100 mm, nòng +X, z = 0 là trục quay cụm nòng, bên phải súng là -Y, x = 0 ở nắp đuôi thân máy.

Chuẩn khớp của khẩu này (không dùng bốn chỗ gắn thường, trừ kính):
- nong (Mount_Barrel): cụm sáu nòng cắm lên trục quay. tay (Mount_Handle): bộ tay nắm. dan (Mount_Ammo): hộp hay trống đạn. day (Mount_Feed): dây đạn hoặc nắp che ở cửa nạp.
  pin (Mount_Power): phích cáp ở đuôi mô tơ, chung cho hộp pin và ba lô pin.
- dau (Mount_Muzzle): đầu nòng riêng kẹp quanh sáu nòng, không trùm cổ nòng chuẩn. Mặt kẹp ở một chỗ cố định nên khớp với cả ba cụm nòng; riêng 'chum' chỉ hợp cụm nòng ngắn.
- Ray kính không có trong ảnh mẫu: bộ phận riêng de_ray, chỉ hiện khi lắp kính. Tay nắm 'khung' và 'long' chiếm lưng súng nên chỉ 'doi' lắp được kính.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang là số ước. Ảnh vẽ tay nắm 'long' kèm một thân máy nhỏ hơn: ở đây dựng lại khung cho vừa thân máy, nên không chồng bóng dáng được.
- Dây đạn và cáp pin dựng theo đường lắp trên súng, không uốn như món rời trong ảnh. Kính vòng, đầu nòng khe, trống đạn thu đều ba chiều so với cỡ vẽ trong ảnh.
- Góc máy: đo miệng tròn và tám lỗ của mặt bích, nắp đuôi, trống đạn ngay trên ảnh ra lệch 35 đến 38, chúc 16 đến 22; thân giữ 38/17 (dùng 33/20 thì thân trùng ít hơn).
  Hai đầu nòng lỗ và khe ở mép phải ảnh được vẽ nghiêng ít hơn (lệch khoảng 29): đừng lấy miệng của chúng làm góc máy cho cả ảnh. Hộp đạn cao thêm 8%, đôi tay cầm ngắn 8%, trống đạn mỏng 5% so với bản dựng đầu (tỉ lệ ở MON).
- Kiểm khớp báo cặp nong và dau đụng nhau là đúng thiết kế (đầu nòng kẹp quanh cụm nòng), khai ở KIEM_KHOP_CHO."""
from kit import *
import math,kit
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN
from mathutils import Vector,Matrix
from shapely.geometry import LineString

TEN_KHAU='M134 dạng vác (tên làm việc)';DAI=7.7
LOP='truong'
VAT_LIEU_RIENG={'R_thep':dict(ten='Warm Gunmetal',kieu='thep',mau='6D6E6E'),'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='5A5D60'),
 'R_vo':dict(ten='Shroud Steel',kieu='thep',mau='6A6B6A'),'R_sang':dict(ten='Worn Bright Steel',kieu='thep',mau='8E8F8C'),
 'R_khung':dict(ten='Painted Frame Steel',kieu='nhua',mau='4D5153'),'R_hop':dict(ten='Ammo Can Paint',kieu='nhua',mau='53595A'),
 'R_moc':dict(ten='Belt Link Steel',kieu='thep',mau='A9ACAE'),'R_dau':dict(ten='Copper Jacket',kieu='thep',mau='7E583F'),'R_dai':dict(ten='Webbing',kieu='nhua',mau='3A3B38'),
 'R_do':dict(ten='Muted Rust Trigger',kieu='nhua',mau='7E4538'),'R_den':dict(ten='Dim Red Lamp',kieu='nhua',mau='7A2C24'),'R_nham':dict(ten='Grip Texture',kieu='nhua',mau='202224')}
S,NG,T,N,HP='R_thep','R_nong','R_khung','N','R_hop'

# ---------------- hai bộ dựng cùng số đo ----------------
class Nhe:
    """Bản nhẹ vào game (khoi_nhe.py). goc: điểm gắn trên súng; dat: chỗ đặt của món khi dựng theo tọa độ riêng; tl: tỉ lệ, một số hay ba số (x, y, z)."""
    net=False
    def __init__(s,goc=(0,0,0),dat=(0,0,0),tl=1.): s.goc,s.dat,s.tl=Vector(goc),Vector(dat),tuple(tl) if isinstance(tl,(tuple,list)) else (tl,)*3
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12): return H.tien(bd,tam,truc,n)
    def vanh(s,a,b,r1,r2,tam=(0,0,0),n=12,v=0): return H.tien([(a,r1-v),(a+v,r1),(b-v,r1),(b,r1-v),(b,r2),(a,r2)] if v else [(a,r1),(b,r1),(b,r2),(a,r2)],tam,'x',n,kin=True)
    def ong(s,P,r,n=6): return quet(P,r,n)
    def quanh(s,o,g,c=(0,0)):
        """Xoay quanh trục X qua (y,z)=c: +Z quay về +Y."""
        o.data.transform(Matrix.Translation((0,*c))@Matrix.Rotation(-math.radians(g),4,'X')@Matrix.Translation((0,-c[0],-c[1])));return o
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def ra(s,ten,ch,o,co=.005,tg=0,gan=.0025):
        n,h=H.don(o,gan);assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(s.dat-s.goc)@Matrix.Diagonal((*s.tl,1)));them(o,ch)
class Net(Nhe):
    """Bản nét để in chi tiết (khoi_net.py): cùng số đo, mép bo, mặt trụ tròn."""
    net=True
    def dun(s,P,a,b,truc='y',vat=0,bo=0): o=X.dun(P,a,b,truc,max(vat*.8,.008),bo);o.dac=lambda:PN.dun_dac(P,a,b,truc,max(vat*.8,.008),bo);return o
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,y1,y2,z1,z2,max(vat*.8,.008))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12): return _tru_net(bd[0][0],bd[1][0],bd[0][1],tam,truc) if len(bd)==2 and bd[0][1]==bd[1][1] else X.tien(bd,tam,truc,.006)
    def vanh(s,a,b,r1,r2,tam=(0,0,0),n=12,v=0): return X.tien([(a,r1),(b,r1)],tam,'x',.008,trong=[(a-.01,r2),(b+.01,r2)])
    def ong(s,P,r,n=6): return _ong_net(P,r)
    def quanh(s,o,g,c=(0,0)): return _quanh_net((o.dac() if hasattr(o,'dac') else o).doi(0,-c[0],-c[1]),g).doi(0,*c)
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def ra(s,ten,ch,o,co=.006,tg=6000,gan=0):
        a,b,c=t=s.tl;q=o if t==(1,1,1) else X.S(lambda x,y,z:o.f(x/X.F(a),y/X.F(b),z/X.F(c))*X.F(min(t)),o.lo*t,o.hi*t)
        X.M(ten,ch,q.doi(*(s.dat-s.goc)),co,tg)
    def khe(s,k,vung,ch='D'): s.ra('khe',ch,PN.vet(k,vung),.0035,3000)
def quet(P,r,n=6,len_=(0,.01,1),w=None):
    """Ống n cạnh theo đường P, góc cắt theo mặt phân giác. w: mặt cắt chữ nhật r x w thay cho đa giác."""
    P=[Vector(p) for p in P];L=Vector(len_).normalized();V=[];k=len(P)
    mc_=[(r*math.cos(2*math.pi*(j+.5)/n),r*math.sin(2*math.pi*(j+.5)/n)) for j in range(n)] if w is None else [(-r/2,-w/2),(r/2,-w/2),(r/2,w/2),(-r/2,w/2)];n=len(mc_);b=None
    for i,p in enumerate(P):
        d1=(p-P[i-1]).normalized() if i else None;d2=(P[i+1]-p).normalized() if i<k-1 else None;d1=d1 or d2;d2=d2 or d1;t=(d1+d2).normalized()
        b=L if b is None else b;b=(b-d1*b.dot(d1)).normalized();a=d1.cross(b)
        for u,v in mc_: q=a*u+b*v;V.append(p+q-d1*(q.dot(t)/max(t.dot(d1),.5)))
    return H._ob(V,[(a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i) for a in range(k-1) for i in range(n)]+[tuple(range(n)),tuple((k-1)*n+i for i in range(n))])
def _ong_net(P,r):
    import numpy as np
    A=np.array(P,X.F)
    def f(x,y,z):
        d=None
        for a,b in zip(A,A[1:]):
            e=b-a;t=np.clip(((x-a[0])*e[0]+(y-a[1])*e[1]+(z-a[2])*e[2])/float(e@e),0,1);q=np.sqrt((x-a[0]-t*e[0])**2+(y-a[1]-t*e[1])**2+(z-a[2]-t*e[2])**2)-X.F(r);d=q if d is None else X._smin(d,q,.02)
        return d
    return X.S(f,A.min(0)-r,A.max(0)+r)
def _tru_net(a,b,r,tam=(0,0,0),truc='x',bo=.004):
    """Trụ thẳng dạng công thức, nhận cả tọa độ đã xoay (X.tien và X.dun chỉ nhận lưới thẳng trục)."""
    k='xyz'.index(truc);i,j=[q for q in range(3) if q!=k];m,h,F=(a+b)/2+tam[k],abs(b-a)/2,X.F
    def f(*W):
        import numpy as np
        d=np.sqrt((W[i]-F(tam[i]))**2+(W[j]-F(tam[j]))**2)-F(r-bo);e=np.abs(W[k]-F(m))-F(h-bo);return np.sqrt(np.maximum(d,0)**2+np.maximum(e,0)**2)+np.minimum(np.maximum(d,e),0)-F(bo)
    lo,hi=[tam[q]-r for q in range(3)],[tam[q]+r for q in range(3)];lo[k],hi[k]=m-h,m+h;return X.S(f,lo,hi)
def _quanh_net(o,g):
    """PN.quanh với hộp bao vừa khít (hộp bao mặc định rộng gấp nhiều lần, tốn bộ nhớ khi in)."""
    q=PN.quanh(o,-g);c,n=math.cos(math.radians(g)),math.sin(math.radians(g));A=[(y*c+z*n,z*c-y*n) for y in(o.lo[1],o.hi[1]) for z in(o.lo[2],o.hi[2])]
    return X.S(q.f,[o.lo[0],min(a for a,_ in A),min(b for _,b in A)],[o.hi[0],max(a for a,_ in A),max(b for _,b in A)])
def cuc(g,r): return (r*math.sin(math.radians(g)),r*math.cos(math.radians(g)))         # (y,z); góc tính từ +Z, dương về +Y
def cung(c,r,g1,g2,k): return [(c[0]+cuc(g1+(g2-g1)*i/k,r)[0],c[1]+cuc(g1+(g2-g1)*i/k,r)[1]) for i in range(k+1)]
def thanh(P,w):
    """Hình phẳng của một thanh rộng w chạy theo đường P."""
    return list(LineString(P).buffer(w/2,cap_style=2,join_style=2).exterior.coords)[:-1]
def oc(B,x,y,z,r=.045,q=-1,ch='T'):
    """Ốc lục giác trên hông (q=-1: phải). Bản nhẹ chỉ là một núm sáu cạnh."""
    if B.net: B.ra('oc',ch,X.cat(X.tien([(-.03,r),(.02,r)] if q>0 else [(-.02,r),(.03,r)],(x,y,z),'y',.004),X.dun(X.luc(x,z,r*.55,15),y+q*.004,y+q*.06,'y',.0015),.003),.0035,900)
    else: B.ra('oc',ch if ch!='T' else S,B.tien([(-.03,r),(.02,r)] if q>0 else [(-.02,r),(.03,r)],(x,y,z),'y',6))
def nham(B,k,P,buoc=.052,r=.017):
    """Mảng nhám trên hai hông: chấm nổi so le trên nền sẫm, trong vùng P (x,z)."""
    import numpy as np
    E=X._canh(X.pg(P,.03));F=X.F
    def f(x,y,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];h=F(buoc*.87);j=np.round(z/h);u=x-F(buoc)*(np.round(x/F(buoc)-F(.5)*(j%2))+F(.5)*(j%2));v=z-j*h
        return np.maximum(np.maximum(k.f(x,y,z)-F(.0012),-k.f(x,y,z)-F(.007)),np.maximum(d,F(r)-np.sqrt(u*u+v*v)))
    x=[p[0] for p in P];z=[p[1] for p in P];B.ra('nham','R_nham',X.S(f,[min(x),k.lo[1]-.002,min(z)],[max(x),k.hi[1]+.002,max(z)]),.005,60000)

# ---------------- thân máy, mô tơ, trục quay ----------------
RT=.60;TAI=((51,.865),(-65.6,.94));MY,MZ=-.774,-.615           # bán kính vỏ; hai tai có chốt trên mặt bích (góc, bán kính); trục mô tơ
def _tai(B,g,rc,r,x1,x2,loe=17):
    """Tai bắt chốt mọc ra từ vành mặt bích, chân loe vào vành."""
    B.ra('tai',S,B.dun([cuc(g-loe,.74)]+[cuc(g-9,.86)]+cung(cuc(g,rc),r,g-80,g+80,6)+[cuc(g+9,.86)]+[cuc(g+loe,.74)],x1,x2,'x',.018),.006,4000)
def than_may(B):
    B.ra('nap_duoi',S,B.tien([(-.02,.32),(.0,.358),(.1,.358),(.12,.33),(.13,.20),(.2,.17),(.57,.17)],n=16),.006,6000)
    for g in(-100,-20,60,140): B.ra('chot_co',S,B.tien([(.10,.047),(.40,.047),(.41,.062),(.55,.062)],(0,*cuc(g,.25)),n=8),.005,1200)
    k=B.tien([(.54,.55),(.56,.60),(.65,.60),(.67,.575),(.69,.575),(.71,RT),(1.83,RT),(1.85,.642),(2.05,.642),(2.08,.588),(2.98,.588)],n=16)                     # vành đuôi, vỏ, đai giữa, cổ trước
    if B.net:
        B.khe(k,X.hop(2.50,2.508,-1,1,-1,1,.001));B.khe(k,X.hop(.72,1.83,.2,1,-.105,-.097,.001));B.khe(k,X.hop(2.1,2.95,.2,1,-.105,-.097,.001))                    # đường ghép vỏ
        for g in range(20,380,45): B.ra('vit_dai','T',X.cat(_quanh_net(_tru_net(.62,.652,.032,(1.95,0,0),'z'),g),_quanh_net(X.hop(1.90,2.0,-.005,.005,.645,.7,.001),g),.002),.004,500)
    B.ra('vo',S,k,.0075,24000)
    f=B.tien([(2.94,.76),(2.97,.83),(3.15,.83),(3.22,.80),(3.25,.735),(3.245,.70),(3.285,.69),(3.29,.68)],n=24)                                                    # mặt bích
    f=B.tru(f,*[B.tien([(3.12,.083),(3.4,.083)],(0,*cuc(i*45,.47)),n=10) for i in range(8)])
    if B.net: B.khe(f,PN.dun_dac(X.pg(X.tron(0,0,.305)).difference(X.pg(X.tron(0,0,.297))),3.25,3.35,'x',.001))
    B.ra('mat_bich',S,f,.0075,26000)
    for i in range(8): B.ra('lo','D',B.tien([(3.115,.078),(3.128,.078)],(0,*cuc(i*45,.47)),n=8),.006,200)
    B.ra('co_truc',S,B.tien([(3.27,.29),(3.32,.275),(3.33,.215),(3.39,.17)],n=14),.005,5000)
    for g,rc in TAI:                                                                                                                                             # hai chốt dọc
        y,z=cuc(g,rc);k=B.tien([(2.15,.115),(2.18,.147),(2.36,.147),(2.385,.122),(2.80,.122),(2.82,.168),(3.0,.168)],(0,y,z),n=10)
        if B.net: B.khe(k,X.hop(2.76,2.767,-2,2,-2,2,.001))
        B.ra('chot',S,k,.005,7000);_tai(B,g,rc,.165,2.97,3.15)
        B.ra('dau_chot','T' if B.net else S,B.tru(B.tien([(3.13,.075),(3.185,.075)],(0,y,z),n=8),B.tien([(3.165,.036),(3.3,.036)],(0,y,z),n=6)),.004,1500)
        a,b=cuc(g,.55),cuc(g,rc-.04);B.ra('gia_chot',S,B.dun(thanh([a,b],.15),2.20,2.34,'x',.012),.006,1500)
    g=math.degrees(math.atan2(MY,MZ));_tai(B,g,math.hypot(MY,MZ),.142,2.99,3.13,13)                                                                               # tai dưới: gối đỡ trục mô tơ
    B.ra('goi','R_sang',B.tru(B.tien([(2.88,.12),(2.9,.142),(3.16,.142),(3.18,.12)],(0,MY,MZ),n=10),B.tien([(3.12,.06),(3.3,.06)],(0,MY,MZ),n=8)),.005,4000)
    for q,x1,x2 in((-1,1.27,1.63),(1,1.02,2.2)):                                                                                                                    # tấm bắt ốc: phải theo ảnh, trái là tấm đỡ hộp đạn
        z1,z2=(-.19,.03) if q<0 else (-.2,.08);k=B.dun(H.cham([(x1,z1),(x2,z1),(x2,z2),(x1,z2)],.02),q*.55,q*.635,vat=.012);B.ra('tam',S,k,.005,2500)
        for x in((x1+.09,x2-.09) if q<0 else (x1+.1,x2-.1)): oc(B,x,q*.637,(z1+z2)/2,.038,q)
    B.ra('de_nap',S,B.quanh(B.dun(H.cham([(1.10,-.19),(2.0,-.19),(2.0,.19),(1.10,.19)],.05),.5,.665,'z',.015),34),.006,3000)                                          # đế cửa nạp bên trái
    for x in(1.17,1.93):
        for y in(-.13,.13): B.ra('oc','T' if B.net else S,B.quanh(B.tien([(.64,.03),(.683,.03)],(x,y,0),'z',6),34),.004,500)
def truc_quay(B):
    k=B.tru(B.tien([(3.34,.15),(3.94,.15),(3.985,.128)],n=12),B.tien([(3.86,.075),(4.1,.075)],n=8))
    if B.net: B.khe(k,X.hop(3.62,3.627,-1,1,-1,1,.001))
    B.ra('truc','R_sang',k,.005,6000)
def mo_to(B):
    Y,Z=MY,MZ;t=(0,Y,Z)
    B.ra('num_duoi',S,B.tien([(.365,.075),(.38,.09),(.45,.09)],t,n=8),.005,900)
    k=B.tien([(.44,.24),(.495,.345),(1.0,.345),(1.0,.32),(1.90,.32)],t,n=14);d=B.tien([(1.88,.32),(1.90,.425),(1.935,.455),(2.44,.455),(2.47,.44),(2.47,.30)],t,n=14)
    if B.net:
        B.khe(k,X.hop(.70,.707,-2,2,-2,2,.001));B.khe(d,X.hop(1.965,1.972,-2,2,-2,2,.001));B.khe(k,X.hop(1.74,1.746,-2,2,-2,2,.001))
        for i in range(6): B.ra('vit',"T",X.tien([(.45,.03),(.485,.03)],(0,Y+cuc(i*60+15,.235)[0],Z+cuc(i*60+15,.235)[1]),'x',.004),.004,400)
    B.ra('vo_mo_to',S,k,.0065,10000);B.ra('bau_mo_to','R_sang',d,.0065,9000)
    B.ra('dai_kep',S,B.vanh(.99,1.13,.402,.30,t,14,.012),.0055,6000)                                                                                               # đai kẹp
    m=24;B.ra('rang','T' if B.net else S,B.dun([(Y+a,Z+b) for i in range(m) for a,b in((cuc(360*i/m-3.4,.435),cuc(360*i/m+3.4,.435),cuc(360*(i+.5)/m-3.4,.372),cuc(360*(i+.5)/m+3.4,.372)) if B.net else
        (cuc(360*i/m-2.6,.435),cuc(360*i/m+2.6,.435),cuc(360*(i+.5)/m,.372)))],2.45,2.535,'x'),.005,9000,.001)                                                      # vành răng
    B.ra('long','D',B.tien([(2.45,.35),(2.50,.35)],t,n=14),.008,400)
    B.ra('dau_truc',S,B.tien([(2.46,.275),(2.60,.262),(2.655,.225),(2.66,.15),(2.745,.135),(2.75,.066),(2.95,.066)],t,n=12),.005,6000)
    # quai đeo mô tơ vào vỏ: tấm bắt ốc trên vỏ, dải xiên xuống đai kẹp
    k=B.dun([(-.575,.055),(-.655,.055),(-.665,-.16),(-.80,-.215),(-.90,-.245),(-.86,-.29),(-.74,-.30),(-.60,-.245),(-.575,-.12)],.86,1.06,'x',.01)
    B.ra('quai',S,k,.005,3000);oc(B,.96,-.657,-.035,.04)
    # tay khóa chữ S trên lưng mô tơ
    p=lambda g,r:(Y+cuc(g,r)[0],Z+cuc(g,r)[1])
    for x,g in((1.33,-52),(1.60,-28)): B.ra('chan_khoa',T,B.quanh(B.tien([(.29,.045),(.375,.045)],(x,Y,Z),'z',8),g,(Y,Z)),.005,700)
    B.ra('tay_khoa',T,B.ong([(1.33,*p(-52,.365)),(1.43,*p(-50,.372)),(1.47,*p(-30,.372)),(1.60,*p(-28,.365)),(1.72,*p(-27,.365))],.028,6),.0045,2500)
    for g,x in((-112,1.20),(-146,1.24)): B.ra('vau',S,B.quanh(B.hop(x-.07,x+.09,Y-.06,Y+.06,Z+.30,Z+.43,.015),g,(Y,Z)),.005,1500)                                     # hai vấu siết đai
    a=p(-146,.40);B.ra('vit_siet','T' if B.net else S,B.tien([(1.32,.032),(1.46,.032),(1.465,.055),(1.50,.055)],(0,*a),n=6),.004,1000)
    B.ra('canh_siet',S,B.quanh(B.hop(1.40,1.55,Y-.09,Y+.09,Z+.385,Z+.425,.01),-146,(Y,Z)),.005,900)
Z_RAY=.735
def de_ray(B): B.ra('chan_ray',S,B.dun([(.90,.55),(.96,.665),(1.64,.665),(1.70,.55)],-.13,.13,vat=.015))

# ---------------- cụm sáu nòng ----------------
X0=3.5;RN,RV=.32,.47                                     # mặt sau vành sau; bán kính vòng nòng; bán kính vành
NONG=dict(vua=(4.2,2.09,(1.13,.68,.26),1.07),ngan=(3.15,1.79,(.68,.26),1.03),dai=(4.45,2.05,(1.40,.83,.28),1.10))      # dài tới miệng, vành giữa, các vành mảnh (tính từ miệng), chỗ nối
def _vanh(B,a,b,r=RV,v=.022,n=16): B.ra('vanh',NG,B.tien([(a,r-v),(a+v,r),(b-v,r),(b,r-v)],n=n),.006,6000)
def cum_nong(B,loai):
    L,g,tr,noi=NONG[loai];r=.082;a,b=X0+noi,X0+L
    for i in range(6):
        t=(0,*cuc(i*60,RN));k=B.tien([(X0-.09,r),(a,r),(a+.004,r*.92),(b-.012,r*.92),(b,r*.80)],t,n=8);k=B.tru(k,B.tien([(b-.09,r*.46),(b+.1,r*.46)],t,n=6 if not B.net else 8))
        if B.net: B.khe(k,X.hop(a-.05,a-.043,-1,1,-1,1,.001));B.khe(k,X.hop(X0+.37,X0+.376,-1,1,-1,1,.001))
        B.ra('nong',NG,k,.0045,9000)
    _vanh(B,X0,X0+.28);_vanh(B,X0+g,X0+g+.28)
    for q in tr: _vanh(B,b-q,b-q+.10,.445,.012)
    B.ra('loi','D',B.tien([(X0+.2,.12),(b-.22,.12)],n=6),.008,300);B.ra('nut_giua',NG,B.tien([(b-.2,.17),(b-.13,.15),(b-.12,.10)],n=8),.005,1200)
    if B.net:
        for x in(X0+.14,X0+g+.14):
            for i in range(6): B.ra('vit','T',_quanh_net(_tru_net(.44,.478,.03,(x,0,0),'z'),i*60+30),.004,400)

# ---------------- đầu nòng riêng: kẹp quanh sáu nòng ở XK ----------------
XK=X0+2.45                                                # mặt kẹp cố định: khớp với cả ba cụm nòng
def dau_chum(B):
    x=X0+2.15;_vanh(B,x-.05,x+.23,.482);_vanh(B,x+.82,x+.92,.455,.012)
    for i in range(6):
        y,z=cuc(i*60,RN);B.ra('ong_ngoai',NG,B.tien([(x-.14,.095),(x+1.0,.095)],(0,y,z),n=8),.005,3000)
        k=B.hop(x+.95,x+1.53,y-.058,y+.058,z-.112,z+.112,.024);k=B.tru(k,B.hop(x+1.09,x+1.45,y-.2,y+.2,z-.068,z+.068))
        B.ra('chau',NG,k,.0045,5000)
def dau_lo(B):
    x=X0+2.15;_vanh(B,x+.14,x+.40,.482)
    for i in range(6):
        t=(0,*cuc(i*60,RN));k=B.tien([(x+.03,.093),(x+1.17,.093),(x+1.175,.086),(x+1.96,.086)],t,n=8)
        if B.net: B.khe(k,X.hop(x+1.10,x+1.107,-1,1,-1,1,.001))
        B.ra('ong_ngoai',NG,k,.005,5000)
    k=B.tien([(x+1.93,.435),(x+1.945,.45),(x+2.86,.45),(x+2.885,.425)],n=16)
    k=B.tru(k,*[B.quanh(B.tien([(.36,.072),(.6,.072)],(x+2.13+j*.305,0,0),'z',6),14+45*i) for j in range(3) for i in range(8)])
    k=B.tru(k,*[B.tien([(x+2.80,.056),(x+3,.056)],(0,*cuc(22+45*i,.28)),n=6) for i in range(8)],B.tien([(x+2.70,.13),(x+3,.13)],n=8))
    B.ra('vo_lo','R_vo',k,.0065,26000);B.ra('long','D',B.tien([(x+1.96,.372),(x+2.815,.372)],n=12),.008,800)
def dau_khe(B):
    k=B.tru(B.tien([(.1,.51),(.13,.54),(.41,.54),(.45,.505),(1.58,.505),(1.62,.54),(2.84,.54),(2.86,.525)],n=18),B.tien([(1.66,.45),(3.0,.45)],n=12))
    k=B.tru(k,*[B.quanh(B.dun([(1.90,-.085),(2.68,-.085),(2.74,0),(2.68,.085),(1.90,.085),(1.84,0)],.3,.8,'z',bo=.06 if B.net else 0),-3-40*i) for i in range(9)])
    if B.net: B.khe(k,X.hop(1.74,1.747,-1,1,-1,1,.001));B.khe(k,X.hop(.24,.247,-1,1,-1,1,.001))
    B.ra('ong_khe','R_vo',k,.008,30000);B.ra('long','D',B.tien([(1.655,.43),(1.68,.43)],n=12),.01,300)

# ---------------- tay nắm ----------------
KH=(.25,0,.93)                                           # tay nắm khung: gốc ở lỗ chốt sau
def tay_khung(B):
    k=B.dun([(-.11,-.12),(-.11,.60),(.04,.66),(.31,.80),(.69,.95),(1.15,1.13),(2.23,1.14),(2.26,.64),(1.84,-.30),(1.66,-.36),(1.48,-.27),(1.34,-.16),(.23,-.13),(.05,-.22),(-.06,-.2)],-.19,.19,vat=.025,bo=.02)
    k=B.tru(k,B.dun([(.17,.12),(.17,.44),(.35,.56),(.7,.66),(1.0,.80),(1.42,.82),(1.92,.58),(1.73,.12),(1.62,.05),(.26,.04)],-.4,.4,bo=.03),
      B.hop(2.14,2.4,-.1,.1,.71,.93),B.dun([(2.12,.54),(2.4,.54),(2.0,-.2),(1.78,-.2)],-.1,.1))
    if B.net:
        B.khe(k,X.hop(1.30,1.307,-.3,.3,.85,1.3,.001))
        for q in(-1,1): B.khe(k,X.dun(X.pg([(.32,-.07),(1.4,-.10),(1.4,-.03),(.32,.0)],.02).difference(X.pg([(.332,-.06),(1.388,-.09),(1.388,-.04),(.332,-.01)],.015)),q*.17,q*.3,'y',.001))
    B.ra('khung',T,k,.0065,22000)
    k=B.dun([(-.02,.58),(.03,.70),(.31,.85),(.69,1.01),(1.14,1.17),(1.24,.88),(1.04,.75),(.93,.70),(.86,.73),(.75,.61),(.67,.64),(.56,.55),(.48,.57),(.38,.49),(.17,.40)],-.21,.21,vat=.04,bo=.015)      # ốp cầm có khía ngón
    if B.net: nham(B,k,[(.14,.60),(.36,.70),(.72,.85),(1.02,.96),(1.05,.86),(.72,.74),(.36,.60),(.18,.54)])
    B.ra('op_cam',N,k,.0055,16000)
    B.ra('co','R_do',B.dun([(.95,.76),(1.38,.82),(1.32,.72),(1.2,.66),(1.12,.50),(1.04,.58)],-.07,.07,vat=.012),.005,3000)
    k=B.dun([(1.14,1.11),(1.48,1.12),(1.44,1.2),(1.36,1.23),(1.18,1.2)],-.08,.08,vat=.014)
    if B.net: [B.khe(k,X.hop(1.23+i*.035,1.238+i*.035,-.07,.07,1.18,1.3,.001)) for i in range(4)]
    B.ra('nut_an_toan','R_do',k,.0045,2500)
    for q in(-1,1):
        B.ra('vong_chot',T,B.tru(B.tien([(q*.17,.10),(q*.215,.10)][::q],truc='y',n=10),B.tien([(q*.2,.05),(q*.3,.05)][::q],truc='y',n=6)),.0045,2000);oc(B,1.77,q*.19,-.2,.04,q)
    px,pz,w=2.07,.86,.56;B.ra('truc_quai',S,B.tien([(-w-.07,.07),(w+.07,.07)],(px,0,pz),'y',8),.006,1500)
    for q in(-1,1):
        B.ra('dem_quai',T,B.tien([(q*.18,.12),(q*.33,.12)][::q],(px,0,pz),'y',10),.005,1500)
        k=B.tien([(q*(w-.1),.12),(q*(w-.08),.135),(q*(w+.09),.135),(q*(w+.11),.12)][::q],(px,0,pz),'y',12);B.ra('goi_quai',T,B.tru(k,B.tien([(q*(w+.09),.07),(q*(w+.3),.07)][::q],(px,0,pz),'y',8)),.005,3000)
        B.ra('oc_quai','T' if B.net else S,B.tien([(q*(w+.05),.045),(q*(w+.105),.045)][::q],(px,0,pz),'y',6),.004,700)
    P=[(px,-w,pz),(px+.2,-w,pz+.78),(px+.225,-w+.045,pz+.87),(px+.25,-w+.14,pz+.92),(px+.25,w-.14,pz+.92),(px+.225,w-.045,pz+.87),(px+.2,w,pz+.78),(px,w,pz)]
    B.ra('quai_xach',N,B.ong(P,.112,8),.007,9000)
    B.ra('chan_truoc',T,B.hop(1.53,1.89,-.18,.18,-.36,-.22,.02),.006,2500);B.ra('chan_sau',T,B.dun([(.22,-.36),(.62,-.36),(.56,-.08),(.28,-.08)],-.18,.18,vat=.02),.006,2500)   # đế đỡ trên lưng thân máy
DO=(-1.146,0,-.27)                                       # tay cầm đôi: gốc ở chân sau tay cầm
def _tay_cam(B,x,y,z,do=True):
    """Tay cầm đứng: lưng cong, khía ngón phía trước, mũ chụp trên đầu."""
    d=lambda P:[(x+a,z+b) for a,b in P]
    k=B.dun(d([(0,0),(-.01,.3),(.02,.55),(.08,.82),(.13,1.02),(.50,.95),(.44,.72),(.38,.66),(.43,.57),(.37,.49),(.42,.39),(.37,.31),(.42,.2),(.41,0)]),y-.14,y+.14,vat=.042,bo=.012)
    if B.net: nham(B,k,d([(.07,.10),(.07,.32),(.10,.58),(.30,.58),(.29,.10)]));B.khe(k,X.hop(x-.1,x+.6,y-.3,y+.3,z+.055,z+.062,.001))
    B.ra('op_cam',N,k,.0055,14000)
    B.ra('mu',T,B.dun(d([(.05,1.0),(.08,1.11),(.16,1.16),(.54,1.08),(.59,1.0),(.56,.93),(.46,.93)]),y-.16,y+.16,vat=.035,bo=.012),.0055,5000)
    B.ra('co','R_do' if do else T,B.dun(d([(.43,.94),(.60,.94),(.58,.82),(.62,.66),(.52,.66),(.42,.74)]),y-.075,y+.075,vat=.012),.005,2500)
    for q in(-1,1): oc(B,x+.2,y+q*.14,z+.76,.036,q)
    B.ra('chan_tay_cam',T,B.hop(x-.04,x+.46,y-.18,y+.18,z-.12,z+.02,.02),.006,3000)
def tay_doi(B):
    for q in(-1,1): _tay_cam(B,0,q*.71,0)
    P=[(.3,-.71),(.55,-.69),(.74,-.57),(.82,-.35)];B.ra('thanh_u',T,B.dun(thanh(P+[(x,-y) for x,y in P[::-1]],.2),-.12,.02,'z',.015),.0065,8000)
    B.ra('khoi_giua',T,B.hop(.80,1.10,-.25,.25,-.08,.24,.02),.006,3000);k=B.hop(1.0,1.24,-.49,.49,.15,.35,.018)
    if B.net: [B.khe(k,X.hop(1.05,1.19,y-.004,y+.004,.3,.4,.001)) for y in(-.3,.3)]
    B.ra('xa_ngang',T,k,.006,5000)
    for q in(-1,1):                                                                                                                                                # hai ngàm kẹp nắp đuôi, hai cần gạt dẹt xòe ra hai bên
        k=B.dun([(1.17+a,.22+b) for a,b in((-.15,.2),(.19,.2),(.19,.08),(.13,0),(.22,-.19),(.16,-.28),(.04,-.28),(-.09,-.13),(-.15,.04))],q*.45-.08,q*.45+.08,vat=.015,bo=.01)
        B.ra('ngam',T,k,.005,4000);oc(B,1.18,q*.53,.30,.035,q)
        B.ra('tai_can',T,B.hop(1.05,1.19,q*.45-.06,q*.45+.06,.36,.50,.012),.005,1500);B.ra('chot_can','T' if B.net else S,B.tien([(1.02,.045),(1.21,.045)],(0,q*.3,.46),n=8),.005,900)
        B.ra('can_gat',T,B.dun([(q*y,z) for y,z in((.14,.36),(.14,.50),(.30,.60),(.55,.62),(.78,.70),(.90,.69),(.95,.61),(.89,.51),(.70,.44),(.5,.38),(.3,.35))][::q],1.055,1.13,'x',.014,.02),.005,5000)
    B.ra('moc_tren',T,B.dun([(1.04,.30),(1.13,.30),(1.13,.635),(1.42,.635),(1.42,.71),(1.04,.71)],-.07,.07,vat=.012),.005,2500)                                          # móc vòng qua đỉnh nắp đuôi
def tay_long(B):
    xr,xc,zc=.68,3.40,.80
    B.ra('vong_kep',T,B.vanh(xr-.12,xr+.12,.72,.585,n=14,v=.015),.0075,9000)
    B.ra('tru_lung',T,B.dun([(xr-.17,.62),(xr-.12,1.10),(xr+.02,1.10),(2.30,1.10),(2.30,.92),(xr+.24,.92),(xr+.17,.66)],-.14,.14,vat=.02,bo=.02),.0065,8000)              # trụ và thanh lưng liền khối
    for q in(-1,1): B.ra('nhanh',T,B.dun(thanh([(2.18,q*.05),(2.50,q*.36),(xc-.02,q*1.02)],.17),.86,1.04,'z',.015),.0065,5000)                                           # hai nhánh tỏa ra hai đầu xà
    B.ra('xa_truoc',T,B.hop(xc-.13,xc+.13,-1.10,1.10,zc-.12,zc+.12,.02),.0075,7000)
    for q in(-1,1):
        k=B.hop(xc-.24,xc+.16,q*1.05-.16,q*1.05+.16,zc-.38,zc+.14,.02);B.ra('goc_xa',T,k,.006,5000)
        B.ra('dia_oc',T,B.tien([(q*1.2,.115),(q*1.235,.115)][::q],(xc-.02,0,zc-.16),'y',10),.005,1500);oc(B,xc-.02,q*1.235,zc-.16,.06,q)
    P=[(-.80,zc),(-.82,-.28),(-.47,-.82),(.47,-.82),(.82,-.28),(.80,zc)];B.ra('khung_u',T,B.dun(thanh(P,.16),xc-.07,xc+.11,'x',.018),.0085,14000)                             # khung chữ U ôm dưới cụm nòng
    B.ra('quai_xach',N,B.ong([(xc,-.58,zc),(xc,-.58,zc+.60),(xc,-.55,zc+.71),(xc,-.45,zc+.76),(xc,.45,zc+.76),(xc,.55,zc+.71),(xc,.58,zc+.60),(xc,.58,zc)],.098,8),.007,9000)
    B.ra('thanh_tay_cam',T,B.hop(-1.20,xr-.05,-.18,.18,-.10,.06,.018),.0085,6000);_tay_cam(B,-1.12,0,.16,False)
    B.ra('day_co',N,B.ong([(-.85,-.1,-.08),(-.85,-.22,-.34),(-.55,-.36,-.50),(.10,-.40,-.42),(.60,-.36,-.36)],.034,6),.006,3000)                                                    # dây cò vào vành đuôi vỏ

# ---------------- kính vòng ----------------
def kinh_vong(B):
    xc,zc=.42,1.27
    B.ra('vanh_ngoai',N,B.vanh(xc-.06,xc+.06,.785,.725,(0,0,zc),18));B.ra('vanh_giua',N,B.vanh(xc-.025,xc+.025,.51,.47,(0,0,zc),12));B.ra('vanh_trong',N,B.vanh(xc-.03,xc+.03,.225,.175,(0,0,zc),10))
    for i in range(8): B.ra('nan',N,B.quanh(B.hop(xc-.022,xc+.022,-.02,.02,zc+.2,zc+.75),i*45,(0,zc)))
    B.ra('cot',N,B.hop(xc-.1,xc+.1,-.1,.1,.22,.52,.012));B.ra('de_cot',N,B.hop(xc-.21,xc+.21,-.2,.2,.14,.26,.015))
    k=B.hop(-.79,.69,-.25,.25,-.03,.15,.02);B.ra('than_kinh',N,k);B.ra('nap_kinh',N,B.dun(H.cham([(-.48,-.13),(-.12,-.13),(-.12,.13),(-.48,.13)],.05),.12,.215,'z',.015))
    for q in(-1,1): B.ra('ma_kep',N,B.dun([(-.79,.0),(.69,.0),(.69,-.10),(.60,-.13),(-.70,-.13),(-.79,-.10)],q*.2-.05,q*.2+.05,vat=.012))
    for d in(-.55,.32): B.ra('num_siet',N,B.tru(B.tien([(-.38,.10),(-.365,.115),(-.24,.115)],(d,0,0),'y',10),B.tien([(-.5,.055),(-.35,.055)],(d,0,0),'y',6)))

# ---------------- tiếp đạn ----------------
HO=(1.02,.70,-1.56)                                      # góc sau, gần thân, dưới của hộp đạn (treo bên trái thân máy)
def dan_hop(B):
    L,W,H_=2.04,1.03,1.56
    k=B.hop(0,L,0,W,0,H_,.03);rib=[]
    for a,b in(((.23,1.31),(1.73,.19)),((.26,.21),(1.73,1.31))):                                                                                                    # gân chữ X dập nổi, hai hông
        a,b=Vector(a),Vector(b);d=(b-a).normalized();n=Vector((-d.y,d.x))*.09;rib.append([tuple(p) for p in(a-n,a-d*.06,a+n,b+n,b+d*.06,b-n)])
    for y in(0,W):
        x=B.gop(*[B.dun(P,y-.028,y+.028,vat=.014,bo=.02) for P in rib]);k=B.gop(k,x)
    if B.net: B.khe(k,X.hop(-.1,L+.1,-.1,W+.1,.075,.083,.001))
    B.ra('than_hop',HP,k,.0085,26000)
    k=B.hop(-.04,L+.04,-.04,W+.04,H_-.04,H_+.21,.03)
    if B.net: B.khe(k,X.hop(-.1,L+.1,-.1,W+.1,H_+.135,H_+.142,.001))
    B.ra('nap_hop',HP,k,.0085,16000);B.ra('ban_le',HP,B.hop(-.08,.08,-.05,W+.05,H_+.17,H_+.225,.012),.0065,2500)
    k=B.dun(H.cham([(W/2-.26,.60),(W/2+.26,.60),(W/2+.26,1.32),(W/2-.26,1.32)],{0:.06,1:.06}),L-.01,L+.10,'x',.02);B.ra('khoa_nap',HP,k,.006,4000)                          # khóa nắp
    k=B.tru(B.dun(H.cham([(W/2-.19,.76),(W/2+.19,.76),(W/2+.19,1.24),(W/2-.19,1.24)],.03),L+.05,L+.125,'x',.012),B.tien([(L+.09,.05),(L+.3,.05)],(0,W/2,1.02),n=8));B.ra('mat_khoa',HP,k,.005,3000)
    B.ra('vong_day',S,B.ong([(L+.06,W/2-.21,.72),(L+.10,W/2-.21,.42),(L+.10,W/2+.21,.42),(L+.06,W/2+.21,.72)],.024,5),.005,1500);B.ra('go_khoa',HP,B.hop(L-.01,L+.11,W/2-.35,W/2+.35,1.36,1.45,.015),.006,2000)
    B.ra('quai_da',N,B.dun([(.42,H_+.225),(.62,H_+.245),(1.02,H_+.30),(1.42,H_+.245),(1.62,H_+.225),(1.62,H_+.255),(1.42,H_+.285),(1.02,H_+.34),(.62,H_+.285),(.42,H_+.255)],W/2-.085,W/2+.085),.005,2500)
    for q in(.46,1.58): B.ra('chan_quai',HP,B.hop(q-.11,q+.11,W/2-.14,W/2+.14,H_+.19,H_+.27,.012),.005,1500)
    for q in(.30,.92): B.ra('moc_treo',T,B.hop(q-.09,q+.09,-.17,.05,1.20,1.48,.015),.006,2000)                                                                       # hai móc treo vào tấm đỡ hông trái
TR=(2.45,.30,-1.62)                                      # tâm mặt trước của trống đạn
def dan_trong(B):
    g=18;k=B.tien([(-1.22,.93),(-1.19,.98),(-1.02,.98),(-1.0,.93),(-.22,.93),(-.2,.98),(-.03,.98),(0,.95)],n=g)
    if B.net:
        for x in(-1.105,-.115): B.khe(k,X.hop(x-.004,x+.004,-2,2,-2,2,.001))
    B.ra('vo_trong',HP,k,.0095,30000)
    for i in range(9): B.ra('gan',HP,B.quanh(B.hop(-1.03,-.18,-.026,.026,.88,.962,.008),20+40*i),.006,900)
    B.ra('gan_mat',HP,B.vanh(-.02,.018,.72,.665,n=g),.0065,8000)
    for i in range(9): B.ra('gan_tia',HP,B.quanh(B.hop(-.02,.018,-.022,.022,.70,.92),20+40*i),.006,600)
    B.ra('truc_trong',HP,B.tien([(-.03,.265),(.02,.25),(.022,.14),(.10,.13),(.115,.10)],n=12),.0055,4000)
    k=B.hop(-1.25,.09,-.22,.30,.80,1.08,.02);B.ra('khoi_cap',HP,k,.0075,7000);B.ra('mat_cap',HP,B.dun([(-.22,1.0),(.30,1.0),(.30,.72),(.18,.58),(-.1,.58),(-.22,.72)],-.04,.10,'x',.015),.006,3000)          # cửa cấp đạn
    B.ra('nap_cap',HP,B.hop(-1.03,-.13,-.11,.19,1.06,1.115,.012),.006,2500)
    for x in(-1.08,-.14):
        B.ra('dai_cap',HP,B.hop(x-.11,x+.11,-.19,.27,1.07,1.14,.012),.0055,2000)
        for y in(-.12,.2): B.ra('khoa_cap',HP,B.hop(x-.06,x+.06,y-.05,y+.05,1.12,1.175,.012),.005,900)
    B.ra('co_cap',HP,B.dun([(-.95,1.05),(-.25,1.05),(-.33,1.33),(-.87,1.33)],-.10,.16,vat=.02),.006,3000)                                                              # họng cấp đạn lên đáy thân máy
# (y, z) từ nắp hộp vòng qua lưng xuống cửa nạp
DAY=[(1.16,.40),(1.17,.62),(1.08,.90),(.86,1.03),(.64,.99),(.50,.84),(.43,.66)]
XD=1.55
def _cua_nap(B):
    """Cửa nạp bắt lên đế bên trái vỏ, nghiêng theo vỏ."""
    k=B.hop(XD-.42,XD+.42,-.17,.17,.62,.80,.02);B.ra('cua_nap',T,B.quanh(k,34),.006,4000)
    for x in(XD-.35,XD+.35): B.ra('ma_nap',T,B.quanh(B.hop(x-.05,x+.05,-.20,.20,.66,.86,.015),34),.006,1500)
def day_hop(B):
    """Dây đạn từ hộp: viên đạn nằm dọc nòng, hai móc thép hai đầu, vòng qua lưng vào cửa nạp."""
    _cua_nap(B);P=[Vector(p) for p in DAY];ds=[0]
    for _ in range(2): P=[P[0]]+[q for a,b in zip(P,P[1:]) for q in(a*.75+b*.25,a*.25+b*.75)]+[P[-1]]                     # làm mềm đường gãy khúc, rồi rải viên đạn cách đều
    for a,b in zip(P,P[1:]): ds.append(ds[-1]+(b-a).length)
    k=round(ds[-1]/.125)
    for i in range(k+1):
        t=ds[-1]*i/k;j=max(0,min(len(P)-2,sum(1 for d in ds if d<=t)-1));u=(P[j+1]-P[j]).normalized();p=P[j]+(P[j+1]-P[j])*((t-ds[j])/(ds[j+1]-ds[j]));g=math.degrees(math.atan2(u.y,-u.x))      # g: góc đưa +Z về pháp tuyến ngoài
        o=lambda k:B.quanh(k,-g,(p.x,p.y))
        B.ra('vien','C',B.tien([(XD-.30,.050),(XD+.20,.050),(XD+.26,.030)],(0,p.x,p.y),n=6),gan=.001)
        B.ra('dau_dan','R_dau',B.tien([(XD+.25,.030),(XD+.33,.022),(XD+.39,.006)],(0,p.x,p.y),n=5),gan=.001)
        for x1,x2 in((XD-.33,XD-.13),(XD+.10,XD+.21)): B.ra('moc','R_moc',o(B.hop(x1,x2,p.x-.055,p.x+.055,p.y-.062,p.y+.062)))
        B.ra('noi','D',o(B.hop(XD-.28,XD+.18,p.x-.075,p.x+.075,p.y-.02,p.y+.02)))
def day_nap(B):
    """Nắp che cửa nạp khi không dùng dây đạn từ hộp (trống đạn cấp từ dưới lên)."""
    _cua_nap(B);B.ra('nap_che',T,B.quanh(B.dun(H.cham([(XD-.30,-.15),(XD+.30,-.15),(XD+.30,.15),(XD-.30,.15)],.05),.78,.845,'z',.02),34),.005,2500)
    for x in(XD-.2,XD+.2): B.ra('oc','T' if B.net else S,B.quanh(B.tien([(.83,.035),(.86,.035)],(x,0,0),'z',6),34),.004,500)

# ---------------- nguồn điện ----------------
PI=(.95,-.33,-1.78);XP=.41                               # góc dưới hộp pin (treo dưới thân máy, cạnh mô tơ); mặt phích cắm ở đuôi mô tơ
def _phich(B,y,z): B.ra('phich',N,B.tien([(XP-.22,.05),(XP-.20,.075),(XP-.09,.085),(XP-.08,.105),(XP+.005,.105)],(0,y,z),n=8),.005,2000)
def pin_hop(B):
    """Hộp pin: ruột vát, bốn cột góc, hai đai. Đầu cắm quay về sau, cáp chạy sang đuôi mô tơ."""
    L,W,H_=1.86,.90,1.14;y0,z0=W/2,H_/2;k=B.hop(.02,L-.02,.07,W-.07,.07,H_-.07,.02);B.ra('ruot',HP,k,.0085,9000)
    for a in(-1,1):
        for b in(-1,1):
            y,z=y0+a*(W/2-.15),z0+b*(H_/2-.15);P=[(y+a*u,z+b*v) for u,v in((-.15,-.15),(.15,-.15),(.15,.06),(.06,.15),(-.15,.15))];B.ra('cot',HP,B.dun(P if a*b>0 else P[::-1],0,L,'x',.02),.007,4000)
            for x,d in((0,-1),(L,1)): B.ra('chan_cot',N,B.tru(B.tien([(x-.02,.08),(x+.03,.08)] if d>0 else [(x-.03,.08),(x+.02,.08)],(0,y,z),n=8),B.tien([(x+.012,.036),(x+.1,.036)] if d>0 else [(x-.1,.036),(x-.012,.036)],(0,y,z),n=6)),.005,1000)
    c=.13;V=[(c,0),(W-c,0),(W,c),(W,H_-c),(W-c,H_),(c,H_),(0,H_-c),(0,c)];ng=[(y0+(y-y0)*1.075,z0+(z-z0)*1.06) for y,z in V];tr=[(y0+(y-y0)*.97,z0+(z-z0)*.97) for y,z in V]
    for x in(.42,1.42): B.ra('dai','R_dai',B.tru(B.dun(ng,x-.13,x+.13,'x',.01),B.dun(tr,x-.3,x+.3,'x')),.006,6000);B.ra('khoa_dai',S,B.hop(x-.15,x+.15,y0-.12,y0+.12,-.05,.0,.012),.006,1200)
    B.ra('cong_sac',N,B.tien([(L-.03,.15),(L+.05,.15),(L+.06,.11),(L+.14,.11),(L+.15,.075),(L+.20,.07)],(0,y0-.02,z0+.02),n=8),.0055,2500);B.ra('den','R_den',B.tien([(L-.03,.055),(L+.008,.055)],(0,y0-.02,z0+.33),n=6),.005,400)      # cổng sạc và đèn ở mặt trước, như ảnh
    B.ra('dau_cam',N,B.tien([(-.15,.075),(-.14,.11),(-.06,.115),(-.05,.15),(.04,.15)],(0,y0,z0),n=8),.0055,2500)
    y,z=MY-PI[1],MZ-PI[2];x=XP-PI[0]-.18;B.ra('cap',N,B.ong([(-.10,y0,z0),(-.36,y0-.02,z0+.04),(-.60,y0-.18,z0+.20),(x-.32,y+.22,z-.12),(x-.22,y+.03,z),(x,y,z)],.045,6),.006,4000)
    _phich(Nhe_nhu(B),MY,MZ)
    for q in(.55,1.3): B.ra('gia_treo',T,B.hop(q-.1,q+.1,y0-.28,y0+.28,H_-.05,H_+.18,.015),.006,2000)
BL=(-3.6,.5,-2.0)                                        # ba lô pin đứng sau súng (người bắn đeo), nối cáp vào đuôi mô tơ
def _quai(B,x,D,H_):
    """Quai vải bản rộng: vòng qua vai rồi xuống đáy khung."""
    A=[Vector(p) for p in((D+.02,H_-.02),(D+.08,H_+.15),(D+.22,H_+.24),(D+.40,H_+.18),(D+.52,H_-.06),(D+.57,H_-.55),(D+.54,H_-1.0),(D+.40,.5),(D+.12,.28))]
    B.ra('quai','R_dai',B.dun(thanh([tuple(p) for p in A],.06),x-.14,x+.14,'x',.01),.0065,6000)
def pin_balo(B):
    W,D,H_,c=.80,.80,1.74,.13;K=[(-.11,-.05),(-.05,-.11),(.05,-.11),(.11,-.05),(.11,.05),(.05,.11),(-.05,.11),(-.11,.05)]
    for i,(x,y) in enumerate(((0,0),(1.2,-.17))):
        V=[(x+a,y+b) for a,b in((c,0),(W-c,0),(W,c),(W,D-c),(W-c,D),(c,D),(0,D-c),(0,c))]
        B.ra('ruot',HP,B.hop(x+.06,x+W-.06,y+.06,y+D-.06,.1,H_-.1),.0095,4000);B.ra('de',HP,B.dun(V,0,.36,'z',.025),.0075,6000)
        k=B.dun(V,H_-.48,H_,'z',.03)
        if B.net and i==0: [B.khe(k,X.hop(x+.26,x+.54,y-.1,y+.03,H_-.2-.07*q,H_-.185-.07*q,.001)) for q in range(3)]
        B.ra('nap',HP,k,.0075,8000)
        for u,v in((.13,.13),(W-.13,.13),(W-.13,D-.13),(.13,D-.13)): B.ra('tru_goc',HP,B.dun([(x+u+a,y+v+b) for a,b in K],.3,H_-.4,'z'),.0065,3000)
        for u in(.2,.56): B.ra('cuc_dien',HP,B.tien([(H_-.02,.12),(H_+.06,.12),(H_+.062,.085),(H_+.13,.08)],(x+u,y+D*.45,0),'z',8),.0055,2000)
        if i: B.ra('den','R_den',B.tien([(W-.02,.07),(W+.015,.07)],(x,y+D/2,H_-.24),n=6),.005,400);B.ra('o_cam',N,B.hop(x+W-.02,x+W+.025,y+D/2-.1,y+D/2+.1,.08,.28,.01),.005,1000)
    B.ra('xa_tren',HP,B.hop(.03,1.93,D+.01,D+.15,H_-.28,H_-.08,.02),.0075,3000);B.ra('tam_lung',N,B.hop(.23,1.73,D-.02,D+.10,.3,1.6),.0095,3000);B.ra('xa_duoi',HP,B.hop(.08,1.88,D+.01,D+.15,.19,.41,.02),.0075,3000)
    for x in(.35,1.62): _quai(B,x,D,H_)
    B.ra('dem_hong',N,B.hop(1.65,1.95,D+.07,D+.33,.13,.53,.03),.0065,3000);B.ra('khoa_quai','R_dai',B.hop(1.72,1.88,D+.31,D+.45,.32,.52,.01),.006,1200)
    y,z=MY-BL[1],MZ-BL[2];x=XP-BL[0]-.18;B.ra('cap',N,B.ong([(1.4,.19,H_+.08),(1.42,.19,H_+.30),(1.62,.16,H_+.42),(2.1,-.15,H_+.12),(2.6,-.80,H_-.25),(x-.45,y-.02,z-.03),(x,y,z)],.045,6),.0075,6000)
    _phich(Nhe_nhu(B),MY,MZ)
def Nhe_nhu(B):
    """Bộ dựng cùng loại với B nhưng dùng thẳng tọa độ súng (cho phích cắm chung của hai loại pin)."""
    return type(B)(B.goc)

# ---------------- khai báo ----------------
CHO_THEM=dict(nong='Mount_Barrel',tay='Mount_Handle',dan='Mount_Ammo',day='Mount_Feed',pin='Mount_Power')
_nap=cuc(34,.665)
DIEM={'Mount_Optic':(1.3,0,Z_RAY),'Mount_Muzzle':((XK,0,0),(1,0,0)),'Mount_Barrel':((X0,0,0),(1,0,0)),'Mount_Handle':((.35,0,.50),(0,0,1)),
      'Mount_Ammo':((1.70,.58,-.60),(0,0,-1)),'Mount_Feed':((XD,*_nap),(0,0,1)),'Mount_Power':((XP,MY,MZ),(-1,0,0)),
      'Grip':(.95,0,1.7),'SupportHand':(2.55,0,2.7),'MuzzlePoint':(X0+NONG['vua'][0],0,0),'EjectPoint':(1.9,-.3,-.62),'AimPoint':(.3,0,1.2)}
KHOP=dict(nong=dict(sau=.10),dau=dict(sau=.47),tay=dict(sau=1.75),dan=dict(sau=1.12),day=dict(sau=.30),pin=dict(sau=2.6))       # món ôm hay treo: chỉ khai độ sâu, không có lòng ổ
LAP_DUOC=dict(nong=['vua','ngan','dai'],dau=['chum','lo','khe'],tay=['khung','doi','long'],dan=['hop','trong'],day=['hop','nap'],pin=['hop','balo'],kinh=['vong','phan_xa','cham_do_ong'])
MAC_DINH=dict(nong='vua',tay='khung',dan='hop',day='hop',pin='hop')
KIEM_KHOP_CHO={**{(f'nong_{a}',f'dau_{b}'):'đầu nòng kẹp quanh cụm nòng nên phải chạm nhau'+('; đầu chấu chỉ hợp cụm nòng ngắn, game cấm cặp này' if b=='chum' and a!='ngan' else '') for a in LAP_DUOC['nong'] for b in LAP_DUOC['dau']},
 **{f'dau_{b}':'kẹp vào cụm nòng, không bắt vào thân máy' for b in LAP_DUOC['dau']},
 **{(f'tay_{a}',f'kinh_{b}'):'tay nắm chiếm lưng súng, game cấm lắp kính' for a in('khung','long') for b in LAP_DUOC['kinh']},
 ('dan_trong','pin_hop'):'trống đạn và hộp pin treo cùng một chỗ dưới thân máy, game cấm cặp này; trống đi với ba lô pin',
 ('dan_hop','day_hop'):'dây đạn đi ra từ nắp hộp nên phải chạm nắp'}
KIEM_LAP_CHO={f'pk_dau_{b}':'trùm cả cụm sáu nòng rộng 94 mm chứ không phải một nòng 19 mm' for b in LAP_DUOC['dau']}
# tên món -> (hàm, điểm gắn, chỗ đặt, thu đều)
XKH=X0+4.95-2.86*.9
MON={'nong_vua':(lambda B:cum_nong(B,'vua'),'Mount_Barrel'),'nong_ngan':(lambda B:cum_nong(B,'ngan'),'Mount_Barrel'),'nong_dai':(lambda B:cum_nong(B,'dai'),'Mount_Barrel'),
     'dau_chum':(dau_chum,'Mount_Muzzle'),'dau_lo':(dau_lo,'Mount_Muzzle'),'dau_khe':(dau_khe,'Mount_Muzzle',(XKH,0,0),.9),
     'tay_khung':(tay_khung,'Mount_Handle',KH),'tay_doi':(tay_doi,'Mount_Handle',DO,(.92,1,1)),'tay_long':(tay_long,'Mount_Handle'),
     'dan_hop':(dan_hop,'Mount_Ammo',HO,(1,1,1.08)),'dan_trong':(dan_trong,'Mount_Ammo',TR,(.855,.9,.9)),'day_hop':(day_hop,'Mount_Feed'),'day_nap':(day_nap,'Mount_Feed'),
     'pin_hop':(pin_hop,'Mount_Power',PI),'pin_balo':(pin_balo,'Mount_Power',BL),'kinh_vong':(kinh_vong,'Mount_Optic',(1.3,0,Z_RAY+.02),.33)}
def _b(loai,m):
    """Bộ dựng của một món: gốc ở điểm gắn của nó."""
    p=DIEM[m[1]];return loai(p[0] if isinstance(p[0],(tuple,list)) else p,*m[2:])
PK={}
for _t,_m in MON.items(): PK.setdefault(_t.split('_',1)[0],{})[_t.split('_',1)[1]]=lambda m=_m:m[0](_b(Nhe,m))
NET={t:(lambda m=m:m[0](_b(Net,m))) for t,m in MON.items() if t not in('day_hop','kinh_vong')}                       # dây đạn, kính vòng, đế ray: công cụ tự in từ bản nhẹ
NET.update(than_may=lambda:than_may(Net()),mo_to=lambda:mo_to(Net()),truc_quay=lambda:truc_quay(Net()))
def than_sung(co):
    B=Nhe();bo('than_may');than_may(B);bo('mo_to');mo_to(B);bo('truc_quay');truc_quay(B)
    if 'kinh' in co or not co: bo('de_ray');de_ray(B);khop.ray(.92,1.68,Z_RAY,S,chim=.03)               # thân trần cũng dựng để kiem_khop.py kiểm mặt ray
CAU_HINH={'mac_dinh':[],
          'tay_doi':['nong_dai','dau_khe','tay_doi','kinh_vong'],
          'ba_lo':['nong_ngan','dau_lo','tay_long','dan_trong','day_nap','pin_balo'],
          'nong_ngan':['nong_ngan','dau_chum']}
THAO=dict(truc_quay=(.8,0,0),mo_to=(-1.6,-1.6,-.5),de_ray=(0,0,.5),nong=(2.2,0,0),dau=(3.6,0,0),tay=(-.6,0,1.3),dan=(1.2,2.0,-2.6),day=(.9,2.0,1.1),pin=(-1.4,-.4,-2.3),kinh=(0,0,1.2))
MO={'truc_quay':dict(lui=0,xoay=30),'nong':dict(lui=0,xoay=30),'dau':dict(lui=0,xoay=30),'dan':(.6,1.6,-1.7),'day':(.6,1.6,.6)}      # cả cụm nòng quay quanh trục, hộp đạn và dây đạn tháo ra
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(2,0,0),a=(4.0,0,0),b=(0,0,0),pa=(696.4,390.7),pb=(511.8,349.2),luoi=(-.4,4.4,-1.6,1.4),den=((3.0,0,0),14.0))
_M=X0+NONG['vua'][0]
_P={'nong_vua':((_M,0,0),(1078.3,301)),'nong_ngan':((X0+NONG['ngan'][0],0,0),(981,368.7)),'nong_dai':((X0+NONG['dai'][0],0,0),(992,462.3)),
    'dau_chum':((X0+2.15,0,0),(1179.2,328.9)),'dau_lo':((X0+2.15+2.89,0,0),(1266.1,435.2)),'dau_khe':((X0+4.95,0,0),(1212.9,517)),
    'tay_khung':((KH[0],-.19,KH[2]),(243.3,209.3)),'tay_doi':((DO[0],-.91,DO[2]),(185.9,328.7)),'tay_long':((.8,0,0),(135,406)),'kinh_vong':((1.3+.42*.33,0,Z_RAY+.02+1.27*.33),(757.6,159.7)),
    'dan_hop':(HO,(308.5,646.8)),'dan_trong':(TR,(548.2,648.7)),'day_hop':((XD,.8,.7),(234.5,568.5)),'pin_hop':(PI,(736,625.4)),'pin_balo':(BL,(901.2,671.5))}
BAY=_P
# Mốc kiểm góc máy: tám lỗ trên mặt bích nằm đều trên một vòng tròn vuông góc trục nòng (ràng buộc hình học, không cần số đo thật), cùng miệng trục và tâm nắp đuôi.
MOC=[((4.0,0,0),(695.9,390.7),'miệng trục quay'),((0,0,0),(511.8,349.2),'tâm nắp đuôi')]+[((3.25,*cuc(g,.47)),(485+u/7,315+v/7),f'lỗ mặt bích {g} độ')
     for g,(u,v) in zip((0,45,90,135,180,225,270,315),((1260,305),(1342,330),(1372,437),(1340,592),(1255,677),(1168,655),(1137,540),(1173,398)))]
TEN_CHO=dict(nong='Cụm nòng',dau='Đầu nòng',tay='Tay nắm',dan='Hộp và trống đạn',day='Cửa nạp',pin='Nguồn điện',kinh='Kính ngắm')
TEN_MON=dict(nong_vua='Sáu nòng, bản vừa',nong_ngan='Sáu nòng, bản ngắn',nong_dai='Sáu nòng, bản dài',dau_chum='Đầu sáu chấu (chỉ nòng ngắn)',dau_lo='Đầu ống đục lỗ',dau_khe='Đầu ống xẻ khe',
             tay_khung='Tay nắm khung trên lưng',tay_doi='Đôi tay cầm phía sau',tay_long='Khung lồng, tay cầm sau',dan_hop='Hộp đạn',dan_trong='Trống đạn (đi với ba lô pin)',day_hop='Dây đạn từ hộp',day_nap='Nắp che cửa nạp',
             pin_hop='Hộp pin',pin_balo='Ba lô pin',kinh_vong='Kính vòng (chỉ với đôi tay cầm)')
TEN_CAU_HINH=dict(tay_doi='Đôi tay cầm, nòng dài',ba_lo='Khung lồng, trống đạn, ba lô pin',nong_ngan='Nòng ngắn, đầu sáu chấu')

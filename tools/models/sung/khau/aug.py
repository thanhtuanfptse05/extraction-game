"""Khẩu số 13: súng trường bullpup vỏ nhựa ô-liu (tên làm việc AUG; tên trong game đặt sau).
Ảnh mẫu do chủ dự án đưa ngày 25/12/2026 (13-aug.png, 1344 x 756). Mọi số đo đọc từ ảnh này bằng cách đưa từng điểm ảnh về
tọa độ súng (do/may_anh.py) trên đúng mặt phẳng y của mép đó. Bản dựng lần 2: bản đầu chỉ khớp bóng dáng, mặt cắt sai hẳn.
Bề dày đọc được từ các mặt nhìn về phía trước (đầu báng rời, mặt trước móc báng, lỗ tay cầm): gờ hông 0,26; thân dưới 0,155; tay cầm 0,13.
x = 0 gần đuôi báng, z = 0 là trục nòng. Dài cả khẩu với nòng đang lắp trong ảnh: 7,9 (790 mm).
Mặt cắt thân là "mái nhà": đỉnh hẹp, hai mái dốc rộng, gờ hông, rồi thân dưới thụt vào. Vỏ ô-liu và khối nhôm trước dùng chung mặt cắt này.
Chất: R_oliu nhựa ô-liu, R_than nhôm thân máy, R_nong thép nòng, P thép sáng, N nhựa đen, R_vo và R_dau đạn, R_trong và R_gan nhựa trong, R_ray dải ray, D đen.
Bộ phận gốc: vo, than_may, khoa_nong, tay_keo, co, chot_an, nut_bang.
Phụ kiện: pk_nong_chuan (nòng đang lắp trong ảnh), pk_nong_dai, pk_nong_vua, pk_nong_ngan; pk_bang_oliu, pk_bang_luoi, pk_bang_ma;
  pk_dan_trong, pk_dan_trong_day, pk_dan_den; pk_kinh_lien. Kính và đầu nòng khác lấy ở phu_kien_chung.py; lắp đầu nòng thì bỏ chụp lửa.
Không làm: tay cầm dưới nòng (chủ dự án bỏ 25/12/2026), chữ và ký hiệu trên thân.

LỖI ĐÃ BIẾT:
- Đầu ngắm nhỏ trên ba nòng rời: ảnh mẫu vẽ nó ở chỗ mà khi lắp sẽ đâm vào đế dốc của thân, còn nòng đang lắp thì không có.
  Ở đây dời nó tới trước 0,15 để lắp được; nòng chuẩn không có, đúng như ảnh.
- Báng rời trong ảnh mẫu vẽ nhỏ bằng khoảng 0,82 lần báng trên thân. Ở đây lấy cỡ của báng trên thân.
- Băng đạn thu ngang còn 0,93 so với số đo để lọt giếng của báng. Đạn xếp một hàng như ảnh vẽ (súng thật xếp so le hai hàng).
- Hai băng trong ở ảnh mẫu dài gần bằng nhau, chỉ khác số viên nhìn thấy; ở đây cùng một vỏ, 9 và 11 viên.
- Lỗ ở đầu báng rời hở hơn ảnh mẫu (ảnh vẽ lỗ chữ thập tối) vì khóa nòng phải chạy qua được.
- Mặt dưới mái vỏ sáng hơn ảnh mẫu khoảng 25/255.
- Cửa thoát vỏ bên trái, tay kéo bên trái: ảnh mẫu không cho thấy, dựng theo suy đoán."""
from kit import *
from kit import _xong
import math
import phu_kien_chung as K_

VAT_LIEU_RIENG={'R_oliu':dict(ten='Olive Drab Polymer',kieu='nhua',mau='626054'),
                'R_than':dict(ten='Black Anodized Receiver',kieu='thep',mau='696A67'),
                'R_ray':dict(ten='Black Anodized Rail',kieu='thep',mau='46494A'),
                'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='61625E'),
                'R_trong':dict(ten='Smoke Clear Polymer',kieu='trong',mau='50514C',mo=.36),
                'R_vo':dict(ten='Brass Case',kieu='thep',mau='CDAE66'),'R_dau':dict(ten='Copper Bullet',kieu='thep',mau='B8703A'),
                'R_gan':dict(ten='Smoke Clear Rib',kieu='trong',mau='7C7D76',mo=.62)}
O,H,T,R='R_oliu','R_than','R_nong','R_ray'

# ---------------- phép dựng riêng của khẩu ----------------
def cat(*nua):
    """Mặt cắt đối xứng từ nửa phải [(nửa dày, cao)] kể từ đỉnh xuống đáy."""
    return [(-nua[0][0],nua[0][1])]+[(w,z) for w,z in nua]+[(-w,z) for w,z in nua[:0:-1]]
MAI=((.065,.14),(.26,-.06))                                    # mái dốc của báng: đỉnh và gờ hông (nửa dày, cao)
MAI_TRUOC=((.13,.155),(.25,-.075))                              # mái dốc của khối nhôm trước
def tren_mai(p,n1,n2,m,mai=MAI,ben=-1):
    """Khối lăng trụ nằm trên mái dốc: p = [(x, t)], t = 0 ở đỉnh mái, 1 ở gờ hông; dày từ n1 tới n2 theo pháp tuyến mái."""
    (w0,z0),(w1,z1)=mai;L=math.hypot(w1-w0,z1-z0);ny,nz=(z0-z1)/L,(w1-w0)/L
    bm=bmesh.new();V=[[bm.verts.new((x,ben*(w0+(w1-w0)*t+ny*n),z0+(z1-z0)*t+nz*n)) for x,t in p] for n in(n1,n2)]
    bm.faces.new(V[0]);bm.faces.new(V[1][::-1]);k=len(p)
    for i in range(k): bm.faces.new((V[0][i],V[1][i],V[1][(i+1)%k],V[0][(i+1)%k]))
    return _xong(bm,m)
def tam2(p,day,m,y=0,vat=.02):
    """Tấm như tam() nhưng chỉ vát viền hai má, không vát cạnh ngang: ít tam giác hơn cho đường viền nhiều điểm."""
    n=len(p);s=1 if sum(p[i][0]*p[(i+1)%n][1]-p[(i+1)%n][0]*p[i][1] for i in range(n))>0 else -1;q=[]
    for i in range(n):
        (ax,az),(bx,bz),(cx,cz)=p[i-1],p[i],p[(i+1)%n];u=Vector((bx-ax,bz-az)).normalized();v=Vector((cx-bx,cz-bz)).normalized()
        a,b=Vector((-u.y,u.x)),Vector((-v.y,v.x));k=(a+b)/max(.5,1+a.dot(b));q.append((bx+s*k.x*vat,bz+s*k.y*vat))
    bm=bmesh.new();R=[[bm.verts.new((x,y+w,z)) for x,z in l] for w,l in((-day/2,q),(-day/2+vat,p),(day/2-vat,p),(day/2,q))]
    bm.faces.new(R[0]);bm.faces.new(R[-1][::-1])
    for a,b in zip(R,R[1:]):
        for i in range(n): bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
    return _xong(bm,m)
def _vat_goc(o,x):
    """Góc dưới của mép x chéo về trước, theo đường gioăng đen trên ảnh."""
    for v in o.data.vertices:
        if abs(v.co.x-x)<.03: v.co.x+=max(0,-.075-v.co.z)*.9
def nd(bang,v):
    """Nội suy thẳng trong bảng [(v, giá trị)] xếp giảm dần theo v."""
    for (a,p),(b,q) in zip(bang,bang[1:]):
        if a>=v>=b: return p+(q-p)*(a-v)/(a-b)
    return bang[0][1] if v>bang[0][0] else bang[-1][1]

# ---------------- vỏ trước: mái, khung dưới liền tay cầm và vòng cò ----------------
def vo():
    bo('vo')
    s=lambda w,z:cat((w,z),(.26,-.06),(.26,-.15),(.16,-.21))
    than([(2.13,s(.065,.142)),(2.32,s(.14,.195)),(3.335,s(.14,.195))],O);_vat_goc(bo_nay()[-1],3.335)
    o=moi(tam,[(2.13,-.17),(2.13,-.41),(2.3,-.405),(2.58,-.36),(2.71,-.35),(2.82,-.39),(2.875,-.47),(2.86,-.57),(2.72,-.74),(2.65,-.88),(2.59,-1.05),(2.55,-1.3),(2.59,-1.36),
        (3.07,-1.415),(3.2,-1.4),(3.34,-1.31),(3.52,-1.13),(3.97,-.6),(4.12,-.45),(4.28,-.365),(4.44,-.335),(4.6,-.325),(4.58,-.19),(3.42,-.19),(3.34,-.17)],.27,O,0,.035)
    khoet(o,moi(tam,[(3.14,-.65),(2.86,-1.15),(2.88,-1.22),(2.95,-1.265),(3.2,-1.27),(3.33,-1.215),(3.9,-.55),(3.925,-.48),(3.89,-.4),(3.82,-.355),(3.3,-.35),(3.29,-.64)],.5,O,0,0))

def nut_co():
    bo('co');tam([(3.27,-.3),(3.53,-.3),(3.5,-.4),(3.5,-.5),(3.52,-.61),(3.49,-.635),(3.4,-.62),(3.33,-.64),(3.27,-.6)],.11,'N',0,.02)
    bo('chot_an');hop(3.115,-.31,.11,.1,.36,O,0,.014)                                       # nút an toàn ngang
    bo('nut_bang');tam([(2.14,-.165),(2.32,-.165),(2.32,-.27),(2.18,-.27),(2.14,-.225)],.42,'N',0,.012)

# ---------------- thân nhôm: dải ray, khối trước, đế dốc có khoen ----------------
def than_may():
    bo('than_may')
    r=lambda z:cat((.142,z),(.142,.1))
    than([(2.16,r(.18)),(2.28,r(.275)),(4.56,r(.275)),(4.93,cat((.125,.1),(.125,.06)))],R)       # dải đen dưới ray chạy suốt, đầu trước dốc xuống
    f=lambda z,g=0,k=1:cat((.13*k-g,z-g+.02),(.13*k-g,.155-g),(.25*k-g,-.075),(.205*k-g,-.2+g),(.15*k,-.215+g))
    o=moi(than,[(3.345,f(.16)),(4.6,f(.16)),(4.88,f(.115,0,.86))],H);_vat_goc(o,3.345)
    for x1,x2 in((3.89,4.265),(4.31,4.69)):
        for b in(-1,1):
            khoet(o,moi(tren_mai,[(x1,.2),(x2-.03,.2),(x2,.28),(x2-.02,.46),(x1+.02,.46),(x1-.02,.34)],-.05,.06,H,MAI_TRUOC,b))   # khe thông gió khoét thật
    q=moi(than,[(3.325,f(.17,-.014)),(3.35,f(.17,-.014))],'D');_vat_goc(q,3.3375)                # gioăng đen giữa vỏ và khối nhôm
    than([(4.865,f(.12,-.01,.86)),(4.885,f(.12,-.01,.86))],'D');than([(4.88,f(.11,-.004,.86)),(4.91,f(.1,-.004,.84))],H)   # gioăng và mép trước
    tam([(4.57,-.2),(4.62,-.31),(4.86,-.32),(4.89,-.2)],.28,R,0,.02)                           # cằm dưới khối trước
    for i in range(20): hop(2.34+i*.1055,.295,.06,.05,.28,R,0,0)                             # răng ray
    tam([(4.48,.25),(4.48,.32),(4.57,.32),(4.95,.15),(5.02,.115),(5.02,.06),(4.9,.07)],.2,R,0,.014)
    q=[(4.67,0,.25),(4.7,0,.345),(4.87,0,.265),(4.85,0,.17)]
    for a,b in zip(q,q[1:]): tru(a,b,.02,R,6)                                                 # khoen dây đeo
    for b in(-1,1): tru((4.63,b*.13,.175),(4.63,b*.143,.175),.014,'D',6)

def khoa_nong():
    bo('khoa_nong');s=lambda k:cat((.05*k,.055*k),(.13*k,-.026),(.13*k,-.135))
    than([(1.27,s(1)),(2.1,s(1))],'R_nong')                                                    # bệ khóa nòng, mặt dốc song song cửa thoát vỏ
    bo('tay_keo');hop(4.45,.03,.09,.07,.12,'N',.26,.012);tru((4.45,.3,.03),(4.45,.4,.03),.045,'N',8)       # tay kéo bên trái

# ---------------- đuôi báng ----------------
SAU=[(.14,.1),(.1,.01),(.04,-.05),(-.06,-.09),(-.15,-.095),(-.22,-.092),(-.44,-.035),(-.84,.06),(-1.1,.125),(-1.16,.17),(-1.2,.25)]   # đường lưng đế báng: (cao, x)
def _ep_sau(ds,x0=0.):
    """Ép đầu sau của khối theo đường lưng, hết ảnh hưởng ở x = 0,45."""
    for o in ds:
        for v in o.data.vertices: v.co.x+=nd(SAU,v.co.z)*max(0,min(1,1-(v.co.x-x0)/.45))
def _bang(m,cua=True,dem=True,ma=True):
    s=lambda d=0:cat((.065-d*.3,.14-d),(.26-d,-.06),(.26-d,-.15),(.16,-.21))
    s0=lambda d=0:cat((.065-d*.3,.14-d),(.2-d,-.05),(.2-d,-.15),(.157,-.21))                  # gờ hông mờ dần về đuôi
    n0=len(bo_nay());o=moi(than,[(.05,s0()),(.32,s()),(2.13,s())],m);_ep_sau([o])
    khoet(o,moi(than,[(.62,cat((.054,.068),(.138,-.022),(.138,-.145)))]+[(2.2,cat((.054,.068),(.138,-.022),(.138,-.145)))],'D'),moi(hop,2.05,-.2,.4,.4,.11,'D',0,0))   # đường chạy khóa nòng
    if cua: khoet(o,moi(tren_mai,[(1.33,.2),(2.03,.2),(2.03,.66),(1.99,.72),(1.33,.72)],-.09,.05,'D'))    # cửa thoát vỏ
    if ma: khoet(o,*[moi(tren_mai,[(.36,.2),(1.12,.2),(1.16,.32),(1.04,.86),(.36,.86)],-.013,.05,m,MAI,b) for b in(-1,1)])   # mảng lõm áp má
    d=moi(tam2,[(-.06,-.17),(0.0,-.44),(.1,-.86),(.17,-1.12),(.25,-1.2),(.62,-1.215),(.65,-1.17),(.55,-1.05),(.57,-.98),(.65,-.92),(.88,-.75),(1.03,-.65),(1.24,-.575),(1.32,-.62),(1.36,-.69),(2.0,-.585),(2.09,-.54),(2.13,-.43),(2.13,-.17)],.31,m,0,.03)
    khoet(d,moi(hop,1.735,-.5,.66,.62,.23,'D',0,0),moi(hop,2.05,-.32,.3,.3,.11,'D',0,0))          # giếng băng đạn; khe dọc ở đầu báng
    tam([(1.0,-.57),(1.01,-.75),(1.09,-.8),(1.27,-.71),(1.27,-.57)],.13,'N',0,0)              # khóa dây đeo dưới báng
    for b in(-1,1):
        tru((.2,b*.15,-.43),(.2,b*.178,-.43),.042,'S',6);tru((1.25,b*.14,-.52),(1.25,b*.162,-.52),.028,'D',6)
        tru((.3,b*.1,-1.12),(.3,b*.128,-1.12),.022,'D',5)
        tren_mai([(.115,.32),(.14,.26),(.165,.32),(.165,.42),(.14,.48),(.115,.42)],-.05,-.006,'D',MAI,b)
    if dem:                                                                                   # đế cao su mỏng
        q=moi(than,[(0,s0(.004)),(.062,s0(-.004))],'N');_ep_sau([q])
        tam([(z_x,z) for z,z_x in SAU[5:]]+[(.31,-1.205),(.21,-1.12),(.14,-.86),(.03,-.44),(-.03,-.15)],.322,'N',0,0)
    for o in bo_nay()[n0:]: _thuon(o)
def _thuon(o):
    """Thân dưới của báng mỏng dần xuống mũi."""
    for v in o.data.vertices: v.co.y*=1-.22*max(0,min(1,(-.6-v.co.z)/.6))
def bang_oliu(): bo('pk_bang_oliu');_bang(O)
def bang_luoi():
    """Báng nhựa đen kín, đuôi dày có lưới chữ X khoét hai bên."""
    bo('pk_bang_luoi');_bang('N',False,False)
    s=cat((.065,.14),(.2,-.05),(.2,-.15),(.157,-.21))
    q=moi(than,[(-.21,s),(.03,s)],'N');_ep_sau([q],.0)
    lui=lambda z,d:(nd(SAU,z)+d,z);cz=[-.15,-1.1,-1.2]
    o=moi(tam,[lui(z,-.22) for z in cz]+[(.27,-1.215)]+[lui(z,.03) for z in cz[-2::-1]],.33,'N',0,0)
    zs=[-.2-.18*i for i in range(6)];x1,x2=-.17,-.025;tp=lambda e:[lui(zs[0],x1-e),lui(zs[-1],x1-e),lui(zs[-1],x2+e),lui(zs[0],x2+e)]
    for b in(-1,1):
        khoet(o,moi(tam,tp(0),.09,'D',b*.165,0));tam(tp(.004),.01,'D',b*.122,0)
        for k in(0,1): dai([lui(z,(x1,x2)[(i+k)%2]) for i,z in enumerate(zs)],.03,.035,'N',b*(.143+.002*k))
    for o in bo_nay(): _thuon(o) if o.data.vertices[0].co.x<-.03 and min(v.co.x for v in o.data.vertices)<-.11 else None
def bang_ma():
    """Báng ô-liu có tấm áp má đen trùm mái, nâng hạ bằng núm hai bên."""
    bo('pk_bang_ma');_bang(O,ma=False)
    s=lambda z:cat((.085,.25),(.3,.03),(.3,z),(.262,z-.02))
    than([(.44,s(-.16)),(1.14,s(-.16)),(1.36,s(-.05)),(1.6,s(-.01))],'N')
    for b in(-1,1):
        tam([(.44,-.1),(1.16,-.1),(1.0,-.55),(.93,-.62),(.72,-.62),(.64,-.55)],.145,'N',b*.23,0);hop(.83,-.35,.05,.4,.01,'D',b*.301,0,0)
        tru((.83,b*.29,-.36),(.83,b*.345,-.36),.065,'S',6)

# ---------------- nòng thay nhanh ----------------
NONG=dict(chuan=7.9,dai=8.44,vua=7.22,ngan=6.59)                # x của miệng nòng, đo từ vai cổ nòng (5,49) tới miệng trên ảnh mẫu
def nong(l,loe=True):
    """Phần sau giống nhau: chuôi, cổ nòng, ống trích khí dưới nòng, tai bản lề. Khác nhau ở chiều dài ống nòng."""
    bo('pk_nong_'+l);xm=NONG[l];x0=xm-.69
    tien([(4.52,.09),(4.67,.09),(4.672,.114),(4.9,.114),(4.902,.124),(5.48,.124),(5.495,.1),(5.7,.1),(5.702,.09),(x0+.01,.09)],T,10)
    tien([(4.78,.086),(5.32,.088)],T,8,z=-.15)
    tien([(5.32,.07),(5.34,.07),(5.345,.084),(5.43,.084)],'P',6,z=-.15)
    tien([(5.43,.066),(5.475,.06)],'S',6,z=-.15)
    tru((5.47,0,-.15),(5.51,0,-.15),.032,'S',5)
    tam([(4.8,-.2),(4.8,-.35),(4.93,-.375),(5.03,-.33),(5.04,-.2)],.14,R,0,0)              # tai bản lề
    for b in(-1,1): tru((4.93,b*.06,-.29),(4.93,b*.074,-.29),.026,'D',4)
    if l!='chuan':
        tam([(5.05,.1),(5.05,.17),(5.02,.185),(5.02,.225),(5.24,.225),(5.24,.185),(5.21,.1)],.13,R,0,0);hop(5.13,.235,.2,.035,.045,R,0,0)   # đầu ngắm nhỏ, sống ngắm ở giữa
    if l=='dai': tien([(7.45,.115),(7.55,.115)],T,6);tam([(7.46,-.08),(7.43,-.23),(7.55,-.23),(7.54,-.08)],.07,T,0,0)   # đai và tai của nòng dài
    if loe:                                                                                   # chụp lửa sáu khe khoét thật
        tien([(x0,.1),(x0+.012,.118),(x0+.16,.118),(x0+.165,.098),(x0+.2,.098)],T,8)
        o=moi(tien,[(x0+.2,.112),(xm-.1,.106),(xm-.09,.12),(xm-.012,.12),(xm,.108)],T,10);dao=[]
        for a in(0,60,-60):
            d=moi(hop,xm-.265,0,.29,.045,.5,T,0,0);d.data.transform(Matrix.Rotation(math.radians(a+28),4,'X'));dao.append(d)
        khoet(o,*dao);tien([(x0+.22,.074),(xm-.11,.074)],'D',6);tien([(xm-.002,.068),(xm+.003,.068)],'D',7)
    else: tien([(x0+.005,.05),(x0+.015,.05)],'D',8)

# ---------------- băng đạn ----------------
DX,DZ,KX=1.43,-.17,.93                                        # góc trên sau của băng trên súng; hệ số thu ngang
B_SAU=[(0,0),(-.04,-.65),(-.0,-1.03),(.08,-1.46),(.1,-1.55)];B_TR=[(.64,-.09),(.6,-.6),(.645,-.94),(.75,-1.38),(.77,-1.46)]
def _o(q): return (DX+q[0]*KX,DZ+q[1])
def _tai(z,mep):
    for (x1,z1),(x2,z2) in zip(mep,mep[1:]):
        if z1>=z>=z2: return x1+(x2-x1)*(z1-z)/(z1-z2)
    return mep[-1][0]
def _dan(ten,nhua,gan,vien,den=False):
    """Vỏ cong theo hai mép đo trên ảnh; gân ngang và gân dọc nổi ở nửa dưới; đế đen."""
    bo(ten);tam([_o(q) for q in B_SAU]+[_o(q) for q in B_TR[::-1]],.2,nhua,0,.022)
    doc=[-.68,-.85,-1.02,-1.18,-1.34,-1.49]
    for z in doc:                                                                             # gân ngang vòng quanh
        a,b=_tai(z,B_SAU)-.012,_tai(z+.05,B_TR)+.012;q=[_o(q) for q in((a,z-.012),(a,z+.012),(b,z+.072),(b,z+.048))]
        if den: tam(q,.218,gan,0,0)
        else: tam(q,.024,gan,-.099,0);tam(q,.024,gan,.099,0)                                    # nhựa trong: gân nằm riêng hai má để nhìn thấy đạn
    for t in((.3,.72) if den else (.05,.28,.5,.72)):                                          # gân dọc hai má
        for b in(-1,1):
            p=[(_tai(z,B_SAU)*(1-t)+_tai(z,B_TR)*t,z+.06*t) for z in(-.68,-1.02,-1.49)];dai([_o(q) for q in p],.02,.012,gan,b*.1025)
    tam([_o(q) for q in((.075,-1.5),(.785,-1.42),(.81,-1.5),(.74,-1.545),(.13,-1.625),(.085,-1.585))],.24,'N',0,0)
    a,b=_o((.03,.03)),_o((.42,-.015))
    if den: tam([_o(q) for q in((.03,-.01),(.04,.04),(.42,.0),(.42,-.06))],.1,'N',0,.008)
    else:
        for i in range(vien):                                                                 # đạn xếp so le, nhìn xuyên vỏ
            z=-.2-i*.082;x0=_tai(z,B_SAU)+.055;y=-.01;p=lambda t:(_o((x0+t,z-t*.05))[0],y,_o((x0+t,z-t*.05))[1])
            tru(p(0),p(.34),.044,'R_vo',5);tru(p(.34),p(.52),.034,'R_dau',4,.008)
        tru((a[0],0,a[1]-.02),(b[0],0,b[1]-.03),.045,'R_vo',6);tru((b[0],0,b[1]-.03),(b[0]+.17,0,b[1]-.055),.036,'R_dau',6,.008)   # viên trên cùng
        for y in(-.08,.08): tam([_o(q) for q in((.02,-.03),(.03,.04),(.38,-.0),(.4,-.08))],.025,gan,y,0)                  # hai mép miệng băng
def dan_trong(): _dan('pk_dan_trong','R_trong','R_gan',9)
def dan_trong_day(): _dan('pk_dan_trong_day','R_trong','R_gan',11)
def dan_den(): _dan('pk_dan_den','N','N',0,True)

# ---------------- kính liền quai ----------------
KX0,KZ0=2.75,.315                                             # gốc: mép dưới sau của đế, đặt trên mặt ray
def kinh_lien():
    bo('pk_kinh_lien');P=lambda L:[(KX0+x,KZ0+z) for x,z in L];Z=KZ0+.555
    than([(KX0-.02,cat((.09,KZ0+.105),(.1,KZ0+.09),(.1,KZ0-.0))),(KX0+1.24,cat((.09,KZ0+.105),(.1,KZ0+.09),(.1,KZ0-.0)))],R)
    for x in(.035,.77):                                                                       # hai má kẹp ray
        for b in(-1,1):
            tam(P([(x,.035),(x,-.11),(x+.245,-.11),(x+.245,.035)]),.05,R,b*.15,0);tru((KX0+x+.12,b*.17,KZ0-.045),(KX0+x+.12,b*.183,KZ0-.045),.032,'S',6);tru((KX0+x+.12,b*.18,KZ0-.045),(KX0+x+.12,b*.187,KZ0-.045),.018,'D',5)
    tam(P([(-.32,.47),(-.2,.36),(-.09,.23),(-.03,.13),(-.02,.06),(.09,.06),(.08,.13),(.03,.24),(-.05,.37),(-.12,.48)]),.17,R,0,0)   # càng sau cong
    tam(P([(.6,.48),(.7,.4),(.86,.27),(1.08,.08),(1.3,.03),(1.3,.075),(1.17,.13),(1.0,.27),(.86,.42),(.84,.5)]),.17,R,0,0)            # càng trước dốc
    o=moi(tien,[(KX0+x,r) for x,r in((-1.02,.152),(-1.0,.17),(-.95,.17),(-.935,.152),(-.4,.152),(-.24,.122),(.79,.122),(.81,.112))],R,10,Z)
    khoet(o,moi(tien,[(KX0+.68,.088),(KX0+.9,.088)],'D',10,Z),moi(tien,[(KX0-1.06,.12),(KX0-.93,.12)],'D',10,Z))
    tien([(KX0+.69,.087),(KX0+.7,.087)],'K',8,Z);tien([(KX0-.95,.119),(KX0-.94,.119)],'K',8,Z)
    tru((KX0+.28,0,Z+.1),(KX0+.28,0,Z+.17),.07,R,8);tru((KX0+.28,0,Z-.1),(KX0+.28,0,Z-.17),.065,R,6)
    tru((KX0+.28,-.1,Z),(KX0+.28,-.165,Z),.085,R,8);tru((KX0+.28,-.16,Z),(KX0+.28,-.21,Z),.07,R,8)
    tam([(KX0+.62,Z+.1),(KX0+.64,Z+.155),(KX0+.76,Z+.155),(KX0+.78,Z+.1)],.07,R,0,0)
    q=[(KX0+1.03,0,KZ0+.22),(KX0+1.07,0,KZ0+.3),(KX0+1.24,0,KZ0+.18),(KX0+1.2,0,KZ0+.1)]
    for a,b in zip(q,q[1:]): tru(a,b,.02,R,6)

# ---------------- ghép ----------------
PK=dict(nong={l:(lambda l=l:nong(l)) for l in NONG},bang=dict(oliu=bang_oliu,luoi=bang_luoi,ma=bang_ma),dan=dict(trong=dan_trong,trong_day=dan_trong_day,den=dan_den),kinh=dict(lien=kinh_lien))
GAN={'kinh':(3.38,0,.32),'dau':(NONG['chuan']-.69,0,0,.09)}     # đầu nòng dùng chung thay chụp lửa, nên miệng nòng tính ở chỗ chụp lửa bắt đầu
CHUNG_DAU=('giam_thanh','chup_lua','ham_giat')
def dung(ds):
    vo();nut_co();than_may();khoa_nong()
    if not any(p.startswith('nong_') for p in ds) or len([p for p in ds if p.startswith('nong_')])>1: ds=['nong_chuan']+list(ds)      # ảnh mẫu bày rời: thân vẫn lắp nòng chuẩn và báng ô-liu
    if len([p for p in ds if p.startswith('bang_')])!=1: ds=['bang_oliu']+list(ds)
    dau=next((p[4:] for p in ds if p.startswith('dau_')),None)
    for p in ds:
        n,l=p.split('_',1);ten=f'pk_{p}'
        if p.endswith('_roi'):                                                                # bản bày rời của món đang lắp
            cu=PARTS.pop(ten[:-4],None);PK[n][l[:-4]]();PARTS[ten]=PARTS.pop(ten[:-4])
            if cu: PARTS[ten[:-4]]=cu
        elif n=='nong': nong(l,dau is None)
        elif l in PK.get(n,{}): PK[n][l]()
        elif n=='dau': x=next(NONG[q[5:]] for q in ds if q.startswith('nong_'));bo(ten);K_.lap(l,(x-.69,0,0,.09))
        else: bo(ten);K_.lap(l,GAN['kinh'])
TEN_KHAU='Khẩu 13: súng trường bullpup vỏ ô-liu (AUG)'
DAI=7.9
CAU_HINH={'mac_dinh':['nong_chuan','bang_oliu','dan_trong'],
          'kinh_lien':['nong_dai','bang_ma','dan_trong_day','kinh_lien'],
          'ngan':['nong_ngan','bang_luoi','dan_den'],
          'vua':['nong_vua','bang_oliu','dan_den'],
          'chung':['nong_vua','bang_oliu','dan_trong_day','kinh_holo','dau_giam_thanh']}
THAO=dict(nong=(1.5,0,0),bang=(-1.3,0,0),dan=(-1.3,0,-1.2),kinh=(0,0,.9),khoa_nong=(-.35,0,.62),tay_keo=(0,0,.62),co=(.0,0,-1.35),chot_an=(-.1,-.5,-.1),nut_bang=(-.15,-.5,-.15),dau=(2.3,0,0),than_may=(.35,0,.45))
MO=dict(khoa_nong=(-.6,0,0),tay_keo=(-.6,0,0),dan=(0,0,-1.1),co=(-.05,0,0))
# Máy ảnh của ảnh mẫu: lệch 38 độ, chúc 17,8 độ, gần như chiếu song song. Mốc a: tâm miệng nòng, b: trục nòng ở đuôi báng.
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17.8,xa=100.0,nhin=(3.9,0,0),a=(7.9,0,0),b=(0,0,0),pa=(990,454.3),pb=(372,306.6),luoi=(0,8,-1.6,.6),den=((3.9,0,0),9.5),vung_than=(345,285,1000,500))
_g=(DX,-.105,DZ);_b=(1.9,-.26,-.06)
BAY={'nong_dai_roi':((8.44,0,0),(1221,228.5)),'nong_vua_roi':((7.22,0,0),(1079.5,287.5)),'nong_ngan_roi':((6.59,0,0),(988,351)),
     'bang_oliu_roi':((2.13,-.26,-.06),(317,174)),'bang_luoi_roi':((2.13,-.26,-.06),(244,292)),'bang_ma_roi':((2.13,-.26,-.06),(185,427)),
     'dan_trong':(_g,(230,489.5)),'dan_trong_day':(_g,(344.5,519.5)),'dan_den':(_g,(462,549)),'kinh_lien':((KX0,-.1,KZ0),(443,168))}

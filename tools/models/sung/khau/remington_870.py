"""Khẩu số 9: shotgun bơm tay, dáng dài truyền thống (tên làm việc Remington 870; tên trong game đặt sau).
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/09-remington-870.png), từng đường bao đọc trên ảnh phóng 8 lần
rồi đưa về tọa độ súng qua máy ảnh ANH_MAU. Cỡ theo súng thật cùng loại: đuôi thân máy tới miệng nòng 605 mm, nòng ngoài 24 mm.
x = 0 ở đuôi khớp báng, miệng nòng x = 6,05; z = 0 trục nòng; trục ống đạn z = -0,25. Mép trước của mọi báng nằm ở đường ráp x = 0,42.
Chất: S thép, P thép sáng (khóa nòng), N nhựa, C đồng (đầu ruồi), D đen, R_go gỗ của ảnh mẫu.
Bộ phận gốc: than_may, cum_co, nong (cả đầu ruồi và vòng ôm ống đạn), ong_dan, ong_truoc (đai khía, ống, vòng kẹp nòng, nắp), thanh_truot, khoa_nong.
Phụ kiện: pk_bang_{go,nhua,gap,tay_cam}, pk_op_{go,mlok,ray}, pk_ong_noi_dai (thay ong_truoc), pk_kinh_ray, pk_dau_rang_cua.
Kính và đầu nòng dùng chung lấy từ phu_kien_chung. Chi tiết động (MO): ốp bơm, thanh trượt và khóa nòng lùi cùng nhau 70 mm;
vách ốp gỗ và ốp nhựa trượt ra ngoài hai bên thân máy như súng thật.

KHÁC ẢNH MẪU, CÓ CHỦ Ý:
- Báng gỗ lắp to hơn 1,15 lần so với hình rời: mặt trước khớp thân máy và từ cò tới đế báng 350 mm như súng thật. Kiểu "so" dựng đúng cỡ hình rời.
- Ống nối dài trong ảnh vẽ to 1,2 lần so với ống trên thân; lắp vào thì thu lại, vừa tới miệng nòng. Kiểu "so" dựng đúng cỡ hình rời.
- Ốp ray bọc cả nòng lẫn ống đạn nên mặt cắt phải to hơn hình rời 1,18 lần. Chiều dài giữ nguyên vì dài hơn thì chạm thân máy, không đủ 70 mm để bơm.
- Lắp kính thì tháo cụm lỗ ngắm của thước ngắm có ray, chỉ còn thanh ray thẳng.

LỖI ĐÃ BIẾT:
- Bề dày ngang (trục Y) là số ước theo súng thật.
- Báng gập chỉ dựng ở vị trí mở, chưa khai vị trí gập.
- Chữ, logo trong ảnh không dựng (khung cấm)."""
from kit import *
import kit,math
import phu_kien_chung as C
ZO=-.25                                    # trục ống đạn
VAT_LIEU_RIENG={'R_thep':dict(ten='Warm Gunmetal (ảnh mẫu 870)',kieu='thep',mau='5C5F61'),'R_nhua':dict(ten='Grey Polymer (ảnh mẫu 870)',kieu='nhua',mau='414446'),
               'R_go':dict(ten='Warm Walnut (ảnh mẫu 870)',kieu='go',mau='73452F',mau2='7F5039')}
GAN={'kinh':(1.86,0,.265),'dau':(6.05,0,0,.12)}
# ---------------- phép dựng riêng của tệp này ----------------
def loft(R,m,kin=False):
    """Nối các vòng điểm 3D cùng số đỉnh. kin=True: vòng cuối nối lại vòng đầu (vật rỗng)."""
    bm=bmesh.new();V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0])
    if not kin: bm.faces.new(V[0]);bm.faces.new(V[-1][::-1])
    for a,b in zip(V,V[1:]+(V[:1] if kin else [])):
        for j in range(n):
            q=(a[j],a[(j+1)%n],b[(j+1)%n],b[j])
            if (q[0].co-q[2].co).length<=(q[1].co-q[3].co).length: bm.faces.new((q[0],q[1],q[2]));bm.faces.new((q[0],q[2],q[3]))
            else: bm.faces.new((q[0],q[1],q[3]));bm.faces.new((q[1],q[2],q[3]))
    return kit._xong(bm,m)
def cat(A,B,w,fa=.5,fb=.5,ha=.2,hb=.2,y=0,g=None):
    """Mặt cắt tám điểm nằm giữa hai điểm A và B của đường bao (x,z), nửa dày w: báng và tay cầm nghiêng theo hướng nào cũng được.
    g=(vị trí, độ phồng): thêm một đỉnh giữa sườn để mặt bên gãy thành mảng lớn như ảnh mẫu."""
    P=lambda t:(A[0]+(B[0]-A[0])*t,A[1]+(B[1]-A[1])*t);r=[]
    G=[g] if g else []
    for t,k in[(0,-fa),(0,fa),(ha,1),*G,(1-hb,1),(1,fb),(1,-fb),(1-hb,-1),*[(t,-k) for t,k in G],(ha,-1)]: x,z=P(t);r.append((x,y+w*k,z))
    return r
def tron(x,r,n,z=0,le=None):
    """Vòng tròn n điểm quanh trục X; le=(x2,r2): đỉnh lẻ lấy số này (răng cưa, khía tay vặn)."""
    o=[]
    for i in range(n):
        a=2*math.pi*(i+.5)/n;X,Q=le if le and i%2 else (x,r);o.append((X,Q*math.sin(a),z+Q*math.cos(a)))
    return o
def ong_cong(P,r,m,n=8,y=0):
    """Ống cong theo đường (x,z), góc nối liền."""
    P=[Vector(p) for p in P];R=[]
    for i,p in enumerate(P):
        d1=(p-P[i-1]).normalized() if i else (P[1]-p).normalized();d2=(P[i+1]-p).normalized() if i<len(P)-1 else d1
        n1=Vector((-d1.y,d1.x));n2=Vector((-d2.y,d2.x));mi=(n1+n2).normalized();k=1/max(mi.dot(n1),.5)
        R.append([(p.x+mi.x*k*r*math.cos(a),y+r*math.sin(a),p.y+mi.y*k*r*math.cos(a)) for a in(2*math.pi*(j+.5)/n for j in range(n))])
    return loft(R,m)
def quay(o,g,z=0):
    """Xoay khối g độ quanh trục X đi qua cao độ z."""
    M=Matrix.Translation((0,0,z))@Matrix.Rotation(math.radians(g),4,'X')@Matrix.Translation((0,0,-z))
    for v in o.data.vertices: v.co=M@v.co
    return o
def dai_om(x,rong,P,day,m):
    """Gân ôm nửa dưới: P là nửa đường ngoài (y,z) từ trên xuống, đối xứng qua y=0."""
    ng=P+[(-y,z) for y,z in P[::-1]];tr=[(y-math.copysign(day,y),z+(day if i in(len(P)-1,len(P)) else 0)) for i,(y,z) in enumerate(ng)]
    S=ng+tr[::-1];bm=bmesh.new();a=[bm.verts.new((x,y,z)) for y,z in S];b=[bm.verts.new((x+rong,y,z)) for y,z in S];n=len(S)
    bm.faces.new(a);bm.faces.new(b[::-1])
    for i in range(n): bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
    return kit._xong(bm,m)
def thu(ds,k,goc,dich):
    """Thu phóng một bộ phận k lần (một số, hoặc ba số theo x, y, z) quanh goc rồi đưa goc tới dich."""
    k=Vector(k) if isinstance(k,tuple) else Vector((k,k,k))
    for o in ds:
        for q in [o]+[md.object for md in o.modifiers if md.type=='BOOLEAN']:
            for v in q.data.vertices: v.co=Vector([(a-b)*c+d for a,b,c,d in zip(v.co,goc,k,dich)])
def oc(x,z,y,r): chot(x,z,y,r,'R_thep',.010,6);chot(x,z,y,r*.5,'D',.013,4)
def khoen(P,m='R_thep',tai=None):
    dai(P,.018,.03,m,0,True)
    if tai: tru(tai[0],tai[1],.022,m,6)
# ---------------- thân máy, cụm cò ----------------
def than_may():
    bo('than_may')
    def s(zt,vai,zb,w=.155,wt=.075): return mc2(zt,zb,wt,(w,vai),(w,zb+.025),w-.03)
    o=moi(than,[(x,s(*k)) for x,*k in [(.42,.062,-.055,-.42),(.52,.088,-.02,-.415),(.66,.118,.015,-.41),(.82,.138,.042,-.405),(1.08,.143,.052,-.40),(2.33,.15,.058,-.39)]],'R_thep')
    cua=[(1.50,-.095),(2.07,-.095),(2.13,-.07),(2.16,-.02),(2.16,.035),(2.13,.08),(2.07,.105),(1.50,.105),(1.44,.08),(1.41,.035),(1.41,-.02),(1.44,-.07)]
    khoet(o,moi(tam,cua,.14,'R_thep',-.155,0));o['vat']=.012                                 # cửa thoát vỏ hai đầu tròn, khoét thật; vát nhẹ mọi cạnh gắt
    tam(cua,.008,'D',-.0805,0)                                                           # lòng tối sau khóa nòng
    t=moi(than,[(x,mc2(zt,zb,.07,(.118,v),(.118,zb+.02),.1)) for x,zt,v,zb in [(0,-.175,-.225,-.40),(.03,-.145,-.205,-.418),(.13,-.095,-.17,-.41),(.27,-.012,-.115,-.41),(.43,.045,-.07,-.41)]],'R_thep')
    khoet(t,moi(tam,[(.05,-.25),(.09,-.235),(.10,-.30),(.09,-.345),(.055,-.33),(.045,-.29)],.4,'D',0,0),moi(tam,[(.21,-.225),(.30,-.215),(.32,-.30),(.22,-.325)],.4,'D',0,0),
            moi(tam,[(.125,-.385),(.165,-.385),(.165,-.45),(.125,-.45)],.4,'D',0,0))      # khớp báng: hai lỗ xuyên và khấc dưới
    tien([(2.31,.14),(2.355,.14),(2.37,.128)],'R_thep',10)                                    # vành ôm gốc nòng
    oc(.576,-.275,.155,.026);oc(1.05,-.275,.155,.026)
def cum_co():
    bo('cum_co')
    v=moi(tam,[(.36,-.38),(.36,-.44),(.41,-.50),(.45,-.60),(.51,-.646),(.61,-.676),(.71,-.694),(.81,-.690),(.95,-.647),(1.07,-.575),(1.17,-.50),(1.20,-.485),(1.24,-.502),(1.27,-.468),(1.37,-.43),(1.75,-.408),(1.75,-.38)],.095,'R_thep',0,.012)
    khoet(v,moi(tam,[(.60,-.452),(.86,-.442),(.93,-.467),(.95,-.521),(.93,-.584),(.87,-.625),(.72,-.637),(.62,-.61),(.565,-.55),(.56,-.49)],.4,'R_thep',0,0))
    tam([(.60,-.43),(.68,-.43),(.65,-.51),(.65,-.565),(.70,-.622),(.675,-.635),(.605,-.575),(.60,-.51)],.04,'R_thep',0,0)   # cò cong
    oc(.475,-.50,.0475,.026);tam([(1.21,-.45),(1.28,-.45),(1.275,-.50),(1.225,-.505)],.08,'R_thep',-.05,.008)                 # chốt an toàn, lẫy nhả khóa
# ---------------- nòng, ống đạn, cụm trượt ----------------
def nong():
    bo('nong')
    o=moi(tien,[(2.30,.136),(2.55,.136),(3.2,.122),(6.0,.12),(6.03,.125),(6.05,.118)],'R_thep',10)
    khoet(o,moi(tien,[(5.75,.09),(6.2,.09)],'D',12));tien([(5.78,.0905),(5.79,.0905)],'D',8)
    than([(x,mc2(z,.08,w,(w+.02,z-.03),(w+.03,.09),w+.03)) for x,z,w in((5.46,.115,.03),(5.54,.155,.035),(5.70,.172,.035),(5.88,.175,.035),(5.985,.118,.03))],'R_thep')   # đế đầu ruồi
    tam([(5.70,.16),(5.755,.205),(5.765,.245),(5.84,.258),(5.88,.235),(5.90,.19),(5.93,.15)],.055,'R_thep',0,.01);hop(5.79,.256,.05,.02,.035,'C',0,0)
    ong(4.36,4.545,.152,.104,'R_thep',10,z=ZO);tam([(4.40,-.16),(4.52,-.16),(4.52,-.04),(4.40,-.04)],.12,'R_thep',0,0)            # vòng ôm ống đạn hàn liền nòng
def ong_dan(): bo('ong_dan');tien([(2.25,.105),(4.55,.105)],'R_thep',10,ZO)
def ong_truoc():
    bo('ong_truoc');loft([tron(4.555,.15,32,ZO,(4.555,.139)),tron(4.755,.15,32,ZO,(4.755,.139))],'R_thep');tien([(4.545,.128),(4.79,.128)],'R_thep',10,ZO)   # đai khía tay vặn
    tien([(4.76,.105),(5.80,.105),(5.803,.094),(5.83,.094),(5.833,.104),(5.97,.104),(5.995,.09)],'R_thep',10,ZO);tien([(5.99,.022),(6.0,.022)],'D',6,ZO)
    ong(5.33,5.555,.148,.1,'R_thep',10,z=ZO);tam([(5.36,-.15),(5.53,-.15),(5.53,-.05),(5.36,-.05)],.11,'R_thep',0,0)              # vòng kẹp nòng
    t=moi(tam,[(5.40,-.37),(5.53,-.37),(5.53,-.455),(5.49,-.50),(5.44,-.51),(5.40,-.485)],.05,'R_thep',0,.008);khoet(t,moi(tru,(5.455,-.2,-.462),(5.455,.2,-.462),.024,'D',6))   # tai móc dây
def thanh_truot():
    bo('thanh_truot')
    ong(3.05,3.225,.134,.104,'R_thep',10,z=ZO)
    for q in(-1,1): tam([(1.6,-.175),(3.21,-.175),(3.21,-.085),(1.6,-.085)],.026,'R_thep',q*.115,.006)
def khoa_nong():
    bo('khoa_nong');than([(x,mc2(.085*k+.005,-.08*k+.005,.03,(.085*k,.045*k),(.085*k,-.04*k),.03,-.04)) for x,k in((1.47,1),(2.08,1),(2.10,.9))],'R_thep')
    tru((2.02,-.12,.0),(2.02,-.13,.0),.022,'R_thep',8);tru((2.02,-.125,.0),(2.02,-.133,.0),.011,'D',6)
def than_sung(): than_may();cum_co();nong();ong_dan();ong_truoc();thanh_truot();khoa_nong()
# ---------------- báng ----------------
def bang_go(so=False):
    bo('pk_bang_go');k=dict(fa=.45,fb=.45)
    loft([cat((-2.10,-.315),(-2.07,-1.235),.18,ha=.07,hb=.12,g=(.5,1.0),**k),cat((-1.53,-.267),(-1.50,-1.03),.170,ha=.09,hb=.14,g=(.62,1.09),**k),cat((-.98,-.236),(-.95,-.845),.160,ha=.12,hb=.16,g=(.38,1.10),**k),
          cat((-.68,-.217),(-.80,-.80),.150,.4,.5,.12,.16,g=(.66,1.06)),cat((-.59,-.240),(-.65,-.86),.140,.35,.5,.18,.14,g=(.5,1.12)),cat((-.51,-.277),(-.50,-.90),.130,.4,.5,.14,.14,g=(.42,1.14)),
          cat((-.42,-.293),(-.35,-.905),.122,.5,.5,.13,.18,g=(.36,1.16)),cat((-.35,-.286),(-.235,-.85),.122,.5,.4,.15,.24,g=(.42,1.12)),cat((-.27,-.265),(-.17,-.722),.124,.5,.4,.17,.26,g=(.4,1.1)),
          cat((-.17,-.232),(-.09,-.607),.126,.5,.4,.2,.26,g=(.45,1.08)),cat((-.01,-.158),(.07,-.513),.13,.5,.45,.2,.22,g=(.5,1.05)),cat((.13,-.101),(.21,-.476),.133,.5,.5,.2,.15,g=(.5,1.03)),cat((.40,-.045),(.40,-.458),.137,.5,.6,.2,.12,g=(.5,1.0))],'R_go')
    loft([cat((-2.345,-.41),(-2.315,-1.22),.15,.7,.7,.1,.1),cat((-2.30,-.328),(-2.275,-1.30),.178,.5,.5,.08,.08),cat((-2.10,-.312),(-2.07,-1.24),.183,.47,.47,.07,.11)],'R_nhua')   # đế cao su bo góc
    than([(.39,mc(-.09,-.42,.09,.7,.7,.12,.12)),(.52,mc(-.09,-.40,.082,.7,.7,.12,.12))],'R_go');tam([(.515,-.14),(.523,-.14),(.523,-.35),(.515,-.35)],.05,'D',0,0)               # mộng cắm vào thân máy
    khoen([(-1.755,-1.16),(-1.64,-1.135),(-1.61,-1.185),(-1.66,-1.235),(-1.765,-1.255),(-1.79,-1.205)],tai=((-1.70,0,-1.05),(-1.70,0,-1.15)))
    if not so: thu(bo_nay(),1.15,(.40,0,-.252),(.42,0,-.185))
def _hoc(o,p): khoet(o,moi(tam,p,.105,'R_nhua',0,0))
def bang_nhua():
    bo('pk_bang_nhua')
    o=moi(loft,[cat((-2.10,-.28),(-2.035,-1.215),.18,.45,.45,.075,.19,g=(.5,1.0)),cat((-1.55,-.225),(-1.50,-1.012),.176,.45,.45,.09,.21,g=(.5,1.0)),cat((-.99,-.179),(-.91,-.752),.158,.45,.45,.14,.24,g=(.34,1.09)),
                cat((-.50,-.145),(-.42,-.56),.142,.45,.45,.2,.28,g=(.6,1.09)),cat((-.12,-.110),(-.06,-.45),.134,.45,.72,.24,.1,g=(.5,1.05)),cat((.10,-.034),(.17,-.36),.14,.45,.72,.22,.06,g=(.55,1.03)),cat((.31,.012),(.415,-.345),.145,.45,.8,.2,.04,g=(.6,1.0))],'R_nhua')
    for q in(-1,1): khoet(o,moi(tam,[(-1.58,-.455),(-1.27,-.415),(-1.20,-.655),(-1.51,-.725)],.14,'R_nhua',q*.19,0))                                                                    # hốc luồn dây
    for q in(-1,1): tam([(-1.445,-.42),(-1.40,-.42),(-1.33,-.71),(-1.375,-.71)],.04,'R_nhua',q*.145,0)
    _hoc(o,[(.20,-.085),(.36,-.045),(.47,-.265),(.29,-.305)])
    loft([cat((-2.225,-.38),(-2.165,-1.14),.15,.7,.7,.1,.1),cat((-2.18,-.29),(-2.125,-1.235),.178,.5,.5,.08,.08),cat((-2.115,-.278),(-2.05,-1.222),.184,.46,.46,.075,.12)],'R_nhua')
    k=dict(fa=.5,ha=.2);h=dict(fb=.8,hb=.06,**k);d=dict(fb=.4,hb=.34,**k)
    g=moi(loft,[cat((-.26,-.44),(.40,-.30),.105,.6,.8,.12,.06),cat((-.21,-.495),(.43,-.37),.118,.6,.8,.14,.06),cat((-.09,-.53),(.455,-.42),.128,**h),cat((-.015,-.60),(.50,-.53),.128,**h),cat((-.03,-.665),(.545,-.595),.12,.5,.7,.2,.08),
                cat((-.07,-.735),(.36,-.695),.105,**d),cat((-.12,-.816),(.305,-.783),.1,**d),cat((-.155,-.885),(.33,-.857),.1,**d),cat((-.20,-.97),(.24,-.918),.1,**d),
                cat((-.255,-1.09),(.17,-1.074),.103,**d),cat((-.30,-1.185),(.15,-1.147),.105,**d),cat((-.17,-1.23),(.18,-1.218),.1,**d),cat((.02,-1.262),(.14,-1.277),.085,.5,.5,.2,.3)],'R_nhua')
    _hoc(g,[(.33,-.365),(.52,-.365),(.60,-.55),(.44,-.592)])
    khoen([(-1.62,-1.05),(-1.48,-1.02),(-1.455,-1.07),(-1.50,-1.13),(-1.61,-1.165),(-1.645,-1.10)],tai=((-1.555,0,-.95),(-1.555,0,-1.04)))
def bang_tay_cam():
    bo('pk_bang_tay_cam');k=dict(fa=.5,ha=.2);h=dict(fb=.8,hb=.06,**k);d=dict(fb=.4,hb=.34,**k)
    g=moi(loft,[cat((.0,-.108),(.34,.035),.075,.6,.7,.15,.15),cat((-.075,-.19),(.41,-.035),.13,.4,.75,.16,.08),cat((-.075,-.30),(.50,-.235),.132,**h),cat((.05,-.40),(.505,-.34),.125,**h),
                cat((.07,-.50),(.535,-.48),.12,**h),cat((.035,-.60),(.585,-.56),.112,.5,.7,.2,.08),cat((-.03,-.681),(.395,-.655),.1,**d),cat((-.115,-.80),(.385,-.786),.1,**d),
                cat((-.16,-.875),(.285,-.863),.1,**d),cat((-.205,-.985),(.265,-.984),.103,**d),cat((-.23,-1.06),(.195,-1.046),.105,**d),cat((-.225,-1.108),(.215,-1.16),.105,**d),
                cat((-.09,-1.177),(.18,-1.212),.095,**d),cat((.10,-1.222),(.13,-1.245),.07,.5,.5,.2,.3)],'R_nhua')
    khoet(g,moi(tam,[(.26,-.07),(.41,-.02),(.53,-.25),(.38,-.30)],.105,'R_nhua',0,0),moi(tam,[(.42,-.37),(.56,-.335),(.64,-.53),(.50,-.578)],.095,'R_nhua',0,0))
    tru((.05,-.06,-.14),(.015,-.075,-.075),.05,'R_thep',8);tru((.05,-.06,-.14),(.0135,-.0755,-.072),.03,'D',6)                                                   # vít bắt đuôi
def bang_gap():
    bo('pk_bang_gap')
    for q in(-1,1):
        tam([(0,-.07),(0,-.42),(.02,-.435),(.37,-.437),(.42,-.42),(.42,-.175),(.375,-.155),(.35,-.08),(.22,-.062)],.03,'R_thep',q*.136,0)          # hai má kẹp khớp báng
        tru((.30,q*.15,-.145),(.30,q*.156,-.145),.02,'D',6);tru((.28,q*.15,-.36),(.28,q*.156,-.36),.026,'D',6)
    hop(.0,-.245,.035,.35,.27,'R_thep',0,.006)
    A=[((.10,-.07),(.12,-.325),.04,-.192),((-.10,-.128),(-.02,-.372),.042,-.185),((-.42,-.265),(-.35,-.518),.048,-.12),((-.54,-.298),(-.49,-.549),.05,-.09),((-.92,-.345),(-.92,-.612),.052,0)]
    a=moi(loft,[cat(T,B,w,.6,.6,.12,.12,y) for T,B,w,y in A],'R_thep')
    khoet(a,moi(loft,[cat(T,B,.022,1,1,.1,.1,y) for T,B,y in(((-.17,-.225),(-.13,-.315),-.217),((-.41,-.325),(-.36,-.455),-.17),((-.53,-.358),(-.50,-.488),-.142),((-.86,-.405),(-.86,-.55),-.068))],'R_thep'))   # rãnh lõm trên tay đòn
    tru((.11,-.155,-.195),(.11,-.238,-.195),.138,'R_thep',12);tru((.11,-.23,-.195),(.11,-.262,-.195),.056,'R_thep',8)                                      # đĩa khớp gập và bu lông
    than([(-1.33,mc(-.335,-.617,.088,.6,.6,.2,.2)),(-.90,mc(-.335,-.617,.088,.6,.6,.2,.2))],'R_thep');oc(-1.245,-.475,.088,.03);oc(-1.0,-.475,.088,.03)
    tien([(-2.02,.05),(-1.30,.05)],'R_thep',8,-.37);ong_cong([(-1.98,-1.12),(-1.665,-.70),(-1.58,-.60),(-1.47,-.57),(-1.30,-.565)],.052,'R_thep')
    loft([cat(R,F,w,.6,.8,.3,.12) for R,F,w in(((-2.12,-.285),(-2.04,-.285),.085),((-2.215,-.41),(-2.03,-.40),.118),((-2.195,-.744),(-2.01,-.74),.12),((-2.16,-1.083),(-1.985,-1.09),.12),((-2.16,-1.205),(-1.98,-1.20),.115),((-2.10,-1.27),(-2.0,-1.265),.085))],'R_nhua')
    f=moi(loft,[cat(R,F,w,1,.85,.1,.4) for R,F,w in(((-2.06,-.30),(-1.99,-.31),.075),((-2.04,-.39),(-1.95,-.40),.1),((-2.0,-1.10),(-1.915,-1.10),.1),((-2.0,-1.235),(-1.95,-1.23),.075))],'R_nhua')
    khoet(f,moi(loft,[cat((-1.985,z),(-1.86,z),w,1,1,.1,.1) for z,w in((-.49,.025),(-.53,.048),(-.92,.048),(-.96,.025))],'R_nhua'))                     # khe dọc đế báng
# ---------------- ốp bơm; vị trí đóng: sát vòng ôm ống đạn ----------------
def _u(W,zt,zb,vai=None,I=.166,zi=-.402,d=.095,fb=.55,dw=0,c=(.05,.05)):
    """Mặt cắt chữ U: hai vách hai bên nòng, lòng ôm ống đạn; lòng rộng hơn thân máy để trượt ra ngoài. vai: cao độ gờ dưới."""
    v=zb+d if vai is None else vai
    return [(-W+dw+.012,zt),(-I,zt),(-I,zi+c[1]),(-I+c[0],zi),(I-c[0],zi),(I,zi+c[1]),(I,zt),(W-dw-.012,zt),(W-dw,zt-.02),(W,v),(W*fb,zb),(-W*fb,zb),(-W,v),(-W+dw,zt-.02)]
def op_go():
    bo('pk_op_go');r=.016
    than([(2.49,_u(.198,-.065,-.462)),(2.53,_u(.207,-.058,-.476)),(2.875,_u(.207,-.053,-.478)),(2.88,_u(.207-r,-.053,-.478+r)),(3.985,_u(.207-r,-.032,-.478+r)),(3.99,_u(.207,-.032,-.476)),(4.14,_u(.206,-.03,-.47)),(4.255,_u(.182,-.034,-.435,zi=-.39))],'R_go')
    for q in(-1,1): tam([(2.80,-.057),(4.02,-.036),(4.02,-.165),(2.80,-.165),(2.76,-.11)],.022,'R_go',q*(.2068-.011),0)                         # dải phẳng trên gân, liền mặt vách
    for i in range(12): dai_om(2.893+i*.0915,.056,[(.208,-.155),(.208,-.383),(.114,-.4785)],.03,'R_go')                                          # gân tay bơm ôm nửa dưới
    tien([(4.2,.128),(4.315,.128),(4.335,.116)],'N',12,ZO)                                                                                       # ốc chụp đầu ốp
def op_mlok():
    bo('pk_op_mlok');k=dict(fb=.62,dw=.012,c=(.07,.09))
    o=moi(than,[(2.42,_u(.222,-.115,-.505,-.40,**k)),(2.465,_u(.226,-.06,-.52,-.40,**k)),(2.51,_u(.226,-.055,-.512,-.39,**k)),(2.53,_u(.204,-.055,-.455,-.262,zi=-.4,**k)),
                (4.26,_u(.204,-.012,-.455,-.262,zi=-.4,**k)),(4.275,_u(.224,.0,-.49,-.39,**k)),(4.335,_u(.218,-.012,-.485,-.385,**k))],'R_nhua')
    K=lambda a:[(a,-.17),(a+.29,-.17),(a+.30,-.14),(a+.29,-.11),(a,-.11),(a-.01,-.14)]
    khoet(o,*[moi(tam,K(a),.05,'R_nhua',q*.209,0) for a in(3.05,3.45,3.85) for q in(-1,1)])                                                    # khe M-LOK: hốc khoét, đáy tối
    for q in(-1,1): hop(3.6,-.14,1.14,.08,.006,'D',q*.187,0)
    for i in range(6): dai_om(2.69+i*.25,.045,[(.212,-.262),(.134,-.4635)],.02,'R_nhua')
    m=moi(tam,[(4.27,-.13),(4.33,-.13),(4.33,-.45),(4.27,-.45)],.35,'R_nhua',0,0);khoet(m,moi(tien,[(4.1,.106),(4.5,.106)],'R_nhua',10,ZO));ong(4.32,4.345,.142,.104,'R_nhua',10,z=ZO)       # vách trước và vành ôm ống
def _luoc(x1,x2,n,h1,h2):
    """Biên dạng lược của ray: đế h1, răng h2."""
    p=[(x1,0),(x1,h1)];b=(x2-x1)/n
    for i in range(n): a=x1+i*b;p+=[(a+b*.22,h1),(a+b*.22,h2),(a+b*.80,h2),(a+b*.80,h1)]
    return p+[(x2,h1),(x2,0)]
def _rang(x1,x2,n,r,c,g):
    """Một mặt ray: thanh đế và n răng rời, đặt ở bán kính r rồi xoay g độ quanh trục cao độ c."""
    b=(x2-x1)/n;quay(hop((x1+x2)/2,c+r,x2-x1,.03,.13,'N',0,0),g,c)
    for i in range(n): quay(hop(x1+(i+.5)*b,c+r+.025,b*.6,.04,.18,'N',0,0),g,c)
def op_ray(so=False):
    bo('pk_op_ray');c=-.1175;x1,x2=3.06,4.335
    def tg(x,h,w): k=.42;return [(x,y,c+z) for y,z in((-w*k,h),(w*k,h),(w,h*k),(w,-h*k),(w*k,-h),(-w*k,-h),(-w,-h*k),(-w,h*k))]
    o=moi(loft,[tg(x1,.278,.252),tg(x2,.278,.252),tg(x2,.245,.219),tg(x1,.245,.219)],'N',True)
    khoet(o,*[moi(loft,[[(a+u,q*(y+.05*s),c+z+.05*s) for u,y,z in((0,.18,.198),(.03,.158,.22),(.23,.158,.22),(.26,.18,.198),(.23,.202,.176),(.03,.202,.176))] for s in(-1,1)],'N') for a in(3.15,3.54,3.93) for q in(-1,1)])   # lỗ thuôn mặt vát trên
    for g in(0,180): _rang(x1+.01,x2-.01,11 if g==0 else 9,.28,c,g)
    for g in(90,270): _rang(x1+.14,x2-.14,7,.254,c,g)
    for x in(x1+.065,x2-.065):
        for q in(-1,1): hop(x,c,.13,.17,.045,'N',q*.264,0);tru((x,q*.28,c),(x,q*.290,c),.034,'D',6);tru((x,q*.28,c),(x,q*.294,c),.02,'R_thep',4)
    for q in(-1,1):                                                                                                                               # cụm trượt đi liền ốp này, thay thanh_truot
        tam([(2.27,-.30),(3.10,-.30),(3.10,-.09),(2.27,-.09)],.026,'R_thep',q*.128,0);hop(2.31,-.195,.08,.225,.034,'R_thep',q*.130,0)
        tam([(2.40,-.265),(3.10,-.265),(3.10,-.16),(2.40,-.16)],.02,'R_thep',q*.146,0)
    if so: thu(bo_nay(),(1,1/1.18,1/1.18),(0,0,c),(0,0,c))
# ---------------- ống nối dài, thước ngắm có ray, đầu nòng răng cưa ----------------
def ong_noi_dai(so=False):
    bo('pk_ong_noi_dai')
    tien([(4.385,.094)]+[(4.40+i*.05+d,r) for i in range(3) for d,r in((0,.104),(.025,.094))]+[(4.56,.094)],'R_thep',10,ZO)                             # đoạn ren
    loft([tron(4.555,.151,32,ZO,(4.555,.140)),tron(4.725,.151,32,ZO,(4.725,.140))],'R_thep')
    tien([(4.72,.128),(4.75,.128),(4.76,.105)],'R_thep',10,ZO)
    loft([tron(4.74,.105,10,ZO),tron(6.045,.105,10,ZO),tron(6.045,.086,10,ZO),tron(5.7,.086,10,ZO)],'R_thep');tien([(5.75,.087),(5.76,.087)],'D',10,ZO)
    ong(5.36,5.53,.134,.1,'R_thep',10,z=ZO)
    for q in(-1,1): tam([(5.375,ZO+q*.11),(5.515,ZO+q*.11),(5.515,ZO+q*.18),(5.49,ZO+q*.20),(5.40,ZO+q*.20),(5.375,ZO+q*.18)],.10,'R_thep',-.02,.01);tru((5.445,-.065,ZO+q*.155),(5.445,-.078,ZO+q*.155),.022,'D',6)
    if so: thu(bo_nay(),1.2,(4.55,0,ZO),(4.55,0,ZO))
def kinh_ray(tran=False):
    """tran: đã lắp kính thì tháo cụm lỗ ngắm, còn thanh ray thẳng."""
    bo('pk_kinh_ray')
    tam([(1.01,.165),(1.26,.165),(1.27,.10),(1.89,.10),(1.90,.165),(2.21,.165),(2.21,.205),(1.01,.205)],.17,'N',0,.008);hop(1.58,.14,.64,.08,.215,'N',0,0)
    for x in(1.33,1.83): oc(x,.135,.1075,.016)
    tam([(x,.20+z) for x,z in(_luoc(1.01,2.215,12,.03,.065) if tran else _luoc(1.49,2.215,7,.03,.065))],.17,'N',0,0)
    if tran: return
    tai=[(1.01,.19),(1.01,.285),(1.07,.355),(1.12,.405),(1.18,.42),(1.23,.395),(1.28,.34),(1.33,.32),(1.50,.318),(1.50,.19)]
    for q in(-1,1): tam(tai,.036,'N',q*.069,.006)
    hop(1.255,.225,.49,.05,.14,'N',0,0);hop(1.42,.275,.14,.07,.12,'N',0,0)
    tru((1.17,-.08,.325),(1.17,-.10,.325),.05,'D',8);tru((1.17,-.08,.325),(1.17,-.108,.325),.036,'R_thep',6)                                          # núm chỉnh thước ngắm
    ong(1.15,1.18,.05,.02,'N',6,z=.335);hop(1.165,.265,.03,.05,.05,'N',0,0)                                                                       # lỗ ngắm giữa hai tai
def dau_rang_cua():
    bo('pk_dau_rang_cua');r=.136
    ng=[(5.99,.128),(6.0,r)]+[(6.12,r)]+[(6.12+i*.056+d,q) for i in range(3) for d,q in((.022,r-.016),(.044,r))]
    o=moi(loft,[tron(x,q,16) for x,q in ng]+[tron(6.67,r,16,0,(6.775,r-.004)),tron(6.655,r-.026,16,0,(6.755,r-.018)),tron(6.2,r-.03,16),tron(6.19,.05,16),tron(6.0,.05,16)],'R_thep',True)
    khoet(o,*[quay(moi(tam,[(x,.0),(x+.025,.026),(x+.235,.026),(x+.26,.0),(x+.235,-.026),(x+.025,-.026)],.09,'R_thep',-.13,0),g) for x,g in((6.36,-48),(6.36,22),(6.36,-132),(6.36,158))])
    ong(6.20,6.655,.1105,.06,'D',8);tien([(6.205,.07),(6.215,.07)],'D',8)
PK=dict(bang=dict(go=bang_go,nhua=bang_nhua,gap=bang_gap,tay_cam=bang_tay_cam),op=dict(go=op_go,mlok=op_mlok,ray=op_ray),
        ong=dict(noi_dai=ong_noi_dai),kinh=dict(ray=kinh_ray),dau=dict(rang_cua=dau_rang_cua))
CHUNG={'kinh_holo':('holo','kinh'),'kinh_phan_xa':('phan_xa','kinh'),'dau_giam_thanh':('giam_thanh','dau'),'dau_ham_giat':('ham_giat','dau')}
def dung(ds):
    than_sung();so=len([p for p in ds if p.startswith('op_')])>1                      # so: bày rời mọi phụ kiện như ảnh mẫu, đúng cỡ hình rời
    for p in ds:
        if p in CHUNG: bo('pk_'+p);C.lap(CHUNG[p][0],GAN[CHUNG[p][1]])
        elif p in('bang_go','ong_noi_dai','op_ray'): dict(bang_go=bang_go,ong_noi_dai=ong_noi_dai,op_ray=op_ray)[p](so)
        elif p=='kinh_ray': kinh_ray(any(q in CHUNG and CHUNG[q][1]=='kinh' for q in ds))
        else: n,l=p.split('_',1);PK[n][l]()
    if not so and 'ong_noi_dai' in ds: xoa_bo('ong_truoc')
    if not so and 'op_ray' in ds: xoa_bo('thanh_truot')
TEN_KHAU='Khẩu 9: shotgun bơm tay'
DAI=8.8
CAU_HINH={'mac_dinh':['bang_go','op_go'],
 'chien_thuat':['bang_nhua','op_mlok','ong_noi_dai','kinh_ray','kinh_holo','dau_rang_cua'],
 'gap':['bang_gap','op_ray','kinh_ray','kinh_phan_xa','dau_ham_giat'],
 'can_chien':['bang_tay_cam','op_go'],'tran':[]}
THAO=dict(bang=(-1.0,0,0),op=(.1,0,-1.0),thanh_truot=(-.2,0,-.62),khoa_nong=(0,0,.75),nong=(1.1,0,.6),ong_truoc=(1.2,0,-.35),ong=(1.2,0,-.35),cum_co=(-.2,0,-.75),kinh=(0,0,.75),dau=(1.9,0,.6))
MO=dict(op=(-.7,0,0),thanh_truot=(-.7,0,0),khoa_nong=(-.7,0,0))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song.
# Mốc a: tâm miệng nòng; b: trục nòng ở đuôi khớp báng (theo hướng nòng đọc từ hai mép nòng, cách a 605 mm).
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(3,0,0),a=(6.05,0,0),b=(0,0,0),pa=(984,448),pb=(464,325.3),luoi=(-.4,6.4,-1.0,.6),
             den=((3.0,0,0),8.8),vung_than=(440,315,1000,500))
# Phụ kiện bày rời trong ảnh mẫu: điểm trên phụ kiện (ở vị trí lắp) và điểm ảnh tương ứng.
BAY={'bang_go':((.42,-.14,-.40),(351,187)),'bang_nhua':((.52,-.14,-.58),(312,343)),'bang_gap':((.42,-.12,-.42),(266,476)),'bang_tay_cam':((.52,-.13,-.58),(263,579)),
     'op_go':((4.335,0,ZO),(1079,205)),'op_mlok':((4.335,0,ZO),(1042,277)),'op_ray':((4.335,0,-.1175),(1003,348)),
     'ong_noi_dai':((4.55,0,ZO),(1129,381)),'kinh_ray':((1.25,-.1,.165),(457,172)),'dau_rang_cua':((6.0,0,0),(1049,518.5))}

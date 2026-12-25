"""Hình 8 đồ ném và 3 món cận chiến, theo khung phong cách nhóm súng (đẽo mặt phẳng, không viền).
Đơn vị 1 = 100 mm. Đồ ném đứng theo +Z; cận chiến nằm theo +X, lưỡi quay xuống -Z. Máy ảnh nhìn từ -Y, lệch về +X."""
import math,bmesh,bpy
from mathutils import Vector,Matrix
import kit
from kit import bo,tam,hop,tru,dai,than,moi,khoet,cau,_xong
R=math.radians
def dung_(bd,m,n=10,x=0,y=0,xoay=.5,ngh=(0,0),dau=True):
    """Khối tiện đứng: bd = [(cao, bán kính)]. ngh: nghiêng (dz theo x, dz theo y)."""
    bm=bmesh.new();V=[]
    for z,r in bd:
        L=[]
        for i in range(n):
            a=2*math.pi*(i+xoay)/n;u,v=r*math.cos(a),r*math.sin(a);L.append(bm.verts.new((x+u,y+v,z+u*ngh[0]+v*ngh[1])))
        V.append(L)
    if dau: bm.faces.new(V[0][::-1]);bm.faces.new(V[-1])
    for a,b in zip(V,V[1:]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def vanh(z1,z2,r1,r2,m,n=10,xoay=.5,ngh=(0,0),x=0,y=0):
    """Vành rỗng đứng, ngoài r1, trong r2."""
    return dung_([(z1,r2),(z1,r1),(z2,r1),(z2,r2),(z1,r2)],m,n,x,y,xoay,ngh,dau=False)
def day(P,r,m,n=6,kin=False):
    """Dây tròn uốn liền theo các điểm."""
    P=[Vector(p) for p in P];bm=bmesh.new();V=[];up=None
    for i,p in enumerate(P):
        a=P[i-1] if i or kin else p;b=P[(i+1)%len(P)] if i<len(P)-1 or kin else p;t=(b-a).normalized()
        if up is None: up=t.orthogonal().normalized()
        up=(up-t*up.dot(t)).normalized();w=t.cross(up);rr=r[i] if isinstance(r,(list,tuple)) else r
        V.append([bm.verts.new(p+up*rr*math.cos(2*math.pi*k/n)+w*rr*math.sin(2*math.pi*k/n)) for k in range(n)])
    if not kin: bm.faces.new(V[0][::-1]);bm.faces.new(V[-1])
    for a,b in zip(V,V[1:]+(V[:1] if kin else [])):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def thanz(tram,m):
    """Khối nối mặt cắt theo Z: tram = [(z, [(x,y)...])]."""
    bm=bmesh.new();V=[[bm.verts.new((x,y,z)) for x,y in s] for z,s in tram];n=len(V[0]);bm.faces.new(V[0]);bm.faces.new(V[-1][::-1])
    for a,b in zip(V,V[1:]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def khoen(c,r,day_,m='P',n=10,truc='y'):
    P=[]
    for i in range(n):
        a=2*math.pi*i/n;P.append((c[0]+r*math.cos(a),c[1],c[2]+r*math.sin(a)) if truc=='y' else (c[0],c[1]+r*math.cos(a),c[2]+r*math.sin(a)))
    return day(P,day_,m,4,True)
def ngoi(z,r,duong,rong=.15,m='S',co=.13,cao=.2,dau='hop'):
    """Ngòi quân dụng: cổ ren, đầu ngòi, mỏ vịt theo đường cho trước, chốt và khoen. Mỗi thứ một mảnh rời."""
    bo('dau_ngoi');dung_([(z-.02,r),(z+.05,r),(z+.07,r*.86),(z+.1,r*.86)],'S',8)
    if dau=='hop': hop(0,z+.1+cao/2,co*2,cao,.2,'S',vat=.025)
    elif dau=='tru': dung_([(z+.09,.10),(z+.12,.125),(z+.1+cao*.8,.125),(z+.1+cao,.10)],'S',8);hop(.06,z+.1+cao*.8,.16,cao*.4,.12,'S',vat=.015)
    else: tam([(-.13,z+.1),(.09,z+.1),(.14,z+.17),(.12,z+.1+cao),(-.07,z+.1+cao),(-.13,z+.2)],.19,'S',vat=.022)
    kit.chot(-.055,z+.1+cao*.35,.1,.03,'P',.012)
    bo('mo_vit');dai(duong,.026,rong,m,vat=.008)
    bo('chot');zc=z+.1+cao*.68;tru((.045,.13,zc),(.045,-.17,zc),.016,'P',6);khoen((.0,-.185,zc-.13),.135,.017)
def lon_rang(z1,z2,r,n_gan,m,n=12,d=.018):
    """Thân lon có gân."""
    b=[(z1,r)];h=(z2-z1)/(n_gan*2+1)
    for i in range(n_gan):
        a=z1+h*(2*i+1);b+=[(a,r),(a+h*.3,r-d),(a+h*.7,r-d),(a+h,r)]
    return dung_(b+[(z2,r)],m,n)

def nm1():
    """Lựu đạn lon: lon đồ hộp, đinh ép quanh thân bằng băng keo, dây cháy ở nắp."""
    r=.33
    bo('than');lon_rang(.03,.94,r,4,'LO',d=.022);vanh(0,.05,r+.02,r-.03,'LO',12);vanh(.92,.985,r+.02,r-.045,'LO',12);dung_([(.9,r-.03),(.945,r-.03)],'LO',12);dung_([(.944,r*.55),(.957,r*.52)],'LO',12)
    bo('dinh')
    for i in (0,1,3,4,5,7,8,9,11):
        a=2*math.pi*i/12;c,s=math.cos(a)*(r+.018),math.sin(a)*(r+.018);dz=(.03,-.02,.05,0,-.035,.02)[i%6]
        tru((c,s,.17+dz),(c,s,.76+dz),.02,'P',6);tru((c,s,.76+dz),(c,s,.785+dz),.043,'P',6)
    bo('bang_keo')
    vanh(.23,.42,r+.055,r-.02,'BK',12,ngh=(.05,.03));vanh(.52,.70,r+.055,r-.02,'BK',12,ngh=(-.06,.04));vanh(.44,.54,r+.047,r-.02,'BK',12,ngh=(.16,-.05))
    tam([(.0,.56),(.17,.545),(.185,.575),(.165,.60),(.18,.63),(.16,.69),(.0,.70)],.02,'BK',y=-(r+.058),vat=0)
    bo('day_chay');dung_([(.95,.085),(.985,.075),(1.0,.05)],'SA',8,x=-.03)
    day([(-.03,0,.97),(-.03,0,1.08),(.0,-.01,1.17),(.07,-.03,1.24),(.16,-.05,1.26),(.24,-.06,1.23)],[.03,.03,.03,.03,.03,.024],'TH');day([(.235,-.06,1.232),(.27,-.066,1.212)],[.03,.012],'DE')

def nm2():
    """Lựu đạn nổ: thân thép múi khía sâu, từng múi là khối thật."""
    zs=[.06,.22,.39,.56,.72];rs=[.225,.302,.33,.302,.215];n=10
    bo('than');dung_([(0,.13),(.03,.17)]+[(z,q-.028) for z,q in zip(zs,rs)]+[(.79,.15),(.83,.15)],'QT',n)
    for a in range(4):
        for j in range(n):
            t0,t1=2*math.pi*(j+.5)/n,2*math.pi*(j+1.5)/n;g=.017
            def P(z,q,t): return Vector((q*math.cos(t),q*math.sin(t),z))
            q=[P(zs[a],rs[a]-.032,t0),P(zs[a],rs[a]-.032,t1),P(zs[a+1],rs[a+1]-.032,t1),P(zs[a+1],rs[a+1]-.032,t0)]
            w=[P(zs[a],rs[a],t0),P(zs[a],rs[a],t1),P(zs[a+1],rs[a+1],t1),P(zs[a+1],rs[a+1],t0)]
            cq=sum(q,Vector())/4;cw=sum(w,Vector())/4;ng=(w[1]-w[0]).cross(w[3]-w[0]).normalized()
            bm=bmesh.new();A=[bm.verts.new(p+(cq-p).normalized()*g) for p in q];B=[bm.verts.new(p+(cw-p).normalized()*(g+.004)-ng*.004) for p in w];C=[bm.verts.new(p+(cw-p).normalized()*(g+.034)+ng*.016) for p in w]
            bm.faces.new(A[::-1]);bm.faces.new(C)
            for U,V in((A,B),(B,C)):
                for k in range(4): bm.faces.new((U[k],U[(k+1)%4],V[(k+1)%4],V[k]))
            _xong(bm,'QO')
    ngoi(.83,.135,[(-.13,1.155),(.1,1.155),(.2,1.10),(.29,.94),(.375,.66),(.385,.40),(.35,.24)],.15,'QO',dau='vat')

def nm3():
    """Hộp khói sơn: lon sơn thấp, đục lỗ quanh vai, dây thép quấn, sơn chảy."""
    r=.42
    bo('than');dung_([(.03,r),(.86,r)],'LO',12);vanh(0,.055,r+.022,r-.04,'LO',12);vanh(.84,.91,r+.026,r-.06,'LO',12);dung_([(.2,r+.006),(.56,r+.006)],'GN2',12)
    for k in range(12):                                   # lỗ đục có mép loe
        a=2*math.pi*(k+1)/12;c,s=math.cos(a),math.sin(a);d=r*math.cos(math.pi/12)
        for zz,rr in((.735,.062),): tru((c*(d-.02),s*(d-.02),zz),(c*(d+.016),s*(d+.016),zz),rr,'S',7,rr*.82);tru((c*(d),s*(d),zz),(c*(d+.02),s*(d+.02),zz),rr*.72,'D',7)
    bo('nap');dung_([(.84,r-.06),(.875,r-.06),(.89,r-.09),(.87,r-.12),(.87,.05)],'LO',12)
    bo('son');d=r*math.cos(math.pi/12)
    vanh(.895,.925,r+.03,r-.075,'SN',12)                 # vành miệng dính sơn
    for a,bd in((-90,[(-.085,.925),(-.085,.60),(-.07,.565),(-.045,.60),(-.03,.72),(-.01,.74),(.01,.70),(.015,.42),(.035,.375),(.055,.42),(.065,.78),(.10,.86),(.10,.925)]),(-30,[(-.10,.925),(-.10,.84),(-.06,.80),(-.05,.66),(-.03,.62),(-.01,.66),(.0,.79),(.03,.81),(.05,.74),(.07,.71),(.09,.75),(.10,.925)]),(-120,[(-.05,.925),(-.05,.55),(-.03,.5),(-.01,.55),(.02,.8),(.06,.83),(.06,.925)])):
        c,s_=math.cos(R(a)),math.sin(R(a));bm=bmesh.new()
        F=[[bm.verts.new((c*e-s_*u,s_*e+c*u,z)) for u,z in bd] for e in(d+.004,d+.036)];n=len(bd)
        bm.faces.new(F[0]);bm.faces.new(F[1][::-1])
        for i in range(n): bm.faces.new((F[0][i],F[0][(i+1)%n],F[1][(i+1)%n],F[1][i]))
        _xong(bm,'SN')
    dung_([(.872,.12),(.898,.11)],'SN',9,x=-.17,y=-.1);dung_([(.872,.05),(.893,.045)],'SN',7,x=-.05,y=-.21)
    bo('day_thep')
    for z,ng in((.12,(.03,0)),(.155,(-.02,.03)),(.615,(.02,.03)),(.65,(-.03,0))):
        day([((r+.02)*math.cos(2*math.pi*(i+.5)/12),(r+.02)*math.sin(2*math.pi*(i+.5)/12),z+ng[0]*math.cos(2*math.pi*i/12)+ng[1]*math.sin(2*math.pi*i/12)) for i in range(12)],.013,'P',5,True)
    x0=.27;y0=-.375
    day([(x0,y0,.12),(x0+.01,y0-.03,.3),(x0-.01,y0-.03,.48),(x0,y0,.65)],.013,'P',5);day([(x0+.03,y0,.65),(x0+.03,y0-.05,.70),(x0+.055,y0-.075,.76)],.013,'P',5);day([(x0,y0,.65),(x0-.015,y0-.06,.69),(x0-.03,y0-.09,.73)],.013,'P',5)
    bo('day_chay');dung_([(.865,.075),(.90,.065),(.915,.04)],'SA',8,x=.02);day([(.02,0,.9),(.02,0,1.0),(-.02,-.02,1.09),(-.1,-.04,1.14),(-.19,-.05,1.13)],.03,'TH');day([(-.185,-.05,1.13),(-.225,-.052,1.12)],[.03,.012],'DE')

def nm4():
    """Lựu đạn khói: ống trụ cao, vạch xám nhạt, bốn lỗ xả trên nắp."""
    r=.29
    bo('than');dung_([(.03,r),(1.12,r)],'QO',12);vanh(0,.06,r+.018,r-.04,'QO',12);vanh(1.1,1.16,r+.018,r-.05,'QO',12)
    dung_([(.76,r+.005),(.90,r+.005)],'VX',12);dung_([(.68,r+.005),(.715,r+.005)],'VX',12)
    for z in(.2,.5): vanh(z,z+.03,r+.012,r-.02,'QO',12)
    bo('nap');dung_([(1.08,r-.045),(1.135,r-.045),(1.15,r-.08)],'QT',12)
    for i in range(4):
        a=R(45+90*i);c,s=math.cos(a)*.175,math.sin(a)*.175;dung_([(1.13,.05),(1.165,.046)],'S',8,c,s);dung_([(1.15,.03),(1.168,.03)],'D',8,c,s)
    ngoi(1.15,.11,[(-.13,1.475),(.1,1.475),(.21,1.42),(.30,1.26),(.335,1.08),(.335,.62),(.30,.5)],.13,'S')

def nm5():
    """Bó pháo choáng: bảy ống giấy, hai vòng thừng, ngòi chụm lại."""
    q=.128;P=[(0,0)]+[(2*q*math.cos(R(60*i+12)),2*q*math.sin(R(60*i+12))) for i in range(6)];dz=(.05,0,.03,-.02,.02,.0,-.03)
    bo('ong')
    for (x,y),d in zip(P,dz):
        dung_([(.03+d,q*.97),(.86+d,q*.97)],'GI',8,x,y);dung_([(.0+d,q),(.05+d,q)],'GI2',8,x,y);vanh(.82+d,.90+d,q,q*.74,'GI2',8,x=x,y=y);dung_([(.84+d,q*.76),(.865+d,q*.76)],'SA',8,x,y)
        dung_([(.30+d,q*.985),(.36+d,q*.985)],'GI2',8,x,y)
    bo('thung');h=[]
    for i in range(6):
        for e in(-19,19):
            a=R(60*i+12+e);b=R(60*i+12);h.append((2*q*math.cos(b)+(q+.036)*math.cos(a),2*q*math.sin(b)+(q+.036)*math.sin(a)))
    for z in(.18,.24,.60,.66):
        day([(x,y,z+.012*math.sin(3*i)) for i,(x,y) in enumerate(h)],.033,'TH',4,True)
    c=(.2,-.36)
    cau((c[0],c[1]-.03,.655),.062,'TH',7,5);day([(c[0]-.01,c[1]-.05,.65),(c[0]-.06,c[1]-.09,.58),(c[0]-.075,c[1]-.085,.47)],.027,'TH');day([(c[0]+.01,c[1]-.05,.65),(c[0]+.07,c[1]-.07,.59),(c[0]+.085,c[1]-.06,.51)],.027,'TH')
    bo('ngoi')
    for (x,y),d in zip(P,dz): day([(x,y,.86+d),(x*.8,y*.8,.98),(x*.12,y*.12,1.09)],.015,'TH',4)
    vanh(1.045,1.10,.045,.01,'BK',8);day([(0,0,1.06),(.01,0,1.2),(.06,-.02,1.29),(.14,-.03,1.33)],.026,'TH');day([(.137,-.03,1.329),(.175,-.033,1.335)],[.026,.01],'DE')

def nm6():
    """Lựu đạn choáng: vỏ lục giác đục lỗ thật, lõi bên trong, hai đầu dày."""
    r=.27;d=r*math.cos(math.pi/6)
    bo('vo');v=moi(vanh,.12,1.0,r,r-.045,'S',6,0);dao=[]
    for i in range(3):
        a=R(30+60*i);c,s=math.cos(a),math.sin(a)
        for k in range(4): dao.append(moi(tru,(-c*.5,-s*.5,.25+.207*k),(c*.5,s*.5,.25+.207*k),.066,'D',8))
    khoet(v,*dao)
    bo('loi');dung_([(.1,.15),(1.02,.15)],'H',8);[dung_([(z,.165),(z+.03,.165)],'QT',8) for z in(.33,.54,.75)]
    bo('de');dung_([(0,r+.0),(.03,r+.045),(.11,r+.045),(.14,r+.005)],'N',6,xoay=0)
    bo('nap');dung_([(.98,r+.005),(1.01,r+.045),(1.09,r+.045),(1.12,r)],'N',6,xoay=0);dung_([(1.11,.17),(1.15,.15)],'S',6,xoay=0)
    ngoi(1.14,.115,[(-.13,1.465),(.1,1.465),(.21,1.41),(.32,1.22),(.36,1.05),(.355,.60),(.32,.49)],.13,'P',dau='tru')

def nm7():
    """Chai lửa: chai thủy tinh, xăng sẫm bên trong, giẻ nhét miệng."""
    bo('chai');dung_([(0,.24),(.03,.285),(.78,.285),(.86,.262)],'TT2',10);dung_([(.86,.262),(.95,.21),(1.04,.13),(1.12,.103),(1.36,.095)],'TT',10);vanh(1.34,1.43,.122,.07,'TT',10)
    bo('nhan');dung_([(.24,.291),(.60,.291)],'GN',10)
    bo('day_buoc');[day([(.115*math.cos(2*math.pi*i/8),.115*math.sin(2*math.pi*i/8),z) for i in range(8)],.02,'TH',5,True) for z in(1.27,1.305)]
    bo('gie')
    thanz([(1.36,[(-.06,-.06),(.06,-.06),(.06,.06),(-.06,.06)]),(1.45,[(-.075,-.07),(.07,-.075),(.075,.07),(-.07,.075)]),(1.53,[(-.10,-.10),(.10,-.08),(.11,.09),(-.08,.10)]),(1.60,[(-.05,-.08),(.12,-.06),(.10,.08),(-.03,.06)]),(1.63,[(.0,-.04),(.08,-.03),(.07,.04),(.01,.03)])],'VA')
    def dai_vai(P,m='VA'):                                   # dải giẻ: (x,y,z,nửa rộng), gấp nếp giữa
        bm=bmesh.new();V=[]
        for (x,y,z,w) in P:
            a=Vector((x,y,0));t=Vector((-a.y,a.x,0)).normalized();o=a.normalized();c=Vector((x,y,z))
            V.append([bm.verts.new(c-t*w),bm.verts.new(c-t*w*.35+o*.04),bm.verts.new(c+t*w*.3+o*.005),bm.verts.new(c+t*w+o*.03),bm.verts.new(c+t*w-o*.015),bm.verts.new(c-t*w-o*.03)])
        bm.faces.new(V[0]);bm.faces.new(V[-1][::-1])
        for a,b in zip(V,V[1:]):
            for j in range(6): bm.faces.new((a[j],a[(j+1)%6],b[(j+1)%6],b[j]))
        _xong(bm,m)
    dai_vai([(.07,-.04,1.57,.06),(.145,-.075,1.53,.075),(.20,-.10,1.42,.09),(.225,-.115,1.26,.10),(.235,-.125,1.12,.085),(.24,-.13,1.06,.04)])
    dai_vai([(-.06,-.02,1.56,.05),(-.135,-.04,1.53,.065),(-.18,-.05,1.44,.07),(-.19,-.055,1.345,.045)])
    dai_vai([(.01,.05,1.56,.06),(.03,.13,1.52,.08),(.04,.18,1.40,.085),(.045,.19,1.26,.06)])

def nm8():
    """Lựu đạn lửa: bình áp lực đỏ sẫm có vai, đai thép, van và khung bảo vệ ở đầu."""
    r=.30
    bo('than');dung_([(.03,.25),(.08,r),(.88,r)],'DS',12);dung_([(.86,r+.012),(.92,r+.012),(1.0,.25),(1.05,.17),(1.12,.13)],'QT',12);dung_([(0,.235),(.06,.265)],'S',12)
    vanh(.70,.78,r+.018,r-.02,'S',12);vanh(.13,.21,r+.018,r-.02,'S',12);dung_([(.40,r+.005),(.44,r+.005)],'VX',12);dung_([(.48,r+.005),(.52,r+.005)],'VX',12)
    for i in range(4): a=R(45+90*i);c,s=math.cos(a),math.sin(a);tru((c*(r+.012),s*(r+.012),.16),(c*(r+.012),s*(r+.012),.75),.022,'S',6)
    bo('van');dung_([(1.09,.155),(1.15,.155),(1.17,.12),(1.21,.12)],'P',8);tru((-.12,0,1.27),(-.25,0,1.27),.045,'P',8);tru((-.25,0,1.27),(-.29,0,1.27),.075,'S',8)
    ngoi(1.17,.115,[(-.13,1.495),(.1,1.495),(.22,1.45),(.34,1.26),(.375,1.05),(.375,.68),(.345,.56)],.15,'S')

def luoi(tram,m):
    """Lưỡi dao: mỗi trạm (x, sống, gờ vát, mép, nửa dày sống, nửa dày gờ). Mép sắc, hai mặt vát phẳng."""
    return than([(x,[(-ws,zs),(ws,zs),(wg,zg),(.004,ze),(-.004,ze),(-wg,zg)]) for x,zs,zg,ze,ws,wg in tram],m)
def cc1():
    """Dao găm: lưỡi mũi vát, sống răng cưa ngắn, chắn tay thép, chuôi nhựa có gân, đốc lỗ dây."""
    bo('luoi');l=moi(luoi,[(-.12,.15,-.03,-.10,.03,.034),(.12,.15,-.03,-.10,.03,.034),(.2,.15,-.02,-.165,.03,.034),(1.10,.15,-.02,-.165,.028,.032),(1.38,.115,-.01,-.13,.022,.026),(1.62,.055,.0,-.055,.012,.015),(1.78,.008,.002,-.004,.003,.004)],'S')
    dao=[moi(tam,[(x,.2),(x+.10,.2),(x+.035,.105)],.2,'D',0,0) for x in(.24,.33,.42,.51)]
    dao+=[moi(tam,[(.24,.075),(.27,.095),(1.02,.095),(1.08,.07),(1.02,.045),(.27,.045)],.02,'D',q*.037,0) for q in(-1,1)];khoet(l,*dao)
    luoi([(.205,-.095,-.13,-.178,.0225,.0135),(1.10,-.095,-.13,-.178,.0225,.0135),(1.38,-.075,-.105,-.143,.018,.011),(1.62,-.028,-.045,-.066,.010,.006),(1.765,.0,-.004,-.010,.004,.003)],'P')
    bo('chan_tay');tam([(-.03,.25),(.03,.29),(.06,.27),(.055,-.2),(.10,-.31),(.06,-.335),(-.03,-.25)],.2,'S',vat=.02)
    bo('chuoi');S=lambda zt,zb,w:kit.mc(zt,zb,w,.55,.55,.24,.24)
    than([(-1.16,S(.15,-.15,.10)),(-1.02,S(.135,-.14,.105)),(-.72,S(.15,-.185,.12)),(-.42,S(.14,-.145,.112)),(-.14,S(.15,-.155,.115)),(-.03,S(.17,-.17,.115))],'N')
    for x,a,b,w in((-.22,.147,-.152,.114),(-.36,.142,-.146,.112),(-.50,.142,-.157,.114),(-.64,.146,-.172,.118),(-.78,.146,-.178,.119),(-.92,.14,-.158,.112)):
        than([(x-.04,S(a,b,w)),(x-.022,S(a+.022,b-.022,w+.018)),(x+.022,S(a+.022,b-.022,w+.018)),(x+.04,S(a,b,w))],'N')
    bo('doc');p=moi(tam,[(-1.14,.18),(-1.27,.165),(-1.36,.09),(-1.36,-.12),(-1.29,-.19),(-1.14,-.18)],.2,'S',0,.025);khoet(p,moi(tru,(-1.265,-.4,-.01),(-1.265,.4,-.01),.052,'D',8))

def cc2():
    """Rìu nhỏ: cán gỗ óc chó cong nhẹ, đầu thép rèn, búa vuông sau gáy, quấn dây ở chuôi."""
    bo('can');S=lambda zc,h,w:kit.mc(zc+h,zc-h,w,.5,.5,.28,.28)
    T=[(-1.78,-.15,.155,.095),(-1.66,-.125,.18,.105),(-1.5,-.08,.135,.092),(-1.1,-.015,.115,.082),(-.5,.035,.12,.085),(.2,.03,.13,.09),(.85,.0,.15,.09),(1.05,0,.155,.09),(1.6,0,.15,.085)]
    than([(x,S(a,h,w)) for x,a,h,w in T],'G');hop(1.605,0,.03,.24,.026,'P',vat=0)
    bo('quan')
    for k in range(9):
        x=-1.36+.068*k;t=(x+1.5)/.4;zc,h=(-.08+.065*t,.135-.02*t) if x<-1.1 else (-.015+.05*(x+1.1)/.6,.115)
        than([(x-.034,kit.no(S(zc,h,.087),.004)),(x-.014,kit.no(S(zc,h,.087),.032)),(x+.014,kit.no(S(zc,h,.087),.032)),(x+.034,kit.no(S(zc,h,.087),.004))],'DA')
    bo('dau');c=1.33
    def m8(x0,x1,w,v=.3): d=(x1-x0)*.13;return [(x0+d,-w),(x1-d,-w),(x1,-w*(1-v)),(x1,w*(1-v)),(x1-d,w),(x0+d,w),(x0,w*(1-v)),(x0,-w*(1-v))]
    thanz([(.43,m8(c-.13,c+.13,.10)),(.40,m8(c-.15,c+.15,.118)),(.27,m8(c-.15,c+.15,.118)),(.17,m8(c-.20,c+.20,.142)),(-.17,m8(c-.20,c+.20,.142)),(-.29,m8(c-.13,c+.17,.10)),(-.52,m8(c-.16,c+.23,.068)),(-.68,m8(c-.27,c+.27,.054)),(-.80,m8(c-.40,c+.30,.042))],'S')
    bo('mep');P=[(c-.40,-.80),(c+.30,-.80),(c+.355,-.945),(c+.2,-1.0),(c-.1,-1.02),(c-.36,-1.0),(c-.52,-.945)]
    bm=bmesh.new();k=[(c-.33,.034),(c+.30,.034)];A=[[bm.verts.new((x,q*.040,-.80)) for x in(c-.395,c+.295)] for q in(-1,1)];E=[bm.verts.new((x,0,z)) for x,z in P[2:]]
    bm.faces.new((A[0][0],A[0][1],A[1][1],A[1][0]))
    for q in(0,1):
        a,b=A[q];F=[(b,E[0],E[1]),(b,E[1],a),(a,E[1],E[2]),(a,E[2],E[3]),(a,E[3],E[4])]
        for f in F: bm.faces.new(f if q else f[::-1])
    bm.faces.new((A[0][1],A[1][1],E[0]));bm.faces.new((A[1][0],A[0][0],E[4]));_xong(bm,'P')

def cc3():
    """Xẻng gấp: lưỡi thép dập gân, một cạnh răng cưa, khớp gập có vòng khóa, tay cầm tam giác."""
    O=[(1.02,.17),(1.08,.40),(1.22,.52),(1.95,.50),(2.32,.36),(2.62,.0),(2.32,-.36),(1.95,-.50),(1.22,-.52),(1.08,-.40),(1.02,-.17)]
    I=[(1.16,.13),(1.22,.28),(1.32,.37),(1.90,.35),(2.17,.24),(2.38,.0),(2.17,-.24),(1.90,-.35),(1.32,-.37),(1.22,-.28),(1.16,-.13)]
    bo('luoi');bm=bmesh.new();n=len(O);t=.035
    L=[[bm.verts.new((x,y,z)) for x,z in Q] for Q,y in((O,-.03),(I,.07),(O,-.03+t),(I,.07+t))]
    bm.faces.new(L[1]);bm.faces.new(L[3][::-1])
    for a,b,f in((0,1,1),(2,3,0),(0,2,0)):
        for j in range(n):
            q=(L[a][j],L[a][(j+1)%n],L[b][(j+1)%n],L[b][j]);bm.faces.new(q if f else q[::-1])
    l=_xong(bm,'QX');khoet(l,*[moi(tam,[(x-.05,.6),(x+.05,.6),(x+.0,.455)],.3,'D',0,0) for x in[1.32+.098*i for i in range(7)]])
    than([(1.0,[(.075,.09),(.075,-.09),(.03,-.11),(.03,.11)]),(1.5,[(.05,.055),(.05,-.055),(.03,-.075),(.03,.075)]),(2.0,[(.065,.015),(.065,-.015),(.055,-.03),(.055,.03)])],'QX') if 0 else None
    tam([(1.0,.10),(1.5,.065),(2.0,.025),(2.0,-.025),(1.5,-.065),(1.0,-.10)],.055,'QX',y=.05,vat=.018)
    tam([(2.03,-.47),(2.35,-.36),(2.655,.0),(2.35,.36),(2.03,.47),(2.02,.43),(2.31,.325),(2.59,.0),(2.31,-.325),(2.02,-.43)],.05,'P',y=-.012,vat=0)
    bo('khop');hop(.92,0,.34,.26,.2,'S',vat=.035);kit.chot(.92,0,.1,.075,'P',.03);[tru((x,-.14,z),(x,-.05,z),.028,'P',6) for x,z in((1.1,.07),(1.1,-.07))]
    bo('vong_khoa');kit.tien([(.50,.125),(.53,.155),(.74,.155),(.77,.125)],'S',10);[tru((.53,.15*math.cos(R(36*i)),.15*math.sin(R(36*i))),(.74,.15*math.cos(R(36*i)),.15*math.sin(R(36*i))),.022,'S',5) for i in range(10)]
    bo('can');kit.tien([(-1.75,.105),(.55,.105)],'QO',8);kit.tien([(-.10,.122),(-.06,.128),(.0,.128),(.04,.122)],'S',8);kit.tien([(-1.62,.135),(-1.35,.135),(-1.30,.115)],'S',8)
    bo('tay_cam');g=moi(tam,[(-1.60,.13),(-1.78,.24),(-2.32,.46),(-2.46,.42),(-2.50,.30),(-2.50,-.30),(-2.46,-.42),(-2.32,-.46),(-1.78,-.24),(-1.60,-.13)],.2,'N',0,.035);khoet(g,moi(tam,[(-1.86,.13),(-2.27,.31),(-2.33,.27),(-2.33,-.27),(-2.27,-.31),(-1.86,-.13)],.5,'D',0,0))
    for z in(-.2,-.1,0,.1,.2): tam([(-2.34,z-.022),(-2.34,z+.022),(-2.49,z+.022),(-2.49,z-.022)],.225,'N',vat=.008)
    kit.chot(-1.68,0,.1,.04,'P',.02)

# tháo rời: hướng tách từng bộ phận
_N={'dau_ngoi':(0,0,.32),'mo_vit':(.42,0,.32),'chot':(.0,-.55,.42)}
THAO=dict(nm2=_N,nm4=dict(_N,nap=(0,0,.14)),nm6={'vo':(0,0,.28),'loi':(0,0,1.25),'nap':(0,0,1.42),'dau_ngoi':(0,0,1.6),'mo_vit':(.42,0,1.6),'chot':(0,-.55,1.75)},nm8=dict(_N,van=(0,0,.16)),
  nm7={'nhan':(.0,-.5,0),'gie':(0,0,.45),'day_buoc':(0,0,.2)},nm1={'bang_keo':(0,0,0),'day_chay':(0,0,.25)})
TEN=['nm1','nm2','nm3','nm4','nm5','nm6','nm7','nm8','cc1','cc2','cc3']

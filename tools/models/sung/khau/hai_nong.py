"""Khẩu 8: súng săn hai nòng ngang, bẻ gập quanh chốt bản lề. Nòng dài 480 mm kể từ mặt vách chắn, cả khẩu với báng gỗ dài khoảng 910 mm.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/08-hai-nong.png); không lấy từ khẩu nào khác.
Máy ảnh của ảnh mẫu: lệch 32,7 độ, chúc 22,7 độ, chiếu song song. Tìm từ chiều dài nòng và hướng bề ngang của hai miệng nòng;
bản đầu lấy 38/17 độ nên mọi số đo ngang bị sai, bản này đọc lại toàn bộ.
z = 0 là trục hai nòng, y = 0 giữa hai nòng, mặt vách chắn (đuôi nòng) ở x = 0,28. Chất: S thép, P thép sáng, D đen, R_go gỗ, R_nhua nhựa, R_den thép sẫm, R_de cao su.
Bộ phận gốc: khung (vách chắn, máng bản lề, má, tấm khóa, hai đuôi, vòng cò), co (hai cò), can_mo (cần mở), nong (hai nòng, gân, mấu).
Phụ kiện: bang_go, bang_ngan, bang_nhua; op_go, op_nhua; nong_ngan; dau_ong_siet, dau_ham_giat; kinh_thanh_ngam. Kính chấm đỏ: dùng chung (phu_kien_chung).

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu không có búa ngoài: đây là súng búa trong, cần mở nằm trên đuôi. Giao việc ghi "hai búa": không dựng, theo ảnh.
- Ốp tay trong ảnh chỉ rộng khoảng 43 mm, hẹp hơn hai nòng (59 mm): ở đây nới ra 67 mm để ôm được hai nòng.
- Thanh ngắm mỏng và thấp hơn ảnh mẫu, hai chân nhỏ ôm lưng hai nòng (luật lắp phụ kiện), nên bóng dáng chỉ trùng 60%.
- Mặt thép ngửa lên trời sáng hơn ảnh mẫu nhiều (phòng chụp chung); mặt hông thì khớp.
- ĐANG DỞ (25/12, tạm dừng chờ hướng dẫn mới): chưa chụp bản cuối, bảng docs/design/model/sung/hai_nong.png vẫn là bản cũ đã bị trả lại.
- Hãm giật trong ảnh to hơn khoảng cách hai nòng một chút: làm nhỏ lại 6% để hai chiếc không xuyên nhau.
- Mặt ca rô có ô to hơn ảnh mẫu để giữ số tam giác.
- Nòng ngắn chỉ dài 200 mm theo ảnh mẫu, ngắn hơn ốp tay, nên cấu hình nòng ngắn không có ốp.
- Kính chung không lắp thẳng lên súng hai nòng: cần thanh ngắm (kinh_thanh_ngam) làm đế. Đầu nòng chung (giảm thanh) không lắp được hai nòng, nên GAN không có 'dau'."""
from kit import *
import kit,math,sys,bmesh
import phu_kien_chung as C
from mathutils import Vector
from mathutils.bvhtree import BVHTree

T='R_thep';TD='R_den'           # thép của khẩu này, ngả ấm như ảnh mẫu; thép sẫm cho thanh ngắm
XD=.28                     # mặt vách chắn = đuôi nòng
XN,XN_NGAN=5.1,2.26        # đầu nòng dài, đầu nòng ngắn
RD,RN,LONG=.148,.138,.11   # bán kính đoạn buồng đạn, đoạn thân nòng, lòng nòng
YD,YN=.16,.155             # tâm nòng lệch ngang ở đuôi, ở thân
HINGE=(.963,-.314)         # chốt bản lề (x, z), trục Y
DB=.08                     # báng áp sát khung thêm bấy nhiêu so với số đọc trên ảnh
LAP=dict(xn=XN)            # đầu nòng của cấu hình đang dựng, cho phụ kiện đầu nòng

# ---------------- phép dựng riêng của khẩu ----------------
def vuot(vong_,m,dau=True,cuoi=True):
    """Thân nối các vòng điểm 3D cùng số đỉnh (vòng không cần nằm trong một mặt phẳng)."""
    bm=bmesh.new();R=[[bm.verts.new(p) for p in v] for v in vong_];n=len(R[0])
    if dau: bm.faces.new(R[0])
    if cuoi: bm.faces.new(R[-1][::-1])
    for a,b in zip(R,R[1:]):
        for j in range(n):
            q=(a[j],a[(j+1)%n],b[(j+1)%n],b[j])
            if (q[0].co-q[2].co).length<=(q[1].co-q[3].co).length: bm.faces.new((q[0],q[1],q[2]));bm.faces.new((q[0],q[2],q[3]))
            else: bm.faces.new((q[0],q[1],q[3]));bm.faces.new((q[1],q[2],q[3]))
    return kit._xong(bm,m)
def doi(s): return s+[(-y,z) for y,z in s[::-1]]          # nửa mặt cắt (y > 0, từ trên xuống) thành mặt cắt kín đối xứng
def duong_gan(ds,m):
    """Thân đối xứng dựng từ các đường gờ chạy dọc: ds = [[(x, y, z), ...], ...], từ gờ trên xuống gờ dưới, nửa y > 0.
    Mỗi đường có trạm riêng, nên các mảng phẳng gãy đúng chỗ như ảnh mẫu thay vì theo lát cắt đều."""
    bm=bmesh.new();L=[[bm.verts.new(p) for p in d] for d in ds];L+=[[bm.verts.new((x,-y,z)) for x,y,z in d] for d in ds[::-1]];n=len(L)
    for a,b in zip(L,L[1:]+L[:1]):
        i=j=0
        while i<len(a)-1 or j<len(b)-1:
            di=(a[i+1].co-b[j].co).length if i<len(a)-1 else 9e9;dj=(a[i].co-b[j+1].co).length if j<len(b)-1 else 9e9
            if di<=dj: bm.faces.new((a[i],a[i+1],b[j]));i+=1
            else: bm.faces.new((a[i],b[j+1],b[j]));j+=1
    bm.faces.new([d[0] for d in L]);bm.faces.new([d[-1] for d in L][::-1]);return kit._xong(bm,m)
def tam_canh(lech=10,vat=5,n=8):
    """Góc các đỉnh của ống tám cạnh có góc vát nhỏ (độ, từ phương đứng ra phía ngoài súng): mặt phẳng rộng, cạnh bắt sáng."""
    return [math.radians(lech+360/n*i+s*vat) for i in range(n) for s in(-1,1)]
def ong_tien(bd,m,sy,goc=None,kin=True):
    """Ống tiện theo bd = [(x, bán kính, y tâm)], góc lật gương theo bên nòng (sy). Đi hết mặt ngoài rồi vòng vào lòng thì được ống rỗng."""
    goc=goc or tam_canh();return vuot([[(x,sy*(y+r*math.sin(a)),r*math.cos(a)) for a in goc] for x,r,y in bd],m,kin,kin)
TRON=[math.radians(10+45*i) for i in range(8)]        # tám cạnh trơn cho món đầu nòng
def ca_ro(than_,mep_a,mep_b,lom,nu,nv,m,h=.009):
    """Mảng ca rô nổi ôm theo mặt hông của than_, cả hai bên. mep_a, mep_b: hai mép (x, z) chạy từ đầu trước tới đầu sau; lom: khía chữ V ở đầu trước, sau."""
    me=than_.data;bv=BVHTree.FromPolygons([v.co for v in me.vertices],[p.vertices for p in me.polygons])
    def di(P,t):
        P=[Vector(p) for p in P];L=[(b-a).length for a,b in zip(P,P[1:])];s=t*sum(L)
        for a,b,l in zip(P,P[1:],L):
            if s<=l+1e-9: return a+(b-a)*(s/l)
            s-=l
        return P[-1]
    for sy in(-1,1):
        bm=bmesh.new();G=[];D=[]
        for i in range(nu+1):
            u=i/nu;g=[]
            for j in range(nv+1):
                v=j/nv;p=di(mep_a,u)*(1-v)+di(mep_b,u)*v;k=1-abs(2*v-1);p=p+Vector(lom[0])*k*(1-u)**3+Vector(lom[1])*k*u**3
                q=bv.ray_cast(Vector((p.x,sy*2,p.y)),Vector((0,-sy,0)))[0];y=q.y if q is not None else sy*.1
                g.append((p.x,y,p.y))
            G.append(g)
        V=[[bm.verts.new((x,y+sy*.003,z)) for x,y,z in g] for g in G]
        for i in range(nu):
            for j in range(nv):                                                    # mỗi ô một chóp thấp
                q=(V[i][j],V[i+1][j],V[i+1][j+1],V[i][j+1]);c=sum((k.co for k in q),Vector())/4;t=bm.verts.new((c.x,c.y+sy*h,c.z))
                for a in range(4): bm.faces.new((q[a],q[(a+1)%4],t))
        vien=[(i,0) for i in range(nu)]+[(nu,j) for j in range(nv)]+[(i,nv) for i in range(nu,0,-1)]+[(0,j) for j in range(nv,0,-1)]
        W_=[bm.verts.new((G[i][j][0],G[i][j][1]-sy*.03,G[i][j][2])) for i,j in vien];n=len(vien)
        for a in range(n):
            b=(a+1)%n;bm.faces.new((V[vien[a][0]][vien[a][1]],V[vien[b][0]][vien[b][1]],W_[b],W_[a]))
        bm.faces.new(W_);kit._xong(bm,m)

# ---------------- khung ----------------
def khung():
    bo('khung')
    # vai ôm đuôi hai nòng: trước theo cạnh nòng, sau thu về cổ khung
    s1=doi([(.115,.188),(.205,.166),(.302,.095),(.326,-.03),(.262,-.14),(.13,-.17)])
    than([(-.09,doi([(.06,.05),(.09,.045),(.12,.02),(.13,-.06),(.12,-.12),(.08,-.15)])),(-.03,doi([(.075,.1),(.12,.09),(.17,.055),(.19,-.03),(.18,-.13),(.1,-.16)])),
          (.06,doi([(.1,.163),(.17,.145),(.25,.085),(.28,-.02),(.25,-.13),(.12,-.165)])),(.15,s1),(XD-.004,s1)],T)
    # máng bản lề: khối giữa, xẻ rãnh cho mấu nòng, mũi tròn quanh chốt
    o=moi(tam,[(-.03,-.1),(.3,-.155),(.985,-.155),(1.06,-.19),(1.112,-.25),(1.128,-.32),(1.1,-.4),(1.04,-.435),(.75,-.445),(.1,-.483),(-.03,-.492)],.54,T,0,.01)
    khoet(o,moi(hop,.65,-.2,.74,.44,.15,T,0,0))
    for sy in(-1,1):
        tam([(.6,-.17),(.985,-.165),(1.05,-.196),(1.092,-.25),(1.105,-.31),(1.08,-.39),(1.03,-.418),(.6,-.44)],.02,T,sy*.276,0)   # tấm quanh chốt
        tam([(-.036,.062),(.075,.1),(.085,.02),(.115,-.05),(.16,-.108),(.23,-.162),(.30,-.192),(.38,-.208),(.5,-.206),(.664,-.187),(.715,-.225),(.742,-.29),(.745,-.33),(.725,-.38),(.685,-.428),(.158,-.47),(-.04,-.484)],.05,T,sy*.277,.01)   # má ôm sườn nòng
        tam([(-.47,-.23),(-.452,-.193),(-.42,-.163),(-.373,-.135),(-.213,-.048),(-.02,-.004),(-.02,-.39),(-.261,-.354),(-.43,-.283),(-.462,-.258)],.03,T,sy*.225,.008)   # tấm khóa, đuôi tròn
        tru((-.355,sy*.23,-.222),(-.355,sy*.254,-.222),.028,T,8);tru((.062,sy*.29,-.365),(.062,sy*.316,-.365),.027,T,8)
    chot(HINGE[0],HINGE[1],.286,.05,T,.022,8)                                  # chốt bản lề
    tam([(-.02,-.05),(-.2,-.07),(-.36,-.12),(-.42,-.2),(-.42,-.33),(-.3,-.42),(-.2,-.5),(-.02,-.52)],.4,T,0,0)      # lõi khung giữa hai tấm khóa
    # đuôi trên, đuôi dưới (luồn vào báng), cột nối
    tam([(-.02,.055),(-.19,-.022),(-.4,-.045),(-.607,-.08),(-1.009,-.215),(-1.331,-.327),(-1.751,-.492),(-1.765,-.545),(-1.45,-.44),(-1.138,-.372),(-.848,-.284),(-.527,-.186),(-.366,-.134),(-.189,-.096),(-.02,-.09)],.15,T,0,.01)
    tam([(-.02,-.47),(-.19,-.53),(-.527,-.545),(-.769,-.585),(-.978,-.632),(-1.172,-.712),(-1.389,-.805),(-1.384,-.856),(-1.17,-.79),(-.978,-.715),(-.656,-.642),(-.415,-.6),(-.19,-.6),(-.02,-.565)],.15,T,0,.01)
    tam([(-.945,-.26),(-.86,-.24),(-.805,-.62),(-.89,-.64)],.08,T,0,0)
    tam([(-1.05,-.24),(-1.0,-.2),(-.884,-.139),(-.85,-.098),(-.8,-.082),(-.735,-.09),(-.65,-.085),(-.64,-.1),(-.7,-.14)],.1,T,0,.01)   # nút an toàn
    dai([(-1.08,-.735),(-.955,-.722),(-.87,-.745),(-.812,-.79),(-.755,-.87),(-.68,-.96),(-.545,-1.018),(-.37,-1.03),(-.225,-1.0),(-.115,-.945),(-.025,-.878),(.038,-.8),(.055,-.7),(.03,-.61),(-.01,-.52)],.036,.14,T)   # vòng cò: dải mỏng, rộng bản
    bo('co')                                                                   # hai cò cong: trước bắn nòng phải, sau bắn nòng trái
    tam([(-.435,-.6),(-.62,-.6),(-.63,-.69),(-.655,-.783),(-.632,-.89),(-.596,-.942),(-.566,-.944),(-.592,-.88),(-.603,-.83),(-.574,-.736),(-.5,-.69)],.05,T,0,0)
    tam([(-.33,-.6),(-.412,-.6),(-.415,-.7),(-.425,-.804),(-.4,-.895),(-.362,-.955),(-.328,-.93),(-.36,-.865),(-.37,-.763),(-.34,-.68)],.05,T,0,0)
    bo('can_mo')                                                               # cần mở nằm trên khung, gạt sang phải để bẻ nòng
    tam([(-.612,.01),(-.61,.05),(-.592,.083),(-.555,.112),(-.51,.128),(-.468,.124),(-.43,.1),(-.395,.07),(-.35,.056),(-.3,.05),(-.33,.008),(-.4,.004),(-.45,-.025),(-.5,-.05),(-.555,-.052),(-.595,-.03)],.13,T,0,.014)
    than([(-.36,doi([(.035,.06),(.06,.045),(.06,.012)])),(-.14,doi([(.05,.09),(.075,.075),(.075,.03)])),(.0,doi([(.05,.15),(.075,.135),(.075,.07)])),(.09,doi([(.045,.192),(.065,.18),(.065,.13)])),(.15,doi([(.03,.206),(.045,.195),(.045,.17)]))],T)

# ---------------- nòng ----------------
def nong(ten='nong',xn=XN,xb=1.085,ngan=False):
    bo(ten)
    for sy in(-1,1):
        ong_tien([(XD,RD-.006,YD),(XD+.012,RD,YD),(xb-.012,RD,YD),(xb,RN,YN),(xn-.012,RN,YN),(xn,RN-.008,YN),(xn,LONG+.004,YN),(xn-.35,LONG-.004,YN)],T,sy)
        ong_tien([(xn-.352,LONG,YN),(xn-.34,LONG,YN)],'D',sy,TRON)                   # đáy lòng nòng
    # gân ngắm nổi, thon dần về đầu nòng; hai bên là rãnh sâu với nòng
    g=lambda w,t:doi([(w,t),(w,t-.028),(.026,t-.034),(.026,-.02)]);than([(XD,g(.088,.174)),(xn-.04,g(.05,.158))],TD)
    than([(XD,doi([(.05,.0),(.05,-.105)])),(xn-.05,doi([(.05,.0),(.05,-.095)]))],T)     # gân dưới
    tru((xn-.09,0,.15),(xn-.09,0,.175),.013,'P',6);cau((xn-.09,0,.184),.02,'P',6,4)        # đầu ruồi hạt
    # hai mấu có móc dưới đuôi nòng, lọt vào rãnh máng; mấu sau ôm chốt bản lề
    tam([(.31,-.08),(.31,-.2),(.36,-.2),(.36,-.27),(.33,-.29),(.33,-.38),(.5,-.395),(.57,-.35),(.57,-.29),(.53,-.27),(.53,-.08)],.13,T,0,.008)
    tam([(.66,-.08),(.68,-.19),(.73,-.25),(.71,-.38),(.86,-.415),(.99,-.38),(1.0,-.3),(.9,-.3),(.88,-.27),(.92,-.235),(.98,-.235),(1.0,-.08)],.13,T,0,.008)
    if ngan: tam([(1.5,-.09),(1.5,-.27),(1.66,-.285),(1.67,-.09)],.12,T,0,.01)
    else: tam([(2.12,-.08),(2.145,-.263),(2.158,-.342),(2.234,-.354),(2.298,-.31),(2.438,-.232),(2.46,-.08)],.1,T,0,.01)   # móc giữ ốp

# ---------------- báng ----------------
HONG=.2                    # các gờ hông đọc trên ảnh với nửa dày này; mỏng hơn thì dời lại cho đúng điểm ảnh
def g(ds):
    """Đường gờ đọc từ ảnh: (x, z, nửa dày) -> (x, y, z), dời theo tia nhìn khi nửa dày khác HONG."""
    r=[]
    for x,z,w in ds: e=HONG-w;r.append((x-.6416*e+DB,w,z-.4965*e))
    return r
def g0(ds,w): return [(x+DB,w,z) for x,z in ds]           # gờ trên, gờ dưới (đọc ở giữa súng)
def dau_bang(lui=0,no_=0):
    """Vòng tám điểm chỗ gỗ gặp chụp thép: lui về sau ở trên và dưới, lồi ra trước ở hông."""
    s=[(-.74,.105,-.098),(-.735,.187,-.232),(-.655,.187,-.3),(-.655,.187,-.56),(-.73,.187,-.66),(-.72,.1,-.795)]
    return [(x+DB+lui,y+no_*(1 if y>.15 else .5),z+(no_ if i==0 else -no_ if i==5 else 0)) for i,(x,y,z) in enumerate(s)]
def nap_bang():
    """Chụp thép đầu báng, ôm khít gỗ; lỗ chữ thập nhận hai đuôi khung."""
    a=dau_bang(0,.006);kin_=lambda v:v+[(x,-y,z) for x,y,z in v[::-1]]
    f=[(.105,-.076),(.189,-.19),(.189,-.3),(.189,-.5),(.189,-.6),(.1,-.7)]
    o=moi(vuot,[kin_(a),kin_([(-.52+DB,y,z) for y,z in f]),kin_([(-.5+DB,y-.018,z+(-.012 if z>-.35 else .012)) for y,z in f])],T)
    x=-.5+DB;khoet(o,moi(hop,x,-.39,.14,.5,.1,'D',0,0));khoet(o,moi(hop,x,-.4,.14,.2,.2,'D',0,0))
    hop(x-.075,-.39,.012,.51,.21,'D',0,0)
def de_bang(rows,m='R_de'):
    """Đế cao su đuôi báng: hai vòng (x, y, z), nhỉnh hơn thân báng một chút."""
    k=lambda v:v+[(x,-y,z) for x,y,z in v[::-1]]
    a,b=rows;vuot([k(a),k(b)],m)
def khoen(x,z):
    """Khoen dây đeo: chân cắm và vòng tam giác."""
    x+=DB;tru((x,0,z+.05),(x,0,z-.07),.03,T,4)
    P=[(x-.045,z-.075),(x+.045,z-.075),(x+.075,z-.12),(x-.03,z-.235),(x-.085,z-.225)];dai(P,.022,.03,T,0,True)
def bang_go():
    bo('pk_bang_go');w=.165
    B=dau_bang();xs=-4.0
    top=g0([(xs,-.517),(-2.07,-.368),(-1.86,-.475),(-1.71,-.478),(-1.62,-.449),(-1.29,-.301),(-1.0,-.178)],.07)+[B[0]]
    l2=g([(xs,-.7,.165),(-3.2,-.6,.165),(-2.62,-.522,.16),(-2.4,-.49,.16),(-2.24,-.59,.115),(-1.95,-.5,.11),(-1.75,-.54,.12),(-1.5,-.4,.13),(-1.15,-.27,.14)])+[B[1]]
    l3=g([(xs,-.86,.2),(-3.3,-.7,.2),(-2.55,-.66,.196),(-2.1,-.665,.165),(-1.83,-.63,w),(-1.48,-.47,w),(-1.12,-.37,.17)])+[B[2]]
    l4=g([(xs,-1.57,.2),(-3.27,-1.34,.2),(-2.59,-1.07,.196),(-2.33,-1.0,.18),(-2.12,-1.22,w),(-1.76,-1.3,w),(-1.56,-.97,w),(-1.25,-.704,w),(-1.0,-.68,.17)])+[B[3]]
    l5=g([(xs,-1.8,.165),(-3.2,-1.5,.16),(-2.42,-1.19,.15),(-2.25,-1.27,.13),(-2.06,-1.4,.125),(-1.78,-1.4,.12),(-1.62,-1.12,.12),(-1.42,-.87,.125),(-1.15,-.76,.14)])+[B[4]]
    bot=g0([(xs,-1.921),(-2.42,-1.275),(-2.29,-1.285),(-2.22,-1.364),(-2.08,-1.449),(-1.82,-1.47),(-1.69,-1.406),(-1.64,-1.278),(-1.52,-1.047),(-1.43,-.938),(-1.3,-.856),(-1.13,-.814)],.07)+[B[5]]
    o=duong_gan([top,l2,l3,l4,l5,bot],'R_go')
    v=[d[0] for d in(top,l2,l3,l4,l5,bot)];de_bang(([(-4.17+DB+(-.0 if i in(1,2) else -.02 if i<4 else -.05),y*.97,z) for i,(x,y,z) in enumerate(v)],[(x-.0,y*1.04,z+(.008 if i==0 else -.008 if i==5 else 0)) for i,(x,y,z) in enumerate(v)]))
    s=lambda P:[(x-.022+DB,z-.017) for x,z in P]
    ca_ro(o,s([(-1.27,-.40),(-1.61,-.545),(-1.91,-.83),(-2.05,-1.17)]),s([(-1.24,-.691),(-1.6,-.915),(-1.78,-1.25)]),((-.21,-.09),(0,0)),8,3,'R_go')
    nap_bang();khoen(-3.38,-1.66);tang_go()
def tang_go():
    """Rãnh nhận đuôi trên, lộ trên sống cổ báng."""
    tam([(-1.3+DB,-.36),(-1.24+DB,-.268),(-1.0+DB,-.17),(-.76+DB,-.095),(-.76+DB,-.2)],.055,'D',0,0)
def bang_nhua():
    bo('pk_bang_nhua');w=.165;B=dau_bang();xs=-4.0
    top=g0([(xs,-.546),(-2.12,-.374),(-2.06,-.424),(-1.91,-.51),(-1.75,-.49),(-1.59,-.434),(-1.26,-.272),(-1.0,-.178)],.07)+[B[0]]
    l2=g([(xs,-.72,.165),(-3.2,-.6,.165),(-2.42,-.5,.158),(-2.26,-.6,.115),(-1.98,-.55,.11),(-1.78,-.56,.12),(-1.45,-.385,.13),(-1.15,-.27,.14)])+[B[1]]
    l3=g([(xs,-.88,.2),(-3.09,-.757,.2),(-2.43,-.667,.194),(-2.11,-.75,.168),(-1.83,-.66,w),(-1.46,-.48,w),(-1.12,-.37,.17)])+[B[2]]
    l4=g([(xs,-1.57,.2),(-3.19,-1.302,.2),(-2.4,-1.02,.192),(-2.27,-1.15,.17),(-2.16,-1.25,w),(-1.83,-1.32,w),(-1.62,-.97,w),(-1.27,-.7,w),(-1.0,-.68,.17)])+[B[3]]
    l5=g([(xs,-1.82,.165),(-3.2,-1.5,.16),(-2.4,-1.19,.15),(-2.29,-1.3,.13),(-2.1,-1.43,.125),(-1.84,-1.43,.12),(-1.68,-1.13,.12),(-1.45,-.87,.125),(-1.15,-.77,.14)])+[B[4]]
    bot=g0([(xs,-1.937),(-2.36,-1.265),(-2.28,-1.357),(-2.18,-1.429),(-1.98,-1.473),(-1.85,-1.461),(-1.72,-1.378),(-1.67,-1.219),(-1.59,-1.068),(-1.46,-.92),(-1.33,-.846),(-1.07,-.816)],.07)+[B[5]]
    o=duong_gan([top,l2,l3,l4,l5,bot],'R_nhua')
    v=[d[0] for d in(top,l2,l3,l4,l5,bot)];de_bang(([(-4.17+DB+(0 if i in(1,2) else -.02),y*.97,z) for i,(x,y,z) in enumerate(v)],[(x,y*1.04,z+(.008 if i==0 else -.008 if i==5 else 0)) for i,(x,y,z) in enumerate(v)]),'R_nhua')
    s=lambda P:[(x-.022+DB,z-.017) for x,z in P]
    ca_ro(o,s([(-1.25,-.39),(-1.62,-.535),(-1.91,-.745),(-2.09,-1.06)]),s([(-1.26,-.677),(-1.62,-.905),(-1.82,-1.25)]),((-.2,-.06),(0,0)),8,3,'R_nhua')
    nap_bang();tru((-3.3+DB,0,-1.6),(-3.3+DB,0,-1.72),.035,T,6);tru((-3.3+DB,-.035,-1.7),(-3.3+DB,.035,-1.7),.035,T,6);tang_go()
def bang_ngan():
    """Báng chỉ có tay cầm súng lục, uốn xuống."""
    bo('pk_bang_ngan');B=dau_bang()
    c=[((-.84,-.141),(-.74,-.803),.185),((-1.2,-.263),(-1.1,-.81),.17),((-1.59,-.409),(-1.41,-.862),.165),((-1.98,-.567),(-1.67,-.963),.165),((-2.24,-.708),(-1.85,-1.079),.17),((-2.42,-.88),(-1.96,-1.18),.17),
       ((-2.56,-1.06),(-2.03,-1.32),.165),((-2.64,-1.25),(-2.09,-1.45),.15),((-2.61,-1.38),(-2.2,-1.515),.11)]
    V=[B]
    for (x1,z1),(x2,z2),w in c[1:]:
        f=lambda t,y:(x1+(x2-x1)*t+DB,y,z1+(z2-z1)*t);V.append([f(0,.42*w),f(.13,.85*w),f(.36,w),f(.7,w),f(.9,.8*w),f(1,.4*w)])
    vuot([v+[(x,-y,z) for x,y,z in v[::-1]] for v in V],'R_go');nap_bang();tang_go()

# ---------------- ốp tay ----------------
XO=1.16                    # mép sau ốp tay, ngay trước mũi máng bản lề
def mang(zt,wt,zg,wg,zh,wh,zb,trong=.302):
    """Mặt cắt ốp hình máng thành mỏng: mép trên (wt, zt), gờ hông trên, gờ hông dưới, bụng; lòng tròn ôm hai nòng."""
    return doi([(trong-.004,zt),(wt,zt),(wg,zg),(wh,zh),(.2,zb+.035),(.08,zb)])[:6]+[(-y,z) for y,z in [(.08,zb),(.2,zb+.035),(wh,zh),(wg,zg),(wt,zt),(trong-.004,zt)]]+[(-trong,-.1),(-.22,-.235),(-.08,zb+.06),(.08,zb+.06),(.22,-.235),(trong,-.1)]
def op_go():
    bo('pk_op_go')
    s=[(XO+.07,mang(.05,.325,-.0,.34,-.28,.33,-.43)),(XO+.5,mang(.055,.32,-.085,.352,-.26,.335,-.445)),(XO+1.75,mang(.05,.32,-.09,.35,-.25,.33,-.44)),(XO+2.2,mang(.04,.32,-.05,.345,-.25,.325,-.425))]
    v=[[(x,y,z) for y,z in c] for x,c in s];c=mang(.02,.318,-.06,.335,-.24,.31,-.385);v.append([(XO+2.42-.3*max(0,z+.2),y,z) for y,z in c])
    o=vuot(v,'R_go')
    than([(XO,mang(.03,.32,-.01,.333,-.28,.322,-.41)),(XO+.07,mang(.03,.32,-.01,.333,-.28,.322,-.41))],TD)          # bản thép sau
    ca_ro(o,[(XO+.55,-.105),(XO+1.7,-.11)],[(XO+.55,-.25),(XO+1.7,-.245)],((.14,0),(-.14,0)),15,2,'R_go')
def op_nhua():
    bo('pk_op_nhua');M=mang
    s=[(XO,M(-.12,.325,-.17,.352,-.34,.34,-.425)),(XO+.08,M(.045,.325,-.17,.358,-.35,.345,-.445)),(XO+.5,M(.04,.325,-.17,.35,-.3,.33,-.42)),(XO+.58,M(.02,.316,-.17,.338,-.29,.322,-.415)),
       (XO+1.88,M(.015,.316,-.17,.336,-.29,.32,-.41)),(XO+1.94,M(.015,.32,-.17,.35,-.33,.335,-.435)),(XO+2.14,M(-.12,.308,-.17,.322,-.29,.305,-.37))]
    o=moi(than,s,'R_nhua')
    khoet(o,*[moi(hop,XO+x,-.09,.28,.055,.9,'R_nhua',0,0) for x in(.98,1.35,1.72)])     # ba khe gắn phụ kiện xuyên hai thành
    for x in(.52,.77,1.02,1.27,1.52):                                                    # năm gờ chống trượt ôm bụng
        c=doi([(.32,-.2),(.346,-.2),(.336,-.3),(.21,-.4),(.08,-.434)])[:-1]+[(-.32,-.2),(-.27,-.25),(-.12,-.38),(.12,-.38),(.27,-.25)];than([(XO+x,c),(XO+x+.07,c)],'R_nhua')

# ---------------- nòng ngắn, đầu nòng, thanh ngắm ----------------
def nong_ngan(): nong('pk_nong_ngan',XN_NGAN,1.0,True)
def dau_ong_siet():
    x=LAP['xn']
    for sy in(-1,1):
        bo('pk_dau_ong_siet'+('2' if sy>0 and BAY_DANG() else ''));y=YN;q=[(x-.27,.12,y)]
        for k in range(3): q+=[(x-.25+k*.083,.134,y),(x-.2+k*.083,.123,y)]              # ren, nằm trong nòng khi lắp
        q+=[(x,.142,y),(x+.29,.142,y),(x+.3,.134,y),(x+.38,.134,y),(x+.39,.146,y),(x+.7,.146,y),(x+.7,.114,y),(x+.1,.106,y)]
        o=ong_tien(q,T,sy,TRON);khoet(o,*[moi(hop,x+.69,0,.07,.045,.5,'D',sy*y,0),moi(hop,x+.69,0,.07,.5,.045,'D',sy*y,0)])   # bốn khía vặn ở miệng
        ong_tien([(x+.4,.112,y),(x+.41,.112,y)],'D',sy,TRON)                     # đáy tối
def dau_ham_giat():
    x=LAP['xn']-.15
    for sy in(-1,1):
        bo('pk_dau_ham_giat'+('2' if sy>0 and BAY_DANG() else ''));y=YN
        o=ong_tien([(x,.147,y),(x+.18,.147,y),(x+.215,.14,y),(x+.265,.152,y),(x+.855,.152,y),(x+.855,.124,y),(x+.2,.108,y)],T,sy,TRON)
        khoet(o,*[moi(hop,x+a,-.012,b,.125,.6,'D',sy*y,0) for a,b in((.42,.19),(.65,.1))],*[moi(tam,[(x+a-.04,.07),(x+a-.04,.3),(x+a+.04,.3),(x+a+.04,.07)],.07,'D',sy*y,0) for a in(.35,.5,.65)])
def kinh_thanh_ngam():
    """Thanh ngắm mỏng nằm sát gân nòng, hai chân nhỏ ôm lưng hai nòng. Lắp kính thì hai thước ngắm tháo ra để không che kính."""
    bo('pk_kinh_thanh_ngam');x=.45;z=.17
    de=doi([(.07,z+.045),(.115,z+.03),(.115,z+.002)]);tr=lambda t:doi([(.062,z+t),(.08,z+t-.016),(.08,z+.03)])
    o=moi(than,[(x+.02,tr(.115)),(x+.33,tr(.115)),(x+.34,tr(.13)),(x+2.0,tr(.13)),(x+2.02,tr(.115)),(x+2.1,tr(.115))],TD)
    khoet(o,*[moi(hop,x+(a+b)/2,z+.078,b-a,.045,.4,'D',0,0) for a,b in((.55,1.0),(1.13,1.6))],*[moi(hop,x+(a+b)/2,z+.14,b-a,.1,.055,'D',0,0) for a,b in((.52,1.03),(1.1,1.62))])
    than([(x,de),(x+2.1,de)],TD)                                              # đế đuôi én
    if not LAP.get('kinh'):
        for sy in(-1,1): tam([(x,z+.05),(x,z+.17),(x+.03,z+.195),(x+.07,z+.195),(x+.13,z+.11),(x+.13,z+.05)],.058,TD,sy*.05,.008)   # thước ngắm sau: hai tai, khe giữa
        tam([(x+1.76,z+.11),(x+1.8,z+.19),(x+1.86,z+.205),(x+1.9,z+.2),(x+1.98,z+.11)],.045,TD,0,.006)                           # đầu ruồi
    chan=doi([(.11,z+.008),(.2,z-.0),(.262,z-.06),(.262,z-.1)])[:8]+[(-.235,z-.105),(-.2,z-.04),(-.095,z-.02),(.095,z-.02),(.2,z-.04),(.235,z-.105)]
    for a in(.24,1.5):
        than([(x+a,chan),(x+a+.24,chan)],TD)
        for sy in(-1,1): tru((x+a+.12,sy*.24,z-.05),(x+a+.12,sy*.278,z-.06),.032,TD,8)
def kinh_phan_xa():
    """Kính phản xạ dùng chung, đặt trên thanh ngắm."""
    bo('pk_kinh_phan_xa');C.lap('phan_xa',GAN['kinh'])
GAN={'kinh':(1.27,0,.3)}     # đỉnh thanh ngắm; chỉ có khi lắp kinh_thanh_ngam. Không có 'dau': đầu nòng chung không lắp được hai nòng.

PK=dict(bang_go=bang_go,bang_ngan=bang_ngan,bang_nhua=bang_nhua,op_go=op_go,op_nhua=op_nhua,nong_ngan=nong_ngan,dau_ong_siet=dau_ong_siet,dau_ham_giat=dau_ham_giat,
        kinh_thanh_ngam=kinh_thanh_ngam,kinh_phan_xa=kinh_phan_xa,dau_ong_siet2=lambda:0,dau_ham_giat2=lambda:0)   # ...2: chiếc thứ hai, chỉ tách khi bày rời
TEN_KHAU='Súng săn hai nòng bẻ gập'
DAI=9.7
CAU_HINH={'mac_dinh':['bang_go','op_go'],'nong_ngan':['bang_ngan','nong_ngan','dau_ham_giat'],'chien_thuat':['bang_nhua','op_nhua','dau_ong_siet','kinh_thanh_ngam','kinh_phan_xa'],'tran':[]}
VAT_LIEU_RIENG={'R_go':dict(ten='Warm Walnut',kieu='go',mau='66412F',mau2='774D39'),'R_thep':dict(ten='Warm Satin Gunmetal',kieu='thep',mau='777674'),'R_den':dict(ten='Blackened Steel',kieu='thep',mau='4A4B4D'),'R_nhua':dict(ten='Charcoal Polymer',kieu='nhua',mau='3A3C3D'),'R_de':dict(ten='Brown Rubber Pad',kieu='nhua',mau='52463F')}

def dung(ds):
    ngan='nong_ngan' in ds;LAP['xn']=XN_NGAN if ngan and not BAY_DANG() else XN;LAP['kinh']='kinh_phan_xa' in ds
    khung()
    if not ngan or BAY_DANG(): nong()
    for p in ds:
        if ngan and p.startswith('op_') and not BAY_DANG(): continue           # nòng ngắn hơn ốp: không lắp ốp
        PK[p]()
def BAY_DANG():
    """Đang chụp kiểu 'so' (bày rời mọi phụ kiện như ảnh mẫu)."""
    return len(sys.argv)>2 and sys.argv[0].endswith('chup.py') and sys.argv[2]=='so'
THAO=dict(nong=(1.3,0,1.0),op=(.2,0,-1.2),dau=(2.6,0,1.0),kinh=(1.3,0,2.0),bang=(-1.7,0,0),can_mo=(0,0,.75),co=(0,0,-1.3))
# Bẻ gập: nòng và mọi thứ gắn trên nòng (ốp, đầu nòng, thanh ngắm, kính) xoay 32 độ quanh chốt bản lề (trục Y); cần mở gạt sang phải quanh trục đứng.
BAN_LE=dict(tam=(HINGE[0],0,HINGE[1]),truc=(0,1,0),xoay=32)
MO=dict(nong=BAN_LE,op=BAN_LE,dau=BAN_LE,kinh=BAN_LE,can_mo=dict(tam=(.05,0,0),truc=(0,0,1),xoay=32))
# Máy ảnh của ảnh mẫu (1344 x 756). Mốc a: tâm giữa hai miệng nòng; b: điểm trên trục nòng cách a 5,1 đơn vị về sau.
ANH_MAU=dict(co=(1344,756),yaw=32.7,pitch=22.7,xa=400.0,nhin=(2.5,0,0),a=(5.1,0,0),b=(0,0,0),pa=(979.8,448.5),pb=(580,349.3),luoi=(-2.4,5.2,-1.2,.6),
             den=((1.5,0,0),10),vung_than=(430,320,1000,480))
# Kiểu chụp "so": mỗi phụ kiện bày rời đúng chỗ trong ảnh mẫu: (điểm trên súng khi lắp, điểm ảnh tương ứng)
_CB=(-.5+DB,0,-.075)
BAY={'bang_go':(_CB,(367.8,158.3)),'bang_ngan':(_CB,(337.1,307.9)),'bang_nhua':(_CB,(355.2,457.8)),
     'op_go':((XO,0,-.03),(900.6,168.8)),'op_nhua':((XO,0,-.02),(858.7,256)),'nong_ngan':((XN_NGAN,0,0),(1270.2,414.6)),
     'dau_ong_siet':((XN+.7,-YN,0),(1159,476)),'dau_ong_siet2':((XN+.7,YN,0),(1138,507)),'dau_ham_giat':((XN+.705,-YN,0),(1112,563)),'dau_ham_giat2':((XN+.705,YN,0),(1090,593)),'kinh_thanh_ngam':((.45,0,.3),(620,167))}

"""Khẩu số 4 trong 20 khẩu: tiểu liên báng gập, băng đạn cắm trong tay cầm (Uzi là tên làm việc; tên trong game đặt sau).
Bản 2. Mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY (thiet-ke-2/sung/20-khau/anh-mau/04-uzi.png) qua máy ảnh ANH_MAU; phụ kiện bày rời
đo cùng máy ảnh, lấy đầu nối làm mốc. Bề dày ngang suy từ độ lệch giữa mép gần và mép xa của cùng một chi tiết trong ảnh (hai tai thước ngắm,
hai mép vòng cò, mặt trên thân), nên chắc hơn số ước, nhưng vẫn là số suy ra.
x = 0 ở mặt sau thân máy; miệng nòng ngắn x = 4,4 (súng thật cùng loại dài khoảng 440 mm không kể báng); z = 0 là trục nòng.
Bộ phận gốc: than, khop_day (khớp đuôi có khoen dây đeo), nap, khoa_nong, khung_co, op_tay_cam, co, an_toan, oc_nong, nong.
Phụ kiện: bang_gap (cùng bang_gap_khung là phần gập được), bang_go, bang_rut; dan_ngan, dan_vua, dan_dai; op_gan, op_ray; nong_dai.
Kính, giảm thanh, chụp lửa lấy ở phu_kien_chung.py, khẩu này chỉ khai chỗ gắn trong GAN.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Khía nhám của ốc nòng và núm lên đạn chỉ là mặt thoi thưa, ảnh mẫu khía mịn hơn nhiều (giữ thưa để khỏi vượt trần tam giác).
- Ốp ray có 10 răng mỗi hàng, ảnh mẫu 12; hai đầu lỗ thoát nhiệt là vát phẳng, ảnh mẫu bo tròn (trần 800 tam giác một phụ kiện).
- Ốp gân có 22 gân mỗi bên, ảnh mẫu dày hơn; lòng ốp là máng phẳng, ảnh mẫu tròn.
- Mặt trên nắp vẫn sáng hơn ảnh mẫu dưới đèn studio chung, dù nắp đã có mã thép tối riêng.
- Cấu hình ray vượt trần 6.000 tam giác khi cộng kính và giảm thanh dùng chung.
- CHƯA SỬA, chờ lượt sau: báng gập hở 6 mm; báng gỗ, ốp gân, ốp ray hở 2 mm; hai ốp treo trên nòng, chưa áp vào thân; báng rút quá mảnh;
  cấu hình ray gộp nòng dài, ốp và giảm thanh nên súng dài gần một mét; thước ngắm chưa thấp hơn tâm kính."""
from kit import *
from kit import _xong
import math
import phu_kien_chung as C
VAT_LIEU_RIENG={'R_thep':dict(ten='Blued Steel',kieu='thep',mau='6A6C6E'),'R_go':dict(ten='Warm Walnut',kieu='go',mau='6A4330',mau2='7C503A'),
                'R_nhua':dict(ten='Black Polymer',kieu='nhua',mau='3A3B3C'),'R_nap':dict(ten='Dark Cover Steel',kieu='thep',mau='535557'),'R_nong':dict(ten='Bare Barrel Steel',kieu='thep',mau='8C8C87')}
S,N,GO,B,SN='R_thep','R_nhua','R_go','R_nong','R_nap'
W=.195                                   # nửa bề dày thân máy
# ---------------- phép dựng riêng của khẩu ----------------
def cot(tram,m):
    """Như than() nhưng dựng dọc trục Z: tram = [(z, [(x, y)...])]."""
    o=moi(than,tram,m);o.data.transform(Matrix(((0,1,0,0),(0,0,1,0),(1,0,0,0),(0,0,0,1))));return o
def ong_mc(x1,x2,A,B,m):
    """Ống có mặt cắt bất kỳ: A viền ngoài, B viền trong, cùng số điểm (y, z)."""
    bm=bmesh.new();V=[[bm.verts.new((x,*p)) for p in s] for x in(x1,x2) for s in(A,B)];n=len(A)
    for j in range(n):
        k=(j+1)%n
        for a,b in((0,2),(3,1),(1,0),(2,3)): bm.faces.new((V[a][j],V[a][k],V[b][k],V[b][j]))
    return _xong(bm,m)
def tam_yz(p,x1,x2,m,vat=.0):
    """Tấm nằm trong mặt phẳng YZ, từ x1 tới x2."""
    o=moi(than,[(x1,p),(x2,p)],m);o['vat']=vat;return o
def kho(c,r,d,m,n=14,k=5,truc='X'):
    """Trụ khía nhám: các vòng đỉnh so le nửa bước nên mặt trụ thành các mặt thoi."""
    bm=bmesh.new();R=[]
    for i in range(k):
        t=i/(k-1);R.append([bm.verts.new((d*t,r*math.sin(2*math.pi*(j+.5*(i%2))/n),r*math.cos(2*math.pi*(j+.5*(i%2))/n))) for j in range(n)])
    bm.faces.new(R[0]);bm.faces.new(R[-1][::-1])
    for i,(a,b) in enumerate(zip(R,R[1:])):
        for j in range(n):
            q=(j+1)%n
            if i%2==0: bm.faces.new((a[j],a[q],b[j]));bm.faces.new((a[q],b[q],b[j]))
            else: bm.faces.new((a[j],b[q],b[j]));bm.faces.new((a[j],a[q],b[q]))
    if truc=='Z': bm.transform(Matrix.Rotation(math.radians(-90),4,'Y'))
    bm.transform(Matrix.Translation(c));return _xong(bm,m)
def gan(x1,x2,z,q,cao=.062,loi=.03):
    """Gân dập nổi trên mặt hông (q = -1 bên phải, 1 bên trái), mặt cắt hình thang, hai đầu vuốt tròn."""
    s=lambda h,l: [(q*(W-.01),z+h/2),(q*(W+l),z+h*.2),(q*(W+l),z-h*.2),(q*(W-.01),z-h/2)][::q]
    than([(x1,s(cao*.55,.002)),(x1+.022,s(cao,loi)),(x2-.022,s(cao,loi)),(x2,s(cao*.55,.002))],S)
def vien(L,n=5):
    """Hình viên thuốc (đầu tròn) dài L, cao h quanh gốc: danh sách điểm (x, z)."""
    l,h=L;r=h/2;a=l/2-r;return [(a+r*math.sin(math.pi*i/n),r*math.cos(math.pi*i/n)) for i in range(n+1)]+[(-a-r*math.sin(math.pi*i/n),-r*math.cos(math.pi*i/n)) for i in range(n+1)]
def vit(x,z,y,r,loi=.014,xe=None):
    """Đầu vít hai bên; xe: góc rãnh vít (độ)."""
    for q in(-1,1):
        tru((x,q*(y-.02),z),(x,q*(y+loi),z),r,S,8,r*.8)
        if xe is not None: hop(x,z,r*1.7,r*.22,.004,'D',q*(y+loi),0,xe)

# ---------------- thân ----------------
def than_may():
    bo('than')
    sau=[(-.155,.332),(.155,.332),(W,.300),(W,-.075),(.17,-.1),(-.17,-.1),(-W,-.075),(-W,.300)]
    giua=[(-.155,.295),(.155,.295),(W,.285),(W,-.075),(.17,-.1),(-.17,-.1),(-W,-.075),(-W,.285)]
    than([(0,no(sau,-.018)),(.02,sau),(.43,sau)],S)
    o=moi(than,[(.425,giua),(2.74,giua),(2.8,no(giua,-.03))],S)
    khoet(o,moi(hop,1.52,.2,.52,.29,.32,S,-.1,0))                              # cửa thoát vỏ bên phải, hở lên tới nắp
    hop(1.52,.16,.5,.2,.01,'D',.05,0)
    d=lambda w: [(-w,-.06),(w,-.06),(w,-.125),(w-.03,-.152),(-w+.03,-.152),(-w,-.125)]
    than([(2.42,d(W)),(2.74,d(W)),(2.8,d(W-.03))],S)
    for q in(-1,1):
        gan(.37,.87,.132,q);gan(.37,.87,.014,q);gan(1.0,1.165,.012,q);gan(1.9,2.21,.006,q)
        dai([(1.0,.132),(1.195,.132),(1.265,.018),(1.795,.018),(1.86,.128),(2.21,.128)],.058,.03,S,q*(W+.012),False,.013)   # gân chữ Z chạy vòng dưới cửa thoát vỏ
        hop(2.52,-.012,.215,.185,.03,S,q*(W+.004),0)                           # khối chốt trước: đĩa thép trong vòng khe tối
        tru((2.52,q*W,-.012),(2.52,q*(W+.021),-.012),.063,'D',8);tru((2.526,q*W,-.018),(2.526,q*(W+.024),-.018),.05,S,8)
    hop(.92,-.12,.17,.07,.2,S,0,0)
    # thước ngắm sau: hai tai dựng thẳng từ mép trên thân
    for q in(-1,1): tam([(.02,.3),(.02,.462),(.13,.573),(.27,.577),(.39,.463),(.39,.3)],.032,S,q*.13,0)
    tam([(.29,.32),(.33,.4),(.39,.4),(.39,.32)],.24,S,0,0);tam([(.17,.32),(.17,.5),(.2,.52),(.23,.5),(.23,.32)],.05,S,0,.006)
    tru((.2,-.13,.434),(.2,.13,.434),.022,S,6);tru((.2,-.14,.434),(.2,-.178,.434),.058,S,10,.048);hop(.2,.434,.1,.014,.004,'D',-.178,0,35)
    tru((.05,-.14,.345),(.05,-.156,.345),.02,S,6)
    # khoang nòng tám cạnh
    k=[(-.095,.175),(.095,.175),(.165,.076),(.165,-.03),(.1,-.152),(-.1,-.152),(-.165,-.03),(-.165,.076)]
    than([(2.77,no(k,-.004)),(2.84,k),(3.53,k),(3.555,no(k,-.02))],S)
    # đầu ruồi: khối liền, hai tai, cột ngắm
    hop(3.395,.225,.29,.19,.236,S,0,.01)
    for q in(-1,1): tam([(3.25,.2),(3.25,.432),(3.32,.506),(3.45,.506),(3.515,.435),(3.515,.2)],.034,S,q*.103,0)
    tru((3.39,0,.3),(3.39,0,.45),.02,S,6,.014)
    hop(3.6,.232,.13,.11,.075,S,0,.01)
    for q in(-1,1): tru((3.2,q*.108,.198),(3.31,q*.108,.198),.024,S,6)
def khop_day():
    bo('khop_day');y=-.1
    tru((-.16,y,-.05),(-.16,y,.112),.085,S,10);tru((-.16,y,.112),(-.16,y,.2),.066,S,10,.058)
    hop(-.06,.03,.14,.15,.1,S,y,0)
    dai([(-.175,-.04),(-.21,-.09),(-.2,-.155),(-.16,-.187),(-.11,-.17),(-.03,-.1),(-.03,-.06)],.028,.03,S,y)
def nap_tren():
    bo('nap')
    s=lambda zt,wt,w,zv,zb: [(-wt,zt),(wt,zt),(w,zv),(w,zb+.01),(w-.01,zb),(-w+.01,zb),(-w,zb+.01),(-w,zv)]
    o=moi(than,[(.43,s(.33,.15,.216,.3,.2)),(.45,s(.337,.155,.221,.303,.198)),(2.5,s(.337,.155,.221,.303,.198)),(2.8,s(.337,.115,.219,.283,.198)),
                (2.98,s(.302,.105,.142,.288,.198)),(3.1,s(.3,.105,.14,.286,.146)),(3.235,s(.3,.105,.14,.286,.146))],SN)
    khoet(o,moi(hop,1.52,.25,.535,.4,.12,S,-.232,0),moi(hop,1.62,.34,1.78,.03,.06,S,0,0))      # chỗ hở của cửa thoát vỏ; rãnh trượt của núm
    hop(2.2,.324,.6,.006,.036,'D',0,0)
def khoa():
    bo('khoa_nong')
    s=[(-.09,.255),(.12,.255),(.12,.07),(-.15,.07),(-.15,.16),(-.135,.225)]
    than([(1.27,s),(2.56,s)],S);tru((1.345,-.12,.118),(1.345,-.153,.118),.036,'D',10)
    tru((2.52,0,.25),(2.52,0,.392),.066,S,10)
    o=kho((2.52,0,.38),.112,.105,S,16,4,'Z');khoet(o,moi(hop,2.52,.47,.3,.07,.075,S,0,0))
def khung():
    bo('khung_co')
    o=moi(tam,[(.98,-.095),(1.015,-.052),(2.215,-.052),(2.255,-.095),(2.255,-.27),(2.22,-.302),(1.005,-.297),(.98,-.272)],.42,S,0,.012)
    khoet(o,*[moi(tam,[(1.615+x,-.19+z) for x,z in vien((.7,.105),2)],.036,S,q*.21,0) for q in(-1,1)])
    for q in(-1,1): tru((1.07,q*.2,-.185),(1.07,q*.226,-.185),.046,S,10);tru((1.07,q*.2,-.185),(1.07,q*.229,-.185),.028,'D',8)
    vit(1.83,-.18,.194,.024);vit(2.15,-.182,.21,.026)
    tam([(2.2,-.08),(2.42,-.08),(2.42,-.17),(2.35,-.285),(2.2,-.297)],.27,S,0,.012)
    dai([(1.65,-.27),(1.65,-.565),(1.865,-.667),(2.13,-.67),(2.215,-.59),(2.215,-.27)],.034,.18,S,0,False,.007)      # vòng cò: dải thép rộng
    g=lambda xt,w: [(1.36,-w),(xt-.035,-w),(xt,-w+.035),(xt,w-.035),(xt-.035,w),(1.36,w)]
    o=cot([(-1.284,g(1.672,.128)),(-1.258,g(1.678,.132)),(-1.17,g(1.637,.115)),(-.28,g(1.637,.115))],S)
    khoet(o,moi(hop,1.49,-1.26,.22,.14,.21,S,0,0))
def op_tay_cam():
    bo('op_tay_cam')
    tam([(1.03,-.29),(1.115,-.39),(1.155,-.5),(1.152,-.65),(1.1,-.79),(1.068,-.95),(1.085,-1.12),(1.14,-1.235),(1.235,-1.275),(1.585,-1.278),(1.595,-.29)],.3,N,0,.028)
    for i in range(13):
        z=-.605-i*.046;x=1.47+(z+.605)*.98 if z>-.82 else 1.12+.012*max(0,(-z-1.05)/.05)
        for q in(-1,1): tam([(x,z+.012),(1.485,z+.012),(1.485,z-.012),(x-.012,z-.012)],.022,N,q*.15,0)
    for x,z in((1.215,-.717),(1.19,-1.017)):
        for q in(-1,1): tru((x,q*.14,z),(x,q*.161,z),.042,'D',8);tru((x,q*.14,z),(x,q*.165,z),.033,N,8)
def co_sung():
    bo('co');than_co=[(1.79,-.28),(1.79,-.47),(1.835,-.55),(1.9,-.61),(1.94,-.585),(1.885,-.51),(1.86,-.43),(1.86,-.28)]
    tam(than_co,.075,S,0,.008)
def an_toan():
    bo('an_toan');tam([(1.05,-.42),(1.05,-.69),(1.075,-.71),(1.2,-.71),(1.2,-.42)],.15,S,0,0)
def oc_nong():
    bo('oc_nong')
    tien([(3.54,.13),(3.545,.153),(3.572,.153),(3.576,.143),(3.584,.143),(3.588,.158),(3.612,.158),(3.616,.14),(3.64,.14)],S,14)
    kho((3.625,0,0),.167,.2,S,18,7);tien([(3.82,.167),(3.85,.163),(3.865,.142),(3.866,.118)],S,14)
def nong_ngan():
    bo('nong');tien([(3.6,.1),(4.385,.1),(4.4,.09)],B,12);tien([(4.395,.055),(4.402,.055)],'D',10)

# ---------------- báng (đầu nối cắm vào mặt sau thân, thay khớp đuôi) ----------------
def bang_gap():
    """Phần đứng yên: đầu nối có khe, khối bản lề, hai tai ôm chốt đứng."""
    tam([(-.1,-.03),(.02,-.03),(.02,.18),(-.1,.18)],.1,S,0,.01);tam([(-.06,.01),(-.03,.01),(-.03,.14),(-.06,.14)],.106,'D',0,0)
    than([(-.25,mc(.3,-.1,.115,.84,.84,.06,.06)),(-.09,mc(.3,-.1,.115,.84,.84,.06,.06))],S)
    for z1,z2 in((.2,.285),(-.105,-.035)): cot([(z,[(-.34,-.09),(-.31,-.155),(-.25,-.18),(-.19,-.155),(-.12,-.1),(-.12,.05),(-.2,.05)]) for z in(z1,z2)],S)
    tru((-.25,-.1,.28),(-.25,-.1,.298),.05,S,8)
def bang_gap_khung():
    """Phần gập: khớp giữa, hai thanh gãy khúc, đai, đế báng lòng máng."""
    tru((-.25,-.1,-.03),(-.25,-.1,.195),.075,S,8);tam([(-.45,-.08),(-.3,-.03),(-.27,-.03),(-.27,.195),(-.3,.195),(-.45,.258)],.08,S,-.03,.01)
    dai([(-2.28,.09),(-1.41,.095),(-1.12,.19),(-1.0,.215),(-.38,.215)],.096,.095,S,0,False,.024);dai([(-2.24,-.575),(-1.41,-.235),(-1.12,-.075),(-1.0,-.04),(-.38,-.04)],.096,.095,S,0,False,.024)
    tam([(-1.545,.08),(-1.5,.17),(-1.39,.17),(-1.36,.09),(-1.3,-.235),(-1.33,-.3),(-1.43,-.32),(-1.475,-.25)],.12,S,0,.016)
    vit(-1.41,-.06,.06,.026)
    tam([(-2.41,.08),(-2.34,.175),(-2.30,.17),(-2.22,-.6),(-2.28,-.6),(-2.32,-.52)],.21,S,0,.02)                  # đế báng: lưng và hai má, giữa là lòng máng
    for q in(-1,1): tam([(-2.33,.165),(-2.275,.18),(-2.24,.1),(-2.17,-.57),(-2.2,-.62),(-2.25,-.59)],.045,S,q*.0825,0)
def bang_go():
    s=lambda zt,zb,wt,p1,p2,wb: mc10(zt,zb,wt,p1,(max(p1[0],p2[0])+.012,(p1[1]+p2[1])/2),p2,wb)
    T=[(-2.05,.15,-.665,.05,(.115,.055),(.122,-.57),.055),(-1.1,.183,-.37,.05,(.112,.132),(.118,-.275),.055),(-.92,.128,-.3,.05,(.098,.062),(.108,-.212),.052),
       (-.7,.165,-.235,.05,(.095,.098),(.105,-.158),.052),(-.47,.24,-.205,.05,(.108,.186),(.115,-.15),.06),(-.32,.278,-.195,.055,(.115,.205),(.118,-.15),.065)]
    nghieng=lambda o,x0: [setattr(v.co,'x',v.co.x+(.05-v.co.z)*.14) for v in o.data.vertices if v.co.x<x0]
    G_=[(x,s(*r)) for x,*r in T];nghieng(moi(than,G_,GO),-2)
    d=G_[0][1];nghieng(moi(than,[(-2.13,no(d,-.03)),(-2.105,no(d,.004)),(-2.045,no(d,.004))],N),-2)
    than([(-.325,no(G_[-1][1],.006)),(-.2,no(G_[-1][1],.006))],S)
    vom=[(-.085,.1),(-.085,.2),(-.055,.26),(0,.285),(.055,.26),(.085,.2),(.085,.1)]
    tam_yz(vom,-.21,-.1,S);hop(-.1,.022,.22,.245,.2,S,0,.012);hop(-.17,-.13,.1,.08,.12,S,0,.01)
    chot(-.145,.02,.1,.042,'D',.002,10);tru((-.03,0,.03),(.012,0,.03),.05,'D',10)
def bang_rut():
    kh=lambda r,h,n=6: [(-r*math.cos(math.pi*i/n),h-r+r*math.sin(math.pi*i/n)) for i in range(n+1)]+[(r*math.cos(math.pi*i/n),-h+r-r*math.sin(math.pi*i/n)) for i in range(n+1)]
    P=[(y,z-.15) for y,z in kh(.155,.455)];Q=[(y,z-.15) for y,z in kh(.118,.415)]
    o=tam_yz(P,-1.69,-1.5,S,.012);khoet(o,tam_yz(Q,-1.56,-1.4,S))                # đế báng lòng máng
    for q in(-1,1):
        tam([(-1.7,-.05),(-1.7,.08),(-1.66,.1),(-1.46,.1),(-1.46,-.05)],.09,S,q*.21,.01)
        tam([(-1.5,-.035),(.195,-.035),(.215,-.015),(.215,.035),(.195,.055),(-1.0,.055),(-1.01,.025),(-1.1,.025),(-1.11,.055),(-1.5,.055)],.036,S,q*.226,0)
        for x in(-1.64,-1.55): tru((x,q*.25,.025),(x,q*.264,.025),.017,S,6)
        tru((.1,q*.24,.01),(.1,q*.246,.01),.018,'D',6)
    s=[(-.1,.205),(.1,.205),(.15,.15),(.165,.078),(.258,.066),(.258,-.075),(.235,-.105),(-.235,-.105),(-.258,-.075),(-.258,.066),(-.165,.078),(-.15,.15)]
    than([(-.46,no(s,-.012)),(-.445,s),(-.015,s),(0,no(s,-.012))],S)
    hop(-.34,-.15,.15,.11,.12,S,0,.01);tru((-.03,0,.04),(.008,0,.04),.06,'D',10)
# ---------------- băng đạn (đáy băng ngắn sát đáy tay cầm; băng vừa và dài thò ra) ----------------
def _bang_dan(h,kieu):
    x0,x1,zt=1.335,1.612,-.445;zb=zt-h
    a=lambda w,lx=0: [(x0+lx,-w),(x1-.03,-w),(x1,-w+.03),(x1,w-.03),(x1-.03,w),(x0+lx,w)]
    o=cot([(zb+.02,a(.095)),(zt-.2,a(.095)),(zt-.02,a(.074,.004))],S)
    cot([(zb-.005,no(a(.095),.004)),(zb,no(a(.095),.018)),(zb+.03,no(a(.095),.018)),(zb+.036,no(a(.095),.004))],S)
    for q in(-1,1):
        tam([(x0+.01,zt-.03),(x0+.02,zt+.034),(x0+.15,zt+.034),(x0+.19,zt-.005),(x1-.03,zt-.01),(x1-.03,zt-.03)],.022,S,q*.056,0)
    khoet(o,*[moi(tam,[(x0+.12,zt-.2),(x0+.17,zt-.05),(x0+.2,zt-.2),(x0+.165,zt-.4)],.05,S,q*.103,0) for q in(-1,1)])      # nếp dập nhọn ở vai băng
    tam([(x0+.03,zt-.03),(x0+.05,zt+.012),(x1-.09,zt-.002),(x1-.035,zt-.03)],.09,S,0,0)
    if kieu==0: hop(x1,(zb+zt-.3)/2,.014,zt-.3-zb-.04,.1,S,0,0)
    if kieu==1: hop(x1,zt-.17,.03,.07,.06,S,0,0)
    if kieu==2: hop(x0+.05,zt-.88,.06,.055,.21,S,0,0)
def dan_ngan(): _bang_dan(.87,0)
def dan_vua(): _bang_dan(1.25,1)
def dan_dai(): _bang_dan(1.62,2)
# ---------------- ốp trước (chỉ lắp cùng nòng dài) ----------------
def op_gan():
    """Ốp nhựa hai má cong, hở trên, gân đứng hai bên; nửa trước cao hơn nửa sau."""
    x1,x2=3.88,5.33
    s=lambda zt,w=1.: [(-.138*w,zt),(-.162*w,.06),(-.162*w,-.06),(-.1*w,-.175),(.1*w,-.175),(.162*w,-.06),(.162*w,.06),(.138*w,zt),(.088*w,zt),(.108*w,.05),(.108*w,-.05),(.06*w,-.115),(-.06*w,-.115),(-.108*w,-.05),(-.108*w,.05),(-.088*w,zt)]
    than([(x1,s(.185)),(4.5,s(.185)),(4.57,s(.25)),(x2,s(.25))],N)
    for i in range(22):
        x=3.95+i*.0595;c=.145 if x<4.52 else .205
        for q in(-1,1):
            p=[(q*.155,c),(q*.181,-.05),(q*.113,-.186),(q*.085,-.12)];than([(x-.017,p),(x+.017,p)],N)
    for x,z in((4.121,-.06),(5.034,-.06)):
        for q in(-1,1): tru((x,q*.12,z),(x,q*.185,z),.037,'D',8)
def op_ray():
    """Ốp ray bốn mặt: ống tám cạnh, lỗ thoát nhiệt khoét thật, bốn ray răng."""
    x1,x2=3.88,5.2
    A_=[(-.085,.232),(.085,.232),(.178,.09),(.178,-.09),(.085,-.232),(-.085,-.232),(-.178,-.09),(-.178,.09)];o=ong_mc(x1,x2,A_,no(A_,-.034),S)
    d=[]
    for q in(-1,1):
        for x in(4.21,4.55,4.89):
            t=moi(tam,[(-.115,.0375),(.115,.0375),(.139,0),(.115,-.0375),(-.115,-.0375),(-.139,0)],.12,S,0,0);t.data.transform(Matrix.Translation((x,q*.1315,.161))@Matrix.Rotation(math.radians(q*33),4,'X'));d.append(t)
    khoet(o,*d)
    for q in(-1,1):
        hop((x1+x2)/2,q*.243,x2-x1,.03,.11,S,0,0);hop((x1+x2)/2,0,x2-x1,.12,.03,S,q*.186,0)
        for i in range(10):
            x=x1+.035+i*.1385;hop(x,q*.27,.07 if i<9 else .075,.036,.155,S,0,0)
            if i<8: hop(x,0,.07,.165,.03,S,q*.21,0)
        hop(x2-.085,0,.17,.165,.03,S,q*.21,0);tru((x2-.085,q*.2,0),(x2-.085,q*.228,0),.036,'D',6)
def nong_dai():
    bd=[(3.7,.085)]
    for i in range(4): bd+=[(3.72+i*.045,.092),(3.745+i*.045,.085)]
    bd+=[(3.9,.085),(3.905,.108),(3.92,.115),(4.27,.115),(4.3,.1),(4.301,.086),(5.41,.086),(5.43,.074)]
    for i in range(5): bd+=[(5.45+i*.052,.08),(5.476+i*.052,.073)]
    tien(bd+[(5.72,.073)],B,10);tien([(5.715,.045),(5.722,.045)],'D',10)
# ---------------- ray đế kính (chỉ có khi lắp kính) ----------------
def ray_kinh():
    bo('ray_kinh');hop(1.35,.355,1.6,.05,.16,S,0,0)
    for i in range(11): hop(.6+i*.15,.397,.075,.036,.2,S,0,0)
def than_sung():
    for f in(than_may,khop_day,nap_tren,khoa,khung,op_tay_cam,co_sung,an_toan,oc_nong,nong_ngan): f()
PK=dict(bang_gap=bang_gap,bang_gap_khung=bang_gap_khung,bang_go=bang_go,bang_rut=bang_rut,dan_ngan=dan_ngan,dan_vua=dan_vua,dan_dai=dan_dai,op_gan=op_gan,op_ray=op_ray,nong_dai=nong_dai)
GAN={'kinh':(1.35,0,.415),'dau':(4.4,0,0,.1),'dau_nong_dai':(5.72,0,0,.08)}      # dau_nong_dai: tâm miệng nòng khi lắp nòng dài
def dung(ds):
    than_sung();bay=set(BAY)<=set(ds)                                             # kiểu chụp so bày rời mọi phụ kiện: thân giữ khớp đuôi và nòng ngắn như ảnh mẫu
    if not bay and any(p.startswith('bang_') for p in ds): xoa_bo('khop_day')
    if not bay and 'nong_dai' in ds: xoa_bo('nong')
    if any(p.startswith('kinh_') for p in ds): ray_kinh()
    for p in ds:
        n,l=p.split('_',1);bo('pk_'+p)
        if n=='kinh': C.lap(l,GAN['kinh'])
        elif n=='dau': C.lap(l,GAN['dau_nong_dai' if 'nong_dai' in ds else 'dau'])
        else: PK[p]()
TEN_KHAU='Tiểu liên báng gập, băng đạn trong tay cầm (Uzi, tên làm việc)'
DAI=4.4
CAU_HINH={'mac_dinh':['bang_gap','bang_gap_khung','dan_ngan'],'bang_go':['bang_go','dan_vua','nong_dai','op_gan'],
 'ray':['bang_rut','dan_dai','nong_dai','op_ray','kinh_holo','dau_giam_thanh'],'tran':[]}
THAO=dict(nap=(0,0,.42),khoa_nong=(0,0,.95),khung_co=(0,0,-.5),op_tay_cam=(-.75,0,-.5),co=(.35,0,-.62),an_toan=(-1.15,0,-.35),oc_nong=(.35,0,0),nong=(.75,0,0),
          bang=(-.45,0,0),pk_bang_gap_khung=(-.8,0,0),dan=(0,0,-1.75),op=(.6,0,-.55),kinh=(0,0,.8),dau=(1.7,0,0),ray_kinh=(0,0,.35))
MO=dict(khoa_nong=(-1.05,0,0),dan=(0,0,-.6),an_toan=(.05,0,0),co=dict(tam=(1.83,0,-.25),truc=(0,1,0),xoay=12),
        pk_bang_gap_khung=dict(tam=(-.25,-.1,0),truc=(0,0,1),xoay=-180,doi=(0,-.13,0)))
# Phụ kiện bày rời trong ảnh mẫu: điểm trên súng (ở vị trí lắp) và điểm ảnh tương ứng
_NEO_GAP=((0,-.04,.08),(366.1,181.8))
BAY={'bang_gap':_NEO_GAP,'bang_gap_khung':_NEO_GAP,'bang_go':((0,0,.05),(304.5,299)),'bang_rut':((0,0,.03),(236.3,433.8)),
     'dan_ngan':((1.335,-.095,-1.315),(292,648)),'dan_vua':((1.335,-.095,-1.695),(378,673)),'dan_dai':((1.335,-.095,-2.065),(466,695)),
     'op_gan':((5.25,0,-.06),(1057.6,223.3)),'op_ray':((5.21,0,-.045),(1004.7,311)),'nong_dai':((5.72,0,0),(1287.4,381))}
# Máy ảnh của ảnh mẫu (1344 x 756). Mốc a: tâm miệng nòng; b: trục nòng ở mặt sau thân máy (suy từ tâm ốc nòng và mép sau mặt hông).
ANH_MAU=dict(co=(1344,756),yaw=34.6,pitch=18,xa=100.0,nhin=(2.2,0,0),a=(4.4,0,0),b=(0,0,0),pa=(913,435),pb=(460.6,337.6),luoi=(-.2,4.6,-1.9,.8),
             den=((2.0,0,-.3),11.0),vung_than=(420,260,930,545))

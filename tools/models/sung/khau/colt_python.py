"""Súng lục ổ quay 6 viên (tên làm việc: Colt Python). Khẩu số 3 của bộ 20 khẩu, ảnh mẫu 03-colt-python.png (Tuán đưa 25/12/2026).
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA KHẨU NÀY: tìm máy ảnh (ANH_MAU), lấy đường bao bóng dáng rồi đổi điểm ảnh về tọa độ súng
ở mặt phẳng y = 0 (do/may_anh.py, hàm nguoc). Không lấy dáng hay số đo của khẩu nào khác.
Cỡ: 238 điểm ảnh một đơn vị (1 = 100 mm). Đối chiếu súng thật cùng loại: ổ quay dài 41 mm, đường kính 39 mm; dài cả khẩu
với nòng 2,5 / 4 / 6 inch là khoảng 190 / 241 / 292 mm. Bản dựng ra 192 / 249 / 302 mm.
x = 0 gần mặt sau ổ quay (mặt sau ổ ở x = 0,13); miệng nòng ngắn ở x = 1,09. z = 0 là trục nòng, trục ổ quay ở z = -0,13.
Bộ phận: khung, ngam_sau (thước ngắm sau), bua (búa), co (cò), o_quay (ổ quay 6 viên), canh_tay (cánh tay đỡ ổ, que đẩy vỏ),
chot_o (chốt mở ổ, bên trái). Phụ kiện: pk_nong_<ngan|vua|dai> (nòng gồm khối đầu khung, vè thông hơi, đầu ruồi),
pk_op_<go|cao_su|vat> (ốp tay cầm), pk_ray_tren (thanh ray gắn trên sống, thay thước ngắm sau).
Kính, đầu nòng dùng chung: không dựng ở đây, chỉ khai GAN.
Chất: S thép, P thép sáng, C đồng, D đen, G gỗ, R_cao_su cao su ốp, R_cam miếng sáng trên đầu ruồi.

LỖI ĐÃ BIẾT:
- Bề dày ngang (trục Y) là số ước theo súng thật, không đọc được từ một ảnh ba phần tư.
- Mở ổ quay và lên búa xoay quanh trục riêng (không phải trục nòng), mà chup.py chỉ xoay quanh trục nòng. Tạm thời dung()
  tự dựng tư thế mở khi chup.py chạy kiểu `mo` (hàm _mo bên dưới); bảng MO để trống. Chờ luồng giữ khung thêm trục xoay riêng.
- Ảnh mẫu bày khối đầu của nòng rời dài hơn trên khẩu lắp sẵn khoảng 0,05 đến 0,1; bản dựng theo khẩu lắp sẵn.
- Ảnh mẫu không cùng một phép chiếu cho mọi vật (nòng dài nằm thấp nghiêng hơn nòng ngắn khoảng 2 độ); máy ảnh chọn theo thân.
- Không dựng huy hiệu tròn trên ốp gỗ và vân khía nhám trên ốp: huy hiệu là dấu hãng, vân khía nhỏ dưới ngưỡng khung.
- Ốp tay cầm bày rời trong ảnh mẫu vẽ nhỏ hơn khung tay cầm khoảng 15%; bản dựng giữ cỡ vừa khung, nên chồng bóng ốp rời thấp.
- Nòng lắp sẵn trên thân ở ảnh mẫu không có đầu ruồi; bản dựng dùng đúng nòng ngắn có đầu ruồi.
- Máy ảnh: góc xoay thừa 0,91 độ (lệch 38, chúc 17, cách 13); chúc 18,2 cho góc xoay thừa 0 nhưng bóng dáng trùng kém hơn.
- Hãm giật dùng chung quá to so với ống nòng 15 mm, chưa lắp vào cấu hình nào; đã báo luồng giữ khung.
- Vỏ đạn trong buồng là đĩa đồng mỏng, ổ quay mở thì thấy. Que đẩy vỏ chỉ có đoạn lộ trước ổ, phần trong ống dưới nòng không dựng."""
from kit import *
import phu_kien_chung as C
import math,sys
from mathutils import Matrix,Vector

VAT_LIEU_RIENG={'R_cam':dict(ten='Orange Sight Insert',kieu='nhua',mau='A9532C'),
                'R_cao_su':dict(ten='Grip Rubber',kieu='nhua',mau='474A4D')}   # cao su ốp sáng hơn nhựa N cho khớp ảnh mẫu
ZC=-.135       # trục ổ quay
X0,X1=.13,.545 # mặt sau, mặt trước ổ quay
KHE=.585       # mặt trước cửa sổ ổ quay = mặt sau khối nòng
TRUC_O=(.10,-.355)   # trục xoay mở ổ (y, z), bên trái dưới ổ
TRUC_BUA=(-.125,-.165)
TRUC_CO=(.16,-.44)

def _xoay(ds,goc,tam,truc='Y'):
    """Xoay các khối quanh một trục song song trục X (truc='X', tam=(y,z)) hoặc trục Y (truc='Y', tam=(x,z))."""
    if truc=='Y': c=Vector((tam[0],0,tam[1]))
    else: c=Vector((0,tam[0],tam[1]))
    M=Matrix.Translation(c)@Matrix.Rotation(math.radians(goc),4,truc)@Matrix.Translation(-c)
    for o in ds:
        o.data.transform(M)
        for m in o.modifiers:
            if m.type=='BOOLEAN' and m.object: m.object.data.transform(M)

def _no(p,d=.035):
    """Nới lỗ đọc từ ảnh: lỗ thấy được là phần chung của hai mặt khung, nhỏ hơn lỗ thật."""
    cx=sum(a for a,b in p)/len(p);cz=sum(b for a,b in p)/len(p)
    return [(cx+(a-cx)*(1+d/math.hypot(a-cx,b-cz)),cz+(b-cz)*(1+d/math.hypot(a-cx,b-cz))) for a,b in p]
def _thu(p,d):
    """Thu đường bao vào trong một khoảng d (d âm thì nới ra). Đường bao đọc ở mặt phẳng y = 0 đã gồm cả bề dày của vật,
    nên vật dày thì phải thu vào cho bóng dáng không phình."""
    n=len(p);A=sum(p[i][0]*p[(i+1)%n][1]-p[(i+1)%n][0]*p[i][1] for i in range(n));sg=1 if A>0 else -1;r=[]
    for i in range(n):
        a,b,c=Vector(p[i-1]),Vector(p[i]),Vector(p[(i+1)%n])
        n1=Vector((-(b-a).y,(b-a).x)).normalized()*sg;n2=Vector((-(c-b).y,(c-b).x)).normalized()*sg;m=(n1+n2).normalized()
        k=d/max(m.dot(n1),.5);r.append((b.x+m.x*k,b.y+m.y*k))
    return r
# ---------------- khung ----------------
def khung():
    bo('khung')
    # sống trên (top strap), mặt cắt vát hai vai
    s=lambda zt:mc2(zt,.05,.055,(.095,zt-.022),(.1,.062),.09)
    than([(-.05,s(.095)),(-.03,s(.105)),(KHE,s(.105))],'S')
    # khung quanh cửa sổ ổ quay (hình chữ U), dày 0,30
    tam([(KHE,-.25),(.645,-.268),(.66,-.335),(.64,-.405),(.60,-.428),(-.05,-.428),(-.05,.075),(.10,.075),(.10,-.30),(.125,-.325),(KHE,-.325)],.24,'S',0,.02)
    # khung sau (chỗ búa), dày 0,22, có rãnh búa
    o=moi(tam,[(-.04,.085),(-.04,-.40),(-.15,-.42),(-.23,-.31),(-.33,-.25),(-.40,-.25),(-.40,-.19),(-.385,-.17),(-.25,-.115),(-.12,-.06),(-.08,-.03),(-.06,.03)],.20,'S',0,.018)
    khoet(o,moi(tam,[(-.25,.12),(-.04,.12),(-.03,-.05),(-.10,-.24),(-.20,-.24),(-.25,-.05)],.09,'S',0,0))
    # khung tay cầm, dày 0,13, có hai khe và một lỗ như ảnh mẫu
    o=moi(tam,[(-.10,-.43),(-.174,-.444),(-.294,-.505),(-.352,-.567),(-.387,-.639),(-.41,-.736),(-.41,-.885),(-.39,-.985),(-.40,-1.015),(-.73,-1.025),(-.785,-1.0),(-.731,-.781),(-.682,-.649),(-.61,-.513),(-.456,-.327),(-.41,-.18),(-.28,-.14),(-.16,-.20)],.13,'S',0,.016)
    khoet(o,moi(tam,_no([(-.387,-.331),(-.369,-.355),(-.51,-.586),(-.563,-.597),(-.58,-.582),(-.574,-.543),(-.422,-.343)]),.3,'S',0,0),
            moi(tam,_no([(-.329,-.366),(-.306,-.393),(-.306,-.457),(-.369,-.52),(-.422,-.623),(-.439,-.631),(-.486,-.599),(-.352,-.379)]),.3,'S',0,0),
            moi(tam,_no([(-.634,-.667),(-.587,-.667),(-.551,-.711),(-.516,-.689),(-.475,-.718),(-.469,-.884),(-.51,-.917),(-.624,-.918),(-.689,-.862),(-.677,-.775)]),.3,'S',0,0))
    tru((-.555,-.07,-.635),(-.555,.07,-.635),.025,'S',6)                    # chốt cuối thanh lò xo
    # vòng cò
    dai([(.40,-.44),(.392,-.55),(.355,-.612),(.28,-.655),(.14,-.668),(.05,-.652),(.0,-.605),(-.035,-.53),(-.045,-.46)],.036,.08,'S',0,False,.01)
    # ốc và chốt hai bên
    for x,z in((-.24,-.20),(-.02,-.25),(.25,-.385),(.40,-.385)): oc(x,z,.12 if x>-.05 else .10,.018)

def ngam_sau():
    bo('ngam_sau')
    o=moi(tam,[(-.07,.10),(-.065,.16),(-.02,.19),(.045,.20),(.09,.10)],.08,'S',0,.012)
    khoet(o,moi(hop,.01,.20,.12,.04,.022,'S',0,0))
    tru((.02,-.04,.13),(.02,-.045,.13),.01,'D',6)

def bua():
    bo('bua')
    tam([(-.275,.005),(-.258,.03),(-.18,.04),(-.12,.022),(-.07,.015),(-.05,-.03),(-.075,-.20),(-.13,-.225),(-.18,-.18),(-.16,-.09),(-.19,-.03),(-.27,-.022)],.07,'S',0,.012)
    for i in range(3): hop(-.24+i*.035,.038-i*.002,.012,.016,.071,'S',0,0,-6)   # khía trên móng búa
    chot(TRUC_BUA[0],TRUC_BUA[1],.11,.022,'S',.006,8)

def co():
    bo('co')
    tam([(.125,-.44),(.124,-.48),(.12,-.535),(.136,-.57),(.182,-.607),(.226,-.616),(.259,-.612),(.27,-.60),(.205,-.565),(.185,-.489),(.19,-.44)],.055,'S',0,.01)
    chot(TRUC_CO[0],TRUC_CO[1],.15,.016,'S',.006,6)

def o_quay():
    bo('o_quay')
    o=moi(tien,[(X0,.15),(X0+.025,.18),(X1-.02,.18),(X1,.16)],'S',12,ZC)
    dao=[]
    for k in range(6):             # sáu rãnh lõm giữa các buồng đạn
        a=math.radians(30+60*k);c=Vector((0,math.sin(a)*.205,ZC+math.cos(a)*.205))
        dao.append(moi(tru,Vector((X0+.11,0,0))+c,Vector((X1-.05,0,0))+c,.045,'S',6))
    for k in range(6):             # sáu buồng đạn khoét ở mặt trước
        a=math.radians(60*k);c=Vector((0,math.sin(a)*.135,ZC+math.cos(a)*.135))
        dao.append(moi(tru,Vector((X1-.07,0,0))+c,Vector((X1+.02,0,0))+c,.036,'S',8))
    khoet(o,*dao)
    for k in range(6):
        a=math.radians(60*k);c=Vector((0,math.sin(a)*.135,ZC+math.cos(a)*.135))
        tru(Vector((X1-.069,0,0))+c,Vector((X1-.064,0,0))+c,.034,'C',8)        # đáy vỏ đạn trong buồng
    for k in range(6):             # khấc chặn ổ trên mặt ngoài
        a=math.radians(60*k);M=Matrix.Translation((0,0,ZC))@Matrix.Rotation(-a,4,'X')
        n=len(bo_nay());hop(X0+.09,.178,.05,.012,.03,'D',0,0);bo_nay()[n].data.transform(M)
    tien([(X0-.004,.1),(X0,.1)],'P',6,ZC)                                    # sao đẩy vỏ ở mặt sau

def canh_tay():
    bo('canh_tay')
    y,z=TRUC_O
    tam([(-.035,ZC+.02),(.035,ZC+.02),(y+.035,z+.0),(y+.03,z-.04),(y-.03,z-.04),(-.03,ZC-.04)],.034,'S',0,.006)
    o=bo_nay()[-1];o.data.transform(Matrix.Translation((.565,0,0))@Matrix(((0,0,1,0),(1,0,0,0),(0,1,0,0),(0,0,0,1))))   # tấm nằm trong mặt phẳng YZ
    tru((.548,y,z),(.585,y,z),.03,'S',8)
    tru((X1,0,ZC),(.585,0,ZC),.022,'P',8)                                     # que đẩy vỏ

def chot_o():
    bo('chot_o')
    tam([(-.03,-.02),(.08,-.02),(.09,.03),(-.03,.03)],.025,'S',.162,.008)

# ---------------- nòng (phụ kiện) ----------------
def nong(ten,L,khe):
    bo('pk_nong_'+ten)
    tien([(.548,.042),(.552,.05),(.56,.05),(.565,.045),(.572,.05),(.58,.05),(KHE,.05)],'S',8)   # đầu ren
    s=lambda zt,zb=-.07:mc2(zt,zb,.065,(.105,zt-.022),(.105,zb+.02),.085)
    than([(KHE,s(.105)),(.69,s(.105)),(.74,s(.09))],'S')
    tam([(KHE,-.05),(KHE,-.25),(.69,-.25),(.73,-.165),(.74,-.05)],.13,'S',0,.014)
    tien([(.74,.075),(L-.025,.075),(L-.01,.066)],'S',8)
    ong(L-.01,L,.066,.032,'S',8);tien([(L-.03,.032),(L-.01,.032)],'D',8)
    tien([(.74,.055),(L-.03,.055),(L-.012,.047),(L-.008,.027)],'S',8,-.112)
    tam([(.74,-.112),(L-.03,-.1),(L-.03,-.02),(.74,-.02)],.09,'S',0,0)
    o=moi(tam,[(.74,.06),(L-.03,.06),(L-.03,.10),(.74,.10)],.05,'S',0,.006)        # vè thông hơi
    n=max(1,round((L-.95)/.32));b=(L-.3-.82)/n
    if L>1.3: khoet(o,*[moi(hop,.82+b*(i+.5),.082,b*.62,.02,.2,'S',0,0) for i in range(n)])
    else: khoet(o,moi(hop,.86,.082,.12,.02,.2,'S',0,0))
    tam([(L-.16,.10),(L-.10,.142),(L-.035,.15),(L-.022,.10)],.034,'S',0,.006)         # đầu ruồi
    hop(L-.072,.13,.032,.024,.036,'R_cam',0,0)

# ---------------- ốp tay cầm (phụ kiện) ----------------
_bung=lambda t:.86+.14*math.sin(math.pi*min(1,t*1.3))
def _cat(p,z):
    """Hai mép trước, sau của đường bao p tại độ cao z."""
    xs=[]
    for (a,b),(c,d) in zip(p,p[1:]+p[:1]):
        if (b-z)*(d-z)<0 or b==z: xs.append(a+(c-a)*(z-b)/(d-b) if d!=b else a)
    return (min(xs),max(xs)) if xs else None
def _op(p,w,m,ztren,zduoi,n=18,vat=.32,bung=lambda t:1.):
    """Ốp tay cầm bằng mặt cắt tám cạnh nối theo chiều đứng: mỗi mặt cắt lấy mép trước, sau của đường bao p ở độ cao đó,
    nửa bề dày w (nhân bung(t), t=0 trên cùng, 1 dưới cùng). Hai đầu bo vát."""
    tr=[]
    for i in range(n+1):
        t=i/n;z=ztren+(zduoi-ztren)*t;c=_cat(p,z)
        if not c: continue
        a,b=c;ww=w*bung(t);tr.append((-z,mc(b,a,ww,1-vat,1-vat,vat*ww/max(b-a,1e-3),vat*ww/max(b-a,1e-3))))
    o=moi(than,tr,m);me=o.data
    me.transform(Matrix(((0,0,1,0),(0,1,0,0),(-1,0,0,0),(0,0,0,1))))
    return o
def op_go():
    bo('pk_op_go')
    _op(_thu([(-.20,-.29),(-.255,-.247),(-.39,-.21),(-.44,-.214),(-.46,-.26),(-.52,-.26),(-.565,-.28),(-.596,-.372),(-.655,-.444),(-.764,-.652),(-.814,-.827),(-.84,-1.03),(-.75,-1.068),(-.52,-1.062),(-.45,-1.04),(-.367,-.998),(-.332,-.962),(-.373,-.738),(-.362,-.606),(-.333,-.563),(-.258,-.548),(-.20,-.51),(-.145,-.485),(-.158,-.37)],.03),.14,'G',-.235,-1.05,20,.35,_bung)
    for q in(-1,1): tru((-.50,q*.11,-.62),(-.50,q*.13,-.62),.02,'S',8)
def op_cao_su():
    bo('pk_op_cao_su')
    _op(_thu([(-.27,-.345),(-.318,-.241),(-.41,-.227),(-.462,-.237),(-.591,-.307),(-.615,-.413),(-.675,-.503),(-.773,-.701),(-.842,-1.005),(-.85,-1.04),(-.757,-1.072),(-.636,-1.073),(-.475,-1.036),(-.428,-1.016),(-.416,-.999),(-.41,-.914),(-.363,-.856),(-.387,-.773),(-.346,-.70),(-.363,-.648),(-.358,-.601),(-.323,-.58),(-.225,-.591),(-.196,-.576),(-.156,-.522),(-.157,-.409),(-.214,-.388)],.03),.15,'R_cao_su',-.245,-1.06,22,.4,_bung)
    for q in(-1,1): tru((-.56,q*.12,-.70),(-.56,q*.14,-.70),.02,'S',8)
def op_vat():
    bo('pk_op_vat')
    # ốp cao su mặt đẽo lớn: dựng bằng mặt cắt nối nhau theo chiều đứng rồi dựng thẳng lên
    _op(_thu([(-.212,-.393),(-.293,-.263),(-.356,-.257),(-.437,-.268),(-.49,-.306),(-.56,-.333),(-.578,-.442),(-.747,-.714),(-.828,-1.016),(-.835,-1.07),(-.816,-1.09),(-.402,-.996),(-.397,-.962),(-.356,-.915),(-.367,-.815),(-.327,-.756),(-.338,-.68),(-.321,-.644),(-.304,-.635),(-.194,-.658),(-.154,-.645),(-.114,-.609),(-.104,-.439)],.03),.155,'R_cao_su',-.27,-1.075,12,.3,_bung)
    for q in(-1,1): tru((-.55,q*.125,-.72),(-.55,q*.145,-.72),.02,'S',8)

# ---------------- thanh ray trên sống ----------------
def ray_tren():
    bo('pk_ray_tren')
    tam([(.08,.103),(.50,.103),(.50,.142),(.08,.142)],.11,'S',0,.01)                         # đế kẹp trên sống
    s=mc2(.185,.14,.055,(.085,.172),(.085,.15),.06)
    than([(-.06,s),(.61,s)],'S')
    for i in range(8): hop(-.06+.0745*(i+1),.18,.03,.012,.172,'D',0,0)               # rãnh ray
    oc(.17,.122,.055,.014);oc(.41,.122,.055,.014)

DAI_NONG=dict(ngan=1.09,vua=1.66,dai=2.19)
PK=dict(nong_ngan=lambda:nong('ngan',1.09,1),nong_vua=lambda:nong('vua',1.66,3),nong_dai=lambda:nong('dai',2.19,4),
        op_go=op_go,op_cao_su=op_cao_su,op_vat=op_vat,ray_tren=ray_tren)

def _mo():
    """Tư thế mở (tạm, xem LỖI ĐÃ BIẾT): búa lên, cò bóp, ổ quay cùng cánh tay mở sang trái 85 độ."""
    _xoay(PARTS['bua'],-38,TRUC_BUA);_xoay(PARTS['co'],12,TRUC_CO)
    _xoay(PARTS['o_quay']+PARTS['canh_tay'],-85,TRUC_O,'X')

def dung(ds):
    khung();bua();co();o_quay();canh_tay();chot_o()
    if 'ray_tren' not in ds or (BAY and set(ds)==set(BAY)): ngam_sau()          # ray gắn thì thay thước ngắm sau
    if BAY and set(ds)==set(BAY):          # kiểu "so": khẩu trong ảnh mẫu còn lắp sẵn một nòng ngắn
        nong('ngan',1.09,1);PARTS['nong_goc']=PARTS.pop('pk_nong_ngan')
        for o in PARTS['nong_goc']: o['bo']='nong_goc'
    nong_=next((p[5:] for p in ds if p.startswith('nong_')),'ngan')
    for p in ds:
        if p in PK: PK[p]()
        elif p.startswith('kinh_'): bo('pk_'+p);C.lap(p[5:],GAN['kinh'])                   # kính dùng chung, cần ray
        elif p.startswith('dau_'): bo('pk_'+p);C.lap(p[4:],GAN_DAU[nong_])                 # đầu nòng dùng chung
    if len(sys.argv)>2 and sys.argv[2]=='mo': _mo()

TEN_KHAU='Súng lục ổ quay 6 viên (Colt Python)'
DAI=2.0
CAU_HINH={'mac_dinh':['nong_ngan','op_go'],'nong_vua':['nong_vua','op_cao_su','ray_tren','kinh_cham_do_hop'],
          'nong_dai':['nong_dai','op_vat','ray_tren','kinh_ong_ngan']}
GAN={'kinh':(.275,0,.185),'dau':(1.09,0,0,.075)}        # theo cấu hình mặc định
GAN_DAU={k:(v,0,0,.075) for k,v in DAI_NONG.items()}   # tâm miệng nòng theo từng nòng
THAO=dict(nong=(.9,0,0),op=(-.35,0,-.85),ray=(0,0,.5),kinh=(0,0,1.0),dau=(1.2,0,0),ngam_sau=(0,0,.35),bua=(-.35,0,.3),co=(.0,0,-.38),o_quay=(.15,0,-.9),canh_tay=(.8,0,-.6),chot_o=(0,.35,.3))
MO={}
BAY={'nong_ngan':((1.09,0,0),(1065,310)),'nong_vua':((1.66,0,0),(1113.3,432.7)),'nong_dai':((2.19,0,0),(1153.3,547.7)),
     'op_go':((-.83,0,-1.021),(84,502)),'op_cao_su':((-.83,0,-1.021),(187,527)),'op_vat':((-.83,0,-1.021),(289,547)),
     'ray_tren':((.61,0,.16),(879,233))}      # kiểu chụp "so": phụ kiện bày rời đúng chỗ trong ảnh mẫu (điểm trên phụ kiện, điểm ảnh)
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=13.0,nhin=(.5,0,-.3),a=(1.09,0,0),b=(0,0,0),pa=(781.5,367.5),pb=(575.4,320.4),luoi=(-1.4,1.3,-1.3,.6),
             den=((.6,0,-.4),5.5))

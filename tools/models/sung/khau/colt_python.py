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
- Ảnh mẫu bày khối đầu của nòng rời dài hơn trên khẩu lắp sẵn khoảng 0,05 đến 0,1; bản dựng theo khẩu lắp sẵn.
- Ảnh mẫu không cùng một phép chiếu cho mọi vật (nòng dài nằm thấp nghiêng hơn nòng ngắn khoảng 2 độ); máy ảnh chọn theo thân.
- Không dựng huy hiệu tròn trên ốp gỗ và vân khía nhám trên ốp: huy hiệu là dấu hãng, vân khía nhỏ dưới ngưỡng khung.
- Ốp tay cầm bày rời trong ảnh mẫu vẽ nhỏ hơn khung tay cầm khoảng 15%; bản dựng giữ cỡ vừa khung, nên chồng bóng ốp rời thấp.
- Nòng lắp sẵn trên thân ở ảnh mẫu không có đầu ruồi; bản dựng dùng đúng nòng ngắn có đầu ruồi.
- Máy ảnh: góc xoay thừa 0,91 độ (lệch 38, chúc 17, cách 13); chúc 18,2 cho góc xoay thừa 0 nhưng bóng dáng trùng kém hơn.
- Hãm giật dùng chung thu còn 0,65 lần cho vừa ống nòng 15 mm.
- Vỏ đạn trong buồng là đĩa đồng mỏng, ổ quay mở thì thấy. Que đẩy vỏ chỉ có đoạn lộ trước ổ, phần trong ống dưới nòng không dựng."""
from kit import *
import phu_kien_chung as C
import math
from mathutils import Matrix,Vector

VAT_LIEU_RIENG={'R_cam':dict(ten='Orange Sight Insert',kieu='nhua',mau='A9532C'),
                'R_cao_su':dict(ten='Grip Rubber',kieu='nhua',mau='474A4D'),   # cao su ốp sáng hơn nhựa N cho khớp ảnh mẫu
                'R_go_dam':dict(ten='Checkered Walnut',kieu='go',mau='5A3A28',mau2='4A2E1F')}   # mảng nhám trên ốp gỗ, chỉ khác màu
W=.085          # nửa bề dày thân khung
WC=.047         # nửa bề dày khung tay cầm
ZC,RO=-.12,.165 # trục và bán kính ổ quay
X0,X1=.13,.515  # mặt sau, mặt trước ổ quay
KHE=.555        # mặt trước cửa sổ ổ quay = mặt sau khối đầu nòng
TRUC_O=(.06,-.335)   # trục xoay mở ổ (y, z), bên trái dưới ổ
TRUC_BUA=(-.10,-.15)
TRUC_CO=(.13,-.40)

def _thu(p,d):
    """Thu đường bao vào trong một khoảng d (d âm thì nới ra)."""
    n=len(p);A=sum(p[i][0]*p[(i+1)%n][1]-p[(i+1)%n][0]*p[i][1] for i in range(n));sg=1 if A>0 else -1;r=[]
    for i in range(n):
        a,b,c=Vector(p[i-1]),Vector(p[i]),Vector(p[(i+1)%n])
        n1=Vector((-(b-a).y,(b-a).x)).normalized()*sg;n2=Vector((-(c-b).y,(c-b).x)).normalized()*sg;m=(n1+n2).normalized()
        k=d/max(m.dot(n1),.5);r.append((b.x+m.x*k,b.y+m.y*k))
    return r
def _doi(nua):
    """Mặt cắt đối xứng từ nửa phải [(y, z)] kể từ trên xuống."""
    return list(nua)+[(-y,z) for y,z in reversed(nua)]
# ---------------- khung ----------------
def _thuon(o,d1,d2,w1,w2):
    """Vuốt bề dày khung từ w1 (thân) xuống w2 (tay cầm) theo hướng chéo xuống phía sau: mặt hông liền một mảng, không có bậc."""
    d=lambda c:-.6*c.x-.8*c.z
    bm=bmesh.new();bm.from_mesh(o.data)
    for v in(d1,d2): bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(-.6*v,0,-.8*v),plane_no=(-.6,0,-.8))
    for v in bm.verts:
        t=min(1,max(0,(d(v.co)-d1)/(d2-d1)));v.co.y*=(w1+(w2-w1)*t)/w1
    bm.to_mesh(o.data);bm.free()
def khung():
    bo('khung')
    # một tấm liền từ tay cầm tới gầm cửa sổ ổ quay; mặt hông đọc ở mặt gần (y = -0,085), tay cầm ở y = -0,047
    o=moi(tam,[(.10,.118),(.02,.112),(.018,.084),(-.014,-.005),(-.07,-.073),(-.137,-.117),(-.238,-.158),(-.353,-.184),(-.387,-.204),(-.405,-.257),(-.428,-.298),
        (-.462,-.313),(-.503,-.366),(-.573,-.449),(-.621,-.519),(-.663,-.592),(-.70,-.67),(-.736,-.771),(-.761,-.871),(-.78,-.955),(-.781,-.998),(-.745,-1.018),(-.363,-1.008),
        (-.369,-.878),(-.375,-.787),(-.369,-.716),(-.346,-.619),(-.317,-.544),(-.282,-.491),(-.253,-.467),(-.221,-.452),(-.181,-.435),(-.124,-.422),(-.075,-.445),(-.03,-.49),(.0,-.479),
        (.022,-.439),(.061,-.408),(.117,-.392),(.303,-.383),(.352,-.389),(.396,-.415),(.424,-.45),(.455,-.425),(.482,-.402),(.519,-.39),(.62,-.386),(.62,-.27),(.539,-.288),(.116,-.295),(.116,.06),(.129,.062)],2*W,'S',0,.008)
    _thuon(o,.38,.47,W,WC)
    khoet(o,moi(tam,[(-.363,-.307),(-.444,-.332),(-.515,-.424),(-.58,-.529),(-.592,-.578),(-.562,-.599),(-.474,-.609),(-.416,-.643),(-.386,-.618),(-.346,-.504),(-.265,-.442),(-.259,-.396),(-.277,-.354),(-.311,-.32)],.3,'S',0,0),
            moi(tam,[(-.598,-.649),(-.652,-.73),(-.689,-.808),(-.701,-.867),(-.677,-.899),(-.623,-.93),(-.516,-.93),(-.463,-.909),(-.428,-.877),(-.422,-.75),(-.445,-.695),(-.48,-.67)],.3,'S',0,0),
            moi(tam,[(-.29,.16),(.0,.16),(-.005,-.03),(-.03,-.22),(-.17,-.24),(-.26,-.19)],.082,'S',0,0))      # rãnh búa
    tam([(-.34,-.31),(-.30,-.32),(-.486,-.625),(-.50,-.665),(-.53,-.65),(-.521,-.597)],.03,'S',0,0)            # thanh lò xo búa
    # mũi khung dưới, thu tròn về trước
    s=lambda w,zt,zb,k:mc(zt,zb,w,k,.7,.10,.12)
    than([(.60,s(W+.0005,-.2705,-.386,.9)),(.655,s(W+.0005,-.2705,-.372,.9)),(.685,s(.055,-.272,-.345,.8))],'S')
    # sống trên cửa sổ, vai vát từ x = 0,34 trở đi
    s=lambda zt,w1,z1:mc2(zt,w1,(W+.0005,z1),(W+.0005,.066),W-.004) if 0 else [(-w1,zt),(w1,zt),(W+.0005,z1),(W+.0005,.0625),(-W-.0005,.0625),(-W-.0005,z1)]
    than([(.09,s(.119,.079,.112)),(.33,s(.123,.079,.116)),(.43,s(.122,.052,.098)),(KHE,s(.120,.050,.096))],'S')
    # vành chắn sau ổ quay, tròn, nhô khỏi hông khung như ảnh mẫu
    tien([(.045,.125),(.085,.158),(.119,.163)],'S',16,ZC)
    # vòng cò
    dai(_thu([(.425,-.437),(.404,-.473),(.405,-.522),(.388,-.575),(.345,-.625),(.287,-.656),(.204,-.667),(.121,-.661),(.037,-.631),(-.014,-.583),(-.04,-.52),(-.045,-.46),(.1,-.40)],.012)[:-1],.024,.10,'S')
    for x,z,y,r in((-.33,-.234,W,.016),(-.097,-.274,W,.018),(.193,-.328,W,.014)): chot(x,z,y,r,'S',.005,8)
    oc(.346,-.332,W-.004,.02)
    for x,z in((-.70,-.945),(-.45,-.965)): chot(x,z,WC,.012,'D',.002,6)

def ngam_sau():
    bo('ngam_sau')
    # lá thước chạy trên sống, cuối lá là thước ngang có khe ngắm
    than([(.03,[(-.045,.105),(-.045,.134),(.045,.134),(.045,.105)]),(.13,[(-.045,.105),(-.045,.134),(.045,.134),(.045,.105)]),(.19,[(-.045,.105),(-.045,.128),(.045,.128),(.045,.105)]),(.345,[(-.032,.105),(-.032,.126),(.032,.126),(.032,.105)])],'S')
    o=moi(tam,[(.008,.092),(.004,.152),(.03,.17),(.05,.17),(.066,.155),(.07,.092)],.17,'S',0,.006)
    khoet(o,moi(hop,.04,.17,.2,.06,.045,'S',0,0))
    for q in(-1,1): tru((.036,q*.082,.115),(.036,q*.089,.115),.010,'D',6)

def bua():
    bo('bua')
    tam([(-.307,.026),(-.30,.038),(-.255,.054),(-.193,.056),(-.148,.026),(-.109,.022),(-.058,.049),(-.022,.05),(-.02,-.10),(-.06,-.19),(-.14,-.20),(-.145,-.11),(-.128,-.064),(-.156,-.02),(-.207,.01),(-.281,.018)],.072,'S',0,.006)
    P=[(-.262,.0525),(-.243,.0555),(-.224,.0565),(-.205,.0565),(-.188,.053),(-.173,.043),(-.16,.034)]
    for i,(x,z) in enumerate(P): hop(x,z,.007,.008,.073,'D',0,0,0 if i<4 else -42)      # khía trên móng búa

def co():
    bo('co')
    tam([(.063,-.38),(.063,-.428),(.091,-.453),(.13,-.472),(.125,-.527),(.159,-.578),(.215,-.612),(.259,-.618),(.275,-.606),(.254,-.594),(.204,-.575),(.172,-.546),(.161,-.507),(.177,-.472),(.218,-.423),(.222,-.38)],.044,'S',0,.006)

def o_quay():
    bo('o_quay')
    o=moi(tien,[(X0,RO-.022),(X0+.02,RO),(X1-.012,RO),(X1,RO-.012)],'S',24,ZC)
    dao=[];goc=lambda k,r:(math.sin(math.radians(k))*r,ZC+math.cos(math.radians(k))*r)
    for k in range(6):             # sáu rãnh lõm giữa các buồng đạn: đầu sau thon nhọn, hở ra mặt trước
        y,z=goc(30+60*k,RO+.026);dao.append(moi(tien,[(X0+.10,.012),(X0+.125,.036),(X0+.165,.054),(X1+.05,.054)],'S',8,z,y))
    for k in range(6):             # sáu buồng đạn khoét ở mặt trước
        y,z=goc(60*k,.112);dao.append(moi(tru,(X1-.07,y,z),(X1+.02,y,z),.033,'S',8))
    khoet(o,*dao)
    for k in range(6):
        y,z=goc(60*k,.112);tru((X1-.069,y,z),(X1-.064,y,z),.0325,'D',8)          # đáy buồng tối
        bm=bmesh.new();r=RO*math.cos(math.pi/24)+.0008;M=Matrix.Translation((0,0,ZC))@Matrix.Rotation(-math.radians(60*k),4,'X')
        bm.verts.ensure_lookup_table();V=[[bm.verts.new((x,y,zz)) for x,y in((X0+.035,.021),(X0+.075,.021),(X0+.06,-.021),(X0+.045,-.021))] for zz in(r-.006,r)]
        bm.faces.new(V[0]);bm.faces.new(V[1][::-1])
        for i in range(4): bm.faces.new((V[0][i],V[0][(i+1)%4],V[1][(i+1)%4],V[1][i]))
        bm.transform(M);_xong_mot(bm,'D')                                            # khấc chặn ổ
    tien([(X0-.004,.07),(X0,.07)],'P',6,ZC)                                    # sao đẩy vỏ ở mặt sau
def _xong_mot(bm,m):
    from kit import _xong
    return _xong(bm,m)

def canh_tay():
    bo('canh_tay')
    y,z=TRUC_O
    tam([(-.035,ZC+.03),(.035,ZC+.03),(.05,ZC-.03),(y+.024,z),(y+.018,z-.028),(y-.02,z-.028),(-.045,ZC-.05)],.026,'S',0,.004)
    o=bo_nay()[-1];o.data.transform(Matrix.Translation((.536,0,0))@Matrix(((0,0,1,0),(1,0,0,0),(0,1,0,0),(0,0,0,1))))   # tấm nằm trong mặt phẳng YZ
    tru((X1-.01,0,ZC),(.553,0,ZC),.022,'P',8)                                 # que đẩy vỏ

def chot_o():
    bo('chot_o')
    tam([(-.07,-.10),(.02,-.10),(.035,-.06),(.02,-.035),(-.07,-.05)],.028,'S',W+.01,.008)

# ---------------- nòng (phụ kiện) ----------------
_NONG=[(.03,.066),(.062,.040),(.078,-.004),(.068,-.047),(.048,-.074),(.060,-.098),(.057,-.13),(.03,-.165)]      # ống nòng trên, gờ dưới nòng liền một khối
_KHOI=[(.050,.120),(.0855,.096),(.0855,.052),(.099,-.004),(.088,-.052),(.078,-.076),(.082,-.13),(.066,-.266)]
_KHOI2=[(.046,.103),(.064,.082),(.072,.048),(.093,-.006),(.082,-.050),(.064,-.074),(.080,-.108),(.048,-.168)]
def nong(ten,L,khe):
    bo('pk_nong_'+ten)
    b=[(.500,.044)]
    for i in range(3): b+=[(.507+i*.016,.050),(.515+i*.016,.050),(.519+i*.016,.044)]
    tien(b+[(KHE+.01,.044)],'S',10,.0)                                          # đầu ren
    than([(KHE,_doi(_KHOI)),(.665,_doi(_KHOI)),(.700,_doi([(.049,.114),(.077,.090),(.081,.052),(.098,-.004),(.087,-.052),(.074,-.076),(.082,-.12),(.055,-.236)])),(.735,_doi(_KHOI2))],'S')
    than([(.733,_doi([(y*1.05,z*1.02) for y,z in _NONG])),(.742,_doi([(y*1.05,z*1.02) for y,z in _NONG]))],'D')   # khe tối sau khối
    than([(.738,_doi(_NONG)),(L-.03,_doi(_NONG))],'S')
    tien([(L-.032,.060),(L-.028,.060)],'D',12)
    ong(L-.028,L-.006,.065,.036,'S',12);ong(L-.006,L,.058,.036,'S',12);tien([(L-.024,.0365),(L-.02,.0365)],'D',12)
    # vè thông hơi: vách đứng có khe, trên là gờ rộng hơn
    o=moi(tam,[(.738,.05),(L-.03,.05),(L-.022,.098),(.738,.098)],.044,'S',0,0)
    than([(.738,[(-.021,.112),(.021,.112),(.031,.103),(.031,.090),(-.031,.090),(-.031,.103)]),(L-.028,[(-.021,.112),(.021,.112),(.031,.103),(.031,.090),(-.031,.090),(-.031,.103)])],'S')
    khoet(o,*[moi(hop,x,.077,.17,.017,.2,'S',0,0) for x in khe])
    # đầu ruồi
    o=moi(tam,[(L-.18,.108),(L-.115,.142),(L-.045,.157),(L-.022,.150),(L-.016,.108)],.036,'S',0,.004)
    tam([(L-.116,.136),(L-.116,.1435),(L-.07,.1535),(L-.07,.142)],.037,'R_cam',0,0)

# ---------------- ốp tay cầm (phụ kiện) ----------------
def _cat(p,z):
    """Hai mép trước, sau của đường bao p tại độ cao z."""
    xs=[]
    for (a,b),(c,d) in zip(p,p[1:]+p[:1]):
        if (b-z)*(d-z)<0 or b==z: xs.append(a+(c-a)*(z-b)/(d-b) if d!=b else a)
    return min(xs),max(xs)
def _op(p,tram,m,phang=(.16,.64)):
    """Ốp tay cầm bằng mặt cắt mười hai cạnh nối theo chiều đứng. p: đường bao nhìn ngang; tram: (z, nửa dày, phần dày còn lại ở mép sau, ở mép trước);
    phang: đoạn hông phẳng tính theo bề rộng. Khe trên cho khung lọt vào được khoét thật."""
    tr=[];f1,f2=phang
    for z,w,s,t in tram:
        a,b=_cat(p,z);X=lambda k:a+(b-a)*k
        nua=[(X(0),w*s*.6),(X(f1*.4),w*(s+1)/2),(X(f1),w),(X(f2),w),(X((f2+1.1)/2),w*(t+1.15)/2),(X(1),w*t)]
        nua=[(x,min(y,w)) for x,y in nua];tr.append((-z,[(y,x) for x,y in nua]+[(-y,x) for x,y in reversed(nua)]))
    o=moi(than,tr,m)
    o.data.transform(Matrix(((0,0,1,0),(0,1,0,0),(-1,0,0,0),(0,0,0,1))))
    khoet(o,moi(tam,[(-.60,-.12),(-.52,-.285),(-.472,-.316),(-.512,-.369),(-.582,-.452),(-.65,-.56),(-.55,-.66),(-.36,-.62),(-.302,-.52),(-.262,-.478),(-.10,-.47),(-.10,-.12)],.104,m,0,0))
    return o
def op_go():
    bo('pk_op_go')
    P=[(-.504,-.226),(-.434,-.236),(-.37,-.26),(-.313,-.307),(-.267,-.371),(-.238,-.437),(-.216,-.488),(-.232,-.506),(-.285,-.514),(-.308,-.56),(-.33,-.64),(-.346,-.73),(-.342,-.86),(-.33,-.95),(-.325,-1.0),(-.345,-1.04),(-.48,-1.062),(-.66,-1.062),(-.78,-1.045),(-.812,-1.02),
       (-.812,-.96),(-.796,-.887),(-.774,-.765),(-.749,-.671),(-.724,-.591),(-.688,-.51),(-.652,-.438),(-.61,-.374),(-.574,-.331),(-.55,-.284),(-.538,-.25)]
    _op(P,[(-.229,.078,1,1),(-.26,.086,1,1),(-.31,.088,.95,1),(-.375,.090,.9,1),(-.44,.092,.8,1),(-.487,.093,.75,1),(-.508,.094,.72,.8),(-.56,.095,.7,.45),(-.65,.096,.7,.4),(-.76,.098,.7,.4),(-.88,.100,.7,.4),(-.99,.102,.7,.42),(-1.035,.100,.7,.45),(-1.06,.085,.7,.5)],'G',(.10,.62))
    # mảng nhám hai bên: tấm mỏng nghiêng theo hông ốp, viền tối bao ngoài
    Q=[(-.655,-.475),(-.605,-.56),(-.53,-.605),(-.475,-.615),(-.488,-.70),(-.500,-.80),(-.492,-.90),(-.475,-.985),(-.60,-1.0),(-.72,-.99),(-.768,-.965),(-.755,-.86),(-.73,-.73),(-.695,-.58)]
    for q in(-1,1):
        for pp,dy,m in((Q,.0015,'D'),(_thu(Q,.008),.003,'R_go_dam')):
            o=moi(tam,pp,.02,m,0,0)
            for v in o.data.vertices: v.co.y=q*(.0925+(-.44-v.co.z)*.0172+dy-(0 if v.co.y*q>0 else .012))
        tru((-.62,q*.09,-.74),(-.62,q*.107,-.74),.020,'S',8)
        tru((-.455,q*.08,-.41),(-.455,q*.096,-.41),.036,'P',12)
def _oc_op(x,z,w):
    for q in(-1,1): tru((x,q*(w-.02),z),(x,q*(w+.004),z),.021,'S',8);tru((x,q*(w-.02),z),(x,q*(w+.006),z),.011,'D',6)
def op_cao_su():
    bo('pk_op_cao_su')
    P=[(-.563,-.243),(-.522,-.243),(-.43,-.255),(-.401,-.328),(-.36,-.379),(-.303,-.408),(-.245,-.424),(-.222,-.466),(-.215,-.51),(-.23,-.555),(-.268,-.592),(-.305,-.606),(-.33,-.64),(-.31,-.705),(-.345,-.765),(-.345,-.815),(-.318,-.862),(-.35,-.92),(-.345,-.97),(-.335,-1.01),(-.36,-1.05),(-.50,-1.072),(-.66,-1.075),(-.79,-1.055),(-.825,-1.02),
       (-.812,-.96),(-.789,-.847),(-.763,-.729),(-.726,-.604),(-.665,-.476),(-.617,-.384),(-.581,-.294)]
    _op(P,[(-.246,.074,1,1),(-.29,.086,.95,1),(-.38,.092,.85,1),(-.43,.096,.8,1),(-.47,.098,.75,.95),(-.51,.098,.7,.8),(-.555,.098,.7,.7),(-.603,.098,.7,.5),(-.64,.098,.7,.42),(-.705,.099,.7,.5),(-.765,.100,.7,.42),(-.815,.101,.7,.42),(-.862,.102,.7,.5),(-.92,.103,.7,.42),(-1.0,.104,.7,.45),(-1.045,.102,.7,.5),(-1.072,.085,.7,.5)],'R_cao_su',(.14,.62))
    _oc_op(-.60,-.77,.1)
def op_vat():
    bo('pk_op_vat')
    # ốp cao su mặt đẽo lớn: ít mặt cắt hơn nên mỗi mảng to hơn
    P=[(-.53,-.29),(-.466,-.29),(-.383,-.295),(-.356,-.354),(-.31,-.404),(-.252,-.433),(-.195,-.462),(-.172,-.52),(-.178,-.585),(-.212,-.64),(-.262,-.668),(-.305,-.672),(-.325,-.70),(-.302,-.765),(-.342,-.825),(-.345,-.868),(-.318,-.926),(-.348,-.98),(-.345,-1.03),(-.375,-1.075),(-.50,-1.10),(-.67,-1.105),(-.78,-1.085),(-.822,-1.045),
       (-.812,-.99),(-.785,-.88),(-.752,-.756),(-.718,-.655),(-.673,-.565),(-.601,-.455),(-.565,-.40),(-.54,-.339)]
    _op(P,[(-.292,.074,1,1),(-.354,.088,.9,1),(-.435,.096,.75,1),(-.52,.100,.6,.9),(-.60,.098,.65,.7),(-.67,.100,.5,.42),(-.765,.098,.62,.5),(-.845,.104,.5,.40),(-.926,.100,.62,.5),(-1.03,.106,.5,.42),(-1.075,.10,.55,.45),(-1.102,.08,.6,.5)],'R_cao_su',(.24,.55))
    _oc_op(-.59,-.80,.1)

# ---------------- thanh ray trên sống ----------------
def ray_tren():
    bo('pk_ray_tren')
    tam([(.08,.103),(.50,.103),(.50,.142),(.08,.142)],.11,'S',0,.01)                         # đế kẹp trên sống
    s=mc2(.185,.14,.055,(.085,.172),(.085,.15),.06)
    than([(-.06,s),(.61,s)],'S')
    for i in range(8): hop(-.06+.0745*(i+1),.18,.03,.012,.172,'D',0,0)               # rãnh ray
    oc(.17,.122,.055,.014);oc(.41,.122,.055,.014)

DAI_NONG=dict(ngan=1.09,vua=1.66,dai=2.19)
KHE_VE=dict(ngan=[.89],vua=[.908,1.196,1.484],dai=[.93,1.27,1.61,1.95])      # tâm các khe trên vè
PK=dict(nong_ngan=lambda:nong('ngan',1.09,KHE_VE['ngan']),nong_vua=lambda:nong('vua',1.66,KHE_VE['vua']),nong_dai=lambda:nong('dai',2.19,KHE_VE['dai']),
        op_go=op_go,op_cao_su=op_cao_su,op_vat=op_vat,ray_tren=ray_tren)

def dung(ds):
    khung();bua();co();o_quay();canh_tay();chot_o()
    if 'ray_tren' not in ds or (BAY and set(ds)==set(BAY)): ngam_sau()          # ray gắn thì thay thước ngắm sau
    if BAY and set(ds)==set(BAY):          # kiểu "so": khẩu trong ảnh mẫu còn lắp sẵn một nòng ngắn
        nong('ngan',1.09,KHE_VE['ngan']);PARTS['nong_goc']=PARTS.pop('pk_nong_ngan')
        for o in PARTS['nong_goc']: o['bo']='nong_goc'
    nong_=next((p[5:] for p in ds if p.startswith('nong_')),'ngan')
    for p in ds:
        if p in PK: PK[p]()
        elif p.startswith('kinh_'): bo('pk_'+p);C.lap(p[5:],GAN['kinh'])                   # kính dùng chung, cần ray
        elif p.startswith('dau_'): bo('pk_'+p);C.lap(p[4:],GAN_DAU[nong_],tl=.65)          # đầu nòng dùng chung, thu cho vừa nòng nhỏ

TEN_KHAU='Súng lục ổ quay 6 viên (Colt Python)'
DAI=2.0
CAU_HINH={'mac_dinh':['nong_ngan','op_go'],'nong_vua':['nong_vua','op_cao_su','ray_tren','kinh_cham_do_hop'],
          'nong_dai':['nong_dai','op_vat','ray_tren','kinh_ong_ngan','dau_ham_giat']}
GAN={'kinh':(.275,0,.185),'dau':(1.09,0,0,.075)}        # theo cấu hình mặc định
GAN_DAU={k:(v,0,0,.075) for k,v in DAI_NONG.items()}   # tâm miệng nòng theo từng nòng
THAO=dict(nong=(.9,0,0),op=(-.35,0,-.85),ray=(0,0,.5),kinh=(0,0,1.0),dau=(1.2,0,0),ngam_sau=(0,0,.35),bua=(-.35,0,.3),co=(.0,0,-.38),o_quay=(.15,0,-.9),canh_tay=(.8,0,-.6),chot_o=(0,.35,.3))
MO=dict(bua=dict(tam=(TRUC_BUA[0],0,TRUC_BUA[1]),truc=(0,1,0),xoay=-38),co=dict(tam=(TRUC_CO[0],0,TRUC_CO[1]),truc=(0,1,0),xoay=12),
       o_quay=dict(tam=(0,)+TRUC_O,truc=(1,0,0),xoay=-85),canh_tay=dict(tam=(0,)+TRUC_O,truc=(1,0,0),xoay=-85))   # búa lên, cò bóp, ổ quay mở sang trái
BAY={'nong_ngan':((1.09,0,0),(1065,310)),'nong_vua':((1.66,0,0),(1113.3,432.7)),'nong_dai':((2.19,0,0),(1153.3,547.7)),
     'op_go':((-.83,0,-1.021),(84,502)),'op_cao_su':((-.83,0,-1.021),(187,527)),'op_vat':((-.83,0,-1.021),(289,547)),
     'ray_tren':((.61,0,.16),(879,233))}      # kiểu chụp "so": phụ kiện bày rời đúng chỗ trong ảnh mẫu (điểm trên phụ kiện, điểm ảnh)
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=13.0,nhin=(.5,0,-.3),a=(1.09,0,0),b=(0,0,0),pa=(781.5,367.5),pb=(575.4,320.4),luoi=(-1.4,1.3,-1.3,.6),
             den=((.6,0,-.4),5.5))

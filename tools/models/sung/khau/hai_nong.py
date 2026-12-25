"""Khẩu 8: súng săn hai nòng ngang, bẻ gập quanh chốt bản lề. Nòng dài 510 mm, cả khẩu với báng gỗ dài khoảng 970 mm.
Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/08-hai-nong.png) bằng do/may_anh.py và do/luoi.py;
không lấy từ khẩu nào khác. Đối chiếu súng thật cùng loại: hai nòng ngang cỡ 12, nòng ngắn kiểu xe ngựa 20 in, lòng nòng 18,5 mm.
x = 0 ở mặt vách chắn sau (đuôi nòng), z = 0 là trục hai nòng, y = 0 giữa hai nòng. Chất: S thép, P thép sáng, D đen, N cao su, R_go gỗ, R_nhua nhựa.
Bộ phận gốc: khung (vách chắn, máng bản lề, tấm khóa, hai đuôi, vòng cò), co (hai cò), can_mo (cần mở), nong (hai nòng, gân, mấu).
Phụ kiện: bang_go, bang_ngan, bang_nhua; op_go, op_nhua; nong_ngan; dau_ong_siet, dau_ham_giat; kinh_thanh_ngam. Kính chấm đỏ: dùng chung (phu_kien_chung).

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục Y) là số ước theo súng thật; ảnh ba phần tư không cho số đó.
- Nòng trong ảnh mẫu dày hơn vòng miệng nòng của chính ảnh (bóng dáng cần bán kính 0,133; vòng miệng đo được 0,115). Theo bóng dáng.
- Ảnh mẫu không có búa ngoài: đây là súng búa trong, cần mở nằm trên đuôi. Giao việc ghi "hai búa": không dựng, theo ảnh.
- Cần mở trong ảnh chạy tới trên đuôi nòng; ở đây dừng sau vách chắn để nòng bẻ được.
- Ống siết chùm và hãm giật trong ảnh to hơn nòng; hai nòng sát nhau nên làm bằng cỡ nòng để không xuyên nhau.
- Mặt ca rô trên báng và ốp gỗ không dựng (không vẽ hoa văn lên bề mặt).
- Nòng ngắn chỉ dài 200 mm theo ảnh mẫu, ngắn hơn ốp tay, nên cấu hình nòng ngắn không có ốp.
- Kính chung không lắp thẳng lên súng hai nòng: cần thanh ngắm (kinh_thanh_ngam) làm đế. Đầu nòng chung (giảm thanh) không lắp được hai nòng, nên GAN không có 'dau'.
- Bản lề nòng xoay quanh trục Y: chup.py chưa có kiểu MO này, tạm làm bằng _mo_ban_le() trong tệp này."""
from kit import *
import kit,math,sys,bmesh
import phu_kien_chung as C
from mathutils import Matrix,Vector

T='R_thep'                 # thép của khẩu này: sáng hơn S một chút, theo ảnh mẫu
RB,RM=.142,.133            # bán kính nòng: đoạn buồng đạn, đầu nòng (đọc theo bóng dáng)
XN=5.1                     # đầu nòng dài
XN_NGAN=2.0                # đầu nòng ngắn
W=.27                      # nửa bề dày khung (số ước)
HINGE=(.985,-.315)         # chốt bản lề (x, z), trục Y
LAP=dict(xn=XN)            # đầu nòng của cấu hình đang dựng, cho phụ kiện đầu nòng

# ---------------- hàm dựng riêng của khẩu ----------------
def bang_tram(tram,m,k=1.):
    """Báng theo trạm dọc X: (x, mép trên, mép dưới, nửa dày). Mặt cắt tám điểm, vát rộng trên và dưới. k: co dọc về phía đầu báng."""
    return than([(-.83+(x+.83)*k,mc2(t,b,.58*w,(w,t-.22*(t-b)),(w,b+.25*(t-b)),.55*w)) for x,t,b,w in tram],m)
def than_duong(duong,m):
    """Khối vuốt theo đường cong trong mặt XZ: (x, z, nửa cao trên, nửa cao dưới, nửa dày). Mặt cắt vuông góc với đường."""
    P=[Vector((x,z)) for x,z,*_ in duong];bm=bmesh.new();R=[]
    for i,(x,z,ht,hd,w) in enumerate(duong):
        a=P[max(i-1,0)];b=P[min(i+1,len(P)-1)];t=(b-a).normalized();n=Vector((t.y,-t.x))
        if n.y<0: n=-n
        s=mc2(ht,-hd,.58*w,(w,ht*.55),(w,-hd*.55),.55*w)
        R.append([bm.verts.new((x+n.x*h,y,z+n.y*h)) for y,h in s])
    bm.faces.new(R[0]);bm.faces.new(R[-1][::-1])
    for a,b in zip(R,R[1:]):
        for j in range(8): bm.faces.new((a[j],a[(j+1)%8],b[(j+1)%8],b[j]))
    return kit._xong(bm,m)
def xoay_bo(ten,M):
    """Biến đổi mọi khối của một bộ phận (cả dao khoét đi kèm) bằng ma trận M."""
    for o in PARTS.get(ten,[]):
        for q in [o]+[md.object for md in o.modifiers if md.type=='BOOLEAN']:
            q.data.transform(M@Matrix.Translation(q.location));q.location=(0,0,0)

# ---------------- khung ----------------
def khung():
    bo('khung')
    # thân khung nhìn ngang: vách chắn sau, máng bản lề phía trước, khối sau vách
    tam([(-.08,.06),(0,.06),(0,-.165),(.9,-.165),(1.06,-.185),(1.125,-.25),(1.13,-.34),(1.08,-.405),(.9,-.425),(.0,-.462),(-.12,-.468),(-.3,-.445),
         (-.44,-.4),(-.5,-.27),(-.44,-.13),(-.3,-.05)],2*W,T,0,.02)
    for sy in(-1,1): tien([(-.1,RB+.008),(0,RB+.008)],T,8,y=sy*RB)          # vai ôm đuôi hai nòng
    for sy in(-1,1):                                                           # tấm khóa hai bên, đầu sau tròn
        tam([(-.49,-.25),(-.45,-.16),(-.37,-.125),(-.03,-.105),(-.03,-.39),(-.37,-.375),(-.45,-.34)],.02,T,sy*(W+.008),.006)
        oc(-.378,-.248,W+.016,.022,T);oc(.07,-.39,W,.02,T)
        tam([(.08,-.2),(.62,-.2),(.75,-.24),(.79,-.31),(.75,-.38),(.62,-.41),(.08,-.43)],.016,T,sy*(W+.006),.006)   # má máng bản lề, đầu tròn
    chot(HINGE[0],HINGE[1],W,.045,T,.014,8)                                  # chốt bản lề
    # đuôi trên và đuôi dưới (luồn vào báng), cột nối
    tam([(-.08,.04),(-.26,-.03),(-.6,-.12),(-1.09,-.205),(-1.5,-.345),(-1.86,-.49),(-1.85,-.55),(-1.5,-.4),(-1.09,-.26),(-.6,-.175),(-.26,-.09)],.17,T,0,.012)
    tam([(-.2,-.41),(-.6,-.47),(-.95,-.56),(-1.25,-.66),(-1.48,-.76),(-1.47,-.815),(-1.25,-.72),(-.95,-.62),(-.6,-.56),(-.25,-.55)],.15,T,0,.012)
    hop(-.89,-.43,.065,.26,.07,T,0,.008,-14)
    tam([(-1.12,-.215),(-1.08,-.175),(-.86,-.13),(-.74,-.13),(-.72,-.16),(-.76,-.19)],.08,T,0,.008)   # nút an toàn trên đuôi
    dai([(-1.0,-.66),(-.85,-.75),(-.76,-.885),(-.64,-.96),(-.45,-.965),(-.24,-.89),(-.07,-.77),(.0,-.63),(-.04,-.47)],.05,.075,T)    # vòng cò
    bo('co')                                                                   # hai cò: trước bắn nòng phải, sau bắn nòng trái
    for dx in(0,.26): tam([(x+dx,z) for x,z in((-.66,-.58),(-.62,-.7),(-.575,-.8),(-.56,-.875),(-.59,-.885),(-.625,-.8),(-.67,-.71),(-.71,-.58))],.035,T,0,.006)
    bo('can_mo')                                                               # cần mở trên đuôi, gạt sang phải để bẻ nòng
    tam([(-.63,-.13),(-.61,.0),(-.58,.09),(-.52,.095),(-.49,.0),(-.3,-.005),(-.1,.09),(-.02,.12),(-.02,.075),(-.1,.05),(-.3,-.045),(-.5,-.11)],.1,T,0,.012)

# ---------------- nòng ----------------
def nong(ten='nong',xn=XN,ngan=False):
    bo(ten);xb=.7 if ngan else .95
    for sy in(-1,1):
        y=sy*RB
        tien([(0,RB),(.1,RB),(.1,RB+.006),(.16,RB+.006),(.16,RB),(xb,RB),(xb+.04,.141),(xn-.3,RM)],T,8,y=y)
        ong(xn-.3,xn,RM,.095,T,8,y=y);tien([(xn-.3,.096),(xn-.29,.096)],'D',8,y=y)
    tam([(0,.0),(0,.118),(xn-.02,.108),(xn-.02,.0)],.11,T,0,.004)            # gân trên giữa hai nòng
    tam([(0,.0),(0,-.1),(xn-.02,-.095),(xn-.02,.0)],.11,T,0,.004)            # gân dưới
    cau((xn-.1,0,.125),.02,'P',6,4)                                            # đầu ruồi hạt
    for a,b in((.1,.35),(.5,.75)): tam([(a,-.08),(a,-.27),(b-.04,-.27),(b,-.22),(b,-.08)],.13,T,0,.01)   # hai mấu dưới đuôi nòng, lọt vào máng khung
    if ngan:
        tam([(.78,-.08),(.78,-.2),(1.0,-.24),(1.18,-.18),(1.2,-.08)],.14,T,0,.012);hop(1.38,-.2,.14,.18,.08,T,0,.012)
    else:
        tam([(.8,-.08),(.8,-.17),(1.12,-.22),(1.45,-.3),(2.0,-.26),(2.08,-.12),(2.08,-.08)],.16,T,0,.012)   # móc trước bản lề
        hop(2.21,-.2,.26,.2,.08,T,0,.012)                                    # mấu giữ ốp

# ---------------- báng ----------------
def nap_bang(m=T):
    """Chụp thép đầu báng ôm đuôi khung; lỗ vuông nhận hai đuôi."""
    than([(-.78,mc2(-.068,-.705,.12,(.205,-.21),(.205,-.56),.115)),(-.75,mc2(-.06,-.7,.13,(.215,-.2),(.215,-.55),.12)),(-.52,mc2(-.045,-.64,.13,(.215,-.18),(.215,-.5),.12)),
          (-.5,mc2(-.055,-.625,.11,(.2,-.18),(.2,-.5),.1))],m)
    hop(-.495,-.33,.012,.4,.1,'D',0,0)
def de_bang(x,t,b,w):
    """Đế cao su đuôi báng."""
    than([(x-.12,mc2(t-.01,b+.01,.58*w,(w,t-.2),(w,b+.25),.55*w)),(x,mc2(t,b,.58*w,(w,t-.2),(w,b+.25),.55*w))],'N')
KB,KN,KG=.92,.95,.94      # co dọc báng gỗ, báng nhựa, tay cầm: lần chồng bóng dáng đầu dài hơn ảnh mẫu 5 đến 8%
def bang_go():
    bo('pk_bang_go')
    bang_tram([(-4.5,-.46,-1.79,.2),(-3.6,-.4,-1.495,.195),(-2.6,-.335,-1.16,.185),(-2.17,-.31,-1.25,.17),(-1.95,-.38,-1.32,.165),(-1.79,-.4,-1.28,.16),
               (-1.58,-.33,-.93,.16),(-1.41,-.275,-.81,.165),(-.83,-.07,-.7,.2)],'R_go',KB)
    de_bang(-.83-3.67*KB,-.46,-1.79,.205);nap_bang()
    vong(-.83-2.73*KB,-1.47,.04,.07,.012,T)                                              # khoen dây đeo
def bang_nhua():
    bo('pk_bang_nhua')
    bang_tram([(-4.42,-.53,-1.87,.2),(-3.5,-.45,-1.56,.195),(-2.6,-.355,-1.2,.185),(-2.24,-.325,-1.21,.17),(-2.05,-.42,-1.33,.165),(-1.94,-.45,-1.35,.16),
               (-1.66,-.37,-.95,.16),(-1.39,-.27,-.7,.165),(-.83,-.07,-.7,.2)],'R_nhua',KN)
    de_bang(-.83-3.59*KN,-.53,-1.87,.205);nap_bang()
    vong(-.83-2.67*KN,-1.53,.04,.07,.012,T)
def bang_ngan():
    """Báng chỉ có tay cầm súng lục, uốn xuống."""
    bo('pk_bang_ngan')
    than_duong([(-.83+(x+.83)*KG,z,a,b,w) for x,z,a,b,w in((-.83,-.385,.315,.315,.2),(-1.2,-.42,.29,.29,.18),(-1.6,-.53,.25,.26,.165),(-2.0,-.71,.23,.25,.16),(-2.32,-.93,.22,.23,.16),(-2.55,-1.13,.2,.2,.155),(-2.62,-1.25,.13,.14,.12))],'R_go')
    nap_bang()

# ---------------- ốp tay ----------------
def op_mat(t,b,w):
    """Mặt cắt ốp tay hình máng: ôm dưới hai nòng."""
    return [(-w*.95,t),(-w,(t+b)*.5),(-w*.8,b+.04),(-w*.35,b),(w*.35,b),(w*.8,b+.04),(w,(t+b)*.5),(w*.95,t),(w*.82,t-.03),(.12,-.145),(-.12,-.145),(-w*.82,t-.03)]
def op_go():
    bo('pk_op_go')
    than([(1.15,op_mat(.04,-.37,.29)),(1.6,op_mat(.06,-.41,.3)),(3.1,op_mat(.06,-.4,.3)),(3.5,op_mat(.04,-.36,.285)),(3.66,op_mat(.0,-.28,.25))],'R_go')
def op_nhua():
    bo('pk_op_nhua')
    o=moi(than,[(1.15,op_mat(.05,-.44,.3)),(3.25,op_mat(.05,-.44,.3)),(3.45,op_mat(.02,-.38,.285))],'R_nhua')
    khoet(o,*[moi(hop,x,-.2,.3,.07,.7,'R_nhua',0,0) for x in(1.75,2.25,2.75)])     # ba khe gắn phụ kiện hai bên
    for x in(1.55,1.95,2.35,2.75): than([(x,op_mat(-.1,-.455,.305)),(x+.06,op_mat(-.1,-.455,.305))],'R_nhua')   # gờ chống trượt dưới bụng

# ---------------- nòng ngắn, đầu nòng, thanh ngắm ----------------
def nong_ngan(): nong('pk_nong_ngan',XN_NGAN,True)
def dau_ong_siet():
    x=LAP['xn']
    for sy in(-1,1):
        y=sy*RB;bo('pk_dau_ong_siet'+('2' if sy>0 and BAY_DANG() else ''))
        tien([(x-.28,.094),(x+.02,.094)],T,8,y=y)
        for k in range(3): tien([(x-.24+k*.07,.104),(x-.21+k*.07,.104)],T,8,y=y)   # ren (ẩn trong nòng khi lắp)
        tien([(x,.13),(x+.3,.13),(x+.31,.125),(x+.33,.125),(x+.34,.13),(x+.62,.13),(x+.65,.12)],T,8,y=y)
        tien([(x+.645,.095),(x+.655,.095)],'D',8,y=y)
        for k in range(4):
            a=math.radians(45+90*k);hop(x+.61,math.cos(a)*.12,.06,.03,.04,'D',y+math.sin(a)*.12,0)
def dau_ham_giat():
    x=LAP['xn']
    for sy in(-1,1):
        y=sy*RB;bo('pk_dau_ham_giat'+('2' if sy>0 and BAY_DANG() else ''));o=moi(tien,[(x,.13),(x+.2,.13),(x+.22,.135),(x+.84,.135),(x+.86,.125)],T,8,0,y)
        dao=[moi(hop,x+a,0,.12,.12,.12,T,y-sy*.13,0) for a in(.38,.6)]+[moi(hop,x+a,.13,.05,.08,.05,T,y,0) for a in(.32,.44,.56)]
        khoet(o,*dao);tien([(x+.855,.095),(x+.865,.095)],'D',8,y=y)
        for a in(.38,.6): hop(x+a,0,.1,.1,.02,'D',y-sy*.09,0)
def kinh_thanh_ngam():
    bo('pk_kinh_thanh_ngam')
    s_=mc2(.3,.14,.06,(.1,.27),(.1,.17),.085)
    o=moi(than,[(.3,s_),(2.47,s_)],T)                                        # thanh ray trên gân, vát mép trên
    khoet(o,*[moi(hop,(a+b)/2,.22,b-a,.045,.3,T,0,0) for a,b in((.62,1.22),(1.45,2.1))])   # khe dọc xuyên ngang
    for a,b in((.62,1.22),(1.45,2.1)): hop((a+b)/2,.22,b-a,.045,.06,'D',0,0)
    tam([(.3,.29),(.3,.42),(.36,.42),(.39,.35),(.5,.33),(.5,.29)],.17,T,0,.01)  # thước ngắm sau
    tam([(2.3,.29),(2.36,.42),(2.42,.42),(2.47,.29)],.07,T,0,.006)           # đầu ruồi
    for a in(.72,1.94):                                                        # hai kẹp ôm nòng
        tam([(a-.13,.16),(a+.13,.16),(a+.13,-.06),(a-.13,-.06)],.62,T,0,.012);oc(a,.05,.31,.035,T)
def kinh_phan_xa():
    """Kính phản xạ dùng chung, đặt trên thanh ngắm."""
    bo('pk_kinh_phan_xa');C.lap('phan_xa',GAN['kinh'])
GAN={'kinh':(1.38,0,.3)}       # đỉnh thanh ngắm; chỉ có khi lắp kinh_thanh_ngam. Không có 'dau': đầu nòng chung không lắp được hai nòng.

PK=dict(bang_go=bang_go,bang_ngan=bang_ngan,bang_nhua=bang_nhua,op_go=op_go,op_nhua=op_nhua,nong_ngan=nong_ngan,dau_ong_siet=dau_ong_siet,dau_ham_giat=dau_ham_giat,
        kinh_thanh_ngam=kinh_thanh_ngam,kinh_phan_xa=kinh_phan_xa,dau_ong_siet2=lambda:0,dau_ham_giat2=lambda:0)   # ...2: chiếc thứ hai, chỉ tách khi bày rời
TEN_KHAU='Súng săn hai nòng bẻ gập'
DAI=9.7
CAU_HINH={'mac_dinh':['bang_go','op_go'],'nong_ngan':['bang_ngan','nong_ngan','dau_ham_giat'],'chien_thuat':['bang_nhua','op_nhua','dau_ong_siet','kinh_thanh_ngam','kinh_phan_xa'],'tran':[]}
VAT_LIEU_RIENG={'R_go':dict(ten='Warm Walnut',kieu='go',mau='6A4232',mau2='7C523F'),'R_thep':dict(ten='Light Satin Gunmetal',kieu='thep',mau='74777B'),'R_nhua':dict(ten='Charcoal Polymer',kieu='nhua',mau='3A3C40')}

# Bẻ gập: nòng và mọi thứ gắn trên nòng xoay quanh chốt bản lề (trục Y); cần mở gạt sang phải quanh trục đứng.
MO_BAN_LE=dict(nong=dict(truc='Y',tam=(HINGE[0],0,HINGE[1]),xoay=32),can_mo=dict(truc='Z',tam=(-.12,0,0),xoay=32))
THEO_NONG=('nong','pk_nong_ngan','pk_op_','pk_dau_','pk_kinh_')
def _mo_ban_le():
    """TẠM, chờ chup.py có kiểu MO xoay quanh một trục: chỉ chạy khi chup.py chụp kiểu 'mo'."""
    for ten in list(PARTS):
        v=MO_BAN_LE['nong'] if ten.startswith(THEO_NONG) else MO_BAN_LE.get(ten)
        if v:
            c=Vector(v['tam']);xoay_bo(ten,Matrix.Translation(c)@Matrix.Rotation(math.radians(v['xoay']),4,v['truc'])@Matrix.Translation(-c))
def dung(ds):
    ngan='nong_ngan' in ds;LAP['xn']=XN_NGAN if ngan and not BAY_DANG() else XN
    khung()
    if not ngan or BAY_DANG(): nong()
    for p in ds:
        if ngan and p.startswith('op_') and not BAY_DANG(): continue           # nòng ngắn hơn ốp: không lắp ốp
        PK[p]()
    if len(sys.argv)>2 and sys.argv[0].endswith('chup.py') and sys.argv[2]=='mo': _mo_ban_le()
def BAY_DANG():
    """Đang chụp kiểu 'so' (bày rời mọi phụ kiện như ảnh mẫu)."""
    return len(sys.argv)>2 and sys.argv[0].endswith('chup.py') and sys.argv[2]=='so'
THAO=dict(nong=(1.3,0,1.0),op=(.2,0,-1.2),dau=(2.6,0,1.0),kinh=(1.3,0,2.0),bang=(-1.7,0,0),can_mo=(0,0,.75),co=(0,0,-1.3))
MO={}           # bản lề khai ở MO_BAN_LE (chup.py chưa đọc được kiểu xoay quanh chốt)
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 38 độ, chúc 17 độ, gần như chiếu song song; góc xoay thừa 1,06 độ.
# Mốc a: tâm giữa hai miệng nòng; b: tâm đuôi nòng trên trục (đọc theo mép vách chắn và độ dốc nòng).
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(2.5,0,0),a=(5.1,0,0),b=(0,0,0),pa=(980,448.5),pb=(580,349.3),luoi=(-2.4,5.2,-1.2,.6),
             den=((1.5,0,0),10),vung_than=(430,320,1000,480))
# Kiểu chụp "so": mỗi phụ kiện bày rời đúng chỗ trong ảnh mẫu: (điểm trên súng khi lắp, điểm ảnh tương ứng)
BAY={'bang_go':((-.5,0,-.04),(365.5,156)),'bang_ngan':((-.5,0,-.04),(328,311)),'bang_nhua':((-.5,0,-.04),(357,457)),
     'op_go':((1.15,0,-.03),(899,169)),'op_nhua':((1.15,0,-.02),(853,256)),'nong_ngan':((XN_NGAN,0,0),(1270.3,414.6)),
     'dau_ong_siet':((XN+.65,-RB,0),(1159,476)),'dau_ong_siet2':((XN+.65,RB,0),(1138,507)),'dau_ham_giat':((XN+.86,-RB,0),(1112,560)),'dau_ham_giat2':((XN+.86,RB,0),(1090,590)),'kinh_thanh_ngam':((.3,0,.3),(617,166))}

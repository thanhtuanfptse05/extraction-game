"""Khẩu 12: M4A1 (tên làm việc; tên trong game đặt sau). Súng trường thân nhôm, ray trên phẳng, nòng 368 mm.
Lượt 2 (25/12/2026): dựng lại theo chuẩn khớp (khung mục 7, khop.py). Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này
(thiet-ke-2/sung/20-khau/anh-mau/12-m4a1.png): góc máy 31/22 độ kiểm bằng sáu mốc (goc_may.py kiem: khớp nhất đúng 31/22,
sai số trung bình 1,3 px), đọc số trên từng mặt phẳng bề dày, chồng bóng dáng thân trùng 93,2%.
x = 0 ở đuôi ống đệm; miệng nòng ở x = 7,0 (700 mm, đặt cỡ theo nòng thật 368 mm). Nòng kết thúc bằng cổ nòng chuẩn lớp súng trường.
Chất: H nhôm thân máy, S thép, P thép sáng, A nhôm băng đạn, C đồng, N nhựa, D đen; màu riêng ở VAT_LIEU_RIENG.
Bộ phận gốc: ong_dem, than_tren, tay_keo, khoa_nong, nap_bui, nong, than_duoi, co, tay_cam.
Chỗ gắn: Mount_Optic (giữa ray chuẩn trên thân), Mount_Muzzle, Mount_Mag (miệng giếng đạn), Mount_Stock (đuôi ống đệm),
Mount_Handguard (mặt trước đai ốc nòng, chỗ gắn riêng của khẩu ở CHO_THEM). Mọi phụ kiện dựng quanh gốc = điểm gắn.
Kính, đầu nòng: bộ dùng chung, chỉ ghi tên ở LAP_DUOC; vòng che ren là món đầu nòng mặc định của khẩu. Không có thước ngắm cơ
(ảnh mẫu không có), nên thân không đổi theo kính. Nhóm gắn dưới nòng: không làm (chủ dự án bỏ 25/12/2026).

Phụ kiện trong ảnh mẫu, theo thứ tự ảnh: báng hộp, báng khung, báng ngắn có hộp đệm; ốp gân tròn, ốp bốn ray có lỗ,
ốp khe gắn có ray trên; băng nhôm 30 viên, băng nhựa có cửa sổ, băng trống.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục y) là số ước theo súng thật cùng loại; ảnh ba phần tư không đo được.
- Tam giác: thân trần 3.544. Ốp bốn ray 1.296 và báng ngắn 1.076 quá trần TẠM 800 một phụ kiện (răng ray bốn mặt, 18 lỗ,
  hộp đệm có gân). Cấu hình "chien_thuat" 6.468 và "trong" 7.558 quá trần TẠM 6.000 (kính dùng chung 780 đến 790).
- Ảnh vẽ trống đạn to và báng ngắn nhỏ so với thân (luật lắp: ảnh cho dáng, súng thật cho cỡ): trống thu đều 0,83
  (đường kính 96 mm, trống 50 viên), báng ngắn phóng đều 1,2. Bóng dáng hai món so ở cỡ ảnh, trước khi thu phóng (85%, 90%).
- Ốp dài như ảnh (khoảng 17 đến 19 cm): lắp giảm thanh thì lộ khoảng 13 cm nòng trơ giữa ốp và ống giảm thanh, như súng thật
  có ốp ngắn. Vì vậy các cấu hình bày ảnh dùng chụp lửa và hãm giật; giảm thanh vẫn lắp được, kiem_khop đã thử.
- Kính không dùng chân nâng (KINH_CAO=False): lăng kính có chân nâng cao 78 mm, quá trần 75 mm.
- Băng nhôm: phần nằm trong giếng thẳng cho vừa lòng giếng, chỉ cong từ miệng giếng xuống (ảnh cong từ trên); trùng 83%.
- Băng trống là trụ 12 cạnh nằm dọc nòng như ảnh mẫu, chưa có các gân nhỏ của ảnh.
- Phần lưới dưới báng hộp và khung báng khung phẳng hơn ảnh (ảnh có hốc lõm, gờ viền).
- Thân: trục nòng giữa đai ốc nòng và khối trích khí thấp hơn ảnh chừng 1 px (mép trên đỏ, mép dưới xanh trên ảnh chồng).
- Lược bỏ: chữ khắc trên khóa nòng, vân nhám chi tiết trên tay cầm và băng nhựa, ốc nhỏ trên ốp khe."""
from kit import *
import math
import khop
TEN_KHAU='M4A1';DAI=7.6
LOP='truong'                                   # súng trường: cổ nòng bán kính 9,5 mm, giảm thanh cỡ súng trường
# Ổ khớp riêng của khẩu, khai một lần; thân khoét theo số này, mọi băng đạn và mọi báng dựng theo số này.
# dan: miệng giếng đạn ở z = -0,77, lòng giếng 62 x 22 mm, sâu 62,5 mm tới trần giếng.
# bang: báng trượt trên ống đệm; gốc ở đuôi ống đệm, báng ôm ống tới đai ốc khóa (1,39); phần trước gốc tới 71 mm dưới trục, ngang 18 mm.
KHOP=dict(dan=dict(sau=.625,rong=(.31,.11)),bang=dict(sau=1.39,rong=(.71,.18)))
DIEM={'Mount_Optic':(2.69,0,.325),'Mount_Muzzle':(7.0,0,0),'Mount_Mag':(3.01,0,-.77),'Mount_Stock':(0,0,0),
      'Mount_Handguard':((3.71,0,0),(1,0,0),(0,0,1)),
      'Grip':(1.85,0,-.75),'SupportHand':(4.6,0,-.3),'MuzzlePoint':(7.0,0,0),'EjectPoint':(2.95,-.13,.085),'AimPoint':(1.4,0,.55)}
CHO_THEM={'op':'Mount_Handguard'}                # ốp lót tay thay được: gốc ở mặt trước đai ốc nòng, ốp mọc ra +X (chủ dự án chưa quyết chỗ gắn hay cố định)
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','chup_lua','ham_giat','giam_thanh'],dan=['nhom','nhua','trong'],bang=['hop','khung','ngan'],op=['gan','ray','khe'])
MAC_DINH=dict(dau='tron',dan='nhom',bang='hop',op='gan')
KINH_CAO=False                                 # kính nằm sát ray: lăng kính có chân nâng sẽ cao quá 75 mm; báng hộp vẫn thấp hơn trục kính
# Mốc kiểm góc máy: điểm trên súng (1 = 100 mm) và điểm ảnh đọc trên ảnh mẫu phóng to.
MOC=[((7.0,0,0),(989,456),'tâm miệng nòng'),((0,0,0),(366,316),'tâm đuôi ống đệm'),
     ((3.42,-.106,.325),(660,354),'góc trước, trên, mép phải ray'),((3.42,.106,.325),(670,348),'góc trước, trên, mép trái ray'),
     ((3.34,-.155,-.645),(651,449),'góc trước dưới giếng đạn, mặt phải'),((2.675,-.155,-.795),(588,447),'góc sau dưới giếng đạn, mặt phải')]
# Màu riêng: so màu từng vùng với ảnh mẫu (trung vị mặt hông, ảnh chụp kiểu so), chỉnh màu gốc cho lệch dưới 15 mỗi kênh.
VAT_LIEU_RIENG={'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='77797D'),'R_ray':dict(ten='Black Anodized Rail',kieu='thep',mau='434548'),
 'R_nhom':dict(ten='Magazine Aluminium',kieu='thep',mau='868B8F'),'R_nhua':dict(ten='Grey Polymer',kieu='nhua',mau='44474A'),'R_op':dict(ten='Handguard Polymer',kieu='nhua',mau='2A2B2D')}

def than_sung(co):
    """co: chỗ gắn nào đang có món. Khẩu này không có thước ngắm cơ (ảnh mẫu không có), nên thân không đổi theo co."""
    # ---- ống đệm: báng trượt trên ống này ----
    bo('ong_dem')
    tien([(0,.11),(.015,.132),(1.40,.132)],'H',12)
    tam([(.0,-.08),(.0,-.245),(.9,-.235),(1.0,-.215),(1.30,-.18),(1.38,-.14),(1.38,-.08)],.07,'H',0,.01)        # gân chống xoay dưới ống
    tien([(1.38,.13),(1.39,.142),(1.47,.142),(1.48,.135)],'H',12)                          # đai ốc khóa
    tien([(1.47,.145),(1.53,.145)],'H',12)                                                # tấm đuôi
    # ---- thân trên ----
    bo('than_tren')
    s=mc2(.225,-.10,.08,(.115,.19),(.115,-.07),.1)
    o=moi(than,[(1.53,mc2(.16,-.10,.08,(.115,.13),(.115,-.07),.1)),(1.62,s),(3.50,s)],'H')       # đuôi thân trên hạ thấp như ảnh
    khoet(o,moi(tam,[(2.56,.01),(3.33,.01),(3.33,.16),(2.56,.16)],.17,'H',-.115,0))     # cửa thoát vỏ khoét thật
    tam([(2.57,.015),(3.32,.015),(3.32,.155),(2.57,.155)],.01,'D',-.025,0)                # lòng tối sau cửa
    khop.ray(1.89,3.49,.325,'H',chim=.03)                                                # ray chuẩn 21,2 mm, Mount_Optic ở giữa
    hop(1.79,.285,.12,.15,.21,'H',0,.012)                                                # tai sau che tay kéo
    tien([(1.55,.05),(1.58,.065),(2.0,.1),(2.3,.12),(2.36,.11)],'H',8,z=.03,y=-.06)        # ống trợ đẩy, thuôn về sau
    tien([(1.5,.035),(1.555,.045)],'H',8,z=.03,y=-.06)                                     # nút trợ đẩy
    tam([(2.31,.03),(2.36,.2),(2.55,.25),(2.6,.2),(2.55,.01)],.08,'H',-.13,.012)        # gờ hất vỏ
    tru((2.5,-.12,.04),(3.45,-.12,.04),.015,'S',6)                                      # chốt nắp che bụi
    nut=[(3.42,.2),(3.43,.255)]
    for i in range(4): x=3.46+i*.055;nut+=[(x,.255),(x+.012,.243),(x+.025,.243),(x+.037,.255)]
    nut+=[(3.68,.255),(3.69,.21),(3.71,.2)];tien(nut,'H',12)                            # đai ốc nòng có gân
    # ---- tay kéo lên đạn ----
    bo('tay_keo')
    hop(1.76,.19,.38,.06,.1,'H',0,.01);hop(1.57,.16,.06,.05,.2,'H',0,.015)
    tam([(1.66,.17),(1.66,.24),(1.74,.275),(1.86,.275),(1.9,.25),(1.9,.17)],.05,'H',-.115,.012)      # chốt tay kéo bên phải
    # ---- khóa nòng (thấy qua cửa thoát vỏ) ----
    bo('khoa_nong')
    tien([(2.5,.07),(2.52,.085),(3.30,.085),(3.32,.07)],'P',10,z=.08)
    # ---- nắp che bụi (đang mở, treo dưới cửa) ----
    bo('nap_bui')
    tam([(2.54,-.05),(3.30,-.05),(3.30,-.235),(2.54,-.235)],.02,'H',-.135,.006)
    dai([(2.55,-.06),(3.29,-.06),(3.29,-.225),(2.55,-.225)],.02,.02,'H',-.15,True)
    hop(2.91,-.14,.035,.17,.03,'H',-.15,.006)
    for x in(2.6,3.0,3.25): tam([(x,.03),(x+.04,.03),(x+.04,-.06),(x,-.06)],.012,'H',-.13,0)   # bản lề
    # ---- nòng, ống trích khí, khối trích khí ----
    bo('nong')
    tien([(x,r*.95) for x,r in((3.68,.133),(3.875,.133),(3.93,.102),(5.917,.102),(5.95,.092),(6.133,.092),(6.15,.103),(6.55,.103),(6.555,.097),(6.57,.097),(6.575,.101),(6.742,.101),(6.77,.09),(6.86,.09))],'R_nong',10)
    khop.co_nong(7.0,LOP,'R_nong')                                                         # cổ nòng chuẩn, đầu nòng lắp vào đây
    for a,b in(((3.65,.225),(4.1,.225)),((4.1,.225),(4.38,.205)),((4.38,.205),(5.1,.205))): tru((a[0],0,a[1]),(b[0],0,b[1]),.018,'P',6)
    than([(5.09,mc(.255,-.11,.11,.45,.45,.32,.32)),(5.19,mc(.255,-.11,.11,.45,.45,.32,.32))],'S');hop(5.13,-.165,.09,.10,.07,'S',0,.008)
    hop(5.29,.205,.26,.1,.11,'S',0,.01)
    than([(5.42,mc(.25,-.11,.11,.45,.45,.32,.32)),(5.54,mc(.25,-.11,.11,.45,.45,.32,.32))],'S')
    o=moi(hop,5.515,-.16,.14,.11,.14,'S',0,.012);khoet(o,moi(tru,(5.525,-.2,-.19),(5.525,.2,-.19),.03,'S',8))
    # ---- thân dưới ----
    bo('than_duoi')
    G=lambda:moi(tam,[(2.70,-.149),(3.32,-.149),(3.32,-1.0),(2.70,-1.0)],.22,'H',0,0)            # lòng giếng: KHOP['dan'], trần ở -0,149
    o=moi(tam,[(1.53,-.10),(3.46,-.10),(3.46,-.22),(3.34,-.22),(3.34,-.56),(2.675,-.56),(2.675,-.51),(1.86,-.47),(1.70,-.395),(1.58,-.30),(1.50,-.24),(1.50,-.14)],.22,'H',0,.014);khoet(o,G())
    o=moi(tam,[(2.675,-.20),(3.34,-.20),(3.34,-.645),(3.30,-.72),(2.70,-.795),(2.675,-.795)],.28,'H',0,.016);khoet(o,G())   # giếng băng đạn rỗng thật
    o=moi(tam,[(2.675,-.725),(3.30,-.65),(3.34,-.60),(3.34,-.645),(3.30,-.72),(2.70,-.795),(2.675,-.795)],.31,'H',0,.012);khoet(o,G())   # gờ loe miệng giếng
    hop(3.345,-.4,.03,.36,.2,'H',0,.008)                                                    # gờ trước giếng
    dai([(2.10,-.48),(2.12,-.78),(2.22,-.815),(2.64,-.795)],.05,.11,'H',0,False,.01)        # vòng cò
    chot(1.85,-.22,.11,.04,'H',.01,8);chot(2.06,-.31,.11,.035,'H',.01,8);chot(2.32,-.36,.11,.022,'H',.01,6)
    tru((2.62,-.14,-.33),(2.62,-.17,-.33),.035,'H',8)                                    # nút nhả băng
    bo('co')
    tam([(2.22,-.49),(2.25,-.56),(2.27,-.64),(2.33,-.73),(2.32,-.62),(2.31,-.55),(2.30,-.49)],.05,'S',0,.008)
    bo('tay_cam')
    G=[(1.78,-.45),(2.08,-.48),(2.09,-.77),(2.05,-.84),(2.07,-.93),(1.96,-1.02),(1.84,-1.15),(1.79,-1.30),(1.80,-1.375),(1.78,-1.465),(1.55,-1.425),(1.36,-1.365),(1.35,-1.325),(1.50,-1.03),(1.69,-.78),(1.785,-.62)]
    tam(G,.26,'N',0,.075)                                                                  # vát rộng cho thân tay cầm tròn
    tam([(1.77,-.46),(1.85,-.46),(1.85,-.54),(1.81,-.565),(1.77,-.53)],.22,'N',0,.03)       # đuôi chặn tay
    for q in(-1,1): tam([(1.74,-.66),(1.95,-.66),(1.82,-1.22),(1.54,-1.24),(1.62,-.9)],.012,'N',q*.13,.004)   # mảng nhám hai bên

# ---------------- báng (trượt trên ống đệm; mép trước ống báng ở x = 1,03) ----------------
def _ong_bang(x1,x2,zt,zb,w,m='N',c=.355,r=.155):
    """Ống báng ôm ống đệm: thân tám điểm tới x2, mặt trên vát rộng; trước đó là cổ tròn dài c, bán kính r, lỗ ống đệm tối."""
    s=mc2(zt,zb,w*.55,(w,zt-.07),(w,zb+.05),w*.8)
    than([(x1,no(s,-.03)),(x1+.04,s),(x2-.04,s),(x2,no(s,-.02))],m)
    tien([(x2-.05,r),(x2+c-.02,r),(x2+c,r-.02)],m,12);tien([(x2+c-.002,.11),(x2+c+.003,.11)],'D',12)
    ong(x2-.03,x2+c-.01,.145,.128,m,12)                                                       # lòng cổ ôm ống đệm, lấn 0,4 mm
def _quanh(P,f):
    """Món đo trên ảnh theo tọa độ súng; trừ điểm gắn P để món nằm quanh gốc (0,0,0) như chuẩn khớp. Dao khoét đi theo."""
    def g():
        k=len(bo_nay());f();M=Matrix.Translation(-Vector(P))
        for o in bo_nay()[k:]:
            o.data.transform(M)
            for md in o.modifiers:
                if md.type=='BOOLEAN' and md.object: md.object.data.transform(M)
    g.__doc__=f.__doc__;return g
def _thu_phong(k,P,tu=0,dz=0):
    """Thu phóng đều ba chiều các khối của bộ phận đang dựng (từ khối thứ tu) quanh điểm P, rồi dời dz; dao khoét và độ vát theo cùng."""
    M=Matrix.Translation(Vector(P)+Vector((0,0,dz)))@Matrix.Scale(k,4)@Matrix.Translation(-Vector(P))
    for o in bo_nay()[tu:]:
        o.data.transform(M);o['vat']*=k
        for md in o.modifiers:
            if md.type=='BOOLEAN' and md.object: md.object.data.transform(M)
def bang_hop():
    _ong_bang(-.6,1.03,.15,-.2,.145)
    tam([(-.67,.05),(-.55,.08),(-.53,-.2),(-.53,-.93),(-.6,-.955),(-.67,-.92)],.3,'N',0,.035)          # đế báng
    tam([(-.695,.02),(-.66,.03),(-.66,-.91),(-.695,-.9)],.28,'N',0,.01)                                 # đệm cao su
    o=moi(tam,[(-.53,-.19),(.75,-.19),(.72,-.33),(.70,-.45),(.30,-.45),(.10,-.56),(.05,-.62),(-.40,-.86),(-.53,-.93)],.2,'N',0,.02)
    khoet(o,moi(hop,-.08,-.32,.38,.035,.4,'N',0,0))                                                       # khe dây đeo xuyên
    tru((-.23,-.11,-.51),(-.23,.11,-.51),.04,'D',8);tru((-.23,-.12,-.51),(-.23,-.1,-.51),.065,'N',8)
    hop(.52,-.46,.1,.12,.06,'N',0,.01);hop(.8,-.24,.24,.1,.16,'N',0,.012)                               # cần chỉnh, khối khóa
def bang_khung():
    _ong_bang(-.55,1.03,.17,-.1,.15);hop(.29,-.135,1.48,.07,.2,'R_nhua',0,.01);hop(.83,-.22,.36,.18,.22,'R_nhua',0,.015)
    for x in(-.2,.55): hop(x,-.09,.24,.035,.31,'D',0,0)                                                  # khe ray dưới ống
    tam([(-.57,.1),(-.5,.17),(-.4,.17),(-.4,-1.0),(-.48,-1.0),(-.52,-.9),(-.54,-.5),(-.57,0)],.32,'R_nhua',0,.035)
    o=moi(tam,[(-.4,-.13),(.57,-.13),(.57,-.53),(.46,-.55),(-.12,-.93),(-.4,-1.0)],.16,'R_nhua',0,.02)
    khoet(o,moi(tam,[(-.25,-.22),(.38,-.22),(-.25,-.78)],.4,'R_nhua',0,0),moi(tam,[(-.02,-.85),(.27,-.6),(.3,-.64),(.01,-.89)],.4,'R_nhua',0,0))
    tam([(-.07,-.27),(.38,-.17),(.40,-.22),(-.05,-.31)],.08,'R_nhua',-.06,.01)                                 # cần khóa má
def bang_ngan():
    k0=len(bo_nay());D=lambda P:[(.04+(x-.04)*.9-.41,-.23+(z+.23)*.9-.10) for x,z in P];X=lambda x:x-.41
    o=moi(tam,D([(-.24,.05),(-.17,.22),(-.05,.235),(.05,.2),(.317,.0),(.27,-.1),(.07,-.6),(.03,-.67),(-.2,-.68),(-.24,-.62)]),.22,'R_nhua',0,.03)
    for q in(-1,1): khoet(o,moi(tam,D([(-.05,.17),(.11,.16),(.17,.05),(.11,-.06),(-.05,-.04)]),.08,'R_nhua',q*.11,0),moi(tam,D([(-.15,-.2),(-.03,-.2),(-.03,-.5),(-.11,-.6),(-.15,-.5)]),.08,'R_nhua',q*.11,0))
    bd=[(X(.33),.13),(X(.35),.15)]
    for i in range(3): x=.44+i*.14;bd+=[(X(x),.15),(X(x+.01),.138),(X(x+.04),.138),(X(x+.05),.15)]
    bd+=[(X(.9),.15),(X(.91),.17),(X(1.42),.17),(X(1.44),.15)];tien([(x,r*.87) for x,r in bd],'R_nhua',10,z=-.05)                   # hộp đệm
    ong(X(1.0),X(1.46),.115,.1067,'R_nhua',12,z=-.05)                                               # lòng ống ôm ống đệm (sau thu phóng: lấn 0,4 mm)
    ong(X(1.43),X(1.47),.135,.1,'R_nhua',10,z=-.05);tien([(X(1.445),.1),(X(1.45),.1)],'D',10,z=-.05)
    hop(X(1.13),-.23,.56,.16,.18,'R_nhua',0,.02);hop(X(.9),-.34,.15,.08,.12,'R_nhua',0,.012)
    tru((X(.06),0,-.28),(X(1.25),0,-.28),.033,'S',8);tru((X(.2),0,-.1),(X(.4),0,-.1),.04,'S',8)
    tru((X(1.40),-.04,-.15),(X(1.50),-.04,-.15),.03,'S',6)
    _thu_phong(1.2,(X(1.47),0,-.05),k0,.05)                                                         # ảnh vẽ nhỏ: về cỡ báng ngắn thật, ống ôm trục ống đệm
# ---------------- ốp lót tay (từ đai ốc nòng tới trước khối trích khí) ----------------
def op_gan():
    bd=[(3.706,.225),(3.75,.265)];n=8;b=(5.33-3.77)/n
    for i in range(n): x=3.77+(i+.5)*b;bd+=[(x-.016,.265),(x,.284),(x+.016,.265)]       # gân nổi hẹp
    bd+=[(5.36,.265)];tien(bd,'R_op',10)
    for i in range(6): tru((4.03+i*.23,0,.25),(4.03+i*.23,0,.272),.05,'D',6)                       # lỗ tản nhiệt
    ong(5.36,5.395,.255,.19,'R_op',10);tien([(5.365,.19),(5.37,.19)],'D',10)                      # miệng ốp hở
def _rang(x1,x2,z,rong,n,xoay=0):
    """Một thanh ray: đế và n răng, quay quanh trục nòng một góc xoay (độ)."""
    k=len(bo_nay());hop((x1+x2)/2,z-.03,x2-x1,.06,rong,'R_ray',0,.006);b=(x2-x1)/n
    for i in range(n): hop(x1+(i+.5)*b,z+.022,b*.55,.044,rong,'R_ray',0,0)
    R=Matrix.Rotation(math.radians(xoay),4,'X')
    for o in bo_nay()[k:]: o.data.transform(R)
def op_ray():
    M=lambda k:mc(k,-k,.175,.5,.5,.25,.25)
    than([(3.79,M(.145)),(3.83,M(.175)),(5.66,M(.175))],'R_ray')
    for i in range(9):                                                                                       # lỗ tản nhiệt trên hai mặt vát trên
        x=3.97+i*.18
        for q in(-1,1): tru((x,q*.124,.124),(x,q*.133,.133),.048,'D',6)
    for a in(0,90,180,270): _rang(3.85,5.62,.237,.145,12,a)
    ong(5.62,5.67,.175,.125,'R_ray',12);tien([(5.665,.125),(5.67,.125)],'D',12)
def op_khe():
    s=lambda k:mc2(.27*k,-.17*k,.12*k,(.19*k,.18*k),(.19*k,-.1*k),.12*k)
    o=moi(than,[(3.79,s(.97)),(5.67,s(.97)),(5.75,s(.83))],'S')
    khoet(o,*[moi(hop,4.36+i*.35,z,.3,h,.6,'S',0,.012) for i in range(4) for z,h in((.13,.05),(-.03,.05))])   # khe gắn
    khop.ray(3.81,5.67,.325,'S',chim=.03)                                                   # ray trên cùng cỡ, cùng cao với ray thân
    for x in(3.88,4.04): oc(x,-.145,.2,.03)
    tien([(5.751,.1),(5.755,.1)],'D',8,z=.04)                                                       # miệng ốp hở
# ---------------- băng đạn (đặt sẵn trong giếng đạn) ----------------
def _bang_cong(sau,truoc,y=0,m='R_nhom'):
    tam(sau+truoc[::-1],.22,m,y,.012)
def _duoi(P,z0):
    """Cắt đường gấp khúc P (từ trên xuống) chỉ giữ phần thấp hơn z0, thêm điểm cắt ở đúng z0."""
    for i in range(len(P)-1):
        (a,b),(c,d)=P[i],P[i+1]
        if b>=z0>d: t=(b-z0)/(b-d);return [(a+(c-a)*t,z0)]+P[i+1:]
    return P
def _mieng(r,f,m):
    """Miệng băng: hai môi kẹp đạn dọc mép trên (r sau, f trước) và viên đạn trên cùng nằm giữa hai môi."""
    (xr,zr),(xf,zf)=r,f;Z=lambda x:zr+(zf-zr)*(x-xr)/(xf-xr)
    for q in(-1,1): tam([(xr+.02,Z(xr+.02)),(xf-.07,Z(xf-.07)),(xf-.09,Z(xf-.09)+.03),(xr+.02,Z(xr+.02)+.03)],.028,m,q*.094,.006)
    tru((xr+.04,0,Z(xr+.04)-.018),(xf-.12,0,Z(xf-.12)-.018),.05,'C',8)
def dan_nhom():
    T=lambda P:[(2.70+(x-2.84)*.86,z-.072-max(0,x-3.3)*.15*max(0,-z-1)) for x,z in P]
    sau=T([(2.845,-.1),(2.845,-.68),(2.765,-.92),(2.79,-1.35),(2.86,-1.76)]);tr=T([(3.5,-.14),(3.47,-.5),(3.46,-.82),(3.48,-1.2),(3.52,-1.54)])   # phần trong giếng thẳng, cong từ miệng giếng xuống
    _bang_cong(sau,tr)
    for t in(.17,.46,.75):                                                                                     # gân dọc rộng theo dáng cong
        P=_duoi([(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for a,b in zip(sau,tr)],-.785);P[-1]=(P[-1][0],P[-1][1]+.03)
        dai(P,.1,.236,'R_nhom')                                                                                 # gân chỉ từ miệng giếng xuống
    tam([sau[-1],tr[-1],(tr[-1][0]+.02,tr[-1][1]-.07),(sau[-1][0]+.02,sau[-1][1]-.08)],.25,'N',0,.015)             # đế băng
    _mieng(sau[0],tr[0],'R_nhom')
def dan_nhua():
    T=lambda P:[(2.73+(x-2.82)*.88,z-.072) for x,z in P]
    sau=T([(2.795,-.1),(2.795,-.65),(2.73,-.75),(2.76,-1.3),(2.80,-1.75)]);tr=T([(3.45,-.14),(3.43,-.45),(3.42,-.75),(3.47,-1.2),(3.55,-1.5)])
    _bang_cong(sau,tr,m='R_nhua')
    tam(sau[2:]+tr[2:][::-1],.236,'R_nhua',0,.012)                                                           # nửa dưới dày hơn, chỗ bóp
    for k in(2,):dai([sau[k],tr[k]],.05,.25,'R_nhua')                                                        # gờ ngang
    m=[((a[0]+b[0])/2,(a[1]+b[1])/2) for a,b in((sau[3],sau[4]),(tr[3],tr[4]))];dai(m,.04,.246,'R_nhua')
    tam([sau[-1],tr[-1],(tr[-1][0]+.03,tr[-1][1]-.08),(sau[-1][0]-.02,sau[-1][1]-.08)],.27,'R_nhua',0,.02)    # đế băng
    tam(T([(2.9,-.8),(2.96,-.8),(2.98,-1.32),(2.92,-1.32)]),.244,'C',0,0)                                   # cửa sổ thấy đạn
    _mieng(sau[0],tr[0],'R_nhua')
def dan_trong():
    X=lambda x:x-.38;Z=lambda z:z-.202
    k=.83;xc=X(3.31);S=lambda bd:[(xc+(x-xc)*k,r*k) for x,r in bd]                                       # ảnh vẽ to: trống thật 50 viên, đường kính 96 mm
    tam([(X(3.08),Z(.03)),(X(3.6),Z(-.01)),(X(3.58),Z(-.62)),(X(3.06),Z(-.62))],.22,'N',0,.015)            # cổ băng
    tien(S([(X(2.95),.42),(X(3.0),.53),(X(3.18),.55),(X(3.2),.58),(X(3.4),.58),(X(3.42),.55),(X(3.62),.53),(X(3.67),.42)]),'N',12,z=Z(-1.08))
    tien(S([(X(3.66),.25),(X(3.7),.22)]),'N',12,z=Z(-1.08));hop(X(3.3),Z(-.64),.62,.1,.3,'N',0,.015)
    _mieng((X(3.08),Z(.03)),(X(3.6),Z(-.01)),'N')
def dau_tron():
    """Vòng che ren: món mặc định của đầu nòng, trùm cổ nòng chuẩn."""
    r=khop.CO_NONG[LOP][0];ong(-.1,.03,r+.02,r-khop.LAN,'R_nong',10);tien([(.025,r-.03),(.03,r-.03)],'D',10)
O=(3.71,0,0);B=(3.01,0,-.77)                       # Mount_Handguard, Mount_Mag (Mount_Stock ở gốc)
O2=(3.788,0,0)                                      # ốp ray, ốp khe đo trên ảnh bắt đầu ở 3,79: lùi về áp đai ốc nòng
PK=dict(bang=dict(hop=bang_hop,khung=bang_khung,ngan=bang_ngan),op=dict(gan=_quanh(O,op_gan),ray=_quanh(O2,op_ray),khe=_quanh(O2,op_khe)),
        dan={k:_quanh(B,f) for k,f in dict(nhom=dan_nhom,nhua=dan_nhua,trong=dan_trong).items()},dau=dict(tron=dau_tron))
CAU_HINH={'mac_dinh':[],'chien_thuat':['bang_khung','op_khe','dan_nhua','kinh_holo','dau_chup_lua'],
 'trong':['bang_ngan','op_ray','dan_trong','kinh_lang_kinh','dau_ham_giat']}
# kiểu chụp "so": mỗi phụ kiện của khẩu bày rời đúng chỗ trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_hop':((1.40,0,0),(336,172.5)),'bang_khung':((1.40,0,0),(271,296)),'bang_ngan':((1.02,0,-.03),(198,427.5)),
 'op_gan':((3.70,0,0),(912,165)),'op_ray':((3.622,0,0),(868,235)),'op_khe':((3.622,0,0),(825,312)),
 'dan_nhom':((2.957,0,-.15),(285,492)),'dan_nhua':((2.98,0,-.15),(392,520)),'dan_trong':((2.8,0,-.25),(502,550))}
THAO=dict(ong_dem=(-.7,0,0),than_tren=(0,0,.6),tay_keo=(-.6,0,.9),khoa_nong=(.2,0,1.1),nap_bui=(0,-.5,0),nong=(1.7,0,.25),co=(0,0,-.6),tay_cam=(-.3,0,-1.0),bang=(-2.2,0,0),op=(1.0,0,1.15),dan=(0,0,-1.6),kinh=(0,0,1.0),dau=(1.2,0,0))
MO=dict(khoa_nong=(-.55,0,0),tay_keo=(-.45,0,0),dan=(0,0,-1.2))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 31 độ, chúc 22 độ, gần như chiếu song song. Tìm từ ba mốc độc lập: dốc trục nòng trên ảnh,
# hướng rãnh ray (trục y) và độ dẹt miệng nòng; góc xoay thừa 0,07 độ. Mốc a: tâm miệng nòng, b: tâm đuôi ống đệm.
ANH_MAU=dict(co=(1344,756),yaw=31,pitch=22,xa=100.0,nhin=(3.5,0,0),a=(7.0,0,0),b=(0,0,0),pa=(989,456),pb=(366,316),luoi=(-.2,7.2,-1.6,.6))

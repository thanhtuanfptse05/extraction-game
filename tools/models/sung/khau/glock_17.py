"""Glock 17 (tên làm việc; trong game đặt tên riêng): súng lục khung polymer, khóa trượt thép, băng đạn rời. Dựng theo chuẩn khớp (lượt 2, 25/12/2026).
Dáng và mọi số đo đọc từ ẢNH MẪU CỦA RIÊNG KHẨU NÀY (thiet-ke-2/sung/20-khau/anh-mau/02-glock-17.png) bằng máy ảnh ANH_MAU
và do/luoi.py, đổi điểm ảnh về tọa độ súng trên mặt phẳng của từng mặt (hông gần y = -0,125, mép xa y = +0,125).
Cỡ đặt theo súng thật: khóa trượt dài 186 mm (x = 0 ở đuôi khóa trượt, mặt trước khóa trượt x = 1,86). Bề dày ngang là số ước theo súng thật:
khóa trượt 25 mm, khung dưới khóa trượt 28 mm, tay cầm 28 mm, vòng cò 11 mm.
Góc máy kiểm bằng do/goc_may.py: trục nòng dốc 10,7 độ, vành miệng nòng elip 0,50 cho lệch 32 độ, chúc 17,5 độ; mốc MOC khớp ở 33/17.

Chia mảnh: thân gồm khung, khoa_truot, nong (nòng ren, cổ nòng chuẩn súng lục), dan_huong, co, lay_khoa, chot_thao, nut_bang.
Chỗ gắn: kinh (Mount_Optic, kính ngồi thẳng trên khóa trượt kiểu đế cắt sẵn, không ray), dau (Mount_Muzzle), dan (Mount_Mag, nghiêng theo tay cầm),
và chỗ riêng của khẩu (CHO_THEM): bang (báng gập gắn sau tay cầm, Mount_Brace), ngam (cặp thước ngắm, Mount_Sight), op (ốp lưng tay cầm), pheu (phễu băng đạn).
Mỗi phụ kiện dựng ở chỗ lắp theo số đo trên ảnh rồi _ve_goc() đưa về quanh gốc = điểm gắn; khop.dung() đặt lại vào điểm gắn cùng tên.
Không dựng: chữ, logo trên thân; mặt nhám lấm tấm của tay cầm (dưới ngưỡng chi tiết của khung, để lõm phẳng).

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu không nhất quán 3D hoàn toàn: dải mặt trên khóa trượt trong ảnh rộng hơn mức máy ảnh tìm được cho phép.
  Bản dựng theo đường bao (trên, dưới, trước, sau), nên mặt trên nhìn hẹp hơn ảnh một chút.
- Súng trong ảnh thấp hơn Glock thật khoảng 20% khi đặt cỡ theo chiều dài; ở đây theo ảnh. Vì vậy cao (z) của các mốc MOC đọc từ ảnh, x và y theo súng thật.
- Chuẩn khớp cần cổ nòng ở miệng nòng, nên nòng của thân là nòng ren thò 12 mm, mặc định đậy vòng che ren; súng gốc trong ảnh nòng bằng mặt khóa trượt.
- Băng đạn bày rời trong ảnh nhỏ hơn chỗ chứa trong tay cầm khoảng 35%; băng đạn ở đây dựng vừa tay cầm.
- Kính chấm đỏ là kính riêng của khẩu (súng lục không có ray), dáng theo hai kính trong ảnh, cỡ theo kính thật cùng loại (45 đến 48 mm).
- Mặt trên khóa trượt và đáy vòng cò sáng hơn ảnh mẫu (đèn trên đầu của phòng chụp chung); mặt hông lệch màu trong 16/255.
- Hai thước ngắm cao và trống đạn: dáng theo ảnh, cỡ theo súng (ảnh bày chúng không cùng tỉ lệ với thân).
- CHƯA SỬA, thấy khi soi bảng lượt 2 (chưa gửi duyệt): mảng tam giác đen lấp nửa lòng vòng cò và mảng tối dưới đuôi khóa trượt (nghi do mặt trùng khít giữa
  hai tấm khung và tay cầm); ổ băng đạn thủng sống trước tay cầm ở gần đáy; móc đẩy vỏ thò vào cửa thoát vỏ; hõm ngón cái thành hình thoi.
  Khóa trượt vát quá nhiều: đo lại trên ảnh thì mặt trên rộng nửa bề 0,105 (đang 0,06), vát chỉ cao 0,035; cửa thoát vỏ x 0,73 đến 1,02 (đang 0,66 đến 1,07);
  phần khung rộng kéo tới x 1,29 (đang 1,13). Số trùng bóng dáng dưới đây tính cả mảng đen trong vòng cò, phải đo lại sau khi sửa.
Số đo kiểm (25/12/2026): góc máy ĐẠT (sai số mốc 3,4 px); thân trùng ảnh mẫu 93,5% (vùng thân, bỏ băng đạn bày rời); 3.598 tam giác trần, 4.198 mặc định, tối đa 5.622; kiem_khop 13 món 70 cặp ĐẠT; kiem_lap ĐẠT."""
from kit import *
from kit import _xong as kit_xong
import math,sys,bmesh
from mathutils import Vector,Matrix
import khop
TEN_KHAU='Súng lục polymer (Glock 17)'
DAI=2.08
LOP='luc'
WS=.125   # nửa bề dày khóa trượt
ZT,ZB=.115,-.10   # mặt trên, mặt dưới khóa trượt
VAT_LIEU_RIENG={'R_nhua':dict(ten='Glock Frame Polymer',kieu='nhua',mau='3E4145')}   # nhựa khung trong ảnh mẫu sáng hơn N một chút, gần màu khóa trượt

# ---------------- băng đạn: trục nghiêng theo tay cầm ----------------
DX=-.228                                   # x đổi bao nhiêu khi z giảm 1 (băng đạn nghiêng 12,8 độ)
BANG=dict(truoc=.555,sau=.255,w=.102,vat=.02)   # mặt cắt thân băng (x trước, x sau ở cao z = -0,12; nửa bề dày; vát)
def _xb(x,z): return x+DX*(-.12-z)
_TRUC=Vector((-DX,0,1)).normalized()        # trục băng đạn, hướng lên
_O_DAN=(.2174,0,-.943)                       # tâm miệng ổ trên trục băng: đế băng (mặt trên ở z = -0,9825) nằm trọn dưới mặt khớp
KHOP=dict(dan=dict(sau=.878,rong=(.15,.102)),bang=dict(sau=.03))
CHO_THEM=dict(bang='Mount_Brace',ngam='Mount_Sight',op='Mount_Backstrap',pheu='Mount_Magwell')
DIEM={'Mount_Optic':(.45,0,ZT),'Mount_Muzzle':(1.986,0,0),
      'Mount_Mag':(_O_DAN,tuple(-_TRUC),(_TRUC.z,0,-_TRUC.x)),
      'Mount_Brace':((-.02,0,-.15),(-1,0,0),(0,0,1)),'Mount_Sight':((.13,0,ZT),(0,0,1),(1,0,0)),
      'Mount_Backstrap':((.07,0,-.58),(-.904,0,.427),(.427,0,.904)),'Mount_Magwell':((.16,0,-.98),(0,0,-1),(1,0,0)),
      'Grip':(.22,0,-.55),'SupportHand':(.25,.2,-.62),'MuzzlePoint':(1.986,0,0),'EjectPoint':(.865,-.10,.07),'AimPoint':(.13,0,ZT+.045)}
LAP_DUOC=dict(kinh=['cham_do_mo','cham_do_kin'],dau=['che_ren','bu','giam_thanh'],dan=['17','33','trong'],
              bang=['gap'],ngam=['thuong','cao'],op=['lung'],pheu=['bang'])
MAC_DINH=dict(dau='che_ren',dan='17',ngam='thuong')
CAU_HINH={'mac_dinh':[],
 'bu_giat':['dau_bu','dan_33','pheu_bang','op_lung','kinh_cham_do_mo'],
 'bang_gap':['bang_gap','dan_trong','dau_giam_thanh','ngam_cao','kinh_cham_do_kin']}

def _kh(p,o,u):
    y,z=Vector(o).normalized(),Vector(u).normalized();x=y.cross(z).normalized();z=x.cross(y).normalized();M=Matrix((x,y,z)).transposed().to_4x4();M.translation=Vector(p);return M
def _ve_goc(ten,f):
    """Gọi f() (dựng món ở chỗ lắp, tọa độ súng) rồi đưa các khối vừa dựng về quanh gốc = điểm gắn `ten`, theo trục chuẩn của chỗ gắn."""
    ds=PARTS[CUR[0]];n=len(ds);f()
    p,o,u=khop.diem(sys.modules[__name__])[ten];M=_kh((0,0,0),*getattr(sys.modules[__name__],'TRUC_MON',{}).get(ten,khop.HUONG.get(ten,(o,u))))@_kh(p,o,u).inverted()
    for ob in ds[n:]:
        for q in [ob]+[m.object for m in ob.modifiers if m.type=='BOOLEAN']: q.matrix_basis=M@q.matrix_basis

# ---------------- khóa trượt ----------------
def _mc_truot(zt=ZT,zb=ZB,w=WS,wt=.06,zv=.038): return mc2(zt,zb,wt,(w,zv),(w,zb+.012),w-.012)
def khoa_truot():
    bo('khoa_truot')
    o=moi(than,[(0,_mc_truot(ZT-.012,ZB,.116,.055,.03)),(.035,_mc_truot()),(1.775,_mc_truot()),(1.86,_mc_truot(ZT-.035,ZB,.088,.045,.022))],'S')
    dao=[moi(hop,.865,.10,.41,.2,.26,'S',-.07,0)]                                               # cửa thoát vỏ: khoét mặt trên và hông phải
    for x0 in(.10,1.36):
        for i in range(7):
            for s in(-1,1): dao.append(moi(hop,x0+i*.05,-.028,.024,.146,.04,'S',s*WS,0))        # khía kéo khóa trượt, trước và sau
    dao.append(moi(tru,(1.6,0,0),(1.95,0,0),.079,'S',12))                                       # lỗ nòng ở mũi
    dao.append(moi(hop,.645,.042,.19,.036,.03,'S',-WS,0));dao.append(moi(tru,(.55,-.15,.042),(.55,-.10,.042),.018,'S',8))  # hốc móc đẩy vỏ
    khoet(o,*dao)
    tam([(.56,.029),(.728,.029),(.728,.055),(.56,.055)],.012,'S',-WS+.01,.003)                  # móc đẩy vỏ nằm trong hốc, hông phải
    tru((.555,-.125,.042),(.555,-.112,.042),.011,'P',6)                                          # đầu chỉ báo có đạn
# ---------------- nòng ----------------
def nong():
    bo('nong')
    sh=mc2(.094,-.052,.042,(.062,.066),(.062,-.035),.05);than([(.665,sh),(1.065,sh)],'S')         # buồng đạn lộ qua cửa thoát vỏ
    tam([(.76,-.045),(.98,-.045),(.98,-.10),(.945,-.122),(.905,-.10),(.86,-.10),(.84,-.126),(.80,-.126),(.775,-.09)],.07,'S',0,.008)   # vấu khóa hai răng
    tien([(1.065,.084),(1.10,.084),(1.105,.074),(1.70,.074)],'S',10)
    ong(1.70,1.866,.074,.046,'S',12)
    khop.co_nong(DIEM['Mount_Muzzle'][0],LOP)                                                    # nòng ren: cổ nòng chuẩn súng lục thò 12 mm trước khóa trượt
def dan_huong():
    bo('dan_huong');tien([(1.2,.03),(1.83,.03),(1.84,.036),(1.852,.036)],'S',8,-.147);tien([(1.851,.014),(1.854,.014)],'D',6,-.147)
# ---------------- khung polymer ----------------
LUNG=[(-.045,-.945),(-.05,-.88),(-.021,-.77),(.032,-.68),(.08,-.58),(.105,-.50),(.14,-.42),(.163,-.36),(.175,-.30)]          # lưng tay cầm, dưới lên
TRUOC=[(.58,-.47),(.54,-.52),(.525,-.57),(.52,-.63),(.47,-.68),(.44,-.72),(.43,-.77),(.39,-.83),(.375,-.87),(.372,-.93)]  # sống trước, trên xuống
def _loft(tang,m):
    """Khối nối các mặt cắt nằm ngang tám cạnh: tang = [(z, x trước, x sau, nửa bề dày, vát)], dưới lên."""
    bm=bmesh.new();R=[[bm.verts.new((x,y,z)) for x,y in [(xs+c,-w),(xt-c,-w),(xt,-w+c),(xt,w-c),(xt-c,w),(xs+c,w),(xs,w-c),(xs,-w+c)]] for z,xt,xs,w,c in tang]
    bm.faces.new(R[0][::-1]);bm.faces.new(R[-1])
    for a,b in zip(R,R[1:]):
        for j in range(8): bm.faces.new((a[j],a[(j+1)%8],b[(j+1)%8],b[j]))
    return kit_xong(bm,m)
def _o_bang(m='R_nhua'):
    """Lòng ổ băng đạn: đúng mặt cắt thân băng, nhỏ hơn 0,4 mm mỗi phía để băng lấn vào vách ổ."""
    t,s,w,c,L=BANG['truoc'],BANG['sau'],BANG['w'],BANG['vat'],khop.LAN
    return _loft([(z,_xb(t-L,z),_xb(s+L,z),w-L,c) for z in(-1.02,-.105)],m)
def khung():
    bo('khung')
    o=moi(tam,[(-.02,ZB),(1.13,ZB),(1.13,-.24),(1.125,-.24),(1.095,-.255),(.66,-.255),(.40,-.24),(.12,-.17),(.03,-.138),(-.02,-.125)],.28,'R_nhua',0,.014)
    khoet(o,*[moi(hop,.933,-.165,.08,.105,.03,'R_nhua',s*.14,0) for s in(-1,1)]+[_o_bang()])  # hốc lẫy tháo, ổ băng đạn
    sd=mc2(ZB,-.241,.115,(.12,-.112),(.12,-.22),.09)
    dc=moi(than,[(1.10,sd),(1.79,sd),(1.86,mc2(ZB,-.233,.088,(.095,-.115),(.095,-.21),.065))],'R_nhua')   # mũi khung che thanh dẫn hướng
    khoet(dc,*[moi(hop,1.53,-.17,.48,.022,.04,'R_nhua',s*.12,0) for s in(-1,1)]+[moi(tru,(1.6,0,-.147),(1.95,0,-.147),.044,'R_nhua',10)])   # rãnh ray, lỗ thanh dẫn hướng
    v=moi(tam,[(.62,-.25),(1.08,-.25),(1.075,-.29),(1.14,-.51),(1.11,-.547),(.73,-.527),(.66,-.49),(.60,-.45)],.11,'R_nhua',0,.012)
    khoet(v,moi(tam,[(.70,-.27),(1.0,-.27),(1.02,-.30),(1.025,-.482),(.98,-.494),(.75,-.482),(.70,-.43)],.3,'R_nhua',0,0))  # lòng vòng cò
    tc=moi(tam,[(.12,-.15),(.62,-.15),(.62,-.30)]+TRUOC+[(.36,-.965),(.32,-.98),(0,-.98)]+LUNG+[(.17,-.24),(.14,-.19)],.28,'R_nhua',0,.02)  # tay cầm
    pn=[(.135,-.42),(.43,-.52)]+[(x-.085,z) for x,z in TRUOC if z<-.55 and z>-.90]+[(.30,-.90),(.02,-.90)]+[(x+.07,z) for x,z in LUNG if -.88<z<-.42]
    khoet(tc,*[moi(tam,pn,.018,'R_nhua',s*.14,0) for s in(-1,1)]+[moi(cau,(.30,s*.415,-.37),.3,'R_nhua',12,8,.45) for s in(-1,1)]+[_o_bang()])   # ô nhám, hõm ngón cái, ổ băng đạn
    for x,z in((.761,-.126),(.785,-.202)): chot(x,z,.11,.014,'S',.006)                          # chốt cò, chốt khối khóa
def chi_tiet_khung():
    bo('chot_thao');tam([(.905,-.122),(.96,-.122),(.958,-.205),(.91,-.205)],.262,'S',0,.006);hop(.933,-.15,.045,.012,.28,'S',0,.003)
    bo('lay_khoa');tam([(.50,-.104),(.60,-.104),(.612,-.15),(.535,-.162),(.50,-.135)],.03,'S',-.143,.006)
    for i in range(3): hop(.53+i*.022,-.112,.008,.012,.034,'S',-.151,.002)
    bo('nut_bang');hop(.53,-.42,.12,.06,.31,'R_nhua',0,.008)
    bo('co');dai([(.775,-.29),(.795,-.34),(.825,-.39),(.86,-.428),(.89,-.44)],.05,.07,'R_nhua',0,False,.007)
    tam([(.795,-.32),(.822,-.33),(.85,-.385),(.86,-.41),(.845,-.41),(.815,-.37)],.016,'R_nhua',0,.003)  # lá an toàn giữa cò
def than_sung(co):
    """co: chỗ gắn nào đang có món. Thước ngắm là món của chỗ 'ngam' (mặc định 'thuong'), nên thân không tự dựng thước."""
    khoa_truot();nong();dan_huong();khung();chi_tiet_khung()

# ---------------- băng đạn (Mount_Mag) ----------------
def _bang(day,de):
    """Băng đạn hai hàng: thân thẳng theo trục nghiêng, đầu thu hẹp về môi băng. day: đáy thân (z). de: (dày đế, chìa ra trước/sau)."""
    t,s,w,c=BANG['truoc'],BANG['sau'],BANG['w'],BANG['vat'];f=_xb
    o=_loft([(z,f(xt,z),f(xs,z),ww,cc) for z,xt,xs,ww,cc in [(day-.006,t,s,w,c),(-.30,t,s,w,c),(-.18,t-.007,s,.09,c),(-.115,.50,s,.068,.015)]],'R_nhua')
    khoet(o,moi(hop,f(t,-.36),-.36,.04,.05,.09,'R_nhua',0,0))                                         # khe ăn nút giữ băng ở mặt trước
    dd,ch=de;a,b=f(.235-ch,day),f(.575+ch*.5,day);zt=min(day+.01,-.9825)
    tam([(a,zt),(b,zt),(b+.01,day-dd*.5),(b-.01,day-dd),(a+.01,day-dd),(a-.005,day-dd*.5)],.235,'R_nhua',0,.012)   # đế băng, mặt trên ngay dưới đáy tay cầm
    tien([(f(.27,-.155),.046),(f(.42,-.155),.046),(f(.47,-.155),.033),(f(.50,-.155),.012)],'C',8,-.155)      # viên trên cùng, dưới khóa trượt
def dan_17(): _ve_goc('Mount_Mag',lambda:_bang(-.98,(.03,.015)))
def dan_33(): _ve_goc('Mount_Mag',lambda:_bang(-1.29,(.04,.025)))
def _trong():
    _bang(-1.0,(.02,.0));cx,cz=.21,-1.265
    tru((cx,-.17,cz),(cx,.17,cz),.28,'R_nhua',16);tru((cx,-.18,cz),(cx,-.165,cz),.2,'R_nhua',16);tru((cx,-.19,cz),(cx,-.175,cz),.06,'R_nhua',8)   # trống, nắp, núm lên dây
    tru((cx,-.005,cz),(cx,.005,cz),.286,'R_nhua',16)                                             # gờ ghép hai nửa trống
    tam([(-.03,-.985),(.40,-.985),(.42,-1.02),(.38,-1.04),(.0,-1.04),(-.05,-1.02)],.30,'R_nhua',0,.014)   # vai trống áp sát đáy tay cầm
    for s in(-1,1): hop(cx-.2,cz+.13,.05,.17,.03,'R_nhua',s*.175,.006,-25)                          # khóa kẹp hai nửa trống
def dan_trong(): _ve_goc('Mount_Mag',_trong)
# ---------------- đầu nòng (Mount_Muzzle): dựng thẳng quanh gốc, mọc ra +X ----------------
def dau_che_ren():
    r=khop.CO_NONG[LOP][0];ong(-.112,0,.084,r-khop.LAN,'S',12);ong(0,.012,.08,.046,'S',12)           # vòng che ren: trùm cổ nòng, mặt trước có lỗ
    for i in range(6): a=math.radians(30+60*i);hop(-.056,.084*math.sin(a),.09,.008,.008,'S',.084*math.cos(a),0)   # khía nhám quanh vòng
def _bu():
    s1=mc2(.105,-.228,.07,(.122,.05),(.118,-.2),.088);s2=mc2(.075,-.21,.055,(.10,.035),(.10,-.185),.072)
    o=moi(than,[(1.872,s1),(2.06,s1),(2.25,s2)],'S')
    khoet(o,*[moi(hop,x,.11,.03,.2,.3,'S',0,0) for x in(2.08,2.15)]+[moi(hop,2.27,-.21,.18,.14,.3,'S',0,0)]
          +[moi(tru,(1.8,0,0),(2.4,0,0),khop.CO_NONG[LOP][0]-khop.LAN,'S',10)]+[moi(tru,(1.93,-.2,-.14),(1.93,.2,-.14),.018,'S',6)])
def dau_bu(): _ve_goc('Mount_Muzzle',_bu)
# ---------------- kính riêng (Mount_Optic): ngồi thẳng trên khóa trượt ----------------
def _de_kinh(L=.41):
    """Đế kính ôm mặt trên khóa trượt (mặt phẳng rộng 12 mm rồi vát xuống hai bên), lấn 0,3 mm vào mặt khóa trượt."""
    s=[(-.13,.04),(.13,.04),(.13,-.02),(.079,-.02),(.058,-.003),(-.058,-.003),(-.079,-.02),(-.13,-.02)]
    than([(-L/2,s),(L/2,s)],'O')
def kinh_cham_do_mo():
    """Chấm đỏ hở (kính trái trong ảnh): thân sau thấp, khung kính phía trước, mặt kính nghiêng. Cỡ kính thật cùng loại: dài 45, rộng 26, cao 25 mm."""
    _de_kinh()
    tam([(-.205,.04),(.0,.04),(.0,.16),(-.18,.16),(-.205,.135)],.25,'O',0,.015)                   # thân pin và đèn chiếu
    o=moi(tam,[(-.01,.04),(.205,.04),(.205,.185),(.165,.255),(.03,.255),(-.01,.205)],.25,'O',0,.012)
    khoet(o,moi(hop,.1,.172,.4,.115,.17,'O',0,0))                                                 # khung quanh mặt kính
    hop(.13,.172,.012,.118,.175,'K2',0,0)                                                       # mặt kính
    tru((-.10,-.125,.10),(-.10,-.142,.10),.03,'S',8);tru((-.12,0,.16),(-.12,0,.175),.035,'S',8)   # nút chỉnh sáng, núm chỉnh
def kinh_cham_do_kin():
    """Chấm đỏ kín (kính giữa trong ảnh): hộp vát cạnh, hai đầu có kính, núm tròn to bên hông. Cỡ kính thật cùng loại: dài 48, rộng 28, cao 30 mm."""
    _de_kinh()
    o=moi(than,[(x,mc(.30,.04,.14,.72,1,.14,0)) for x in(-.22,.22)],'O')
    khoet(o,moi(hop,0,.185,.6,.14,.19,'O',0,0))                                                  # ống ngắm xuyên hai đầu
    hop(.20,.185,.012,.142,.192,'K2',0,0);hop(-.20,.185,.012,.142,.192,'K',0,0)                  # kính trước, kính sau
    tru((-.02,-.14,.17),(-.02,-.168,.17),.075,'S',12);hop(-.02,.17,.10,.012,.01,'D',-.169,0)       # núm chỉnh to bên hông
    tru((-.15,-.14,.10),(-.15,-.155,.10),.024,'S',8)                                             # nút sáng
# ---------------- thước ngắm (Mount_Sight): cặp sau và trước trên khóa trượt ----------------
def _ngam_thuong():
    o=moi(tam,[(.07,ZT-.02),(.07,ZT+.053),(.125,ZT+.055),(.19,ZT-.02)],.13,'S',0,.008)
    khoet(o,moi(hop,.12,ZT+.057,.14,.05,.034,'S',0,0))                                               # khe ngắm chữ U
    tam([(1.695,ZT-.02),(1.735,ZT+.056),(1.795,ZT+.056),(1.81,ZT-.02)],.05,'S',0,.006)
def ngam_thuong(): _ve_goc('Mount_Sight',_ngam_thuong)
def _ngam_cao():
    o=moi(tam,[(.075,ZT-.03),(.075,ZT+.135),(.20,ZT+.135),(.225,ZT+.08),(.225,ZT-.03)],.125,'S',0,.01)
    khoet(o,moi(hop,.10,ZT+.135,.1,.07,.035,'S',0,0))
    tam([(.05,ZT-.03),(.235,ZT-.03),(.235,ZT+.025),(.05,ZT+.025)],.19,'S',0,.008)                # đế mộng đuôi én
    tam([(1.70,ZT+.02),(1.70,ZT+.115),(1.79,ZT+.115),(1.81,ZT+.07),(1.81,ZT+.02)],.075,'S',0,.008);tru((1.715,-.036,ZT+.098),(1.715,-.041,ZT+.098),.009,'P',6)
    tam([(1.66,ZT-.03),(1.83,ZT-.03),(1.83,ZT+.03),(1.69,ZT+.045),(1.66,ZT+.02)],.13,'S',0,.008)
def ngam_cao(): _ve_goc('Mount_Sight',_ngam_cao)
# ---------------- báng gập (Mount_Brace) ----------------
def _gap():
    o=moi(hop,-.08,-.22,.17,.20,.20,'S',0,.012);khoet(o,moi(hop,-.08,-.22,.09,.10,.3,'S',0,0))   # khối nối sau tay cầm, lấn vào đuôi khung
    tru((-.13,0,-.11),(-.13,0,-.095),.03,'S',8)                                                  # chốt bản lề
    o=moi(tam,[(-.165,-.125),(-.90,-.105),(-.90,-.215),(-.165,-.25)],.055,'R_nhua',0,.01)        # tay báng khung xương
    khoet(o,*[moi(tam,p,.2,'R_nhua',0,0) for p in([(-.24,-.155),(-.40,-.15),(-.42,-.205),(-.26,-.21)],[(-.47,-.148),(-.62,-.143),(-.64,-.198),(-.49,-.203)],[(-.69,-.141),(-.84,-.136),(-.86,-.19),(-.71,-.196)])])
    b=moi(tam,[(-1.115,-.115),(-1.08,-.078),(-.88,-.088),(-.86,-.12),(-.86,-.205),(-.93,-.30),(-.985,-.60),(-1.03,-.64),(-1.085,-.625),(-1.115,-.50)],.072,'R_nhua',0,.014)   # đế báng và thanh chéo
    lc=[(-.955+.045*math.cos(math.radians(30+60*k)),-.165+.045*math.sin(math.radians(30+60*k))) for k in range(6)]
    khoet(b,moi(tam,lc,.3,'R_nhua',0,0),moi(tam,[(-1.065,-.225),(-.975,-.225),(-1.015,-.55),(-1.04,-.575),(-1.065,-.55)],.3,'R_nhua',0,0),
          moi(tru,(-1.09,-.2,-.16),(-1.09,.2,-.16),.018,'R_nhua',8))                           # lỗ sáu cạnh, khe dọc, lỗ dây đeo
def bang_gap(): _ve_goc('Mount_Brace',_gap)
# ---------------- ốp lưng tay cầm (Mount_Backstrap) ----------------
def _vo_u(duong,m,day=.02,canh=.2,w=.165,phong=lambda t:0.):
    """Vỏ chữ U chạy theo đường (x,z) trên mặt lưng tay cầm: mặt trong áp vào lưng, hai cánh ôm ra trước. phong(t): độ phồng lòng bàn tay theo t = 0..1."""
    P=[Vector((x,0,z)) for x,z in duong];n=len(P);bm=bmesh.new();R=[]
    for i,p in enumerate(P):
        d=(P[min(i+1,n-1)]-P[max(i-1,0)]).normalized();vao=Vector((d.z,0,-d.x))          # pháp tuyến hướng vào trong tay cầm (về +x)
        if vao.x<0: vao=-vao
        b=phong(i/(n-1));u=[(canh,-w+day*.8),(.06,-w),(.0,-w+.035),(-.025-b,-.06),(-.03-b,0),(-.025-b,.06),(.0,w-.035),(.06,w),(canh,w-day*.8),
           (canh,w-day),(.07,w-day),(.02,w-day-.03),(.0,.055),(-.005,0),(.0,-.055),(.02,-w+day+.03),(.07,-w+day),(canh,-w+day)]
        R.append([bm.verts.new(p+vao*a+Vector((0,y,0))) for a,y in u])
    k=len(R[0]);bm.faces.new(R[0][::-1]);bm.faces.new(R[-1])
    for a,c in zip(R,R[1:]):
        for j in range(k): bm.faces.new((a[j],a[(j+1)%k],c[(j+1)%k],c[j]))
    return kit_xong(bm,m)
def _lung():
    d=[(x+.004,z) for x,z in LUNG[::-1] if -.83<z<-.31]+[(-.044,-.84)]                                          # mặt trong lấn 0,4 mm vào lưng tay cầm; chừa đáy cho phễu
    _vo_u(d,'R_nhua',day=.014,canh=.09,w=.155,phong=lambda t:.02*math.sin(math.pi*min(1,max(0,(t-.2)/.7))))
    for s in(-1,1): tru((.215,s*.149,-.37),(.215,s*.158,-.37),.012,'D',6)                          # lỗ chốt giữ ốp
def op_lung(): _ve_goc('Mount_Backstrap',_lung)
# ---------------- phễu băng đạn (Mount_Magwell) ----------------
def _vanh(lop,m):
    """Vành rỗng nối các vòng đa giác nằm ngang: lop = [(z, [(x,y)...])], vòng ngoài trên xuống rồi vòng trong dưới lên."""
    bm=bmesh.new();R=[[bm.verts.new((x,y,z)) for x,y in p] for z,p in lop];n=len(R[0])
    for a,b in zip(R,R[1:]+R[:1]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return kit_xong(bm,m)
def _hcn(x1,x2,w,v): return [(x1+v,-w),(x2-v,-w),(x2,-w+v),(x2,w-v),(x2-v,w),(x1+v,w),(x1,w-v),(x1,-w+v)]
def pheu_bang(): _ve_goc('Mount_Magwell',lambda:_vanh([(-.90,_hcn(-.078,.392,.152,.04)),(-.978,_hcn(-.096,.41,.168,.05)),(-.978,_hcn(-.07,.388,.146,.035)),(-.90,_hcn(-.06,.384,.136,.03))],'R_nhua'))   # ôm đáy tay cầm, loe 2 mm mỗi bên

PK=dict(dan={'17':dan_17,'33':dan_33,'trong':dan_trong},dau=dict(che_ren=dau_che_ren,bu=dau_bu),kinh=dict(cham_do_mo=kinh_cham_do_mo,cham_do_kin=kinh_cham_do_kin),
        ngam=dict(thuong=ngam_thuong,cao=ngam_cao),bang=dict(gap=bang_gap),op=dict(lung=op_lung),pheu=dict(bang=pheu_bang))
# kiểu chụp "so": phụ kiện bày rời đúng chỗ trong ảnh mẫu. Neo: điểm trên phụ kiện (ở vị trí lắp) và điểm ảnh tương ứng trên ảnh mẫu 1344x756
BAY={'dan_17':((.30,0,-.54),(645,575)),'dan_33':((.22,0,-.70),(748,570)),'dan_trong':((.21,0,-1.265),(878,642)),
 'dau_bu':((2.25,0,0),(1043.3,393.3)),'bang_gap':((0,0,-.22),(338,400)),'op_lung':((.06,0,-.62),(240,495)),'pheu_bang':((.19,0,-.96),(340,565)),
 'ngam_thuong':((.13,0,ZT+.055),(488.0,255.1)),'ngam_cao':((.15,0,ZT+.135),(760,181)),
 'kinh_cham_do_mo':((.45,0,ZT),(482,176)),'kinh_cham_do_kin':((.45,0,ZT),(632,203))}   # thước thường giữ tại chỗ; giảm thanh dùng chung không bày
THAO={'khoa_truot':(0,0,.35),'nong':(.3,0,.62),'dan_huong':(.75,0,-.02),'co':(0,-.2,-.1),'lay_khoa':(0,-.2,.1),'chot_thao':(0,-.24,0),
 'nut_bang':(0,-.24,-.1),'ngam':(0,0,.6),'dan':(-.9,0,-.6),'pheu':(0,0,-.3),'op':(-.35,0,0),'bang':(-.55,0,0),'dau':(.75,0,.62),'kinh':(0,0,.85)}
_L=-.32
MO={'khoa_truot':(_L,0,0),'ngam':(_L,0,0),'kinh':(_L,0,0),'nong':(-.035,0,-.025),'dau':(-.035,0,-.025),'dan':(-.17,0,-.75)}   # khóa trượt mở hết, băng đạn rút
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 17 độ, gần như chiếu song song.
# Mốc a: tâm miệng nòng; b: mép sau hông phải khóa trượt ở cao trục nòng (tính từ mép đứng sau x = 443,75 trong ảnh).
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=17,xa=100.0,nhin=(.93,0,-.4),a=(1.86,0,0),b=(0,-.1275,0),pa=(848.5,363.75),pb=(443.75,297.96),
             luoi=(-.2,2.0,-1.4,.4),den=((.93,0,-.4),2.4),vung_than=(430,245,870,548))
# Mốc kiểm góc máy: x, y theo Glock 17 thật (khóa trượt 186 mm, rộng 25,5 mm, hai thước ngắm cách 165 mm); z đọc từ ảnh (ảnh thấp hơn súng thật).
MOC=[((1.86,0,0),(847.5,362.5),'tâm miệng nòng'),((1.765,0,ZT+.056),(822.5,323.5),'đỉnh thước trước'),((.115,0,ZT+.055),(477.5,257.5),'đỉnh thước sau'),
     ((0,-.1275,-.10),(444,325),'góc sau dưới hông phải khóa trượt'),((1.86,-.1275,-.10),(831,393.5),'góc trước dưới hông phải khóa trượt'),
     ((-.055,-.14,-.945),(434,519),'góc sau đáy tay cầm, hông phải'),((1.14,-.055,-.51),(692.5,459),'góc trước dưới vòng cò, hông phải')]

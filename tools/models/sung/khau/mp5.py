"""MP5 (tên làm việc), khẩu số 5 trong danh sách 20 khẩu. Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/05-mp5.png. Lượt 3: kiểu mặt vát, chi tiết mảnh in từ bản nét.
Góc máy ảnh: 33/20 (ANH_MAU). Miệng ống giảm thanh trong ảnh cho 33,9/18,1; cạnh dọc và cạnh ngang ở đáy băng thẳng cho 35/21; mười ảnh mẫu khác cùng ra 33/20.
Đo thêm ngay trên thân (góc lệch): môi giếng đạn 33,8; đế thước ngắm 29,1; hai vấu trên lưng khoảng 35,5; miệng nòng 37,2 và nắp ống 36,9 (mép bo làm hai vòng tròn đọc dư 1 đến 2 độ).
Trung bình 34,5, cách góc khai 1,5 độ, nên giữ 33/20.
Các số trong tệp đọc khi còn khai 38/17. Hai góc cho cùng độ dốc trục nòng nên bóng dáng thân trùng như nhau, chỉ khác tỉ lệ cao/dài: TI_LE nhân y và z lúc ra khối,
x giữ nguyên. Kính, ray và món đầu nòng theo cỡ chuẩn dùng chung nên không nhân.
Dáng và số đo thân đọc từ ảnh mẫu qua ANH_MAU: cạnh trái và cạnh dưới đọc ở mặt hông gần (y = -nửa dày), cạnh phải và cạnh trên ở mặt xa.
Cỡ: x = 0 ở mặt sau nắp đuôi, tâm miệng nòng x = 4,9 (đuôi tới miệng nòng 490 mm, theo súng thật cùng loại). Bề dày ngang (Y) là số ước theo súng thật.
Cách khai: hàm h_* dựng bản nhẹ (khoi_nhe, mỗi khối kín, có bề sâu thật); hàm n_* lấy chính khối đó, bo mép rồi khắc khe, lỗ, dấu dập để in (NET, in_chi_tiet.py).
Bộ phận thân: than_tren (thân thép hai múi, giếng đạn, ống lên đạn, thước ngắm, đầu ruồi), de_ray (đế kẹp vấu mang ray chuẩn), nong, khoa_nong, tay_lay_dan,
cum_co (vỏ nhựa liền tay cầm và vòng cò), lay_chon (lẫy chọn chế độ), lay_bang (lẫy nhả băng), co. Thân dừng ở mặt sau x = 0,38: nắp đuôi là một món ở chỗ gắn báng (bang_nap), như súng thật thay nắp bằng báng.
Phụ kiện dựng quanh gốc = điểm gắn: 3 báng + nắp đuôi (một mặt nối chung KHOP['bang']), 3 ốp trước (chỗ gắn riêng Mount_Handguard),
4 băng đạn (một ổ chung KHOP['dan']), vòng che ren và chụp lửa ba chấu (trùm cổ nòng chuẩn lớp tiểu liên). Kính, giảm thanh, hãm giật: bộ dùng chung.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Ảnh mẫu vẽ phụ kiện không cùng tỉ lệ với thân (ốp trước dài gần 1,7 lần chỗ trống, băng đạn nhỏ hơn giếng). Ở đây cỡ theo súng thật và chỗ trống
  trên thân, dáng theo ảnh; ảnh chồng của phụ kiện rời lệch cỡ.
- Đế ray không có trong ảnh mẫu (ảnh chỉ có hai vấu trên lưng thân); thêm theo giao việc để kính dùng chung lắp được. Chỉ hiện khi lắp kính.
- Thước ngắm sau là trống xoay liền đế, súng thật không gập: có kính vẫn giữ (luật lắp 3, ngoại lệ thước liền thân).
- Ốp ray dài hơn hai ốp kia, trùm qua vòng kẹp sau của đầu ruồi cho dáng thon như ảnh; vẫn ngắn hơn ảnh. Khoét khe bên trái đỉnh cho tay lên đạn, ray trên bị khuyết một phần ở đoạn đó.
- Băng kẹp đôi: băng thứ hai thấp hơn băng thứ nhất (ảnh mẫu vẽ bằng nhau) vì vướng giếng đạn.
- Dấu đỏ và chữ trên cụm cò không dựng (giao việc), chỉ giữ một vạch trắng trên lẫy. Tay lên đạn ở hông trên bên trái, có khấc giữ ở cuối khe (bản trước đặt nhầm sang phải)."""
from kit import *
import math
import khop
import khoi_nhe as H,khoi_net as X      # bản nhẹ (vào game) và bản nét (chỉ để in chi tiết)
from mathutils import Matrix

VAT_LIEU_RIENG={'R_thep':dict(ten='Neutral Parkerized Steel',kieu='thep',mau='5A5D5F'),'R_nhua':dict(ten='Cool Black Polymer',kieu='nhua',mau='3C3F42'),
    'R_bang':dict(ten='Phosphate Magazine Steel',kieu='thep',mau='5E6368'),'R_dong':dict(ten='Dull Cartridge Brass',kieu='thep',mau='8E7A52')}   # đo trên ảnh mẫu: thép gần trung tính, nhựa và băng đạn ngả xanh nhẹ, nhựa tối và lì hơn
TEN_KHAU='MP5 (tên làm việc)'
DAI=7.0
LOP='lien'
TI_LE=1.082      # (cos17/cos38) / (cos20/cos33): số trong tệp đọc theo góc máy cũ 38/17, nhân y và z với hệ số này lúc ra khối để về góc đúng 33/20; x giữ nguyên
# ---- số khớp, khai một lần (tọa độ đọc, chưa nhân TI_LE; riêng ZR là tọa độ thật vì ray và kính dùng chung không nhân) ----
TOP=.322         # mặt trên thân thép
DAY=-.12         # đáy thân thép, cũng là mặt trên cụm cò
XS=.38           # mặt sau thân (chỗ nối báng)
X1,X2=2.79,4.07  # chỗ trống cho ốp trước: từ vòng giữ ốp tới vòng kẹp đầu ruồi
ZW=-.49          # miệng dưới giếng đạn (giữa đáy dốc)
XW=1.96          # tâm giếng đạn
ZR=.48           # mặt trên ray của đế kẹp
KHOP_DOC=dict(dan=dict(sau=.44,rong=(.15,.13)),       # ổ băng đạn: lòng giếng sâu 44 mm, dài 30, rộng 26
          bang=dict(sau=.06,rong=(.12,.1)))        # mặt nối báng: chốt cắm 24 x 20 mm, sâu 6 mm vào mặt sau thân (ẩn trong thân)
ZB=.105          # cao của chốt nối báng
DIEM={'Mount_Optic':(1.36,0,ZR/TI_LE),'Mount_Muzzle':(4.9,0,0),'Mount_Mag':(XW,0,ZW),'Mount_Stock':(XS,0,ZB),
      'Mount_Handguard':((X1,0,0),(1,0,0),(0,0,1)),
      'Grip':(.5,0,-.86),'SupportHand':(3.45,0,-.2),'MuzzlePoint':(4.9,0,0),'EjectPoint':(1.87,-.26,.215),'AimPoint':(.45,0,.56)}
_g=lambda q:(q[0],q[1]*TI_LE,q[2]*TI_LE)
DIEM={t:(_g(v[0]),*v[1:]) if isinstance(v[0],tuple) else _g(v) for t,v in DIEM.items()}
KHOP=dict(dan=dict(sau=KHOP_DOC['dan']['sau']*TI_LE,rong=(KHOP_DOC['dan']['rong'][0],KHOP_DOC['dan']['rong'][1]*TI_LE)),bang=dict(sau=KHOP_DOC['bang']['sau'],rong=tuple(v*TI_LE for v in KHOP_DOC['bang']['rong'])))
CHO_THEM={'op':'Mount_Handguard'}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_dai','lang_kinh','ong_ngan'],dau=['che_ren','ba_chau','giam_thanh','ham_giat'],
              dan=['cong','thang','doi','trong'],bang=['rut','co_dinh','gap','nap'],op=['rong','gan','ray'])
MAC_DINH=dict(dau='che_ren',dan='cong',bang='rut',op='rong')
# Mốc kiểm góc máy (goc_may.py kiem). Các mốc này lấy từ số ước của chính model nên không phân biệt được 38/17 với 33/20 (lệnh báo SAI, góc khớp 32/16,5);
# góc máy tin theo miệng ống giảm thanh và hướng cạnh ngang trong ảnh, xem đầu tệp.
MOC=[(_g(P),p,t) for P,p,t in [((4.9,0,0),(900,434),'tâm miệng nòng'),((4.37,0,.62),(858,359),'đỉnh vòng che đầu ruồi'),((.57,0,.59),(535,292),'đỉnh trống thước ngắm'),
     ((.14,-.27,-.18),(482.9,369),'chốt sau, mặt phải'),((1.72,-.21,-.46),(616.9,425.6),'chốt dưới trước cụm cò, mặt phải'),
     ((1.73,-.21,-.31),(617.9,410.6),'chốt trên trước cụm cò, mặt phải')]]

def ve_goc(P):
    """Đưa mọi khối của món đang dựng về quanh gốc = điểm gắn P. Số trong hàm món viết theo tọa độ súng để đối chiếu ảnh mẫu."""
    T=Matrix.Translation((-P[0],-P[1],-P[2]))
    for o in bo_nay(): o.data.transform(T)
def dua(*cap,k=TI_LE):
    """Nhân y, z với k, dọn từng khối rồi đưa vào bộ phận đang mở: cap = (khối, mã chất)."""
    for o,m in cap: o.data.transform(Matrix.Diagonal((1,k,k,1)));H.don(o);them(o,m)
def doi_xung(nua): return list(nua)+[(-y,z) for y,z in nua[::-1]]                          # nửa mặt cắt (y, z) từ đỉnh xuống đáy -> mặt cắt đủ
def quay(o,goc,truc,tam):
    """Xoay một khối quanh trục đi qua tam."""
    t=Matrix.Translation(tam);o.data.transform(t@Matrix.Rotation(math.radians(goc),4,truc)@t.inverted());return o
def nep(P,day):
    """Biên dạng nẹp dày `day` chạy theo đường P."""
    from shapely.geometry import LineString
    return list(LineString(P).buffer(day/2,cap_style=2,join_style=2).exterior.coords)[:-1]
def hai(f): return [f(-1),f(1)]
def oc_lo(o,x,y,z,r,cao=.014,n=10):
    """Bạc ốc nổi có lỗ thật ở hai hông, như chốt đuôi thân trong ảnh mẫu."""
    for q in(-1,1): o=H.gop(o,H.tien([(y-.04,r),(y+cao*.5,r),(y+cao,r*.82)],(x,0,z),'y',n,dau=q))
    for q in(-1,1): o=H.tru(o,H.tien([(y-.025,r*.5),(y+.1,r*.5)],(x,0,z),'y',6,dau=q))
    return o
def oc_n(x,y,z,r,cao=.012,n=8):
    """Đầu ốc nổi trên mặt hông y (lỗ lục giác in từ bản nét)."""
    q=1 if y>0 else -1;return H.tien([(-.03,r),(cao*.5,r),(cao,r*.8)],(x,y,z),'y',n,dau=q)

# ================= bản nhẹ: thân =================
def nua_than(day=DAY):
    """Nửa mặt cắt thân thép dập: múi trên tròn, rãnh dọc, múi dưới phình, mép đáy vát."""
    return [(.075,TOP),(.135,.303),(.168,.255),(.168,.205),(.155,.18),(.132,.172),(.132,.142),(.165,.138),(.218,.118),(.252,.068),(.252,day+.045),(.21,day)]
def nua_mui():
    """Nửa mặt cắt ở mũi thân: múi trên thu về cỡ ống bao, múi dưới tròn ôm khối khóa nòng."""
    return [(.06,.335),(.105,.312),(.122,.27),(.122,.215),(.118,.18),(.108,.172),(.108,.142),(.163,.138),(.214,.116),(.246,.062),(.228,-.05),(.13,-.13)]
CUA=[(1.65,.115),(1.69,.285),(2.03,.285),(2.09,.235),(1.97,.115)]                         # cửa thoát vỏ, đầu trước xiên
GIENG=[(1.79,DAY+.03),(2.165,DAY+.03),(2.18,-.415),(1.83,-.54),(1.79,-.54)]                  # giếng đạn nhìn ngang, đáy dốc lên về trước
O_LOM=[(1.84,-.17),(2.115,-.165),(2.11,-.32),(1.885,-.405)]                                # ô lõm hông giếng
DE_NGAM=[(.395,.36),(.395,.505),(.425,.545),(.51,.55),(.56,.505),(.61,.45),(.655,.405),(.655,.36)]
def kep_nong(a,b,h1,h2,r1,r2,vai):
    """Vòng kẹp hình số 8 nối nòng với ống lên đạn: hai vành và eo."""
    v=lambda r,z:H.tien([(a,r-.014),(a+.012,r),(b-.012,r),(b,r-.014)],(0,0,z),'x',12)
    return H.gop(v(r1,h1),v(r2,h2),H.dun([(-vai,h1),(-vai,h2),(vai,h2),(vai,h1)],a+.008,b-.008,'x'))
def h_than_tren():
    d,(rx,ry)=KHOP_DOC['dan']['sau'],KHOP_DOC['dan']['rong']
    o=H.loft([(XS,doi_xung(nua_than())),(2.1,doi_xung(nua_than())),(2.6,doi_xung(nua_mui()))])
    o=H.tru(o,*hai(lambda q:H.dun([(q*.218,.008),(q*.3,.03),(q*.3,-.072),(q*.218,-.048)],XS+.05,2.06,'x')))                  # rãnh dọc múi dưới, dừng đột ngột trước giếng
    o=H.gop(o,H.giao(H.dun(doi_xung([(.085,.352),(.15,.33),(.185,.27),(.185,.17),(.262,.13),(.268,.07),(.268,DAY+.03),(.235,DAY-.004)]),XS,XS+.12,'x'),
                   H.dun([(XS,-1),(XS+.115,-1),(XS+.115,.04),(XS+.02,.13),(XS+.02,.2),(XS+.09,.3),(XS+.09,1),(XS,1)],-1,1,'y')),       # đai ôm đuôi thân, mép trước gãy khúc
            H.loft([(.5,[(-.1,TOP-.02),(.1,TOP-.02),(.085,TOP+.022),(-.085,TOP+.022)]),(2.1,[(-.1,TOP-.02),(.1,TOP-.02),(.085,TOP+.022),(-.085,TOP+.022)])]),   # sống lưng
            H.hop(1.36,1.57,-.158,.158,.13,.185),H.hop(2.13,2.33,-.156,.156,.13,.185),H.hop(2.36,2.4,-.148,.148,.13,.185),          # gờ dập trong rãnh giữa hai múi
            *[H.dun([(x1,TOP-.02),(x1+.012,TOP+.042),(x2-.012,TOP+.042),(x2,TOP-.02)],-.12,.12,'y') for x1,x2 in((1.18,1.25),(1.44,1.5))])
    o=H.tru(o,H.dun(CUA,-.5,-.045,'y'))                                                                                       # cửa thoát vỏ khoét sâu thật
    # mũi thân: rãnh, vòng giữ ốp trước, ống bao ống lên đạn
    o=H.gop(o,H.tien([(2.56,.14),(2.79,.14)],n=12),H.tien([(2.628,.15),(2.642,.163),(2.775,.163),(2.79,.15)],n=12),
            H.tien([(2.5,.09),(2.6,.112),(2.95,.112),(2.965,.102)],(0,0,.247),n=12),H.dun([(-.1,.05),(-.1,.25),(.1,.25),(.1,.05)],2.58,2.76,'x'))
    ong=H.tien([(2.9,.096),(3.84,.093),(3.855,.085),(4.3,.082)],(0,0,.25),n=12)
    ong=H.tru(ong,quay(H.hop(TAY_X-TAY_LUI-.032,TAY_X+.032,-.027,.027,.32,.5),-TAY_NGHIENG,'X',(0,0,.25)),                      # khe tay lên đạn, hông trên bên trái
             H.dun([(ro*math.sin(math.radians(g)),.25+ro*math.cos(math.radians(g))) for ro,G in((.066,(56,38,20,-3)),(.2,(-3,20,38,56))) for g in G],TAY_X-TAY_LUI-.036,TAY_X-TAY_LUI+.03,'x'))   # khấc giữ ở cuối khe: xoay tay lên thì gài lại
    o=H.gop(o,ong)
    o=H.tru(o,*hai(lambda q:H.tien([(.09,.03),(.2,.03)],(2.885,0,.262),'y',8,dau=q)),*hai(lambda q:H.tien([(.18,.024),(.3,.024)],(2.545,0,-.03),'y',8,dau=q)))
    # giếng đạn: góc trước vát, ô lõm có khung, môi đáy loe
    g=H.giao(H.dun(GIENG,-.156,.156,'y',.01),H.dun([(1.7,-.2),(2.14,-.2),(2.18,-.09),(2.18,.09),(2.14,.2),(1.7,.2)],-.8,.2,'z'))
    g=H.tru(g,*hai(lambda q:H.dun(H.cham(O_LOM,.02),q*.14,q*.3,'y')))
    g=H.gop(g,H.dun([(1.782,-.515),(1.83,-.515),(2.12,-.415),(2.19,-.39),(2.19,-.422),(1.835,-.552),(1.782,-.552)],-.17,.17,'y',.008))
    o=H.gop(o,g)
    # thước ngắm sau: tấm đế có gờ, má nêm, trống xoay ngả
    o=H.gop(o,H.dun([(.385,TOP-.04),(.385,.362),(.397,.374),(.665,.374),(.677,.362),(.677,TOP-.04)],-.15,.15,'y',.01),H.dun(DE_NGAM,-.13,.13,'y',.014))
    tr=quay(H.tien([(.36,.1),(.575,.1),(.588,.09)],(.58,0,0),'z',12),-6,'Y',(.57,0,.4));o=H.gop(o,tr,H.tien([(.09,.034),(.142,.034),(.15,.026)],(.462,0,.455),'y',8,dau=-1),H.tien([(.09,.034),(.142,.034),(.15,.026)],(.462,0,.455),'y',8))
    lo=quay(H.tien([(.49,.076),(.7,.076)],(.58,0,0),'z',12),-6,'Y',(.57,0,.4))
    o=H.tru(o,lo,H.tien([(.4,.021),(.8,.021)],(0,0,.54),n=8),*hai(lambda q:H.tien([(.02,.016),(.2,.016)],(.578,0,.545),'y',6,dau=q)))
    # đầu ruồi: vòng kẹp sau, vòng kẹp trước, nắp ống, cổ và vòng che
    o=H.gop(o,kep_nong(4.115,4.255,0,.25,.122,.113,.082),kep_nong(4.285,4.425,0,.25,.122,.118,.078),H.tien([(4.2,.095),(4.455,.103),(4.462,.113),(4.495,.113),(4.507,.102)],(0,0,.25),n=12),
            H.tien([(4.335,.12),(4.347,.132),(4.452,.132),(4.464,.12)],(0,0,.485),n=12),H.dun([(-.075,.3),(-.06,.4),(.06,.4),(.075,.3)],4.338,4.456,'x'),
            *[oc_n(x,q*.08,z,.03,.014) for x,z in((4.185,.135),(4.355,.13)) for q in(-1,1)])
    o=H.tru(o,H.tien([(4.2,.112),(4.335,.112),(4.355,.092),(4.445,.092),(4.465,.112),(4.6,.112)],(0,0,.485),n=12),H.tien([(4.497,.07),(4.6,.07)],(0,0,.25),n=12))
    o=H.gop(o,H.loft([(.38,H.vtron(.024,6,4.4)),(.49,H.vtron(.012,6,4.4))],'z'))                                         # đầu ruồi trong vòng
    return H.tru(o,H.hop(XW-rx,XW+rx,-ry,ry,-.9,ZW+d))
def h_khoa_nong():
    o=H.tien([(1.62,.105),(1.635,.115),(2.14,.115)],(0,-.03,.195),n=12)
    return H.tru(o,H.dun([(1.6,.19),(1.9,.19),(1.9,.215),(1.6,.215)],-.2,-.13,'y'))
def h_de_ray():
    zb=(ZR-khop.RAY_CAO)/TI_LE;P=[(1.0,.345),(1.0,zb-.01),(1.015,zb+.008),(1.705,zb+.008),(1.72,zb-.01),(1.72,.345)]
    o=H.dun(P,-.125,.125,'y',.012);o=H.tru(o,H.hop(.9,1.8,-.2,.2,.2,TOP+.0235),*[H.hop(a-.012,b+.012,-.13,.13,.2,TOP+.046) for a,b in((1.18,1.25),(1.44,1.5))])
    for x1,x2 in((1.12,1.31),(1.38,1.57)):
        for q in(-1,1): o=H.gop(o,H.dun(H.cham([(x1,.375),(x2,.375),(x2,.262),(x1,.262)],.02,(2,3)),q*.1,q*.198,'y'))
    s=H.loft([(.9,doi_xung(nua_than())),(1.9,doi_xung(nua_than()))]);o=H.tru(o,s)                                            # lòng chân kẹp ôm đúng vai thân
    return H.gop(o,*[oc_n(x,q*.198,.318,.034,.014) for x in(1.215,1.475) for q in(-1,1)])
def h_nong():
    o=H.tien([(2.6,.092),(3.92,.092),(3.935,.084),(3.95,.077),(4.44,.077),(4.45,.084),(4.62,.084),(4.635,.076),(4.782,.076)],n=12)
    for i in range(3): o=H.gop(o,quay(H.dun(H.cham([(4.63,.05),(4.63,.104),(4.735,.104),(4.735,.05)],.012,(1,2)),-.026,.026,'y'),90+i*120,'X',(0,0,0)))   # ba vấu khóa đầu nòng
    return o
TAY_X,TAY_LUI,TAY_NGHIENG=3.44,.44,45      # tay lên đạn: chỗ nghỉ, quãng kéo lùi (bằng quãng lùi của khóa nòng), độ ngả sang trái. Ảnh mẫu che chân tay sau ống nên tay nằm ở hông trái; ngả 45 độ thì núm trùng ảnh trong 3 điểm ảnh
def h_tay():
    k=H.dun(H.cham([(3.55,.405),(3.735,.385),(3.755,.455),(3.71,.52),(3.605,.54),(3.545,.49)],.0),-.07,.07,'y',.028)
    o=H.gop(k,H.tien([(.28,.024),(.42,.024)],(3.645,0,0),'z',8),H.tien([(.352,.04),(.368,.04)],(3.645,0,0),'z',8));o.data.transform(Matrix.Translation((TAY_X-3.645,0,0)))
    return quay(o,-TAY_NGHIENG,'X',(0,0,.25))
# ---- cụm cò ----
VO=[(XS,DAY-.001),(1.70,DAY-.001),(1.70,-.235),(1.645,-.245),(1.645,-.345),(1.70,-.385),(1.765,-.405),(1.785,-.455),(1.775,-.505),(1.735,-.538),(1.68,-.545),(.93,-.545),(.85,-.565),(.53,-.545),(.503,-.53),(.487,-.485),(.458,-.435),(.42,-.396),(XS,-.365)]
CAN=[(.675,-.205),(.72,-.185),(.86,-.198),(1.0,-.235),(1.045,-.285),(1.04,-.365),(.99,-.425),(.92,-.425),(.85,-.345),(.76,-.25)]      # lẫy chọn chế độ
VONG=[(.68,-.73),(.75,-.80),(.98,-.908),(1.30,-.908),(1.40,-.82),(1.52,-.53),(1.425,-.53),(1.345,-.79),(1.30,-.832),(1.12,-.835),(.87,-.76),(.78,-.68),(.68,-.68)]
CO_=[(.955,-.5),(.972,-.6),(.995,-.72),(1.03,-.785),(1.08,-.842),(1.115,-.815),(1.078,-.735),(1.058,-.65),(1.062,-.5)]
TAY=[(-.1,.14,-.225,.196),(.05,.15,-.24,.194),(.17,.142,-.236,.18),(.42,.168,-.228,.168),(.66,.186,-.236,.17),(.80,.19,-.236,.172),(.89,.228,-.205,.168),(.95,.2,-.165,.15)]   # tay cầm: (dọc trục, mép trước, mép sau, nửa dày)
TRUC_LAY=(.945,0,-.325)      # tâm xoay lẫy chọn chế độ
def h_tay_cam():
    s=lambda f,b,w:[(-.35*w,f),(.35*w,f),(.78*w,f-.045),(w,f-.13),(w*.97,b+.13),(.72*w,b+.03),(.3*w,b),(-.3*w,b),(-.72*w,b+.03),(-w*.97,b+.13),(-w,f-.13),(-.78*w,f-.045)]
    o=H.loft([(t,s(f,b,w)) for t,f,b,w in TAY]);a,ph=(-.485,-.8745),(.8745,-.485)
    o.data.transform(Matrix(((a[0],0,ph[0],.675),(0,1,0,0),(a[1],0,ph[1],-.515),(0,0,0,1))));return o
def h_cum_co():
    vo=H.dun(VO,-.2,.2,'y',.018)
    vo=H.gop(vo,h_tay_cam(),H.dun(VONG,-.062,.062,'y',.016),H.dun([(1.6,DAY-.03),(1.795,DAY-.03),(1.795,-.42),(1.75,-.5),(1.6,-.5)],-.1,.1,'y'),
             *hai(lambda q:H.tien([(.08,.036),(.185,.036),(.195,.026)],(1.695,0,-.31),'y',8,dau=q)))
    return oc_lo(vo,1.72,.2,-.46,.042)
def h_lay(): return H.dun([(1.60,-.44),(1.785,-.44),(1.765,-.5),(1.70,-.6),(1.65,-.69),(1.615,-.718),(1.575,-.71),(1.59,-.64),(1.61,-.56)],-.075,.075,'y',.014)
def h_lay_chon(): return hai(lambda q:H.dun(CAN,q*.199,q*.238,'y',.012))                       # lẫy chọn chế độ, hai hông như ảnh mẫu, xoay quanh giữa thùy trước (TRUC_LAY)
def h_co(): return H.dun(CO_,-.045,.045,'y',.014)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Thước ngắm trống liền đế, không gập; chỉ đế ray đổi theo kính."""
    bo('than_tren');dua((h_than_tren(),'R_thep'))
    if 'kinh' in co or not co:                                                                          # ảnh mẫu không có ray: đế kẹp hai vấu chỉ có khi lắp kính (và ở thân trần, để kiem_khop.py kiểm mặt khớp)
        bo('de_ray');dua((h_de_ray(),'R_thep'));khop.ray(1.03,1.69,ZR,'R_thep')
    bo('nong');dua((h_nong(),'R_thep'));khop.co_nong(4.9,LOP,'R_thep')
    bo('khoa_nong');dua((h_khoa_nong(),'R_bang'))
    bo('tay_lay_dan');dua((h_tay(),'R_nhua'))
    bo('cum_co');dua((h_cum_co(),'R_nhua'))
    bo('lay_bang');dua((h_lay(),'R_thep'))
    bo('lay_chon');dua(*[(o,'R_nhua') for o in h_lay_chon()])
    bo('co');dua((h_co(),'R_nhua'))

# ================= bản nhẹ: báng, một mặt nối chung =================
def nua_dau(s,zt,zb): return [(.09*s,zt),(.155*s,zt-.04),(.192*s,zt-.13),(.2*s,.185),(.272*s,.125),(.285*s,.07),(.285*s,-.05),(.235*s,zb)]
def dau_bang(cao=.385,sau=((-.09,.86,.32,-.1),(-.055,.97,.37,DAY))):
    """Đầu báng chung của ba báng và nắp đuôi: theo dáng số 8 của thân thép, tai dưới ôm sau cụm cò, chốt cắm vào mặt sau thân."""
    o=H.loft([(x,doi_xung(nua_dau(s,zt,zb))) for x,s,zt,zb in sau]+[(XS+.0015,doi_xung(nua_dau(1,cao,DAY)))])
    (ks,kr),kz=(KHOP_DOC['bang']['sau'],KHOP_DOC['bang']['rong']),ZB
    o=H.gop(o,H.dun([(-.075,DAY+.05),(XS+.0015,DAY+.05),(XS+.0015,-.365),(.31,-.325),(.22,-.305),(-.05,-.305),(-.072,-.28)],-.185,.185,'y',.018))
    t=lambda s_,zt,zb:doi_xung([(.06*s_,zt),(.12*s_,zt-.04),(.155*s_,zt-.12),(.165*s_,.17),(.235*s_,.115),(.245*s_,.07),(.245*s_,-.04),(.2*s_,zb)])
    o=H.tru(o,H.loft([(XS-.1,t(.94,cao-.04,-.075)),(XS+.1,t(1.,cao-.03,-.085))]),H.hop(XS-.09,XS+.1,-.15,.15,-.31,-.115))                         # miệng rỗng như ảnh mẫu, vành tì vào mặt sau thân
    return H.gop(oc_lo(o,.14,.185,-.19,.052),H.hop(XS-.13,XS+ks-khop.LAN,-kr[1],kr[1],kz-kr[0],kz+kr[0]))
def h_nap():
    o=H.gop(dau_bang(.392,((-.09,.78,.3,-.08),(-.045,.95,.375,DAY))),H.tien([(-.05,.045),(-.2,.045),(-.215,.034)],(0,-.12,.045),n=8),H.dun(nep([(-.05,.19),(-.13,.165),(-.165,.06),(-.15,-.07),(-.05,-.1)],.03),-.225,-.19,'y'))
    return [(o,'R_thep')]
def h_rut():
    o=dau_bang(.385,((-.2,.8,.25,.03),(-.1,.93,.3,-.03),(-.02,1.,.385,-.08)))
    o=H.tru(o,*hai(lambda q:H.dun([(.06,.2),(.27,.2),(.3,.27),(.1,.29)],q*.165,q*.4,'y')))                                                       # hốc khóa trên đầu báng
    o=H.gop(o,*hai(lambda q:H.dun([(-.12,DAY+.06),(-.02,DAY+.06),(-.02,-.24),(-.075,-.27),(-.14,-.22)],q*.09,q*.17,'y',.01)))                      # tai khóa dưới
    m=lambda a,b,w,c:[(a,-w+c*.6),(a+c*.6,-w),(b-c,-w),(b,-w+c),(b,w-c),(b-c,w),(a+c*.6,w),(a,w-c*.6)]
    kh=H.loft([(-.745,m(-2.05,-1.95,.085,.03)),(-.67,m(-2.09,-1.905,.125,.04)),(-.25,m(-2.09,-1.86,.14,.05)),(-.06,m(-2.09,-1.81,.165,.06)),(.06,m(-2.09,-1.735,.21,.07)),(.315,m(-2.09,-1.735,.21,.07)),(.385,m(-2.07,-1.775,.155,.05))],'z')   # đế báng: đầu to vát, thuôn xuống
    kh=H.tru(kh,H.hop(-1.86,-1.6,-.1,.1,.075,.245),*[H.hop(-2.3,-2.058,-.3,.3,.29-i*.076,.255-i*.076) for i in range(13)])                           # gân nhám đúc ở mặt tì vai
    th=[]
    for q in(-1,1):
        c=H.cham([(q*.15-.034,.115),(q*.15+.034,.115),(q*.15+.034,.205),(q*.15-.034,.205)],.02)
        th.append(H.tru(H.dun(c,-1.8,-.1,'x'),H.hop(-1.71,-.3,q*.172,q*.3,.146,.174)))
        th.append(H.dun(H.cham([(q*.15-.055,.09),(q*.15+.055,.09),(q*.15+.055,.23),(q*.15-.055,.23)],.03),-.33,-.12,'x',.012))
    return [(H.gop(o,kh,*th[1::2]),'R_nhua'),(H.gop(th[0]),'R_thep'),(H.gop(th[2]),'R_thep')]
def h_co_dinh():
    s=lambda w,zt,zb,k=.45:doi_xung([(w*k,zt),(w*.86,zt-.045),(w,zt-.13),(w*1.0,(zt+zb)/2),(w*.97,zb+.09),(w*.55,zb)])
    o=H.loft([(-2.07,s(.17,.05,-.87)),(-2.055,s(.19,.07,-.9)),(-1.985,s(.19,.07,-.893)),(-1.98,s(.18,.06,-.88)),(-1.97,s(.18,.06,-.88)),(-1.965,s(.19,.07,-.89)),
              (-1.45,s(.188,.065,-.76)),(-.98,s(.175,.06,-.555)),(-.72,s(.165,.07,-.44)),(-.5,s(.165,.115,-.39)),(-.3,s(.185,.21,-.35)),(-.1,s(.2,.32,-.335)),(.12,s(.18,.37,-.33))])
    o=H.gop(o,dau_bang(.385,((-.34,.45,.2,-.02),(-.12,.88,.33,-.1),(-.0,1.,.385,DAY))))
    for x,z in((-1.62,-.36),(-1.13,-.28)):
        for q in(-1,1): o=H.tru(H.gop(o,H.tien([(.12,.062),(.192,.062),(.2,.052)],(x,0,z),'y',8,dau=q)),H.tien([(.17,.034),(.3,.034)],(x,0,z),'y',8,dau=q))
    return [(o,'R_nhua')]
def h_gap():
    """Báng khung gập: khối bản lề, khung hai cửa sổ, tai xỏ dây, đế sau."""
    ngoai=[(.0,.26),(-.14,.2),(-.3,.09),(-.45,.05),(-1.93,.05),(-2.0,.0),(-2.0,-.87),(-1.95,-.93),(-1.84,-.93),(-.62,-.43),(-.42,-.36),(.0,-.33)]
    o=H.dun(ngoai,-.12,.12,'y',.035)
    o=H.tru(o,H.dun(H.cham([(-1.88,-.06),(-1.36,-.06),(-1.36,-.6),(-1.88,-.8)],{0:.04,1:.09,2:.09,3:.04}),-1,1,'y'),H.dun(H.cham([(-1.23,-.06),(-.72,-.06),(-.66,-.16),(-.7,-.34),(-1.23,-.545)],.05),-1,1,'y'),
            *hai(lambda q:H.dun(H.cham([(-.62,-.06),(-.17,-.06),(-.17,-.28),(-.56,-.28)],.03),q*.075,q*.3,'y')))
    for P,c in((((-1.9,-.04),(-1.74,-.04),(-1.77,-.17),(-1.9,-.21)),(-1.83,-.115)),(((-1.9,-.62),(-1.76,-.66),(-1.72,-.78),(-1.9,-.84)),(-1.825,-.725))):
        o=H.gop(o,H.tru(H.dun(P,-.045,.045,'y'),H.tien([(-.2,.028),(.2,.028)],(c[0],0,c[1]),'y',8)))                                            # tai bắt vít ở hai góc cửa sổ sau
    tai=H.tru(H.tien([(-.05,.085),(.05,.085)],(-.55,0,-.44),'y',10),H.tien([(-.2,.036),(.2,.036)],(-.55,0,-.44),'y',8));o=H.gop(o,tai)
    o=H.tru(o,H.tien([(-.3,.03),(.3,.03)],(-.55,0,-.17),'y',8))
    o=H.gop(o,H.dun([(-1.975,.055),(-2.05,.04),(-2.08,-.02),(-2.06,-.45),(-2.08,-.88),(-2.05,-.945),(-1.975,-.935)],-.128,.128,'y',.03))
    kh=H.giao(H.dun(H.cham([(.02,.385),(XS+.0015,.385),(XS+.0015,-.365),(.02,-.335)],{0:.05,3:.04}),-.21,.21,'y',.03),H.dun(H.cham([(-.21,.385),(.21,.385),(.21,-.37),(-.21,-.37)],.07),-1,1,'x'))
    kh=H.tru(kh,*[H.hop(XS-.06,XS+.1,-.045,.045,z-.04,z+.04) for z in(.29,-.24)])
    kh=H.tru(kh,H.hop(.06,.16,-.4,-.13,-.16,.2))                                                                                                 # khe giữa hai mắt bản lề
    bl=lambda a,b:H.tien([(a,.058),(a+.012,.068),(b-.012,.068),(b,.058)],(.02,-.2,0),'z',10)
    (ks,kr),kz=(KHOP_DOC['bang']['sau'],KHOP_DOC['bang']['rong']),ZB
    kh=H.gop(kh,bl(-.35,-.17),bl(-.16,.2),bl(.21,.37),H.hop(XS-.05,XS+ks-khop.LAN,-kr[1],kr[1],kz-kr[0],kz+kr[0])  )
    kh=oc_lo(kh,.25,.21,-.2,.046)
    return [(H.gop(o,kh),'R_nhua')]

# ================= bản nhẹ: ốp trước =================
def long_op(o,w=.13):
    """Khoét lòng ốp: lỗ ôm nòng và máng hở lên trên cho ống lên đạn."""
    return H.tru(o,H.tien([(X1-.1,.122),(X2+.1,.122)],n=12),H.hop(X1-.1,X2+.1,-.088,.088,0,.3),H.hop(X1-.1,X2+.1,-w,w,.122,1.))
def h_op_rong():
    s=lambda w,zt,zb,k=.6:doi_xung([(w-.055,zt),(w-.01,zt),(w,zt-.03),(w,zb+.115),(w*k,zb+.012),(w*.3,zb)])
    x0=X1-khop.LAN;o=H.loft([(x0,s(.225,.19,-.235)),(X1+.03,s(.243,.205,-.255)),(X1+.33,s(.247,.21,-.25)),(X2-.36,s(.24,.215,-.205)),(X2-.3,s(.236,.215,-.2)),(X2-.2,s(.196,.215,-.178)),(X2-.03,s(.196,.21,-.172)),(X2,s(.186,.2,-.162))])
    o=long_op(o)
    return [(oc_lo(o,X2-.105,.196,.03,.044),'R_nhua')]
def h_op_gan():
    v=lambda r:H.vtron(r,12,0,-.008);x0=X1-khop.LAN;tr=[(x0,v(.182)),(X1+.07,v(.187)),(X1+.075,v(.198))];n=8;b=(X2-X1-.29)/n
    for i in range(n): x=X1+.075+i*b;tr+=[(x+.01,v(.209)),(x+b-.024,v(.209)),(x+b-.014,v(.198)),(x+b,v(.198))]
    tr+=[(X2-.19,v(.212)),(X2-.1,v(.212)),(X2-.095,v(.186)),(X2,v(.18))];o=H.loft(tr)
    o=long_op(H.tru(o,H.hop(X1-.1,X2+.1,-1,1,.16,1.)))
    for q in(-1,1): o=H.tru(o,*[H.dun(H.cham([(x-.02,-.075),(x+.02,-.075),(x+.02,.075),(x-.02,.075)],.012),q*.165,q*.3,'y') for x in(X2-.18,X2-.115)])      # khe luồn dây đeo
    return [(o,'R_nhua')]
X3=4.272         # đầu trước ốp ray: trùm qua vòng kẹp sau của đầu ruồi, dừng sát vòng kẹp trước
def h_op_ray():
    """Ốp ray thon dài: ống tám cạnh ôm sát nòng và ống lên đạn, bốn dải ray thấp, lỗ tản nhiệt trên dải ray hông."""
    ng=doi_xung([(.09,.405),(.15,.34),(.168,.3),(.168,-.1),(.15,-.137),(.09,-.17)]);tr_=doi_xung([(.072,.379),(.124,.322),(.14,.288),(.14,-.09),(.08,-.144)])
    o=H.loft([(X1-khop.LAN,ng),(X3,ng)]);a,c=X1+.04,X3-.03
    o=H.gop(o,H.hop(a,c,-.075,.075,-.188,-.15),H.hop(a,c,-.188,.188,-.075,.1),H.hop(a,c,-.075,.075,.39,.42))
    n=9;b=(X3-X1-.23)/n;R=[]
    for i in range(n):
        x=X1+.05+i*b;R+=[H.hop(x,x+b*.55,-.075,.075,-.214,-.18),H.hop(x,x+b*.55,-.075,.075,.41,.445),H.hop(x,x+b*.55,-.214,.214,-.066,.091)]
    o=H.gop(o,*R,H.dun([(-.212,-.07),(.212,-.07),(.212,.095),(-.212,.095)],X3-.175,X3-.035,'x'))
    o=H.tru(o,H.loft([(X1-.1,tr_),(X3+.1,tr_)]),H.hop(TAY_X-TAY_LUI-.18,TAY_X+.19,-.02,.3,.27,.8),*[H.dun([(x,.2),(x+.03,.232),(x+.15,.232),(x+.18,.2),(x+.15,.168),(x+.03,.168)],-.5,.5,'y') for x in(X1+.08+i*.27 for i in range(5))],
            *hai(lambda q:H.tien([(.18,.028),(.4,.028)],(X3-.105,0,.012),'y',6,dau=q)))
    return [(o,'R_thep')]

# ================= bản nhẹ: băng đạn, một ổ chung, gốc ở tâm miệng giếng =================
BD_TREN=.40      # đỉnh thân băng cao hơn miệng giếng bấy nhiêu; môi tiếp đạn tới .43, dưới đáy lòng giếng (.44)
BD_DAI=KHOP_DOC['dan']['rong'][0]+.002   # nửa chiều dài thân băng (dọc nòng): ép vào hai vách trước sau của giếng 0,2 mm
BD_DAY=.22       # dày băng
def duong_bang(uon,dai_,dz,n):
    """Tâm thân băng theo z: thẳng trong giếng, cong từ miệng giếng trở xuống."""
    R=[(0,BD_TREN+dz)]
    for i in range(n+1): t=i/n;R.append((uon*t*t,-t*(dai_-BD_TREN)+dz))
    return R
def h_bang(uon,dai_,y=0.,dz=0.,n=7):
    """Vỏ băng dập: mảng hông nổi, rãnh dọc, gân trước thụt vào, đáy cắt vuông góc với đường cong."""
    T=duong_bang(uon,dai_,dz,n) if uon else [(0,BD_TREN+dz),(0,BD_TREN-dai_+dz)];w=BD_DAY/2;doc=(T[-1][0]-T[-2][0])/(T[-2][1]-T[-1][1])
    def dai_p(a,b,ho=0.):
        """Dải chạy theo thân từ a tới b (dọc nòng), hụt đáy một đoạn ho."""
        L=list(T);k=ho/(L[-2][1]-L[-1][1]);L[-1]=(L[-1][0]+(L[-2][0]-L[-1][0])*k,L[-1][1]+ho)
        P=[(x+a,z) for x,z in L]+[(x+b,z) for x,z in L[::-1]];m=len(L);P[m-1]=(P[m-1][0]-(a+BD_DAI)*doc*doc,L[-1][1]+(a+BD_DAI)*doc);P[m]=(P[m][0]-(b+BD_DAI)*doc*doc,L[-1][1]+(b+BD_DAI)*doc);return P
    o=H.dun(dai_p(-BD_DAI,BD_DAI),y-w+.012,y+w-.012,'y',.014)
    o=H.gop(o,H.dun(dai_p(-BD_DAI,.048,.035),y-w,y+w,'y',.01))
    Pr=dai_p(.052,.082,.05);Pr[0]=(Pr[0][0],Pr[0][1]+.05);Pr[-1]=(Pr[-1][0],Pr[-1][1]+.05)
    o=H.tru(o,*hai(lambda q:H.dun(Pr,y+q*(w-.026),y+q*(w+.1),'y')))                                                                                # rãnh dọc hai hông
    zt=BD_TREN+dz
    o=H.tru(o,H.hop(-.128,.2,y-.068,y+.068,zt-.07,zt+.1),*hai(lambda q:H.dun([(-.115,zt+.1),(-.115,zt-.17),(-.065,zt-.17),(-.055,zt+.1)],y+q*(w-.016),y+q*(w+.1),'y')))      # miệng băng, khấc hông
    o=H.gop(o,*hai(lambda q:H.dun([(y+q*.066,zt-.02),(y+q*.088,zt-.02),(y+q*.088,zt+.014),(y+q*.05,zt+.03),(y+q*.036,zt+.02)],-.13,.03,'x')))        # môi tiếp đạn
    v=H.tien([(-.12,.046),(.05,.046),(.08,.038),(.12,.014)],(0,y,zt-.032),n=8 if n>3 else 6)
    return o,v
DAI_CONG,DAI_THANG,Y2,DZ2=1.82,1.66,.27,-(BD_TREN+.034)      # dài băng cong, băng thẳng; chỗ của băng thứ hai trong bộ kẹp đôi (đỉnh dưới miệng giếng)
def h_cong(): o,v=h_bang(.36,DAI_CONG);return [(o,'R_bang'),(v,'R_dong')]
def h_thang(): o,v=h_bang(0,DAI_THANG);return [(o,'R_bang'),(v,'R_dong')]
def h_doi():
    """Hai băng cong kẹp đôi: mỗi băng một ngàm trước, một ngàm sau có hai gân, giữa là khối siết có ốc."""
    a,va=h_bang(.36,DAI_CONG,n=3);b,vb=h_bang(.36,DAI_CONG,Y2,DZ2,3);w=BD_DAY/2;L=[];z1,z2=-.55,-1.0
    for y,dz in((0,0),(Y2,DZ2)):
        u=lambda z:.36*((dz-z)/(DAI_CONG-BD_TREN))**2
        ng=lambda a_,b_,za,zb:[(u(za)+a_,za),(u(za)+b_,za),(u(zb)+b_,zb),(u(zb)+a_,zb)]
        for lo_,hi_ in((.03,BD_DAI+.028),(-BD_DAI-.028,-.075)):
            L.append(H.dun(ng(lo_,hi_,z1,z2),y-w-.016,y+w+.016,'y'))
            L+=[H.dun(ng(lo_-.012 if lo_>0 else lo_-.014,hi_+.014 if lo_>0 else hi_+.012,zc+.022,zc-.022),y-w-.03,y+w+.03,'y') for zc in(z1-.06,z2+.06)]
    zm=(z1+z2)/2;um=.36*(-zm/(DAI_CONG-BD_TREN))**2
    kx=H.hop(um+.0,um+BD_DAI+.05,w-.03,Y2-w+.03,zm-.085,zm+.085,.01);kx=H.gop(kx,H.tien([(BD_DAI+.02,.045),(BD_DAI+.064,.045),(BD_DAI+.072,.034)],(um,Y2/2,zm),n=8))
    k=H.gop(*L[:3]);k=H.gop(k,kx,*L[3:])
    return [(a,'R_bang'),(b,'R_bang'),(k,'R_nhua'),(va,'R_dong'),(vb,'R_dong')]
def h_trong():
    """Băng trống đôi: tháp tiếp đạn, cổ ôm, hai trống nằm hai bên (trục song song nòng), khóa giữa."""
    o,v=h_bang(0,1.0);w=BD_DAY/2;zc,r,yc=-.47,.32,.385;L=[]
    tr=[(-.1,r-.05),(-.055,r),(.015,r),(.022,r-.018),(.04,r-.018),(.047,r),(.27,r),(.35,r-.055)]
    for q in(-1,1):
        t=H.tien(tr,(0,q*yc,zc),n=14);t=H.tru(t,H.tien([(.325,.185),(.4,.2)],(0,q*yc,zc),n=14));L+=[t,H.tien([(.3,.06),(.35,.06),(.362,.05)],(0,q*yc,zc),n=8)]
    co=H.dun([(-w-.028,-.2),(w+.028,-.2),(w+.028,-.72),(-w-.028,-.72)],-BD_DAI-.03,BD_DAI+.035,'x',.012)
    day=H.dun([(-.33,-.63),(-.2,-.5),(.2,-.5),(.33,-.63),(.26,-.755),(-.26,-.755)],-.06,.3,'x',.012)
    khoa=H.gop(H.hop(.05,.362,-.075,.075,-.775,-.45,.012),H.tien([(.3,.038),(.372,.038),(.38,.028)],(0,0,-.64),n=8))
    return [(H.gop(o,co,*L,day,khoa),'R_bang'),(v,'R_dong')]
# ================= bản nhẹ: đầu nòng riêng, trùm cổ nòng chuẩn =================
def h_che_ren():
    r=khop.CO_NONG[LOP][0]
    return [(H.tru(H.tien([(-.112,r+.012),(-.104,r+.024),(.012,r+.024),(.028,r+.01)],n=12),H.tien([(-.2,r-khop.LAN),(.002,r-khop.LAN),(.004,r*.6),(.02,r*.66),(.1,r*.8)],n=12)),'R_thep')]
def h_ba_chau():
    """Chụp lửa ba chấu: ống trùm cổ nòng, hai gờ vòng, ba chấu xẻ dọc vát đầu."""
    r,L=khop.CO_NONG[LOP]
    o=H.tien([(-L+.004,r+.028),(-L+.016,r+.038),(.03,r+.038),(.04,r+.022),(.06,r+.022),(.07,r+.046),(.105,r+.046),(.115,r+.022),(.135,r+.022),(.145,r+.044),(.175,r+.044),(.195,r+.034),(.58,r+.03)],n=12)
    o=H.tru(o,H.tien([(-.3,r-khop.LAN),(.003,r-khop.LAN),(.003,.05),(.14,.05),(.2,r-.012),(.7,r-.008)],n=12))
    for i in range(3): o=H.tru(o,quay(H.dun(H.cham([(.225,-.036),(.8,-.036),(.8,.036),(.225,.036)],.03,(0,3)),0,.4,'z'),i*120+60,'X',(0,0,0)))
    for i in range(3): o=H.tru(o,quay(H.dun([(.51,.2),(.7,.2),(.7,.0),(.60,.0)],-.085,.085,'y'),i*120,'X',(0,0,0)))
    return [(o,'R_thep')]

HINH=dict(bang=dict(nap=h_nap,rut=h_rut,co_dinh=h_co_dinh,gap=h_gap),op=dict(rong=h_op_rong,gan=h_op_gan,ray=h_op_ray),
          dan=dict(cong=h_cong,thang=h_thang,doi=h_doi,trong=h_trong),dau=dict(che_ren=h_che_ren,ba_chau=h_ba_chau))
GOC=dict(bang=DIEM['Mount_Stock'],op=DIEM['Mount_Handguard'][0],dan=(0,0,0),dau=(0,0,0))      # báng và ốp viết theo tọa độ súng, dời về gốc sau khi dựng
def _mon(c,f):
    def g(): dua(*f(),k=1 if c=='dau' else TI_LE);ve_goc(GOC[c])                             # món đầu nòng dựng theo cổ nòng chuẩn nên không nhân
    return g
PK={c:{l:_mon(c,f) for l,f in ms.items()} for c,ms in HINH.items()}
# ================= bản nét: lấy khối của bản nhẹ, bo mép thật rồi khắc thêm chi tiết mảnh. Chỉ để in, không vào game =================
def min_(o,b=.005):
    """Khối của bản nhẹ -> trường khoảng cách có mép bo cỡ b, để khắc rãnh, lỗ, vạch bằng các hình của khoi_net. Xóa khối o."""
    import numpy as np
    from mathutils.bvhtree import BVHTree
    from scipy.ndimage import gaussian_filter,zoom
    H.don(o);me=o.data;V=[v.co.copy() for v in me.vertices];T=BVHTree.FromPolygons(V,[list(p.vertices) for p in me.polygons]);P=np.array([tuple(v) for v in V]);bpy.data.objects.remove(o)
    lo,hi=P.min(0)-6*b,P.max(0)+6*b;n=((np.ceil((hi-lo)/b)).astype(int)//4+1)*4+1;ax=[lo[i]+b*np.arange(n[i]) for i in range(3)]
    tho=np.array([[[T.find_nearest((x,y,z))[3] for z in ax[2][::4]] for y in ax[1][::4]] for x in ax[0][::4]],np.float32)
    D=tho
    for k in range(3):                                                                      # nội suy thưa -> dày, rồi tính đúng ở dải sát mặt
        i=np.arange(n[k]);a=np.minimum(i//4,D.shape[k]-2);w=((i-a*4)/4).astype(np.float32).reshape([-1 if q==k else 1 for q in range(3)]);D=np.take(D,a,k)*(1-w)+np.take(D,a+1,k)*w
    for i,j,k in np.argwhere(D<.03): D[i,j,k]=T.find_nearest((ax[0][i],ax[1][j],ax[2][k]))[3]
    d=Vector((1,0,0))
    for j,y in enumerate(ax[1]):                                                             # trong hay ngoài: đếm số lần tia dọc nòng cắt mặt
        for k,z in enumerate(ax[2]):
            x=lo[0]-1;c=[]
            while True:
                h=T.ray_cast(Vector((x,y+1.3e-5,z+1.7e-5)),d)
                if h[0] is None: break
                c.append(h[0].x);x=h[0].x+1e-5
            for u,v in zip(c[::2],c[1::2]): i=(ax[0]>u)&(ax[0]<v);D[i,j,k]*=-1
    D=gaussian_filter(D,1.).astype(np.float32)
    def f(*X):
        R=D
        for k in range(3):
            t=((X[k].ravel()-lo[k])/b).clip(0,n[k]-1.001);a=t.astype(int);w=(t-a).astype(np.float32).reshape([-1 if q==k else 1 for q in range(3)]);R=np.take(R,a,k)*(1-w)+np.take(R,a+1,k)*w
        return R
    return X.S(f,P.min(0),P.max(0))
def khac(s,vung):
    """Khe mảnh, lỗ nhỏ: lớp tối bám mặt khối s trong vùng `vung` (khoét thật thì mép mòn lấp mất khe). Trả về s để nối tiếp."""
    from phu_kien_net import vet
    X.M('vet','D',vet(s,vung),.0022,1500);return s
def ranh(s,P,a,b): return khac(s,X.dun(P,a,b,'y',.0005))
def hai_ben(s,P,y):
    """Khắc hình P (x, z) lên cả hai hông, mặt hông ở |y|."""
    for q in(-1,1): khac(s,X.dun(P,q*(y-.03),q*(y+.03),'y',.0005))
    return s
def lo_luc(s,x,z,y,r): return hai_ben(s,X.luc(x,z,r,15),y)
def vien(P,day): p=X.pg(P,.012);return p.difference(p.buffer(-day))                         # đường viền mảnh của một hình
def vach(x1,x2,z1,z2): return X.chu_nhat(x1,x2,z1,z2)
def vong_ranh(s,x,tam,r,rong=.006): return khac(s,X.tien([(x,r+.03),(x+rong,r+.03)],tam,trong=[(x-.01,r-.03),(x+rong+.01,r-.03)],bo=0))
def khia_doc(s,x1,x2,z0,r,goc,rong=.0055):
    """Khía dọc trên mặt ống song song nòng, tại các góc `goc` (độ, 0 = đỉnh, dương = sang phải súng)."""
    import numpy as np
    for g in goc:
        a=math.radians(g);c,n=math.cos(a),math.sin(a);y0,z1=-r*n,z0+r*c
        khac(s,X.S(lambda x,y,z,c=c,n=n:np.maximum(np.maximum(np.abs(y*c+(z-X.F(z0))*n)-X.F(rong/2),np.abs(x-X.F((x1+x2)/2))-X.F((x2-x1)/2)),X.F(r*.5)-((z-X.F(z0))*c-y*n)),[x1,y0-.02,z1-.02],[x2,y0+.02,z1+.02]))
    return s
def n_than_tren(s):
    khia_doc(s,3.03,3.8,.25,.094,(60,75,90,105,120,-80,-100,-120))
    for x,z0,r in((2.94,.247,.112),(4.06,.25,.083)): vong_ranh(s,x,(0,0,z0),r)
    ranh(s,vach(2.62,2.626,.17,.5),-.2,.2)
    hai_ben(s,vien([(1.27,.035),(1.27,.095),(1.54,.095),(1.54,.035)],.0065),.25)                              # ô dập ở múi dưới
    for x in(1.32,1.485): hai_ben(s,X.tron(x,.065,.013).difference(X.tron(x,.065,.006)),.25)
    hai_ben(s,vien([(2.17,.05),(2.25,.05),(2.21,-.015)],.007),.248);hai_ben(s,X.tron(2.5,.05,.02).difference(X.tron(2.5,.05,.012)),.238)   # dấu tam giác dập, ốc mũi thân
    c=X.pg(CUA,.02);ranh(s,c.buffer(.026).difference(c.buffer(.0195)),-.3,-.13)                              # nét viền quanh cửa thoát vỏ
    hai_ben(s,vach(.43,.64,.395,.401),.13);lo_luc(s,.462,.455,.15,.018);lo_luc(s,4.185,.135,.094,.016);lo_luc(s,4.355,.13,.094,.016)
    hai_ben(s,X.tron(2.06,-.41,.014),.156);ranh(s,vach(.40,.66,.345,.35),-.2,.2);hai_ben(s,X.tron(.44,.02,.016),.268)
    X.M('than_tren','R_thep',s,.0045,60000)
def n_cum_co(s):
    hai_ben(s,vach(1.50,1.5045,-.53,-.13),.2);hai_ben(s,X.xoay2(vach(1.695-.024,1.695+.024,-.314,-.306),40,(1.695,-.31)),.195)
    X.M('vo','R_nhua',s,.0045,40000)
def _net_lay_chon():
    for o in h_lay_chon(): X.M('lay','R_nhua',min_(o,.0035),.0035,3000)
    for q in(-1,1): X.M('vach','V',X.dun(X.xoay2(vach(.925,1.005,-.352,-.340),-55,(.965,-.346)),q*.232,q*.2395,'y',.0005),.0015,100)       # vạch chỉ chế độ trên lẫy
def n_nap(L):
    s=L[0];X.M('nap','R_thep',s,.004,24000)
def n_rut(L):
    s=L[0]
    X.M('nhua','R_nhua',s,.005,40000)
    for t in L[1:]: X.M('thanh','R_thep',t,.004,6000)
def n_co_dinh(L):
    s=L[0]
    for i in range(9): s=X.cat(s,X.hop(-2.12,-2.062,-.15,.15,-.05-i*.095,-.02-i*.095,.004),.004)               # khía đế báng
    X.M('bang','R_nhua',s,.005,40000)
def n_gap(L):
    s=L[0];hai_ben(s,vach(-1.9,-.62,-.012,-.006),.12)
    for i in range(9): s=X.cat(s,X.hop(-2.12,-2.066,-.12,.12,-.08-i*.095,-.05-i*.095,.004),.004)
    X.M('bang','R_nhua',s,.005,40000)
def n_op_rong(L): X.M('op','R_nhua',hai_ben(L[0],vach(X1+.09,X1+.096,-.3,.3),.246),.004,30000)
def n_op_gan(L): X.M('op','R_nhua',L[0],.0035,50000)
def n_op_ray(L):
    s=hai_ben(L[0],vach(X1+.02,X3-.02,.128,.1325),.168);X.M('op','R_thep',s,.0035,60000)
def _khac_bang(s,uon,dai_,y=0.,dz=0.):
    """Chi tiết dập của một băng đạn: ô lõm mặt trước, khe đáy, đường gấp mép vỏ."""
    zt=BD_TREN+dz;khac(s,X.dun(vien([(y-.05,zt-.08),(y+.05,zt-.08),(y+.05,zt-.34),(y-.05,zt-.34)],.007),.12,.2,'x',.0005))
    u=lambda z:uon*((dz-z)/(dai_-BD_TREN))**2 if z<dz else 0
    z=dz-(dai_-BD_TREN)+.2;return khac(s,X.dun(X.pg(X.chu_nhat(y-.045,y+.045,z-.011,z+.011),.006),u(z)+BD_DAI-.05,u(z)+BD_DAI+.05,'x',.0005))
def n_cong(L): X.M('bang','R_bang',_khac_bang(L[0],.36,DAI_CONG),.004,30000);X.M('dan','R_dong',L[1],.003,2000)
def n_thang(L): X.M('bang','R_bang',_khac_bang(L[0],0,DAI_THANG),.004,24000);X.M('dan','R_dong',L[1],.003,2000)
def n_doi(L):
    X.M('bang','R_bang',_khac_bang(L[0],.36,DAI_CONG),.0045,24000);X.M('bang2','R_bang',_khac_bang(L[1],.36,DAI_CONG,Y2,DZ2),.0045,24000);X.M('kep','R_nhua',L[2],.004,14000)
    for v in L[3:]: X.M('dan','R_dong',v,.003,2000)
def n_trong(L):
    s=L[0]
    for q in(-1,1):
        for r in(.15,): khac(s,X.tien([(.29,r+.004),(.4,r+.004)],(0,q*.385,-.47),trong=[(.2,r-.003),(.5,r-.003)],bo=0))
        khac(s,X.dun(X.luc(q*.385,-.47,.024),.33,.4,'x',.0005))
    khac(s,X.dun(X.luc(0,-.64,.018),.35,.4,'x',.0005));X.M('bang','R_bang',s,.0045,40000);X.M('dan','R_dong',L[1],.003,2000)
def n_che_ren(L):
    r=khop.CO_NONG[LOP][0]+.024;X.M('vong','R_thep',khia_doc(L[0],-.095,.005,0,r,range(0,360,15),.006),.0025,16000)
def n_ba_chau(L): X.M('chup','R_thep',vong_ranh(L[0],-.02,(0,0,0),khop.CO_NONG[LOP][0]+.038),.0028,20000)
def _net_than(h,n): return lambda: n(min_(h()))
def _net_mon(h,n):
    def g():
        L=[]
        for o,m in h(): L.append(min_(o,.0035 if max(o.dimensions)<.8 else .005))
        n(L)
    return g
def _net_ve_goc(g,P=(0,0,0),k=TI_LE):
    """Nhân y, z của bản nét với k rồi dời về gốc, giống dua và ve_goc của bản nhẹ."""
    import numpy as np
    nhan=lambda s:X.S(lambda x,y,z:s.f(x,y/X.F(k),z/X.F(k)),s.lo*[1,k,k],s.hi*[1,k,k])
    def h(): g();X.D[:]=[(t,m,nhan(s).doi(-P[0],-P[1],-P[2]),o,n) for t,m,s,o,n in X.D]
    return h
NET=dict(than_tren=_net_ve_goc(_net_than(h_than_tren,n_than_tren)),cum_co=_net_ve_goc(_net_than(h_cum_co,n_cum_co)),lay_chon=_net_ve_goc(_net_lay_chon))
NET.update({f'{c}_{l}':_net_ve_goc(_net_mon(f,globals()['n_'+(f'op_{l}' if c=='op' else l)]),GOC[c],1 if c=='dau' else TI_LE) for c,ms in HINH.items() for l,f in ms.items()})

TEN_MON=dict(bang_nap='Nắp đuôi (không báng)',bang_rut='Báng rút',bang_co_dinh='Báng cố định',bang_gap='Báng gập',op_rong='Ốp to bản',op_gan='Ốp gân tròn',op_ray='Ốp ray',
    dan_cong='Băng cong',dan_thang='Băng thẳng',dan_doi='Hai băng kẹp đôi',dan_trong='Trống đôi',dau_che_ren='Vòng che ren',dau_ba_chau='Chụp lửa ba chấu')
TEN_CAU_HINH=dict(mac_dinh='Mặc định',goc='Nắp đuôi, kính ống dài',gon='Gọn',dac_nhiem='Đặc nhiệm',ho_tro='Hỗ trợ')
CAU_HINH={'mac_dinh':[],
          'goc':['bang_nap','kinh_ong_dai'],
          'gon':['bang_gap','op_gan','dan_thang','dau_ba_chau','kinh_cham_do_ong'],
          'dac_nhiem':['bang_co_dinh','op_ray','dan_doi','dau_ba_chau','kinh_holo'],
          'ho_tro':['op_ray','dan_trong','kinh_lang_kinh']}
THAO=dict(cum_co=(0,0,-1.0),co=(0,0,-1.6),lay_chon=(-.5,0,-1.0),lay_bang=(.45,0,-1.15),khoa_nong=(-1.75,0,1.0),tay_lay_dan=(0,0,.8),nong=(1.6,0,0),de_ray=(0,0,.8),
          bang=(-1.2,0,0),op=(0,0,-1.4),dan=(.0,0,-2.1),dau=(1.5,0,0),kinh=(0,0,1.5))
MO=dict(khoa_nong=(-TAY_LUI,0,0),tay_lay_dan=(-TAY_LUI,0,0),dan=(0,0,-1.1))   # kéo tay lên đạn về sau kéo khóa nòng mở cửa thoát vỏ; băng rút thẳng xuống
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 33 độ, chúc 20 độ, gần như chiếu song song; góc xoay thừa 0,16 độ.
# Mốc a: tâm miệng nòng; b: điểm trên trục nòng ở mặt sau nắp đuôi.
ANH_MAU=dict(co=(1344,756),yaw=33,pitch=20,xa=100.0,nhin=(2.45,0,0),a=(4.9,0,0),b=(0,0,0),pa=(900,434),pb=(489,341.5),luoi=(-.2,5,-1.6,.9),
             den=((2.45,0,0),7.0),vung_than=(455,285,905,500))
# Chỗ của từng món trong ảnh mẫu (kiểu "so"): điểm neo trên món đã lắp và điểm ảnh tương ứng. Món đã chỉnh cỡ nên chỉ khớp chỗ, không khớp cỡ.
# Nắp đuôi nằm đúng chỗ trên thân như ảnh mẫu: neo là điểm trên tia nhìn qua điểm gắn báng, cách máy ảnh đúng xa, nên món không bị dời.
BAY={'bang_nap':((.9179,-.7962,.4580),(520.1,337.9)),
     'bang_rut':((.38,0,TI_LE*.37),(345,152)),'bang_co_dinh':((.38,0,TI_LE*.37),(285,255)),'bang_gap':((.38,0,TI_LE*.33),(250,378)),
     'op_rong':((X2,0,0),(1075,205)),'op_gan':((X2,0,0),(1035,270)),'op_ray':((X2,0,0),(1020,345)),
     'dan_cong':((1.815,0,-.08*TI_LE),(222,488)),'dan_thang':((1.815,0,-.08*TI_LE),(321,513)),'dan_doi':((1.815,0,-.08*TI_LE),(393,541)),'dan_trong':((1.815,0,-.08*TI_LE),(560,573)),
     'dau_ba_chau':((5.3,0,0),(1168,420)),'dau_giam_thanh':((6.85,0,0),(1290,385)),'dau_ham_giat':((5.7,0,0),(1125,483)),
     'kinh_cham_do_ong':((1.36,0,ZR),(475,178)),'kinh_holo':((1.36,0,ZR),(590,200)),'kinh_ong_ngan':((1.36,0,ZR),(740,228))}

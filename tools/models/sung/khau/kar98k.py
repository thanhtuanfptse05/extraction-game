"""Kar98k (tên làm việc; tên trong game đặt sau): súng trường khóa nòng Thế chiến 2, báng gỗ nguyên khối, nạp kẹp 5 viên từ trên xuống.
Lượt 2 (25/12/2026): dựng lại theo chuẩn khớp (khop.py, khung mục 7). Không vá bản lượt 1.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/15-kar98k.png (1344 x 756). Số đo đọc từ ảnh bằng máy ảnh ANH_MAU (kiểm bằng do/goc_may.py)
và so bóng dáng từng cột ảnh; không lấy từ mẫu gốc 1 (mau_khoa_nong.py). Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.

Nguồn số:
- Thân máy và nòng: phần BASE của ảnh. Cỡ theo nòng thật 600 mm (mặt trước vòng thân máy tới miệng nòng).
- Báng: ảnh vẽ cả ba báng nhỏ hơn thân khoảng 0,74 lần. Mỗi báng phóng ĐỀU một hệ số (1/0,74) cho vừa thân máy, không kéo riêng ốp trước.
  Kết quả: ốp trước ngắn như ảnh vẽ (kiểu báng săn), mũi báng ở x = 7,5, không tới chỗ đai trước của ảnh.
- Đai thép và que thông nòng đi theo báng gỗ và báng rằn ri (dựng ở mũi báng), không có ở báng nhựa.
- Ốp trên: ảnh vẽ dài hơn chỗ trống giữa thước ngắm và đai, nên cắt cho vừa chỗ đó (giữ mặt cắt của ảnh).
- Súng thật không có ray: đế ray chuẩn (khop.ray) bắt trên vòng thân máy và kéo tới trước thước ngắm, như đế kính lắp thêm ngoài đời.
- Bề dày ngang (trục Y) là số ước theo súng thật cùng loại; một ảnh ba phần tư không cho số đó.

Chuẩn khớp của khẩu này:
- Báng ôm cả thân máy và nòng, không nối ở mặt sau thân. Mount_Stock đặt ở đầu vít chân trước (mặt dưới tấm đáy trước, chỗ vít bắt
  báng vào thân máy từ dưới lên), hướng ra là xuống: thân máy hạ vào lòng máng của báng từ trên xuống. KHOP['bang'] là lòng máng đó.
- Mount_Mag ở miệng ổ hộp đạn trên tấm đáy. Món mặc định là nắp đáy (hộp đạn liền 5 viên nằm trong thân); hộp rời 10 viên cắm vào cùng ổ.
- Kẹp đạn 5 viên là món riêng ở rãnh dẫn kẹp của cầu sau (chỗ gắn thêm 'kep'). Chỗ này không có món mặc định: kẹp chỉ cắm vào lúc nạp.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang là số ước.
- Báng nhựa: ảnh có vòng cò nhựa liền báng; bản dựng dùng vòng cò thép của thân máy nên báng nhựa không có vòng cò riêng.
- Báng rằn ri: vật liệu loang hai màu, ảnh mẫu có ba bốn màu.
- Mặt nhám trên báng nhựa và vân khắc nhỏ không dựng.
- Khớp ôm: KHOP['bang'] khai cả lòng máng, nên kiem_khop không bắt được chỗ báng xuyên thân máy; phải soi ảnh ngang và ảnh trên
  ở lòng máng, cổ báng và mũi báng."""
from kit import *
import math
import khop
from mathutils import Matrix,Vector

TEN_KHAU='Kar98k: súng trường khóa nòng báng gỗ'
DAI=10.85
LOP='truong'
VAT_LIEU_RIENG={'R_go':dict(ten='Kar Walnut',kieu='go',mau='6E4430',mau2='7E5039'),
                'R_ran':dict(ten='Field Camo',kieu='nhua',mau='9C9178',mau2='5F5848'),
                'R_dau':dict(ten='Copper Jacket',kieu='thep',mau='A0603C')}

def a_day(x): return -.545+.041*(x-2.5)          # mặt trên tấm đáy (vòng cò, nắp đáy), dốc lên phía trước như ảnh
def b_day(x): return a_day(x)-.1                  # mặt dưới tấm đáy
X_O,X1_O,X2_O=4.09,3.62,4.56                       # giữa, đầu sau, đầu trước của miệng ổ hộp đạn trên tấm đáy
X_VIT=4.89                                        # vít chân trước: báng bắt vào thân máy ở đây
X_KEP,Z_KEP=3.74,.195                             # rãnh dẫn kẹp đạn ở mép trước cầu sau
# Ổ khớp riêng của khẩu. sau: món ăn sâu tối đa sau điểm gắn; rong: nửa cỡ lòng ổ (theo hướng lên của điểm gắn, theo chiều ngang)
KHOP=dict(dan=dict(sau=.31,rong=(.47,.115)),          # ổ hộp đạn: miệng ổ trên tấm đáy 0,94 x 0,23, sâu tới đáy thân máy
          bang=dict(sau=.84,rong=(4.9,.235)),         # lòng máng của báng: từ vít chân trước lên tới đỉnh ốp trên, dài từ cổ báng tới mũi báng
          kep=dict(sau=.055,rong=(.028,.08)))         # rãnh dẫn kẹp: khoét sâu 5 mm, rộng 5 x 16 mm; ổ khai rộng hơn 0,5 mm cho phần lấn
CHO_THEM=dict(kep='Mount_Clip')
DIEM={'Mount_Optic':(5.11,0,.285),
      'Mount_Muzzle':(10.85,0,0),
      'Mount_Mag':((X_O,0,b_day(X_O)),(.041,0,-1),(1,0,.041)),   # vuông góc tấm đáy (tấm dốc 2,3 độ); hướng lên vuông góc hướng ra
      'Mount_Stock':((X_VIT,0,b_day(X_VIT)),(0,0,-1)),       # đầu vít chân trước, hướng ra là xuống
      'Mount_Clip':(X_KEP,0,Z_KEP),
      'Grip':(2.35,0,-.45),'SupportHand':(6.3,0,-.3),'MuzzlePoint':(10.85,0,0),'EjectPoint':(4.2,-.13,.08),'AimPoint':(3.0,0,.31)}
LAP_DUOC=dict(kinh=['holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','giam_thanh','chup_lua','ham_giat'],dan=['lien','hop10'],bang=['go','nhua','ran_ri'],kep=['nam_vien'])
MAC_DINH=dict(dau='tron',dan='lien',bang='go')     # kẹp đạn không có món mặc định (xem đầu tệp)

# ---------------- thân súng ----------------
def than_sung(co):
    a,b=a_day,b_day
    bo('nong_hop')
    tien([(4.6,.2),(4.62,.21),(4.95,.21),(4.97,.2)],'S',8)                                              # vòng thân máy
    tien([(4.97,.195),(5.13,.17),(5.15,.155),(6.6,.155),(6.66,.122),(8.5,.115),(9.1,.1),(10.70,.09)],'S',8)   # nòng bậc
    khop.co_nong(10.85,LOP)
    tam([(4.62,-.12),(4.97,-.12),(4.97,-.2),(4.9,-.26),(4.66,-.3),(4.62,-.3)],.2,'S',0,.012)                    # vấu chịu giật dưới vòng thân máy
    than([(2.78,mc2(-.03,-.27,.07,(.12,-.07),(.12,-.23),.09)),(3.34,mc2(-.03,-.27,.07,(.12,-.07),(.12,-.23),.09))],'S')   # đuôi thân máy
    than([(3.32,mc2(.0,-.27,.1,(.16,-.02),(.16,-.21),.12)),(4.62,mc2(.0,-.27,.1,(.16,-.02),(.16,-.21),.12))],'S')         # thân dưới
    cau_sau=moi(tien,[(3.33,.175),(3.35,.188),(3.83,.188),(3.85,.175)],'S',8)                                              # cầu sau, có rãnh dẫn kẹp đạn
    khoet(cau_sau,moi(hop,X_KEP,Z_KEP,.05,.1,.16,'S',0,0))
    tam([(3.85,0),(3.85,.04),(3.95,.06),(4.25,.1),(4.62,.1),(4.62,0)],.03,'S',.14,.008)                                           # thành trái thấp: khóa nòng lộ rõ
    tam([(2.56,-.2),(2.62,-.155),(2.8,-.15),(2.8,-.25),(2.62,-.25)],.17,'S',0,.012)                                        # đuôi thân máy ăn vào cổ báng
    # đế ray chuẩn trên vòng thân máy, chân đế kéo tới trước thước ngắm
    tam([(4.62,.12),(4.62,.2),(5.6,.2),(5.6,.12),(5.2,.12)],.16,'S',0,.01)
    khop.ray(4.62,5.6,DIEM['Mount_Optic'][2],'S')
    # đầu ruồi: chân dốc phía sau, lá đứng sát cổ nòng
    tam([(10.36,.07),(10.47,.16),(10.54,.18),(10.7,.18),(10.7,.07)],.15,'S',0,.01)
    tam([(10.55,.17),(10.57,.3),(10.69,.3),(10.7,.17)],.06,'S',0,.008)
    # thước ngắm: khối chân, hai tai che ở sau, lá thước nằm dọc về trước; gập thấp khi có kính
    bo('thuoc_ngam');gap='kinh' in co
    tam([(5.62,.10),(5.62,.19),(5.66,.225),(6.56,.235),(6.62,.19),(6.62,.10)],.22,'S',0,.015)
    for q in(-1,1): tam([(5.74,.2),(5.74,.28),(5.78,.29),(5.95,.29),(5.95,.2)],.05,'S',q*.085,.008)                       # hai tai che
    if gap: tam([(5.8,.21),(5.8,.25),(6.52,.26),(6.52,.21)],.13,'S',0,.01)
    else:
        tam([(5.8,.21),(5.8,.265),(5.86,.275),(6.1,.265),(6.52,.255),(6.52,.21)],.13,'S',0,.01)
        hop(5.86,.27,.07,.05,.11,'S',0,.008)
    # vỏ ổ hộp đạn (liền thân), khoét ổ thật theo KHOP
    bo('hop_dan')
    hd=moi(tam,[(X1_O,-.26),(X2_O,-.26),(X2_O,a(X2_O)+.005),(X1_O,a(X1_O)+.005)],.27,'S',0,.012)
    rg=KHOP['dan']['rong'];khoet(hd,moi(tam,[(X_O-rg[0]+.03,b(X_O)-.05),(X_O+rg[0]-.03,b(X_O)-.05),(X_O+rg[0]-.03,-.27),(X_O-rg[0]+.03,-.27)],2*rg[1],'S',0,0))
    for q in(-1,1): hop(X_O,(-.26+a(X_O))/2,.025,-.32-a(X_O),.012,'S',q*.139,.004)                                    # gờ chia hai mảng hông
    bo('vong_co')
    tam([(2.56,a(2.56)-.02),(2.61,a(2.61)),(X1_O,a(X1_O)),(X1_O,b(X1_O)-.035),(3.36,b(3.36)-.035),(3.32,b(3.32)),(2.66,b(2.66)),(2.56,b(2.56)+.03)],.16,'S',0,.015)   # tấm sau
    tam([(X2_O,a(X2_O)),(4.88,a(4.88)),(4.93,a(4.93)-.03),(4.93,b(4.93)+.03),(4.88,b(4.88)),(X2_O,b(X2_O))],.16,'S',0,.015)   # tấm trước
    dai([(2.79,b(2.79)+.01),(2.8,-.77),(2.87,-.88),(3.0,-.95),(3.16,-.96),(3.28,-.9),(3.37,-.8),(3.42,b(3.42)+.01)],.07,.13,'S')   # vòng cò
    tru((2.69,0,a(2.69)),(2.69,0,-.2),.046,'S',6)                                                                          # vít sau
    hop(X_VIT-.02,(-.2+a(X_VIT))/2,.12,-.2-a(X_VIT),.1,'S',0,.008)                                                              # trụ trước, vít chân trước
    hop(3.34,(-.26+a(3.34))/2,.06,-.26-a(3.34),.08,'S',0,.006)                                                              # khối cơ cấu cò
    bo('co')
    dai([(3.05,a(3.05)),(3.03,-.72),(3.04,-.8),(3.1,-.87)],.042,.05,'S')
    # khóa nòng
    bo('khoa_nong')
    tien([(3.18,.11),(4.6,.11)],'S',8)
    tien([(2.86,.14),(2.88,.16),(3.3,.16),(3.33,.14)],'S',8,z=.03)
    tien([(2.73,.075),(2.75,.09),(2.86,.09)],'S',8);hop(2.8,.09,.08,.03,.05,'S',0,.004)
    tam([(2.88,.13),(2.88,.21),(2.92,.235),(2.99,.235),(3.02,.2),(3.02,.13)],.03,'S',0,.005)                               # cần an toàn
    for a_,b_,r1,r2 in(((3.21,-.06,.02),(3.23,-.2,.0),.048,.046),((3.23,-.2,.0),(3.24,-.29,-.17),.046,.043),((3.24,-.29,-.17),(3.22,-.32,-.34),.043,.04)):
        tru(a_,b_,r1,'S',6,r2);cau(b_,r2,'S',6,3)
    cau((3.22,-.325,-.4),.088,'S',8,5)                                                                                     # tay khóa nòng cong xuống, núm tròn

# ---------------- món riêng: dựng theo tọa độ súng rồi dời lưới về quanh điểm gắn (gốc món = điểm gắn) ----------------
TRUC_MON={'Mount_Stock':((0,0,-1),(1,0,0))}       # báng dựng theo trục súng, cùng hướng với điểm gắn: khop.dung() chỉ dời, không xoay
def _ve_goc(n0,ten):
    """Số đo của món ghi theo tọa độ súng (đọc thẳng từ ảnh); hàm này trừ điểm gắn `ten` vào lưới các khối vừa dựng (kể cả dao khoét),
    nên món nằm quanh gốc (0,0,0) = điểm gắn như chuẩn khớp đòi. Không đặt vị trí object, không xoay."""
    p=DIEM[ten];p=p[0] if isinstance(p[0],(tuple,list)) else p
    T=Matrix.Translation(-Vector(p))
    xong=set()
    for o in bo_nay()[n0:]:
        for q in [o]+[m.object for m in o.modifiers if m.type=='BOOLEAN' and m.object]:
            if q.name not in xong: q.data.transform(T);xong.add(q.name)
def sc(zt,zb,w,ct=.06,cb=.09,ft=.6,fb=.55): return mc2(zt,zb,w*ft,(w,zt-ct),(w,zb+cb),w*fb)
# Trạm báng (x, đỉnh, đáy, nửa dày), đọc từ ảnh rồi phóng đều 1/0,74; đáy dọc thân máy bám tấm đáy của thân.
GO=[(.10,-.29,-1.54,.22),(.41,-.24,-1.46,.225),(.82,-.20,-1.31,.225),(1.63,-.15,-.99,.19),(1.84,-.15,-.90,.17),
    (2.04,-.17,-.96,.165),(2.24,-.19,-.93,.165),(2.45,-.17,-.80,.18),(2.55,-.16,-.70,.19),(2.67,-.15,-.64,.2),(2.78,-.10,-.63,.205),
    (2.9,-.03,-.625,.21),(4.9,-.03,-.585,.205),(4.97,.06,-.565,.2),(6.2,.05,-.43,.18),(7.17,.04,-.34,.16),(7.5,.03,-.27,.15)]
NHUA=[(.10,-.21,-1.36,.22),(.2,-.18,-1.45,.23),(.51,-.17,-1.38,.225),(.92,-.15,-1.30,.22),(1.33,-.14,-1.11,.2),(1.73,-.14,-.97,.175),
      (1.94,-.14,-.94,.165),(2.14,-.15,-1.11,.165),(2.35,-.17,-1.13,.17),(2.55,-.16,-1.09,.18),(2.67,-.15,-.9,.19),(2.78,-.1,-.75,.2),
      (2.9,-.05,-.66,.205),(3.02,-.04,-.63,.21),(4.9,-.04,-.59,.21),(4.97,-.02,-.575,.2),(7.08,-.03,-.42,.19),(7.17,-.035,-.39,.185)]
def tram(B,**kw): return [(x,sc(zt,zb,w,**kw)) for x,zt,zb,w in B]
def _long(go,r,x2):
    """Khoét lòng máng: hõm thân máy, ổ hộp đạn và rãnh nòng (lắp vào thì thân máy lấp kín, tháo ra thấy lòng máng)."""
    khoet(go,moi(tam,[(2.74,-.34),(2.74,.3),(4.97,.3),(4.97,-.34)],.33,'G',0,0),moi(tam,[(3.47,-.8),(3.47,-.2),(4.65,-.2),(4.65,-.8)],.28,'G',0,0),
          moi(tru,(4.9,0,0),(x2,0,0),r,'G',8),moi(tam,[(2.5,-.155),(2.5,-.3),(2.8,-.3),(2.8,-.155)],.18,'G',0,0))
def _dai_truoc(m):
    """Đai thép hai vòng ôm mũi báng, ốp trên và nòng; ống que thông phía trước, que thông, khoen dây đeo."""
    s=[(.165*math.sin(2*math.pi*(i+.5)/10),-.01+.275*math.cos(2*math.pi*(i+.5)/10)) for i in range(10)]
    for xa,xb in((7.2,7.33),(7.37,7.5)): than([(xa,no(s,-.008)),(xa+.015,s),(xb-.015,s),(xb,no(s,-.008))],'S')
    than([(7.31,mc2(-.1,-.3,.07,(.14,-.12),(.14,-.26),.07)),(7.39,mc2(-.1,-.3,.07,(.14,-.12),(.14,-.26),.07))],'S')
    tien([(7.48,.062),(7.78,.062),(7.8,.045)],'S',8,z=-.19)
    oc(7.265,-.03,.165,.03)
    tien([(7.0,.022),(7.98,.022),(7.98,.034),(8.08,.034),(8.1,.025)],'S',6,z=-.19)                                          # que thông nòng
    dai([(7.38,-.29),(7.5,-.29),(7.5,-.4),(7.38,-.4)],.022,.03,'S',kin=True)
def _op_tren(m):
    C_=[(-.15,.03),(-.15,.13),(-.1,.215),(-.05,.25),(.05,.25),(.1,.215),(.15,.13),(.15,.03),(.12,.03),(.12,.11),(.07,.165),(-.07,.165),(-.12,.11),(-.12,.03)]
    than([(6.68,C_),(7.22,C_)],m)
    than([(6.68,no(C_[:8]+[(.12,.03),(-.12,.03)],.01)),(6.76,no(C_[:8]+[(.12,.03),(-.12,.03)],.01))],'S')
def bang_go(m):
    n0=len(bo_nay());T=tram(GO);go=moi(than,T,m);_long(go,.125,7.6)
    khoet(go,moi(hop,1.35,-.62,.09,.26,.6,m,0,0));hop(1.35,-.62,.08,.25,.38,'D',0,0)            # khe dây đeo xuyên báng
    for sy in(-1,1):
        tru((.9,sy*.2,-.68),(.9,sy*.237,-.68),.1,'S',10);tru((.9,sy*.23,-.68),(.9,sy*.242,-.68),.04,'D',8)   # đĩa thép ở má báng
    oc(4.66,-.3,.21,.035)                                                                        # chốt ngang
    s=T[0][1];than([(0,no(s,-.012)),(.02,no(s,.012)),(.1,no(s,.012))],'S')                       # đế báng thép
    _op_tren(m);_dai_truoc(m)
    _ve_goc(n0,'Mount_Stock')
def bang_nhua():
    n0=len(bo_nay());T=tram(NHUA,ct=.06,cb=.08,ft=.65,fb=.6);go=moi(than,T,'N');_long(go,.14,7.3)
    s=T[0][1];than([(0,no(s,.0)),(.02,no(s,.01)),(.1,no(s,.01))],'N')                             # đệm vai cao su
    tru((.95,0,-1.29),(.95,0,-1.34),.025,'S',6);dai([(.88,-1.34),(1.02,-1.34),(1.02,-1.44),(.88,-1.44)],.02,.03,'S',kin=True)
    tru((6.9,0,-.43),(6.9,0,-.48),.025,'S',6)                                                    # chân khoen dây đeo ở ốp trước
    _ve_goc(n0,'Mount_Stock')
def vien(x,z,y=0,n=6):
    tien([(x,.06),(x+.012,.06),(x+.016,.05),(x+.03,.06),(x+.5,.058),(x+.54,.044),(x+.57,.042)],'C',n,z,y)
    tien([(x+.57,.041),(x+.66,.039),(x+.74,.03),(x+.8,.013),(x+.82,.004)],'R_dau',n,z,y)
def dan_lien():
    """Nắp đáy của hộp đạn liền 5 viên: tấm lấp miệng ổ, lồi dưới tấm đáy 3,5 mm như ảnh."""
    n0=len(bo_nay())
    tam([(X1_O+.005,a_day(X1_O)+.004),(X2_O-.005,a_day(X2_O)+.004),(X2_O-.005,b_day(X2_O)-.035),(X1_O+.005,b_day(X1_O)-.035)],.155,'S',0,.012)
    _ve_goc(n0,'Mount_Mag')
def dan_hop10():
    """Hộp đạn rời 10 viên: phần trên cắm vào ổ hộp đạn liền, thòi dưới tấm đáy 45 mm."""
    n0=len(bo_nay());rg=KHOP['dan']['rong'];x1,x2=X_O-rg[0]+.035,X_O+rg[0]-.035;b=b_day
    h=moi(tam,[(x1,-.28),(x2,-.28),(x2,b(x2)-.45),(x1,b(x1)-.45)],2*rg[1]-.01,'S',0,.012)
    khoet(h,*[moi(hop,x,b(x)-.22,.03,.3,.03,'S',sy*(rg[1]-.005),0) for x in(X_O-.2,X_O,X_O+.2) for sy in(-1,1)])
    tam([(x1-.02,b(x1)-.45),(x2+.02,b(x2)-.45),(x2+.03,b(x2)-.52),(x1-.03,b(x1)-.52)],2*rg[1]+.02,'S',0,.015)            # đế hộp
    _ve_goc(n0,'Mount_Mag')
def kep_nam_vien():
    """Kẹp đạn 5 viên cắm vào rãnh dẫn kẹp; đạn nằm trên ổ hộp đạn, đầu đạn về trước."""
    n0=len(bo_nay())
    for i in range(5): vien(X_KEP+.02,.27+i*.125)
    hop(X_KEP,(Z_KEP-.054+.83)/2,.03,.83-Z_KEP+.054,.14,'S',0,.006)                       # sống kẹp lấn 0,4 mm vào đáy rãnh
    for sy in(-1,1): hop(X_KEP+.04,.52,.015,.62,.025,'S',sy*.058,0)
    _ve_goc(n0,'Mount_Clip')
def dau_tron():
    r=khop.CO_NONG[LOP][0];ong(-.1,0,r+.004,r-khop.LAN,'S',10)                                  # vòng che ren, trùm cổ nòng
PK=dict(bang=dict(go=lambda:bang_go('R_go'),ran_ri=lambda:bang_go('R_ran'),nhua=bang_nhua),
        dan=dict(lien=dan_lien,hop10=dan_hop10),kep=dict(nam_vien=kep_nam_vien),dau=dict(tron=dau_tron))
CAU_HINH={'mac_dinh':[],
          'tam_xa':['kinh_ong_dai'],
          'nhua':['bang_nhua','dan_hop10','kinh_ong_ngan','dau_ham_giat'],
          'ran_ri':['bang_ran_ri','dau_giam_thanh'],
          'nap_dan':['kep_nam_vien']}
KIEM_KHOP_CHO={(f'kinh_{k}','kep_nam_vien'):'kính dài che rãnh dẫn kẹp, ngoài đời cũng không nạp kẹp được dưới kính thấp; game cấm cặp này (nạp từng viên)'
               for k in('ong_ngan','ong_dai','lang_kinh','lang_tru','hai_nac')}
THAO={'bang':(0,0,-1.4),'khoa_nong':(-1.3,0,.6),'vong_co':(0,0,-.5),'co':(0,0,-.5),'hop_dan':(0,0,-.35),
      'dan':(0,0,-1.0),'kep':(0,0,.9),'kinh':(0,0,.8),'dau':(1.0,0,0)}       # khóa theo tên bộ phận, hoặc theo chỗ gắn của món
MO={'khoa_nong':dict(lui=-.95,xoay=-85),'dan':(0,0,-.2)}      # tay khóa nòng xoay lên 85 độ rồi lùi 95 mm; nắp đáy hạ xuống
# Máy ảnh của ảnh mẫu (do/goc_may.py kiem kar98k: ĐẠT). Mốc a: tâm miệng nòng; b: tâm mặt sau núm kim hỏa (trên trục nòng).
ANH_MAU=dict(co=(1344,756),yaw=36,pitch=20.5,xa=100.0,nhin=(6.8,0,0),a=(10.85,0,0),b=(2.73,0,0),pa=(1138.4,486.6),pb=(532.4,343.0),luoi=(0,11.0,-2.0,.6),
             den=((5.4,0,-.5),11.0))
# Mốc kiểm góc máy: vị trí theo súng thật cùng loại, điểm ảnh đo trên ảnh mẫu.
MOC=[((10.85,0,0),(1138.4,486.6),'tâm miệng nòng'),((2.73,0,0),(532.4,343.0),'tâm mặt sau núm kim hỏa'),
     ((3.22,-.325,-.40),(550,393.75),'tâm núm tay khóa nòng'),((9.26,-.16,-.06),(1009,469),'đầu vít ngang đai trước'),
     ((3.17,0,-.99),(567.5,432.5),'điểm thấp nhất vòng cò'),((10.64,0,.262),(1124,459.5),'đỉnh lá đầu ruồi')]
TEN={'nong_hop':'Nòng và thân máy','thuoc_ngam':'Thước ngắm','hop_dan':'Vỏ ổ hộp đạn','vong_co':'Vòng cò và tấm đáy','co':'Cò','khoa_nong':'Khóa nòng',
     'pk_bang_go':'Báng gỗ (kèm ốp trên, đai, que thông)','pk_bang_nhua':'Báng nhựa','pk_bang_ran_ri':'Báng rằn ri (kèm ốp trên, đai, que thông)',
     'pk_dan_lien':'Nắp đáy hộp đạn liền 5 viên','pk_dan_hop10':'Hộp đạn rời 10 viên','pk_kep_nam_vien':'Kẹp đạn 5 viên','pk_dau_tron':'Vòng che ren'}

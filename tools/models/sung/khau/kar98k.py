"""Kar98k (tên làm việc; tên trong game đặt sau): súng trường khóa nòng Thế chiến 2, báng gỗ nguyên khối, nạp kẹp 5 viên từ trên xuống.
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/15-kar98k.png (1344 x 756). Mọi số đo đọc từ ảnh này bằng máy ảnh ANH_MAU và lưới (do/luoi.py);
không lấy từ mẫu gốc 1 (mau_khoa_nong.py). Đơn vị 1 = 100 mm, x = 0 ở đế báng, nòng +X, z = 0 trục nòng, bên phải súng là -Y.

Nguồn số:
- Thân máy và nòng: đọc từ phần BASE của ảnh. Cỡ đặt theo nòng thật 600 mm (từ mặt trước vòng thân máy tới miệng nòng).
- Ba báng và ốp trên: ảnh vẽ chúng nhỏ hơn thân (khoảng 0,74 lần). Dáng đọc ở tỉ lệ đó; phần đế báng tới thân máy giữ đúng tỉ lệ ảnh,
  phần ốp trước kéo dài 1,65 lần để mũi báng chạm đai trước của thân (ảnh vẽ ốp trước ngắn hơn chỗ đai). Ốp trên dài đúng như ảnh.
- Đỉnh báng dọc thân máy hạ xuống ngang trục nòng để còn thấy thân máy; đáy ốp trước vuốt lên ở mũi để lọt vào đai trước.
- Bề dày ngang (trục Y) là số ước theo súng thật cùng loại; một ảnh ba phần tư không cho số đó.
- Kẹp đạn, hộp đạn rời: ảnh vẽ chúng ở tỉ lệ khác nữa; dài viên đạn lấy theo đạn thật 82 mm, dáng theo ảnh.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang là số ước.
- Báng nhựa: ảnh có vòng cò nhựa liền báng; bản dựng dùng vòng cò thép của thân máy nên báng nhựa không có vòng cò riêng.
- Báng rằn ri: vật liệu loang hai màu, ảnh mẫu có ba bốn màu. Ốp trên rằn ri ảnh không có, tôi thêm để súng đủ bộ.
- Mặt nhám trên báng nhựa và vân khắc nhỏ không dựng."""
from kit import *
import math
import phu_kien_chung as C

VAT_LIEU_RIENG={'R_go':dict(ten='Kar Walnut',kieu='go',mau='6E4430',mau2='7E5039'),
                'R_ran':dict(ten='Field Camo',kieu='nhua',mau='9C9178',mau2='5F5848'),
                'R_dau':dict(ten='Copper Jacket',kieu='thep',mau='A0603C')}
GAN={'kinh':(4.19,0,.21),'dau':(10.85,0,0,.093)}

# ---------------- thân máy, nòng ----------------
def zt_day(x): return -.475+.028*(x-2.5)          # mặt trên tấm đáy (vòng cò, nắp đáy), dốc nhẹ lên phía trước như ảnh
def than_may():
    bo('nong_hop')
    tien([(4.6,.2),(4.62,.21),(4.95,.21),(4.97,.2)],'S',8)                                              # vòng thân máy
    tien([(4.97,.195),(5.13,.17),(5.15,.155),(6.6,.155),(6.66,.122),(8.5,.11),(9.1,.092),(10.75,.085),(10.76,.093),(10.85,.093)],'S',8)   # nòng bậc
    tien([(10.845,.052),(10.852,.052)],'D',8)
    than([(2.72,mc2(-.02,-.26,.07,(.12,-.06),(.12,-.22),.09)),(3.34,mc2(-.02,-.26,.07,(.12,-.06),(.12,-.22),.09))],'S')   # đuôi thân máy
    than([(3.32,mc2(.02,-.26,.1,(.16,.0),(.16,-.2),.12)),(4.62,mc2(.02,-.26,.1,(.16,.0),(.16,-.2),.12))],'S')            # thân dưới
    cau_sau=moi(tien,[(3.33,.18),(3.35,.195),(3.83,.195),(3.85,.18)],'S',8)                                              # cầu sau, có rãnh dẫn kẹp đạn
    khoet(cau_sau,moi(hop,3.6,.2,.05,.12,.5,'S',0,0))
    tam([(3.85,0),(3.85,.1),(3.92,.125),(4.62,.125),(4.62,0)],.03,'S',.14,.008)                                           # thành trái cao hơn
    tam([(2.46,-.2),(2.52,-.155),(2.8,-.15),(2.8,-.25),(2.52,-.25)],.17,'S',0,.012)                                        # đuôi thân máy ăn vào cổ báng
    # thước ngắm
    tam([(5.62,.10),(5.62,.18),(5.66,.215),(6.56,.225),(6.62,.17),(6.62,.10)],.2,'S',0,.015)
    tam([(5.8,.21),(5.8,.295),(5.86,.31),(6.1,.27),(6.52,.245),(6.52,.21)],.12,'S',0,.01)
    hop(5.86,.3,.07,.06,.2,'S',0,.01);hop(6.22,.262,.12,.05,.16,'S',0,.008)
    # đầu ruồi
    tien([(10.45,.096),(10.47,.108),(10.7,.108),(10.72,.096)],'S',8);tam([(10.57,.09),(10.6,.262),(10.68,.262),(10.71,.09)],.07,'S',0,.01)
    # cụm cò và hộp đạn liền
    bo('hop_dan')
    hd=moi(tam,[(3.5,-.25),(4.62,-.25),(4.62,zt_day(4.62)+.005),(3.5,zt_day(3.5)+.005)],.27,'S',0,.012)
    hop(4.06,(-.25+zt_day(4.06))/2,.025,-.31-zt_day(4.06),.285,'S',0,.004)                                                  # gờ chia hai mảng hông
    bo('vong_co')
    a,b=zt_day,lambda x:zt_day(x)-.1
    tam([(2.5,a(2.5)-.02),(2.55,a(2.55)),(3.5,a(3.5)),(3.5,b(3.5)),(2.6,b(2.6)),(2.5,b(2.5)+.03)],.16,'S',0,.015)       # tấm sau
    tam([(4.62,a(4.62)),(4.92,a(4.92)),(4.97,a(4.97)-.03),(4.97,b(4.97)+.03),(4.92,b(4.92)),(4.62,b(4.62))],.16,'S',0,.015)   # tấm trước
    dai([(2.77,b(2.77)+.01),(2.78,-.74),(2.86,-.87),(3.0,-.945),(3.17,-.955),(3.33,-.9),(3.46,-.79),(3.55,-.66),(3.6,b(3.6)+.01)],.075,.15,'S')   # vòng cò
    tru((2.68,0,a(2.68)),(2.68,0,-.2),.028,'S',6)                                                                          # vít sau
    hop(4.82,(-.2+a(4.82))/2,.08,-.2-a(4.82),.1,'S',0,.008)                                                                 # trụ trước
    hop(3.42,(-.26+a(3.42))/2,.06,-.26-a(3.42),.08,'S',0,.006)                                                              # khối cơ cấu cò
    bo('co')
    dai([(3.12,a(3.12)),(3.1,-.68),(3.11,-.78),(3.17,-.86)],.042,.05,'S')
    bo('nap_day')
    tam([(3.5,a(3.5)),(4.62,a(4.62)),(4.62,b(4.62)),(3.5,b(3.5))],.155,'S',0,.012)
    # khóa nòng
    bo('khoa_nong')
    tien([(3.18,.105),(4.6,.105)],'S',8)
    tien([(2.88,.11),(2.9,.125),(3.18,.125),(3.2,.11)],'S',8,z=.02)
    tien([(2.73,.07),(2.75,.085),(2.88,.085)],'S',8);hop(2.81,.085,.08,.03,.05,'S',0,.004)
    tam([(2.95,.12),(2.95,.2),(3.0,.225),(3.07,.225),(3.1,.19),(3.1,.12)],.03,'S',0,.005)                                  # cần an toàn
    for a_,b_,r1,r2 in(((3.24,-.06,.02),(3.26,-.2,.0),.048,.046),((3.26,-.2,.0),(3.25,-.29,-.17),.046,.043),((3.25,-.29,-.17),(3.22,-.32,-.34),.043,.04)):
        tru(a_,b_,r1,'S',6,r2);cau(b_,r2,'S',6,3)
    cau((3.22,-.325,-.4),.088,'S',8,5)                                                                                     # tay khóa nòng cong xuống, núm tròn
    # đai trước chữ H và que thông nòng
    bo('dai_truoc')
    s=[(.155*math.sin(2*math.pi*(i+.5)/10),-.08+.21*math.cos(2*math.pi*(i+.5)/10)) for i in range(10)]   # vòng đai tròn ôm nòng và que thông
    for xa,xb in((9.15,9.36),(9.42,9.62)): than([(xa,no(s,-.008)),(xa+.015,s),(xb-.015,s),(xb,no(s,-.008))],'S')
    than([(9.34,mc2(-.08,-.28,.06,(.13,-.1),(.13,-.23),.06)),(9.44,mc2(-.08,-.28,.06,(.13,-.1),(.13,-.23),.06))],'S')
    tien([(9.6,.062),(9.98,.062),(10.0,.045)],'S',8,z=-.18)
    oc(9.26,-.06,.155,.03)
    tien([(9.6,.022),(10.5,.022),(10.5,.034),(10.6,.034),(10.62,.025)],'S',6,z=-.21)

# ---------------- báng ----------------
def sc(zt,zb,w,ct=.06,cb=.09,ft=.6,fb=.55): return mc2(zt,zb,w*ft,(w,zt-ct),(w,zb+cb),w*fb)
GO=[(.10,-.29,-1.54,.22),(.41,-.24,-1.46,.225),(.82,-.20,-1.31,.225),(1.63,-.15,-.99,.19),(1.84,-.15,-.90,.17),
    (2.04,-.17,-.96,.165),(2.24,-.19,-.93,.165),(2.45,-.17,-.76,.18),(2.55,-.16,-.65,.19),(2.67,-.15,-.57,.2),(2.78,-.10,-.56,.205),
    (2.9,-.03,-.555,.21),(4.9,-.03,-.5,.205),(4.97,.06,-.49,.2),(7.0,.05,-.43,.18),(8.6,.04,-.34,.16),(9.15,.03,-.27,.15)]
NHUA=[(.10,-.21,-1.36,.22),(.2,-.18,-1.45,.23),(.51,-.17,-1.38,.225),(.92,-.15,-1.30,.22),(1.33,-.14,-1.11,.2),(1.73,-.14,-.97,.175),
      (1.94,-.14,-.94,.165),(2.14,-.15,-1.11,.165),(2.35,-.17,-1.13,.17),(2.55,-.16,-1.09,.18),(2.67,-.15,-.86,.19),(2.78,-.1,-.69,.2),
      (2.9,-.05,-.59,.205),(3.02,-.03,-.56,.21),(4.9,-.03,-.52,.21),(4.97,.06,-.51,.2),(8.45,.05,-.42,.19),(8.6,.04,-.39,.185)]
def tram(B,**kw): return [(x,sc(zt,zb,w,**kw)) for x,zt,zb,w in B]
def _long(go,r):
    """Khoét lòng báng: hõm thân máy, hộp đạn và rãnh nòng (lắp vào thì thân máy lấp kín, tháo ra thấy lòng như ảnh)."""
    khoet(go,moi(tam,[(2.74,-.27),(2.74,.3),(4.97,.3),(4.97,-.27)],.33,'G',0,0),moi(tam,[(3.48,-.6),(3.48,-.2),(4.64,-.2),(4.64,-.6)],.28,'G',0,0),
          moi(tru,(4.9,0,0),(9.3,0,0),r,'G',8),moi(tam,[(2.5,-.155),(2.5,-.3),(2.8,-.3),(2.8,-.155)],.18,'G',0,0))
def bang_go(ten,m):
    bo(ten);T=tram(GO);go=moi(than,T,m);_long(go,.125)
    khoet(go,moi(hop,1.35,-.62,.09,.26,.6,m,0,0));hop(1.35,-.62,.08,.25,.38,'D',0,0)            # khe dây đeo xuyên báng
    for sy in(-1,1):
        tru((.9,sy*.2,-.68),(.9,sy*.237,-.68),.1,'S',10);tru((.9,sy*.23,-.68),(.9,sy*.242,-.68),.04,'D',8)   # đĩa thép ở má báng
    oc(4.66,-.3,.21,.035)                                                                        # chốt ngang
    s=T[0][1];than([(0,no(s,-.012)),(.02,no(s,.012)),(.1,no(s,.012))],'S')                       # đế báng thép
    s=noi_suy(T,9.0);than([(8.97,no(s,0)),(8.985,no(s,.012)),(9.15,no(s,.012))],'S')            # mũi báng thép
    tru((9.06,0,-.27),(9.06,0,-.31),.02,'S',6);dai([(8.99,-.31),(9.13,-.31),(9.13,-.42),(8.99,-.42)],.022,.03,'S',kin=True)   # khoen dây đeo
def bang_nhua():
    bo('pk_bang_nhua');T=tram(NHUA,ct=.045,cb=.06,ft=.75,fb=.7);go=moi(than,T,'N');_long(go,.14)
    s=T[0][1];than([(0,no(s,.0)),(.02,no(s,.01)),(.1,no(s,.01))],'N')                             # đệm vai cao su
    tru((.95,0,-1.29),(.95,0,-1.34),.025,'S',6);dai([(.88,-1.34),(1.02,-1.34),(1.02,-1.44),(.88,-1.44)],.02,.03,'S',kin=True)
    tru((8.3,0,-.42),(8.3,0,-.47),.025,'S',6)
def op_tren(ten,m):
    bo(ten)
    C_=[(-.15,.03),(-.15,.13),(-.1,.215),(-.05,.25),(.05,.25),(.1,.215),(.15,.13),(.15,.03),(.12,.03),(.12,.11),(.07,.165),(-.07,.165),(-.12,.11),(-.12,.03)]
    than([(6.64,C_),(9.13,C_)],m)
    for xa,xb in((6.64,6.72),(9.03,9.13)):
        than([(xa,no(C_[:8]+[(.12,.03),(-.12,.03)],.01)),(xb,no(C_[:8]+[(.12,.03),(-.12,.03)],.01))],'S')
# ---------------- đạn ----------------
def vien(x,z,y=0,n=6):
    tien([(x,.06),(x+.012,.06),(x+.016,.05),(x+.03,.06),(x+.5,.058),(x+.54,.044),(x+.57,.042)],'C',n,z,y)
    tien([(x+.57,.041),(x+.66,.039),(x+.74,.03),(x+.8,.013),(x+.82,.004)],'R_dau',n,z,y)
def kep_dan():
    bo('pk_dan_kep')
    for i in range(5): vien(3.42,.27+i*.125)
    hop(3.405,.52,.03,.65,.14,'S',0,.006)
    for sy in(-1,1): hop(3.445,.52,.015,.65,.025,'S',sy*.058,0)
def hop_roi():
    bo('pk_dan_hop')
    h=moi(tam,[(3.58,-.26),(4.56,-.26),(4.54,-1.1),(3.62,-1.1)],.24,'S',0,.015)
    khoet(h,*[moi(hop,x,-.68,.03,.62,.03,'S',sy*.12,0) for x in(3.86,4.07,4.28) for sy in(-1,1)])
    tam([(3.58,-1.1),(4.56,-1.1),(4.58,-1.18),(3.56,-1.18)],.27,'S',0,.015)
    for sy in(-1,1): hop(4.07,-.23,.9,.05,.03,'S',sy*.1,.005)
    vien(3.66,-.2)

TEN_KHAU='Kar98k: súng trường khóa nòng báng gỗ'
DAI=10.85
PK=dict(bang_go=lambda:bang_go('pk_bang_go','R_go'),bang_ran_ri=lambda:bang_go('pk_bang_ran_ri','R_ran'),bang_nhua=bang_nhua,
        op_go=lambda:op_tren('pk_op_go','R_go'),op_ran_ri=lambda:op_tren('pk_op_ran_ri','R_ran'),dan_kep=kep_dan,dan_hop=hop_roi)
CAU_HINH={'mac_dinh':['bang_go','op_go'],
          'tam_xa':['bang_go','op_go','kinh_ong_dai'],
          'nhua':['bang_nhua','dan_hop','kinh_ong_ngan','dau_ham_giat'],
          'ran_ri':['bang_ran_ri','op_ran_ri','dau_giam_thanh'],
          'nap_dan':['bang_go','op_go','dan_kep'],
          'tran':[]}
def dung(ds):
    than_may();bay=set(ds)==set(BAY)
    for p in ds:
        if p in PK: PK[p]()
        else:
            n,l=p.split('_',1);bo('pk_'+p);C.lap(l,GAN['kinh' if n=='kinh' else 'dau'])
    if 'dan_hop' in ds and not bay: xoa_bo('hop_dan');xoa_bo('nap_day')      # hộp đạn rời thay hộp liền và nắp đáy
THAO={'bang':(0,0,-1.6),'op':(0,0,.65),'khoa_nong':(-1.3,0,.6),'dai_truoc':(.8,0,-.6),'vong_co':(0,0,-.5),'co':(0,0,-.5),
      'nap_day':(0,0,-.75),'hop_dan':(0,0,-.35),'dan':(0,0,-1.0),'kinh':(0,0,.8),'dau':(1.0,0,0)}     # khóa theo tên bộ phận, hoặc theo chỗ gắn của phụ kiện
MO={'khoa_nong':dict(lui=-.95,xoay=-85),'nap_day':(0,0,-.2)}      # tay khóa nòng xoay lên 85 độ rồi lùi 95 mm; nắp đáy hộp đạn hạ xuống
# Máy ảnh của ảnh mẫu: lệch 38 độ, chúc 17 độ, gần như chiếu song song. Mốc a: tâm miệng nòng; b: tâm mặt sau núm kim hỏa (trên trục nòng).
ANH_MAU=dict(co=(1344,756),yaw=38,pitch=17,xa=100.0,nhin=(6.8,0,0),a=(10.85,0,0),b=(2.73,0,0),pa=(1138.7,485.6),pb=(532.4,343.0),luoi=(0,11.0,-2.0,.6),
             den=((5.4,0,-.5),11.0))
# Kiểu chụp so: phụ kiện bày rời đúng chỗ trong ảnh mẫu. Ảnh vẽ báng và đạn ở tỉ lệ khác thân nên chỉ đặt tâm cho trùng, cỡ không trùng.
BAY={'bang_go':((4.6,0,-.4),(325.9,205.1)),'bang_nhua':((4.6,0,-.4),(295.9,314.8)),'bang_ran_ri':((4.6,0,-.4),(283.9,427.1)),
     'op_go':((7.88,0,.13),(414,165)),'dan_kep':((3.83,0,.52),(213,576)),'dan_hop':((4.07,0,-.69),(317,590))}
TEN={'nong_hop':'Nòng và thân máy','hop_dan':'Hộp đạn liền','vong_co':'Vòng cò và tấm đáy','co':'Cò','nap_day':'Nắp đáy hộp đạn','khoa_nong':'Khóa nòng',
     'dai_truoc':'Đai trước và que thông nòng','pk_bang_go':'Báng gỗ','pk_bang_nhua':'Báng nhựa','pk_bang_ran_ri':'Báng rằn ri','pk_op_go':'Ốp trên gỗ',
     'pk_op_ran_ri':'Ốp trên rằn ri','pk_dan_kep':'Kẹp đạn 5 viên','pk_dan_hop':'Hộp đạn rời 10 viên'}

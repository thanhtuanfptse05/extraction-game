"""Khẩu 10: shotgun chiến thuật kiểu SPAS-12 (tên làm việc; tên trong game đặt sau). Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/10-spas-12.png (1344 x 756).
Kiểu mặt vát, chi tiết in từ bản nét. Mỗi bộ phận viết một lần với bộ dựng B: B=Nhe() ra bản vào game, B=Net() ra bản nét cùng số đo (in_chi_tiet.py).
Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y. x = 0 gần mặt sau thân máy, miệng nòng ở x = 7,8.

Nguồn số:
- Dáng và số đo đọc từ ảnh mẫu qua máy ảnh ANH_MAU (góc kiểm bằng do/goc_may.py). Cỡ chung: thân máy và nòng dài 780 mm.
- Phụ kiện rời trong ảnh vẽ to hơn tỉ lệ thân: tay cầm thay thu còn 0,82, đầu mỏ vịt, đầu răng cưa, thước ngắm sau thu còn 0,80, đều ba chiều.
- Mặt trái: ảnh không cho thấy, dựng theo súng thật cùng loại (không có cửa thoát vỏ và tay kéo, có nút nhả khóa nòng).

Chuẩn khớp của khẩu này:
- Chỗ gắn thêm: 'op' (ốp bơm, Mount_Fore ở mặt trước thân máy) và 'cam' (tay cầm, Mount_Grip dưới hộp cò).
- Ốp mặc định là cặp đang lắp trên thân trong ảnh: ốp bơm là món 'op_goc', ốp che nòng là bộ phận 'op_tren' của thân, chỉ dựng khi lắp op_goc (hai ốp kia thay cả cặp).
- Báng ôm đuôi thân: báng gập kẹp ngoài hai má và xoay quanh núm chốt, báng cố định trùm qua đuôi thân. Vì vậy KHOP['bang'] sâu hơn một mặt nối thường.
  Lẫy và khoen của báng gập ('chot_bang') bỏ khi lắp báng cố định.
- Cổ nòng theo lớp 'truong'; món mặc định 'dau_tron' là vành miệng nòng cùng đường kính nòng.

LỖI ĐÃ BIẾT:
- Báng gập xoay được 152 độ rồi chạm ray trên thân, nên chưa nằm sát lưng súng. Muốn nằm sát phải bỏ ray hoặc đổi chỗ chốt so với ảnh mẫu.
- Hai má kẹp của báng gập rộng hơn ảnh mẫu để ôm ngoài đuôi thân; kẹp hẹp như ảnh thì đâm vào thân.
- Ốp gân dời ra trước 12 mm, ốp ray cao hơn ảnh khoảng một phần mười, để không đâm vào thân máy và nòng.
- Các hàng lỗ của ốp che nòng và ốp bơm khoét thật nhưng có lõi tối phía sau, không nhìn xuyên qua như vài lỗ trên ảnh.
- Giữa đầu nòng và giảm thanh dùng chung hở một đoạn cổ nòng 5 mm, vì nòng shotgun dày hơn cổ chuẩn của lớp 'truong'.
- Đuôi loe của ốp gân vuông hơn ảnh; khoen dây đeo của báng cố định dựng lục giác, ảnh vẽ thon hơn.
- KHOP['bang'] khai cả phần ôm, nên kiem_khop.py không bắt được chỗ báng xuyên đuôi thân; phải soi ảnh."""
import bpy,math
import numpy as np
from mathutils import Matrix,Vector
from kit import bo,them,mc2,mc10
import khop,khoi_nhe as H,khoi_net as X,phu_kien_net as PN

TEN_KHAU='Khẩu 10: shotgun chiến thuật (kiểu SPAS-12)'
DAI=7.8
KIEM_LAP_CHO={'pk_dau_mo_vit':'đầu mỏ vịt xòe ngang để tản đạn ghém, đúng kiểu súng thật'}
LOP='truong'
VAT_LIEU_RIENG={'R_than':dict(ten='Receiver Steel',kieu='thep',mau='6F7172'),        # thân máy, ốp bơm
                'R_ong':dict(ten='Tube Steel',kieu='thep',mau='696B6B'),             # ống đạn, báng gập, vòng cò
                'R_op':dict(ten='Shield Steel',kieu='thep',mau='5C5D5C'),            # ốp che nòng, nòng
                'R_nhua':dict(ten='Grip Polymer',kieu='nhua',mau='43474A'),          # hộp cò, tay cầm, báng cố định
                'R_nham':dict(ten='Grip Stipple Base',kieu='nhua',mau='232527'),     # nền tối giữa các hạt nhám
                'R_op2':dict(ten='Forend Polymer',kieu='nhua',mau='3C4043'),         # ốp gân
                'R_pk':dict(ten='Accessory Black',kieu='thep',mau='55595C')}         # ốp ray, đầu nòng, thước ngắm
W=.22                       # nửa bề dày thân máy
ZO,RN,RO=-.368,.128,.1475   # trục ống đạn, bán kính nòng, bán kính ống đạn
ZR=.285                     # mặt trên của ray
XM=7.77                     # mặt miệng nòng (vành miệng nòng nhô tới 7,8)
CHO_THEM=dict(op='Mount_Fore',cam='Mount_Grip')
KHOP=dict(bang=dict(sau=.75,rong=(.44,.36)))
DIEM={'Mount_Optic':(1.99,0,ZR),'Mount_Muzzle':(XM,0,0),'Mount_Stock':(-.017,0,-.335),'Mount_Fore':((2.875,0,ZO),(1,0,0)),'Mount_Grip':((.45,0,-.68),(0,0,-1)),
      'Grip':(.3,0,-1.2),'SupportHand':(3.4,0,-.65),'MuzzlePoint':(XM,0,0),'EjectPoint':(2.3,-.22,0),'AimPoint':(3.12,0,.5)}
LAP_DUOC=dict(kinh=['thuoc','holo','cham_do_ong','ong_ngan','ong_dai','lang_kinh','phan_xa','cham_do_nho','cham_do_hop','lang_tru','hai_nac'],
              dau=['tron','noi_dai','mo_vit','rang_cua','giam_thanh','chup_lua','ham_giat'],bang=['gap','co_dinh'],op=['goc','gan','ray'],cam=['goc','ar'])
MAC_DINH=dict(dau='tron',bang='gap',op='goc',cam='goc')
TEN_CHO=dict(op='Ốp bơm',cam='Tay cầm')
TEN_MON=dict(kinh_thuoc='Thước ngắm sau',dau_tron='Miệng nòng gốc',dau_noi_dai='Nòng nối dài',dau_mo_vit='Mỏ vịt',dau_rang_cua='Răng cưa',bang_gap='Báng gập có móc',bang_co_dinh='Báng cố định',
             op_goc='Ốp gốc có lỗ',op_gan='Ốp gân',op_ray='Ốp ray bốn mặt',cam_goc='Tay cầm gốc',cam_ar='Tay cầm nhám')
TEN_CAU_HINH=dict(bom_gan='Bơm gân, báng cố định',ray='Ốp ray, toàn ảnh',giam_thanh='Giảm thanh, phản xạ hở')

# ---------------- một bộ số đo, hai bản dựng ----------------
class _Goc:
    """goc: điểm gắn của món. tl, tu, den: thu đều ba chiều quanh điểm `tu` của bản đo rồi đặt điểm đó vào `den` trên súng."""
    def __init__(s,goc=(0,0,0),tl=1,tu=(0,0,0),den=None): s.tl=tl;s.doi=[-tl*a+b-c for a,b,c in zip(tu,den or tu,goc)]
    def lo(s,x1,x2,z,h):
        """Lỗ dài bo hai đầu (x,z)."""
        n=12 if s.net else 3;r=h/2;return [(x1+r-r*math.sin(math.pi*i/n),z+r*math.cos(math.pi*i/n)) for i in range(n+1)]+[(x2-r+r*math.sin(math.pi*i/n),z-r*math.cos(math.pi*i/n)) for i in range(n+1)]
class Nhe(_Goc):
    """Bản nhẹ vào game (khoi_nhe.py)."""
    net=False
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return H.dun(P,a,b,truc,vat)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return H.hop(x1,x2,y1,y2,z1,z2,vat)
    def tien(s,bd,tam=(0,0,0),truc='x',n=12): return H.tien(bd,tam,truc,n)
    def vo(s,bd,trong,tam=(0,0,0),n=12): return H.tien(list(bd)+list(trong)[::-1],tam,'x',n,kin=True)
    def loft(s,T,bo=0): return H.loft(T)
    def loft_z(s,T,bo=0): return H.loft(T,'z')
    gop=staticmethod(H.gop);tru=staticmethod(H.tru);giao=staticmethod(H.giao)
    def ra(s,ten,ch,o,co=.004,tg=0):
        n,h=H.don(o);assert h==0,f'{ten}: {h} cạnh hở';o.data.transform(Matrix.Translation(s.doi)@Matrix.Scale(s.tl,4));them(o,'O' if ch=='T' else ch)                                                    # T (đầu vít) chỉ có ở bản nét
    def khe(s,*a): pass
    def oc(s,x,y,z,r,cao=.014,ch='T'): q=1 if y>0 else -1;s.ra('oc',ch,H.tien([(-.03,r),(cao,r)],(x,y,z),'y',8,dau=q))
class Net(_Goc):
    """Bản nét để in chi tiết (khoi_net.py)."""
    net=True
    def dun(s,P,a,b,truc='y',vat=0,bo=0): return X.dun(P,a,b,truc,max(vat,.006),bo)
    def hop(s,x1,x2,y1,y2,z1,z2,vat=0): return X.hop(x1,x2,y1,y2,z1,z2,max(vat,.006))
    def tien(s,bd,tam=(0,0,0),truc='x',n=12): return X.tien(bd,tam,truc,.005)
    def vo(s,bd,trong,tam=(0,0,0),n=12): return X.tien(bd,tam,'x',.004,trong=trong)
    def loft(s,T,bo=.012): return X.noi_mat(T,bo,.008,False)
    def loft_z(s,T,bo=.02):
        g=X.noi_mat(sorted(T,key=lambda t:t[0]),bo,.008,False)                        # nối dọc z: đổi vai ba trục rồi trả về
        return X.S(lambda x,y,z:g.f(z.reshape(-1,1,1),x.reshape(1,-1,1),y.reshape(1,1,-1)).transpose(1,2,0),[g.lo[1],g.lo[2],g.lo[0]],[g.hi[1],g.hi[2],g.hi[0]])
    def gop(s,a,*L): return X.noi(a,*L)
    def tru(s,a,*L):
        for b in L: a=a-b
        return a
    def giao(s,a,b): return a&b
    def ra(s,ten,ch,o,co=.004,tg=8000):
        k=s.tl;d=[X.F(v) for v in s.doi];q=X.S(lambda x,y,z:o.f((x-d[0])/X.F(k),(y-d[1])/X.F(k),(z-d[2])/X.F(k))*X.F(k),np.array(o.lo)*k+s.doi,np.array(o.hi)*k+s.doi);X.M(ten,ch,q,co*k,tg)
    def khe(s,k,*V):
        """Khe ghép mảnh trên mặt khối k, chỉ in thành nét tối."""
        for v in V: s.ra('khe','D',PN.vet(k,v),.0022,3000)
    def oc(s,x,y,z,r,cao=.014,ch='T'):
        """Vít đầu xẻ rãnh trên hông."""
        q=1 if y>0 else -1;k=X.tien([(min(-.03*q,cao*q),r),(max(-.03*q,cao*q),r)],(x,y,z),'y',.004)
        s.ra('oc',ch,X.cat(k,X.hop(x-r*1.2,x+r*1.2,*sorted((y+q*(cao-.008),y+q*.05)),z-r*.17,z+r*.17,.001),.002),.0025,900)
HAI=(-1,1)

# ---------------- thân súng ----------------
def than_may(B):
    """Thân máy: vai vát sáng, cửa thoát vỏ và khe tay kéo khoét thật, cửa nạp đạn dưới bụng."""
    s=lambda zt,vb,zb,vd=.087:mc2(zt,zb,.13,(W,vb),(W,zb+vd),.15)
    k=B.loft([(.64,s(.02,-.06,-.50)),(.90,s(.125,.03,-.557)),(2.52,s(.125,.03,-.557)),(2.60,s(.125,.03,-.60)),(2.875,s(.125,.03,-.60))])
    k=B.tru(k,B.dun(H.cham([(1.84,.092),(1.84,-.155),(2.68,-.155),(2.68,.092)],{0:.055,1:.05}),-.4,.115))                      # cửa thoát vỏ
    k=B.tru(k,B.dun(B.lo(1.25,2.0,-.12,.084),-.4,-.09))                                                                          # khe chạy của tay kéo
    k=B.tru(k,B.dun([(2.46,-.17),(2.46,-.12),(2.70,-.12),(2.70,-.17)],-.4,-.2))                                                  # khấc trước cửa
    k=B.tru(k,B.dun(H.cham([(1.90,-.118),(2.585,-.118),(2.585,.118),(1.90,.118)],.03),-.8,-.24,'z'))                              # cửa nạp đạn, sâu đủ một viên
    if B.net:
        B.khe(k,*[X.hop(1.02,2.86,*sorted((q*.2,q*.3)),-.474,-.468,.001) for q in HAI],*[X.hop(2.49,2.497,*sorted((q*.2,q*.3)),-.7,-.468,.001) for q in HAI])
        for x,z in((1.27,-.50),(1.78,-.52),(2.18,-.42)):
            for q in HAI: k=X.cat(k,X.tien([(-.02,.02),(.02,.02)],(x,q*(W+.012),z),'y',.002),.003)
    B.ra('than','R_than',k,.004,30000)
    B.ra('long','D',B.hop(1.30,2.66,.085,.112,-.15,.085),.006,200)
    B.ra('tran_nap','D',B.hop(1.88,2.60,-.13,.13,-.262,-.236),.006,200)
    for q in HAI: B.oc(.926,q*W,-.389,.036);B.oc(1.481,q*W,-.388,.036)
    k=B.gop(B.dun(H.cham([(2.30,-.40),(2.30,-.30),(2.52,-.30),(2.52,-.40)],.03),W-.03,W+.016),B.dun(H.cham([(2.33,-.375),(2.33,-.325),(2.42,-.325),(2.42,-.375)],.012),W,W+.036))       # nút nhả khóa nòng, mặt trái
    B.ra('nut_trai','R_pk',k,.003,2500)
def nap_tiep_dan(B):
    """Nắp tiếp đạn che cửa nạp dưới bụng: bản lề ngang ở mép sau, đuôi trước gập lên khi ấn viên đạn."""
    k=B.gop(B.dun(H.cham([(1.915,-.105),(2.57,-.105),(2.57,.105),(1.915,.105)],.025),-.552,-.528,'z',vat=.005),B.tien([(-.112,.022),(.112,.022)],(1.925,0,-.535),'y',8))
    if B.net: k=X.cat(k,X.dun([(2.10,-.045),(2.46,-.045),(2.50,0),(2.46,.045),(2.10,.045)],-.6,-.546,'z',.003),.003)             # rãnh dẫn viên đạn
    B.ra('nap','R_pk',k,.0035,4000)
def nut_khoa(B):
    """Nút nhả khóa nòng bên phải, trước cửa thoát vỏ: ấn vào trong."""
    B.ra('nut_phai','R_pk',B.hop(2.637,2.72,-W-.022,-W+.03,-.453,-.36,.010),.003,1500)
def nut_che_do(B):
    """Nút đổi chế độ dưới ốp bơm gốc: ấn rồi trượt ốp một nấc."""
    k=B.hop(3.50,3.70,-.055,.055,-.652,-.60,.012)
    if B.net: B.khe(k,*[X.hop(3.53+i*.035,3.538+i*.035,-.1,.1,-.7,-.64,.001) for i in range(5)])
    B.ra('nut','R_pk',k,.003,1500)
def chan_ray(B): B.ra('chan','R_pk',B.dun([(-.115,.1),(-.115,.15),(-.082,.17),(-.082,.215),(.082,.215),(.082,.17),(.115,.15),(.115,.1)],1.15,2.83,'x'),.005,2000)
def hop_co(B):
    """Hộp cò và đuôi thân, núm chốt báng hai bên."""
    P=[(.78,.04),(.66,.03),(.426,-.004),(.037,-.177),(-.019,-.29),(-.019,-.36),(.014,-.468),(.057,-.547),(.159,-.595),(.28,-.68),(.66,-.68),(.70,-.56),(.78,-.5)]
    k=B.dun(P,-.188,.188,vat=.032)
    if B.net: B.khe(k,*[X.dun([(.60,.1),(.608,.1),(.70,-.7),(.692,-.7)],*sorted((q*.17,q*.3)),'y',.001) for q in HAI])
    B.ra('hop','R_nhua',k,.004,14000)
    for q in HAI:
        t=lambda *bd,n=12:B.tien(sorted((q*y,r) for y,r in bd),(.456,0,-.124),'y',n)
        k=t((.15,.125),(.215,.125),(.235,.108),(.236,.085),(.25,.085))
        B.ra('num','R_ong',B.tru(k,t((.225,.045),(.3,.045),n=6)),.003,5000);B.ra('loi','D',t((.21,.04),(.228,.04),n=6),.004,200)
        B.oc(.70,q*.186,-.62,.026)
def chot_bang(B):
    """Lẫy, chốt và khoen của báng gập."""
    for q in HAI:
        y=lambda a,b:sorted((q*a,q*b));k=B.dun([(.41,-.115),(.12,-.272),(.075,-.272),(.075,-.337),(.115,-.337),(.42,-.17)],*y(.17,.212),vat=.006)
        B.ra('lay','R_ong',B.gop(k,B.tien([(a,.036) for a in y(.186,.25)],(.105,0,-.303),'y',8)),.003,3000)
    P=[(-.205,-.14),(-.185,.0),(-.095,.062),(.095,.062),(.185,.0),(.205,-.14)];Q=[(-.15,-.14),(-.135,-.022),(-.072,.014),(.072,.014),(.135,-.022),(.15,-.14)]
    B.ra('khoen','R_ong',B.tru(B.dun(P,.18,.235,'x',vat=.008),B.dun([(a,b-.02 if b<-.1 else b) for a,b in Q],.1,.3,'x')),.003,3000)
def vong_co(B):
    ng=[(.70,-.53),(.70,-.62),(.853,-.92),(.96,-.979),(1.173,-.995),(1.386,-.902),(1.506,-.80),(1.6,-.756),(1.8,-.68),(1.85,-.59),(1.85,-.53)]
    k=B.dun(ng,-.075,.075,vat=.014)
    k=B.tru(k,B.dun([(.849,-.68),(.866,-.833),(.93,-.88),(1.026,-.908),(1.253,-.908),(1.342,-.841),(1.369,-.695),(1.286,-.604),(.87,-.604)],-.3,.3))
    k=B.gop(k,B.dun([(1.585,-.60),(1.585,-.725),(1.62,-.742),(1.74,-.70),(1.76,-.66),(1.76,-.60)],-.125,.125,vat=.014))              # lẫy nhả dưới thân
    if B.net:
        for i in range(4): B.khe(k,X.hop(1.6+i*.035,1.608+i*.035,-.2,.2,-.8,-.62,.001))
        B.khe(k,*[X.hop(1.47,1.476,*sorted((q*.06,q*.2)),-.9,-.55,.001) for q in HAI])
    B.ra('vong','R_ong',k,.004,12000)
def co_(B):
    k=B.dun([(.875,-.58),(.96,-.58),(.955,-.70),(.975,-.80),(1.045,-.875),(1.03,-.90),(.985,-.905),(.915,-.85),(.885,-.74)],-.03,.03,vat=.009)
    B.khe(k,*([X.hop(.9,1.1,-.02+i*.013,-.017+i*.013,-.87,-.62,.001) for i in range(4)] if B.net else []));B.ra('co','R_pk',k,.003,3500)
def khoa_nong(B):
    """Khóa nòng lấp cửa thoát vỏ, móc kéo vỏ, tay kéo."""
    k=B.tien([(1.86,.13),(1.885,.148),(2.66,.148),(2.675,.14)],(0,-.05,-.03),n=14)
    if B.net: B.khe(k,X.hop(2.585,2.592,-.3,0,-.3,.3,.001),X.hop(1.98,1.987,-.3,0,-.3,.3,.001))
    B.ra('khoa','A',k,.004,8000)
    B.ra('moc','R_pk',B.dun([(2.44,.015),(2.44,.05),(2.67,.05),(2.67,.015)],-.21,-.16,vat=.006),.003,1500)
    k=B.dun([(2.385,-.15),(2.475,-.15),(2.475,-.33),(2.50,-.425),(2.405,-.425),(2.385,-.33)],-.16,-.075,'z',vat=.012)
    if B.net:
        for i in range(4): B.khe(k,X.hop(2.3,2.6,-.41+i*.022,-.404+i*.022,-.17,-.06,.001))
    B.ra('tay_keo','A',k,.003,5000)
def nong(B):
    B.ra('ong','R_op',B.tien([(2.86,RN),(7.49,RN),(7.495,.116),(7.515,.116),(7.52,RN),(XM-.15,RN)]),.005,14000)
    k=B.dun([(7.02,.10),(7.05,.155),(7.60,.155),(7.615,.10)],-.052,.052,vat=.01)                                                    # đế đầu ruồi
    k=B.gop(k,B.dun([(7.283,.13),(7.283,.19),(7.325,.25),(7.336,.355),(7.355,.364),(7.50,.364),(7.525,.33),(7.595,.13)],-.028,.028,vat=.006))
    if B.net:
        for i in range(7): B.khe(k,X.hop(7.08+i*.027,7.088+i*.027,-.045,.045,.12,.2,.001))
        k=X.cat(k,X.tien([(-.1,.022),(.1,.022)],(7.44,0,.20),'y',.002),.003)
    B.ra('dau_ruoi','R_op',k,.003,7000);khop.co_nong(XM,LOP,'R_pk') if not B.net else X.M('co','R_pk',X.tien([(XM-.15,.095),(XM,.095)],bo=.004,trong=[(XM-.2,.0475),(XM+.1,.0475)]),.004,3000)
    if B.net: X.M('long_nong','D',X.tien([(XM-.15,.0515),(XM-.035,.0515)]),.004,500)
def ong_dan(B):
    z=ZO;k=B.tien([(2.86,RO),(5.84,RO),(5.85,.195),(6.065,.195),(6.075,.163),(6.155,.163),(6.165,.18),(6.285,.18),(6.29,.168),(6.30,.168),(6.305,.192),(6.36,.192),(6.365,RO),(7.69,RO),(7.71,RO-.02)],(0,0,z))
    if B.net: B.khe(k,X.hop(4.62,4.627,-.3,.3,-.8,0,.001),X.hop(7.45,7.457,-.3,.3,-.8,0,.001),X.hop(5.85,6.06,-.22,-.15,z-.02,z-.012,.001))
    B.ra('ong','R_ong',k,.005,16000)
    k=B.gop(B.hop(5.99,6.11,-.055,.055,-.27,-.08,.01));B.ra('dai','R_pk',k,.004,1500)                                              # đai nối nòng với ống đạn
    for q in HAI: B.oc(5.96,q*.186,z,.028)
    P=H.cham([(-.135,z-.15),(.135,z-.15),(.135,z-.345),(-.135,z-.345)],{2:.06,3:.06});Q=H.cham([(-.098,z-.13),(.098,z-.13),(.098,z-.308),(-.098,z-.308)],{2:.045,3:.045})
    B.ra('khoen','R_pk',B.tru(B.dun(P,6.313,6.352,'x',vat=.006),B.dun(Q,6.2,6.5,'x')),.003,2500)
def _st(zt,vb,w,g=0): return [(-w*.62+g*.4,zt-g),(w*.62-g*.4,zt-g),(w-g,vb-g*.5),(w-g,.0),(w*.95-g,-.01 if not g else -.2),(-w*.95+g,-.01 if not g else -.2),(-w+g,.0),(-w+g,vb-g*.5)]
OPT=((2.875,.245,.195,W),(3.77,.245,.195,W),(4.19,.193,.145,.19),(5.90,.193,.145,.19),(5.93,.18,.132,.177))
def op_tren(B):
    """Ốp che nòng: vỏ rỗng thật, lỗ thông nhìn thấy nòng bên trong; thước ngắm sau liền ốp."""
    k=B.loft([(x,_st(a,b,w)) for x,a,b,w in OPT]);g=.03
    k=B.tru(k,B.loft([(2.92,_st(*OPT[1][1:],g)),(3.765,_st(*OPT[1][1:],g)),(4.185,_st(*OPT[2][1:],g)),(5.87,_st(*OPT[2][1:],g))]))
    for x in(3.03,3.42,3.83,4.21,4.62,5.03,5.446): k=B.tru(k,B.dun(B.lo(x,x+.32,.075,.074),-.4,-.12),B.dun(B.lo(x,x+.32,.075,.074),.12,.4))
    for x1,x2 in((3.41,3.69),(3.85,4.13),(4.22,4.54),(4.63,4.95),(5.03,5.34),(5.44,5.77)): k=B.tru(k,*[B.dun(B.lo(x1,x2,q*.066,.07),.13,.4,'z') for q in HAI])
    if B.net: B.khe(k,*[X.hop(2.99,2.996,*sorted((q*.1,q*.3)),.0,.4,.001) for q in HAI])
    B.ra('op','R_op',k,.004,40000)
    k=[(x,[(-w*.62+.03,zt-.045),(w*.62-.03,zt-.045),(w-.045,vb-.03),(w-.045,-.1),(-w+.045,-.1),(-w+.045,vb-.03)]) for x,zt,vb,w in((2.93,*OPT[1][1:]),(3.76,*OPT[1][1:]),(4.18,*OPT[2][1:]),(5.80,*OPT[2][1:]))]
    B.ra('toi','D',H.loft(k) if not B.net else B.loft(k,0),.006,1500)                                                              # lõi tối sau hai hàng lỗ
    B.ra('mang','R_pk',B.dun([(-.09,-.165),(-.12,-.12),(-.12,-.02),(.12,-.02),(.12,-.12),(.09,-.165)],3.80,5.88,'x'),.006,1500)          # máng dưới nòng
    k=B.dun([(3.07,.23),(3.07,.262),(3.08,.41),(3.115,.44),(3.17,.44),(3.18,.335),(3.30,.285),(3.33,.262),(3.33,.23)],-.075,.075,vat=.01)
    k=B.tru(k,B.dun([(-.025,.6),(-.025,.385),(0,.365),(.025,.385),(.025,.6)],2.9,3.4,'x'))
    B.ra('thuoc_sau','R_pk',k,.003,5000)
def than_sung(co):
    B=Nhe()
    bo('than_may');than_may(B)
    bo('nap_tiep_dan');nap_tiep_dan(B)
    bo('nut_khoa');nut_khoa(B)
    bo('ray');chan_ray(B);khop.ray(1.14,2.84,ZR,'R_pk')
    bo('hop_co');hop_co(B)
    if co.get('bang','gap')=='gap': bo('chot_bang');chot_bang(B)
    bo('vong_co');vong_co(B)
    bo('co');co_(B)
    bo('khoa_nong');khoa_nong(B)
    bo('nong');nong(B)
    bo('ong_dan');ong_dan(B)
    if co.get('op','goc')=='goc': bo('op_tren');op_tren(B);bo('nut_che_do');nut_che_do(B)

# ---------------- món riêng: số đo theo tọa độ súng, dời về quanh điểm gắn lúc ra khối ----------------
def _goc(ten): p=DIEM[ten];return p[0] if isinstance(p[0],(tuple,list)) else p
def op_goc(B):
    """Ốp bơm gốc: vỏ rỗng ôm ống đạn, mảng lõm trên, ba hàng lỗ thông."""
    sb=lambda g:mc10(-.012-g,-.62+g,.2-g,(W-g,-.03-g),(W-g,-.30),(.18-g,-.50),.12-g*.6)
    k=B.loft([(2.871,sb(0)),(3.835,sb(0)),(3.862,sb(.018))]);i=sb(.032);i=[(y,.2) if n<2 else (y,.1) if n in(2,9) else (y,z) for n,(y,z) in enumerate(i)]
    k=B.tru(k,B.loft([(2.90,i),(4.0,i)]))
    for q in HAI:
        y=lambda a,b:sorted((q*a,q*b));k=B.tru(k,B.hop(2.95,4.0,*y(W-.014,.4),-.172,-.004))
        for z,X_ in((-.255,((3.19,3.485),(3.59,3.80))),(-.385,((2.97,3.29),(3.38,3.70))),(-.52,((3.16,3.47),(3.57,3.80)))):
            k=B.tru(k,*[B.dun(B.lo(a,b,z,.074),*y(.1,.4)) for a,b in X_])
    B.ra('op','R_than',k,.004,30000)
    B.ra('toi','D',B.dun([(-.165,-.06),(.165,-.06),(.165,-.30),(.13,-.46),(.08,-.565),(-.08,-.565),(-.13,-.46),(-.165,-.30)],2.91,3.80,'x'),.006,1500)      # lõi tối sau ba hàng lỗ
    B.ra('vanh','R_pk',B.vo([(2.93,.20),(2.99,.20)],[(2.93,RO-.006),(2.99,RO-.006)],(0,0,ZO),12),.004,2500)                       # vành trượt ôm ống đạn
def op_gan(B):
    s=lambda zt,zb,w=.24:mc2(zt,zb,w*.9,(w,zt-.03),(w,zb+.12),w*.62)
    k=B.loft([(2.871,s(-.29,-.64,.21)),(2.99,s(-.27,-.70,.222)),(2.995,s(-.05,-.78)),(3.12,s(-.03,-.74)),(3.24,s(-.02,-.69)),(4.09,s(-.01,-.675)),(4.48,s(-.0,-.76)),(5.13,s(.0,-.74)),(5.30,s(-.19,-.66,.225))],.02)
    k=B.tru(k,B.hop(2.7,5.6,-.168,.168,-.21,.4),B.tien([(5.12,.185),(5.6,.185)],(0,0,ZO)))
    for i in range(10):
        x=3.19+.147*i;k=B.tru(k,*[B.dun([(x-.024,.1),(x-.024,-.9),(x+.024,-.9),(x+.024,.1)],*sorted((q*.218,q*.4))) for q in HAI],B.hop(x-.024,x+.024,-.4,.4,-.9,-.655-.02*(i>7)-.02*(i>8)))
    for q in HAI: k=B.tru(k,B.tien(sorted([(q*.19,.034),(q*.3,.034)]),(5.07,0,-.538),'y',8))
    if B.net: B.khe(k,*[X.hop(4.62,5.2,*sorted((q*.2,q*.3)),-.60,-.594,.001) for q in HAI])
    B.ra('op','R_op2',k,.0045,30000)
    B.ra('dau','R_pk',B.vo([(5.02,.165),(5.34,.165),(5.35,.18),(5.45,.18),(5.465,.168)],[(5.02,RO-.005),(5.465,RO-.005)],(0,0,ZO),12),.004,5000)
def op_ray(B):
    M='R_pk';zt,zb,x1,x2=.17,-.55,3.55,5.16;cy=(zt+zb)/2
    ng=[(-.12,zt),(.12,zt),(.25,.03),(.25,-.41),(.12,zb),(-.12,zb),(-.25,-.41),(-.25,.03)];tr=[(y*.85,cy+(z-cy)*.9) for y,z in ng]
    k=B.tru(B.dun(ng,x1,x2,'x',vat=.008),B.dun(tr,x1-.2,x2+.2,'x'))
    for i in range(4):
        a,b=x1+.08+i*.377,x1+.365+i*.377
        for q in HAI:
            for z0,d in((.10,1),(-.48,-1)): k=B.tru(k,B.dun(B.lo(a,b,q*.187,.075),z0-.09,z0+.09,'z'))                             # lỗ thông trên các mặt vát
    for q in HAI:                                                                                     # hai càng sau, vát dưới, khe dài
        t=[(q*y,z) for y,z in((.235,.03),(.235,-.34),(.15,-.47),(.11,-.44),(.19,-.32),(.19,.03))];c=B.dun(t,2.871,3.6,'x',vat=.006)
        k2=B.tru(c,B.dun(B.lo(3.06,3.44,-.20,.075),*sorted((q*.1,q*.4))));B.ra('cang','R_pk',k2,.004,5000)
    B.ra('vo','R_pk',k,.0045,22000)
    def ray_(L1,L2,n,f):
        """Ray một mặt: f(dài1, dài2, nửa rộng, cao1, cao2) -> khối."""
        T=[f(L1,L2,.08,-.02,.04)];b=(L2-L1)/n
        T+=[f(L1+b*(i+.22),L1+b*(i+.80),.106,.03,.065) for i in range(n)]
        if B.net: B.ra('ray',M,X.noi(*T,k=.003),.004,12000)
        else: [B.ra('ray',M,t) for t in T]
    ray_(x1+.02,x2-.02,12,lambda a,b,r,u,v:B.hop(a,b,-r,r,zt+u,zt+v))
    ray_(x1+.02,x2-.02,10,lambda a,b,r,u,v:B.hop(a,b,-r,r,zb-v,zb-u))
    for q in HAI:
        ray_(x1+.14,x2-.27,8,lambda a,b,r,u,v:B.hop(a,b,*sorted((q*(.25+u),q*(.25+v))),cy-r*1.2,cy+r*1.2))
        for x in(x1+.07,x2-.17): B.ra('de_oc',M,B.hop(x-.06,x+.06,*sorted((q*.23,q*.30)),cy-.125,cy+.125,.01),.004,1500);B.oc(x,q*.30,cy,.045)
def _dai(P,d):
    """Đường gấp khúc (x,z) dày d thành đa giác kín."""
    P=[Vector(p) for p in P];T,G=[],[]
    for i,p in enumerate(P):
        a=(p-P[i-1]).normalized() if i else None;b=(P[i+1]-p).normalized() if i<len(P)-1 else None;a=a or b;b=b or a;n1,n2=Vector((-a.y,a.x)),Vector((-b.y,b.x));m=(n1+n2).normalized();k=d/2/max(m.dot(n1),.35);T.append(tuple(p+m*k));G.append(tuple(p-m*k))
    return T+G[::-1]
def bang_gap(B):
    """Báng gập: hai má kẹp ngoài đuôi thân, tay trước hai tấm hở giữa, tay sau bốn lỗ, đế báng, móc."""
    M='R_ong';kep=[(.02,.02),(.34,.06),(.56,.07),(.67,-.0),(.705,-.18),(.63,-.36),(.50,-.46),(.28,-.50),(.02,-.47)]
    L=[(-.95,-.465,-.815,.10),(-.06,-.05,-.505,.217),(.10,.015,-.475,.23)];y_=lambda x:.10+.117*(x+.95)/.89
    for q in HAI:
        y=lambda a,b:sorted((q*a,q*b))
        k=B.gop(B.loft([(x,[(q*y-.023,zt),(q*y+.023,zt),(q*y+.023,zb),(q*y-.023,zb)]) for x,zt,zb,y in L]),B.dun(kep,*y(.205,.253),vat=.008))
        k=B.tru(k,B.loft([(x,[(q*(y_(x)+.002),a),(q*(y_(x)+.2),a),(q*(y_(x)+.2),b),(q*(y_(x)+.002),b)]) for x,a,b in((-.90,-.56,-.62),(-.87,-.52,-.67),(-.80,-.49,-.69),(-.20,-.255,-.455),(-.13,-.26,-.41),(-.10,-.29,-.37))]))   # mảng lõm dọc tay
        t=lambda *bd,n=12:B.tien(sorted((q*a,r) for a,r in bd),(.456,0,-.124),'y',n)
        B.ra('tay',M,k,.004,12000)
        B.ra('vanh',M,t((.24,.18),(.268,.18),(.276,.17)),.003,3000);B.ra('chot','R_pk',t((.26,.105),(.318,.105),(.33,.09),n=6) if not B.net else X.dun(X.luc(.456,-.124,.108),*y(.26,.33),'y',.008),.003,2500)
    B.ra('ngang',M,B.hop(-.98,-.88,-.12,.12,-.80,-.44,.012),.004,1500)
    k=B.dun([(-.09,-.41),(-.13,-.47),(-.13,-.76),(-.09,-.82),(.09,-.82),(.13,-.76),(.13,-.47),(.09,-.41)],-2.34,-.90,'x')
    for x in(-2.068,-1.775,-1.469,-1.176): k=B.tru(k,B.tien([(-.4,.1),(.4,.1)],(x,0,-.635),'y',12))
    B.ra('tay_sau',M,k,.0045,14000)
    k=B.dun([(-.15,-.45),(-.15,-.41),(-.115,-.375),(.115,-.375),(.15,-.41),(.15,-.45)],-1.98,-.87,'x',vat=.01)                       # nắp trên
    if B.net: B.khe(k,X.hop(-1.93,-.92,-.2,.2,-.40,-.396,.001))
    B.ra('nap',M,k,.004,4000)
    k=B.dun([(-2.637,-.498),(-2.61,-.433),(-2.41,-.44),(-2.31,-.48),(-2.297,-1.09),(-2.41,-1.497),(-2.424,-1.56),(-2.583,-1.55),(-2.61,-1.478)],-.2,.2,vat=.028)
    k=B.gop(k,B.dun([(-2.655,-.47),(-2.625,-.405),(-2.52,-.40),(-2.52,-.47)],-.17,.17,vat=.01))
    if B.net: B.khe(k,*[X.hop(-2.7,-2.55,-.17,.17,-.62-.085*i,-.612-.085*i,.001) for i in range(10)])
    B.ra('de',M,k,.0045,10000)
    for q in HAI: B.oc(-2.47,q*.2,-.62,.045,.018);B.oc(-2.47,q*.2,-.80,.04,.018)
    B.ra('chan_moc',M,B.dun([(-2.35,-.78),(-2.12,-.78),(-2.224,-.951),(-2.22,-1.178),(-2.26,-1.46),(-2.38,-1.46)],-.09,.09,vat=.012),.004,3000)
    B.ra('moc',M,B.dun(_dai([(-2.318,-1.30),(-2.31,-1.60),(-2.20,-1.74),(-2.067,-1.85),(-1.92,-1.885),(-1.775,-1.892),(-1.61,-1.83),(-1.475,-1.748),(-1.385,-1.62),(-1.325,-1.44)],.105),-.078,.078,vat=.016),.004,8000)
def bang_co_dinh(B):
    M='R_nhua';s=lambda zt,vb,zb,w:mc2(zt,zb,w*.55,(w,vb),(w,zb+.12),w*.6)
    A=[(-3.06,-.30,-.40,-1.66,.205),(-2.55,-.255,-.345,-1.485,.21),(-2.1,-.218,-.30,-1.30,.205),(-1.14,-.15,-.20,-.90,.188),(-.73,-.164,-.215,-.73,.184),(-.34,-.025,-.12,-.60,.19),(.05,.07,.0,-.565,.205)]
    D=lambda a,b,z:a+(b-a)*(-.25-z)/1.26                                                              # đường nghiêng của đế báng: x ở z = -0,25 và ở z = -1,51
    than_=lambda g=0:B.loft([(x,s(a+g,b+g,c-g,w+g)) for x,a,b,c,w in A],.03);bien=lambda a,b,c,d:[(D(a,b,.1),.1),(D(c,d,.1),.1),(D(c,d,-1.9),-1.9),(D(a,b,-1.9),-1.9)]
    k=B.tru(than_(),B.dun(bien(-4,-4,-2.70,-2.49),-.5,.5))
    for q in HAI:
        y=lambda a,b:sorted((q*a,q*b));k=B.tru(k,B.dun([(-2.184,-.547),(-1.731,-.449),(-1.677,-.822),(-2.09,-.924)],*y(.158,.4)))
        k=B.gop(k,B.dun([(-1.99,-.49),(-1.92,-.475),(-1.86,-.88),(-1.93,-.90)],*y(.13,.185)))                                      # gân đứng trong hốc
    k=B.tru(k,B.dun(H.vtron(.145,6,0,-.15),-.10,.2,'x'),B.dun(H.vtron(.085,10,0,-.42),-.10,.2,'x'))
    B.ra('bang',M,k,.0055,34000)
    B.ra('lo','D',B.dun(H.vtron(.14,6,0,-.15),-.11,-.09,'x'),.005,200);B.ra('lo','D',B.dun(H.vtron(.08,8,0,-.42),-.11,-.09,'x'),.005,200)
    k=B.giao(than_(.008),B.dun(bien(-2.95,-2.80,-2.715,-2.505),-.5,.5))
    for i in range(8):
        z=-.52-.098*i;k=B.tru(k,*[B.hop(D(-2.87,-2.72,z),D(-2.77,-2.62,z),*sorted((q*.185,q*.4)),z-.024,z+.024) for q in HAI])
    B.ra('de','R_op2',k,.0045,14000)
    P=_dai([(-2.10,-1.24),(-2.17,-1.42),(-2.14,-1.51),(-1.97,-1.46),(-1.92,-1.35),(-1.96,-1.18)],.034);B.ra('khoen','R_pk',B.dun(P,-.024,.024,vat=.006),.003,2500)
def _noi(T,z): T=sorted(T);return float(np.interp(z,[a for a,_ in T],[b for _,b in T]))
def _tay(B,S_,T_,Z,w,vs,vt,ws,wt,bo=.025):
    """Tay cầm: nối các lát ngang; S_, T_ là biên sau và biên trước [(z,x)]; w(z) nửa dày."""
    L=[]
    for z in Z:
        a,b,q=_noi(S_,z),_noi(T_,z),w(z);L.append((z,[(a,-q*ws),(a+vs,-q),(b-vt,-q),(b,-q*wt),(b,q*wt),(b-vt,q),(a+vs,q),(a,q*ws)]))
    return B.loft_z(L,bo)
def cam_goc(B):
    S_=[(-.60,.165),(-.705,.25),(-.833,.262),(-.93,.225),(-1.09,.125),(-1.265,.022),(-1.42,-.055),(-1.57,-.092),(-1.70,-.08),(-1.80,-.02),(-1.86,.05)]
    T_=[(-.60,.665),(-.715,.69),(-.86,.703),(-.90,.69),(-1.15,.545),(-1.40,.43),(-1.57,.388),(-1.71,.40),(-1.80,.456),(-1.86,.44)]
    k=_tay(B,S_,T_,[-.60,-.71,-.86,-.95,-1.09,-1.25,-1.41,-1.57,-1.70,-1.80,-1.86],lambda z:.19-.012*math.sin(max(0,min(1,(-z-.7)/.9))*math.pi),.10,.03,.5,.88)
    k=B.tru(k,B.dun([(-.3,-1.76),(-.02,-1.80),(.44,-1.845),(.6,-1.85),(.6,-2.1),(-.3,-2.1)],-.4,.4))
    for a,b in(((.292,-.988),(.60,-.998)),((.226,-1.111),(.53,-1.12)),((.137,-1.24),(.47,-1.251)),((.07,-1.368),(.42,-1.388)),((.017,-1.48),(.37,-1.511)),((-.0,-1.617),(.345,-1.649))):
        k=B.tru(k,*[B.dun([(a[0],a[1]+.016),(b[0],b[1]+.016),(b[0],b[1]-.016),(a[0],a[1]-.016)],*sorted((q*.162,q*.4))) for q in HAI])
    if B.net: B.khe(k,X.hop(-.2,.7,-.003,.003,-2,-.6,.001))
    B.ra('tay','R_nhua',k,.0045,26000)
    for q in HAI: B.oc(.52,q*.184,-.79,.036);B.oc(.2,q*.183,-1.565,.034)
def cam_ar(B):
    S_=[(-.62,.13),(-.78,.20),(-.87,.225),(-1.0,.19),(-1.13,.125),(-1.28,.055),(-1.50,-.06),(-1.65,-.12),(-1.79,-.16),(-1.86,-.13),(-1.95,-.05)]
    T_=[(-.62,.70),(-.78,.73),(-.92,.76),(-1.04,.80),(-1.16,.65),(-1.28,.59),(-1.37,.636),(-1.42,.61),(-1.49,.51),(-1.70,.42),(-1.80,.40),(-1.88,.436),(-1.95,.43)]
    k=_tay(B,S_,T_,[-.62,-.78,-.90,-1.03,-1.16,-1.28,-1.37,-1.43,-1.50,-1.65,-1.79,-1.88,-1.95],lambda z:.215-.055*max(0,min(1,(-z-.80)/.35)),.09,.04,.45,.78)
    k=B.tru(k,B.dun([(-.4,-1.80),(-.13,-1.86),(.43,-1.955),(.6,-1.96),(.6,-2.2),(-.4,-2.2)],-.4,.4))
    k=B.tru(k,B.dun([(.30,-.5),(.30,-.80),(.42,-.88),(1.0,-.92),(1.0,-.5)],-.145,.145))                                             # hốc chữ U
    P=[(.235,-1.09),(.545,-1.15),(.48,-1.43),(.335,-1.765),(-.055,-1.715),(.035,-1.38)]
    k=B.gop(k,*[B.dun(P,*sorted((q*.13,q*.170)),vat=.008) for q in HAI])
    if B.net:                                                                                          # hạt nhám nổi trên hai má, nền giữa các hạt tối
        E=X._canh(X.pg(P).buffer(-.022));g=k;n=2*math.pi/.048
        def hat(x,z): return (.5+.5*np.cos((x+z*X.F(.55))*X.F(n)))*(.5+.5*np.cos((z-x*X.F(.55))*X.F(n)))
        def trong(x,y,z): return X._sdf2(E,x.ravel(),z.ravel())[:,None,:]
        def f(x,y,z): return g.f(x,y,z)-X.F(.016)*hat(x,z)*np.clip(-trong(x,y,z)/X.F(.008),0,1)*np.clip((np.abs(y)-X.F(.12))/X.F(.02),0,1)
        k=X.S(f,k.lo-.016,k.hi+.016)
        def nen(x,y,z): return np.maximum(np.maximum(g.f(x,y,z)-X.F(.0035),X.F(.13)-np.abs(y)),trong(x,y,z))
        B.ra('nham','R_nham',X.S(nen,g.lo-.01,g.hi+.01),.004,60000)
    B.ra('tay','R_nhua',k,.0045,90000)
def dau_tron(B):
    x=XM;B.ra('vanh','R_op',B.vo([(x-.152,RN),(x-.04,RN),(x-.036,RN-.008),(x-.028,RN-.008),(x-.024,RN),(x+.022,RN),(x+.03,RN-.01)],[(x-.152,.091),(x-.002,.091),(x-.001,.082),(x+.03,.086)]),.003,6000)
    B.ra('long','D',B.tien([(x-.02,.084),(x+.004,.084)]),.004,300)
def dau_noi_dai(B):
    x=XM;bd=[(-.148,.134),(-.13,.142),(-.02,.142),(-.01,.134),(.03,.134),(.035,.146),(.09,.146),(.10,.131),(.86,.131),(.87,.150),(1.0,.150),(1.01,.139),(1.24,.139),(1.255,.128)]
    k=B.vo([(x+a,r) for a,r in bd],[(x-.148,.0925),(x+.02,.0925),(x+.025,.085),(x+1.255,.085)])
    if B.net: B.khe(k,*[X.hop(x-.12+i*.022,x-.113+i*.022,-.3,.3,-.3,.3,.001) for i in range(4)],X.hop(x+1.10,x+1.107,-.3,.3,-.3,.3,.001))
    B.ra('ong','R_pk',k,.004,14000);B.ra('long','D',B.tien([(x+.9,.087),(x+.95,.087)]),.004,300)
def dau_mo_vit(B):
    x=7.62;r,g=.184,.166;b=[(x,r-.01),(x+.012,r)]
    for i in range(3): b+=[(x+a+i*.09,v) for a,v in((.09,r),(.094,g),(.116,g),(.12,r))]
    B.ra('co','R_pk',B.tien(b+[(x+.52,r),(x+.62,.145)],n=12),.0035,12000)
    for q in(1,-1):
        R=lambda x_,w,z1,z2,d=0:(x_,[(-w,q*z1),(w,q*z1),(w*.94,q*z2),(-w*.94,q*z2)])
        k=B.loft([R(8.05,.12,.04,.155),R(8.22,.17,.036,.158),R(8.98,.44,.045,.107)],.006)
        k=B.giao(k,B.dun([(8.0,-.6),(8.90,-.6),(8.90,-.43),(8.955,-.2),(8.972,0),(8.955,.2),(8.90,.43),(8.90,.6),(8.0,.6)],-.5,.5,'z'))      # mép miệng cong
        for i in range(4):
            j=i-1.5;a=j*.19;c,s=math.cos(a),math.sin(a);P=[(8.58+u*c-v*s,j*.147+u*s+v*c) for u,v in((-.26,-.024),(.26,-.034),(.26,.034),(-.26,.024))];k=B.tru(k,B.dun(P,*sorted((q*.082,q*.3)),'z'))
        B.ra('la','R_pk',k,.0035,16000)
    B.ra('day','D',B.hop(8.16,8.24,-.14,.14,-.05,.05),.005,200)
def dau_rang_cua(B):
    x=7.62;R,r,n=.214,.135,10
    B.ra('co','R_pk',B.tien([(x,.160),(x+.015,.178),(x+.17,.178),(x+.185,.203),(x+.255,.203),(x+.26,.19),(x+.275,.19),(x+.28,R),(x+.33,R)],n=8 if not B.net else 12),.0035,9000)
    k=B.vo([(x+.31,R),(x+1.10,R)],[(x+.31,r),(x+1.10,r+.01)],n=20)
    for i in range(3):
        c=8.13+i*.16;P=[(c+a*.042,b) for a,b in((-1,-.08),(-.5,-.12),(.5,-.12),(1,-.08),(1,.08),(.5,.12),(-.5,.12),(-1,.08))];k=B.tru(k,B.dun(P,-.4,-.1),B.dun(P,.1,.4),B.tien([(.1,.05),(.4,.05)],(c,0,0),'z',8))
    for i in range(n):                                                                                  # mười khe chữ V để lại mười răng nhọn
        a=2*math.pi*(i+.5)/n;t=math.pi/n;u=lambda f,p:(p*math.cos(a+f),p*math.sin(a+f))
        if i<n//2: k=B.tru(k,_nem(B,x+.95,x+1.105,a,R,t))
    B.ra('than','R_pk',k,.0035,30000);B.ra('day','D',B.tien([(x+.30,.14),(x+.345,.14)]),.005,300)
def _nem(B,x1,x2,a,R,t):
    """Nêm chữ V xuyên tâm (hai răng đối diện một lượt), đỉnh ở x1, mở rộng tới x2."""
    h=R*math.tan(t)
    if not B.net:
        o=H.dun([(x1,0),(x2+.02,h*1.13),(x2+.02,-h*1.13)],-.4,.4,'z');o.data.transform(Matrix.Rotation(a,4,'X'));return o
    E=X._canh(X.pg([(x1,0),(x2+.02,h*1.13),(x2+.02,-h*1.13)]));c,s=X.F(math.cos(a)),X.F(math.sin(a))
    def f(x,y,z):
        v=y*c+z*s;ax,ay=X.F(x2-x1),X.F(h);return (np.abs(v)*ax-(x-X.F(x1))*ay)/np.sqrt(ax*ax+ay*ay)
    return X.S(f,[x1,-.4,-.4],[x2+.02,.4,.4])
def kinh_thuoc(B):
    """Thước ngắm sau: đế ôm ray, hai má che, thanh trượt bậc thang, lá có lỗ ngắm, núm chỉnh."""
    M='R_pk';t=[(-.12,.365),(.12,.365),(.17,.315),(.17,.19),(.1325,.19),(.1325,.286),(-.1325,.286),(-.1325,.19),(-.17,.19),(-.17,.315)]
    k=B.dun(t,.854,1.88,'x',vat=.006);B.khe(k,*([X.hop(.9,1.85,*sorted((q*.1,q*.2)),.245,.25,.001) for q in HAI] if B.net else []));B.ra('de',M,k,.004,8000)
    for q in HAI: B.ra('ma',M,B.dun([(.869,.33),(.869,.482),(1.016,.674),(1.10,.69),(1.189,.685),(1.30,.60),(1.389,.528),(1.748,.505),(1.762,.33)],*sorted((q*.078,q*.125)),vat=.01),.0035,6000)
    B.ra('truot',M,B.dun([(1.02,.35),(1.02,.44),(1.30,.515),(1.42,.495),(1.42,.455),(1.60,.48),(1.60,.44),(1.74,.455),(1.74,.35)],-.082,.082,vat=.006),.0035,4000)
    k=B.dun([(-.06,.44),(-.06,.60),(-.03,.645),(.03,.645),(.06,.60),(.06,.44)],1.06,1.14,'x',vat=.008);B.ra('la',M,B.tru(k,B.tien([(.9,.034),(1.3,.034)],(0,0,.575),n=8)),.003,4000)
    k=B.tien([(-.18,.082),(-.172,.095),(-.11,.095)],(1.10,0,.49),'y',10)
    if B.net: k=X.cat(k,X.hop(1.02,1.18,-.2,-.166,.483,.497,.001),.003)
    B.ra('num',M,k,.003,4000)
    for q in HAI: B.oc(1.68,q*.168,.25,.03)
TL=dict(cam_ar=(.82,(.47,0,-.62),(.47,0,-.62)),dau_mo_vit=(.80,(7.62,0,0),(XM-.15,0,0)),dau_rang_cua=(.80,(7.62,0,0),(XM-.15,0,0)),kinh_thuoc=(.80,(1.367,0,.291),(1.99,0,ZR)),bang_co_dinh=(1,(0,0,0),(.28,0,0)))
MON=dict(op=dict(goc=op_goc,gan=op_gan,ray=op_ray),cam=dict(goc=cam_goc,ar=cam_ar),bang=dict(gap=bang_gap,co_dinh=bang_co_dinh),dau=dict(tron=dau_tron,noi_dai=dau_noi_dai,mo_vit=dau_mo_vit,rang_cua=dau_rang_cua),kinh=dict(thuoc=kinh_thuoc))
def _mon(lop_,c,l):
    def f(): k=TL.get(f'{c}_{l}',(1,(0,0,0),(0,0,0)));MON[c][l](lop_(_goc(khop.CHO.get(c) or CHO_THEM[c]),*k))
    return f
PK={c:{l:_mon(Nhe,c,l) for l in d} for c,d in MON.items()}
NET={**{f'{c}_{l}':_mon(Net,c,l) for c,d in MON.items() for l in d},**{f.__name__.rstrip('_'):(lambda f=f:f(Net())) for f in(than_may,nap_tiep_dan,nut_khoa,nut_che_do,hop_co,chot_bang,vong_co,co_,khoa_nong,nong,ong_dan,op_tren)}}
CAU_HINH={'mac_dinh':[],'bom_gan':['bang_co_dinh','op_gan','cam_ar','kinh_thuoc','dau_rang_cua'],'ray':['op_ray','kinh_holo','dau_mo_vit'],'giam_thanh':['bang_co_dinh','kinh_phan_xa','dau_giam_thanh']}
TEN_MO='Khóa nòng lùi, ốp đẩy tới, gập báng'
THAO=dict(nap_tiep_dan=(0,0,-.55),nut_khoa=(0,-.4,0),nut_che_do=(.5,0,-1.45),hop_co=(-.35,0,-.5),chot_bang=(-.35,0,.75),cam=(-.5,0,-1.4),vong_co=(.1,0,-1.0),co=(.15,0,-1.8),khoa_nong=(0,0,1.2),ray=(0,0,.6),nong=(1.6,0,.75),ong_dan=(1.0,0,-1.4),op_tren=(.4,0,1.5),op=(.5,0,-1.0),bang=(-1.5,0,0),dau=(2.1,0,.75),kinh=(0,0,1.1))
MO=dict(khoa_nong=(-.62,0,0),op=(.62,0,0),nut_che_do=(.62,0,0),nap_tiep_dan=dict(tam=(1.925,0,-.535),truc=(0,1,0),xoay=-20),bang=dict(tam=(.456,0,-.124),truc=(0,1,0),xoay=152))
# chỗ của từng món trong ảnh mẫu: điểm trên món (tọa độ súng khi đã lắp) và điểm ảnh
BAY={'bang_co_dinh':((.30,0,-.28),(294.5,386)),'bang_gap':((.45,-.33,-.115),(318,209)),'cam_ar':((.36,0,-1.2),(233,528)),'kinh_thuoc':((1.99,0,.42),(482,165)),'kinh_holo':((1.99,0,.6),(618,168)),'kinh_phan_xa':((1.99,0,.5),(742,212)),
     'op_gan':((5.465,0,ZO),(1104,222)),'op_ray':((5.16,0,-.19),(1031,316)),'dau_noi_dai':((8.32,0,0),(1207,355)),'dau_giam_thanh':((8.5,0,0),(1196,437)),'dau_mo_vit':((8.15,0,0),(1160,522)),'dau_rang_cua':((8.05,0,0),(1131,599)),
     'op_goc':((3.6361,-.2482,-.1787),(700,400)),'cam_goc':((1.3097,-1.8245,-.3889),(450,420)),'dau_tron':((6.7731,1.5195,-.6938),(1020,449))}      # ba món đang lắp trên thân trong ảnh: điểm trên tia nhìn, giữ món đúng chỗ lắp
# Máy ảnh của ảnh mẫu, chiếu song song. Góc giải từ độ dốc của 12 cạnh dọc nòng, độ dốc cạnh ngang và độ dẹt của miệng nòng: lệch 32,5, chúc 20,7.
ANH_MAU=dict(co=(1344,756),yaw=32.5,pitch=20.7,xa=1500.0,nhin=(3.9,0,0),a=(7.8,0,0),b=(0,0,0),pa=(1024.8,449.0),pb=(439.32,317.16),luoi=(-.4,8.0,-2.0,.8),den=((3.9,0,0),9.0))
# Mốc kiểm góc máy: điểm ảnh đọc trên ảnh mẫu phóng 8 đến 12 lần; tọa độ x, z đo trên lưới, y lấy theo bề dày ước lượng của súng thật (không có số đo hãng).
MOC=[((7.8,0,0),(1026,449),'tâm miệng nòng'),((7.71,0,-.368),(1018.7,478.8),'tâm mặt đầu ống đạn'),((.456,-.25,-.124),(462.5,341.9),'tâm núm chốt báng'),
     ((.926,-.234,-.389),(498.1,371.2),'vít sau hông thân máy'),((1.481,-.234,-.388),(540,380.6),'vít giữa hông thân máy'),((7.50,0,.364),(1004.2,415),'mép trước đỉnh đầu ruồi')]

"""Khẩu 13: súng trường bullpup vỏ nhựa ô-liu (tên làm việc AUG; tên trong game đặt sau).
Lượt 3 (25/12/2026): dựng lại kiểu mặt vát theo chuẩn khớp (khung mục 7, khop.py), chi tiết mảnh in từ bản nét (NET). Dáng và số đo đọc
từ ảnh mẫu của riêng khẩu này (thiet-ke-2/sung/20-khau/anh-mau/13-aug.png, 1344 x 756) qua máy ảnh ANH_MAU.
x = 0 gần đuôi báng, z = 0 là trục nòng, bên phải súng là -Y, 1 = 100 mm. Dài 790 mm với nòng đang lắp trong ảnh.
Lượt 4 (26/12/2026): góc máy ảnh mẫu đo lại trên thân là 35,5/19,5 (trước khai 38/17,8), nên y và z nhân TI_LE lúc ra khối; các số trong tệp vẫn là số đọc cũ.
Mặt cắt thân là "mái nhà": đỉnh hẹp, hai mái dốc rộng, gờ hông, rồi thân dưới thụt vào. Vỏ ô-liu và khối nhôm trước dùng chung mặt cắt này.
Bộ phận gốc: vo, than_may, dai_ray, ray (bỏ khi lắp kính liền quai), khoa_nong, tay_keo, co, chot_an, nut_bang, lay_bang (lẫy nhả băng, tách khỏi báng 26/12/2026 để cử động được).
Hai băng "rỗng" không phải phụ kiện để lắp chơi: chúng thay băng trong lúc hết đạn, để hoạt ảnh thay đạn không vứt đi một băng còn đầy.
Chỗ gắn: Mount_Optic (giữa ray), Mount_Barrel (mặt trước thân nhôm, chỗ riêng của khẩu: nòng thay nhanh), Mount_Muzzle (miệng nòng, dời theo
nòng đang lắp), Mount_Stock (mặt sau vỏ trước), Mount_Mag (miệng ổ băng đạn, nằm trong báng như súng thật).
Không làm: hai tay cầm dưới nòng (chủ dự án bỏ 25/12/2026), chữ và ký hiệu trên thân.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang đọc từ các mặt nhìn về trước của ảnh ba phần tư, sai số vài mm.
- Kính liền quai hạ thấp hơn ảnh 14 mm và chân dày hơn, theo luật "kính nằm sát ray". Mặt kính của nó là kính đục, không nhìn xuyên qua được.
- Nhựa trong của băng đạn là màu in (đạn vẽ dưới lớp nhựa), không trong thật. Đạn vẽ một hàng như ảnh mẫu.
- Băng 42 viên dài hơn ảnh vẽ (ảnh vẽ hai băng trong dài gần bằng nhau).
- Vỏ ô-liu ở mặt hông tối hơn ảnh khoảng 20/255 dưới đèn của phòng chụp; mặt mái khớp trong 15, riêng mái vỏ trước tối hơn 24.
- Lớp so với ảnh mẫu: ba nòng rời không mang chụp lửa (ảnh vẽ có), vì chụp lửa là món riêng.
- Báng rời trong ảnh vẽ nhỏ bằng khoảng 0,82 lần báng trên thân; ở đây lấy cỡ của báng trên thân.
- Đầu ngắm nhỏ trên ba nòng rời dời tới trước 15 mm so với ảnh để không đâm vào mũi ray.
- Mặt trái không có trong ảnh: dựng theo súng thật cùng loại (nắp che bên trái, tay kéo bên trái, không cửa thoát vỏ)."""
from kit import *
import math
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X      # bản nhẹ (lưới vào game) và bản nét (chỉ để in chi tiết)
TEN_KHAU='Khẩu 13: súng trường bullpup vỏ ô-liu (AUG)';DAI=7.9
LOP='truong'
TI_LE=1.043                                    # số đọc khi còn khai góc máy 38/17,8 đổi sang góc đo trên thân 35,5/19,5: nhân y và z lúc ra khối, x giữ nguyên
X_NG=4.90                                      # mặt trước thân nhôm, chỗ cắm nòng
MIENG=dict(chuan=7.36,dai=7.90,vua=6.68,ngan=6.05)   # x mặt miệng nòng của từng nòng (chụp lửa mặc định dài thêm 0,54)
X_BG=2.13                                      # mặt sau vỏ trước, chỗ nối báng
O_DAN=(1.735,-.63)                             # tâm miệng ổ băng đạn (x, z)
KHOP=dict(dan=dict(sau=.50*TI_LE,rong=(.35,.115*TI_LE)),bang=dict(sau=.006,rong=(.31*TI_LE,.262*TI_LE)),nong=dict(sau=.36,rong=(.25*TI_LE,.124*TI_LE)))
DIEM={'Mount_Optic':(3.39,0,.31),'Mount_Muzzle':(MIENG['chuan'],0,0),'Mount_Mag':(O_DAN[0],0,O_DAN[1]),'Mount_Stock':(X_BG,0,-.15),'Mount_Barrel':((X_NG,0,0),(1,0,0),(0,0,1)),
      'Grip':(2.85,0,-.95),'SupportHand':(4.2,0,-.33),'MuzzlePoint':(MIENG['chuan'],0,0),'EjectPoint':(1.7,-.2,.04),'AimPoint':(1.6,0,.73)}
_g=lambda p:(p[0],p[1]*TI_LE,p[2]*TI_LE)
DIEM={t:(_g(p[0]),)+tuple(p[1:]) if isinstance(p[0],tuple) else _g(p) for t,p in DIEM.items()}
DIEM_THEO={'nong':{l:{'Mount_Muzzle':(x,0,0),'MuzzlePoint':(x,0,0)} for l,x in MIENG.items()}}      # điểm gắn dời theo món đang lắp
CHO_THEM={'nong':'Mount_Barrel'}
TEN_CHO=dict(nong='Nòng thay nhanh')
LAP_DUOC=dict(nong=['chuan','dai','vua','ngan'],kinh=['lien','holo','phan_xa','cham_do_ong','cham_do_nho','cham_do_hop','lang_kinh','lang_tru','ong_ngan','hai_nac'],
              dau=['loe','chup_lua','giam_thanh','ham_giat'],dan=['trong','trong_dai','den','trong_rong','trong_dai_rong'],bang=['oliu','luoi','ma'])
MAC_DINH=dict(nong='chuan',dau='loe',dan='trong',bang='oliu')
KIEM_KHOP_CHO={f'dan_{l}':'ổ băng đạn nằm trong báng như súng thật, nên băng không chạm thân; báng luôn có mặt (MAC_DINH)' for l in LAP_DUOC['dan']}
VAT_LIEU_RIENG={'R_oliu':dict(ten='Olive Drab Polymer',kieu='nhua',mau='6F6D5B'),'R_than':dict(ten='Black Anodized Receiver',kieu='thep',mau='676866'),
 'R_ray':dict(ten='Black Anodized Rail',kieu='thep',mau='565A5B'),'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='5D5F5F'),'R_khi':dict(ten='Gas Regulator',kieu='thep',mau='747677'),'R_kinh_vo':dict(ten='Scope Housing',kieu='thep',mau='454745'),'R_den':dict(ten='Black Polymer',kieu='nhua',mau='3D4043'),
 'R_kinh':dict(ten='Coated Lens',kieu='trong',mau='1D2C38',mo=.95),'R_trong':dict(ten='Smoke Clear Polymer',kieu='nhua',mau='7F7D76'),'R_gan':dict(ten='Smoke Clear Rib',kieu='nhua',mau='98968E'),
 'R_vo':dict(ten='Brass Case',kieu='thep',mau='CDAE66'),'R_dau':dict(ten='Copper Bullet',kieu='thep',mau='B8703A'),
 'R_vo_mo':dict(ten='Brass Behind Plastic',kieu='nhua',mau='A08A58'),'R_vo_sang':dict(ten='Brass Highlight Behind Plastic',kieu='nhua',mau='C4AC74'),'R_dau_mo':dict(ten='Copper Behind Plastic',kieu='nhua',mau='8F5E40'),'R_long':dict(ten='Inside Shadow',kieu='nhua',mau='55534D'),'R_lo_xo':dict(ten='Spring Behind Plastic',kieu='nhua',mau='8B897F'),
 'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='1B1C1B'),'R_ranh_oliu':dict(ten='Olive Groove Shadow',kieu='nhua',mau='2B2A24')}
O,A,R,T,N='R_oliu','R_than','R_ray','R_nong','R_den'

# ---------------- phép dựng nhỏ ----------------
def cat(*nua):
    """Mặt cắt đối xứng (y,z) từ nửa phải [(nửa dày, cao)] kể từ đỉnh xuống đáy."""
    return [(-w,z) for w,z in nua]+[(w,z) for w,z in nua[::-1]]
def _Y(P,y1,y2,vat=0): return H.dun(P,y1,y2,'y',vat)
def _dua(o,m,goc=1.5,k=TI_LE):
    n,h=H.don(o,.0015,goc);assert h==0,f'{h} cạnh hở'
    o.data.transform(Matrix.Diagonal((1,k,k,1)));return them(o,m)
def _tron(bd,tam,truc,n=8,**kw):
    """Khối tròn trục y hay z: ép sẵn chiều kia để sau khi nhân TI_LE vẫn tròn."""
    o=H.tien(bd,tam,truc,n,**kw);i=2 if truc=='y' else 1
    for v in o.data.vertices: v.co[i]=tam[i]+(v.co[i]-tam[i])/TI_LE
    return o
def _doi(o,f):
    """Sửa từng đỉnh của khối: f(co) đổi tại chỗ."""
    for v in o.data.vertices: f(v.co)
    return o
MAI=((.065,.14),(.26,-.06))                    # mái dốc của báng: đỉnh và gờ hông (nửa dày, cao)
MAI_TRUOC=((.13,.155),(.25,-.075))              # mái dốc của khối nhôm trước
def tren_mai(p,n1,n2,mai=MAI,ben=-1):
    """Khối lăng trụ nằm trên mái dốc: p = [(x, t)], t = 0 ở đỉnh mái, 1 ở gờ hông; dày từ n1 tới n2 theo pháp tuyến mái."""
    (w0,z0),(w1,z1)=mai;L=math.hypot(w1-w0,z1-z0);ny,nz=(z0-z1)/L,(w1-w0)/L;k=len(p)
    V=[(x,ben*(w0+(w1-w0)*t+ny*n),z0+(z1-z0)*t+nz*n) for n in(n1,n2) for x,t in p]
    return H._ob(V,[tuple(range(k)),tuple(range(k,2*k))]+[(i,(i+1)%k,k+(i+1)%k,k+i) for i in range(k)])
def _cheo(o,x):
    """Góc dưới của mép x chéo về trước, theo đường gioăng đen trên ảnh."""
    def f(c):
        if abs(c.x-x)<.03: c.x+=max(0,-.075-c.z)*.9
    return _doi(o,f)
def nd(bang,v):
    """Nội suy thẳng trong bảng [(v, giá trị)] xếp giảm dần theo v."""
    for (a,p),(b,q) in zip(bang,bang[1:]):
        if a>=v>=b: return p+(q-p)*(a-v)/(a-b)
    return bang[0][1] if v>bang[0][0] else bang[-1][1]
def _nut(x,y,z,r,cao,n=8,ben=(-1,1),pha=.006):
    """Đầu chốt tròn trên một hay hai hông, chân chìm vào thân."""
    return [_tron([(-.03,r),(cao-pha,r),(cao,r-pha)],(x,q*y,z),'y',n,dau=q) for q in ben]
def _quanh(P,f):
    """Món đo trên ảnh theo tọa độ súng; trừ điểm gắn P để món nằm quanh gốc (0,0,0) như chuẩn khớp. Dao khoét đi theo."""
    def g():
        k=len(bo_nay());f();M=Matrix.Translation(-Vector(P))
        for o in bo_nay()[k:]:
            o.data.transform(M)
            for md in o.modifiers:
                if md.type=='BOOLEAN' and md.object: md.object.data.transform(M)
    g.__doc__=f.__doc__;return g
# ---------------- vỏ trước: mái, khung dưới liền tay cầm và vòng cò ----------------
CAM=[(2.13,-.17),(2.13,-.41),(2.3,-.405),(2.58,-.36),(2.71,-.35),(2.82,-.39),(2.875,-.47),(2.86,-.57),(2.72,-.74),(2.65,-.88),(2.59,-1.05),(2.55,-1.3),(2.59,-1.36),
     (3.07,-1.415),(3.2,-1.4),(3.34,-1.31),(3.52,-1.13),(3.97,-.6),(4.12,-.45),(4.28,-.365),(4.44,-.335),(4.6,-.325),(4.58,-.19),(3.42,-.19),(3.34,-.17)]
LO=[(3.14,-.65),(2.86,-1.15),(2.88,-1.22),(2.95,-1.265),(3.2,-1.27),(3.33,-1.215),(3.9,-.55),(3.925,-.48),(3.89,-.4),(3.82,-.355),(3.3,-.35),(3.29,-.64)]
S_VO=lambda w,z:cat((w,z),(.26,-.06),(.26,-.15),(.16,-.21))
def _vo():
    o=_cheo(H.loft([(X_BG,S_VO(.065,.142)),(2.175,S_VO(.14,.195)),(3.335,S_VO(.14,.195))]),3.335)
    k=_Y(CAM,-.135,.135,.04);k=H.tru(k,_Y(LO,-.3,.3),*[H.loft([(q*.105,LO),(q*.17,H._thu(LO,-.045))],'y') for q in(-1,1)])      # lỗ tay cầm, mép vát hai mặt
    o=H.gop(o,k)
    return H.tru(o,H.dun(cat((.054,.068),(.138,-.022),(.138,-.145)),2.0,2.2,'x'))                                              # hốc đầu khóa nòng ở mặt sau
CO=[(3.27,-.3),(3.53,-.3),(3.5,-.4),(3.5,-.5),(3.52,-.61),(3.49,-.635),(3.4,-.62),(3.33,-.64),(3.27,-.6)]
# ---------------- thân nhôm ----------------
KHE=((3.89,4.265),(4.31,4.69))
def _khe_mai(x1,x2): return H.cham([(x1-.02,.17),(x2,.17),(x2,.46),(x1-.02,.46)],.035)
def _than_may():
    f=lambda z,g=0,k=1:cat((.13*k-g,z-g+.02),(.13*k-g,.155-g),(.25*k-g,-.075),(.205*k-g,-.2+g),(.15*k,-.215+g))
    o=_cheo(H.loft([(3.345,f(.16)),(4.6,f(.16)),(4.88,f(.115,0,.86)),(4.905,f(.1,-.004,.84))]),3.345)
    o=H.gop(o,_Y([(4.57,-.18),(4.57,-.2),(4.62,-.31),(4.86,-.32),(4.89,-.2),(4.88,-.18)],-.14,.14,.02))                        # cằm dưới
    return H.tru(o,*[tren_mai(_khe_mai(a,b),-.05,.06,MAI_TRUOC,q) for a,b in KHE for q in(-1,1)],_lo_nong(),_lo_khi())
def _lo_nong(): return H.tien([(4.54,.118),(5.4,.118)],n=12)                                                                    # dao khoét ổ cắm nòng ở mặt trước thân
def _lo_khi(): return H.tien([(4.79,.085),(5.4,.085)],(0,0,-.15),n=8)                                                          # và ổ ống trích khí
def _dai_ray():
    """Dải đen dưới ray, mũi dốc có khoen dây đeo."""
    r=lambda z:cat((.142,z),(.142,.1))
    o=H.loft([(2.16,r(.18)),(2.28,r(.275)),(4.56,r(.275)),(4.93,cat((.125,.1),(.125,.06)))])
    o=H.gop(o,_Y([(4.46,.2),(4.46,.32),(4.57,.32),(4.95,.15),(5.02,.115),(5.02,.06),(4.9,.07)],-.1,.1,.014))
    q=[(4.65,.21),(4.67,.355),(4.70,.375),(4.90,.285),(4.915,.25),(4.88,.13)];o=H.gop(o,H.tru(_Y(q,-.022,.022,.006),_Y(H._thu(q,.026),-.1,.1)))
    return H.tru(o,_lo_nong())
def _khoa_nong():
    s=lambda k:cat((.05*k,.055*k),(.13*k,-.026),(.13*k,-.135))
    return H.loft([(1.27,s(.94)),(1.285,s(1)),(2.14,s(1))])
def than_sung(co):
    """co: chỗ gắn nào đang có món. Kính liền quai thay luôn ray (như súng thật); nòng là món riêng, thân trống thì dựng tạm nòng chuẩn để kiểm khớp."""
    bo('vo');_dua(_vo(),O)
    bo('co');_dua(_Y(CO,-.055,.055,.02),N)
    bo('chot_an');_dua(H.hop(3.06,3.17,-.185,.185,-.36,-.26,.014),O)                                                             # nút an toàn ngang
    bo('nut_bang');_dua(_Y([(2.09,-.165),(2.27,-.165),(2.27,-.275),(2.13,-.275),(2.09,-.225)],-.21,.21,.012),N)
    bo('than_may');_dua(_than_may(),A)
    f=cat((.144,.19),(.144,.169),(.264,-.075),(.219,-.2),(.15,-.229));_dua(_cheo(H.dun(f,3.322,3.352,'x'),3.337),N)             # gioăng đen giữa vỏ và khối nhôm
    f=[(y*.86,z) for y,z in cat((.146,.14),(.146,.165),(.268,-.075),(.222,-.21),(.15,-.228))];_dua(H.tru(H.dun(f,4.86,4.884,'x'),_lo_nong(),_lo_khi()),N)   # gioăng mép trước
    bo('dai_ray');_dua(_dai_ray(),R)
    if co.get('kinh')!='lien': bo('ray');khop.ray(2.34,4.44,DIEM['Mount_Optic'][2],R)
    bo('khoa_nong');_dua(_khoa_nong(),T)
    bo('tay_keo');_dua(H.gop(H.hop(4.40,4.50,.2,.33,-.03,.09,.012),_tron([(.3,.05),(.40,.05),(.41,.042)],(4.45,0,.03),'y',8)),N)   # tay kéo bên trái
    bo('lay_bang');_dua(_Y([(1.0,-.6),(1.01,-.75),(1.09,-.8),(1.27,-.71),(1.27,-.56),(1.1,-.6)],-.065,.065),N)                     # lẫy nhả băng ngay sau ổ băng đạn, ấn lên là nhả; nằm dưới báng nên cùng chỗ với cả ba báng
    if 'nong' not in co: bo('nong_tran');nong('chuan')

# ---------------- báng: cả nửa sau của súng, có ổ băng đạn và đường chạy khóa nòng ----------------
SAU=[(.14,.1),(.1,.01),(.04,-.05),(-.06,-.09),(-.15,-.095),(-.22,-.092),(-.44,-.035),(-.84,.06),(-1.1,.125),(-1.16,.17),(-1.2,.25)]   # đường lưng đế báng: (cao, x)
S_BG=lambda d=0:cat((.065-d*.3,.14-d),(.104-d*.5,.1-d),(.1625-d*.8,.04-d*.8),(.26-d,-.06),(.26-d,-.15),(.16,-.21))
S_DUOI=lambda d=0:cat((.065-d*.3,.14-d),(.0931-d*.5,.1-d),(.1361-d*.8,.04-d*.8),(.2-d,-.05),(.2-d,-.15),(.157,-.21))                                                  # gờ hông mờ dần về đuôi
DUOI=[(-.06,-.17),(0.0,-.44),(.1,-.86),(.17,-1.12),(.25,-1.2),(.62,-1.215),(.65,-1.17),(.55,-1.05),(.57,-.98),(.65,-.92),(.88,-.75),(1.03,-.65),(1.24,-.575),(1.32,-.62),(1.36,-.69),(2.0,-.585),(2.09,-.54),(2.134,-.43),(2.134,-.17)]
CUA=[(1.33,.2),(2.03,.2),(2.03,.66),(1.99,.72),(1.33,.72)];AP_MA=[(.36,.2),(1.12,.2),(1.16,.32),(1.04,.86),(.36,.86)]
def _ep_sau(o,x0=0.):
    """Ép đầu sau của khối theo đường lưng, hết ảnh hưởng ở x = 0,45."""
    def f(c): c.x+=nd(SAU,c.z)*max(0,min(1,1-(c.x-x0)/.45))
    return _doi(o,f)
def _thuon(o):
    """Thân dưới của báng mỏng dần xuống mũi."""
    def f(c):
        c.y*=1-.22*max(0,min(1,(-.6-c.z)/.6))
        if c.x>2.05 and c.z<-.3: c.y*=.8                      # góc trước dưới của hộp ổ băng vát vào
    return _doi(o,f)
def _bang(m,ap_ma=True,oc=(8,6)):
    o=_ep_sau(H.loft([(.05,S_DUOI()),(.32,S_BG()),(2.134,S_BG())]))
    o=H.gop(o,_thuon(_Y(DUOI,-.155,.155,.03)))
    o=H.tru(o,H.dun(cat((.054,.068),(.138,-.022),(.138,-.145)),.62,2.3,'x'),H.hop(1.385,2.085,-.115,.115,-1.,-.12),H.hop(2.0,2.3,-.055,.055,-.42,-.14),tren_mai(CUA,-.09,.05))     # đường chạy khóa nòng, ổ băng đạn, khe đầu báng, cửa thoát vỏ
    if ap_ma: o=H.tru(o,*[tren_mai(AP_MA,-.013,.05,MAI,q) for q in(-1,1)])                                                     # mảng lõm áp má
    _dua(o,m)
    L=_nut(.2,.155,-.43,.047,.024,oc[0])+_nut(1.25,.15,-.52,.036,.013,oc[1])+_nut(.3,.12,-1.12,.027,.016,5)
    for k in L: _dua(k,R)
def _dem_mong():
    """Đế cao su mỏng của báng ô-liu."""
    q=_ep_sau(H.loft([(0,S_DUOI(.004)),(.062,S_DUOI(-.004))]))
    P=[(x,z) for z,x in SAU[5:]]+[(.31,-1.205),(.21,-1.12),(.14,-.86),(.03,-.44),(-.03,-.15)];_dua(H.gop(q,_thuon(_Y(P,-.161,.161,.012))),N)
def bang_oliu(): _bang(O);_dem_mong()
def bang_luoi():
    """Báng nhựa đen, đuôi dày có lưới chữ X khoét hai bên."""
    _bang(N,oc=(6,5));lui=lambda z,d:(nd(SAU,z)+d,z);zs=[-.2-.18*i for i in range(6)];x1,x2=-.17,-.025
    q=_ep_sau(H.loft([(-.21,S_DUOI()),(.046,S_DUOI(-.003))]))
    o=_Y([lui(z,-.22) for z in(-.15,-1.1,-1.2)]+[(.27,-1.215)]+[lui(z,.03) for z in(-1.1,-.15)],-.165,.165);o=H.gop(o,q)
    khuon=[lui(zs[0],x1),lui(zs[-1],x1),lui(zs[-1],x2),lui(zs[0],x2)];o=H.tru(o,*[_Y(khuon,b*.115,b*.3) for b in(-1,1)])
    G=[]
    for b in(-1,1):
        for k in(0,1):
            P=[lui(z,(x1,x2)[(i+k)%2]) for i,z in enumerate(zs)];w=.016;y=b*.150
            for a,c in zip(P,P[1:]):
                d=Vector((c[0]-a[0],c[1]-a[1])).normalized();n=Vector((-d.y,d.x))*w;a_,c_=Vector(a)-d*.012,Vector(c)+d*.012;G.append(_Y([tuple(a_+n),tuple(c_+n),tuple(c_-n),tuple(a_-n)],b*.108,y))
    _dua(_thuon(H.gop(o,*G)),N)
def bang_ma():
    """Báng ô-liu có yên áp má đen ôm liền mái và hai hông, nâng hạ bằng núm."""
    _bang(O,False);_dem_mong()
    yen=H.loft([(.44,cat((.08,.235),(.292,.02),(.292,-.17),(.27,-.2))),(.47,cat((.085,.25),(.3,.03),(.3,-.17),(.275,-.2))),(1.13,cat((.085,.25),(.3,.03),(.3,-.17),(.275,-.2))),(1.34,cat((.085,.25),(.3,.03),(.3,-.06),(.28,-.09))),(1.6,cat((.08,.235),(.292,.025),(.292,-.01),(.275,-.03)))])
    luoi=H.giao(_Y([(.44,-.1),(1.16,-.1),(1.0,-.55),(.93,-.62),(.72,-.62),(.64,-.55)],-.4,.4,.0),H.dun(cat((.3,-.05),(.3,-.17),(.205,-.27),(.19,-.7)),0,2,'x'))
    o=H.gop(yen,luoi);o=H.tru(o,H.dun(cat((.055,.13),(.25,-.06),(.25,-.15),(.147,-.21),(.147,-.9)),.2,1.9,'x'),H.dun(cat((.07,.205),(.278,-.02),(.278,-.3)),1.2,1.9,'x'))
    o=H.tru(o,*[_Y(H.cham([(.795,-.255),(.865,-.255),(.865,-.585),(.795,-.585)],.022),q*.178,q*.4) for q in(-1,1)])                  # rãnh trượt
    _dua(o,N)
    for k in _nut(.83,.17,-.36,.07,.055,8): _dua(k,T)

# ---------------- nòng thay nhanh ----------------
def nong(l):
    """Chuôi, cổ nòng, ống trích khí dưới nòng, tai bản lề giống nhau; khác nhau ở chiều dài ống nòng. Kết thúc bằng cổ nòng chuẩn."""
    x=MIENG[l];o=H.tien([(4.55,.108),(4.565,.122),(4.9,.122),(4.903,.127),(5.47,.127),(5.49,.102),(5.7,.102),(5.71,.089),(x-.156,.085),(x-.15,.095/TI_LE),(x-.012,.095/TI_LE),(x,.086/TI_LE)],n=12)
    L=[H.tien([(4.80,.089),(5.32,.089),(5.33,.08)],(0,0,-.15),n=10),_Y([(4.9,-.18),(4.9,-.325),(4.95,-.35),(5.04,-.31),(5.05,-.18)],-.07,.07,.012)]
    if l!='chuan': L.append(_Y([(5.03,.08),(5.03,.225),(5.05,.24),(5.1,.262),(5.17,.262),(5.21,.24),(5.24,.225),(5.24,.185),(5.21,.17),(5.21,.08)],-.062,.062,.01))   # đầu ngắm nhỏ
    if l=='dai': L+=[H.tien([(7.36,.09),(7.37,.115),(7.47,.115),(7.48,.09)],n=12),_Y([(7.375,-.07),(7.345,-.225),(7.465,-.225),(7.46,-.07)],-.035,.035,.008)]
    o=H.tru(H.gop(o,*L),H.tien([(x-.1,.05),(x+.1,.05)],n=10))
    if l!='chuan': o=H.tru(o,H.hop(5.0,5.3,-.022,.022,.236,.4))                                                                  # khe ngắm
    _dua(o,T);_dua(H.tien([(x-.098,.049),(x-.09,.049)],n=10),'D')
    _dua(H.tien([(5.322,.07),(5.345,.07),(5.35,.084),(5.375,.084),(5.38,.074),(5.395,.074),(5.40,.084),(5.43,.084),(5.435,.062),(5.455,.06),(5.46,.034),(5.49,.03)],(0,0,-.15),n=8),'R_khi')   # nút chỉnh khí
def dau_loe():
    """Chụp lửa sáu khe của ảnh mẫu: món mặc định của đầu nòng."""
    r=khop.CO_NONG[LOP][0]
    o=H.tien([(x,q*TI_LE) for x,q in((-.15,.102),(-.138,.12),(.01,.12),(.02,.1),(.05,.1),(.058,.113),(.44,.107),(.45,.121),(.528,.121),(.54,.109))],n=12)
    o=H.tru(o,H.tien([(-.3,r-khop.LAN),(.002,r-khop.LAN),(.0021,.05),(.45,.05),(.4501,.062),(.8,.066)],n=12))
    dao=[]
    for a in range(0,360,60): d=H.hop(.085,.375,-.024,.024,.058,.3);d.data.transform(Matrix.Rotation(math.radians(a+15),4,'X'));dao.append(d)
    _dua(H.tru(o,*dao),T,k=1)                                  # cỡ lỗ theo cổ nòng chuẩn nên không nhân lúc ra khối

# ---------------- băng đạn (đo theo góc trên sau của băng, rồi dời về gốc) ----------------
DX,DZ=1.43,-.17
B_SAU=[(0,0),(-.028,-.46),(-.03,-.72),(0,-1.03),(.08,-1.46),(.1,-1.55)];B_TR=[(.64,-.06),(.615,-.46),(.61,-.7),(.645,-.94),(.75,-1.38),(.77,-1.46)]
DAI42=[(.23,-2.0)],[(.90,-1.89)]               # điểm cuối thêm của băng 42 viên
def _mep(dai): return (B_SAU+DAI42[0],B_TR+DAI42[1]) if dai else (B_SAU,B_TR)
def _tai(z,mep):
    for (x1,z1),(x2,z2) in zip(mep,mep[1:]):
        if z1>=z>=z2: return x1+(x2-x1)*(z1-z)/(z1-z2)
    return mep[0][0] if z>mep[0][1] else mep[-1][0]
def _o(q): return (DX+q[0],DZ+q[1])
def _L(P): return [_o(q) for q in P]
def _gan(z,S_,Q,d): a,b=_tai(z,S_)-d,_tai(z+.06,Q)+d;return _L([(a,z-.013),(a,z+.013),(b,z+.073),(b,z+.047)])
def _de(S_,Q): (a,z),(b,w)=S_[-1],Q[-1];return _L([(a-.025,z+.05),(b+.015,w+.04),(b+.04,w-.04),(b-.03,w-.085),(a+.03,z-.075),(a-.015,z-.035)])
def _dan(nhua,gan,dai=False,den=False,rong=False):
    S_,Q=_mep(dai);o=_Y(_L(S_+Q[::-1]),-.1,.1,.022);zc=S_[-1][1]
    zs=[z for z in(-.72,-.88,-1.04,-1.20,-1.36,-1.52,-1.68,-1.84) if z>zc+.1]
    o=H.tru(o,H.hop(DX+.035,DX+.58,-.074,.074,DZ-.13,DZ+.2))
    if den:
        D=[]
        for q in(-1,1):
            for a,b in((-.66,-.92),(-.99,-1.22),(-1.29,-1.45)):
                for t1,t2 in((.36,.66),(.76,1.2)): D.append(_Y(H.cham(_L([(_tai(z,S_)*(1-t)+_tai(z,Q)*t,z+.06*t) for t,z in((t1,a),(t2,a),(t2,b),(t1,b))]),.018,(0,1,2,3) if t2<1 else (0,3)),q*.088,q*.3))
        o=H.tru(o,*D);o=H.gop(o,_Y(_L([(_tai(-.6,S_)-.006,-.6),(_tai(-.6,Q)+.006,-.55),(_tai(-.6,Q)+.006,-.59),(_tai(-.6,S_)-.006,-.64)]),-.108,.108,.006),*[_Y(_gan(z,S_,Q,.006),-.1065,.1065,.004) for z in(-.955,-1.255)])
    else: o=H.gop(o,*[_Y(_gan(z,S_,Q,.005),-.1085,.1085,.004) for z in zs])
    o=H.gop(o,*[H.dun([(q*.099,DZ-.05),(q*.099,DZ+.008),(q*.07,DZ+.03),(q*.05,DZ+.03),(q*.074,DZ-.05)],DX+.012,DX+.3,'x') for q in(-1,1)])      # hai môi kẹp
    _dua(o,nhua);_dua(_Y(_de(S_,Q),-.12,.12,.016),N)
    if rong: _dua(H.hop(DX+.05,DX+.565,-.068,.068,DZ-.075,DZ-.035,.008),N);return                                                     # hết đạn: tấm nâng đã lên tới miệng băng
    _dua(H.tien([(.045,.044),(.055,.048),(.33,.047),(.365,.036),(.39,.035)],(DX,0,DZ-.018),n=8),'R_vo');_dua(H.tien([(.385,.032),(.45,.031),(.52,.022),(.56,.007)],(DX,0,DZ-.018),n=8),'R_dau')
def dan_trong(): _dan('R_trong','R_gan')
def dan_trong_dai(): _dan('R_trong','R_gan',True)
def dan_den(): _dan(N,N,False,True)
def dan_trong_rong(): _dan('R_trong','R_gan',rong=True)
def dan_trong_dai_rong(): _dan('R_trong','R_gan',True,rong=True)

# ---------------- kính liền quai (dựng quanh gốc: giữa mặt ray; đáy đế ngồi lên dải đen khi ray đã tháo) ----------------
ZK=.42                                          # trục ống kính cao trên mặt ray
def kinh_lien():
    d=lambda L:[(x-.63,.06+(z-.105)*.726 if z>.105 else z*.57) for x,z in L];n=12
    o=H.dun(cat((.09,.075),(.112,.055),(.112,-.08)),-.65,.62,'x')
    o=H.gop(o,*[_Y(H.cham([(x-.63,-.08),(x-.355,-.08),(x-.355,.045),(x-.63,.045)],.016,(2,3)),-.172,.172,.01) for x in(.03,.77)])     # hai chân kẹp dày
    sau=_Y([(-1.013,.337),(-.90,.25),(-.79,.15),(-.71,.06),(-.675,-.02),(-.49,-.02),(-.505,.06),(-.555,.15),(-.643,.25),(-.734,.341)],-.088,.088,.014)          # càng sau cong
    truoc=_Y(d([(.56,.50),(.68,.39),(.85,.25),(1.04,.10),(1.10,.05),(1.32,.05),(1.32,.10),(1.18,.16),(1.03,.29),(.82,.41),(.76,.47)]),-.088,.088,.014)   # càng trước dốc
    ong=H.tien([(-1.65,.156),(-1.632,.172),(-1.585,.172),(-1.57,.153),(-1.03,.153),(-.87,.123),(.16,.123),(.18,.114)],(0,0,ZK),n=n)
    nums=[_tron([(.09,.072),(.155,.072),(.168,.062)],(-.35,0,ZK),'z',10),_tron([(-.165,.066),(-.09,.066)],(-.35,0,ZK),'z',8),_tron([(.09,.086),(.165,.086),(.17,.07),(.208,.07),(.216,.062)],(-.35,0,ZK),'y',10,dau=-1)]
    vau=_Y([(-.01,ZK+.1),(.01,ZK+.158),(.13,ZK+.158),(.15,ZK+.1)],-.036,.036,.008)
    q=[(.42,.10),(.46,.19),(.50,.195),(.63,.12),(.63,.085),(.60,.04)];khoen=H.tru(_Y(q,-.022,.022,.006),_Y(H._thu(q,.030),-.1,.1))
    o=H.gop(o,sau,truoc,ong,*nums,vau,khoen)
    o=H.tru(o,H.tien([(-.02,.09),(.5,.105)],(0,0,ZK),n=n),H.tien([(-1.9,.146),(-1.58,.128)],(0,0,ZK),n=n))
    _dua(o,'R_kinh_vo')
    for x,r in((-.012,.0895),(-1.584,.127)): _dua(H.tien([(x-.006,r),(x+.006,r)],(0,0,ZK),n=n),'R_kinh')
    for k in[p for x in(.035,.77) for p in _nut(x-.51,.168,-.02,.032,.014)]: _dua(k,'S')

NG=(X_NG,0,0);BG=DIEM['Mount_Stock'];DN=DIEM['Mount_Mag']
PK=dict(nong={l:_quanh(NG,(lambda l=l:nong(l))) for l in MIENG},bang={k:_quanh(BG,f) for k,f in dict(oliu=bang_oliu,luoi=bang_luoi,ma=bang_ma).items()},
        dan={k:_quanh(DN,f) for k,f in dict(trong=dan_trong,trong_dai=dan_trong_dai,den=dan_den,trong_rong=dan_trong_rong,trong_dai_rong=dan_trong_dai_rong).items()},kinh=dict(lien=kinh_lien),dau=dict(loe=dau_loe))
# ---------------- bản nét: lấy đúng lưới bản nhẹ, bo mép 0,6 mm rồi thêm chi tiết mảnh. Chỉ để in, không vào game ----------------
import numpy as np
def _truong(o,bo_=.006,bang=.03):
    """Trường khoảng cách có dấu của một lưới kín, làm mềm để mọi mép bo khoảng `bo_`: một S của khoi_net, nên khoét và ghép tiếp được."""
    o.data.calc_loop_triangles();V=np.array([tuple(v.co) for v in o.data.vertices],np.float32);T=[tuple(t.vertices) for t in o.data.loop_triangles];nho={}
    def f(x,y,z):
        k=(x.size,y.size,z.size,float(x.flat[0]),float(z.flat[0]))
        if k in nho: return nho[k]
        X,Y,Z=[np.asarray(a,np.float32).ravel() for a in(x,y,z)];h=float(X[1]-X[0]);d2=np.full((len(X),len(Y),len(Z)),bang*bang,np.float32);lat=np.zeros((len(X),len(Y),len(Z)+1),np.int16)
        for t in T:
            a,b,c=V[list(t)].astype(np.float64);lo=np.minimum(np.minimum(a,b),c);hi=np.maximum(np.maximum(a,b),c);i=[slice(*np.searchsorted(A,(lo[j]-bang,hi[j]+bang))) for j,A in enumerate((X,Y,Z))]
            n=np.cross(b-a,c-a);l=np.linalg.norm(n)
            if l<1e-12: continue
            # dấu: đếm số lần tia dọc z cắt mặt (lệch lưới một chút để không trúng cạnh)
            u=X[i[0]][:,None]+1.7e-5;v=Y[i[1]][None,:]+2.3e-5
            if abs(n[2])>1e-12:
                w=[((q[0]-p[0])*(v-p[1])-(q[1]-p[1])*(u-p[0])) for p,q in((a,b),(b,c),(c,a))];tr=((w[0]>0)&(w[1]>0)&(w[2]>0))|((w[0]<0)&(w[1]<0)&(w[2]<0))
                if tr.any():
                    zc=a[2]-(n[0]*(u-a[0])+n[1]*(v-a[1]))/n[2];p,q=np.where(tr);np.add.at(lat,(p+i[0].start,q+i[1].start,np.searchsorted(Z,zc[p,q])),1)
            px,py,pz=X[i[0]][:,None,None],Y[i[1]][None,:,None],Z[i[2]][None,None,:]
            if not(px.size and py.size and pz.size): continue
            n=n/l;kc=(px-a[0])*n[0]+(py-a[1])*n[1]+(pz-a[2])*n[2];trong=np.ones(kc.shape,bool);D=np.full(kc.shape,1e9,np.float32)
            for p,q in((a,b),(b,c),(c,a)):
                e=q-p;m=np.cross(n,e);trong&=((px-p[0])*m[0]+(py-p[1])*m[1]+(pz-p[2])*m[2])>=0
                s_=np.clip(((px-p[0])*e[0]+(py-p[1])*e[1]+(pz-p[2])*e[2])/(e@e),0,1);D=np.minimum(D,(px-p[0]-s_*e[0])**2+(py-p[1]-s_*e[1])**2+(pz-p[2]-s_*e[2])**2)
            D=np.where(trong,kc*kc,D);S_=d2[i[0],i[1],i[2]];np.minimum(S_,D,out=S_)
        d=np.sqrt(d2);d[(np.cumsum(lat[:,:,:-1],2)&1)==1]*=-1
        from scipy.ndimage import gaussian_filter
        nho.clear();nho[k]=gaussian_filter(d,bo_/h*.8);return nho[k]
    return X.S(f,V.min(0),V.max(0))
def _khac(x,r,w=.011,sau=.012): return X.tien([(x-w/2,r+.05),(x+w/2,r+.05)],trong=[(x-w,r-sau),(x+w,r-sau)],bo=0)        # rãnh vòng quanh trục nòng
def _vach(P,y1,y2,w=.011):
    """Rãnh mảnh vẽ theo đường (x,z) trên mặt hông, từ y1 tới y2."""
    from shapely.geometry import LineString
    return X.dun(LineString(P).buffer(max(w,.0105)/2,quad_segs=4),y1,y2,'y',.001)
def _vien(x,z,r,y,w=.011,q=-1):
    """Rãnh tròn quanh một chốt hay ốc trên hông."""
    return X.dun(X.tron(x,z,r+max(w,.0105)/2).difference(X.tron(x,z,r-max(w,.0105)/2)),q*y,q*(y+.1),'y',.001)
def _nham(vung,y,buoc=.034):
    """Vân nhám: hạt tối nhỏ xếp chéo trong một vùng (x,z), ở hai hông chỗ |y| lớn hơn y, có đường viền."""
    E=X._canh(X.pg(vung));k=2*math.pi/buoc;b=np.array(vung)
    def f(x,yy,z):
        d=X._sdf2(E,x.ravel(),z.ravel())[:,None,:];hat=(.5-np.sin((x+z)*k*.7)*np.sin((x-z)*k*.7))*.012
        return np.maximum(np.minimum(np.maximum(d+.012,hat),np.abs(d)-.005),y-np.abs(yy)).astype(np.float32)
    return X.S(f,(b[:,0].min(),-.3,b[:,1].min()),(b[:,0].max(),.3,b[:,1].max()))
def S_hop(L):
    """Hợp nhiều vùng thành một vùng (chỉ để giới hạn lớp in)."""
    return X.S(lambda x,y,z:np.minimum.reduce([np.broadcast_to(c.f(x,y,z),(x.size,y.size,z.size)) for c in L]).astype(np.float32),np.min([c.lo for c in L],0),np.max([c.hi for c in L],0))
def _nhan(s,k=TI_LE):
    """Nhân y, z của một vùng chi tiết như khối nhẹ."""
    if k==1: return s
    q=np.array([1,k,k]);return X.S(lambda x,y,z:s.f(x,y/k,z/k),np.array(s.lo)*q,np.array(s.hi)*q)
def _net(ten,ranh=(),them_=(),lop=(),mau='R_ranh',o=.0045,tg=26000,P=None,k=TI_LE):
    """Bản nét của bộ phận `ten`: mỗi khối bản nhẹ một khối nét. ranh: rãnh, đường ghép (lớp tối mỏng nằm đúng trên mặt khối đầu).
    lop: [(mã chất, vùng, dày)] lớp màu trên khối đầu (đạn nhìn qua nhựa trong). P: món đo theo tọa độ súng, dời chi tiết về gốc."""
    def g():
        dich=(lambda s:_nhan(s,k).doi(*[-v for v in P])) if P else (lambda s:_nhan(s,k))
        for i,ob in enumerate(kit_.PARTS[ten]):
            s=_truong(ob);n=len(ob.data.polygons);co_=o if max(s.hi-s.lo)>.6 else .003
            if i==0:
                for m,vung,day in([(mau,S_hop(list(ranh)),.0035)] if ranh else [])+list(lop):
                    v=dich(vung);X.M(ten+'_'+m,m,X.S(lambda x,y,z,b=s,v=v,d=day:np.maximum(np.abs(b.f(x,y,z)+.001)-d,v.f(x,y,z)).astype(np.float32),s.lo,s.hi),co_,200000 if lop else 40000)
            X.M(f'{ten}_{i}',ob['chat'],s,co_,tg if n>250 else 7000)
        for m,t in them_: X.M(ten+'_them',m,dich(t),.002,500)
    return g
_ven=lambda P:list(P)+[P[0]]
def _z(t,mai=MAI): return mai[0][1]+(mai[1][1]-mai[0][1])*t
def _tm(P,mai=MAI): return [(x,_z(t,mai)) for x,t in P]
def _oc(x,y,z,r,q=-1,m='D'):
    """Lỗ sẫm giữa đầu ốc."""
    return (m,X.tien([(-.01,r),(.0015,r)],(x,q*y,z),'y',bo=.001) if q>0 else X.tien([(-.0015,r),(.01,r)],(x,q*y,z),'y',bo=.001))
_B=[_vach([(.33,-.21),(2.2,-.21)],-.4,-.150,.012),_vach([(.33,-.21),(2.2,-.21)],.150,.4,.012)]                                    # chân gờ hông
_NAP=[_vach(_ven(_tm(CUA)),.05,.4,.012)]                                                                                        # nắp che cửa thoát vỏ bên trái
_OC_BG=[('D',X.tien([(-.004,.016),(.004,.016)],(.2,q*.177,-.43),'y',bo=.001)) for q in(-1,1)]+[('D',X.tien([(-.004,.014),(.004,.014)],(1.25,q*.164,-.52),'y',bo=.001)) for q in(-1,1)]+[('D',X.tien([(-.006,.020),(.006,.020)],(.14,q*.137,.066),'y',bo=.001)) for q in(-1,1)]
def _vien_dan(dai,rong=False):
    """Đạn nhìn qua nhựa trong: vỏ đồng, vệt sáng, đầu đạn; và phần lòng băng sẫm phía sau. rong: băng đã hết đạn, chỉ còn tấm nâng ở trên và lò xo kéo dài."""
    S_,Q=_mep(dai);V,Sg,D=[],[],[];z=-.29;cuoi=S_[-1][1]+.36          # đáy băng là lò xo và tấm nâng, không có đạn
    while z>cuoi:
        a=_tai(z,S_)+.05;e=_tai(z,Q);k=(e-a-.05)/.52;g=.09*(-.2-z)/1.3;p=lambda t,h:_o((a+t*k-h*g*.3,z+h+t*g*.9))
        V.append(X.dun([p(0,-.034),p(.295,-.034),p(.33,-.02),p(.372,-.02),p(.372,.02),p(.33,.02),p(.295,.034),p(0,.034)],-.4,.4,'y',.001));Sg.append(X.dun([p(.012,.004),p(.29,.004),p(.29,.022),p(.012,.022)],-.4,.4,'y',.001))
        D.append(X.dun([p(.372,-.021),p(.44,-.019),p(.52,-.004),p(.52,.004),p(.44,.019),p(.372,.021)],-.4,.4,'y',.001));z-=.0815
    y=X.hop(-9,9,-.1035,.1035,-9,9,.0005);g=lambda L:X.S((lambda h:lambda x,y_,z_:np.maximum(h.f(x,y_,z_),y.f(x,y_,z_)))(S_hop(L)),S_hop(L).lo,S_hop(L).hi)
    long=X.dun(_L([(a+.035,b-.13) if i==0 else (a+.035,b+(.1 if i==len(S_)-1 else 0)) for i,(a,b) in enumerate(S_)]+[(a-.035,b+(.1 if i==0 else -.1 if i==len(Q)-1 else 0)) for i,(a,b) in enumerate(Q[::-1])]),-.4,.4,'y',.001)
    doc=lambda t:_vach(_L([(_tai(z,S_)*(1-t)+_tai(z,Q)*t,z+.06*t) for z in np.linspace(-.72,S_[-1][1]+.06,8)]),-.4,.4,.018)
    tru_vung=lambda a,b:X.S(lambda x,y_,z_:np.maximum(a.f(x,y_,z_),-b.f(x,y_,z_)),a.lo,a.hi)                                         # vệt sáng nằm cạnh vỏ đồng, không chồng lên
    gan=('R_gan',g([doc(t) for t in(.07,.29,.51,.73)]),.0130)
    if rong:
        zs=np.arange(-.30,S_[-1][1]+.10,-.085);lx=[_o((_tai(z,S_)*(1-t)+_tai(z,Q)*t,z)) for i,z in enumerate(zs) for t in((.16,) if i%2 else (.80,))]
        nang=[_o((a+t,z)) for a,t,z in((_tai(-.2,S_),.06,-.13),(_tai(-.2,Q),-.06,-.13),(_tai(-.2,Q),-.06,-.24),(_tai(-.2,S_),.06,-.24))]
        return [('R_long',g([long]),.0030),('R_lo_xo',g([_vach(lx,-.4,.4,.020)]),.0060),('R_den',g([X.dun(nang,-.4,.4,'y',.001)]),.0060),gan]
    return [('R_long',g([long]),.0030),('R_vo_mo',tru_vung(g(V),S_hop(Sg)),.0060),('R_dau_mo',g(D),.0060),('R_vo_sang',g(Sg),.0060),gan]
NET=dict(
 vo=_net('vo',[_vach([(2.2,-.21),(3.36,-.21)],y1,y2,.012) for y1,y2 in((-.4,-.150),(.150,.4))]+[_vach([(3.34,-.19),(3.46,-.205),(4.57,-.205)],y1,y2,.010) for y1,y2 in((-.4,-.10),(.10,.4))],mau='R_ranh_oliu'),
 than_may=_net('than_may',[_vach([(3.42,-.075),(4.86,-.075)],y1,y2,.008) for y1,y2 in((-.4,-.2),(.2,.4))],[('T',X.tien([(-.008,.028),(.008,.028)],(4.73,q*.142,-.255),'y',bo=.002)) for q in(-1,1)]+[('D',X.tien([(-.010,.014),(.010,.014)],(4.73,q*.142,-.255),'y',bo=.001)) for q in(-1,1)]),
 dai_ray=_net('dai_ray',(),[('D',X.tien([(-.006,.018),(.006,.018)],(4.63,q*.142,.165),'y',bo=.001)) for q in(-1,1)]),
 khoa_nong=_net('khoa_nong',[_vach([(x,-.2),(x,.1)],-.4,.4,.010) for x in(1.40,1.98)],o=.003),
 co=_net('co',o=.003),
 bang_oliu=_net('pk_bang_oliu',_B+_NAP,_OC_BG,mau='R_ranh_oliu',P=BG),
 bang_luoi=_net('pk_bang_luoi',_B+_NAP,_OC_BG,P=BG),
 bang_ma=_net('pk_bang_ma',_B+_NAP,_OC_BG[2:4],mau='R_ranh_oliu',P=BG),
 dan_trong=_net('pk_dan_trong',lop=_vien_dan(False),o=.003,P=DN),dan_trong_dai=_net('pk_dan_trong_dai',lop=_vien_dan(True),o=.0033,P=DN),
 dan_trong_rong=_net('pk_dan_trong_rong',lop=_vien_dan(False,True),o=.003,P=DN),dan_trong_dai_rong=_net('pk_dan_trong_dai_rong',lop=_vien_dan(True,True),o=.0033,P=DN),lay_bang=_net('lay_bang',o=.003),
 dan_den=_net('pk_dan_den',[_vach([_o((.22,-.03)),_o((.20,-.55))],-.4,.4,.008),_vach([_o((.42,-.12)),_o((.40,-.55))],-.4,.4,.008)],P=DN,o=.004),
 dau_loe=_net('pk_dau_loe',[_khac(.035,.102)]+[_vach([(x,-.03),(x,.03)],-.3,.3,.008) for x in(-.09,-.06,-.03)],o=.003),
 kinh_lien=_net('pk_kinh_lien',[X.tien([(x-.005,.2),(x+.005,.2)],(0,0,ZK),trong=[(x-.01,r-.012),(x+.01,r-.012)],bo=0) for x,r in((-1.10,.153),(.10,.123))]+[X.tien([(-.205,.07+.03),(-.198,.07+.03)],(-.35,0,ZK),'y',trong=[(-.3,.064),(-.1,.064)],bo=0)]),
)
for _l in MIENG:
    NET['nong_'+_l]=_net('pk_nong_'+_l,[_khac(x,r) for x,r in((4.96,.127),(5.02,.127),(5.42,.127),(5.60,.102))]+([_khac(7.42,.115)] if _l=='dai' else []),
        [('D',X.tien([(-.006,.022),(.006,.022)],(4.975,q*.07,-.285),'y',bo=.001)) for q in(-1,1)],o=.004,P=NG)
CAU_HINH={'mac_dinh':[],'kinh_lien':['nong_dai','bang_ma','dan_trong_dai','kinh_lien'],'ngan':['nong_ngan','bang_luoi','dan_den','kinh_holo','dau_giam_thanh'],'vua':['nong_vua','bang_luoi','dan_den','kinh_ong_ngan','dau_ham_giat']}
TEN_CAU_HINH={'mac_dinh':'Mặc định','kinh_lien':'Nòng dài, kính liền quai','ngan':'Nòng ngắn, giảm thanh','vua':'Nòng vừa, kính ống ngắn'}
TEN_MON={'nong_chuan':'Nòng 508 mm','nong_dai':'Nòng dài','nong_vua':'Nòng vừa','nong_ngan':'Nòng ngắn','kinh_lien':'Kính liền quai','dau_loe':'Chụp lửa gốc','dan_trong':'Băng trong 30 viên','dan_trong_dai':'Băng trong 42 viên','dan_den':'Băng nhựa đen','dan_trong_rong':'Băng trong 30 viên, lúc hết đạn','dan_trong_dai_rong':'Băng trong 42 viên, lúc hết đạn',
 'bang_oliu':'Báng ô-liu','bang_luoi':'Báng đen đệm lưới','bang_ma':'Báng có yên áp má'}
THAO=dict(nong=(1.5,0,0),bang=(-1.3,0,0),dan=(-1.3,0,-1.2),kinh=(0,0,.9),khoa_nong=(-.35,0,.62),tay_keo=(0,.7,0),co=(.0,0,-1.35),chot_an=(-.1,-.5,-.1),nut_bang=(-.15,-.5,-.15),lay_bang=(-1.3,0,-.35),dau=(2.3,0,0),than_may=(.35,0,.45),dai_ray=(.35,0,.75),ray=(.35,0,1.05))
MO=dict(khoa_nong=(-.6,0,0),tay_keo=(-.6,0,0),dan=(0,0,-1.1),co=(-.05,0,0),lay_bang=dict(tam=(1.25,0,-.60),truc=(0,1,0),xoay=12))
# Máy ảnh của ảnh mẫu: lệch 35,5 độ, chúc 19,5 độ ở chỗ thân súng, gần như chiếu song song. Đo bằng răng ray trên thân (khoảng 35,4) và miệng chụp lửa (khoảng 36,6),
# đã hiệu chuẩn bằng cách chụp model ở 33, 36, 38 độ rồi đo cùng cách. Món bày xa thân trong ảnh ra khoảng 33 (miệng giảm thanh, đế băng đạn): ảnh không cùng một phối cảnh,
# nên không lấy góc ở đó cho thân. Mốc a: tâm miệng chụp lửa, b: trục nòng ở đuôi báng.
ANH_MAU=dict(co=(1344,756),yaw=35.5,pitch=19.5,xa=100.0,nhin=(3.9,0,0),a=(7.9,0,0),b=(0,0,0),pa=(990,454.3),pb=(372,306.6),luoi=(0,8,-1.6,.6),den=((3.9,0,0),9.5),vung_than=(345,285,1000,500))
MOC=[((7.9,0,0),(990,454.3),'tâm miệng chụp lửa'),((0,0,0),(372,306.6),'trục nòng ở đuôi báng'),((4.57,-.142,.295),(718.5,365),'góc trước dải ray, mặt phải'),
     ((1.36,-.155,-.69),(465.6,398),'góc sau dưới hộp ổ băng đạn, mặt phải'),((2.59,-.135,-1.36),(560,482.7),'góc sau dưới tay cầm, mặt phải'),((.62,-.12,-1.215),(412.6,433.5),'mũi móc báng, mặt phải')]
MOC=[(_g(p),a,t) for p,a,t in MOC]
_t=((3.9,0,0),(670.4085,377.9187))                            # món đang lắp trên thân trong ảnh: mốc là điểm nhìn của máy ảnh nên không bị dời
_gd=_g((DX,-.1,DZ));_b=_g((X_BG,-.26,-.06))
BAY={'nong_dai':((8.44,0,0),(1221,228.5)),'nong_vua':((7.22,0,0),(1079.5,287.5)),'nong_ngan':((6.59,0,0),(988,351)),'nong_chuan':_t,'dau_giam_thanh':((MIENG['chuan'],0,0),(1100,412)),'dau_chup_lua':((MIENG['chuan'],0,0),(1133,349)),'dau_ham_giat':((MIENG['chuan'],0,0),(1068,473)),'dau_loe':_t,
     'bang_luoi':(_b,(244,292)),'bang_ma':(_b,(185,427)),'bang_oliu':_t,'dan_trong':(_gd,(230,489.5)),'dan_trong_dai':(_gd,(344.5,519.5)),'dan_den':(_gd,(462,549)),
     'kinh_lien':(_g((-.63+3.39,-.112,.31)),(443,168)),'kinh_phan_xa':(_g((3.39,0,.31)),(735,236)),'kinh_holo':(_g((3.39,0,.31)),(607,213))}

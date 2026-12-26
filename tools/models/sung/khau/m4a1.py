"""Khẩu 12: M4A1 (tên làm việc; tên trong game đặt sau). Súng trường thân nhôm, ray trên phẳng, nòng 368 mm.
Lượt 3 (25/12/2026): dựng lại hình kiểu mặt vát theo từng cụm phóng to của ảnh mẫu, chi tiết mảnh in từ bản nét (NET).
Giữ chuẩn khớp của lượt 2 (khung mục 7, khop.py). Dáng và số đo đọc từ ảnh mẫu của riêng khẩu này
(thiet-ke-2/sung/20-khau/anh-mau/12-m4a1.png): góc máy 31/22 độ kiểm bằng sáu mốc (goc_may.py kiem: khớp nhất đúng 31/22,
sai số trung bình 1,3 px), đọc số trên từng mặt phẳng bề dày, chồng bóng dáng thân trùng 93,5%.
x = 0 ở đuôi ống đệm; miệng nòng ở x = 7,0 (700 mm, đặt cỡ theo nòng thật 368 mm). Nòng kết thúc bằng cổ nòng chuẩn lớp súng trường.
Chất: màu riêng ở VAT_LIEU_RIENG, chỉnh theo màu đo từng vùng trên ảnh mẫu; P thép sáng, D đen dùng chung.
Bộ phận gốc: ong_dem, than_tren, tay_keo, khoa_nong, nap_bui, nong, tai_trich_khi (bỏ khi lắp ốp ray, ốp khe), than_duoi, lay_chon, chot_khoa, nut_bang, co, tay_cam.
Chỗ gắn: Mount_Optic (giữa ray chuẩn trên thân), Mount_Muzzle, Mount_Mag (miệng giếng đạn), Mount_Stock (đuôi ống đệm),
Mount_Handguard (mặt trước đai ốc nòng, chỗ gắn riêng của khẩu ở CHO_THEM). Mọi phụ kiện dựng quanh gốc = điểm gắn.
Kính, đầu nòng: bộ dùng chung, chỉ ghi tên ở LAP_DUOC; vòng che ren là món đầu nòng mặc định của khẩu. Không có thước ngắm cơ
(ảnh mẫu không có), nên thân không đổi theo kính. Nhóm gắn dưới nòng: không làm (chủ dự án bỏ 25/12/2026).

Phụ kiện trong ảnh mẫu, theo thứ tự ảnh: báng hộp, báng khung, báng ngắn có hộp đệm; ốp gân tròn, ốp bốn ray có lỗ,
ốp khe gắn có ray trên; băng nhôm 30 viên, băng nhựa có cửa sổ, băng trống.

LỖI ĐÃ BIẾT (không mang sang khẩu khác):
- Bề dày ngang (trục y) là số ước theo súng thật cùng loại; ảnh ba phần tư không đo được.
- Ba ốp lót tay vượt mức 1.200 tam giác một phụ kiện: ốp gân 1.284, ốp bốn ray 1.588 (60 răng, 18 lỗ), ốp khe 1.376. Cả khẩu
  vẫn 8.102 đến 10.368, dưới trần 14.000.
- Ảnh vẽ trống đạn to và báng ngắn nhỏ so với thân (luật lắp: ảnh cho dáng, súng thật cho cỡ): trống thu đều 0,83, báng ngắn phóng đều 1,2.
- Băng nhôm và băng nhựa: phần trong giếng thẳng cho vừa lòng giếng, chỉ cong từ miệng giếng xuống (ảnh cong từ trên).
- Ray của ốp bốn ray thưa hơn ảnh (15 răng một mặt).
- Rãnh, đường ghép, vân nhám là màu in lên mặt, không có bề sâu; soi sát thì phẳng.
- Màu lệch ảnh nhiều nhất ở má báng hộp (tối hơn khoảng 24/255) và mặt trên nòng (sáng hơn khoảng 20). Thân dưới và băng nhôm
  cố ý tối hơn ảnh chừng 15 để cả khẩu một tông khi lắp.
- Lược bỏ: chữ khắc trên khóa nòng, hốc lõm và gờ viền của phần lưới dưới báng hộp, ren ở miệng nòng (vòng che ren che mất)."""
from kit import *
import math
import khop,kit as kit_
import khoi_nhe as H,khoi_net as X      # bản nhẹ (lưới vào game) và bản nét (chỉ để in chi tiết)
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
VAT_LIEU_RIENG={'R_than':dict(ten='Lower Receiver Aluminium',kieu='thep',mau='5F6164'),'R_tren':dict(ten='Upper Receiver Aluminium',kieu='thep',mau='5C5E61'),'R_nong':dict(ten='Barrel Steel',kieu='thep',mau='4E5052'),'R_ray':dict(ten='Black Anodized Rail',kieu='thep',mau='54565A'),
 'R_khe':dict(ten='Handguard Aluminium',kieu='thep',mau='5F6164'),'R_nhom':dict(ten='Magazine Aluminium',kieu='thep',mau='74787C'),'R_nhua':dict(ten='Grey Polymer',kieu='nhua',mau='505254'),
 'R_khung':dict(ten='Stock Polymer',kieu='nhua',mau='444545'),'R_den':dict(ten='Dark Polymer',kieu='nhua',mau='484949'),'R_op':dict(ten='Handguard Polymer',kieu='nhua',mau='303132'),
 'R_dong':dict(ten='Pale Brass',kieu='thep',mau='C2A878'),'R_khoa':dict(ten='Bolt Carrier',kieu='thep',mau='828688'),'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='141516')}

# ---------------- phép dựng nhỏ của tệp này ----------------
def _Y(P,y1,y2,vat=0): return H.dun(P,y1,y2,'y',vat)
def _hcn(x1,x2,z1,z2,c=0,goc=None): P=[(x1,z1),(x2,z1),(x2,z2),(x1,z2)];return H.cham(P,c,goc) if c else P
def _quay(o,do):
    """Quay một khối quanh trục nòng (độ)."""
    o.data.transform(Matrix.Rotation(math.radians(do),4,'X'));return o
def _vong(R):
    """Nối các vòng điểm ba chiều cùng số đỉnh thành khối kín (thân không vuông góc với trục nào: tay cầm)."""
    n=len(R[0]);m=len(R);return H._ob([p for r in R for p in r],[(a*n+i,a*n+(i+1)%n,(a+1)*n+(i+1)%n,(a+1)*n+i) for a in range(m-1) for i in range(n)]+[tuple(range(n)),tuple((m-1)*n+i for i in range(n))])
def _dua(o,m,goc=1.5): H.don(o,.0015,goc);return them(o,m)
# ---------------- thân ----------------
CUA=(2.585,3.355,-.005,.152)                    # cửa thoát vỏ: x1, x2, z1, z2
KHOA_Z,KHOA_Y=.075,-.024                                      # trục khóa nòng trong thân trên
RANH=[2.26+i*.1 for i in range(12)]              # rãnh răng ray thân, rộng .048, bước chuẩn 10 mm; đoạn sau (1,90 tới 2,26) phẳng như ảnh
def _ong_dem():
    o=H.tien([(0,.108),(.022,.132),(1.335,.132),(1.342,.122),(1.374,.122),(1.38,.136),(1.39,.144),(1.462,.144),(1.47,.136),(1.474,.15),(1.535,.15)],n=12)
    o=H.gop(o,_Y([(.0,-.07),(.0,-.245),(.9,-.235),(1.0,-.215),(1.30,-.18),(1.355,-.14),(1.355,-.07)],-.035,.035,.008),H.dun(H.cham([(-.06,-.21),(.06,-.21),(.06,-.05),(-.06,-.05)],.02,(0,1)),1.476,1.533,'x'))
    return H.tru(o,*[_quay(H.hop(1.36,1.415,-.017,.017,.126,.2),a) for a in range(0,360,60)],H.tien([(-.1,.05),(.014,.04)],n=8))     # khấc đai ốc khóa, lõm đuôi ống
def _than_tren():
    s=lambda zt,w,zv:[(-.08,zt),(.08,zt),(w,zv),(w,-.07),(.1,-.10),(-.1,-.10),(-w,-.07),(-w,zv)]
    o=H.loft([(1.53,s(.16,.108,.10)),(1.60,s(.19,.115,.14)),(1.68,s(.225,.115,.19)),(3.41,s(.225,.115,.19))])
    R=khop.RAY_R;ray=H.tru(H.dun([(-R+.008,.325),(R-.008,.325),(R,.317),(R,.288),(.078,.262),(.078,.2),(-.078,.2),(-.078,.262),(-R,.288),(-R,.317)],1.80,3.49,'x'),*[H.hop(x,x+.048,-.2,.2,.294,.5) for x in RANH])
    co_=H.tien([(3.34,.186),(3.432,.186),(3.437,.238),(3.455,.256),(3.638,.262),(3.655,.248),(3.657,.212),(3.69,.212),(3.71,.2)],n=16)      # cổ trước và vòng lò xo giữ ốp
    khung=_Y([(2.50,-.06),(3.395,-.06),(3.395,.185),(3.375,.212),(2.55,.212),(2.50,.17)],-.137,-.09,.014)                            # gờ dày quanh cửa thoát vỏ
    tro=H.loft([(x,H.vtron(r,12,y,z)) for x,r,y,z in((1.548,.07,-.108,.055),(1.556,.098,-.108,.055),(1.57,.108,-.108,.055),(1.69,.108,-.108,.055),(1.70,.098,-.106,.055),(1.93,.098,-.106,.055),(2.10,.090,-.088,.055),(2.32,.045,-.066,.055))])   # ống trợ đẩy, thuôn về trước
    y=(-.10,-.150,-.196);hat=H.loft([(y[2],[(2.40,.09),(2.415,.205),(2.545,.228),(2.55,.165),(2.49,.075)]),(y[1],[(2.35,.05),(2.375,.24),(2.60,.252),(2.60,.16),(2.525,.03)]),(y[0],[(2.31,.03),(2.35,.262),(2.63,.268),(2.625,.15),(2.55,.0)])],'y')      # gờ hất vỏ
    o=H.gop(o,ray,co_,khung,tro,hat)
    x1,x2,z1,z2=CUA;return H.tru(o,H.tien([(2.40,.098),(3.375,.098)],(0,KHOA_Y,KHOA_Z),n=12),_Y(_hcn(x1,x2,z1,z2,.035),-.3,0),_Y(_hcn(x1-.012,x2+.012,z1-.012,z2+.012,.04),-.3,-.128))
def _khoa_nong():
    """Khóa nòng thấy trong cửa thoát vỏ: bệ khóa có lỗ tròn và hàng khấc, khe hở, đầu khóa có rãnh móc vỏ, rồi tới buồng đạn."""
    o=H.tien([(2.41,.08),(2.42,.088),(2.885,.088),(2.892,.072),(2.935,.072),(2.942,.088),(3.155,.088),(3.16,.076),(3.18,.076),(3.185,.086),(3.365,.086)],(0,KHOA_Y,KHOA_Z),n=12)
    khac=[_Y([(x-.012,-.1),(x+.012,-.1),(x+.012,.046),(x+.005,.056),(x-.005,.056),(x-.012,.046)],-.3,-.094) for x in(2.665,2.705,2.745,2.785,2.825,2.865)]
    return H.tru(o,*khac,H.tien([(-.3,.021),(-.088,.021)],(2.70,0,.092),'y',10),_Y(_hcn(3.043,3.061,.02,.125),-.3,-.096))
def _tay_keo():
    o=H.dun([(1.655,-.205),(1.625,-.13),(1.625,.13),(1.655,.205),(1.79,.205),(1.81,.18),(1.81,-.18),(1.79,-.205)],.206,.316,'z',.014)       # nhìn từ trên: thanh ngang chữ T
    can=H.dun([(1.70,-.214),(1.905,-.214),(1.972,-.182),(1.972,-.125),(1.70,-.125)],.212,.300,'z',.016)                                    # chốt khóa bên phải, chờm ra trước
    return H.gop(o,can,H.hop(1.78,2.62,-.045,.045,.226,.276))                                                                           # thân tay kéo nằm khuất trong ray, chỉ thấy khi kéo lùi
def _nap_bui():
    o=_Y(_hcn(2.53,3.345,-.24,-.05,.03,(0,1)),-.150,-.118,.007)
    L=[_Y(_hcn(a,b,-.214,-.084,.022),-.166,-.14,.008) for a,b in((2.565,2.845),(3.01,3.305))]+[_Y(_hcn(2.902,2.952,-.205,-.085),-.174,-.14,.008),H.tien([(2.53,.016),(3.44,.016)],(0,-.152,-.045),n=8)]
    return H.gop(o,*L,*[H.tien([(a,.029),(b,.029)],(0,-.150,-.045),n=8) for a,b in((2.515,2.575),(2.80,2.86),(3.045,3.105),(3.30,3.36))])
def _nong():
    o=H.tien([(3.66,.126),(3.872,.126),(3.93,.097),(5.915,.097),(5.95,.087),(6.133,.087),(6.15,.099),(6.55,.099),(6.557,.091),(6.572,.091),(6.578,.096),(6.742,.096),(6.755,.086),(6.846,.086),(6.852,.095),(6.986,.095),(7.0,.087)],n=12)   # đoạn cuối là cổ nòng chuẩn (khop.CO_NONG['truong'])
    P=[(-.034,.236),(.034,.236),(.056,.214),(.056,.165),(.108,.10),(.132,.04),(.132,-.045),(.092,-.112),(-.092,-.112),(-.132,-.045),(-.132,.04),(-.108,.10),(-.056,.165),(-.056,.214)]    # đai: tai ôm ống khí, chân ôm nòng
    o=H.gop(o,H.dun(P,5.085,5.205,'x',.012),H.dun(P,5.44,5.575,'x',.012),H.tien([(5.19,.036),(5.46,.036)],(0,0,.176),n=8))
    return H.tru(o,H.tien([(6.89,.052),(7.1,.052)],n=10))
def _chot(x,z,r,q,d=.013): return H.tien([(-.03,r),(d-.006,r),(d,r-.008)],(x,q*.112,z),'y',10,dau=q)
def _lay_chon(): return H.gop(_chot(2.03,-.33,.058,1),_Y([(1.99,-.36),(2.05,-.36),(2.075,-.315),(2.20,-.30),(2.20,-.27),(2.05,-.285),(2.0,-.29)],.10,.150,.01))      # xoay quanh (2.03, -.33), trục y
def _chot_khoa(): return _Y([(2.56,-.10),(2.67,-.10),(2.67,-.20),(2.64,-.235),(2.64,-.40),(2.58,-.40),(2.58,-.23),(2.56,-.20)],.10,.156,.01)                              # chốt giữ khóa nòng, lật quanh trục x ở z = -.24
def _nut_bang(): return _Y(_hcn(2.572,2.648,-.445,-.310,.012),-.140,-.10,.007)                                                                                          # nút nhả băng, bấm vào theo +y
def _than_duoi():
    r=KHOP['dan']['rong'];c=DIEM['Mount_Mag'][0]
    o=_Y([(1.53,-.09),(3.43,-.09),(3.465,-.125),(3.465,-.20),(3.42,-.24),(3.34,-.25),(3.34,-.50),(1.80,-.505),(1.775,-.40),(1.69,-.325),(1.56,-.305),(1.525,-.25)],-.112,.112,.014)
    gieng=H.loft([(z,[(a,-w+.02),(a+.02,-w),(b-.045,-w),(b,-w+.045),(b,w-.045),(b-.045,w),(a+.02,w),(a,w-.02)]) for z,a,b,w in((-.80,2.655,3.345,.142),(-.13,2.665,3.345,.137))],'z')
    gieng=H.tru(gieng,_Y([(2.4,-.79),(2.655,-.79),(3.345,-.66),(3.6,-.61),(3.6,-1),(2.4,-1)],-.4,.4))                              # mép dưới giếng chếch lên phía trước
    v=lambda d:[(2.65-d,-.735),(3.345+d,-.603),(3.345+d,-.668),(2.65-d,-.800)];mieng=H.tru(_Y(v(.012),-.158,.158,.014),*[H.dun([(3.42,q*.10),(3.30,q*.2),(3.42,q*.2)],-1,0,'z') for q in(-1,1)])    # gờ loe miệng giếng
    P=[(2.06,-.46),(2.70,-.46),(2.70,-.806),(2.62,-.812),(2.22,-.842),(2.145,-.80),(2.06,-.72)];vong_=_Y(P,-.056,.056,.012)
    vong_=H.tru(vong_,_Y([(2.20,-.40),(2.61,-.40),(2.61,-.50),(2.652,-.56),(2.652,-.70),(2.615,-.772),(2.25,-.797),(2.195,-.75),(2.175,-.64)],-.3,.3))                       # vòng cò, khối dày sau cò
    # hông phải: gờ rào nút nhả băng, chốt; ba món bấm được (lẫy chọn, chốt giữ khóa nòng, nút nhả băng) là bộ phận riêng để làm hoạt ảnh
    rao=_Y([(2.755,-.235),(2.795,-.235),(2.795,-.455),(2.72,-.525),(2.55,-.525),(2.55,-.488),(2.70,-.488),(2.755,-.435)],-.153,-.10,.012)
    goc=[_chot(1.83,-.22,.045,-1),_chot(2.03,-.33,.045,-1),_chot(1.83,-.22,.036,1),H.tien([(-.05,.046),(.045,.046),(.055,.036)],(3.415,-.125,-.185),'y',10,dau=-1),H.tien([(-.05,.036),(.02,.036)],(3.425,.112,-.175),'y',8)]
    o=H.gop(o,gieng,mieng,vong_,rao,*goc);return H.tru(o,H.hop(c-r[0],c+r[0],-r[1],r[1],-1.2,DIEM['Mount_Mag'][2]+KHOP['dan']['sau']-.004))     # lòng giếng rỗng thật, đúng KHOP
CAM=[((1.80,-.455),(2.07,-.475),.100),((1.785,-.58),(2.045,-.62),.112),((1.715,-.70),(2.055,-.79),.124),((1.655,-.805),(2.045,-.885),.128),((1.605,-.89),(1.985,-.955),.128),((1.56,-.965),(2.02,-1.045),.128),((1.525,-1.03),(1.94,-1.115),.128),
     ((1.43,-1.19),(1.865,-1.285),.128),((1.385,-1.265),(1.83,-1.365),.130),((1.345,-1.325),(1.875,-1.435),.134),((1.40,-1.385),(1.80,-1.485),.112)]    # từng lát tay cầm: điểm sau, điểm trước (x, z), nửa dày
def _tay_cam():
    R=[]
    for (a,za),(b,zb),w in CAM:
        P=lambda t,y:(a+(b-a)*t,y,za+(zb-za)*t);d=b-a;u,v,k=.075/d,.10/d,.5*w
        R.append([P(0,-k),P(u,-w),P(1-v,-w),P(1,-k*.8),P(1,k*.8),P(1-v,w),P(u,w),P(0,k)])
    return _vong(R)
def than_sung(co):
    """co: chỗ gắn nào đang có món. Khẩu này không có thước ngắm cơ (ảnh mẫu không có); chỉ chân khối trích khí đổi theo ốp."""
    bo('ong_dem');_dua(_ong_dem(),'R_tren')
    bo('than_tren');_dua(_than_tren(),'R_tren')
    bo('tay_keo');_dua(_tay_keo(),'R_tren')
    bo('khoa_nong');_dua(_khoa_nong(),'R_khoa');_dua(H.tien([(-.112,.011),(-.09,.011)],(3.052,0,.072),'y',8),'P')
    bo('nap_bui');_dua(_nap_bui(),'R_tren');_dua(H.tien([(2.862,.019),(3.043,.019)],(0,-.153,-.045),n=8),'P')
    bo('nong');_dua(_nong(),'R_nong');them(H.tien([(6.892,.05),(6.9,.05)],n=10),'D')
    _dua(H.loft([(x,H.vtron(.018,8,0,z)) for x,z in((3.62,.224),(4.08,.224),(4.20,.219),(4.32,.209),(4.44,.204),(5.10,.204))]),'P')
    if co.get('op') not in('ray','khe'):         # hai ốp dài trùm qua khối trích khí nên phải bỏ chân đai, như súng thật thay khối thấp
        bo('tai_trich_khi');_dua(H.gop(_Y([(5.075,-.09),(5.215,-.09),(5.215,-.175),(5.18,-.205),(5.10,-.205),(5.075,-.18)],-.042,.042,.010),H.tien([(-.055,.026),(.055,.026)],(5.145,0,-.155),'y',8)),'S')
        _dua(H.gop(_Y([(5.445,-.09),(5.57,-.09),(5.57,-.235),(5.545,-.255),(5.465,-.255),(5.445,-.235)],-.042,.042,.010),_Y([(5.55,-.125),(5.635,-.125),(5.655,-.145),(5.655,-.195),(5.63,-.215),(5.55,-.215)],-.034,.034,.010),H.tien([(-.058,.03),(.058,.03)],(5.507,0,-.185),'y',8)),'S')
    bo('than_duoi');_dua(_than_duoi(),'R_than')
    for t,f in(('lay_chon',_lay_chon),('chot_khoa',_chot_khoa),('nut_bang',_nut_bang)): bo(t);_dua(f(),'R_than')
    bo('co');_dua(_Y([(2.245,-.47),(2.335,-.47),(2.315,-.58),(2.315,-.66),(2.335,-.715),(2.375,-.752),(2.35,-.782),(2.30,-.752),(2.262,-.69),(2.243,-.60)],-.026,.026,.009),'S')
    bo('tay_cam');_dua(_tay_cam(),'R_den')

def _quanh(P,f):
    """Món đo trên ảnh theo tọa độ súng; trừ điểm gắn P để món nằm quanh gốc (0,0,0) như chuẩn khớp. Dao khoét đi theo."""
    def g():
        k=len(bo_nay());f();M=Matrix.Translation(-Vector(P))
        for o in bo_nay()[k:]:
            o.data.transform(M)
            for md in o.modifiers:
                if md.type=='BOOLEAN' and md.object: md.object.data.transform(M)
    g.__doc__=f.__doc__;return g
# ---------------- báng (trượt trên ống đệm, gốc ở đuôi ống) ----------------
def _long_ong(o,x2,x1=.9,r=.128):
    """Lòng ống ôm ống đệm, thấy được khi báng tháo rời; lấn vào ống 0,4 mm."""
    return H.tru(o,H.tien([(x1,r),(x2+.1,r)],n=12))
def _ong_bang(x1,x2,zt,zb,w,x3,zg,k=.80,r=.155,cheo=None):
    """Ống báng: lưng vát, hông là một mặt lớn loe dần xuống gờ cao zg, cổ tròn phía trước tới x3. cheo: khối cắt vát đầu trước."""
    s=lambda d:[(-.058,zt-d),(.058,zt-d),(w*k-d,zt-.05-d*.5),(w-d,zg),(w-d,zg-.06),(w*.82-d,zb+d),(-w*.82+d,zb+d),(-w+d,zg-.06),(-w+d,zg),(-w*k+d,zt-.05-d*.5)]
    o=H.loft([(x1,s(.02)),(x1+.03,s(0)),(x2-.03,s(0)),(x2,s(.02))]);o=H.tru(o,cheo) if cheo else o;return H.gop(o,H.tien([(x2-.25,.130),(x2-.03,.130),(x2-.029,r),(x3-.018,r),(x3,r-.016)],n=12))
def _vien_de(zt,zb,w):
    """Đường viền đế báng nhìn từ sau: đỉnh thu tròn, hông thẳng, đáy vát."""
    return H.dun([(-.055,zt),(.055,zt),(.112,zt-.045),(w,zt-.13),(w,zb+.06),(w-.05,zb),(-w+.05,zb),(-w,zb+.06),(-w,zt-.13),(-.112,zt-.045)],-1,0,'x')
def bang_hop():
    o=_ong_bang(-.56,1.035,.185,-.262,.160,1.385,-.16,.76,cheo=_Y([(1.3,-.4),(.80,-.4),(.80,-.235),(1.0,.10),(1.3,.10)],-.4,.4))
    o=H.tru(o,*[_Y([(-.60,.10),(-.53,.06),(-.40,-.12),(-.49,-.30),(-.60,-.30)],q*.118,q*.4) for q in(-1,1)])      # vát chéo ở đuôi ống báng
    de_=H.gop(_Y([(-.625,.183),(-.52,.183),(-.52,-.88),(-.45,-.88),(-.44,-.905),(-.47,-.945),(-.60,-.945),(-.625,-.92)],-.142,.142,.022),_Y([(-.70,-.02),(-.665,.13),(-.62,.165),(-.62,-.92),(-.665,-.90),(-.70,-.80)],-.132,.132,.018));de_=H.giao(de_,_vien_de(.186,-.95,.143))      # tấm đế và đệm cao su
    loi=H.tru(_Y([(-.54,-.18),(.80,-.18),(.80,-.33),(.70,-.43),(.34,-.43),(.05,-.55),(-.40,-.875),(-.54,-.92)],-.032,.032,.006),_Y(_hcn(-.31,.12,-.365,-.300,.018),-.3,.3))
    gan=[_Y(P,-.072,.072,.010) for P in([(-.46,-.82),(-.36,-.88),(.09,-.565),(.38,-.45),(.38,-.36),(.02,-.49)],[(-.40,-.24),(-.355,-.24),(-.25,-.44),(-.29,-.46)],[(-.21,-.58),(-.175,-.555),(-.09,-.66),(-.13,-.69)])]     # khung chéo dưới và hai gân
    can=_Y([(.34,-.285),(.70,-.285),(.72,-.41),(.69,-.45),(.36,-.45),(.06,-.675),(.025,-.655),(.04,-.485)],-.086,.086,.014)                   # cần chỉnh chiều dài
    khoa=[_Y([(.66,-.12),(.98,-.12),(1.02,-.20),(.95,-.345),(.92,-.37),(.70,-.40),(.66,-.38)],-.108,.108,.016),_Y(_hcn(.455,.575,-.535,-.42,.012),-.045,.045,.008),H.tien([(-.125,.028),(.125,.028)],(.80,0,-.305),'y',8)]
    vong_=H.tien([(-.10,.072),(.10,.072)],(-.23,0,-.515),'y',10)
    o=H.gop(o,de_,loi,*gan,can,*khoa,vong_);o=H.tru(o,H.tien([(-.3,.040),(.3,.040)],(-.23,0,-.515),'y',8));_dua(_long_ong(o,1.385),'R_den')
def bang_khung():
    o=_ong_bang(-.49,1.0,.18,-.125,.150,1.36,.03)
    o=H.gop(o,_Y([(-.45,-.06),(.955,-.06),(.955,-.25),(.92,-.292),(.78,-.292),(.72,-.24),(.60,-.18),(-.45,-.18)],-.10,.10,.014))
    o=H.tru(o,*[_Y(_hcn(a,b,-.085,-.040,.012),q*.095,q*.4) for q in(-1,1) for a,b in((-.31,-.05),(.48,.73))])                      # khe gắn phụ kiện hai bên
    S_=[(-.575,.02),(-.548,.125),(-.50,.183),(-.44,.183),(-.44,.0),(-.405,-.40),(-.36,-.75),(-.345,-.96),(-.40,-1.03),(-.455,-1.02),(-.49,-.94),(-.495,-.50),(-.53,-.20)]
    T_=[(-.61,.0),(-.58,.115),(-.54,.155),(-.52,.12),(-.525,-.18),(-.485,-.50),(-.48,-.93),(-.45,-1.0),(-.49,-1.01),(-.522,-.94),(-.528,-.50),(-.565,-.20)]
    khung=H.tru(_Y([(-.46,-.10),(.60,-.10),(.78,-.27),(.50,-.505),(.40,-.54),(-.13,-.895),(-.17,-1.0),(-.42,-1.02),(-.42,-.40)],-.078,.078,.016),_Y(H.cham([(-.235,-.20),(.16,-.185),(.40,-.27),(-.13,-.735),(-.215,-.68)],.03),-.3,.3),_Y([(-.06,-.765),(-.025,-.80),(.225,-.61),(.19,-.575)],-.3,.3))
    o=H.gop(o,H.giao(H.gop(_Y(S_,-.150,.150,.022),_Y(T_,-.138,.138,.016)),_vien_de(.185,-1.035,.15)),khung,H.tien([(-.098,.066),(.098,.066)],(-.27,0,-.265),'y',10),_Y([(-.09,-.315),(-.075,-.275),(.18,-.155),(.46,-.165),(.43,-.245),(.30,-.268),(-.03,-.345)],-.055,.055,.012),
        _Y([(.385,-.18),(.465,-.18),(.545,-.485),(.51,-.545),(.455,-.53)],-.100,.100,.012),H.tien([(-.112,.024),(.112,.024)],(.885,0,-.225),'y',8))
    o=H.tru(o,H.tien([(-.3,.036),(.3,.036)],(-.27,0,-.265),'y',8));_dua(_long_ong(o,1.36),'R_khung')
def bang_ngan():
    n=12;A=lambda x:(x-1.045)*1.2+1.385;Z=lambda z:(z+.03)*1.2;L=lambda P:[(A(x),Z(z)) for x,z in P]            # ảnh vẽ nhỏ: phóng đều 1,2 về cỡ báng ngắn thật, miệng áp đai ốc khóa
    bao=H.tien([(A(-.10),.115),(A(-.08),.137),(A(.36),.137),(A(.365),.150),(A(.44),.150),(A(.445),.168),(A(.90),.168),(A(.915),.155)],n=n)
    bao=H.tru(bao,*[_quay(H.hop(A(-.03),A(.32),-.011,.011,.128,.3),a) for a in range(0,360,30)])                                          # rãnh dọc quanh ống sau
    yen=H.dun([(-.175,Z(-.30)),(-.155,Z(-.335)),(.155,Z(-.335)),(.175,Z(-.30)),(.175,Z(-.17)),(.135,Z(-.08)),(-.135,Z(-.08)),(-.175,Z(-.17))],A(.39),A(.87),'x',.014)
    mui=H.tien([(A(.86),.140),(1.372,.140),(1.385,.130)],n=n)
    de=_Y(L([(-.575,-.25),(-.565,.02),(-.53,.14),(-.47,.185),(-.40,.18),(-.355,.13),(-.33,.0),(-.265,-.13),(-.265,-.30),(-.33,-.58),(-.38,-.72),(-.46,-.735),(-.53,-.67),(-.565,-.50)]),-.185,.185,.035)
    de=H.tru(de,*[H.dun(H.cham([(-a,z1),(a,z1),(b,z2),(-b,z2)],.03),A(-.47),A(0),'x') for a,b,z1,z2 in((.105,.125,Z(-.13),Z(.12)),(.05,.115,Z(-.62),Z(-.34)))],*[_Y(L([(-.53,-.33),(-.40,-.33),(-.435,-.60),(-.485,-.60)]),q*.155,q*.4) for q in(-1,1)])      # hốc trước chứa đuôi ống, hốc nhẹ hai bên
    que=[H.tien([(A(-.40),.036),(A(x),.036)],(0,q*.135,Z(-.235)),n=8) for q,x in((-1,.985),(1,1.0))]
    phu=[H.dun(H.cham([(-.16,Z(-.305)),(-.09,Z(-.305)),(-.09,Z(-.205)),(-.16,Z(-.205))],.012),A(.93),A(1.0),'x',.008),H.tien([(-.05,.05),(.05,.05)],(A(.56),0,Z(-.36)),'y',8)]
    o=H.gop(bao,yen,mui,de,*que,*phu);_dua(_long_ong(o,1.385,.98),'R_khung')
# ---------------- ốp lót tay (từ đai ốc nòng ra trước) ----------------
def op_gan():
    r,g=.271,.283;bd=[(3.706,.215),(3.755,.246),(3.83,r)]
    for i in range(10): x=3.905+i*.151;bd+=[(x-.013,r),(x,g),(x+.013,r)]                                     # gân nổi mảnh vòng quanh ốp
    bd+=[(5.315,r),(5.36,.246),(5.362,.224),(5.41,.218)]
    o=H.gop(H.tien(bd,n=12),H.hop(3.83,5.315,-.072,.072,.15,.2785));o=H.tru(o,*[H.tien([(-.03,.052),(.1,.052)],(4.03+i*.215,0,.272),'z',8) for i in range(6)])      # dải phẳng trên, lỗ tản nhiệt
    _dua(H.tru(o,H.tien([(5.10,.17),(5.6,.18)],n=12),*[_quay(H.hop(5.368,5.6,-.02,.02,.1,.4),a) for a in(-90,90,180)]),'R_op')
def _rang(xs,dai_,z1,z2,w,goc=(0,)):
    """Các răng ray rời thành một lưới: mỗi răng là một hộp kín cắm vào đế, quay quanh trục nòng theo từng góc."""
    V=[];Fs=[]
    for g in goc:
        c,s_=math.cos(math.radians(g)),math.sin(math.radians(g))
        for x in xs:
            n=len(V);V+=[(a,y*c-z*s_,y*s_+z*c) for a in(x,x+dai_) for y,z in((-w,z1),(w,z1),(w,z2),(-w,z2))];Fs+=[tuple(n+i for i in f) for f in((0,1,2,3),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7))]
    return H._ob(V,Fs)
def op_ray():
    a,k=.227,.094;B4=[(-k,a),(-.104,.231),(-.104,.240),(.104,.240),(.104,.231),(k,a)];P=[(y*math.cos(t)+z*math.sin(t),-y*math.sin(t)+z*math.cos(t)) for t in(0,math.pi/2,math.pi,math.pi*1.5) for y,z in B4]     # đế bốn ray liền vỏ
    x1,x2=3.712,5.68;long_=H.dun([(y*.86,z*.86) for y,z in[(-k,a),(k,a),(a,k),(a,-k),(k,-a),(-k,-a),(-a,-k),(-a,k)]],3.80,6,'x')
    lo=[_quay(H.tien([(.13,.062),(.4,.062)],(3.93+i*.19,0,0),'z',8),q*45) for q in(-1,1) for i in range(9)]
    _dua(H.tru(H.dun(P,x1,x2,'x'),long_,*lo),'R_ray');them(_rang([x1+i*(5.612-x1)/14 for i in range(15)],.066,.236,.2675,.104,(0,90,180,270)),'R_ray')
def op_khe():
    P=[(-.10,.288),(.10,.288),(.198,.155),(.198,-.02),(.115,-.135),(-.115,-.135),(-.198,-.02),(-.198,.155)];x1,x2=3.712,5.76;R=khop.RAY_R
    ray=H.dun([(-R,.291),(R,.291),(R,.302),(-R,.302)],x1,x2-.02,'x')
    kep=H.loft([(x,[(-.125,-.02),(.125,-.02),(.125,z+.03),(.10,z),(-.10,z),(-.125,z+.03)]) for x,z in((x1,-.12),(3.80,-.225),(4.07,-.225),(4.17,-.12))])                 # khối kẹp nòng phía dưới
    ocs=[H.tien([(-.02,.036),(.016,.034)],(x,q*.125,-.155),'y',8,dau=q) for q in(-1,1) for x in(3.87,4.03)]
    o=H.tru(H.gop(H.dun(P,x1,x2,'x',.008),H.hop(x1+.004,x2-.012,-.078,.078,.27,.296),ray,kep,*ocs),H.dun(H._thu(P,.026),4.06,6,'x'))
    def khe(a,b,h,c):
        """Bốn khe gắn trên mặt vỏ nối hai điểm a, b của mặt cắt, cao 2h, ở giữa mặt."""
        t=Vector((0,b[0]-a[0],b[1]-a[1])).normalized();n=Vector((0,-t.z,t.y));m=Vector((0,(a[0]+b[0])/2,(a[1]+b[1])/2));n=n if n.dot(m)>0 else -n;L=[]
        for i in range(4):
            P_=H.cham([(-.146,-h),(.146,-h),(.146,h),(-.146,h)],c) if c else [(-.146,-h),(.146,-h),(.146,h),(-.146,h)]
            L.append(_vong([[Vector((4.37+i*.372+u,0,0))+m+t*v+n*d for u,v in P_] for d in(-.05,.05)]))
        return L
    d=[]
    for q in(-1,1): d+=khe((q*.10,.288),(q*.198,.155),.032,.018)+khe((q*.198,.155),(q*.198,-.02),.034,.018)+khe((q*.198,-.02),(q*.115,-.135),.030,0)
    _dua(H.tru(o,*d),'R_khe');them(_rang([x1+.02+i*.1003 for i in range(20)],khop.RAY_RANG,.298,.325,R),'R_khe')
# ---------------- băng đạn (dựng theo tọa độ súng lúc nằm trong giếng, rồi dời về gốc) ----------------
def _dan_tren(x,z,m='R_dong'):
    """Viên đạn trên cùng nằm giữa hai môi kẹp."""
    _dua(H.tien([(0,.044),(.008,.048),(.30,.047),(.345,.032),(.40,.031),(.445,.026),(.49,.010)],(x,0,z),n=8),m)
def _mieng(o,x1,x2,zt,m):
    """Miệng băng: khoét lòng, hai môi kẹp phía sau cao hơn, thành trước thấp."""
    o=H.tru(o,H.hop(x1+.03,x2-.028,-.076,.076,zt-.09,zt+.2))
    return H.gop(o,*[H.dun([(q*.105,zt-.03),(q*.105,zt+.008),(q*.072,zt+.030),(q*.052,zt+.030),(q*.078,zt-.03)],x1+.006,x1+.30,'x') for q in(-1,1)])
def _doc(P,Q,t,w):
    """Dải dọc nằm giữa mép sau P và mép trước Q ở tỉ lệ t, rộng w: để khoét rãnh theo dáng cong."""
    L=[(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for a,b in zip(P,Q)];return [(x-w/2,z) for x,z in L]+[(x+w/2,z) for x,z in L[::-1]]
NHOM=([(2.706,-.178),(2.706,-.80),(2.713,-.95),(2.748,-1.25),(2.794,-1.50),(2.860,-1.79)],[(3.272,-.178),(3.272,-.72),(3.279,-.85),(3.312,-1.13),(3.358,-1.38),(3.418,-1.655)])
def dan_nhom():
    P,Q=NHOM;o=_Y(P+Q[::-1],-.105,.105,.012)
    o=H.tru(o,*[_Y(_doc([(P[0][0],0)]+P[1:-1]+[(P[-1][0]+.04,P[-1][1]-.1)],[(Q[0][0],0)]+Q[1:-1]+[(Q[-1][0]+.04,Q[-1][1]-.1)],t,w),q*.090,q*.3) for q in(-1,1) for t,w in((.105,.040),(.335,.062),(.665,.062))])       # ba rãnh dập dọc mỗi bên
    a,b=P[-1],Q[-1];o=H.gop(o,_Y([(a[0]-.018,a[1]+.012),(b[0]+.018,b[1]+.012),(b[0]+.03,b[1]-.026),(a[0]-.006,a[1]-.028)],-.112,.112,.010))     # đế băng
    _dua(_mieng(o,2.706,3.272,-.178,'R_nhom'),'R_nhom');_dan_tren(2.745,-.198)
NHUA=([(2.703,-.178),(2.703,-.80),(2.710,-1.00),(2.744,-1.27),(2.791,-1.51),(2.842,-1.745)],[(3.262,-.178),(3.262,-.74),(3.270,-.92),(3.300,-1.17),(3.343,-1.40),(3.391,-1.625)])
def dan_nhua():
    P,Q=NHUA;o=_Y(P+Q[::-1],-.105,.105,.012);T=lambda t,k:(lambda f:(P[k][0]+(P[k+1][0]-P[k][0])*f,P[k][1]+(P[k+1][1]-P[k][1])*f,Q[k][0]+(Q[k+1][0]-Q[k][0])*f,Q[k][1]+(Q[k+1][1]-Q[k][1])*f))(t)
    U=lambda s,t:(lambda k,f:(lambda a:(a[0]+(a[2]-a[0])*t,a[1]+(a[3]-a[1])*t))(T(f,k)))(min(int(s),4),s-min(int(s),4))        # tọa độ trên hông: s dọc băng (0 miệng, 5 đế), t từ sau ra trước
    duoi=[U(s,-.02) for s in(1.02,2,3,4,5)]+[U(s,1.02) for s in(5,4,3,2,1.25)];o=H.gop(o,_Y(duoi,-.120,.120,.012))                            # nửa dưới dày hơn, chỗ bóp
    O=lambda s1,s2,t1,t2:H.cham([U(s1,t1),U(s1,t2),U(s2,t2),U(s2,t1)],.02)
    D=[];tang=((1.30,2.12),(2.32,3.12),(3.32,4.05))
    for q in(-1,1):
        for a,b in tang: D+=[_Y(O(a,b,.36,.74),q*.108,q*.3),_Y([U(a,.84),U(a,1.2),U(b,1.2),U(b,.84)],q*.108,q*.3)]                      # ô lõm giữa và ô lõm ôm mép trước
        D.append(_Y([U(1.30,.19),U(1.30,.29),U(2,.29),U(3,.29),U(4.05,.29),U(4.05,.19),U(3,.19),U(2,.19)],q*.088,q*.3))                  # cửa sổ thấy đạn
        D+=[_Y([U(a,-.2),U(a,.08),U(b,.08),U(b,-.2)],q*.108,q*.3) for a,b in tang]+[_Y([U(4.3,.84),U(4.3,1.2),U(4.8,1.2),U(4.8,.84)],q*.108,q*.3)]
    D+=[_Y([U(a,.985),U(a,1.2),U(b,1.2),U(b,.985)],-.3,.3) for a,b in tang[1:]]                                                          # khấc ngang mặt trước, chừa gân nổi
    o=H.tru(o,*D);a,b=P[-1],Q[-1];o=H.gop(o,_Y([(a[0]-.03,a[1]+.02),(b[0]+.03,b[1]+.02),(b[0]+.055,b[1]-.035),(b[0]+.03,b[1]-.075),(a[0]+.0,a[1]-.075),(a[0]-.03,a[1]-.045)],-.135,.135,.018))
    _dua(_mieng(o,2.703,3.262,-.178,'R_nhua'),'R_nhua');_dan_tren(2.742,-.198)
    for q in(-1,1):                                                                                                                        # đạn trong cửa sổ
        for i in range(8): x,z=U(1.40+i*.367,.24);_dua(H.tien([(-.028,.049),(.028,.049)],(x,q*.066,z),'x',6),'R_dong')
def dan_trong():
    xc,zc,k=2.94,-1.262,.83;n=16                                                                                                        # ảnh vẽ trống to: thu đều 0,83, trống 50 viên đường kính khoảng 9 cm
    co_=H.gop(_Y([(2.706,-.178),(3.262,-.178),(3.262,-.90),(2.706,-.90)],-.105,.105,.012),_Y([(2.65,-.80),(3.29,-.80),(3.29,-.95),(2.65,-.95)],-.20,.20,.03))
    co_=H.tru(co_,*[_Y([(3.085,0),(3.125,0),(3.125,-.80),(3.085,-.80)],q*.092,q*.3) for q in(-1,1)])                                      # rãnh dọc cổ băng
    g=lambda L:H.tien([(xc+(x-2.93)*k,r*k) for x,r in L],(0,0,zc),n=n)
    o=g([(2.60,.40),(2.63,.485),(2.66,.50),(3.17,.50),(3.21,.475),(3.29,.37),(3.30,.345),(3.315,.345),(3.32,.13),(3.312,.115),(3.312,.105),(3.335,.095),(3.335,.0201)])
    nem=[]
    for a in(52,-52,128,-128):                                                                                                            # bốn vấu dày chạy dọc trống
        t=H.dun(H.cham([(-.15*k,.40*k),(.15*k,.40*k),(.125*k,.565*k),(-.125*k,.565*k)],.012,(2,3)),xc-.335*k,xc+.27*k,'x',.014);_quay(t,a);t.data.transform(Matrix.Translation((0,0,zc)));nem.append(t)
    o=H.gop(o,*nem,co_)
    kh=[]
    for a in(52,-52): t=H.hop(xc+.17*k,xc+.23*k,-.05*k,.05*k,.545*k,.7*k);_quay(t,a);t.data.transform(Matrix.Translation((0,0,zc)));kh.append(t)      # hốc lẫy trên hai vấu trên
    _dua(_mieng(H.tru(o,*kh),2.706,3.262,-.178,'R_den'),'R_den');_dan_tren(2.745,-.198)
def dau_tron():
    """Vòng che ren: món mặc định của đầu nòng, trùm cổ nòng chuẩn."""
    r=khop.CO_NONG[LOP][0];o=H.tru(H.tien([(-.145,r+.008),(-.137,r+.013),(.022,r+.013),(.03,r+.006)],n=10),H.tien([(-.3,r-khop.LAN),(.002,r-khop.LAN),(.0021,.056),(.2,.056)],n=10));_dua(o,'R_nong')
O=(3.71,0,0);B=(3.01,0,-.77)                       # Mount_Handguard, Mount_Mag (Mount_Stock ở gốc)
PK=dict(bang=dict(hop=bang_hop,khung=bang_khung,ngan=bang_ngan),op=dict(gan=_quanh(O,op_gan),ray=_quanh(O,op_ray),khe=_quanh(O,op_khe)),
        dan={k:_quanh(B,f) for k,f in dict(nhom=dan_nhom,nhua=dan_nhua,trong=dan_trong).items()},dau=dict(tron=dau_tron))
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
def _net(ten,cat=(),them_=(),o=.0045,tg=26000,P=None):
    """Bản nét của bộ phận `ten`: mỗi khối bản nhẹ một khối nét; khối đầu mang các rãnh cat. P: món đo theo tọa độ súng, dời cat và them_ về gốc."""
    def g():
        dich=(lambda s:s.doi(*[-v for v in P])) if P else (lambda s:s)
        for i,k in enumerate(kit_.PARTS[ten]):
            s=_truong(k);n=len(k.data.polygons)
            if i==0 and cat:
                R=[dich(c) for c in cat]        # rãnh, đường ghép, vân nhám: một lớp tối mỏng nằm đúng trên mặt (cắt thật ở cỡ này thì hai mép rãnh chỉ in ra vệt mòn sáng)
                X.M(ten+'_ranh','R_ranh',X.S(lambda x,y,z,b=s:np.maximum(np.abs(b.f(x,y,z)+.001)-.0035,np.minimum.reduce([np.broadcast_to(c.f(x,y,z),(x.size,y.size,z.size)) for c in R])).astype(np.float32),s.lo,s.hi),o if max(s.hi-s.lo)>.6 else .003,40000)
            X.M(f'{ten}_{i}',k['chat'],s,o if max(s.hi-s.lo)>.6 else .003,tg if n>250 else 7000)
        for m,t in them_: X.M(ten+'_them',m,dich(t),.002,500)
    return g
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
_ven=lambda P:list(P)+[P[0]]
def _doc_nhua(s,t):
    P,Q=NHUA;k=min(int(s),4);f=s-k;a=[(1-f)*P[k][i]+f*P[k+1][i] for i in(0,1)];b=[(1-f)*Q[k][i]+f*Q[k+1][i] for i in(0,1)];return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
NET=dict(
 ong_dem=_net('ong_dem',[_khac(x,.132) for x in(.05,)]+[_khac(1.425,.144)],[('D',X.tien([(-.004,.012),(.004,.012)],(1.425,-.1435*math.cos(.6),.1435*math.sin(.6)),'y',bo=.001))]),
 than_tren=_net('than_tren',[_khac(3.466+i*.029,.258) for i in range(6)]+[_khac(3.672,.212)],
   [('T',X.tien([(-.006,.014),(.004,.014)],(2.47,-.115,-.03),'y',bo=.002))]),
 tay_keo=_net('tay_keo',[_vach([(x,.20),(x,.31)],-.3,-.208) for x in(1.75,1.775,1.80,1.825,1.85,1.875)]+[X.tien([(-.03,.014),(.05,.014)],(1.735,-.165,.30),'z',bo=.001)]),
 nap_bui=_net('nap_bui',[_vach(_ven(_hcn(a-.012,b+.012,-.226,-.072)),-.3,-.146,.010) for a,b in((2.565,2.845),(3.01,3.305))]),
 nong=_net('nong',[_khac(x,r) for x,r in((3.80,.126),(5.99,.087),(6.35,.099),(6.66,.096))]+[_khac(6.862+i*.0185,.095) for i in range(7)],
   [('C',X.tien([(-.136,.010),(-.10,.010)],(x,0,-.055),'y',bo=.002)) for x in(5.125,5.495)]),
 than_duoi=_net('than_duoi',[_vien(1.83,-.22,.049,.108),_vien(2.03,-.33,.049,.108),_vach([(1.665,-.135),(1.77,-.195)],-.3,-.106,.022),_vien(3.415,-.185,.028,.160)],
   [('T',X.tien([(-.1185,r),(-.09,r)],(x,0,z),'y',bo=.002)) for x,z,r in((2.30,-.39,.016),(2.51,-.255,.018),(2.42,-.16,.012))]),
 nut_bang=_net('nut_bang',[_vach([(2.588,z),(2.632,z)],-.3,-.134,.010) for z in(-.345,-.3775,-.41)]),
 tay_cam=_net('tay_cam',[_nham([(1.795,-.72),(1.925,-.82),(1.93,-.93),(1.70,-1.31),(1.48,-1.265),(1.66,-.94)],.10)]),
 co=_net('co',o=.003),
 bang_hop=_net('pk_bang_hop',[_vach([(-.625,.2),(-.625,-.95)],-.3,-.125,.008),_vach([(-.625,.2),(-.625,-.95)],.125,.3,.008),_vach([(.18,-.33),(.33,-.33)],-.3,-.03)]+[_vach([(-.70,z),(-.665,z)],-.3,.3,.008) for z in np.arange(-.80,.02,.04)]
   +[X.tien([(-.03,.018),(.1,.018)],(.28,0,.18),'z',bo=.001),_vien(-.23,-.515,.058,.09),_vach(_ven(_hcn(-.50,-.46,-.66,-.55)),-.3,.3,.007)]),
 bang_khung=_net('pk_bang_khung',[_vach([(-.40,-.012),(.72,-.012),(.80,.03),(.96,.03)],-.3,-.13),_vach([(-.40,-.012),(.72,-.012),(.80,.03),(.96,.03)],.13,.3),_vien(-.27,-.265,.052,.088),_vach([(-.31,-.40),(-.31,-.80)],-.3,-.068),_vach([(-.31,-.40),(-.31,-.80)],.068,.3)]),
 bang_ngan=_net('pk_bang_ngan',[_khac(x,r) for x,r in((.60,.168),(1.20,.168),(1.33,.140))]+[_vach([(.62,-.20),(1.17,-.20)],-.3,-.17,.008)]),
 op_gan=_net('pk_op_gan',[_vach([(3.83,z),(5.31,z)],y1,y2,.010) for z in(.048,.012) for y1,y2 in((-.4,-.255),(.255,.4))]+[_khac(5.345,.258)],o=.005,P=O),
 op_ray=_net('pk_op_ray',[_vach([(3.72,z),(5.67,z)],-.4,-.232,.007) for z in(.098,-.098)]+[_vien(x,.0,.022,.246,.010) for x in(3.86,5.52)],o=.005,P=O),
 op_khe=_net('pk_op_khe',[_vien(x,-.155,.018,.135,.012) for x in(3.87,4.03)]+[_vach([(3.72,-.135),(4.14,-.135)],-.3,-.12,.006)],o=.005,P=O),
 dan_nhom=_net('pk_dan_nhom',P=B),
 dan_nhua=_net('pk_dan_nhua',[_nham([_doc_nhua(4.35,.12),_doc_nhua(4.35,.74),_doc_nhua(4.78,.74),_doc_nhua(4.78,.12)],.10,.030),_vach([(2.76,-.20),(2.76,-.42)],-.3,-.1,.008),_vach([(2.80,-.36),(3.02,-.36)],-.3,-.1,.006),_vach([(3.13,-.19),(3.13,-.70),(3.25,-.70)],-.3,-.1,.008),_vach([(3.13,-.27),(3.26,-.27)],-.3,-.1,.008)],P=B),
 dan_trong=_net('pk_dan_trong',[_vach([(x,-1.0),(x,-2)],-1,1,.007) for x in(2.80,3.06)]+[_vach([(2.76,-.24),(2.76,-.42),(2.93,-.46)],-.3,-.1,.007)]+[X.tien([(3.2,r+.004),(3.4,r+.004)],(0,0,-1.262),trong=[(3.1,r-.004),(3.5,r-.004)],bo=0) for r in(.055,.20,.262)],o=.005,P=B),
 dau_tron=_net('pk_dau_tron',[_vach([(x,-.05),(x,.05)],-.3,.3,.006) for x in(-.10,-.075,-.05)]))
TEN_MON=dict(bang_hop='Báng hộp',bang_khung='Báng khung',bang_ngan='Báng ngắn',op_gan='Ốp gân tròn',op_ray='Ốp bốn ray',op_khe='Ốp khe gắn',dan_nhom='Băng nhôm 30 viên',dan_nhua='Băng nhựa có cửa sổ',dan_trong='Băng trống',dau_tron='Vòng che ren')
TEN_CAU_HINH=dict(mac_dinh='Mặc định',chien_thuat='Chiến thuật',trong='Băng trống')
CAU_HINH={'mac_dinh':[],'chien_thuat':['bang_khung','op_khe','dan_nhua','kinh_holo','dau_chup_lua'],
 'trong':['bang_ngan','op_ray','dan_trong','kinh_lang_kinh','dau_ham_giat']}
# kiểu chụp "so": mỗi phụ kiện của khẩu bày rời đúng chỗ trong ảnh mẫu: điểm trên súng và điểm ảnh tương ứng
BAY={'bang_hop':((1.40,0,0),(336,172.5)),'bang_khung':((1.40,0,0),(271,296)),'bang_ngan':((1.02,0,-.03),(198,427.5)),
'op_ray':((3.622,0,0),(868,235)),'op_khe':((3.622,0,0),(825,312)),
 'dan_nhom':((2.957,0,-.15),(285,492)),'dan_nhua':((2.98,0,-.15),(392,520)),'dan_trong':((2.8,0,-.25),(502,550)),
 'op_gan':((3.70,0,0),(912,165))}     # ốp gân để cuối: thân bày ảnh theo món cuối, còn chân khối trích khí
THAO=dict(ong_dem=(-.7,0,0),than_tren=(0,0,.6),tay_keo=(-.6,0,.9),khoa_nong=(.2,0,1.1),nap_bui=(0,-.5,0),nong=(1.7,0,.25),tai_trich_khi=(1.7,0,-.15),co=(0,0,-.6),tay_cam=(-.3,0,-1.0),bang=(-2.2,0,0),op=(1.0,0,1.15),dan=(0,0,-1.6),kinh=(0,0,1.0),dau=(1.2,0,0))
MO=dict(khoa_nong=(-.55,0,0),tay_keo=(-.45,0,0),dan=(0,0,-1.2))
# Máy ảnh của ảnh mẫu (1344 x 756): lệch 31 độ, chúc 22 độ, gần như chiếu song song. Tìm từ ba mốc độc lập: dốc trục nòng trên ảnh,
# hướng rãnh ray (trục y) và độ dẹt miệng nòng; góc xoay thừa 0,07 độ. Mốc a: tâm miệng nòng, b: tâm đuôi ống đệm.
ANH_MAU=dict(co=(1344,756),yaw=31,pitch=22,xa=100.0,nhin=(3.5,0,0),a=(7.0,0,0),b=(0,0,0),pa=(989,456),pb=(366,316),luoi=(-.2,7.2,-1.6,.6))

"""Khẩu số 9: shotgun bơm tay, dáng dài truyền thống (tên làm việc Remington 870; tên trong game đặt sau).
Ảnh mẫu: thiet-ke-2/sung/20-khau/anh-mau/09-remington-870.png (1344 x 756). Đơn vị 1 = 100 mm, nòng +X, z = 0 trục nòng, bên phải súng là -Y.
x = 0 cách mép sau khớp báng 5 mm, đường ráp báng ở x = 0,42, miệng nòng x = 6,05; trục ống đạn z = -0,31.

Nguồn số: từng đường bao đọc trên ảnh phóng 8 lần, đưa về tọa độ súng qua ANH_MAU (góc máy tìm lại từ độ dốc nòng, độ dẹt bốn vòng tròn
và khoảng cách nòng tới ống đạn: lệch 31, chúc 22 độ; hai bản đầu dùng 38, 17 nên súng bị thấp đi 12%). Cỡ theo súng thật: đuôi thân tới miệng nòng 605 mm.
Bản nhẹ dựng bằng khoi_nhe; bản nét lấy đúng lưới bản nhẹ rồi thêm rãnh, đường ghép, khía (cách của khẩu M4A1).

Chuẩn khớp của khẩu này:
- Mount_Stock ở mặt sau khớp báng; báng trùm khớp, mặt trước báng khít mép sau thân ở x = 0,42. Tay cầm liền báng chạy chéo ra trước dưới cụm cò,
  nên KHOP['bang'] cao 132 mm: đó là chỗ của tay cầm ngoài thân, không phải lòng ổ.
- Mount_Forend (chỗ 'op'): mặt trước ốp bơm. Mount_Tube (chỗ 'ong'): đầu ống đạn, sau đai khía; món mặc định là đai, ống, vòng kẹp nòng và nắp.
- Súng thật không có ray: đế ray là bộ phận 'de_ray', chỉ dựng khi lắp kính dùng chung. Thước ngắm có ray của ảnh mẫu (kinh_ray) có đế riêng.
- Ốp ray có sẵn hai thanh trượt nên bỏ bộ phận 'thanh_truot' khi lắp nó.

KHÁC ẢNH MẪU, CÓ CHỦ Ý (ảnh vẽ phụ kiện rời không cùng tỉ lệ với thân; thu phóng đều cả món):
- Bốn báng lắp to hơn hình rời 1,15 lần, ốp ray 1,22 lần (để bọc được nòng và ống đạn), ống nối dài thu 1,14 lần, đầu nòng răng cưa thu 1,1 lần.
- Mặt trước báng nhựa và tay cầm ngắn dựng gần thẳng đứng để khít mép thân; ảnh vẽ chéo.

LỖI ĐÃ BIẾT:
- Bề dày ngang (trục Y) là số ước theo súng thật.
- Báng gập chỉ có ở vị trí mở.
- Ốp ray chỉ lùi được 50 mm (hai ốp kia 70 mm) vì ảnh vẽ nó bọc kín, to hơn thân máy. Nó gồm cả hai thanh trượt nên 1.442 tam giác, hơn mức 1.200.
- Đầu ruồi nằm nửa trên nòng, nửa trên vòng che ren: lắp đầu nòng khác thì mất đoạn dốc phía trước."""
from kit import *
import kit,math
import numpy as np
import khop,khoi_nhe as H,khoi_net as X
from mathutils import Matrix,Vector
TEN_KHAU='Khẩu 9: shotgun bơm tay'
DAI=8.8
LOP='truong'
VAT_LIEU_RIENG={'R_thep':dict(ten='Warm Gunmetal (ảnh mẫu 870)',kieu='thep',mau='727372'),'R_nhua':dict(ten='Grey Polymer (ảnh mẫu 870)',kieu='nhua',mau='3F4244'),'R_nhua2':dict(ten='Forend Polymer (ảnh mẫu 870)',kieu='nhua',mau='505355'),
                'R_go':dict(ten='Warm Walnut (ảnh mẫu 870)',kieu='go',mau='7C4B34',mau2='88573F'),'R_go2':dict(ten='Walnut Dark',kieu='go',mau='68402D',mau2='734935'),'R_go3':dict(ten='Walnut Light',kieu='go',mau='86553C',mau2='8F6046'),
                'R_hat':dict(ten='Pale Bead',kieu='thep',mau='B59A88'),'R_ranh':dict(ten='Groove Shadow',kieu='nhua',mau='121314')}
ZO,RO=-.31,.12                              # trục và bán kính ống đạn
ZR=.235                                    # mặt trên của ray khi có đế ray
KHOP=dict(bang=dict(sau=.75,rong=(1.32,.32)),op=dict(sau=2.55,rong=(.55,.40)),ong=dict(sau=.17,rong=(.18,.18)),kinh=dict(sau=.125))
CHO_THEM=dict(op='Mount_Forend',ong='Mount_Tube')
DIEM={'Mount_Optic':(1.6,0,ZR),'Mount_Muzzle':(6.0,0,0),'Mount_Stock':(-.05,0,-.28),'Mount_Forend':((4.34,0,ZO),(1,0,0)),'Mount_Tube':((4.545,0,ZO),(1,0,0)),
      'Grip':(-.1,0,-.55),'SupportHand':(3.5,0,-.54),'MuzzlePoint':(6.05,0,0),'EjectPoint':(1.75,-.16,.02),'AimPoint':(-.5,0,.3)}
LAP_DUOC=dict(kinh=['ray','holo','phan_xa','cham_do_nho','cham_do_hop','cham_do_ong'],dau=['tron','giam_thanh','ham_giat','rang_cua'],
              bang=['go','nhua','gap','tay_cam'],op=['go','ray','mlok'],ong=['nap','noi_dai'])
MAC_DINH=dict(bang='go',op='go',ong='nap',dau='tron')
CAU_HINH={'mac_dinh':[],'chien_thuat':['bang_nhua','op_mlok','ong_noi_dai','kinh_holo','dau_rang_cua'],'gap':['bang_gap','op_ray','kinh_phan_xa','dau_ham_giat'],
          'can_chien':['bang_tay_cam','op_mlok'],'thuoc_ngam_ray':['bang_nhua','op_mlok','kinh_ray']}
TEN_CAU_HINH={'mac_dinh':'Mặc định, ốp gỗ','chien_thuat':'Chiến thuật','gap':'Báng gập, ốp ray','can_chien':'Tay cầm ngắn','thuoc_ngam_ray':'Thước ngắm có ray'}
TEN_MON={'than_may':'Thân máy','cum_co':'Vòng cò','co':'Cò','khoa_nong':'Khóa nòng','nap_tiep_dan':'Tấm nâng đạn','nong':'Nòng và đầu ruồi','ong_dan':'Ống đạn','thanh_truot':'Thanh trượt','de_ray':'Đế ray',
         'bang_go':'Báng gỗ','bang_nhua':'Báng nhựa có tay cầm','bang_gap':'Báng gập','bang_tay_cam':'Tay cầm ngắn','op_go':'Ốp bơm gỗ','op_mlok':'Ốp bơm nhựa','op_ray':'Ốp bơm có ray',
         'ong_nap':'Nắp ống đạn','ong_noi_dai':'Ống đạn nối dài','kinh_ray':'Thước ngắm có ray','dau_tron':'Vòng che ren','dau_rang_cua':'Đầu nòng răng cưa'}

# ---------------- phép dựng ----------------
def ra(o,m,gan=.0015):
    """Dọn lưới, kiểm kín, đưa vào bộ phận đang mở."""
    n,h=H.don(o,gan)
    if h: print(f'  !! {kit.CUR[0]}: {h} cạnh hở')
    return them(o,m)
def vong(R,kin=False):
    """Nối các vòng điểm 3D cùng số đỉnh. kin: vòng cuối nối về vòng đầu (vật rỗng)."""
    n=len(R[0]);m=len(R);F=[(a*n+i,a*n+(i+1)%n,(a+1)%m*n+(i+1)%n,(a+1)%m*n+i) for a in range(m if kin else m-1) for i in range(n)]
    return H._ob([p for r in R for p in r],F if kin else F+[tuple(range(n)),tuple((m-1)*n+i for i in range(n))])
def cat(A,B,w,fa=.5,fb=.5,ha=.2,hb=.2,g=None,y=0):
    """Mặt cắt nằm giữa hai điểm A và B của đường bao (x,z), nửa dày w; fa, fb: bề rộng hai đầu; ha, hb: chỗ bắt đầu vát.
    g=(vị trí, độ phồng): đỉnh giữa sườn, để mặt bên gãy thành mảng lớn như ảnh mẫu."""
    r=[];G=[g] if g else [];a,b=(ha*.3,fa+(1-fa)*.72),(1-hb*.3,fb+(1-fb)*.72)
    for t,k in[(0,-fa),(0,fa),a,(ha,1),*G,(1-hb,1),b,(1,fb),(1,-fb),(b[0],-b[1]),(1-hb,-1),*[(t,-k) for t,k in G],(ha,-1),(a[0],-a[1])]: r.append((A[0]+(B[0]-A[0])*t,y+w*k,A[1]+(B[1]-A[1])*t))
    return r
def muot(T,i=0,j=None):
    """Chèn một lát cong giữa mỗi hai lát của bảng T trong đoạn i..j, để tay cầm và cổ báng không gãy khúc."""
    j=len(T)-1 if j is None else j;L=[np.array([v for q in t for v in(q if isinstance(q,tuple) else (q,))]) for t in T];R=[]
    def gop_(v,m):
        v=[float(x) for x in v];o=[]
        for q in m: o.append(tuple(v.pop(0) for _ in q) if isinstance(q,tuple) else v.pop(0))
        return tuple(o)
    for k,t in enumerate(T):
        R.append(t)
        if i<=k<j: a,b=L[max(k-1,i)],L[min(k+2,j)];R.append(gop_((9*L[k]+9*L[k+1]-a-b)/16,t))
    return R
def ongr(bd,z=0,n=12,y=0,pha=.5): return H.tien(bd,(0,y,z),'x',n,kin=True,pha=pha)        # ống rỗng: bd là vòng kín (x, bán kính)
def cong(P,r,n=8,y=0,kin=False):
    """Ống n cạnh đi theo đường (x,z), góc nối liền."""
    P=[Vector(p) for p in P];R=[];L=len(P)
    for i,p in enumerate(P):
        d1=(p-P[i-1]).normalized() if i or kin else (P[1]-p).normalized();d2=(P[(i+1)%L]-p).normalized() if i<L-1 or kin else d1
        n1=Vector((-d1.y,d1.x));n2=Vector((-d2.y,d2.x));mi=(n1+n2).normalized();k=1/max(mi.dot(n1),.5)
        R.append([(p.x+mi.x*k*r*math.cos(a),y+r*math.sin(a),p.y+mi.y*k*r*math.cos(a)) for a in(2*math.pi*(j+.5)/n for j in range(n))])
    return vong(R,kin)
def quay(o,g,z=0):
    """Xoay khối g độ quanh trục X đi qua cao độ z."""
    o.data.transform(Matrix.Translation((0,0,z))@Matrix.Rotation(math.radians(g),4,'X')@Matrix.Translation((0,0,-z)));return o
def ve(ten):
    """Món dựng theo tọa độ súng: dời mọi khối của bộ phận đang mở về quanh điểm gắn `ten`."""
    p=DIEM[ten];p=p[0] if isinstance(p[0],tuple) else p
    for o in kit.PARTS[kit.CUR[0]]: o.data.transform(Matrix.Translation([-v for v in p]))
def dan(f,ten):
    def g(): f();ve(ten)
    return g
def tr(x,y1,y2,z,r,n=8): return H.dun(H.vtron(r,n,x,z),y1,y2,'y')                    # trụ ngang
def khoen(P,x,z1,z2,m='R_thep'):
    ra(H.gop(cong(P,.02,6,kin=True),H.tien([(z2,.026),(z1,.026)],(x,0,0),'z',6)),m)

# ---------------- thân máy ----------------
W=.16                                      # nửa dày thân máy
def _mc(zt,v,zb,w=W,d=0): return [(-w+.05-d,zb+d),(w-.05+d,zb+d),(w-.012+d,zb+.018),(w+d,zb+.05),(w+d,v),(w*.94+d,v+(zt-v)*.5),(w*.76,zt-.018-abs(d)),(w*.45,zt+d),(-w*.45,zt+d),(-w*.76,zt-.018-abs(d)),(-w*.94-d,v+(zt-v)*.5),(-w-d,v),(-w-d,zb+.05),(-w+.012-d,zb+.018)]
CUA=[(1.372,.05),(1.372,-.01),(1.386,-.045),(1.418,-.075),(1.46,-.09),(2.035,-.09),(2.077,-.075),(2.108,-.045),(2.122,-.01),(2.122,.05),(2.108,.088),(2.077,.118),(2.035,.132),(1.46,.132),(1.418,.118),(1.386,.088)]
def than_may():
    """Thân máy: lưng cong, cửa thoát vỏ thông vào lòng khóa nòng, cửa nạp đạn dưới bụng, khớp báng có hai lỗ xuyên."""
    bo('than_may')
    k=H.loft([(x,_mc(*q)) for x,*q in[(.42,.095,-.03,-.439),(.52,.123,.008,-.436),(.66,.153,.046,-.433),(.82,.172,.072,-.43),(1.08,.176,.082,-.428),(2.27,.172,.077,-.428)]]+[(2.275,_mc(.172,.077,-.428,d=.005)),(2.325,_mc(.172,.077,-.428,d=.005)),(2.345,_mc(.172,.077,-.428,d=-.012))])
    t=lambda zt,v,zb:[(-.09,zb),(.09,zb),(.12,zb+.03),(.12,v),(.07,zt),(-.07,zt),(-.12,v),(-.12,zb+.03)]
    k=H.gop(k,H.loft([(x,t(*q)) for x,*q in[(-.05,-.165,-.225,-.405),(-.02,-.135,-.205,-.435),(.13,-.078,-.155,-.425),(.27,.014,-.095,-.425),(.45,.072,-.045,-.425)]]))
    k=H.tru(k,H.dun([(.045,-.245),(.085,-.225),(.10,-.30),(.085,-.355),(.05,-.335),(.035,-.29)],-.3,.3),H.dun([(.185,-.215),(.275,-.205),(.295,-.30),(.195,-.33)],-.3,.3),
            H.dun([(.12,-.385),(.17,-.385),(.17,-.6),(.12,-.6)],-.3,.3),H.hop(.16,.31,-.035,.035,-.045,.2))                                   # lỗ, khấc và rãnh trên của khớp báng
    k=H.tru(k,H.tien([(.72,.122),(2.27,.122)],n=16),H.dun(CUA,-.4,-.03))                                                                    # lòng khóa nòng, cửa thoát vỏ
    k=H.tru(k,H.dun([(1.42,-.095),(2.24,-.095),(2.24,.095),(1.42,.095),(1.36,.06),(1.36,-.06)],-.8,-.27,'z'))                                # cửa nạp đạn
    for x,z in((.54,-.279),(1.01,-.285)):                                                                                                    # hai chốt cụm cò, đầu lõm
        k=H.gop(k,tr(x,-W-.009,W+.009,z,.029,12))
        for q in(-1,1): k=H.tru(k,tr(x,q*(W-.006),q*(W+.1),z,.014,10))
    k=H.tru(k,*[H.dun(H.vtron(.024,10,x,0),.160,.4,'z') for x in(1.02,1.26,1.96,2.16)])                                                       # bốn lỗ vít trên lưng (chỗ bắt đế ray)
    ra(k,'R_thep')
    bo('nap_tiep_dan');ra(H.dun([(1.38,-.40),(1.50,-.385),(2.12,-.365),(2.22,-.33),(2.22,-.30),(2.12,-.335),(1.38,-.365)],-.085,.085,vat=.006),'R_thep')
def cum_co():
    bo('cum_co')
    k=H.dun([(.315,-.40),(.315,-.475),(.358,-.523),(.386,-.58),(.402,-.637),(.435,-.685),(.49,-.72),(.585,-.75),(.69,-.763),(.79,-.75),(.87,-.732),(.94,-.70),(1.05,-.627),(1.15,-.547),(1.22,-.505),(1.29,-.475),(1.36,-.455),(1.36,-.40)],-.058,.058,vat=.014)
    k=H.tru(k,H.dun([(.59,-.475),(.84,-.475),(.885,-.488),(.915,-.52),(.928,-.565),(.922,-.61),(.90,-.65),(.86,-.678),(.78,-.694),(.70,-.695),(.62,-.678),(.565,-.642),(.535,-.59),(.53,-.53),(.55,-.49)],-.3,.3))
    k=H.gop(k,H.hop(.36,1.36,-.105,.105,-.455,-.41,.012),tr(.455,-.078,.078,-.545,.046,12),tr(.455,-.098,.098,-.545,.032,12))                                                      # tấm đáy cụm cò, nút an toàn
    k=H.gop(k,H.dun([(1.16,-.44),(1.27,-.44),(1.26,-.51),(1.235,-.535),(1.20,-.525),(1.18,-.49)],-.088,-.03,vat=.006))                                 # lẫy nhả khóa
    ra(k,'R_thep')
    bo('co');ra(vong([cat(a,b,w,.4,.8,.3,.2) for a,b,w in(((.665,-.44),(.575,-.44),.03),((.635,-.52),(.562,-.525),.028),((.632,-.58),(.562,-.59),.028),((.652,-.64),(.59,-.66),.027),((.69,-.678),(.655,-.70),.024))]),'R_thep')
def khoa_nong():
    bo('khoa_nong')
    k=H.tien([(1.43,.10),(1.445,.111),(2.13,.111),(2.145,.10)],n=16)
    k=H.gop(k,tr(2.06,-.118,-.09,-.035,.028,10))
    ra(k,'P')
# ---------------- nòng, ống đạn, thanh trượt ----------------
def nong():
    bo('nong')
    k=H.tien([(2.30,.141),(2.62,.141),(2.90,.132),(3.30,.120),(5.85,.117)],n=16)
    s=lambda w1,z,w2:[(-w1,.08),(w1,.08),(w2,z),(-w2,z)]
    k=H.gop(k,H.loft([(x,s(*q)) for x,*q in((5.44,.035,.119,.028),(5.53,.04,.147,.03),(5.68,.042,.163,.034),(5.84,.042,.167,.036))]))      # chân đầu ruồi
    k=H.gop(k,H.dun([(5.67,.15),(5.735,.182),(5.768,.212),(5.776,.246),(5.80,.258),(5.85,.256),(5.85,.15)],-.032,.032,vat=.004))
    k=H.gop(k,H.dun([(4.385,-.245),(4.51,-.245),(4.51,-.07),(4.385,-.07)],-.062,.062,vat=.012))                                             # vấu giữ ống đạn
    k=H.gop(k,H.dun(H.cham([(4.40,-.215),(4.495,-.215),(4.495,-.10),(4.40,-.10)],.02),-.074,.074,vat=.008))
    k=H.gop(k,ongr([(4.35,.118),(4.35,.158),(4.362,.17),(4.528,.17),(4.54,.158),(4.54,.118)],ZO,16))
    ra(k,'R_thep');ra(H.dun([(5.772,.225),(5.776,.264),(5.825,.270),(5.832,.235)],-.021,.021,vat=.005),'R_hat')                                      # hạt ngắm đồng
    khop.co_nong(6.0,LOP,'R_thep')
def ong_dan(): bo('ong_dan');ra(H.tien([(2.25,RO),(4.56,RO)],(0,0,ZO),n=16),'R_thep')
def thanh_truot():
    bo('thanh_truot')
    k=ongr([(3.03,.118),(3.03,.147),(3.042,.157),(3.198,.157),(3.21,.147),(3.21,.118)],ZO,16)
    for q in(-1,1):
        k=H.gop(k,H.dun([(1.6,-.178),(2.62,-.178),(2.64,-.195),(3.19,-.195),(3.19,-.08),(1.6,-.08)],q*.118,q*.146,vat=.005))
    ra(k,'R_thep')
def de_ray():
    bo('de_ray');ra(H.dun([(1.06,.15),(1.06,.19),(2.14,.19),(2.14,.15)],-.095,.095,vat=.006),'R_thep')
    for x in(1.17,2.03):
        for q in(-1,1): ra(H.gop(H.dun([(x-.05,.125),(x+.05,.125),(x+.05,.185),(x-.05,.185)],q*.085,q*.118,vat=.006)),'R_thep')
    khop.ray(1.05,2.15,ZR,'R_thep')
def than_sung(co):
    """co: chỗ gắn đang có món gì. Ốp ray mang thanh trượt của nó; đế ray chỉ có khi lắp kính dùng chung (và ở thân trần để kiểm khớp)."""
    than_may();cum_co();khoa_nong();nong();ong_dan()
    if co.get('op')!='ray': thanh_truot()
    if not co or co.get('kinh','ray')!='ray': de_ray()

# ---------------- báng ----------------
# Mỗi dòng: điểm trên, điểm dưới, nửa dày, rồi các số của cat(). Đọc từ ảnh, phóng đều 1,15 lần.
GO=[
  ((-2.444,-0.222),(-2.424,-1.412),0.208,0.45,0.45,0.07,0.12,(0.50,1.00)),
  ((-1.789,-0.167),(-1.767,-1.154),0.196,0.45,0.45,0.09,0.14,(0.62,1.09)),
  ((-1.158,-0.134),(-1.133,-0.922),0.184,0.45,0.45,0.12,0.16,(0.38,1.10)),
  ((-0.813,-0.114),(-0.960,-0.866),0.173,0.40,0.50,0.12,0.16,(0.66,1.06)),
  ((-0.710,-0.144),(-0.789,-0.945),0.161,0.35,0.50,0.18,0.14,(0.50,1.12)),
  ((-0.619,-0.193),(-0.618,-0.999),0.150,0.40,0.50,0.14,0.14,(0.42,1.14)),
  ((-0.516,-0.215),(-0.446,-1.007),0.141,0.50,0.50,0.13,0.18,(0.36,1.16)),
  ((-0.436,-0.207),(-0.313,-0.937),0.141,0.50,0.40,0.15,0.24,(0.42,1.12)),
  ((-0.344,-0.181),(-0.236,-0.773),0.143,0.50,0.40,0.17,0.26,(0.40,1.10)),
  ((-0.228,-0.139),(-0.143,-0.625),0.145,0.50,0.40,0.20,0.26,(0.45,1.08)),
  ((-0.044,-0.046),(0.042,-0.506),0.150,0.50,0.45,0.20,0.22,(0.50,1.05)),
  ((0.118,0.026),(0.204,-0.460),0.153,0.50,0.50,0.20,0.15,(0.50,1.03)),
  ((0.428,0.095),(0.422,-0.439),0.158,0.50,0.60,0.20,0.12,(0.50,1.00)),
]
DE_GO=[
  ((-2.727,-0.342),(-2.705,-1.389),0.173,0.70,0.70,0.10,0.10),
  ((-2.674,-0.236),(-2.661,-1.493),0.205,0.50,0.50,0.08,0.08),
  ((-2.444,-0.218),(-2.424,-1.418),0.211,0.47,0.47,0.07,0.11),
]
NHUA=[
  ((-2.467,-0.256),(-2.408,-1.462),0.207,0.45,0.45,0.07,0.19,(0.50,1.00)),
  ((-1.837,-0.192),(-1.793,-1.207),0.202,0.45,0.45,0.09,0.21,(0.50,1.00)),
  ((-1.196,-0.140),(-1.113,-0.879),0.182,0.45,0.45,0.14,0.24,(0.34,1.09)),
  ((-0.634,-0.102),(-0.550,-0.638),0.163,0.45,0.45,0.20,0.28,(0.60,1.09)),
  ((-0.199,-0.062),(-0.136,-0.501),0.154,0.45,0.72,0.24,0.10,(0.50,1.05)),
  ((0.054,0.033),(0.129,-0.388),0.161,0.45,0.72,0.22,0.06,(0.55,1.03)),
  ((0.295,0.090),(0.409,-0.372),0.167,0.45,0.80,0.20,0.04,(0.60,1.00)),
]
DE_NHUA=[
  ((-2.612,-0.383),(-2.556,-1.364),0.172,0.70,0.70,0.10,0.10),
  ((-2.559,-0.268),(-2.511,-1.487),0.205,0.50,0.50,0.08,0.08),
  ((-2.485,-0.253),(-2.425,-1.471),0.212,0.46,0.46,0.07,0.12),
]
NHUA_g=[
  ((-0.365,-0.485),(0.393,-0.313),0.121,0.60,0.80,0.12,0.06),
  ((-0.308,-0.557),(0.426,-0.404),0.136,0.60,0.80,0.14,0.06),
  ((-0.172,-0.604),(0.454,-0.469),0.147,0.50,0.80,0.20,0.06),
  ((-0.087,-0.695),(0.504,-0.611),0.147,0.50,0.80,0.20,0.06),
  ((-0.105,-0.778),(0.554,-0.695),0.138,0.50,0.70,0.20,0.08),
  ((-0.152,-0.868),(0.341,-0.822),0.121,0.50,0.40,0.20,0.34),
  ((-0.210,-0.972),(0.276,-0.935),0.115,0.50,0.40,0.20,0.34),
  ((-0.252,-1.060),(0.304,-1.030),0.115,0.50,0.40,0.20,0.34),
  ((-0.304,-1.169),(0.200,-1.108),0.115,0.50,0.40,0.20,0.34),
  ((-0.369,-1.323),(0.117,-1.308),0.118,0.50,0.40,0.20,0.34),
  ((-0.422,-1.445),(0.093,-1.402),0.121,0.50,0.40,0.20,0.34),
  ((-0.274,-1.505),(0.126,-1.494),0.115,0.50,0.40,0.20,0.34),
  ((-0.057,-1.549),(0.080,-1.570),0.098,0.50,0.50,0.20,0.30),
]
TAY_g=[
  ((-0.122,-0.089),(0.270,0.091),0.086,0.60,0.70,0.15,0.15),
  ((-0.209,-0.194),(0.349,-0.000),0.149,0.40,0.75,0.16,0.08),
  ((-0.211,-0.336),(0.448,-0.259),0.152,0.50,0.80,0.20,0.06),
  ((-0.069,-0.466),(0.452,-0.395),0.144,0.50,0.80,0.20,0.06),
  ((-0.048,-0.595),(0.484,-0.576),0.138,0.50,0.80,0.20,0.06),
  ((-0.090,-0.724),(0.540,-0.679),0.129,0.50,0.70,0.20,0.08),
  ((-0.165,-0.828),(0.321,-0.799),0.115,0.50,0.40,0.20,0.34),
  ((-0.264,-0.980),(0.308,-0.968),0.115,0.50,0.40,0.20,0.34),
  ((-0.317,-1.076),(0.192,-1.066),0.115,0.50,0.40,0.20,0.34),
  ((-0.370,-1.217),(0.167,-1.222),0.118,0.50,0.40,0.20,0.34),
  ((-0.400,-1.314),(0.086,-1.301),0.121,0.50,0.40,0.20,0.34),
  ((-0.395,-1.376),(0.107,-1.448),0.121,0.50,0.40,0.20,0.34),
  ((-0.242,-1.466),(0.066,-1.515),0.109,0.50,0.40,0.20,0.34),
  ((-0.025,-1.527),(0.009,-1.557),0.081,0.50,0.50,0.20,0.30),
]
NHUA=NHUA[:-3]+[((-.199,-.062),(-.136,-.50),.152,.45,.94,.24,.03,(.5,1.04)),((.054,.033),(.129,-.44),.155,.45,.96,.22,.02,(.55,1.02)),((.426,.094),(.45,-.42),.156,.45,.96,.20,.02,(.60,1.00))]                      # mặt trước dựng thẳng để khít thân
NHUA_g=[((-.42,-.45),(.44,-.36),.120,.80,.80,.10,.06),((-.33,-.545),(.45,-.43),.146,.70,.80,.14,.06),((-.172,-.604),(.465,-.485),.151,.5,.8,.2,.06)]+NHUA_g[3:]
TAY_g=[((-.122,-.089),(.424,.094),.10,.6,.6,.15,.10),((-.209,-.194),(.43,.0),.149,.4,.75,.16,.08),((-.211,-.336),(.448,-.259),.152,.5,.8,.2,.06)]+TAY_g[3:]
def bang_go():
    k=vong([cat(*q) for q in muot(GO,3,10)])
    ra(k,'R_go')
    d=vong([cat(*q) for q in DE_GO])
    for z in(-.62,-.80,-.98): d=H.tru(d,H.hop(-3,-2.688,-.09,.09,z-.022,z+.022))                                                               # rãnh ngang trên mặt đế cao su
    ra(d,'R_nhua')
    ra(H.tru(H.dun([(.40,.02),(.40,-.36),(.54,-.35),(.54,.01)],-.095,.095,vat=.02),H.hop(.45,.7,-.038,.038,-.28,-.06)),'R_go')                                                        # mộng cắm vào thân máy
    khoen([(-2.06,-1.30),(-1.93,-1.268),(-1.895,-1.285),(-1.89,-1.325),(-1.92,-1.375),(-1.955,-1.398),(-2.065,-1.422),(-2.10,-1.405),(-2.105,-1.355),(-2.09,-1.315)],-1.985,-1.12,-1.29)
def _hoc(k,P,w): return H.tru(k,H.dun(P,-w,w))
def bang_nhua():
    k=vong([cat(*q) for q in NHUA])
    k=H.gop(k,vong([cat(*q) for q in muot(NHUA_g,3)]))
    for q in(-1,1):
        k=H.tru(k,H.dun([(-1.877,-.465),(-1.52,-.42),(-1.44,-.745),(-1.797,-.83)],q*.115,q*.4))                                               # hốc luồn dây hai bên
        k=H.gop(k,H.dun([(-1.735,-.42),(-1.675,-.42),(-1.60,-.80),(-1.66,-.80)],q*.10,q*.155,vat=.008))
    k=_hoc(k,[(.20,.02),(.7,.02),(.7,-.29),(.24,-.29)],.105);k=_hoc(k,[(.36,-.43),(.8,-.43),(.8,-.62),(.42,-.62)],.09)                       # hai hốc mặt trước ôm đuôi thân
    ra(k,'R_nhua',.002);ra(vong([cat(*q) for q in DE_NHUA]),'R_nhua')
    khoen([(-1.91,-1.275),(-1.77,-1.237),(-1.737,-1.25),(-1.73,-1.295),(-1.76,-1.35),(-1.80,-1.38),(-1.90,-1.41),(-1.94,-1.40),(-1.955,-1.35),(-1.94,-1.30)],-1.85,-1.10,-1.26)
def bang_tay_cam():
    k=vong([cat(*q) for q in muot(TAY_g,2)])
    k=_hoc(k,[(.16,.0),(.7,.0),(.7,-.27),(.22,-.27)],.105);k=_hoc(k,[(.34,-.42),(.8,-.42),(.8,-.61),(.40,-.61)],.09)
    c=H.tien([(.0,.058),(.05,.058),(.062,.046)],(0,0,0),'z',10);c.data.transform(Matrix.Translation((-.045,-.03,-.075))@Matrix.Rotation(math.radians(-28),4,'Y')@Matrix.Rotation(math.radians(24),4,'X'))
    ra(k,'R_nhua',.002);ra(c,'R_thep')                                                                                                       # vít bắt đuôi
def bang_gap():
    ma=[(-.06,.06),(-.06,-.40),(-.04,-.425),(.36,-.43),(.426,-.41),(.426,-.06),(.37,-.035),(.34,.055),(.19,.075)]
    k=H.hop(-.085,-.04,-.150,.150,-.39,.05)
    for q in(-1,1): k=H.gop(k,H.dun(ma,q*.119,q*.157,vat=.006))
    for x,z in((.29,-.03),(.26,-.33)): k=H.gop(k,tr(x,-.168,.168,z,.03))
    ra(k,'R_thep')
    A=[((.052,.060),(.075,-.269),.046,-.215),((-.178,-.015),(-.086,-.330),.048,-.210),((-.546,-.192),(-.466,-.518),.055,-.138),((-.684,-.234),(-.627,-.558),.058,-.10),((-1.121,-.295),(-1.121,-.639),.060,0)]
    a=vong([cat(T,B,w,.6,.6,.12,.12,y=y) for T,B,w,y in A])
    a=H.tru(a,vong([cat(T,B,.03,1,1,.1,.1,y=y) for T,B,y in(((-.26,-.115),(-.205,-.268),-.246),((-.535,-.269),(-.477,-.436),-.200),((-.673,-.311),(-.638,-.479),-.166),((-1.052,-.372),(-1.052,-.559),-.090))]))   # rãnh lõm trên tay đòn
    a=H.gop(a,H.dun(H.vtron(.16,14,.064,-.101),-.274,-.156,vat=.012),H.dun(H.vtron(.066,6,.064,-.101),-.306,-.26,vat=.006))   # đĩa khớp gập, bu lông
    ra(a,'R_thep',.002)
    c=H.dun(H.cham([(-.101,-.285),(.101,-.285),(.101,-.645),(-.101,-.645)],.035),-1.593,-1.098,'x',vat=.012)
    for x in(-1.495,-1.213): c=H.gop(c,tr(x,-.118,.118,-.462,.034))
    ra(c,'R_thep')
    ra(H.tien([(-2.386,.056),(-1.55,.056)],(0,0,-.345),n=8),'R_thep');ra(cong([(-2.34,-1.294),(-1.978,-.752),(-1.88,-.633),(-1.754,-.59),(-1.55,-.583)],.055),'R_thep')
    ra(vong([cat(R,F,w,.6,.8,.3,.12) for R,F,w in(((-2.501,-.217),(-2.409,-.217),.098),((-2.610,-.378),(-2.398,-.366),.136),((-2.587,-.809),(-2.375,-.804),.138),((-2.547,-1.246),(-2.346,-1.255),.138),((-2.547,-1.403),(-2.340,-1.397),.132),((-2.478,-1.487),(-2.363,-1.481),.098))]),'R_nhua')
    f=vong([cat(R,F,w,1,.85,.1,.4) for R,F,w in(((-2.432,-.237),(-2.352,-.250),.086),((-2.409,-.353),(-2.306,-.366),.115),((-2.363,-1.268),(-2.265,-1.268),.115),((-2.363,-1.442),(-2.306,-1.435),.086))])
    ra(H.tru(f,vong([[(-2.345,-w,z),(-2.2,-w,z),(-2.2,w,z),(-2.345,w,z)] for z,w in((-.47,.03),(-.53,.056),(-1.03,.056),(-1.09,.03))])),'R_nhua')     # khe dọc đế báng
# ---------------- ốp bơm: vách ôm hai bên nòng, trượt ra ngoài thân máy ----------------
def _u(w,zt,zb,vai=.10,I=.172,zi=-.442,fb=.55,c=(.06,.06),t=0,tr_=(.86,.36)):
    """Mặt cắt chữ U (y,z). vai: cạnh vát dưới cao bấy nhiêu; t: thu vách trên."""
    v=zb+vai
    return [(-w+t+.012,zt),(-I,zt),(-I,zi+c[1]),(-I+c[0],zi),(I-c[0],zi),(I,zi+c[1]),(I,zt),(w-t-.012,zt),(w-t,zt-.022),(w,v),(w*tr_[0],zb+vai*tr_[1]),(w*fb,zb),(-w*fb,zb),(-w*tr_[0],zb+vai*tr_[1]),(-w,v),(-w+t,zt-.022)]
def op_go():
    k=H.loft([(2.44,_u(.203,-.075,-.520)),(2.475,_u(.213,-.063,-.535)),(4.12,_u(.213,-.044,-.535)),(4.20,_u(.205,-.046,-.522)),(4.265,_u(.186,-.052,-.492,zi=-.44))])
    for i in range(12):                                                                                                                      # rãnh tay bơm ôm hông và đáy
        x=2.90+i*.094;r=H.hop(x,x+.034,-.4,.4,-.8,-.188);r=H.tru(r,H.dun([(-.196,.5),(-.196,-.418),(-.169,-.482),(-.108,-.518),(.108,-.518),(.169,-.482),(.196,-.418),(.196,.5)],2.4,4.4,'x'));k=H.tru(k,r)
    for q in(-1,1): k=H.tru(k,H.dun([(2.72,-.02),(2.72,-.092),(2.745,-.125),(2.79,-.145),(4.4,-.128),(4.4,.05)],q*.200,q*.4))                  # dải lõm dọc mép trên
    ra(k,'R_go',.002);ra(H.tien([(4.19,.137),(4.31,.137),(4.33,.130),(4.343,.118)],(0,0,ZO),n=16),'N')
def op_mlok():
    a=dict(fb=.62,t=.012,c=(.07,.09),tr_=(.835,.44))
    k=H.loft([(2.42,_u(.226,-.125,-.555,.125,**a)),(2.465,_u(.231,-.065,-.572,.14,**a)),(2.51,_u(.231,-.057,-.565,.145,**a)),(2.535,_u(.207,-.055,-.512,.215,**a)),(4.255,_u(.207,-.022,-.512,.215,**a)),(4.275,_u(.229,-.012,-.548,.115,**a)),(4.335,_u(.222,-.025,-.542,.115,**a))])
    K=lambda x:[(x,-.186),(x+.29,-.186),(x+.303,-.155),(x+.29,-.124),(x,-.124),(x-.013,-.155)]
    for x in(3.05,3.45,3.85):
        for q in(-1,1): k=H.tru(k,H.dun(K(x),q*.189,q*.4))                                                                                   # khe M-LOK
    for i in range(6):                                                                                                                       # gân ôm nửa dưới
        x=2.71+i*.25;k=H.gop(k,H.tru(H.dun([(-.216,-.292),(-.216,-.30),(-.137,-.521),(.137,-.521),(.216,-.30),(.216,-.292)],x,x+.05,'x',vat=.006),H.dun([(-.19,.0),(-.19,-.30),(-.11,-.49),(.11,-.49),(.19,-.30),(.19,.0)],x-.1,x+.2,'x')))
    v=H.tru(H.dun([(-.18,-.15),(-.18,-.45),(-.10,-.50),(.10,-.50),(.18,-.45),(.18,-.15)],4.27,4.33,'x'),H.tien([(4.1,.118),(4.5,.118)],(0,0,ZO),n=16))
    k=H.gop(k,v,ongr([(4.30,.118),(4.30,.160),(4.338,.160),(4.345,.150),(4.345,.118)],ZO,16));ra(k,'R_nhua2',.002)
CR=-.155                                   # tâm ốp ray
def _rang(x1,x2,n,r,g):
    """Một mặt ray: biên dạng lược ép ngang, đặt ở bán kính r rồi xoay g độ quanh trục ốp."""
    b=(x2-x1)/n;P=[(x1,CR+r-.03),(x1,CR+r+.022)]
    for i in range(n): a=x1+i*b;P+=[(a+b*.2,CR+r+.022),(a+b*.2,CR+r+.058),(a+b*.8,CR+r+.058),(a+b*.8,CR+r+.022)]
    return quay(H.dun(P+[(x2,CR+r+.022),(x2,CR+r-.03)],-.106,.106),g,CR)
def op_ray():
    x1,x2=2.86,4.335
    def tg(h,w,k=.42): return [(y,CR+z) for y,z in((-w*k,h),(w*k,h),(w,h*k),(w,-h*k),(w*k,-h),(-w*k,-h),(-w,-h*k),(-w,h*k))]
    k=H.tru(H.dun(tg(.318,.29),x1,x2,'x',vat=.01),H.dun(tg(.281,.253),x1-.1,x2+.1,'x'))
    for x in(2.99,3.42,3.85):
        for q in(-1,1): k=H.tru(k,vong([[(x+u,q*(y+.06*s),CR+z+.06*s) for u,y,z in((0,.2165,.2195),(.012,.1975,.2385),(.042,.1885,.2475),(.268,.1885,.2475),(.298,.1975,.2385),(.31,.2165,.2195),(.298,.2355,.2005),(.268,.2445,.1915),(.042,.2445,.1915),(.012,.2355,.2005))] for s in(-1,1)]))   # lỗ thuôn mặt vát trên
    k=H.gop(k,_rang(x1+.015,x2-.015,11,.315,0),_rang(x1+.015,x2-.015,11,.315,180),_rang(x1+.17,x2-.17,8,.287,90),_rang(x1+.17,x2-.17,8,.287,-90))
    for x in(x1+.085,x2-.085):
        for q in(-1,1): k=H.gop(k,H.dun([(x-.075,CR-.105),(x+.075,CR-.105),(x+.075,CR+.105),(x-.075,CR+.105)],q*.27,q*.335),tr(x,q*.32,q*.348,CR,.036,6))
    ra(k,'N',.002)
    k=ongr([(2.80,.118),(2.80,.142),(2.98,.142),(2.98,.118)],ZO)                                                                             # cụm trượt đi liền ốp này
    for q in(-1,1):
        k=H.gop(k,H.dun([(1.83,-.30),(2.92,-.30),(2.92,-.085),(1.83,-.085)],q*.114,q*.146),H.dun([(1.98,-.275),(2.92,-.275),(2.92,-.135),(1.98,-.135)],q*.13,q*.156))
    for q in(-1,1): k=H.gop(k,H.hop(2.82,2.90,q*.14,q*.27,-.25,-.12))
    ra(k,'R_thep')
# ---------------- đầu ống đạn, thước ngắm có ray, đầu nòng ----------------
def ong_nap():
    k=H.tien([(4.54,.13),(4.55,.158),(4.565,.168),(4.75,.168),(4.765,.158),(4.79,.13),(4.795,RO),(5.80,RO),(5.803,.106),(5.83,.106),(5.833,.119),(5.925,.119),(5.95,.103)],(0,0,ZO),n=16)
    b=ongr([(5.325,.11),(5.325,.155),(5.337,.167),(5.543,.167),(5.555,.155),(5.555,.11)],ZO,16)
    b=H.gop(b,H.dun([(5.355,-.18),(5.525,-.18),(5.525,-.075),(5.355,-.075)],-.062,.062,vat=.012))                                            # vòng kẹp ống vào nòng
    b=H.gop(b,H.tru(H.dun([(5.375,-.45),(5.525,-.45),(5.515,-.50),(5.495,-.555),(5.475,-.588),(5.44,-.605),(5.405,-.592),(5.385,-.555),(5.38,-.50)],-.028,.028,vat=.007),tr(5.45,-.2,.2,-.535,.028)))   # tai móc dây
    ra(H.gop(k,b),'R_thep')
def ong_noi_dai():
    k=H.tien([(4.385,.10),(4.545,.10),(4.547,.158),(4.56,.169),(4.72,.169),(4.735,.158),(4.755,.13),(4.76,RO),(6.045,RO)],(0,0,ZO),n=16)
    b=ongr([(5.36,.11),(5.36,.142),(5.37,.150),(5.52,.150),(5.53,.142),(5.53,.11)],ZO,16)
    for q in(-1,1):
        P=H.cham([(5.375,ZO+q*.11),(5.515,ZO+q*.11),(5.515,ZO+q*.222),(5.375,ZO+q*.222)],.028,(2,3))
        b=H.gop(b,H.dun(P,-.085,.045,vat=.01),tr(5.445,-.098,-.05,ZO+q*.172,.03))                                                            # hai tai vòng kẹp có vít
    k=H.tru(H.gop(k,b),H.tien([(5.6,.10),(6.2,.10)],(0,0,ZO),n=16));ra(k,'R_thep')
def kinh_ray():
    k=H.dun([(1.01,.165),(2.21,.165),(2.21,.225),(1.01,.225)],-.075,.075,vat=.006)
    k=H.gop(k,H.dun([(1.265,.118),(1.895,.118),(1.895,.205),(1.265,.205)],-.118,.118,vat=.012))                                              # khối kẹp lưng thân máy
    n=7;b=(2.21-1.50)/n;P=[(1.40,.205),(1.40,.245)]
    for i in range(n): a=1.50+i*b;P+=[(a+b*.12,.245),(a+b*.2,.288),(a+b*.72,.288),(a+b*.8,.245)]
    k=H.gop(k,H.dun(P+[(2.21,.245),(2.21,.205)],-.106,.106,vat=.006))
    k=H.gop(k,H.dun([(1.01,.20),(1.51,.20),(1.51,.262),(1.01,.262)],-.095,.095,vat=.004),H.dun([(1.34,.22),(1.51,.22),(1.51,.345),(1.34,.345)],-.085,.085,vat=.008))
    tai=[(1.01,.21),(1.01,.335),(1.065,.412),(1.115,.468),(1.175,.487),(1.23,.460),(1.28,.400),(1.34,.374),(1.51,.368),(1.51,.21)]
    for q in(-1,1): k=H.gop(k,H.dun(tai,q*.058,q*.099,vat=.007),tr(1.165,q*.09,q*.125,.385,.044))                                             # hai tai che, núm chỉnh
    k=H.gop(k,H.hop(1.145,1.185,-.025,.025,.24,.36),ongr([(1.145,.022),(1.145,.052),(1.185,.052),(1.185,.022)],.395,8))                       # lỗ ngắm giữa hai tai
    ra(k,'N',.002)
def dau_tron():
    """Vòng che ren: nối liền dáng nòng tới miệng; mang luôn đoạn chân đầu ruồi dốc xuống phía trước."""
    k=H.tien([(-.145,.117),(.042,.117),(.05,.112),(.05,.094),(.001,.091),(-.145,.091)],n=16,kin=True)
    k=H.gop(k,H.loft([(x,[(-.042,.10),(.042,.10),(.036,z),(-.036,z)]) for x,z in((-.145,.166),(-.08,.158),(-.02,.112))]),H.dun([(-.15,.12),(-.15,.256),(-.118,.246),(-.098,.212),(-.085,.176),(-.05,.14),(-.05,.115)],-.032,.032))
    ra(k,'R_thep');ra(H.tien([(-.004,.094),(.006,.094)],n=12),'D')
def dau_rang_cua():
    r=.137;V=lambda x,q,le=None:[((le if le and i%2 else x),q*math.cos(2*math.pi*(i+.5)/16),q*math.sin(2*math.pi*(i+.5)/16)) for i in range(16)]
    T=[(-.142,.091),(-.142,.122),(-.125,r)]+[(-.02+i*.05+d,q) for i in range(3) for d,q in((0,r),(.012,r-.013),(.026,r-.013),(.038,r))]
    k=vong([V(*t) for t in T]+[V(.515,r,.60),V(.502,r-.022,.585),V(.03,r-.026),V(.02,.091)],True)
    for g in range(30,390,60):                                                                                                               # sáu khe thoát khí, đáy khe in đen
        k=H.tru(k,quay(H.dun([(.19,.0),(.20,.020),(.225,.028),(.43,.028),(.455,.020),(.465,.0),(.455,-.020),(.43,-.028),(.225,-.028),(.20,-.020)],-.3,-.119),g))
    ra(k,'R_thep');ra(H.tien([(-.004,.094),(.034,.094)],n=12),'D')
PK=dict(bang={n:dan(f,'Mount_Stock') for n,f in dict(go=bang_go,nhua=bang_nhua,gap=bang_gap,tay_cam=bang_tay_cam).items()},
        op={n:dan(f,'Mount_Forend') for n,f in dict(go=op_go,mlok=op_mlok,ray=op_ray).items()},
        ong={n:dan(f,'Mount_Tube') for n,f in dict(nap=ong_nap,noi_dai=ong_noi_dai).items()},
        kinh=dict(ray=dan(kinh_ray,'Mount_Optic')),dau=dict(tron=dau_tron,rang_cua=dau_rang_cua))
# ---------------- bản nét: lấy đúng lưới bản nhẹ, bo mép 0,6 mm rồi thêm chi tiết mảnh. Chỉ để in, không vào game ----------------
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
def _dom(hat,tl,nguong):
    """Trường nhiễu mảng của vân gỗ: âm là trong mảng. tl: độ dày mảng theo ba trục (số lớn = mảng ngắn)."""
    g=np.random.default_rng(hat);W=[(g.normal(size=3)*tl,g.uniform(0,6.28)) for _ in range(9)]
    return lambda x,y,z: X.F(nguong)-sum(np.sin(X.F(w[0])*x+X.F(w[1])*y+X.F(w[2])*z+X.F(p)) for w,p in W)
VAN_GO=((None,'R_go'),((5,(.55,4,22),1.9),'R_go2'),((17,(.5,4,24),2.2),'R_go3'))                      # nền óc chó, vân sẫm và vân sáng chạy dọc
def _net(ten,cat=(),them_=(),o=.0045,tg=26000,P=None):
    """Bản nét của bộ phận `ten`: mỗi khối bản nhẹ một khối nét. cat: rãnh, đường ghép (một lớp tối mỏng nằm đúng trên mặt khối đầu). P: điểm gắn của món, để dời cat và them_ (đo theo tọa độ súng) về gốc."""
    def g():
        v=DIEM[P] if P else (0,0,0);v=v[0] if isinstance(v[0],tuple) else v;dich=lambda s:s.doi(*[-a for a in v])
        for i,k in enumerate(kit.PARTS[ten]):
            s=_truong(k);n=len(k.data.polygons);c_=o if max(s.hi-s.lo)>.6 else .003
            if i==0 and cat:
                R=[dich(c) for c in cat]
                X.M(ten+'_ranh','R_ranh',X.S(lambda x,y,z,b=s:np.maximum(np.abs(b.f(x,y,z)+.001)-.0035,np.minimum.reduce([np.broadcast_to(c.f(x,y,z),(x.size,y.size,z.size)) for c in R])).astype(np.float32),s.lo,s.hi),c_,60000)
            if k['chat']=='R_go':                     # gỗ: mỗi màu vân là một lớp vỏ, ngoài mảng của nó thì chìm dần dưới lớp trước
                for j,(d,ch) in enumerate(VAN_GO):
                    t=X.F(.002*(len(VAN_GO)-1-j));f=_dom(d[0]+i+len(ten),*d[1:]) if d else None
                    X.M(f'{ten}_{i}_{j}',ch,X.S((lambda x,y,z,t=t,f=f,b=s:b.f(x,y,z)+t+np.clip(X.F(.09)*f(x,y,z),0,X.F(.02))) if f else (lambda x,y,z,t=t,b=s:b.f(x,y,z)+t),s.lo,s.hi),.0055,140000)
            else: X.M(f'{ten}_{i}',k['chat'],s,c_,tg if n>250 else 9000)
        for m,t in them_: X.M(ten+'_them',m,dich(t),.002,900)
    return g
def _khac(x,r,w=.011,sau=.012,z=0): return X.tien([(x-w/2,r+.05),(x+w/2,r+.05)],(0,0,z),trong=[(x-w,r-sau),(x+w,r-sau)],bo=0)   # rãnh vòng quanh nòng hay ống đạn
def _vach(P,y1,y2,w=.011):
    """Rãnh mảnh vẽ theo đường (x,z) trên mặt hông, từ y1 tới y2."""
    from shapely.geometry import LineString
    return X.dun(LineString(P).buffer(max(w,.0105)/2,quad_segs=4),y1,y2,'y',.001)
def _vien(x,z,r,y,w=.011,q=-1):
    """Rãnh tròn quanh một chốt hay ốc trên hông."""
    return X.dun(X.tron(x,z,r+max(w,.0105)/2).difference(X.tron(x,z,r-max(w,.0105)/2)),q*y,q*(y+.1),'y',.001)
def _khia(x1,x2,r,n=40,buoc=.046):
    """Khía trám quanh ống đạn từ x1 tới x2: rãnh chéo hai chiều tối, hạt trám giữ màu thép."""
    def f(x,y,z):
        a=np.arctan2(y,z-X.F(ZO))*X.F(n/2);b=x*X.F(math.pi/buoc);d=X.F(.011)*np.minimum(np.abs(np.sin(a+b)),np.abs(np.sin(a-b)))-X.F(.0042)
        return np.maximum(np.maximum(d,X.F(x1)-x),x-X.F(x2)).astype(np.float32)
    return X.S(f,(x1,-r-.02,ZO-r-.02),(x2,r+.02,ZO+r+.02))
_o=lambda P,y1,y2:[X.dun(P,q*y1,q*y2,'y',.001) for q in(-1,1)]          # tô sẫm lòng một hốc ở cả hai hông
B_,O_,N_='Mount_Stock','Mount_Forend','Mount_Tube'
NET=dict(
 than_may=_net('than_may',[_vien(x,z,.034,.155,q=q) for x,z in((.54,-.279),(1.01,-.285)) for q in(-1,1)]
   +[_vien(x,.02,.020,.155,q=1) for x in(1.30,2.05)]+[X.tien([(.150,.022),(.4,.022)],(x,0,0),'z',bo=0) for x in(1.02,1.26,1.96,2.16)],o=.0045,tg=30000),
 cum_co=_net('cum_co',[_vien(.455,-.545,.036,.074,q=q) for q in(-1,1)]+[_vach([(.36,-.452),(1.36,-.452)],y1,y2,.0105) for y1,y2 in((-.2,-.06),(.06,.2))]),
 co=_net('co',o=.003),
 khoa_nong=_net('khoa_nong',[_vien(2.06,-.035,.014,.112,.0105)],o=.004),
 nong=_net('nong'),
 thanh_truot=_net('thanh_truot'),
 kinh_ray=_net('pk_kinh_ray',[_vien(1.165,.385,.030,.12,q=q) for q in(-1,1)]+[_vach([(1.30,.150),(1.86,.150)],y1,y2) for y1,y2 in((-.3,-.10),(.10,.3))]+[_vien(1.43,.285,.022,.08)],o=.004,P='Mount_Optic'),
 bang_go=_net('pk_bang_go',P=B_),
 bang_nhua=_net('pk_bang_nhua',P=B_),
 bang_tay_cam=_net('pk_bang_tay_cam',P=B_),
 bang_gap=_net('pk_bang_gap',[_vien(x,z,.036,.150,q=q) for x,z in((.29,-.03),(.26,-.33)) for q in(-1,1)],[],P=B_),
 op_go=_net('pk_op_go',P=O_),
 op_mlok=_net('pk_op_mlok',[c for x in(3.05,3.45,3.85) for c in _o([(x-.01,-.183),(x+.292,-.183),(x+.292,-.127),(x-.01,-.127)],.186,.198)],P=O_),
 op_ray=_net('pk_op_ray',[_vien(x,CR,.030,.338,q=q) for x in(2.945,4.25) for q in(-1,1)],o=.005,P=O_),
 ong_nap=_net('pk_ong_nap',[_khia(4.585,4.735,.168),_khac(5.818,.106,z=ZO)],o=.0035,P=N_),
 ong_noi_dai=_net('pk_ong_noi_dai',[_khia(4.575,4.71,.169),_khac(5.98,RO,z=ZO)],o=.0035,P=N_),
 dau_tron=_net('pk_dau_tron',o=.003),
 dau_rang_cua=_net('pk_dau_rang_cua',[X.tien([(.18,.1235),(.475,.1235)],bo=0)],o=.003))
THAO=dict(bang=(-1.1,0,0),op=(.1,0,-1.15),thanh_truot=(-.2,0,-.7),khoa_nong=(0,0,.75),nong=(1.1,0,.6),ong=(1.3,0,-.45),cum_co=(-.2,0,-.75),co=(-.2,0,-1.1),nap_tiep_dan=(.3,0,-.45),kinh=(0,0,.75),dau=(2.0,0,.6))
MO=dict(op=(-.7,0,0),pk_op_ray=(-.5,0,0),thanh_truot=(-.7,0,0),khoa_nong=(-.68,0,0))
# Máy ảnh của ảnh mẫu, kiểm bằng do/goc_may.py. a: tâm miệng nòng; b: trục nòng ở mép sau khớp báng, theo hướng nòng đọc từ hai mép nòng trên 15 cột ảnh.
ANH_MAU=dict(co=(1344,756),yaw=31,pitch=21.95,xa=100.0,nhin=(3,0,0),a=(6.05,0,0),b=(0,0,0),pa=(984,444.3),pb=(464,328),luoi=(-.4,6.4,-1.0,.6),
             den=((3.0,0,0),8.8),vung_than=(440,315,1000,500))
MOC=[((6.05,0,0),(984,444.3),'tâm miệng nòng'),((5.95,0,-.29),(975.7,472.3),'tâm nắp ống đạn (nòng tới ống đạn 29 mm)'),((.54,-.16,-.28),(500.7,369.5),'chốt sau cụm cò'),
     ((5.44,0,-.605),(930,489),'đáy tai móc dây của vòng kẹp'),((1.01,-.16,-.285),(541.7,378.2),'chốt trước cụm cò'),((.79,0,-.75),(530.7,413.2),'chỗ vòng cò xuống thấp nhất trên ảnh'),((5.80,0,.26),(963.5,414.5),'đỉnh đầu ruồi'),((-.05,0,-.17),(460,342),'mép trên đuôi khớp báng')]
BAY={'bang_go':((.42,-.158,-.44),(345,190)),'bang_nhua':((.45,-.14,-.62),(312,343)),'bang_gap':((.42,-.157,-.40),(266,476)),'bang_tay_cam':((.45,-.14,-.62),(263,579)),
     'op_ray':((4.335,0,CR),(1003,348)),'op_mlok':((4.34,0,ZO),(1041,279)),'op_go':((4.34,0,ZO),(1079,206)),'ong_noi_dai':((4.545,0,ZO),(1129,381)),
     'kinh_ray':((1.25,-.1,.165),(457,174)),'dau_rang_cua':((5.86,0,0),(1049,518.5))}
import may_anh as _ma                      # nắp ống và vòng che ren nằm ngay trên súng trong ảnh mẫu: bày đúng chỗ lắp
for _m in('ong_nap','dau_tron'): BAY[_m]=(tuple(_ma.May(**ANH_MAU).sau((800,450))),(800,450))

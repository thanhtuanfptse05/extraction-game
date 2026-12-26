"""Chuẩn khớp của súng tháo lắp (khung: docs/design/model/khung-sung.md, mục "Chuẩn khớp").
Thân súng khai điểm gắn; mỗi phụ kiện dựng QUANH GỐC TỌA ĐỘ, gốc là điểm gắn của nó; khop.dung() đặt gốc của món trùng điểm gắn cùng tên trên thân.
Không tệp nào của một khẩu tự dời phụ kiện về chỗ lắp.

Năm luật:
 1. Mỗi điểm gắn là một Empty; trên thân và trên phụ kiện cùng một tên (Mount_Optic, Mount_Muzzle, Mount_Mag, Mount_Stock).
 2. Trục Y của Empty chỉ ra ngoài thân, trục Z chỉ lên; khi Y đã chỉ lên hay xuống thì Z chỉ về đầu nòng.
 3. Gốc của phụ kiện nằm đúng điểm gắn.
 4. Mỗi loại khớp một bộ kích thước, khai một lần: ray và cổ nòng ở tệp này (mọi khẩu dùng chung), ổ băng đạn và mặt báng ở KHOP đầu tệp của từng khẩu.
 5. Phụ kiện lấn nhẹ vào thân (LAN), không để hai mặt trùng khít.

Trục dựng của một phụ kiện (súng: nòng +X, lên +Z, bên phải -Y; 1 = 100 mm), gốc (0,0,0) là điểm gắn:
  kinh  gốc ở giữa mặt trên của ray, dưới giữa chân kẹp; kính mọc lên +Z, nhìn về +X
  dau   gốc ở tâm mặt miệng nòng; món mọc ra +X, phần trùm lùi về -X không quá chiều dài cổ nòng
  dan   gốc ở tâm miệng ổ băng đạn; băng mọc xuống -Z, phần cắm vào ổ nằm ở +Z
  bang  gốc ở tâm mặt sau thân; báng mọc về -X, phần cắm vào thân nằm ở +X
Điểm gắn của khẩu nghiêng (ổ băng đạn chếch) thì khai hướng ra trong DIEM; món vẫn dựng thẳng theo trục trên.
Khớp kiểu ôm (báng gỗ ôm cả thân máy, bắt vít từ dưới lên): hướng ra của điểm gắn khác hẳn hướng chuẩn nhưng món nên dựng theo trục súng.
Khẩu khai TRUC_MON={'Mount_Stock':((0,0,-1),(1,0,0))} (hướng ra, hướng lên lúc dựng món); trùng với hướng trong DIEM thì món chỉ được dời, không bị xoay."""
import itertools
import bpy
from mathutils import Vector,Matrix
import kit
from kit import bo,PARTS,than,hop,ong,tien
LAN=.004                                   # mọi món lấn vào thân bấy nhiêu ở mặt khớp (0,4 mm)
# ---- ray chuẩn (mọi khẩu, mọi kính): rộng 21,2 mm ----
RAY_R=.106                                 # nửa bề rộng
RAY_BUOC=.10;RAY_RANG=.052;RAY_RANG_CAO=.03  # bước răng, dài răng, cao răng
RAY_CAO=.075                               # mặt trên của ray tới đáy thanh ray
RAY_KEP=.08                                # má kẹp của kính ôm xuống dưới mặt ray bấy nhiêu
# ---- cổ nòng chuẩn theo lớp súng: bán kính, chiều dài. Món đầu nòng trùm lên đúng đoạn này ----
CO_NONG=dict(luc=(.07,.12),lien=(.08,.12),truong=(.095,.15))
CHO=dict(kinh='Mount_Optic',dau='Mount_Muzzle',dan='Mount_Mag',bang='Mount_Stock')
HUONG={'Mount_Optic':((0,0,1),(1,0,0)),'Mount_Muzzle':((1,0,0),(0,0,1)),'Mount_Mag':((0,0,-1),(1,0,0)),'Mount_Stock':((-1,0,0),(0,0,1))}   # hướng ra, hướng lên chuẩn
DIEM_GAME=('Grip','SupportHand','MuzzlePoint','EjectPoint','AimPoint')
DAT={}                                     # bộ phận pk_... -> ma trận đặt món đó lên thân (để thay bằng khối đã in chi tiết)
EMPTY=[]                                   # mọi Empty đã tạo: thân và phụ kiện
def ray(x1,x2,z,m='S',y=0,chim=.02):
    """Thanh ray chuẩn từ x1 tới x2, mặt trên ở cao z. Thanh chìm thêm `chim` dưới đáy chuẩn để lấn vào thân. Dựng trong bộ phận đang mở."""
    zt,zb=z-RAY_RANG_CAO+.002,z-RAY_CAO-chim
    s=[(y-RAY_R,zt),(y+RAY_R,zt),(y+RAY_R,zt-.018),(y+RAY_R*.74,zt-.045),(y+RAY_R*.74,zb),(y-RAY_R*.74,zb),(y-RAY_R*.74,zt-.045),(y-RAY_R,zt-.018)]
    than([(x1,s),(x2,s)],m);n=int((x2-x1+1e-6)/RAY_BUOC);du=(x2-x1-n*RAY_BUOC)/2
    for i in range(n): hop(x1+du+RAY_BUOC*(i+.5),z-RAY_RANG_CAO/2,RAY_RANG,RAY_RANG_CAO,2*RAY_R,m,y,0)
def co_nong(x,lop,m='S',z=0,y=0):
    """Cổ nòng chuẩn của lớp súng `lop`, mặt miệng nòng ở x. Nòng của khẩu nối vào sau đoạn này (dày hay mỏng hơn đều được)."""
    r,L=CO_NONG[lop];ong(x-L,x,r,r*.5,m,10,z,y);tien([(x-L,r*.5+.004),(x-.035,r*.5+.004)],'D',10,z,y)
def _khung(p,out,up):
    y,z=Vector(out).normalized(),Vector(up).normalized();x=y.cross(z).normalized();z=x.cross(y).normalized();M=Matrix((x,y,z)).transposed().to_4x4();M.translation=Vector(p);return M
def diem(G,co=None):
    """Bảng điểm của khẩu: tên -> (vị trí, hướng ra, hướng lên). DIEM của khẩu ghi (x,y,z), hoặc ((x,y,z), hướng ra), hoặc ((x,y,z), hướng ra, hướng lên).
    Điểm dời theo món đang lắp (nòng thay được, dài ngắn khác nhau): khẩu khai DIEM_THEO={'nong':{'dai':{'Mount_Muzzle':(x,y,z)},...}}.
    co: chỗ gắn -> món đang lắp; chỗ không ghi thì lấy món mặc định."""
    D={};co={**getattr(G,'MAC_DINH',{}),**(co or {})};B=dict(G.DIEM)
    for c,bang in getattr(G,'DIEM_THEO',{}).items(): B.update(bang.get(co.get(c),{}))
    for ten,v in B.items():
        v=v if isinstance(v[0],(tuple,list)) else (v,);o,u=HUONG.get(ten,((0,0,1),(1,0,0)))
        if len(v)>1: o=v[1];u=v[2] if len(v)>2 else ((1,0,0) if abs(Vector(o).normalized().z)>.7 else (0,0,1))
        D[ten]=(Vector(v[0]),Vector(o).normalized(),Vector(u).normalized())
    return D
def theo(G):
    """Điểm gắn -> chỗ gắn mà nó dời theo (Mount_Muzzle -> nong)."""
    return {t:c for c,bang in getattr(G,'DIEM_THEO',{}).items() for d in bang.values() for t in d}
def bien_the(G):
    """Mọi cách lắp các món làm dời điểm gắn: [{}] khi khẩu không có DIEM_THEO, ngược lại [{'nong':'dai'},{'nong':'ngan'},...]."""
    H=[c for c in getattr(G,'DIEM_THEO',{}) if G.LAP_DUOC.get(c)];return [dict(zip(H,b)) for b in itertools.product(*(G.LAP_DUOC[c] for c in H))]
def _empty(ten,mount,M,cua):
    e=bpy.data.objects.new(ten,None);e.empty_display_size=.1;e['mount']=mount;e['cua']=cua;bpy.context.collection.objects.link(e);e.matrix_world=M;EMPTY.append(e);return e
def xoa():
    for e in EMPTY:
        if e.name in bpy.data.objects: bpy.data.objects.remove(e)
    EMPTY.clear();DAT.clear()
def cho_gan(G): return dict(CHO,**getattr(G,'CHO_THEM',{}))
def lap_mon(G,p,D=None):
    """Dựng món `p` (<chỗ>_<loại>) quanh gốc rồi đặt gốc của nó trùng điểm gắn cùng tên trên thân."""
    import phu_kien_chung as C
    D=D or diem(G);c,l=p.split('_',1);ten=cho_gan(G)[c];assert ten in D,f'{G.__name__}: chưa khai điểm gắn {ten} cho món {p}'
    bo('pk_'+p);ds=PARTS['pk_'+p];n=len(ds);f=getattr(G,'PK',{}).get(c,{}).get(l)
    if f: f()
    elif c=='kinh' and l in C.KINH: C.lap(l,(0,0,0),cao=getattr(G,'KINH_CAO',False))
    elif c=='dau' and l in C.DAU: C.lap(l,(0,0,0,CO_NONG[G.LOP][0]),**(dict(co=G.LOP) if l=='giam_thanh' else {}))
    else: raise KeyError(f'{G.__name__}: không có món {p} (không ở PK của khẩu, không ở bộ dùng chung)')
    pos,out,up=D[ten];K=_khung(pos,out,up);M=K@_khung((0,0,0),*getattr(G,'TRUC_MON',{}).get(ten,HUONG.get(ten,(out,up)))).inverted()
    DAT['pk_'+p]=M
    for o in ds[n:]:
        for q in [o]+[m.object for m in o.modifiers if m.type=='BOOLEAN']: q.matrix_world=M@q.matrix_basis      # món chưa có cha: matrix_basis là vị trí nó vừa được dựng
    _empty(f'pk_{p}.{ten}',ten,K,'pk_'+p)
    if c=='dau':       # điểm đạn bay ra của món đầu nòng: đầu mút của nó theo hướng ra
        bpy.context.view_layer.update();xa=max((o.matrix_world@v.co-pos).dot(out) for o in ds[n:] for v in o.data.vertices)
        _empty(f'pk_{p}.MuzzlePoint','MuzzlePoint',_khung(pos+out*xa,out,up),'pk_'+p)
def dung(G,ds):
    """Dựng thân theo các chỗ gắn đang có món, đặt Empty của thân, rồi lắp từng món. Chỗ trống lấy món mặc định (MAC_DINH của khẩu)."""
    xoa();ds=list(ds);co={p.split('_',1)[0]:p.split('_',1)[1] for p in ds}
    for c,l in getattr(G,'MAC_DINH',{}).items():
        if c not in co: ds.append(f'{c}_{l}');co[c]=l
    D=diem(G,co);G.than_sung(co)
    for ten,(p,o,u) in D.items(): _empty(f'{G.__name__}.{ten}',ten,_khung(p,o,u),'than')
    for p in ds: lap_mon(G,p,D)
    return ds
def tran(G,co=None):
    """Thân trần: không món nào, kể cả món mặc định (để kiểm mặt khớp). co: món làm dời điểm gắn (nòng thay được) thì lắp sẵn, vì cổ nòng nằm trên nó."""
    xoa();D=diem(G,co);G.than_sung({})
    for ten,(p,o,u) in D.items(): _empty(f'{G.__name__}.{ten}',ten,_khung(p,o,u),'than')
    for c,l in (co or {}).items(): lap_mon(G,f'{c}_{l}',D)
def dung_khau(G,ds):
    """Điểm vào chung của mọi công cụ: khẩu theo chuẩn khớp (có DIEM) đi qua dung(); tệp cũ tự dựng bằng G.dung."""
    return dung(G,ds) if hasattr(G,'DIEM') else G.dung(ds)
def moi_mon(G):
    """Mọi món khẩu lắp được, theo LAP_DUOC của khẩu: ['kinh_holo', 'dan_30', ...]."""
    return [f'{c}_{l}' for c,ls in G.LAP_DUOC.items() for l in ls]
def bang_diem(G):
    """Bảng điểm gắn để xuất kèm model (vị trí, hướng ra, hướng lên theo trục súng); bước xuất sang Roblox đổi trục sau."""
    return {t:dict(pos=[round(x,4) for x in p],dir=[round(x,4) for x in o],up=[round(x,4) for x in u]) for t,(p,o,u) in diem(G).items()}

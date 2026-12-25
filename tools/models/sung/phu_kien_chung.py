"""Kính ngắm và đầu nòng dùng chung cho mọi khẩu. Mỗi món đo từ ảnh mẫu của một khẩu có nó (ghi ở từng hàm).
Cách dùng trong tệp của một khẩu:
    import phu_kien_chung as C
    bo('pk_kinh_holo'); C.lap('holo',GAN['kinh'])
    bo('pk_dau_giam_thanh'); C.lap('giam_thanh',GAN['dau'])
Gốc của kính: giữa mặt trên của ray. Gốc của đầu nòng: tâm miệng nòng (món trùm lùi về sau 0,1 đến 0,15). Đơn vị: 1 = 100 mm. GAN['dau'] có số thứ tư là bán kính nòng, cỡ đầu nòng tự theo nòng.
Mọi số đo trong hàm tính từ đáy chân kẹp và mép sau chân kẹp; hàm lap() dời về gốc.
Món có tên trong phu_kien_nhe.MON là bản mặt vát đã chốt (bản nét ở phu_kien_net.py, in bằng in_chi_tiet.py); món còn lại là bản tạm, sẽ dựng lại.
LỖI ĐÃ BIẾT: bề dày ngang là số ước từ mặt trước lộ trong ảnh; vạch chia, chữ, hoa văn nhỏ trong ảnh không dựng."""
from kit import *
from kit import CUR,_xong
import khop as K
import phu_kien_nhe as H,in_chi_tiet as I
RAY=K.RAY_KEP                              # chân kẹp ăn xuống dưới mặt ray bấy nhiêu (chuẩn khớp)
def _chan(x1,x2,w,h,m='S',vit=(),kep=None):
    """Chân kẹp ray: khối có rãnh dọc ở đáy, vát mép trên, vít hai bên. kep: các đoạn (x1,x2) có má kẹp xuống tới đáy; ngoài đoạn đó đáy cao hơn."""
    r=K.RAY_R-K.LAN;w=max(w,r+.035)          # lòng kẹp theo ray chuẩn, lấn vào hông ray; má kẹp dày ít nhất 3,5 mm
    def s(d): return [(-w,d),(-w,h-.025),(-w+.025,h),(w-.025,h),(w,h-.025),(w,d),(r,d),(r,RAY),(-r,RAY),(-r,d)]
    if kep:
        t=[]
        for a,b in kep: t+=[(a,s(0)),(b,s(0)),(b+.02,s(.045))]
        t=[q for q in t if q[0]<=x2+1e-6];o=[];
        for i,q in enumerate(t):
            if i and q[0]-t[i-1][0]>.03 and t[i-1][1]==s(.045): o.append((q[0]-.02,s(.045)))
            o.append(q)
        than(o,m)
    else: than([(x1,s(0)),(x2,s(0))],m)
    for x,z,r_ in vit: oc(x,z,w,r_,m)
def _tron(zt,zb,w,x1,x2,m,vat=.035):
    """Khối hộp bo vát dọc trục X."""
    k=vat/(zt-zb);than([(x1,mc(zt,zb,w,1-vat/w,1-vat/w,k,k)),(x2,mc(zt,zb,w,1-vat/w,1-vat/w,k,k))],m)
def _nut(x,y1,y2,z,r,m='S',n=10,rn=None):
    """Núm vặn bên phải súng, trục ngang."""
    tru((x,y1,z),(x,y2,z),r,m,n,rn)
def _xoay(goc,huong,bd,m,n=12):
    """Khối tiện quanh trục đứng ('z') hoặc trục ngang ra bên phải súng ('y'): bd=[(khoảng cách từ gốc, bán kính)]."""
    o=moi(tien,bd,m,n);gx,gy,gz=goc
    for v in o.data.vertices:
        x,y,z=v.co;v.co=(gx-z,gy+y,gz+x) if huong=='z' else (gx+y,gy-x,gz+z)
    return o
def _cung(x1,x2,r1,r2,z,goc,m,n=6):
    """Miếng đệm cong ôm lưng ống, rộng ±goc độ."""
    P=[math.radians(-goc+2*goc*i/n) for i in range(n+1)]
    s=[(r2*math.sin(a),z+r2*math.cos(a)) for a in P]+[(r1*math.sin(a),z+r1*math.cos(a)) for a in P[::-1]]
    return moi(than,[(x1,s),(x2,s)],m)
def _bao(P,m):
    """Khối bao lồi của các điểm (nắp hộp có mặt gập)."""
    bm=bmesh.new()
    for p in P: bm.verts.new(p)
    r=bmesh.ops.convex_hull(bm,input=bm.verts);bmesh.ops.delete(bm,geom=[v for v in r['geom_interior']+r['geom_unused'] if isinstance(v,bmesh.types.BMVert)],context='VERTS');bmesh.ops.dissolve_limit(bm,angle_limit=.01,verts=bm.verts,edges=bm.edges)
    return _xong(bm,m)
def _vit(x,z,w,r,m='S',lo=2):
    """Đầu ốc sáu cạnh nổi hai bên. lo: số bên có lỗ đen (0, 1 bên phải, 2)."""
    for q in(-1,1):
        tru((x,q*(w-.01),z),(x,q*(w+.012),z),r,m,6)
        if q<lo-1 or lo==2: tru((x,q*w,z),(x,q*(w+.014),z),r*.5,'D',4)
def _kinh(x,z,r,m,n=10):
    """Mặt kính: đĩa mỏng."""
    tien([(x-.012,r),(x,r)],m,n,z)
def _vong_diem(R,m):
    """Khối nối các vòng điểm bất kỳ cùng số đỉnh (vành cắt chéo)."""
    bm=bmesh.new();V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0]);bm.faces.new(V[0]);bm.faces.new(V[-1][::-1])
    for a,b in zip(V,V[1:]):
        for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    return _xong(bm,m)
def _cum_num(x,z,rt,z_dinh,r_nut,y_nut,ru=.16):
    """Cụm núm chỉnh giữa ống: khối phình, núm trên, núm phải."""
    tien([(x-ru*.95,ru*.72),(x-ru*.5,ru),(x+ru*.5,ru),(x+ru*.95,ru*.72)],'S',8,z)
    _xoay((x,0,z+ru*.6),'z',[(0,rt*.86),(z_dinh-.1-z-ru*.6,rt*.86),(z_dinh-.095-z-ru*.6,rt),(z_dinh-z-ru*.6,rt*.95)],'S',8)
    _xoay((x,-ru*.6,z),'y',[(0,r_nut*.85),(y_nut-.075-ru*.6,r_nut),(y_nut-ru*.6,r_nut*.94)],'S',8)
def ong_ngan():
    """Kính ống ngắn phóng đại thấp (ảnh mẫu MP5)."""
    _chan(0,.835,.117,.145,kep=((0,.24),(.57,.835)));_vit(.11,.08,.117,.045,lo=0);_vit(.68,.08,.117,.045,lo=0);z=.455
    tien([(-.27,.156),(.05,.15),(.06,.163),(.17,.163),(.25,.115),(.96,.115),(1.02,.127),(1.24,.127),(1.24,.105),(1.165,.105)],'S',12,z);_kinh(-.268,z,.11,'K',10);_kinh(1.18,z,.096,'K6',12)
    for a,b in((.25,.41),(.83,1.0)):
        tien([(a,.152),(b,.152)],'S',10,z);hop((a+b)/2,.24,b-a,.24,.16,'S',0,0)
        tru(((a+b)/2,-.12,z+.055),((a+b)/2,-.15,z+.062),.022,'D',4)
    _cum_num(.61,z,.103,.735,.107,.215)
def phan_xa():
    """Kính phản xạ hở, chân nâng (ảnh mẫu M4A1)."""
    _chan(0,.57,.135,.15,vit=((.23,.075,.055),));_tron(.255,.14,.12,.02,.55,'S',.015)
    o=moi(tam,[(-.17,.34),(-.1,.275),(.56,.275),(.56,.4),(.1,.4),(-.0,.47),(-.17,.47)],.25,'S',0,.018);khoet(o,moi(tam,[(-.04,.43),(.1,.36),(.13,.36),(.13,.6),(-.04,.6)],.13,'D',0,0))
    _tron(.335,.27,.1,-.13,.0,'S',.012);tru((.25,0,.39),(.25,0,.455),.085,'S',12);oc(.1,.33,.125,.035)
    o=moi(than,[(.41,mc(.7,.39,.155,.62,1,.3,.02)),(.54,mc(.7,.39,.155,.62,1,.3,.02))],'S');khoet(o,moi(than,[(.3,mc(.665,.43,.12,.62,.8,.3,.1)),(.7,mc(.665,.43,.12,.62,.8,.3,.1))],'D'));than([(.465,mc(.67,.425,.123,.62,.8,.3,.1)),(.48,mc(.67,.425,.123,.62,.8,.3,.1))],'K2')
def cham_do_nho():
    """Kính chấm đỏ nhỏ cho súng lục (ảnh mẫu Desert Eagle), phóng 1,6 lần để đúng cỡ kính thật 47 mm."""
    k=1.6;w=.105;_chan(0,.55,w,.115,vit=((.25,.05,.045),))
    o=moi(tam,[(x*k,z*k) for x,z in((.004,.076),(.335,.076),(.33,.262),(.31,.272),(.24,.269),(.215,.24),(.2,.185),(.18,.158),(.004,.152))],.21,'N',0,.02)
    khoet(o,moi(than,[(.28,mc(.408,.165,.08,.6,.9,.35,.1)),(.7,mc(.408,.165,.08,.6,.9,.35,.1))],'D'),moi(hop,.21,.26,.16,.12,.1,'D',0,0))
    than([(.45,mc(.411,.162,.082,.6,.9,.35,.1)),(.465,mc(.411,.162,.082,.6,.9,.35,.1))],'K2');_nut(.09,-.1,-.112,.185,.036,'S',8)
def cham_do_hop():
    """Kính chấm đỏ hộp kín (ảnh mẫu Glock), phóng 1,4 lần để đúng cỡ kính thật."""
    k=1.4;w=.112;_chan(0,.58,w,.115,vit=((.25,.05,.04),))
    o=moi(than,[(x*k,mc(zt*k,.088*k,.142,.55,.95,.32,.05)) for x,zt in((0,.285),(.03,.31),(.16,.318),(.19,.3),(.33,.305),(.36,.328),(.385,.323))],'N')
    khoet(o,moi(than,[(.44,mc(.41,.16,.105,.65,.8,.28,.15)),(.7,mc(.41,.16,.105,.65,.8,.28,.15))],'D'),moi(hop,-.02,.3,.1,.2,.16,'D',0,0))
    than([(.46,mc(.412,.158,.107,.65,.8,.28,.15)),(.475,mc(.412,.158,.107,.65,.8,.28,.15))],'K2');hop(.022,.3,.012,.2,.16,'K',0,0)
    _nut(.33,-.13,-.185,.285,.125,'S',12,.117);hop(.33,.285,.012,.15,.01,'D',-.186,0);_nut(.12,-.13,-.165,.265,.062,'S',10);_nut(.12,-.16,-.17,.265,.026,'D',8);tru((.13,0,.42),(.13,0,.455),.065,'S',10)
def lang_tru():
    """Kính lăng trụ ngắn, vành trước to nhiều mặt (ảnh mẫu AWM)."""
    _chan(0,.565,.11,.122);z=.395
    _xoay((.245,-.1,.08),'y',[(0,.08),(.03,.08),(.08,.063)],'S',10);_xoay((.245,-.178,.08),'y',[(0,.034),(.006,.034)],'D',5)
    than([(.03,mc2(.235,.12,.13,(.125,.21),(.085,.15),.085)),(.6,mc2(.235,.12,.13,(.125,.21),(.085,.15),.085))],'S')
    tien([(-.305,.176),(-.212,.183),(-.206,.166),(-.192,.166),(-.186,.183),(-.1,.183),(.02,.163)],'S',12,z-.012);_kinh(-.304,z-.012,.135,'K6',10)
    B=lambda zt,d,k=1.:mc2(zt,.205+d,.098*k,(.188*k,zt-.09),(.188*k,.285+d),.13*k)
    than([(-.01,B(.59,0)),(.615,B(.628,0)),(.65,B(.6,.03,.88))],'S')                       # thân hộp vai vát rộng, vát mép trước
    tien([(.64,.172),(.675,.172),(.69,.203),(.76,.222),(.83,.25),(.915,.257),(.915,.212),(.815,.212)],'S',12,z+.01);_kinh(.84,z+.01,.19,'K6',12)
    _xoay((.165,0,.595),'z',[(0,.078),(.022,.078),(.03,.092),(.082,.08)],'S',10)
    hop(.49,.622,.26,.04,.17,'S',.005,0);tam([(.375,.63),(.385,.686),(.6,.694),(.618,.68),(.618,.63)],.145,'S',.005,0);hop(.475,.688,.11,.008,.045,'D',-.012,0,2)
    tam([(.422,.3),(.422,.485),(.578,.485),(.578,.3)],.035,'S',-.192,0)
    _xoay((.235,-.17,.402),'y',[(0,.1),(.085,.095),(.104,.08)],'S',10)
def hai_nac():
    """Kính hai nấc phóng đại, ống to liền khối, hai má trước ôm đế, hai cần kẹp (ảnh mẫu M249)."""
    z=.425;hop(.52,.135,.96,.11,.24,'S',0,0)
    for q in(-1,1): tam([(.72,.42),(.72,.3),(.81,.225),(.955,.03),(1.135,.03),(1.135,.28),(1.01,.325),(.95,.42)],.065,'S',q*.158,0)
    _xoay((1.02,-.158,.158),'y',[(0,.06),(.046,.06)],'H',10);_xoay((1.02,-.2,.158),'y',[(0,.022),(.008,.022)],'D',5)
    tam([(.86,.085),(.86,.23),(1.08,.23),(1.105,.21),(1.105,.085)],.25,'S',0,0)
    for d in(.0,.465):                                                                      # cần kẹp
        tam([(d+.0,.02),(d+.0,.092),(d+.17,.1),(d+.21,.125),(d+.465,.115),(d+.465,.05)],.07,'S',-.165,0)
        tam([(d+.235,.0),(d+.225,.045),(d+.26,.07),(d+.455,.06),(d+.45,.0)],.085,'S',-.185,0)
    hop(.465,.05,.9,.075,.06,'S',.15,0);tien([(.012,.046),(.2,.04)],'S',6,.185,-.105)
    tam([(-.07,.32),(-.06,.232),(.2,.205),(.33,.165),(.4,.32)],.25,'S',0,0)
    tien([(-.33,.222),(-.298,.222),(-.29,.211),(-.16,.207),(.0,.187),(.82,.187)],'S',12,z);_kinh(-.329,z,.17,'K6',10)      # ống
    F=lambda k:mc2(z+.2*k,z-.21*k,.09*k,(.19*k,z+.1*k),(.19*k,z-.13*k),.12*k)
    than([(.79,F(.96)),(.83,F(1)),(.955,F(1))],'S')                                        # cổ trước vuông vai, liền với hai má
    tien([(.94,.19),(1.02,.19),(1.032,.176),(1.032,.148),(.99,.122),(.95,.122)],'S',12,z+.008);_kinh(.965,z+.008,.11,'K6',10)
    # nắp hộp lăng kính bên phải: mặt phẳng năm cạnh, ba mặt gập lên lưng ống
    _bao([(x,-y,h) for x,y,h in((.4,.235,.24),(.765,.235,.235),(.775,.235,.355),(.6,.25,.43),(.395,.235,.335),(.36,.165,.5),(.56,.15,.56),(.785,.185,.56),(.785,.05,.56),(.785,.05,.24),(.36,.05,.5),(.37,.05,.25))],'S')
    tam([(.38,.25),(.38,.5),(.78,.54),(.78,.24)],.1,'S',.175,0)
    for x,h in((.425,.262),(.74,.258)): tru((x,-.23,h),(x,-.241,h),.013,'P',4)
    _cung(-.21,-.09,.19,.232,z,50,'S',3);_cung(.755,.865,.19,.228,z+.006,50,'S',3)          # hai thước ngắm phụ trên lưng ống
    tam([(-.205,.64),(-.18,.73),(-.145,.73),(-.095,.64)],.05,'S',0,0);tru((.81,0,.64),(.81,0,.735),.032,'S',6,.02)
CO_GIAM_THANH=dict(truong=(.195,1.6),lien=(.175,1.45),luc=(.155,1.2))      # bán kính, chiều dài theo cỡ súng: trường và bắn tỉa, tiểu liên, súng lục (số TẠM theo ống thật)
def giam_thanh(co='truong',rn=.09):
    """Ống giảm thanh tròn (ảnh mẫu AK-47): đuôi thuôn từ nòng ra, không có cổ chuông. rn: bán kính nòng."""
    r,L=CO_GIAM_THANH[co];c=max(rn*1.12,.08);r=max(r,rn*1.5)
    o=moi(tien,[(-.1,c),(0,c),(.09,r*.9),(.12,r*1.04),(.34,r*1.04),(.37,r*.97),(L*.57,r*.97),(L*.575,r),(L-.03,r),(L,r*.9)],'S',12);khoet(o,moi(tien,[(L-.25,.05),(L+.1,.05)],'D',8),moi(tien,[(-.3,rn*.95),(-.03,rn*.95)],'D',8))
    tien([(L-.26,.05),(L-.25,.05)],'D',8)
def chup_lua():
    """Chụp lửa lồng chim (ảnh mẫu M4A1)."""
    o=moi(tien,[(-.15,.115),(-.02,.115),(0,.135),(.05,.135),(.06,.115),(.09,.115),(.1,.138),(.14,.138),(.15,.115),(.18,.115),(.2,.14),(.56,.145),(.6,.135)],'S',10)
    khoet(o,moi(tien,[(.16,.085),(.8,.1)],'D',10),*[moi(tam,[(.24,-.022),(.3,-.032),(.5,-.032),(.54,-.022),(.54,.022),(.5,.032),(.3,.032),(.24,.022)],.4,'D',0,0) for _ in(0,)],moi(tru,(.27,0,.2),(.27,0,0),.03,'D',6),moi(hop,.4,.12,.27,.2,.06,'D',0,0))
def ham_giat():
    """Hãm giật ba khoang (ảnh mẫu M4A1)."""
    o=moi(tien,[(-.15,.125),(-.02,.125),(0,.155),(.18,.155),(.2,.135),(.24,.135),(.26,.165),(.76,.165),(.8,.15)],'S',10)
    khoet(o,*[moi(hop,x,.0,.1,.2,.6,'D',0,0) for x in(.35,.5,.65)],moi(tien,[(.6,.055),(.9,.055)],'D',8),*[moi(tru,(x,0,.1),(x,0,.3),.028,'D',6) for x in(.425,.575)])
KINH=dict(holo=.35,cham_do_ong=.275,ong_ngan=.42,ong_dai=.48,lang_kinh=.5,phan_xa=.285,cham_do_nho=.275,cham_do_hop=.29,lang_tru=.295,hai_nac=.37)   # x giữa chân kẹp
DAU=('giam_thanh','chup_lua','ham_giat')
# Khoảng nén chân nâng (z dưới, z trên, hạ bao nhiêu), tính từ đáy chân kẹp. Mặc định kính nằm sát ray; cao=True giữ chân nâng.
HA=dict(holo=(.16,.745,.09),cham_do_ong=(.13,.34,.17),phan_xa=(.145,.3,.13),ong_dai=(.23,.38,.12),lang_kinh=(.165,.285,.06),cham_do_nho=(.12,.435,.06),cham_do_hop=(.123,.459,.06))
CO_DAU=dict(ham_giat=(.74,.125),chup_lua=(.8,.115))                     # cỡ nhỏ nhất, bán kính cổ của món gốc
def dung_moi(ten):
    """Món dựng theo kiểu mặt vát: lấy khối đã in chi tiết trong assets/models/sung/chung, chưa có thì dựng lưới trơn."""
    ds=I.nap('chung',ten)
    if not ds: o,k,_=H.dung(ten);ds=[o]+([k] if k else [])
    for o in ds: them(o,'K' if o.name.split('.')[0].endswith('_kinh') and o.name.split('.')[0]!='lang_kinh' else 'O')
def lap(ten,goc,mau=None,tl=1.,cao=False,**kw):
    """Dựng món `ten` vào bộ phận đang mở, dời về chỗ gắn `goc` của khẩu.
    goc của đầu nòng có số thứ tư là bán kính nòng: cỡ món tự theo nòng, không cần tl.
    mau: đổi vỏ sang mã chất khác (giảm thanh màu cát). Mặc định vỏ kính là 'O' (nhôm đen của kính), đầu nòng là 'S'.
    cao: kính có chân nâng; chỉ dùng cho súng báng thẳng hàng nòng, ray thấp (kiểu M4). Súng khác để mặc định.
    co: cỡ giảm thanh, 'truong' (mặc định), 'lien' (tiểu liên), 'luc' (súng lục).
    tl: phóng hay thu cả món quanh chỗ gắn; đặt tl thì bỏ phần tự theo nòng."""
    ds=PARTS[CUR[0]];n=len(ds);x,y,z=goc[:3];rn=goc[3] if len(goc)>3 else .09
    if ten=='giam_thanh': kw.setdefault('rn',rn/tl)
    elif ten in CO_DAU and tl==1: k,c=CO_DAU[ten];tl=max(k,rn*1.08/c)
    moi_=ten in H.MON
    if moi_: dung_moi(ten)
    else: globals()[ten](**kw)
    mau=mau or ('O' if ten in KINH else None);dich=Vector((x,y,z))
    if ten in KINH: dich-=Vector((KINH[ten],0,RAY))*tl+Vector((0,0,K.LAN))     # trần lòng kẹp lấn xuống mặt ray
    ha=None if cao else HA.get(ten)
    for o in ds[n:]:
        if mau and o['chat']=='S': o['chat']=mau
        o['vat']*=tl
        for q in [o]+[m.object for m in o.modifiers if m.type=='BOOLEAN']:
            if ha:
                for v in q.data.vertices: v.co.z-=ha[2]*min(1,max(0,(v.co.z-ha[0])/(ha[1]-ha[0])))
            if tl!=1: q.data.transform(Matrix.Scale(tl,4))
            q.location=dich

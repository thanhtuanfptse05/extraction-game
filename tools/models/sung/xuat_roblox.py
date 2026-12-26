"""Xuất một khẩu (hay bộ kính, đầu nòng dùng chung) sang tệp .glb để tải lên Roblox, kèm bảng số để game ghép lại.
  python tools/models/sung/xuat_roblox.py <khẩu> | chung
Ra:
  assets/export/sung/<khẩu>.glb       mỗi bộ phận động và mỗi món gắn thêm là một lưới riêng, tên lưới = tên bộ phận
  tools/models/sung/roblox/<khẩu>.json  cỡ và tâm từng lưới, món nào ở chỗ gắn nào, bộ phận nào ẩn hiện theo món, điểm gắn
Trục trong tệp đã là trục Roblox (phải +X, lên +Y, nòng -Z). Đơn vị là đơn vị model (1 = 100 mm); game nhân với cỡ của từng khẩu.
Bước này còn tách vài mảnh đang liền lưới thành bộ phận riêng (viên trên đỉnh băng để ẩn khi hết đạn, lẫy, cò, dây đạn): bảng TACH.
Hình và số tam giác không đổi."""
import sys,os,json,math
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do']
import bpy,bmesh,numpy as np
from mathutils import Matrix,Vector
KHO=os.path.abspath(D+'/../../../assets/export/sung');BANG=D+'/roblox'
XOAY=Matrix(((0,-1,0,0),(0,0,1,0),(-1,0,0,0),(0,0,0,1)))                     # trục súng (nòng +X, lên +Z) sang trục Roblox
CO_ANH=((3.0,1024),(.6,512),(0,256))                                       # diện tích lưới (đơn vị model vuông) từ bấy nhiêu thì ảnh màu cạnh bấy nhiêu

def dao(me,gop,M):
    """Các mảnh rời của lưới: [(tập mặt, góc thấp, góc cao)]. gop: coi đỉnh trùng chỗ là một (lưới bị cắt ở đường UV). M: chỗ lắp trên súng, góc tính theo trục súng."""
    cha=list(range(len(me.vertices)))
    def g(i):
        while cha[i]!=i: cha[i]=cha[cha[i]];i=cha[i]
        return i
    if gop:
        ma={}
        for v in me.vertices:
            k=tuple(round(c,4) for c in v.co)
            if k in ma: cha[g(v.index)]=g(ma[k])
            else: ma[k]=v.index
    for p in me.polygons:
        for v in p.vertices[1:]: cha[g(v)]=g(p.vertices[0])
    R={}
    for p in me.polygons: R.setdefault(g(p.vertices[0]),[]).append(p.index)
    Q=[]
    for F in R.values():
        P=np.array([(M@me.vertices[v].co)[:] for i in F for v in me.polygons[i].vertices]);Q.append((F,P.min(0),P.max(0)))
    return Q
def vien_manh(rong):
    """Viên đạn trên đỉnh băng: mảnh rời nằm giữa băng, hẹp hơn `rong` mỗi bên, ở nửa trên."""
    def f(K):
        z0=min(a[2] for _,a,_ in K);z1=max(b[2] for _,_,b in K)
        return {'vien_tren':[i for i,(F,a,b) in enumerate(K) if max(-a[1],b[1])<rong and a[2]>(z0+z1)/2 and b[0]-a[0]>.08]}
    return f
def hop(**H):
    """Tách theo hộp: tên=(góc thấp, góc cao), mảnh nào nằm trọn trong hộp thì thuộc món đó."""
    return lambda K:{t:[i for i,(F,a,b) in enumerate(K) if all(lo[j]<=a[j] and b[j]<=hi[j] for j in range(3))] for t,(lo,hi) in H.items()}
def kep_kar(K):
    R={}
    for i,(F,a,b) in enumerate(K): R.setdefault('kep_rong' if b[2]-a[2]>.3 else f'dan_{round(((a[2]+b[2])/2-K_KAR)/.125)+1}',[]).append(i)
    return R
def day_m134(K):
    V=[(i,(a+b)/2) for i,(F,a,b) in enumerate(K) if abs(a[0]-1.25)<.01 and abs(b[0]-1.81)<.01];tam=[c[1:] for _,c in V];NH=[[] for _ in V]
    for i,(F,a,b) in enumerate(K):
        if b[0]-a[0]>.8 or b[1]-a[1]>.3: continue
        NH[int(np.argmin([np.linalg.norm(((a+b)/2)[1:]-c) for c in tam]))].append(i)
    tt=[int(np.argmax([c[0]-c[1] for c in tam]))]
    while len(tt)<len(tam): tt.append(min((i for i in range(len(tam)) if i not in tt),key=lambda i:np.linalg.norm(tam[i]-tam[tt[-1]])))
    return {f'vien_{n}':NH[i] for n,i in enumerate(tt)}
def vien_gon(K):
    """Desert Eagle, MP5: viên đạn là các mảnh nhỏ gọn."""
    dinh=max(b[2] for _,_,b in K);return {'vien_tren':[i for i,(F,a,b) in enumerate(K) if .2<(b-a)[0]<.30 and (b-a)[1]<.12 and (b-a)[2]<.12 and b[2]>dinh-.2]}
K_KAR=.27
# khẩu -> bộ phận -> (gộp đỉnh trùng?, hàm chọn mảnh). Theo các tệp tách của từng luồng súng (GHEP-ROBLOX.md).
TACH={
 'desert_eagle':{'dan_7':(0,vien_gon),'dan_dai':(0,vien_gon)},
 'glock_17':{t:(0,lambda K:{'vien_dan':[min(range(len(K)),key=lambda i:K[i][2][1]-K[i][1][1])]}) for t in('dan_17','dan_33','dan_trong')},
 'mp5':{t:(0,vien_gon) for t in('dan_cong','dan_thang','dan_doi','dan_trong')},
 'vector':{t:(0,vien_manh(.065)) for t in('dan_17','dan_33','dan_trong')},
 'ak_47':{t:(0,vien_manh(.09)) for t in('dan_thep','dan_bakelit','dan_trong')},
 'm4a1':{t:(0,vien_manh(.05)) for t in('dan_nhom','dan_nhua','dan_trong')},
 'scar_l':{t:(0,vien_manh(.06)) for t in('dan_30','dan_thep','dan_trong')},
 'rpk':{t:(0,vien_manh(.09)) for t in('dan_dai','dan_cam','dan_trong')},
 'awm':{'dan_5':(0,vien_manh(.05)),'dan_10':(0,vien_manh(.05)),'day':(1,hop(lay_bang=((3.27,-.06,-.84),(3.41,.06,-.64)),an_toan=((2.60,-.17,-.215),(2.86,-.10,-.05))))},
 'kar98k':{'kep_nam_vien':(0,kep_kar)},
 'm134':{'tay_khung':(1,hop(co=((1.17,-.10,1.40),(1.66,.10,1.78)),nut=((1.36,-.11,2.01),(1.76,.11,2.19)))),'day_hop':(1,day_m134)},
}
def cat(o,ten,F):
    """Chép các mặt F của khối o ra món mới."""
    n=o.copy();n.data=o.data.copy();n.name=ten;bpy.context.scene.collection.objects.link(n);b=bmesh.new();b.from_mesh(n.data);b.faces.ensure_lookup_table();F=set(F)
    bmesh.ops.delete(b,geom=[f for f in b.faces if f.index not in F],context='FACES');b.to_mesh(n.data);b.free();return n
def dien_tich(o): return sum(p.area for p in o.data.polygons)
def dat_lai(o,ten,kinh):
    """Đưa lưới về trục Roblox, gốc ở tâm hộp bao. Trả về (cỡ, tâm)."""
    o.data.transform(XOAY@o.matrix_world);P=np.array([v.co[:] for v in o.data.vertices]);a,b=P.min(0),P.max(0);c=(a+b)/2
    o.data.transform(Matrix.Translation(-Vector(c)));o.parent=None;o.matrix_world=Matrix.Translation(Vector(c))
    for kho in(bpy.data.objects,bpy.data.meshes):
        cu=kho.get(ten)
        if cu and cu not in(o,o.data): cu.name='_'+ten
    o.name=o.data.name=ten
    return [round(float(x),5) for x in b-a],[round(float(x),5) for x in c]
def nho_anh(o,kinh):
    s=dien_tich(o);co=next(n for q,n in CO_ANH if s>=q)
    for m in o.data.materials:
        for n in m.node_tree.nodes:
            if n.type=='TEX_IMAGE' and n.image and not kinh:
                n0=n.image.size[0];muc=co if n.image.name.split('.')[0].endswith('_mau') else max(128,co//4)
                if n0>muc: n.image.scale(muc,muc);n.image.pack()
def kinh_don(o):
    """Mặt kính: vật liệu gọn cho glTF (ảnh màu có độ trong)."""
    for m in o.data.materials:
        nt=m.node_tree;im=next(n.image for n in nt.nodes if n.type=='TEX_IMAGE');nt.nodes.clear();t=nt.nodes.new('ShaderNodeTexImage');t.image=im;b=nt.nodes.new('ShaderNodeBsdfPrincipled');u=nt.nodes.new('ShaderNodeOutputMaterial')
        nt.links.new(t.outputs[0],b.inputs['Base Color']);nt.links.new(t.outputs[1],b.inputs['Alpha']);b.inputs['Roughness'].default_value=.1;nt.links.new(b.outputs[0],u.inputs[0])
def mat16(M):
    """Ma trận trong trục súng -> 12 số của CFrame trong trục Roblox (đơn vị model)."""
    M=XOAY@M@XOAY.inverted();return [round(M[i][3],5) for i in range(3)]+[round(M[i][j],6) for i in range(3) for j in range(3)]
def ghi(ten,O,B):
    os.makedirs(KHO,exist_ok=True);os.makedirs(BANG,exist_ok=True)
    for o in bpy.context.view_layer.objects: o.select_set(o in O)
    p=f'{KHO}/{ten}.glb';bpy.ops.export_scene.gltf(filepath=p,use_selection=True,export_yup=False,export_apply=False,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False,export_extras=False)
    B['tamGiac']=sum(m['tam'] for m in B['luoi'].values())
    with open(f'{BANG}/{ten}.json','w') as f: json.dump(B,f,ensure_ascii=False,indent=1,sort_keys=True);f.write('\n')
    print(f'ROBLOX {ten}: {len(O)} lưới, {B["tamGiac"]} tam giác, {os.path.getsize(p)/1048576:.1f} MB',flush=True)
def mon(ds,ten,B,O,M=Matrix(),tach=None):
    """Đưa các khối của một bộ phận vào tệp. ds: [(khối, ma trận trong hệ món)]."""
    LK=[]
    for ob,Mo in ds:
        q=ob.copy();q.data=ob.data.copy();bpy.context.scene.collection.objects.link(q);q.matrix_world=Mo;bpy.context.view_layer.update();LA=q.get('chat')=='K'
        goc=(ob.name.split('.')[0]).replace('pk_','')
        t=ten if len(ds)==1 else (ten+'_kinh' if LA else ten if goc in(ten,ten.split('_',1)[-1]) else goc)
        if t in LK: t=f'{ten}_{len(LK)}'
        L=[(q,t,None)]
        if tach and not LA:
            gop,chon=tach;q.data.transform(q.matrix_world);q.matrix_world=Matrix();K=dao(q.data,gop,M);R={a:b for a,b in chon(K).items() if b};L=[];lay=set()
            assert R,f'{ten}: không tách được mảnh nào; mảnh: {[(np.round(b-a,3).tolist()) for _,a,b in K][:12]}'
            for a,I in R.items(): F=[f for i in I for f in K[i][0]];lay|=set(F);L.append((cat(q,a,F),a,ten))
            con=[p.index for p in q.data.polygons if p.index not in lay]
            if con: L.insert(0,(cat(q,t,con),t,None))
            bpy.data.objects.remove(q)
        for o,a,cua in L:
            k=a if cua is None else f'{ten}__{a}'
            (kinh_don if LA else lambda o:nho_anh(o,LA))(o);co,tam=dat_lai(o,k,LA);O.append(o);assert k not in B['luoi'],k
            B['luoi'][k]=dict(co=co,tam_=tam,tam=sum(len(p.vertices)-2 for p in o.data.polygons),**({'kinh':1} if LA else {}),**({'cua':ten,'ten':a} if cua else {'cua':ten} if a!=ten else {}))
            LK.append(a)
def khau(ten):
    import xuat_blend,phu_kien_chung as C
    def lay(G,chon,md,than,het,co_bo,goc,theo_cho,dat,DATH,chu,empty,khoi,TEN):
        B=dict(ma=ten,luoi={},than=sorted(than),cho={},hien={},dat={},diem={});O=[];sc=bpy.context.scene;T=TACH.get(ten,{})
        for t in sorted(het): mon([(o,b) for o,b in khoi(t)],t,B,O,tach=T.get(t))
        for c,ls in chon.items():
            B['cho'][c]=dict(mon=[l for l in ls if l],macDinh=md.get(c),trong=None in ls)
            for l in ls:
                if not l: continue
                p=f'pk_{c}_{l}';ds=khoi(p);chung=any(o.name.startswith('chung') or o.data.materials[0].name.startswith('chung_') for o,_ in ds if o.data.materials)
                k=f'{c}_{l}'
                if chung:
                    B['cho'][c].setdefault('chung',{})[l]=ds[0][0].data.materials[0].name.split('.')[0][6:].removesuffix('_kinh')
                    if c=='dau' and l in C.CO_DAU: k_,c_=C.CO_DAU[l];B['cho'][c].setdefault('tiLe',{})[l]=round(max(k_,C.K.CO_NONG[G.LOP][0]*1.08/c_),5)   # cỡ món đầu nòng theo nòng của khẩu
                else: mon([(o,b) for o,b in ds],k,B,O,dat[p],T.get(k))
                M=dat[p];B['dat'][k]=mat16(M)
                for hl in (chon[chu[c]] if chu.get(c) else []):
                    if (c,l,hl) in DATH and hl: B['dat'][f'{k}@{chu[c]}_{hl}']=mat16(DATH[c,l,hl])
        for t,doi in theo_cho.items(): B['hien'][t]=dict(goc=t in goc,theo={c:[l or '' for l in chon[c] if t in co_bo[c,l]] for c in doi})
        for n,M in empty: B['diem'][n]=mat16(M)
        if ten=='m134':                                                     # viên chờ nằm sẵn trong hộp, để dây đạn chạy vòng không hở
            a,b=B['luoi']['day_hop__vien_0'],B['luoi']['day_hop__vien_1'];B['luoi']['day_hop__vien_12']=dict(a,ten='vien_12',chep='day_hop__vien_0',tam_=[round(2*x-y,5) for x,y in zip(a['tam_'],b['tam_'])])
        dau_=next(iter(getattr(G,'CAU_HINH',{}).values()),[]);B['lapDau']={c:v for c,v in {**md,**dict(p.split('_',1) for p in dau_)}.items() if v};B['ten']={k:v for k,v in TEN.items() if k.split('_')[0] in chon};ghi(ten,O,B)
    xuat_blend.xuat(ten,None,lay=lay)
def kinh_vao_ray(t,ds):
    """Kính nằm trong bộ chung ở gốc của file in: nén chân nâng và dời về chỗ gắn, đúng như phu_kien_chung.lap (mọi khẩu đều để kính sát ray)."""
    import phu_kien_chung as C
    if t not in C.KINH: return
    ha=C.HA.get(t)
    for o in ds:
        if ha:
            for v in o.data.vertices: v.co.z-=ha[2]*min(1,max(0,(v.co.z-ha[0])/(ha[1]-ha[0])))
        o.location=-Vector((C.KINH[t],0,C.RAY))+Vector((0,0,C.K.LAN))
def chung():
    import in_chi_tiet
    bpy.ops.wm.read_factory_settings(use_empty=True);B=dict(ma='chung',luoi={});O=[];K=in_chi_tiet.KHO+'/chung'
    for f in sorted(os.listdir(K)):
        t=f[:-6];ds=in_chi_tiet.nap('chung',t);assert ds,f'{t}: tệp LFS chưa tải';kinh_vao_ray(t,ds);mon([(o,o.matrix_basis.copy()) for o in ds],t,B,O)
        for o in ds: bpy.data.objects.remove(o)
    ghi('chung',O,B)
if __name__=='__main__': chung() if sys.argv[1]=='chung' else khau(sys.argv[1])

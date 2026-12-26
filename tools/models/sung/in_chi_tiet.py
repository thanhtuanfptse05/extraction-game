"""In chi tiết từ bản nét sang bản nhẹ: khía, rãnh, ốc, mép mòn, bóng khe thành ảnh màu trên lưới ít tam giác. Bản nhẹ tô phẳng từng mặt, giữ mặt vát.
  python tools/models/sung/in_chi_tiet.py <khẩu> [bộ phận...] [--co 1024] [--thu] [--luong 4]
  python tools/models/sung/in_chi_tiet.py chung [món...]              # kính và đầu nòng dùng chung
<khẩu> khai NET={'than':hàm, 'dan_30':hàm, ...}: khóa là tên bộ phận trên thân, hoặc <chỗ>_<loại> của một món trong PK; hàm khai bản nét bằng khoi_net.M(...)
ở đúng tọa độ của bản nhẹ (món thì quanh gốc). Bộ phận không có trong NET thì tự lấy bản nhẹ làm bản nét: vẫn có loang, mép mòn và bóng khe.
Ra: assets/models/sung/<khẩu>/<bộ phận>.blend, ảnh gói bên trong; chup.py tự dùng tệp này thay cho khối tô tạm. Sửa hình thì phải in lại (chup.py báo khi ảnh in đã cũ).
--thu: ảnh 512, ít mẫu, để xem nhanh. Nhiều bộ phận: chạy vài tiến trình song song, mỗi tiến trình --luong 1."""
import sys,os,math,time,argparse,importlib,hashlib
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do'];KHO=os.path.abspath(D+'/../../../assets/models/sung')
import bpy,bmesh,numpy as np
def dau_van(ob):
    """Dấu vân của lưới, để biết ảnh in còn khớp hình không."""
    v=np.empty(len(ob.data.vertices)*3,np.float32);ob.data.vertices.foreach_get('co',v);return f'{len(ob.data.polygons)}:'+hashlib.md5(np.sort(v.round(3)+0.).tobytes()).hexdigest()[:10]
def duong(khau,bo): return f'{KHO}/{khau}/{bo}.blend'
THIEU=[]                                   # khối đã in nhưng tệp LFS chưa tải: chup.py và xuat_blend.py dừng khi thấy
def nap(khau,bo):
    """Nạp bộ phận đã in: danh sách khối (thân, và thấu kính nếu có), hoặc None."""
    p=duong(khau,bo)
    if not os.path.exists(p) or os.path.getsize(p)<2000:                  # tệp LFS chưa tải về chỉ là vài dòng chữ
        if os.path.exists(p): THIEU.append(f'{khau}/{bo}')
        return None
    with bpy.data.libraries.load(p) as (a,b): b.objects=list(a.objects)
    for o in b.objects: bpy.context.collection.objects.link(o);o['da_in']=1
    return list(b.objects)
def _net(khoi,dich=None):
    import vat_net,khoi_net;R=[];CH={}
    for ten,ch,s,o,n in khoi:
        if ch[0]=='K' or ch=='E': continue                                  # mặt kính và tâm ngắm nằm ở lưới thấu kính
        P,T,N,_=khoi_net.luoi(s,o,n,ten);me=bpy.data.meshes.new(ten);me.from_pydata(P.tolist(),[],T.tolist());me.shade_smooth();me.normals_split_custom_set_from_vertices(N.tolist())
        if ch not in CH: CH[ch]=vat_net.chat(ch)
        me.materials.append(CH[ch]);ob=bpy.data.objects.new('net_'+ten,me);bpy.context.collection.objects.link(ob);R.append(ob)
    return R,CH
def _tu_than(ds):
    import vat_net;R=[];CH={}
    for o in ds:
        q=o.copy();q.data=o.data.copy();bpy.context.collection.objects.link(q);t=o['chat'];q.data.materials.clear()
        if t not in CH: CH[t]=vat_net.chat(t)
        q.data.materials.append(CH[t]);q.data.polygons.foreach_set('material_index',[0]*len(q.data.polygons));R.append(q)
    return R,CH
def in_bo(khau,bo,ds,khoi=None,kinh=None,co=1024,thu=False,luong=4):
    """ds: khối bản nhẹ đã tam giác hóa (ngoài thấu kính); khoi: danh sách bản nét hoặc None; kinh: (lưới thấu kính, ảnh thấu kính)."""
    t0=time.time();GIO=[];sc=bpy.context.scene;bpy.context.view_layer.update();co=512 if thu else co
    cao,CH=_net(khoi) if khoi else _tu_than(ds)
    if len(cao)>1:                                                          # gộp bản nét thành một khối: Blender in lại cả ảnh một lần cho mỗi khối nguồn, 19 khối là chậm gấp nhiều lần
        bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in cao];bpy.context.view_layer.objects.active=cao[0];bpy.ops.object.join();cao=[cao[0]]
    bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in ds];low=ds[0];bpy.context.view_layer.objects.active=low;van='|'.join(sorted(dau_van(o) for o in ds))
    if len(ds)>1: bpy.ops.object.join()
    bpy.ops.object.transform_apply();low.name=bo
    while low.data.uv_layers: low.data.uv_layers.remove(low.data.uv_layers[0])
    low.data.uv_layers.new(name='UV');bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(50),island_margin=.004,area_weight=.6,correct_aspect=True);bpy.ops.uv.average_islands_scale();bpy.ops.uv.pack_islands(margin=.004,rotate=True);bpy.ops.object.mode_set(mode='OBJECT')
    low.data.polygons.foreach_set('use_smooth',[False]*len(low.data.polygons))
    ml=bpy.data.materials.new(f'{khau}_{bo}');ml.use_nodes=True;nt=ml.node_tree;nt.nodes.clear();ti=nt.nodes.new('ShaderNodeTexImage');nt.nodes.active=ti;ti.select=True;low.data.materials.clear();low.data.materials.append(ml);low.data.polygons.foreach_set('material_index',[0]*len(low.data.polygons))
    bpy.ops.preferences.addon_enable(module='cycles');sc.render.engine='CYCLES';sc.render.threads_mode='FIXED';sc.render.threads=luong;bk=sc.render.bake;bk.use_selected_to_active=True;bk.cage_extrusion=.02;bk.max_ray_distance=.05;bk.margin=8
    if khoi is None: bk.cage_extrusion=.002;bk.max_ray_distance=.01
    an=[(o,o.hide_render) for o in bpy.data.objects if o.type=='MESH' and o not in cao and o is not low]
    for o,_ in an: o.hide_render=True
    bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in cao];low.select_set(True);bpy.context.view_layer.objects.active=low;A={}
    def nuong(ten,kieu,mau):
        t1=time.time();im=bpy.data.images.new(ten,co,co);im.colorspace_settings.name='sRGB' if ten=='mau' else 'Non-Color';ti.image=im;sc.cycles.samples=max(1,mau//2) if thu else mau;bpy.ops.object.bake(type=kieu);a=np.empty(co*co*4,np.float32);im.pixels.foreach_get(a);A[ten]=a.reshape(co,co,4).copy();bpy.data.images.remove(im);GIO.append(f'{ten} {time.time()-t1:.0f}')
    for m in CH.values():                                                   # bóng khe chỉ cần hình: in với chất trơn, khỏi tính vân và mép mòn ở mỗi tia (nhanh gấp nhiều lần)
        nt_=m.node_tree;ra=next(n for n in nt_.nodes if n.type=='OUTPUT_MATERIAL').inputs['Surface'];nt_.links.new(nt_.nodes.new('ShaderNodeBsdfDiffuse').outputs[0],ra)
    nuong('bong','AO',12)
    for m in CH.values():
        nt_=m.node_tree;e=nt_.nodes.new('ShaderNodeEmission');e.name='phat';nt_.links.new(e.outputs[0],next(n for n in nt_.nodes if n.type=='OUTPUT_MATERIAL').inputs['Surface'])
    for ten,cong,n in(('mau','Base Color',6),('nham','Roughness',2),('kim_loai','Metallic',1)):
        for m in CH.values():                                               # nối thẳng từng cổng ra ánh sáng phát để in đúng giá trị
            nt_=m.node_tree;b=next(n_ for n_ in nt_.nodes if n_.type=='BSDF_PRINCIPLED');e=nt_.nodes['phat'];c=b.inputs[cong]
            for l in list(e.inputs[0].links): nt_.links.remove(l)
            if c.links: nt_.links.new(c.links[0].from_socket,e.inputs[0])
            else: v=c.default_value;e.inputs[0].default_value=tuple(v) if hasattr(v,'__len__') else (v,v,v,1)
        nuong(ten,'EMIT',n)
    assert A['mau'][...,:3].max()>.02,f'{bo}: ảnh in ra trống'
    A['mau'][...,:3]*=.7+.3*A.pop('bong')[...,:1]
    for o in cao: bpy.data.objects.remove(o)
    for o,h in an: o.hide_render=h
    b=nt.nodes.new('ShaderNodeBsdfPrincipled');out=nt.nodes.new('ShaderNodeOutputMaterial');nt.links.new(b.outputs[0],out.inputs[0]);nt.nodes.remove(ti)
    for ten,cong in(('mau','Base Color'),('nham','Roughness'),('kim_loai','Metallic')):
        a=A[ten];a[...,3]=1;n=co
        if ten!='mau': a=a.reshape(co//4,4,co//4,4,4).mean((1,3));n=co//4      # nhám và kim loại không cần nét
        im=bpy.data.images.new(f'{khau}_{bo}_{ten}',n,n);im.colorspace_settings.name='sRGB' if ten=='mau' else 'Non-Color';im.pixels.foreach_set(np.ascontiguousarray(a,np.float32).ravel());im.update();im.pack();q=nt.nodes.new('ShaderNodeTexImage');q.image=im;nt.links.new(q.outputs[0],b.inputs[cong])
    low['chat']='da_in';low['van']=van;R={low}
    if kinh:
        ok,anh=kinh;mk=bpy.data.materials.new(f'{khau}_{bo}_kinh');vat_kinh(mk,anh);ok.data.materials.clear();ok.data.materials.append(mk);ok.name=bo+'_kinh';ok['chat']='K';ok.data.polygons.foreach_set('use_smooth',[False]*len(ok.data.polygons));R.add(ok)
    p=duong(khau,bo);os.makedirs(os.path.dirname(p),exist_ok=True);bpy.data.libraries.write(p,R,fake_user=False,compress=True)
    print(f'IN {khau}/{bo}: {sum(len(o.data.polygons) for o in R)} tam giác, ảnh {co}, {os.path.getsize(p)//1024} KB, {time.time()-t0:.0f} s ('+', '.join(GIO)+')',flush=True)
def vat_kinh(m,anh):
    """Vật liệu thấu kính một mặt: nhìn từ mặt sau thì trong hẳn, nên người bắn chỉ thấy tâm ngắm."""
    m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();L=nt.links.new;N=nt.nodes.new;out=N('ShaderNodeOutputMaterial');b=N('ShaderNodeBsdfPrincipled');h,w=anh.shape[:2];im=bpy.data.images.new(m.name,w,h,alpha=True);im.pixels.foreach_set((anh[::-1].astype(np.float32)/255).ravel());im.update();im.pack()
    t=N('ShaderNodeTexImage');t.image=im;L(t.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.04;b.inputs['Coat Weight'].default_value=1;L(t.outputs[0],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=.35
    g=N('ShaderNodeNewGeometry');a=N('ShaderNodeMath');a.operation='SUBTRACT';a.inputs[0].default_value=1;L(g.outputs['Backfacing'],a.inputs[1]);k=N('ShaderNodeMath');k.operation='MULTIPLY';L(t.outputs[1],k.inputs[0]);L(a.outputs[0],k.inputs[1]);L(k.outputs[0],b.inputs['Alpha']);L(b.outputs[0],out.inputs[0])
def kinh_rieng(b,tk):
    """Mặt kính (chất K, K2...) của món riêng: gộp thành một lưới thấu kính, mỗi chất một cột màu trơn trong ảnh."""
    import vat_lieu
    ch=sorted({o['chat'] for o in tk});anh=np.zeros((8,8*len(ch),4),np.uint8)
    for i,c in enumerate(ch):
        v=np.array(vat_lieu.VAT_LIEU[c]['kinh'],float);v=np.where(v<=.0031308,v*12.92,1.055*np.maximum(v,1e-6)**(1/2.4)-.055)
        anh[:,8*i:8*i+8]=[*(v*255).round().astype(int),242]
    for o in tk:
        o.data=o.data.copy()
        while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
        u=o.data.uv_layers.new(name='UV');u.data.foreach_set('uv',[(ch.index(o['chat'])+.5)/len(ch),.5]*len(o.data.loops))
    bpy.context.view_layer.update();bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in tk];bpy.context.view_layer.objects.active=tk[0]
    if len(tk)>1: bpy.ops.object.join()
    bpy.ops.object.transform_apply();return tk[0],anh
def cua_khau(ten,chon,**kw):
    import kit,khop,vat_lieu
    G=importlib.import_module(ten);assert not vat_lieu.nap_rieng(G);NET=getattr(G,'NET',{});import khoi_net
    viec={}                                                                   # tên bộ phận -> cách dựng nó
    for co in({},{c:ls[0] for c,ls in G.LAP_DUOC.items() if ls}):               # thân khi trống và khi có đồ (thước ngắm gập)
        kit.lam_lai();G.than_sung(co)
        for b in kit.PARTS: viec.setdefault(b,co)
    for c,ms in getattr(G,'PK',{}).items():
        for l in ms: viec[f'pk_{c}_{l}']=(c,l)
    viec={b:v for b,v in viec.items() if not chon or b in chon or b[3:] in chon};assert viec,f'không có bộ phận nào tên {chon}'
    for b,v in viec.items():
        kit.lam_lai()
        if isinstance(v,tuple): kit.bo(b);G.PK[v[0]][v[1]]()
        else: G.than_sung(v)
        kit.hoan_thien();ds=[o for o in kit.PARTS[b] if o['chat'] not in vat_lieu.VAT_LIEU or 'kinh' not in vat_lieu.VAT_LIEU[o['chat']]];tk=[o for o in kit.PARTS[b] if o not in ds]
        f=NET.get(b) or NET.get(b[3:]);in_bo(ten,b,ds,khoi_net.lay(f) if f else None,kinh_rieng(b,tk) if tk else None,**kw)
        kit.PARTS.clear()
        for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def cua_chung(chon,**kw):
    import phu_kien_nhe as H,phu_kien_net as X,khoi_net
    for t in chon or H.MON:
        for o in list(bpy.data.objects): bpy.data.objects.remove(o)
        o,k,r=H.dung(t);assert r[1]==0,(t,r);o['chat']='O';in_bo('chung',t,[o],khoi_net.lay(X.MON[t]),(k,H.anh_kinh(t)) if k else None,**kw)
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('khau');ap.add_argument('bo',nargs='*');ap.add_argument('--co',type=int,default=1024);ap.add_argument('--thu',action='store_true');ap.add_argument('--luong',type=int,default=4);A=ap.parse_args()
    bpy.ops.wm.read_factory_settings(use_empty=True);kw=dict(co=A.co,thu=A.thu,luong=A.luong)
    cua_chung(A.bo,**kw) if A.khau=='chung' else cua_khau(A.khau,A.bo,**kw)

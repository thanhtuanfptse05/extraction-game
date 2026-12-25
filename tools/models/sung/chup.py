"""Phòng chụp cố định của nhóm súng (khung: docs/design/model/khung-sung.md, Phần 2).
  python tools/models/sung/chup.py <khẩu> <kiểu> [cấu hình] [--px 1700] [--mau 64] [--ra build/sung]
<khẩu>: tên tệp trong khau/ (không đuôi). <kiểu>:
  lap   lắp theo một cấu hình (mặc định: cấu hình đầu của khẩu)
  thao  tháo rời theo THAO của khẩu
  mo    chi tiết động ở vị trí mở theo MO của khẩu
  --goc ngang | tren: chụp thẳng ngang hoặc thẳng từ trên (kiểm khớp phải soi cả ba góc)
  so    chụp qua đúng máy ảnh của ảnh mẫu (ANH_MAU của khẩu) để chồng bóng dáng bằng do/chong.py;
        khẩu có BAY thì mọi phụ kiện được bày rời đúng chỗ của nó trong ảnh mẫu
Đèn, máy ảnh, nền và vật liệu giống nhau cho mọi khẩu; khẩu không tự đổi."""
import sys,math,json,os,argparse,importlib
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do']
ap=argparse.ArgumentParser();ap.add_argument('khau');ap.add_argument('kieu',choices=['lap','thao','mo','so']);ap.add_argument('cau_hinh',nargs='?')
ap.add_argument('--tho',action='store_true',help='không dùng khối đã in chi tiết');ap.add_argument('--px',type=int,default=1700);ap.add_argument('--tl',type=float,default=.5,help='cao/rộng');ap.add_argument('--le',type=float,default=.05,help='lề quanh súng');ap.add_argument('--mau',type=int,default=64,help='số mẫu Cycles')
ap.add_argument('--goc',choices=['34','ngang','tren'],default='34',help='góc chụp của kiểu lap, thao, mo: 3/4 (mặc định), nhìn ngang, nhìn từ trên');ap.add_argument('--luong',type=int,default=4);ap.add_argument('--vung',help='chỉ chụp một vùng x1,x2,y1,y2 (0..1, y từ dưới lên)');ap.add_argument('--ra',default='build/sung');A=ap.parse_args()
import bpy
from mathutils import Vector,Matrix
from bpy_extras.object_utils import world_to_camera_view
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.preferences.addon_enable(module='cycles')
import kit,vat_lieu,vat_net,khop,may_anh,in_chi_tiet
G=importlib.import_module(A.khau);LR=vat_lieu.nap_rieng(G);assert not LR,LR;che=A.kieu;ch=A.cau_hinh or next(iter(G.CAU_HINH));px=A.px
MA=may_anh.cua(G) if che=='so' else None;BAY=getattr(G,'BAY',None) if che=='so' else None
khop.dung_khau(G,list(BAY) if BAY else G.CAU_HINH[ch]);tg=kit.hoan_thien();CH={}
def tra(bang,ten):
    """Tra theo tên bộ phận, rồi theo chỗ gắn của phụ kiện (pk_<chỗ>_<loại>), rồi theo tiền tố ('nong*' áp cho mọi bộ phận tên bắt đầu bằng nong)."""
    v=bang.get(ten,bang.get(ten.split('_')[1]) if ten.startswith('pk_') else None)
    return v if v is not None else next((x for k,x in bang.items() if k.endswith('*') and ten.startswith(k[:-1])),None)
for ten in list(kit.PARTS):                  # bộ phận nào đã in chi tiết thì lấy khối đã in
    moi=in_chi_tiet.nap(A.khau,ten) if not A.tho else None
    if moi and hasattr(G,'DIEM'):
        cu=[o for o in kit.PARTS[ten] if not str(o['chat']).startswith('K')];K=khop.DAT.get(ten,Matrix())
        if sum(len(o.data.polygons) for o in cu)!=sum(len(o.data.polygons) for o in moi if not o.name.split('.')[0].endswith('_kinh')): print(f'CŨ: {ten} đã sửa hình sau khi in, chạy lại in_chi_tiet.py {A.khau} {ten}',flush=True)
        kit.PARTS[ten]=[o for o in kit.PARTS[ten] if o not in cu]+moi
        for o in cu: bpy.data.objects.remove(o)
        for o in moi: o['chat']='da_in';o.matrix_world=K@o.matrix_basis
if in_chi_tiet.THIEU and not A.tho: sys.exit('DỪNG: tệp LFS chưa tải, ảnh sẽ ra khối trơn bản cũ: '+', '.join(sorted(set(in_chi_tiet.THIEU)))+'\n  chạy: git lfs pull -I "assets/models/sung/**"')
bpy.context.view_layer.update()
for ten,ds in kit.PARTS.items():
    M=Matrix()
    if BAY and ten[3:] in BAY:
        (x,y,z),p=BAY[ten[3:]];q=MA.sau(p);M=Matrix.Translation((q[0]-x,q[1]-y,q[2]-z))
    elif che=='thao' and tra(G.THAO,ten): M=Matrix.Translation(tra(G.THAO,ten))
    elif che=='mo' and tra(G.MO,ten):
        v=tra(G.MO,ten)
        if not isinstance(v,dict): M=Matrix.Translation(v)
        elif 'tam' in v: t0=Vector(v['tam']);M=Matrix.Translation(Vector(v.get('doi',(0,0,0)))+t0)@Matrix.Rotation(math.radians(v['xoay']),4,Vector(v['truc']))@Matrix.Translation(-t0)
        else: M=Matrix.Translation((v['lui'],0,0))@Matrix.Rotation(math.radians(v['xoay']),4,'X')
    for o in ds:
        t=o['chat']
        if not o.get('da_in'):
            if t not in CH: CH[t]=vat_lieu.chat(t) if t[0]=='K' or t=='D' else vat_net.chat(t)
            o.data.materials.clear();o.data.materials.append(CH[t])
        o.matrix_world=M@o.matrix_world
bpy.context.view_layer.update()
pts=[o.matrix_world@v.co for o in bpy.data.objects if o.type=='MESH' for v in o.data.vertices]
lo=Vector([min(p[i] for p in pts) for i in range(3)]);hi=Vector([max(p[i] for p in pts) for i in range(3)]);tam=(lo+hi)/2;L=hi.x-lo.x
sc=bpy.context.scene
bpy.ops.mesh.primitive_plane_add(size=400,location=(tam.x,tam.y,lo.z-(.25 if BAY else .06)));san=bpy.context.object;san.is_shadow_catcher=True;san.visible_glossy=False;san.visible_diffuse=False
ms=bpy.data.materials.new('san');ms.use_nodes=True;ms.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.62,.66,.72,1);ms.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.6;san.data.materials.append(ms)
sc.render.engine='CYCLES';sc.cycles.samples=A.mau;sc.cycles.use_denoising=True;sc.cycles.max_bounces=8;sc.cycles.transparent_max_bounces=16;sc.render.threads_mode='FIXED';sc.render.threads=A.luong
if A.vung: sc.render.use_border=True;sc.render.border_min_x,sc.render.border_max_x,sc.render.border_min_y,sc.render.border_max_y=map(float,A.vung.split(','))
sc.view_settings.view_transform='AgX';sc.view_settings.look='AgX - Medium High Contrast';sc.render.film_transparent=True;sc.render.resolution_x=px;sc.render.resolution_y=int(px*A.tl)
# ---- môi trường: nền trời xám xanh, chân trời tối, để nhôm và thép có mảng sáng mảng tối ----
w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;nt=w.node_tree;bg=nt.nodes['Background'];tc=nt.nodes.new('ShaderNodeTexCoord');sx=nt.nodes.new('ShaderNodeSeparateXYZ');cr=nt.nodes.new('ShaderNodeValToRGB')
nt.links.new(tc.outputs['Generated'],sx.inputs[0]);nt.links.new(sx.outputs[2],cr.inputs[0]);nt.links.new(cr.outputs[0],bg.inputs[0]);e=cr.color_ramp.elements;e[0].position=0;e[0].color=(.30,.33,.37,1);e[1].position=1;e[1].color=(.62,.68,.75,1);e.new(.25).color=(.10,.115,.135,1);bg.inputs[1].default_value=.8
# ---- đèn: vị trí và cỡ tính theo chiều dài L của vật được chụp ----
dt,dL=(Vector(G.ANH_MAU['den'][0]),G.ANH_MAU['den'][1]) if BAY and 'den' in G.ANH_MAU else (tam.copy(),L)
def den(vt,cs,cx,cy,mau):
    d=bpy.data.lights.new('d','AREA');d.shape='RECTANGLE';d.size=cx*dL;d.size_y=cy*dL;d.energy=cs*dL*dL;d.color=mau;o=bpy.data.objects.new('d',d);sc.collection.objects.link(o);o.location=dt+Vector(vt)*dL;o.rotation_euler=(o.location-dt).to_track_quat('Z','Y').to_euler()
den((-.5,-.5,2.0),70,1.6,.9,(1,.97,.93))                                # đèn chính trên cao
den((-2.0,-1.4,.7),34,.5,1.6,(1,.95,.88))                               # dải sáng bên đuôi súng
den((1.9,-1.2,.9),30,.35,1.8,(.88,.94,1))                               # dải sáng bên đầu nòng
den((.6,2.0,1.1),45,1.8,.4,(.85,.92,1))                                 # đèn viền phía sau
# ---- máy ảnh ----
c=bpy.data.cameras.new('c');c.lens=85;c.sensor_width=36;c.sensor_fit='HORIZONTAL';c.clip_end=5000;cam=bpy.data.objects.new('c',c);sc.collection.objects.link(cam);sc.camera=cam
if che=='so':      # đúng máy ảnh của ảnh mẫu
    Wm,Hm=G.ANH_MAU['co'];cam.matrix_world=Matrix.Translation(MA.C)@Matrix((Vector(MA.r),Vector(MA.u),-Vector(MA.f))).transposed().to_4x4()
    c.lens=MA.s*36/Wm;c.shift_x=(Wm/2-MA.t[0])/Wm;c.shift_y=(MA.t[1]-Hm/2)/Wm;sc.render.resolution_y=round(px*Hm/Wm)
else:              # máy ảnh chuẩn của khung: lệch 38 độ, chúc 11 độ, cách bốn lần chiều dài của vật được chụp (gần như chiếu song song, giống ảnh mẫu), tự canh vừa khung
    yaw,pit=[math.radians(v) for v in {'34':(38,11),'ngang':(0,0),'tren':(0,89.9)}[A.goc]];huong=Vector((math.sin(yaw)*math.cos(pit),-math.cos(yaw)*math.cos(pit),math.sin(pit)));cam.rotation_euler=huong.to_track_quat('Z','Y').to_euler()
    goc8=[Vector((x,y,z)) for x in(lo.x,hi.x) for y in(lo.y,hi.y) for z in(lo.z,hi.z)];d=4*max(G.DAI,L)
    for _ in range(50):
        cam.location=tam+huong*d;bpy.context.view_layer.update()
        uv=[world_to_camera_view(sc,cam,p) for p in pts[::5]+goc8];a=min(min(u.x,u.y) for u in uv);b=max(max(u.x,u.y) for u in uv)
        cx=(min(u.x for u in uv)+max(u.x for u in uv))/2-.5;cy=(min(u.y for u in uv)+max(u.y for u in uv))/2-.5
        R=cam.matrix_world.to_3x3();fw=2*d*math.tan(math.atan(18/c.lens));tam=tam+R@Vector((cx*fw,cy*fw*sc.render.resolution_y/px,0))*.8
        m=min(a,1-b)
        if abs(m-A.le)<.006 and abs(cx)<.004 and abs(cy)<.004: break
        c.lens/=1+(A.le-m)*1.2
bpy.context.view_layer.update();os.makedirs(A.ra,exist_ok=True)
ten=f'{A.khau}_{che}'+(f'_{ch}' if A.cau_hinh else '')+('' if A.goc=='34' else '_'+A.goc);nh={t:dict(tg=tg[t]) for t in kit.PARTS}
json.dump(nh,open(f'{A.ra}/{ten}.json','w'));print(ten,'tam giác',sum(tg.values()),tg,flush=True)
if che=='so':
    H=sc.render.resolution_y;f=lambda P:(lambda u:(u.x*px,(1-u.y)*H))(world_to_camera_view(sc,cam,Vector(P)))
    json.dump(dict(a=f(G.ANH_MAU['a']),b=f(G.ANH_MAU['b']),mau_a=G.ANH_MAU['pa'],mau_b=G.ANH_MAU['pb']),open(f'{A.ra}/{ten}_moc.json','w'))
sc.render.filepath=os.path.abspath(f'{A.ra}/{ten}.png');bpy.ops.render.render(write_still=True);print('xong',sc.render.filepath,flush=True)

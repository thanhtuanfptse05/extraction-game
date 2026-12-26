"""Chụp nhanh một tệp của xuat_blend.py thành một tờ ảnh nhỏ: mọi lớp xem nhìn từ bên phải, hai cấu hình đầu nhìn từ bên trái và từ trên, và lớp so ảnh mẫu.
  python tools/models/sung/xem_blend.py <tệp.blend> <ra.png> [--px 640] [--mau 8] [--anh-mau <ảnh mẫu.png>]
Đây là ảnh để kiểm, không phải ảnh đẹp: cả tờ khoảng một phút. Muốn xem kỹ thì mở tệp .blend."""
import sys,os,math,argparse
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
ap=argparse.ArgumentParser();ap.add_argument('tep');ap.add_argument('ra');ap.add_argument('--px',type=int,default=640);ap.add_argument('--mau',type=int,default=8);ap.add_argument('--anh-mau');A=ap.parse_args()
import bpy,numpy as np
from mathutils import Vector
from PIL import Image,ImageDraw,ImageFont
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(A.tep));bpy.ops.preferences.addon_enable(module='cycles');sc=bpy.context.scene;TAM=os.path.abspath(A.ra)+'.tam.png'
r=sc.render;r.engine='CYCLES';sc.cycles.samples=A.mau;sc.cycles.use_denoising=True;sc.cycles.max_bounces=5;sc.cycles.transparent_max_bounces=16;r.film_transparent=True;r.use_persistent_data=True;r.image_settings.file_format='PNG'
sc.world.node_tree.nodes['Background'].inputs[1].default_value=.42
def nen():
    a=Image.open(TAM).convert('RGBA');g=Image.new('RGBA',a.size,(200,212,221,255));g.alpha_composite(a);return g.convert('RGB')
c=bpy.data.cameras.new('xem');c.type='ORTHO';c.clip_end=5000;cam=bpy.data.objects.new('xem',c);sc.collection.objects.link(cam);DEN=[]
for vt,cs,cx,cy,mau in(((-.5,-.5,2.),70,1.6,.9,(1,.97,.93)),((-2.,-1.4,.7),34,.5,1.6,(1,.95,.88)),((1.9,-1.2,.9),30,.35,1.8,(.88,.94,1)),((.6,2.,1.1),45,1.8,.4,(.85,.92,1))):
    d=bpy.data.lights.new('den','AREA');d.shape='RECTANGLE';o=bpy.data.objects.new('den',d);d.color=mau;o.visible_camera=False;sc.collection.objects.link(o);DEN.append((o,Vector(vt),cs,cx,cy))
def chup(vl,yaw,pit):
    for v in sc.view_layers: v.use=v==vl
    vl.update();P=[]
    for i in vl.depsgraph.object_instances:
        if i.object.type=='MESH': M=np.array(i.matrix_world);b=np.array([list(k)+[1] for k in i.object.bound_box]);P.append((b@M.T)[:,:3])
    P=np.concatenate(P);lo,hi=P.min(0),P.max(0);tam=Vector((lo+hi)/2);L=float(max(hi-lo));ben=-1 if abs(yaw)>90 else 1
    for o,v,cs,cx,cy in DEN: v=Vector((v.x,v.y*ben,v.z));o.location=tam+v*L;o.rotation_euler=v.to_track_quat('Z','Y').to_euler();o.data.energy=cs*L*L;o.data.size=cx*L;o.data.size_y=cy*L
    a,b=math.radians(yaw),math.radians(pit);h=Vector((math.sin(a)*math.cos(b),-math.cos(a)*math.cos(b),math.sin(b)));q=h.to_track_quat('Z','Y');cam.rotation_euler=q.to_euler();R=np.array(q.to_matrix());Q=(P-np.array(tam))@R
    x0,x1,y0,y1=Q[:,0].min(),Q[:,0].max(),Q[:,1].min(),Q[:,1].max();tl=.56;c.ortho_scale=max(x1-x0,(y1-y0)/tl)*1.06;cam.location=tam+Vector(R@np.array([(x0+x1)/2,(y0+y1)/2,0]))+h*L*3
    sc.camera=cam;r.resolution_x=A.px;r.resolution_y=int(A.px*tl);r.filepath=TAM;bpy.ops.render.render(write_still=True,layer=vl.name);return nen()
LOP=[v for v in sc.view_layers if 'So với' not in v.name];SO=next((v for v in sc.view_layers if 'So với' in v.name),None);O=[]
for v in LOP: O.append((v.name,chup(v,30,14)))
for v in LOP[:2]: O.append((v.name+' (bên trái)',chup(v,150,14)));O.append((v.name+' (từ trên)',chup(v,0,89.9)))
f=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',s);w,h=O[0][1].size;W=w*3+40;cao=0;dau=[]
if SO:
    vc=next(o for o in sc.objects if o.type=='CAMERA' and o is not cam);den_=vc.matrix_world.copy();m=Vector(den_.translation)
    for v in sc.view_layers: v.use=v==SO
    tile=vc.data.ortho_scale/2.1;u=den_.to_3x3()@Vector((0,1,0));c.ortho_scale=tile*1344/756;cam.matrix_world=den_;cam.location=m-u*tile*.515;sc.camera=cam
    r.resolution_x=(W-30)//2;r.resolution_y=int(r.resolution_x*756/1344);r.filepath=TAM;bpy.ops.render.render(write_still=True,layer=SO.name);dau.append(('Bản dựng, cùng góc',nen()))
    if A.anh_mau: dau.insert(0,('Ảnh mẫu',Image.open(A.anh_mau).convert('RGB').resize(dau[0][1].size)))
    cao=dau[0][1].height+34
S=Image.new('RGB',(W,cao+(len(O)+2)//3*(h+34)+10),(245,247,250));d=ImageDraw.Draw(S)
for i,(t,a) in enumerate(dau): x=10+i*(a.width+10);d.text((x,8),t,fill=(20,24,30),font=f(17));S.paste(a,(x,32))
for i,(t,a) in enumerate(O): x,y=10+i%3*(w+10),cao+i//3*(h+34);d.text((x,y+8),t,fill=(20,24,30),font=f(17));S.paste(a,(x,y+32))
S.save(A.ra);os.remove(TAM);print('xong',A.ra,S.size)

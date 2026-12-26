"""Bản kính dùng riêng lúc ngắm góc nhìn thứ nhất: khoét lòng ống theo tia nhìn từ mắt, lót thành trong có bậc, thu nhỏ thân ống sau vành.
Nhìn từ ngoài vẫn là model kính bình thường. Số trong các bảng là bản Tuán xem ngày 26/12/2026 (ảnh góc ngắm từng kính); mọi số còn TẠM.
  python tools/models/sung/xuat_kinh_ngam.py
Ra: assets/export/sung/kinh_ngam.glb và tools/models/sung/roblox/kinh_ngam.json (lưới, chỗ đặt mắt, độ phóng, cỡ lòng kính của từng kính).
Mọi tọa độ quanh điểm gắn kính (Mount_Optic) của khẩu, nên dùng được cho mọi khẩu lắp cùng kính."""
import sys,os,json,math
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do']
import bpy,bmesh,numpy as np
from mathutils import Matrix,Vector
import in_chi_tiet,xuat_roblox as X
G0=65                                                                      # góc nhìn thường của game (Config/Combat.normalFov)
MM=(2.69,.325)                                                             # điểm gắn kính của khẩu dùng để đo các bảng dưới (x, z)
# tên: (kính, độ phóng, x vành sau, z trục, phần cao màn hình của lòng kính, tâm ngắm)
K=dict(cham_do_nho=('cham_do_nho',1.25,2.885,.568,.19,'cham'),cham_do_hop=('cham_do_hop',1.25,2.45,.522,.20,'cham'),phan_xa=('phan_xa',1.25,2.857,.707,.20,'cham'),
 holo=('holo',1.25,2.37,.742,.20,'holo'),cham_do_ong=('cham_do_ong',1.5,2.365,.576,.23,'cham'),lang_tru=('lang_tru',2,2.10,.623,.42,'mong'),ong_ngan=('ong_ngan',3,2.0,.696,.55,'thap'),
 lang_kinh=('lang_kinh',4,1.5,.66,.62,'bon'),hai_nac=('hai_nac',1.25,1.99,.665,.34,'nac1'),hai_nac_xa=('hai_nac',4,1.99,.665,.62,'nac4'),ong_dai=('ong_dai',6,1.67,.71,.70,'mil'),pso=('pso',4,-.17,.7085,.60,'pso'),
 lien=('lien',1.5,1.74,.761,.42,'mong'),ong_luc=('ong_luc',2,-.53,.346,.42,'thap'))   # hai kính riêng của AUG và Colt Python: số TẠM, chưa có trong bảng ảnh
VANH=dict(cham_do_ong=(.152,2.43),lang_tru=(.180,2.14),ong_ngan=(.158,2.07),lang_kinh=(.1845,1.537),hai_nac=(.222,2.05),hai_nac_xa=(.222,2.05),ong_dai=(.212,1.75),pso=(.288,-.12),lien=(.170,1.81),ong_luc=(.140,-.46))
KHUNG=dict(holo=(2.329,.178,.132,.114,.266));HOP=dict(holo=(.42,.90))
MONG=.055;CO=dict(lang_kinh=.80,lang_tru=.86,hai_nac=.9,hai_nac_xa=.9,ong_dai=.9)
ONG=[(.006,1.03,0,0x34373b),(.02,.975,0,0x1b1d20),(.16,.955,.3,0x2c2f33),(.165,.935,.6,0x141518),(.42,.915,1,0x26292d),(.425,.90,1,0x0e0f11),(.95,.885,1,0x3a3e43),(1,.87,1,0x101113)]
DAI=dict(cham_do_ong=.7,lang_tru=1.1,ong_ngan=1.4,lang_kinh=1.6,hai_nac=1.35,hai_nac_xa=1.35,ong_dai=2.0,pso=2.4,lien=1.5,ong_luc=1.4)
DE=dict(cham_do_nho=(2.545,.152,.118,.112,.236,.024,.20,.19),cham_do_hop=(2.53,.160,.130,.114,.254,.028,.27,.17),phan_xa=(2.365,.166,.136,.114,.236,.024,.17,.21))
TAM=dict(pso=('svd','pk_hong_pso'),lien=('aug','pk_kinh_lien'),ong_luc=('colt_python','pk_kinh_ong_luc'))                                        # kính lấy từ một khẩu; còn lại ở bộ dùng chung
def goc(z): return 2*math.degrees(math.atan(math.tan(math.radians(G0/2))/z))
def cat_non(o,mat,Q):
    """Bỏ phần lưới nằm trong nón nhìn. Q: các mặt nón (ny,nz,k): điểm ở trong khi ny*y+nz*z < k*x với mọi mặt (gốc ở mắt). Giữ nguyên tọa độ ảnh."""
    me=o.data;uv=me.uv_layers[0].data;P=[];U=[]
    for p in me.polygons:
        V=[np.array([*(np.array(me.vertices[v].co)-mat),*uv[l].uv]) for v,l in zip(p.vertices,p.loop_indices)];con=V
        for ny,nz,k in Q:
            f=[ny*v[1]+nz*v[2]-k*v[0] for v in con];tr=[];ng=[]
            for i in range(len(con)):
                a,b=con[i],con[(i+1)%len(con)];fa,fb=f[i],f[(i+1)%len(con)]
                (ng if fa>=0 else tr).append(a)
                if (fa<0)!=(fb<0): c=a+(b-a)*fa/(fa-fb);tr.append(c);ng.append(c)
            if len(ng)>2: P.append(ng)
            con=tr
            if len(con)<3: break
    return P
def luoi(ten,DA,mat_lieu):
    """DA: các đa giác [(x,y,z,u,v)...] -> khối."""
    for kho in(bpy.data.objects,bpy.data.meshes):
        if ten in kho: kho[ten].name='cu_'+ten                             # tên phải khớp đúng với bảng JSON
    me=bpy.data.meshes.new(ten);b=bmesh.new();L=b.loops.layers.uv.new('UV')
    for V in DA:
        W=[]
        for v in V:
            if not W or np.linalg.norm(v[:3]-W[-1][:3])>1e-6: W.append(v)
        if len(W)>2 and np.linalg.norm(W[0][:3]-W[-1][:3])<1e-6: W.pop()
        if len(W)<3: continue
        f=b.faces.new([b.verts.new(v[:3]) for v in W])
        for l,v in zip(f.loops,W): l[L].uv=v[3:5]
    bmesh.ops.triangulate(b,faces=b.faces);bmesh.ops.delete(b,geom=[f for f in b.faces if f.calc_area()<1e-9],context='FACES');b.to_mesh(me);b.free()
    me.materials.append(mat_lieu);o=bpy.data.objects.new(ten,me);bpy.context.scene.collection.objects.link(o);return o
MAU=[]
def o_mau(m):
    if m not in MAU: MAU.append(m)
    return ((MAU.index(m)+.5)/32,.5)
def thanh(R,mat):
    """Nối các vòng thành thành ống; mọi mặt quay về phía mắt."""
    DA=[]
    def them(V,mau):
        V=[np.array(v,float) for v in V];n=np.cross(V[1]-V[0],V[2]-V[0])
        if n@(mat-V[0])<0: V=V[::-1]
        DA.append([np.array([*v,*o_mau(mau)]) for v in V])
    n=48
    def vong(o):
        a=[]
        for i in range(n):
            t=i/n*2*math.pi;c,s=math.cos(t),math.sin(t)
            if 'r' in o: g=((t+math.pi/12)%(math.pi/6)+math.pi/6)%(math.pi/6)-math.pi/12;r=o['r']*((1-o['tron'])/math.cos(g)+o['tron']);a.append((o['x'],r*s,o['z']+r*c))
            else:
                m,h=(o['tr']-o['du'])/2,(o['tr']+o['du'])/2;k=1e9
                if abs(s)>1e-9: k=min(k,o['ny']/abs(s))
                if abs(c)>1e-9: k=min(k,h/abs(c))
                if c>0: k=min(k,(h-o['tr']+o['vat'])/(abs(s)+abs(c)))
                a.append((o['x'],k*s,o['z']+m+k*c))
        return a
    for a,b in zip(R,R[1:]):
        A,B=vong(a),vong(b)
        for i in range(n): k=(i+1)%n;them([A[i],A[k],B[k],B[i]],a['mau'])
    return DA,them
def tru(them,o):
    """Núm vặn: khối trụ nhiều cạnh."""
    n=o['canh'];T=np.array(o['tai']);e=[(np.array((1.,0,0)),np.array((0,0,1.)),np.array((0,1.,0))),(np.array((1.,0,0)),np.array((0,1.,0)),np.array((0,0,1.)))][o['truc']=='z'];P=lambda i,s:T+(e[0]*math.cos(i/n*2*math.pi)+e[1]*math.sin(i/n*2*math.pi))*o['r']+e[2]*s*o['l']/2
    for i in range(n): them([P(i,-1),P(i+1,-1),P(i+1,1),P(i,1)],o['mau'])
    for s in(-1,1): them([P(i,s) for i in range(n)],o['mau'])
def mot(ten,B,O,vl):
    kinh,z,x,h,ph,tam=K[ten];tg=math.tan(math.radians(goc(z)/2));cat=None;bo=99;them_de=[]
    if ten in VANH:
        ap=VANH[ten][0]*math.cos(math.pi/12)/(1+MONG);l=ap*ONG[-1][1]/(ph*tg);e=x-l;lo=ap/l;Q=[(math.sin(k*math.pi/6),math.cos(k*math.pi/6),lo) for k in range(12)];cat=(VANH[ten][1],CO.get(ten,1))
        R=[dict(x=x+DAI[ten]*u,r=q*lo*(x+DAI[ten]*u-e)*1.002,z=h,tron=c,mau=m) for u,q,c,m in ONG]
    else:
        if ten in DE:
            x,ny,tr,du,ch,day,sau,cao=DE[ten];con=.975;l=(tr+du)*con/(2*ph*tg);e=x-l;g0=(tr+du)/2;bo=h-du-day-cao+.01;kh=[(ny+day)*.98/l,(tr+day)*.98/l,(du+day)*.98/l,(ch+1.41*day)*.98/l]
            def vo(u,q,mau): x_=x+u;k=(x_-e)/l;g=(1-q)*g0;return dict(x=x_,ny=(ny-g)*k,tr=(tr-g)*k,du=(du-g)*k,vat=(ch-1.41*g)*k,z=h,mau=mau)
            def ng(u,d,mau): return dict(x=x+u,ny=ny+d,tr=tr+d,du=du+d,vat=ch+1.41*d,z=h,mau=mau)
            R=[ng(.5,day-.004,0x1d2023),ng(.012,day,0x4a4f55),ng(0,day-.009,0x26292d),ng(-.001,.004,0x33373c),vo(.004,1,0x1b1e21),vo(.2*sau,1-(1-con)*.3,0x2b2f33),vo(.9*sau,1-(1-con)*.85,0x42474d),vo(sau,con,0x101113)]
            z0=h-du-day;W=ny+day;them_de=[(x+.006,z0+.004,W-.004,0x4a4f55),(x-.004,z0-.004,W,0x34383c),(x-.105,z0-.05,W+.010,0x50555b),(x-.112,z0-.06,W+.013,0x1c1e21),(x-.112,z0-cao+.03,W+.013,0x34383c),(x-.106,z0-cao,W-.017,0x34383c)]
        else:
            xk,ny,tr,du,ch=KHUNG[ten];x=xk;sau,con=HOP[ten];l=(tr+du)*con/(2*ph*tg);e=x-l;kh=[v/l for v in(ny,tr,du,ch)]
            def vo(u,q,mau): x_=x+sau*u;k=(x_-e)/l*1.002;g=(1-q)*(tr+du)/2;return dict(x=x_,ny=(ny-g)*k,tr=(tr-g)*k,du=(du-g)*k,vat=(ch-1.41*g)*k,z=h,mau=mau)
            R=[vo(.02,1.025,0x3b3f44),vo(.08,1-(1-con)*.2,0x24272a),vo(.92,1-(1-con)*.8,0x3a3e43),vo(1,con,0x101113)]
        Q=[(1,0,kh[0]),(-1,0,kh[0]),(0,1,kh[1]),(0,-1,kh[2]),(1,1,kh[3]),(-1,1,kh[3])]
    mat=np.array((e,0,h));MO=MM
    if ten in TAM:
        d=json.load(open(f'{X.BANG}/{TAM[ten][0]}.json'))['dat'][TAM[ten][1][3:]];MO=(-d[2],d[1]);dy=-d[0]           # chỗ lắp trên khẩu, trục Roblox -> trục súng
    else: dy=0
    ds=in_chi_tiet.nap(*(TAM[ten] if ten in TAM else('chung',kinh)));DA=[]
    if ten not in TAM: X.kinh_vao_ray(kinh,ds)
    for o in ds:
        if o['chat']=='K': continue
        o.data.transform(Matrix.Translation((MO[0],dy,MO[1]))@o.matrix_basis);o.matrix_basis=Matrix()
        if cat:
            for v in o.data.vertices:
                if v.co.x>cat[0]:
                    s=min(1,(v.co.x-cat[0])/.12);k=1+(cat[1]-1)*s*s*(3-2*s);v.co.y*=k
                    if v.co.z>h: v.co.z=h+(v.co.z-h)*k
        if bo<90:
            b=bmesh.new();b.from_mesh(o.data);bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(0,0,bo),plane_no=(0,0,1),clear_outer=True);b.to_mesh(o.data);b.free()
        P=cat_non(o,mat,Q);[DA.append([np.array([*(v[:3]+mat),*v[3:]]) for v in p]) for p in P];ml=o.data.materials[0]
    than=luoi(ten,DA,ml) if DA else None                                    # ba kính cửa sổ: khung và đế dựng mới che hết thân cũ
    TH,them=thanh(R,mat)
    for a,b in zip(them_de,them_de[1:]):
        them([(a[0],a[2],a[1]),(a[0],-a[2],a[1]),(b[0],-b[2],b[1]),(b[0],b[2],b[1])],a[3])
        for s in(-1,1): them([(a[0],s*a[2],a[1]),(b[0],s*b[2],b[1]),(b[0]+.6,s*b[2],b[1]),(a[0]+.6,s*a[2],a[1])],a[3])
    if ten=='cham_do_hop': tru(them,dict(r=.055,l=.05,truc='y',tai=[x+.16,-(W+.022),h-.02],mau=0x25282c,canh=10));tru(them,dict(r=.06,l=.03,truc='z',tai=[x+.2,0,h+tr+day+.03],mau=0x25282c,canh=10))
    if ten=='cham_do_nho': [tru(them,dict(r=.018,l=.012,truc='z',tai=[x-.055,s*.095,z0-.024],mau=0x4a4f55,canh=8)) for s in(-1,1)]
    long=luoi(ten+'_long',TH,vl)
    for o in ds: bpy.data.objects.remove(o)
    if than: X.nho_anh(than,False)
    M=Matrix.Translation((-MO[0],-dy,-MO[1]))
    if not than: long.name=ten
    for o in filter(None,(than,long)):
        o.data.transform(M);t=o.name;co,ta=X.dat_lai(o,t,False);O.append(o);B['luoi'][t]=dict(co=co,tam_=ta,tam=len(o.data.polygons),**({'cua':ten} if t!=ten else {}))
    B['kinh'][ten]=dict(phong=z,fov=round(goc(z),3),mat=[round(dy,5),round(h-MO[1],5),round(-(e-MO[0]),5)],cao=ph,tam=tam)
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True);B=dict(ma='kinh_ngam',luoi={},kinh={});O=[];vl=bpy.data.materials.new('long_ong');vl.use_nodes=True;nt=vl.node_tree;b=nt.nodes['Principled BSDF'];im=bpy.data.images.new('long_ong_mau',256,16);t=nt.nodes.new('ShaderNodeTexImage');t.image=im;nt.links.new(t.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.6
    for k in K: mot(k,B,O,vl)
    a=np.ones((16,256,4),np.float32)
    for i,m in enumerate(MAU): a[:,i*8:i*8+8,:3]=[((m>>s)&255)/255 for s in(16,8,0)]
    im.pixels.foreach_set(a.ravel());im.update();im.pack();X.ghi('kinh_ngam',O,B)

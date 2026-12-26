"""Xuất một khẩu ra một tệp .blend để xem và thử lắp mọi phụ kiện, thay cho bộ ảnh chụp lớn.
  python tools/models/sung/xuat_blend.py <khẩu> <tệp ra.blend> [--anh-mau <ảnh mẫu.png>]
Trong tệp:
  - mỗi chỗ gắn là một nhóm, mỗi món là một nhóm con đã đặt đúng chỗ lắp; đổi món bằng ô tích ở danh sách bên phải (Outliner)
  - mỗi cấu hình trong CAU_HINH là một lớp xem (View Layer), chọn ở góc trên bên phải; thêm lớp tháo rời, lớp kéo khóa nòng,
    và lớp so ảnh mẫu (mọi món bày như ảnh, ảnh mẫu đặt ngay phía trên, cùng góc và cùng tỉ lệ)
Khẩu có thể khai TEN_MON={'bang_go':'Báng gỗ',...} và TEN_CAU_HINH={'mac_dinh':'Mặc định',...} để tệp hiện tên tiếng Việt.
Chỉ dùng khối đã in chi tiết; món nào chưa in, in đã cũ, hay tệp LFS chưa tải thì dừng và báo."""
import sys,os,math,argparse,importlib
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do']
import bpy
from mathutils import Matrix,Vector
import kit,khop,in_chi_tiet,vat_lieu,may_anh
TEN_CHO=dict(kinh='Kính ngắm',dau='Đầu nòng',dan='Băng đạn',bang='Báng',op='Ốp lót tay')
TEN_CHUNG=dict(kinh_cham_do_ong='Chấm đỏ ống ngắn',kinh_cham_do_nho='Chấm đỏ nhỏ',kinh_cham_do_hop='Chấm đỏ hộp',kinh_holo='Toàn ảnh',kinh_phan_xa='Phản xạ hở',kinh_lang_kinh='Lăng kính 4x',
    kinh_lang_tru='Lăng trụ ngắn',kinh_ong_ngan='Ống ngắn',kinh_ong_dai='Ống dài',kinh_hai_nac='Hai nấc',dau_chup_lua='Chụp lửa',dau_ham_giat='Hãm giật',dau_giam_thanh='Giảm thanh')
def chuyen(v):
    """Đổi một dòng MO hay THAO thành ma trận dời (cùng cách đọc với chup.py)."""
    if not isinstance(v,dict): return Matrix.Translation(v)
    if 'tam' in v: t=Vector(v['tam']);return Matrix.Translation(Vector(v.get('doi',(0,0,0)))+t)@Matrix.Rotation(math.radians(v['xoay']),4,Vector(v['truc']))@Matrix.Translation(-t)
    return Matrix.Translation((v['lui'],0,0))@Matrix.Rotation(math.radians(v['xoay']),4,'X')
def tra(bang,ten):
    v=bang.get(ten,bang.get(ten.split('_')[1]) if ten.startswith('pk_') else None)
    return v if v is not None else next((x for k,x in bang.items() if k.endswith('*') and ten.startswith(k[:-1])),None)
def xuat(khau,ra,anh=None,lay=None):
    """lay: hàm nhận bảng tính sẵn (bộ phận, chỗ lắp, quy tắc hiện) thay cho việc ghi tệp .blend; xuat_roblox.py dùng."""
    bpy.ops.wm.read_factory_settings(use_empty=True);G=importlib.import_module(khau);LR=vat_lieu.nap_rieng(G);assert not LR,LR
    sc=bpy.context.scene;md=getattr(G,'MAC_DINH',{});TEN={**TEN_CHUNG,**getattr(G,'TEN_MON',{})};co_bo={};dat={};so_tg={};empty=[];KHOI={};MOI={}      # dat: chỗ lắp của từng món khi mọi chỗ khác để mặc định; MOI: của lần lắp vừa rồi
    def lap(ds):
        """Lắp thử một cấu hình bằng khối thô, chỉ để biết thân có những bộ phận nào và món nằm ở đâu."""
        kit.lam_lai();khop.dung_khau(G,ds);bpy.context.view_layer.update();MOI.clear();MOI.update({k:v.copy() for k,v in khop.DAT.items()});[dat.setdefault(k,v) for k,v in MOI.items()];T=kit.hoan_thien();so_tg.update(T);ts={t for t in kit.PARTS if not t.startswith('pk_')}
        if not ds: empty[:]=[(e.name.split('.')[-1],e.matrix_world.copy()) for e in khop.EMPTY if e['cua']=='than']
        for t,obs in kit.PARTS.items():                                     # món dùng chung: khop đã nạp sẵn khối in chi tiết
            if t.startswith('pk_') and t not in KHOI and any(o.get('da_in') for o in obs):
                KHOI[t]=[(o,MOI[t].inverted()@o.matrix_world) for o in obs]
                for o,_ in KHOI[t]:
                    for q in list(o.users_collection): q.objects.unlink(o)
        khop.xoa();giu={o for v in KHOI.values() for o,_ in v}
        for ob in list(bpy.data.objects):
            if ob not in giu: bpy.data.objects.remove(ob)
        kit.PARTS.clear();return ts
    goc=lap([]);chon={c:([] if c in md else [None])+list(ls) for c,ls in G.LAP_DUOC.items()}
    for c,ls in chon.items():
        for l in ls: co_bo[c,l]=goc if l is None else lap([f'{c}_{l}'])
    # món gắn lên một món khác (đầu nòng trên nòng thay được): mỗi nòng một bản, vì chỗ lắp dời theo nòng
    TH=khop.theo(G);cg=khop.cho_gan(G);chu={c:TH[cg[c]] for c in chon if TH.get(cg[c]) in chon};DATH={};goc_dat={k:v.copy() for k,v in dat.items()}
    for c,h in chu.items():
        for hl in chon[h]:
            for l in chon[c]:
                if l is not None and hl is not None: lap([f'{h}_{hl}',f'{c}_{l}']);DATH[c,l,hl]=MOI[f'pk_{c}_{l}']
    het=set.union(*co_bo.values());than={t for t in het if all(t in s for s in co_bo.values())}
    def khoi(ten):
        if ten not in KHOI:
            ds=in_chi_tiet.nap(khau,ten);assert ds,f'{ten}: chưa in chi tiết, hoặc tệp LFS chưa tải (git lfs pull)'
            n=sum(len(p.vertices)-2 for o in ds for p in o.data.polygons);assert abs(n-so_tg[ten])<=2,f'{ten}: khối in có {n} tam giác, bản dựng có {so_tg[ten]}; in lại rồi xuất'
            for ob in ds:
                for q in list(ob.users_collection): q.objects.unlink(ob)
            KHOI[ten]=[(ob,ob.matrix_basis.copy()) for ob in ds]
        return KHOI[ten]
    def nhom(ten,cha): c=bpy.data.collections.new(ten);cha.children.link(c);return c
    def bay(ten,cot,M=Matrix()):
        for i,(ob,B) in enumerate(khoi(ten)):
            q=ob.copy();q.name=ten.replace('pk_','')+('_kinh' if q.get('chat')=='K' else '');cot.objects.link(q);q.matrix_world=M@dat.get(ten,Matrix())@B
    C0=nhom('Thân súng',sc.collection);NH={}
    for t in sorted(than): bay(t,C0)
    theo_cho={t:[c for c in chon if any((t in co_bo[c,a])!=(t in co_bo[c,b]) for a in chon[c] for b in chon[c])] for t in het-than}
    NHIEU={}                                                                # bộ phận của thân đổi theo từ hai chỗ gắn trở lên (thước ngắm gập khi lắp kính trên hoặc kính hông): để riêng, không thì bị đặt hai bản chồng nhau
    if any(len(v)>1 for v in theo_cho.values()):
        CN=nhom('Bộ phận đổi theo món lắp',sc.collection)
        for t in sorted(theo_cho):
            if len(theo_cho[t])>1: NHIEU[t]=nhom(getattr(G,'TEN',{}).get(t,t.replace('_',' ')),CN);bay(t,NHIEU[t])
    for c,ls in chon.items():
        cha=nhom(getattr(G,'TEN_CHO',{}).get(c) or TEN_CHO.get(c,c),sc.collection)
        for l in ls:
            rieng=co_bo[c,l]-than-set(NHIEU)                                          # bộ phận của thân chỉ có mặt khi lắp món này (đế ray, thước ngắm gập...)
            # bộ phận đổi theo chỗ gắn khác thì để chỗ gắn đó lo
            rieng={t for t in rieng if any(t not in co_bo[c,k] for k in ls)}
            if l is None and not rieng: continue
            ten='(không lắp)' if l is None else TEN.get(f'{c}_{l}',l.replace('_',' '));h=chu.get(c) if l is not None else None
            for hl in (chon[h] if h else [None]):
                m=nhom(ten+(f' ({TEN.get(f"{h}_{hl}",hl.replace("_"," "))})' if h else ''),cha);NH[c,l,hl]=m
                for t in sorted(rieng): bay(t,m)
                if h: dat[f'pk_{c}_{l}']=DATH[c,l,hl]
                if l is not None: bay(f'pk_{c}_{l}',m)
            if h: dat[f'pk_{c}_{l}']=goc_dat[f'pk_{c}_{l}']
    def du(ds): co={p.split('_',1)[0]:p.split('_',1)[1] for p in ds};return {c:co.get(c,md.get(c)) for c in chon}
    def bo_phan(co):
        s=set(than)
        for t,doi in theo_cho.items():                                      # có sẵn trên thân trống thì mất khi một món bỏ nó; vốn không có thì hiện khi một món cần nó
            if (all if t in goc else any)(t in co_bo[c,co[c]] for c in doi): s.add(t)
        return s|{f'pk_{c}_{l}' for c,l in co.items() if l}
    if lay: return lay(G=G,chon=chon,md=md,than=than,het=het,co_bo=co_bo,goc=goc,theo_cho=theo_cho,dat=dat,DATH=DATH,chu=chu,empty=empty,khoi=khoi,TEN=TEN)
    MD=du(next(iter(getattr(G,'CAU_HINH',{}).values()),[]));RI={}      # hai lớp này dùng cấu hình đầu tiên; lớp so ảnh mẫu chỉ cần thân
    for ten,bang in(('Tháo rời',G.THAO),(getattr(G,'TEN_MO','Kéo khóa nòng, tháo băng'),G.MO)):
        RI[ten]=nhom(ten,sc.collection)
        for t in sorted(bo_phan(MD)): v=tra(bang,t);bay(t,RI[ten],chuyen(v) if v is not None else Matrix())
    B=getattr(G,'BAY',{})                                                   # khẩu chưa khai BAY thì lớp này chỉ có thân súng
    if hasattr(G,'ANH_MAU'):
        ten='So với ảnh mẫu';RI[ten]=nhom(ten,sc.collection);MA=may_anh.cua(G)
        for t in sorted(bo_phan(du([]))):
            if not t.startswith('pk_'): bay(t,RI[ten])
        for p,((x,y,z),px) in B.items():
            q=MA.sau(px);t='pk_'+p
            if t in dat: bay(t,RI[ten],Matrix.Translation((q[0]-x,q[1]-y,q[2]-z)))
        Wm,Hm=G.ANH_MAU['co'];rong=Wm*MA.D/MA.s;cao=rong*Hm/Wm;R=Matrix((Vector(MA.r),Vector(MA.u),-Vector(MA.f))).transposed();giua=Vector(MA.sau((Wm/2,Hm/2)))
        if anh:
            im=bpy.data.images.load(os.path.abspath(anh));im.pack();im.filepath='';e=bpy.data.objects.new('Ảnh mẫu',None);e.empty_display_type='IMAGE';e.data=im;e.empty_display_size=rong;RI[ten].objects.link(e);e.matrix_world=Matrix.Translation(giua+Vector(MA.u)*cao*1.03)@R.to_4x4()
        c=bpy.data.cameras.new('So ảnh mẫu');c.type='ORTHO';c.ortho_scale=cao*2.1;c.sensor_fit='VERTICAL';c.clip_end=1000;cam=bpy.data.objects.new('Máy ảnh so ảnh mẫu',c);RI[ten].objects.link(cam);cam.matrix_world=Matrix.Translation(giua+Vector(MA.u)*cao*.515-Vector(MA.f)*50)@R.to_4x4();sc.camera=cam
        sc.render.resolution_x,sc.render.resolution_y=Wm,int(Hm*2.05)
    G_=nhom('Điểm gắn',sc.collection)
    for n,M in empty: e=bpy.data.objects.new(n,None);e.empty_display_type='ARROWS';e.empty_display_size=.15;e.matrix_world=M;G_.objects.link(e)
    # ---- mỗi cấu hình một lớp xem ----
    TC={'mac_dinh':'Mặc định',**getattr(G,'TEN_CAU_HINH',{})};LOP=[(TC.get(k,k.replace('_',' ').capitalize()),du(v)) for k,v in G.CAU_HINH.items()]+[(k,None) for k in RI]
    for i,(ten,co) in enumerate(LOP):
        vl=sc.view_layers[0] if i==0 else sc.view_layers.new('x');vl.name=f'{i+1}. {ten}'
        for lc in vl.layer_collection.children:
            n=lc.collection
            if co is None: lc.exclude=n!=RI[ten];continue
            lc.exclude=n in RI.values() or n==G_
            for con in lc.children:
                if con.collection in NHIEU.values(): con.exclude=next(t for t,v in NHIEU.items() if v==con.collection) not in bo_phan(co);continue
                c,l,hl=next(k for k,v in NH.items() if v==con.collection);con.exclude=co[c]!=l or (hl is not None and co[chu[c]]!=hl)
    w=bpy.data.worlds.new('Nền');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.68,.75,1);sc.view_settings.view_transform='AgX';sc.view_settings.look='AgX - Medium High Contrast'
    q=Matrix.Rotation(math.radians(30),4,'Z')@Matrix.Rotation(math.radians(76),4,'X')
    for s in bpy.data.screens:
        for a in s.areas:
            for sp in a.spaces:
                if sp.type=='VIEW_3D': sp.shading.type='MATERIAL';sp.overlay.show_floor=sp.overlay.show_axis_x=sp.overlay.show_axis_y=False;sp.clip_end=1000;sp.region_3d.view_perspective='ORTHO';sp.region_3d.view_location=(G.DAI/2,0,-.3);sp.region_3d.view_distance=G.DAI*1.25;sp.region_3d.view_rotation=q.to_quaternion()
    for ob in [o for v in KHOI.values() for o,_ in v]: bpy.data.objects.remove(ob)
    os.makedirs(os.path.dirname(os.path.abspath(ra)),exist_ok=True);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(ra),compress=True)
    print(f'XUẤT {khau}: {len(NH)} món, {len(LOP)} lớp xem, {os.path.getsize(ra)/1e6:.1f} MB',[l[0] for l in LOP],flush=True)
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('khau');ap.add_argument('ra');ap.add_argument('--anh-mau');A=ap.parse_args();xuat(A.khau,A.ra,A.anh_mau)

"""Kiểm lắp ráp: dựng từng cấu hình rồi đo phụ kiện so với súng, báo món lơ lửng, quá cỡ, đứng quá cao, che đường ngắm. Không cần chụp.
  python tools/models/sung/kiem_lap.py <khẩu> [khẩu...]
Dòng "SAI" phải sửa. Dòng "XEM" phải soi trên ảnh lắp; giữ lại được nếu súng thật cùng loại đúng là như vậy, và ghi lý do vào bảng trình duyệt.
Ngưỡng là số TẠM, rút từ lần soi 20 khẩu ngày 25/12/2026 (luật lắp ở mục 7 của khung). Thoát 1 khi có dòng SAI.
Món đúng là phải như vậy (ba lô pin rời của súng vác, đầu nòng mỏ vịt): khẩu khai KIEM_LAP_CHO={'pk_<món>':'lý do'}, lý do cũng ghi vào bảng trình duyệt."""
import sys,os,importlib
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do']
import bpy
bpy.ops.wm.read_factory_settings(use_empty=True)
import numpy as np
from mathutils.bvhtree import BVHTree
import kit,vat_lieu,khop
HO=.015            # khe tối đa giữa phụ kiện và phần còn lại của súng (1,5 mm)
CAO_KINH=.75       # đỉnh kính cao hơn mặt súng ngay dưới nó
CAO_KINH_LUC=.5    # như trên, cho súng ngắn hơn 300 mm
TO_NONG=3.05       # đường kính món đầu nòng so với nòng
DAI_DAU=.32        # món đầu nòng so với chiều dài súng khi chưa lắp nó
DAI_DAU_LUC=.75
sai=0
def luoi(ks):
    V=[];F=[]
    for o in ks:
        n=len(V);V+=[tuple(o.matrix_world@v.co) for v in o.data.vertices];F+=[[n+i for i in p.vertices] for p in o.data.polygons]
    return np.array(V),F
def khe(a,b):
    """Khoảng cách nhỏ nhất giữa hai lưới (0 khi cắt nhau)."""
    A,B=BVHTree.FromPolygons(a[0].tolist(),a[1]),BVHTree.FromPolygons(b[0].tolist(),b[1])
    if A.overlap(B): return 0.
    return min(min(T.find_nearest(p)[3] for p in V.tolist()) for T,V in((B,a[0]),(A,b[0])))
def gop(L):
    V=[];F=[];n=0
    for v,f in L: V.append(v);F+=[[i+n for i in p] for p in f];n+=len(v)
    return np.concatenate(V),F
for ten in sys.argv[1:]:
    G=importlib.import_module(ten);assert not vat_lieu.nap_rieng(G);da=set()
    print(f'\n== {ten}')
    for ch,pk in G.CAU_HINH.items():
        kit.lam_lai();khop.dung_khau(G,pk);kit.hoan_thien();bpy.context.view_layer.update()
        P={b:luoi(k) for b,k in kit.PARTS.items() if k}
        than=np.concatenate([v[0] for k,v in P.items() if not k.startswith('pk_')]);cho=getattr(G,'KIEM_LAP_CHO',{})
        def bao(muc,mon,loi):
            global sai
            if muc=='SAI' and mon in cho: muc,loi='CHO',f'{loi} (cho phép: {cho[mon]})'
            if (muc,mon,loi) not in da: da.add((muc,mon,loi));print(f'  {muc} {ch}: {mon}: {loi}');sai+=muc=='SAI'
        for b,m in P.items():
            if not b.startswith('pk_') or len(P)<2: continue
            con=gop([v for k,v in P.items() if k!=b]);lo,hi=m[0].min(0),m[0].max(0)
            h=khe(m,con)
            if h>HO: bao('SAI',b,f'hở {h*100:.0f} mm, không chạm phần nào của súng')
            loai=b.split('_')[1];dai=np.ptp(con[0][:,0]);luc=np.ptp(than[:,0])<3
            if loai=='kinh':
                V=con[0];T=BVHTree.FromPolygons(V.tolist(),con[1]);m_=[T.ray_cast((x,y,hi[2]+.01),(0,0,-1)) for x in np.linspace(lo[0]+.05,hi[0]-.05,7) for y in(-.05,0,.05)]
                z=[r[0].z for r in m_ if r[0]];nen=max(z) if z else lo[2];cao=hi[2]-nen
                if cao>(CAO_KINH_LUC if luc else CAO_KINH): bao('SAI',b,f'đỉnh kính cao {cao*100:.0f} mm trên mặt súng (tối đa {(CAO_KINH_LUC if luc else CAO_KINH)*100:.0f})')
                if hi[0]-lo[0]>.55*dai: bao('XEM',b,f'dài {(hi[0]-lo[0])*100:.0f} mm trên súng dài {dai*100:.0f} mm')
                truc=lo[2]+.62*(hi[2]-lo[2]);c=V[(abs(V[:,1])<.2)&((V[:,0]<lo[0]-.02)|(V[:,0]>hi[0]+.02))&(V[:,2]>truc)]
                if len(c): bao('XEM',b,f'thước ngắm hay chi tiết ở x {c[:,0].min()*100:.0f}..{c[:,0].max()*100:.0f} mm cao hơn tâm kính, gập hoặc bỏ khi lắp kính')
            if loai=='dau':
                rn=khop.CO_NONG[G.LOP][0] if hasattr(G,'DIEM') else next((v[3] for k,v in getattr(G,'GAN',{}).items() if k.startswith('dau') and len(v)>3),None);to=max(hi[1]-lo[1],0)/2
                if rn and to/rn>TO_NONG: bao('SAI',b,f'đường kính {to*200:.0f} mm trên nòng {rn*200:.0f} mm (gấp {to/rn:.1f} lần, tối đa {TO_NONG})')
                nho=(hi[0]-con[0][:,0].max())/dai
                if nho>(DAI_DAU_LUC if luc else DAI_DAU): bao('SAI',b,f'nhô thêm {nho*100:.0f}% chiều dài súng')
            if loai in('bang','op','dan','ong') and hi[0]-lo[0]>.62*dai: bao('XEM',b,f'dài {(hi[0]-lo[0])*100:.0f} mm trên phần còn lại dài {dai*100:.0f} mm')
print(f'\n{"CÒN "+str(sai)+" CHỖ SAI" if sai else "ĐẠT"}');sys.exit(1 if sai else 0)

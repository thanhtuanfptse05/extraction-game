"""Dò lỗi hình của từng model: khối rời không chạm phần đứng trên đất, mặt hở, mặt lộn trái (Roblox không vẽ mặt sau).

    BL=<thư mục .blend> python3 -I do_model.py <phần> <số phần> <ra.json>     chạy 4 phần song song cho nhanh

ra.json: {tên: {roi: [[khối, hộp thấp, hộp cao, khe tới phần đứng vững, khe tới khối gần nhất]], ho: [...]}}
Bỏ qua được: đá rải quanh đống lửa hay chân vách, ván đóng tường (boards), núi xa và suối là vỏ hở có chủ ý."""
import sys,os,glob,json,collections
sys.path.insert(0, os.environ.get('BPY_DIR', '.'))
import bpy,numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree
from mathutils.bvhtree import BVHTree
from mathutils import Vector
part,NP=int(sys.argv[1]),int(sys.argv[2]); TEP=os.environ['BL']
R={};seen=set();L=[]
for f in sorted(glob.glob(TEP+'/*.blend')):
    with bpy.data.libraries.load(f) as (x,y): y.objects=list(x.objects)
    for o in y.objects:
        if o is None or o.type!='MESH' or o.name.startswith('dat_'): continue
        n=o.name.split('.')[0]
        if n in seen: continue
        seen.add(n); L.append((n,o.data))
def samp(T,s=.12,cap=6000):
    A=np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1)/2
    s=max(s,(A.sum()/cap)**.5); P=[T.reshape(-1,3)]
    for t in T:
        a=max(np.linalg.norm(t[1]-t[0]),np.linalg.norm(t[2]-t[0]),np.linalg.norm(t[2]-t[1])); k=int(min(60,np.ceil(a/s)))
        i,j=np.meshgrid(range(k+1),range(k+1)); m=i+j<=k; u=i[m]/k; v=j[m]/k
        P.append(t[0]+u[:,None]*(t[1]-t[0])+v[:,None]*(t[2]-t[0]))
    return np.concatenate(P)
for ix,(n,me) in enumerate(L):
    if ix%NP!=part: continue
    V=np.array([v.co for v in me.vertices]); me.calc_loop_triangles(); F=np.array([t.vertices for t in me.loop_triangles])
    w=np.unique(np.round(V/1e-3).astype(int),axis=0,return_inverse=True)[1].ravel(); G=w[F]; nw=w.max()+1; W=np.zeros((nw,3)); W[w]=V
    e=np.concatenate([G[:,[0,1]],G[:,[1,2]],G[:,[2,0]]]); k,l=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),(nw,nw)),directed=False)
    comp=[];ho=[]
    for c in sorted(set(l[G[:,0]])):
        g=G[l[G[:,0]]==c]; g=g[(g[:,0]!=g[:,1])&(g[:,1]!=g[:,2])&(g[:,0]!=g[:,2])]
        if len(g)==0: continue
        T=W[g]; vol=np.einsum('ij,ij->i',T[:,0],np.cross(T[:,1],T[:,2])).sum()/6
        d=collections.Counter(); 
        for a,b,c_ in g: d[(a,b)]+=1; d[(b,c_)]+=1; d[(c_,a)]+=1
        bd=[(a,b) for (a,b),q in d.items() if d.get((b,a),0)<q]
        P=samp(T); comp.append((P,BVHTree.FromPolygons([tuple(p) for p in T.reshape(-1,3)],[(3*i,3*i+1,3*i+2) for i in range(len(T))]),P.min(0),P.max(0)))
        if bd or vol<0:
            pb=W[[a for a,b in bd]] if bd else np.zeros((1,3)); ho.append((len(comp)-1,len(bd),round(float(vol),2),[round(float(x),2) for x in pb.min(0)],[round(float(x),2) for x in pb.max(0)]))
    N=len(comp); near=np.full((N,N),9.)
    for i in range(N):
        for j in range(i+1,N):
            g=np.maximum(0,np.maximum(comp[i][2]-comp[j][3],comp[j][2]-comp[i][3])).max()
            if g>.6: near[i,j]=near[j,i]=g; continue
            if comp[i][1].overlap(comp[j][1]): dd=0
            else:
                a,b=(i,j) if len(comp[i][0])<len(comp[j][0]) else (j,i); kd=cKDTree(comp[a][0]).query(comp[b][0])[0]; m=np.argsort(kd)[:80]
                dd=min(comp[a][1].find_nearest(Vector(comp[b][0][q]))[3] for q in m)
                kd=cKDTree(comp[b][0]).query(comp[a][0])[0]; m=np.argsort(kd)[:80]
                dd=min(dd,min(comp[b][1].find_nearest(Vector(comp[a][0][q]))[3] for q in m))
            near[i,j]=near[j,i]=dd
    z0=V[:,2].min(); ok=np.array([c[2][2]<z0+.15 for c in comp])
    while True:
        q=ok|((near<.03)&ok[None,:]).any(1)
        if (q==ok).all(): break
        ok=q
    R[n]=dict(n=N,roi=[(i,comp[i][2].round(2).tolist(),comp[i][3].round(2).tolist(),round(float(near[i][ok].min()),2),round(float(np.min(np.delete(near[i],i))),2)) for i in range(N) if not ok[i]],ho=ho,z0=round(float(z0),2))
json.dump(R, open(sys.argv[3], 'w'))

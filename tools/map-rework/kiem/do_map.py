"""Dò đồ đặt lơ lửng trong map (dưới đáy không có đất, không chạm món nào) và đồ trên sườn dốc hở mép.

    BL=<thư mục .blend> python3 -I do_map.py <phần> <số phần> <ra.json>"""
import sys,os,glob,json,math,collections
sys.path.insert(0, os.environ.get('BPY_DIR', '.'))
import bpy,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','dung','du-lieu','')
part,NP=int(sys.argv[1]),int(sys.argv[2])
S={}
for f in sorted(glob.glob(os.environ['BL']+'/*.blend')):
    with bpy.data.libraries.load(f) as (x,y): y.objects=list(x.objects)
    for o in y.objects:
        if o is None or o.type!='MESH' or o.name.startswith('dat_'): continue
        n=o.name.split('.')[0]
        if n in S: continue
        me=o.data; me.calc_loop_triangles(); V=np.array([v.co for v in me.vertices]); S[n]=(V,np.array([t.vertices for t in me.loop_triangles]))
N=np.load(D+'nen.npz'); gv=[];gt=[];k=0
for q in N.files:
    if q.endswith('|v') and q.startswith('dat'):
        v=N[q]+N[q[:-1]+'o']; t=N[q[:-1]+'t']; gv.append(v); gt.append(t+k); k+=len(v)
gv=np.concatenate(gv); gt=np.concatenate(gt).astype(int)
gv=np.stack([gv[:,0],-gv[:,2],gv[:,1]],1); G=BVHTree.FromPolygons(gv.tolist(),gt.tolist())
d=json.load(open(D+'dung.json'))['phan']
keys=[k for i,k in enumerate(d) if i%NP==part]; ra=[]
def dat(p):
    n,x,z,r,y=p[:5]; s=p[5] if len(p)>5 else 1
    V,T=S[n]; a=math.radians(r); V=V*np.array([s,s,s]) if not isinstance(s,list) else V
    return np.stack([x+V[:,0]*math.cos(a)-V[:,1]*math.sin(a),-z+V[:,0]*math.sin(a)+V[:,1]*math.cos(a),y+V[:,2]],1),T
for K in keys:
    L=d[K]; P=[dat(p) for p in L]; rung=K[0]=='R'
    if rung: B=None
    else: B=[BVHTree.FromPolygons(v.tolist(),t.tolist()) for v,t in P]
    lo=np.array([v.min(0) for v,_ in P]); hi=np.array([v.max(0) for v,_ in P])
    for i,(v,t) in enumerate(P):
        z0=v[:,2].min(); m=v[v[:,2]<z0+.3]; c=np.vstack([m,m.mean(0)[None]])
        h=[]
        for q in c:
            g=G.ray_cast(Vector((q[0],q[1],200)),Vector((0,0,-1)))[0]
            h.append(q[2]-(g[2] if g else -99))
        h=np.array(h)
        if rung or h.min()<.15:
            if h.max()>1.2 and h.min()>-50: ra.append((K,L[i][:5],'vênh',round(float(h.min()),2),round(float(h.max()),2)))
            continue
        # có chạm món nào không
        near=[j for j in range(len(P)) if j!=i and (lo[j]<=hi[i]+.12).all() and (hi[j]>=lo[i]-.12).all()]
        ok=False; best=9
        for j in near:
            if B[i].overlap(B[j]): ok=True; break
            dd=min(min((B[j].find_nearest(Vector(q))[3] for q in v),default=9),min((B[i].find_nearest(Vector(q))[3] for q in P[j][0]),default=9)); best=min(best,dd)
            if dd<.12: ok=True; break
        if not ok: ra.append((K,L[i][:5],'LƠ LỬNG',round(float(h.min()),2),round(float(best),2)))
json.dump(ra, open(sys.argv[3], 'w'))

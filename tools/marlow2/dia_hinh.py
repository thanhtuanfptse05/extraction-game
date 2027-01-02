"""Xuất bản vẽ địa hình đã duyệt cho place 78227367823729. Chạy tại gốc worktree."""
from collections import Counter
import json
import math
from pathlib import Path
import sys

import shapely as sh

OUT = Path("build/marlow2/dh")
OUT.mkdir(parents=True, exist_ok=True)
PLAN = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("../Ban-2D/Ho-Marlow-2-Dia-hinh")
def read(name):
    return json.loads((PLAN/name).read_text(encoding="utf-8-sig"))
def save(name, data):
    (OUT/(name+".json")).write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")

data = read("Dia-hinh.json")
changes = read("kiem-tra/doi.json")
before = read("kiem-tra/play.json")["P"]
after = read("kiem-tra/live.json")["P"]
assert (len(data["hills"]),len(data["roads"]),len(changes)) == (87,10,217)
def static(p):
    return [(i, a) for i,a in enumerate(p["mon"],1) if not p["mau"][a[0]].get("lop")]
def active(p):
    return [a for a in p["mon"] if p["mau"][a[0]].get("lop")]
assert active(before)==active(after) and len(active(after))==922
old=dict(static(before))
for i,k,x,z,yaw,y,t in changes:
    assert old[i+1][:5]==[k,x,z,yaw,y] and k=="rock_c"
    old.pop(i+1)
    if t:
        old[i+1]=t
assert Counter(tuple(a[:5]) for a in old.values()) == Counter(tuple(a[:5]) for _,a in static(after))
assert len(old)==4126 and sum(a[0]=="rock_c" for a in old.values())==131
save("objects",changes)
save("check",[[i,*a[:5]] for i,a in old.items()])
save("markers",[m[:3] for m in active(after)])
save("hills",[[g[k] for k in ("id","x","z","a","b","phi","yaw","h")] for g in data["hills"]])
save("walk",[[r["rong"],r["diem"]] for r in data["roads"]])
# Joint triangulation in world coordinates, so roads never stack at a junction.
r = [sh.LineString(q["diem"]) for q in data["roads"]]
w = [t["rong"]/2 for t in data["roads"]]
spans = []
decks = []
for c in data["spans"]:
    # Top measured at Y=-.01. Exact edges from the two existing 37-stud decks.
    a,b = c["x"]-37,c["x"]+37
    spans.append(sh.box(a,c["z"]-15,b,c["z"]+15))
    for x in [a,b]:
        decks.append(sh.LineString([(x,c["z"]-13),(x,c["z"]+13)]))
cut = sh.union_all(spans)
deck = sh.union_all(decks)
gates = sh.union_all([sh.LineString([q["a"],q["b"]]) for q in data["gates"]])
guards = sh.union_all([sh.Polygon(q["shape"]) for q in data["guards"]])
def clamp(t):
    t=max(0,min(1,t))
    return t*t*(3-2*t)
def expand(q,v):
    return q.buffer(v,quad_segs=3,join_style="mitre",mitre_limit=1.3)
surfaces = [expand(l,v) for l,v in zip(r,w)]
center=sh.union_all(surfaces)
outside=expand(center,data["shoulder"])
asphalt=surfaces[0]
dirt=sh.union_all(surfaces[:2]).difference(asphalt)
rim=outside.difference(center)
elev={}
def vertex(x,z):
    key=(round(x,4),round(z,4))
    if key not in elev:
        p=sh.Point(x,z)
        h=data["raiseY"]*min(clamp(1-p.distance(center)/data["shoulder"]),clamp(p.distance(guards)/2.4),clamp(p.distance(gates)/8))
        v=clamp(p.distance(deck)/8)
        y=h*v+.1*(1-v)
        elev[key]=[key[0],round(y,4),key[1]]
    return elev[key]
# Local constraints limit the drop at nearby foundations, bridge heads and doors.
bands=[expand(guards,2.4),expand(guards,.15)]
for zone in (gates,deck):
    bands.extend([expand(zone,d) for d in (8,4)])
extra=[]
def faces(shape,kind):
    shape=shape.difference(cut)
    groups=[shape]
    for b in bands:
        groups=[sub for g in groups if not g.is_empty for sub in (g.intersection(b),g.difference(b)) if sub.area>.0005]
    ans=[]
    for sub in groups:
        for p in sh.get_parts(sub):
            if p.geom_type!="Polygon" or p.area<.0005:
                continue
            tri=sh.constrained_delaunay_triangles(p.segmentize(19))
            destination=ans
            if abs(tri.area-p.area)>.001:
                for step in [18,16,15,14,12,11,9,8,10000]:
                    tri=sh.constrained_delaunay_triangles(p.segmentize(step))
                    if abs(tri.area-p.area)<.001: break
                destination=extra
            assert abs(tri.area-p.area)<.1, (p.bounds,tri.area,p.area)
            for poly in sh.get_parts(tri):
                if poly.area < .0008:
                    continue
                a,b,c,_=poly.exterior.coords
                destination.append([kind,*vertex(*a),*vertex(*b),*vertex(*c)])
    return ans
road=faces(asphalt,1)+faces(dirt,2)+faces(center.difference(sh.union_all(surfaces[:2])),3)+faces(rim,4)
# Bisect skinny triangles on curved guard boundaries in both incident faces.
def slope_and_edge(face):
    a,b,c=(face[j:j+3] for j in (1,4,7))
    x,h,z=[u-v for u,v in zip(b,a)]
    X,H,Z=[u-v for u,v in zip(c,a)]
    slope=math.degrees(math.atan2(math.hypot(h*Z-H*z,x*H-X*h),abs(x*Z-X*z)))
    return slope,max((math.dist(p,q),tuple(sorted((tuple(p),tuple(q))))) for p,q in [(a,b),(b,c),(c,a)])
for _ in range(2):
    edges=set()
    for t in road:
        slope,(length,e)=slope_and_edge(t)
        if slope>18.4 and length>.12:
            edges.add(e)
    if not edges:
        break
    result=[]
    for t in road:
        vs=[t[j:j+3] for j in (1,4,7)]
        for j in range(3):
            a,b,c=vs[j],vs[(j+1)%3],vs[(j+2)%3]
            e=tuple(sorted((tuple(a),tuple(b))))
            if e in edges:
                v=vertex((a[0]+b[0])/2,(a[2]+b[2])/2)
                result.extend([[t[0],*a,*v,*c],[t[0],*v,*b,*c]])
                break
        else:
            result.append(t)
    road=result
# Project the few residual needle triangles onto a bounded gradient.
# All faces meeting at a vertex receive the same final height.
import numpy as np
lookup={}
def index(x,y,z):
    return lookup.setdefault((x,z),len(lookup))
ids=np.array([[index(*t[j:j+3]) for j in [1,4,7]] for t in road])
xy=np.array(list(lookup))
y=np.array([elev[key][1] for key in lookup])
u=xy[ids[:,1]]-xy[ids[:,0]]
v=xy[ids[:,2]]-xy[ids[:,0]]
area=u[:,0]*v[:,1]-u[:,1]*v[:,0]
G=np.stack([v-u,-v,u],2)/np.where(abs(area)>.000001,area,1)[:,None,None]
for _ in range(300):
    slope=np.linalg.norm(np.einsum("ijk,ik->ij",G,y[ids]),axis=1)
    high=np.where(slope>.33)[0]
    if not len(high):break
    for i in high:
        grad=G[i]@y[ids[i]]
        d=np.linalg.norm(grad)
        if d>.326:
            k=G[i].T@(grad/d)
            y[ids[i]]=np.clip(y[ids[i]]-k*((d-.326)/np.dot(k,k)),0,.4)
for t,idx in zip(road,ids):
    for j,k in zip((2,5,8),idx):
        t[j]=round(float(y[k]),5)
print("steep",sum(slope_and_edge(t)[0]>22 for t in road))
road.sort(key=lambda t:(int(t[1]/160),int(t[3]/160),t[0]))
print('road',len(road),Counter(t[0] for t in road))
assert len(extra)<=395
if extra:
    print("additional faces",len(extra))
    save("roadJunction",extra)
expected=outside.difference(cut).area
total=sum(sh.Polygon([(t[j],t[j+2]) for j in (1,4,7)]).area for t in road+extra)
assert abs(total-expected)<1, (total,expected)
for i in range(0,len(road),395):
    save("road%02d"%(i//395),road[i:i+395])
# Dash centers follow the existing road. Omit markings through ramps, forks and decks.
marks=[]
for d in range(11,int(r[0].length)-4,14):
    a=r[0].interpolate(d-3)
    b=r[0].interpolate(d+3)
    p=r[0].interpolate(d)
    if min(p.distance(u) for u in r[1:])<12 or p.distance(cut)<14 or p.distance(gates)<14 or p.distance(guards)<6:
        continue
    marks.append([round(x,3) for x in [a.x,a.y,b.x,b.y]])
save("marks",marks)
save("meta",{"count":math.ceil(len(road)/395),"faces":len(road)+len(extra),"junction":len(extra),"marks":len(marks)})
print("marks",len(marks),"groups",math.ceil(len(road)/395),"height",min(t[1] for t in elev.values()),max(t[1] for t in elev.values()))


# Hỗ trợ sai số tại ba chỗ tia giữa đường lọt mép ghép trong Studio.
save("seams",[[3193.5,188.3,.4],[1799.811111,442.03333,.3963],[1973.6,-135.2,.4]])

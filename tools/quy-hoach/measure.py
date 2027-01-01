"""Build Y-up GLBs and X/Z footprints from the same world-space triangles."""
from pathlib import Path
import shapely as sh
import numpy as np
import json,gzip,struct
from concurrent.futures import ProcessPoolExecutor
root=Path('build/qh')
raw=root/'raw'
dest=root/'models'
dest.mkdir(exist_ok=True)
def glb(key,v,t,c):
    # Keep split colours, reuse matching vertex indices. Normals are flat per glTF default.
    packed=c.astype('uint32') @ np.array([1,256,65536],dtype='uint32')
    combined=(t.flatten().astype('uint64')<<24) | np.repeat(packed,3)
    code,idx=np.unique(combined,return_inverse=True)
    pos=v[code>>24].astype('<f4')
    colors=(code.astype('<u4')|np.uint32(0xff000000))
    bins=[pos.tobytes(),colors.tobytes(),idx.astype('<u4').tobytes()]
    views=[]; acc=[]; data=b''.join(bins)
    for j,b in enumerate(bins):
        views.append(dict(buffer=0,byteOffset=sum(map(len,bins[:j])),byteLength=len(b),target=34963 if j==2 else 34962))
        a=dict(bufferView=j,componentType=[5126,5121,5125][j],count=len(pos) if j<2 else t.size,type=['VEC3','VEC4','SCALAR'][j])
        if j==0: a.update(min=pos.min(0).tolist(),max=pos.max(0).tolist())
        if j==1: a.update(normalized=True)
        acc.append(a)
    scene=dict(asset=dict(version='2.0',extras=dict(unit='stud')),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(mesh=0,name=key)],meshes=[dict(name=key,primitives=[dict(attributes=dict(POSITION=0,COLOR_0=1),indices=2,material=0)])],materials=[dict(doubleSided=True,pbrMetallicRoughness=dict(metallicFactor=0,roughnessFactor=.9))],buffers=[dict(byteLength=len(data))],bufferViews=views,accessors=acc)
    header=json.dumps(scene,separators=(',',':')).encode()
    header+=b' '*(-len(header)%4)
    glb=struct.pack('<4sIIII',b'glTF',2,len(header)+len(data)+28,len(header),0x4e4f534a)+header+struct.pack('<II',len(data),0x004e4942)+data
    (dest/(key+'.glb.gz')).write_bytes(gzip.compress(glb,compresslevel=4,mtime=0))
def outline(xy):
    xy=xy.astype(float)
    a=xy[:,1]-xy[:,0]; b=xy[:,2]-xy[:,0]
    area=abs(a[:,0]*b[:,1]-a[:,1]*b[:,0])
    order=np.flatnonzero(area>1e-8)
    order=order[np.argsort(-area[order])]
    union=sh.Polygon()
    for i in range(0,len(order),25000):
        pts=xy[order[i:i+25000]]
        if not union.is_empty:
            sh.prepare(union)
            # An interior triangle whose box is covered cannot change the silhouette.
            boxes=sh.box(*pts.min(1).T,*pts.max(1).T)
            pts=pts[~sh.covers(union,boxes)]
        if not len(pts): continue
        union=sh.union_all([union,sh.union_all(sh.polygons(pts),grid_size=.001)],grid_size=.001)
    poly=sh.simplify(union,.012,preserve_topology=True)
    return [[np.round(np.array(r.coords),3).tolist() for r in [p.exterior,*p.interiors] if r==p.exterior or sh.Polygon(r).area>.002] for p in sh.get_parts(poly) if p.geom_type=='Polygon' and p.area>.0001]
def measure(key):
    if key!="infra" and (dest/(key+'.json')).exists() and (dest/(key+'.json')).stat().st_mtime>(raw/(key+'.npz')).stat().st_mtime: return
    src=np.load(raw/(key+'.npz'))
    v,t,c=src['v'],src['t'],src['c']
    if key=='infra':
        children=[np.load(raw/f'infra{i}.npz') for i in range(1,7)]
        v=np.concatenate([x['v'] for x in children])
        t=np.concatenate([x['t']+sum(len(y['v']) for y in children[:i]) for i,x in enumerate(children)])
        c=np.concatenate([x['c'] for x in children])
    lo,hi=v.min(0),v.max(0)
    center=(lo+hi)/2
    v=v[:,[0,2,1]].copy()
    v[:,0]-=center[0];v[:,2]=center[1]-v[:,2]
    glb(key,v,t,c)
    p=outline(v[:,[0,2]][t])
    info=dict(id=key,w=float(hi[0]-lo[0]),d=float(hi[1]-lo[1]),h=float(hi[2]-lo[2]),cx=float(center[0]),cy=float(-center[1]),poly=p,tris=len(t))
    if key=='se_plaza':
        # Disregard the walkable floor and flush compass, keep raised props.
        info['obstacles']=outline(v[:,[0,2]][t[v[t,1].max(axis=1)>.2]])
    (dest/(key+'.json')).write_text(json.dumps(info,separators=(',',':')))
    print(key,len(p),sum(len(r) for q in p for r in q),flush=True)
if __name__=='__main__':
    keys=json.loads((raw/'sources.json').read_text())
    with ProcessPoolExecutor(4) as pool:
        list(pool.map(measure,sorted(set(keys)-{'infra0'},key=lambda k:-keys[k]['triangles'])))


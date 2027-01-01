"""Convert projected triangles into closed illustration paths. No raster inputs."""
from pathlib import Path
import json, os
import shapely as sh
import numpy as np
data = json.loads(Path(os.environ['TEMP'],'gun-slots-c20.json').read_text())
out = {}
for k, parts in data.items():
    vs = np.vstack([v for v,t in parts.values()])
    center = (vs.max(axis=0)+vs.min(axis=0))/2
    scale = .92*512/np.ptp(vs[:,0])
    out[k]={}
    print(k)
    for n,(v,t) in parts.items():
        xy = (np.array(v)-center)*scale+256
        polys = sh.polygons(xy[np.array(t)])
        surface = sh.union_all(polys[sh.area(polys)>.0001],grid_size=.05)
        geom = surface.buffer(.24).buffer(-.24).simplify(.56)
        paths=[]
        for p in sh.get_parts(geom):
            if p.geom_type!='Polygon' or p.area < .8: continue
            for ring in [p.exterior,*p.interiors]:
                if sh.Polygon(ring).area>1:
                    paths.append(np.round(ring.coords[:-1],1).tolist())
        if paths:
            out[k][n]=paths
            print(n,*(round(i) for i in geom.bounds),len(paths))
Path(__file__).with_name('contours.js').write_text('const mesh='+json.dumps(out,separators=(',',':'))+';\n')

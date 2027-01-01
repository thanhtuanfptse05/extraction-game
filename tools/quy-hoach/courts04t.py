"""Extract the three 04M courtyard kits omitted from the planning catalogue."""
import sys
from pathlib import Path
import numpy as np
import measure
def add_courts(cats):
 base=Path('../extraction-game-sanh-can-cu')
 import os
 here=Path.cwd()
 sys.path.insert(0,str((base/'tools/review04n').resolve()))
 os.chdir(base)
 try:
  from importlib.util import spec_from_file_location,module_from_spec
  spec=spec_from_file_location('source04m','tools/review04n/measure.py')
  src=module_from_spec(spec);spec.loader.exec_module(src)
 finally:os.chdir(here)
 for key,name,start,end in [('range_kiosk','Quầy bia & dụng cụ',426,432),('tea_court','Mái nghỉ & radio',432,438),('boot_wash','Trạm rửa giày',438,443)]:
  vs=[];cs=[]
  for i in range(start,end):
   v,t,c=src.mesh(i);rot,offset,_=src.pose(i)
   vs.extend((v@rot.T+offset)[t].reshape(-1,3))
   cs.extend(255*(c[t].mean(1)/65535.)**(1/2.2))
  v=np.asarray(vs);t=np.arange(len(v)).reshape(-1,3)
  center=(v.min(0)+v.max(0))/2
  v[:,[0,2]]-=center[[0,2]]
  measure.glb(key,v,t,np.array(cs).round())
  w,h,d=np.ptp(v,axis=0)
  cats[key]=dict(id=key,name=name,cat='Cụm chính',note='Đo trực tiếp trong căn cứ',source='Can-Cu-04M.glb',cx=0,cy=0,w=w,h=h,d=d,tris=len(t),poly=measure.outline(v[:,[0,2]][t]))
 # Match the 04H hall and the convoy without the retired rectangular staging plane.
 for i,key,label in [(93,'shelter','Hầm 04H & cửa hầm'),(97,'cars04t','Bãi xe 04T')]:
  cache=measure.dest/(key+'.json')
  import json
  if cache.exists() and (measure.dest/(key+'.glb.gz')).exists():
   cats[key]=json.loads(cache.read_text(encoding='utf8'));continue
  v,t,c=src.mesh(i)
  v=v.astype('f')
  color=(np.rint(255*(c[t[:,0]]/65535.)**(1/2.2)) if i==93 else c[t[:,0]]).astype('uint8')
  measure.glb(key,v,t,color)
  w,h,d=np.ptp(v,axis=0)
  cats[key]=dict(id=key,name=label,cat='Cụm chính',note='Gốc đặt giữ theo model trong ExtractionDemo',source='Can-Cu-04M.glb',cx=0,cy=0,w=float(w),d=float(d),h=float(h),poly=measure.outline(v[:,[0,2]][t]),tris=len(t))
  cache.write_text(json.dumps(cats[key]),encoding='utf8')
 # The planner shows the leafy variant. Both variants share the same footprint.
 key='unit_raised_bed'
 v,t,c=src.mesh(144)
 plants=np.load(base/'build/review04u/crop1.npz')
 tri=np.arange(len(plants['v'])).reshape(-1,3)+len(v)
 verts=np.vstack((v,plants['v']))
 faces=np.vstack((t,tri))
 colors=np.vstack((c[t[:,0]],plants['c'][::3]))
 measure.glb(key,verts,faces,colors)
 cats[key].update(h=float(np.ptp(verts[:,1])),tris=len(faces),note='Luống rau xen hoa. Bản 3D dùng hai giống rau cùng kích thước luống.')

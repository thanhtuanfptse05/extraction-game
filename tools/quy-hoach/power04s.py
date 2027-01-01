"""Site the conceptual utility poles on open ground against the actual planner outlines."""
import json
from pathlib import Path
import numpy as np,shapely as sh
from scipy.spatial import cKDTree
d=json.loads(Path('build/qh/04s/check.json').read_text())
p=d['p']
boundary=sh.Polygon(p['boundary']).buffer(-6)
roads=sh.union_all([sh.LineString(i['points']).buffer(i['width']/2+2.5) for i in p['roads']])
obstacles=sh.union_all([sh.Polygon(r).buffer(2.4) for k,rs in d['rings'] for r in rs if len(r)>3]+[sh.Point(0,80).buffer(45),sh.Point(287,287).buffer(41)])
safe=boundary.difference(roads).difference(obstacles)
sh.prepare(safe)
z,x=np.mgrid[5:370,-500:500]
openpts=np.c_[x.ravel(),z.ravel()][sh.contains_xy(safe,x.ravel(),z.ravel())]
tree=cKDTree(openpts)
poles=[];lines=[]
def chain(start,*targets):
 prev=start
 for target in targets:
  _,j=tree.query(target)
  point=openpts[j].tolist()
  if prev is not None:lines.append([prev,len(poles)])
  poles.append(point);prev=len(poles)-1
 return prev
# Feeder from the bunker to the west, then around the outside of the settlement.
chain(None,(-55,31),(-114,38),(-151,48),(-197,6),(-257,6),(-304,48),(-359,56),(-421,72),(-477,73))
chain(6,(-351,112),(-351,164),(-310,200),(-298,238),(-267,256),(-218,274),(-173,277),(-118,283),(-71,286),(-23,301))
chain(10,(-397,174),(-453,174),(-460,219),(-391,253))
chain(2,(-146,107),(-143,162),(-95,191),(-46,188))
chain(12,(-346,255),(-388,266))
chain(13,(-270,298),(-221,312),(-166,321),(-113,334),(-57,333),(-18,344))
# East feeder, street markets and the loading bay.
chain(None,(56,31),(87,53),(137,54),(186,53),(222,53),(273,59),(320,67),(370,60),(414,62),(468,75))
chain(36,(85,125),(122,134),(154,133),(190,128),(217,133),(241,130),(275,134),(310,133),(342,135),(375,137),(402,154),(452,172))
chain(45,(88,213),(133,216),(175,214),(215,216),(246,213),(293,218),(334,224),(383,218),(420,216))
chain(63,(339,277),(373,282))
chain(57,(64,258),(48,289),(50,332),(114,337),(169,354),(222,332),(242,290))
chain(60,(240,249))
chain(18,(16,266))
lines.remove([45,57])
chain(45,(88,164))
lines.append([77,57])
for a,b,pos in [(2,3,(-149,8)),(4,5,(-297,8)),(10,11,(-319,167)),(70,71,(56,348))]:
 lines.remove([a,b])
 lines.append([chain(a,pos),b])
# Route trunks around buildings before falling back to buried sections.
keepout=sh.union_all([sh.Polygon(r).buffer(.65) for k,rs in d['rings'] for r in rs if len(r)>3]+[sh.Point(0,80).buffer(43),sh.Point(287,287).buffer(36)])
sh.prepare(keepout)
initial=np.array(poles)
for sweep in range(3):
 for i in range(len(poles)):
  q=[b if a==i else a for a,b in lines if i in (a,b)]
  if not any(sh.intersects(keepout,sh.LineString([poles[i],poles[j]])) for j in q):continue
  candidates=openpts[tree.query_ball_point(initial[i],23)]
  costs=np.linalg.norm(candidates-initial[i],axis=1)
  for j in q:
   span=np.linalg.norm(candidates-poles[j],axis=1)
   path=sh.linestrings(np.stack((candidates,np.broadcast_to(poles[j],candidates.shape)),axis=1))
   costs+=100*sh.intersects(keepout,path)+np.maximum(0,span-75)*5+np.maximum(0,19-span)*8
  for other in range(len(poles)):
   if i!=other and np.linalg.norm(initial[i]-poles[other])<36:
    costs+=250*(np.linalg.norm(candidates-poles[other],axis=1)<12)
  poles[i]=candidates[costs.argmin()].tolist()
assert len(set(map(tuple,poles)))==len(poles)
buried=[i for i,(a,b) in enumerate(lines) if sh.intersects(keepout,sh.LineString([poles[a],poles[b]]))]
assert not buried, 'Needs review before export'
print('buried',buried,'longest',max(sh.LineString([poles[a],poles[b]]).length for a,b in lines))
Path('tools/quy-hoach/power04s.json').write_text(json.dumps(dict(poles=poles,lines=lines,buried=buried)))

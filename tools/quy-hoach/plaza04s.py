"""04S planning cut of previously approved props, without the old ground, kerbs or road decals."""
from measure import raw,glb,outline
import numpy as np
def prepare(cat):
 src=np.load(raw/'se_plaza.npz')
 v,t,c=src['v'],src['t'],src['c']
 # Fixed component ranges of the signed-off export. Fail closed on a changed kit.
 assert v.shape==(12370,3) and t.shape==(20016,3)
 assert np.isclose(v[0,2],-.32) and np.allclose(v[3072:4336,:2].max(0),10)
 keep=((t>=3072)&(t<9514))|(t>=11554)
 assert not np.any(keep.any(1)!=keep.all(1))
 mask=keep.all(1)
 v=v[:,[0,2,1]].copy()
 v[:,2]*=-1
 # The brass rose stays centered on the intersection. Outer detail uses separate 2D planting symbols.
 t=t[mask];c=c[mask]
 glb('se_plaza',v,t,c)
 poly=outline(v[:,[0,2]][t])
 obstacles=outline(v[:,[0,2]][t[v[t,1].max(axis=1)>.2]])
 w,h,d=np.ptp(v[t].reshape(-1,3),axis=0)
 cat.update(poly=poly,obstacles=obstacles,tris=len(t),w=float(w),d=float(d),h=float(h),zone=80,
  note='Vòng cỏ và đá Ø80 stud. GLB chỉ gồm cụm đồ đã duyệt, bỏ đĩa nền và viền cứng. Cỏ đá và lưới điện là ký hiệu quy hoạch 2D.')


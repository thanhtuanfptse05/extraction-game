"""Các dáng tay cho 3 hoạt ảnh ném, vung (HA1, HA2, HA3) và dáng phản ứng của người trúng. 

  python tools/anim/nem/dang_nem.py [tên dáng...]

Giải bằng giai.py của tools/anim/dung_do, ghi vào dang.json cạnh tệp này; không kèm tên thì giải lại mọi dáng ở đây.
Các dáng lay_lung, vut_xa, vut_theo trong dang.json lấy từ hoạt ảnh dùng đồ tiêu hao."""
import json,os,sys
from concurrent.futures import ProcessPoolExecutor
DAY=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(DAY,'..','dung_do'))
from giai import giai
DANG=os.path.join(DAY,'dang.json')
T={
 'nm_giu':(1,.2,(.42,.42,-1.4),(-.45,.9,-.05),(-.55,.1,-.8),(1.8,-.15,-.55)),
 'nm_chotT':(-1,.0,(-.02,.85,-1.4),None,(.75,.1,-.6),(-1.85,.2,-.45)),
 'nm_giatT':(-1,.0,(-1.35,.75,-1.3),None,(.1,.3,-.95),(-1.9,.0,-.35)),
 'nm_sau':(1,.2,(1.7,1.5,.35),None,(.1,.85,.5),(2.0,.75,.15)),
 'nm_nhamT':(-1,.0,(-1.25,1.0,-1.6),None,(0,.35,-.95),(-1.45,.6,-.8)),
 'nm_tha':(1,.2,(1.3,2.15,-.95),None,(0,.7,-.7),(1.5,1.25,-.45)),
 'nm_thuT':(-1,.0,(-1.6,-.7,.3),None,(0,-1,.1),(-1.75,-.2,.25)),
 'cc_thu':(1,.0,(1.25,.35,-1.25),(-.25,.75,-.6),(-.15,.15,-1),(1.8,-.2,-.2)),
 'cc_gio':(1,.0,(1.65,1.75,-.05),(.15,.35,.93),(0,.95,.2),(1.9,1.0,-.1)),
 'cc_trung':(1,.0,(.55,.75,-1.6),(-.35,.3,-.89),(-.35,-.45,-.8),(1.5,.6,-.8)),
 'cc_qua':(1,.0,(-.3,-.3,-1.3),(-.8,-.45,-.4),(-.5,-.6,-.6),(1.35,.0,-.9)),
 'cc_T':(-1,.0,(-1.05,.35,-1.1),None,(.3,.35,-.9),(-1.75,-.25,-.2)),
 'che_P':(1,.0,(.3,1.35,-1.0),None,(-.75,.65,-.1),(1.7,.75,-.9)),
 'che_T':(-1,.0,(-.3,1.35,-1.0),None,(.75,.65,-.1),(-1.7,.75,-.9)),
}
if __name__=='__main__':
    d=json.load(open(DANG));can=sys.argv[1:] or list(T)
    with ProcessPoolExecutor(4) as p:
        for r in p.map(giai,[(k,*T[k]) for k in can]): d[r[0]]=r[1];print(r)
    json.dump(d,open(DANG,'w'))

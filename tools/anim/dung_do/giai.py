"""Giải tư thế R15 cho 4 hoạt ảnh dùng đồ: từ vị trí tay mong muốn ra góc từng khớp (độ, thứ tự XYZ như CFrame.Angles).

  python tools/anim/dung_do/giai.py [tên dáng...]

Ghi dang.json; không kèm tên thì giải lại mọi dáng. Cần numpy, scipy.
"""
import json, os, numpy as np
from scipy.optimize import minimize
from concurrent.futures import ProcessPoolExecutor
R=np.radians
def rot(a):
    x,y,z=R(a); cx,sx,cy,sy,cz,sz=np.cos(x),np.sin(x),np.cos(y),np.sin(y),np.cos(z),np.sin(z)
    return np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
def chuoi(q,ben,g):
    """q: vai xyz, khuỷu, cổ tay xyz. ben +1 phải, -1 trái. Trả về đầu món (tâm món), hướng tay, hướng lên của món, điểm dọc tay."""
    S=rot(q[:3]); p=np.array([ben*1.,.563,0]); a=p+S@np.array([ben*.5,-.394,0]); k=a+S@np.array([0,-.334,0])
    E=S@rot([q[3],0,0]); c=k+E@np.array([0,-.259,0]); w=k+E@np.array([0,-.76,0]); H=E@rot(q[4:7])
    tay=w+H@np.array([0,-.125,0]); m=w+H@np.array([0,-.275-g,0])
    d=[a+S@np.array([-ben*.5,u,z]) for u in(-.3,0,.3) for z in(-.35,.35)]+[c+E@np.array([-ben*.5*0+x,u,z]) for x in(-.45,.45) for u in(-.45,0,.3) for z in(-.45,.45)]+[tay+H@np.array([x,-.1,z]) for x in(-.4,.4) for z in(-.4,.4)]
    return m,-H[:,1],-H[:,2],np.array(d),k
def gia(q,ben,g,P,U,F,K,wP):
    m,f,u,d,k=chuoi(q,ben,g); c=wP*np.sum((m-P)**2)
    if U is not None: c+=5*(1-u@U)
    if F is not None: c+=2.5*(1-f@F)
    if K is not None: c+=.8*np.sum((k-np.array(K))**2)
    c+=.05*(abs(q[1])/60)**2+.03*(q[2]/60)**2+.25*np.sum((q[4:7]/45)**2)
    c+=np.sum(np.maximum(0,[-q[3],q[3]-135,abs(q[4])-55,abs(q[5])-70,abs(q[6])-35])**2)*.02
    c+=1.5*max(0,(np.degrees(np.arccos(np.clip((np.trace(rot(q[:3]))-1)/2,-1,1)))-85)/40)**2 # vai xoay quá xa thì tay vung kỳ khi chuyển dáng
    for lo,hi in(((-1,-.8,-.5),(1,.8,.5)),((-.6,.8,-.6),(.6,2,.6))):
        s=np.minimum(d-np.array(lo),np.array(hi)-d).min(1); c+=30*np.sum(np.maximum(0,s-.02)**2)
    return c
def giai(a,dau=None):
    ten,ben,g,P,U,F,K=a; n=lambda v:None if v is None else np.array(v,float)/np.linalg.norm(v)
    P=np.array(P,float);U=n(U);F=n(F);rng=np.random.default_rng(3);tot=None
    for i in range(3 if dau else 14):
        q0=np.array(dau or [70,0,0,50,0,0,0.])+rng.normal(size=7)*(np.array([45,35,35,30,10,10,10])*(.08 if dau else 1))
        r=minimize(gia,q0,(ben,g,P,U,F,K,40),method='Powell',options=dict(maxiter=60,xtol=.05,ftol=1e-5))
        if tot is None or r.fun<tot.fun: tot=r
    m,f,u,d,k=chuoi(tot.x,ben,g)
    return ten,[round(float(x),1) for x in tot.x],round(float(np.linalg.norm(m-P)),2),round(float(tot.fun),2)
# tên: bên, khoảng từ bàn tay tới tâm món, vị trí tâm món (tọa độ thân trên), hướng lên của món, hướng tay, khuỷu
VAO_TRAI,PHAI=-1,1
T={
 'ct_giu':(-1,.35,(-.35,-.12,-1.45),(0,1,-.1),(.35,-.1,-1),(-1.75,-.15,-.35)),
 'ct_giu2':(-1,.35,(-.3,-.02,-1.42),(.1,1,-.1),(.4,0,-1),(-1.75,-.1,-.35)),
 'ct_mo':(1,.0,(.3,.42,-1.35),None,(-.6,-.35,-.6),(1.95,.1,-.3)),
 'ct_lay':(1,.0,(.05,.3,-1.4),None,(-.7,-.6,-.4),(1.95,.25,-.45)),
 'ct_ap':(1,.0,(-.5,.55,-.8),None,(-1,.05,.25),(1.6,.45,-.9)),
 'ct_ap2':(1,.0,(-.42,.42,-.95),None,(-1,.0,.25),(1.6,.4,-1.0)),
 'ts_cam':(1,.18,(.22,.0,-1.42),(0,1,0),(-.6,.1,-.7),(1.95,-.2,-.4)),
 'ts_vanP':(1,.18,(.24,-.02,-1.42),(.45,.9,0),(-.6,.0,-.7),(2.0,-.1,-.4)),
 'ts_giuT':(-1,.0,(-.05,.48,-1.45),None,(.7,-.2,-.6),(-1.95,.0,-.4)),
 'ts_vanT':(-1,.0,(-.45,.7,-1.45),None,(.6,.1,-.7),(-2.0,.2,-.4)),
 'ts_ap':(1,.18,(-.05,.42,-1.0),(-.15,.35,-1),(-.9,.3,.1),(1.75,.35,-1.0)),
 'ts_apT':(-1,.0,(-1.45,-.35,-1.0),None,(.2,.3,-1),(-1.7,-.25,.1)),
 'ts_gongP':(1,.18,(1.55,-.1,-1.0),(0,1,.2),(-.2,.5,-1),(1.8,-.1,.15)),
 'ts_gongT':(-1,.0,(-1.55,-.1,-1.0),None,(.2,.5,-1),(-1.8,-.1,.15)),
 'an_dua':(1,.22,(.5,.62,-1.4),(-.25,.9,.35),(-.5,.35,-.7),(1.85,.0,-.6)),
 'an_can':(1,.22,(.05,.86,-.98),(-.1,.62,.78),(-.8,.45,-.1),(1.75,.35,-1.0)),
 'an_trai':(-1,.0,(-1.4,-.55,-.75),None,(.2,-.5,-.8),(-1.65,-.2,.1)),
 'uo_dua':(1,.2,(.4,.75,-1.45),(0,1,.15),(-.5,.35,-.7),(1.85,.05,-.6)),
 'uo_uong':(1,.2,(.03,1.36,-1.0),(0,-.1,1),(-.7,.7,0),(1.75,.7,-1.0)),
 'uo_uong2':(1,.2,(.03,1.62,-.86),(0,-.5,.87),(-.7,.7,0),(1.75,.9,-1.0)),
 'lay_lung':(1,.2,(1.35,-1.0,-.55),(0,.3,-1),(0,-1,-.3),(1.7,-.15,.25)),
 'lay_lungT':(-1,.3,(-1.35,-1.0,-.6),(0,.3,-1),(0,-1,-.3),(-1.7,-.15,.25)),
}
# Bản 3: mọi dáng chính lệch sang phải và cao hơn vai để máy quay sau lưng (lệch phải) nhìn thấy
T['bq_giu']=(1,.0,(.72,1.14,-1.42),None,(-.12,1,-.05),(1.2,.35,-1.0))
def vong(i):
    a=2*np.pi*i/8; return (-1,.16,(.08+.2*np.cos(a),.95+.12*np.sin(a),-1.22-.36*np.sin(a)),None,(.95,.12,-.3-.15*np.sin(a)),(-1.45,.35,-.9-.15*np.sin(a)))
T['bq_0']=vong(0)
T['ts_len']=(1,.18,(1.3,1.45,-1.15),None,(-.15,.95,-.3),(1.7,.45,-.7))
T['ts_ap']=(1,.18,(-.12,.2,-1.13),None,(-1,-.05,-.1),(1.65,.12,-.65))
T['ts_vung']=(1,.18,(2.05,.35,-1.0),None,(.55,.1,-.8),(1.9,.0,-.35))
T['an_dua']=(1,.22,(1.0,.8,-1.35),(-.2,.95,.2),(-.35,.5,-.75),(1.9,.2,-.55))
T['an_can']=(1,.22,(.3,.9,-.98),(-.1,.62,.78),(-.8,.45,-.1),(1.8,.5,-.95))
T['an_giat']=(1,.22,(.8,.62,-1.45),(-.4,.85,.2),(-.5,.3,-.8),(1.9,.1,-.6))
T['vut_vai']=(1,.2,(1.3,1.75,-.2),None,(-.05,.75,.65),(1.5,1.05,-.75))
T['vut_da']=(1,.2,(1.75,1.35,-.1),None,(.05,.9,.4),(1.95,.55,.05))
T['vut_xa']=(1,.2,(1.15,1.05,-1.85),None,(-.1,.05,-1),(1.45,.65,-.8))
T['vut_theo']=(1,.2,(.35,.1,-1.6),None,(-.55,-.45,-.7),(1.45,.25,-.75))
T['uo_bop']=(1,.2,(.85,.95,-1.5),None,(-.3,.7,-.6),(1.7,.2,-.75))
T['uo_dua']=(1,.2,(.95,1.0,-1.4),(0,1,.15),(-.4,.6,-.65),(1.9,.3,-.6))
T['uo_uong']=(1,.2,(.05,1.36,-1.02),(0,-.1,1),(-.7,.7,0),(1.8,.85,-1.0))
T['uo_uong2']=(1,.2,(.05,1.64,-.88),(0,-.5,.87),(-.7,.7,0),(1.8,1.05,-1.0))
NOI=[('bq_%d'%i,'bq_%d'%(i-1),vong(i)) for i in range(1,8)]+[
 ('bq_keo','bq_0',(-1,.16,(-1.2,.75,-1.5),None,(.5,.15,-.85),(-1.85,.1,-.65))),
 ('bq_siet','bq_giu',(1,.0,(.86,1.26,-1.28),None,(-.05,1,.05),(1.35,.4,-.9))),
 ('ts_day','ts_len',(1,.18,(1.25,1.2,-1.5),None,(-.5,.7,-.5),(1.8,.5,-.8))),
 ('ts_ap2','ts_ap',(1,.18,(-.12,.18,-1.06),None,(-1,-.05,-.1),(1.65,.08,-.6)))]
DANG=os.path.join(os.path.dirname(os.path.abspath(__file__)),'dang.json')
if __name__=='__main__':
    import sys; d=json.load(open(DANG)); can=sys.argv[1:] or list(T)
    with ProcessPoolExecutor(4) as p:
        kq=list(p.map(giai,[(k,*T[k]) for k in can])); d.update({r[0]:r[1] for r in kq})
    for r in kq: print(r)
    for k,c,v in NOI: r=giai((k,*v),d[c]); d[k]=r[1]; print(r)
    d['an_trai']=[-6,0,-7,42,0,0,0]; d['ts_trai']=[-10,0,-14,34,0,0,0]
    json.dump(d,open(DANG,'w'))

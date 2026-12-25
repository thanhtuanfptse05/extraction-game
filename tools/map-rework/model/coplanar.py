"""Tim cap mat trung mat phang va chong len nhau giua hai khoi (se nhap nhay khi ve)."""
import sys
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import duong_dan
import bpy, kitlib
from mathutils import Vector
kitlib.load_style(duong_dan.style())
import importlib
B=importlib.import_module(sys.argv[1] if len(sys.argv)>1 else 'models_b1')
for name,group,fn,kw in B.REG:
    m=kitlib.Model(name,group); fn(m)
    F=[]
    for f,pid in zip(m.faces,m.fpart):
        P=[Vector(m.verts[i]) for i in f]; c=sum(P,Vector())/len(P); n=Vector()
        for i in range(len(P)): n+=(P[i]-c).cross(P[(i+1)%len(P)]-c)
        if n.length<1e-9: continue
        n.normalize(); F.append((pid,n,n.dot(c),P,c))
    bad=set()
    for i in range(len(F)):
        for j in range(i+1,len(F)):
            a,b=F[i],F[j]
            if a[0]==b[0] or a[0] in m.dark or b[0] in m.dark: continue
            if a[1].dot(b[1])<0.999 or abs(a[2]-b[2])>0.004: continue
            if a[1].z<-0.99 and a[4].z<0.02: continue
            # chong nhau: tam mat nay nam trong hop bao mat kia (xap xi)
            def inside(c,P):
                mn=[min(p[k] for p in P)-1e-6 for k in range(3)]; mx=[max(p[k] for p in P)+1e-6 for k in range(3)]
                return all(mn[k]<=c[k]<=mx[k] for k in range(3))
            if inside(a[4],b[3]) or inside(b[4],a[3]) or any(inside(p*0.98+a[4]*0.02,b[3]) for p in a[3]) : bad.add((a[0],b[0],tuple(round(x,1) for x in a[1]),round(a[2],2)))
    if bad: print(name,len(bad),sorted(bad)[:6])

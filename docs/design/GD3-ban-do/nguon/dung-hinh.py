# Dựng hình tổng thể MAP08 nhìn từ trên xuống từ lớp lưới 0,5 stud của hồ sơ map. Ảnh vuông 2100 stud.
# python3 dung-hinh.py <lớp lưới của hồ sơ map .png> duong.json src/Shared/Config/Map08.luau map08-tren-xuong.png (cần numpy, scipy, Pillow; khoảng 2 phút)
import json,re,sys,math
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
from scipy import ndimage as nd
from scipy.spatial import Delaunay
GRID,DATA,CFG,OUT=sys.argv[1:5]
rng=np.random.default_rng(8)
P=200; N=4200; MINX,MINZ=1350,-1050
g=np.array(Image.open(GRID).convert('RGB'))[...,0]
g=np.pad(g,((P,P),(0,0)),mode='constant')
k=g&7; walk=(g&8)>0; water=(g&16)>0
water[:P]=water[P+2]; water[-P:]=water[-P-3]
def px(x,z): return ((x-MINX)*2,(z-MINZ)*2)
def disk(r):
    y,x=np.ogrid[-r:r+1,-r:r+1]; return x*x+y*y<=r*r
small=lambda m:m[::4,::4]
def up(m): return np.repeat(np.repeat(m,4,0),4,1)
# vùng trong: đi được cộng vật lọt trong; lỗ to (núi) giữ là núi
w=small(walk|water|(k==5)|(k==4)|(k==6))
ins=nd.binary_closing(np.pad(w,20),disk(5))[20:-20,20:-20]|w
lab,n=nd.label(~ins); sz=nd.sum(~ins,lab,range(n+1)); ins|=(sz<900/4)[lab]
lab,n=nd.label(ins); sz=nd.sum(ins,lab,range(n+1)); ins&=(sz>4000)[lab]
insf=nd.gaussian_filter(up(ins).astype(np.float32),5)>.5
def noise(shape,s):
    a=nd.gaussian_filter(rng.standard_normal(shape),s); return a/a.std()
S=1050
dist=nd.distance_transform_edt(~ins)*2           # stud
H=np.minimum(dist,110)*.95+noise((S,S),16)*13*np.clip(dist/30,0,1)+noise((S,S),6)*6*np.clip(dist/20,0,1)
Hg=noise((S,S),14)*1.3
def lowpoly(h,step,pal,L=(-.55,-.6,.58),amb=.55,jit=.42):
    img=Image.new('RGB',(N,N)); d=ImageDraw.Draw(img)
    n=int(2100/step)+3
    yy,xx=np.mgrid[-1:n-1,-1:n-1].astype(float)
    pts=np.stack([(xx+rng.uniform(-jit,jit,xx.shape))*step,(yy+rng.uniform(-jit,jit,xx.shape))*step],-1).reshape(-1,2)
    ij=np.clip((pts/2).astype(int),0,S-1); z=h[ij[:,1],ij[:,0]]; ds=dist[ij[:,1],ij[:,0]]
    L=np.array(L)/np.linalg.norm(L)
    for t in Delaunay(pts).simplices:
        a,b,c=[np.array([*pts[i],z[i]]) for i in t]
        nn=np.cross(b-a,c-a); nn=nn/(np.linalg.norm(nn)+1e-9); nn=nn if nn[2]>0 else -nn
        s=amb+(1-amb)*max(0,nn@L)/.62
        col=pal(z[t].mean(),ds[t].mean(),nn)*s*rng.uniform(.95,1.05)
        d.polygon([tuple(pts[i]*2) for i in t],fill=tuple(int(max(0,min(255,v))) for v in col))
    return np.array(img).astype(np.float32)
hx=lambda s:np.array([int(s[i:i+2],16) for i in (1,3,5)],float)
def mt(z,ds,n):
    if ds<17: return hx('#8d9aa3') if rng.random()<.75 else hx('#74858f')
    c=[hx('#4f8f78'),hx('#5c9d7c'),hx('#447f74'),hx('#7ba571')][rng.choice(4,p=[.4,.3,.2,.1])]
    if n[2]<.55: c=c*.5+hx('#8996a0')*.5
    return c*(.88+min(z,120)/120*.18)
def gr(z,ds,n): return [hx('#a5c877'),hx('#aecf80'),hx('#9cc070'),hx('#b4d184')][rng.integers(4)]
img=lowpoly(Hg,15,gr,amb=.7); mount=lowpoly(H,17,mt,amb=.7)
def blend(mask,col,soft=0):
    global img
    m=mask.astype(np.float32)
    if soft: m=nd.gaussian_filter(m,soft)
    m=m[...,None]; img=img*(1-m)+(np.asarray(col,dtype=np.float32))*m
def shade(mask,dx,dy,amt,soft=1.5):
    global img
    s=nd.shift(mask.astype(np.float32),(dy,dx),order=0); s=nd.gaussian_filter(s,soft)*(1-mask); img*= (1-amt*s)[...,None]
# mảng đất trống quanh công trình
objs=(k==5)|(k==4)
dn=nd.gaussian_filter(small(objs).astype(np.float32),9); dn=dn/.35+noise((S,S),5)*.07
dirt=nd.zoom(dn,4,order=1)[:N,:N]
blend((dirt>.42)&insf,hx('#c9b183'),2); 
D=json.load(open(DATA))
def line(ps,wd):
    m=Image.new('L',(N,N)); d=ImageDraw.Draw(m); q=[px(*p) for p in ps]
    d.line(q,fill=255,width=wd,joint='curve')
    for p in (q[0],q[-1]): d.ellipse([p[0]-wd/2,p[1]-wd/2,p[0]+wd/2,p[1]+wd/2],fill=255)
    return np.array(m)>0
paved=['north','pass','camp']
for nm,ps in D['roads'].items(): blend(line(ps,38 if nm in ('north','south') else 30),hx('#b59a6c'),1.2)
for nm,ps in D['roads'].items():
    if nm not in paved: blend(line(ps,28 if nm=='south' else 20),hx('#d9bf8c'),.8)
for nm in paved: blend(line(D['roads'][nm],29 if nm=='north' else 23),hx('#6f7a86'),.7)
def dash(ps):
    m=Image.new('L',(N,N)); d=ImageDraw.Draw(m); acc=0
    for a,b in zip(ps,ps[1:]):
        L=math.dist(a,b)
        if acc%20<9: d.line([px(*a),px(*b)],fill=255,width=3)
        acc+=L
    return np.array(m)>0
for nm in paved: blend(dash(D['roads'][nm]),hx('#e8e2c4'),.5)
# nước
wf=nd.gaussian_filter(water.astype(np.float32),4)>.5
insw=insf|wf
wd=nd.distance_transform_edt(wf[::2,::2]); wd=np.repeat(np.repeat(wd,2,0),2,1)
t=np.clip(wd/70,0,1)[...,None]; wc=hx('#74c6dc')*(1-t)+hx('#3f8fc0')*t
nz=nd.zoom(noise((525,525),4),8,order=1)[:N,:N,None]; wc=wc*(1+.018*np.round(nz))
bank=nd.binary_dilation(wf[::2,::2],disk(4)); bank=np.repeat(np.repeat(bank,2,0),2,1)
blend(bank&insf,hx('#dccb98'),1)
# núi
img=np.where(insw[...,None],img,mount)
shade(~insw,7,9,.42,3)
img=np.where(wf[...,None],wc,img)
edge=wf&(wd<3); blend(edge,hx('#c9eef2'),.8)
# cầu
def rect(cx,cz,w,d,turn=0):
    a=math.radians(turn); c,s=math.cos(a),math.sin(a); r=[]
    for u,v in ((-w/2,-d/2),(w/2,-d/2),(w/2,d/2),(-w/2,d/2)): r.append((cx+u*c+v*s,cz-u*s+v*c))
    return r
def poly(ps):
    m=Image.new('L',(N,N)); ImageDraw.Draw(m).polygon([px(*p) for p in ps],fill=255); return np.array(m)>0
for cx,cz,wd_ in ((2527,-551,82),(2509,752,92)):
    m=poly(rect(cx,cz,wd_,20)); shade(m,5,8,.4,2); blend(m,hx('#a99a85'),.5)
    blend(poly(rect(cx,cz,wd_,14.5)),hx('#77818c'),.5)
    for e in (-9.5,9.5): blend(poly(rect(cx,cz+e,wd_,1.6)),hx('#5d5348'),.5)
# đá lớn và cây
rock=(k==2)&insf&~wf
lab,n=nd.label(rock); sz=np.bincount(lab.ravel()); ob=nd.find_objects(lab)
big=(sz>=60); big[0]=False; rk=big[lab]
shade(rk,5,7,.38,2)
rh=nd.zoom(noise((S,S),2.2),4,order=1)[:N,:N]
rc=np.where((rh>.35)[...,None],hx('#b3bcc2'),np.where((rh>-.5)[...,None],hx('#97a3ab'),hx('#7e8c96')))
img=np.where(rk[...,None],rc,img)
# vật nhỏ trong khu
ob5=objs&~wf; lab5,n5=nd.label(ob5)
pal=np.array([[0,0,0]]+[[hx('#8a6f52'),hx('#a5825b'),hx('#5f83a8'),hx('#c98a45'),hx('#7c8894'),hx('#6a8f86')][i] for i in rng.choice(6,n5,p=[.32,.22,.14,.08,.16,.08])])
shade(ob5,4,5,.35,1.5); img=np.where(ob5[...,None],pal[lab5],img)
pier=(k==6); blend(pier,hx('#8b6f4e'),.4)
# cây: mỗi chấm thân cây thành tán
dots=[((s[0].start+s[0].stop)/2,(s[1].start+s[1].stop)/2) for i,s in enumerate(ob,1) if 2<=sz[i]<60]
k3,_=nd.label((k==3)); dots+=[((s[0].start+s[0].stop)/2,(s[1].start+s[1].stop)/2) for s in nd.find_objects(k3)]
print('cay',len(dots),'vat',n5)
def trees(pts,rmin,rmax,cols):
    global img
    im=Image.fromarray(np.clip(img,0,255).astype(np.uint8)); sh=Image.new('L',(N,N)); ds=ImageDraw.Draw(sh); T=[]
    for y,x in pts:
        r=rng.uniform(rmin,rmax); T.append((y,x,r,cols[rng.integers(len(cols))],rng.uniform(0,1)))
        ds.ellipse([x-r+5,y-r+7,x+r+5,y+r+7],fill=105)
    sh=sh.filter(ImageFilter.GaussianBlur(1.5)); im=Image.composite(Image.new('RGB',(N,N),(38,62,60)),im,sh); d=ImageDraw.Draw(im)
    for y,x,r,c,a in sorted(T):
        c=hx(c); pt=lambda q,m:[(x+m*q*math.cos(a*6+i*math.pi/3.5),y+m*q*math.sin(a*6+i*math.pi/3.5)) for i in range(7)]
        d.polygon(pt(r,1),fill=tuple(int(v*.8) for v in c)); q=[(u-r*.16,v-r*.2) for u,v in pt(r,.72)]; d.polygon(q,fill=tuple(int(v) for v in c))
        q=[(u-r*.28,v-r*.34) for u,v in pt(r,.36)]; d.polygon(q,fill=tuple(int(min(255,v*1.16)) for v in c))
    img=np.array(im).astype(np.float32)
G=['#4f9a55','#5aa75b','#46905a','#6bb060','#4f9a55','#e0b04c']
trees(dots,8,14,G)
# rừng trên núi
m2=nd.binary_erosion(~small(insw),disk(9)); cand=[]
for _ in range(9000):
    y,x=rng.integers(0,S,2)
    if m2[y,x] and nd_f[y,x]>-.1 if (nd_f:=globals().get('F')) is not None else m2[y,x]: cand.append((y*4,x*4))
    if '_F' not in globals(): _F=1; F=noise((S,S),22)
trees(cand,8,15,['#3f8a5d','#4b9562','#37795a','#58a066'])
# nhà: mái hai mái
cfg=open(CFG).read(); B=[tuple(map(float,m)) for m in re.findall(r'kind = "building", x = ([\d.-]+), z = ([\d.-]+), w = ([\d.-]+), d = ([\d.-]+), turn = ([\d.-]+)',cfg)]
allm=np.zeros((N,N),bool)
for b in B: allm|=poly(rect(*b))
shade(allm,8,10,.5,2)
R=['#c8604a','#4f86b5','#c8604a','#b98a52','#4f86b5']
for i,(x,z,w_,d_,t) in enumerate(B):
    c=hx('#4f86b5') if w_*d_>900 else hx(R[i%5]); a=math.radians(t); cs,sn=math.cos(a),math.sin(a)
    blend(poly(rect(x,z,w_+2,d_+2,t)),c*.55,.6)
    long=w_>=d_; W=(w_,d_/2) if long else (w_/2,d_)
    for s,f in ((-1,1.12),(1,.86)):
        u,v=(0,s*d_/4) if long else (s*w_/4,0)
        blend(poly(rect(x+u*cs+v*sn,z-u*sn+v*cs,W[0],W[1],t)),np.minimum(255,c*f),.5)
print('nha',len(B))
im=Image.fromarray(np.clip(img,0,255).astype(np.uint8)).resize((2048,2048),Image.LANCZOS)
im.save(OUT)

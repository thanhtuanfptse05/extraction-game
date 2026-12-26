"""Bảng hình cho hạt hiệu ứng: 8 x 4 ô 256 điểm. Hàng 0: 4 cụm khói, 4 cụm lửa. Hàng 1, 2: 16 khung ngọn lửa. Hàng 3: quầng, vệt, chớp.

  python tools/anim/nem/hinh_hat.py

Ghi hat.png, vet.png (vết cháy trên đất), vong.png (vòng sóng) vào assets/export/textures/do-nem/."""
import os, numpy as np
from PIL import Image
RA=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','..','assets','export','textures','do-nem'); os.makedirs(RA,exist_ok=True)
N=256; Y,X=np.mgrid[0:N,0:N]; x=(X+.5)/N*2-1; y=1-(Y+.5)/N*2
B=np.zeros((4*N,8*N,4),np.float32); dat=lambda i,a:B.__setitem__((slice(i//8*N,i//8*N+N),slice(i%8*N,i%8*N+N)),a)
mem=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
def cum(k):
    """cụm cầu: trả về độ phủ và pháp tuyến"""
    r=np.random.default_rng(40+k); C=[(0,0,.56)]
    for i in range(9): a=i/9*2*np.pi+r.uniform(-.25,.25); d=r.uniform(.40,.52); C.append((np.cos(a)*d,np.sin(a)*d*.92,r.uniform(.25,.37)))
    for i in range(5): C.append((*r.uniform(-.32,.32,2),r.uniform(.24,.34)))
    H=np.full((N,N),-1.);n=np.zeros((N,N,3));phu=np.zeros((N,N))
    for i,(cx,cy,q) in enumerate(C):
        dx,dy=(x-cx)/q,(y-cy)/q; s=1-dx*dx-dy*dy; z=np.sqrt(np.clip(s,0,1)); h=z*q+(0 if i<10 else .16); m=(s>0)&(h>H); H[m]=h[m]; n[m]=np.stack([dx,dy,z],-1)[m]; phu=np.maximum(phu,mem(0,.16,s))
    return phu,n,H
def cum_mem(k):
    """cụm khói mềm: các cầu hòa vào nhau, mép tan dần để không trông như đá"""
    r=np.random.default_rng(40+k); C=[(0,0,.60,0)]
    for i in range(9): a=i/9*2*np.pi+r.uniform(-.25,.25); d=r.uniform(.34,.46); C.append((np.cos(a)*d,np.sin(a)*d*.92,r.uniform(.28,.42),0))
    for i in range(4): C.append((*r.uniform(-.30,.30,2),r.uniform(.28,.38),.10))
    W=np.zeros((N,N));n=np.zeros((N,N,3));phu=np.zeros((N,N))
    for cx,cy,q,cong in C:
        dx,dy=(x-cx)/q,(y-cy)/q; s=1-dx*dx-dy*dy; z=np.sqrt(np.clip(s,0,1)); w=np.exp(np.clip((z*q+cong)*13,0,14))*(s>0); W+=w; n+=np.stack([dx,dy,z],-1)*w[...,None]; phu=1-(1-phu)*(1-mem(0,.62,s))
    n/=np.maximum(W,1e-6)[...,None]; return phu,n*.5+np.stack([x,y,np.sqrt(np.clip(1-x*x-y*y,0,1))],-1)*.5
def bac(v,ds):
    """bậc màu mềm: ds = [(ngưỡng, giá trị)]"""
    o=np.full(v.shape+np.shape(ds[0][1]),ds[0][1],np.float32)
    for a,b in ds[1:]: t=mem(a-.05,a+.05,v); t=t[...,None] if np.ndim(b) else t; o=o+(np.array(b)-o)*t
    return o
for k in range(4):
    p,n=cum_mem(k); s=n@(np.array([-.42,.78,.46])); v=.80+.20*mem(-.45,.75,s); dat(k,np.dstack([v,v,v,p]))
    p,n,H=cum(k+4); v=n[...,2]*.75+np.clip(1-np.hypot(x,y+.1),0,1)*.55+n[...,1]*-.12
    c=bac(v,[(0,(.86,.25,.07)),(.42,(.97,.46,.10)),(.72,(1.,.72,.20)),(.98,(1.,.93,.62))]); dat(4+k,np.dstack([c,p]))
def nhieu(u,v,pu,pv,seed):
    g=np.random.default_rng(seed).random((pv,pu)); iu,iv=np.floor(u).astype(int),np.floor(v).astype(int); f,h=u-iu,v-iv; f=f*f*(3-2*f);h=h*h*(3-2*h)
    G=lambda a,b:g[b%pv,a%pu]; return (G(iu,iv)*(1-f)+G(iu+1,iv)*f)*(1-h)+(G(iu,iv+1)*(1-f)+G(iu+1,iv+1)*f)*h
cao=(y+1)/2
for k in range(16):
    t=k/16; a=nhieu(x*1.6+9,cao*3-t*4,32,4,1)-.5; b=nhieu(x*3.4+9,cao*6-t*8,32,8,2)-.5; X2=x+a*1.0*cao**.8+b*.34*cao
    w=.74*np.clip(1-cao*1.02,0,1)**.62*mem(-.12,.14,cao+.02); v=1-np.abs(X2)/np.maximum(w,1e-3)+b*.55*cao
    v=v-np.clip(cao-.62,0,1)*(.9+1.2*a); al=mem(.0,.10,v)*mem(0,.05,cao)
    c=bac(v+(1-cao)*.12,[(0,(.90,.28,.08)),(.26,(.98,.50,.11)),(.5,(1.,.74,.22)),(.78,(1.,.94,.66))]); dat(8+k,np.dstack([c,al]))
r=np.hypot(x,y); g=np.clip(1-r,0,1); dat(24,np.dstack([np.ones((N,N,3)),g**2.2]))
w=.34*np.clip(1-np.abs(y),0,1)**.8*(1+.5*y); dat(25,np.dstack([np.ones((N,N,3)),mem(0,.5,1-np.abs(x)/np.maximum(w,1e-3))]))
a=np.arctan2(y,x); q=np.random.default_rng(5); tia=np.zeros((N,N))
for i in range(13): c=i/13*2*np.pi+q.uniform(-.14,.14); L=q.uniform(.62,.98); d=np.abs((a-c+np.pi)%(2*np.pi)-np.pi); tia=np.maximum(tia,1-r/L-d*1.35*(r/L)**.3*1.2)
v=np.maximum(tia,1-r/.46); dat(26,np.dstack([bac(v,[(0,(1.,.66,.16)),(.16,(1.,.86,.36)),(.34,(1.,.98,.86))]),mem(0,.05,v)]))
B8=(np.clip(B,0,1)*255).astype(np.uint8); im=Image.fromarray(B8,'RGBA'); im.save(os.path.join(RA,'hat.png'))
# hình nằm trên đất: vết cháy, vòng sóng
M=512; Y,X=np.mgrid[0:M,0:M]; x=(X+.5)/M*2-1; y=1-(Y+.5)/M*2; r=np.hypot(x,y); a=np.arctan2(y,x); U=(a/(2*np.pi)+.5)
e=.60+.20*(nhieu(U*14,r*0,14,1,3)-.5)*2*.8+.13*(nhieu(U*37,r*0,37,1,4)-.5)*2; v=1-r/e; al=mem(0,.42,v)*(.78+.22*nhieu(x*9+9,y*9+9,32,32,6))
c=np.dstack([.13+.10*(1-mem(.1,.6,v)),.115+.08*(1-mem(.1,.6,v)),.10+.06*(1-mem(.1,.6,v)),al]); Image.fromarray((np.clip(c,0,1)*255).astype(np.uint8),'RGBA').save(os.path.join(RA,'vet.png'))
al=mem(.80,.955,r)*(1-mem(.965,.995,r)); Image.fromarray((np.dstack([np.ones((M,M,3)),al])*255).astype(np.uint8),'RGBA').save(os.path.join(RA,'vong.png'))

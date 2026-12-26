"""Mô phỏng lần 2. Tình huống: đang chạy nhanh thì gặp địch, dừng chạy và bắn. Mỗi khẩu tự chọn cách nhanh hơn: bắn không ngắm (vừa đi vừa bắn) hay nâng ngắm.
Tay người bắn sai số trung bình 1,1 độ; mục tiêu 100 máu, giáp cấp 4, đạn cấp 4, đứng tại chỗ. Chưa thử trong Roblox."""
import numpy as np,sys
from sung import *
DB=95.;DM=42.
def fall(s,d): return 1 if d<=s['f0'] else s['fm'] if d>=s['f1'] else 1-(1-s['fm'])*(d-s['f0'])/(s['f1']-s['f0'])
def mot(s,d,ngam,giap=True,tay=1.1,N=1200,seed=1,bu=.6,het=15,san=False,kinh=None):
    rng=np.random.default_rng(seed);iv=60/s['rpm'];w=LOT_BANG
    kinh=1 if not ngam else kinh if kinh else (4 if s['nhom']==B and d>=25 else 1.25 if d<75 or s['nhom'] in(L,T,S_) else 3)
    tay=tay*kinh**-.75;t=0 if san else (s['tre']+(s['ads'] if ngam else 0))/1000;t+=s['quay']
    hp=np.full(N,100.);A={'b':np.full(N,DB if giap else 0.),'h':np.full(N,DM if giap else 0.)}
    ex=rng.normal(0,tay,N);ey=rng.normal(0,tay,N);cx=np.zeros(N);cy=np.zeros(N);bl=0.;out=np.full(N,np.nan);tong=np.zeros(N)
    b=s['dmg']*fall(s,d);m=0;rho=math.exp(-iv/.35);base=s['ngam'] if ngam else s['hong']+s['di'];mul=.4 if ngam else 1
    while t<het:
        if m==s['mag']: t+=.9+s['nap']*s['mag'] if s['tung_vien'] else s['nap'];m=0;bl=0;cx[:]=0;cy[:]=0
        r=math.radians(base+bl*mul)
        u=rng.random(N)**.5*r;th=rng.random(N)*2*np.pi;gx,gy=u*np.cos(th),u*np.sin(th)
        for p in range(s['pel']):
            px=py=0
            if s['chum']: u=rng.random(N)**.5*math.radians(s['chum']);th=rng.random(N)*2*np.pi;px,py=u*np.cos(th)*s.get('cng',1),u*np.sin(th)*s.get('cd',1)
            x=(np.radians(ex+cx)+gx+px)*d;y=(np.radians(ey+cy)+gy+py)*d
            for hit,k,q in(((abs(x)<.6)&(y>1)&(y<=2.2),'h',1.5),((abs(x)<1.4)&(y>-3)&(y<=1),'b',1.)):
                on=hit&(A[k]>0);g=np.where(hit,b*q*np.where(on,w,1),0);hp-=g;tong+=g;A[k]-=np.where(on,b*MON[3],0)
        dead=(hp<=1e-6)&np.isnan(out);out[dead]=t
        if not san and dead.any() and not np.isnan(out).any(): break
        m+=1;bl=max(0,min(s['no_max'],bl+s['no'])-s['thu']*iv*.35)
        cy+=s['gd']*(1-bu);cx+=rng.normal(0,s['gn'],N)*(1-bu)*1.5
        dec=max(0,1-s['hoi']*iv/3);cy*=dec;cx*=dec
        e=math.sqrt(1-rho**2)*tay;ex=rho*ex+rng.normal(0,e,N);ey=rho*ey+rng.normal(0,e,N);t+=iv
    return tong if san else np.where(np.isnan(out),99,out)
def tot(s,d,**k):
    a=mot(s,d,False,**k)
    if s['ads'] is None: return a,'không ngắm'
    b=mot(s,d,True,**k);return (a,'không ngắm') if np.median(a)<=np.median(b) else (b,'ngắm')
def thang(a,b): b=np.random.default_rng(2).permutation(b);return (a<b).mean()+.5*((a==b)&(a<99)).mean()   # cả hai không hạ được thì không ai thắng
DS=[8,15,25,40,60,90,140,220]
if __name__=='__main__':
    print('Lý thuyết không giáp: phát, giây | DPS | điểm S T K T O C')
    for s in S:
        n=math.ceil(100/(s['dmg']*s['pel'])-1e-9);print(f"{s['ten']:18}{n:2d} {(n-1)*60/s['rpm']:.2f} {s['dps']:4.0f} |",' '.join(f"{f(s):3.0f}" for _,f in DIEM))
    X={s['ten']:[tot(s,d,seed=i+7) for i,d in enumerate(DS)] for s in S}
    print('\nGiây hạ trung vị (đang chạy thì gặp, giáp 4 đạn 4); * = nên bắn không ngắm',DS)
    for s in S: print(f"{s['ten']:18}",' '.join(f"{np.median(a):6.2f}{'*' if c!='ngắm' else ' '}" for a,c in X[s['ten']]))
    print('\nThắng trung bình so với mọi khẩu nhóm khác, theo nhóm')
    for g in(L,T,S_,R,B,M):
        A=[s for s in S if s['nhom']==g and s['ma']!='m134'];O=[s for s in S if s['nhom']!=g and s['ma']!='m134']
        print(f"{g:14}",' '.join(f"{100*np.mean([thang(X[a['ten']][i][0],X[o['ten']][i][0]) for a in A for o in O]):4.0f}%" for i in range(len(DS))))
    print('\nThắng so với khẩu rẻ nhất nhóm')
    for s in S:
        if s['gia']=='Rẻ': r=s['ten']
        print(f"{s['ten']:18}",' '.join(f"{100*thang(X[s['ten']][i][0],X[r][i][0]):4.0f}%" for i in range(len(DS))))
    print('\nHỏa lực 20 giây ở 50 stud, đã ngắm sẵn, tính cả thay đạn (tổng sát thương trúng)')
    for s in S: print(f"{s['ten']:18}{np.mean(mot(s,50,s['ads'] is not None,san=True,het=20,giap=False,N=600)):6.0f}")
    print('\nLuật một phát (chỉ bắn tỉa trúng đầu không mũ hoặc mũ kém đạn): sát thương đầu không mũ / mũ ngang cấp, gần và xa; shotgun sát mặt trúng đầu hết')
    for s in S:
        if s['nhom'] in(B,S_): k=s['dmg']*s['pel']*1.5;print(f"{s['ten']:18}{k:6.1f} {k*LOT_BANG:6.1f} | xa {k*s['fm']:6.1f}")

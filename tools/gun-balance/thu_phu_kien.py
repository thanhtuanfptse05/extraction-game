"""Kiểm phụ kiện bằng mô phỏng: từng món so với súng gốc, rồi mọi cách lắp để xem nhóm súng còn đúng vai không. python3 thu_phu_kien.py
Kính phóng to làm tay ngắm vững hơn nhưng phóng to cả cú giật, nên ghìm kém đi theo độ phóng (giả định của mô phỏng)."""
import numpy as np,itertools
from multiprocessing import Pool
import mo_phong as MP
from phu_kien import *
def gio(q,d,N=700,seed=3):
    k=max(1.,q.get('kinh_gan',1.) if d<45 else q.get('kinh',1.))
    a=MP.mot(q,d,False,N=N,seed=seed)
    if q['ads'] is None: return a
    b=MP.mot(q,d,True,N=N,seed=seed,kinh=k*1.1,bu=max(.2,.6-.08*(k-1)))
    if d<45 and k>=2: b=b+.05*k            # kính phóng to ở gần thì khó tìm mục tiêu
    return a if np.median(a)<=np.median(b) else b
def tb(a): return float(np.mean(np.minimum(a,15)))
DS=[15,40,90,160,220]
def mot_khau(ma):
    s=S2[ma];g=[tb(gio(s,d)) for d in DS];o=[f"\n## {s['ten']} "+' '.join(f'{x:.2f}' for x in g)];loi=[];mc=mon_cua(ma)
    for cho,ms in mc.items():
        for x in ms:
            q=lap(s,[x]);t=[tb(gio(q,d))-y for d,y in zip(DS,g)]
            loi_=[k for k,v in x[1].items() if v and k!='kg' and (v<0)==(k not in('f0','v','toc'))];hai=[k for k,v in x[1].items() if v and k!='kg' and k not in loi_]
            if x[2]: (loi_ if x[2]>s['mag'] else hai).append('mag')
            co='' if (loi_ or x[3]) and hai else '  <<< một chiều'
            if co: loi.append((s['ten'],x[0]))
            o.append(f"  {cho:9}{x[0]:26}"+' '.join(f'{v:+6.2f}' for v in t)+f" điểm {[round(f(q))-round(f(s)) for _,f in DIEM]}{co}")
    ks=[x for x in mc.get('Kính',[]) if x[0] in('Chấm đỏ ống ngắn','Chấm đỏ hộp','Lăng kính 4x','Ống dài','Hai nấc phóng','Ống ngắn')]
    best=[(tb(gio(s,d,N=250)),'gốc') for d in DS];hong=99;mx=0
    for t in itertools.product([None]+ks,*[[None]+mc[c] for c in('Đầu nòng','Nòng','Báng','Băng đạn') if c in mc]):
        t=[x for x in t if x];q=lap(s,t);hong=min(hong,q['hong']+q['di']);mx=max(mx,q['dmg']*q['pel']*1.5)
        for i,d in enumerate(DS):
            v=tb(gio(q,d,N=250))
            if v<best[i][0]-1e-9: best[i]=(v,' + '.join(x[0] for x in t))
    return ma,o,loi,best,hong
if __name__=='__main__':
    with Pool(4) as p: X=p.map(mot_khau,sorted(S2,key=lambda m:-np.prod([len(v)+1 for v in mon_cua(m).values()])),chunksize=1)
    X={x[0]:x for x in X}
    print('TỪNG MÓN: giây hạ trung bình thay đổi (âm là nhanh hơn) ở',DS)
    for ma in S2: print('\n'.join(X[ma][1]))
    print('\nMón một chiều:',sum((X[m][2] for m in S2),[]))
    print('\nLắp tốt nhất ở từng khoảng cách',DS)
    for ma in S2: print(f"{S2[ma]['ten']:18}",' | '.join(f"{v:5.2f} {n}" for v,n in X[ma][3]),f"| tản không ngắm nhỏ nhất {X[ma][4]:.1f}")
    print('\nNhanh nhất mỗi nhóm khi lắp tốt nhất',DS)
    for g in(L,T,S_,R,B,M): print(f"{g:14}",' '.join(f"{min(X[s['ma']][3][i][0] for s in S if s['nhom']==g and s['ma']!='m134'):6.2f}" for i in range(len(DS))))

"""Phụ kiện lần 2 theo khung (số khởi đầu TẠM, Tuán chưa duyệt riêng). Món đổi thẳng số thật, điểm tự tính lại.
gd giật dọc, gn giật ngang, no nở tâm, di lệch khi đi, ngam lệch khi ngắm, f0 tầm, v tốc độ đạn, on tiếng súng, chum chùm bi, cng và cd chùm bi theo chiều ngang và chiều dọc, nap thay đạn: phần trăm (-20 = bớt 20%).
ads nâng ngắm: mili giây; rut rút súng: giây; toc tốc độ đi: điểm phần trăm; kg: kg."""
from sung import *
PT=('gd','gn','no','di','ngam','f0','v','on','chum','cng','cd','nap'); CONG=('ads','rut','toc','kg')
def m(ten,**k): return dict(ten=ten,**k)
KINH={'nho':m('Chấm đỏ nhỏ',phong='1,25',ngam=-6,ads=8,kg=.05),'hop':m('Chấm đỏ hộp',phong='1,25',ngam=-8,ads=12,kg=.1),'phan_xa':m('Phản xạ hở',phong='1,25',ngam=-10,ads=16,kg=.15),
 'holo':m('Toàn ảnh',phong='1,25',ngam=-12,ads=20,kg=.3),'ong_do':m('Chấm đỏ ống ngắn',phong='1,5',ngam=-15,ads=26,kg=.2),'lang_tru':m('Lăng trụ ngắn',phong='2',ngam=-18,ads=38,kg=.3),
 'ong_ngan':m('Ống ngắn',phong='3',ngam=-22,ads=52,kg=.4),'pso':m('PSO',phong='4',ngam=-24,ads=64,kg=.6),'lk4':m('Lăng kính 4x',phong='4',ngam=-26,ads=70,kg=.5),
 'hai_nac':m('Hai nấc phóng',phong='1,25 và 4',ngam=-20,ads=82,kg=.7),'ong_dai':m('Ống dài',phong='6',ngam=-30,ads=105,kg=.7)}
DAU={'giam_thanh':m('Giảm thanh',on=-65,f0=8,v=5,ads=35,rut=.08,kg=.4),'chup_lua':m('Chụp lửa',no=-25,ads=10,kg=.1),'ham_giat':m('Hãm giật',gd=-22,gn=-10,on=15,ads=14,kg=.15),
 'bu_giat':m('Bù giật',gn=-25,gd=-8,on=8,ads=8,kg=.1),'siet':m('Ống siết chùm',chum=-20,ads=15,kg=.1),'mo_vit':m('Mỏ vịt',cng=35,cd=-35,ads=10,kg=.1),'rang_cua':m('Răng cưa',gd=-15,f0=-8,kg=.1),
 'noi':m('Nòng nối dài (SPAS-12)',f0=15,chum=-10,ads=22,rut=.05,kg=.3),'duc_lo':m('Ống đục lỗ (M134)',gd=-15,gn=-15,on=8,kg=.4),'xe_khe':m('Ống xẻ khe (M134)',on=-10,f0=-5,kg=.3)}
CO=m('Nòng dài thêm một cỡ',f0=15,v=10,gd=-6,ads=22,rut=.05,kg=.35)
BANG={'chuan':m('Báng theo súng'),'dac':m('Báng đặc, cố định',gd=-8,no=-6,ads=10,toc=-1,kg=.3),'rut':m('Báng rút',no=-8,di=-8,ads=8,kg=.1),'nhua':m('Báng nhựa nhẹ',ads=-6,toc=1,gd=5,kg=-.3),
 'nhe':m('Báng khung, ống nhẹ',ads=-14,toc=1.5,gd=10,kg=-.3),'gap':m('Báng gập',ads=-16,rut=-.06,gd=12,no=6,kg=-.4),'khong':m('Không báng, tay cầm ngắn',ads=-35,rut=-.12,toc=3,gd=35,no=20,di=20,kg=-.8),
 'ma':m('Báng có yên áp má',no=-14,ngam=-6,ads=14,kg=.2),'dem':m('Đế, đệm dày',gd=-12,ads=10,kg=.1),'luc':m('Báng gập cho súng lục',gd=-28,no=-20,ads=45,rut=.12,kg=.4)}
BD={'chuan':m('Băng theo súng'),'ngan':m('Băng ngắn',ads=-12,nap=-15,kg=-.1),'roi':m('Băng rời nhỏ',ads=-30,nap=-40,toc=2,kg=-1.5),'ong':m('Ống đạn nối dài',ads=15,toc=-1,kg=.3),'dai':m('Băng dài',ads=10,nap=10,kg=.2),'trong':m('Băng trống, hộp lớn',ads=35,nap=35,toc=-2,kg=.8),'doi':m('Hai băng kẹp đôi',ads=20,nap=-25,kg=.4)}
K10=['nho','hop','phan_xa','holo','ong_do','lang_tru','ong_ngan','lk4','hai_nac','ong_dai'];CHUNG=['giam_thanh','chup_lua','ham_giat'];K5=['phan_xa','nho','hop','ong_do','holo']
# nong: danh sách (tên, số cỡ so với nòng gốc); bang: khẩu nào cũng bắt đầu bằng báng gốc; bd: (kiểu, số viên), đầu tiên là gốc
LAP={
'glock_17':dict(kinh=['nho','hop','ong_do'],dau=['bu_giat','giam_thanh'],bang=['chuan',('luc','Báng gập súng lục')],bd=[('chuan',17),('dai',33),('trong',50)]),
'colt_python':dict(kinh=['nho','hop','ong_ngan'],dau=['ham_giat'],nong=[('Ngắn',0),('Vừa',.6),('Dài',1.2)],bd=[('chuan',6)]),
'desert_eagle':dict(kinh=['nho','hop'],dau=['ham_giat','giam_thanh'],nong=[('Thường',0),('Dài',1)],bd=[('chuan',7),('dai',10)]),
'uzi':dict(kinh=K10,dau=CHUNG,nong=[('Ngắn',0),('Dài',1)],bang=['gap',('dac','Gỗ'),('rut','Rút'),('khong','Không báng')],bd=[('chuan',20),('dai',25),('dai',32)]),
'mp5':dict(kinh=['holo','ong_do','ong_ngan','ong_dai','lk4'],dau=CHUNG,bang=['rut',('dac','Cố định'),('gap','Gập'),('khong','Nắp đuôi')],bd=[('chuan',30),('ngan',20),('doi',30),('trong',60)]),
'p90':dict(kinh=K10,dau=CHUNG,nong=[('Ngắn',0),('Dài',1)],bang=['chuan',('dem','Đế dày')],bd=[('chuan',50)]),
'vector':dict(kinh=K10,dau=CHUNG,bang=['gap',('rut','Rút'),('dac','Cố định')],bd=[('chuan',33),('ngan',17),('trong',50)]),
'hai_nong':dict(kinh=K5,dau=['siet','ham_giat'],nong=[('Dài',0),('Ngắn',-1)],bang=['dac',('nhua','Nhựa'),('khong','Tay cầm ngắn')],bd=[('chuan',2)]),
'remington_870':dict(kinh=K5,dau=['giam_thanh','ham_giat','rang_cua'],bang=['dac',('nhua','Nhựa'),('gap','Gập'),('khong','Tay cầm ngắn')],bd=[('chuan',5),('ong',7)]),
'spas_12':dict(kinh=K10,dau=['noi','mo_vit','rang_cua']+CHUNG,bang=['gap',('dac','Cố định')],bd=[('chuan',8)]),
'ak_47':dict(kinh=['nho','hop','phan_xa','holo','ong_do','lang_tru','ong_ngan','lk4','pso'],dau=['bu_giat']+CHUNG,bang=['dac',('gap','Gập'),('rut','Rút')],bd=[('chuan',30),('trong',60)]),
'm4a1':dict(kinh=K10,dau=CHUNG,bang=['rut',('nhe','Khung'),('gap','Ngắn')],bd=[('chuan',30),('trong',60)]),
'aug':dict(kinh=[k for k in K10 if k!='nho'],dau=CHUNG,nong=[('Chuẩn',0),('Dài',1),('Vừa',-.5),('Ngắn',-1)],bang=['chuan',('dem','Đệm lưới'),('ma','Yên áp má')],bd=[('chuan',30),('dai',42)]),
'scar_l':dict(kinh=K10,dau=CHUNG,bang=['gap',('dac','Ủng'),('rut','Rút'),('nhe','Hai thanh')],bd=[('chuan',30),('trong',60)]),
'kar98k':dict(kinh=K10,dau=CHUNG,bang=['dac',('nhua','Nhựa')],bd=[('chuan',5),('dai',10)]),
'svd':dict(kinh=K10+['pso'],dau=CHUNG,bang=['dac',('nhua','Nhựa'),('gap','Gập')],bd=[('chuan',10),('dai',20)]),
'awm':dict(kinh=K10,dau=CHUNG,bang=['dac',('gap','Nhôm gập')],bd=[('chuan',5),('dai',10)]),
'rpk':dict(kinh=K10+['pso'],dau=CHUNG,bang=['dac',('nhua','Nhựa'),('gap','Gập')],bd=[('chuan',40),('trong',75)]),
'm249':dict(kinh=K10,dau=CHUNG,bang=['dac',('rut','Rút'),('nhe','Ống nhẹ')],bd=[('chuan',100),('ngan',75),('roi',30)]),
'm134':dict(kinh=['phan_xa','ong_do'],dau=['duc_lo','xe_khe'],nong=[('Vừa',0),('Dài',1),('Ngắn',-1)],bd=[('chuan',200),('trong',400)]),
}
def tru(a,b): return {k:round(a.get(k,0)-b.get(k,0),3) for k in PT+CONG if a.get(k,0)!=b.get(k,0)}
def mon_cua(ma):
    """Mọi món lắp được: chỗ -> [(tên hiện, thay đổi, số viên, độ phóng)]. Món đầu của nòng, báng, băng là đồ gốc, không đổi gì."""
    L=LAP[ma];o={}
    o['Kính']=[(KINH[k]['ten'],tru(KINH[k],{}),None,KINH[k]['phong']) for k in L['kinh']]
    o['Đầu nòng']=[(DAU[k]['ten'],tru(DAU[k],{}),None,None) for k in L['dau']]
    if 'nong' in L: o['Nòng']=[('Nòng '+t.lower(),{k:round(CO[k]*c,3) for k in PT+CONG if k in CO},None,None) for t,c in L['nong'][1:]]
    if 'bang' in L:
        g=BANG[L['bang'][0]];o['Báng']=[(t,tru(BANG[k],g),None,None) for k,t in L['bang'][1:]]
    if len(L['bd'])>1: o['Băng đạn']=[(f"{BD[k]['ten']}, {v} viên",tru(BD[k],{}),v,None) for k,v in L['bd'][1:]]
    return o
S2={s['ma']:s for s in S}
def lap(s,ds):
    """ds: các (tên, thay đổi, viên, phóng). Trả về súng mới; số của các chỗ khác nhau nhân dồn."""
    q=dict(s);q['cng']=q['cd']=1
    for _,d,v,ph in ds:
        for k in PT:
            if k=='ngam' and k in d and q['ads'] is None: q['hong']*=1+d[k]/100;continue
            if k in d and q.get(k):
                h=1+d[k]/100;q[k]*=h
                if k=='f0': q['f1']*=h;q['xa']*=h
                if k in('gd','gn') and q[k+'_tp']: q[k+'_tp']*=h
                if k=='no': q['no_max']*=h
                if k=='di': q['chay']*=h
        if q['ads'] is not None: q['ads']=max(100,q['ads']+d.get('ads',0))
        else: q['tre']+=d.get('ads',0)     # M134 không ngắm: phần chậm tính vào trễ bắn sau khi chạy
        q['rut']=max(.2,q['rut']+d.get('rut',0));q['di_']=min(1,q['di_']+d.get('toc',0)/100);q['kg']+=d.get('kg',0)
        if v: q['mag']=v
        if ph: q['kinh']=float(ph.split(' ')[-1].replace(',','.'));q['kinh_gan']=float(ph.split(' ')[0].replace(',','.'))
    q['v_di']=12*q['di_'];q['v_chay']=20*q['di_'];q['v_ngam']=.6*q['v_di'];return q

"""Xuất bộ số ra docs/design/GD4/sung/ cho code và cho người đọc.
python3 tools/gun-balance/xuat.py          ghi lại ba tệp
python3 tools/gun-balance/xuat.py --kiem   chỉ so, lệch thì báo và thoát mã 1"""
import json,os,sys
from phu_kien import *
RA=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','docs','design','GD4','sung')
NHOM={L:'pistol',T:'smg',S_:'shotgun',R:'rifle',B:'sniper',M:'mg'}
CHO={'Kính':'sight','Đầu nòng':'muzzle','Nòng':'barrel','Báng':'stock','Băng đạn':'magazine'}
# tên trong phu_kien.py -> tệp model dùng chung ở assets/models/sung/chung/ (nhánh dựng súng)
MODEL=dict(nho='cham_do_nho',hop='cham_do_hop',phan_xa='phan_xa',holo='holo',ong_do='cham_do_ong',lang_tru='lang_tru',ong_ngan='ong_ngan',lk4='lang_kinh',hai_nac='hai_nac',ong_dai='ong_dai',
 chup_lua='chup_lua',ham_giat='ham_giat')
GT={L:'giam_thanh_luc',T:'giam_thanh_lien'}
# khóa trong phu_kien.py -> trường của GunDef mà món đó đổi
# di nhân vào phần lệch thêm khi di chuyển (spread.walk và spread.sprint trừ spread.stand), không nhân vào spread.stand
PT_TRUONG=dict(gd=['recoilPitch','recoilPitchSemi'],gn=['recoilYaw','recoilYawSemi'],no=['bloomPerShot','bloomMax'],di=['spread.walk - spread.stand','spread.sprint - spread.stand'],ngam=['spread.aim'],f0=['falloff.start','falloff.stop','range'],
 v=['bulletSpeed'],on=['noise'],chum=['pelletSpread'],cng=['pelletSpreadX'],cd=['pelletSpreadY'],nap=['reloadTime'])
CONG_TRUONG=dict(ads=('aimTime',.001),rut=('drawTime',1),toc=('moveMul',.01),kg=('weight',1))
def lam(x,n=4):
    x=round(float(x),n);return int(x) if x==int(x) else x
def che_do(s):
    if s['ma']=='hai_nong': return ['semi','both']
    if s['ma']=='spas_12': return ['semi','pump']
    k={'Liên thanh':'auto','loạt 3':'burst','loạt 2':'burst','từng phát':'semi','Từng phát':'semi','Bơm tay':'semi','Lên đạn tay':'semi'}
    return [k[x] for x in s['modes'].split(', ') if x in k]
def sung(s):
    """Một khẩu (đã lắp hay chưa) theo tên trường của GunDef."""
    g=dict(id='wpn_'+s['ma'],name=s['ten'],group=NHOM[s['nhom']],ammoType=NHOM[s['nhom']],priceBand=s['gia'],damage=s['dmg'],pellets=s['pel'],rpm=s['rpm'],magazine=s['mag'],
     reloadTime=s['nap'],reloadPerShell=s['tung_vien'],bulletSpeed=s['v'],falloff=dict(start=s['f0'],stop=s['f1'],minMul=s['fm']),range=s['xa'],
     recoilPitch=s['gd'],recoilYaw=s['gn'],recoilPitchSemi=s['gd_tp'],recoilYawSemi=s['gn_tp'],recoilRecover=s['hoi'],
     spread=dict(stand=s['hong'],walk=s['hong']+s['di'],sprint=s['hong']+s['chay'],aim=s['ngam']),bloomPerShot=s['no'],bloomMax=s['no_max'],bloomRecover=s['thu'],
     aimTime=None if s['ads'] is None else s['ads']/1000,sprintFireDelay=s['tre']/1000,moveMul=s['di_'],drawTime=s['rut'],holsterTime=s['cat'],spinUpTime=s['quay'] or None,
     noise=s['on'],weight=s['kg'],pelletSpread=s['chum'] or None,fireModes=che_do(s),burstCount=3 if 'loạt 3' in s['modes'] else 2 if 'loạt 2' in s['modes'] else None)
    if s.get('cng',1)!=1 or s.get('cd',1)!=1: g['pelletSpreadX'],g['pelletSpreadY']=s['chum']*s['cng'],s['chum']*s['cd']
    def don(v):
        if isinstance(v,dict): return {k:don(x) for k,x in v.items() if x is not None}
        return lam(v) if isinstance(v,(int,float)) and not isinstance(v,bool) else v
    g=don(g);g['scores']=dict(zip(('damage','range','control','handling','stability','accuracy'),(round(f(s)) for _,f in DIEM)))
    return g
def mon(s):
    """Mọi món lắp được của một khẩu, số là phần đổi so với đồ gốc đang có trên súng."""
    o=[]
    for cho,ms in mon_cua(s['ma']).items():
        khoa={'Kính':LAP[s['ma']]['kinh'],'Đầu nòng':LAP[s['ma']]['dau']}.get(cho)
        for i,(ten,d,vien,phong) in enumerate(ms):
            k=khoa[i] if khoa else None
            x=dict(slot=CHO[cho],name=ten,percent={a:lam(d[a]) for a in PT if d.get(a)},add={CONG_TRUONG[a][0]:lam(d[a]*CONG_TRUONG[a][1]) for a in CONG if d.get(a)})
            if k: x['key']=k
            if k=='giam_thanh': x['model']=GT.get(s['nhom'],'giam_thanh_truong')
            elif k in MODEL: x['model']=MODEL[k]
            if vien: x['magazine']=vien
            if phong: x['zoom']=[float(p.replace(',','.')) for p in phong.split(' và ')]
            o.append(x)
    return o
THU=[('glock_17',['Giảm thanh','Báng gập súng lục']),('m4a1',['Giảm thanh']),('m4a1',['Lăng kính 4x','Hãm giật','Băng trống, hộp lớn, 60 viên']),('ak_47',['Chấm đỏ hộp','Gập']),
 ('aug',['Nòng ngắn','Yên áp má']),('spas_12',['Mỏ vịt','Cố định']),('spas_12',['Nòng nối dài (SPAS-12)']),('awm',['Ống dài','Nhôm gập','Băng dài, 10 viên']),('m249',['Băng rời nhỏ, 30 viên','Ống nhẹ']),('m134',['Chấm đỏ ống ngắn','Ống đục lỗ (M134)'])]
def thu():
    o=[]
    for ma,ts in THU:
        co={x[0]:x for ms in mon_cua(ma).values() for x in ms};s=lap(S2[ma],[co[t] for t in ts])
        o.append(dict(gun='wpn_'+ma,attachments=ts,result=sung(s)))
    return o
def so(x): return '' if x is None else str(x).replace('.',',')
def bang():
    d=['# Bảng số 20 khẩu và phụ kiện','','Tệp sinh bằng `python3 tools/gun-balance/xuat.py`, không sửa tay. Số thật để code đọc nằm ở `so-sung.json`; tên cột dưới đây là tên trường trong tệp đó. Góc tính bằng độ (bán kính nón), khoảng cách bằng stud, thời gian bằng giây.','']
    cot=[('Sát thương và nhịp bắn',['damage','pellets','rpm','magazine','reloadTime','bulletSpeed','falloff.start','falloff.stop','falloff.minMul','range','noise','fireModes']),
     ('Giật và nở tâm',['recoilPitch','recoilYaw','recoilPitchSemi','recoilYawSemi','recoilRecover','bloomPerShot','bloomMax','bloomRecover']),
     ('Độ lệch',['spread.stand','spread.walk','spread.sprint','spread.aim','pelletSpread']),
     ('Thao tác',['aimTime','sprintFireDelay','moveMul','drawTime','holsterTime','spinUpTime','weight']),
     ('Điểm 0 đến 100 trên thẻ súng',['scores.damage','scores.range','scores.control','scores.handling','scores.stability','scores.accuracy'])]
    G=[sung(s) for s in S]
    def lay(g,k):
        for p in k.split('.'): g=g.get(p) if isinstance(g,dict) else None
        return ', '.join(g) if isinstance(g,list) else so(g)
    for ten,ks in cot:
        d+=[f'## {ten}','','| Khẩu | '+' | '.join(k.replace('falloff.','').replace('scores.','').replace('spread.','') for k in ks)+' |','| --- |'+' --- |'*len(ks)]
        d+=['| '+g['name']+(' (mỗi viên)' if g['reloadPerShell'] and 'reloadTime' in ks else '')+' | '+' | '.join(lay(g,k) for k in ks)+' |' for g in G]+['']
    d+=['## Phụ kiện của từng khẩu','','Phần đổi so với đồ gốc đang có trên súng. Dấu phần trăm nhân vào số của khẩu, còn lại cộng thẳng.','']
    NHAN=dict(gd='giật dọc',gn='giật ngang',no='nở tâm',di='lệch khi di chuyển',ngam='lệch khi ngắm',f0='tầm bắn',v='tốc độ đạn',on='tiếng súng',chum='chùm bi',cng='chùm bi ngang',cd='chùm bi dọc',nap='thay đạn')
    NA=dict(aimTime='nâng ngắm (giây)',drawTime='rút súng (giây)',moveMul='tốc độ đi',weight='nặng (kg)')
    for s in S:
        d+=[f"### {s['ten']}",'','| Chỗ | Món | Đổi |','| --- | --- | --- |']
        for x in mon(s):
            t=[f"{NHAN[k]} {v:+g}%" for k,v in x['percent'].items()]+[f"{NA[k]} {v:+g}" for k,v in x['add'].items()]
            if 'magazine' in x: t.insert(0,f"{x['magazine']} viên")
            if 'zoom' in x: t.insert(0,'phóng '+' và '.join(f'{z:g}' for z in x['zoom']))
            d.append(f"| {({v:k for k,v in CHO.items()})[x['slot']]} | {x['name']} | {'; '.join(t).replace('.',',')} |")
        d.append('')
    return '\n'.join(d)
def tep():
    j=lambda x: json.dumps(x,ensure_ascii=False,indent='\t')+'\n'
    return {'so-sung.json':j(dict(version=2,note='Sinh bằng tools/gun-balance/xuat.py. Số TẠM. percent: phần trăm nhân vào các trường ghi ở percentFields; add: cộng thẳng.',percentFields=PT_TRUONG,guns=[dict(sung(s),attachments=mon(s)) for s in S])),
     'mau-kiem-lap.json':j(dict(note='Súng sau khi lắp phụ kiện, dùng làm test cho GunStats. Sinh bằng tools/gun-balance/xuat.py.',cases=thu())),'bang-so.md':bang()}
if __name__=='__main__':
    lech=[]
    for t,n in tep().items():
        p=os.path.join(RA,t)
        if '--kiem' in sys.argv:
            if not os.path.exists(p) or open(p,encoding='utf8').read()!=n: lech.append(t)
        else: open(p,'w',encoding='utf8',newline='\n').write(n)
    if lech: sys.exit('Lệch với bộ số trong tools/gun-balance: '+', '.join(lech)+'. Chạy lại xuat.py.')
    print('Khớp.' if '--kiem' in sys.argv else 'Đã ghi '+', '.join(tep()))

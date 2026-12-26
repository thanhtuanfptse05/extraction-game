"""Ghi bảng ghép súng cho game đọc, từ tools/models/sung/roblox/*.json và assets/export/sung/tai_len.json.
  python tools/models/sung/ghi_sung.py
Sinh: src/Shared/Models/GunParts/<khẩu>.luau (bộ phận, khe, chỗ lắp, điểm), src/Shared/Models/GunSights.luau (góc ngắm từng kính),
src/Shared/Models/GunIds.luau (mã asset). Chỉ cần numpy. Chạy lại sau mỗi lần xuất hay tải lên."""
import json,glob,os,struct,math,re,numpy as np
G=os.path.dirname(os.path.abspath(__file__));R=os.path.join(G,'../../..');J=G+'/roblox/';RA=R+'/src/Shared/Models/'
DAU='--!strict\n-- {}\n-- SINH BỞI tools/models/sung/ghi_sung.py, không sửa tay.\n'
IRON=1.3                                                                   # mắt cách thước ngắm (đơn vị model), TẠM
def luau(v,t=0):
    if v is None: return 'nil'
    if isinstance(v,bool): return 'true' if v else 'false'
    if isinstance(v,(int,float)): return f'{v:.5g}' if isinstance(v,float) else str(v)
    if isinstance(v,str): return json.dumps(v,ensure_ascii=False)
    if isinstance(v,(list,tuple)): return '{ '+', '.join(luau(x) for x in v)+' }' if v else '{}'
    k=lambda a: a if re.fullmatch(r'[A-Za-z_]\w*',a) else f'[{json.dumps(a,ensure_ascii=False)}]'
    if not v: return '{}'
    if t==0: return '{ '+', '.join(f'{k(a)} = {luau(b)}' for a,b in v.items() if b is not None)+' }'
    n='\t'*(3-t);return '{\n'+''.join(f'{n}\t{k(a)} = {luau(b,t-1)},\n' for a,b in v.items() if b is not None)+n+'}'
def glb(f):
    """Tam giác của từng lưới trong tệp .glb (hệ súng, đơn vị model)."""
    b=open(f,'rb').read();assert b[:4]==b'glTF',f'{f}: tệp LFS chưa tải';n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);bn=b[28+n:];o={}
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];t={5126:'f4',5123:'u2',5125:'u4'}[a['componentType']];c={'SCALAR':1,'VEC2':2,'VEC3':3}[a['type']]
        return np.frombuffer(bn,t,a['count']*c,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
    for nd in j['nodes']:
        if 'mesh' in nd: o[nd['name']]=np.concatenate([(acc(p['attributes']['POSITION'])+np.array(nd.get('translation',[0,0,0])))[acc(p['indices']).ravel()] for p in j['meshes'][nd['mesh']]['primitives']])
    return o
def che(b,KN,L):
    """Bộ phận phía trước lọt vào lòng kính khi ngắm: góc ngắm ẩn đi. Chỉ tính phần nằm hẳn trước kính, giữ thân súng."""
    o={}
    for sl in('kinh','hong'):
        for op in b['cho'].get(sl,{}).get('mon',[]):
            for k in(op,op+'_xa'):
                if k not in KN or f'{sl}_{op}' not in b['dat']: continue
                at=np.array(b['dat'][f'{sl}_{op}']);m=KN[k];e=at[:3]+at[3:].reshape(3,3)@np.array(m['mat']);tg=math.tan(math.radians(m['fov']/2))*m['cao'];w=[]
                for n,T in L.items():
                    if n.startswith(('kinh_','hong_')): continue
                    c=b['luoi'][n].get('cua',n);C=T
                    if c in b['dat']: a=np.array(b['dat'][c]);C=T@a[3:].reshape(3,3).T+a[:3]
                    if C[:,2].max()>at[2]-.3: continue
                    z=e[2]-C[:,2];q=np.hypot(C[:,0]-e[0],C[:,1]-e[1])/np.maximum(z,1e-6)
                    if q[z>.05].min(initial=9)<tg*.7: w.append(b['luoi'][n].get('ten',n))
                if w: o[k]=sorted(set(w))
    return o
def luoi(L):
    ra={}
    for k,l in L.items(): ra[k]=dict(size=l['co'],center=l['tam_'],owner=l.get('cua'),name=l.get('ten'),copy=l.get('chep'),glass=True if l.get('kinh') else None)
    return ra
def main():
    KN=json.load(open(J+'kinh_ngam.json'));os.makedirs(RA+'GunParts',exist_ok=True);ds=[]
    for f in sorted(glob.glob(J+'*.json')):
        b=json.load(open(f));ma=b['ma']
        if ma=='kinh_ngam': continue
        if ma=='chung':
            ra=dict(id=ma,meshes=luoi(b['luoi']));ten='Kính và đầu nòng dùng chung cho mọi khẩu.'
        else:
            ds.append(ma);c={}
            for s,v in b['cho'].items(): c[s]=dict(options=v['mon'],default=v['macDinh'],optional=True if v['trong'] else None,shared=v.get('chung'),scale=v.get('tiLe'))
            hien={k:dict(all=True if h['goc'] else None,when=h['theo']) for k,h in b['hien'].items()}
            I=[0,0,0,1,0,0,0,1,0,0,0,1]
            ra=dict(id=ma,meshes=luoi(b['luoi']),always=[t for t in b['than'] if t not in b['hien']],shown=hien,slots=c,order=list(c),at={k:v for k,v in b['dat'].items() if v!=I},
                points={k:v[:3] for k,v in b['diem'].items()},loadout=b['lapDau'],block=che(b,KN['kinh'],glb(f'{R}/assets/export/sung/{ma}.glb')));ten=f'Bộ phận của {ma}: hệ trục Roblox (nòng -Z, trên +Y), đơn vị model (nhân scale của GunClips ra stud).'
        open(f'{RA}GunParts/{ma}.luau','w').write(DAU.format(ten)+'return '+luau(ra,2)+'\n')
    si={k:dict(fov=v['fov'],zoom=v['phong'],eye=v['mat'],lens=v['cao'],reticle=v['tam']) for k,v in KN['kinh'].items()}
    open(RA+'GunSights.luau','w').write(DAU.format('Góc ngắm qua từng kính (số TẠM): mắt so với chỗ lắp kính, góc nhìn, bề ngang lòng kính so với chiều cao màn, kiểu tâm.')+'return '+luau(dict(meshes=luoi(KN['luoi']),sights=si),2)+'\n')
    p=R+'/assets/export/sung/tai_len.json';so=json.load(open(p)) if os.path.exists(p) else {}
    ids={k[:-4]:int(v['assetId']) for k,v in sorted(so.items()) if v.get('assetId')}
    open(RA+'GunIds.luau','w').write(DAU.format('Mã asset Roblox của model súng (sổ: assets/export/sung/tai_len.json).')+'return {\n'+''.join(f'\t{k} = {v},\n' for k,v in ids.items())+'} :: { [string]: number }\n')
    print(len(ds),'khẩu,',len(ids),'mã asset')
if __name__=='__main__': main()

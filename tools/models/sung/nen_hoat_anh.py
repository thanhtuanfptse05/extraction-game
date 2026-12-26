"""Nén hoạt ảnh của một khẩu thành module Luau (src/Shared/Models/GunClips/<khẩu>.luau).
  python nen_hoat_anh.py <khẩu> <tên trong bộ hoạt ảnh> <độ phóng> <clip.pkl> <tt.pkl>
Đầu vào: W = ma trận thế giới từng khung của thân người và súng (HumanoidRootPart ở (0,3,0)), x = bộ phận động của súng.
Đầu ra: mỗi đoạn có các rãnh khóa hình đã lược (nội suy lại lệch dưới DUNG_SAI), gói nhị phân little-endian rồi base64:
  rãnh P: [khung u16][x y z i16 /2048 stud][qx qy qz i16 /32767, qw >= 0] ; rãnh Q: [khung][q] ; rãnh V: [khung][x y z /32767].
Thân người lưu theo khớp, súng theo vai phải của thân trên, hai bàn tay theo súng: máy chơi tự giải lại tay cho mọi vóc người."""
import sys,os,json,pickle,base64,struct,numpy as np
from scipy.spatial.transform import Rotation as R,Slerp
CO=set()                                                                # tên mọi mảnh có trong model của khẩu đang ghi
FPS=30;VAI=np.array((1,.563,0));CHAN=('RightUpperLeg','LeftUpperLeg','RightLowerLeg','LeftLowerLeg','RightFoot','LeftFoot')
CHA=dict(RightUpperLeg='LowerTorso',LeftUpperLeg='LowerTorso',RightLowerLeg='RightUpperLeg',LeftLowerLeg='LeftUpperLeg',RightFoot='RightLowerLeg',LeftFoot='LeftLowerLeg')
X=np.array([[0,-1.,0,0],[0,0,1,0],[-1,0,0,0],[0,0,0,1]]);XI=X.T           # hệ súng (nòng +X, trên +Z) -> hệ Roblox (nòng -Z, trên +Y)
inv=np.linalg.inv
def tach(M):
    M=np.asarray(M,float);s=np.cbrt(np.abs(np.linalg.det(M[:,:3,:3])))[:,None,None];q=R.from_matrix(M[:,:3,:3]/s).as_quat();q[q[:,3]<0]*=-1;return M[:,:3,3],q
def luoc(n,p,q,tp,tq):
    """Các khung cần giữ: chia đôi ở chỗ lệch nhất tới khi mọi khung nằm trong dung sai."""
    giu={0,n-1};cho=[(0,n-1)]
    while cho:
        a,b=cho.pop()
        if b-a<2: continue
        i=np.arange(a+1,b);t=(i-a)/(b-a);e=np.zeros(len(i))
        if p is not None: e=np.maximum(e,np.linalg.norm(p[a]+(p[b]-p[a])*t[:,None]-p[i],axis=1)/tp)
        if q is not None: e=np.maximum(e,(Slerp([0,1],R.from_quat(q[[a,b]]))(t).inv()*R.from_quat(q[i])).magnitude()/tq)
        k=int(e.argmax())
        if e[k]>1: giu.add(a+1+k);cho+=[(a,a+1+k),(a+1+k,b)]
    g=sorted(giu)
    if len(g)==2 and (p is None or np.linalg.norm(p[0]-p[-1])<tp) and (q is None or (R.from_quat(q[0]).inv()*R.from_quat(q[-1])).magnitude()<tq): g=[0]
    return g
i16=lambda v,k: struct.pack('<3h',*np.clip(np.round(np.asarray(v)*k),-32767,32767).astype(int))
class Goi:
    def __init__(s): s.b=bytearray()
    def ranh(s,ten,kieu,p=None,q=None,f0=0,tp=.008,tq=.007):
        n=len(p if p is not None else q);g=luoc(n,p,q,tp,tq);o=len(s.b)
        for f in g: s.b+=struct.pack('<H',f+f0)+(i16(p[f],2048 if kieu=='P' else 32767) if p is not None else b'')+(i16(q[f][:3],32767) if q is not None else b'')
        return f'{{ "{ten}", "{kieu}", {o}, {len(g)} }}'
def than(G,W,chan=True):
    A={k:np.array([w[k] for w in W]) for k in W[0]};H=np.eye(4);H[:3,3]=(0,3,0);L=inv(H)@A['LowerTorso'];U=inv(H)@A['UpperTorso'];S=inv(A['UpperTorso'])@A['sung'];r=[]
    p,q=tach(L);r.append(G.ranh('LT','P',p-np.array((0,-.8-.2*0,0))+np.array((0,0,0)),q));_,q=tach(U);r.append(G.ranh('UT','Q',q=q));_,q=tach(inv(A['UpperTorso'])@A['Head']);r.append(G.ranh('HD','Q',q=q))
    p,q=tach(S);r.append(G.ranh('GN','P',p-VAI,q,tp=.006,tq=.005))
    for c,n,d in(('R','Right',1),('L','Left',-1)):
        p,q=tach(inv(A['sung'])@A[n+'Hand']);r.append(G.ranh('H'+c,'P',p,q,tp=.012,tq=.012))
        vai=(A['UpperTorso']@np.array((d,.563,0,1)))[:,:3];co=(A[n+'Hand']@np.array((0,.125,0,1)))[:,:3]
        u=co-vai;u/=np.linalg.norm(u,axis=1)[:,None];v=-A[n+'UpperArm'][:,:3,1];v-=(v*u).sum(1)[:,None]*u;l=np.linalg.norm(v,axis=1)[:,None];v=np.where(l>.02,v/np.maximum(l,1e-6),np.array((d*.5,-.8,.3)))
        v=np.einsum('nji,nj->ni',A['UpperTorso'][:,:3,:3],v);v/=np.linalg.norm(v,axis=1)[:,None]
        g=np.einsum('nji,njk->nik',A[n+'UpperArm'][:,:3,:3],A[n+'LowerArm'][:,:3,:3]);g=np.arctan2(g[:,2,1],g[:,1,1]);v=v*(.6+.4*np.clip(g,-1,1))[:,None]   # độ dài: dưới .6 là khuỷu duỗi quá thẳng
        r.append(G.ranh('E'+c,'V',v,tp=.02))
    if chan:
        for k in CHAN: _,q=tach(inv(A[CHA[k]])@A[k]);r.append(G.ranh({'Upper':'1','Lower':'2','Foot':'3'}[k.replace('Right','').replace('Left','').replace('Leg','')]+k[0],'Q',q=q,tq=.012))
    return r
def doan(f):
    """Các khoảng khung liên tiếp."""
    o=[];
    for i in f:
        if o and i==o[-1][1]+1: o[-1][1]=i
        else: o.append([i,i])
    return o
def dong_co(G,x,s,bo_tru):
    """Bộ phận động, bộ phận ẩn và vật rời (băng cũ, viên đạn trên tay) của một đoạn."""
    n=len(x);r=[];an=[];vat=[]
    for t in sorted({k for f in x for k in f.get('mon',{})}&CO):   # tên không có trong model là điểm tay bám lúc dựng (dây đạn, viên trên tay)
        M=np.array([X@f.get('mon',{}).get(t,np.eye(4))@XI for f in x]);p,q=tach(M);g=G.ranh(t,'P',p,q,tp=.006/s,tq=.008)
        if not(np.abs(p).max()<1e-4 and np.abs(q[:,:3]).max()<1e-4): r.append(g)
    for t in sorted({k for f in x for k in f.get('an_mon',())}): an.append(f'{{ "{t}", '+', '.join(f'{a}, {b}' for a,b in doan([i for i,f in enumerate(x) if t in f.get('an_mon',())]))+' }')
    H=inv(np.array([[1,0,0,0],[0,1,0,3],[0,0,1,0],[0,0,0,1.]]));mo=[]                 # các vật đang theo dõi: [khóa, khung đầu, danh sách ma trận]
    for i,f in enumerate(x):
        dung=set()
        for t,M in f.get('roi',()):
            if isinstance(t,dict) and (t.get('lua') or bo_tru): continue
            k=t if isinstance(t,str) else tuple(sorted((a,b) for a,b in t.items()));M=np.asarray(M,float);u=[(np.linalg.norm(m[2][-1][:3,3]-M[:3,3]),j) for j,m in enumerate(mo) if m[0]==k and j not in dung and m[1]+len(m[2])==i]
            if u and min(u)[0]<1.6: j=min(u)[1];mo[j][2].append(M);dung.add(j)
            else: mo.append([k,i,[M]]);dung.add(len(mo)-1)
    for k,f0,M in mo:
        M=H@np.array(M);ph=float(np.cbrt(abs(np.linalg.det(M[0,:3,:3]))))
        if isinstance(k,str): M=M@XI;ten=f'"{k}"'
        else: d=dict(k);ten=f'{{ r = {d["r"]*ph:.4g}, l = {d["l"]*ph:.4g}, color = 0x{d.get("mau",0xb8903c):06X}, metal = {"false" if d.get("nhua") else "true"} }}'
        p,q=tach(M);vat.append(f'{{ {ten}, {f0}, {f0+len(M)-1}, {G.ranh("","P",p,q,f0,tp=.012,tq=.02)[6:-2]} }}')
    return r,an,vat
def viet(khau,ma,phong,C,T,ra):
    L=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),f'roblox/{khau}.json')))['luoi'];CO.clear();CO.update(l.get('ten',k) for k,l in L.items())
    G=Goi();D=[];s=.345*phong
    def them(ten,W,x=None,vong=0,di=None,moc=None,ban=None,bo_tru=False,chan=True):
        r=than(G,W,chan);d=[f'n = {len(W)}'];
        if vong: d.append('loop = true')
        if di: d.append(f'speed = {di}')
        if moc:
            m=sorted(moc.items());b=[round(t*FPS) for t,v in m if v=='Fire'];
            if ban is None and b: ban=b
            m=[(t,v) for t,v in m if v!='Fire']
            if m: d.append('marks = { '+', '.join(f'{{ {t*FPS:.4g}, "{v}" }}' for t,v in m)+' }')
        if ban: d.append('shots = { '+', '.join(map(str,ban))+' }')
        d.append('body = { '+', '.join(r)+' }')
        if x:
            r,an,vat=dong_co(G,x,s,bo_tru)
            if r: d.append('parts = { '+', '.join(r)+' }')
            if an: d.append('hidden = { '+', '.join(an)+' }')
            if vat: d.append('props = { '+', '.join(vat)+' }')
        d+=[f'{k} = {{}}' for k in('marks','shots','parts','hidden','props') if not any(y.startswith(k+' =') for y in d)]
        D.append(f'\t\t{ten} = {{ '+', '.join(d)+' },')
    for ten,k in(('stand','dung'),('walk','di'),('run','chay'),('crouchWalk','di_ngoi'),('aimWalk','di_ngam'),('roll','lan'),('rollBack','lan_lui'),('draw','rut')):
        if k in C: them(ten,C[k]['W'],vong=C[k].get('vong'),di=C[k].get('di'))
    W=C['ngoi']['W'];i=int(np.argmin([w['LowerTorso'][1,3] for w in W]));them('crouch',W[i:i+1],vong=1)
    if 'ngam' in C: W=C['ngam']['W'];i=len(W)//2;them('aim',W[i:i+1],vong=1);them('fireAim',C['ban_ngam']['W'],ban=C['ban_ngam'].get('fl'))
    W=T['ban'];them('fire',W['W'],W['x'],moc=W['moc'],bo_tru=True)
    if 'nap_le_vao' in T: Y=[T['nap_le_vao']]+[T['nap_le']]*3+[T['nap_le_ra']];them('reload',sum((list(y['W']) for y in Y),[]),sum((list(y['x']) for y in Y),[]),moc=None)
    ten=dict(nap='reload',nap_het='reloadEmpty',gat='mode',kho='dry',inspect='inspect',bom='pump',ban_hai='fireBoth',ban_bom='firePump',ban_cuoi='fireLast')
    if 'nap_le_vao' not in T: ten['nap_le']='reload'
    for k,v in ten.items():
        if k in T: them(v,T[k]['W'],T[k]['x'],moc=T[k].get('moc'),bo_tru=k in('bom','ban_hai','ban_bom','ban_cuoi'))
    b=base64.b64encode(bytes(G.b)).decode()
    o=f'''--!strict
-- Hoạt ảnh của {khau}. SINH BỞI tools/models/sung/nen_hoat_anh.py, không sửa tay. Cách đọc: Models/GunClip.luau.
local GunClip = require("../GunClip")

local library: GunClip.Library = {{
	scale = {s:.5g}, -- stud cho một đơn vị của model
	clips = {{
'''+'\n'.join(D)+f'''
	}},
	data = "{b}",
}}

return library
''';open(f'{ra}/{khau}.luau','w').write(o);print(khau,len(D),'đoạn',len(G.b)//1024,'KB nhị phân',len(o)//1024,'KB module')
if __name__=='__main__':
    k,m,ph,c,t=sys.argv[1:6];ra=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../../src/Shared/Models/GunClips');os.makedirs(ra,exist_ok=True)
    viet(k,m,float(ph),pickle.load(open(c,'rb')),pickle.load(open(t,'rb')),ra)

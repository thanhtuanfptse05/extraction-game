"""Kiểm khớp: thân trần có đúng chuẩn khớp không, rồi lắp MỌI món khẩu nhận được (LAP_DUOC) và đo từng mối. Không cần chụp.
  python tools/models/sung/kiem_khop.py <khẩu> [khẩu...]
Kiểm (khung, mục "Chuẩn khớp"; hướng dẫn súng tháo lắp, mục 6 và 8):
  khai báo   đủ điểm gắn cho mọi chỗ có món, đủ năm điểm game, lớp súng, ổ khớp riêng (KHOP)
  thân trần  lưới kín khi không lắp gì; ray dưới Mount_Optic và cổ nòng ở Mount_Muzzle đúng cỡ chuẩn; có mặt thân ở Mount_Stock; ổ băng đạn đủ sâu
  từng món   Empty của món trùng Empty cùng tên trên thân; gốc nằm trong món; món lấn vào thân (không hở, không chạm hờ);
             không ăn sâu quá ổ khớp (xuyên); phần cắm không rộng hơn ổ
  từng cặp   hai món ở hai chỗ gắn khác nhau không đụng nhau (mọi cặp)
  đường ngắm trục kính không bị thân, báng hay món đầu nòng che
Dòng SAI phải sửa; dòng XEM phải soi trên ảnh ngang và ảnh trên. Thoát 1 khi còn SAI.
Cặp hay món đúng là không lắp cùng được: khẩu khai KIEM_KHOP_CHO={('kinh_x','bang_y'):'lý do'} hoặc {'dan_trong':'lý do'}; game cũng phải cấm đúng cặp đó."""
import sys,os,importlib,itertools
D=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[D,D+'/khau',D+'/do']
import bpy,bmesh
bpy.ops.wm.read_factory_settings(use_empty=True)
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import kit,vat_lieu,khop
import phu_kien_chung as C
DUNG=.003          # dung sai cỡ khớp (0,3 mm)
GOC_XA=.25         # gốc của món cách bề mặt món không quá bấy nhiêu
tong=0
def luoi(ks):
    V=[];F=[]
    for o in ks:
        n=len(V);V+=[tuple(o.matrix_world@v.co) for v in o.data.vertices];F+=[[n+i for i in p.vertices] for p in o.data.polygons]
    return np.array(V),F
def cay(m): return BVHTree.FromPolygons(m[0].tolist(),m[1])
def ho(ks):
    n=0
    for o in ks:
        bm=bmesh.new();bm.from_mesh(o.data);n+=sum(1 for e in bm.edges if not e.is_manifold);bm.free()
    return n
def kiem(ten):
    G=importlib.import_module(ten)
    for co in (khop.bien_the(G) if hasattr(G,'DIEM') else [{}]): kiem_mot(ten,G,co)
def kiem_mot(ten,G,co):
    """Kiểm khẩu với một cách lắp các món làm dời điểm gắn (co, thường là {})."""
    global tong
    print(f'\n== {ten}: {getattr(G,"TEN_KHAU","?")}'+''.join(f', {c} = {l}' for c,l in co.items()));sai=[0];cho=getattr(G,'KIEM_KHOP_CHO',{})
    def bao(muc,ai,loi):
        if muc=='SAI' and ai in cho: muc,loi='CHO',f'{loi} (cho phép: {cho[ai]})'
        print(f'  {muc} {ai if isinstance(ai,str) else " + ".join(ai)}: {loi}');sai[0]+=muc=='SAI'
    if not hasattr(G,'DIEM'):
        bao('SAI',ten,'tệp chưa theo chuẩn khớp: thiếu DIEM, LAP_DUOC, than_sung(co); xem khau/khoi_thu_khop.py');tong+=sai[0];return
    assert not vat_lieu.nap_rieng(G)
    # ---- khai báo ----
    Dm=khop.diem(G,co);cg=khop.cho_gan(G);KH=getattr(G,'KHOP',{});TH=khop.theo(G);mon=[p for p in khop.moi_mon(G) if co.get(p.split('_',1)[0],p.split('_',1)[1])==p.split('_',1)[1]]
    for c,ls in G.LAP_DUOC.items():
        if ls and cg.get(c) not in Dm: bao('SAI',c,f'có món nhưng chưa khai điểm gắn {cg.get(c)}')
        if ls and c in('dan','bang') and 'sau' not in KH.get(c,{}): bao('SAI',c,f"thiếu KHOP['{c}']['sau'] (độ sâu ổ khớp)")
    for t in khop.DIEM_GAME:
        if t not in Dm: bao('SAI',t,'thiếu điểm game')
    if getattr(G,'LOP',None) not in khop.CO_NONG: bao('SAI','LOP',f'lớp súng phải là một trong {list(khop.CO_NONG)}')
    for t,(p,o,u) in Dm.items():
        if t.startswith('Mount_') and (u.x if abs(o.z)>.7 else u.z)<.7: bao('XEM',t,'trục Z của điểm gắn không chỉ lên (hay về đầu nòng khi hướng ra là lên, xuống)')
    if sai[0]: tong+=sai[0];return
    # ---- thân trần ----
    kit.lam_lai();khop.tran(G,co);kit.hoan_thien();bpy.context.view_layer.update()
    h=ho([o for ks in kit.PARTS.values() for o in ks])
    if h: bao('SAI','thân trần',f'{h} cạnh hở khi không lắp món nào (mặt khớp phải kín)')
    T0=luoi([o for ks in kit.PARTS.values() for o in ks]);V=T0[0];B0=cay(T0)
    chung=lambda c,bang:[l for l in G.LAP_DUOC.get(c,[]) if l in bang and l not in getattr(G,'PK',{}).get(c,{})]
    if 'Mount_Optic' in Dm and chung('kinh',C.KINH):
        p,o,u=Dm['Mount_Optic'];q=V-np.array(p);m=(abs(q@np.array(u))<.15)&(q@np.array(o)>-khop.RAY_RANG_CAO+.001)&(q@np.array(o)<.05)
        if not m.any(): bao('SAI','Mount_Optic','không có ray ở điểm gắn; dựng bằng khop.ray()')
        else:
            ngang=np.cross(np.array(o),np.array(u));r=abs(q[m]@ngang).max();c_=(q[m]@np.array(o)).max()
            if abs(r-khop.RAY_R)>DUNG or abs(c_)>DUNG: bao('SAI','Mount_Optic',f'ray không đúng chuẩn: rộng {r*200:.1f} mm (chuẩn {khop.RAY_R*200:.1f}), mặt ray lệch điểm gắn {c_*100:.1f} mm; dựng bằng khop.ray()')
    if 'Mount_Muzzle' in Dm and chung('dau',C.DAU):
        p,o,u=Dm['Mount_Muzzle'];r0,L=khop.CO_NONG[G.LOP];q=V-np.array(p);a=q@np.array(o);rr=np.linalg.norm(q-np.outer(a,np.array(o)),axis=1);m=(a>-L+.005)&(a<.05)&(rr<.4)
        # cổ nòng: vòng đỉnh đúng bán kính chuẩn, đủ quanh trục. Hình khác ở gần (ống đạn dưới nòng) chỉ nhắc xem
        co_=m&(abs(rr-r0)<DUNG);ng=np.cross(np.array(o),np.array(u));gc=np.sort(np.arctan2(q[co_]@np.array(u),q[co_]@ng));ho_=np.diff(np.append(gc,gc[0]+2*np.pi)).max() if len(gc) else 9
        if ho_>1.1: bao('SAI','Mount_Muzzle',f'không có cổ nòng đúng chuẩn lớp {G.LOP} (bán kính {r0*100:.1f} mm) ở điểm gắn; dựng bằng khop.co_nong()')
        elif abs(a[m&(rr<r0+DUNG)].max())>DUNG: bao('SAI','Mount_Muzzle',f'miệng nòng lệch điểm gắn {a[m&(rr<r0+DUNG)].max()*100:.1f} mm; dựng bằng khop.co_nong()')
        elif rr[m].max()>r0+DUNG: bao('XEM','Mount_Muzzle','có hình khác sát quanh cổ nòng; soi xem món đầu nòng có trùm lên nó không')
    if 'Mount_Stock' in Dm and G.LAP_DUOC.get('bang'):
        p,o,u=Dm['Mount_Stock'];r=B0.ray_cast(p+o*.05,-o,.2)
        if r[0] is None or abs(r[3]-.05)>.02: bao('SAI','Mount_Stock','điểm gắn không nằm trên mặt sau của thân'+('' if r[0] is None else f' (lệch {abs(r[3]-.05)*100:.0f} mm)'))
    if 'Mount_Mag' in Dm and G.LAP_DUOC.get('dan') and 'sau' in KH.get('dan',{}):
        p,o,u=Dm['Mount_Mag'];r=B0.ray_cast(p-o*.01,-o,5)
        if r[0] is not None and r[3]+.01<KH['dan']['sau']-.02: bao('SAI','Mount_Mag',f"ổ băng đạn trên thân sâu {(r[3]+.01)*100:.0f} mm, KHOP khai {KH['dan']['sau']*100:.0f} mm")
    # ---- lắp mọi món ----
    kit.lam_lai();khop.dung(G,mon);kit.hoan_thien();bpy.context.view_layer.update()
    P={b:luoi(k) for b,k in kit.PARTS.items() if k};than=[v for k,v in P.items() if not k.startswith('pk_')]
    n=0;Vt=[];Ft=[]
    for v,f in than: Vt.append(v);Ft+=[[i+n for i in q] for q in f];n+=len(v)
    Tt=(np.concatenate(Vt),Ft);Bt=cay(Tt);Bg={c:cay(P[f'pk_{c}_{l}']) for c,l in co.items()};       # Bg: món mà món khác gắn lên (nòng thay được)
    E={(e['cua'],e['mount']):e.matrix_world.copy() for e in khop.EMPTY};Bm={}
    sau0=dict(kinh=khop.RAY_KEP+khop.LAN,dau=khop.CO_NONG[G.LOP][1])
    for p in mon:
        c,l=p.split('_',1);b='pk_'+p;t=cg[c];pos,out,up=Dm[t]
        if b not in P: bao('SAI',p,'món không dựng ra khối nào');continue
        m=P[b];Bm[p]=cay(m);Mt,Mm=E.get(('than',t)),E.get((b,t))
        if Mm is None or (Mt.translation-Mm.translation).length>1e-4 or min(Mt.col[i].xyz.dot(Mm.col[i].xyz) for i in range(3))<.9999: bao('SAI',p,f'Empty {t} của món không trùng Empty cùng tên trên thân')
        g=Bm[p].find_nearest(pos)[3]
        if g>GOC_XA: bao('SAI',p,f'gốc của món cách món {g*100:.0f} mm: món không dựng quanh điểm gắn')
        Bn=Bg.get(TH.get(t),Bt)                                             # mặt mà món này gắn vào
        if not Bm[p].overlap(Bn):
            k=min(Bn.find_nearest(x)[3] for x in m[0].tolist());bao('SAI',p,f'không lấn vào thân (hở {k*100:.1f} mm): mặt khớp phải lấn {khop.LAN*100:.1f} mm trở lên')
        q=m[0]-np.array(pos);a=-(q@np.array(out));gh=KH.get(c,{}).get('sau',sau0.get(c))
        if gh is not None and a.max()>gh+DUNG: bao('SAI',p,f'ăn sâu {a.max()*100:.0f} mm sau điểm gắn, ổ khớp chỉ sâu {gh*100:.0f} mm (xuyên vào thân)')
        rg=KH.get(c,{}).get('rong')
        if rg is not None and (a>.002).any():
            ngang=np.cross(np.array(out),np.array(up));du,dn=abs(q[a>.002]@np.array(up)).max(),abs(q[a>.002]@ngang).max()
            if du>rg[0]+DUNG or dn>rg[1]+DUNG: bao('SAI',p,f'phần cắm {du*200:.0f} x {dn*200:.0f} mm rộng hơn ổ khớp {rg[0]*200:.0f} x {rg[1]*200:.0f} mm')
    # ---- từng cặp món ở hai chỗ gắn khác nhau ----
    cap=0
    for a,b in itertools.combinations([p for p in mon if p in Bm],2):
        ca,cb=a.split('_')[0],b.split('_')[0]
        if ca==cb or TH.get(cg[ca])==cb or TH.get(cg[cb])==ca: continue      # cùng chỗ gắn, hoặc món này gắn lên món kia
        cap+=1
        if Bm[a].overlap(Bm[b]): bao('SAI',(a,b) if (a,b) in cho or (b,a) not in cho else (b,a),'hai món đụng nhau khi lắp cùng')
    # ---- đường ngắm ----
    for p in [x for x in mon if x.startswith('kinh_') and x in Bm]:
        ks=kit.PARTS['pk_'+p];kn=[o for o in ks if str(o['chat']).startswith('K')];m=P['pk_'+p][0];lo,hi=m.min(0),m.max(0)
        if not kn: bao('XEM',p,'không có mặt kính để tìm trục ngắm: tự soi đường ngắm trên ảnh ngang');continue
        g=luoi(kn)[0];y,z=(g[:,1].min()+g[:,1].max())/2,(g[:,2].min()+g[:,2].max())/2
        for dau,x0,d in(('trước',hi[0]+.01,1),('sau',lo[0]-.01,-1)):
            che=lambda B:next((r for r in (B.ray_cast((x0,y+dy,z),(d,0,0),30) for dy in(-.02,0,.02)) if r[0] is not None),None)
            r=che(Bt)
            if r: bao('SAI',p,f'thân che đường ngắm phía {dau} kính, tại x = {r[0].x*100:.0f} mm (trục kính cao {z*100:.0f} mm)')
            for q in [x for x in mon if x in Bm and x.split('_')[0] in(('dau',) if d>0 else ('bang',))]:
                r=che(Bm[q])
                if r: bao('SAI' if d<0 else 'XEM',(p,q),f'{q} che đường ngắm phía {dau} kính (trục kính cao {z*100:.0f} mm)')
    print(f'  đã kiểm {len(Bm)} món, {cap} cặp: '+(f'CÒN {sai[0]} CHỖ SAI' if sai[0] else 'ĐẠT'));tong+=sai[0]
for t in sys.argv[1:]: kiem(t)
sys.exit(1 if tong else 0)

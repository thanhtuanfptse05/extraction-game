"""Tô lại mặt gò và vai đường từ dữ liệu màu sRGB của chính nền Marlow.
Chạy sau dia_hinh.py ở gốc worktree. Chỉ xuất tọa độ nhận diện mặt và mã RGB.
"""
import json
import math
from pathlib import Path
import tomllib

import numpy as np
import shapely as sh

ROOT = Path('build/marlow2/dh')
OUT = ROOT/'color'
OUT.mkdir(exist_ok=True)
style = tomllib.loads(Path("style/style.toml").read_text(encoding="utf-8-sig"))["palettes"]["main"]
def color(name):
    return np.array(list(bytes.fromhex(style[name][1:])), dtype=float)
def load(name):
    return json.loads((ROOT/(name+'.json')).read_text(encoding='utf8'))
def save(name, rows):
    (OUT/(name+'.json')).write_text(json.dumps(rows, separators=(',',':')), encoding='utf8')
def mix(a, b, t):
    return a*(1-t)+b*t
def rgb(c):
    return bytes(np.uint8(np.clip(c.round(),0,255))).hex()
# nen_fbx.py uses color_srgb per vertex without a transfer function.
d = np.load('tools/map-rework/dung/du-lieu/nen.npz')
keys = [k[:-2] for k in d.files if k.startswith('dat_') and k.endswith('|v')]
tri = np.concatenate([(d[k+'|v']+d[k+'|o'])[d[k+'|t']] for k in keys])
colors = np.concatenate([d[k+'|c'] for k in keys]).astype(float)*255
poly = sh.polygons(tri[:,:,[0,2]])
tree = sh.STRtree(poly)
def grass(x,z):
    center = sh.Point(x,z)
    idx = tree.query(center, predicate="intersects")
    if not len(idx):
        idx=[tree.nearest(center)]
    i = idx[np.argmax(tri[idx,:,1].mean(1))]
    return colors[i]
def native(c):
    return c[1]>c[0]*1.13 and c[1]>c[2]*1.15
def split(tri,col,rows):
    # The two wedge halves are located by their actual surface centroids.
    a,b,c = np.asarray(tri,dtype='float32')
    ab,bc,ac = [np.linalg.norm(v) for v in (b-a,c-b,c-a)]
    if bc>=ab and bc>=ac:
        a,b,c = b,c,a
    elif ac>=ab:
        a,b,c = c,a,b
    axis=(b-a)/np.linalg.norm(b-a)
    foot=a+axis*np.dot(c-a,axis)
    if np.linalg.norm(foot-c)<.003:
        return
    for v in (a,b):
        if np.linalg.norm(v-foot)<.003:
            continue
        pos=(c+foot+v)/3
        rows.append([round(float(pos[0]),4),round(float(pos[2]),4),rgb(col)])
def point(hill,angle,r):
    _,x,z,a,b,phi,yaw,h=hill
    f=1+.085*math.sin(3*angle+phi)+.048*math.cos(2*angle-2*phi)+.052*math.sin(angle-phi)
    u=a*math.cos(angle)*f*r
    v=b*math.sin(angle)*f*r
    yaw=math.radians(yaw)
    return np.array([x+u*math.cos(yaw)-v*math.sin(yaw),h*(1-r*r)**2,z+u*math.sin(yaw)+v*math.cos(yaw)])
def hill_colors(hill,rows):
    step=math.pi/6
    ring=[point(hill,i*step,1) for i in range(12)]
    samples=[]
    for i in range(12):
        a,b=ring[i],ring[(i+1)%12]
        taps=[mix(a,b,t) for t in (.12,.34,.5,.66,.88)]
        field=[grass(p[0],p[2]) for p in taps]
        samples.append(np.mean([c if native(c) else color("co_dam") for c in field],axis=0))
    mean=np.mean(samples,axis=0)
    peak=mix(color("thong_dam"),color("thong_sang"),.34)
    H=hill[-1]
    bands=[]
    for j in range(12):
        local=mix(samples[j],(samples[(j-1)%12]+samples[(j+1)%12])/2,.12)
        def p(k,u):
            return point(hill,k*step,u)
        c,d1=p(j,.34),p(j+1,.34)
        tris=[(p(j,0),c,d1)]
        for u in (.72,1):
            e,f=p(j,u),p(j+1,u)
            tris.extend([(c,d1,f),(c,e,f)])
            c,d1=e,f
        shade=[]
        for level,face in enumerate(tris[::-1]):
            # Chân gò giữ màu nền lân cận. Tăng sắc xanh thông theo chiều cao,
            # dần giảm ảnh hưởng của những mảng cỏ sáng tối khác nhau ở chân.
            elev=sum(q[1] for q in face)/3
            t=np.clip((elev/H-.077)/.78,0,1)
            # Hai tam giác kề trong cùng một vành chỉ lệch nhẹ. Dùng độ cao
            # trung bình trên cả dải để không lặp họa tiết hình nan quạt.
            u=(0,.12,.445,.57,.83)[level]
            bias=.085*math.sin((j+.5)*step*2+hill[5])+.055*math.cos(j*step+hill[6])
            w=(.64+.13*(H-2)/1.2)*(.20*t+.80*u)*(1+bias)
            base=mix(local,mean,.5*t)
            c=mix(base,peak,w)
            c*=1-.014*t
            # Mỗi hướng phải đi từ sáng đến đậm, kể cả chân gò nằm trên cỏ sẫm.
            if shade:
                y=np.dot(c,[.2126,.7152,.0722])
                c*=min(1,(shade[-1]-1.55)/y)
            shade.append(np.dot(c,[.2126,.7152,.0722]))
            split(face,c,rows)
        bands.append(shade)
    return np.mean(bands,axis=0)
if __name__ == "__main__":
    hills=load('hills')
    levels=[]
    for j in range(0,len(hills),7):
        rows=[]
        for hill in hills[j:j+7]:
            levels.append(hill_colors(hill,rows))
        assert len(rows)==120*len(hills[j:j+7])
        save('hill%02d'%(j//7), rows)
    assert (np.diff(np.array(levels),axis=1)<0).all()
    save('levels',np.round(levels,2).tolist())
    print('87 hills, luma',np.mean(levels,axis=0).round(1))
    # Triangles by the verge use the turf, soil, yard or sand that touches that segment.
    ground=load('walk')
    lines=[sh.LineString(r[1]) for r in ground]
    widths=np.array([r[0]*.5 for r in ground])
    def verge(face):
        foot=face[np.argmin(face[:,1])]
        x,z=foot[0],foot[2]
        p=sh.Point(x,z)
        index=int(np.argmin(sh.distance(lines,p)-widths))
        center=lines[index].interpolate(lines[index].project(p))
        delta=np.array([x-center.x,z-center.y])
        n=delta/max(.01,np.linalg.norm(delta))
        values=[grass(x+k*n[0],z+k*n[1]) for k in (.3,1.4,2.8)]
        local=np.mean(values,axis=0)
        road=color('duong_dam') if index else mix(color('da_dam'),color('dat_nen'),.65)
        ratio=np.clip(face[:,1].mean()/.4,0,1)
        return mix(local,road,(.46+.22*ratio) if native(local) else (.28+.31*ratio))
    total=0
    for j in range(load("meta")["count"]):
        key='road%02d'%j
        rows=[]
        for r in load(key):
            if r[0]!=4:
                continue
            f=np.reshape(r[1:],(3,3))
            split(f,verge(f),rows)
        total+=len(rows)
        save(key,rows)
    print('verges',total)

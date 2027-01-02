"""Closed cross-section solids and exports for the Q3 fit study. One unit = 1 stud.
Drawing axes: viewer's right, up from soles, towards viewer. The Roblox character
looks along -Z. A half turn about Y maps the drawing onto the rig.
"""
import io
import json
import struct
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path("build/giap-mu-cap3-r15")
LIB = OUT / "DesertR15"
LIB.mkdir(parents=True, exist_ok=True)


def unit(v):
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)


def triangulate(p):
    # Ear clipping in the plane with the greatest projected area.
    axis = abs(np.cross(p, np.roll(p, -1, axis=0)).sum(axis=0)).argmax()
    q = np.delete(p, axis, axis=1)
    def turn(a, b, c):
        x, y = q[b] - q[a]
        u, v = q[c] - q[a]
        return x*v - y*u
    sign = np.sign(sum(turn(0, i, i+1) for i in range(1, len(q)-1)))
    ids, faces = list(range(len(p))), []
    while len(ids) > 3:
        # Across the curved brow, prefer narrow strips to long diagonals.
        def span(i):
            left, right = ids[i-1], ids[(i+1)%len(ids)]
            return abs(q[left,0]-q[right,0]) + .02*np.linalg.norm(q[left]-q[right])
        for i in sorted(range(len(ids)),key=span):
            b = ids[i]
            a, c = ids[i-1], ids[(i+1) % len(ids)]
            if sign*turn(a,b,c) <= 1e-9:
                continue
            if any(min(sign*turn(a,b,k), sign*turn(b,c,k), sign*turn(c,a,k)) >= -1e-9
                   for k in ids if k not in (a,b,c)):
                continue
            faces.append([a,b,c])
            ids.pop(i)
            break
        else:
            raise ValueError(q)
    return faces + [ids]


def rgb(s):
    return tuple(bytes.fromhex(s)) + (255,)


class Part:
    def __init__(self, name, bone, point, origin):
        self.name, self.bone, self.point, self.origin = name, bone, point, np.array(origin)
        self.layers = [[], []]
        self.bevels = {}

    def loft(self, rings, tones, smooth=0.0, rim=0.019, loop=False):
        """Successive rings along a solid, or closed around a hollow shell."""
        v = np.array(rings, dtype=float)
        m, n, _ = v.shape
        t, color = [], []
        if isinstance(tones, str):
            tones = [tones]*(m+1)
        if not loop:
            for offset, order, tone in ((0, -1, tones[0]), ((m-1)*n, 1, tones[-1])):
                for f in triangulate(v[offset//n]):
                    t.append([index+offset for index in f[::order]])
                    color.append(rgb(tone))
        for j in range(m if loop else m-1):
            for i in range(n):
                a = j*n+i
                b = j*n+(i+1)%n
                c, d = (b+n)%(n*m), (a+n)%(n*m)
                t.extend([[a,b,c],[c,d,a]])
                color.extend([rgb(tones[j+1])]*2)
        v, t = v.reshape(-1,3), np.array(t)
        a,b,c = v[t].transpose(1,0,2)
        cross = np.cross(b-a, c-a)
        assert np.linalg.norm(cross, axis=1).min() > 1e-9, self.name
        if (a*cross).sum() < 0:
            t = t[:,::-1]
            cross = -cross
        face = unit(cross)
        vn = np.zeros_like(v)
        # Corner-angle weighting avoids a bias toward long diagonals.
        for k in range(3):
            corner = v[t[:,k]]
            w = (unit(v[t[:,k-1]]-corner)*unit(v[t[:,(k+1)%3]]-corner)).sum(axis=1)
            np.add.at(vn,t[:,k],face*np.arccos(np.clip(w,-1,1))[:,None])
        vn = unit(vn)
        normals = unit(face[:,None,:]*(1-smooth) + vn[t]*smooth)
        self.layers[0].append((v[t], normals, np.array(color, dtype='u1')))
        if rim:
            reversed_faces = t[:,::-1]
            self.layers[1].append(((v+vn*rim)[reversed_faces], -vn[reversed_faces],
                                   np.tile(rgb('1D1820'),(len(t),1))))

    def arrays(self, layer):
        if self.layers[layer]:
            return tuple(np.concatenate(values) for values in zip(*self.layers[layer]))

    def local_mesh(self, asset):
        packs = [self.arrays(i) for i in range(2) if self.layers[i]]
        xyz, norm, col = [np.concatenate(items) for items in zip(*packs)]
        size = np.ptp(xyz.reshape(-1,3), axis=0)
        mid = xyz.reshape(-1,3).min(axis=0) + size/2
        rot = [-1,1,-1]
        v = np.zeros(xyz.shape[0]*3, dtype=[('pos','<f4',3),('n','<f4',3),('uv','<f4',2),
                                             ('t','u1',4),('c','u1',4)])
        v['pos'] = ((xyz-mid)*rot).reshape(-1,3)
        v['n'] = (norm*rot).reshape(-1,3)
        v['t'] = [127]*4
        v['c'] = col.repeat(3,axis=0)
        v['uv'] = np.tile([[.05,.05],[.95,.05],[.05,.95]],(len(col),1))
        if hasattr(self,'finish_uv'):
            v['uv']=self.finish_uv.reshape(-1,2)
            v['c']=255
        fn = asset+'_'+self.name+'.mesh'
        with (LIB/fn).open('wb') as f:
            f.write(b'version 2.00\n'+struct.pack('<HBBII',12,40,12,len(v),len(col)))
            f.write(v.tobytes())
            f.write(np.arange(len(v),dtype='<u4').tobytes())
        return dict(name=self.name, bone=self.bone, point=self.point, size=size.tolist(),
                    offset=((mid-self.origin)*rot).tolist(), file=fn, faces=len(col))


def glb(asset, parts, res, finish=None):
    """Bake the flat palette to UV islands. Keep both solid and ink layers."""
    if finish:
        for part in parts:
            finish.prepare(part,res)
    palette = sorted({tuple(c) for part in parts for pack in part.layers for _,_,cols in pack for c in cols})
    assert len(palette) <= 64
    canvas = Image.new('RGBA',(8,8))
    canvas.putdata(palette+[(0,0,0,255)]*(64-len(palette)))
    buf = io.BytesIO()
    canvas.resize((res,res),Image.Resampling.NEAREST).save(buf,'PNG')
    blob = bytearray()
    views, access, meshes, nodes = [], [], [], []
    def view(data):
        views.append(dict(buffer=0,byteOffset=len(blob),byteLength=len(data)))
        blob.extend(data)
        blob.extend(bytes((-len(blob))%4))
        return len(views)-1
    def vec(a,n):
        a = np.asarray(a,dtype='<f4').reshape(-1,n)
        access.append(dict(bufferView=view(a.tobytes()),componentType=5126,count=len(a),
                           type='VEC'+str(n),min=a.min(0).tolist(),max=a.max(0).tolist()))
        return len(access)-1
    tex = view(finish.maps[res]['color'] if finish else buf.getvalue())
    images=[dict(bufferView=tex,mimeType='image/png')]
    if finish:
        images.append(dict(bufferView=view(finish.maps[res]['orm']),mimeType='image/png'))
    paint = dict(baseColorTexture=dict(index=0), metallicFactor=0, roughnessFactor=.81)
    if finish:
        paint.update(metallicRoughnessTexture=dict(index=1),roughnessFactor=1,metallicFactor=1)
    materials = [dict(name='Palette', pbrMetallicRoughness=paint)]
    if any(p.name=='Kinh' for p in parts):
        # 35% transparency in the Studio fitting room. Only the clear face
        # shield uses this material. The shell and ink remain single sided.
        lens = dict(paint, baseColorFactor=[1,1,1,.65], roughnessFactor=.35)
        materials.append(dict(name='Kinh', alphaMode='BLEND', pbrMetallicRoughness=lens))
    total = [0,0]
    for part in parts:
        for layer in range(2):
            if not part.layers[layer]:
                continue
            pos, normal, cols = part.arrays(layer)
            total[layer] += len(cols)
            ix = np.array([palette.index(tuple(c)) for c in cols])
            uv = (np.stack([ix%8,ix//8],1)[:,None,:]+np.array([[.25,.25],[.75,.25],[.25,.75]]))/8
            name = part.name+('_Vien' if layer else '')
            if finish:
                uv=part.finish_uv
            attrs = dict(POSITION=vec(pos-part.origin,3),NORMAL=vec(normal,3),TEXCOORD_0=vec(uv,2))
            nodes.append(dict(name=name,mesh=len(meshes),translation=(part.origin-[0,4.5 if res==512 else 3,0]).tolist()))
            meshes.append(dict(name=name,primitives=[dict(attributes=attrs,material=int(name=="Kinh"),mode=4)]))
    doc = dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=list(range(len(nodes))))],
               nodes=nodes,meshes=meshes,bufferViews=views,buffers=[dict(byteLength=len(blob))],
               accessors=access,images=images,textures=[dict(source=i) for i in range(len(images))],
               materials=materials)
    header = json.dumps(doc,separators=(',',':')).encode()
    header += b' '*((-len(header))%4)
    with (OUT/(asset+'.glb')).open('wb') as f:
        f.write(struct.pack('<4sII',b'glTF',2,28+len(header)+len(blob)))
        f.write(struct.pack('<I4s',len(header),b'JSON')+header)
        f.write(struct.pack('<I4s',len(blob),b'BIN\0')+blob)
    print(asset,total)
    return dict(triangles=total,parts=[part.local_mesh(asset) for part in parts])

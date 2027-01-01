"""Round trip geometry, sign of each connected shell and generated item icons."""
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image
import trimesh

from kit import MODELS, ICONS, OUT, KEYS


def verify():
    index=json.loads((MODELS/'index.json').read_text(encoding='utf8'))
    assert len(index)==24
    images=set()
    for i,code in enumerate(KEYS,1):
        for prefix,suffix,stem in [('GT','g','giap-'),('MU','m','mu-')]:
            asset=prefix+str(i)
            info=index[asset]
            assert info['model']==code+suffix+'.glb' and info['icon']==stem+code+'.png'
            path=MODELS/info['model']
            assert path.read_bytes()==(OUT/(asset+'.glb')).read_bytes()
            scene=trimesh.load_scene(path,process=False)
            group=512 if prefix=='MU' else 1024
            maps={k:np.array(Image.open(OUT/'DesertR15'/f'field-{group}-{k}.png'))
                  for k in ('color','metal','rough')}
            count=[0,0]
            shells=0
            for name,mesh in scene.geometry.items():
                ink=name.endswith('_Vien')
                count[ink]+=len(mesh.faces)
                assert np.isfinite(mesh.vertices).all() and mesh.area_faces.min()>1e-10,(asset,name)
                assert mesh.visual.material.metallicRoughnessTexture is not None
                material=mesh.visual.material
                orm=np.asarray(material.metallicRoughnessTexture)
                assert np.array_equal(np.asarray(material.baseColorTexture)[...,:3],maps['color'])
                assert np.array_equal(orm[...,1],maps['rough']) and np.array_equal(orm[...,2],maps['metal'])
                assert not ink
                if name=='Kinh':
                    material=mesh.visual.material
                    assert material.alphaMode=='BLEND' and abs(material.baseColorFactor[3]/255-.65)<.01
                uv=mesh.visual.uv
                assert uv.shape==(len(mesh.vertices),2) and uv.min()>=0 and uv.max()<=1
                assert np.all(np.linalg.norm(mesh.vertex_normals,axis=1)>.999)
                mesh.merge_vertices(merge_tex=True,merge_norm=True)
                assert mesh.is_watertight and mesh.is_winding_consistent,(asset,name)
                for solid in mesh.split(only_watertight=False):
                    assert solid.is_watertight and solid.volume*(-1 if ink else 1)>0,(asset,name,solid.volume)
                    shells+=1
            assert count==info['triangles']
            assert set(scene.geometry)=={k['name'] for k in info['parts']}
            png=ICONS/info['icon']
            image=Image.open(png)
            assert image.mode=='RGBA' and image.size==(512,512) and image.format=='PNG'
            x,y,r,b=image.getchannel('A').getbbox()
            assert min(x,y,512-r,512-b)>4 and 450<=max(r-x,b-y)<=475,(asset,x,y,r,b)
            digest=hashlib.sha256(image.tobytes()).digest()
            assert digest not in images,(asset,'duplicate')
            images.add(digest)
            print(asset,'OK',count,'shells',shells,'bounds',x,y,r,b)
    assert len(images)==len(list(ICONS.glob('*.png')))==len(list(MODELS.glob('*.glb')))==24
    print('PASS 24 GLB / 24 transparent icons')


if __name__=='__main__':
    verify()

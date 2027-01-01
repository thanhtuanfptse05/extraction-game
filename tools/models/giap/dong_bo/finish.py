"""Wearable surface atlases. A is the approved clean matte swatch from Studio.
The 2D pass uses the original flat hues, independent of the studio light.
"""
import io

import numpy as np
from PIL import Image

FABRIC={'24242D','24222A','39363D','41414F','8E5C3E','83714A'}
RUBBER={'11121C','15141B','17171F','22212B','62583F','54634F'}
BRASS={'F6B62B','FFDC6E','E9A85E','FCD76E','F0C976','FFCA4E'}
GLASS={'88B6E1','BADCFC','FFAB27','FF9619','FFAF2E','FFBF39','FFE68C','FFD779','777788','C5CADA'}
EDGE={'CEBB61','7A9050','93ABD1','65AD93','EFEEF5','8D9CBD','F1C492','B9AA6E','778062','699388','61606D','64636D','E8E6EA','747584','716D74','D0CDCF','C1BCC0','97939A'}
STEEL={'393946','C7C6D4','32323E','37363F','383741','42414B','B6B4BF','666270'}
GARNISH={'E72F31','FFCE19','C0CD74','FF6F59','DA3E40','8A997C','9DA791'}


def material(hue):
    for group,kind in ((FABRIC,'webbing'),(RUBBER,'rubber'),(GLASS,'lens'),
                       (BRASS,'brass'),(EDGE,'bevel'),(STEEL,'steel'),(GARNISH,'paint')):
        if hue in group:
            return kind
    return 'enamel'


SIDES={'534A30','2D3728','30394E','1D3837','666270','17171F','A8754C','77513B'}


def sample(hue, style, u, v, noise):
    rgb=np.array(list(bytes.fromhex(hue)),float)
    kind=material(hue)
    light=rgb@np.array([.21,.72,.07])
    tint=rgb-light
    c=rgb
    if kind=='webbing':
        weave=np.sin((u+v)*1.56)*np.cos((u-v)*1.03)
        c=rgb*.91+(weave*3.4+noise*.9-(v%6==1)*2)[...,None]
        return c,.93,0.
    if kind=='lens':
        return rgb,.18,.17
    if kind=='rubber' and hue not in SIDES:
        return rgb*.79,.82,0.
    if kind in ('paint','brass'):
        return rgb,.38,.50 if style=='B' else .21
    if style=='A':
        # Matte ceramic coating with quiet, evenly lit bevels.
        c=rgb*.88+12
        rough,metal=.72,.09
        if kind=='bevel':
            c=rgb*.89+17
            rough,metal=.54,.24
    elif style=='B':
        # Fine horizontal machining grain. Edges expose the underlying alloy.
        grain=np.sin(v*2.7)*1.4+noise*1.8
        c=light*.96+tint*.67+np.array([8,11,15])+grain[...,None]
        rough,metal=.36+.019*noise,.83
        if kind=='bevel':
            c=rgb*.48+np.array([108,114,119])+grain[...,None]*1.75
            rough,metal=.25,.95
        elif hue in SIDES:
            c*=.78
    else:
        # Broad, warm lit faces and deep cool returns, with two hard tones.
        c=light+tint*1.12
        c=c+(v<.24*u+9)[...,None]*10-(v>.19*u+35)[...,None]*13
        rough,metal=.62,.05
        if hue in SIDES:
            c=rgb*.46+np.array([2,2,9])
        elif kind=='bevel':
            c=rgb*.85+51
    return c,rough,metal


def png(data):
    buf=io.BytesIO()
    Image.fromarray(data.clip(0,255).astype('uint8')).save(buf,format='PNG')
    return buf.getvalue()


def bevel_patch(size, index):
    # Keep the existing 10 x 10 tile coordinates for the gallery and icon tools.
    # Unoccupied rows at the bottom fit 64 body or 40 helmet gradients.
    cell, start = (64, 736) if size == 1024 else (48, 316)
    row, col = divmod(index, size // cell)
    x, y = col*cell, start + row*cell
    assert y+cell <= size
    return x, y, cell


def bake_edges(atlas, rough, metal, palette, gradients):
    """Bake the transition across real chamfers. No alpha shells or extra draw calls."""
    size=len(atlas)
    assert len(palette) <= (70 if size==1024 else 60)
    swatches={}
    for i, hue in enumerate(palette):
        j,k=divmod(i,10)
        y,x=round((j+.5)*size/10), round((k+.5)*size/10)
        swatches[hue]=np.r_[atlas[y,x],rough[y,x],metal[y,x]]
    for index,key in enumerate(gradients):
        x,y,width=bevel_patch(size,index)
        a,b,c=[swatches[h] for h in key]
        t=np.clip(((np.arange(width)+.5)/width-.28)/.44,0,1)[:,None]
        # Keep a narrow highlight on the bevel and roll off towards the two faces.
        start=a*.70+b*.30
        crest=b*.65+c*.35
        span=np.where(t<.52,t/.52,(t-.52)/.48)
        mix=span*span*(3-2*span)
        strip=np.where(t<.52,start+(crest-start)*mix,crest+(c-crest)*mix)
        # Matte edges: avoid the single-pixel white flash on bright metal.
        region=np.s_[y:y+width,x:x+width]
        atlas[region]=strip[:,:3]
        rough[region]=np.maximum(.54,strip[:,3])
        metal[region]=np.minimum(.20,strip[:,4])


def bevel_uv(xyz, inner, size, index):
    # The last 2*n triangles of a plate join its last two rings. Use vertex
    # positions so the mapping is identical for mirrored and reversed winding.
    x,y,width=bevel_patch(size,index)
    dist=np.linalg.norm(xyz[:,:,None,:]-inner,axis=-1)
    inside=dist.min(axis=-1)<1.e-7
    assert inside.sum()==len(inner)*3
    # Assign a nondegenerate second coordinate along the common edge of each quad.
    # Measure along the polygon tangent, independent of the front/back sign.
    a=inner
    b=np.roll(inner,-1,axis=0)
    tangent=b-a
    param=np.sum((xyz-a.repeat(2,axis=0)[:,None,:])*tangent.repeat(2,axis=0)[:,None,:],axis=-1)
    v=.35+.3*(param>(tangent*tangent).sum(axis=1).repeat(2)[:,None]*.5)
    return (np.stack([np.where(inside,.72,.28),v],axis=-1)*width+[x,y])/size


def atlas(palette,size,style='A',gradients=()):
    # The wearable atlas uses the group's full resolution.
    assert style in ('A','B','C') and size in (512,1024)
    assert len(palette)<=100
    side=size
    atlas=np.zeros((side,side,3))
    rough=np.zeros((side,side))
    metal=np.zeros_like(rough)
    for i,hue in enumerate(palette):
        y,x=divmod(i,10)
        sl=np.s_[y*side//10:(y+1)*side//10,x*side//10:(x+1)*side//10]
        v,u=np.indices(rough[sl].shape)
        noise=np.random.default_rng(773+i).normal(size=u.shape)
        atlas[sl],rough[sl],metal[sl]=sample(hue,style,u,v,noise)
        # Broad light falloff from the upper-left bevel, without noisy wear.
        kind=material(hue)
        if style=='A' and kind not in ('webbing','rubber','paint','brass'):
            x,y=(u+.5)/u.shape[1]-.5,(v+.5)/u.shape[0]-.5
            if kind=='lens':
                shade=.14*np.cos(12*x)-.255*y-.072
            elif kind=='bevel':
                shade=-.28*y-.097*x
            else:
                shade=-.12*y-.068*x-.135*(abs(y)*2)**6
            atlas[sl]*=1+shade[...,None]
            if hue=='393946':
                # Low contrast, broad reflections within a single face. No separate strips.
                sheen=np.maximum(0,np.cos((x+y)*54))**3
                fade=np.clip((.12-x*x-y*y)*14,0,1)
                atlas[sl]+=(sheen*fade*9)[...,None]
    if gradients:
        bake_edges(atlas,rough,metal,palette,gradients)
    rough,metal=rough*255,metal*255
    # glTF stores roughness in green, metalness in blue.
    orm=np.stack([np.full_like(rough,255),rough,metal],axis=2)
    return {'color':png(atlas),'rough':png(rough),'metal':png(metal),'orm':png(orm)}


class Finish:
    def __init__(self,groups,folder):
        self.table={}
        self.gradients={}
        self.maps={}
        for size in (512,1024):
            palette=sorted({bytes(c[:3]).hex().upper() for id_,_,_,parts in groups
                            if id_.startswith('MU')==(size==512)
                            for p in parts for c in p.arrays(0)[2]})
            self.table[size]={tuple(bytes.fromhex(c)):i for i,c in enumerate(palette)}
            edges=sorted({k for id_,_,_,parts in groups if id_.startswith('MU')==(size==512)
                          for part in parts for k,ring in part.bevels.values()})
            self.gradients[size]={key:i for i,key in enumerate(edges)}
            self.maps[size]=atlas(palette,size,gradients=edges)
            for kind,data in self.maps[size].items():
                if kind!='orm':
                    (folder/f'field-{size}-{kind}.png').write_bytes(data)

    def prepare(self,part,size):
        # A physical shell uses its own bevel and hard normal breaks, with no ink hull.
        part.layers[1].clear()
        coords=[]
        updated=[]
        for layer,(xyz,norm,colors) in enumerate(part.layers[0]):
            span=np.ptp(xyz.reshape(-1,3),axis=0)
            origin=xyz.min(axis=(0,1))+span*.5
            face=np.cross(xyz[:,1]-xyz[:,0],xyz[:,2]-xyz[:,0])
            face/=np.linalg.norm(face,axis=1,keepdims=True)
            # Pick the dominant plane per side, retaining UV continuity across split quads.
            plane=np.array([[2,1],[0,2],[0,1]])[np.abs(face).argmax(axis=1)]
            local=(xyz-origin)/max(span.max(),.357)
            xy=np.take_along_axis(local,plane[:,None,:],axis=2)
            ix=np.asarray([self.table[size][tuple(c[:3])] for c in colors])
            tile=np.stack([ix%10,ix//10],axis=-1)
            uv=(tile[:,None,:]+.5+xy*[.835,-.835])/10
            if layer in part.bevels:
                key,inner=part.bevels[layer]
                count=2*len(inner)
                uv[-count:]=bevel_uv(xyz[-count:],inner,size,self.gradients[size][key])
            coords.append(uv)

            # Preserve the authored corner angles at the dome, visor and shoulder.
            # The earlier second normal blend flattened these into obvious facets.
            smooth=1.0 if part.bone=='Head' or part.bone.endswith('UpperArm') else .94
            shading=norm*smooth+face[:,None,:]*(1-smooth)
            shading/=np.linalg.norm(shading,axis=2,keepdims=True)
            updated.append((xyz,shading,colors))
        part.layers[0]=updated
        part.finish_uv=np.concatenate(coords)

"""Orthographic triangles -> the game's unchanged style B compositor.
Run at repo root after kit.py. No screenshots, uploaded IDs or external textures.
"""
from pathlib import Path
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as nd

import kit
from kit import OUT, ICONS, items, Part, KEYS
from surface import unit

sys.path.insert(0,str(Path('tools/icons').resolve()))
import icon as style_b
from icon import FILL, compose

# Rasterise on a denser grid. Scale the original outline with it and keep
# one final reduction to 512 so curved edges retain fractional coverage.
SAMPLES=2
RENDER_PX=style_b.RENDER_PX*SAMPLES


def draw(parts,view,n,fill=FILL,inventory=None):
    forward=unit(np.array(view))
    right=unit(np.cross([0,1,0],forward))
    basis=np.stack([right,np.cross(forward,right),forward],axis=1)
    meshes=[]
    # The cap and the torso have different proportions laid flat than on R15.
    # (torso width, shoulder width, shoulder drop, vertical scale, half-span)
    flat={3:(1.22,.816,.022,1.01,1.801),4:(1.12,.804,.070,1.121,1.71),
          5:(1.108,.848,.044,.973,1.755),6:(1.258,.774,.055,.847,1.71),
          7:(1.218,.76,.157,1.0,1.755)}
    for p in parts:
        v,norm,c=p.arrays(0)
        if inventory:
            v=v.copy()
            # Keep round fasteners circular when the inventory view compresses
            # the shoulders and stretches the carrier vertically.
            heavy=any(part.name=='VaiT' for part in parts)
            tier=int(inventory.split("-q")[1][0])
            torso,pad,drop,stretch,width=flat.get(tier,(1,1,0,1,1))
            start=0
            for xyz,_,_ in p.layers[0]:
                take=v[start:start+len(xyz)]
                start+=len(xyz)
                w,h,d=np.ptp(take.reshape(-1,3),axis=0)
                if heavy and .071<w<.33 and abs(w-h)<.017 and d<.074:
                    mid=take.mean(axis=(0,1))
                    take[:,:,1]=mid[1]+(take[:,:,1]-mid[1])*(torso/1.205)
                    if p.name in ('VaiT','VaiP'):
                        take[:,:,0]=mid[0]+(take[:,:,0]-mid[0])*1.205/pad
                        take[:,:,1]=mid[1]+(take[:,:,1]-mid[1])*1.205/(stretch*torso)
            if p.name in ('VaiT','VaiP'):
                # Tuck and tip the caps down, like a vest laid flat off the rig.
                side=np.sign(v[:,:,0].mean())
                x=side*v[:,:,0]-1.069
                y=v[:,:,1]-3.937
                v[:,:,0]=side*(width+pad*(x-1.05)+.059*y)
                v[:,:,1]=3.948+stretch*y-.074*x-drop
                v[:,:,2]+=.077
            elif p.name=='Than' and p.bone=='UpperTorso':
                # Leave the webbing visible around the neckline.
                x,y,z=v[:,:,0],v[:,:,1],v[:,:,2]
                y-=np.where((y>3.9)&(np.abs(z)<.574)&(np.abs(x)>.778),.249,0)
                outer=np.maximum(np.abs(x)-.86,0)
                x-=np.sign(x)*outer*np.clip((y-3.1)*1.22,0,.95)
            if heavy:
                if p.name not in ('VaiT','VaiP'):
                    v[:,:,0]*=torso
                v[:,:,1]=3.1+(v[:,:,1]-3.1)*1.205
            elif p.bone in ('UpperTorso','LowerTorso'):
                v[:,:,0]*={3:1.012,4:1.06,6:1.047}.get(tier,1)
        meshes.append((v,norm,c))
    vertices,norm,colors=[np.concatenate(col) for col in zip(*meshes)]
    projected=vertices@basis
    center=(projected.max(axis=(0,1))+projected.min(axis=(0,1)))*.5
    scale=n*fill/np.ptp(projected[:,:,:2].reshape(-1,2),axis=0).max()
    projected-=center
    radius=np.linalg.norm(projected,axis=2).max()
    projected[:,:,:2]=projected[:,:,:2]*scale+(n-1)*.5
    p0,p1,p2=projected.transpose(1,0,2)
    u,v=p1-p0,p2-p0
    area=u[:,0]*v[:,1]-u[:,1]*v[:,0]
    left=np.ceil(projected.min(axis=1)).astype(int)
    last=np.floor(projected.max(axis=1)).astype(int)+1
    col=np.zeros((n,n,3),dtype=np.uint8)
    depth=np.full((n,n),-2*radius,dtype=np.float32)
    normals=np.zeros((n,n,3),dtype=np.float32)
    for k in np.flatnonzero(area>1e-7):
        x0,y0,_=left[k]
        x1,y1,_=last[k]
        if y0>=y1 or x0>=x1: continue
        sl=np.s_[y0:y1,x0:x1]
        x,y,z=p0[k]
        dx,dy,dz=u[k]
        ex,ey,ez=v[k]
        iy,ix=np.ogrid[y0:y1,x0:x1]
        b=((ix-x)*ey-(iy-y)*ex)/area[k]
        c=((iy-y)*dx-(ix-x)*dy)/area[k]
        dist=z+b*dz+c*ez
        hit=(b>=-1e-8)&(c>=-1e-8)&(b+c<=1.00000001)&(dist>depth[sl])
        if not hit.any(): continue
        depth[sl][hit]=dist[hit]
        col[sl][hit]=colors[k,:3]
        a0,a1,a2=norm[k]
        normals[sl][hit]=a0+(a1-a0)*b[hit,None]+(a2-a0)*c[hit,None]
    mask=depth>-radius*1.01
    return col[::-1],unit(normals[::-1]),(.5-.5*depth[::-1]/radius),mask[::-1]


def icon(parts,key):
    """Front elevation for the armour slot, with the style-B ink and fill."""
    gear=key.startswith('giap')
    # Chest, shoulder and helmet silhouettes are preserved in frontal projection.
    # Dark fabric inside the visor replaces the bright hole through the strap.
    objects=list(parts)
    if not gear:
        p=Part('liner','','',(0,0,0))
        kit.plate(p,kit.rect(1.298,1.013,.204),(0,4.574,-.061),.067,.051,
                  '2A293A','414156','191928',0)
        objects.append(p)
    col,norm,z,mask=draw(objects,(0,0,1),RENDER_PX,inventory=key)
    # Keep a clear light side on curved shells. A high elevation on the key
    # light gives the top bevel a separate highlight at this camera angle.
    light=np.clip(norm@unit(np.array([-.48,.745,.49])),0,1)
    # A second ink pass on the actual panel boundaries (not each triangle).
    # Pigment edges catch straps, grooves and the rim of the hard plates.
    color=col.astype(np.float32)/255.
    y,x=np.indices(z.shape,dtype=np.float32)/RENDER_PX
    if key in ('giap-q7a','giap-q7b'):
        # Same faint diagonal reflection as the material atlas on a single face.
        yy,xx=np.where(np.all(col==[57,57,70],axis=2))
        u=(xx-xx.mean())/np.ptp(xx)
        v=(yy-yy.mean())/np.ptp(xx)
        color[yy,xx]+=(np.maximum(0,np.cos((u+v)*45))**3*np.clip((.16-u*u-v*v)*12,0,1)*.052)[:,None]
    # Cel-shaded reflected stripe and shadow, clipped to the panel underneath.
    gloss=(x+.48*y)
    reflect=np.clip((.53-gloss)*90,0,1)*np.clip((gloss-.284)*68,0,1)
    bounce=np.clip((gloss-.88)*100,0,1)
    facing=np.clip(norm[:,:,2],0,1)
    shade=np.maximum(0,z-nd.minimum_filter(z,size=41))
    ambient=nd.gaussian_filter(np.minimum(1,shade*21),5)
    # Keep panels readable in the small slot while softening the edges of
    # the reflected stripe on the upright helmet lens.
    color*= (1-.29*ambient-.093*bounce*facing+.052*reflect*facing
             +.085*(.46-y)-.062*(x-.48))[...,None]
    color+=np.maximum(0,light-.754)[...,None]*.198
    edge=np.zeros(z.shape,np.float32)
    for axis in [0,1]:
        dz=np.abs(z-np.roll(z,1,axis))
        dc=np.abs(color-np.roll(color,1,axis)).max(axis=2)
        dn=1-(norm*np.roll(norm,1,axis)).sum(axis=2)
        seam=np.maximum(np.clip((dz-.004)*83,0,1),np.clip((dc-.075)*3,0,.78)*np.clip(dn*5+.37,0,1))
        edge=np.maximum(edge,seam)
    edge=nd.gaussian_filter(nd.maximum_filter(edge,size=7),.78)
    dark=np.array([.086,.089,.143])
    color=color*(1-.78*edge[...,None])+dark*.78*edge[...,None]
    path=OUT/'layers'/key
    path.mkdir(exist_ok=True,parents=True)
    for name,values in {'albedo':color*255,'normal':(norm+1)*127.5,'depth':z*255,
                        'light':light*255,'glow':np.zeros_like(z)}.items():
        if values.ndim==2: values=np.repeat(values[...,None],3,axis=2)
        Image.fromarray(np.dstack([values,mask*255]).clip(0,255).astype('uint8')).save(path/(name+'.png'))
    del color,light,norm,z,shade,gloss,facing,bounce,x,y,edge,dc,dn,dz,seam,reflect,mask,ambient,values
    old_width=style_b.OUTLINE
    try:
        style_b.OUTLINE=old_width*SAMPLES
        compose(path,ICONS/(key+'.png'))
    finally:
        style_b.OUTLINE=old_width


def study(parts,view,size):
    # The lookdev sheet uses a different light and a finer outline than the inventory.
    col,norm,z,mask=draw(parts,view,size,.922)
    light=np.clip(norm@unit(np.array([-.55,.793,.66*view[2]])),0,1)
    lit=col*(.67+.392*light[...,None])+np.maximum(0,light[...,None]-.84)*103
    alpha=nd.maximum_filter(mask,5)
    edge=nd.maximum_filter(z,3)-nd.minimum_filter(z,3)>.023
    lit[edge]*=.36
    lit[~mask]=[30,28,36]
    return Image.fromarray(np.dstack([lit,alpha*255]).clip(0,255).astype('uint8'))


def catalog(scale=174,bg='#FFFFFF',label='icons'):
    out=Image.new('RGB',(scale*8,scale*3),bg)
    for i,key in enumerate(KEYS):
        for j,stem in enumerate(['giap-','mu-']):
            tile=Image.open(ICONS/(stem+key+'.png')).convert('RGBA').resize((scale,scale),Image.Resampling.LANCZOS)
            out.paste(tile,(scale*((i%4)*2+j),scale*(i//4)),tile)
    out.save(OUT/(label+'.png'))


if __name__=='__main__':
    sheets=[Image.new('RGB',(6*338,2*338),'#F1EDEC') for _ in range(4)]
    for id_,name,key,parts in items():
        if 'views' not in sys.argv:
            icon(parts,key)
        if id_.startswith('GT'):
            body=parts
        elif 'icons' not in sys.argv:
            i=int(id_[2:])-1
            for sheet,view in zip(sheets,[(0,1,.001),(0,.083,1),(.66,.21,1),(0,.083,-1)]):
                cell=study(body+parts,view,338)
                sheet.paste(cell,((i%6)*338,(i//6)*338),cell)
        print(id_,flush=True)
    if 'icons' not in sys.argv:
        for sheet,angle in zip(sheets,['top','front','three-quarter','rear']):
            sheet.save(OUT/(angle+'.png'))
    if 'views' not in sys.argv:
        catalog()
        catalog(62,'#222830','icons-62')

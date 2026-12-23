import math
import bpy
import bmesh
from mathutils import Vector

keys='moss olive leaf deep web strap coyote flax sand light umber bark trim black steel glass'.split()

class Part:
    def __init__(self,name,origin,body):
        self.name,self.origin,self.body=name,Vector(origin),body
        self.v,self.f,self.paint,self.groups=[],[],[],{}
        self.section='Shell'
    def ring(self,points):
        ids=[]
        group=self.groups.setdefault(self.section,[])
        for p in points:
            ids.append(len(self.v))
            group.append(len(self.v))
            self.v.append(Vector(p)-self.origin)
        return ids
    def face(self,ids,col):
        self.f.append(ids)
        self.paint.append(col)
    def loft(self,rows,col,caps=True):
        ids=[self.ring(row) for row in rows]
        for k,(a,b) in enumerate(zip(ids,ids[1:])):
            for i in range(len(a)):
                j=(i+1)%len(a)
                self.face([a[i],a[j],b[j],b[i]],col(k,i) if callable(col) else col)
        if caps:
            for k,ix in [(0,ids[0]),(len(rows)-2,ids[-1])]:
                self.face(ix[:],col(k,0) if callable(col) else col)
        return ids
    def panel(self,coords,normal,thickness,col,edge=None,bevel=.05):
        # Outline on its rear surface. One inset ring produces the front bevel.
        coords=[Vector(p) for p in coords]
        center=sum(coords,Vector())/len(coords)
        n=Vector(normal).normalized()
        amount=min(.024,thickness*.34)
        top=[p.lerp(center,bevel)+n*thickness for p in coords]
        self.loft([coords,[p+n*(thickness-amount) for p in coords],top],
                  lambda k,i: (edge or col) if k==0 else col,False)
        count=len(coords)
        end=len(self.v)
        self.face(list(range(end-count,end)),col)
        self.face(list(range(end-3*count,end-2*count)),edge or col)
    def front(self,outline,y,d,c,edge=None,bevel=.07,sgn=-1):
        self.panel([(x,y,z) for x,z in outline],(0,sgn,0),d,c,edge,bevel)
    def ribbon(self,path,width,thick,col,axis=(1,0,0)):
        pts=[Vector(p) for p in path]
        rows=[]
        for i,p in enumerate(pts):
            dr=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
            a=Vector(axis)
            a=(a-dr*a.dot(dr)).normalized()
            b=dr.cross(a).normalized()
            rows.append([p+a*u*width/2+b*v*thick/2 for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]])
        self.loft(rows,col)
    def tube(self,path,r,col,sides=8):
        pts=[Vector(p) for p in path]
        rows=[]
        for i,p in enumerate(pts):
            tangent=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
            a=tangent.cross(Vector((0,0,1)))
            if a.length<.08: a=tangent.cross(Vector((0,1,0)))
            a.normalize()
            b=tangent.cross(a).normalized()
            rows.append([p+r*(a*math.cos(j*math.tau/sides)+b*math.sin(j*math.tau/sides)) for j in range(sides)])
        self.loft(rows,col)
    def finish(self):
        mesh=bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.v,[],self.f)
        mesh.update()
        o=bpy.data.objects.new(self.name,mesh)
        bpy.context.scene.collection.children["Field Kit | R6 armor"].objects.link(o)
        o.location=self.origin
        o['R6 body part']=self.body
        mesh.materials.append(bpy.data.materials["Field kit palette"])
        uv=mesh.uv_layers.new(name='PaletteUV')
        for p,c in zip(mesh.polygons,self.paint):
            n=keys.index(c)
            for j,li in enumerate(p.loop_indices):
                a=math.tau*j/p.loop_total
                uv.data[li].uv=((n%4+.5+.24*math.cos(a))/4,(n//4+.5+.24*math.sin(a))/4)
        for tag,ids in self.groups.items():
            o.vertex_groups.new(name=tag).add(ids,1.,'REPLACE')
        bm=bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        bm.to_mesh(mesh)
        bm.free()
        mesh.update()
        return o

def rect(x,z,w,h,cut):
    a,b=w/2,h/2
    return [(x+u,z+v) for u,v in [(-a+cut,b),(a-cut,b),(a,b-cut),(a,-b+cut),(a-cut,-b),(-a+cut,-b),(-a,-b+cut),(-a,b-cut)]]
def sidebox(g,s,x,y,z,w,h,d,c,edge=None):
    g.panel([(s*x,u,v) for u,v in rect(y,z,w,h,min(.045,h*.22,w*.16))],(s,0,0),d,c,edge)
def rect_ring(z,wx,dy,c):
    return [(x,y,z) for x,y in rect(0,0,wx*2,dy*2,c)]
def loopband(g,z,h,wx,dy,wall,col):
    a,b=z-h/2,z+h/2
    rows=[rect_ring(a,wx,dy,.13),rect_ring(b,wx,dy,.13),
          rect_ring(b,wx-wall,dy-wall,.115),rect_ring(a,wx-wall,dy-wall,.115)]
    ix=g.loft(rows,col,False)
    for i in range(8):
        j=(i+1)%8
        g.face([ix[-1][i],ix[-1][j],ix[0][j],ix[0][i]],col)


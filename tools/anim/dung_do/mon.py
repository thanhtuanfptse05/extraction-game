"""Xuất lưới đồ ăn, nước và đồ y tế cho trang xem: python tools/anim/dung_do/mon.py <mon.json>. Cần pip bpy, numpy, Pillow và model đã kéo bằng git lfs."""
import sys,os,json,base64,io
G=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","..",".."))+"/"; sys.path[:0]=[G+"tools/icons/do_tieu_hao",G+"tools/icons/do_suu_tam",G+"tools/icons"]
import bpy,numpy as np
from PIL import Image
from mathutils import Matrix
import khoi,icon,mon_th
K=G+"assets/models/Model Game/"
# mã: nguồn, cạnh dài nhất (stud), góc xoay thêm (độ, trục đứng)
M={"ct10":(None,1.15),"ct7":("medical/FirstAidBox",1.2),"ct2":("medical/Splint",1.25),"cn2":(None,.9),"ts1":(None,.9),"ts8":(None,.9),
"da1":("food/Apple",.6),"da4":("food/Bread",1.05),"da6":("food/Chocolate",.85),"da9":("food/CannedMeat",.65),"nu2":("drink/WaterBottle",1.05),"nu3":(None,.72),"nu4":("drink/MilkCarton",.95),"nu9":("drink/Canteen",.95)}
ra={}
for ma,(ng,co) in M.items():
    if ng: icon.open_model(K+ng+"/"+ng.split("/")[1]+".blend",0)
    else: khoi.reset(); khoi.ITEMS[ma][0]()
    bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); nh={}
    for o in icon.meshes():
        me=o.evaluated_get(dg).to_mesh(); me.calc_loop_triangles(); W=o.matrix_world
        uv=me.uv_layers.active
        for t in me.loop_triangles:
            mt=me.materials[t.material_index] if me.materials else None; q=nh.setdefault(mt.name if mt else '?',([],[]))
            tt=list(zip(t.vertices,t.loops)); tt=tt[::-1] if W.determinant()<0 else tt
            for v,l in tt:
                p=W@me.vertices[v].co; q[0].append((p.x,p.z,-p.y)); q[1].append(tuple(uv.data[l].uv) if uv else (0,0))
    P=np.concatenate([np.array(q[0]) for q in nh.values()]); lo,hi=P.min(0),P.max(0); c=(lo+hi)/2; s=co/(hi-lo).max(); lu=[]
    for ten,(p,u) in nh.items():
        mt=bpy.data.materials.get(ten); img=None; mau='cccccc'
        if mt and mt.use_nodes:
            for n in mt.node_tree.nodes:
                if n.type=='TEX_IMAGE' and n.image and n.outputs[0].links and any(l.to_socket.name in('Base Color','Color','A','B','Color1','Color2','Emission Color','Fac','Vector') for l in n.outputs[0].links): img=img or n.image
            if not img:
                b=[n for n in mt.node_tree.nodes if n.type=='BSDF_PRINCIPLED']
                if b: r=b[0].inputs['Base Color'].default_value[:3]; mau=''.join('%02x'%round(255*(x*12.92 if x<=.0031308 else 1.055*x**(1/2.4)-.055)) for x in r)
        e=dict(p=[round(x*1000) for x in ((np.array(p)-c)*s).ravel()],mau=mau)
        if img:
            w,h=img.size; a=np.empty(w*h*4,np.float32); img.pixels.foreach_get(a); im=Image.fromarray((np.clip(a.reshape(h,w,4)[::-1],0,1)*255).astype(np.uint8)).convert('RGB'); im.thumbnail((512,512)); f=io.BytesIO(); im.save(f,'WEBP',quality=88); e['anh']=base64.b64encode(f.getvalue()).decode(); e['u']=[round(x*4096) for x in np.array(u).ravel()]
        lu.append(e)
    ra[ma]=dict(co=[round(float(x),3) for x in (hi-lo)*s],lu=lu); print('@@',ma,ra[ma]['co'],[(len(e['p'])//9,'anh' if 'anh' in e else e['mau']) for e in lu])
json.dump(ra,open(sys.argv[1],'w'),separators=(',',':'))

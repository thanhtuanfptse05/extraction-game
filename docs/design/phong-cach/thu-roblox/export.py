# dựng cảnh thử và bộ đồ mẫu theo từng phong cách: python3 build.py <style> <scene|kit>
import bpy,bmesh,math,sys,random
from mathutils import Vector,Matrix,Euler
ST,VIEW="mix","kit"; RA=sys.argv[1]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.preferences.addon_enable(module="cycles"); S=bpy.context.scene
T=Matrix.Translation; RZ=lambda d:Matrix.Rotation(math.radians(d),4,"Z"); RX=lambda d:Matrix.Rotation(math.radians(d),4,"X"); RY=lambda d:Matrix.Rotation(math.radians(d),4,"Y"); SC=lambda s:Matrix.Scale(s,4)
base=dict(ground="#B9C4A0",path="#D8CBB0",wall="#B7C3C9",wall2="#D5CDBF",roof="#7F93A3",trim="#6E7F8E",door="#5E6F80",win="#93B7CC",conc="#C2C6C8",t1="#8FA67E",t2="#7C9673",t3="#6B866A",trunk="#8A7868",rock="#A3ABAE",far="#A9BEC6",
 skin="#EBBE93",shirt="#2F5FA8",pants="#2E3650",vest="#38425C",vest2="#4A567A",helm="#2B3450",bag="#E08A2E",bag2="#A85B1E",boot="#23283A",eshirt="#7E2F35",epants="#3A2C34",evest="#4A3238",ehelm="#3A2830",eacc="#F0473E",gun="#2A2F3E",gun2="#4B5468",gacc="#F2A23A",cr="#F09A2C",cr2="#33405C",crm="#FFD65A",med="#F4F4F2",medx="#E8413C",gem="#29C7E0",gold="#F3C02F",sky0="#8FC3E6",sky1="#DCEEF6")
P=dict(
 roblox=dict(bev=.05,seg=1,smooth=0,tree="block",rough=.32,ground="#8FBF6A",path="#D9C48F",wall="#C9CDD2",wall2="#E3D3AE",roof="#B5564B",trim="#8A929E",door="#8B6A4A",win="#8CCBEA",t1="#5FA64A",t2="#55994A",t3="#4B8C46",trunk="#7A573A",rock="#A6A9AE",far="#9CC3A6",shirt="#0F6FD0",pants="#20304F",bag="#F5820A",bag2="#C75E00",eshirt="#C22B2B",epants="#2A2A32",evest="#3B3B46",ehelm="#2E2E38",cr="#F5B70F",cr2="#7A3E12",crm="#D9DCE2",sky0="#5FB0F0",sky1="#CBE9FB"),
 pbr=dict(bev=.16,seg=3,smooth=1,tree="puff",rough=.72,ground="#B4B78C",path="#D9C19A",wall="#C9B79C",wall2="#A9BDBD",roof="#7D6F78",trim="#8C7F78",door="#4F7C80",win="#9FCAD0",t1="#93A85A",t2="#7E9A58",t3="#6B8A58",trunk="#8B6B55",rock="#A79C94",far="#A8B8BC",shirt="#1F7F8C",pants="#2B3448",vest="#2F3A52",vest2="#46597A",bag="#E9762B",bag2="#9E4420",sky0="#8DBFDC",sky1="#F3E6D0"),
 cel=dict(bev=.18,seg=3,smooth=1,tree="puff",rough=1,ground="#A9CF78",path="#E8D2A0",wall="#F0E2C4",wall2="#DCE4DC",roof="#C8705A",trim="#A58A70",door="#7A8FA0",win="#A8D8E8",t1="#7DBB62",t2="#6BAA5C",t3="#5C9A58",trunk="#94704F",rock="#B4B8B4",far="#A5CDBF",shirt="#2E68B8",bag="#F08A34",bag2="#B9581F",sky0="#58AEE8",sky1="#DFF4FB"),
 low=dict(bev=.07,seg=1,smooth=0,tree="cone",rough=1,ground="#9FC7B4",path="#CFE0CF",wall="#7FB0AE",wall2="#8FBCB5",roof="#5C908F",trim="#6A9C9A",door="#4C7F80",win="#C8E8DE",t1="#6FAE98",t2="#5E9E8B",t3="#4F8E7E",trunk="#5F8580",rock="#86B0AA",far="#A9D2C8",shirt="#3B3F78",pants="#25284F",vest="#2F3266",vest2="#454A8C",helm="#25284F",bag="#FF8A4C",bag2="#D9602E",boot="#1D1F40",eshirt="#6B2348",epants="#38183A",evest="#4A1D42",ehelm="#38183A",eacc="#FF5A5A",gun="#1F2145",gun2="#3E4380",gacc="#FFB45C",cr="#FFA94D",cr2="#D9602E",crm="#FFE0A0",sky0="#8ED0CC",sky1="#F6EBCF"),
 white=dict(bev=.05,seg=2,smooth=1,tree="ball",rough=.55,ground="#E3E6E9",path="#F4F5F6",wall="#F6F7F8",wall2="#F6F7F8",roof="#EDEFF1",trim="#C9CFD6",door="#2F7FE0",win="#BFD3E4",conc="#EEF0F2",t1="#F1F3F3",t2="#E9ECEC",t3="#E1E5E5",trunk="#D3D8DC",rock="#DDE1E4",far="#E6EDF2",shirt="#2A2F3A",pants="#1D2129",vest="#1F242E",vest2="#39414F",helm="#1D2129",bag="#1670F0",bag2="#0E4BB0",boot="#14171D",eshirt="#C8242B",epants="#5A1418",evest="#8E1A20",ehelm="#6E1418",eacc="#FFFFFF",gun="#20242D",gun2="#4A5260",gacc="#1670F0",cr="#FFB400",cr2="#2A2F3A",crm="#FFFFFF",sky0="#7DB8EA",sky1="#EAF4FB"),
 paint=dict(bev=.09,seg=1,smooth=0,tree="ico",rough=1,ground="#9C8F78",path="#C7AC86",wall="#8E8892",wall2="#A68F80",roof="#6A5F72",trim="#5E5664",door="#7B5A4C",win="#D9B070",t1="#8A8A58",t2="#737A58",t3="#5F6C5C",trunk="#6A5048",rock="#8C8590",far="#93919F",shirt="#22707A",pants="#262638",vest="#2C2E44",vest2="#484C6C",helm="#24263A",bag="#D9662A",bag2="#8E3A20",eshirt="#A32638",epants="#2C1C2C",evest="#43202E",ehelm="#2C1C2C",cr="#EDA22F",cr2="#3A2A34",sky0="#6E8FA8",sky1="#F0CFA0"),
 vector=dict(bev=.14,seg=3,smooth=1,tree="puff",rough=1,ground="#C5DDA0",path="#EEDDB4",wall="#D5E3E8",wall2="#EFE4CC",roof="#8FA9BC",trim="#A9BCC8",door="#8199AB",win="#B9DDF0",t1="#A3CC86",t2="#93BF7C",t3="#84B274",trunk="#B0967C",rock="#C3CCD0",far="#BFDCE2",shirt="#1E62D0",bag="#FF8A1F",bag2="#C95A08",cr="#FFA51F",sky0="#A9DCF5",sky1="#A9DCF5"),
 pixel=dict(bev=.06,seg=1,smooth=0,tree="cone",rough=1,ground="#8FB56C",path="#CDB483",wall="#9FAEBB",wall2="#C2B093",roof="#6F7F95",trim="#66758A",door="#55657D",win="#9CD0E4",t1="#6D9C5C",t2="#5C8B56",t3="#4C7A50",trunk="#7D6350",rock="#94A0A6",far="#8FB3BC",shirt="#2B62C4",bag="#F58A22",bag2="#A9500F",sky0="#7CC0EA",sky1="#C9E9F5"),
 chunky=dict(bev=.15,seg=3,smooth=1,tree="puff",rough=.62,fat=1.24,head=1.1,tp=.93,ground="#A9C48A",path="#E3CDA2",wall="#B9C9D6",wall2="#E0CDB0",roof="#6F86A8",trim="#7C8CA0",door="#5C7391",win="#A6DBF0",t1="#86B866",t2="#74A65E",t3="#639458",trunk="#8D6B52",rock="#A9B2BA",far="#A9CAD2",shirt="#2B6FD6",pants="#2B3558",vest="#364068",vest2="#5566A0",helm="#2C3660",bag="#F2902E",bag2="#B95C1C",eshirt="#B93A44",evest="#58304A",ehelm="#43264A",epants="#3A2744",gun="#2D3550",gun2="#66738F",gacc="#F7B23C",cr="#F6A62E",cr2="#40508A",crm="#FFE07A",gem="#35D0E8",sky0="#6FB8EC",sky1="#DDF0FA"),
 cartoon=dict(bev=.17,seg=3,smooth=1,tree="puff",rough=1,fat=1.18,head=1.08,ground="#9BD36B",path="#F0DB9C",wall="#F4E6C8",wall2="#CFE3E6",roof="#4F8FC0",trim="#8F9FB0",door="#D07A4A",win="#8FD8F2",t1="#62BE5A",t2="#4FAE58",t3="#3F9C58",trunk="#9A6B45",rock="#AEB9C4",far="#8CCFC0",shirt="#1E6BE0",pants="#28305A",vest="#323C6E",vest2="#5A6CB4",helm="#28305A",bag="#FF8420",bag2="#C24E10",eshirt="#D42F3A",evest="#5A2446",ehelm="#40203E",epants="#34203A",gun="#2A3156",gun2="#6B7AA8",gacc="#FFB52E",cr="#FFB01F",cr2="#8A3B1C",crm="#FFF0A8",sky0="#3FA7F0",sky1="#D4F2FF"),
 polish=dict(bev=.09,seg=2,smooth=1,tree="block",rough=.36,fat=1.06,ground="#A6CC8C",path="#D9DDE2",wall="#E6EAEE",wall2="#D3DDE8",roof="#5B87B8",trim="#93A2B4",door="#4F6E94",win="#9ADCF6",t1="#7CBC74",t2="#6CAE6C",t3="#5E9F66",trunk="#8C7060",rock="#B4BDC6",far="#B2D3DC",shirt="#2F6FE0",pants="#2C3850",vest="#2C3850",vest2="#465C8C",helm="#2C3850",bag="#FFB81F",bag2="#D98A08",boot="#2C3850",eshirt="#E0453F",evest="#3A3F4C",ehelm="#3A3F4C",epants="#2A2D38",gun="#38445C",gun2="#8C9AB0",gacc="#FFB81F",cr="#FFC02E",cr2="#2F6FE0",crm="#F4F6F8",neon="#34E0FF",sky0="#6CB9F2",sky1="#DFF1FC"),
 hand=dict(bev=.12,seg=1,smooth=0,tree="ico",rough=1,fat=1.14,head=1.04,tp=.88,crate="plank",ground="#93A66E",path="#CDB183",wall="#A8937C",wall2="#8FA09A",roof="#5F6E86",trim="#6E5A4C",door="#6A4A38",win="#F0C878",t1="#7FA054",t2="#6B8F52",t3="#577E52",trunk="#6E5240",rock="#8D95A0",far="#96AEB8",shirt="#2C7F96",pants="#3A3350",vest="#6A4630",vest2="#8E6238",helm="#4A5A78",bag="#C8622E",bag2="#7E3A26",boot="#3A2A28",eshirt="#A83240",evest="#4A3040",ehelm="#54404E",epants="#33283A",gun="#46506A",gun2="#7886A0",gacc="#B8703A",cr="#C88640",cr2="#54627E",crm="#F2C050",sky0="#6FA9D0",sky1="#F2E4C8"),
 facet=dict(bev=0,seg=1,smooth=0,tree="cone",rough=1,fat=1.08,cv=6,ground="#C9B07A",path="#E8CD9A",wall="#B89C8C",wall2="#A9A596",roof="#8E5A52",trim="#7E6A68",door="#5F5668",win="#F2D9A0",t1="#7E9A66",t2="#6A8A64",t3="#587A62",trunk="#6E4E44",rock="#A08C88",far="#D2A48C",shirt="#2A6A86",pants="#2E3148",vest="#34405C",vest2="#506488",helm="#2C364E",bag="#E8662E",bag2="#A6401E",eshirt="#9E2A3A",evest="#46243A",ehelm="#361E30",epants="#2E1E30",gun="#2E3346",gun2="#5C667E",gacc="#E89A3A",cr="#F0A030",cr2="#5A3A34",crm="#FFE0A0",sky0="#E89A6C",sky1="#FBE3B8"),
 tac=dict(bev=.045,seg=1,smooth=0,tree="cone",rough=.7,fat=1.0,house="flat",crate="tac",ground="#B4B49A",path="#CFC8B2",wall="#C3C4BC",wall2="#B5B8B4",roof="#8E9490",trim="#80867F",door="#6C756C",win="#A8BCC2",t1="#93A07A",t2="#82916E",t3="#728264",trunk="#7C6C5C",rock="#A5A69C",far="#B2BEBC",shirt="#4A5638",pants="#3A4030",vest="#A88658",vest2="#C4A272",helm="#A88658",bag="#59663E",bag2="#3E482C",boot="#2A2822",eshirt="#2C3850",evest="#23262C",ehelm="#23262C",epants="#262C3A",eacc="#D2483C",gun="#26282C",gun2="#54585E",gacc="#A88658",cr="#5E6E3E",cr2="#2F3626",crm="#E8B23A",med="#ECEAE2",sky0="#93B6CC",sky1="#E3EAEA"),
 retro=dict(bev=.12,seg=2,smooth=1,tree="ico",rough=.8,fat=1.16,head=1.04,tp=.93,crate="plank",ground="#B9A582",path="#D8C29A",wall="#C2AE90",wall2="#AEB2A8",roof="#7F5648",trim="#7B6A5A",door="#54707E",win="#D8D0A8",t1="#9A9A68",t2="#87905F",t3="#747F58",trunk="#6E5644",rock="#A0958A",far="#BDB6A6",shirt="#3F6A86",pants="#4A4038",vest="#5A4A3E",vest2="#7C6650",helm="#3F5468",bag="#C8962E",bag2="#8A5E22",boot="#2E2824",eshirt="#A83E34",evest="#54302A",ehelm="#442826",epants="#3C2E2A",gun="#3E4044",gun2="#6E7276",gacc="#A8482E",cr="#D09A34",cr2="#7E3026",crm="#E8E0CC",sky0="#9DBBC4",sky1="#F0E2C4"),
 vinyl=dict(bev=.34,seg=5,smooth=1,tree="ball",rough=.48,fat=1.34,head=1.18,simple=1,ground="#BFE3A8",path="#F7E6C4",wall="#FBE3DA",wall2="#DDEBF7",roof="#F2A9A0",trim="#E8CFC4",door="#8FC7D8",win="#BDE8F6",t1="#96D69A",t2="#86CC92",t3="#78C08A",trunk="#C79A7C",rock="#D2D6E0",far="#C4E4E4",shirt="#4AA6F0",pants="#4A5C9A",vest="#5668B4",vest2="#7C90DC",helm="#4A5CA6",bag="#FF9A4A",bag2="#F06A3A",boot="#3E4A80",eshirt="#F0606A",evest="#8A4A82",ehelm="#74407A",epants="#5E3A6A",gun="#4C5A92",gun2="#8A9ACC",gacc="#FFC04A",cr="#FFC23E",cr2="#F07A4A",crm="#FFF4D0",sky0="#8CD0F6",sky1="#E9F7FD"),
 scifi=dict(bev=.10,seg=3,smooth=1,tree="ball",rough=.34,fat=1.04,tp=.92,house="flat",crate="sci",ground="#B9C2CB",path="#D3DAE0",wall="#DCE3E9",wall2="#D2DAE2",roof="#C6D0D9",trim="#8F9CAA",door="#5C6B7C",win="#8FD6E8",conc="#D3DAE0",t1="#B2CBBE",t2="#A6C2B4",t3="#9AB8AA",trunk="#9AA5B0",rock="#AEB8C2",far="#BACBD8",shirt="#39424F",pants="#2B323D",vest="#F2F5F7",vest2="#39424F",helm="#F2F5F7",bag="#E9EDF1",bag2="#46505E",boot="#22272F",eshirt="#3C2A34",evest="#C93A3A",ehelm="#C93A3A",epants="#2A2028",eacc="#FFD0C0",gun="#F2F5F7",gun2="#39424F",gacc="#F2F5F7",cr="#F2F5F7",cr2="#39424F",crm="#FF6A3C",neon="#FF6A3C",sky0="#7DB4E0",sky1="#E6F1F8"),
 voxel=dict(bev=0,seg=1,smooth=0,tree="block",rough=.9,fat=1.12,ground="#9CCB72",path="#E2CB94",wall="#CFD5DC",wall2="#E6D2AC",roof="#B8604E",trim="#8A94A2",door="#7E5E46",win="#8FD2EE",t1="#6DB457",t2="#5FA552",t3="#52964E",trunk="#85603F",rock="#A9AFB8",far="#A5CCB4",shirt="#2468D8",pants="#2A3354",vest="#38446A",vest2="#5C6EA6",helm="#2C365C",bag="#F58A20",bag2="#B8580F",eshirt="#CC343A",evest="#4A2C44",ehelm="#38223A",epants="#30203A",gun="#2C3348",gun2="#65718C",gacc="#F7A92E",cr="#F8B020",cr2="#7E4420",crm="#F2F4F6",sky0="#5CB2F2",sky1="#D2ECFB"))
_v,_c=P['voxel'],P['cel']; P['mix']={**{k:v for k,v in _v.items() if str(v).startswith('#')},**{k:_c[k] for k in('bev','seg','smooth','tree','rough')}}; P=P[ST]
C={**base,**P}; C.setdefault('neon',C['gacc']); FAT=P.get('fat',1); HEAD=P.get('head',1); BEAUTY=ST in('roblox','pbr','white','low','chunky','polish','hand','facet','tac','retro','vinyl','scifi','voxel'); GRAD={'pbr':.8,'paint':.8,'low':1,'chunky':.55,'hand':.9,'retro':.75}.get(ST,0); STRK={'pbr':1,'paint':2,'hand':1.5,'retro':.6}.get(ST,0); BEV,SEG,SMO=P["bev"],P["seg"],P["smooth"]
def srgb(h):
    c=[int(h[i:i+2],16)/255 for i in(1,3,5)]; return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c)
mats={}
def mat(k,cls):
    key=(k,cls)
    if key in mats: return mats[key]
    m=bpy.data.materials.new(k); m.use_nodes=True; nt=m.node_tree; L=nt.links; b=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED"); col=(*srgb(C[k]),1)
    b.inputs["Roughness"].default_value=P["rough"]; b.inputs["Specular IOR Level"].default_value={"roblox":.5,"white":.35,"pbr":.25,"chunky":.3,"polish":.5,"tac":.25,"retro":.25,"vinyl":.4,"scifi":.5}.get(ST,0)
    if ST=="vinyl": b.inputs["Subsurface Weight"].default_value=.12; b.inputs["Subsurface Radius"].default_value=(.25,.16,.12)
    if k=="neon" and "neon" in P: b.inputs["Emission Color"].default_value=col; b.inputs["Emission Strength"].default_value=1.1
    if k in("gun2","crm") and ST in("chunky","tac","retro","polish","scifi"): b.inputs["Metallic"].default_value=.45; b.inputs["Roughness"].default_value=.42
    if k in("gun","gun2","crm") and ST=="pbr": b.inputs["Metallic"].default_value=.35; b.inputs["Roughness"].default_value=.5
    b.inputs["Base Color"].default_value=col
    N=nt.nodes.new
    def mix(f,c1,c2):
        x=N("ShaderNodeMix"); x.data_type="RGBA"; L.new(f,x.inputs[0])
        for s,c in((6,c1),(7,c2)):
            if isinstance(c,tuple): x.inputs[s].default_value=c
            else: L.new(c,x.inputs[s])
        return x.outputs[2]
    if GRAD and cls!="ground":
        g=N("ShaderNodeTexCoord"); sep=N("ShaderNodeSeparateXYZ"); L.new(g.outputs["Generated"],sep.inputs[0])
        r=[c for c in col[:3]]
        if ST=="low": lo=tuple(c*f for c,f in zip(r,(.62,.66,.86)))+(1,); hi=tuple(min(1,c*f+.03) for c,f in zip(r,(1.28,1.2,1.06)))+(1,)
        else: q=GRAD/.8; lo=tuple(c*(1-(1-f)*q) for c,f in zip(r,(.66,.60,.72)))+(1,); hi=tuple(min(1,c*(1+(f-1)*q)+.01) for c,f in zip(r,(1.14,1.1,1.0)))+(1,)
        c=mix(sep.outputs[2],lo,hi)
    else: c=col
    if STRK:
        o=N("ShaderNodeNewGeometry"); n=N("ShaderNodeTexNoise"); sc={"ground":.10,"far":.05,"map":.16}.get(cls,.9); mp=N("ShaderNodeMapping"); L.new(o.outputs["Position"],mp.inputs[0]); mp.inputs[2].default_value=(.4,.7,.5); mp.inputs[3].default_value=(sc,sc*2.6,sc*.9); L.new(mp.outputs[0],n.inputs[0]); n.inputs["Detail"].default_value=1.; n.inputs["Distortion"].default_value=.9
        r=N("ShaderNodeValToRGB"); r.color_ramp.interpolation="EASE"; e=r.color_ramp.elements; e[0].position=.40; e[1].position=.58; amp=({"ground":.035,"map":.045,"far":.03}.get(cls,.06)) *(STRK if STRK<1.6 else 1) if ST!="paint" else ({"ground":.07,"map":.09,"far":.05}.get(cls,.12)); e[0].color=(1-amp,1-amp*1.1,1-amp*.6,1); e[1].color=(1+amp*.6,1+amp*.55,1+amp*.3,1); L.new(n.outputs[0],r.inputs[0])
        mu=N("ShaderNodeMix"); mu.data_type="RGBA"; mu.blend_type="MULTIPLY"; mu.inputs[0].default_value=1; L.new(r.outputs[0],mu.inputs[7])
        if isinstance(c,tuple): mu.inputs[6].default_value=c
        else: L.new(c,mu.inputs[6])
        c=mu.outputs[2]
    if not isinstance(c,tuple): L.new(c,b.inputs["Base Color"])
    mats[key]=m; return m
CUR=[Matrix()]; CLS=["map"]
def emit(me,M,k,bev,smooth=None,angle=False):
    o=bpy.data.objects.new(k,me); S.collection.objects.link(o); o.matrix_world=CUR[-1]@M; me.materials.append(mat(k,CLS[-1])); o["cls"]=CLS[-1]
    sm=SMO if smooth is None else smooth
    if sm:
        for p in me.polygons: p.use_smooth=True
    if bev>0:
        m=o.modifiers.new("b","BEVEL"); m.width=bev; m.segments=SEG; m.limit_method="ANGLE"; m.angle_limit=math.radians(40)
        if sm: w=o.modifiers.new("w","WEIGHTED_NORMAL"); w.keep_sharp=True
    return o
VOX=[]
def vrec(kind,dim,M,k):
    fr=CUR[1] if len(CUR)>1 else Matrix(); VOX.append((id(fr),fr,kind,dim,fr.inverted()@CUR[-1]@M,k,CLS[-1]))
def voxelise():
    import numpy as np
    from collections import OrderedDict
    gr=OrderedDict()
    for v in VOX: gr.setdefault(v[0],[]).append(v)
    for g in gr.values():
        fr=g[0][1]; sc=fr.to_scale().x; hero=g[0][6] in("char","loot"); vs=((.24 if VIEW=="kit" else .19) if hero else .62)/sc
        pts=[]
        for _,_,kind,d,M,k,c in g: pts+=[M@Vector((a*d[0],b*d[1],e*d[2])) for a in(-1,1) for b in(-1,1) for e in(-1,1)]
        lo=np.floor(np.min(pts,0)/vs-1); n=(np.ceil(np.max(pts,0)/vs+1)-lo).astype(int); lab=-np.ones(n,int); keys=[]
        ax=[(lo[i]+np.arange(n[i])+.5)*vs for i in range(3)]; X,Y,Z=np.meshgrid(*ax,indexing="ij"); Pp=np.stack([X,Y,Z,np.ones_like(X)],-1)
        for _,_,kind,d,M,k,c in g:
            if (k,c) not in keys: keys.append((k,c))
            q=Pp@np.array(M.inverted()).T; h=[max(d[i],vs*.52) for i in range(3)]; t=np.clip((q[...,2]+h[2])/(2*h[2]),0,1); zok=np.abs(q[...,2])<=h[2]
            if kind=="box": tx,ty,sx,sy=d[3:]; ins=zok&(np.abs(q[...,0]-sx*t)<=np.maximum(h[0]*(1+(tx-1)*t),vs*.5))&(np.abs(q[...,1]-sy*t)<=np.maximum(h[1]*(1+(ty-1)*t),vs*.5))
            elif kind=="cyl": r2=d[3]; ins=zok&(np.hypot(q[...,0],q[...,1])<=np.maximum(h[0]+(r2-h[0])*t,vs*.72))
            else: ins=((q[...,0]/h[0])**2+(q[...,1]/h[1])**2+(q[...,2]/h[2])**2<=1)&(q[...,2]>=d[3]*h[2])
            lab[ins]=keys.index((k,c))
        for ki,(k,c) in enumerate(keys):
            V=[];F=[]
            for a in range(3):
                for s in(-1,1):
                    nb=np.roll(lab,-s,axis=a); idx=np.argwhere((lab==ki)&(nb<0)); u,w=[(1,2),(2,0),(0,1)][a]
                    for p in idx:
                        b=(lo+p).astype(float); b[a]+=(s>0); cs=[]
                        for du,dw in((0,0),(1,0),(1,1),(0,1)) if s>0 else((0,0),(0,1),(1,1),(1,0)): e=b.copy(); e[u]+=du; e[w]+=dw; cs.append(tuple(e*vs))
                        F.append(tuple(range(len(V),len(V)+4))); V+=cs
            if V:
                me=bpy.data.meshes.new(k); me.from_pydata(V,[],F); me.update(); o=bpy.data.objects.new(k,me); S.collection.objects.link(o); o.matrix_world=fr; me.materials.append(mat(k,c)); o["cls"]=c
def box(sz,loc,k,rot=(0,0,0),bev=None,top=(1,1),sh=(0,0)):
    if top==(1,1) and P.get('tp') and CLS[-1] in('char','loot') and min(sz)>.25: top=(P['tp'],P['tp'])
    if ST=='voxel' and CLS[-1] not in('ground','far'): return vrec('box',(sz[0]/2,sz[1]/2,sz[2]/2,*top,*sh),T(loc)@Euler([math.radians(a) for a in rot]).to_matrix().to_4x4(),k)
    x,y,z=[s/2 for s in sz]; v=[(-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z)]+[(a*x*top[0]+sh[0],b*y*top[1]+sh[1],z) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))]
    me=bpy.data.meshes.new(k); me.from_pydata(v,[],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]); me.update()
    b=BEV if bev is None else bev; return emit(me,T(loc)@Euler([math.radians(a) for a in rot]).to_matrix().to_4x4(),k,min(b,min(sz)*.38))
def cyl(r,h,loc,k,rot=(0,0,0),r2=None,v=None,bev=None):
    if ST=='voxel' and CLS[-1] not in('ground','far'): return vrec('cyl',(r,r,h/2,r if r2 is None else r2),T(loc)@Euler([math.radians(a) for a in rot]).to_matrix().to_4x4(),k)
    if P.get('cv') and v is None: v=P['cv']
    bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=v or (20 if SMO else {"roblox":16,"white":20}.get(ST,8)),radius1=r,radius2=r if r2 is None else r2,depth=h); me=bpy.data.meshes.new(k); bm.to_mesh(me); bm.free()
    return emit(me,T(loc)@Euler([math.radians(a) for a in rot]).to_matrix().to_4x4(),k,min((BEV if bev is None else bev),r*.35,h*.35))
def ball(sz,loc,k,sub=None,jit=0,rot=(0,0,0),smooth=None,cut=None):
    if ST=='voxel': return vrec('ball',(*sz,-9 if cut is None else cut),T(loc)@Euler([math.radians(a) for a in rot]).to_matrix().to_4x4(),k)
    if ST=='facet' and sub is None: sub=1; jit=.03
    bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub or (4 if SMO else 2),radius=1)
    rr=random.Random(hash((round(loc[0],2),round(loc[1],2),k))&0xffff)
    for v in bm.verts: v.co*=1+rr.uniform(-jit,jit)
    if cut is not None:
        for v in bm.verts: v.co.z=max(v.co.z,cut)
    me=bpy.data.meshes.new(k); bm.to_mesh(me); bm.free()
    return emit(me,T(loc)@Euler([math.radians(a) for a in rot]).to_matrix().to_4x4()@Matrix.Diagonal((*sz,1)),k,0,smooth)
class at:
    def __init__(s,M,cls=None): s.M=M; s.c=cls
    def __enter__(s): CUR.append(CUR[-1]@s.M); CLS.append(s.c or CLS[-1])
    def __exit__(s,*a): CUR.pop(); CLS.pop()
blocky=ST in("roblox","pixel","voxel")
# --- bộ đồ mẫu (tự vẽ, nòng súng hướng -Y, gốc ở tay cầm) ---
def gun(e=False):
    with at(Matrix.Diagonal((FAT*(1.12 if FAT>1.1 else 1),1/(FAT**.35),FAT,1))): gun_(e)
def gun_(e=False):
    if ST=="scifi":
        a="neon" if not e else "eacc"
        box((.34,2.1,.40),(0,-.55,.40),"gun" if not e else "evest",top=(.72,.9)); box((.28,1.5,.26),(0,-.55,.10),"gun2",top=(1,1)); box((.355,1.1,.05),(0,-.75,.36),a,bev=.01)
        box((.26,.95,.26),(0,-1.95,.30),"gun2",top=(.8,1)); cyl(.12,.42,(0,-2.55,.30),"gun",(90,0,0)); cyl(.07,.46,(0,-2.56,.30),a,(90,0,0),bev=0)
        box((.22,.34,.74),(0,.16,-.22),"gun2",(-18,0,0),top=(1,1)); box((.24,.42,.62),(0,-.72,-.24),"gun" if not e else "evest",(10,0,0),top=(1,1))
        box((.24,.5,.2),(0,.62,.36),"gun2"); box((.30,.72,.46),(0,1.08,.28),"gun" if not e else "evest",top=(.8,.9)); box((.12,.5,.14),(0,-.35,.68),"gun2"); box((.2,.36,.22),(0,-.35,.84),"gun2"); box((.14,.38,.12),(0,-.35,.85),a,bev=.01); return
    a="gacc" if not e else "eacc"
    box((.30,1.35,.42),(0,-.35,.32),"gun"); box((.24,1.0,.16),(0,-.4,.60),"gun2"); box((.34,1.0,.38),(0,-1.45,.34),a if ST not in("white",) else "gun2",top=(.8,1))
    cyl(.085,1.0,(0,-2.35,.36),"gun2",(90,0,0)); cyl(.14,.34,(0,-2.85,.36),"gun",(90,0,0))
    box((.22,.34,.72),(0,.12,-.16),"gun",(-16,0,0),top=(1,.85)); box((.22,.46,.95),(0,-.62,-.28),"gun2",(14,0,0)); box((.235,.48,.16),(0,-.51,-.68),a,(14,0,0),bev=.03)
    box((.2,.5,.22),(0,.52,.36),"gun2"); box((.28,.75,.52),(0,1.05,.24),a if ST not in("white",) else "gun",top=(1,.92)); box((.3,.16,.60),(0,1.46,.22),"gun")
    
    if P.get("simple"): box((.2,.3,.2),(0,-.2,.72),"gun"); box((.16,.16,.22),(0,-1.75,.60),a); return
    if ST=="tac":
        for i in range(5): box((.18,.09,.07),(0,-1.05-i*.18,.56),"gun",bev=.01)
        box((.12,.34,.42),(0,-1.45,.02),"gun",(8,0,0)); box((.12,.42,.12),(.2,-1.5,.36),"gun2",bev=.02)
    box((.16,.55,.12),(0,-.35,.74),"gun",bev=.03); cyl(.15,.62,(0,-.35,.93),"gun",(90,0,0)); cyl(.115,.64,(0,-.35,.93),"win",(90,0,0),bev=0); box((.08,.14,.22),(0,-1.85,.62),"gun",bev=.02)
def vest(e=False):
    v="evest" if e else "vest"; v2="eshirt" if e else "vest2"; a="eacc" if e else "gacc"
    for s in(-1,1):
        box((1.72,.34,1.5),(0,s*.62,3.08),v,top=(.86,1)); box((.42,1.45,.22),(s*.58,0,3.98),v)
        box((.3,1.0,.62),(s*1.05,0,2.72),v)
    box((1.15,.16,.62),(0,-.84,3.42),v2)
    for x in(-.52,0,.52): box((.44,.28,.62),(x,-.90,2.66),v2,top=(.92,1)); box((.46,.30,.18),(x,-.92,2.93),v,bev=.03)
    box((.42,.06,.2),(.28,-.94,3.52),a,bev=.02)
def helmet(e=False):
    with at(T((0,0,4.62))@SC(HEAD)@T((0,0,-4.62))): helmet_(e)
def helmet_(e=False):
    h="ehelm" if e else "helm"; a="eacc" if e else "gacc"
    if blocky: box((1.42,1.5,.86),(0,.03,5.02),h,top=(.82,.82),bev=.1)
    else: ball((.80,.88,.80),(0,.04,4.72),h,cut=-.12,sub=2 if ST=="facet" else None)
    box((1.36,.36,.16),(0,-.82,4.78),h); box((1.02,.2,.34),(0,-.78,4.98 if not e else 4.62),a if e else "gun2",bev=.05)
    for s in(-1,1): cyl(.26,.22,(s*.78,.04,4.52),"gun2",(0,90,0))
    box((.3,.5,.1),(0,-.02,5.50 if not blocky else 5.46),a,bev=.02)
def bag():
    box((1.5,.82,1.72),(0,1.18,3.0),"bag",top=(.86,.85)); box((1.1,.34,.78),(0,1.70,2.66),"bag2",top=(.92,.8)); box((1.3,.86,.34),(0,1.2,3.86),"bag2",top=(.85,.85)); cyl(.24,1.5,(0,1.25,2.02),"vest2",(0,90,0))
    for s in(-1,1): box((.16,.06,1.0),(s*.5,1.66,3.42),"vest",(6,0,0),bev=.02); box((.24,.5,.8),(s*.84,1.2,2.7),"bag2")
    box((.44,.05,.16),(0,1.9,2.78),"neon" if "neon" in P else "crm",bev=.02)
def body(e=False):
    sh,pa=("eshirt","epants") if e else("shirt","pants"); bb=.08 if ST=="roblox" else (0 if ST in('facet','voxel') else max(BEV,.12) if ST!='tac' else .07)
    box((1.9,.95,1.55),(0,0,3.2),sh,bev=bb); box((1.86,.93,.45),(0,0,2.2),pa,bev=.05); 
    if ST=="roblox": cyl(.62,1.15,(0,0,4.62),"skin",v=20,bev=.16)
    else: box((1.08*HEAD,1.08*HEAD,1.14*HEAD),(0,0,4.6),"skin",bev=.26 if SEG>1 or ST not in("facet","voxel") else .02)
    for s in(1,-1): box((.90,.93,1.15),(s*.49,0,1.42),pa,bev=bb); box((.94,1.0,.72),(s*.49,-.03,.40),"boot",bev=bb)
    for s in(1,-1): box((.12,.04,.2),(s*.24,-.55,4.62),"boot",bev=.01)
    def limb(a,b,w,k):
        a,b=Vector(a),Vector(b); d=b-a; q=d.to_track_quat("Z","Y").to_matrix().to_4x4()
        with at(T((a+b)/2)@q): box((w,w,d.length),(0,0,0),k,bev=bb)
    limb((-1.32,.12,3.72),(-1.72,-.62,3.02),.76,sh); limb((-1.72,-.5,3.0),(-1.3,-1.5,3.3),.66,"skin"); limb((1.32,.1,3.72),(1.05,-1.25,3.12),.76,sh); limb((1.1,-1.1,3.1),(-.75,-2.65,3.5),.62,"skin")
def person(x,y,rz,e=False,b=False):
    with at(T((x,y,0))@RZ(rz),"char"):
        body(e); vest(e); helmet(e)
        if b: bag()
        with at(T((-1.25,-1.45,3.45))): gun(e)
def crate(s=1):
    cv=P.get("crate")
    if cv=="plank":
        for z in(.36,.80,1.24): box((3.0,2.0,.42),(0,0,z),"cr",top=(1,1),bev=.05)
        box((3.2,2.2,.36),(0,0,1.66),"cr",top=(.94,.9))
        for x in(-1.42,1.42):
            for y in(-.95,.95): box((.36,.32,1.5),(x,y,.76),"cr2",bev=.05,top=(1,1))
        for x in(-.7,.7): box((.3,2.3,.44),(x,0,1.68),"cr2",bev=.05,top=(1,.93))
        box((.62,.18,.6),(0,-1.08,1.36),"crm",bev=.06); box((.16,.1,.24),(0,-1.18,1.3),"cr2",bev=.02,top=(1,1)); return
    if cv=="tac":
        box((3.1,2.0,1.35),(0,0,.72),"cr"); box((3.2,2.1,.42),(0,0,1.62),"cr",top=(.95,.93)); box((3.14,2.04,.08),(0,0,1.38),"cr2",bev=0)
        for x in(-1.15,-.4,.4,1.15): box((.16,2.12,1.2),(x,0,.72),"cr2",bev=.03)
        for x in(-.78,.78): box((.34,.12,.42),(x,-1.05,1.4),"gun2",bev=.02)
        box((.9,.04,.28),(0,-1.09,.8),"crm",bev=.01)
        for s in(-1,1): box((.12,.8,.16),(s*1.62,0,1.1),"gun",bev=.02)
        return
    if cv=="sci":
        box((3.0,2.0,.8),(0,0,.5),"cr",top=(1.04,1.04)); box((3.0,2.0,.16),(0,0,.98),"cr2",top=(1,1),bev=.02); box((3.12,2.08,.9),(0,0,1.5),"cr",top=(.86,.80))
        for x in(-1.2,1.2): box((.46,2.14,1.7),(x,0,.92),"cr2",top=(.9,.92))
        box((1.5,.06,.09),(0,-1.06,.98),"neon",bev=.01,top=(1,1)); box((.5,.14,.36),(0,-1.03,1.36),"cr2",bev=.04); box((.26,.06,.1),(0,-1.10,1.38),"neon",bev=.01,top=(1,1)); return
    box((3.0,2.0,1.5),(0,0,.80),"cr"); box((3.14,2.14,.42),(0,0,1.72),"cr",top=(.93,.9))
    for x in(-1.05,1.05): box((.34,2.2,1.98),(x,0,.99),"cr2",bev=.04)
    box((3.2,2.2,.2),(0,0,.1),"cr2",bev=.04); box((.5,.14,.44),(0,-1.08,1.44),"crm",bev=.04)
    for s in(-1,1): box((.1,.7,.16),(s*1.56,0,1.1),"cr2",bev=.03)
def med():
    box((1.5,.7,1.1),(0,0,.55),"med"); box((.24,.06,.72),(0,-.36,.55),"medx",bev=.01); box((.72,.075,.24),(0,-.36,.55),"medx",bev=.01); box((.6,.16,.12),(0,0,1.26),"cr2",bev=.03)
    for s in(-1,1): box((.12,.16,.24),(s*.26,0,1.17),"cr2",bev=.02)
def gem():
    cyl(.52,.14,(0,0,.07),"gold",v=8); cyl(.12,.45,(0,0,1.02),"gem",r2=.52,v=6,bev=0); cyl(.52,.24,(0,0,1.36),"gem",r2=.34,v=6,bev=0); cyl(.08,.75,(0,0,.45),"gold",v=8,bev=0)
# --- cảnh vật ---
def tree(x,y,s,r=0):
    with at(T((x,y,0))@RZ(r)@SC(s),"map"):
        k=P["tree"]
        if k=="block":
            box((1.0,1.0,4),(0,0,2),"trunk")
            for z,w,h,c in((4.6,5.4,1.9,"t3"),(6.3,4.2,1.7,"t2"),(7.8,2.8,1.5,"t1")): box((w,w,h),(0,0,z),c,bev=.12)
        elif k=="cone":
            cyl(.55,2.4,(0,0,1.2),"trunk",r2=.4,v=6)
            for z,w,h,c in((3.4,2.9,3.2,"t3"),(5.6,2.3,3.0,"t2"),(7.8,1.6,3.0,"t1")): cyl(w,h,(0,0,z),c,r2=w*.22,v=7,rot=(0,0,z*20))
        else:
            cyl(.6,4.2,(0,0,2.1),"trunk",r2=.38,v=None if k!="ico" else 6)
            L=[(0,0,6.6,2.7,"t2"),(1.7,.4,5.6,1.9,"t3"),(-1.6,-.5,5.5,2.0,"t3"),(.4,-1.5,5.7,1.8,"t2"),(-.3,.5,8.4,1.9,"t1")]
            if k=="ball": L=[(0,0,6.6,3.0,"t2")]
            for a,b,z,w,c in L: ball((w,w,w*.86),(a,b,z),c,sub={"puff":4,"ball":4,"ico":1}[k],jit=.16 if k=="ico" else 0)
def rock(x,y,s,r):
    with at(T((x,y,0))@RZ(r)@SC(s),"map"):
        if ST in("roblox","white"): box((3.2,2.4,2.0),(0,0,.9),"rock",(0,6,0),top=(.8,.8),bev=.2); box((1.6,1.5,1.1),(1.9,-.6,.5),"rock",bev=.15)
        else: ball((2.1,1.6,1.5),(0,0,.7),"rock",sub=2 if not SMO else 3,jit=.10 if not SMO else .03); ball((1.0,.9,.8),(1.9,-.7,.3),"rock",sub=2,jit=.08 if not SMO else .02)
def house(x,y,w,d,h,rz,wall):
    with at(T((x,y,0))@RZ(rz),"map"):
        box((w,d,h),(0,0,h/2),wall,bev=.08); box((w+.3,d+.3,.7),(0,0,.35),"trim",bev=.05); f=d/2
        if ST=="white" or P.get("house")=="flat": box((w+.8,d+.8,.6),(0,0,h+.2),"roof",bev=.05); box((w*.4,d*.5,1.8),(w*.15,0,h+1.1),wall,bev=.05)
        else:
            t=.42
            for s in(1,-1): box((w+1.4,d/2/math.cos(t)+.7,.4),(0,s*(d/4+.1),h+d/4*math.tan(t)+.12),"roof",(-s*math.degrees(t),0,0),bev=.08)
            hh=d/2*math.tan(t)
            for s in(1,-1):
                me=bpy.data.meshes.new("g"); me.from_pydata([(s*(w/2-.02),-d/2,h-.1),(s*(w/2-.02),d/2,h-.1),(s*(w/2-.02),0,h+hh)],[],[(0,1,2)]); emit(me,Matrix(),wall,0,0)
        box((3.4,.3,5.2),(-w*.18,f+.05,2.6),"trim",bev=.05); box((2.8,.3,4.7),(-w*.18,f+.2,2.4),"door",bev=.04)
        for wx in(.2,.38): box((2.2,.3,2.2),(w*wx,f+.05,4.2),"trim",bev=.04); box((1.7,.3,1.7),(w*wx,f+.14,4.2),"win",bev=.02)
def barrier(x,y,rz):
    with at(T((x,y,0))@RZ(rz),"map"): box((4.2,1.5,.7),(0,0,.35),"conc"); box((4.2,1.1,1.9),(0,0,1.5),"conc",top=(1,.5))

import numpy as np, json, os
from PIL import Image
os.makedirs(RA,exist_ok=True)
C["cloud"]="#FFFFFF"
SW=[k for k in C if k not in("sky0","sky1") and isinstance(C[k],str) and C[k].startswith("#")]+["ink"]; C["ink"]="#20243A"; N=64; PX=16; assert len(SW)<=N; print("mau",len(SW))
def px(h): return np.array([int(h[i:i+2],16)/255 for i in(1,3,5)])
im=np.zeros((512,N*PX,3)); HERO=set("skin shirt pants vest vest2 helm bag bag2 boot eshirt epants evest ehelm eacc gun gun2 gacc cr cr2 crm med medx gem gold neon".split())
for i,k in enumerate(SW):
    b=px(C[k]); g=b@[.3,.59,.11]; b=np.clip(g+(b-g)*(1.22 if k in HERO else 1.0),0,1)
    hi=b+(1-b)*(np.array([.20,.17,.10]) if k in HERO else np.array([.12,.11,.06])); lo=b*np.array([.62,.63,.80])
    if k=="ink": hi=lo=b
    if k=="cloud": hi=b; lo=np.array([.80,.90,.98])
    im[:170,i*PX:(i+1)*PX]=hi; im[170:340,i*PX:(i+1)*PX]=b; im[340:,i*PX:(i+1)*PX]=lo   # hàng trên = v cao
Image.fromarray((np.clip(im,0,1)*255).round().astype(np.uint8)).save(RA+"/../bang-mau.png")
img=bpy.data.images.load(RA+"/../bang-mau.png"); PM=bpy.data.materials.new("BangMau"); PM.use_nodes=True; nt=PM.node_tree; b=next(n for n in nt.nodes if n.type=="BSDF_PRINCIPLED"); t=nt.nodes.new("ShaderNodeTexImage"); t.image=img; nt.links.new(t.outputs[0],b.inputs["Base Color"]); b.inputs["Roughness"].default_value=1
def vmap(nz): # 3 nấc: trên sáng, hông giữa, dưới tối
    return np.interp(nz,[-1,-.30,.50,1],[.05,.336,.668,.95])
def rb(v): return [round(-v[0],4),round(v[2],4),round(v[1],4)]
def bake(name,fn,cls,th):
    CUR[:]=[Matrix()]; CLS[:]=[cls]; old=set(S.objects)
    fn(); bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get()
    V=[];F=[];UV=[];NL=[]; SV=[];SF=[]
    balls=[(o.matrix_world.inverted(),) for o in S.objects if o not in old and o.name.startswith(("t1","t2","t3")) and name.startswith("cay")]
    for o in [o for o in S.objects if o not in old]:
        e=o.evaluated_get(dg); me=e.to_mesh(); me.calc_loop_triangles(); M=o.matrix_world; R=M.to_3x3().inverted().transposed(); k=o.name.split(".")[0]; u=(SW.index(k)+.5)/N
        base=len(V); co=[M@v.co for v in me.vertices]; V+=co; ln=[(R@Vector(n.vector)).normalized() for n in me.corner_normals]
        keepf=[]
        for tr in me.loop_triangles:
            if balls and k in("t1","t2","t3"):
                mi=o.matrix_world.inverted(); inside=False
                for (m2,) in balls:
                    if all(abs(a-b)<1e-6 for r1,r2 in zip(m2,mi) for a,b in zip(r1,r2)): continue
                    if all((m2@co[i]).length<.985 for i in tr.vertices): inside=True;break
                if inside: continue
            keepf.append(tr.vertices[:]); F.append([base+i for i in tr.vertices]); 
            for l in tr.loops: UV.append((u,float(vmap(ln[l].z)))); NL.append(ln[l])
        if th>0:
            # vỏ viền: gộp đỉnh trùng, đẩy ra theo pháp tuyến, lật mặt
            key={};idx=[];pos=[];nn=[]
            for c in co:
                q=(round(c.x,3),round(c.y,3),round(c.z,3))
                if q not in key: key[q]=len(pos); pos.append(c); nn.append(Vector())
                idx.append(key[q])
            for f in keepf:
                a,b_,c_=[co[i] for i in f]; n=(b_-a).cross(c_-a)
                if n.length<1e-9: continue
                n.normalize()
                for i,(p,q1,q2) in zip(f,((a,b_,c_),(b_,c_,a),(c_,a,b_))): nn[idx[i]]+=n*max((q1-p).angle(q2-p,0),0)
            sb=len(SV); SV+=[p+(n.normalized() if n.length>1e-9 else n)*th for p,n in zip(pos,nn)]; SF+=[[sb+idx[i] for i in reversed(f)] for f in keepf if len({idx[i] for i in f})==3]
        e.to_mesh_clear()
    for o in [o for o in S.objects if o not in old]: bpy.data.objects.remove(o)
    out=[]
    def mk(nm,V,F,UV,NL):
        me=bpy.data.meshes.new(nm); me.from_pydata(V,[],F); ul=me.uv_layers.new(name="UV"); ul.data.foreach_set("uv",np.array(UV,np.float32).ravel()); me.materials.append(PM); me.polygons.foreach_set("use_smooth",[True]*len(F))
        if NL: me.normals_split_custom_set([tuple(n) for n in NL])
        o=bpy.data.objects.new(nm,me); S.collection.objects.link(o); A=np.array([tuple(v) for v in V])[np.unique(np.array(F))]; mn,mx=A.min(0),A.max(0); out.append((o,dict(name=nm,size=[round(float(x),4) for x in (mx-mn)[[0,2,1]]],center=rb((mn+mx)/2),tris=len(F))))
    mk(name,V,F,UV,NL)
    if th>0: iu=(SW.index("ink")+.5)/N; mk(name+"_Vien",SV,SF,[(iu,.5)]*(3*len(SF)),None)
    bpy.ops.object.select_all(action="DESELECT")
    for o,_ in out: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=f"{RA}/{name}.fbx",use_selection=True,object_types={"MESH"},apply_unit_scale=True,apply_scale_options="FBX_SCALE_UNITS",axis_forward="Z",axis_up="Y",path_mode="COPY",embed_textures=True,mesh_smooth_type="FACE",use_mesh_modifiers=True,add_leaf_bones=False,bake_anim=False)
    if len(sys.argv)<3:
        for o,_ in out: bpy.data.objects.remove(o)
    return [d for _,d in out]
_ball=ball
def ball3(sz,loc,k,sub=None,**kw): return _ball(sz,loc,k,sub=(4 if sub is None else 3) if sub in(None,4) else sub,**kw)
globals()["ball"]=ball3
def one(sz,k,bev,eyes=False):
    def f():
        box(sz,(0,0,0),k,bev=bev)
        if eyes:
            for s in(1,-1): box((.12,.04,.2),(s*.24,-.55,.02),"boot",bev=.01)
    return f
def may():
    for x,y,z,r in((0,0,0,5),(5.5,.5,-.6,3.8),(-5.5,-.4,-.4,4.1),(9.6,0,-1.3,2.5),(-9.8,.3,-1.2,2.7),(2.2,-1.6,1.6,3.6)): ball((r,r*.75,r*.72),(x,y,z),"cloud",sub=3)
MK={"nha_a":(lambda:house(0,0,19,12,7.5,0,"wall"),"map",.09),"nha_b":(lambda:house(0,0,20,12,7,0,"wall2"),"map",.09),"cay":(lambda:tree(0,0,1),"map",.09),"da":(lambda:rock(0,0,1,0),"map",.08),"rao":(lambda:barrier(0,0,0),"map",.07),
 "nui":(lambda:cyl(19,20,(0,0,9),"far",r2=4,v=20,bev=0),"far",0),"hom":(crate,"loot",.075),"tui_y_te":(med,"loot",.065),
 "sung":(gun,"char",.05),"sung_dich":(lambda:gun(True),"char",.05),"giap":(vest,"char",.065),"giap_dich":(lambda:vest(True),"char",.065),"mu":(helmet,"char",.065),"mu_dich":(lambda:helmet(True),"char",.065),"balo":(bag,"char",.065),"nguoi":(body,"char",.065),"nguoi_dich":(lambda:body(True),"char",.065),"may":(may,"far",0),
 "p_dau":(one((1.12,1.12,1.16),"skin",.26,True),"char",.065),"p_than":(one((1.92,.96,1.62),"shirt",.14),"char",.065),"p_hong":(one((1.88,.94,.5),"pants",.06),"char",.065),
 "p_tay1":(one((.84,.84,1.3),"shirt",.16),"char",.065),"p_tay2":(one((.74,.74,1.2),"skin",.15),"char",.065),"p_ban_tay":(one((.7,.7,.42),"skin",.13),"char",.065),
 "p_dui":(one((.92,.94,1.34),"pants",.15),"char",.065),"p_chan":(one((.88,.92,1.2),"pants",.14),"char",.065),"p_ban_chan":(one((.94,1.12,.5),"boot",.13),"char",.065)}
info={k:bake(k,*v) for k,v in MK.items()}
json.dump(info,open(RA+"/so-do.json","w"),indent=1)
for k,v in info.items(): print(k,[(d["tris"],d["size"]) for d in v])

# bầu trời phẳng màu: tính theo góc cao nên sáu mặt khớp nhau
a,b=px(C["sky0"]),px(C["sky1"]); G=256; q=(np.arange(G)+.5)/G*2-1; U,W=np.meshgrid(q,q)
def sky(el): t=np.clip(el/.9,0,1)[...,None]**.6; return b*(1-t)+a*t
for n,el in(("troi_ben",np.arctan2(-W,np.sqrt(1+U*U))),("troi_tren",np.arctan2(1,np.sqrt(U*U+W*W))),("troi_duoi",-np.ones((G,G)))): Image.fromarray((sky(el)*255).round().astype(np.uint8)).save(f"{RA}/{n}.png")

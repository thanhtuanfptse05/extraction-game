"""Vật liệu của bản nét, dùng khi in chi tiết sang bản nhẹ (in_chi_tiet.py) và khi chụp bản nét. Mã chất dùng chung với vat_lieu.py, kể cả mã riêng R_... của khẩu.
Mỗi chất: màu nền, loang nhẹ, khe tối, mép mòn sáng, độ nhám không đều. Mã chỉ có ở bản nét: T ốc thép, R cao su, V vạch trắng, E tâm ngắm phát sáng, E2 sợi quang đỏ."""
import bpy,vat_lieu
from vat_lieu import lin
# màu nền, độ kim loại, nhám từ..tới, mòn mép, hạt bề mặt
THEP=dict(O=('444545',.68,.31,.47,.6,.10),S=('55585C',.76,.3,.46,.6,.07),H=('4E5154',.62,.36,.5,.6,.10),A=('74797C',.72,.34,.48,.55,.08),P=('A9ACB1',.85,.24,.36,.4,.04),T=('77797B',.9,.26,.4,.6,.04),C=('B08A3E',.9,.28,.36,.3,.03))
NHUA=dict(N=('2E3032',.52,.68,'6E6E6A',.12),R=('202122',.66,.78,None,.12))
def chat(ma):
    m=bpy.data.materials.new('net_'+ma);m.use_nodes=True;nt=m.node_tree;L=nt.links.new;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
    def N(tp,**d):
        n=nt.nodes.new(tp)
        for a,v in d.items(): setattr(n,a,v)
        return n
    def khoang(v,lo,hi,a,c):
        r=N('ShaderNodeMapRange');[setattr(r.inputs[i+1],'default_value',q) for i,q in enumerate((lo,hi,a,c))];L(v,r.inputs[0]);return r.outputs[0]
    def nh(tl,lo,hi,a,c,det=4,meo=0.):
        """Nhiễu trong khoảng lo..hi kéo thành a..c; tl là một số hoặc ba số (kéo dài theo trục)."""
        g=N('ShaderNodeTexCoord');p=N('ShaderNodeMapping');p.inputs['Scale'].default_value=tl if isinstance(tl,tuple) else (tl,)*3;n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=1;n.inputs['Detail'].default_value=det;n.inputs['Distortion'].default_value=meo
        L(g.outputs['Object'],p.inputs[0]);L(p.outputs[0],n.inputs['Vector']);return khoang(n.outputs[0],lo,hi,a,c)
    def mix(a,c,f):
        x=N('ShaderNodeMix',data_type='RGBA')
        for i,v in((0,f),(6,a),(7,c)):
            if isinstance(v,(list,tuple)): x.inputs[i].default_value=(*v,1)
            elif isinstance(v,(int,float)): x.inputs[i].default_value=v
            else: L(v,x.inputs[i])
        return x.outputs[2]
    def mon(kc,toi):          # mép mòn: chỗ pháp tuyến bo lệch khỏi pháp tuyến mặt, đứt quãng theo nhiễu
        bv=N('ShaderNodeBevel',samples=6);bv.inputs['Radius'].default_value=kc;g=N('ShaderNodeNewGeometry');d=N('ShaderNodeVectorMath',operation='DOT_PRODUCT');L(bv.outputs[0],d.inputs[0]);L(g.outputs['Normal'],d.inputs[1])
        k=N('ShaderNodeMath',operation='MULTIPLY');L(khoang(d.outputs['Value'],.996,.93,0,1),k.inputs[0]);L(nh(14,.4,.62,.15*toi,toi),k.inputs[1]);return k.outputs[0]
    def khe(kc):
        a=N('ShaderNodeAmbientOcclusion',samples=6);a.inputs['Distance'].default_value=kc;return khoang(a.outputs['AO'],.35,.95,1,0)
    def hat(tl,cao):
        g=N('ShaderNodeTexCoord');n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=tl;n.inputs['Detail'].default_value=2;L(g.outputs['Object'],n.inputs['Vector']);u=N('ShaderNodeBump');u.inputs['Strength'].default_value=cao;u.inputs['Distance'].default_value=.002;L(n.outputs[0],u.inputs['Height']);L(u.outputs[0],b.inputs['Normal'])
    def dat(mau,kim,nham=None): 
        if mau is not None: L(mau,b.inputs['Base Color'])
        b.inputs['Metallic'].default_value=kim
        if nham is not None: b.inputs['Roughness'].default_value=nham
    vl=vat_lieu.VAT_LIEU.get(ma,{});kieu=vl.get('kieu')
    if ma in THEP or kieu=='thep':
        h,kim,n1,n2,mm,ht=THEP.get(ma) or (vl['mau'],.6,.38,.54,.45,.08);c0=lin(h);c=mix(c0,[v*.72 for v in c0],nh(2.2,.35,.7,0,1));c=mix(c,[v*.35 for v in c0],khe(.06));c=mix(c,lin('B4B6B6') if ma!='C' else lin('E2C27A'),mon(.012,mm))
        dat(c,kim);L(nh(5,.3,.7,n1,n2),b.inputs['Roughness']);hat(190,ht)
    elif ma in('G','G2') or kieu=='go':      # gỗ óc chó: loang đậm nhạt theo mảng, vân mảnh chạy dọc, khe sẫm, mép sáng ấm
        a,c2=lin(vl['mau']),lin(vl['mau2']);c=mix(a,c2,nh((.5,2.2,2.2),.3,.72,0,1,3,.6));c=mix(c,[v*.55 for v in a],nh((.35,9,9),.5,.72,0,.75,3,1.2));c=mix(c,[v*1.3 for v in c2],nh((.8,3,3),.55,.85,0,.6,2,.4))
        c=mix(c,[v*.35 for v in a],khe(.08));c=mix(c,lin('A9714A') if ma!='G2' else c2,mon(.014,.5));dat(c,0);L(nh((1,6,6),.3,.7,.5,.66),b.inputs['Roughness']);hat(120,.08)
    elif ma in NHUA or kieu=='nhua':
        h,n1,n2,sang,ht=NHUA.get(ma) or (vl['mau'],.55,.7,None,.12);c0=lin(h);c=mix(c0,lin(vl['mau2']),nh(.9,.48,.52,0,1,2)) if 'mau2' in vl else mix(c0,[v*.8 for v in c0],nh(2.2,.35,.7,0,1))
        c=mix(c,[v*.4 for v in c0],khe(.06));c=mix(c,lin(sang) if sang else [min(1,v*1.8) for v in c0],mon(.012,.5));dat(c,0);L(nh(5,.3,.7,n1,n2),b.inputs['Roughness']);hat(160,ht)
    elif ma=='D' or vl.get('den'): b.inputs['Base Color'].default_value=(.006,.006,.007,1);dat(None,0,.7)
    elif ma=='V': b.inputs['Base Color'].default_value=(.62,.62,.58,1);dat(None,0,.6)
    elif ma=='E': b.inputs['Base Color'].default_value=(1,.05,.03,1);b.inputs['Emission Color'].default_value=(1,.035,.02,1);b.inputs['Emission Strength'].default_value=4
    elif ma=='E2': b.inputs['Base Color'].default_value=(*lin('8E1F1C'),1);dat(None,0,.18)
    elif ma[0]=='K' or kieu=='trong': b.inputs['Base Color'].default_value=(*(vl.get('kinh') or (lin(vl['mau']) if 'mau' in vl else (.03,.07,.1))),1);dat(None,0,.1)
    else: raise KeyError(f'bản nét: không có mã chất {ma}')
    return m

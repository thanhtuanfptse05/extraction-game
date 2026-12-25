"""Preset vật liệu dùng chung của nhóm súng, khóa trong khung (docs/design/model/khung-sung.md, Phần 2).
Mỗi khối chỉ ghi mã chất. Khẩu có màu riêng (nhựa cát, nhựa ô-liu, băng đạn trong) thì khai trong tệp của nó, không sửa tệp này:
  VAT_LIEU_RIENG={'R_cat':dict(ten='Tan Polymer',kieu='nhua',mau='8C7353')}
Mã bắt đầu bằng R_. kieu: 'thep', 'go', 'nhua' (có mau2 thì loang hai màu, dùng cho rằn ri), 'trong' (nhựa trong, thêm mo=độ đục 0..1).
Chỉ đổi được màu; độ kim loại và độ nhám lấy theo kieu để mọi khẩu cùng một chất."""
import bpy
VAT_LIEU={
 'S':dict(ten='Dark Satin Gunmetal',mau='66686C',metallic=.78,roughness=.42),
 'P':dict(ten='Bright Satin Steel',mau='B9BCC2',metallic=.78,roughness=.36),
 'H':dict(ten='Anodized Receiver',mau='63676B',metallic=.6,roughness=.5),
 'A':dict(ten='Worn Grey Aluminium',mau='7A7F82',metallic=.7,roughness=.48),
 'C':dict(ten='Cartridge Brass',mau='9A8258',metallic=.7,roughness=.4),
 'G':dict(ten='Matte Walnut Wood',mau='5E3B2D',mau2='6E4735',metallic=0,roughness=.7,specular=.4),
 'G2':dict(ten='Walnut Recess',mau='1A0E09',mau2='20120B',metallic=0,roughness=.8,specular=.2),
 'N':dict(ten='Tactical Dark Polymer',mau='323436',metallic=0,roughness=.62,specular=.5),
 'K':dict(ten='Lens Glass',mau='050D17',kinh=(.02,.05,.12)),
 'K2':dict(ten='Amber Lens',kinh=(.75,.33,.14)),
 'K3':dict(ten='Teal Lens',kinh=(.03,.2,.24)),
 'K4':dict(ten='Lamp Glass',kinh=(.5,.58,.62)),
 'O':dict(ten='Optic Black Aluminium',mau='474B4E',metallic=.45,roughness=.56),
 'K7':dict(ten='Deep Amber Lens',kinh=(.2,.05,.025)),
 'K5':dict(ten='Fiber Optic Red',kinh=(.5,.24,.22)),
 'K8':dict(ten='Deep Teal Lens',kinh=(.012,.085,.1)),
 'K6':dict(ten='Blue Lens',kinh=(.025,.075,.115)),
 'D':dict(ten='Shadow Black',den=True),
}
KIEU={'thep':dict(metallic=.6,roughness=.5),'go':dict(metallic=0,roughness=.7,specular=.4),'nhua':dict(metallic=0,roughness=.62,specular=.5),'trong':dict(metallic=0,roughness=.3,specular=.5)}
def nap_rieng(G):
    """Nạp màu riêng của một khẩu. Trả về danh sách lỗi khai báo."""
    loi=[]
    for t,v in getattr(G,'VAT_LIEU_RIENG',{}).items():
        if not t.startswith('R_'): loi.append(f'mã "{t}" phải bắt đầu bằng R_')
        elif v.get('kieu') not in KIEU: loi.append(f'{t}: kieu phải là một trong {list(KIEU)}')
        elif 'mau' not in v or (v['kieu']=='go' and 'mau2' not in v): loi.append(f'{t}: thiếu mau (gỗ cần cả mau2)')
        elif {'metallic','roughness','specular'}&set(v): loi.append(f'{t}: không tự đặt độ kim loại hay độ nhám')
        else: VAT_LIEU[t]={**v,**KIEU[v['kieu']]}
    return loi
def lin(h): return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in (int(h[i:i+2],16)/255 for i in(0,2,4))]
def chat(t):
    m=bpy.data.materials.new(t);m.use_nodes=True;nt=m.node_tree;l=nt.links;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
    def N(tp,**d):
        n=nt.nodes.new(tp)
        for a,v in d.items(): setattr(n,a,v)
        return n
    def mix(a,b_,f):
        x=N('ShaderNodeMix',data_type='RGBA')
        for i,v in((0,f),(6,a),(7,b_)):
            if hasattr(v,'links') or hasattr(v,'is_linked'): l.new(v,x.inputs[i])
            elif i==0: x.inputs[0].default_value=v
            else: x.inputs[i].default_value=(*v,1)
        return x.outputs[2]
    def nhieu(tl,lo,hi,det=3,meo=0.):
        g=N('ShaderNodeTexCoord');mp=N('ShaderNodeMapping');mp.inputs['Scale'].default_value=tl;n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=1;n.inputs['Detail'].default_value=det;n.inputs['Distortion'].default_value=meo
        r=N('ShaderNodeMapRange',interpolation_type='SMOOTHSTEP');r.inputs[1].default_value=lo;r.inputs[2].default_value=hi
        l.new(g.outputs['Object'],mp.inputs[0]);l.new(mp.outputs[0],n.inputs['Vector']);l.new(n.outputs[0],r.inputs[0]);return r.outputs[0]
    def ao(kc,lo=.55,hi=.98):
        a=N('ShaderNodeAmbientOcclusion',samples=8);a.inputs['Distance'].default_value=kc
        r=N('ShaderNodeMapRange');r.inputs[1].default_value=lo;r.inputs[2].default_value=hi;r.inputs[3].default_value=1;r.inputs[4].default_value=0;l.new(a.outputs['AO'],r.inputs[0]);return r.outputs[0]
    def mon(c,sang,kc=.02,toi_da=1.):
        """Cạnh mòn sáng: chỗ pháp tuyến bo (Bevel) lệch khỏi pháp tuyến mặt là cạnh. Bo luôn pháp tuyến để cạnh bắt vệt sáng."""
        bv=N('ShaderNodeBevel',samples=6);bv.inputs['Radius'].default_value=kc;ge=N('ShaderNodeNewGeometry');dt=N('ShaderNodeVectorMath',operation='DOT_PRODUCT')
        l.new(bv.outputs[0],dt.inputs[0]);l.new(ge.outputs['True Normal'],dt.inputs[1]);r=N('ShaderNodeMapRange')
        r.inputs[1].default_value=.985;r.inputs[2].default_value=.8;r.inputs[3].default_value=0;r.inputs[4].default_value=toi_da;l.new(dt.outputs['Value'],r.inputs[0]);l.new(bv.outputs[0],b.inputs['Normal'])
        return mix(c,sang,r.outputs[0])
    vl=VAT_LIEU[t];kieu=vl.get('kieu')
    if t in('G','G2') or kieu=='go':      # Matte Walnut Wood: nâu trầm, vân mềm chạy dọc thân, khe lõm sẫm, cạnh hơi sáng, bề mặt lì
        c=mix(lin(vl['mau']),lin(vl['mau2']),nhieu((.14,1.6,1.6),.3,.75,2,.5));c=mix(c,[v*.55 for v in lin(vl['mau'])],nhieu((.05,5,7),.38,.85,3,1.5));c=mix(c,[v*1.25 for v in lin(vl['mau2'])],nhieu((.25,.8,.8),.5,.9,1))
        nn=N('ShaderNodeTexNoise');nn.inputs['Detail'].default_value=2;nn.inputs['Distortion'].default_value=.6;nn.inputs['Scale'].default_value=1;tg_=N('ShaderNodeTexCoord');mg=N('ShaderNodeMapping');mg.inputs['Scale'].default_value=(.22,2.4,2.4)
        l.new(tg_.outputs['Object'],mg.inputs[0]);l.new(mg.outputs[0],nn.inputs['Vector']);pp=N('ShaderNodeMath',operation='PINGPONG');pp.inputs[1].default_value=.05;l.new(nn.outputs[0],pp.inputs[0])
        rg=N('ShaderNodeMapRange',interpolation_type='SMOOTHSTEP');rg.inputs[1].default_value=0;rg.inputs[2].default_value=.012;rg.inputs[3].default_value=.26;rg.inputs[4].default_value=0;l.new(pp.outputs[0],rg.inputs[0]);c=mix(c,lin('2E1A12'),rg.outputs[0])   # đường vân mảnh uốn dọc thân
        c=mix(c,lin('2A1810'),ao(.4));c=mon(c,lin('A56A45'),.02,.35);l.new(c,b.inputs['Base Color'])
    elif t in('S','P','A','C','H','O') or kieu=='thep':   # Dark Satin Gunmetal: thép xám đen trung tính, bán lì, cạnh mòn sáng
        c0=lin(vl['mau']);c=mix(c0,[v*.75 for v in c0],nhieu((.1,4,4),.35,.75,3));c=mix(c,[v*.3 for v in c0],ao(.3,.6,.98));c=mon(c,lin('B8BABE'),.012,.35);l.new(c,b.inputs['Base Color'])
    elif 'kinh' in vl:     # mặt kính
        b.inputs['Base Color'].default_value=(*vl['kinh'],1);b.inputs['Roughness'].default_value=.12;return m
    elif kieu=='trong':   # nhựa trong: nhìn thấy đạn bên trong
        b.inputs['Base Color'].default_value=(*lin(vl['mau']),1);b.inputs['Alpha'].default_value=vl.get('mo',.45)
    elif t=='N' or kieu=='nhua':    # Tactical Dark Polymer, da, cao su
        c0=lin(vl['mau']);c=mix(c0,lin(vl['mau2']),nhieu((.9,.9,.9),.48,.52,2)) if 'mau2' in vl else c0
        c=mix(c,[v*.35 for v in c0],ao(.3));c=mon(c,lin('7A7A76') if t=='N' else [min(1,v*1.7) for v in c0],.015,.4);l.new(c,b.inputs['Base Color'])
    elif vl.get('den'):   # lòng lỗ, khe: đen không bóng
        b.inputs['Base Color'].default_value=(.004,.004,.005,1);b.inputs['Roughness'].default_value=.9;b.inputs['Specular IOR Level'].default_value=0;return m
    b.inputs['Roughness'].default_value=vl['roughness'];b.inputs['Metallic'].default_value=vl['metallic'];b.inputs['Specular IOR Level'].default_value=vl.get('specular',.5)
    return m

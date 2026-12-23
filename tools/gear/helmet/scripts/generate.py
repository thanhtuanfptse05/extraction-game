"""Generate a local batch using Blender's bundled Python."""
import argparse
import hashlib
import json
from pathlib import Path
import secrets
import shutil
import sys
import uuid
import bpy

sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parent))
from design import FAMILIES, OPTIONS, recipe, field_recipe
from headgear import helmet
from geometry import keys
from studio import save_and_render, collection
from reference import assemble, export_mesh, render_views

FILES=('helmet.blend','helmet.fbx','palette.png','preview.png','front.png','side.png')
def signature(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def material(folder, colors):
    # Reload the PNG before packing so FBX and the editable scene use the same bytes.
    img=bpy.data.images.new('Bake swatches',256,256,alpha=False)
    pixels=[]
    for r in range(4):
        row=[]
        for c in range(4):
            hx=colors[keys[r*4+c]]
            row+=([int(hx[j:j+2],16)/255 for j in (0,2,4)]+[1])*64
        pixels+=row*64
    img.pixels.foreach_set(pixels)
    img.filepath_raw=str(folder/'palette.png')
    img.file_format='PNG'
    img.save()
    bpy.data.images.remove(img)
    tex=bpy.data.images.load(str(folder/'palette.png'))
    tex.pack()
    m=bpy.data.materials.new('Field kit palette')
    m.use_nodes=True
    node=m.node_tree.nodes.new('ShaderNodeTexImage')
    node.image=tex
    node.interpolation='Closest'
    m.node_tree.nodes.active=node
    bsdf=m.node_tree.nodes.get('Principled BSDF')
    m.node_tree.links.new(node.outputs['Color'],bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value=.84
    return tex

def bounds(o):
    vs=[o.matrix_world@v.co for v in o.data.vertices]
    return [fn(v[a] for v in vs) for a in range(3) for fn in (min,max)]

def build(folder,d):
    if d['version'] in (3,4,5):
        parts,tex=assemble(folder,d,material)
        unified=export_mesh(parts)
        expected={unified.name:bounds(unified)}
        bpy.ops.export_scene.fbx(filepath=str(folder/'helmet.fbx'),use_selection=True,
            object_types={'MESH'},axis_forward='-Z',axis_up='Y',use_triangles=True,
            path_mode='COPY',embed_textures=True,add_leaf_bones=False,bake_anim=False)
        bpy.data.objects.remove(unified,do_unlink=True)
        tex.filepath='//palette.png'
        bpy.context.scene['Helmet recipe']=json.dumps(d,sort_keys=True)
        render_views(folder,parts,d)
    else:
        expected=build_v2(folder,d)
    return verify_fbx(folder,expected)

def build_v2(folder,d):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system='NONE'
    collection('Field Kit | R6 armor')
    tex=material(folder,d['colors'])
    parts=[helmet(d)]
    bpy.context.view_layer.update()
    for p in parts: p.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    expected={p.name:bounds(p) for p in parts}
    bpy.ops.export_scene.fbx(filepath=str(folder/'helmet.fbx'),use_selection=True,object_types={'MESH'},
        axis_forward='Z',axis_up='Y',apply_scale_options='FBX_SCALE_UNITS',use_triangles=True,
        path_mode='COPY',embed_textures=True,add_leaf_bones=False,bake_anim=False)
    tex.filepath='//palette.png'
    bpy.context.scene['Helmet recipe']=json.dumps(d,sort_keys=True)
    save_and_render(folder,parts)
    return expected

def verify_fbx(folder,expected):
    # The Blender file has been packed and saved in the same directory as the palette.
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(folder/'helmet.fbx'))
    imported={o.name:o for o in bpy.context.scene.objects}
    if imported.keys()!=expected.keys(): raise ValueError('FBX object set changed')
    stats={}
    for name,o in imported.items():
        if max(abs(a-b) for a,b in zip(bounds(o),expected[name]))>.002:
            raise ValueError(f'FBX bounds changed for {name}')
        mesh=o.data
        mesh.calc_loop_triangles()
        if not mesh.uv_layers.active or any(t.area<1e-10 for t in mesh.loop_triangles):
            raise ValueError(f'Invalid mesh or UV: {name}')
        bsdf=next(n for n in mesh.materials[0].node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        image=bsdf.inputs['Base Color'].links[0].from_node.image
        if not image.packed_file or tuple(image.size)!=(256,256):
            raise ValueError(f'Embedded palette missing on {name}')
        stats[name]=len(mesh.loop_triangles)
    return stats

def write_variant(root,d):
    key=hashlib.sha256(json.dumps(d,sort_keys=True).encode()).hexdigest()[:10]
    final=root/f"helmet-{d['palette']}-{d['seed']}-{key}"
    def existing():
        m=json.loads((final/'recipe.json').read_text(encoding='utf-8'))
        if m['design']!=d or any(m['sha256'][f]!=signature(final/f) for f in FILES):
            raise ValueError(f'Existing variant has been edited: {final}. Choose another output folder.')
        return final
    if final.exists(): return existing()
    tmp=root/('.armor-'+uuid.uuid4().hex)
    tmp.mkdir()
    try:
        stats=build(tmp,d)
        record=dict(design=d,triangles=stats,blender=bpy.app.version_string,sha256={f:signature(tmp/f) for f in FILES})
        (tmp/'recipe.json').write_text(json.dumps(record,indent=2),encoding='utf-8')
        try: tmp.rename(final)
        except OSError:
            if final.is_dir(): return existing()
            raise
        return final
    finally:
        if tmp.exists(): shutil.rmtree(tmp)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out',type=Path,required=True)
    parser.add_argument('--count',type=int,default=1)
    parser.add_argument('--seed',type=int)
    parser.add_argument('--random-details', action='store_true',
                        help='Vary attachments on the reference style, finish and palette. Accepts overrides.')
    parser.add_argument('--replay',type=Path)
    parser.add_argument('--palette',choices=FAMILIES)
    for k,v in OPTIONS.items(): parser.add_argument('--'+k,choices=v)
    args=parser.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
    if args.count<1: parser.error('--count must be positive')
    overrides={k:getattr(args,k) for k in ('palette',*OPTIONS)}
    if args.replay and (args.random_details or args.count!=1 or args.seed is not None or any(overrides.values())):
        parser.error('--replay accepts only --out')
    root=args.out.resolve()
    root.mkdir(parents=True,exist_ok=True)
    if args.replay:
        saved=json.loads(args.replay.read_text(encoding='utf-8'))['design']
        if saved.get('version') not in (2,3,4,5) or saved.get('kind')!='helmet': parser.error('expected a v2, v3, v4 or v5 helmet recipe')
        designs=[saved]
    else:
        seed=args.seed
        if seed is None:
            seed = secrets.randbelow(2**48 - 1) + 1 if args.random_details or args.count > 1 else 0
        if args.random_details:
            overrides = dict(palette=args.palette or 'desert', style=args.style or 'comms',
                             finish=args.finish or 'patch')
        print('BATCH SEED',seed,flush=True)
        make_design = field_recipe if args.random_details else recipe
        designs=(make_design(seed+i,overrides) for i in range(args.count))
    for design in designs:
        print('HELMET',write_variant(root,design),flush=True)

if __name__=='__main__': main()


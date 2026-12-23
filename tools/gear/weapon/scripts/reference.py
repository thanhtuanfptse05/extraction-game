"""Open only a private workspace copy and select the explicitly registered game asset."""
import shutil
import bpy
from design import ROOT, MODELS, sha


def asset(spec):
    group = bpy.data.collections[spec['collection']]
    root = group.all_objects[spec['root']]
    parts = sorted([o for o in group.all_objects if o.type == 'MESH'], key=lambda o:o.name)
    if root.type != 'EMPTY' or root.parent or len(parts) != spec['counts'][0]:
        raise ValueError('Unexpected assembly')
    for obj in parts:
        if obj.parent != root or not obj.name.startswith(spec['prefix']) or not obj.name.endswith('_LOD0'):
            raise ValueError('Unrecognized part ' + obj.name)
    return root, parts


def open_copy(folder, d):
    spec = MODELS[d['model']]
    for key, check, dest in [('file','sha256','weapon.blend'), ('atlas','atlas_sha256','palette.png')]:
        source = ROOT / spec[key]
        target = folder / dest
        shutil.copyfile(source, target)
        if sha(target) != spec[check]:
            raise ValueError('Template or palette changed. Restore original file ' + spec[key])
    bpy.ops.wm.open_mainfile(filepath=str(folder/'weapon.blend'), load_ui=True, use_scripts=False)
    bpy.context.preferences.filepaths.save_version = 0
    root, parts = asset(spec)
    if root['chamfer_scale'] != 1.0:
        raise ValueError('Template default changed')
    return root, parts


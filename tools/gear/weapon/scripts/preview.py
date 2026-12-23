"""Render one named preview from the actual FBX and its adjacent atlas."""
from pathlib import Path
import sys
import tempfile

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import design
import studio


def render(file, folder):
    """Use the approved studio without loading any template model geometry."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(file), use_image_search=False)
    scene = bpy.context.scene
    parts = [o for o in scene.objects if o.type == 'MESH']
    if not parts or any(o.type not in {'EMPTY', 'MESH'} for o in scene.objects):
        raise ValueError('Expected a static model without camera or lights')
    atlas = file.with_name('palette.png')
    images = [i for i in bpy.data.images if i.source == 'FILE']
    if not images or any(Path(bpy.path.abspath(i.filepath)).resolve() != atlas.resolve()
                         or not all(i.size) for i in images):
        raise ValueError(f'Could not load the model texture from {atlas}')
    bpy.context.view_layer.update()
    meshes = {o.name: (o.data, o.matrix_world.copy()) for o in parts}
    points = [mat @ v.co for mesh, mat in meshes.values() for v in mesh.vertices]
    camera, width, height = design.MODELS['ak47']['views']['preview']
    with bpy.data.libraries.load(str(design.ROOT / design.MODELS['ak47']['file']), link=False) as (src, dst):
        dst.objects = [camera, 'Studio floor', 'Softbox', 'Fill', 'Rim']
        dst.worlds = src.worlds[:1]
    for obj in dst.objects:
        scene.collection.objects.link(obj)
    scene.world = dst.worlds[0]
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 16
    scene.cycles.use_denoising = True
    scene.view_settings.view_transform = 'Standard'
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    floor = scene.objects['Studio floor']
    floor.location.z += min(p.z for p in points) - min(v.co.z for v in floor.data.vertices) - 0.002
    cam = scene.objects[camera]
    bpy.context.view_layer.update()
    view = cam.matrix_world.inverted()
    local = [view @ p for p in points]
    xs, ys = [p.x for p in local], [p.y for p in local]
    offset = Vector(((min(xs)+max(xs))/2, (min(ys)+max(ys))/2, 0))
    cam.location += cam.rotation_euler.to_matrix() @ offset
    cam.data.ortho_scale = max(max(xs)-min(xs), (max(ys)-min(ys))*width/height) / 0.83
    config = {'render': {'views': {'preview': (camera, width, height)}}}
    studio.render(folder, config, meshes)
    return folder/'preview.png'


def add_missing(file):
    file = file.resolve()
    if file.suffix.lower() != '.fbx' or not file.is_file():
        raise ValueError('Expected an existing FBX')
    target = file.with_suffix('.png')
    if target.exists():
        print('REUSED', target, flush=True)
        return
    with tempfile.TemporaryDirectory(prefix='.preview-', dir=file.parent) as tmp:
        render(file, Path(tmp)).rename(target)
    print('CREATED', target, flush=True)


if __name__ == '__main__':
    for path in sys.argv[sys.argv.index('--')+1:]:
        add_missing(Path(path))

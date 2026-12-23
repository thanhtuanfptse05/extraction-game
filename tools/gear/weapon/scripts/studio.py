"""Keep the template studio. Record the actual orthographic cameras and light settings."""
import bpy
import json
from bpy_extras.object_utils import world_to_camera_view


def matrix(obj):
    return [round(v, 7) for row in obj.matrix_world for v in row]


def settings(d):
    sc = bpy.context.scene
    target = d['render']
    if (sc.render.engine, sc.cycles.samples, sc.view_settings.view_transform) != (
            target['engine'], target['samples'], target['view_transform']):
        raise ValueError('Studio settings changed')
    views = {}
    for tag, (name, w, h) in target['views'].items():
        cam = sc.objects[name]
        if cam.data.type != 'ORTHO':
            raise ValueError('Expected an orthographic camera')
        views[tag] = dict(name=name, pixels=[w,h], orthographic_scale=cam.data.ortho_scale, matrix=matrix(cam))
    lights = {o.name:dict(watts=o.data.energy, size=o.data.size, color=list(o.data.color), matrix=matrix(o))
              for o in sc.objects if o.type == 'LIGHT'}
    return dict(views=views, lights=lights, denoise=sc.cycles.use_denoising,
                world=sc.world.name, exposure=sc.view_settings.exposure, seed=sc.cycles.seed)


def save(folder, d):
    sc = bpy.context.scene
    sc['Weapon design'] = json.dumps(d, sort_keys=True)
    sc.camera = sc.objects[d['render']['views']['preview'][0]]
    sc.render.filepath = '//preview.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/'weapon.blend'), compress=True, relative_remap=False)


def check_white(path, width, height):
    image = bpy.data.images.load(str(path), check_existing=False)
    try:
        if tuple(image.size) != (width, height):
            raise ValueError('Unexpected image dimensions')
        pixels = image.pixels
        for x in (2, width//2, width-3):
            for y in (2, height-3):
                i = 4*(y*width+x)
                if min(pixels[i:i+3]) < 0.95:
                    raise ValueError('Nonwhite studio border: '+path.name)
    finally:
        bpy.data.images.remove(image)


def render(folder, d, meshes):
    sc = bpy.context.scene
    margins = {}
    points = [mat @ v.co for mesh,mat in meshes.values() for v in mesh.vertices]
    for name, (camera, width, height) in d['render']['views'].items():
        # Low side cameras can see beyond the AO plane. Extend only the camera-visible floor.
        floor = sc.objects['Studio floor']
        floor.scale.x = d['render']['side_floor_scale_x'] if name in ('side','opposite') else 1.0
        sc.camera = sc.objects[camera]
        sc.render.resolution_x, sc.render.resolution_y = width, height
        bpy.context.view_layer.update()
        ndc = [world_to_camera_view(sc, sc.camera, p) for p in points]
        margin = min(min(p.x,p.y,1-p.x,1-p.y) for p in ndc)
        if margin < 0.025 or min(p.z for p in ndc) <= 0 or sc.render.resolution_percentage != 100:
            raise ValueError('Invalid framing: '+name)
        margins[name] = round(margin, 6)
        sc.render.filepath = str(folder/(name+'.png'))
        bpy.ops.render.render(write_still=True)
        check_white(folder/(name+'.png'), width, height)
    return margins


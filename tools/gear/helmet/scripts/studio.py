import bpy
from mathutils import Vector

def collection(name):
    c=bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(c)
    return c

def save_and_render(folder,parts):
    scene=bpy.context.scene
    vest=parts[0]
    studio=collection('Studio | render only')
    def stage_object(name,data):
        ob=bpy.data.objects.new(name,data)
        studio.objects.link(ob)
        ob.hide_set(True)
        return ob
    def aim(ob,target):
        ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
    camera=bpy.data.cameras.new('Near orthographic')
    cam=stage_object('Catalog camera',camera)
    camera.type='ORTHO'
    scene.camera=cam
    def shot(center,offset,scale,w,h):
        cam.location=Vector(center)+Vector(offset)
        aim(cam,center)
        camera.ortho_scale=scale
        scene.render.resolution_x=w
        scene.render.resolution_y=h

    def light(name,loc,energy,size):
        d=bpy.data.lights.new(name,'AREA')
        ob=stage_object(name,d)
        ob.location=loc
        aim(ob,(0,0,3))
        d.energy=energy
        d.shape='DISK'
        d.size=size
    light('Large softbox',(-3.6,-5.8,9),340,5.2)
    light('Fill',(5,-3,7),200,4.5)
    light('Top rim',(1,4,8),290,4)
    world=bpy.data.worlds.new('White studio')
    world.use_nodes=True
    bg=world.node_tree.nodes.get('Background')
    bg.inputs['Color'].default_value=(1,1,1,1)
    bg.inputs['Strength'].default_value=.52
    scene.world=world
    # Alpha shadow catcher composited over pure white creates a clean product ground.
    floor_mesh=bpy.data.meshes.new('Shadow catcher')
    floor_mesh.from_pydata([(-200,-200,0),(200,-200,0),(200,200,0),(-200,200,0)],[],[(0,1,2,3)])
    floor=stage_object('Shadow catcher',floor_mesh)
    floor.location.z=min((p.matrix_world@v.co).z for p in parts for v in p.data.vertices)-.045
    floor.is_shadow_catcher=True
    scene.render.engine='CYCLES'
    scene.render.film_transparent=True
    scene.cycles.samples=12
    scene.cycles.use_denoising=True
    scene.view_settings.view_transform='Standard'
    scene.render.image_settings.file_format='PNG'
    scene.render.resolution_percentage=100
    tree=bpy.data.node_groups.new('White studio background','CompositorNodeTree')
    scene.compositing_node_group=tree
    tree.interface.new_socket(name='Image',in_out='OUTPUT',socket_type='NodeSocketColor')
    l=tree.nodes.new('CompositorNodeRLayers')
    over=tree.nodes.new('CompositorNodeAlphaOver')
    outnode=tree.nodes.new('NodeGroupOutput')
    image_inputs=[i for i in over.inputs if i.type=='RGBA']
    image_inputs[0].default_value=(1,1,1,1)
    tree.links.new(l.outputs['Image'],image_inputs[1])
    tree.links.new(over.outputs[0],outnode.inputs['Image'])
    scene.render.image_settings.color_mode='RGB'
    center=(0,-.06,4.56)
    shot(center,(8,-12,3.1),2.92,900,820)
    for screen in bpy.data.screens:
        for a in screen.areas:
            if a.type=='VIEW_3D':
                sp=a.spaces.active
                sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion()
                sp.region_3d.view_perspective='ORTHO'
                sp.region_3d.view_location=center
                sp.region_3d.view_distance=3.8
                sp.shading.color_type='TEXTURE'
                sp.overlay.show_overlays=False
    for p in parts: p.select_set(False)
    bpy.context.view_layer.objects.active=vest
    vest.select_set(True)
    bpy.context.preferences.filepaths.save_version=0
    scene.render.filepath='//preview.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/'helmet.blend'))
    bpy.ops.render.render(write_still=True)
    for tag,offset in [('front',(0,-12,.32)),('side',(12,0,.32))]:
        shot(center,offset,2.92,900,820)
        scene.render.filepath=str(folder/(tag+'.png'))
        bpy.ops.render.render(write_still=True)


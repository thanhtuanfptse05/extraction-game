"""Catalog lighting for both editable and re-imported packs."""

import bpy
from mathutils import Vector as V
from math import sin, cos, radians


def photo(obs, yaw, elev, size, samples):
    s = bpy.context.scene
    vol2 = yaw < 0
    studio = bpy.data.collections.new("Studio")
    s.collection.children.link(studio)

    def put(label, data):
        ob = bpy.data.objects.new(label, data)
        studio.objects.link(ob)
        ob.hide_set(True)
        return ob

    offset = V(
        (
            sin(radians(yaw)) * cos(radians(elev)),
            cos(radians(yaw)) * cos(radians(elev)),
            sin(radians(elev)),
        )
    )
    q = (-offset).to_track_quat("-Z", "Y")
    inv = q.inverted()
    pts = [o.matrix_world @ v.co for o in obs for v in o.data.vertices]
    camera_pts = [inv @ p for p in pts]
    low = V([min(p[j] for p in camera_pts) for j in range(3)])
    high = V([max(p[j] for p in camera_pts) for j in range(3)])
    ctr = q @ ((low + high) * 0.5)
    cam = put("Catalog", bpy.data.cameras.new("Orthographic"))
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max((high - low)[:2]) * 1.164
    cam.location = ctr + offset * 12
    cam.rotation_euler = q.to_euler()
    s.camera = cam
    for label, loc, power, width in [
        ("Key", ((3.1 if vol2 else -3.7), 5.2, 8.8), 556 if vol2 else 457, 3.3 if vol2 else 3.93),
        ("Fill", ((-5.0 if vol2 else 5.6), 3.1, 6.8), 102 if vol2 else 111, 4.7),
        ("Rim", (1.2, -3.3, 7.5), 330, 3.7),
    ]:
        light = put(label, bpy.data.lights.new(label, "AREA"))
        light.location = loc
        light.rotation_euler = (ctr - light.location).to_track_quat("-Z", "Y").to_euler()
        light.data.energy = power
        light.data.shape = "DISK"
        light.data.size = width
    s.world = bpy.data.worlds.new("Softbox")
    s.world.use_nodes = True
    bg = s.world.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = (1, 1, 1, 1)
    bg.inputs["Strength"].default_value = 0.16 if vol2 else 0.29
    plane = bpy.data.meshes.new("Paper")
    plane.from_pydata([(-24, -24, 0), (24, -24, 0), (24, 24, 0), (-24, 24, 0)], [], [(0, 1, 2, 3)])
    floor = put("Shadow catcher", plane)
    floor.location.z = min(p[2] for p in pts) - 0.01
    floor.is_shadow_catcher = True
    s.render.engine = "CYCLES"
    s.render.film_transparent = True
    s.cycles.samples = samples
    s.cycles.max_bounces = 3
    s.cycles.use_adaptive_sampling = True
    s.cycles.adaptive_threshold = 0.085
    s.cycles.adaptive_min_samples = 4
    s.cycles.use_denoising = True
    s.view_settings.view_transform = "Standard"
    s.render.resolution_x = s.render.resolution_y = size
    s.render.resolution_percentage = 100
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGB"
    tree = bpy.data.node_groups.new("Paper white", "CompositorNodeTree")
    s.compositing_node_group = tree
    tree.interface.new_socket(name="Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    source = tree.nodes.new("CompositorNodeRLayers")
    over = tree.nodes.new("CompositorNodeAlphaOver")
    out = tree.nodes.new("NodeGroupOutput")
    imgs = [i for i in over.inputs if i.type == "RGBA"]
    imgs[0].default_value = (1, 1, 1, 1)
    tree.links.new(source.outputs["Image"], imgs[1])
    tree.links.new(over.outputs[0], out.inputs["Image"])
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                sp = area.spaces.active
                sp.region_3d.view_rotation = q
                sp.region_3d.view_perspective = "ORTHO"
                sp.region_3d.view_location = ctr
                sp.region_3d.view_distance = cam.data.ortho_scale * 1.42
                sp.shading.color_type = "TEXTURE"
                sp.overlay.show_overlays = False


def render(path):
    bpy.context.scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)

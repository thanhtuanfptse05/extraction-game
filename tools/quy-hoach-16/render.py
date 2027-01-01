"""Render the exported planner GLB in a clean Blender process. Coordinates in studs."""
from pathlib import Path
import json
import sys
import math
import bpy
import numpy as np
from mathutils import Vector

OUT = Path(__file__).resolve().parents[2] / "build/QH16"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(OUT / "Can-cu-16B.glb"))
scene = bpy.context.scene
mesh_objects = [obj for obj in scene.objects if obj.type == "MESH"]
assert len(mesh_objects) == 286
plan = json.loads((OUT / "bo-cuc-B.json").read_bytes())["plans"][3]
expected = {child["id"] for p in plan["items"] for child in p.get("kids", [p])}
objects = {obj["id"]: obj for obj in mesh_objects if "id" in obj}
assert objects.keys() == expected
for obj in mesh_objects:
    obj.hide_render = bool(obj.get("planningOverlay"))
    if obj.get("planningOverlay"):
        continue
    assert obj.data.color_attributes
    assert len(obj.data.polygons) > 0
cistern = next(obj for obj in objects.values() if (obj.location - Vector((23,-301,0))).length < .01)
# Context only. 04W trees use the source upload scale and display RGB.
tree_source = OUT.parents[2] / "extraction-game-sanh-can-cu/build/review04s/trees.json"
trees = json.loads(tree_source.read_bytes())["entries"]
bpy.ops.import_scene.gltf(filepath=str(OUT / "04W/Shelter04ST_000.glb"))
tree_set = [o for o in scene.objects if o.type == "MESH" and o not in mesh_objects]
assert len(tree_set) == len(trees) == 3
for obj in tree_set:
    key = obj.data.name.removeprefix("CC")
    row = trees[key]
    obj.scale = (1/row[7],) * 3
    obj.location = (row[0], -row[2], row[1])
    colors = obj.data.color_attributes[0].data
    values = np.empty(len(colors) * 4, dtype="f4")
    colors.foreach_get("color", values)
    values.reshape(-1, 4)[:, :3] **= 2.2
    colors.foreach_set("color", values)
    mesh_objects.append(obj)
scene.world = bpy.data.worlds.new("Ambient")
scene.world.color = (.56, .63, .76)
scene.render.engine = "CYCLES"
scene.cycles.samples = 3
scene.cycles.max_bounces = 1
scene.cycles.use_denoising = True
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.view_settings.view_transform = "Standard"
sun = bpy.data.lights.new("Sun", "SUN")
sun.energy = 2.35
sun.color = (1., .92, .78)
sun.angle = math.radians(9)
light = bpy.data.objects.new("Sun", sun)
scene.collection.objects.link(light)
light.rotation_euler = (math.radians(31), math.radians(-29), math.radians(-14))
camera = bpy.data.cameras.new("Plan")
scene.camera = bpy.data.objects.new("Plan", camera)
scene.collection.objects.link(scene.camera)
camera.clip_end = 1800


def render(name, x, y):
    if "--eyes" in sys.argv and not name.startswith("view-"):
        return
    scene.render.resolution_x = x
    scene.render.resolution_y = y
    scene.render.filepath = str(OUT / (name + ".png"))
    bpy.ops.render.render(write_still=True)


camera.type = "ORTHO"
camera.ortho_scale = 1050
scene.camera.location = (0, -170, 800)
scene.camera.rotation_euler = (0, 0, 0)
cistern.hide_render = True
render("top", 3150, 1320)
# Isolate the south cistern for comparing its two placements on the 2D drawing.
for obj in mesh_objects:
    obj.hide_render = obj != cistern
scene.camera.location = (23, -301, 100)
camera.ortho_scale = 12
render("cistern", 192, 192)

for obj in mesh_objects:
    obj.hide_render = False

# Neutral ground for the study. Route colours come directly from the planner.
bpy.ops.mesh.primitive_plane_add(size=1800, location=(0,0,-.14))
surface = bpy.data.materials.new("Study ground")
surface.diffuse_color = (.205, .268, .186, 1.)
bpy.context.object.data.materials.append(surface)
scene.render.film_transparent = False
scene.world.color = (.6, .72, .85)
scene.cycles.samples = 5
for name, target, delta, width in [
    ("yard", (54,-299,0), (25,-135,173), 192),
    ("market", (227,-145,0), (34,-270,246), 364),
    ("plaza", (-6,-102,0), (-63,-190,155), 232),
]:
    camera.type = "ORTHO"
    camera.ortho_scale = width
    scene.camera.location = Vector(target) + Vector(delta)
    scene.camera.rotation_euler = (-Vector(delta)).to_track_quat("-Z", "Y").to_euler()
    render(name, 1280, 800)
# Approximate a level shoulder camera with a 10-degree tilt toward the paving.
camera.type = "PERSP"
camera.lens = 23
camera.clip_start = .1
scene.cycles.samples = 8
for name, start, target in [
    ("view-exit", (89,292), (67,292)),
    ("view-fork", (36,309), (1,314)),
    ("view-rear", (97.75,246), (103,228.57)),
    ("view-square", (8,120), (0,80)),
]:
    direction = Vector((target[0]-start[0], start[1]-target[1], 0)).normalized()
    right = Vector((direction.y, -direction.x, 0))
    scene.camera.location = Vector((start[0], -start[1], 5)) - 4*direction + 1.25*right
    scene.camera.rotation_euler = (direction + Vector((0,0,-.1763))).to_track_quat("-Z","Y").to_euler()
    render(name, 1280, 720)
print("Verified", len(objects), "model placements. Rendered planner study.")

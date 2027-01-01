"""Làm icon đồ kiểu B, "hoạt hình viền đậm" (khung: docs/design/model/khung-icon.md).

    python3 tools/icons/icon.py <thư mục ra> <mã>=<tệp .blend> [<mã>=<tệp .blend> ...] [--nghieng <độ>]

Mỗi món ra một PNG 512 x 512 nền trong suốt. Cần bpy (Blender 5.3 dạng thư viện Python), numpy, scipy, Pillow.
Script chỉ đọc tệp .blend, không ghi lại. --nghieng ngả món về phía máy ảnh, dùng cho món nằm bẹp (bộ đồ nghề 38).
"""

import math
import os
import sys
import tempfile

import numpy as np
try:
    import bpy
    from mathutils import Matrix, Vector
except ModuleNotFoundError:
    bpy = None  # Compose pre-rendered layers from standalone Python.


# Mọi số của khung nằm ở đây, trùng với bảng trong khung-icon.md. Đổi số thì sửa cả hai và Tuán duyệt.
RENDER_PX = 640
ICON_PX = 512
FILL = 0.86  # cạnh dài nhất của món chiếm bao nhiêu khung hình
VIEW = Vector((0.55, -0.86, 0.58)).normalized() if bpy else None  # từ món tới máy ảnh
KEY = Vector((-1.1, -0.55, 1.3)) if bpy else None  # hướng đèn chính, trước khi xoay theo máy ảnh
KEY_TURN = 71.3
INK = np.array([0.15, 0.16, 0.24], np.float32)  # #26293D
OUTLINE = 13  # px trên khung 640
SATURATION = 1.28
LIFT = 0.86  # số mũ nâng màu
SHADOW = np.array([0.60, 0.56, 0.78], np.float32)  # màu gốc nhân với số này ở mảng bóng
SHADOW_EDGE = (0.30, 0.36)
LIGHT_EDGE = (0.80, 0.86)
LIGHT_ADD = 0.32


def meshes():
    return [o for o in bpy.context.scene.objects if o.type == "MESH"]


def open_model(path, tilt):
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(path))
    for o in list(bpy.data.objects):
        if any(c.name == "Studio" for c in o.users_collection) or o.type in ("CAMERA", "LIGHT"):
            bpy.data.objects.remove(o)
    for o in bpy.data.objects:
        o.hide_render = False
    for c in bpy.data.collections:
        c.hide_render = False
    if tilt:
        turn = Matrix.Rotation(math.radians(tilt), 4, "X")
        for o in [o for o in bpy.data.objects if o.parent is None]:
            o.matrix_world = turn @ o.matrix_world
    bpy.ops.preferences.addon_enable(module="cycles")
    bpy.context.view_layer.update()


def place_camera():
    graph = bpy.context.evaluated_depsgraph_get()
    points = []
    for o in meshes():
        e = o.evaluated_get(graph)
        me = e.to_mesh()
        points += [o.matrix_world @ v.co for v in me.vertices]
        e.to_mesh_clear()
    side = VIEW.cross(Vector((0, 0, 1))).normalized()
    up = side.cross(VIEW).normalized()
    a = [p.dot(side) for p in points]
    b = [p.dot(up) for p in points]
    mid = sum(points, Vector()) / len(points)
    centre = side * ((min(a) + max(a)) / 2) + up * ((min(b) + max(b)) / 2) + VIEW * mid.dot(VIEW)
    radius = max((p - centre).length for p in points)
    data = bpy.data.cameras.new("icon")
    data.type = "ORTHO"
    data.ortho_scale = max(max(a) - min(a), max(b) - min(b)) / FILL
    data.clip_start = 0.001 * radius
    data.clip_end = radius * 12
    cam = bpy.data.objects.new("icon", data)
    bpy.context.collection.objects.link(cam)
    cam.location = centre + VIEW * radius * 4
    cam.rotation_euler = (-VIEW).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = cam
    return radius


def place_light():
    world = bpy.data.worlds.new("icon")
    world.use_nodes = True
    nodes = world.node_tree.nodes
    bg = next((node for node in nodes if node.type == "BACKGROUND"), None)
    if bg is None:
        bg = nodes.new("ShaderNodeBackground")
        output = next((node for node in nodes if node.type == "OUTPUT_WORLD"), None)
        if output is None:
            output = nodes.new("ShaderNodeOutputWorld")
        world.node_tree.links.new(bg.outputs["Background"], output.inputs["Surface"])
    bg.inputs[0].default_value = (1, 1, 1, 1)
    bg.inputs[1].default_value = 0.25
    bpy.context.scene.world = world
    h = (Matrix.Rotation(math.radians(KEY_TURN), 3, "Z") @ KEY).normalized()
    sun = bpy.data.lights.new("icon", "SUN")
    sun.energy = 3.0
    sun.angle = 0.05
    o = bpy.data.objects.new("icon", sun)
    bpy.context.collection.objects.link(o)
    o.rotation_euler = h.to_track_quat("Z", "Y").to_euler()


def glows(bsdf):
    s = bsdf.inputs["Emission Strength"]
    c = bsdf.inputs["Emission Color"]
    return s.default_value > 0 and (bool(c.links) or max(c.default_value[:3]) > 0)


def swap(kind, radius):
    """Thay vật liệu bằng bản chỉ xuất một lớp dữ liệu; trả về danh sách để đặt lại."""
    saved = []
    for o in meshes():
        for slot in o.material_slots:
            old = slot.material
            if old is None:
                continue
            saved.append((slot, old))
            name = f"{old.name}__{kind}"
            new = bpy.data.materials.get(name)
            if new is None:
                new = old.copy()
                new.name = name
                tree = new.node_tree
                out = next(n for n in tree.nodes if n.type == "OUTPUT_MATERIAL")
                bsdf = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
                if kind == "light":
                    n = tree.nodes.new("ShaderNodeBsdfDiffuse")
                    n.inputs[0].default_value = (0.8, 0.8, 0.8, 1)
                else:
                    n = tree.nodes.new("ShaderNodeEmission")
                    if kind == "albedo":
                        base = bsdf.inputs["Base Color"]
                        if base.links:
                            tree.links.new(base.links[0].from_socket, n.inputs[0])
                        else:
                            n.inputs[0].default_value = base.default_value
                    elif kind == "glow":
                        v = 1 if glows(bsdf) else 0
                        n.inputs[0].default_value = (v, v, v, 1)
                    elif kind == "normal":
                        geo = tree.nodes.new("ShaderNodeNewGeometry")
                        turn = tree.nodes.new("ShaderNodeVectorTransform")
                        turn.vector_type = "NORMAL"
                        turn.convert_from = "WORLD"
                        turn.convert_to = "CAMERA"
                        half = tree.nodes.new("ShaderNodeVectorMath")
                        half.operation = "MULTIPLY_ADD"
                        half.inputs[1].default_value = (0.5, 0.5, 0.5)
                        half.inputs[2].default_value = (0.5, 0.5, 0.5)
                        tree.links.new(geo.outputs["Normal"], turn.inputs[0])
                        tree.links.new(turn.outputs[0], half.inputs[0])
                        tree.links.new(half.outputs[0], n.inputs[0])
                    elif kind == "depth":
                        data = tree.nodes.new("ShaderNodeCameraData")
                        span = tree.nodes.new("ShaderNodeMapRange")
                        span.inputs[1].default_value = radius * 3
                        span.inputs[2].default_value = radius * 5
                        tree.links.new(data.outputs["View Z Depth"], span.inputs[0])
                        tree.links.new(span.outputs[0], n.inputs[0])
                tree.links.new(n.outputs[0], out.inputs[0])
            slot.material = new
    return saved


def render_layers(folder, radius):
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.device = "CPU"
    s.render.resolution_x = s.render.resolution_y = RENDER_PX
    s.render.resolution_percentage = 100
    s.render.film_transparent = True
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGBA"
    s.view_settings.look = "None"
    s.view_settings.exposure = 0
    s.view_settings.gamma = 1
    for kind, samples in (("albedo", 16), ("normal", 16), ("depth", 4), ("glow", 8), ("light", 48)):
        s.cycles.samples = samples
        s.cycles.use_denoising = kind == "light"
        s.view_settings.view_transform = "Standard" if kind == "albedo" else "Raw"
        saved = swap(kind, radius)
        s.render.filepath = os.path.join(folder, kind)
        bpy.ops.render.render(write_still=True)
        for slot, old in saved:
            slot.material = old


def step(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def spread(c, alpha):
    """Kéo màu ra ngoài mép để viền và bộ lọc không lẫn nền trống."""
    from scipy import ndimage as nd
    i = nd.distance_transform_edt(alpha < 0.95, return_distances=False, return_indices=True)
    return c[i[0], i[1]]


def compose(folder, target, *, crisp=False, gun=False):
    from PIL import Image
    from scipy import ndimage as nd
    def layer(kind):
        image = Image.open(os.path.join(folder, kind + ".png")).convert("RGBA")
        return np.asarray(image).astype(np.float32) / 255

    base = layer("albedo")
    alpha = base[..., 3]
    inside = alpha > 0.9
    color = spread(base[..., :3], alpha)
    light = nd.gaussian_filter(spread(layer("light")[..., :3], alpha).mean(-1), 1.2)
    glow = spread(layer("glow")[..., :3], alpha).mean(-1)[..., None]
    high, low = np.percentile(light[inside], 97), np.percentile(light[inside], 4)
    t = np.clip((light - low) / (high - low + 1e-4), 0, 1)

    # Màu gốc: bỏ nhiễu lấm tấm, nâng nhẹ, tươi hơn.
    if not crisp:
        color = nd.median_filter(color, size=(3, 3, 1))
    color = np.clip(color, 0, 1) ** LIFT
    grey = (color @ np.array([0.3, 0.59, 0.11], np.float32))[..., None]
    color = np.clip(grey + (color - grey) * SATURATION, 0, 1)

    # Ba mảng sáng tối có mép rõ: bóng, giữa, sáng.
    bright = color + (1 - color) * LIGHT_ADD * np.clip(0.15 + 1.6 * color.mean(-1, keepdims=True), 0, 1)
    k1 = step(t, *SHADOW_EDGE)[..., None]
    k2 = step(t, *LIGHT_EDGE)[..., None]
    out = color * SHADOW * (1 - k1) + color * k1
    out = out * (1 - k2) + np.clip(bright, 0, 1) * k2
    out = out * (1 - glow) + np.clip(color * 1.1 + 0.05, 0, 1) * glow

    # Nét trong: chỗ khối đè lên khối (độ sâu nhảy) đậm, nếp gãy (hướng mặt đổi) nhạt.
    normal = spread(layer("normal")[..., :3], alpha)
    depth = spread(layer("depth")[..., :1], alpha)[..., 0]
    crease = sum(np.hypot(nd.sobel(normal[..., k], 0), nd.sobel(normal[..., k], 1)) for k in range(3)) / 3
    body = alpha > 0.5
    jump = step(np.abs(nd.laplace(depth)), 0.02, 0.06) * body
    jump = nd.gaussian_filter(nd.grey_dilation(jump, size=(3, 3)), 0.7)
    fold = nd.gaussian_filter(step(crease, 0.55, 1.1) * 0.35 * body, 0.6)
    line = np.clip(np.maximum(jump * 0.9, fold), 0, 1)[..., None]
    out = out * (1 - line) + (INK * 0.8 + color * 0.2) * line

    # Viền ngoài.
    if crisp:
        # Preserve fine mechanics. Boost luminance detail without changing the silhouette.
        y = out @ np.array([.299,.587,.114],np.float32)
        detail = y - nd.gaussian_filter(y, 8)
        # Firearms have many narrow alternating metal faces. Keep the ink ring independent.
        gain = 0.5 if gun else 1.0
        out += gain * (np.clip(detail*.60,-.10,.10) + .12*(y-.32))[...,None]
    width = 5.5 if crisp else OUTLINE
    ring = np.clip(width + 0.5 - nd.distance_transform_edt(alpha < 0.5), 0, 1)
    full = alpha + ring * (1 - alpha)
    out = (out * alpha[..., None] + INK * (ring * (1 - alpha))[..., None]) / np.maximum(full, 1e-4)[..., None]
    rgba = (np.dstack([np.clip(out, 0, 1), np.clip(full, 0, 1)]) * 255).astype(np.uint8)
    Image.fromarray(rgba).resize((ICON_PX, ICON_PX), Image.LANCZOS).save(target)


def main(args):
    tilt = 0.0
    if "--nghieng" in args:
        i = args.index("--nghieng")
        tilt = float(args[i + 1])
        del args[i : i + 2]
    if len(args) < 2 or any("=" not in a for a in args[1:]):
        sys.exit(__doc__)
    os.makedirs(args[0], exist_ok=True)
    for item in args[1:]:
        code, path = item.split("=", 1)
        with tempfile.TemporaryDirectory() as folder:
            open_model(path, tilt)
            radius = place_camera()
            place_light()
            render_layers(folder, radius)
            compose(folder, os.path.join(args[0], code + ".png"))
        print("xong", code, flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])

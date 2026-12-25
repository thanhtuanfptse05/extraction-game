"""Đợt 5: mây khối. Bốn đám mây trắng kiểu mây tích hay thấy trong tranh: nhiều múi tròn chồng lên nhau, giữa cao, hai đầu
thấp dần, đáy gần phẳng (Tuán 25/12: trắng như mây ảnh cũ, hình phải giống mây thường). Máy người chơi tự đặt và cho trôi
(src/Client/Controllers/CloudController.luau), nên không nằm trong dung.json. Kích thước ở đây là cỡ gốc, vào game phóng to thêm.

Các múi được hàn thành một vỏ liền rồi giảm mặt, nên không có mặt nằm trong lòng mây và cạnh vẫn phẳng, sắc như cây và đá.
Sáng tối tô sẵn vào màu đỉnh, đo trên ảnh cũ; trong game mây dùng vật liệu tự sáng nên đáy không bị xám.
"""
import math

import bmesh
import bpy

REG = []
NANG = (-0.45, 0.35, 0.82)  # hướng nắng dùng để tô sẵn (Blender)
SANG, TOI = (0.995, 0.997, 0.995), (0.790, 0.860, 0.915)


def model(group, **kw):
    def deco(fn):
        REG.append((fn.__name__, group, fn, kw))
        return fn
    return deco


def dam(m, mui, mat):
    """mui: (x, y, độ cao tâm, bán kính). Nửa dưới mỗi múi ép dẹt để đáy phẳng mà vẫn còn viền múi. mat: số mặt sau khi giảm."""
    r = m.rng
    vs, fs = [], []
    for x, y, z, R in mui:
        me = bpy.data.meshes.new("mui")
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=3, radius=R)
        bm.to_mesh(me)
        bm.free()
        b = len(vs)
        for v in me.vertices:
            h = z + v.co.z
            vs.append((x + v.co.x, y + v.co.y, h if h > 0 else h * 0.30))
        fs += [tuple(b + i for i in p.vertices) for p in me.polygons]
        bpy.data.meshes.remove(me)
    me = bpy.data.meshes.new("dam")
    me.from_pydata(vs, [], fs)
    ob = bpy.data.objects.new("dam", me)
    bpy.context.scene.collection.objects.link(ob)
    han = ob.modifiers.new("han", "REMESH")
    han.mode, han.voxel_size, han.adaptivity = "VOXEL", max(q[3] for q in mui) / 14, 0.0
    giam = ob.modifiers.new("giam", "DECIMATE")
    dg = bpy.context.evaluated_depsgraph_get()
    n = len(ob.evaluated_get(dg).data.polygons)  # lần đầu ratio = 1
    giam.ratio = mat / max(1, n)
    for _ in range(2):  # tỷ lệ tính theo tam giác, chỉnh lại một lần cho đúng số mặt
        dg = bpy.context.evaluated_depsgraph_get()
        dg.update()
        ev = ob.evaluated_get(dg).data
        ev.calc_loop_triangles()
        giam.ratio *= mat / max(1, len(ev.loop_triangles))
    dg.update()
    ev = ob.evaluated_get(dg).data
    ev.calc_loop_triangles()
    P = [tuple(v.co) for v in ev.vertices]
    cao = max(p[2] for p in P)
    L = math.sqrt(sum(v * v for v in NANG))
    for t3 in ev.loop_triangles:
        p = [P[i] for i in t3.vertices]
        N = t3.normal
        s = 0.5 + 0.5 * sum(a * b for a, b in zip(N, NANG)) / L
        s = 0.80 * s + 0.20 * max(0, sum(q[2] for q in p) / 3 / cao)  # đỉnh mây sáng hơn chân mây
        s = min(1, max(0, (s - 0.12) / 0.62))
        m.part(p, [(0, 1, 2)], tuple(b + (a - b) * s for a, b in zip(SANG, TOI)), j=0)
    bpy.data.objects.remove(ob)
    bpy.data.meshes.remove(me)


@model('sky', ground=False, ao=0, note='mây ba múi lớn, hai đuôi')
def cloud_a(m):
    dam(m, [(-8, 0, 20, 34), (28, 4, 14, 27), (-40, 3, 11, 25), (56, 0, 6, 18), (-66, -2, 5, 16), (8, -22, 8, 22), (-26, 20, 8, 20), (76, 2, 3, 10), (38, -18, 6, 16), (-50, -17, 5, 14)], 300)


@model('sky', ground=False, ao=0, note='mây cao, chồng hai tầng')
def cloud_b(m):
    dam(m, [(0, 0, 26, 34), (-14, 4, 48, 22), (12, -2, 44, 20), (34, 3, 13, 26), (-36, -3, 13, 27), (58, 0, 6, 16), (-60, 2, 5, 16), (4, -24, 9, 22), (-10, 24, 9, 22)], 300)


@model('sky', ground=False, ao=0, note='mây nhỏ')
def cloud_c(m):
    dam(m, [(0, 0, 13, 20), (-20, 2, 7, 15), (20, -2, 8, 16), (35, 0, 3, 9), (-34, 0, 3, 8), (4, -13, 5, 13)], 180)


@model('sky', ground=False, ao=0, note='mây dài, nhiều múi thấp')
def cloud_d(m):
    dam(m, [(-20, 0, 14, 27), (16, 3, 17, 29), (50, -2, 11, 23), (-54, 2, 10, 22), (78, 1, 5, 15), (-80, 0, 4, 14), (34, -18, 6, 17), (-36, -17, 6, 17), (0, 20, 7, 19), (96, 0, 2, 9)], 320)

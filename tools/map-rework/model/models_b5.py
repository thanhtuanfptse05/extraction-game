"""Đợt 5: mây khối. Bốn đám mây trắng, dáng dài và mềm: vài bướu thấp nối liền nhau, đáy gần phẳng (Tuán 25/12: trắng đẹp như
mây trên ảnh trời cũ). Máy người chơi tự đặt và cho trôi (src/Client/Controllers/CloudController.luau), nên không nằm trong
dung.json. Kích thước ở đây là cỡ gốc, vào game phóng to thêm (Config/Clouds).

Sáng tối đã tô sẵn vào màu đỉnh, rất nhẹ, đo trên ảnh cũ; trong game mây dùng vật liệu tự sáng nên không bị xám ở đáy.
"""
import math

REG = []
NANG = (-0.45, 0.35, 0.82)  # hướng nắng dùng để tô sẵn (Blender)
SANG, TOI = (0.985, 0.988, 0.985), (0.850, 0.895, 0.925)


def model(group, **kw):
    def deco(fn):
        REG.append((fn.__name__, group, fn, kw))
        return fn
    return deco


def dam(m, dai, rong, cao, buou, n=16, vong=(0.98, 0.80, 0.52, 0.22)):
    """Một đám mây liền khối. dai, rong: nửa trục. buou: (vị trí theo chiều dài -1..1, độ cao 0..1, bề rộng)."""
    r = m.rng

    def vien(a):  # mép ngoài nhìn từ trên: bầu dục, lượn theo bướu
        return 1 + 0.07 * math.cos(3 * a + 0.8) + 0.05 * math.sin(5 * a)

    def dinh(x):  # độ cao của lưng mây theo chiều dài
        return max(h * math.exp(-((x - p) / w) ** 2) for p, h, w in buou)
    vs, fs = [], []
    lech = [r.uniform(-0.09, 0.09) for _ in range(n)]
    for i, k in enumerate(vong):
        for j in range(n):
            a = 2 * math.pi * (j + (0.5 if i % 2 else 0) + lech[j]) / n
            x, y = math.cos(a) * vien(a) * k, math.sin(a) * vien(a) * k
            z = cao * dinh(x) * math.sqrt(max(0.0, 1 - (k / 1.03) ** 2.6)) * r.uniform(0.93, 1.07)
            vs.append((x * dai, y * rong, z))
    vs.append((0, 0, cao * dinh(0)))
    day = len(vs)
    for k, sau in ((0.80, 0.22), (0.42, 0.40)):  # đáy phồng nhẹ, hai vòng, để nhìn từ dưới lên vẫn thấy mảng
        for j in range(n):
            a = 2 * math.pi * (j + (0.5 if k > 0.5 else 0)) / n
            x = math.cos(a) * vien(a) * k
            vs.append((x * dai, math.sin(a) * vien(a) * k * rong, -cao * sau * (0.55 + 0.45 * dinh(x)) * r.uniform(0.72, 1.28)))
    vs.append((0, 0, -cao * 0.42))
    for i in range(len(vong) - 1):
        A, B = i * n, (i + 1) * n
        for j in range(n):
            q = (j + 1) % n
            if i % 2 == 0:  # vòng trong lệch nửa ô về phía sau
                fs += [(A + j, A + q, B + j), (A + q, B + q, B + j)]
            else:
                fs += [(A + j, A + q, B + q), (A + j, B + q, B + j)]
    c = (len(vong) - 1) * n
    for j in range(n):
        q = (j + 1) % n
        fs += [(c + j, c + q, n * len(vong)), (q, j, day + j), (q, day + j, day + q),
               (day + q, day + j, day + n + q), (day + j, day + n + j, day + n + q), (day + n + q, day + n + j, day + 2 * n)]
    L = math.sqrt(sum(v * v for v in NANG))
    for f in fs:  # mỗi mặt một màu theo hướng mặt
        p = [vs[i] for i in f]
        u, v = ([p[k][i] - p[0][i] for i in range(3)] for k in (1, 2))
        N = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
        d = math.sqrt(sum(q * q for q in N)) or 1
        t = 0.5 + 0.5 * sum(a * b for a, b in zip(N, NANG)) / d / L
        t = min(1, max(0, (t - 0.02) / 0.85))
        m.part(p, [(0, 1, 2)], tuple(b + (a - b) * t for a, b in zip(SANG, TOI)), j=0)


@model('sky', ground=False, ao=0, note='mây dài, ba bướu')
def cloud_a(m):
    dam(m, 95, 38, 40, [(-0.5, 0.72, 0.42), (0.05, 0.92, 0.36), (0.55, 0.80, 0.36)])


@model('sky', ground=False, ao=0, note='mây cao, bướu lớn lệch một bên')
def cloud_b(m):
    dam(m, 78, 42, 48, [(-0.25, 1.0, 0.48), (0.45, 0.62, 0.40)])


@model('sky', ground=False, ao=0, note='mây nhỏ')
def cloud_c(m):
    dam(m, 48, 25, 26, [(-0.2, 0.8, 0.45), (0.4, 0.95, 0.42)], n=12, vong=(0.98, 0.76, 0.38))


@model('sky', ground=False, ao=0, note='mây dẹt, trải rộng')
def cloud_d(m):
    dam(m, 120, 40, 34, [(-0.66, 0.6, 0.3), (-0.2, 0.95, 0.36), (0.3, 0.75, 0.3), (0.7, 0.55, 0.3)], n=18)

"""Đợt 5: mây khối. Bốn cụm mây cắt mặt phẳng như tán cây, đáy phẳng; máy người chơi tự đặt và cho trôi
(src/Client/Controllers/CloudController.luau), nên không nằm trong dung.json. Kích thước ở đây là cỡ gốc, vào game phóng to thêm."""
import math

REG = []


def model(group, **kw):
    def deco(fn):
        REG.append((fn.__name__, group, fn, kw))
        return fn
    return deco


def cum(m, puffs):
    """puffs: (x, y, z, bán kính, bẹt theo z). Mọi khối cắt phẳng ở cao độ 0."""
    r = m.rng
    t = (1 + 5 ** 0.5) / 2
    goc = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]
    mat = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
           (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    L = math.sqrt(1 + t * t)
    goc = [tuple(q / L for q in v) for v in goc]
    vs, fs, giua = list(goc), [], {}

    def g(a, b):  # điểm giữa hai đỉnh, đẩy ra mặt cầu
        k = (min(a, b), max(a, b))
        if k not in giua:
            p = [(vs[a][i] + vs[b][i]) / 2 for i in range(3)]
            n = math.sqrt(sum(q * q for q in p))
            giua[k] = len(vs)
            vs.append(tuple(q / n for q in p))
        return giua[k]
    for a, b, c in mat:
        ab, bc, ca = g(a, b), g(b, c), g(c, a)
        fs += [(a, ab, ca), (b, bc, ab), (c, ca, bc), (ab, bc, ca)]
    for i, (x, y, z, R, bet) in enumerate(puffs):
        to = R > 22
        V, F = (vs, fs) if to else (goc, mat)
        a = r.uniform(0, 6.28)
        ca, sa = math.cos(a), math.sin(a)
        out = []
        for v in V:
            s = R * (1 + r.uniform(-0.09, 0.09))
            px, py, pz = v[0] * ca - v[1] * sa, v[0] * sa + v[1] * ca, v[2]
            h = z + pz * s * bet
            # Đáy phẳng: đỉnh thấp hơn 0 dồn về mặt đáy, hơi thu vào; lệch nhẹ từng khối để hai đáy không trùng mặt.
            duoi = h < 0
            k = 0.86 if duoi else 1.0
            out.append((x + px * s * k, y + py * s * k, (-0.5 * i if duoi else h)))
        m.part(out, F, 'trang_nga', j=0.015)


@model('sky', ground=False, ao=0.35, note='mây dài, ba bướu')
def cloud_a(m):
    cum(m, [(0, 0, 12, 36, 0.66), (-38, 3, 7, 26, 0.64), (37, -4, 8, 28, 0.64), (-64, 0, 4, 15, 0.7), (65, 3, 4, 16, 0.7), (14, -20, 6, 20, 0.7)])


@model('sky', ground=False, ao=0.35, note='mây cao, một bướu lớn')
def cloud_b(m):
    cum(m, [(-10, 0, 13, 38, 0.62), (30, 6, 8, 29, 0.6), (-48, -5, 6, 24, 0.6), (60, 0, 3, 17, 0.6), (6, 26, 5, 24, 0.55), (-18, -27, 5, 22, 0.55)])


@model('sky', ground=False, ao=0.35, note='mây nhỏ')
def cloud_c(m):
    cum(m, [(0, 0, 9, 25, 0.75), (-25, 2, 5, 17, 0.7), (24, -2, 5, 18, 0.7)])


@model('sky', ground=False, ao=0.35, note='mây dẹt, trải rộng')
def cloud_d(m):
    cum(m, [(-30, 0, 9, 30, 0.6), (18, 6, 11, 34, 0.6), (60, -3, 7, 25, 0.6), (-68, 4, 5, 20, 0.6), (90, 2, 3, 14, 0.6), (-8, -20, 5, 20, 0.6)])
